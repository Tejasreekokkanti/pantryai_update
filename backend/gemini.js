// Shared Gemini helper: retries when Google is busy and falls back to other models.
const BASE = "https://generativelanguage.googleapis.com/v1beta";

export class AiError extends Error {
  constructor(status, message, safe = false) {
    super(message);
    this.status = status;
    this.safe = safe; // true = message is OK to show to the user as is
  }
}

/** Primary model first, then fallbacks (all configurable in .env). */
export function modelList() {
  // Lite models answer in ~4-6 s; the larger flash models take 13-20 s, too slow for the app.
  const primary = process.env.GEMINI_MODEL || "gemini-3.1-flash-lite";
  const fallbacks = (
    process.env.GEMINI_FALLBACK_MODELS || "gemini-3.5-flash-lite,gemini-flash-lite-latest"
  )
    .split(",")
    .map((s) => s.trim())
    .filter(Boolean);
  return [...new Set([primary, ...fallbacks])];
}

/** Per-attempt limit, so a hung model fails fast and the next model is tried. */
const TIMEOUT_MS = Number(process.env.GEMINI_TIMEOUT_MS) || 8000;

async function callOnce(model, { system, user, temperature, maxOutputTokens }) {
  let resp;
  try {
    resp = await fetch(`${BASE}/models/${encodeURIComponent(model)}:generateContent`, {
      method: "POST",
      headers: { "Content-Type": "application/json", "x-goog-api-key": process.env.GEMINI_API_KEY },
      body: JSON.stringify({
        systemInstruction: { parts: [{ text: system }] },
        contents: [{ role: "user", parts: [{ text: user }] }],
        generationConfig: { responseMimeType: "application/json", temperature, maxOutputTokens },
      }),
      signal: AbortSignal.timeout(TIMEOUT_MS),
    });
  } catch (err) {
    if (err?.name === "TimeoutError") {
      throw new AiError(504, `Model ${model} took longer than ${TIMEOUT_MS} ms.`);
    }
    throw new AiError(502, `Could not reach Gemini: ${err?.message || err}`);
  }
  const data = await resp.json().catch(() => ({}));
  if (!resp.ok) {
    throw new AiError(resp.status, data?.error?.message || `Gemini error ${resp.status}`);
  }
  return data;
}

function parseResponse(data) {
  if (data?.promptFeedback?.blockReason) {
    throw new AiError(400, "That request was blocked. Try rephrasing it.", true);
  }
  const candidate = data?.candidates?.[0];
  if (!candidate) throw new AiError(502, "The AI did not return an answer.");
  if (candidate.finishReason === "MAX_TOKENS") throw new AiError(502, "The AI answer was too long.");

  const text = (candidate.content?.parts || []).map((p) => p.text || "").join("").trim();
  const cleaned = text.replace(/^```(?:json)?\s*/i, "").replace(/\s*```$/, "");
  try {
    return JSON.parse(cleaned);
  } catch {
    const start = cleaned.indexOf("{");
    const end = cleaned.lastIndexOf("}");
    try {
      return JSON.parse(cleaned.slice(start, end + 1));
    } catch {
      throw new AiError(502, "The AI returned an unreadable answer.");
    }
  }
}

/**
 * Ask Gemini for a JSON object.
 *  - 400/401/403: our request or key is wrong -> stop immediately.
 *  - anything else (busy, timeout, 404/429, unreadable output): try the next model
 *    straight away, without waiting, to keep the answer fast.
 */
export async function generateJson({ system, user, temperature = 0.7, maxOutputTokens = 8192 }) {
  let lastErr;
  for (const model of modelList()) {
    try {
      const data = await callOnce(model, { system, user, temperature, maxOutputTokens });
      return parseResponse(data);
    } catch (err) {
      lastErr = err;
      const s = err?.status;
      if (s === 400 || s === 401 || s === 403) throw err;
      console.warn(`Model ${model} failed (${s ?? "error"}): ${String(err?.message).slice(0, 120)}`);
    }
  }
  throw lastErr ?? new AiError(502, "No AI model is available.");
}
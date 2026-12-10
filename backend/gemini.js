// Shared Gemini helper: retries when Google is busy and falls back to other models.
const BASE = "https://generativelanguage.googleapis.com/v1beta";

export class AiError extends Error {
  constructor(status, message, safe = false) {
    super(message);
    this.status = status;
    this.safe = safe; // true = message is OK to show to the user as is
  }
}

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

/** Primary model first, then fallbacks (all configurable in .env). */
export function modelList() {
  const primary = process.env.GEMINI_MODEL || "gemini-flash-latest";
  const fallbacks = (
    process.env.GEMINI_FALLBACK_MODELS || "gemini-3.8-flash,gemini-3.5-flash,gemini-3.1-flash-lite"
  )
    .split(",")
    .map((s) => s.trim())
    .filter(Boolean);
  return [...new Set([primary, ...fallbacks])];
}

async function callOnce(model, { system, user, temperature, maxOutputTokens }) {
  const resp = await fetch(`${BASE}/models/${encodeURIComponent(model)}:generateContent`, {
    method: "POST",
    headers: { "Content-Type": "application/json", "x-goog-api-key": process.env.GEMINI_API_KEY },
    body: JSON.stringify({
      systemInstruction: { parts: [{ text: system }] },
      contents: [{ role: "user", parts: [{ text: user }] }],
      generationConfig: { responseMimeType: "application/json", temperature, maxOutputTokens },
    }),
  });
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
 *  - 500/503: retry once on the same model, then try the next model.
 *  - 404/429 or unreadable output: try the next model.
 */
export async function generateJson({ system, user, temperature = 0.7, maxOutputTokens = 8192 }) {
  let lastErr;
  for (const model of modelList()) {
    for (let attempt = 0; attempt < 2; attempt++) {
      try {
        const data = await callOnce(model, { system, user, temperature, maxOutputTokens });
        return parseResponse(data);
      } catch (err) {
        lastErr = err;
        const s = err?.status;
        if (s === 400 || s === 401 || s === 403) throw err;
        if ((s === 500 || s === 503) && attempt === 0) {
          await sleep(1500);
          continue;
        }
        console.warn(`Model ${model} failed (${s ?? "error"}): ${String(err?.message).slice(0, 120)}`);
        break; // next model
      }
    }
  }
  throw lastErr ?? new AiError(502, "No AI model is available.");
}
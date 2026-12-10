import { Router } from "express";
import { generateJson } from "./gemini.js";

const cache = new Map(); // lower-case name -> protein per 100 g

const PROMPT = `You are a nutrition reference. For each food item, give the typical protein content in
grams per 100 g of the item as it is normally bought or listed (raw/dry for items like lentils, rice,
flour; fresh for produce, meat, eggs, dairy) unless the item itself says cooked. Use typical published
values rounded to one decimal. If an item is not a food, use 0.
Respond with ONLY JSON, no markdown: {"items":[{"name":"<item exactly as given>","protein_per_100g":0}]}
with the items in the same order as the input.`;

const router = Router();

router.post("/", async (req, res) => {
  const raw = Array.isArray(req.body?.ingredients) ? req.body.ingredients : [];
  const names = [
    ...new Set(raw.filter((x) => typeof x === "string").map((x) => x.trim().slice(0, 60)).filter(Boolean)),
  ].slice(0, 30);
  if (names.length === 0) return res.status(400).json({ error: "No ingredients given." });

  const result = {};
  const todo = [];
  for (const n of names) {
    const k = n.toLowerCase();
    if (cache.has(k)) result[n] = cache.get(k);
    else todo.push(n);
  }

  if (todo.length > 0) {
    try {
      const obj = await generateJson({
        system: PROMPT,
        user: JSON.stringify({ items: todo }),
        temperature: 0,
        maxOutputTokens: 8192,
      });
      const items = Array.isArray(obj.items) ? obj.items : [];
      const byName = new Map(items.map((it) => [String(it?.name ?? "").toLowerCase(), it]));
      todo.forEach((n, i) => {
        const it = byName.get(n.toLowerCase()) ?? items[i];
        const v = Number(it?.protein_per_100g);
        if (Number.isFinite(v) && v >= 0 && v <= 100) {
          cache.set(n.toLowerCase(), v);
          result[n] = v;
        }
      });
    } catch (err) {
      console.error("Protein lookup failed:", err?.status, err?.message);
      if (err?.status === 429) {
        return res.status(429).json({ error: "The free AI quota is used up for now. Try again shortly." });
      }
      if (err?.status === 503) {
        return res.status(503).json({ error: "The AI is very busy. Try again in a minute." });
      }
      return res.status(502).json({ error: "Could not look up protein right now." });
    }
  }

  res.json({ items: names.map((n) => ({ name: n, protein_per_100g: result[n] ?? null })) });
});

export default router;
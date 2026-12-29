// Darsi / Paadam: AI server function (Supabase Edge Function "generate").
// Holds the Anthropic keys (ANTHROPIC_API_KEY for Darsi, ANTHROPIC_API_KEY_LK for Paadam), checks the teacher's subscription or free trial and the daily limit, then calls Claude.
import { createClient } from "npm:@supabase/supabase-js@2";

const DAILY_LIMIT = 60;          // AI calls per teacher per 24 hours (one lesson pack is about 5 calls)
const FREE_PACKS = 1;            // free lesson packs before a subscription is needed
const FREE_CALLS = 12;           // calls allowed inside the free pack (parts plus a few changes)
const MODELS = ["claude-sonnet-5-5", "claude-haiku-5-5", "claude-opus-5-5"];

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...cors, "content-type": "application/json" } });

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ code: "bad", message: "Use POST." }, 405);
  try {
    let secret = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") || "";
    if (!secret) { try { secret = Object.values(JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS") || "{}"))[0] as string || ""; } catch { /* none */ } }
    const db = createClient(Deno.env.get("SUPABASE_URL")!, secret, { auth: { persistSession: false } });
    const jwt = (req.headers.get("authorization") || "").replace(/^Bearer\s+/i, "");
    const { data: { user } } = await db.auth.getUser(jwt);
    if (!user) return json({ code: "auth", message: "Please sign in again." }, 401);

    const body = await req.json().catch(() => ({}));
    const prompt = body.prompt, packId = String(body.pack_id || "").slice(0, 40), part = String(body.part || "").slice(0, 20);
    if (typeof prompt !== "string" || !prompt.trim() || prompt.length > 200000)
      return json({ code: "bad", message: "The lesson is empty or too long." }, 400);

    const prof: any = ((await db.from("profiles").select("*").eq("id", user.id)).data || [])[0];
    const edition = prof?.edition === "lk" ? "lk" : "gcc";
    const brand = edition === "lk" ? "Paadam" : "Darsi";
    const apiKey = (edition === "lk" && Deno.env.get("ANTHROPIC_API_KEY_LK")) || Deno.env.get("ANTHROPIC_API_KEY") || "";
    const now = new Date().toISOString();
    const isAdmin = ((await db.from("admins").select("user_id").eq("user_id", user.id)).data || []).length > 0;
    const subs = (await db.from("subscriptions").select("ends_at").eq("user_id", user.id).eq("status", "active")
      .lte("starts_at", now).gt("ends_at", now).limit(1)).data || [];
    const paid = subs.length > 0 || isAdmin;

    if (!paid && prof && "phone_key" in prof) {
      // one free pack per mobile number on each site, even if the number moves to another account
      if (!prof.phone_key)
        return json({ code: "need_phone", message: "Please add your mobile number in your profile to use your free lesson pack." }, 403);
      await db.from("free_trials").upsert({ edition, phone_key: prof.phone_key, user_id: user.id }, { onConflict: "edition,phone_key", ignoreDuplicates: true });
      const owner = ((await db.from("free_trials").select("user_id").eq("edition", edition).eq("phone_key", prof.phone_key)).data || [])[0]?.user_id;
      if (owner && owner !== user.id)
        return json({ code: "no_subscription", message: "The free lesson pack for this mobile number has already been used. Choose a plan to keep creating lessons." }, 402);
    }
    if (!paid) {
      const used = (await db.from("usage").select("pack_id").eq("user_id", user.id).eq("paid", false).limit(500)).data || [];
      const packs = new Set(used.map((r) => r.pack_id));
      if ((packs.size >= FREE_PACKS && !packs.has(packId)) || used.length >= FREE_CALLS)
        return json({ code: "no_subscription", message: "Your free lesson pack has been used. Choose a plan to keep creating lessons." }, 402);
    }
    if (!isAdmin) {
      const since = new Date(Date.now() - 864e5).toISOString();
      const { count } = await db.from("usage").select("id", { count: "exact", head: true }).eq("user_id", user.id).gte("created_at", since);
      if ((count || 0) >= DAILY_LIMIT)
        return json({ code: "daily_limit", message: "You have reached today's limit. Please try again tomorrow." }, 429);
    }

    const images = (Array.isArray(body.images) ? body.images : []).slice(0, 6)
      .filter((i: any) => /^image\/(jpeg|png|gif|webp)$/.test(i?.media_type) && typeof i?.data === "string" && i.data.length < 7_000_000)
      .map((i: any) => ({ type: "image", source: { type: "base64", media_type: i.media_type, data: i.data } }));
    const r = await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST",
      headers: { "content-type": "application/json", "x-api-key": apiKey, "anthropic-version": "2023-06-01" },
      body: JSON.stringify({
        model: MODELS.includes(body.model) ? body.model : MODELS[0],
        max_tokens: 12000,
        messages: [{ role: "user", content: [...images, { type: "text", text: prompt }] }],
      }),
    });
    const j = await r.json().catch(() => ({}));
    if (!r.ok) {
      console.error("anthropic", edition, r.status, JSON.stringify(j).slice(0, 500));
      return json({ code: "ai", message: r.status === 429 ? `${brand} is busy right now. Please try again in a minute.` : "The AI service had a problem. Please try again." }, 502);
    }
    await db.from("usage").insert({ user_id: user.id, pack_id: packId, part, paid, tokens_in: j.usage?.input_tokens, tokens_out: j.usage?.output_tokens });
    const text = (j.content || []).filter((c: any) => c.type === "text").map((c: any) => c.text).join("");
    return json({ text, stop: j.stop_reason });
  } catch (e) {
    console.error(e);
    return json({ code: "server", message: "Something went wrong on the server. Please try again." }, 500);
  }
});

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

const EMAILJS_API_URL = "https://api.emailjs.com/api/v1.0/email/send";

serve(async (req: Request) => {
  // Only accept POST
  if (req.method !== "POST") {
    return new Response("Method Not Allowed", { status: 405 });
  }

  // Read secrets from environment (set via `supabase secrets set`)
  const serviceId  = Deno.env.get("EMAILJS_SERVICE_ID");
  const templateId = Deno.env.get("EMAILJS_TEMPLATE_ID");
  const userId     = Deno.env.get("EMAILJS_USER_ID");

  if (!serviceId || !templateId || !userId) {
    return new Response(
      JSON.stringify({ error: "EmailJS secrets not configured" }),
      { status: 500, headers: { "Content-Type": "application/json" } },
    );
  }

  let body: Record<string, string>;
  try {
    body = await req.json();
  } catch {
    return new Response(
      JSON.stringify({ error: "Invalid JSON body" }),
      { status: 400, headers: { "Content-Type": "application/json" } },
    );
  }

  const templateParams = {
    name:                  "SpazaSure",
    time:                  new Date().toISOString(),
    image_url:             body.imageUrl             ?? "",
    typeOfQuery:           body.typeOfQuery          ?? "",
    url:                   body.imageUrl             ?? "",
    locationOfProblem:     body.locationOfProblem    ?? "",
    descriptionOfProblem:  body.descriptionOfProblem ?? "",
    followUp:              body.followUp             ?? "",
    refund:                body.refund               ?? "",
  };

  const payload = {
    service_id:      serviceId,
    template_id:     templateId,
    user_id:         userId,
    template_params: templateParams,
  };

  const emailRes = await fetch(EMAILJS_API_URL, {
    method:  "POST",
    headers: { "Content-Type": "application/json" },
    body:    JSON.stringify(payload),
  });

  if (!emailRes.ok) {
    const errText = await emailRes.text();
    return new Response(
      JSON.stringify({ error: "EmailJS failed", detail: errText }),
      { status: 502, headers: { "Content-Type": "application/json" } },
    );
  }

  return new Response(
    JSON.stringify({ ok: true }),
    { status: 200, headers: { "Content-Type": "application/json" } },
  );
});

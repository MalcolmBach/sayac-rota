// Public username/password sign-in bridge.
 // Set verify_jwt=false for this function; Supabase Auth validates the password.
 // Never expose the service-role key to the browser.
const corsHeaders = {
  "Access-Control-Allow-Origin": "https://malcolmbach.github.io",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return new Response(JSON.stringify({ error: "Method not allowed" }), { status: 405, headers: corsHeaders });

  try {
    const { username, password } = await req.json();
    const normalized = String(username ?? "").trim().toLowerCase();
    const secret = String(password ?? "");
    if (!/^[a-z0-9_.-]{3,24}$/.test(normalized) || secret.length < 8 || secret.length > 256) {
      return new Response(JSON.stringify({ error: "Kullanıcı adı veya şifre hatalı." }), { status: 401, headers: corsHeaders });
    }

    const projectUrl = Deno.env.get("SUPABASE_URL");
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
    if (!projectUrl || !serviceKey || !anonKey) {
      return new Response(JSON.stringify({ error: "Sunucu yapılandırması eksik." }), { status: 500, headers: corsHeaders });
    }

    const profileResponse = await fetch(
      projectUrl + "/rest/v1/profiles?select=id&username=eq." + encodeURIComponent(normalized) + "&limit=1",
      { headers: { apikey: serviceKey, Authorization: "Bearer " + serviceKey } },
    );
    if (!profileResponse.ok) throw new Error("Profile lookup failed");
    const profiles = await profileResponse.json();
    if (!Array.isArray(profiles) || profiles.length !== 1) {
      return new Response(JSON.stringify({ error: "Kullanıcı adı veya şifre hatalı." }), { status: 401, headers: corsHeaders });
    }

    const userResponse = await fetch(projectUrl + "/auth/v1/admin/users/" + profiles[0].id, {
      headers: { apikey: serviceKey, Authorization: "Bearer " + serviceKey },
    });
    if (!userResponse.ok) throw new Error("User lookup failed");
    const userPayload = await userResponse.json();
    const email = userPayload?.user?.email ?? userPayload?.email;
    if (!email) throw new Error("Login email missing");

    const tokenResponse = await fetch(projectUrl + "/auth/v1/token?grant_type=password", {
      method: "POST",
      headers: { apikey: anonKey, "Content-Type": "application/json" },
      body: JSON.stringify({ email, password: secret }),
    });
    const tokenPayload = await tokenResponse.json();
    if (!tokenResponse.ok) {
      return new Response(JSON.stringify({ error: "Kullanıcı adı veya şifre hatalı." }), { status: 401, headers: corsHeaders });
    }
    return new Response(JSON.stringify(tokenPayload), { status: 200, headers: corsHeaders });
  } catch (error) {
    console.error("username-login failed", error);
    return new Response(JSON.stringify({ error: "Giriş şu anda tamamlanamadı." }), { status: 500, headers: corsHeaders });
  }
});

export function getEnv(name: string, fallback = ""): string {
  const value = Deno.env.get(name);
  if (value === undefined || value === null || value === "") {
    return fallback;
  }
  return value;
}

export function getEnvNumber(name: string, fallback: number): number {
  const value = Deno.env.get(name);
  if (!value) return fallback;
  const parsed = Number(value);
  return Number.isFinite(parsed) ? parsed : fallback;
}

export const CONFIG = {
  supabaseUrl: getEnv("SUPABASE_URL", "demo"),
  supabaseServiceRoleKey: getEnv("SUPABASE_SERVICE_ROLE_KEY", ""),
  stripeSecretKey: getEnv("STRIPE_SECRET_KEY", "sk_test_simulated"),
  stripeWebhookSecret: getEnv("STRIPE_WEBHOOK_SECRET", "whsec_simulated"),
  pdfBaseUrl: getEnv("PDF_BASE_URL", "http://localhost"),
  smtpHost: getEnv("SMTP_HOST", "localhost"),
  smtpPort: getEnvNumber("SMTP_PORT", 1025),
  smtpUser: getEnv("SMTP_USER", "demo"),
  smtpPass: getEnv("SMTP_PASS", "demo"),
  brandName: getEnv("OASIS_BRAND_NAME", "Oasis"),
  ollamaUrl: getEnv("AI_OLLAMA_URL", "demo"),
  simulation:
    getEnv("SUPABASE_SERVICE_ROLE_KEY") === "" ||
    getEnv("SUPABASE_SERVICE_ROLE_KEY") === "demo" ||
    getEnv("SUPABASE_URL") === "demo",
};


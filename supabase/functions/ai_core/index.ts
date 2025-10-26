import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { CONFIG } from "../_shared/config.ts";

interface AiMessage {
  role: "user" | "assistant";
  content: string;
}

interface AiRequestBody {
  prompt?: string;
  conversation?: AiMessage[];
  orgId?: string;
  userId?: string;
  model?: string;
}

type OllamaMessage = { role: "user" | "assistant" | "system"; content: string };

serve(async (req) => {
  if (req.method !== "POST") {
    return json({ status: "error", message: "Method Not Allowed" }, 405);
  }

  const body = (await req.json().catch(() => null)) as AiRequestBody | null;
  const prompt = body?.prompt?.trim();

  if (!prompt) {
    return json({ status: "error", message: "Prompt manquant." }, 400);
  }

  const conversation = Array.isArray(body?.conversation)
    ? body!.conversation!.filter(
        (item): item is AiMessage =>
          item &&
          typeof item.content === "string" &&
          (item.role === "user" || item.role === "assistant"),
      )
    : [];

  if (CONFIG.simulation || CONFIG.ollamaUrl === "demo") {
    const simulatedReply =
      "Simulation IA : votre prompt a bien été reçu.\n" +
      `> ${prompt.substring(0, 180)}${prompt.length > 180 ? "…" : ""}`;
    return json({
      status: "ok",
      message: "ai-simulated",
      data: {
        reply: simulatedReply,
        usage: { prompt_tokens: prompt.length, completion_tokens: simulatedReply.length },
      },
    });
  }

  try {
    const messages: OllamaMessage[] = [
      ...conversation.map<OllamaMessage>((item) => ({
        role: item.role,
        content: item.content,
      })),
      { role: "user", content: prompt },
    ];

    const response = await fetch(`${CONFIG.ollamaUrl}/api/chat`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        model: body?.model ?? "mistral",
        messages,
        stream: false,
      }),
    });

    if (!response.ok) {
      const text = await response.text();
      console.error("ai_core: ollama returned error", text);
      return json(
        {
          status: "error",
          message: "ollama-error",
          data: { status: response.status, body: text },
        },
        502,
      );
    }

    const result = (await response.json().catch(() => null)) as {
      message?: { content?: string };
      response?: string;
      total_duration?: number;
    } | null;

    const reply =
      result?.message?.content ??
      result?.response ??
      "Réponse IA indisponible pour le moment.";

    return json({
      status: "ok",
      data: {
        reply,
        usage: {
          total_duration: result?.total_duration ?? null,
        },
      },
    });
  } catch (error) {
    console.error("ai_core: unexpected error", error);
    return json(
      {
        status: "error",
        message: "ai-core-unreachable",
        data: { error: String(error) },
      },
      500,
    );
  }
});

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { CONFIG } from "./_shared/config.ts";
import { supabaseAdmin } from "./_shared/supabase.ts";

interface PdfRequest {
  documentId: string;
}

const SIMULATED_PDF = Uint8Array.from([
  0x25, 0x50, 0x44, 0x46, 0x2d, 0x31, 0x2e, 0x34, 0x0a,
  0x25, 0xe2, 0xe3, 0xcf, 0xd3, 0x0a, 0x31, 0x20, 0x30,
  0x20, 0x6f, 0x62, 0x6a, 0x0a, 0x3c, 0x3c, 0x2f, 0x54,
  0x79, 0x70, 0x65, 0x2f, 0x43, 0x61, 0x74, 0x61, 0x6c,
  0x6f, 0x67, 0x2f, 0x50, 0x61, 0x67, 0x65, 0x73, 0x20,
  0x32, 0x20, 0x30, 0x20, 0x52, 0x3e, 0x3e, 0x0a, 0x65,
  0x6e, 0x64, 0x6f, 0x62, 0x6a, 0x0a, 0x32, 0x20, 0x30,
  0x20, 0x6f, 0x62, 0x6a, 0x0a, 0x3c, 0x3c, 0x2f, 0x54,
  0x79, 0x70, 0x65, 0x2f, 0x50, 0x61, 0x67, 0x65, 0x73,
  0x2f, 0x43, 0x6f, 0x75, 0x6e, 0x74, 0x20, 0x31, 0x3e,
  0x3e, 0x0a, 0x65, 0x6e, 0x64, 0x6f, 0x62, 0x6a, 0x0a,
  0x74, 0x72, 0x61, 0x69, 0x6c, 0x65, 0x72, 0x0a, 0x3c,
  0x3c, 0x2f, 0x52, 0x6f, 0x6f, 0x74, 0x20, 0x31, 0x20,
  0x30, 0x20, 0x52, 0x3e, 0x3e, 0x0a, 0x73, 0x74, 0x61,
  0x72, 0x74, 0x78, 0x72, 0x65, 0x66, 0x0a, 0x30, 0x0a,
  0x25, 0x25, 0x45, 0x4f, 0x46, 0x0a,
]);

serve(async (req) => {
  try {
    if (req.method !== "POST") {
      return json({ status: "error", message: "Method Not Allowed" }, 405);
    }

    const body = (await req.json().catch(() => ({}))) as PdfRequest;
    const documentId = body.documentId;

    if (!documentId) {
      return json({ status: "error", message: "documentId missing" }, 400);
    }

    if (!supabaseAdmin) {
      return simulate(documentId);
    }

    const { data: document, error } = await supabaseAdmin
      .from("documents")
      .select("id, number, doc_type, status, total_ttc, issued_at, due_at, meta")
      .eq("id", documentId)
      .single();

    if (error || !document) {
      return json({
        status: "error",
        message: "Document not found",
        data: { documentId },
      }, 404);
    }

    const pdfBytes = await buildPlaceholderPdf(document);

    return new Response(pdfBytes, {
      status: 200,
      headers: {
        "Content-Type": "application/pdf",
        "Content-Disposition": `inline; filename="${document.number ?? document.id}.pdf"`,
      },
    });
  } catch (error) {
    console.error("pdf_invoice error", error);
    return simulate(null, String(error));
  }
});

async function buildPlaceholderPdf(document: Record<string, unknown>): Promise<Uint8Array> {
  // Simulation: return constant PDF with metadata in console
  console.log("Simulated PDF generation for document", document);
  return SIMULATED_PDF;
}

function simulate(documentId: string | null, error?: string): Response {
  if (error) {
    return json({
      status: "error",
      message: "simulated-failure",
      data: { documentId, error },
    }, 500);
  }
  return new Response(SIMULATED_PDF, {
    status: 200,
    headers: {
      "Content-Type": "application/pdf",
      "Content-Disposition": `inline; filename="${documentId ?? "simulated"}.pdf"`,
    },
  });
}

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}



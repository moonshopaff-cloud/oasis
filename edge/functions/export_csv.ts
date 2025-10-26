import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { supabaseAdmin } from "./_shared/supabase.ts";
import { CONFIG } from "./_shared/config.ts";

const SUPPORTED_ENTITIES = ["clients", "products", "documents"] as const;
type SupportedEntity = typeof SUPPORTED_ENTITIES[number];

serve(async (req) => {
  if (req.method !== "POST") {
    return json({ status: "error", message: "Method Not Allowed" }, 405);
  }

  const body = await req.json().catch(() => null);
  const entity = body?.entity as SupportedEntity | undefined;
  const orgId = body?.orgId as string | undefined;
  const filters = body?.filters ?? {};

  if (!entity || !SUPPORTED_ENTITIES.includes(entity)) {
    return json({ status: "error", message: "Unsupported entity type" }, 400);
  }

  if (!orgId) {
    return json({ status: "error", message: "Missing orgId" }, 400);
  }

  if (!supabaseAdmin) {
    console.log("Simulated CSV export", { entity, orgId, filters });
    return new Response(simulatedCsv(entity), {
      status: 200,
      headers: csvHeaders(entity),
    });
  }

  const dataset = await fetchDataset(entity, orgId, filters);
  const csv = toCsv(dataset);

  const { error: logError } = await supabaseAdmin.from("exports_log").insert({
    org_id: orgId,
    export_type: entity,
    params: filters,
    file_url: null,
  });

  if (logError) {
    console.error("Failed to register export", logError);
  }

  return new Response(csv, {
    status: 200,
    headers: csvHeaders(entity),
  });
});

async function fetchDataset(entity: SupportedEntity, orgId: string, filters: Record<string, unknown>) {
  switch (entity) {
    case "clients": {
      let query = supabaseAdmin!
        .from("clients")
        .select("id, type, company, first_name, last_name, email, phone, vat_number, siret, created_at")
        .eq("org_id", orgId);

      if (filters.type) {
        query = query.eq("type", filters.type);
      }

      const { data, error } = await query.order("created_at", { ascending: false });
      if (error) throw error;
      return data ?? [];
    }

    case "products": {
      const { data, error } = await supabaseAdmin!
        .from("products")
        .select("id, sku, name, type, price_ht, tax_rate, active, created_at")
        .eq("org_id", orgId)
        .order("created_at", { ascending: false });
      if (error) throw error;
      return data ?? [];
    }

    case "documents": {
      let query = supabaseAdmin!
        .from("documents")
        .select("id, doc_type, number, status, currency, total_ht, total_tva, total_ttc, issued_at, due_at")
        .eq("org_id", orgId);

      if (filters.status) {
        query = query.eq("status", filters.status);
      }
      if (filters.doc_type) {
        query = query.eq("doc_type", filters.doc_type);
      }

      const { data, error } = await query.order("issued_at", { ascending: false });
      if (error) throw error;
      return data ?? [];
    }
  }
}

function csvHeaders(entity: string) {
  return {
    "Content-Type": "text/csv; charset=utf-8",
    "Content-Disposition": `attachment; filename="${entity}-export-${new Date().toISOString()}.csv"`,
  };
}

function toCsv(rows: Record<string, unknown>[]) {
  if (rows.length === 0) {
    return "no_data\n";
  }

  const columns = Object.keys(rows[0]);
  const escape = (value: unknown) => {
    if (value === null || value === undefined) return "";
    const str = typeof value === "object" ? JSON.stringify(value) : String(value);
    if (str.includes(",") || str.includes("\n")) {
      return `"${str.replace(/"/g, '""')}"`;
    }
    return str;
  };

  const lines = [
    columns.join(","),
    ...rows.map((row) => columns.map((col) => escape(row[col])).join(",")),
  ];

  return lines.join("\n");
}

function simulatedCsv(entity: string) {
  const base = [
    "id,name,info",
    `1,Simulated ${entity},Generated without Supabase credentials`,
  ];
  if (CONFIG.brandName) {
    base.push(`2,${CONFIG.brandName},Simulation active`);
  }
  return base.join("\n");
}

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}


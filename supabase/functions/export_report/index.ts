import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

interface ExportRequest {
  orgId: string;
  type: "kpis" | "sales" | "clients" | "products" | "ia_usage";
  startDate: string;
  endDate: string;
  format: "csv" | "pdf";
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response(null, { headers: corsHeaders });
  }

  try {
    const supabaseClient = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_ANON_KEY") ?? "",
      {
        global: {
          headers: { Authorization: req.headers.get("Authorization")! },
        },
      }
    );

    const {
      data: { user },
    } = await supabaseClient.auth.getUser();
    if (!user) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const body: ExportRequest = await req.json();
    const { orgId, type, startDate, endDate, format } = body;

    // Verify user has access to this organization
    const { data: org, error: orgError } = await supabaseClient
      .from("organisations")
      .select("id")
      .eq("id", orgId)
      .single();

    if (orgError || !org) {
      return new Response(JSON.stringify({ error: "Organization not found" }), {
        status: 404,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    let data: any[] = [];
    let filename = "";

    const start = new Date(startDate);
    const end = new Date(endDate);

    // Fetch data based on type
    switch (type) {
      case "kpis": {
        const { data: invoices } = await supabaseClient
          .from("invoices")
          .select("*")
          .eq("org_id", orgId)
          .gte("created_at", start.toISOString())
          .lte("created_at", end.toISOString());

        const totalRevenue = invoices?.reduce(
          (sum, inv) => sum + (inv.total || 0),
          0
        ) || 0;
        const paidInvoices = invoices?.filter((inv) => inv.status === "paid").length || 0;

        data = [
          { metric: "Total Revenue", value: totalRevenue, unit: "€" },
          { metric: "Total Invoices", value: invoices?.length || 0, unit: "" },
          {
            metric: "Payment Rate",
            value: invoices && invoices.length > 0
              ? ((paidInvoices / invoices.length) * 100).toFixed(1)
              : 0,
            unit: "%",
          },
        ];
        filename = `kpis_${orgId}_${startDate}_${endDate}`;
        break;
      }

      case "sales": {
        const { data: sales } = await supabaseClient
          .from("v_sales_by_month")
          .select("*")
          .eq("org_id", orgId)
          .gte("month", start.toISOString())
          .order("month", { ascending: true });

        data = sales || [];
        filename = `sales_${orgId}_${startDate}_${endDate}`;
        break;
      }

      case "clients": {
        const { data: clients } = await supabaseClient
          .from("v_clients_activity")
          .select("*")
          .eq("org_id", orgId)
          .gte("period", start.toISOString());

        data = clients || [];
        filename = `clients_${orgId}_${startDate}_${endDate}`;
        break;
      }

      case "products": {
        const { data: products } = await supabaseClient
          .from("v_products_top")
          .select("*")
          .eq("org_id", orgId)
          .gte("period", start.toISOString())
          .lte("period", end.toISOString())
          .order("amount", { ascending: false })
          .limit(50);

        data = products || [];
        filename = `top_products_${orgId}_${startDate}_${endDate}`;
        break;
      }

      case "ia_usage": {
        const { data: iaUsage } = await supabaseClient
          .from("v_ia_usage_summary")
          .select("*")
          .eq("org_id", orgId)
          .gte("period", start.toISOString())
          .lte("period", end.toISOString())
          .order("total_cost_cents", { ascending: false });

        data = iaUsage || [];
        filename = `ia_usage_${orgId}_${startDate}_${endDate}`;
        break;
      }

      default:
        return new Response(JSON.stringify({ error: "Invalid report type" }), {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        });
    }

    if (format === "csv") {
      const csv = generateCSV(data);
      return new Response(csv, {
        status: 200,
        headers: {
          ...corsHeaders,
          "Content-Type": "text/csv",
          "Content-Disposition": `attachment; filename="${filename}.csv"`,
        },
      });
    } else {
      // PDF export - simplified version
      const pdfContent = `
Report: ${type}
Organization: ${orgId}
Period: ${startDate} to ${endDate}
Generated: ${new Date().toISOString()}

Data:
${JSON.stringify(data, null, 2)}
`;

      return new Response(pdfContent, {
        status: 200,
        headers: {
          ...corsHeaders,
          "Content-Type": "text/plain",
          "Content-Disposition": `attachment; filename="${filename}.txt"`,
        },
      });
    }
  } catch (error) {
    console.error("Export error:", error);
    return new Response(
      JSON.stringify({ error: error.message }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  }
});

function generateCSV(data: any[]): string {
  if (data.length === 0) return "";

  const headers = Object.keys(data[0]);
  const rows = data.map((row) =>
    headers.map((header) => {
      const value = row[header];
      // Escape values containing commas or quotes
      if (typeof value === "string" && (value.includes(",") || value.includes('"'))) {
        return `"${value.replace(/"/g, '""')}"`;
      }
      return value ?? "";
    }).join(",")
  );

  return [headers.join(","), ...rows].join("\n");
}

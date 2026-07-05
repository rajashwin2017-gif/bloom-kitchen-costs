import { defineTool } from "@lovable.dev/mcp-js";
import { sb, text, err } from "../supabase";

export default defineTool({
  name: "low_stock_report",
  title: "Low stock report",
  description: "Return ingredients whose stock is at or below their low-stock threshold.",
  inputSchema: {},
  annotations: { readOnlyHint: true, idempotentHint: true, openWorldHint: false },
  handler: async () => {
    const { data, error } = await sb().from("ingredients").select("*");
    if (error) return err(error.message);
    const low = (data ?? []).filter((i: any) => Number(i.stock) <= Number(i.low_stock_threshold));
    return { ...text(low), structuredContent: { low_stock: low } };
  },
});

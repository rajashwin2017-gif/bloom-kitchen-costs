import { defineTool } from "@lovable.dev/mcp-js";
import { z } from "zod";
import { sb, text, err } from "../supabase";

export default defineTool({
  name: "list_ingredients",
  title: "List ingredients",
  description: "List all ingredients with name, unit, stock level, and low-stock threshold.",
  inputSchema: {},
  annotations: { readOnlyHint: true, idempotentHint: true, openWorldHint: false },
  handler: async () => {
    const { data, error } = await sb().from("ingredients").select("*").order("name");
    if (error) return err(error.message);
    return { ...text(data), structuredContent: { ingredients: data } };
  },
});

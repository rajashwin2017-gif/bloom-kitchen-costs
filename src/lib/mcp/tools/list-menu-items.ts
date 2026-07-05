import { defineTool } from "@lovable.dev/mcp-js";
import { sb, text, err } from "../supabase";

export default defineTool({
  name: "list_menu_items",
  title: "List menu items",
  description: "List all menu items with selling price, category, and components.",
  inputSchema: {},
  annotations: { readOnlyHint: true, idempotentHint: true, openWorldHint: false },
  handler: async () => {
    const { data, error } = await sb().from("menu_items").select("*").order("name");
    if (error) return err(error.message);
    return { ...text(data), structuredContent: { menu_items: data } };
  },
});

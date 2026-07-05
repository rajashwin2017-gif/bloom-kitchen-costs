import { defineTool } from "@lovable.dev/mcp-js";
import { sb, text, err } from "../supabase";

export default defineTool({
  name: "list_recipes",
  title: "List recipes",
  description: "List all recipes with their components and yield.",
  inputSchema: {},
  annotations: { readOnlyHint: true, idempotentHint: true, openWorldHint: false },
  handler: async () => {
    const { data, error } = await sb().from("recipes").select("*").order("name");
    if (error) return err(error.message);
    return { ...text(data), structuredContent: { recipes: data } };
  },
});

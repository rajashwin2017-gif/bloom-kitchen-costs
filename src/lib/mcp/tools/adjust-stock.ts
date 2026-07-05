import { defineTool } from "@lovable.dev/mcp-js";
import { z } from "zod";
import { sb, text, err } from "../supabase";

export default defineTool({
  name: "adjust_stock",
  title: "Adjust stock",
  description: "Add, deduct, or set an ingredient's stock. Records the adjustment with a reason.",
  inputSchema: {
    ingredient_id: z.string().uuid().describe("Ingredient UUID"),
    quantity: z.number().describe("Quantity (in the ingredient's own unit)"),
    type: z.enum(["add", "deduct", "manual"]).describe("add: increment, deduct: decrement, manual: set to value"),
    reason: z.string().min(1).describe("Short reason logged with the adjustment"),
  },
  annotations: { readOnlyHint: false, destructiveHint: true },
  handler: async ({ ingredient_id, quantity, type, reason }) => {
    const client = sb();
    const { data: ing, error: e1 } = await client.from("ingredients").select("stock").eq("id", ingredient_id).single();
    if (e1 || !ing) return err(e1?.message ?? "Ingredient not found");
    let next = Number(ing.stock);
    if (type === "add") next += quantity;
    else if (type === "deduct") next -= quantity;
    else next = quantity;
    next = Math.max(0, Math.round(next * 1000) / 1000);
    const { error: e2 } = await client.from("ingredients").update({ stock: next }).eq("id", ingredient_id);
    if (e2) return err(e2.message);
    await client.from("stock_adjustments").insert({ ingredient_id, quantity, type, reason });
    return text({ ok: true, new_stock: next });
  },
});

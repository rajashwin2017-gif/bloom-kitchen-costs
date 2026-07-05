import { defineMcp } from "@lovable.dev/mcp-js";
import listIngredients from "./tools/list-ingredients";
import listRecipes from "./tools/list-recipes";
import listMenuItems from "./tools/list-menu-items";
import lowStockReport from "./tools/low-stock-report";
import adjustStock from "./tools/adjust-stock";

export default defineMcp({
  name: "costchef-mcp",
  title: "CostChef MCP",
  version: "0.1.0",
  instructions:
    "Tools for CostChef, a restaurant costing and stock app. Read ingredients, recipes, and menu items; get a low-stock report; and adjust stock levels with logged reasons.",
  tools: [listIngredients, listRecipes, listMenuItems, lowStockReport, adjustStock],
});

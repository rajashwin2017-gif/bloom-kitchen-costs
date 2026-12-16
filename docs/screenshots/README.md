# Zen Chef — iOS App Screenshots

Captured from the Flutter app (`mobile/`) running on the iPhone 17 Pro simulator, build `v1.0.1 (3)`, debug.
Date: 2026-09-02. Account: `kuntamukkala2017@gmail.com` (live Supabase data).

Device point size: 402 × 874 (3× → 1206 × 2622 px).

## Light mode

| File | Screen | Notes |
|------|--------|-------|
| `01-login.png` | Login | Email + password, "Sign up" / "Privacy policy" links |
| `02-signup.png` | Create account | Email, password, confirm password |
| `03-privacy.png` | Privacy Policy | Full legal text, reachable from login |
| `04-dashboard.png` | Dashboard (top) | Total Profit £59.90, Wastage Loss, Low Stock 48, High Wastage list |
| `04b-dashboard-lowstock.png` | Dashboard (scrolled) | Full low-stock ingredient list |
| `05-ingredients.png` | Ingredients | 57 tracked, "Low stock" badges, price per unit, "+ Add" FAB |
| `05b-ingredient-expanded.png` | Ingredient (expanded) | Purchase/Usable qty, Wastage %, Stock, wastage warning, Edit/Delete |
| `05c-ingredients-menu.png` | Ingredients ⋮ menu | Export CSV / Import CSV |
| `06-ingredient-form.png` | New Ingredient sheet | Name, unit toggle, qty/price fields, low-stock alert |
| `07-recipes.png` | Recipes | 3 recipes, component count + yield, cost |
| `07b-recipe-expanded.png` | Recipe (expanded) | Component lines with cost, wastage, per-unit cost, Edit/Delete |
| `08-recipe-form.png` | New Recipe | Name, yield qty/unit, component search, live total cost |
| `09-menu-items.png` | Menu Items | 6 items, category, selling price, profit % |
| `09b-menu-item-expanded.png` | Menu item (expanded) | Cost / Selling Price / Margin, component breakdown |
| `10-menu-item-form.png` | New Menu Item | Name, selling price, category, component search, financials panel |
| `11-stock.png` | Stock | Stock value £133.99, Critical/Warning/Wastage tiles, filter chips, quick ± adjust |
| `12-record-sale.png` | Record Sale panel | Menu item picker + quantity stepper (opened from "Sale") |
| `13-settings.png` | Settings | Account, Appearance (System/Light/Dark), Legal, Sign out, Delete account |
| `14-support.png` | Support | Email support, privacy link, FAQ |

## Dark mode

| File | Screen |
|------|--------|
| `13b-settings-dark.png` | Settings |
| `15-dashboard-dark.png` | Dashboard |
| `16-ingredients-dark.png` | Ingredients (first card expanded) |
| `17-recipes-dark.png` | Recipes |
| `18-menu-items-dark.png` | Menu Items |
| `19-stock-dark.png` | Stock |

## Not captured (destructive / stateful)

- Delete confirmation dialogs (Ingredient / Recipe / Menu item / Account)
- CSV import file-picker flow and import progress bar
- In-app update dialog (`update_dialog.dart`) — only fires when `app_releases` has a newer row
- Sign-out result / unauthenticated redirect

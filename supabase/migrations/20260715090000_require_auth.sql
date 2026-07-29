-- Tightens RLS now that CostChef Mobile adds real Supabase Auth.
-- Previously every table used `USING (true)` (open to anyone with the
-- public anon key, no login required at all). This replaces that with a
-- simple "must be signed in" check — still single-tenant (no per-user row
-- ownership), matching the current single-kitchen scope, just no longer
-- open to unauthenticated requests.
--
-- NOT applied automatically. Review, then run via `supabase db push`
-- (requires the Supabase CLI to be linked to the project) or paste into the
-- Supabase dashboard's SQL editor.

DROP POLICY IF EXISTS "Allow all access to ingredients" ON public.ingredients;
DROP POLICY IF EXISTS "Allow all access to recipes" ON public.recipes;
DROP POLICY IF EXISTS "Allow all access to menu_items" ON public.menu_items;
DROP POLICY IF EXISTS "Allow all access to stock_adjustments" ON public.stock_adjustments;

CREATE POLICY "Authenticated users can access ingredients" ON public.ingredients
  FOR ALL USING (auth.uid() IS NOT NULL) WITH CHECK (auth.uid() IS NOT NULL);

CREATE POLICY "Authenticated users can access recipes" ON public.recipes
  FOR ALL USING (auth.uid() IS NOT NULL) WITH CHECK (auth.uid() IS NOT NULL);

CREATE POLICY "Authenticated users can access menu_items" ON public.menu_items
  FOR ALL USING (auth.uid() IS NOT NULL) WITH CHECK (auth.uid() IS NOT NULL);

CREATE POLICY "Authenticated users can access stock_adjustments" ON public.stock_adjustments
  FOR ALL USING (auth.uid() IS NOT NULL) WITH CHECK (auth.uid() IS NOT NULL);

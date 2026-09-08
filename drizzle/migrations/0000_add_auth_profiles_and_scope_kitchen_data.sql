CREATE TABLE public.profiles (
  id UUID NOT NULL PRIMARY KEY,
  display_name TEXT NOT NULL DEFAULT '',
  is_admin BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

GRANT SELECT, INSERT, UPDATE ON public.profiles TO authenticated;
GRANT ALL ON public.profiles TO service_role;

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own profile" ON public.profiles
  FOR SELECT TO authenticated
  USING (auth.uid() = id);

CREATE POLICY "Users can create their own profile" ON public.profiles
  FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can update their own profile" ON public.profiles
  FOR UPDATE TO authenticated
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

ALTER TABLE public.ingredients ADD COLUMN user_id UUID;
ALTER TABLE public.recipes ADD COLUMN user_id UUID;
ALTER TABLE public.menu_items ADD COLUMN user_id UUID;
ALTER TABLE public.stock_adjustments ADD COLUMN user_id UUID;

REVOKE ALL ON TABLE public.ingredients, public.recipes, public.menu_items, public.stock_adjustments FROM anon, public;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.ingredients, public.recipes, public.menu_items, public.stock_adjustments TO authenticated;
GRANT ALL ON public.ingredients, public.recipes, public.menu_items, public.stock_adjustments TO service_role;

DROP POLICY IF EXISTS "Allow all access to ingredients" ON public.ingredients;
DROP POLICY IF EXISTS "Allow all access to recipes" ON public.recipes;
DROP POLICY IF EXISTS "Allow all access to menu_items" ON public.menu_items;
DROP POLICY IF EXISTS "Allow all access to stock_adjustments" ON public.stock_adjustments;
DROP POLICY IF EXISTS "Authenticated users can access ingredients" ON public.ingredients;
DROP POLICY IF EXISTS "Authenticated users can access recipes" ON public.recipes;
DROP POLICY IF EXISTS "Authenticated users can access menu_items" ON public.menu_items;
DROP POLICY IF EXISTS "Authenticated users can access stock_adjustments" ON public.stock_adjustments;

CREATE POLICY "Users can access their ingredients" ON public.ingredients
  FOR ALL TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can access their recipes" ON public.recipes
  FOR ALL TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can access their menu items" ON public.menu_items
  FOR ALL TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can access their stock adjustments" ON public.stock_adjustments
  FOR ALL TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE INDEX profiles_id_idx ON public.profiles (id);
CREATE INDEX ingredients_user_id_idx ON public.ingredients (user_id);
CREATE INDEX recipes_user_id_idx ON public.recipes (user_id);
CREATE INDEX menu_items_user_id_idx ON public.menu_items (user_id);
CREATE INDEX stock_adjustments_user_id_idx ON public.stock_adjustments (user_id);
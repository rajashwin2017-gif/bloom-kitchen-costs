-- Phase 1: Multi-user support
--
-- What this migration does:
--   1. Creates a public.profiles table (mirrors auth.users, adds is_admin flag)
--   2. Adds a trigger to auto-create a profile whenever a user signs up
--   3. Adds user_id (nullable) to all four data tables
--   4. Replaces the old open / auth-only RLS policies with user-scoped ones
--   5. Adds indexes on user_id columns
--   6. Creates get_admin_user_stats() — a SECURITY DEFINER function the admin
--      panel calls to read every user's record counts
--
-- EXISTING DATA NOTE:
--   user_id is added as nullable so existing rows are not lost. Those rows
--   will be invisible to regular users (USING auth.uid() = user_id excludes
--   NULLs), but can be reassigned in the Supabase dashboard:
--     UPDATE ingredients SET user_id = '<your-user-uuid>' WHERE user_id IS NULL;
--   Run this for all four tables after signing in as the owner account.
--
-- HOW TO APPLY:
--   Paste into Supabase dashboard → SQL Editor → Run
--   OR: supabase db push (requires supabase CLI linked to the project)


-- ── 1. Profiles ────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS public.profiles (
  id         UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  email      TEXT,
  is_admin   BOOLEAN     NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users read own profile"   ON public.profiles;
DROP POLICY IF EXISTS "Users update own profile" ON public.profiles;

CREATE POLICY "Users read own profile" ON public.profiles
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users update own profile" ON public.profiles
  FOR UPDATE USING (auth.uid() = id) WITH CHECK (auth.uid() = id);


-- ── 2. Auto-create profile on signup ───────────────────────────────────────

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  INSERT INTO public.profiles (id, email)
  VALUES (NEW.id, NEW.email)
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();


-- ── 3. Add user_id to data tables (nullable — see note above) ───────────────

ALTER TABLE public.ingredients
  ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE public.recipes
  ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE public.menu_items
  ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE public.stock_adjustments
  ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE;


-- ── 4. Replace RLS policies with user-scoped ones ──────────────────────────

-- Drop every variant that may already exist
DROP POLICY IF EXISTS "Allow all access to ingredients"             ON public.ingredients;
DROP POLICY IF EXISTS "Authenticated users can access ingredients"  ON public.ingredients;
DROP POLICY IF EXISTS "Users access own ingredients"                ON public.ingredients;

DROP POLICY IF EXISTS "Allow all access to recipes"                 ON public.recipes;
DROP POLICY IF EXISTS "Authenticated users can access recipes"      ON public.recipes;
DROP POLICY IF EXISTS "Users access own recipes"                    ON public.recipes;

DROP POLICY IF EXISTS "Allow all access to menu_items"              ON public.menu_items;
DROP POLICY IF EXISTS "Authenticated users can access menu_items"   ON public.menu_items;
DROP POLICY IF EXISTS "Users access own menu items"                 ON public.menu_items;

DROP POLICY IF EXISTS "Allow all access to stock_adjustments"            ON public.stock_adjustments;
DROP POLICY IF EXISTS "Authenticated users can access stock_adjustments" ON public.stock_adjustments;
DROP POLICY IF EXISTS "Users access own stock adjustments"               ON public.stock_adjustments;

CREATE POLICY "Users access own ingredients" ON public.ingredients
  FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users access own recipes" ON public.recipes
  FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users access own menu items" ON public.menu_items
  FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users access own stock adjustments" ON public.stock_adjustments
  FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);


-- ── 5. Indexes ──────────────────────────────────────────────────────────────

CREATE INDEX IF NOT EXISTS idx_ingredients_user_id        ON public.ingredients(user_id);
CREATE INDEX IF NOT EXISTS idx_recipes_user_id            ON public.recipes(user_id);
CREATE INDEX IF NOT EXISTS idx_menu_items_user_id         ON public.menu_items(user_id);
CREATE INDEX IF NOT EXISTS idx_stock_adjustments_user_id  ON public.stock_adjustments(user_id);


-- ── 6. Admin stats function ─────────────────────────────────────────────────
--
-- SECURITY DEFINER so it can JOIN across all users' rows, bypassing RLS.
-- The first thing it does is verify the caller is a marked admin.
-- Grant execute only to authenticated role (Supabase default).

CREATE OR REPLACE FUNCTION public.get_admin_user_stats()
RETURNS TABLE (
  user_id              UUID,
  email                TEXT,
  is_admin             BOOLEAN,
  signed_up_at         TIMESTAMPTZ,
  ingredient_count     BIGINT,
  recipe_count         BIGINT,
  menu_item_count      BIGINT,
  stock_adj_count      BIGINT
) LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM profiles p2
    WHERE p2.id = auth.uid() AND p2.is_admin = true
  ) THEN
    RAISE EXCEPTION 'Access denied: admin only';
  END IF;

  RETURN QUERY
  SELECT
    p.id,
    p.email,
    p.is_admin,
    p.created_at,
    COUNT(DISTINCT i.id)::BIGINT,
    COUNT(DISTINCT r.id)::BIGINT,
    COUNT(DISTINCT m.id)::BIGINT,
    COUNT(DISTINCT sa.id)::BIGINT
  FROM   profiles p
  LEFT JOIN ingredients      i  ON i.user_id  = p.id
  LEFT JOIN recipes          r  ON r.user_id  = p.id
  LEFT JOIN menu_items       m  ON m.user_id  = p.id
  LEFT JOIN stock_adjustments sa ON sa.user_id = p.id
  GROUP BY p.id, p.email, p.is_admin, p.created_at
  ORDER BY p.created_at DESC;
END;
$$;

-- Revoke from public, grant to authenticated only
REVOKE EXECUTE ON FUNCTION public.get_admin_user_stats() FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION public.get_admin_user_stats() TO authenticated;

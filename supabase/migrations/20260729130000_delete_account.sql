-- Adds delete_own_account() so a user can permanently remove their account
-- and all associated data via a single RPC call from the client.
-- Required by Apple App Store (since 2023) and Google Play Store.
--
-- HOW TO APPLY:
--   Paste into Supabase dashboard → SQL Editor → Run

CREATE OR REPLACE FUNCTION public.delete_own_account()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  _uid uuid := auth.uid();
BEGIN
  IF _uid IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  -- Delete user data explicitly (FK ON DELETE CASCADE would also handle this,
  -- but being explicit ensures nothing is missed even if FKs change later).
  DELETE FROM public.stock_adjustments WHERE user_id = _uid;
  DELETE FROM public.menu_items        WHERE user_id = _uid;
  DELETE FROM public.recipes           WHERE user_id = _uid;
  DELETE FROM public.ingredients       WHERE user_id = _uid;

  -- Deleting from auth.users cascades to profiles via the ON DELETE CASCADE FK.
  DELETE FROM auth.users WHERE id = _uid;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.delete_own_account() FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION public.delete_own_account() TO authenticated;

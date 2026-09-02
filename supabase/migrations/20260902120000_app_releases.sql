-- Adds public.app_releases — remote config that drives the in-app "update
-- available" / "update required" prompt (see mobile/lib/services/update_service.dart).
--
-- One row per store platform. The app compares the installed build number
-- (CFBundleVersion / versionCode) against:
--   * min_build     → below this, the app shows a NON-dismissible "update required"
--   * latest_build  → below this (but >= min_build), a dismissible "update available"
--
-- Read-only from the client; you edit these rows in the Supabase dashboard
-- when you ship a new build.
--
-- HOW TO APPLY:
--   Paste into Supabase dashboard → SQL Editor → Run
--   OR: supabase db push (requires supabase CLI linked to the project)

CREATE TABLE IF NOT EXISTS public.app_releases (
  platform       TEXT        NOT NULL PRIMARY KEY CHECK (platform IN ('ios', 'android')),
  min_build      INTEGER     NOT NULL DEFAULT 0,
  latest_build   INTEGER     NOT NULL DEFAULT 0,
  latest_version TEXT        NOT NULL DEFAULT '',
  store_url      TEXT        NOT NULL DEFAULT '',
  notes          TEXT,
  updated_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.app_releases ENABLE ROW LEVEL SECURITY;

-- Readable by everyone (the check also runs on the login screen, pre-auth).
DROP POLICY IF EXISTS "Anyone can read app releases" ON public.app_releases;
CREATE POLICY "Anyone can read app releases" ON public.app_releases
  FOR SELECT TO anon, authenticated USING (true);

-- No client write policies — rows are managed from the dashboard only.

-- Seed with the builds that are live TODAY so applying this migration shows
-- no prompt to current users. After each store release:
--   UPDATE public.app_releases
--      SET latest_build = <new +N>, latest_version = '<x.y.z>', notes = '<what''s new>', updated_at = now()
--    WHERE platform = 'ios';
-- Raise min_build only to force users off a build that must not keep running.
INSERT INTO public.app_releases (platform, min_build, latest_build, latest_version, store_url, notes) VALUES
  ('ios',     0, 2, '1.0.1', 'https://apps.apple.com/app/id6797407857',                          'Bug fixes and performance improvements.'),
  ('android', 0, 1, '1.0.0', 'https://play.google.com/store/apps/details?id=com.potato.zenchef', 'Bug fixes and performance improvements.')
ON CONFLICT (platform) DO NOTHING;

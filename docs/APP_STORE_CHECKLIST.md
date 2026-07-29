# Zen Chef — App Store Submission Checklist

Track Phase 4 App Store prep. Replace `<your-domain>` with the live web host.

---

## Code / product (done in repo)

- [x] Multi-user auth + RLS (Phases 1–3)
- [x] In-app **Delete account** (web + Flutter)
- [x] SQL `delete_own_account()` migration file  
  - [ ] **Applied in Supabase** (SQL Editor or `supabase db push`)
- [x] Public **Privacy Policy** — `/privacy`
- [x] Public **Support** — `/support`
- [x] Flutter Settings links to Privacy + Support
- [x] iOS `ITSAppUsesNonExemptEncryption = false`
- [x] iOS `PERMISSION_NOTIFICATIONS` in Podfile
- [x] Android `POST_NOTIFICATIONS` permission

---

## Deploy / URLs (you)

- [ ] Deploy web app to production HTTPS host
- [ ] Confirm `https://<your-domain>/privacy` loads **without login**
- [ ] Confirm `https://<your-domain>/support` loads **without login**
- [ ] Point a real mailbox (or update copy) for `support@zenchef.app` / `privacy@zenchef.app`

---

## App Store Connect

- [ ] Create app record (bundle `com.costchef.costchef_mobile`)
- [ ] Paste listing copy from [`APP_STORE_LISTING.md`](./APP_STORE_LISTING.md)
- [ ] Set Privacy Policy URL + Support URL
- [ ] Fill App Privacy from [`APP_PRIVACY_NUTRITION_LABELS.md`](./APP_PRIVACY_NUTRITION_LABELS.md)
- [ ] Age rating questionnaire → expect 4+
- [ ] Export compliance → HTTPS only / exempt
- [ ] Upload screenshots (required iPhone size; iPad if you support it)
- [ ] Create App Store reviewer demo account + put credentials in Review Notes
- [ ] Archive & upload build with Xcode / `flutter build ipa`
- [ ] Submit for review

---

## Screenshots — quick capture list

Shoot light mode on a clean demo kitchen with realistic numbers:

1. Dashboard  
2. Ingredients list  
3. Recipe form / detail  
4. Menu items with margin  
5. Stock + low-stock state  
6. Settings (optional; shows delete account exists)

---

## Related docs

| File | Purpose |
|---|---|
| [`APP_STORE_LISTING.md`](./APP_STORE_LISTING.md) | Name, description, keywords, review notes |
| [`APP_PRIVACY_NUTRITION_LABELS.md`](./APP_PRIVACY_NUTRITION_LABELS.md) | App Privacy questionnaire answers |

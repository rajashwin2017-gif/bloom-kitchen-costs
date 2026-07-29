# Zen Chef — App Privacy Nutrition Labels

Use this when filling **App Store Connect → App Privacy**. Answers match the current Zen Chef mobile + web product (Supabase auth/DB, local notifications, no ads SDK).

Update this file if you add analytics, crash reporting, ads, or third-party logins.

---

## Quick answers

| Question | Answer |
|---|---|
| Do you or your third-party partners collect data from this app? | **Yes** |
| Do you use the data for tracking (cross-app/website advertising)? | **No** |
| Do you use data for third-party advertising? | **No** |
| Privacy Policy URL | `https://<your-domain>/privacy` |

---

## Data types collected

### 1. Contact Info → Email Address

| Field | Value |
|---|---|
| **Collected?** | Yes |
| **Linked to identity?** | Yes (the user’s account) |
| **Used for tracking?** | No |
| **Purposes** | App Functionality, Account Management |
| **Notes** | Collected at sign-up / sign-in via Supabase Auth. |

### 2. User Content → Other User Content

| Field | Value |
|---|---|
| **Collected?** | Yes |
| **Linked to identity?** | Yes |
| **Used for tracking?** | No |
| **Purposes** | App Functionality |
| **Notes** | Kitchen data the user enters: ingredients, recipes, menu items, stock levels, stock adjustments, prices, and related notes. Stored in Supabase under their `user_id`. |

### 3. Identifiers → User ID

| Field | Value |
|---|---|
| **Collected?** | Yes |
| **Linked to identity?** | Yes |
| **Used for tracking?** | No |
| **Purposes** | App Functionality, Account Management |
| **Notes** | Supabase Auth user UUID used to scope RLS and account deletion. |

### 4. Diagnostics / Usage Data / Location / Purchases / Health / Financial / Sensitive / Contacts / Photos / etc.

| Type | Collected? |
|---|---|
| Precise / Coarse Location | **No** |
| Contacts | **No** |
| Photos / Videos | **No** |
| Health & Fitness | **No** |
| Financial Info (payment cards, etc.) | **No** (no IAP / payments in-app today) |
| Search History | **No** |
| Browsing History | **No** |
| Product Interaction / Usage Data | **No** (no analytics SDK) |
| Crash Data / Performance | **No** (no Crashlytics / Sentry today) |
| Advertising Data | **No** |
| Device ID (IDFA, etc.) | **No** |

---

## Data that stays on device only (not “collected” for Apple’s form)

Declare these in the product privacy policy, but they typically **do not** count as “data collected” if never sent off-device:

| Data | Where it lives |
|---|---|
| Theme preference (light / dark / system) | `shared_preferences` on device |
| Low-stock **local** notifications | Device notification center only |

If you later add remote push (APNs + server), revisit Identifiers / Device ID and push-token handling.

---

## Third-party partners that process data

| Partner | Role | Data |
|---|---|---|
| **Supabase** | Auth + Postgres hosting | Email, password hash (handled by Supabase), user id, kitchen content |

No ad networks, no attribution SDKs, no social login SDKs.

---

## Account deletion (Guideline 5.1.1(v))

| Requirement | Status |
|---|---|
| In-app account deletion | ✅ Settings → Delete account |
| Deletes account + associated data | ✅ `delete_own_account()` RPC |
| Easy to find (not buried) | ✅ Settings (and web account menu) |

---

## Export compliance / encryption

| Field | Value |
|---|---|
| Uses encryption | Yes (HTTPS / TLS only) |
| Exempt / non-exempt | **Exempt** — standard HTTPS |
| Info.plist | `ITSAppUsesNonExemptEncryption = false` |

In App Store Connect, answer that you only use encryption exempt from export compliance documentation (HTTPS).

---

## Age rating questionnaire hints

Expect **4+** if you answer no to:

- Unrestricted web access  
- Gambling / contests  
- Mature / suggestive content  
- Horror / violence  
- Medical / drug information beyond normal business use  

Zen Chef is a business kitchen tool with user-generated cost/stock data only.

---

## When to update this doc

- Adding Firebase Analytics, Mixpanel, Sentry, etc.  
- Adding Sign in with Apple / Google  
- Adding paid subscriptions or StoreKit  
- Switching local alerts to remote push  
- Changing hosting / auth provider away from Supabase  

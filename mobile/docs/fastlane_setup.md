# Fastlane setup — iOS

`scripts/deploy_ios.sh [beta|release]` runs preflight checks, builds the iOS app,
and pushes it to TestFlight (`beta`) or App Store Connect (`release`).

- App: **Zen Chef** (`com.potato.zenchef`, App Store Connect ID `6797407857`), Apple team `XWDXGKRXW3`
- Lanes: `ios/fastlane/Fastfile`. IDs: `ios/fastlane/Appfile` / `Matchfile`.
- Signing: **fastlane match** (git storage), sharing the same private certificates
  repo as the other `com.potato.*` apps. match namespaces by bundle ID.

## One-time prerequisites

### 1. App Store Connect API key
Reuse the key already generated for the other potato apps — copy its JSON to
`secrets/app-store-connect-api-key.json` here (gitignored). The JSON may hold the
private key either inline (`"key": "-----BEGIN PRIVATE KEY-----\n…"`) or as a path
(`"key_filepath": "/abs/path/AuthKey_XXX.p8"`); the Fastfile handles both.

If you ever need a fresh one: App Store Connect → **Users and Access → Integrations
→ Team Keys → Generate API Key**, role **Admin** (match needs Developer Portal
access). Download the `.p8` once; record `key_id` + `issuer_id`.

### 2. match certificates repo
Reuse the existing private certs repo (same `MATCH_GIT_URL` as the other apps). The
first `signing` run creates `com.potato.zenchef`'s cert/profile there; later runs reuse them.

### 3. Environment variables
| Variable | Value |
|---|---|
| `APP_STORE_CONNECT_API_KEY_PATH` | absolute path to `secrets/app-store-connect-api-key.json` |
| `MATCH_GIT_URL` | git URL of the private certs repo |
| `MATCH_PASSWORD` | passphrase that encrypts/decrypts that repo |

### 4. Install toolchain
```bash
cd mobile && bundle install
```

## Releasing

Bump `version:` in `pubspec.yaml` first — `CFBundleShortVersionString` must be
**strictly higher** than the live App Store version (Apple treats `1.0.0` == `1.0`).
The live version is **1.0**, so the next build needs **1.0.1+** with a build number
higher than any already uploaded for that version.

```bash
cd mobile
scripts/deploy_ios.sh beta      # → TestFlight
scripts/deploy_ios.sh release   # → App Store Connect (does not submit for review)
```

### What the script checks before building
1. `flutter` / `bundler` present, `Gemfile.lock` exists
2. `APP_STORE_CONNECT_API_KEY_PATH` / `MATCH_GIT_URL` / `MATCH_PASSWORD` set, and the
   key JSON (and any `.p8` it references) exists
3. `ios/ExportOptions.plist` present
4. `pubspec.yaml` version parses as `X.Y.Z+N`
5. iOS deployment target ≥ 15 (warn only — mandatory Spring 2027)
6. Launch image isn't the Flutter placeholder (warn only)
7. Privacy purpose strings: any pod in `Podfile.lock` that links a sensitive API
   (photo library, mic, camera, …) has a matching `NS*UsageDescription` in
   `Info.plist` (warn only — prevents ITMS-90683 rejections)
8. **Remote:** asks App Store Connect whether this `version` clears the highest
   closed/approved version, and whether the build number beats the latest upload
   for that version — this is the `fastlane ios preflight` lane. Skip with
   `SKIP_REMOTE_CHECK=1` (e.g. offline).

## file_picker / iOS pods

`ios/Podfile` sets `Pod::PICKER_MEDIA = false` / `Pod::PICKER_AUDIO = false` so
`file_picker` builds document-picking only. This drops the `DKImagePickerController`
+ `DKPhotoGallery` pods (photo-library APIs) — without it, App Store validation
demands an `NSPhotoLibraryUsageDescription` for a feature the app doesn't have.
If you ever need `FileType.image` / `.audio`, remove those lines **and** add the
corresponding usage strings to `Info.plist`.

Optional store metadata can live in `ios/fastlane/metadata/` (Deliverfile format);
it's skipped automatically when absent.

#!/usr/bin/env bash
# Build and publish the iOS app to TestFlight or App Store Connect via Fastlane.
#
# Usage: scripts/deploy_ios.sh [beta|release]   (default: beta)
#
# Requires these env vars to already be set (see docs/fastlane_setup.md):
#   APP_STORE_CONNECT_API_KEY_PATH, MATCH_GIT_URL, MATCH_PASSWORD
#
# Env toggles:
#   SKIP_REMOTE_CHECK=1   skip the App Store Connect version/build-number check
set -euo pipefail

LANE="${1:-beta}"
cd "$(dirname "$0")/.."
GEMFILE="$(pwd)/Gemfile"

RED=$'\033[31m'; YEL=$'\033[33m'; GRN=$'\033[32m'; NC=$'\033[0m'
fail() { echo "${RED}✗ $*${NC}" >&2; exit 1; }
warn() { echo "${YEL}! $*${NC}" >&2; }
ok()   { echo "${GRN}✓ $*${NC}"; }

# --- preflight -------------------------------------------------------------
echo "── preflight ──────────────────────────────────────────────"

case "$LANE" in beta|release) ;; *) fail "unknown lane '$LANE' (expected beta or release)";; esac

# 1. tooling
command -v flutter >/dev/null || fail "flutter not on PATH"
command -v bundle  >/dev/null || fail "bundler not on PATH (gem install bundler)"
[ -f Gemfile.lock ] || fail "Gemfile.lock missing — run: (cd mobile && bundle install)"

# 2. required env vars
: "${APP_STORE_CONNECT_API_KEY_PATH:?set APP_STORE_CONNECT_API_KEY_PATH (see docs/fastlane_setup.md)}"
: "${MATCH_GIT_URL:?set MATCH_GIT_URL}"
: "${MATCH_PASSWORD:?set MATCH_PASSWORD}"

# 3. API key file + the .p8 it points at
[ -f "$APP_STORE_CONNECT_API_KEY_PATH" ] || fail "API key JSON not found: $APP_STORE_CONNECT_API_KEY_PATH"
P8=$(sed -n 's/.*"key_filepath"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$APP_STORE_CONNECT_API_KEY_PATH")
if [ -n "$P8" ] && [ ! -f "$P8" ]; then
  fail "key_filepath in $APP_STORE_CONNECT_API_KEY_PATH points at a missing file: $P8"
fi
ok "credentials present"

# 4. export options plist
[ -f ios/ExportOptions.plist ] || fail "ios/ExportOptions.plist missing"

# 5. version / build number
VERSION_LINE=$(grep -E '^version:' pubspec.yaml || true)
[ -n "$VERSION_LINE" ] || fail "no 'version:' line in pubspec.yaml"
VERSION_NAME=${VERSION_LINE#version: }; VERSION_NAME=${VERSION_NAME%%+*}; VERSION_NAME=${VERSION_NAME// /}
BUILD_NUMBER=${VERSION_LINE##*+}; BUILD_NUMBER=${BUILD_NUMBER// /}
[[ "$VERSION_NAME" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "version name '$VERSION_NAME' is not X.Y.Z"
[[ "$BUILD_NUMBER" =~ ^[0-9]+$ ]] || fail "build number '$BUILD_NUMBER' is not an integer"
ok "version $VERSION_NAME ($BUILD_NUMBER)"

# 6. deployment target (Apple: 15.0 mandatory from Spring 2027)
MIN_OS=$(sed -n 's/.*IPHONEOS_DEPLOYMENT_TARGET = \([0-9.]*\);.*/\1/p' ios/Runner.xcodeproj/project.pbxproj | sort -uV | head -1)
if [ -n "$MIN_OS" ] && [ "${MIN_OS%%.*}" -lt 15 ]; then
  warn "iOS deployment target is $MIN_OS — App Store Connect requires 15.0+ from Spring 2027"
fi

# 7. launch image still the Flutter placeholder?
LI=ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@2x.png
if [ -f "$LI" ] && [ "$(wc -c < "$LI")" -lt 1024 ]; then
  warn "LaunchImage@2x.png is tiny ($(wc -c < "$LI") B) — likely the default placeholder; App Store review will flag it"
fi

# 8. privacy purpose strings — pods that link sensitive APIs need a matching
#    NS*UsageDescription in Info.plist or the upload is rejected (ITMS-90683).
INFO_PLIST=ios/Runner/Info.plist
if [ -f ios/Podfile.lock ]; then
  for rule in \
    "DKImagePickerController|NSPhotoLibraryUsageDescription" \
    "DKPhotoGallery|NSPhotoLibraryUsageDescription" \
    "image_picker_ios|NSPhotoLibraryUsageDescription" \
    "photo_manager|NSPhotoLibraryUsageDescription" \
    "record_darwin|NSMicrophoneUsageDescription" \
    "speech_to_text|NSSpeechRecognitionUsageDescription" \
    "geolocator|NSLocationWhenInUseUsageDescription" \
    "mobile_scanner|NSCameraUsageDescription"
  do
    pod=${rule%%|*}; keys=${rule#*|}
    grep -q "$pod" ios/Podfile.lock || continue
    for k in ${keys//,/ }; do
      grep -q "$k" "$INFO_PLIST" || warn "pod '$pod' is linked but $INFO_PLIST has no <key>$k</key> — App Store will reject (ITMS-90683)"
    done
  done
fi

# 9. remote check: is this version/build accepted by App Store Connect?
if [ "${SKIP_REMOTE_CHECK:-0}" != "1" ]; then
  echo "checking App Store Connect for version $VERSION_NAME …"
  if ( cd ios && BUNDLE_GEMFILE="$GEMFILE" bundle exec fastlane ios preflight \
        version:"$VERSION_NAME" build:"$BUILD_NUMBER" lane:"$LANE" ); then
    ok "App Store Connect accepts $VERSION_NAME ($BUILD_NUMBER)"
  else
    fail "App Store Connect pre-check failed — bump 'version:' in pubspec.yaml (see message above). Override with SKIP_REMOTE_CHECK=1"
  fi
fi

echo "── build & upload ─────────────────────────────────────────"

# Signing must run BEFORE the build: `flutter build ipa` needs the
# certificate/profile that match installs in order to export the .ipa.
( cd ios && BUNDLE_GEMFILE="$GEMFILE" bundle exec fastlane ios signing )

flutter build ipa --release --export-options-plist=ios/ExportOptions.plist

( cd ios && BUNDLE_GEMFILE="$GEMFILE" bundle exec fastlane ios "$LANE" )

echo "iOS $LANE deploy complete."

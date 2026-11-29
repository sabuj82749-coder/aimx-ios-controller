#!/usr/bin/env bash
# Build the AIM-X iOS controller as a signed IPA.
#
# Run this on macOS with Xcode installed. An APK cannot be converted to an IPA;
# this builds the existing iOS project that mirrors the Android controller UI.
#
# Examples:
#   TEAM_ID=ABCDE12345 EXPORT_METHOD=development bash scripts/build-ipa.sh
#
#   TEAM_ID=ABCDE12345 EXPORT_METHOD=ad-hoc \
#     PROFILE_NAME="AIMX Controller Ad Hoc" bash scripts/build-ipa.sh
#
#   TEAM_ID=ABCDE12345 EXPORT_METHOD=app-store \
#     PROFILE_NAME="AIMX Controller App Store" bash scripts/build-ipa.sh

set -euo pipefail

IOS_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PROJ="$IOS_DIR/AIMXController.xcodeproj"
SCHEME="${SCHEME:-AimXController}"
CONFIGURATION="${CONFIGURATION:-Release}"
BUNDLE_ID="${BUNDLE_ID:-co.aimx.controller}"
EXPORT_METHOD="${EXPORT_METHOD:-development}"
TEAM_ID="${TEAM_ID:-}"
PROFILE_NAME="${PROFILE_NAME:-}"

BUILD="$IOS_DIR/build"
DERIVED_DATA="$BUILD/DerivedData"
ARCHIVE_PATH="$BUILD/AIMXController.xcarchive"
EXPORT_DIR="$BUILD/ipa"
EXPORT_PLIST="$BUILD/ExportOptions.plist"
IPA_PATH="$EXPORT_DIR/AimXController.ipa"

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "ERROR: xcodebuild not found. Run this script on macOS with Xcode 15+." >&2
  exit 1
fi

if [[ -z "$TEAM_ID" ]]; then
  echo "ERROR: set TEAM_ID to your Apple Developer team ID." >&2
  echo "Example: TEAM_ID=ABCDE12345 EXPORT_METHOD=development bash scripts/build-ipa.sh" >&2
  exit 1
fi

case "$EXPORT_METHOD" in
  development|ad-hoc|app-store|enterprise)
    ;;
  *)
    echo "ERROR: EXPORT_METHOD must be development, ad-hoc, app-store, or enterprise." >&2
    exit 1
    ;;
esac

mkdir -p "$BUILD"
rm -rf "$EXPORT_DIR"
rm -f "$EXPORT_PLIST"

/usr/libexec/PlistBuddy -c "Add :method string $EXPORT_METHOD" "$EXPORT_PLIST"
/usr/libexec/PlistBuddy -c "Add :teamID string $TEAM_ID" "$EXPORT_PLIST"
/usr/libexec/PlistBuddy -c "Add :signingStyle string automatic" "$EXPORT_PLIST"
/usr/libexec/PlistBuddy -c "Add :stripSwiftSymbols bool true" "$EXPORT_PLIST"
/usr/libexec/PlistBuddy -c "Add :uploadSymbols bool false" "$EXPORT_PLIST"
/usr/libexec/PlistBuddy -c "Add :compileBitcode bool false" "$EXPORT_PLIST"
/usr/libexec/PlistBuddy -c "Add :destination string export" "$EXPORT_PLIST"

if [[ -n "$PROFILE_NAME" ]]; then
  /usr/libexec/PlistBuddy -c "Add :provisioningProfiles dict" "$EXPORT_PLIST"
  /usr/libexec/PlistBuddy -c "Add :provisioningProfiles:$BUNDLE_ID string $PROFILE_NAME" "$EXPORT_PLIST"
fi

echo "==> Archive: scheme=$SCHEME configuration=$CONFIGURATION team=$TEAM_ID method=$EXPORT_METHOD"
xcodebuild \
  -project "$PROJ" \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  -destination 'generic/platform=iOS' \
  -derivedDataPath "$DERIVED_DATA" \
  -archivePath "$ARCHIVE_PATH" \
  -allowProvisioningUpdates \
  clean archive \
  DEVELOPMENT_TEAM="$TEAM_ID" \
  CODE_SIGN_STYLE=Automatic \
  PRODUCT_BUNDLE_IDENTIFIER="$BUNDLE_ID"

echo "==> Export signed IPA"
xcodebuild \
  -exportArchive \
  -archivePath "$ARCHIVE_PATH" \
  -exportPath "$EXPORT_DIR" \
  -exportOptionsPlist "$EXPORT_PLIST" \
  -allowProvisioningUpdates

if [[ ! -f "$IPA_PATH" ]]; then
  echo "ERROR: IPA was not produced at $IPA_PATH" >&2
  exit 1
fi

echo "==> Done: $IPA_PATH"

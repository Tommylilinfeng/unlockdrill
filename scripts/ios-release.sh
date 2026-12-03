#!/usr/bin/env bash
# Archives the iPhone app and uploads it to App Store Connect (it lands in TestFlight first).
# Usage: scripts/ios-release.sh [build-number]   (default: current date and time, e.g. 202612031530)
#
# Before the first run (see docs/ios/app-store-readiness.md › Uploading):
#   - Xcode › Settings › Accounts is signed in to team YK6DF4Z4JA.
#   - Family Controls (Distribution) is approved for com.unlockdrill.app and its three extensions.
#   - An App Store Connect app record exists for bundle ID com.unlockdrill.app.
#   - .env holds the Supabase URL and anon key.
#
# Automatic signing would sign the archive with a development profile first, which Apple only issues
# once the team has a registered device. Instead the archive is built unsigned, each binary gets its
# entitlements, and the export signs everything with App Store distribution profiles. No device needed.
set -euo pipefail
cd "$(dirname "$0")/.."

build="${1:-$(date +%Y%m%d%H%M)}"
out="build/ios-release"   # outside ios/App: cap sync cleans that folder and refuses unknown dirs
archive="$out/UnlockDrill.xcarchive"
app="$archive/Products/Applications/App.app"
rm -rf "$out"

npm run ios:sync
xcodebuild -workspace ios/App/App.xcworkspace -scheme App -configuration Release \
  -destination 'generic/platform=iOS' -archivePath "$archive" \
  CURRENT_PROJECT_VERSION="$build" CODE_SIGNING_ALLOWED=NO archive

# Inner bundles first; the export reads these entitlements to request matching profiles.
for ext in ShieldConfiguration ShieldAction ActivityMonitor; do
  codesign -f -s - --entitlements "ios/App/$ext/$ext.entitlements" "$app/PlugIns/$ext.appex"
done
for framework in "$app"/Frameworks/*.framework; do codesign -f -s - "$framework"; done
codesign -f -s - --entitlements ios/App/App/App.entitlements "$app"

xcodebuild -exportArchive -archivePath "$archive" \
  -exportOptionsPlist ios/ExportOptions.plist -exportPath "$out" -allowProvisioningUpdates

echo "Uploaded build $build. It appears in App Store Connect › TestFlight after processing (usually 5–30 minutes)."

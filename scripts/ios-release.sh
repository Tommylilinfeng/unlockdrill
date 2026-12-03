#!/usr/bin/env bash
# Archives the iPhone app and uploads it to App Store Connect (TestFlight first, then App Review).
# Usage: scripts/ios-release.sh [build-number]   (default: current date and time, e.g. 202612031530)
#
# Before the first run (see docs/ios/app-store-readiness.md):
#   - Xcode › Settings › Accounts is signed in to team YK6DF4Z4JA.
#   - Your iPhone has run the app from Xcode once, so the team has a registered device for archiving.
#   - Apple approved Family Controls (Distribution) for com.unlockdrill.app and its three extensions.
#   - An App Store Connect app record exists for bundle ID com.unlockdrill.app.
#   - .env holds the Supabase URL and anon key.
set -euo pipefail
cd "$(dirname "$0")/.."

build="${1:-$(date +%Y%m%d%H%M)}"
out="ios/App/build/release"
rm -rf "$out"

npm run ios:sync
xcodebuild -workspace ios/App/App.xcworkspace -scheme App -configuration Release \
  -destination 'generic/platform=iOS' -archivePath "$out/UnlockDrill.xcarchive" \
  CURRENT_PROJECT_VERSION="$build" -allowProvisioningUpdates archive
xcodebuild -exportArchive -archivePath "$out/UnlockDrill.xcarchive" \
  -exportOptionsPlist ios/ExportOptions.plist -exportPath "$out" -allowProvisioningUpdates

echo "Uploaded build $build. It appears in App Store Connect › TestFlight after processing (usually 5–30 minutes)."

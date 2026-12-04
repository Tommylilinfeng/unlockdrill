# CLAUDE.md

@AGENTS.md

The rules above are shared with every agent. This file adds how Claude works in this repo.

## Branches and pull requests

`main` deploys unlockdrill.com through GitHub Pages on every push, so nothing goes to `main` directly.

1. Start from an up-to-date `main`: `git switch main && git pull --ff-only && git switch -c <area>/<topic>`.
   Areas: `ios/`, `web/`, `docs/`, `fix/`, `research/`. Example: `ios/app-blocking`.
2. One feature or fix per branch. Features get an OpenSpec change in `openspec/changes/<name>/` (proposal, spec, design, tasks).
3. Small commits with imperative subjects, like the existing history ("Add …", "Restore …"). Stage files by name; never `git add -A`.
4. Run the checks below, push with `git push -u origin <branch>`, and open a PR into `main`. The PR body lists behavior changes, checks actually run, and what remains untested (see AGENTS.md › Review and handoff).
5. Merge with a merge commit after review, then delete the branch. A team member makes the release decision.

Never commit `.env`, `xcuserdata/`, `ios/App/Pods/`, `ios/App/App/public/`, raw interview notes, or personal files such as `.claude/launch.json`.

## Checks

Web (every PR):

```sh
npm run build && npm run lint && npm test && node scripts/validate-questions.mjs
```

iOS (any change under `ios/` or to `src/lib/iosServices.ts`):

```sh
npm run ios:sync    # rebuilds dist-ios and copies it into the app; needs .env for accounts
cd ios/App && xcodebuild -workspace App.xcworkspace -scheme App \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' build
cd ios/App && xcodebuild -workspace App.xcworkspace -scheme App -configuration Release \
  -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
cd ios/App && xcodebuild -workspace App.xcworkspace -scheme App \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' test   # AppTests: schedules, block state, notebook data
```

Use `xcrun simctl list devices available` if that simulator name is missing; when the name exists only on an older iOS, pass `id=<udid>` instead of `name=`. The unit tests cover logic only; shields and DeviceActivity still need a device.

Release to App Store Connect with `scripts/ios-release.sh [build-number]`. It needs the owner setup listed in `docs/ios/app-store-readiness.md` › Uploading. Never upload without being asked.

## iOS app layout

- SwiftUI screens live in `ios/App/App/` (`FieldHome`, `FieldLesson`, `FieldEntry`, `FieldBlock`). Capacitor only hosts a hidden WKWebView that runs Supabase account calls through `window.unlockDrillService` (`src/lib/iosServices.ts`).
- App blocking uses Screen Time. `ios/App/Shared/BlockShared.swift` is compiled into the app and three extensions: `ShieldConfiguration`, `ShieldAction` and `ActivityMonitor`. They share state through App Group `group.com.unlockdrill.app`.
- Add new targets or files with the `xcodeproj` Ruby gem or Xcode, not by hand-editing `project.pbxproj`.
- `docs/ios/app-store-readiness.md` tracks App Store requirements and owner actions. Keep it current when you change permissions, data collection, entitlements or Info.plist.

## iOS gotchas

- Screen Time authorization, shields and DeviceActivity schedules do not work in Simulator. Never report device behavior from a Simulator run.
- Save `BlockState` before calling `DeviceActivityCenter.stopMonitoring`, because stopping wakes the monitor extension, which reads that state.
- `DeviceActivitySchedule` rejects intervals shorter than 15 minutes.
- The notebook syncs to `user_progress.data.native`. Website progress lives in the same `data` object, so write through `mergeAccountData` in `src/lib/progress.ts`, never a whole-row upsert.
- `Notebook` in `TrailStore.swift` uses synthesized `Codable`. Adding a field without a custom decoder makes existing saved data fail to decode and resets the learner's progress. Put new state in its own store, or add `decodeIfPresent` handling.
- Every new target that reads UserDefaults needs its own `PrivacyInfo.xcprivacy`.

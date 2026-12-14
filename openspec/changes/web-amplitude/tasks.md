## 1. Web integration

- [x] 1.1 Check both signup routes, practice, lesson and allowed transport fields.
- [x] 1.2 Add optional configuration, per-tab permission and minimal events.
- [x] 1.3 Test privacy, errors, user controls and counters. Check build, lint, banks and OpenSpec.
- [x] 1.4 Verify labeled local practice in Amplitude Event Segmentation.

## Checks

On December 14, npm ci, npm test (34 passed), npm run build, npm run lint, question validation (25 items) and strict OpenSpec validation passed. Browser tests include eligibility, skip, pause, repeat opening, feedback and safe exits. No native or physical-device testing is implied.

The local browser run sent eight events to the US project on December 14. Amplitude Event Segmentation showed one lesson home, two questions, two feedback views, one summary, one practice prompt and one answer. Collection was then switched off. Registration tests used mock responses. No live accounts were created for testing.

## Release

Set the GitHub Pages build variable `VITE_AMPLITUDE_API_KEY` to the public project ingestion key and `VITE_AMPLITUDE_REGION` to `US` or `EU` as appropriate. Keep secrets out of browser builds. Leaving the key blank disables the integration. For a local check, use ignored `.env.local`, start Vite, open Privacy and enable analytics in the same tab before visiting /lesson. Filter Event Segmentation on `environment` = `qa` for verification, or `production` for the deployed unlockdrill.com build. This branch does not deploy itself.

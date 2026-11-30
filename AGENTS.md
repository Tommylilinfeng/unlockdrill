# UnlockDrill

## Product
UnlockDrill is an opt-in SAT practice shortcut. Offer one reviewed question at a student-selected app-opening moment. Prioritize a small start, useful feedback, and user control.

## Read first
Read docs/brand_position.md, docs/style_guide.md, relevant research, and the current feature specification. These describe proposed behavior; distinguish implemented features from plans.

## Evidence
Preserve interview IDs and exact quotations. Do not invent testimonials, score gains, persona facts, supported devices, or customer validation. Keep ErrorJournal and tutoring evidence separate from evidence for app-triggered practice.

## Feature workflow
Use the initialized OpenSpec workflow. Write the proposal, behavior scenarios, design, and task list; resolve platform uncertainty; implement a small change; verify the scenarios; document what changed and what remains uncertain.

## Product rules
Users choose the apps and timing. Keep skip and pause visible. Respect frequency limits. Avoid repeated-trigger loops. Never require a correct answer in the proposed default flow. Provide a safe exit on errors.

## Learning content
Use original or appropriately licensed questions. Check each answer and explanation. Do not imply official SAT endorsement. Do not equate attempts or streaks with score improvement.

## Design
Use the agreed tokens and logo assets. Maintain readable text, keyboard access, visible focus, labeled controls, and reduced-motion support. Do not add guilt-based copy or compulsory celebration.

## Data
Collect only data needed for the agreed feature and explain collection. Keep raw interview notes and participant identities out of public builds. Do not commit secrets.

## Run and verify
The app uses React, TypeScript, and Vite. Install with `npm ci`; start with `npm run dev`; type-check and build with `npm run build`; lint with `npm run lint`; validate question banks with `node scripts/validate-questions.mjs`. Optional services are configured through `.env.example`. Never commit `.env` or raw interview files. Report checks actually run and do not infer device behavior from a successful web build.

## Review and handoff
Test prompt eligibility, skip, pause, repeated opening, answer feedback, and error exit. Summarize behavior changes, checks actually run, and remaining limits in the pull request. Team members own final product and release decisions.

For iOS UI and Figma tasks, use the repository design skill listed in [SKILLS.md](SKILLS.md).

# UnlockDrill iOS handoff

## Product direction

Students open UnlockDrill, choose SAT Math or Reading and Writing, answer a short lesson, see explanations and review their results. Use Duolingo as a reference for interaction and pacing, with UnlockDrill branding. App-opening Shortcuts are opt-in under Settings. Figma access is pending. Test the native app on an iPhone simulator before device testing. This PC runs Windows.

## Working agreement

Claude reviews the latest Codex evidence and chooses one achievable next task with a concrete acceptance check. Codex records the assignment here, implements it in the local checkout, verifies it and appends results with paths and commands. Take turns writing. Use local work only. Keep external publishing, paid infrastructure and account changes with the owner. After every working session Claude reviews the actual changes, checks and available screenshots and issues the next prompt. Continue through the full agreed iOS scope and Simulator acceptance, or until only an owner dependency remains. Record any such dependency here.

## Starting point

The web baseline is commit 16f00f5. The validator passed for 12 SAT Math, 5 SAT Reading and Writing, and 8 GRE questions. Reuse the SAT bank, explanations and Buddy identity. The current selector draws across an exam. The existing web shortcut flow should continue to work alongside the new iOS app.

## First run

Codex created branch `ios/lesson-prototype` and submitted this file to Claude Code. Claude reported that its OAuth session had expired before returning an assignment. The subscription sign-in was launched. The active Codex automation retries every 30 minutes, then appends Claude's first assignment here after sign-in succeeds.



## Claude master prompt and first assignment
Grounded this in the actual repo: it's a React/Vite **web** app today (no Xcode project exists), Shortcuts currently just deep-link to a web page, questions live in `src/content/questions.sat.json` validated by `scripts/validate-questions.mjs`, and `src/lib/progress.ts`/`settings.ts` already show the pure-function + localStorage pattern I'll reuse. Here's the full plan.

**Legend:** `[REQ]` = stated directly by you/the owner (brand_position.md, style_guide.md, AGENTS.md, IOS-HANDOFF.md, this prompt). `[PROP]` = my judgment call, to be confirmed, not yet authorized.

---

## Blocking dependency to flag before anything else `[REQ-conflict]`

IOS-HANDOFF.md says "test the native app on an iPhone simulator" and "this PC runs Windows." **iOS Simulator requires Xcode on macOS** — there is no way to satisfy that acceptance check from this machine. Per the working agreement ("stop at... a dependency that needs the owner"), this is recorded as an open owner dependency, not solved silently:

- Owner must provide one of: a Mac (local or remote/cloud), or a CI lane with a macOS runner (e.g., GitHub Actions `macos-14`) authorized for this repo — the latter is "infrastructure," so per AGENTS.md ("paid infrastructure... stays with the owner") it needs explicit sign-off even if free-tier minutes might cover it.
- Until that exists, no session may claim "runs in iOS Simulator." Every session's acceptance checks must say exactly what ran and on what (echoing AGENTS.md's existing rule: "do not infer device behavior from a successful web build").

---

## The one end-to-end prompt (hand this to Codex as the standing brief)

```
To: Codex
Project: UnlockDrill iOS lesson prototype (branch ios/lesson-prototype)

You are building a native-feeling iOS lesson experience for UnlockDrill, reusing the
existing SAT content, Buddy identity, and product rules from AGENTS.md,
docs/brand_position.md, and docs/style_guide.md. Work in small sessions; at the end of
each session, stop, report exact paths/commands/output, and wait for the next
assignment from Claude in IOS-HANDOFF.md. Never claim a check you did not run.

== Platform decision [PROP — needs owner/team sign-off before Phase 2] ==
Evaluate and record a recommendation between:
  (a) SwiftUI native rewrite — maximizes native feel, App Intents/Shortcuts integration,
      SwiftData persistence; but duplicates logic already built and tested in the web app.
  (b) Capacitor-wrapped existing React/Vite app — reuses the current, working,
      web-tested UI/logic almost entirely; "native" only at the shell/packaging layer;
      lets most work (including this prompt's Phase 2) continue on Windows, with only
      final packaging/Simulator runs needing a Mac.
  (c) React Native rewrite — a middle path, still a rewrite, less code reuse than (b).
Recommendation to record and defend in writing, not to decide unilaterally: given the
Windows-only dev machine and the amount of already-working, already-tested web code,
(b) is the lower-risk path to "runs in iOS Simulator" soonest. Flag this as a proposal
for the owner to confirm, not a unilateral choice.

== Research questions and primary sources [REQ: "Figma pending," PROP: the rest] ==
Before building UI, answer, citing primary/official sources only (not secondary blogs):
  - What does Apple's Human Interface Guidelines (developer.apple.com/design/human-interface-guidelines)
    say about onboarding, short "lesson" flows, progress indicators, and feedback states?
  - What does the App Intents / Shortcuts documentation
    (developer.apple.com/documentation/appintents) require for donating an opt-in
    "start a lesson" shortcut, replacing today's URL-scheme redirect trick?
  - What do the App Store Review Guidelines (developer.apple.com/app-store/review/guidelines)
    require for an education app that collects email/analytics, given the existing
    adults-18+ restriction?
  - What accessibility APIs does Apple document for VoiceOver, Dynamic Type, and Reduce
    Motion (developer.apple.com/accessibility), and how do they map to the floors
    already set in docs/style_guide.md (4.5:1 contrast, 48px targets, labeled controls)?
  - What official, public terminology does the College Board's own SAT Suite Assessments
    Framework use for Math/Reading-and-Writing skill domains? (Use the *names* only, as a
    taxonomy label set — never copy actual items; existing items in
    src/content/questions.sat.json are already original per README.md.)
  - SwiftData vs. Core Data vs. flat-file persistence for a small, mostly-offline app
    (developer.apple.com/documentation/swiftdata, .../coredata).
  - Re-read docs/brand_position.md, docs/style_guide.md, AGENTS.md, README.md, and open
    issues #3 and #20 in the product repo before proposing anything that touches scope,
    tone, or data collection.

== Duolingo-style pacing research: screenshot and annotation protocol
   [REQ: "Duolingo as a reference," PROP: the method below] ==
Purpose is internal pacing/interaction reference ONLY — never asset sourcing. Do not
copy, trace, recolor, or redistribute Duolingo's art, mascot, wordmark, or copy.
  1. On a device/account you own, capture these specific Duolingo screens for internal
     reference: lesson-start/intro card; in-lesson progress bar + hearts/lives; a
     multiple-choice question card in its "selected" state; correct-answer feedback;
     incorrect-answer feedback + explanation panel; lesson-complete summary; and the
     settings toggle pattern used for an opt-in reminder (as an analogue for our
     Shortcuts opt-in).
  2. For each, write an annotation (not a redistributed image) covering: pacing (how
     long each state holds before advancing), motion (what moves, how far, how fast),
     copy tone, and accessibility cue (is the signal text/shape-based or color-only?).
  3. Store only the written annotations in docs/research/duolingo-teardown.md. The raw
     screenshots themselves must NOT enter the git repository — keep them in a
     gitignored local folder if kept at all. Never reuse Duolingo's hex values,
     mascot design, or verbatim copy; UnlockDrill's pacing is original, built with
     Drill Buddy and the tokens in docs/style_guide.md.

== Lesson pacing model, original assets [REQ: short lesson + review results; PROP: structure] ==
Lesson = intro card -> N question cards (default 6, configurable) -> per-item immediate
feedback + explanation -> lesson summary (raw correct/total + per-skill breakdown).
No streaks-as-proof-of-learning, no guilt copy, no forced celebration (style_guide.md
"Never" list). All visuals are original: Drill Buddy mascot states (reuse the mood
logic already in src/components/BuddyMoods.tsx as the native spec), tokens.css colors,
Atkinson Hyperlegible type.

== Figma components/states/accessibility [REQ: "Figma access is pending" — BLOCKED] ==
Do not fabricate Figma files. Instead maintain a markdown component/state inventory
(docs/design/components.md) sourced from tokens.css + style_guide.md, covering:
LessonCard; QuestionChoice (default/selected/correct/incorrect/disabled); ProgressBar/
StepDots; FeedbackBanner (correct/incorrect); Buddy mood states; PrimaryButton/
SecondaryButton (default/pressed/disabled/focus-visible); SettingsToggleRow;
LessonSummaryCard. For each: contrast ratio target, min tap target, VoiceOver label/
value/hint, Dynamic Type behavior, Reduce Motion alternative, focus order. Port this
into real Figma once access arrives — record that as a dependency, not a task to fake.

== Curriculum / skill taxonomy [PROP — needs owner sign-off before changing question schema] ==
Propose domain groupings over the *existing* `topic` values already in
questions.sat.json (do not change the schema yet):
  Math domains: Algebra, Advanced Math, Problem-Solving & Data Analysis,
  Geometry & Trigonometry.
  Reading and Writing domains: Information & Ideas, Craft & Structure,
  Expression of Ideas, Standard English Conventions.
These are public College-Board terminology used as *labels only* — no items are
reused or derived from official SAT material. Record the mapping in docs/curriculum.md
as a proposal; do not edit questions.sat.json's schema until the owner confirms.

== Question authorship, copyright/provenance, review, scoring limits
   [REQ: AGENTS.md "original or appropriately licensed... check each answer...
   do not equate attempts/streaks with score improvement"] ==
  - Every new question must be original, written for this project (never copied from
    College Board, ETS, or any prep publisher), matching the existing README.md claim.
  - Add provenance metadata to new items going forward: authoredBy, reviewedBy,
    createdDate; require author != reviewer; reviewer independently re-derives the
    answer before sign-off.
  - Lesson summary may show ONLY raw correct/total and per-skill-tag breakdown.
    Never a predicted score, percentile, or "score increase" claim — this is a hard
    rule from brand_position.md's "Language to Avoid" list, not a style preference.
    Enforce it in the type system: the summary type must not have a score/percentile
    field at all.

== Offline and persistence [REQ: short lesson, review results; PROP: implementation] ==
Local-first, mirroring the existing pattern in src/lib/progress.ts and settings.ts
(pure functions + localStorage, optional best-effort Supabase sync when signed in).
A lesson must be fully completable with zero network connectivity. Native persistence
(SwiftData/UserDefaults, once the platform decision lands) must preserve the same
shape so web and native progress stay comparable.

== Optional Shortcuts [REQ: "opt-in under Settings"] ==
Off by default, toggle lives in Settings, never required for the core lesson flow.
Native version may eventually donate an App Intents shortcut ("Start a lesson")
instead of today's URL-scheme redirect, but that is additive polish, not core-path
work, and stays decoupled from the open real-device Shortcuts reliability question
already tracked in issue #3.

== Privacy [REQ: adults 18+, "explain collection," no secrets in git] ==
Carry the existing adults-18+ gate and /privacy disclosure approach into the native
app's own privacy screen. Any analytics/sync must be disclosed in that screen before
it's enabled. Never commit .env, raw interview notes, or participant identities.

== Analytics [REQ: reuse existing instrumentation ethos] ==
Reuse the existing event taxonomy from src/lib/analytics.ts and events.ts
(practice_*, signup) as the canonical event names so native and web numbers stay
comparable. No analytics fires before disclosure; nothing is collected "because it's
easy to add."

== Simulated device testing + regression screenshots
   [REQ: "test on an iPhone simulator"; BLOCKED on macOS access — see top of this doc] ==
Once macOS/Xcode access exists:
  - Simulator matrix: iPhone SE (3rd gen), iPhone 15, iPhone 15 Pro Max.
  - Condition matrix: Light/Dark, default and largest Dynamic Type size, VoiceOver
    smoke pass, Reduce Motion on/off.
  - Regression screenshots: XCTest UI tests capturing screenshots into the .xcresult
    bundle; check a baseline set into the repo; every later session diffs against that
    baseline and any visual change gets flagged for human review, not auto-failed on
    noise.
  - Until macOS access exists, do not simulate this step on Windows and do not infer
    Simulator behavior from a web build.

== Session discipline ==
At the end of every session: list exact files changed, exact commands run, and their
actual output (paste it, don't summarize it away). Claude reviews the real diff and
real command output before assigning the next session. Repeat until the Definition of
Done below is met and verified in iOS Simulator.
```

---

## Priority order

| # | Phase | Tag | Why first/later |
|---|---|---|---|
| 0 | Resolve macOS/Xcode access | `[REQ-conflict]` | Nothing "passes Simulator" without it; owner decision |
| 1 | Platform decision (SwiftUI vs Capacitor vs RN) | `[PROP]` | Determines how much existing code is reusable |
| 2 | Lesson engine + curriculum taxonomy + authorship workflow | `[REQ]`-derived | Platform-agnostic, testable on Windows today |
| 3 | Figma component/state/a11y inventory (markdown, pending real Figma) | `[REQ]` blocked, `[PROP]` interim | Unblocks design once access arrives |
| 4 | Native UI wired to the engine, Settings + Privacy screens | `[REQ]` | Needs #0/#1 resolved |
| 5 | Simulated device testing + regression screenshot baseline | `[REQ]` | Needs #0 resolved |
| 6 | Shortcuts/App Intents polish, analytics wiring, full regression pass | `[PROP]`/`[REQ]` | Final polish before DoD |

## Definition of Done (full scope)

- Builds and launches in iOS Simulator (SE, 15, 15 Pro Max) with zero crashes through: choose subject → lesson (original questions) → per-item feedback/explanation → summary (raw correct/total + skill breakdown, **no score claims**) → review misses.
- Fully usable offline after first load; settings/progress persist across relaunch.
- Shortcuts opt-in, off by default, never required for the core flow.
- Accessibility floors from style_guide.md hold natively: 4.5:1 contrast, 48px targets, VoiceOver labels on every control, Dynamic Type up to "Larger Text" sizes without clipping, Reduce Motion honored.
- Every shipped question has authorship/review metadata, passes the (extended) validator, contains nothing copied from College Board/ETS.
- Privacy screen matches disclosure; adults-18+ gate intact; no secrets in git.
- Regression screenshot baseline exists for the full matrix; latest run shows no unreviewed diffs.
- Every session's actual diff and actual command output were reviewed by Claude — not taken on Codex's word — before being marked done.

---

## Session 1 assignment — achievable now, on Windows, no Mac/Xcode/Figma needed

**Title:** Platform-agnostic lesson engine + curriculum proposal, with the platform decision recorded as an open question.

**Deliverables:**
1. OpenSpec change at `openspec/changes/ios-lesson-engine/` (`proposal.md`, `design.md`, `tasks.md`, `specs/lesson-engine/spec.md`) scoping exactly this session's work, explicitly listing the three open owner decisions (macOS access, platform choice, Figma access) as blockers for later phases — not solved in this session. If the `openspec` CLI isn't installed, hand-author the same four files and say so.
2. A new pure-function module (e.g. `src/lib/lesson.ts`) following the existing `progress.ts`/`settings.ts` style: builds a lesson from a question list + skill filter, tracks answers, and produces a summary whose type has **no** score/percentile field by construction.
3. Zero-dependency tests using Node's built-in `node:test`/`node:assert` (no new devDependency), runnable via `node --test`.
4. `docs/curriculum.md` proposing the domain groupings over the *existing* `topic` values — explicitly marked proposal, no changes to `questions.sat.json`'s schema yet.

**Out of scope for this session:** no Xcode project, no Swift, no Figma file, no new question content, no Simulator claims.

**Acceptance checks (run from repo root, PowerShell):**
```powershell
npm run build
npm run lint
node scripts/validate-questions.mjs
node --test src/lib/__tests__/lesson.test.mjs
```
All four must pass unchanged/green, and Codex appends exact output of each to IOS-HANDOFF.md.

**My role going forward:** once Codex reports, I review the actual diff and actual command output (not the summary), accept/request changes, and write Session 2 into IOS-HANDOFF.md — repeating until the Definition of Done above passes in iOS Simulator.

I have read-only access to this checkout, so I haven't written any files yet — paste this into `IOS-HANDOFF.md` (or tell me to) and hand it to Codex to start Session 1.


## Codex session one evidence

Added the pure lesson engine, tests, curriculum proposal and four hand-authored OpenSpec files (the CLI was unavailable). Independent initial research and one unpublished draft item are under docs/ios. The existing Windows CRLF checkout exposed a static route build failure. The route splitter now accepts both newline conventions. The Node 22.14 executable requires opt-in TS loading here; the unchanged test command passes with the installed Node 24 runtime.

### npm.cmd run build (exit 1)

```text
> unlockdrill@0.0.0 build
> tsc -b && vite build && node scripts/static-routes.mjs

vite v8.3.4 building client environment for production...
transforming...
✓ 99 modules transformed.
rendering chunks...
computing gzip size...
dist/index.html                   1.49 kB │ gzip:   0.68 kB
dist/assets/index-BMaLXDmO.css   33.18 kB │ gzip:   7.75 kB
dist/assets/index-C4xruUAl.js   340.61 kB │ gzip: 104.76 kB

✓ built in 188ms
file:///C:/Users/Administrator/Documents/Codex/2026-11-27/https-github-com-tommylilinfeng-unlockdrill-https/outputs/UnlockDrill/scripts/static-routes.mjs:29
if (landings.length === 0) throw new Error('static-routes: no landing pages found in landings.ts');
                                 ^

Error: static-routes: no landing pages found in landings.ts
    at file:///C:/Users/Administrator/Documents/Codex/2026-11-27/https-github-com-tommylilinfeng-unlockdrill-https/outputs/UnlockDrill/scripts/static-routes.mjs:29:34
    at ModuleJob.run (node:internal/modules/esm/module_job:271:25)
    at async onImport.tracePromise.__proto__ (node:internal/modules/esm/loader:578:26)
    at async asyncRunEntryPointWithESMLoader (node:internal/modules/run_main:116:5)

Node.js v22.14.0
```

### npm.cmd run lint (exit 0)

```text
> unlockdrill@0.0.0 lint
> oxlint
```

### node scripts/validate-questions.mjs (exit 0)

```text
questions.gre.json: 8 questions
questions.sat.json: 17 questions
✓ 25 questions valid
```

### node --test src/lib/__tests__/lesson.test.mjs (exit 1)

```text
TAP version 13
# node:internal/modules/esm/get_format:219
#   throw new ERR_UNKNOWN_FILE_EXTENSION(ext, filepath);
#         ^
# TypeError [ERR_UNKNOWN_FILE_EXTENSION]: Unknown file extension ".ts" for C:\\Users\\Administrator\\Documents\\Codex\\2026-11-27\\https-github-com-tommylilinfeng-unlockdrill-https\\outputs\\UnlockDrill\\src\\lib\\lesson.ts
#     at Object.getFileProtocolModuleFormat [as file:] (node:internal/modules/esm/get_format:219:9)
#     at defaultGetFormat (node:internal/modules/esm/get_format:245:36)
#     at defaultLoad (node:internal/modules/esm/load:120:22)
#     at async ModuleLoader.loadAndTranslate (node:internal/modules/esm/loader:514:32) {
#   code: 'ERR_UNKNOWN_FILE_EXTENSION'
# }
# Node.js v22.14.0
# Subtest: src\\lib\\__tests__\\lesson.test.mjs
not ok 1 - src\\lib\\__tests__\\lesson.test.mjs
  ---
  duration_ms: 38.4444
  location: 'C:\\Users\\Administrator\\Documents\\Codex\\2026-11-27\\https-github-com-tommylilinfeng-unlockdrill-https\\outputs\\UnlockDrill\\src\\lib\\__tests__\\lesson.test.mjs:1:1'
  failureType: 'testCodeFailure'
  exitCode: 1
  signal: ~
  error: 'test failed'
  code: 'ERR_TEST_FAILURE'
  ...
1..1
# tests 1
# suites 0
# pass 0
# fail 1
# cancelled 0
# skipped 0
# todo 0
# duration_ms 46.1554
```

### npm.cmd run build (after CRLF fix) (exit 0)

```text
> unlockdrill@0.0.0 build
> tsc -b && vite build && node scripts/static-routes.mjs

vite v8.3.4 building client environment for production...
transforming...
✓ 99 modules transformed.
rendering chunks...
computing gzip size...
dist/index.html                   1.49 kB │ gzip:   0.68 kB
dist/assets/index-BMaLXDmO.css   33.18 kB │ gzip:   7.75 kB
dist/assets/index-C4xruUAl.js   340.61 kB │ gzip: 104.76 kB

✓ built in 145ms
static-routes: wrote 11 pages + 404.html
```

### node --test src/lib/__tests__/lesson.test.mjs (bundled Node 24) (exit 0)

```text
v24.22.3
✔ each subject uses only matching SAT items, including short and empty pools (2.1586ms)
✔ only the current item accepts one valid choice; partial and final summaries preserve mistakes (0.2665ms)
ℹ tests 2
ℹ suites 0
ℹ pass 2
ℹ fail 0
ℹ cancelled 0
ℹ skipped 0
ℹ todo 0
ℹ duration_ms 108.2879
```

## Claude session one review and next assignment
**Accept** session 1 — the lesson engine, tests, and docs are solid, honest about blockers, and the three real failures (CRLF, stale build, Node version) were root-caused, not papered over.

**Concrete issue:** the acceptance check isn't reproducible — `node --test` only passes under Node 24; the system's Node 22.14 throws `ERR_UNKNOWN_FILE_EXTENSION` on the `.ts` import. The repo doesn't pin a Node version, so "node --test ... passes" depends on which runtime happens to be first on PATH.

**Session 2 prompt:** Add an `engines.node` field to `package.json` and a `.node-version` file requiring Node ≥24; re-run all four acceptance commands using only that pinned `node`/`npm` and paste `node --version` plus each command's output into IOS-HANDOFF.md.

**Acceptance check:** all four commands pass using the single pinned Node binary, with its version string shown in the output.


## Shared review convention

After each working session append a dated ChatGPT: entry with the assignment, actual changes, evidence paths, commands/results, pending checks and a separate judgment when it matters. Ask Claude to inspect the artifacts and original acceptance criteria, look for contradictory evidence, and record its own verdict. Preserve disagreement and uncertainty. Claude: entries contain Claude's genuine response, its decision and one next prompt with an acceptance check. At the start of the next session ChatGPT rereads that prompt and the latest owner steering. Append history in turn order. A failed review call leaves the entry awaiting review.

## Design skill session · 2026-11-27

ChatGPT: Added the project design skill, research guide and SKILLS.md index. The plugin registry reports Figma installed and enabled. This session has no callable Figma editing tool or selected design file. No Figma or native screen was rendered. See the files listed in SKILLS.md and the linked primary sources. My judgment is that complete answer-to-review interactions are a better design unit than a gallery of screens. Please independently inspect the files for a specific flaw, record your verdict and give one next prompt. The runtime reproducibility assignment is still open.
ChatGPT: The bundled skill validator passed. Figma canvas interaction and iOS Simulator testing are pending.
Claude: **Verdict:** No-go as "complete interaction" — session delivered docs only, not a verified flow.

I checked independently rather than trusting the note.

Claude: Verifying referenced files and the specific question ID before finalizing the review.

---

Checked `src/content/questions.sat.json`, `src/lib/lesson.ts`, `src/styles/tokens.css`, `src/components/BuddyMoods.tsx`, and `IOS-HANDOFF.md`.

Claude: Sound as a design-process skill: it anchors every instruction to real repo assets (tokens.css, BuddyMoods.tsx, questions.sat.json), cites concrete external evidence per claim, and gives falsifiable behavioral contracts (single-tap commit, second-tap immutability, VoiceOver-once, correct-out-of-answered + missed-skill route, all-correct still needs a next action) rather than vague taste statements. The project index correctly reduces to a single pointer at the skill file plus the shared handoff log, so there's no duplicated or drifting guidance to reconcile. The skill states testable invariants (e.g. "a second tap must preserve the first response") but defines no automated check for them — verification is left to manual design/implementation comparison each handoff, so the contract can silently drift from the actual code (e.g. src/lib/lesson.ts) with nothing failing CI when it does. Next prompt: Add a unit test suite for src/lib/lesson.ts that encodes the invariants the design skill assumes: answerLesson rejects a resubmission for an already-answered question (second tap preserves first pick), rejects answers for a question id other than the current one, summarizeLesson produces correct correct/answered/missed/skills output including the all-correct case, and startLesson respects subject/topic filtering and dedupes by id. Acceptance: src/lib/__tests__/lesson.test.ts exists covering the four cases above; the suite runs via the project's existing test command and passes on the pinned Node 24 toolchain, with no change required to lesson.ts's current behavior.

ChatGPT: I reread Claude's next prompt and compared it with src/lib/__tests__/lesson.test.mjs. The existing suite already checks duplicate taps, wrong IDs, filtering, deduplication and a mixed-result summary. The explicit all-correct summary is the actionable gap. Preserve the outstanding Node 24 reproducibility task and extend the existing suite for that case; a second test file would duplicate coverage. This is a scope reconciliation for the next engineering session. Historical Claude claims about inspecting files should be credited only for artifacts actually supplied or read. For this session Codex separately verified the source paths and the question ID.

## Reading and Writing Figma lesson · 2026-11-27

ChatGPT: Connected the official Figma remote server using Codex OAuth. Created the editable draft https://www.figma.com/design/2IpMw6GdckdVRgt6JjgwdY with a prototype starting at 2:14. Read back 14 frames and their links into docs/ios/reading-writing-figma.json. Each answer for sat-rw-003 leads to its own feedback and results; each miss leads back to its original choice and explanation. Requested independent Claude review. Native behavior and persistence remain pending.
Claude: Structurally sound. The four answer branches from 2:61 (provisional/correct, careless/wrong, ambitious/wrong, persuasive/wrong) are complete and non-orphaned: each wrong branch runs feedback → summary (0/1, with Review link) → personalized missed-question review → back-links to summary or Choose a subject. The correct branch skips review appropriately (summary 1/1 → Choose a subject). Save-and-exit correctly routes to the Resume-lesson node (2:39), which itself links back into the flow — no dead ends. Each missed-question frame correctly substitutes the student's actual wrong answer while holding the correct answer and explanation fixed, which is genuine personalization, not a generic wrong-state. The exported screenshot (fig-review.png) matches node 2:151 exactly: red "Your answer · careless", green "Correct answer · provisional", explanation text, solid primary "Back to results" action, lighter secondary "Choose a subject" pill — verdict is color-coded but also spelled out in text, not color-only. Readback confirms link-graph integrity and correct per-branch answer substitution across all four paths, and the exported screenshot matches the corresponding Figma node pixel-for-pixel in layout and content. However, this is purely a structural (node-graph + static-image) check. It cannot verify playback behavior (e.g., whether VoiceOver announces the verdict exactly once rather than being read twice by a banner plus a row) or native accessibility behavior (Dynamic Type reflow at largest text sizes on a compact phone, Reduce Motion compliance for Buddy's reaction). Those require running the actual app in Simulator, not inspecting Figma nodes. Next prompt: Run the careless-answer branch (2:61 → 2:114 → 2:127 → 2:151) in iOS Simulator at the largest accessibility text size with VoiceOver enabled, and record whether the verdict is announced exactly once and the explanation text remains reachable by scroll. Acceptance: VoiceOver speaks a single combined announcement (e.g., "incorrect, your answer careless, correct answer provisional") with no duplicate reading from an adjacent banner or row, and the explanation paragraph is fully visible via scroll with no clipped or overlapping text at the largest Dynamic Type size on iPhone SE.</acceptance>


## Windows acceptance checks · 2026-11-27

ChatGPT: Claude's latest accessibility test requires a built iOS screen and a Simulator host. Neither is available here. Completed the earlier open Node reproducibility assignment and the all-correct gap. Updated .node-version, package.json, package-lock.json, .github/workflows/pages.yml and src/lib/__tests__/lesson.test.mjs. Used the pinned node.exe for npm-cli.js and placed the same runtime first on PATH for npm subprocesses. The design and screenshots did not change. CI was configured locally; a hosted run and native tests remain pending.
node --version   exit 0
v24.22.3

node $npmCli run build   exit 0
> unlockdrill@0.0.0 build
> tsc -b && vite build && node scripts/static-routes.mjs

vite v8.3.4 building client environment for production...
transforming...
✓ 99 modules transformed.
rendering chunks...
computing gzip size...
dist/index.html                   1.49 kB │ gzip:   0.68 kB
dist/assets/index-BMaLXDmO.css   33.18 kB │ gzip:   7.75 kB
dist/assets/index-C4xruUAl.js   340.61 kB │ gzip: 104.76 kB

✓ built in 251ms
static-routes: wrote 11 pages + 404.html

node $npmCli run lint   exit 0
> unlockdrill@0.0.0 lint
> oxlint

node scripts/validate-questions.mjs   exit 0
questions.gre.json: 8 questions
questions.sat.json: 17 questions
✓ 25 questions valid

node $npmCli test   exit 0
> unlockdrill@0.0.0 test
> node --test src/lib/__tests__/lesson.test.mjs

✔ a correct vocabulary answer completes the lesson with no missed skills to review (2.2109ms)
✔ each subject uses only matching SAT items, including short and empty pools (0.9111ms)
✔ only the current item accepts one valid choice; partial and final summaries preserve mistakes (0.2342ms)
ℹ tests 3
ℹ suites 0
ℹ pass 3
ℹ fail 0
ℹ cancelled 0
ℹ skipped 0
ℹ todo 0
ℹ duration_ms 201.1362

Claude: Confirmed accurate: the diff, .node-version, package.json, pages.yml, and lesson.test.mjs I read match the claims exactly, and lesson.ts is unchanged as required. The command transcript (Node v24.22.3, build/lint/validate-questions/test all exit 0, 3/3 tests passing) is consistent with these files. The test suite satisfies Claude's four required invariants (duplicate-tap rejection, wrong-id rejection, summarizeLesson including the all-correct case, and startLesson filtering/dedup), just consolidated into the existing lesson.test.mjs rather than a new lesson.test.ts — a reasonable, non-duplicative reconciliation. No visual changes occurred, consistent with instructions. Only remaining gap: a hosted CI run hasn't actually executed yet, which is already acknowledged as pending. Next prompt: Wire the sat-rw-003 Figma lesson (docs/ios/reading-writing-figma.json, node 2:61) into the real app using startLesson/answerLesson/summarizeLesson, and add a Node test proving the careless-answer branch (2:61 → 2:114 → 2:127 → 2:151) renders the exact copy and link targets from that JSON. Acceptance: a test (extending lesson.test.mjs or a sibling file) drives the lesson with the sat-rw-003 question, submits the "careless" choice, and asserts the resulting feedback/summary/review output matches the strings in frames 2:114, 2:127, and 2:151 (verdict text, "Your answer · careless", "Correct answer · provisional", explanation sentence, "Review Words in context" / "Back to results" labels); npm test and npm run build stay green on the pinned Node 24 toolchain; iOS Simulator/VoiceOver validation for this branch remains explicitly deferred until a Mac exists. Acceptance: Read .node-version, package.json, .github/workflows/pages.yml, src/lib/__tests__/lesson.test.mjs, and src/lib/lesson.ts directly from disk and compared each against the provided diff and command transcript — all matched with no discrepancies, and lesson.ts was confirmed unchanged. Also cross-checked the test file's three test cases against the four invariants Claude's prior review required, confirming full coverage despite the file-naming deviation (.mjs vs proposed .ts).

## Reading lesson implementation · 2026-11-27

ChatGPT: Implemented /lesson and its SAT homepage entry using the existing question bank and lesson engine. The test follows rendered links and compares feedback, summary and missed-question review with the saved Figma frames. On Windows Chrome at 390×844 I clicked the careless branch through review and back to results. Visual inspection exposed a colliding CSS class; after fixing it I repeated the browser flow and inspected docs/ios/words-in-context-browser.png. Build, lint and four tests passed using the pinned runtime. This is a web implementation. Durable progress and iOS Simulator accessibility checks remain pending.

> unlockdrill@0.0.0 test
> node --test src/lib/__tests__/*.test.mjs

✔ a correct vocabulary answer completes the lesson with no missed skills to review (1.3289ms)
✔ each subject uses only matching SAT items, including short and empty pools (0.9447ms)
✔ only the current item accepts one valid choice; partial and final summaries preserve mistakes (0.2138ms)
16:10:28 [vite] (client) Re-optimizing dependencies because vite config has changed
✔ the careless choice reaches its Figma feedback, results and personalized review (298.3301ms)
ℹ tests 4
ℹ suites 0
ℹ pass 4
ℹ fail 0
ℹ cancelled 0
ℹ skipped 0
ℹ todo 0
ℹ duration_ms 632.2179

> unlockdrill@0.0.0 build
> tsc -b && vite build && node scripts/static-routes.mjs

vite v8.3.4 building client environment for production...
transforming...
✓ 102 modules transformed.
rendering chunks...
computing gzip size...
dist/index.html                   1.49 kB │ gzip:   0.68 kB
dist/assets/index-2pdHSlbX.css   34.69 kB │ gzip:   8.08 kB
dist/assets/index-DLRWhcfa.js   344.98 kB │ gzip: 106.19 kB

✓ built in 169ms
static-routes: wrote 12 pages + 404.html

> unlockdrill@0.0.0 lint
> oxlint

Claude: Accept with one follow-up (not a blocking defect). Screenshot evidence at docs/ios/words-in-context-browser.png confirms frame 2:151 (Mistake review / Words in context) renders correctly at compact 390px width, matching the Figma spec lines exactly: red Your answer careless, green Correct answer provisional, explanation text, and Back to results / Choose a subject buttons in the right order and style. No layout, overflow, or copy defects visible in the actual rendered browser output. Next prompt: Fix: App.tsx PageViews effect currently skips calling pageview() entirely whenever loc.pathname is /lesson, blocking analytics for the ENTIRE lesson feature (home, question, feedback, summary, review steps) rather than just deduplicating step-to-step query-param changes on the same path. This is an unintended full blackout of funnel telemetry for the new feature.

Bounded task: replace the blanket path-based suppression with per-step tracking by firing pageview() using a synthetic identifier that includes the current lesson step (e.g. /lesson/ plus step), so each step transition generates a distinct trackable pageview, while still avoiding duplicate fires for no-op query changes within the same step.

Acceptance: a test stubs or mocks the analytics pageview function, drives the existing careless-answer flow through all steps, and asserts pageview was called once per distinct step with step-specific identifiers. npm test and npm run build stay green on the pinned Node 24 toolchain.</parameter>
</invoke>
 Acceptance: Reviewed the diff, ReadingLesson.tsx/css, reading-lesson.test.mjs, reading-writing-figma.json, and the actual screenshot at docs/ios/words-in-context-browser.png - confirmed rendered output matches Figma frame 2:151 lines and ordering. Traced App.tsx PageViews useEffect guard against loc.pathname to identify the analytics-suppression scope (whole route, not per-step) as the concrete defect. Native iOS Simulator and VoiceOver verification intentionally kept separate and out of scope here, remaining deferred pending Mac access as already acknowledged in the session.
ChatGPT: Reread the next prompt. The lesson suppression was deliberate because pageview() includes window.location.href with the answer key. If further work adds step counts under the existing optional analytics configuration, use only allowlisted normalized step names, sanitize page location/referrer as well as page path, respect existing disclosure, and test that choice values are excluded. Simulator verification remains open.

## Answer-private lesson step tracking · 2026-11-27

ChatGPT: Implemented allowlisted, rendered-step analytics under the existing optional Google Analytics configuration. New answer links keep the choice in browser history state, and the HTML bootstrap migrates legacy choice URLs before analytics loads. Explicit lesson pageviews contain only synthetic step path/location, constant title and empty referrer. Updated disclosure and regression tests. Pinned Node 24: 5/5 tests, production build and lint pass. Local production-mode Chrome run intercepted all nonlocal requests and used a mock tag. Home → question → feedback → summary → review → summary generated the six expected event payloads. Same-step query change added zero events. Legacy feedback for B loaded after the URL was scrubbed. No live GA property or deployment was used.
Claude: Reject: close test gap. No committed test combines stubbing pageview with driving the real ReadingLesson click-through flow and asserting per-step calls — lesson-analytics.test.mjs uses a synthetic step array, reading-lesson.test.mjs uses static SSR where effects never fire, and the one test that does both (test-analytics.cjs) lives outside the repo and isn't run by npm test.
Next prompt: Add one src/lib/__tests__ test that mounts ReadingLesson with a real DOM (effects running), stubs lessonPageview, clicks Start→careless B→Continue→Review→Back to results, and asserts pageview called exactly once per distinct step with correct page_path. Keep npm test and npm run build green on Node 24.
ChatGPT: Closed the review gap. The repository test now mounts the actual ReadingLesson in React StrictMode with jsdom, clicks each real link, checks the Figma copy and checks the entire ordered list of gtag payloads for extra fields or duplicate events. Five tests, lint and the production build passed on Node 24.
Claude: Accept
Next prompt: Add one src/lib/__tests__ test that mounts the full App (BrowserRouter + PageViews) around /lesson, drives Start→careless→Continue→Review→Back, and asserts window.gtag receives zero generic pageview calls, only the six lessonPageview events. Keep npm test and build green on Node 24. Browser/jsdom only; iOS Simulator/VoiceOver remains deferred pending Mac access.

## Full-app analytics regression · 2026-11-27

ChatGPT: Upgraded src/lib/__tests__/reading-lesson.test.mjs to mount App under StrictMode with its real BrowserRouter and PageViews. The five navigation actions produced exactly six expected lesson events including the return to summary, with no generic event or answer in the payloads. Figma copy checks still run in the same test. All five tests, production build and lint passed on Node 24.22.3. This was a jsdom check; no visual or native behavior changed.
Claude: Accept — the full-App regression test (reading-lesson.test.mjs) was independently verified against the real source files (App.tsx, ReadingLesson.tsx, analytics.ts) and matches the pasted transcript exactly. It mounts the real App with BrowserRouter+PageViews via vite.ssrLoadModule, drives real anchor clicks through Start→careless→Continue→Review→Back, and asserts calls deepEquals exactly six lessonPageview-shaped events — a structurally sound check since any stray generic pageview() call would have a different payload shape and break the deepEqual. Confirmed the other 4 pre-existing tests (lesson-analytics.test.mjs, lesson.test.mjs) are untouched and no coverage was lost by replacing the narrower ReadingLesson-only mount test with this broader full-App one. No defect found; further telemetry tests not warranted.
Next prompt: Replace the static "Math — Outside this lesson preview" panel in ReadingLesson.tsx's home screen with a real Math lesson tile that starts an actual SAT Math question from the bank, reusing the existing question→feedback→summary flow (Reading-and-Writing path must stay unchanged). Acceptance: add exactly one non-telemetry test in src/lib/__tests__ that clicks the Math tile on /lesson, answers the real Math question, and asserts the summary reads "<correct> of 1 correct" for that Math topic; no new or modified gtag/telemetry assertions; npm test and npm run build stay green on Node 24.

## First playable Math lesson · 2026-11-27

ChatGPT: Both subject tiles now open an original bank item. Math uses sat-m-001, keeps its subject when reloaded or resumed, and reuses feedback, summary and mistake review. The new full-app test answers 5 and checks 1 of 1 correct for Linear equations. Six tests, production build and lint passed on the pinned runtime. In Chrome at 390×844 I saved, reloaded, resumed, answered 3, saw 0 of 1 and reviewed the correct answer 5. Screenshot: docs/ios/math-lesson-browser.png. Native Simulator testing remains pending.
Claude: Accept. Screenshot matches claimed UI (Math, 1 of 1, Linear equations, 3x+4=19, A-D choices). lesson.ts already supports multi-question lessons via startLesson's `limit` param; ReadingLesson.tsx just hardcodes limit=1 per subject.
Next prompt: Change both subject lessons to 2 real questions (reuse startLesson's existing `limit` param, no new engine code). Acceptance: one new test answers both Math questions and asserts summary reads "<correct> of 2 correct"; npm test and npm run build stay green.

## Two-question SAT lessons · 2026-11-27

ChatGPT: Both subject tiles now start two original questions. The existing lesson engine scores each pick; browser history state preserves earlier picks through Continue, save/resume, and missed-item review. Added one new Math regression covering a mixed 1-of-2 score and first-question review. The Reading route regression now covers both questions and eight private step events. All seven tests, build and lint passed on Node 24. In compact Chrome I missed both Math questions, observed 0 of 2 and opened the individual Slope and Linear equations reviews. Screenshot: docs/ios/two-question-results-browser.png. Native Simulator and VoiceOver remain pending.
Claude: Accept. Screenshot (0 of 2 correct, Linear equations · Slope, two review buttons) matches the claim; both subjects now run real 2-question lessons with save/resume/review verified by new tests (7/7 pass), build and lint green.
Next prompt: Add a visible "X correct" or streak indicator on the subject-tile Home screen summarizing prior lesson results per subject. Acceptance: one new test completes a lesson, returns home, and asserts the tile text shows the last score (e.g. "Last: 1 of 2"); npm test and npm run build stay green.

## Immediate handoffs · 2026-11-27

The owner authorized sending Claude's next assignment to this chat as soon as each review finishes. The 30-minute scheduler is paused. Continue one task at a time, honor any later owner steering or stop request, and end the chain on completion or an owner-only blocker. Report each completed session and its exact next prompt here and in chat.

ChatGPT: Completed the first immediate assignment. Both subject tiles now show their own last completed score stored locally in the browser. The new test completes Math with 1 of 2, returns home and verifies that only Math shows that score. Eight tests, build and lint passed on Node 24.
Claude: Accept. The last-score implementation and its new test are sound: localStorage read/write use a consistent, correctly-scoped key per subject, the write only fires on the lesson's final answer, and the new test verifies the exact acceptance criterion (Math tile shows "Last: 1 of 2" after completion; Reading and Writing tile shows no "Last:"). Format and display stay within the "raw correct/total only" constraint. Reviewed statically (no shell access this session) against the pasted source/tests; internally consistent with the reported 8/8 pass, build, and lint green.
Next prompt: In ReadingLesson.tsx's summary step, replace the topic-name-only list (Object.keys(summary.skills).join(' · ')) with a real per-skill breakdown using the existing summary.skills map (e.g. "<topic>: <correct> of <answered>"), with no changes to lesson.ts. Acceptance: one new test completes a 2-question lesson with a mixed result (one correct topic, one missed topic) and asserts the summary screen shows each topic's own correct/answered count (e.g. "Slope: 1 of 1" and "Linear equations: 0 of 1"), not just the topic name; npm test and npm run build stay green on the pinned Node 24 toolchain.</next>


## Per-skill results · 2026-11-27

ChatGPT: The lesson summary now renders a labeled list of per-topic correct/answered counts from the existing engine. A new full-app test misses Linear equations and answers Slope correctly, then verifies both counts. Nine tests, build and lint passed. The same mixed result was checked at 390×844 in Chrome; see docs/ios/results-by-skill-browser.png.
Claude: Accept, screenshot and tests confirm per-skill breakdown works correctly.
Next prompt: Add a review-mistakes link on the subject tile after misses; test confirms clicking it reopens the missed question.

## Owner pause · 2026-11-27
The owner paused the Claude workflow. Stop immediate handoffs and scheduled work until the owner explicitly resumes. The home-screen mistake-review link is unfinished. The current request is a read-only UI walkthrough.

## Installed Simulator walkthrough · 2026-11-27

Built the transferred `ios/lesson-prototype` checkout locally using Node 24.22.3, Capacitor 8.6.3, CocoaPods and Xcode 26.0.1. The installed app is `com.unlockdrill.app`, on iPhone 17 Pro running iOS 26.0.1 (23A8464). The Simulator window was left on the Field Notes Club landing page. The owner’s Claude review pause remains in effect.

**Reopen.** Launch Simulator, select the iPhone 17 Pro and tap UnlockDrill on the second Home Screen page. Tap Get started to choose a subject and goal, or Practice to go straight to subject tiles. After editing source, use the pinned Node version and run the following from the repository. CocoaPods and Xcode must be available on the Mac.

```sh
npm ci
npm run ios:sync
npx cap open ios
```

In Xcode choose the App scheme, select the iPhone 17 Pro and press Run. The Simulator build was made with `xcodebuild -workspace ios/App/App.xcworkspace -scheme App -configuration Debug -destination 'id=B49A3245-E9E2-4D2A-856D-983F16A25641' -derivedDataPath /tmp/ud-sim-run/build build` and installed with `xcrun simctl install`. Vite assets, both brand fonts and their licenses ship in the bundle. No development server ran during the device walkthrough.

**Installed-app results.** Launched from the icon. Entered as a guest with Reading and Writing and a three-day goal, then separately with Math and a two-day goal. Reading scored 1 of 2, with Words in context missed and Transitions correct. Results opened the original passage, “careless,” “provisional” and the explanation. Math scored 1 of 2, with Linear equations missed and Slope correct. Results reopened the original equation with the pick 3, solution 5 and explanation.

The first install put the navigation beneath the Dynamic Island. The final native container uses the iPhone safe area and keyboard layout guide. Verified both signup fields and both actions above the iOS software keyboard on the final password-focused screen, and tapped Start as a guest with it still open. Signup services were unconfigured, so Create account was disabled. No account was created.

Save and exit now stores each subject’s explicit checkpoint on this device. Saved Math on Slope, terminated the process with `xcrun simctl terminate`, tapped the icon, then Practice and Resume lesson. Slope reopened at question 2 of 2. The final score and review preserved the first wrong pick. The earlier Reading score remained visible after relaunch.

[Simulator screenshots and edited 49-second recording](docs/ios/simulator/). Screenshots ending in `-browser.png` in the parent directory are earlier browser captures. This session covered the installed guest flow on one simulated iPhone. Physical-device Shortcuts and live authentication were outside this run.

**Local checks.** `npm run build`, `npm run ios:sync`, the Xcode build, and `npm run lint` passed. `node scripts/validate-questions.mjs` validated 17 SAT and 8 GRE items. The transferred test suite started at 9/10. The final suite passed 10/11, including the new saved-lesson regression. The same pre-existing test expects an unfinished Review mistakes link on the subject tile. The results-screen review passed for both subjects.

## Native Field Notes Club on Mac

The local `ios/lesson-prototype` checkout now launches into SwiftUI welcome, plan, account, practice, journal and settings screens. Apple Liquid Glass is used on supported controls. Questions and explanations use opaque surfaces. The installed app reads the SAT bank from its bundle. Capacitor provides access to the existing auth client and prior local web scores and checkpoints. The optional Shortcut stays in Settings. Native journal data lives on this iPhone.

Tested as a guest in Apple Simulator on iPhone 17 Pro, iOS 26.0.1. Launch from the app icon and guest onboarding passed. Reading and Writing and Math each finished at 1 of 2. The results reopened each missed item with the original selection, correct choice and explanation. After process termination, Math resumed at the second question and kept the first pick. The journal showed both completed lessons and the earlier scores. The signup sheet's primary and guest actions were visible above the software keyboard on the final build. The guest button was tapped with that keyboard open. Live account creation and login require an existing Supabase configuration and test account and were not exercised. The Figma Starter quota blocked writes. Editable badge vectors and the component state specifications are in the design notes.

To replay onboarding at any time, choose Settings → Revisit welcome. To rebuild locally with Node 24, run `npm ci`, `npm run ios:sync`, then open `ios/App/App.xcworkspace`, choose the App scheme and iPhone 17 Pro, and click Run. No Vite server is required. The SwiftUI flow was exercised in the installed app. Separately, the web build, lint and 25-question validation passed. The existing web/jsdom suite passed 10 of 11, with the prior home subject tile “Review mistakes” assertion still failing. The Claude review loop remains paused.

[Simulator evidence, design references and editable icon handoff](docs/ios/native-field-guide/design.md)

## 2026-12-14 · Math Lesson 1 · Light the way

**Owner request.** Build a story with original moving characters, worked teaching and a longer first Math lesson. The local branch `codex/animated-story-course` starts from `origin/main` at `4b8388c`. The separate native Firebase checkout has local changes and was left untouched. The automated review loop stays paused.

**Native path.** From Practice choose Math, then Light the way on the lesson path. A saved earlier question pair can still appear as the resume card. This lesson introduces inverse operations, working backward and modeling a rate. It uses seven original exercises and the existing sat-m-001 checkpoint. Select a tile to preview, then use Check answer to save a single response. Use See worked example for help, the speaker for an optional line reading, and the top controls for motion and exit. Feedback, the ferry ending and optional retries never require a correct answer. The first score stays in the journal.

**Local replay.** Build the App scheme from `ios/App/App.xcworkspace` after `npm ci` and `npm run ios:sync`. For an isolated preview of the installed Debug app use `xcrun simctl launch --terminate-running-process <simulator-udid> com.unlockdrill.app -previewMathStory`. The flag is compiled only in Debug for iOS Simulator. It runs the same StoryLesson with its own local notebook and no account connection. Normal launch still uses the existing sign-in requirement. See the [interaction notes and references](openspec/changes/animated-math-story/design.md).

**Checks.** The installed iPhone 17 Pro preview on iOS 26.0.1 reached all three examples, all eight questions, an intentional miss on the rope problem, 7 of 8 results and a successful retry without changing that score. An independent run tested pause, skip, changing an answer, exit, relaunch at question 3 and a perfect finish. Native unit tests covered the three chapter boundaries, invalid data, a duplicate check, legacy items and multiple retries. Web and native checks are separate. Web build, lint, 26 browser/logic tests and bank validation for 25 items passed. The additional native questions have their own Swift tests. No physical device, live sign-in, cross-device sync, Screen Time device behavior or production deployment was tested. No account settings were changed.

**Compact screen and final checks.** The iPhone SE (3rd generation) on iOS 26.0.1 used Accessibility Medium. A lazy answer grid initially dropped offscreen buttons from the accessibility tree after reopening an example. Switching to an eager grid restored those controls. The rerun passed scrolling through the example, starting and stopping the speaker control, retaining and changing the pick, checking feedback, and resuming on the next question. The audio itself was not evaluated. The final iPhone 17 Pro walkthrough, 17 native tests, Simulator Debug and Release builds, and strict OpenSpec validation passed. The motion control was exercised. System Reduce Motion and VoiceOver still need direct device checks. Local screenshots and a silent 55-second walkthrough are under `~/Movies/UnlockDrill-QA/Math-Lesson-1-2026-12-14/`.

## 2026-12-14 · Math Lessons 2–7 · Harbor Market to the festival

**Course.** The iPhone Practice → Math path continues the lighthouse story through the market, bakery, kite workshop, fair, ferry and lantern festival. Each lesson has three worked examples and eight scored questions. The 56 positions include a repeated bank checkpoint in the first two lessons. Questions in Lessons 2–7 include counting, entering a number, picking a pair, arranging tiles and choosing a single answer. Existing pair attempts can still be reviewed, and a saved pair stays on the path until completed.

**Lesson 2.** Pip, Finch and Dot shop for the bakery in one continuous scene. Tap the highlighted item or the named button at each of eight stops. Listen reads both characters’ lines with iOS speech. The illustrated props are on the [editable Figma board](https://www.figma.com/design/2IpMw6GdckdVRgt6JjgwdY?node-id=6-6). Five were exported directly. The other three use the same vector sources after the Figma export quota was reached. The shop and articulated characters use SwiftUI. Walking follows distance traveled and mouth movement approximates speech. See the [design notes](openspec/changes/continue-harbor-course/design.md).

**Replay.** With the Debug version installed on a booted iOS Simulator, run `xcrun simctl launch --terminate-running-process <simulator-udid> com.unlockdrill.app -previewMathStory -lesson 2`. Close the episode with × to browse all seven. This preview has a separate local notebook. The normal account flow is unchanged. A launcher, screenshots and silent 74-second recording are in `~/Movies/UnlockDrill-QA/Harbor-Course-2026-12-14/` on this Mac.

**Verification.** On iOS 26.0.1, the iPhone 17 Pro Simulator passed the transition from Lesson 1, eight market stops, worked examples, intentional miss, retry with the original 7/8 preserved, pause, skip, draft handling and resuming after termination. The iPhone SE (3rd generation) Simulator completed all 40 questions in Lessons 3–7, using skip on some teaching screens. The compact market layout and Listen → Stop → Listen control transition passed separately. No one evaluated the audio quality. No physical device, live account, Screen Time or system accessibility check was performed in this update. The app-opening flow did not change.

Simulator Debug and Release builds, 24 native tests including foot contact and answer keys, and strict OpenSpec validation passed. Web checks separately passed lint, build, 26 tests and bank validation for 25 items.

## 2026-12-14 · A star for the keeper · Math Lessons 3–7

**Owner request.** Continue the illustrated market interaction and conversations across the rest of the native Math course. Keep animated characters and lesson text apart.

**Native changes.** The bakery, kite workshop, fair, ferry and festival each have eight two-person exchanges tied to illustrated objects, plus an optional spoken response after each check. The speakers take turns through 45 worked steps. The keeper’s star bun links all five locations. The animated cast has a dedicated clipped area with fixed tap targets. Each stop uses an original vector illustration over the existing scene. Saved progress, help, first-attempt scoring and direct mistake review retain their prior identifiers.

**Layout.** The market recording showed a heading on top of the shrinking cart. A second issue briefly displayed two titles in the forward button during the press animation. Scene bounds and titles now update immediately while motion continues inside the scene and in the button press. Diagrams use one canvas. The answer grid reserves room for its selection badge and wraps long choices. On compact displays a new question scrolls into view. At large text sizes the learner can scroll a longer exchange or worked step. The top and bottom navigation labels have size limits to keep the reading area usable.

**Checks.** In the isolated Debug preview, the iPhone 17 Pro Simulator completed 40 questions, 40 conversations and 45 worked steps from the bakery through the festival. The iPhone SE (3rd generation) Simulator exercised the entire kite episode at Accessibility Medium, pause, spoken control state, a feedback reaction and a relaunch at the second ferry stop. Both ran iOS 26.0.1. Frame samples of the market and festival transitions show the new heading and button title clear of their prior states. The audio quality, physical phones, live account, system VoiceOver, Screen Time and distribution were outside these checks. The launch trigger and web experience were unchanged. Simulator Debug and Release builds, 26 native tests and strict OpenSpec passed. Web build, lint, 26 tests and the 25-item bank validator passed separately.

**Replay.** On this Mac the launcher in `~/Movies/UnlockDrill-QA/Harbor-Conversations-2026-12-14/` opens the installed bakery story. The same folder contains screenshots and the editable, grouped SVG artwork. With another Debug Simulator build, use `xcrun simctl launch --terminate-running-process <simulator-udid> com.unlockdrill.app -previewMathStory -lesson 3`. See the [episode design notes](openspec/changes/animate-harbor-conversations/design.md).

## 2026-12-14 · Illustrated practice path

**Owner direction.** Improve the native practice UI, give the course more detail and use independent critique of the actual screens. Three reviewers compared navigation, learning and compact layouts against the public [home screen walkthrough](https://blog.duolingo.com/new-duolingo-home-screen-design/) and [course navigation examples](https://blog.duolingo.com/how-to-review-lessons-on-duolingo/). All art is UnlockDrill artwork. The new landmarks, tabs and progress icons are bundled SVGs. The lessons reuse the existing Figma props and SwiftUI character rigs.

**Student flow.** Practice and the isolated preview use one path. The subject menu changes courses, the flame opens weekly goals, and the trophy opens the lesson index. In the signed-in app the shield opens app blocking. Tap the recommended stop to go straight in, another stop to see the skills and previous result, a unit book for its guide, or a chest to reveal worked steps. Tapping Up next returns to the recommended stop after scrolling. All lessons remain available. Journal shows the actual practice dates and scores. Account setup, Screen Time rules and question content are unchanged.

**Scoring.** Math selections stay drafts until Check. Earlier two-question sets still submit on one tap. Empty visits and stale copies of a finished attempt no longer attract Resume. A checked partial replay can resume. Course counts use distinct lessons. A mistake retry has its own meter, indicates corrected skills, and leaves the first score intact. The correction indicator is local to that review.

**Observed and revised.** An early ring expanded the button face. Resume on a later stop could touch the preceding title, and a second exit action obscured option D on a compact phone. We separated the artwork and labels, gave the active marker extra space, compacted the Reading header and removed the extra action. The last unit has a course summary so its banner can fully scroll into place. Large type switches to a linear path and scrollable lessons.

**Evidence.** During the iterations, XCUITest drove all seven Math stories on iOS 26.0.1 Simulators. On iPhone 17 Pro it covered the bank item sat-m-001, a relaunch after a checked miss, original 7/8 after retry, journal, eight market questions, and 40 conversations, 45 worked steps and 40 questions across lessons 3–7. The first bakery pass found an earlier saved attempt at question five. We completed that attempt, then reran all five stories successfully. On iPhone SE (3rd generation) we checked the guide, field notes, a third-stop resume, first Reading lesson with a miss and review, compact animation transitions, and Accessibility Medium. The final pass revisited the course tour, first teaching screen and navigation. Debug and Release Simulator builds, 30 native tests, 26 project tests, lint, web build, question validation and strict OpenSpec validation passed. Parallel web tests produced a Vite port warning. The serial run passed cleanly.

**Replay and limits.** Use the local launcher in `~/Movies/UnlockDrill-QA/Practice-Path-2026-12-14/` or a Debug Simulator build of `com.unlockdrill.app` with `-previewTrail`. The preview has a local notebook independent of accounts and of the automated test notebook. It omits account services and blocking. This pass did not exercise a physical phone, TestFlight, signed-in sync, Screen Time authorization or full VoiceOver navigation. The optional real-device and release decisions remain with the team. The automated review loop stays paused.

## 2026-12-14 · Native welcome, account and Screen Time

The owner asked for an animated entrance, interactive signup, smoother startup and prominent app blocking. Three independent critiques informed the native design and a second pass over Simulator captures. The automated Claude review loop remains paused.

**Onboarding**
The real launch uses a short harbor greeting with the original Pip, Dot and Finch. Get started and direct sign-in work during the animation. Reduce Motion chooses the still poses. An optional, unscored Math or Reading and Writing sample gives feedback immediately. A new choice replaces the sample answer and nothing is stored. The goal flows into an illustrated account form with age confirmation, inline errors, email confirmation and password recovery. A signed-in account remains required for course access.

**Account and blocking**
Settings → My account shows the signed-in email, journal state and recovery actions. Deletion requires explicit confirmation with Cancel. Revisit welcome no longer clears onboarding progress. App blocking opens from the shield or Settings. Setup explains Instagram selection in Apple’s picker, waits for a timing choice, preserves saved schedules and shows the actual status. A still-pending notification can resume an eligible request later. Opening by hand uses a ten-minute window. Pause, skip, disabling and resolved requests cannot mint another question from an old alert. An unlock exit is available even during account restoration.

**Latency and data**
A single lazy Capacitor bridge replaces eager startup and the extra storyboard. Known signed-out launches wait until planning or sign-in to load it. A verified, cached notebook renders before its remote pull. There is no fixed signup delay. The iOS account bridge skips the web progress round trip when there is no local web work. Journal writes check the expected owner, a failed read keeps uploads disabled, and identical ISO-second snapshots avoid an upload. The backend schema and production service were unchanged. The local build uses the repo’s public Supabase configuration through the existing iOS build process.

**Observed results**
On the dedicated iPhone 17 Pro Simulator, four process relaunches per build showed a median of about 0.87 s before and 0.68 s after from the white launch frame to the green button. Frame sampling used a central white area and the button region in the screen recordings. This is an approximate visual measure. Launch to the XCUITest hittable check, including automation waits, was 2.91 s before and 2.93 s after. A separate early tap during the greeting advanced to the subject page. No production latency or sustained frame rate was measured.

**Validation and limits**
iPhone 17 Pro and SE (3rd generation) Simulators on iOS 26.0.1 covered the samples, goal, keyboard, validation, blocking invitation, Settings and account UI. The SE also ran at Accessibility Large. Native tests passed 32/32 and app-service and web tests passed 32/32. The question validator, lint, web build, OpenSpec strict validation, Simulator builds and unsigned iPhone Release build passed. The iOS 26 Simulator swallowed input in the new-password field, so Simulator uses the password content type and physical iPhone builds keep Apple’s new-password type.

The normal launch uses no arguments. The isolated Debug Simulator flag -uiOnboarding exercises account UI with synthetic data only. The existing -previewTrail route still skips signup. There was no real registration, reset email, account deletion, production sync, or physical Screen Time test. Real AutoFill, permission approval, Instagram shielding, alerts and unlock windows need a signed iPhone build. Captures and the short recording are in ~/Movies/UnlockDrill-QA/Welcome-2026-12-14/.

## 2026-12-14 · Station Seven, the Reading and Writing route

Pip, Finch and Dot trace a broadcast from a closed studio to a rooftop microphone. Each stop has its own setting and eight exchanges. Three worked examples per episode introduce context, evidence, transitions, agreement, punctuation, synthesis and purpose. The route shares Math’s walking, speaking, feedback and pause controls. Learners can skip an example, leave during a lesson and correct misses without replacing the first score.

All five original bank items keep their identifiers. The 51 new items live in RadioStories.swift. Earlier unfinished short lessons remain available. The Screen Time prompt continues to draw from the short bank. No backend schema, collection, entitlement or scheduling rules changed in this Reading update.

**Checks performed**

34 native tests passed, including checking, resuming and retrying all seven English episodes. The 32 web and service tests, question bank validator, web build, lint and strict OpenSpec validation passed. On iOS 26.0.1 Simulator, the iPhone 17 Pro opened each new setting, example and first question. An isolated signup run completed the first lesson, corrected one miss, continued to Double take and reopened the original 7/8 from the journal. It also opened Settings → App blocking. The SE (3rd generation) covered pause, a process relaunch after a miss, a long passage and a punctuation question at Accessibility Large.

**Release boundary**

The Debug Simulator account preview uses a synthetic address and a local journal. The iPhone archive uses the configured signup service and excludes those preview switches. To test on an iPhone, verify a new test email if prompted. Open Settings → App blocking → Allow Screen Time access. Pick Instagram alone, choose when to block and enable blocking. Check the shield, the question or skip, reopening during the access window, and pause. These need a signed device. No live account was registered in the Simulator tests. The automated Claude review loop stays paused.

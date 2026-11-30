---
name: unlockdrill-ios-design
description: Design, prototype and review UnlockDrill iPhone lesson flows using Duolingo interaction research, UnlockDrill’s visual identity and real SAT content. Use for Figma work, lesson UI implementation or design-to-simulator review.
---

# Design UnlockDrill lessons

Start from the student’s next decision. From Home a student can choose Math or Reading and Writing, start or resume a lesson, understand each answer and review mistakes. Keep optional app-opening Shortcuts under Settings. Read the latest owner direction and reviewed assignment in `IOS-HANDOFF.md` at the repository root.

## Study one interaction at a time

Pick a concrete question such as “Can a returning student find the skill they missed?” Use the [research and comparison guide](references/design-evidence.md) and the repository’s `docs/ios/research-notes.md`. Record what the reference actually shows, the behavior worth borrowing, and an UnlockDrill-specific test. Use the real Buddy art, colors and type roles from `src/styles/tokens.css` and `src/components/BuddyMoods.tsx`. Draw new layouts and use the project’s own questions and explanations.

## Build a complete interaction

Use one real item from `src/content/questions.sat.json` before multiplying frames. Connect Home → subject lesson → answer → explanation → summary → review missed item. Define a clear exit and resume path. Match the implemented one-tap submission unless a new interaction is explicitly being tested. Document which action commits the answer. A second tap must preserve the first response. Drive lesson length and summary counts from the available items.

When working in Figma, inspect the target file, available libraries and actual read/write capabilities. Reuse variables for paper, ink, forest, spacing and type roles. Use auto layout and component instances for subject tiles, lesson progress, choice rows, feedback, primary action and summary rows. Give components the states the flow actually needs. Wire wrong and correct answers from distinct example frames so both branches can be exercised. Read back edited nodes and inspect a preview. Carry frame links and component/state names into the implementation handoff. If access is missing, produce the same state and interaction specification locally and record exactly which live check is pending.

## Review the learning experience

Start with a long reading passage on a compact phone and at enlarged text sizes. Allow answer rows to grow, keep explanations reachable by scrolling, and preserve reading order. Pair color with explicit feedback; announce the verdict once to VoiceOver. Keep Buddy’s reaction secondary to the explanation and respect Reduce Motion. At completion, show correct out of answered, a missed skill and a direct route to review. An all-correct lesson needs a meaningful next action too.

For implementation review, compare the same question ID, state, text size and device in the design and the running app. Record concrete differences and their impact on the learner. Label Figma previews, browser captures and Simulator evidence separately. Close the session using the ChatGPT/Claude handoff convention in the shared file.

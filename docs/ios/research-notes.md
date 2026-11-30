# UnlockDrill iOS research notes

## What to study on screen

Duolingo’s published [lesson review walkthrough](https://blog.duolingo.com/how-to-review-lessons-on-duolingo/) shows a tappable current unit and a section menu that distinguishes completed and upcoming content. For UnlockDrill, test whether a returning student can identify the next lesson in their chosen SAT subject and reopen a completed lesson with one hand.

Capture these pairs for internal review. Record the URL or app version, capture date, device, text size, state and the single interaction being studied. Keep third-party reference captures outside production assets. Use original UnlockDrill screens for regression baselines.

1. Home before and after choosing a subject. Annotate how the selected subject and next lesson are signaled.
2. An unanswered lesson and the same screen with an answer selected. Note how focus moves, when an answer becomes final and where the thumb rests.
3. Correct and incorrect submissions. Check whether the learner can read the explanation and identify the next action without relying on color.
4. A short Math question and the longest Reading and Writing passage. Track what scrolls, what remains reachable and whether larger text hides an answer.
5. Lesson completion and mistake review. Mark the path back to the missed skill and the route to switch subjects.
6. Mid-lesson exit and cold relaunch. Record which question, choice and progress return. Capture optional Shortcut setup separately from first launch.

## Writing questions from a skill

Use the [Digital SAT assessment framework](https://satsuite.collegeboard.org/media/pdf/assessment-framework-for-digital-sat-suite.pdf) to select a skill. Write a fresh scenario, passage, values, distractors and explanation from a blank page. For example, assign the objective “interpret slope as a rate” and ask an author to invent a measurement and dataset. A second reviewer should solve the item without its answer key, explain each distractor and flag ambiguity. Record author/source, date, reviewer, result and revision against the stable item ID. For externally sourced passages or graphics, record the license and the evidence permitting the intended distribution before release.

College Board’s [permissions instructions](https://privacy.collegeboard.org/copyright-trademark/request-instructions) explicitly address commercial test prep and official SAT materials. Treat the official question bank, prep books, explanations and screenshots as excluded from production content. The distinction between teaching a skill and copying its expression is described in [Copyright Office Circular 33](https://www.copyright.gov/circs/circ33.pdf). A passing JSON validator verifies structure and cannot establish authorship, permission or instructional accuracy.

## First curriculum finding

The shipped Reading and Writing bank has five items. Two cover agreement, one punctuation, one vocabulary in context and one transitions. None currently asks students to interpret evidence or draw an inference from a passage. Add reviewed Information and Ideas items before presenting a balanced four-domain Reading and Writing path. Keep lesson results in units learners actually earned, such as questions correct and skills practiced.

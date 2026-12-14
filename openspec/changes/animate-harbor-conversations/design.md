## Evidence and intent
The [grocery interaction studied for the first two episodes](https://blog.duolingo.com/adventures/) pairs an object with dialogue and a decision. The shop already implements this pattern. Test whether a learner can identify the speaking character, tap the indicated object, then read the associated explanation even while the illustration moves. No claim about learning outcomes is implied.

## Native behavior
Keep the current notebook format. Checked picks decide the stop on entry. Each new exchange uses two distinct speakers and an answer-specific takeaway. The example at the start of each chapter uses that stop’s two teachers even when revisited for help. An optional spoken exchange, highlighted bubble and speaking pose share the same speaker. Jump directly to questions on retry.

## Layout
SwiftUI can position siblings at their destination while an illustration is still interpolating its previous height. Set the new bounds in one update and clip the canvas. Keep character, prop and weather motion inside this area. Give text natural height, scroll long content and reserve space for controls. Use static states for reduced motion.

## Art and story
Each new target has a dedicated, editable 96-point SVG in the native asset catalog. The files are named HarborProp followed by the lesson number, an underscore and the one-based stop. Their shapes share the palette of [the original market art](https://www.figma.com/design/2IpMw6GdckdVRgt6JjgwdY?node-id=6-6). The same bun, crate and lantern drawings also appear in the counting controls. Each chapter uses its existing background painting. A chevron, speaker marks, expressions, and a ring at the speaker’s feet draw attention without putting type on the scenery. The off-center star on a bun returns as the banner patch, a fair souvenir and a map clue before delivery at the festival.

## Regression evidence
Review the switch from the apple stand to Produce aisle. Previously the heading overlapped the cart while the outgoing picture shrank. Review the second teaching step as well. The old forward label could still be visible underneath its replacement while the button rose from a press. Constrain the text transaction inside the button and allow only the physical press to move. The compact Simulator recording shows distinct titles at the boundaries. Enlarged text can scroll within the fixed navigation and action areas. On compact screens the question moves into view and a spoken reply scrolls into view as its turn starts.

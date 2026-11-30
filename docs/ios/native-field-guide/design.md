# UnlockDrill on iPhone

Apple recommends learning through interaction and keeping onboarding short. Subject and pace are the first choices. Guest entry is available without an account. Returning launches open the practice home. [Apple onboarding](https://developer.apple.com/design/human-interface-guidelines/onboarding)

Apple uses Liquid Glass for navigation and functional controls. The app uses system glass on the main action and tab bar. Passage text and answer choices have opaque surfaces. [Apple materials](https://developer.apple.com/design/human-interface-guidelines/materials) · [SwiftUI glass buttons](https://developer.apple.com/documentation/swiftui/primitivebuttonstyle/glassprominent)

Duolingo’s published review flow lets learners identify their current unit and revisit prior material. UnlockDrill applies this to a selected SAT subject, a short lesson with visible progress, and a journal of completed work. Pip, Finch and Dot come from the project’s Field Notes artwork. Brief character movement accompanies selection and feedback. [Duolingo lesson review](https://blog.duolingo.com/how-to-review-lessons-on-duolingo/) · [Duolingo practice hub](https://blog.duolingo.com/guide-to-duolingo-practice-hub/)

## Components and interaction states

| Component | Resting and alternate states | Behavior |
| --- | --- | --- |
| Native entry | Welcome, subject, weekly pace, field pass | Get started enters the plan. Back keeps the selection. Settings can revisit welcome without deleting the journal. |
| Account sheet | Create account, sign in, editing, connecting, unavailable, confirmation required | The email keyboard advances to the secure password field. The scrollable form keeps both actions above the software keyboard. Unconfigured accounts show a notice and allow guest practice. |
| Subject badge | Open book in mint, set square in gold | Use the same mark in the subject selector, lesson card and journal. The 64 × 64 source vectors are linked below. |
| Lesson path | Available, current, in progress, completed | Tap a stop to practice. The main glass button starts, resumes or repeats its lesson. Subject switching preserves separate checkpoints. |
| Choice and feedback | Unanswered, correct, missed | A single tap commits the pick. The next view shows the verdict in words, the original pick and an explanation. Continue advances after either verdict. |
| Results and journal | All correct, mixed results, empty journal, completed lessons | Results group responses by skill. Each missed item opens its original question, answer and solution. Done returns to the path. Journal reopens completed results. |
| Character motion | Entry, reaction, reduced motion | Pip waves twice, with a 160 ms outward and 180 ms return movement. A brief spring brings the guides into place. Reduce Motion uses the resting pose. Reduce Transparency uses bordered buttons. |

The two stamp SVGs are the editable artwork used by Xcode. Drag either into an editable Figma Design file to continue working on its paths. The Figma connector reached its Starter quota and the browser presented a signed-out viewer. Upload, component creation and visual readback in the live file remain pending. [Reading stamp](../../../ios/App/App/Assets.xcassets/ReadingStamp.imageset/ReadingStamp.svg) · [Math stamp](../../../ios/App/App/Assets.xcassets/MathStamp.imageset/MathStamp.svg)

## Simulator evidence

iPhone 17 Pro, iOS 26.0.1, Xcode 26.0.1. The images and video in this folder came from the installed app. The two-part recording shows a launch from the Home Screen and a resumed Math lesson through mistake review, at 1.5× speed. [Recording](walkthrough.mp4) · [Welcome](welcome.png) · [Practice](home.png) · [Signup](signup.png) · [Signup with keyboard](signup-keyboard.png) · [Reading question](reading-question.png) · [Reading review](reading-review.png) · [Math results](math-results.png) · [Math review](math-review.png) · [Journal](journal.png)

The first home iteration gave way to a curved lesson path and a translucent primary lesson button. On the first keyboard pass the bottom actions scrolled out of view. On the final build the footer sits above the software keyboard, and Continue as a guest was tapped with the password field focused.

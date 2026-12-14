## ADDED Requirements

### Requirement: Practice route
The app SHALL show the learner’s lessons in order, with subject selection, progress, unit information, and a start or resume action. Unfinished lessons must stay individually accessible.

#### Scenario: Explore the route
- **WHEN** a learner selects Math
- **THEN** seven stories are grouped by their part of the journey, the route marks a recommended lesson and the unit guide shows real skills.
- **WHEN** the learner taps another stop or opens a field note
- **THEN** lesson-specific content and a way back to the path are available without gating practice.

#### Scenario: Saved activity
- **WHEN** someone leaves before answering or opens an old result
- **THEN** the activity does not steal the next recommendation.
- **WHEN** the learner has checked some answers
- **THEN** the map offers to resume at the next unanswered question, and completed lessons have results and replay actions.

### Requirement: Visible feedback
The app SHALL prioritize the learner’s current task in practice, feedback and review.

#### Scenario: Review a mistake
- **WHEN** a learner retries a missed question
- **THEN** progress reflects the missed set and the recorded first score remains unchanged.

#### Scenario: Compact reading and exits
- **WHEN** a learner uses large text or reduced motion
- **THEN** controls and essential copy remain reachable, no action requires motion, and explanations and results can be read by scrolling.
- **WHEN** a question opens from another app
- **THEN** the existing prompt eligibility, pause, skip, repeated-opening and error exits are preserved.

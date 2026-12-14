## ADDED Requirements

### Requirement: Conversations and targets across the harbor
Each lesson from 3 through 7 SHALL have eight illustrated conversation stops, optional spoken turns, and a response to each check.

#### Scenario: Follow the group
- **WHEN** a learner opens a stop
- **THEN** two named characters speak in turn and the illustration or equivalent named action leads to the associated worked example or question.
- **WHEN** a learner checks an answer
- **THEN** the explanation and a character response advance the story regardless of correctness.

#### Scenario: Continue after leaving
- **WHEN** a learner returns after checking an answer
- **THEN** the next unchecked conversation opens, while a results retry goes to the missed question and preserves the initial score.

### Requirement: Stable reading area
Math practice SHALL keep motion within its allocated bounds and text readable during scene changes.

#### Scenario: Move to practice
- **WHEN** the illustration changes height or an answer changes
- **THEN** no moving illustration or former answer covers the new text, including at compact widths and larger text sizes.
- **WHEN** motion is paused or reduced
- **THEN** the actions and conversation remain available.

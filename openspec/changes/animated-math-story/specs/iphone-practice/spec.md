## ADDED Requirements

### Requirement: Guided first Math lesson
The iPhone Math trail SHALL open a story lesson that teaches balancing, two-step solving and modeling, with worked examples and eight questions.

#### Scenario: Learn or skip
- **WHEN** the learner reaches a new chapter
- **THEN** the learner can step through a worked example or skip to practice and revisit the example.

#### Scenario: Answer and retry
- **WHEN** a learner changes a selection and checks an answer
- **THEN** the app records only the checked answer, explains it, and lets the learner advance regardless of correctness.
- **WHEN** the lesson ends with a missed question
- **THEN** the learner can review the original pick and retry without changing the recorded result.

### Requirement: Optional accessible story
The app SHALL let learners pause movement and leave or resume the lesson, without changing app-opening prompts.

#### Scenario: Save and reopen
- **WHEN** the learner leaves and reopens practice after a check
- **THEN** the next unanswered item is available with the earlier picks preserved, including across process restarts.

#### Scenario: Motion and interruption
- **WHEN** Reduce Motion is enabled or story movement is paused
- **THEN** all instruction, feedback and navigation remain available without animation.
- **WHEN** the lesson data is missing or the learner needs to leave
- **THEN** an exit is available.

#### Scenario: App opening
- **WHEN** an eligible chosen app is opened repeatedly
- **THEN** existing prompt eligibility, pause, skip and frequency rules apply without triggering a story.

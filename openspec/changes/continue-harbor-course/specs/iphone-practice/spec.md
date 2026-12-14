## ADDED Requirements

### Requirement: Story across the Math trail
The iPhone app SHALL provide seven sequential but independently selectable Math stories, with three worked examples and eight scored questions each.

#### Scenario: Follow the ferry
- **WHEN** a learner finishes the lighthouse story
- **THEN** the next lesson begins with a task in the market and proceeds toward the festival.
- **WHEN** a learner selects any subsequent Math stop
- **THEN** lesson-specific teaching, scenery, challenges, results and review are available.

#### Scenario: Explore the shop
- **WHEN** a learner taps the indicated object or the equivalent named action
- **THEN** the character approaches that station, and the associated teaching or question appears without a blocking wait.
- **WHEN** a learner continues after a check
- **THEN** the story advances in the same shop, even on a miss, until checkout.

### Requirement: Accessible play and continuity
The app SHALL support editable answers in five formats, skip, pause, safe exit, saved progress and first-attempt review.

#### Scenario: Check and retry
- **WHEN** an answer is incomplete
- **THEN** Check stays disabled and the learner can revisit the example.
- **WHEN** the learner checks a complete answer
- **THEN** one response is recorded, the explanation appears, and retrying preserves the original score.

#### Scenario: Exit or resume
- **WHEN** a lesson is interrupted or an earlier pair was already in progress
- **THEN** its checkpoint can be resumed, including after relaunch.
- **WHEN** an item is unavailable
- **THEN** the learner can return to the trail.

#### Scenario: Motion and optional practice
- **WHEN** the crew walks
- **THEN** the planted foot stays anchored relative to the floor during stance and the opposite leg swings.
- **WHEN** movement is paused or Reduce Motion is enabled
- **THEN** every interaction remains reachable without movement.
- **WHEN** a selected app is opened repeatedly
- **THEN** existing prompt eligibility, pause, skip, frequency limits and safe exits are unchanged.

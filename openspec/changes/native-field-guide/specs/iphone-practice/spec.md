## ADDED Requirements

### Requirement: Native guest and account entry
The app SHALL offer subject and goal choices, guest practice and account entry in native controls. Returning learners SHALL reach their saved home directly.

#### Scenario: Guest and unavailable account service
- **WHEN** signup is unavailable
- **THEN** disclose that state and keep the native guest path usable after the adult eligibility confirmation.

### Requirement: Subject practice and journal
The app SHALL show a current lesson, track each answer once, support save and exit, and display original feedback and per-skill results.

#### Scenario: Return to a missed item
- **WHEN** a learner finishes a mixed-result lesson
- **THEN** the results and journal can reopen the original mistake with its solution.

#### Scenario: Relaunch and accessibility
- **WHEN** a learner relaunches after saving a lesson
- **THEN** the chosen subject, goal and current question are recoverable.
- **WHEN** Reduce Motion is on
- **THEN** controls and verdicts remain usable without character animation.

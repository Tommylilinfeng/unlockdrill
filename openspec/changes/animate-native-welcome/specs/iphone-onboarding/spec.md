## ADDED Requirements

### Requirement: Native entry
UnlockDrill SHALL welcome new learners with skippable motion and let them choose a subject and goal before account creation. Returning learners SHALL have a direct sign-in route.

#### Scenario: First use
- **WHEN** the welcome scene arrives
- **THEN** controls work during motion, and the subject and weekly plan are visible before submitting the form.

#### Scenario: Account access
- **WHEN** a learner enters invalid details or the account service fails
- **THEN** the first error is reachable with keyboard or assistive technology, and no account is assumed.
- **WHEN** sign-in succeeds
- **THEN** a returning learner can resume a saved plan and a new learner can optionally configure blocking.

### Requirement: User-controlled blocking
Settings SHALL expose account, practice plan, and Screen Time controls.

#### Scenario: App choices
- **WHEN** a learner considers blocking
- **THEN** they can decline, or choose apps and timing explicitly. Opening an unselected app must remain unaffected.
- **WHEN** a request is pending during startup
- **THEN** there is a safe skip path without waiting for cloud sync.

### Requirement: Responsive restoration
The app SHALL keep the first visible UI independent of remote journal work.

#### Scenario: Slow or stale connection
- **WHEN** loading fails, a session changes, or a queued write becomes stale
- **THEN** local journal data stays available to its owner and a failed read or changed identity cannot cause a cross-account write.

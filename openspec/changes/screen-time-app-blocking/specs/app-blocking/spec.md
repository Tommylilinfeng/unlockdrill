## ADDED Requirements

### Requirement: Student-chosen app blocking
The app SHALL block only the apps, categories or websites the student picks with Apple's picker, and only after the student grants Screen Time access and turns blocking on. Practice SHALL work without Screen Time or notification permission.

#### Scenario: Permission declined
- **WHEN** the student declines Screen Time access
- **THEN** explain that blocking stays off and keep lessons usable.

#### Scenario: Nothing picked
- **WHEN** no apps are picked
- **THEN** the blocking toggle is disabled and nothing is shielded.

### Requirement: One question per unlock, correct answer not required
Opening a blocked app SHALL show a shield that offers one question. Any answer, or a skip, SHALL open the chosen apps for the student's window (15, 30 or 60 minutes). "Not now" SHALL keep them blocked.

#### Scenario: Answer from the shield
- **WHEN** the student taps "Get my question" and then the notification or the app icon within 10 minutes
- **THEN** UnlockDrill opens to one question, shows feedback and the explanation, records it in the journal, and opens the apps for the window.

#### Scenario: Skip
- **WHEN** the student taps "Skip and open my apps"
- **THEN** the apps open for the same window without an answer.

#### Scenario: Repeated opening
- **WHEN** the student opens a blocked app again during an unlock window
- **THEN** no shield appears until the window ends, and repeated shield taps replace one notification instead of stacking.

### Requirement: Pause and turn off
Settings SHALL offer pause for 1 hour, pause for 4 hours, resume now, and turning blocking off. Each SHALL take effect immediately.

#### Scenario: Pause ends
- **WHEN** a pause or unlock window ends while UnlockDrill is closed
- **THEN** the monitor extension shields the chosen apps again.

### Requirement: Safe exit on errors
Failures SHALL leave the student able to use their phone.

#### Scenario: Questions fail to load
- **WHEN** the question bank is unavailable
- **THEN** say so and offer to open the apps.

#### Scenario: Schedule cannot start
- **WHEN** the system refuses the re-block schedule
- **THEN** the apps stay open and blocking returns the next time UnlockDrill opens.

### Requirement: Account deletion in the app
A signed-in student SHALL be able to delete their account from Settings, after confirmation, removing the account, its saved progress, and waitlist rows with the same email.

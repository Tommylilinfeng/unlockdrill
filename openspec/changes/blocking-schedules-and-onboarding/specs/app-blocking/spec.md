## MODIFIED Requirements

### Requirement: One question per unlock, correct answer not required
Opening a blocked app SHALL show a shield that offers the student's chosen number of questions (1, 2 or 3). Any answer, or a skip, SHALL open the chosen apps for the student's window (15 to 120 minutes). "Not now" SHALL keep them blocked.

#### Scenario: Tap the notification
- **WHEN** the student taps "Send my question" on the shield and then taps the notification, at any time later, with UnlockDrill closed, suspended or open
- **THEN** UnlockDrill opens to the question over whatever screen was showing.

#### Scenario: Open the app instead
- **WHEN** the student taps the shield button and opens UnlockDrill from the Home Screen within 10 minutes
- **THEN** UnlockDrill opens to the question.

#### Scenario: More than one question
- **WHEN** questions per unlock is 2 and the student answers the first
- **THEN** feedback shows with "Next question" and "Skip and open my apps"; after the second, "Open my apps".

#### Scenario: Notifications off
- **WHEN** notifications are not allowed
- **THEN** the shield says to open UnlockDrill, and Settings › App blocking offers to turn notifications on.

### Requirement: Pause and turn off
Settings SHALL offer pause for 1 hour, pause for 4 hours, pause until a chosen time (15 minutes to 7 days), resume now, and turning blocking off. Each SHALL take effect immediately.

#### Scenario: Pause ends
- **WHEN** a pause or unlock window ends while UnlockDrill is closed
- **THEN** the monitor extension shields the chosen apps again if it's a block time.

## ADDED Requirements

### Requirement: Block times
The student SHALL be able to block all the time or only during repeating block times with a name, days, a start and an end. A block time SHALL be at least 15 minutes, MAY run overnight, and SHALL be editable, switchable off and deletable. Up to 8 are allowed.

#### Scenario: Inside a block time
- **WHEN** blocking is on a schedule and the current time is inside an active block time on a chosen day
- **THEN** the chosen apps are shielded.

#### Scenario: Outside every block time
- **WHEN** the current time is outside all active block times
- **THEN** the chosen apps open normally and the status line says when blocking starts next.

#### Scenario: Overnight block time
- **WHEN** a Monday block time runs 10:00 PM to 7:00 AM
- **THEN** apps are shielded from Monday 10:00 PM until Tuesday 7:00 AM, and not on Tuesday night unless Tuesday is chosen.

#### Scenario: Too short
- **WHEN** a block time is under 15 minutes or has no days
- **THEN** Save is disabled and the editor says why.

### Requirement: Blocking invite after account creation
Right after an account is created or an existing account finishes setup, the app SHALL offer blocking setup unless blocking is already on. "Not now" SHALL be visible on every step and SHALL go straight to the trail.

#### Scenario: New account
- **WHEN** the student creates an account
- **THEN** a success haptic plays, the button shows "Account created", and the blocking invite appears with an "Account created" badge.

#### Scenario: Screen Time declined
- **WHEN** the student declines Screen Time access
- **THEN** the invite explains blocking stays off and still offers "Not now".

#### Scenario: Blocking turned on
- **WHEN** the student picks apps and a time option and taps "Turn on blocking"
- **THEN** notification permission is requested, blocking turns on, and a confirmation shows the current status with "Open my trail".

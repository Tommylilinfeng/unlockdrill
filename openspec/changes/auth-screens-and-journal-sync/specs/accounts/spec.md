## ADDED Requirements

### Requirement: Clear sign-up and sign-in
The app SHALL give separate entry points for new and returning learners, explain why an account helps, and show specific, field-level errors without disabling the main button.

#### Scenario: Missing details
- **WHEN** a learner taps Create account with an invalid email, a short password, or the age box unchecked
- **THEN** each problem is shown under its field, focus moves to the first one, and VoiceOver announces it.

#### Scenario: Forgotten password
- **WHEN** a learner taps Forgot password? with an email entered
- **THEN** a reset email is requested and the app shows the same message whether or not the account exists.

### Requirement: Journal follows the account
The journal, plan and saved lessons SHALL sync to the signed-in account and be restored on sign-in on another phone.

#### Scenario: New phone
- **WHEN** a learner signs in on a phone with no saved notebook
- **THEN** the app merges the account's notebook before it pushes anything, so the saved journal is not overwritten.

#### Scenario: Offline
- **WHEN** a push fails
- **THEN** the local notebook is kept and the next change or launch pushes again.

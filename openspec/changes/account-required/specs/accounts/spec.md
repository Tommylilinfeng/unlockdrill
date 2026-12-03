## ADDED Requirements

### Requirement: Account required in the iPhone app
The iPhone app SHALL show practice, journal and settings only to a signed-in learner who has finished onboarding.

#### Scenario: New learner
- **WHEN** a new learner finishes choosing a subject and pace
- **THEN** they must create an account, confirming they are 13 or older, or sign in before the trail opens.

#### Scenario: Sign out or delete
- **WHEN** a learner signs out or deletes their account
- **THEN** app blocking turns off and the app returns to onboarding.

#### Scenario: Account service unreachable
- **WHEN** accounts can't be reached
- **THEN** say so and ask the learner to check their connection. Apps blocked earlier still unlock through the question screen.

#### Scenario: Launch while signed in
- **WHEN** the app launches with a saved sign-in
- **THEN** show a loading state until it is read, without flashing the sign-in screen.

## ADDED Requirements

### Requirement: Optional web analytics
The website SHALL send only approved event names after an adult enables Amplitude for the current tab.

#### Scenario: No configuration or permission
- **WHEN** the key is absent, storage fails, or a visitor has not opted in
- **THEN** the browser sends no Amplitude requests

#### Scenario: Withdraw permission
- **WHEN** the visitor disables analytics on Privacy
- **THEN** the tab forgets its analytics identifier and sends no subsequent events until a fresh opt-in

#### Scenario: Practice and lesson actions
- **WHEN** a participant sees a question, answers, skips, pauses or reaches a lesson step
- **THEN** the event contains no answers, question IDs, app choices, URLs or account fields
- **AND** repeated openings still respect existing frequency limits and exits even on network failure

#### Scenario: Web registration
- **WHEN** the participant edits a signup form and submits it
- **THEN** the first edit reports one start, errors report no completion, and pending confirmation is separate from successful registration

#### Scenario: Local verification
- **WHEN** a local browser reports events
- **THEN** they carry the qa environment label even when using a production build

## ADDED Requirements

### Requirement: Standalone guest practice
The installed app SHALL support the existing guest practice flow with its development server stopped.

#### Scenario: Launch and complete each subject
- **WHEN** a tester taps the app icon, selects a subject and weekly goal, enters as a guest and answers one of two questions incorrectly
- **THEN** feedback, the mixed score, and the missed question with its solution are reachable for both subjects.

#### Scenario: Keyboard and local progress
- **WHEN** the software keyboard opens on signup
- **THEN** the tester can reach the fields and guest controls.
- **WHEN** the tester saves progress, terminates and reopens the app
- **THEN** saved progress is available again.

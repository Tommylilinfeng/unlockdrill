## ADDED Requirements

### Requirement: Subject and skill selection
The lesson SHALL include distinct SAT questions from the selected subject and optional topic up to the requested length.

#### Scenario: Short or empty pool
- **WHEN** the filter matches fewer questions than requested
- **THEN** the lesson contains all distinct matches in input order, including an empty result if none match.

### Requirement: Answer tracking
The engine SHALL accept one valid choice for the current question and report counts by skill.

#### Scenario: Repeated answer
- **WHEN** an already answered question is submitted again
- **THEN** previous answers and the current position are preserved.

#### Scenario: Review
- **WHEN** a summary is requested
- **THEN** it contains answered and correct counts, lesson length, skill counts and missed question IDs.

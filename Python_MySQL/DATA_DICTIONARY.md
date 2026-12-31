# Data dictionary and report definitions

All data is fictional and deterministic. Emails use example.invalid and phones are synthetic strings. Dates refer to the teaching year 2026. Currency amounts are illustrative INR amounts, and package_lpa is illustrative lakh INR per annum. There is no claim about real student records or companies.

| Table | Seed rows | Grain | Primary key | Main relationships |
|---|---:|---|---|---|
| departments | 5 | One department | department_id | Parent of students |
| students | 40 | One learner | student_id | department_id references departments |
| courses | 6 | One course | course_id | Parent of enrollments and assessment relationships |
| enrollments | 96 | One student-course registration | enrollment_id | UNIQUE(student_id,course_id) |
| assessments | 192 | One attempt for one student and course | assessment_id | Composite FK to an enrolled student-course pair |
| payments | 56 | One receipt attempt | payment_id | student_id references students |
| companies | 6 | One employer | company_id | Parent of placements |
| placements | 16 | One offer | placement_id | Student and company foreign keys |
| practice_notes | 0 | One classroom scratch note | note_id | Independent write-lab table |

The exact data types, foreign keys, CHECK constraints, and nullability are in sql/00_schema.sql. CSV files and sample_data.json mirror the eight seeded entity tables. A blank phone in a CSV denotes NULL; when writing a CSV importer, convert that field explicitly rather than treating every empty string as NULL.

## Intended edge cases

- Civil has no students. Technical Writing has no enrollments.
- Students 33–40 have no enrollments and no assessments.
- Several students have a missing phone, repeated CGPAs, or inactive status.
- Assessment scores can be NULL. Each enrollment has attempts 1 and 2.
- Payments have success, pending, and failed states; only success counts as collected cash.
- Placements have accepted, pending, and declined states.
- Future Robotics has no offers.

## Metric contracts

**Cash collected:** SUM(amount) across successful payment rows. Baseline INR 44,550.

**Placed students:** COUNT(DISTINCT student_id) across accepted offer rows. Baseline 9. The schema permits multiple offers for a student, so distinct counts are essential.

**Department placement percentage:** accepted distinct students divided by all students in that department. A zero-student denominator produces NULL, not a claimed zero-percent rate.

**Enrollment fees:** sum of course catalogue fees for noncancelled enrollments in the simplified classroom billing report. Payments are student-level and do not allocate amounts to individual courses. Taxes, refunds, discounts, and course-payment allocation are outside this model.

**Simplified balance:** noncancelled enrollment fees minus successful receipts. A negative balance represents a credit under this particular model. It is not silently replaced with zero.

**Latest assessment:** maximum attempt_no for a student-course pair, even when that newest score is missing. Averaging marked latest scores excludes NULL values and separately reports the marked count.

**Ranking:** exact-N student selections use ROW_NUMBER with student_id as a tiebreaker. Distinct-score selections use DENSE_RANK with only cgpa in the rank ordering.

## Normalisation notes

Department names depend on department_id and belong in the department table. Enrollment stores the student-course relationship once. Assessment attempts use a composite uniqueness constraint. These choices reduce duplicated descriptive facts and make update rules clearer. A report can still join these tables to produce a convenient denormalised output.

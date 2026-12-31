# Exercise answers and review notes

Try each task before reading these guides. All SQL reference queries are complete in the daily files and master workbook.

## Day 01

**Task:** Write a function that formats a course name and duration.

**Guide:** A pure formatter returns an f-string using named parameters.

**Task:** Explain server, schema, client, and connector in one sentence each.

**Guide:** The server runs SQL, a schema names a database, a client sends requests, and a connector is the Python client library.

**Task:** List the first five student IDs with only the two required columns.

**Guide:** Q003 and Q008 show projection and LIMIT with stable ordering.

## Day 02

**Task:** Filter active learners from Chennai with CGPA at least 8.

**Guide:** Q018 plus Q027 demonstrate grouped Boolean filters; put active=1 and city and CGPA conditions together.

**Task:** Explain why an empty string and NULL are different.

**Guide:** NULL represents unknown/absent; empty string is a known zero-length string.

**Task:** Create a loop that rejects a negative amount and stops after a valid value.

**Guide:** Use a while loop that validates conversion and rejects amount<0 before breaking.

## Day 03

**Task:** Write a pure function returning a CGPA band.

**Guide:** Use an explicit if/elif function with documented boundaries at 7 and 8.

**Task:** Compare CHAR_LENGTH and LENGTH for non-ASCII text.

**Guide:** CHAR_LENGTH counts characters; LENGTH counts bytes in the character encoding.

**Task:** Explain when COALESCE changes interpretation rather than just display.

**Guide:** Imputing a missing score as zero changes average meaning; replacing a missing phone with a label is a display policy.

## Day 04

**Task:** Explain why COUNT(phone) differs from COUNT(*).

**Guide:** Q049 compares both counts and the difference.

**Task:** Group successful payment amounts by method in Python and SQL.

**Guide:** Use defaultdict for only successful payment rows; SQL pattern Q052 adds GROUP BY payment_method.

**Task:** Give an example where WHERE and HAVING answer different questions.

**Guide:** Q053 filters aggregate counts; a row-level CGPA filter belongs in WHERE.

## Day 05

**Task:** Show why 3 enrollments and 2 payments can become 6 joined rows.

**Guide:** Every one of 3 course rows pairs with each of 2 payment rows, giving 6 pairs.

**Task:** List students with no enrollments using LEFT JOIN and NOT EXISTS.

**Guide:** Q064 and Q082 demonstrate the two anti-match patterns.

**Task:** Keep an empty department in a count report.

**Guide:** Q065 starts from departments and counts the student key.

## Day 06

**Task:** Export student IDs and names with a header using the supplied capstone.

**Guide:** Use csv.DictWriter with student_id and student_name headers. The supplied CLI has a directory export report.

**Task:** Find above-department-average students with a correlated subquery.

**Guide:** Q079 correlates each threshold on department_id.

**Task:** Explain the denominator in average successful cash per paying student.

**Guide:** Q084 averages totals only among students with successful receipts; include students first to change the denominator.

## Day 07

**Task:** Return exactly two students per department, with deterministic ties.

**Guide:** Q096 uses ROW_NUMBER with a unique ID tiebreaker.

**Task:** Return all students in the two highest distinct CGPA bands.

**Guide:** Q097 uses DENSE_RANK without student_id inside the rank order.

**Task:** Explain why a CTE used for filtering a window does not create a stored table.

**Guide:** WITH scopes a named query to one statement; CREATE VIEW stores a reusable definition.

## Day 08

**Task:** Run python/write_lab.py in live mode and explain each assertion.

**Guide:** The write_lab function tests insert, update, savepoint rollback, batch insert, delete, and full rollback.

**Task:** Why does DDL belong outside the rollback demonstration?

**Guide:** DDL can implicitly commit, so an outer rollback does not undo it like ordinary InnoDB row writes.

**Task:** Explain a report that keeps an unmarked final attempt as NULL.

**Guide:** Q106 keeps the newest attempt even when its score is NULL. Q140 counts marked latest scores separately.

## Day 09

**Task:** Use the provided index lab and compare the plans before and after the index.

**Guide:** Run the index lab in sequence and compare the EXPLAIN output. A tiny table may still use a scan.

**Task:** Explain why EXPLAIN ANALYZE is an execution action.

**Guide:** ANALYZE needs actual execution to observe timings and row counts.

**Task:** Design a bounded batch import and choose its transaction boundary.

**Guide:** Use fetchmany and bounded executemany batches; document whether the full file or each batch commits.

## Day 10

**Task:** Run the student-directory report and export the accepted-offer report.

**Guide:** Use the commands in README.md and Q136/Q145.

**Task:** Explain how the financial query avoids joining two child tables before aggregation.

**Guide:** Q119 aggregates billed fees and successful receipts separately before joining.

**Task:** Add a report command, input validation, tests, and a short project README.

**Guide:** Add a named report allowlist entry rather than accepting arbitrary SQL identifiers from user input.

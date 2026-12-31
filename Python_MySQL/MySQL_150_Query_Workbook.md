# MySQL Query Workbook

150 worked queries, organised into 10 days. Reference data and checks target MySQL 8.4. Each query states its result meaning. Run the schema and seed first. Metadata and timing results depend on the server session.


## Day 01, Q001 — Check the server and selected database

A client connects to a running server. The database selected on that connection scopes unqualified table names.

```sql
SELECT VERSION() AS mysql_version, DATABASE() AS current_database;
```


## Day 01, Q002 — Read every student column

The explicit ORDER BY gives stable classroom output. Prefer named columns in application contracts.

```sql
SELECT * FROM students ORDER BY student_id;
```


## Day 01, Q003 — Project names and cities

Projection chooses columns. Selecting two columns does not remove any rows.

```sql
SELECT student_name,city FROM students ORDER BY student_id;
```


## Day 01, Q004 — Rename output columns

An alias labels the result without changing the stored schema.

```sql
SELECT student_id AS roll_number,student_name AS learner FROM students ORDER BY student_id;
```


## Day 01, Q005 — Count students

An aggregate without GROUP BY returns one summary row.

```sql
SELECT COUNT(*) AS students FROM students;
```


## Day 01, Q006 — List distinct cities

DISTINCT applies to the entire selected row. It does not count occurrences.

```sql
SELECT DISTINCT city FROM students ORDER BY city;
```


## Day 01, Q007 — Sort by name

A second ordering key makes ties deterministic.

```sql
SELECT student_id,student_name FROM students ORDER BY student_name,student_id;
```


## Day 01, Q008 — Read the highest CGPAs

LIMIT follows sorting. A unique tiebreaker defines which tied records appear.

```sql
SELECT student_id,student_name,cgpa FROM students ORDER BY cgpa DESC,student_id LIMIT 5;
```


## Day 01, Q009 — Calculate an annualised course estimate

This is an illustrative arithmetic projection, not collected revenue.

```sql
SELECT course_name,fee,fee*2 AS two_batch_fee FROM courses ORDER BY course_id;
```


## Day 01, Q010 — Read departments

A small lookup table supplies the meaning of department identifiers.

```sql
SELECT department_id,department_name FROM departments ORDER BY department_id;
```


## Day 01, Q011 — Read course durations

Column values have units. Duration here is teaching hours.

```sql
SELECT course_name,duration_hours FROM courses ORDER BY duration_hours,course_id;
```


## Day 01, Q012 — Read company locations

A company city is a separate attribute from a student city.

```sql
SELECT company_name,city FROM companies ORDER BY company_id;
```


## Day 01, Q013 — Read enrollment statuses

A stored category is data, while its permitted values belong to the schema contract.

```sql
SELECT DISTINCT status FROM enrollments ORDER BY status;
```


## Day 01, Q014 — Paginate a stable list

OFFSET skips rows after ordering. Large offsets may become expensive.

```sql
SELECT student_id,student_name FROM students ORDER BY student_id LIMIT 5 OFFSET 5;
```


## Day 01, Q015 — Read offer states

An offered placement is not automatically an accepted placement.

```sql
SELECT DISTINCT offer_status FROM placements ORDER BY offer_status;
```


## Day 02, Q016 — Find Chennai students

WHERE chooses rows before any aggregation.

```sql
SELECT student_id,student_name FROM students WHERE city='Chennai' ORDER BY student_id;
```


## Day 02, Q017 — Filter on a minimum CGPA

Comparison uses the numeric DECIMAL column.

```sql
SELECT student_id,student_name,cgpa FROM students WHERE cgpa>=8 ORDER BY student_id;
```


## Day 02, Q018 — Combine conditions

AND requires both conditions to be true.

```sql
SELECT student_id,student_name FROM students WHERE city='Chennai' AND active=1 ORDER BY student_id;
```


## Day 02, Q019 — Match either of two cities

IN expresses membership without repeating the left expression.

```sql
SELECT student_id,student_name,city FROM students WHERE city IN ('Chennai','Madurai') ORDER BY student_id;
```


## Day 02, Q020 — Use an inclusive range

BETWEEN includes both endpoints.

```sql
SELECT student_id,cgpa FROM students WHERE cgpa BETWEEN 7 AND 8 ORDER BY student_id;
```


## Day 02, Q021 — Find names beginning with S

The selected collation affects case sensitivity of text matching.

```sql
SELECT student_id,student_name FROM students WHERE student_name LIKE 'S%' ORDER BY student_id;
```


## Day 02, Q022 — Find names containing an

A leading wildcard usually prevents a simple prefix index range.

```sql
SELECT student_id,student_name FROM students WHERE student_name LIKE '%an%' ORDER BY student_id;
```


## Day 02, Q023 — Find missing phone values

NULL means absent or unknown. Use IS NULL, not = NULL.

```sql
SELECT student_id,student_name FROM students WHERE phone IS NULL ORDER BY student_id;
```


## Day 02, Q024 — Find present phone values

An empty string would still be a present value; it differs from NULL.

```sql
SELECT student_id,phone FROM students WHERE phone IS NOT NULL ORDER BY student_id;
```


## Day 02, Q025 — Exclude one city

The city column is NOT NULL here. NULL would not pass an ordinary inequality.

```sql
SELECT student_id,city FROM students WHERE city<>'Chennai' ORDER BY student_id;
```


## Day 02, Q026 — Filter dates with a half-open interval

Half-open intervals work naturally for both DATE and later DATETIME schemas.

```sql
SELECT student_id,joined_on FROM students WHERE joined_on>='2026-02-01' AND joined_on<'2026-03-01' ORDER BY joined_on,student_id;
```


## Day 02, Q027 — Preserve Boolean grouping

Parentheses make the intended relationship explicit.

```sql
SELECT student_id,city,cgpa FROM students WHERE (city='Chennai' OR city='Salem') AND cgpa>=8 ORDER BY student_id;
```


## Day 02, Q028 — Find unmarked assessment attempts

A missing score must not silently become a real zero in every report.

```sql
SELECT assessment_id,student_id,course_id FROM assessments WHERE score IS NULL ORDER BY assessment_id;
```


## Day 02, Q029 — Read only successful receipts

Collected cash includes successful receipts, not failed or pending payments.

```sql
SELECT payment_id,student_id,amount FROM payments WHERE payment_status='success' ORDER BY payment_id;
```


## Day 02, Q030 — Show MySQL NULL-safe equality

Ordinary equality returns NULL for unknown operands. The MySQL <=> operator can compare NULL safely.

```sql
SELECT NULL=NULL AS ordinary_equality,NULL<=>NULL AS null_safe_equality;
```


## Day 03, Q031 — Build a display label

CONCAT creates a derived label. It does not store a new column.

```sql
SELECT student_id,CONCAT(student_name,' (',city,')') AS label FROM students ORDER BY student_id;
```


## Day 03, Q032 — Normalise display case

Case conversion is useful for display, but identity rules should use a deliberate collation or normalisation policy.

```sql
SELECT student_id,UPPER(student_name) AS upper_name,LOWER(email) AS lower_email FROM students ORDER BY student_id;
```


## Day 03, Q033 — Measure character length

CHAR_LENGTH counts characters, while LENGTH counts bytes.

```sql
SELECT student_id,CHAR_LENGTH(student_name) AS name_characters FROM students ORDER BY student_id;
```


## Day 03, Q034 — Extract the email domain

The data uses example.invalid addresses and contains no real contact details.

```sql
SELECT student_id,SUBSTRING_INDEX(email,'@',-1) AS email_domain FROM students ORDER BY student_id;
```


## Day 03, Q035 — Trim an incoming value

TRIM removes surrounding spaces. Cleaning data should follow a defined input contract.

```sql
SELECT TRIM('  Python  ') AS cleaned_value;
```


## Day 03, Q036 — Replace a label fragment

Replacement produces result text without mutating the course record.

```sql
SELECT course_id,REPLACE(course_name,'Introduction','Intro') AS short_name FROM courses ORDER BY course_id;
```


## Day 03, Q037 — Round an adjusted fee

The factor is a classroom arithmetic assumption, not tax advice or an asserted applicable rate.

```sql
SELECT course_id,ROUND(fee*1.18,2) AS illustrative_total FROM courses ORDER BY course_id;
```


## Day 03, Q038 — Extract date components

Date functions operate on DATE values rather than parsing display strings manually.

```sql
SELECT student_id,YEAR(joined_on) AS joined_year,MONTH(joined_on) AS joined_month FROM students ORDER BY student_id;
```


## Day 03, Q039 — Format a date

Display formatting returns text. Keep dates as dates for comparisons.

```sql
SELECT student_id,DATE_FORMAT(joined_on,'%d-%m-%Y') AS joined_label FROM students ORDER BY student_id;
```


## Day 03, Q040 — Compute elapsed days at a fixed date

A fixed reference date keeps the sample result reproducible.

```sql
SELECT student_id,DATEDIFF('2026-12-22',joined_on) AS days_since_joining FROM students ORDER BY student_id;
```


## Day 03, Q041 — Find an expected completion date

Thirty calendar days is a teaching assumption, not a stored course schedule.

```sql
SELECT enrollment_id,DATE_ADD(enrolled_on,INTERVAL 30 DAY) AS illustrative_due_date FROM enrollments ORDER BY enrollment_id;
```


## Day 03, Q042 — Label missing phone values

COALESCE supplies a display fallback. It does not repair the underlying missing value.

```sql
SELECT student_id,COALESCE(phone,'Not provided') AS phone_label FROM students ORDER BY student_id;
```


## Day 03, Q043 — Create a CGPA category

CASE branches stop at the first matching condition. These bands are classroom examples.

```sql
SELECT student_id,cgpa,CASE WHEN cgpa>=8 THEN 'High' WHEN cgpa>=7 THEN 'Developing' ELSE 'Needs support' END AS band FROM students ORDER BY student_id;
```


## Day 03, Q044 — Avoid division by zero

NULLIF changes a zero denominator to NULL. A report should explain why a ratio is unavailable.

```sql
SELECT 10/NULLIF(0,0) AS protected_ratio;
```


## Day 03, Q045 — Extract a value from JSON

JSON functions are MySQL features. A JSON document does not replace relational keys and constraints.

```sql
SELECT JSON_UNQUOTE(JSON_EXTRACT('{"topic":"MySQL","day":3}','$.topic')) AS topic;
```


## Day 04, Q046 — Count students by city

The result grain is now one row per city.

```sql
SELECT city,COUNT(*) AS students FROM students GROUP BY city ORDER BY city;
```


## Day 04, Q047 — Count students by department

Grouping by an identifier avoids grouping unrelated same-named entities.

```sql
SELECT department_id,COUNT(*) AS students FROM students GROUP BY department_id ORDER BY department_id;
```


## Day 04, Q048 — Average CGPA by department

AVG summarises numeric values; rounding is for presentation.

```sql
SELECT department_id,ROUND(AVG(cgpa),2) AS average_cgpa FROM students GROUP BY department_id ORDER BY department_id;
```


## Day 04, Q049 — Compare total and present counts

COUNT(column) ignores NULL while COUNT(*) counts rows.

```sql
SELECT COUNT(*) AS rows_total,COUNT(phone) AS present_phones,COUNT(*)-COUNT(phone) AS missing_phones FROM students;
```


## Day 04, Q050 — Summarise all marked attempts

Aggregates ignore NULL scores. These are attempts, not one final mark per student.

```sql
SELECT MIN(score) AS lowest,MAX(score) AS highest,ROUND(AVG(score),2) AS average FROM assessments;
```


## Day 04, Q051 — Collect successful amounts

Filter receipt status before aggregation.

```sql
SELECT SUM(amount) AS collected FROM payments WHERE payment_status='success';
```


## Day 04, Q052 — Separate payment states

A grouped amount by state should not be labelled total collected cash.

```sql
SELECT payment_status,COUNT(*) AS payments,SUM(amount) AS amount FROM payments GROUP BY payment_status ORDER BY payment_status;
```


## Day 04, Q053 — Filter groups with HAVING

HAVING tests grouped results. WHERE filters source rows.

```sql
SELECT department_id,COUNT(*) AS students FROM students GROUP BY department_id HAVING COUNT(*)>=10 ORDER BY department_id;
```


## Day 04, Q054 — Count qualifying students conditionally

Conditional aggregation retains groups even when their qualifying count is zero.

```sql
SELECT department_id,SUM(CASE WHEN cgpa>=8 THEN 1 ELSE 0 END) AS cgpa_at_least_8 FROM students GROUP BY department_id ORDER BY department_id;
```


## Day 04, Q055 — Count unique assessed students

Two attempts must not count the same learner twice.

```sql
SELECT course_id,COUNT(DISTINCT student_id) AS assessed_students FROM assessments GROUP BY course_id ORDER BY course_id;
```


## Day 04, Q056 — Find each students course count

The source table has one row per student-course enrollment.

```sql
SELECT student_id,COUNT(*) AS enrollments FROM enrollments GROUP BY student_id ORDER BY student_id;
```


## Day 04, Q057 — Summarise enrollment states per course

Every selected nonaggregate grouping attribute belongs to the GROUP BY.

```sql
SELECT course_id,status,COUNT(*) AS enrollments FROM enrollments GROUP BY course_id,status ORDER BY course_id,status;
```


## Day 04, Q058 — Build monthly cash totals

Group by both year and month to avoid merging different years.

```sql
SELECT DATE_FORMAT(paid_on,'%Y-%m') AS month,SUM(amount) AS collected FROM payments WHERE payment_status='success' GROUP BY DATE_FORMAT(paid_on,'%Y-%m') ORDER BY month;
```


## Day 04, Q059 — Build a score histogram

Exclude missing scores explicitly so ELSE does not classify them as low marks.

```sql
SELECT CASE WHEN score>=80 THEN '80-100' WHEN score>=60 THEN '60-79' ELSE 'Below 60' END AS band,COUNT(*) AS attempts FROM assessments WHERE score IS NOT NULL GROUP BY band ORDER BY band;
```


## Day 04, Q060 — Find repeated assessment opportunities

Several attempts are allowed; the unique key includes attempt_no.

```sql
SELECT student_id,course_id,COUNT(*) AS attempts FROM assessments GROUP BY student_id,course_id HAVING COUNT(*)>1 ORDER BY student_id,course_id;
```


## Day 05, Q061 — Attach department names

Join a many-row student table to a one-row-per-department lookup.

```sql
SELECT s.student_id,s.student_name,d.department_name FROM students s JOIN departments d ON d.department_id=s.department_id ORDER BY s.student_id;
```


## Day 05, Q062 — Show named enrollments

The output grain stays one row per enrollment.

```sql
SELECT e.enrollment_id,s.student_name,c.course_name,e.status FROM enrollments e JOIN students s ON s.student_id=e.student_id JOIN courses c ON c.course_id=e.course_id ORDER BY e.enrollment_id;
```


## Day 05, Q063 — Preserve students with no enrollments

Count the child key rather than COUNT(*) on a left join.

```sql
SELECT s.student_id,COUNT(e.enrollment_id) AS courses FROM students s LEFT JOIN enrollments e ON e.student_id=s.student_id GROUP BY s.student_id ORDER BY s.student_id;
```


## Day 05, Q064 — Find students without enrollments

The NULL child key identifies an unmatched parent.

```sql
SELECT s.student_id,s.student_name FROM students s LEFT JOIN enrollments e ON e.student_id=s.student_id WHERE e.enrollment_id IS NULL ORDER BY s.student_id;
```


## Day 05, Q065 — Keep empty departments

A department with no students remains with count zero.

```sql
SELECT d.department_name,COUNT(s.student_id) AS students FROM departments d LEFT JOIN students s ON s.department_id=d.department_id GROUP BY d.department_id,d.department_name ORDER BY d.department_id;
```


## Day 05, Q066 — Keep courses without enrollments

Start with the entity whose zero-result rows must survive.

```sql
SELECT c.course_name,COUNT(e.enrollment_id) AS enrollments FROM courses c LEFT JOIN enrollments e ON e.course_id=c.course_id GROUP BY c.course_id,c.course_name ORDER BY c.course_id;
```


## Day 05, Q067 — Attach names to successful receipts

The row count remains the number of successful payment records.

```sql
SELECT p.payment_id,s.student_name,p.amount FROM payments p JOIN students s ON s.student_id=p.student_id WHERE p.payment_status='success' ORDER BY p.payment_id;
```


## Day 05, Q068 — Read named offers

An offer fact joins to student and company dimensions.

```sql
SELECT p.placement_id,s.student_name,c.company_name,p.package_lpa,p.offer_status FROM placements p JOIN students s ON s.student_id=p.student_id JOIN companies c ON c.company_id=p.company_id ORDER BY p.placement_id;
```


## Day 05, Q069 — Count offers including companies with zero

An unmatched company must not acquire a phantom offer count.

```sql
SELECT c.company_name,COUNT(p.placement_id) AS offers FROM companies c LEFT JOIN placements p ON p.company_id=c.company_id GROUP BY c.company_id,c.company_name ORDER BY c.company_id;
```


## Day 05, Q070 — Filter matching children in ON

Placing the child filter in ON retains students with zero completed courses.

```sql
SELECT s.student_id,COUNT(e.enrollment_id) AS completed FROM students s LEFT JOIN enrollments e ON e.student_id=s.student_id AND e.status='completed' GROUP BY s.student_id ORDER BY s.student_id;
```


## Day 05, Q071 — Count marked attempts per course

COUNT(score) excludes missing marks and preserves courses with zero marked attempts.

```sql
SELECT c.course_name,COUNT(a.score) AS marked_attempts FROM courses c LEFT JOIN assessments a ON a.course_id=c.course_id GROUP BY c.course_id,c.course_name ORDER BY c.course_id;
```


## Day 05, Q072 — Count distinct students with accepted offers

Distinct student counts remain correct if multiple accepted offers are introduced later.

```sql
SELECT d.department_name,COUNT(DISTINCT p.student_id) AS placed_students FROM departments d LEFT JOIN students s ON s.department_id=d.department_id LEFT JOIN placements p ON p.student_id=s.student_id AND p.offer_status='accepted' GROUP BY d.department_id,d.department_name ORDER BY d.department_id;
```


## Day 05, Q073 — Pair students in the same city

The strict ID ordering avoids self-pairs and reversed duplicate pairs.

```sql
SELECT a.student_id AS first_id,b.student_id AS second_id,a.city FROM students a JOIN students b ON a.city=b.city AND a.student_id<b.student_id ORDER BY first_id,second_id;
```


## Day 05, Q074 — Create a small cross join

A cross join deliberately produces every combination, here 5*6 rows.

```sql
SELECT d.department_name,c.course_name FROM departments d CROSS JOIN courses c ORDER BY d.department_id,c.course_id;
```


## Day 05, Q075 — Read accepted local-company offers

The company-city condition refers to the company alias, not the student city.

```sql
SELECT s.student_id,s.student_name,c.company_name FROM placements p JOIN students s ON s.student_id=p.student_id JOIN companies c ON c.company_id=p.company_id WHERE p.offer_status='accepted' AND c.city='Chennai' ORDER BY s.student_id,c.company_id;
```


## Day 06, Q076 — Find above-average CGPA

The scalar subquery produces a single threshold.

```sql
SELECT student_id,student_name,cgpa FROM students WHERE cgpa>(SELECT AVG(cgpa) FROM students) ORDER BY student_id;
```


## Day 06, Q077 — Find enrollment existence

EXISTS answers a Boolean question without multiplying parent rows.

```sql
SELECT s.student_id,s.student_name FROM students s WHERE EXISTS(SELECT 1 FROM enrollments e WHERE e.student_id=s.student_id) ORDER BY s.student_id;
```


## Day 06, Q078 — Find missing successful receipts

NOT EXISTS avoids the NULL sensitivity of NOT IN with nullable subquery outputs.

```sql
SELECT s.student_id FROM students s WHERE NOT EXISTS(SELECT 1 FROM payments p WHERE p.student_id=s.student_id AND p.payment_status='success') ORDER BY s.student_id;
```


## Day 06, Q079 — Find above-department-average students

The correlated threshold changes with the outer row department.

```sql
SELECT s.student_id,s.department_id,s.cgpa FROM students s WHERE s.cgpa>(SELECT AVG(t.cgpa) FROM students t WHERE t.department_id=s.department_id) ORDER BY s.student_id;
```


## Day 06, Q080 — Find courses attended by one learner

IN uses a one-column collection supplied by the subquery.

```sql
SELECT course_id,course_name FROM courses WHERE course_id IN (SELECT course_id FROM enrollments WHERE student_id=1) ORDER BY course_id;
```


## Day 06, Q081 — Find highest-scoring attempts

Equality to MAX returns every tie, rather than an arbitrary single row.

```sql
SELECT assessment_id,score FROM assessments WHERE score=(SELECT MAX(score) FROM assessments) ORDER BY assessment_id;
```


## Day 06, Q082 — Find students without an offer

Absence of any offer differs from absence of an accepted offer.

```sql
SELECT s.student_id FROM students s WHERE NOT EXISTS(SELECT 1 FROM placements p WHERE p.student_id=s.student_id) ORDER BY s.student_id;
```


## Day 06, Q083 — Find unused courses

An anti-existence query returns parent entities with no child fact.

```sql
SELECT c.course_id,c.course_name FROM courses c WHERE NOT EXISTS(SELECT 1 FROM enrollments e WHERE e.course_id=c.course_id) ORDER BY c.course_id;
```


## Day 06, Q084 — Aggregate a derived payment table

The denominator here is students with successful payments, not all 40 students.

```sql
SELECT AVG(t.total_paid) AS average_paying_student_total FROM (SELECT student_id,SUM(amount) AS total_paid FROM payments WHERE payment_status='success' GROUP BY student_id) t;
```


## Day 06, Q085 — Find the second distinct CGPA

A distinct rank differs from the second row after sorting.

```sql
SELECT MAX(cgpa) AS second_distinct_cgpa FROM students WHERE cgpa<(SELECT MAX(cgpa) FROM students);
```


## Day 06, Q086 — Pick the latest assessment attempt

The unique key makes the latest attempt number unambiguous within each student-course pair.

```sql
SELECT a.assessment_id,a.student_id,a.course_id,a.attempt_no,a.score FROM assessments a WHERE a.attempt_no=(SELECT MAX(b.attempt_no) FROM assessments b WHERE b.student_id=a.student_id AND b.course_id=a.course_id) ORDER BY a.student_id,a.course_id;
```


## Day 06, Q087 — Calculate each students successful cash

COALESCE makes the absence of qualifying receipts display as zero.

```sql
SELECT s.student_id,COALESCE((SELECT SUM(p.amount) FROM payments p WHERE p.student_id=s.student_id AND p.payment_status='success'),0) AS total_paid FROM students s ORDER BY s.student_id;
```


## Day 06, Q088 — Compare course price with average price

This threshold describes catalogue fees, not a student bill.

```sql
SELECT course_id,course_name,fee FROM courses WHERE fee>(SELECT AVG(fee) FROM courses) ORDER BY course_id;
```


## Day 06, Q089 — Require all three enrollment conditions

Independent EXISTS checks express requirements without cross-multiplying matching rows.

```sql
SELECT s.student_id FROM students s WHERE EXISTS(SELECT 1 FROM enrollments e WHERE e.student_id=s.student_id AND e.course_id=1) AND EXISTS(SELECT 1 FROM enrollments e WHERE e.student_id=s.student_id AND e.course_id=2) AND s.active=1 ORDER BY s.student_id;
```


## Day 06, Q090 — Find companies without accepted offers

A company can have offer rows yet no accepted offers.

```sql
SELECT c.company_id,c.company_name FROM companies c WHERE NOT EXISTS(SELECT 1 FROM placements p WHERE p.company_id=c.company_id AND p.offer_status='accepted') ORDER BY c.company_id;
```


## Day 07, Q091 — Name a filtered dataset

A CTE names a statement-scoped result. It is not automatically a stored table.

```sql
WITH eligible AS (SELECT student_id,student_name,cgpa FROM students WHERE active=1 AND cgpa>=8) SELECT * FROM eligible ORDER BY student_id;
```


## Day 07, Q092 — Join a named aggregate

Aggregate children to one row per student before joining to students.

```sql
WITH paid AS (SELECT student_id,SUM(amount) AS total_paid FROM payments WHERE payment_status='success' GROUP BY student_id) SELECT s.student_id,COALESCE(p.total_paid,0) AS total_paid FROM students s LEFT JOIN paid p ON p.student_id=s.student_id ORDER BY s.student_id;
```


## Day 07, Q093 — Number a sorted class

ROW_NUMBER assigns distinct positions; the student ID resolves ties deterministically.

```sql
SELECT student_id,cgpa,ROW_NUMBER() OVER(ORDER BY cgpa DESC,student_id) AS position_no FROM students ORDER BY position_no;
```


## Day 07, Q094 — Compare rank and dense rank

RANK leaves gaps after ties; DENSE_RANK does not.

```sql
SELECT student_id,cgpa,RANK() OVER(ORDER BY cgpa DESC) AS rank_no,DENSE_RANK() OVER(ORDER BY cgpa DESC) AS dense_rank_no FROM students ORDER BY cgpa DESC,student_id;
```


## Day 07, Q095 — Rank within departments

PARTITION BY resets the ranking within each department.

```sql
SELECT student_id,department_id,cgpa,DENSE_RANK() OVER(PARTITION BY department_id ORDER BY cgpa DESC) AS dept_rank FROM students ORDER BY department_id,dept_rank,student_id;
```


## Day 07, Q096 — Select two students per department

Filter a window result in an outer query. MySQL does not offer QUALIFY here.

```sql
WITH ranked AS (SELECT student_id,department_id,cgpa,ROW_NUMBER() OVER(PARTITION BY department_id ORDER BY cgpa DESC,student_id) AS rn FROM students) SELECT * FROM ranked WHERE rn<=2 ORDER BY department_id,rn;
```


## Day 07, Q097 — Retain top-two distinct score ties

A dense-rank limit may return more than two students because ties remain.

```sql
WITH ranked AS (SELECT student_id,department_id,cgpa,DENSE_RANK() OVER(PARTITION BY department_id ORDER BY cgpa DESC) AS dr FROM students) SELECT * FROM ranked WHERE dr<=2 ORDER BY department_id,dr,student_id;
```


## Day 07, Q098 — Keep rows beside their department average

A window aggregate preserves individual rows, unlike GROUP BY.

```sql
SELECT student_id,department_id,cgpa,ROUND(AVG(cgpa) OVER(PARTITION BY department_id),2) AS dept_average FROM students ORDER BY student_id;
```


## Day 07, Q099 — Compute a running cash total

An explicit ROWS frame and unique ordering avoid peer-group surprises.

```sql
SELECT payment_id,paid_on,amount,SUM(amount) OVER(ORDER BY paid_on,payment_id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_cash FROM payments WHERE payment_status='success' ORDER BY paid_on,payment_id;
```


## Day 07, Q100 — Compare each payment with its predecessor

The first row in each partition has no predecessor, so LAG returns NULL.

```sql
SELECT payment_id,student_id,amount,LAG(amount) OVER(PARTITION BY student_id ORDER BY paid_on,payment_id) AS previous_amount FROM payments WHERE payment_status='success' ORDER BY student_id,paid_on,payment_id;
```


## Day 07, Q101 — Read the next assessment score

LEAD looks ahead within the student-course partition.

```sql
SELECT student_id,course_id,attempt_no,score,LEAD(score) OVER(PARTITION BY student_id,course_id ORDER BY attempt_no) AS next_score FROM assessments ORDER BY student_id,course_id,attempt_no;
```


## Day 07, Q102 — Calculate fee share

The denominator is the sum of catalogue prices, not revenue.

```sql
SELECT course_id,fee,ROUND(100*fee/SUM(fee) OVER(),2) AS catalogue_fee_share FROM courses ORDER BY course_id;
```


## Day 07, Q103 — Build a small recursive sequence

The termination predicate bounds recursion and prevents an unbounded sequence.

```sql
WITH RECURSIVE numbers AS (SELECT 1 AS n UNION ALL SELECT n+1 FROM numbers WHERE n<10) SELECT n FROM numbers ORDER BY n;
```


## Day 07, Q104 — Divide students into quartiles

NTILE balances row counts. Equal scores may land in different buckets.

```sql
SELECT student_id,cgpa,NTILE(4) OVER(ORDER BY cgpa DESC,student_id) AS quartile FROM students ORDER BY quartile,cgpa DESC,student_id;
```


## Day 07, Q105 — Compare against the top departmental score

The ordering defines which value FIRST_VALUE sees first.

```sql
SELECT student_id,department_id,cgpa,FIRST_VALUE(cgpa) OVER(PARTITION BY department_id ORDER BY cgpa DESC,student_id) AS top_cgpa FROM students ORDER BY student_id;
```


## Day 08, Q106 — Select the latest mark with a window

Latest score can be NULL. The report must choose whether to exclude, flag, or impute it.

```sql
WITH latest AS (SELECT a.*,ROW_NUMBER() OVER(PARTITION BY student_id,course_id ORDER BY attempt_no DESC) AS rn FROM assessments a) SELECT student_id,course_id,score FROM latest WHERE rn=1 ORDER BY student_id,course_id;
```


## Day 08, Q107 — Calculate change between attempts

Missing predecessor or missing score produces a NULL change, not an invented zero.

```sql
SELECT student_id,course_id,attempt_no,score,score-LAG(score) OVER(PARTITION BY student_id,course_id ORDER BY attempt_no) AS change_in_score FROM assessments ORDER BY student_id,course_id,attempt_no;
```


## Day 08, Q108 — Use a three-row moving average

This is a three-attempt demonstration ordered by ID, not a three-day time window.

```sql
SELECT assessment_id,score,ROUND(AVG(score) OVER(ORDER BY assessment_id ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),2) AS moving_average FROM assessments ORDER BY assessment_id;
```


## Day 08, Q109 — Compute cumulative course enrollments

The frame grows within each course and respects deterministic event order.

```sql
SELECT enrollment_id,course_id,enrolled_on,COUNT(*) OVER(PARTITION BY course_id ORDER BY enrolled_on,enrollment_id ROWS UNBOUNDED PRECEDING) AS running_enrollments FROM enrollments ORDER BY course_id,enrolled_on,enrollment_id;
```


## Day 08, Q110 — Find best marked score per student

An unassessed student remains with a NULL maximum.

```sql
SELECT s.student_id,MAX(a.score) AS best_score FROM students s LEFT JOIN assessments a ON a.student_id=s.student_id GROUP BY s.student_id ORDER BY s.student_id;
```


## Day 08, Q111 — Compare attempts with a pivot

Conditional aggregation pivots the known two attempt labels into columns.

```sql
SELECT student_id,course_id,MAX(CASE WHEN attempt_no=1 THEN score END) AS attempt_1,MAX(CASE WHEN attempt_no=2 THEN score END) AS attempt_2 FROM assessments GROUP BY student_id,course_id ORDER BY student_id,course_id;
```


## Day 08, Q112 — Show scored and unscored attempts per course

In MySQL a Boolean expression can contribute 0 or 1 to SUM.

```sql
SELECT course_id,COUNT(*) AS total_attempts,COUNT(score) AS marked_attempts,SUM(score IS NULL) AS unmarked_attempts FROM assessments GROUP BY course_id ORDER BY course_id;
```


## Day 08, Q113 — Calculate department support counts

The bins are disjoint and cover all nonnull CGPAs.

```sql
SELECT department_id,SUM(cgpa<7) AS below_7,SUM(cgpa>=7 AND cgpa<8) AS from_7_to_below_8,SUM(cgpa>=8) AS at_least_8 FROM students GROUP BY department_id ORDER BY department_id;
```


## Day 08, Q114 — Compute accepted-offer package averages

The population is accepted offers. A student-level report would first define how to resolve multiple offers.

```sql
SELECT company_id,COUNT(*) AS accepted_offers,ROUND(AVG(package_lpa),2) AS average_lpa FROM placements WHERE offer_status='accepted' GROUP BY company_id ORDER BY company_id;
```


## Day 08, Q115 — Find the highest offer ties per company

Ties remain and all offer states are included in this particular question.

```sql
WITH ranked AS (SELECT p.*,DENSE_RANK() OVER(PARTITION BY company_id ORDER BY package_lpa DESC) AS rnk FROM placements p) SELECT company_id,student_id,package_lpa FROM ranked WHERE rnk=1 ORDER BY company_id,student_id;
```


## Day 08, Q116 — Sum receipts by method and month

The output grain combines method and calendar month.

```sql
SELECT payment_method,DATE_FORMAT(paid_on,'%Y-%m') AS month,SUM(amount) AS collected FROM payments WHERE payment_status='success' GROUP BY payment_method,DATE_FORMAT(paid_on,'%Y-%m') ORDER BY month,payment_method;
```


## Day 08, Q117 — Create an eligibility reason

Branch priority gives inactive status precedence. The threshold is only a teaching rule.

```sql
SELECT student_id,CASE WHEN active=0 THEN 'Inactive' WHEN cgpa<7 THEN 'CGPA below 7' ELSE 'Eligible for demo' END AS reason FROM students ORDER BY student_id;
```


## Day 08, Q118 — Find assessed students with a missing mark

A student appears once even when several attempts are unmarked.

```sql
SELECT DISTINCT student_id FROM assessments WHERE score IS NULL ORDER BY student_id;
```


## Day 08, Q119 — Separate billing and cash in one report

Independent child aggregates prevent payment-by-enrollment multiplication. Negative balances indicate a credit under this simplified billing model.

```sql
WITH billed AS (SELECT e.student_id,SUM(c.fee) AS fee_total FROM enrollments e JOIN courses c ON c.course_id=e.course_id WHERE e.status<>'cancelled' GROUP BY e.student_id), paid AS (SELECT student_id,SUM(amount) AS paid_total FROM payments WHERE payment_status='success' GROUP BY student_id) SELECT s.student_id,COALESCE(b.fee_total,0) AS billed,COALESCE(p.paid_total,0) AS paid,COALESCE(b.fee_total,0)-COALESCE(p.paid_total,0) AS balance FROM students s LEFT JOIN billed b ON b.student_id=s.student_id LEFT JOIN paid p ON p.student_id=s.student_id ORDER BY s.student_id;
```


## Day 08, Q120 — Make a compact marked-course summary

GROUP_CONCAT output has a session length limit. Use rows rather than a giant string for application data.

```sql
SELECT course_id,GROUP_CONCAT(DISTINCT student_id ORDER BY student_id SEPARATOR ',') AS marked_student_ids FROM assessments WHERE score IS NOT NULL GROUP BY course_id ORDER BY course_id;
```


## Day 09, Q121 — Read the session SQL mode

ONLY_FULL_GROUP_BY and strict modes affect validity and error handling. Do not disable them to hide a bad query.

```sql
SELECT @@SESSION.sql_mode AS sql_mode;
```


## Day 09, Q122 — Read transaction settings

Connector settings can differ from command-line settings on another connection.

```sql
SELECT @@SESSION.autocommit AS autocommit,@@SESSION.transaction_isolation AS isolation_level;
```


## Day 09, Q123 — Describe student columns

Metadata reveals actual nullability and types.

```sql
SHOW COLUMNS FROM students;
```


## Day 09, Q124 — Read declared indexes

A unique constraint also requires an index. Avoid adding redundant indexes without checking metadata.

```sql
SHOW INDEX FROM enrollments;
```


## Day 09, Q125 — Inspect the exact student DDL

The server output is authoritative for stored definitions, constraints, and engine.

```sql
SHOW CREATE TABLE students;
```


## Day 09, Q126 — List classroom tables

Information_schema supports structured metadata inspection.

```sql
SELECT table_name,table_type FROM information_schema.tables WHERE table_schema=DATABASE() ORDER BY table_name;
```


## Day 09, Q127 — List foreign-key relationships

Foreign keys describe referential integrity, not an automatic join query.

```sql
SELECT table_name,column_name,referenced_table_name,referenced_column_name FROM information_schema.key_column_usage WHERE table_schema=DATABASE() AND referenced_table_name IS NOT NULL ORDER BY table_name,ordinal_position;
```


## Day 09, Q128 — Estimate a selective lookup

EXPLAIN describes the optimiser plan without returning the query result.

```sql
EXPLAIN SELECT student_id,student_name FROM students WHERE student_id=7;
```


## Day 09, Q129 — Explain a prefix search

An index must exist and be useful before a prefix predicate can benefit from it.

```sql
EXPLAIN SELECT student_id FROM students WHERE student_name LIKE 'S%';
```


## Day 09, Q130 — Explain an enrollment join

Join planning depends on indexes, cardinality estimates, and the predicates.

```sql
EXPLAIN SELECT s.student_id,e.course_id FROM students s JOIN enrollments e ON e.student_id=s.student_id WHERE s.student_id=5;
```


## Day 09, Q131 — Inspect a JSON plan

JSON exposes plan details suitable for structured investigation.

```sql
EXPLAIN FORMAT=JSON SELECT student_id FROM students WHERE cgpa>=8;
```


## Day 09, Q132 — Measure a read query plan

EXPLAIN ANALYZE actually executes the SELECT and reports timing and row counts. Timings vary by machine and cache.

```sql
EXPLAIN ANALYZE SELECT student_id FROM students WHERE student_id=7;
```


## Day 09, Q133 — Check transaction engine availability

The course uses InnoDB for transactions and foreign keys.

```sql
SELECT engine,support,transactions FROM information_schema.engines WHERE engine='InnoDB';
```


## Day 09, Q134 — Read the current account

The account used for privilege checks may differ from the supplied connection identity.

```sql
SELECT CURRENT_USER() AS privilege_account,USER() AS connection_identity;
```


## Day 09, Q135 — Inspect per-column character settings

Only character columns have collations. This lab uses utf8mb4 for text.

```sql
SELECT column_name,data_type,collation_name FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='students' ORDER BY ordinal_position;
```


## Day 10, Q136 — Produce a student-directory report

This stable one-row-per-student result is suitable for CSV export.

```sql
SELECT s.student_id,s.student_name,d.department_name,s.city,s.cgpa,s.active FROM students s JOIN departments d ON d.department_id=s.department_id ORDER BY s.student_id;
```


## Day 10, Q137 — Summarise the training dashboard

Independent scalar aggregates avoid a many-to-many join of unrelated facts.

```sql
SELECT (SELECT COUNT(*) FROM students) AS students,(SELECT COUNT(*) FROM enrollments WHERE status<>'cancelled') AS noncancelled_enrollments,(SELECT COUNT(DISTINCT student_id) FROM placements WHERE offer_status='accepted') AS placed_students,(SELECT COALESCE(SUM(amount),0) FROM payments WHERE payment_status='success') AS cash_collected;
```


## Day 10, Q138 — Compute department placement rates

Denominator: all students in each department. Empty departments have an undefined percentage, displayed as NULL.

```sql
SELECT d.department_id,d.department_name,COUNT(DISTINCT s.student_id) AS students,COUNT(DISTINCT CASE WHEN p.offer_status='accepted' THEN s.student_id END) AS placed,ROUND(100*COUNT(DISTINCT CASE WHEN p.offer_status='accepted' THEN s.student_id END)/NULLIF(COUNT(DISTINCT s.student_id),0),2) AS placement_pct FROM departments d LEFT JOIN students s ON s.department_id=d.department_id LEFT JOIN placements p ON p.student_id=s.student_id GROUP BY d.department_id,d.department_name ORDER BY d.department_id;
```


## Day 10, Q139 — Build the support shortlist

This is an illustrative support rule, not a real placement policy.

```sql
SELECT s.student_id,s.student_name,s.cgpa FROM students s WHERE s.active=1 AND s.cgpa<7 AND NOT EXISTS(SELECT 1 FROM placements p WHERE p.student_id=s.student_id AND p.offer_status='accepted') ORDER BY s.cgpa,s.student_id;
```


## Day 10, Q140 — Report marked latest-attempt averages

The latest-attempt population is explicit. Missing latest marks are not replaced with earlier scores.

```sql
WITH latest AS (SELECT a.*,ROW_NUMBER() OVER(PARTITION BY student_id,course_id ORDER BY attempt_no DESC) AS rn FROM assessments a) SELECT course_id,COUNT(*) AS latest_attempts,COUNT(score) AS marked_latest,ROUND(AVG(score),2) AS average_latest FROM latest WHERE rn=1 GROUP BY course_id ORDER BY course_id;
```


## Day 10, Q141 — Compare first and final marked results

Only complete pairs support a measured change.

```sql
WITH paired AS (SELECT student_id,course_id,MAX(CASE WHEN attempt_no=1 THEN score END) AS first_score,MAX(CASE WHEN attempt_no=2 THEN score END) AS second_score FROM assessments GROUP BY student_id,course_id) SELECT student_id,course_id,first_score,second_score,second_score-first_score AS improvement FROM paired WHERE first_score IS NOT NULL AND second_score IS NOT NULL ORDER BY improvement DESC,student_id,course_id;
```


## Day 10, Q142 — Summarise cash by student city

Paying-student count is distinct, while the amount sums every successful receipt.

```sql
SELECT s.city,COUNT(DISTINCT s.student_id) AS paying_students,SUM(p.amount) AS cash_collected FROM payments p JOIN students s ON s.student_id=p.student_id WHERE p.payment_status='success' GROUP BY s.city ORDER BY cash_collected DESC,s.city;
```


## Day 10, Q143 — Find active students with no course

No enrollment at all is different from no active enrollment.

```sql
SELECT s.student_id,s.student_name FROM students s WHERE s.active=1 AND NOT EXISTS(SELECT 1 FROM enrollments e WHERE e.student_id=s.student_id) ORDER BY s.student_id;
```


## Day 10, Q144 — Rank course demand

This counts all enrollment states. Change the source predicate if the business question requires only active demand.

```sql
WITH demand AS (SELECT c.course_id,c.course_name,COUNT(e.enrollment_id) AS enrollments FROM courses c LEFT JOIN enrollments e ON e.course_id=c.course_id GROUP BY c.course_id,c.course_name) SELECT *,DENSE_RANK() OVER(ORDER BY enrollments DESC) AS demand_rank FROM demand ORDER BY demand_rank,course_id;
```


## Day 10, Q145 — List accepted offers for export

One row means one accepted offer, so a later student with two offers would occupy two rows.

```sql
SELECT s.student_id,s.student_name,c.company_name,p.package_lpa,p.offered_on FROM placements p JOIN students s ON s.student_id=p.student_id JOIN companies c ON c.company_id=p.company_id WHERE p.offer_status='accepted' ORDER BY s.student_id,p.placement_id;
```


## Day 10, Q146 — Create a score quality report

Missing scores do not count as marked failures.

```sql
SELECT COUNT(*) AS attempts,COUNT(score) AS marked,SUM(score IS NULL) AS missing,SUM(score<60) AS marked_below_60 FROM assessments;
```


## Day 10, Q147 — Find people without successful payments

The result includes students with no receipts as well as students whose receipts all failed.

```sql
SELECT s.student_id,s.student_name FROM students s WHERE NOT EXISTS(SELECT 1 FROM payments p WHERE p.student_id=s.student_id AND p.payment_status='success') ORDER BY s.student_id;
```


## Day 10, Q148 — Reconcile enrollment totals

The category counts should sum to the total because the CHECK constraint restricts the stored states.

```sql
SELECT COUNT(*) AS enrollments,SUM(status='active') AS active,SUM(status='completed') AS completed,SUM(status='cancelled') AS cancelled FROM enrollments;
```


## Day 10, Q149 — Identify pending offers needing follow-up

The report orders the oldest pending offers first without inventing a response deadline.

```sql
SELECT p.placement_id,s.student_name,c.company_name,p.offered_on FROM placements p JOIN students s ON s.student_id=p.student_id JOIN companies c ON c.company_id=p.company_id WHERE p.offer_status='pending' ORDER BY p.offered_on,p.placement_id;
```


## Day 10, Q150 — Summarise coverage gaps

These independent checks expose intended boundary cases in the synthetic dataset.

```sql
SELECT (SELECT COUNT(*) FROM departments d WHERE NOT EXISTS(SELECT 1 FROM students s WHERE s.department_id=d.department_id)) AS empty_departments,(SELECT COUNT(*) FROM courses c WHERE NOT EXISTS(SELECT 1 FROM enrollments e WHERE e.course_id=c.course_id)) AS unused_courses,(SELECT COUNT(*) FROM students s WHERE NOT EXISTS(SELECT 1 FROM enrollments e WHERE e.student_id=s.student_id)) AS unenrolled_students;
```

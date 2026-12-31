USE py_mysql_lab;

-- Q031: Build a display label
-- CONCAT creates a derived label. It does not store a new column.
SELECT student_id,CONCAT(student_name,' (',city,')') AS label FROM students ORDER BY student_id;

-- Q032: Normalise display case
-- Case conversion is useful for display, but identity rules should use a deliberate collation or normalisation policy.
SELECT student_id,UPPER(student_name) AS upper_name,LOWER(email) AS lower_email FROM students ORDER BY student_id;

-- Q033: Measure character length
-- CHAR_LENGTH counts characters, while LENGTH counts bytes.
SELECT student_id,CHAR_LENGTH(student_name) AS name_characters FROM students ORDER BY student_id;

-- Q034: Extract the email domain
-- The data uses example.invalid addresses and contains no real contact details.
SELECT student_id,SUBSTRING_INDEX(email,'@',-1) AS email_domain FROM students ORDER BY student_id;

-- Q035: Trim an incoming value
-- TRIM removes surrounding spaces. Cleaning data should follow a defined input contract.
SELECT TRIM('  Python  ') AS cleaned_value;

-- Q036: Replace a label fragment
-- Replacement produces result text without mutating the course record.
SELECT course_id,REPLACE(course_name,'Introduction','Intro') AS short_name FROM courses ORDER BY course_id;

-- Q037: Round an adjusted fee
-- The factor is a classroom arithmetic assumption, not tax advice or an asserted applicable rate.
SELECT course_id,ROUND(fee*1.18,2) AS illustrative_total FROM courses ORDER BY course_id;

-- Q038: Extract date components
-- Date functions operate on DATE values rather than parsing display strings manually.
SELECT student_id,YEAR(joined_on) AS joined_year,MONTH(joined_on) AS joined_month FROM students ORDER BY student_id;

-- Q039: Format a date
-- Display formatting returns text. Keep dates as dates for comparisons.
SELECT student_id,DATE_FORMAT(joined_on,'%d-%m-%Y') AS joined_label FROM students ORDER BY student_id;

-- Q040: Compute elapsed days at a fixed date
-- A fixed reference date keeps the sample result reproducible.
SELECT student_id,DATEDIFF('2026-12-22',joined_on) AS days_since_joining FROM students ORDER BY student_id;

-- Q041: Find an expected completion date
-- Thirty calendar days is a teaching assumption, not a stored course schedule.
SELECT enrollment_id,DATE_ADD(enrolled_on,INTERVAL 30 DAY) AS illustrative_due_date FROM enrollments ORDER BY enrollment_id;

-- Q042: Label missing phone values
-- COALESCE supplies a display fallback. It does not repair the underlying missing value.
SELECT student_id,COALESCE(phone,'Not provided') AS phone_label FROM students ORDER BY student_id;

-- Q043: Create a CGPA category
-- CASE branches stop at the first matching condition. These bands are classroom examples.
SELECT student_id,cgpa,CASE WHEN cgpa>=8 THEN 'High' WHEN cgpa>=7 THEN 'Developing' ELSE 'Needs support' END AS band FROM students ORDER BY student_id;

-- Q044: Avoid division by zero
-- NULLIF changes a zero denominator to NULL. A report should explain why a ratio is unavailable.
SELECT 10/NULLIF(0,0) AS protected_ratio;

-- Q045: Extract a value from JSON
-- JSON functions are MySQL features. A JSON document does not replace relational keys and constraints.
SELECT JSON_UNQUOTE(JSON_EXTRACT('{"topic":"MySQL","day":3}','$.topic')) AS topic;

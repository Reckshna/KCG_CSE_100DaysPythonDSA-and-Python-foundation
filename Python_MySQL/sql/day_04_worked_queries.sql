USE py_mysql_lab;

-- Q046: Count students by city
-- The result grain is now one row per city.
SELECT city,COUNT(*) AS students FROM students GROUP BY city ORDER BY city;

-- Q047: Count students by department
-- Grouping by an identifier avoids grouping unrelated same-named entities.
SELECT department_id,COUNT(*) AS students FROM students GROUP BY department_id ORDER BY department_id;

-- Q048: Average CGPA by department
-- AVG summarises numeric values; rounding is for presentation.
SELECT department_id,ROUND(AVG(cgpa),2) AS average_cgpa FROM students GROUP BY department_id ORDER BY department_id;

-- Q049: Compare total and present counts
-- COUNT(column) ignores NULL while COUNT(*) counts rows.
SELECT COUNT(*) AS rows_total,COUNT(phone) AS present_phones,COUNT(*)-COUNT(phone) AS missing_phones FROM students;

-- Q050: Summarise all marked attempts
-- Aggregates ignore NULL scores. These are attempts, not one final mark per student.
SELECT MIN(score) AS lowest,MAX(score) AS highest,ROUND(AVG(score),2) AS average FROM assessments;

-- Q051: Collect successful amounts
-- Filter receipt status before aggregation.
SELECT SUM(amount) AS collected FROM payments WHERE payment_status='success';

-- Q052: Separate payment states
-- A grouped amount by state should not be labelled total collected cash.
SELECT payment_status,COUNT(*) AS payments,SUM(amount) AS amount FROM payments GROUP BY payment_status ORDER BY payment_status;

-- Q053: Filter groups with HAVING
-- HAVING tests grouped results. WHERE filters source rows.
SELECT department_id,COUNT(*) AS students FROM students GROUP BY department_id HAVING COUNT(*)>=10 ORDER BY department_id;

-- Q054: Count qualifying students conditionally
-- Conditional aggregation retains groups even when their qualifying count is zero.
SELECT department_id,SUM(CASE WHEN cgpa>=8 THEN 1 ELSE 0 END) AS cgpa_at_least_8 FROM students GROUP BY department_id ORDER BY department_id;

-- Q055: Count unique assessed students
-- Two attempts must not count the same learner twice.
SELECT course_id,COUNT(DISTINCT student_id) AS assessed_students FROM assessments GROUP BY course_id ORDER BY course_id;

-- Q056: Find each students course count
-- The source table has one row per student-course enrollment.
SELECT student_id,COUNT(*) AS enrollments FROM enrollments GROUP BY student_id ORDER BY student_id;

-- Q057: Summarise enrollment states per course
-- Every selected nonaggregate grouping attribute belongs to the GROUP BY.
SELECT course_id,status,COUNT(*) AS enrollments FROM enrollments GROUP BY course_id,status ORDER BY course_id,status;

-- Q058: Build monthly cash totals
-- Group by both year and month to avoid merging different years.
SELECT DATE_FORMAT(paid_on,'%Y-%m') AS month,SUM(amount) AS collected FROM payments WHERE payment_status='success' GROUP BY DATE_FORMAT(paid_on,'%Y-%m') ORDER BY month;

-- Q059: Build a score histogram
-- Exclude missing scores explicitly so ELSE does not classify them as low marks.
SELECT CASE WHEN score>=80 THEN '80-100' WHEN score>=60 THEN '60-79' ELSE 'Below 60' END AS band,COUNT(*) AS attempts FROM assessments WHERE score IS NOT NULL GROUP BY band ORDER BY band;

-- Q060: Find repeated assessment opportunities
-- Several attempts are allowed; the unique key includes attempt_no.
SELECT student_id,course_id,COUNT(*) AS attempts FROM assessments GROUP BY student_id,course_id HAVING COUNT(*)>1 ORDER BY student_id,course_id;

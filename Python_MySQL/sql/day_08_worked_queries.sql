USE py_mysql_lab;

-- Q106: Select the latest mark with a window
-- Latest score can be NULL. The report must choose whether to exclude, flag, or impute it.
WITH latest AS (SELECT a.*,ROW_NUMBER() OVER(PARTITION BY student_id,course_id ORDER BY attempt_no DESC) AS rn FROM assessments a) SELECT student_id,course_id,score FROM latest WHERE rn=1 ORDER BY student_id,course_id;

-- Q107: Calculate change between attempts
-- Missing predecessor or missing score produces a NULL change, not an invented zero.
SELECT student_id,course_id,attempt_no,score,score-LAG(score) OVER(PARTITION BY student_id,course_id ORDER BY attempt_no) AS change_in_score FROM assessments ORDER BY student_id,course_id,attempt_no;

-- Q108: Use a three-row moving average
-- This is a three-attempt demonstration ordered by ID, not a three-day time window.
SELECT assessment_id,score,ROUND(AVG(score) OVER(ORDER BY assessment_id ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),2) AS moving_average FROM assessments ORDER BY assessment_id;

-- Q109: Compute cumulative course enrollments
-- The frame grows within each course and respects deterministic event order.
SELECT enrollment_id,course_id,enrolled_on,COUNT(*) OVER(PARTITION BY course_id ORDER BY enrolled_on,enrollment_id ROWS UNBOUNDED PRECEDING) AS running_enrollments FROM enrollments ORDER BY course_id,enrolled_on,enrollment_id;

-- Q110: Find best marked score per student
-- An unassessed student remains with a NULL maximum.
SELECT s.student_id,MAX(a.score) AS best_score FROM students s LEFT JOIN assessments a ON a.student_id=s.student_id GROUP BY s.student_id ORDER BY s.student_id;

-- Q111: Compare attempts with a pivot
-- Conditional aggregation pivots the known two attempt labels into columns.
SELECT student_id,course_id,MAX(CASE WHEN attempt_no=1 THEN score END) AS attempt_1,MAX(CASE WHEN attempt_no=2 THEN score END) AS attempt_2 FROM assessments GROUP BY student_id,course_id ORDER BY student_id,course_id;

-- Q112: Show scored and unscored attempts per course
-- In MySQL a Boolean expression can contribute 0 or 1 to SUM.
SELECT course_id,COUNT(*) AS total_attempts,COUNT(score) AS marked_attempts,SUM(score IS NULL) AS unmarked_attempts FROM assessments GROUP BY course_id ORDER BY course_id;

-- Q113: Calculate department support counts
-- The bins are disjoint and cover all nonnull CGPAs.
SELECT department_id,SUM(cgpa<7) AS below_7,SUM(cgpa>=7 AND cgpa<8) AS from_7_to_below_8,SUM(cgpa>=8) AS at_least_8 FROM students GROUP BY department_id ORDER BY department_id;

-- Q114: Compute accepted-offer package averages
-- The population is accepted offers. A student-level report would first define how to resolve multiple offers.
SELECT company_id,COUNT(*) AS accepted_offers,ROUND(AVG(package_lpa),2) AS average_lpa FROM placements WHERE offer_status='accepted' GROUP BY company_id ORDER BY company_id;

-- Q115: Find the highest offer ties per company
-- Ties remain and all offer states are included in this particular question.
WITH ranked AS (SELECT p.*,DENSE_RANK() OVER(PARTITION BY company_id ORDER BY package_lpa DESC) AS rnk FROM placements p) SELECT company_id,student_id,package_lpa FROM ranked WHERE rnk=1 ORDER BY company_id,student_id;

-- Q116: Sum receipts by method and month
-- The output grain combines method and calendar month.
SELECT payment_method,DATE_FORMAT(paid_on,'%Y-%m') AS month,SUM(amount) AS collected FROM payments WHERE payment_status='success' GROUP BY payment_method,DATE_FORMAT(paid_on,'%Y-%m') ORDER BY month,payment_method;

-- Q117: Create an eligibility reason
-- Branch priority gives inactive status precedence. The threshold is only a teaching rule.
SELECT student_id,CASE WHEN active=0 THEN 'Inactive' WHEN cgpa<7 THEN 'CGPA below 7' ELSE 'Eligible for demo' END AS reason FROM students ORDER BY student_id;

-- Q118: Find assessed students with a missing mark
-- A student appears once even when several attempts are unmarked.
SELECT DISTINCT student_id FROM assessments WHERE score IS NULL ORDER BY student_id;

-- Q119: Separate billing and cash in one report
-- Independent child aggregates prevent payment-by-enrollment multiplication. Negative balances indicate a credit under this simplified billing model.
WITH billed AS (SELECT e.student_id,SUM(c.fee) AS fee_total FROM enrollments e JOIN courses c ON c.course_id=e.course_id WHERE e.status<>'cancelled' GROUP BY e.student_id), paid AS (SELECT student_id,SUM(amount) AS paid_total FROM payments WHERE payment_status='success' GROUP BY student_id) SELECT s.student_id,COALESCE(b.fee_total,0) AS billed,COALESCE(p.paid_total,0) AS paid,COALESCE(b.fee_total,0)-COALESCE(p.paid_total,0) AS balance FROM students s LEFT JOIN billed b ON b.student_id=s.student_id LEFT JOIN paid p ON p.student_id=s.student_id ORDER BY s.student_id;

-- Q120: Make a compact marked-course summary
-- GROUP_CONCAT output has a session length limit. Use rows rather than a giant string for application data.
SELECT course_id,GROUP_CONCAT(DISTINCT student_id ORDER BY student_id SEPARATOR ',') AS marked_student_ids FROM assessments WHERE score IS NOT NULL GROUP BY course_id ORDER BY course_id;

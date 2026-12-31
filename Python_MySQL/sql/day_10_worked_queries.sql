USE py_mysql_lab;

-- Q136: Produce a student-directory report
-- This stable one-row-per-student result is suitable for CSV export.
SELECT s.student_id,s.student_name,d.department_name,s.city,s.cgpa,s.active FROM students s JOIN departments d ON d.department_id=s.department_id ORDER BY s.student_id;

-- Q137: Summarise the training dashboard
-- Independent scalar aggregates avoid a many-to-many join of unrelated facts.
SELECT (SELECT COUNT(*) FROM students) AS students,(SELECT COUNT(*) FROM enrollments WHERE status<>'cancelled') AS noncancelled_enrollments,(SELECT COUNT(DISTINCT student_id) FROM placements WHERE offer_status='accepted') AS placed_students,(SELECT COALESCE(SUM(amount),0) FROM payments WHERE payment_status='success') AS cash_collected;

-- Q138: Compute department placement rates
-- Denominator: all students in each department. Empty departments have an undefined percentage, displayed as NULL.
SELECT d.department_id,d.department_name,COUNT(DISTINCT s.student_id) AS students,COUNT(DISTINCT CASE WHEN p.offer_status='accepted' THEN s.student_id END) AS placed,ROUND(100*COUNT(DISTINCT CASE WHEN p.offer_status='accepted' THEN s.student_id END)/NULLIF(COUNT(DISTINCT s.student_id),0),2) AS placement_pct FROM departments d LEFT JOIN students s ON s.department_id=d.department_id LEFT JOIN placements p ON p.student_id=s.student_id GROUP BY d.department_id,d.department_name ORDER BY d.department_id;

-- Q139: Build the support shortlist
-- This is an illustrative support rule, not a real placement policy.
SELECT s.student_id,s.student_name,s.cgpa FROM students s WHERE s.active=1 AND s.cgpa<7 AND NOT EXISTS(SELECT 1 FROM placements p WHERE p.student_id=s.student_id AND p.offer_status='accepted') ORDER BY s.cgpa,s.student_id;

-- Q140: Report marked latest-attempt averages
-- The latest-attempt population is explicit. Missing latest marks are not replaced with earlier scores.
WITH latest AS (SELECT a.*,ROW_NUMBER() OVER(PARTITION BY student_id,course_id ORDER BY attempt_no DESC) AS rn FROM assessments a) SELECT course_id,COUNT(*) AS latest_attempts,COUNT(score) AS marked_latest,ROUND(AVG(score),2) AS average_latest FROM latest WHERE rn=1 GROUP BY course_id ORDER BY course_id;

-- Q141: Compare first and final marked results
-- Only complete pairs support a measured change.
WITH paired AS (SELECT student_id,course_id,MAX(CASE WHEN attempt_no=1 THEN score END) AS first_score,MAX(CASE WHEN attempt_no=2 THEN score END) AS second_score FROM assessments GROUP BY student_id,course_id) SELECT student_id,course_id,first_score,second_score,second_score-first_score AS improvement FROM paired WHERE first_score IS NOT NULL AND second_score IS NOT NULL ORDER BY improvement DESC,student_id,course_id;

-- Q142: Summarise cash by student city
-- Paying-student count is distinct, while the amount sums every successful receipt.
SELECT s.city,COUNT(DISTINCT s.student_id) AS paying_students,SUM(p.amount) AS cash_collected FROM payments p JOIN students s ON s.student_id=p.student_id WHERE p.payment_status='success' GROUP BY s.city ORDER BY cash_collected DESC,s.city;

-- Q143: Find active students with no course
-- No enrollment at all is different from no active enrollment.
SELECT s.student_id,s.student_name FROM students s WHERE s.active=1 AND NOT EXISTS(SELECT 1 FROM enrollments e WHERE e.student_id=s.student_id) ORDER BY s.student_id;

-- Q144: Rank course demand
-- This counts all enrollment states. Change the source predicate if the business question requires only active demand.
WITH demand AS (SELECT c.course_id,c.course_name,COUNT(e.enrollment_id) AS enrollments FROM courses c LEFT JOIN enrollments e ON e.course_id=c.course_id GROUP BY c.course_id,c.course_name) SELECT *,DENSE_RANK() OVER(ORDER BY enrollments DESC) AS demand_rank FROM demand ORDER BY demand_rank,course_id;

-- Q145: List accepted offers for export
-- One row means one accepted offer, so a later student with two offers would occupy two rows.
SELECT s.student_id,s.student_name,c.company_name,p.package_lpa,p.offered_on FROM placements p JOIN students s ON s.student_id=p.student_id JOIN companies c ON c.company_id=p.company_id WHERE p.offer_status='accepted' ORDER BY s.student_id,p.placement_id;

-- Q146: Create a score quality report
-- Missing scores do not count as marked failures.
SELECT COUNT(*) AS attempts,COUNT(score) AS marked,SUM(score IS NULL) AS missing,SUM(score<60) AS marked_below_60 FROM assessments;

-- Q147: Find people without successful payments
-- The result includes students with no receipts as well as students whose receipts all failed.
SELECT s.student_id,s.student_name FROM students s WHERE NOT EXISTS(SELECT 1 FROM payments p WHERE p.student_id=s.student_id AND p.payment_status='success') ORDER BY s.student_id;

-- Q148: Reconcile enrollment totals
-- The category counts should sum to the total because the CHECK constraint restricts the stored states.
SELECT COUNT(*) AS enrollments,SUM(status='active') AS active,SUM(status='completed') AS completed,SUM(status='cancelled') AS cancelled FROM enrollments;

-- Q149: Identify pending offers needing follow-up
-- The report orders the oldest pending offers first without inventing a response deadline.
SELECT p.placement_id,s.student_name,c.company_name,p.offered_on FROM placements p JOIN students s ON s.student_id=p.student_id JOIN companies c ON c.company_id=p.company_id WHERE p.offer_status='pending' ORDER BY p.offered_on,p.placement_id;

-- Q150: Summarise coverage gaps
-- These independent checks expose intended boundary cases in the synthetic dataset.
SELECT (SELECT COUNT(*) FROM departments d WHERE NOT EXISTS(SELECT 1 FROM students s WHERE s.department_id=d.department_id)) AS empty_departments,(SELECT COUNT(*) FROM courses c WHERE NOT EXISTS(SELECT 1 FROM enrollments e WHERE e.course_id=c.course_id)) AS unused_courses,(SELECT COUNT(*) FROM students s WHERE NOT EXISTS(SELECT 1 FROM enrollments e WHERE e.student_id=s.student_id)) AS unenrolled_students;

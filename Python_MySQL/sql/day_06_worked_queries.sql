USE py_mysql_lab;

-- Q076: Find above-average CGPA
-- The scalar subquery produces a single threshold.
SELECT student_id,student_name,cgpa FROM students WHERE cgpa>(SELECT AVG(cgpa) FROM students) ORDER BY student_id;

-- Q077: Find enrollment existence
-- EXISTS answers a Boolean question without multiplying parent rows.
SELECT s.student_id,s.student_name FROM students s WHERE EXISTS(SELECT 1 FROM enrollments e WHERE e.student_id=s.student_id) ORDER BY s.student_id;

-- Q078: Find missing successful receipts
-- NOT EXISTS avoids the NULL sensitivity of NOT IN with nullable subquery outputs.
SELECT s.student_id FROM students s WHERE NOT EXISTS(SELECT 1 FROM payments p WHERE p.student_id=s.student_id AND p.payment_status='success') ORDER BY s.student_id;

-- Q079: Find above-department-average students
-- The correlated threshold changes with the outer row department.
SELECT s.student_id,s.department_id,s.cgpa FROM students s WHERE s.cgpa>(SELECT AVG(t.cgpa) FROM students t WHERE t.department_id=s.department_id) ORDER BY s.student_id;

-- Q080: Find courses attended by one learner
-- IN uses a one-column collection supplied by the subquery.
SELECT course_id,course_name FROM courses WHERE course_id IN (SELECT course_id FROM enrollments WHERE student_id=1) ORDER BY course_id;

-- Q081: Find highest-scoring attempts
-- Equality to MAX returns every tie, rather than an arbitrary single row.
SELECT assessment_id,score FROM assessments WHERE score=(SELECT MAX(score) FROM assessments) ORDER BY assessment_id;

-- Q082: Find students without an offer
-- Absence of any offer differs from absence of an accepted offer.
SELECT s.student_id FROM students s WHERE NOT EXISTS(SELECT 1 FROM placements p WHERE p.student_id=s.student_id) ORDER BY s.student_id;

-- Q083: Find unused courses
-- An anti-existence query returns parent entities with no child fact.
SELECT c.course_id,c.course_name FROM courses c WHERE NOT EXISTS(SELECT 1 FROM enrollments e WHERE e.course_id=c.course_id) ORDER BY c.course_id;

-- Q084: Aggregate a derived payment table
-- The denominator here is students with successful payments, not all 40 students.
SELECT AVG(t.total_paid) AS average_paying_student_total FROM (SELECT student_id,SUM(amount) AS total_paid FROM payments WHERE payment_status='success' GROUP BY student_id) t;

-- Q085: Find the second distinct CGPA
-- A distinct rank differs from the second row after sorting.
SELECT MAX(cgpa) AS second_distinct_cgpa FROM students WHERE cgpa<(SELECT MAX(cgpa) FROM students);

-- Q086: Pick the latest assessment attempt
-- The unique key makes the latest attempt number unambiguous within each student-course pair.
SELECT a.assessment_id,a.student_id,a.course_id,a.attempt_no,a.score FROM assessments a WHERE a.attempt_no=(SELECT MAX(b.attempt_no) FROM assessments b WHERE b.student_id=a.student_id AND b.course_id=a.course_id) ORDER BY a.student_id,a.course_id;

-- Q087: Calculate each students successful cash
-- COALESCE makes the absence of qualifying receipts display as zero.
SELECT s.student_id,COALESCE((SELECT SUM(p.amount) FROM payments p WHERE p.student_id=s.student_id AND p.payment_status='success'),0) AS total_paid FROM students s ORDER BY s.student_id;

-- Q088: Compare course price with average price
-- This threshold describes catalogue fees, not a student bill.
SELECT course_id,course_name,fee FROM courses WHERE fee>(SELECT AVG(fee) FROM courses) ORDER BY course_id;

-- Q089: Require all three enrollment conditions
-- Independent EXISTS checks express requirements without cross-multiplying matching rows.
SELECT s.student_id FROM students s WHERE EXISTS(SELECT 1 FROM enrollments e WHERE e.student_id=s.student_id AND e.course_id=1) AND EXISTS(SELECT 1 FROM enrollments e WHERE e.student_id=s.student_id AND e.course_id=2) AND s.active=1 ORDER BY s.student_id;

-- Q090: Find companies without accepted offers
-- A company can have offer rows yet no accepted offers.
SELECT c.company_id,c.company_name FROM companies c WHERE NOT EXISTS(SELECT 1 FROM placements p WHERE p.company_id=c.company_id AND p.offer_status='accepted') ORDER BY c.company_id;

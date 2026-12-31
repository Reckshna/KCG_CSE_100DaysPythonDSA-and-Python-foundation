USE py_mysql_lab;

-- Q061: Attach department names
-- Join a many-row student table to a one-row-per-department lookup.
SELECT s.student_id,s.student_name,d.department_name FROM students s JOIN departments d ON d.department_id=s.department_id ORDER BY s.student_id;

-- Q062: Show named enrollments
-- The output grain stays one row per enrollment.
SELECT e.enrollment_id,s.student_name,c.course_name,e.status FROM enrollments e JOIN students s ON s.student_id=e.student_id JOIN courses c ON c.course_id=e.course_id ORDER BY e.enrollment_id;

-- Q063: Preserve students with no enrollments
-- Count the child key rather than COUNT(*) on a left join.
SELECT s.student_id,COUNT(e.enrollment_id) AS courses FROM students s LEFT JOIN enrollments e ON e.student_id=s.student_id GROUP BY s.student_id ORDER BY s.student_id;

-- Q064: Find students without enrollments
-- The NULL child key identifies an unmatched parent.
SELECT s.student_id,s.student_name FROM students s LEFT JOIN enrollments e ON e.student_id=s.student_id WHERE e.enrollment_id IS NULL ORDER BY s.student_id;

-- Q065: Keep empty departments
-- A department with no students remains with count zero.
SELECT d.department_name,COUNT(s.student_id) AS students FROM departments d LEFT JOIN students s ON s.department_id=d.department_id GROUP BY d.department_id,d.department_name ORDER BY d.department_id;

-- Q066: Keep courses without enrollments
-- Start with the entity whose zero-result rows must survive.
SELECT c.course_name,COUNT(e.enrollment_id) AS enrollments FROM courses c LEFT JOIN enrollments e ON e.course_id=c.course_id GROUP BY c.course_id,c.course_name ORDER BY c.course_id;

-- Q067: Attach names to successful receipts
-- The row count remains the number of successful payment records.
SELECT p.payment_id,s.student_name,p.amount FROM payments p JOIN students s ON s.student_id=p.student_id WHERE p.payment_status='success' ORDER BY p.payment_id;

-- Q068: Read named offers
-- An offer fact joins to student and company dimensions.
SELECT p.placement_id,s.student_name,c.company_name,p.package_lpa,p.offer_status FROM placements p JOIN students s ON s.student_id=p.student_id JOIN companies c ON c.company_id=p.company_id ORDER BY p.placement_id;

-- Q069: Count offers including companies with zero
-- An unmatched company must not acquire a phantom offer count.
SELECT c.company_name,COUNT(p.placement_id) AS offers FROM companies c LEFT JOIN placements p ON p.company_id=c.company_id GROUP BY c.company_id,c.company_name ORDER BY c.company_id;

-- Q070: Filter matching children in ON
-- Placing the child filter in ON retains students with zero completed courses.
SELECT s.student_id,COUNT(e.enrollment_id) AS completed FROM students s LEFT JOIN enrollments e ON e.student_id=s.student_id AND e.status='completed' GROUP BY s.student_id ORDER BY s.student_id;

-- Q071: Count marked attempts per course
-- COUNT(score) excludes missing marks and preserves courses with zero marked attempts.
SELECT c.course_name,COUNT(a.score) AS marked_attempts FROM courses c LEFT JOIN assessments a ON a.course_id=c.course_id GROUP BY c.course_id,c.course_name ORDER BY c.course_id;

-- Q072: Count distinct students with accepted offers
-- Distinct student counts remain correct if multiple accepted offers are introduced later.
SELECT d.department_name,COUNT(DISTINCT p.student_id) AS placed_students FROM departments d LEFT JOIN students s ON s.department_id=d.department_id LEFT JOIN placements p ON p.student_id=s.student_id AND p.offer_status='accepted' GROUP BY d.department_id,d.department_name ORDER BY d.department_id;

-- Q073: Pair students in the same city
-- The strict ID ordering avoids self-pairs and reversed duplicate pairs.
SELECT a.student_id AS first_id,b.student_id AS second_id,a.city FROM students a JOIN students b ON a.city=b.city AND a.student_id<b.student_id ORDER BY first_id,second_id;

-- Q074: Create a small cross join
-- A cross join deliberately produces every combination, here 5*6 rows.
SELECT d.department_name,c.course_name FROM departments d CROSS JOIN courses c ORDER BY d.department_id,c.course_id;

-- Q075: Read accepted local-company offers
-- The company-city condition refers to the company alias, not the student city.
SELECT s.student_id,s.student_name,c.company_name FROM placements p JOIN students s ON s.student_id=p.student_id JOIN companies c ON c.company_id=p.company_id WHERE p.offer_status='accepted' AND c.city='Chennai' ORDER BY s.student_id,c.company_id;

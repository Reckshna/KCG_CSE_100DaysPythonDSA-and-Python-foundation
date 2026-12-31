USE py_mysql_lab;

-- Q091: Name a filtered dataset
-- A CTE names a statement-scoped result. It is not automatically a stored table.
WITH eligible AS (SELECT student_id,student_name,cgpa FROM students WHERE active=1 AND cgpa>=8) SELECT * FROM eligible ORDER BY student_id;

-- Q092: Join a named aggregate
-- Aggregate children to one row per student before joining to students.
WITH paid AS (SELECT student_id,SUM(amount) AS total_paid FROM payments WHERE payment_status='success' GROUP BY student_id) SELECT s.student_id,COALESCE(p.total_paid,0) AS total_paid FROM students s LEFT JOIN paid p ON p.student_id=s.student_id ORDER BY s.student_id;

-- Q093: Number a sorted class
-- ROW_NUMBER assigns distinct positions; the student ID resolves ties deterministically.
SELECT student_id,cgpa,ROW_NUMBER() OVER(ORDER BY cgpa DESC,student_id) AS position_no FROM students ORDER BY position_no;

-- Q094: Compare rank and dense rank
-- RANK leaves gaps after ties; DENSE_RANK does not.
SELECT student_id,cgpa,RANK() OVER(ORDER BY cgpa DESC) AS rank_no,DENSE_RANK() OVER(ORDER BY cgpa DESC) AS dense_rank_no FROM students ORDER BY cgpa DESC,student_id;

-- Q095: Rank within departments
-- PARTITION BY resets the ranking within each department.
SELECT student_id,department_id,cgpa,DENSE_RANK() OVER(PARTITION BY department_id ORDER BY cgpa DESC) AS dept_rank FROM students ORDER BY department_id,dept_rank,student_id;

-- Q096: Select two students per department
-- Filter a window result in an outer query. MySQL does not offer QUALIFY here.
WITH ranked AS (SELECT student_id,department_id,cgpa,ROW_NUMBER() OVER(PARTITION BY department_id ORDER BY cgpa DESC,student_id) AS rn FROM students) SELECT * FROM ranked WHERE rn<=2 ORDER BY department_id,rn;

-- Q097: Retain top-two distinct score ties
-- A dense-rank limit may return more than two students because ties remain.
WITH ranked AS (SELECT student_id,department_id,cgpa,DENSE_RANK() OVER(PARTITION BY department_id ORDER BY cgpa DESC) AS dr FROM students) SELECT * FROM ranked WHERE dr<=2 ORDER BY department_id,dr,student_id;

-- Q098: Keep rows beside their department average
-- A window aggregate preserves individual rows, unlike GROUP BY.
SELECT student_id,department_id,cgpa,ROUND(AVG(cgpa) OVER(PARTITION BY department_id),2) AS dept_average FROM students ORDER BY student_id;

-- Q099: Compute a running cash total
-- An explicit ROWS frame and unique ordering avoid peer-group surprises.
SELECT payment_id,paid_on,amount,SUM(amount) OVER(ORDER BY paid_on,payment_id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_cash FROM payments WHERE payment_status='success' ORDER BY paid_on,payment_id;

-- Q100: Compare each payment with its predecessor
-- The first row in each partition has no predecessor, so LAG returns NULL.
SELECT payment_id,student_id,amount,LAG(amount) OVER(PARTITION BY student_id ORDER BY paid_on,payment_id) AS previous_amount FROM payments WHERE payment_status='success' ORDER BY student_id,paid_on,payment_id;

-- Q101: Read the next assessment score
-- LEAD looks ahead within the student-course partition.
SELECT student_id,course_id,attempt_no,score,LEAD(score) OVER(PARTITION BY student_id,course_id ORDER BY attempt_no) AS next_score FROM assessments ORDER BY student_id,course_id,attempt_no;

-- Q102: Calculate fee share
-- The denominator is the sum of catalogue prices, not revenue.
SELECT course_id,fee,ROUND(100*fee/SUM(fee) OVER(),2) AS catalogue_fee_share FROM courses ORDER BY course_id;

-- Q103: Build a small recursive sequence
-- The termination predicate bounds recursion and prevents an unbounded sequence.
WITH RECURSIVE numbers AS (SELECT 1 AS n UNION ALL SELECT n+1 FROM numbers WHERE n<10) SELECT n FROM numbers ORDER BY n;

-- Q104: Divide students into quartiles
-- NTILE balances row counts. Equal scores may land in different buckets.
SELECT student_id,cgpa,NTILE(4) OVER(ORDER BY cgpa DESC,student_id) AS quartile FROM students ORDER BY quartile,cgpa DESC,student_id;

-- Q105: Compare against the top departmental score
-- The ordering defines which value FIRST_VALUE sees first.
SELECT student_id,department_id,cgpa,FIRST_VALUE(cgpa) OVER(PARTITION BY department_id ORDER BY cgpa DESC,student_id) AS top_cgpa FROM students ORDER BY student_id;

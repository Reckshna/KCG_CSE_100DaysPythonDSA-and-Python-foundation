USE py_mysql_lab;

-- Q001: Check the server and selected database
-- A client connects to a running server. The database selected on that connection scopes unqualified table names.
SELECT VERSION() AS mysql_version, DATABASE() AS current_database;

-- Q002: Read every student column
-- The explicit ORDER BY gives stable classroom output. Prefer named columns in application contracts.
SELECT * FROM students ORDER BY student_id;

-- Q003: Project names and cities
-- Projection chooses columns. Selecting two columns does not remove any rows.
SELECT student_name,city FROM students ORDER BY student_id;

-- Q004: Rename output columns
-- An alias labels the result without changing the stored schema.
SELECT student_id AS roll_number,student_name AS learner FROM students ORDER BY student_id;

-- Q005: Count students
-- An aggregate without GROUP BY returns one summary row.
SELECT COUNT(*) AS students FROM students;

-- Q006: List distinct cities
-- DISTINCT applies to the entire selected row. It does not count occurrences.
SELECT DISTINCT city FROM students ORDER BY city;

-- Q007: Sort by name
-- A second ordering key makes ties deterministic.
SELECT student_id,student_name FROM students ORDER BY student_name,student_id;

-- Q008: Read the highest CGPAs
-- LIMIT follows sorting. A unique tiebreaker defines which tied records appear.
SELECT student_id,student_name,cgpa FROM students ORDER BY cgpa DESC,student_id LIMIT 5;

-- Q009: Calculate an annualised course estimate
-- This is an illustrative arithmetic projection, not collected revenue.
SELECT course_name,fee,fee*2 AS two_batch_fee FROM courses ORDER BY course_id;

-- Q010: Read departments
-- A small lookup table supplies the meaning of department identifiers.
SELECT department_id,department_name FROM departments ORDER BY department_id;

-- Q011: Read course durations
-- Column values have units. Duration here is teaching hours.
SELECT course_name,duration_hours FROM courses ORDER BY duration_hours,course_id;

-- Q012: Read company locations
-- A company city is a separate attribute from a student city.
SELECT company_name,city FROM companies ORDER BY company_id;

-- Q013: Read enrollment statuses
-- A stored category is data, while its permitted values belong to the schema contract.
SELECT DISTINCT status FROM enrollments ORDER BY status;

-- Q014: Paginate a stable list
-- OFFSET skips rows after ordering. Large offsets may become expensive.
SELECT student_id,student_name FROM students ORDER BY student_id LIMIT 5 OFFSET 5;

-- Q015: Read offer states
-- An offered placement is not automatically an accepted placement.
SELECT DISTINCT offer_status FROM placements ORDER BY offer_status;

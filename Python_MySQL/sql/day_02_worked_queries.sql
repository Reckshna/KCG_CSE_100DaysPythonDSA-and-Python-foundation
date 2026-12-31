USE py_mysql_lab;

-- Q016: Find Chennai students
-- WHERE chooses rows before any aggregation.
SELECT student_id,student_name FROM students WHERE city='Chennai' ORDER BY student_id;

-- Q017: Filter on a minimum CGPA
-- Comparison uses the numeric DECIMAL column.
SELECT student_id,student_name,cgpa FROM students WHERE cgpa>=8 ORDER BY student_id;

-- Q018: Combine conditions
-- AND requires both conditions to be true.
SELECT student_id,student_name FROM students WHERE city='Chennai' AND active=1 ORDER BY student_id;

-- Q019: Match either of two cities
-- IN expresses membership without repeating the left expression.
SELECT student_id,student_name,city FROM students WHERE city IN ('Chennai','Madurai') ORDER BY student_id;

-- Q020: Use an inclusive range
-- BETWEEN includes both endpoints.
SELECT student_id,cgpa FROM students WHERE cgpa BETWEEN 7 AND 8 ORDER BY student_id;

-- Q021: Find names beginning with S
-- The selected collation affects case sensitivity of text matching.
SELECT student_id,student_name FROM students WHERE student_name LIKE 'S%' ORDER BY student_id;

-- Q022: Find names containing an
-- A leading wildcard usually prevents a simple prefix index range.
SELECT student_id,student_name FROM students WHERE student_name LIKE '%an%' ORDER BY student_id;

-- Q023: Find missing phone values
-- NULL means absent or unknown. Use IS NULL, not = NULL.
SELECT student_id,student_name FROM students WHERE phone IS NULL ORDER BY student_id;

-- Q024: Find present phone values
-- An empty string would still be a present value; it differs from NULL.
SELECT student_id,phone FROM students WHERE phone IS NOT NULL ORDER BY student_id;

-- Q025: Exclude one city
-- The city column is NOT NULL here. NULL would not pass an ordinary inequality.
SELECT student_id,city FROM students WHERE city<>'Chennai' ORDER BY student_id;

-- Q026: Filter dates with a half-open interval
-- Half-open intervals work naturally for both DATE and later DATETIME schemas.
SELECT student_id,joined_on FROM students WHERE joined_on>='2026-02-01' AND joined_on<'2026-03-01' ORDER BY joined_on,student_id;

-- Q027: Preserve Boolean grouping
-- Parentheses make the intended relationship explicit.
SELECT student_id,city,cgpa FROM students WHERE (city='Chennai' OR city='Salem') AND cgpa>=8 ORDER BY student_id;

-- Q028: Find unmarked assessment attempts
-- A missing score must not silently become a real zero in every report.
SELECT assessment_id,student_id,course_id FROM assessments WHERE score IS NULL ORDER BY assessment_id;

-- Q029: Read only successful receipts
-- Collected cash includes successful receipts, not failed or pending payments.
SELECT payment_id,student_id,amount FROM payments WHERE payment_status='success' ORDER BY payment_id;

-- Q030: Show MySQL NULL-safe equality
-- Ordinary equality returns NULL for unknown operands. The MySQL <=> operator can compare NULL safely.
SELECT NULL=NULL AS ordinary_equality,NULL<=>NULL AS null_safe_equality;

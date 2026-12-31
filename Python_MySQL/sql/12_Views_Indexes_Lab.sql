USE py_mysql_lab;
-- DDL is explicit and may implicitly commit. Objects below use course-specific names.
CREATE OR REPLACE VIEW v_lab_student_directory AS
 SELECT s.student_id,s.student_name,d.department_name,s.cgpa FROM students s
 JOIN departments d ON d.department_id=s.department_id;
SELECT * FROM v_lab_student_directory ORDER BY student_id;
CREATE INDEX idx_lab_students_city_cgpa ON students(city,cgpa);
EXPLAIN SELECT student_id,cgpa FROM students WHERE city='Chennai' AND cgpa>=8;
SHOW INDEX FROM students;
DROP INDEX idx_lab_students_city_cgpa ON students;
DROP VIEW v_lab_student_directory;
-- Schema changes on the scratch table, followed by explicit cleanup.
ALTER TABLE practice_notes ADD COLUMN created_on DATE NULL;
SHOW COLUMNS FROM practice_notes;
ALTER TABLE practice_notes DROP COLUMN created_on;

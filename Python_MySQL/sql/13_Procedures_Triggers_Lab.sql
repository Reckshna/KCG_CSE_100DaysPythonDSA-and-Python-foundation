USE py_mysql_lab;
-- DELIMITER is a mysql client directive, not a SQL server statement.
-- Run this whole file in mysql client or Workbench script mode.
DELIMITER $$
CREATE PROCEDURE sp_lab_courses(IN p_student_id INT)
BEGIN
 SELECT e.course_id,c.course_name,e.status FROM enrollments e
 JOIN courses c ON c.course_id=e.course_id
 WHERE e.student_id=p_student_id ORDER BY e.course_id;
END$$
DELIMITER ;
CALL sp_lab_courses(1);
DROP PROCEDURE sp_lab_courses;
CREATE TABLE lab_note_audit (audit_id INT AUTO_INCREMENT PRIMARY KEY,note_id INT NOT NULL,action_name VARCHAR(20) NOT NULL);
DELIMITER $$
CREATE TRIGGER trg_lab_note_insert AFTER INSERT ON practice_notes FOR EACH ROW
BEGIN
 INSERT INTO lab_note_audit(note_id,action_name) VALUES(NEW.note_id,'insert');
END$$
DELIMITER ;
START TRANSACTION;
INSERT INTO practice_notes VALUES(930001,'Trigger test',1);
SELECT note_id,action_name FROM lab_note_audit ORDER BY audit_id;
ROLLBACK;
SELECT COUNT(*) AS audit_rows_after_rollback FROM lab_note_audit;
DROP TRIGGER trg_lab_note_insert;
DROP TABLE lab_note_audit;

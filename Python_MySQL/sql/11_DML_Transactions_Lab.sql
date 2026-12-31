USE py_mysql_lab;
-- DML changes only the scratch table and rolls back at the end.
START TRANSACTION;
INSERT INTO practice_notes VALUES(920001,'First transaction',2);
SELECT * FROM practice_notes WHERE note_id=920001;
SAVEPOINT before_change;
UPDATE practice_notes SET priority=5 WHERE note_id=920001;
SELECT * FROM practice_notes WHERE note_id=920001;
ROLLBACK TO SAVEPOINT before_change;
SELECT * FROM practice_notes WHERE note_id=920001;
DELETE FROM practice_notes WHERE note_id=920001;
SELECT COUNT(*) AS remaining_after_delete FROM practice_notes WHERE note_id=920001;
ROLLBACK;
SELECT COUNT(*) AS final_rows FROM practice_notes WHERE note_id=920001;
-- COMMIT would persist successful DML. The Python repository demonstrates it.
-- DDL such as CREATE/ALTER/TRUNCATE can implicitly commit; keep it outside this rollback exercise.

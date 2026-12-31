-- Optional local ADMIN example. Edit the placeholder password before execution.
-- The Docker route creates learner automatically; do not rerun this there.
CREATE USER 'learner'@'localhost' IDENTIFIED BY 'ReplaceWithLocalLearnerPassword';
GRANT SELECT,INSERT,UPDATE,DELETE,CREATE,DROP,ALTER,INDEX,CREATE VIEW,SHOW VIEW,TRIGGER,CREATE ROUTINE,ALTER ROUTINE,EXECUTE
 ON py_mysql_lab.* TO 'learner'@'localhost';
-- Host matching depends on how the local server sees the client connection.
-- An application in production should receive only the privileges it needs.

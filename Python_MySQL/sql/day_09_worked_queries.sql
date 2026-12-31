USE py_mysql_lab;

-- Q121: Read the session SQL mode
-- ONLY_FULL_GROUP_BY and strict modes affect validity and error handling. Do not disable them to hide a bad query.
SELECT @@SESSION.sql_mode AS sql_mode;

-- Q122: Read transaction settings
-- Connector settings can differ from command-line settings on another connection.
SELECT @@SESSION.autocommit AS autocommit,@@SESSION.transaction_isolation AS isolation_level;

-- Q123: Describe student columns
-- Metadata reveals actual nullability and types.
SHOW COLUMNS FROM students;

-- Q124: Read declared indexes
-- A unique constraint also requires an index. Avoid adding redundant indexes without checking metadata.
SHOW INDEX FROM enrollments;

-- Q125: Inspect the exact student DDL
-- The server output is authoritative for stored definitions, constraints, and engine.
SHOW CREATE TABLE students;

-- Q126: List classroom tables
-- Information_schema supports structured metadata inspection.
SELECT table_name,table_type FROM information_schema.tables WHERE table_schema=DATABASE() ORDER BY table_name;

-- Q127: List foreign-key relationships
-- Foreign keys describe referential integrity, not an automatic join query.
SELECT table_name,column_name,referenced_table_name,referenced_column_name FROM information_schema.key_column_usage WHERE table_schema=DATABASE() AND referenced_table_name IS NOT NULL ORDER BY table_name,ordinal_position;

-- Q128: Estimate a selective lookup
-- EXPLAIN describes the optimiser plan without returning the query result.
EXPLAIN SELECT student_id,student_name FROM students WHERE student_id=7;

-- Q129: Explain a prefix search
-- An index must exist and be useful before a prefix predicate can benefit from it.
EXPLAIN SELECT student_id FROM students WHERE student_name LIKE 'S%';

-- Q130: Explain an enrollment join
-- Join planning depends on indexes, cardinality estimates, and the predicates.
EXPLAIN SELECT s.student_id,e.course_id FROM students s JOIN enrollments e ON e.student_id=s.student_id WHERE s.student_id=5;

-- Q131: Inspect a JSON plan
-- JSON exposes plan details suitable for structured investigation.
EXPLAIN FORMAT=JSON SELECT student_id FROM students WHERE cgpa>=8;

-- Q132: Measure a read query plan
-- EXPLAIN ANALYZE actually executes the SELECT and reports timing and row counts. Timings vary by machine and cache.
EXPLAIN ANALYZE SELECT student_id FROM students WHERE student_id=7;

-- Q133: Check transaction engine availability
-- The course uses InnoDB for transactions and foreign keys.
SELECT engine,support,transactions FROM information_schema.engines WHERE engine='InnoDB';

-- Q134: Read the current account
-- The account used for privilege checks may differ from the supplied connection identity.
SELECT CURRENT_USER() AS privilege_account,USER() AS connection_identity;

-- Q135: Inspect per-column character settings
-- Only character columns have collations. This lab uses utf8mb4 for text.
SELECT column_name,data_type,collation_name FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='students' ORDER BY ordinal_position;

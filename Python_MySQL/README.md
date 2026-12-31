# Python with MySQL — 10-Day Course

A classroom-ready course with **10 detailed notebooks**, **150 worked MySQL queries**, an editable **43-slide PowerPoint**, synthetic data, write/object labs, and a Python reporting capstone.

Start with **SETUP.md**. Open the slide deck in **slides/MySQL_With_Python.pptx**. Keep the extracted folders together. Notebooks default to offline Python examples and clearly labelled saved MySQL results; live SQL requires your configured MySQL server.

## Daily route

| Day | Topic | Notebook | Worked SQL |
|---:|---|---|---|
| 01 | Foundations and the first connection | [Open](notebooks/Day_01_Foundations_and_the_first_connection.ipynb) | Q001–Q015 |
| 02 | Conditions, loops, filtering, and NULL | [Open](notebooks/Day_02_Conditions_loops_filtering_and_NULL.ipynb) | Q016–Q030 |
| 03 | Collections, functions, and SQL expressions | [Open](notebooks/Day_03_Collections_functions_and_SQL_expressions.ipynb) | Q031–Q045 |
| 04 | Grouping, modules, and exceptions | [Open](notebooks/Day_04_Grouping_modules_and_exceptions.ipynb) | Q046–Q060 |
| 05 | Relationships, joins, and row transformations | [Open](notebooks/Day_05_Relationships_joins_and_row_transformations.ipynb) | Q061–Q075 |
| 06 | Subqueries, files, and CSV reports | [Open](notebooks/Day_06_Subqueries_files_and_CSV_reports.ipynb) | Q076–Q090 |
| 07 | CTEs, window functions, and reusable classes | [Open](notebooks/Day_07_CTEs_window_functions_and_reusable_classes.ipynb) | Q091–Q105 |
| 08 | Transactions, writes, and assessment analytics | [Open](notebooks/Day_08_Transactions_writes_and_assessment_analytics.ipynb) | Q106–Q120 |
| 09 | Indexes, execution plans, and batch processing | [Open](notebooks/Day_09_Indexes_execution_plans_and_batch_processing.ipynb) | Q121–Q135 |
| 10 | Capstone: training reports with Python and MySQL | [Open](notebooks/Day_10_Capstone.ipynb) | Q136–Q150 |

## Included resources

- notebooks/: concept explanations, runnable Python examples, connected examples, 15 SQL queries per day, and practice tasks.
- sql/: schema, seed, daily query files, a complete 150-query script, transaction lab, view/index lab, procedure/trigger lab, and optional local account/reset examples.
- MySQL_150_Query_Workbook.md: readable query catalogue with explanations.
- data/: CSV tables, JSON fixtures, and the query catalogue.
- python/: configuration helpers, parameterised repository, rollback lab, capstone CLI, and local integration validator.
- outputs/: captured MySQL SELECT results and validation scope.
- DATA_DICTIONARY.md and EXERCISE_ANSWERS.md: metric definitions and practice guidance.
- slides/: editable PowerPoint with presenter notes and official references.

## Verification and limits

All 150 query-bank statements and the schema/seed executed with MySQL Community Server 8.4.13 in initialisation mode under a strict SQL mode. The harness captured 142 SELECT result sets. SHOW and most EXPLAIN outputs require live mode for inspection. DML rollback, views/index/ALTER, and single-statement-body procedure/trigger equivalents also executed, and core seed counts remained unchanged. The procedure/trigger classroom scripts use normal client DELIMITER wrappers.

This environment blocks database sockets, so live Connector/Python integration did not run here. The included python/validate_live.py performs those checks against the learner’s configured database. Saved result labels identify the reference context; they do not claim a connection to the local server. EXPLAIN timing and account metadata are environment-dependent.

Every notebook was executed in offline mode with its Python assertions enabled. The unfinished exercise prompts require independent student work. See outputs/VALIDATION.json for exact scope.

## Classroom delivery

Suggested daily session: 15 minutes of concepts, 20 minutes of Python, 30 minutes of SQL, and 15 minutes of practice. Advanced labs may need extra time. Pair students as query author and reviewer, rotating roles. Before execution, state the intended row grain and predict a result or boundary case.

The capstone produces a student directory, accepted-offer export, placement-rate report, and committed scratch-note CRUD. This pack supports learning and local demonstration rather than production deployment.

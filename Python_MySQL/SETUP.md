# Setup: Python with MySQL

Use Python 3.10 or later and MySQL 8.4 LTS for this course. MySQL runs separately from Python. The notebooks can display captured SQL results and execute their pure-Python examples offline. Live SQL and the capstone require a configured MySQL server.

## 1. Extract and prepare Python

Extract the whole ZIP, then open a terminal in the extracted `Python_MySQL_10_Day_Course` folder. Keep its subfolders together.

Windows PowerShell:

```powershell
py -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
Copy-Item .env.example .env
```

macOS or Linux:

```bash
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
cp .env.example .env
```

Use the virtual environment's Python for later commands. Activation is optional if the full interpreter path is used. In the commands below, `python` means that interpreter. Edit `.env` and choose local learner and administrator passwords. Never commit `.env`. The supplied loader reads simple `KEY=value` lines; it is not a general shell interpreter, and values are unquoted.

## 2A. Docker route

Install and start Docker Desktop (with its required OS virtualisation support) or Docker Engine with Compose. Docker is optional; the native-server route below also works.

From the course root:

```bash
docker compose up -d
docker compose ps
```

Wait for `healthy`. First startup initialises the server and seed data and may take longer than subsequent starts. The image initialisation scripts run only when the named data volume is empty.

The Compose file binds only local host port **3307**, forwarding it to the container's MySQL port 3306. `.env` should use host `127.0.0.1`, port `3307`, database `py_mysql_lab`, and user `learner`. Compose creates the learner account for this local schema. The passwords in `.env` must match the ones used when the volume was first initialised.

If 3307 is already occupied, change both the host-side Compose mapping and MYSQL_PORT. Do not change the container-side 3306 without also reconfiguring the server.

Stop without deleting course data:

```bash
docker compose down
```

To intentionally discard **all local classroom database edits**, `docker compose down -v` deletes this project's database volume. A later startup recreates the seed. This is a reset action, not a normal stop.

## 2B. Native MySQL route

Install MySQL Community Server 8.4 and optionally Workbench from the official downloads. Workbench is a client; ensure the MySQL server service is running.

Open the mysql client from the course root with a local administrator account:

```bash
mysql -u root -p
```

Inside the mysql prompt:

```sql
SOURCE sql/00_schema.sql;
SOURCE sql/01_seed.sql;
```

Run once on a fresh classroom schema. The script does not silently replace existing tables or duplicate seed records. `sql/00_optional_reset.sql` deliberately drops only `py_mysql_lab` if a full restart is intended. Run schema and seed again after that reset.

Create an appropriate learner account using `sql/14_Admin_Account_Example.sql`, first replacing the placeholder password and checking the local account-host mapping. That file is an optional administrator example, not an automatic notebook action. The learner needs schema-level DDL/routine privileges for the object labs; a production application normally needs fewer privileges.

Set `.env` to the native server's port, often **3306**, and the configured account. Keep the database as `py_mysql_lab`. Do not run the Docker initialisation route on top of an already seeded native server.

## 3. Verify a live connection

```bash
python python/validate_live.py
```

This checks all 150 query executions, key seed counts, parameter binding, note CRUD, and the rollback lab. It never resets the schema. It assumes the original seed; changes to student data can legitimately make the baseline assertions fail. Its temporary test note IDs are 910001–910003 and 940001; avoid using those for manual notes.

SQL object labs run separately in mysql or Workbench script mode:

```sql
SOURCE sql/12_Views_Indexes_Lab.sql;
SOURCE sql/13_Procedures_Triggers_Lab.sql;
```

These create and then explicitly remove their named lab objects. DDL can implicitly commit. Run the complete lab script; an interrupted run may leave an object requiring inspection and intentional cleanup. `DELIMITER` is a client directive for compound definitions, not a server statement.

## 4. Open notebooks

```bash
python -m jupyterlab
```

Choose the virtual environment's Python kernel and open Day 01. Default mode runs Python examples and displays saved MySQL SELECT results. Change `LIVE_MYSQL=False` to `True` in the notebook setup cell to query the configured server. Restart the kernel and run cells in order after changing modes. A saved result label always describes the reference execution rather than the current local database.

## 5. Run the capstone

Each command below is one terminal line:

```bash
python python/capstone.py --help
python python/capstone.py students --city Chennai --min-cgpa 8
python python/capstone.py export --query Q145 --output outputs/accepted_offers.csv
python python/capstone.py add-note 1001 "Revise LEFT JOIN" --priority 2
python python/capstone.py notes
python python/capstone.py update-note 1001 4
python python/capstone.py delete-note 1001
```

Note mutations commit. Report queries read the shared dataset. Available export report IDs are Q136 (directory), Q138 (department placement rate), and Q145 (accepted offers).

## Troubleshooting

| Symptom | First checks |
|---|---|
| Connection refused | Server running? Docker healthy? Correct host and port? |
| Access denied | Password, account host rule, and original Compose-volume credentials |
| Unknown database/table | Correct schema selected? Both schema and seed imported? |
| Duplicate key on seed | Seed already loaded; inspect rather than rerun blindly |
| Unread result found | Consume result rows before reusing an unbuffered cursor |
| Module not found | Install requirements into the same Python environment as the notebook kernel |
| Course root not found | Extract the full ZIP and launch from its root or notebooks folder |
| SQL mode error | Correct the grouping or type mismatch rather than disabling strict mode |

Official references: [MySQL 8.4 installation](https://dev.mysql.com/doc/refman/8.4/en/installing.html), [Connector/Python](https://dev.mysql.com/doc/connector-python/en/), [MySQL container image](https://hub.docker.com/_/mysql), and [Python venv](https://docs.python.org/3/library/venv.html).

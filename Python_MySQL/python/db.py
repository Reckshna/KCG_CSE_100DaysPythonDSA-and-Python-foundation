"""Connection helpers. Importing this module never opens a connection."""
import os
from contextlib import contextmanager
from pathlib import Path

def load_env(path=None):
    path=Path(path) if path else Path(__file__).resolve().parents[1]/'.env'
    if path.exists():
        for line in path.read_text().splitlines():
            line=line.strip()
            if line and not line.startswith('#') and '=' in line:
                key,value=line.split('=',1)
                os.environ.setdefault(key.strip(),value.strip())

def config():
    load_env()
    password=os.environ.get('MYSQL_PASSWORD')
    if password is None:
        raise RuntimeError('Set MYSQL_PASSWORD in .env or the environment before live execution.')
    settings=dict(host=os.getenv('MYSQL_HOST','127.0.0.1'),port=int(os.getenv('MYSQL_PORT','3307')),
        user=os.getenv('MYSQL_USER','learner'),password=password,
        database=os.getenv('MYSQL_DATABASE','py_mysql_lab'),connection_timeout=10,autocommit=False)
    if os.environ.get('MYSQL_UNIX_SOCKET'):
        settings['unix_socket']=os.environ['MYSQL_UNIX_SOCKET']
    return settings

@contextmanager
def connection():
    import mysql.connector
    conn=mysql.connector.connect(**config())
    try:
        yield conn
    finally:
        # Closing an uncommitted InnoDB transaction rolls it back.
        conn.close()

def select(sql,params=()):
    with connection() as conn:
        cursor=conn.cursor(dictionary=True)
        try:
            cursor.execute(sql,params)
            return cursor.fetchall()
        finally:
            cursor.close()

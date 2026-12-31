"""Rollback-based DML lab on practice_notes. Core student data remains unchanged."""
from db import connection

def run_lab():
    with connection() as conn:
        cur=conn.cursor()
        try:
            conn.start_transaction()
            cur.execute('INSERT INTO practice_notes(note_id,note_text,priority) VALUES (%s,%s,%s)',(910001,'Rollback example',2))
            cur.execute('SAVEPOINT before_priority')
            cur.execute('UPDATE practice_notes SET priority=%s WHERE note_id=%s',(5,910001))
            cur.execute('SELECT priority FROM practice_notes WHERE note_id=%s',(910001,))
            assert cur.fetchone()[0]==5
            cur.execute('ROLLBACK TO SAVEPOINT before_priority')
            cur.execute('SELECT priority FROM practice_notes WHERE note_id=%s',(910001,))
            assert cur.fetchone()[0]==2
            cur.executemany('INSERT INTO practice_notes(note_id,note_text,priority) VALUES (%s,%s,%s)',[(910002,'Batch A',1),(910003,'Batch B',3)])
            cur.execute('DELETE FROM practice_notes WHERE note_id=%s',(910003,))
            assert cur.rowcount==1
            conn.rollback()
            cur.execute('SELECT COUNT(*) FROM practice_notes WHERE note_id IN (910001,910002,910003)')
            assert cur.fetchone()[0]==0
            print('INSERT, UPDATE, DELETE, batch insert, savepoint, and rollback checks passed.')
        except Exception:
            conn.rollback();raise
        finally:cur.close()
if __name__=='__main__':run_lab()

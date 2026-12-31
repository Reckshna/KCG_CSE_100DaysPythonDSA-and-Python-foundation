"""Small repository for parameterised queries and classroom note CRUD."""
from db import connection,select

class TrainingRepository:
    def students_in_city(self,city,min_cgpa=0):
        return select('SELECT student_id,student_name,cgpa FROM students WHERE city=%s AND cgpa>=%s ORDER BY student_id',(city,min_cgpa))

    def add_note(self,note_id,text,priority=1):
        if not text or not 1<=priority<=5:
            raise ValueError('Supply note text and priority from 1 through 5.')
        with connection() as conn:
            cur=conn.cursor()
            try:
                cur.execute('INSERT INTO practice_notes(note_id,note_text,priority) VALUES (%s,%s,%s)',(note_id,text,priority))
                conn.commit()
            except Exception:
                conn.rollback()
                raise
            finally:
                cur.close()

    def list_notes(self):
        return select('SELECT note_id,note_text,priority FROM practice_notes ORDER BY note_id')

    def change_priority(self,note_id,priority):
        if not 1<=priority<=5: raise ValueError('Priority must be from 1 through 5.')
        return self._write('UPDATE practice_notes SET priority=%s WHERE note_id=%s',(priority,note_id))

    def delete_note(self,note_id):
        return self._write('DELETE FROM practice_notes WHERE note_id=%s',(note_id,))

    def _write(self,sql,params):
        with connection() as conn:
            cur=conn.cursor()
            try:
                cur.execute(sql,params)
                affected=cur.rowcount
                conn.commit()
                return affected
            except Exception:
                conn.rollback()
                raise
            finally:
                cur.close()

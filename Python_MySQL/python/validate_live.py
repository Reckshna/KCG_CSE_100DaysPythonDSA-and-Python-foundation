"""Run against a fresh, locally configured classroom seed. Never resets the schema."""
import json,sys
from pathlib import Path
from db import connection,select
from write_lab import run_lab
from repository import TrainingRepository
ROOT=Path(__file__).resolve().parents[1]

def main():
    catalog=json.loads((ROOT/'data/query_catalog.json').read_text())
    passed=0
    with connection() as conn:
        cursor=conn.cursor(dictionary=True)
        try:
            for item in catalog:
                cursor.execute(item['sql'])
                rows=cursor.fetchall()
                if item['id']=='Q005': assert rows[0]['students']==40
                if item['id']=='Q137':
                    assert rows[0]['students']==40
                    assert rows[0]['placed_students']==9
                    assert rows[0]['cash_collected']==44550
                passed+=1
        finally:cursor.close()
    assert select('SELECT COUNT(*) AS c FROM enrollments')[0]['c']==96
    assert select('SELECT COUNT(*) AS c FROM assessments')[0]['c']==192
    run_lab()
    repo=TrainingRepository()
    assert len(repo.students_in_city('Chennai'))==8
    assert repo.students_in_city("Chennai'",0)==[]
    note_id=940001
    created=False
    try:
        repo.add_note(note_id,'Live integration check',2);created=True
        assert any(n['note_id']==note_id for n in repo.list_notes())
        assert repo.change_priority(note_id,4)==1
        assert next(n for n in repo.list_notes() if n['note_id']==note_id)['priority']==4
        assert repo.delete_note(note_id)==1;created=False
    finally:
        if created:repo.delete_note(note_id)
    print('Passed:',passed,'query executions, seed counts, parameter values, note CRUD, and rollback assertions.')
if __name__=='__main__':main()

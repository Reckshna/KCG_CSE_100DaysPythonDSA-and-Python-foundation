"""Worked SQL with explicit offline snapshots or live MySQL execution."""
import datetime,json
from decimal import Decimal
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
CATALOG={q['id']:q for q in json.loads((ROOT/'data/query_catalog.json').read_text())}
LIVE_MYSQL=False

def serialisable(value):
    if isinstance(value,(Decimal,datetime.date,datetime.datetime)): return str(value)
    if isinstance(value,bytes): return value.decode('utf-8')
    raise TypeError(type(value).__name__)

def run_query(query_id,preview=6):
    item=CATALOG[query_id]
    if LIVE_MYSQL:
        from db import select
        rows=select(item['sql'])
        rows=json.loads(json.dumps(rows,default=serialisable))
        source='LIVE MYSQL'
    else:
        bundle=json.loads((ROOT/'outputs/query_results.json').read_text())
        item_result=bundle['results'][query_id]
        if not item_result.get('available',False):
            print(query_id, item['title'])
            print(item_result['note'])
            return None
        rows=item_result['rows']
        source='SAVED MYSQL INIT-FILE RESULT: '+bundle['server_version']
    print(query_id,item['title'])
    print(source,'| total rows:',len(rows))
    for row in rows[:preview]: print(row)
    if len(rows)>preview: print('Preview limited to',preview,'rows.')
    return rows

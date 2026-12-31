"""Training reports and note CRUD. Run --help for commands."""
import argparse,csv,json
from pathlib import Path
from repository import TrainingRepository
from db import select
ROOT=Path(__file__).resolve().parents[1]

def main():
    parser=argparse.ArgumentParser(description='College Training Reports')
    commands=parser.add_subparsers(dest='command',required=True)
    students=commands.add_parser('students');students.add_argument('--city',default='Chennai');students.add_argument('--min-cgpa',type=float,default=0)
    export=commands.add_parser('export');export.add_argument('--query',choices=['Q136','Q138','Q145'],default='Q136');export.add_argument('--output',default=str(ROOT/'outputs/live_report.csv'))
    add=commands.add_parser('add-note');add.add_argument('id',type=int);add.add_argument('text');add.add_argument('--priority',type=int,default=1)
    commands.add_parser('notes')
    update=commands.add_parser('update-note');update.add_argument('id',type=int);update.add_argument('priority',type=int)
    delete=commands.add_parser('delete-note');delete.add_argument('id',type=int)
    args=parser.parse_args();repo=TrainingRepository()
    if args.command=='students': print(json.dumps(repo.students_in_city(args.city,args.min_cgpa),default=str,indent=2))
    elif args.command=='notes': print(json.dumps(repo.list_notes(),default=str,indent=2))
    elif args.command=='add-note': repo.add_note(args.id,args.text,args.priority);print('Note committed')
    elif args.command=='update-note': print('Changed rows:',repo.change_priority(args.id,args.priority))
    elif args.command=='delete-note': print('Deleted rows:',repo.delete_note(args.id))
    else:
        catalog={q['id']:q for q in json.loads((ROOT/'data/query_catalog.json').read_text())}
        rows=select(catalog[args.query]['sql'])
        destination=Path(args.output);destination.parent.mkdir(parents=True,exist_ok=True)
        if rows:
            with destination.open('w',newline='',encoding='utf-8') as f:
                writer=csv.DictWriter(f,fieldnames=list(rows[0]));writer.writeheader();writer.writerows(rows)
        else: destination.write_text('')
        print('Exported',len(rows),'rows to',destination)
if __name__=='__main__': main()

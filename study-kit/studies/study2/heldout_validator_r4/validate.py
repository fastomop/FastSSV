# usage: python validate.py IN.json OUT.json  (fastssv taken from PYTHONPATH / the project env)
import json, sys
from multiprocessing import Pool

def run(sql):
    import fastssv
    try:
        vs = fastssv.validate_sql_structured(sql, dialect='postgres')
    except Exception as e:
        return [['EXC', 'ERROR', repr(e)[:200]]]
    return [[v.rule_id, v.severity.name, v.message[:200]] for v in vs]

if __name__ == '__main__':
    with open(sys.argv[1]) as fh:
        rows = json.load(fh)
    with Pool(8) as p:
        res = p.map(run, [r['sql'] for r in rows], chunksize=20)
    with open(sys.argv[2], 'w') as fh:
        json.dump(res, fh)
    print(len(res))

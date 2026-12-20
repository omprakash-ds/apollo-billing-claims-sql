"""Check the original exercise database without changing it."""
import sqlite3
import sys
from pathlib import Path

sql = Path(__file__).resolve().parent / 'sql'
source = Path(sys.argv[1]).resolve().as_uri() + '?mode=ro'
original = sqlite3.connect(source, uri=True)
db = sqlite3.connect(':memory:')
original.backup(db)
original.close()
db.execute('PRAGMA foreign_keys = ON')

def check(ok, message):
    if not ok:
        raise ValueError(message)

def script(name):
    return (sql / (name + '.sql')).read_text(encoding='utf-8')

check(not db.execute('PRAGMA foreign_key_check').fetchall(), 'Foreign key violation')
db.executescript(script('exceptions'))
counts = [8,8,20,15,36,8,5,20,8,89,89,20,25,22]
for i, expected in enumerate(counts, 1):
    name = f'q{i:02d}' if i <= 13 else 'report'
    rows = db.execute(script(name)).fetchall()
    check(len(rows) == expected, f'{name}: expected {expected}, got {len(rows)}')
    print(name, len(rows), 'rows')
for name, suffix, expected in [('t1','COMMIT',1), ('t2','ROLLBACK',0)]:
    key = ('ADJ-DEVELOPER-' + suffix,)
    db.execute('DELETE FROM billing_adjustment_ledger WHERE adjustment_id=?', key)
    db.commit()
    db.executescript(script(name))
    count = db.execute('SELECT COUNT(*) FROM billing_adjustment_ledger WHERE adjustment_id=?', key).fetchone()[0]
    check(count == expected and not db.in_transaction, suffix)
    print(suffix, 'passed')
db.close()

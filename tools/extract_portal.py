#!/usr/bin/env python3
import argparse,hashlib,json
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument('game',type=Path);p.add_argument('output',type=Path);p.add_argument('--prefix',default='materials/signage/');a=p.parse_args()
repo=Path(__file__).resolve().parents[1];dest=a.output.resolve()
if dest==repo or repo in dest.parents:p.error('Output must be outside the repository')
archive=a.game.resolve()/'portal2/pak01_dir.vpk'
if not archive.is_file():p.error('Expected a user-installed Portal 2 folder containing portal2/pak01_dir.vpk')
try:import vpk
except ImportError:p.error('Optional dependency missing: install Python vpk in a separate virtual environment')
pack=vpk.open(str(archive));records=[]
for name in pack:
 if not name.startswith(a.prefix):continue
 rel=Path(name)
 if rel.is_absolute() or '..' in rel.parts:raise ValueError('Unsafe archive entry')
 target=dest/rel;target.parent.mkdir(parents=True,exist_ok=True);data=pack[name].read();target.write_bytes(data)
 records.append({'file':name,'sha256':hashlib.sha256(data).hexdigest()})
dest.mkdir(parents=True,exist_ok=True)
(dest/'PROVENANCE.json').write_text(json.dumps({'source':str(archive),'license':'User-owned Valve game assets; not redistributable by this project','files':records},indent=2))
print('Extracted',len(records),'raw assets. APERTURE does not require or automatically load them.')

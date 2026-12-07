#!/usr/bin/env python3
"""Manifest-based installers. No service restarts or active theme changes."""
import argparse,hashlib,json,os,shutil,sys
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument('action',choices=['install','remove']);p.add_argument('--scope',choices=['user','system'],default='user');p.add_argument('--root',type=Path);p.add_argument('--apply',action='store_true');a=p.parse_args()
src=Path(__file__).resolve().parent
base=(a.root or (Path.home() if a.scope=='user' else Path('/'))).resolve()
manifest=base/('.local/state/aperture/install.json' if a.scope=='user' else 'var/lib/aperture/install.json')
def digest(b):return hashlib.sha256(b).hexdigest()
if a.action=='remove':
 if not manifest.exists():sys.exit('No APERTURE installation manifest')
 records=json.loads(manifest.read_text())
 if a.apply:
  for item in records:
   dest=base/item['path']
   if dest.exists() and digest(dest.read_bytes())!=item['installed']:sys.exit('Refusing to overwrite locally changed file: '+str(dest))
 for item in reversed(records):
  dest=base/item['path'];print('restore',dest)
  if not a.apply:continue
  if dest.exists() and digest(dest.read_bytes())!=item['installed']:sys.exit('Refusing to overwrite locally changed file: '+str(dest))
  if item['prior'] is None:dest.unlink(missing_ok=True)
  else:dest.write_bytes(bytes.fromhex(item['prior']));dest.chmod(item['mode'])
 if a.apply:manifest.unlink()
 sys.exit()
required=['python3','qs','Hyprland','uwsm'] if a.scope=='user' else ['qs','greetd','plymouth']
missing=[x for x in required if not shutil.which(x)]
if missing:print('Missing dependencies: '+', '.join(missing))
if missing and a.apply and not a.root:sys.exit(1)
files={}
if a.scope=='user':
 for f in (src/'shell').rglob('*'):
  if f.is_file() and '__pycache__' not in f.parts:files['.config/quickshell/aperture/'+str(f.relative_to(src/'shell'))]=(f.read_bytes(),0o755 if f.name=='aperturectl' else 0o644)
 for f in (src/'assets').glob('*'):files['.config/quickshell/aperture/assets/'+f.name]=(f.read_bytes(),0o644)
 files['.config/aperture/hyprland.lua']=((src/'hypr/hyprland.lua').read_bytes(),0o644)
 files['.local/bin/aperturectl']=((src/'shell/scripts/aperturectl').read_bytes().replace(b'root=Path(__file__).resolve().parents[1]',('root=Path('+repr(str(base/'.config/quickshell/aperture'))+')').encode()),0o755)
 files['.local/bin/aperture-session']=((src/'hypr/aperture-session').read_bytes(),0o755)
 files['.local/share/wayland-sessions/aperture.desktop']=((src/'hypr/aperture.desktop').read_bytes().replace(b'%h/.local/bin/aperture-session',str(base/'.local/bin/aperture-session').encode()),0o644)
else:
 for folder,dest in [('boot/plymouth/aperture','usr/share/plymouth/themes/aperture'),('greeter','usr/share/aperture/greeter')]:
  for f in (src/folder).rglob('*'):
   if f.is_file():files[dest+'/'+str(f.relative_to(src/folder))]=(f.read_bytes(),0o644)
 files['usr/share/aperture/aperture-session']=((src/'hypr/aperture-session').read_bytes(),0o755)
 files['usr/share/wayland-sessions/aperture.desktop']=((src/'hypr/aperture.desktop').read_bytes().replace(b'%h/.local/bin/aperture-session',b'/usr/share/aperture/aperture-session'),0o644)
 files['etc/greetd/aperture.toml']=((src/'boot/greetd.toml').read_bytes(),0o644)
records=json.loads(manifest.read_text()) if manifest.exists() else []
by_path={i['path']:i for i in records}
for path,(data,mode) in files.items():
 dest=base/path;print('write',dest)
 if not a.apply:continue
 old=by_path.get(path)
 if old and dest.exists() and digest(dest.read_bytes())!=old['installed']:sys.exit('Locally changed installed file: '+str(dest))
 if not old:
  old={'path':path,'prior':dest.read_bytes().hex() if dest.exists() else None,'mode':dest.stat().st_mode&0o777 if dest.exists() else mode};records.append(old)
 dest.parent.mkdir(parents=True,exist_ok=True);dest.write_bytes(data);dest.chmod(mode);old['installed']=digest(data)
 # Persist after every file to support interrupted installation recovery.
 manifest.parent.mkdir(parents=True,exist_ok=True);manifest.write_text(json.dumps(records,indent=2));manifest.chmod(0o600)

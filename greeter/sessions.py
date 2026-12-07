import configparser,json,os,shlex
from pathlib import Path
result=[];seen=set()
for d in [Path.home()/'.local/share/wayland-sessions',Path('/usr/local/share/wayland-sessions'),Path('/usr/share/wayland-sessions')]:
 for f in sorted(d.glob('*.desktop')):
  if f.name in seen:continue
  seen.add(f.name)
  c=configparser.ConfigParser(interpolation=None);c.read(f)
  if 'Desktop Entry' not in c:continue
  e=c['Desktop Entry']
  if e.get('Hidden','false')=='true':continue
  argv=shlex.split(e.get('Exec',''))
  if any('%' in x for x in argv):continue
  if argv:result.append({'name':e.get('Name',f.stem),'argv':argv})
print(json.dumps(result))

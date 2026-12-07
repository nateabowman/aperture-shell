#!/usr/bin/env python3
"""Read-only snapshots; called only while controls are visible."""
import json,shutil,subprocess
from pathlib import Path
def read(tool,*args):
 if not shutil.which(tool):return {'available':False,'state':'Unavailable: install '+tool}
 try:
  r=subprocess.run([tool,*args],capture_output=True,text=True,timeout=5)
  return {'available':True,'ok':r.returncode==0,'state':(r.stdout if r.returncode==0 else r.stderr).strip() or 'No response'}
 except (OSError,subprocess.TimeoutExpired) as e:return {'available':True,'ok':False,'state':str(e)}
brightness=[]
for d in Path('/sys/class/backlight').glob('*'):
 try:brightness.append({'name':d.name,'current':int((d/'brightness').read_text()),'max':int((d/'max_brightness').read_text())})
 except (OSError,ValueError):pass
print(json.dumps({'network':read('nmcli','-t','-f','NAME,TYPE,DEVICE','connection','show','--active'),'bluetooth':read('bluetoothctl','show'),'power':read('powerprofilesctl','get'),'brightness':brightness}))

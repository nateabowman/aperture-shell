#!/usr/bin/env python3
"""Launch approved native authentication UIs without blocking operation queue."""
import shutil,subprocess,sys
allowed={'network':'nm-connection-editor','bluetooth':'blueman-manager'}
name=allowed.get(sys.argv[1] if len(sys.argv)>1 else '')
if not name:sys.exit('Unknown manager')
if not shutil.which(name):sys.exit('Unavailable: install '+name)
try:
 process=subprocess.Popen([name],stdin=subprocess.DEVNULL,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,start_new_session=True)
 try:
  result=process.wait(timeout=1)
  if result:sys.exit(name+' failed to start. Check its user service and authentication agent.')
 except subprocess.TimeoutExpired:pass
 print(name+' opened; authenticate in its window.')
except OSError as error:sys.exit(str(error))

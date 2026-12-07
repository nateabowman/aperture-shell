#!/usr/bin/env python3
"""Start the production shell in a disposable nested Hyprland (no host config writes)."""
import argparse,os,signal,shutil,subprocess,tempfile
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument('--seconds',type=int,default=60);a=p.parse_args()
root=Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory(prefix='aperture-nested-') as td:
 base=Path(td);config=base/'hyprland.lua'
 config.write_text('''hl.monitor({output="",mode="1280x800@60",position="auto",scale=1})
hl.config({general={layout="dwindle"},animations={enabled=false}})
hl.on("hyprland.start",function() hl.exec_cmd("qs -p PATH") end)
'''.replace('PATH',str(root/'shell')))
 bus=base/'bus.conf';bus.write_text('<busconfig><type>session</type><listen>unix:path='+str(base/'bus')+'</listen><policy context="default"><allow send_destination="*"/><allow receive_sender="*"/><allow own="*"/></policy></busconfig>')
 env={**os.environ,'XDG_CONFIG_HOME':str(base/'config'),'XDG_STATE_HOME':str(base/'state'),'XDG_CACHE_HOME':str(base/'cache'),'AQ_BACKEND':'wayland','QT_QPA_PLATFORM':'wayland','QT_QPA_PLATFORMTHEME':'generic'}
 # A private D-Bus prevents notification-daemon conflicts with the host shell.
 cmd=['dbus-run-session','--config-file='+str(bus),'--','Hyprland','--config',str(config)]
 print('Private nested compositor; host configuration untouched.',flush=True)
 process=subprocess.Popen(cmd,env=env,start_new_session=True)
 try:
  code=process.wait(timeout=a.seconds)
  if code:raise SystemExit("Nested compositor failed; inspect the error above.")
 except subprocess.TimeoutExpired:pass
 finally:
  try:os.killpg(process.pid,signal.SIGTERM)
  except ProcessLookupError:pass
  process.wait()

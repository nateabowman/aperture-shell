from pathlib import Path
import shutil,re
s=Path(__file__).resolve().parents[1]/'shell';d=Path('/tmp/aperture-compile')
shutil.rmtree(d,ignore_errors=True);shutil.copytree(s,d);shutil.copytree(s.parent/'assets',d/'assets')
for p in d.rglob('*.qml'):
 t=p.read_text().replace('PanelWindow {','FloatingWindow {')
 t=re.sub(r'^\s*WlrLayershell\.[^\n]+','',t,flags=re.M)
 t=re.sub(r'^\s*anchors \{[^\n]+','',t,flags=re.M) if p.name in ['Bar.qml','Background.qml','Panel.qml','Overview.qml'] else t
 # Only remove window root properties, preserving inner Item anchors.
 orig=p.read_text()
 t=orig.replace('PanelWindow {','FloatingWindow {')
 t=re.sub(r'WlrLayershell\.[\w]+:[^;\n]+;?', '',t)
 t=re.sub(r'(?m)^ (?:exclusionMode|screen):[^\n]+','',t)
 t=re.sub(r'(?m)^ {1,4}(?:anchors|margins) \{[^\n]+\}', '',t)
 t=t.replace('anchors { top: true; bottom: true; left: true; right: true }','')
 t=t.replace('exclusionMode:ExclusionMode.Ignore;','').replace('exclusionMode: ExclusionMode.Ignore','')
 t=t.replace('screen:State.panelScreen','').replace('screen:Facility.panelScreen','')
 if p.name=='shell.qml':
  t=t[:t.index(' LazyLoader { active:Notifs')]+ '\n Timer { interval:1000;running:true;onTriggered:Qt.quit() }\n}'
  t=t.replace('Background { screen:modelData }; Bar { screen:modelData }','Background {} Bar {}').replace('Background { screen:modelData }','Background {}').replace('Bar { screen:modelData }','Bar {}')

 p.write_text(t)

import os,subprocess,tempfile
with tempfile.TemporaryDirectory(prefix='aperture-compile-xdg-') as td:
 base=Path(td);runtime=base/'runtime';runtime.mkdir(mode=0o700)
 env={**os.environ,'XDG_RUNTIME_DIR':str(runtime),'XDG_CONFIG_HOME':str(base/'config'),'XDG_STATE_HOME':str(base/'state'),'QT_QPA_PLATFORM':'offscreen','QT_QUICK_BACKEND':'software','QT_QPA_PLATFORMTHEME':'generic','DBUS_SESSION_BUS_ADDRESS':'unix:path='+str(base/'no-bus'),'DBUS_SYSTEM_BUS_ADDRESS':'unix:path='+str(base/'no-system-bus')}
 result=subprocess.run(['qs','-p',str(d),'--no-color'],env=env,capture_output=True,text=True,timeout=10)
 print(result.stdout+result.stderr)
 raise SystemExit(0 if result.returncode==0 and 'Configuration Loaded' in result.stdout+result.stderr else 1)

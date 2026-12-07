#!/usr/bin/env python3
"""Offscreen production-layout check, adapted windows; not Wayland acceptance."""
import argparse,os,re,shutil,subprocess,tempfile
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument('--panel',default='launcher');p.add_argument('--mode',choices=['light','dark','work'],default='light');p.add_argument('--width',type=int,default=1280);p.add_argument('--height',type=int,default=800);p.add_argument('--output',type=Path,default=Path('/tmp/aperture-preview.png'));a=p.parse_args()
root=Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory(prefix='aperture-preview-') as td:
 base=Path(td);shell=base/'shell';shutil.copytree(root/'shell',shell);shutil.copytree(root/'assets',shell/'assets')
 for f in (shell/'ui').glob('*.qml'):
  s=f.read_text().replace('PanelWindow {','FloatingWindow {')
  s=re.sub(r'WlrLayershell\.[\w]+:[^;\n]+;?', '',s)
  s=re.sub(r'(?m)^ {1,4}anchors \{ (?:top:true|top: true)[^\n]+\}', '',s)
  s=re.sub(r'exclusionMode:\s*ExclusionMode.Ignore;?', '',s)
  s=re.sub(r'(?m)^\s*screen:Facility.panelScreen','',s)
  f.write_text(s)
 # Lock remains in repository; excluded here because this is an offscreen layout check.
 (shell/'shell.qml').write_text('''import QtQuick
import Quickshell
import qs.services
import qs.ui
ShellRoot {
 Connections { target:Preferences; function onReadyChanged() { if(!Preferences.ready) return
  Preferences.set("appearance","dark",MODE==="dark")
  Preferences.set("appearance","work",MODE==="work")
  Facility.panel=PANEL
 } }
 SURFACE { id:surface; implicitWidth:WIDTH; implicitHeight:HEIGHT; visible:true }
 Timer { interval:1200;running:true;onTriggered:surface.contentItem.children[0].grabToImage(result=>{result.saveToFile(OUTPUT);Qt.quit()}) }
 Timer { interval:6000;running:true;onTriggered:Qt.quit() }
}
'''.replace('MODE',repr(a.mode)).replace('PANEL',repr(a.panel)).replace('WIDTH',str(a.width)).replace('HEIGHT',str(a.height)).replace('OUTPUT',repr(str(a.output.resolve()))).replace('SURFACE','Background' if a.panel=='background' else 'Bar' if a.panel=='bar' else 'Overview' if a.panel=='overview' else 'Panel'))
 runtime=base/'runtime';runtime.mkdir(mode=0o700)
 env={**os.environ,'XDG_RUNTIME_DIR':str(runtime),'XDG_CONFIG_HOME':str(base/'config'),'XDG_STATE_HOME':str(base/'state'),'QT_QPA_PLATFORM':'offscreen','QT_QUICK_BACKEND':'software','QT_QPA_PLATFORMTHEME':'generic','PIPEWIRE_REMOTE':'aperture-test-unavailable','DBUS_SESSION_BUS_ADDRESS':'unix:path='+str(base/'no-bus'),'DBUS_SYSTEM_BUS_ADDRESS':'unix:path='+str(base/'no-system-bus')}
 a.output.parent.mkdir(parents=True,exist_ok=True)
 result=subprocess.run(['qs','-p',str(shell),'--no-color'],env=env,capture_output=True,text=True,timeout=10)
 print(result.stdout+result.stderr)
 if result.returncode or not a.output.exists():raise SystemExit('Preview failed')
 print('Adapted offscreen layout:',a.output)

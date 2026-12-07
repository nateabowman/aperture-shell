pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
Singleton {
 id:root
 property double lastSpeech:0
 function cue(name) {
  if (!Preferences.sound.enabled || Theme.work || Facility.locked || Facility.focusing || sound.running) return
  sound.command=["pw-play","--volume="+Preferences.sound.volume,Qt.resolvedUrl("../assets/"+name+".wav").toString().replace("file://", "")];sound.running=true
 }
 function speak(text) {
  if(!Preferences.sound.announcements || Theme.work || Facility.locked || Facility.focusing || Date.now()-lastSpeech<120000 || speech.running) return
  lastSpeech=Date.now();speech.command=["espeak","-a",String(Math.round(Preferences.sound.volume*100)),text];speech.running=true
 }
 Connections { target:Facility; function onPanelChanged() { if(Facility.panel) root.cue("open") }
 function onFocusFinished(completed) { if(completed) { root.cue("complete");root.speak("Testing interval complete.") } } }
 Process {id:sound}
 Process {id:speech}
}

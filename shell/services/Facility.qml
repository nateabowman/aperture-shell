pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
Singleton {
 id: root
 property string panel: ""
 property string monitor: ""
 readonly property var panelScreen: Quickshell.screens.find(s=>s.name===monitor) || Quickshell.screens[0]
 property bool locked: false
 property bool inhibitIdle:false
 property bool suspendAfterLock: false
 property double focusEnd: 0
 readonly property bool focusing: focusEnd > 0
 readonly property int remaining: Math.max(0,Math.ceil((focusEnd-clock.date.getTime())/1000))
 signal lockRequested()
 signal focusFinished(bool completed)
 function cancelFocus() {if(focusEnd>0){focusEnd=0;focusFinished(false)}}
 function open(name,screen) {
  if (locked) return
  monitor = screen ? screen.name : Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : ""
  panel = panel===name ? "" : name
 }
 function close() { panel="" }
 function focus(minutes) { focusEnd=Date.now()+Math.max(1,Math.min(240,minutes))*60000 }
 function lock(suspend) { close(); suspendAfterLock=suspend; lockRequested() }
 SystemClock { id: clock; precision: SystemClock.Seconds; enabled: root.focusing; onDateChanged: if (root.focusEnd && date.getTime()>=root.focusEnd) {root.focusEnd=0;root.focusFinished(true)} }
}

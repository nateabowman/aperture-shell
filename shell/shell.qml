import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.ui
ShellRoot {
 property bool idleLoaded: Idle !== null
 property bool cuesLoaded: Cues !== null
 Variants { model:Quickshell.screens; Scope { required property var modelData; Background { screen:modelData }
 Bar { screen:modelData } } }
 Panel {}
 LazyLoader { active:Facility.panel==="overview"; Overview {} }
 Lock {}
 IpcHandler {
  target:"aperture"
  function panel(name:string):void { Facility.open(name,null) }
  function close():void { Facility.close() }
  function lock():void { Facility.lock(false) }
  function work():void { Preferences.set("appearance","work",!Theme.work) }
  function focus(minutes:int):void { if(minutes<=0) Facility.cancelFocus(); else Facility.focus(minutes) }
  function state():string { return JSON.stringify({panel:Facility.panel,monitor:Facility.panelScreen?Facility.panelScreen.name:"",locked:Facility.locked,focus:Facility.remaining,preferences:Preferences.status,windows:Windows.list.length}) }
  function stop():void { if(!Facility.locked) Qt.quit() }
 }
 LazyLoader { active:Notifs.popups.length>0 && !Facility.locked; component:PanelWindow {
  screen:Facility.panelScreen; anchors { right:true; top:true }
 margins { top:72; right:24 }
 implicitWidth:360; implicitHeight:column.implicitHeight+24; color:Theme.surface
  Column { id:column; anchors { left:parent.left; right:parent.right; top:parent.top; margins:12 }
 spacing:12
   Repeater { model:Notifs.popups; Column { required property var modelData; width:parent.width; LabText { width:parent.width; text:modelData.summary; font.bold:true }
 LabText { width:parent.width; text:modelData.body; wrapMode:Text.Wrap }
 Flow { width:parent.width;spacing:8;Repeater {model:modelData.actions;LabButton {required property var modelData;text:modelData.text;onClicked:modelData.invoke()}} LabButton { text:"Dismiss"; onClicked:modelData.dismiss() } } } }
  }
 } }
}

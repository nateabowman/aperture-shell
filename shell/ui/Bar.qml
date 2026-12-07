import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import qs.services
PanelWindow {
 id:bar
 readonly property real textScale:Theme.scaleFor(bar.screen)
 IdleInhibitor { window:bar; enabled:Facility.inhibitIdle }
 anchors { top:true; left:true; right:true }
 implicitHeight:56*bar.textScale; color:Theme.surface
 WlrLayershell.namespace:"aperture-bar"
 RowLayout { anchors { fill:parent; margins:8 }
 spacing:8
  LabButton { text:Theme.work?"Apps":"AP / EQUIPMENT"; onClicked:Facility.open("launcher",bar.screen) }
  Repeater { model:5; LabButton { required property int index; text:(index+1).toString().padStart(2,"0"); checked:Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id===index+1; onClicked:Windows.dispatch("hl.dsp.focus({ workspace = "+(index+1)+" })") } }
  LabText { Layout.fillWidth:true; text:Windows.active?Windows.active.title:"Facility ready" }
  Repeater { model:SystemTray.items; Rectangle { required property var modelData; width:24; height:32; color:"transparent"; Image { anchors.centerIn:parent; width:20; height:20; source:parent.modelData.icon }
 MouseArea { anchors.fill:parent; acceptedButtons:Qt.LeftButton|Qt.RightButton; onClicked:event=>{ if(event.button===Qt.RightButton) parent.modelData.display(bar,0,bar.height);else parent.modelData.activate() } } } }
  LabButton { text:Facility.focusing?Math.floor(Facility.remaining/60)+":"+(Facility.remaining%60).toString().padStart(2,"0"):"Focus"; onClicked:Facility.open("focus",bar.screen) }
  LabButton { text:Audio.ready && Audio.outputs.length?"Audio":"Offline"; onClicked:Facility.open("controls",bar.screen) }
  LabText { visible:UPower.displayDevice.isLaptopBattery; text:Math.round(UPower.displayDevice.percentage*100)+"%" }
  LabButton { text:clock.date.toLocaleTimeString(Qt.locale(),"hh:mm"); onClicked:Facility.open("notifications",bar.screen) }
  LabButton { text:"⚙"; onClicked:Facility.open("settings",bar.screen) }
 }
 SystemClock { id:clock; precision:SystemClock.Minutes }
 Rectangle { anchors.bottom:parent.bottom; width:parent.width; height:1; color:Theme.line }
}

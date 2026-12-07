import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.services
PanelWindow {
 id:win
 readonly property real textScale:Theme.scaleFor(win.screen)
 screen:Facility.panelScreen
 visible:Facility.panel!=="" && Facility.panel!=="overview" && !Facility.locked
 anchors { top:true; bottom:true; left:true; right:true }
 exclusionMode:ExclusionMode.Ignore; color:"transparent"
 WlrLayershell.layer:WlrLayer.Overlay
 WlrLayershell.namespace:"aperture-panel"
 WlrLayershell.keyboardFocus:visible?WlrKeyboardFocus.Exclusive:WlrKeyboardFocus.None
 property string query:""
 property int selected:0
 property string confirm:""
 property bool hardwareLoaded:Hardware!==null
 readonly property var apps: DesktopEntries.applications.values.filter(a=>(a.name+" "+a.comment).toLowerCase().includes(query.toLowerCase())).sort((a,b)=> {
  var af=Preferences.launcher.favorites.includes(a.id),bf=Preferences.launcher.favorites.includes(b.id)
  if(af!==bf)return af?-1:1
  var ar=Preferences.launcher.recents.indexOf(a.id),br=Preferences.launcher.recents.indexOf(b.id)
  if(ar!==br && (ar>=0 || br>=0))return ar<0?1:br<0?-1:ar-br
  return a.name.localeCompare(b.name)
 })
 function launch(a) { if (!a) return; a.execute(); Preferences.set("launcher","recents",[a.id].concat(Preferences.launcher.recents.filter(x=>x!==a.id)).slice(0,20)); Facility.close() }
 onVisibleChanged:if(visible) { query="";selected=0;confirm="";Qt.callLater(()=>search.forceActiveFocus()) }
 Item { anchors.fill:parent
 Rectangle { anchors.fill:parent; color:"#660b1920"; MouseArea { anchors.fill:parent; onClicked:Facility.close() } }
 Rectangle {
  id:surface
  anchors { top:parent.top; bottom:parent.bottom; margins:24; topMargin:80; right:Preferences.values.panels.placement==="right"?parent.right:undefined; left:Preferences.values.panels.placement==="left"?parent.left:undefined }
  width:Math.min(680,win.width-48); color:Theme.base; radius:8; border.color:Theme.line
  opacity:win.visible?1:0
  Behavior on opacity { NumberAnimation { duration:Theme.duration } }
  focus:true
  Keys.onEscapePressed:Facility.close()
  ColumnLayout {
   anchors { fill:parent; margins:24 }
 spacing:16
   RowLayout { Layout.fillWidth:true
    LabText { Layout.fillWidth:true; text:({launcher:Theme.work?"Applications":"Equipment directory",controls:"Equipment controls",settings:"Settings",focus:"Testing session",notifications:"Notifications",session:"Session controls",diagnostics:"Diagnostics"})[Facility.panel]||Facility.panel; font.pixelSize:26*win.textScale }
    LabButton { text:"Close"; onClicked:Facility.close() }
   }
   TextField { id:search; Layout.fillWidth:true; visible:Facility.panel==="launcher"; placeholderText:"Search applications"; text:win.query; onTextChanged:{win.query=text;win.selected=0}
 color:Theme.text
    Keys.onEscapePressed:Facility.close()
    Keys.onDownPressed:win.selected=Math.min(win.apps.length-1,win.selected+1)
    Keys.onUpPressed:win.selected=Math.max(0,win.selected-1)
    Keys.onReturnPressed:win.launch(win.apps[win.selected])
   }
   ListView { id:appList; Layout.fillWidth:true; Layout.fillHeight:true; visible:Facility.panel==="launcher"; clip:true; model:win.apps; currentIndex:win.selected; spacing:8
    delegate:Rectangle { required property var modelData; required property int index; width:appList.width; height:72*win.textScale; color:win.selected===index?Theme.line:Theme.surface; radius:4
     MouseArea { anchors.fill:parent; onClicked:win.launch(parent.modelData) }
     Column { anchors { left:parent.left; right:star.left; verticalCenter:parent.verticalCenter; margins:16 }
 spacing:4; LabText { width:parent.width; text:modelData.name }
 LabText { width:parent.width; text:modelData.comment||modelData.id; color:Theme.muted; font.pixelSize:12*win.textScale } }
     LabButton { id:star; anchors { right:parent.right; verticalCenter:parent.verticalCenter; rightMargin:8 }
 text:Preferences.launcher.favorites.includes(modelData.id)?"★":"☆"; onClicked:{var f=Preferences.launcher.favorites;Preferences.set("launcher","favorites",f.includes(modelData.id)?f.filter(x=>x!==modelData.id):f.concat([modelData.id]))} }
    }
   }
   ScrollView { Layout.fillWidth:true; Layout.fillHeight:true; visible:Facility.panel!=="launcher"; clip:true
    Column { width:surface.width-48; spacing:16
     Column { width:parent.width; spacing:12; visible:Facility.panel==="controls"
      LabText { text:Audio.ready?"PipeWire audio":"PipeWire unavailable — check your user service"; width:parent.width }
      Repeater { model:Audio.outputs.concat(Audio.inputs); Column { required property var modelData; width:parent.width; spacing:4
       LabText { width:parent.width; text:(modelData.isSink?"Output · ":"Input · ")+(modelData.description||modelData.name) }
       Row { spacing:8; LabButton { text:"Default"; onClicked:Audio.select(modelData) }
 LabButton { text:modelData.audio && modelData.audio.muted?"Unmute":"Mute"; onClicked:Audio.mute(modelData) } }
       Slider { width:parent.width; from:0; to:1; value:modelData.audio?modelData.audio.volume:0; onMoved:Audio.volume(modelData,value) }
      } }
      LabButton { text:Facility.inhibitIdle?"Allow idle lock":"Inhibit idle lock"; onClicked:Facility.inhibitIdle=!Facility.inhibitIdle }
      LabText { text:"Connectivity & hardware"; font.pixelSize:20 }
      LabText { width:parent.width;wrapMode:Text.Wrap;text:Hardware.pending?"Reading hardware…":Hardware.message || "Active connections: "+(Hardware.snapshot.network?Hardware.snapshot.network.state:"not read")+"\nPower profile: "+(Hardware.snapshot.power?Hardware.snapshot.power.state:"not read")+"\nBrightness: "+JSON.stringify(Hardware.snapshot.brightness||[]);color:Theme.muted }
      LabText { width:parent.width;wrapMode:Text.Wrap;text:Hardware.snapshot.bluetooth?Hardware.snapshot.bluetooth.state:"Bluetooth status unavailable";color:Theme.muted }
      Flow { width:parent.width; spacing:8
       LabButton { text:"Wi-Fi / authentication"; onClicked:Operations.run("Network manager",["python3",Qt.resolvedUrl("../scripts/native-manager.py").toString().replace("file://", ""),"network"]) }
       LabButton { text:"Bluetooth / pairing"; onClicked:Operations.run("Bluetooth manager",["python3",Qt.resolvedUrl("../scripts/native-manager.py").toString().replace("file://", ""),"bluetooth"]) }
       LabButton { text:"Brightness −"; onClicked:Operations.run("Brightness",["brightnessctl","set","5%-"]) }
       LabButton { text:"Brightness +"; onClicked:Operations.run("Brightness",["brightnessctl","set","+5%"]) }
       Repeater { model:["power-saver","balanced","performance"]; LabButton { required property string modelData; text:modelData; onClicked:Operations.run("Power profile",["powerprofilesctl","set",modelData]) } }
      }
      LabText { width:parent.width; wrapMode:Text.Wrap; text:"Network and Bluetooth use native managers for secure authentication and confirmation. Unavailable commands report an error below."; color:Theme.muted }
     }
     Column { width:parent.width; visible:Facility.panel==="settings"; spacing:12
      Flow { width:parent.width; spacing:8
       LabButton { text:Theme.dark?"Light appearance":"Dark appearance"; onClicked:Preferences.set("appearance","dark",!Theme.dark) }
       LabButton { text:Theme.work?"Leave work mode":"Plain work mode"; onClicked:Preferences.set("appearance","work",!Theme.work) }
       LabButton { text:"Panel: "+Preferences.values.panels.placement; onClicked:Preferences.set("panels","placement",Preferences.values.panels.placement==="right"?"left":"right") }
      }
      LabText { text:"Text scale · "+win.textScale.toFixed(2) }
      Slider { width:parent.width; from:0.8; to:2; value:win.textScale; onMoved:Preferences.set("appearance","textScale",value) }
      LabButton { text:"Sound cues: "+Preferences.sound.enabled; onClicked:Preferences.set("sound","enabled",!Preferences.sound.enabled) }
      LabText { text:"This monitor's text scale" }
      Slider {width:parent.width;from:0.8;to:2;value:win.textScale;onMoved:if(win.screen)Preferences.setMonitor(win.screen.name,value)}
      LabText { text:"Sound volume" }
      Slider { width:parent.width; from:0;to:1;value:Preferences.sound.volume;onMoved:Preferences.set("sound","volume",value) }
      LabButton { text:"Local announcements: "+Preferences.sound.announcements; onClicked:Preferences.set("sound","announcements",!Preferences.sound.announcements) }
      LabButton { text:"Idle lock: "+Preferences.values.idle.enabled; onClicked:Preferences.set("idle","enabled",!Preferences.values.idle.enabled) }
      LabText { text:"Idle lock after (seconds)" }
      SpinBox {from:Preferences.values.idle.dimAfter;to:Preferences.values.idle.offAfter;value:Preferences.values.idle.lockAfter;onValueModified:Preferences.set("idle","lockAfter",value)}
      LabText { text:"Motion" }
      Flow { width:parent.width; spacing:8; Repeater { model:["full","reduced","disabled"]; LabButton { required property string modelData; text:modelData; checked:Preferences.motion.mode===modelData; onClicked:Preferences.set("motion","mode",modelData) } } }
      LabButton { text:Preferences.notifications.dnd?"Enable notifications":"Do not disturb"; onClicked:Preferences.set("notifications","dnd",!Preferences.notifications.dnd) }
      LabButton { text:"Critical bypass: "+Preferences.notifications.criticalBypass; onClicked:Preferences.set("notifications","criticalBypass",!Preferences.notifications.criticalBypass) }
      LabText { width:parent.width; text:Preferences.status; wrapMode:Text.Wrap; color:Theme.muted }
      TextField { id:prefPath; width:parent.width; placeholderText:"Absolute path for preference import / export" }
      Row { spacing:8; LabButton { text:"Import"; onClicked:Preferences.importFile(prefPath.text) }
 LabButton { text:"Export"; onClicked:Preferences.exportFile(prefPath.text) }
 LabButton { text:"Reset appearance"; onClicked:Preferences.reset("appearance") } }
      LabButton { text:"Diagnostics"; onClicked:{Preferences.diagnose();Facility.panel="diagnostics"} }
     }
     Column { width:parent.width; visible:Facility.panel==="focus"; spacing:16
      LabText { text:Facility.focusing?"Remaining · "+Math.ceil(Facility.remaining/60)+" minutes":"A quiet interval for your next test." }
      SpinBox { id:minutes; from:1; to:240; value:25; editable:true }
      LabButton { text:Facility.focusing?"Cancel session":"Begin session"; onClicked:Facility.focusing?Facility.cancelFocus():Facility.focus(minutes.value) }
      LabText { width:parent.width; wrapMode:Text.Wrap; text:"Noncritical popups are suppressed during the timer. Your prior notification preference remains intact."; color:Theme.muted }
     }
     Column { width:parent.width; visible:Facility.panel==="session"; spacing:12
      LabButton { text:"Lock"; onClicked:Facility.lock(false) }
      LabButton { text:"Lock and suspend"; onClicked:Facility.lock(true) }
      Repeater { model:["Logout","Restart","Shutdown"]; LabButton { required property string modelData; text:modelData; onClicked:win.confirm=modelData } }
      LabText { visible:win.confirm!==""; text:"Confirm "+win.confirm.toLowerCase()+"?" }
      LabButton { visible:win.confirm!==""; text:"Confirm "+win.confirm; onClicked: {
       if(win.confirm==="Logout") Operations.run("Logout",["uwsm","stop"])
       else Operations.run(win.confirm,["systemctl",win.confirm==="Restart"?"reboot":"poweroff"])
       win.confirm=""
      } }
     }
     Column { width:parent.width; visible:Facility.panel==="diagnostics"; spacing:12
      LabText { width:parent.width; wrapMode:Text.Wrap; text:"Preferences: "+Preferences.path+"
"+Preferences.status+"
"+JSON.stringify(Preferences.tools,null,2) }
      LabButton { text:"Refresh"; onClicked:Preferences.diagnose() }
      LabButton { text:"Retry preference worker"; onClicked:Preferences.retry() }
     }
     Column { width:parent.width; visible:Facility.panel==="notifications"; spacing:8
      Repeater { model:Notifs.history; Column { required property var modelData; width:parent.width; spacing:4
       LabText { width:parent.width; text:modelData.appName+" · "+modelData.summary; font.bold:true }
       LabText { width:parent.width; text:modelData.body; wrapMode:Text.Wrap }
       Flow { width:parent.width; spacing:8; Repeater { model:modelData.actions; LabButton { required property var modelData; text:modelData.text; onClicked:modelData.invoke() } }
 LabButton { text:"Dismiss"; onClicked:Notifs.dismiss(modelData) } }
      } }
     }
     LabText { width:parent.width; wrapMode:Text.Wrap; text:Operations.pending?Operations.label+" pending…":Operations.message; color:Operations.state==="failure"?Theme.orange:Theme.muted }
    }
   }
   Flow { Layout.fillWidth:true; spacing:8; visible:Facility.panel==="launcher"
    Repeater { model:["overview","controls","settings","session"]; LabButton { required property string modelData; text:modelData; onClicked:Facility.panel=modelData } }
   }
  }
 }
 }
}

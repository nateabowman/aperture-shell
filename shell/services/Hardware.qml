pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
Singleton {
 id:root
 property var snapshot:({})
 property string message:""
 readonly property bool pending:query.running
 function refresh() {if(!query.running) query.running=true}
 Connections { target:Facility; function onPanelChanged() {if(Facility.panel==="controls") root.refresh()} }
 Timer { interval:10000;repeat:true;running:Facility.panel==="controls";onTriggered:root.refresh() }
 Process {
  id:query
  command:["python3",Qt.resolvedUrl("../scripts/hardware.py").toString().replace("file://", "")]
  stdout:StdioCollector {onStreamFinished:{try {root.snapshot=JSON.parse(text);root.message=""}catch(e){root.message="Hardware snapshot failed"}}}
  onExited:(code,status)=>{if(code!==0)root.message="Hardware reader failed. Check dependencies in diagnostics."}
 }
}

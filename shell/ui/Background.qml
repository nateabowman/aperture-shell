import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
PanelWindow {
 id:root
 anchors { top:true; bottom:true; left:true; right:true }
 exclusionMode:ExclusionMode.Ignore
 WlrLayershell.layer:WlrLayer.Background
 WlrLayershell.namespace:"aperture-background"
 color:Theme.base
 Item { anchors.fill:parent
 Rectangle {anchors.fill:parent;color:Theme.base}
 Rectangle { anchors { left:parent.left; top:parent.top; bottom:parent.bottom }
 width:8; color:Theme.orange; visible:!Theme.work }
 Column { anchors { left:parent.left; top:parent.top; leftMargin:80; topMargin:120 }
 spacing:16
  LabText { text:Theme.work?"Desktop":"APERTURE / FACILITY SYSTEMS"; color:Theme.muted; font.letterSpacing:3 }
  LabText { text:"01"; font.pixelSize:160; font.weight:Font.Light; visible:!Theme.work }
  Rectangle { width:240; height:2; color:Theme.line }
  LabText { text:Theme.work?"Ready":"YOUR NEXT TEST IS READY."; font.pixelSize:24 }
  LabText { text:"Equipment directory · Super + Space
Chamber schematic · Super + Tab"; color:Theme.muted; lineHeight:1.6 }
 }
 Image { anchors { right:parent.right; bottom:parent.bottom; margins:80 }
 width:320; height:320; source:"../assets/chamber.svg"; opacity:Theme.dark?0.3:0.7; visible:!Theme.work }
 }
}

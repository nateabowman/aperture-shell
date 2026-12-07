import QtQuick
import qs.services
Rectangle {
 id: root
 property string text: ""
 property bool checked: false
 signal clicked()
 implicitWidth: label.implicitWidth+24; implicitHeight:40*Theme.scale
 radius:4; color:checked?Theme.blue:mouse.containsMouse?Theme.line:Theme.surface
 border.color:checked?Theme.blue:Theme.line
 opacity:enabled?1:0.45
 LabText { id:label; anchors.centerIn:parent; text:root.text; color:root.checked?"white":Theme.text }
 MouseArea { id:mouse; anchors.fill:parent; hoverEnabled:true; onClicked:root.clicked() }
 activeFocusOnTab:true
 Keys.onReturnPressed:clicked()
 Keys.onSpacePressed:clicked()
}

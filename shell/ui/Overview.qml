import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.ui
import qs.services
PanelWindow {
    id: win
    readonly property real textScale:Theme.scaleFor(win.screen)
    readonly property bool shown: Facility.panel === "overview"
    property int workspace: 1
    property int selected: 0
    readonly property var items: Windows.list.filter(w => w.minimized || w.ws===String(workspace))
    screen: Facility.panelScreen
    visible: win.shown
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.namespace: "aperture-overview"
    color: "transparent"; exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: win.shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onShownChanged: if (shown) { workspace = Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id>0 ? Hyprland.focusedWorkspace.id : 1; selected = 0; surface.forceActiveFocus() }
 Item { anchors.fill:parent
    Rectangle { anchors.fill: parent; color:Theme.base; opacity: 1; enabled: win.shown; TapHandler { onTapped: Facility.close() } }
    Item {
        id: surface; anchors { fill: parent; margins: 24 } opacity: 1; enabled: win.shown; focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) Facility.close()
            else if (event.key === Qt.Key_Left) win.selected = Math.max(0,win.selected-1)
            else if (event.key === Qt.Key_Right) win.selected = Math.min(win.items.length-1,win.selected+1)
            else if (event.key === Qt.Key_Return && win.items[win.selected]) { Windows.act("focus",win.items[win.selected].address); Facility.close() }
            else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
                var workspace = event.key-Qt.Key_0
                if ((event.modifiers & Qt.AltModifier) && win.items[win.selected]) Windows.move(win.items[win.selected].address,workspace)
                else { win.workspace = workspace; win.selected = 0 }
            } else return
            event.accepted = true
        }
        ColumnLayout {
            anchors.fill: parent; spacing: 12
            LabText { Layout.fillWidth:true; text:"Chamber "+win.workspace+" · 1–9 select · Alt+1–9 move · Enter focus · drag to move" }
            Item {
                id:map
                Layout.fillWidth:true; Layout.preferredHeight:130
                readonly property var monitors:Hyprland.monitors.values
                readonly property real minX:monitors.length?Math.min.apply(null,monitors.map(m=>m.x)):0
                readonly property real minY:monitors.length?Math.min.apply(null,monitors.map(m=>m.y)):0
                readonly property real maxX:monitors.length?Math.max.apply(null,monitors.map(m=>m.x+m.width)):1
                readonly property real maxY:monitors.length?Math.max.apply(null,monitors.map(m=>m.y+m.height)):1
                readonly property real factor:Math.min(width/Math.max(1,maxX-minX),height/Math.max(1,maxY-minY))
                Repeater {model:map.monitors;Rectangle {
                    required property var modelData
                    x:(modelData.x-map.minX)*map.factor;y:(modelData.y-map.minY)*map.factor
                    width:Math.max(80,modelData.width*map.factor-8);height:Math.max(64,modelData.height*map.factor-8)
                    color:Theme.surface;border.color:Theme.line;radius:4
                    Column {anchors {fill:parent;margins:8}
spacing:4
                        LabText {width:parent.width;text:modelData.name;color:Theme.muted}
                        Flow {width:parent.width;spacing:4;Repeater {
                            model:Hyprland.workspaces.values.filter(w=>w.monitor===modelData && w.id>0)
                            LabButton {required property var modelData;text:String(modelData.id);checked:win.workspace===modelData.id
                                onClicked:{win.workspace=modelData.id;win.selected=0}
                                DropArea {anchors.fill:parent;keys:["application/x-aperture-window"];onDropped:drop=>{Windows.move(drop.getDataAsString("application/x-aperture-window"),parent.modelData.id);drop.acceptProposedAction()}}
                            }
                        }}
                    }
                }}
                LabText {anchors.centerIn:parent;visible:!map.monitors.length;text:"Monitor schematic unavailable";color:Theme.muted}
            }
            Flow {
                Layout.fillWidth:true; spacing: 8
                Repeater {
                    model: 9
                    LabButton {
                        id: sector; required property int index
                        text: "Workspace "+(index+1); checked: win.workspace===index+1
                        onClicked: { win.workspace=index+1; win.selected=0 }
                        DropArea { anchors.fill: parent; keys: ["application/x-aperture-window"]; onDropped: drop => { Windows.move(drop.getDataAsString("application/x-aperture-window"),sector.index+1); drop.acceptProposedAction() } }
                    }
                }
                LabButton { text: "Go to workspace"; onClicked: { Windows.dispatch("hl.dsp.focus({ workspace = "+win.workspace+" })"); Facility.close() } }
            }
            Flickable {
                id:viewport
                Layout.fillWidth:true; Layout.fillHeight:true; Layout.minimumHeight:80; clip: true
                contentHeight:Math.max(height,grid.implicitHeight)
                Grid {
                    id: grid; width: parent.width; columns: Math.max(1,Math.floor(width/280)); spacing: 12
                    Repeater {
                        model: win.items
                        Rectangle {
                            id: card; required property var modelData; required property int index
                            width: (grid.width-(grid.columns-1)*grid.spacing)/grid.columns; height: 230
                            color: win.selected===index ? Theme.line : Theme.surface; border.color: win.selected===index ? Theme.blue : Theme.line
                            Drag.active: drag.active
                            Drag.dragType: Drag.Automatic
                            Drag.supportedActions: Qt.MoveAction
                            Drag.mimeData: ({"application/x-aperture-window":modelData.address})
                            DragHandler { id: drag; target: null }
                            TapHandler { onTapped: win.selected=card.index; onDoubleTapped: { Windows.act("focus",card.modelData.address); Facility.close() } }
                            Column {
                                anchors { fill: parent; margins: 10 } spacing: 8
                                Item {
                                    width: parent.width; height: 140
                                    readonly property var toplevel: Hyprland.toplevels.values.find(t => "0x"+t.address===card.modelData.address)
                                    readonly property var entry: DesktopEntries.heuristicLookup(card.modelData.cls)
                                    IconImage { anchors.centerIn: parent; implicitSize: 48; source: Quickshell.iconPath(parent.entry ? parent.entry.icon : card.modelData.cls.toLowerCase(),"application-x-executable"); visible: !capture.hasContent }
                                    LabText { anchors.bottom:parent.bottom; text:"Preview unavailable"; visible:!capture.hasContent }
                                    ScreencopyView { id: capture; anchors.fill: parent; captureSource: win.shown && !card.modelData.minimized && card.y+card.height>viewport.contentY && card.y<viewport.contentY+viewport.height && parent.toplevel ? parent.toplevel.wayland : null; live: win.shown && win.selected===card.index; constraintSize: Qt.size(width,height) }
                                }
                                Text { width: parent.width; text: (card.modelData.minimized?"Minimized · ":"")+card.modelData.title; color: Theme.text; font.family: "Inter"; font.pixelSize: 14*win.textScale; elide: Text.ElideRight; textFormat: Text.PlainText }
                                Text { text: card.modelData.cls; color: Theme.muted; font.pixelSize: 12*win.textScale }
                            }
                        }
                    }
                }
                LabText { anchors.centerIn:parent; visible:!win.items.length; text:"No windows in this chamber" }

            }
            Flow {
                Layout.fillWidth:true; spacing: 8
                LabButton { text: "Focus"; enabled: !!win.items[win.selected]; onClicked: { Windows.act("focus",win.items[win.selected].address); Facility.close() } }
                LabButton { text: "Minimize"; enabled: !!win.items[win.selected]; onClicked: Windows.act("minimize",win.items[win.selected].address) }
                LabButton { text:"Snap left"; enabled:!!win.items[win.selected]; onClicked:Windows.snap(win.items[win.selected].address,"left") }
                LabButton { text:"Restore"; enabled:!!win.items[win.selected]; onClicked:Windows.act("restore",win.items[win.selected].address) }
                LabButton { text:"Maximize"; enabled:!!win.items[win.selected]; onClicked:Windows.act("maximize",win.items[win.selected].address) }
                LabButton { text:"Float / tile"; enabled:!!win.items[win.selected]; onClicked:Windows.act("float",win.items[win.selected].address) }
                LabButton { text:"Close window"; enabled:!!win.items[win.selected]; onClicked:Windows.act("close",win.items[win.selected].address) }
                LabButton { text: "Close overview"; onClicked: Facility.close() }
            }
        }
    }
 }
}

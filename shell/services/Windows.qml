pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick
import "WindowModel.js" as WindowModel

// Every open window, for the taskbar and the window controls in the top bar.
Singleton {
    id: root
    property var list: []        // { address, cls, title, ws, minimized, focus, active }
    property var active: null
    // The same windows for views: addresses in the order the windows first appeared (it never
    // reshuffles, unlike Hyprland's own list, which is in stacking order) and a lookup by address.
    // All of these are only reassigned when something changed, so views are not rebuilt per poll.
    property var order: []
    property var byAddress: ({})
    readonly property var blank: ({ address: "", cls: "", title: "", ws: "", minimized: false, focus: -1, active: false })
    property string sig: ""
    property string hidden: ""
    readonly property string tool: Qt.resolvedUrl("../scripts/window-ops.py").toString().replace("file://", "")
    function act(cmd, address) {
        if (["minimize", "restore", "float", "toggle", "focus", "maximize", "close", "float-all"].indexOf(cmd) < 0) return
        if (address && !/^0x[0-9a-fA-F]{1,16}$/.test(address)) return
        var args = ["python3", tool, cmd]
        if (address) args.push(address)
        Operations.run("Window " + cmd, args)
    }
    function dispatch(lua) { Operations.run("Workspace",["hyprctl", "dispatch", lua]) }
    function snap(address, layout) {
        if (!/^0x[0-9a-fA-F]{1,16}$/.test(address) || ["left","right","tl","tr","bl","br","center"].indexOf(layout)<0) return
        Operations.run("Window snap",["python3",tool,"snap",layout,address])
    }
    function move(address,workspace) {
        if (!/^0x[0-9a-fA-F]{1,16}$/.test(address) || workspace<1 || workspace>999 || Math.floor(workspace)!==workspace) return
        Operations.run("Window move",["python3",tool,"workspace",address,String(workspace)])
    }
    Connections { target: Operations; function onCompleted(label,success) { if (label.startsWith("Window")) root.poll() } }

    Process {
        id: query
        command: ["hyprctl", "clients", "-j"]
        property string buf: ""
        stdout: SplitParser { splitMarker: ""; onRead: data => query.buf += data }
        onRunningChanged: {
            if (running) { buf = ""; return }
            try {
                var next = WindowModel.snapshot(JSON.parse(buf), root.order, root.hidden)
                if (next.signature === root.sig) return
                root.sig = next.signature
                root.byAddress = next.byAddress
                if (next.order.join() !== root.order.join()) root.order = next.order
                root.list = next.list
                root.active = next.active
            } catch (e) { }
        }
    }
    function poll() { if (!query.running) query.running = true; else again.start() }
    Timer { id: again; interval: 120; onTriggered: root.poll() }
    Timer { id: soon; interval: 60; onTriggered: root.poll() }
    Timer { id: titles; interval: 700; onTriggered: root.poll() }
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            var n = event.name
            if (n === "windowtitlev2") { if (!titles.running) titles.start(); return }
            if (n === "minimized") {
                var p = event.data.split(",")
                if (p[1] === "1") root.act("minimize", "0x" + p[0])
            }
            if (n === "activewindowv2" || n === "openwindow" || n === "closewindow" || n === "movewindowv2"
                || n === "fullscreen" || n === "workspacev2" || n === "minimized") soon.restart()
        }
    }
    Component.onCompleted: poll()
}

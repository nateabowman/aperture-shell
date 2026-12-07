pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// One serialized writer. Presentation reads validated snapshots; writes are
// debounced, including writes made while a save is in flight.
Singleton {
    id: root
    property var values: ({version:1,appearance:{dark:false,work:false,textScale:1},motion:{mode:"full"},sound:{volume:0.25,enabled:true,announcements:false},panels:{placement:"right"},launcher:{favorites:[],recents:[]},notifications:{dnd:false,criticalBypass:true,historyLimit:100},idle:{enabled:true,dimAfter:240,lockAfter:300,offAfter:360,sleepAfter:1200},monitors:{}})
    readonly property var appearance: values.appearance
    readonly property var motion: values.motion
    readonly property var sound: values.sound
    readonly property var launcher: values.launcher
    readonly property var notifications: values.notifications
    property bool ready: false
    property bool pending: false
    property bool dirty: false
    property bool available: false
    property string status: "Loading preferences…"
    property string path: ""
    property var tools: ({})
    property var queue: []
    property var inFlight: null
    property string failure: ""
    signal completed(string action, bool success)

    function set(section, key, value) {
        if (!ready || !values[section] || values[section][key] === undefined) return false
        if (JSON.stringify(values[section][key]) === JSON.stringify(value)) return true
        var candidate = JSON.parse(JSON.stringify(values))
        candidate[section][key] = value
        // Check basic types/ranges locally so legacy property aliases remain safe.
        var old = values[section][key]
        if (typeof old !== typeof value) return false
        var enums = {mode:["full","reduced","disabled"],placement:["left","right"]}
        if (enums[key] && enums[key].indexOf(value)<0) return false
        var ranges = {textScale:[0.8,2],volume:[0,1],historyLimit:[0,500],dimAfter:[30,86400],lockAfter:[30,86400],offAfter:[30,86400],sleepAfter:[30,86400]}
        if (ranges[key] && (!isFinite(value) || value<ranges[key][0] || value>ranges[key][1])) return false
        var i = candidate.idle
        if (!(i.dimAfter <= i.lockAfter && i.lockAfter <= i.offAfter && i.offAfter <= i.sleepAfter)) return false
        values = candidate
        dirty = true
        saveTimer.restart()
        return true
    }
    function setMonitor(name,scale) {
        if(!ready || !name || name.length>128 || !isFinite(scale) || scale<0.8 || scale>2) return false
        var candidate=JSON.parse(JSON.stringify(values))
        candidate.monitors[name]={textScale:scale}
        if(Object.keys(candidate.monitors).length>32)return false
        values=candidate;dirty=true;saveTimer.restart();return true
    }
    function flush() {
        if (!dirty || !ready) return
        dirty = false
        request({action:"save", value:JSON.parse(JSON.stringify(values))})
    }
    function request(command) {
        queue = queue.concat([command])
        pump()
    }
    function pump() {
        if (!available || pending || !queue.length) return
        inFlight = queue[0]
        queue = queue.slice(1)
        pending = true
        worker.write(JSON.stringify(inFlight) + "\n")
    }
    function reset(section) { flush(); request({action:"reset", section:section}) }
    function importFile(file) { flush(); request({action:"import", path:file}) }
    function exportFile(file) { flush(); request({action:"export", path:file}) }
    function diagnose() { request({action:"diagnostics"}) }
    function retry() { if (!worker.running) worker.running = true; else flush() }
    Timer { id: saveTimer; interval: 300; onTriggered: root.flush() }
    Process {
        id: worker
        command: ["python3", Qt.resolvedUrl("../scripts/preferences.py").toString().replace("file://", "")]
        stdinEnabled: true
        running: true
        onStarted: {
            root.available = true
            root.pending = false
            root.queue = [{action:"load"}].concat(root.queue)
            root.pump()
        }
        stdout: SplitParser {
            onRead: line => {
                try {
                    var response = JSON.parse(line)
                    var action = root.inFlight ? root.inFlight.action : ""
                    if (response.ok) {
                        // Never replace an edit made after a save was queued.
                        if (response.value && !root.dirty && !root.queue.some(c => c.action === "save")) root.values = response.value
                        if (response.tools) root.tools = response.tools
                        root.path = response.path || root.path
                        if (action === "save" || action === "import" || action === "reset") root.failure = ""
                        root.status = root.failure || response.message || (action === "load" ? "Loaded" : "Saved")
                        root.ready = true
                    } else {
                        root.failure = response.message || "Operation failed"
                        root.status = root.failure
                        // Reload the validated store after a rejected candidate.
                        if (action === "save" && response.kind === "io") root.dirty = true
                        else if (action === "save" && !root.dirty) root.queue = [{action:"load"}].concat(root.queue)
                    }
                    root.pending = false
                    root.completed(action, !!response.ok)
                    root.inFlight = null
                    root.pump()
                } catch (error) { root.status = "Invalid preference worker response" }
            }
        }
        stderr: StdioCollector { onStreamFinished: if (text.length) root.status = text.trim() }
        onExited: (code, exitStatus) => {
            root.available = false
            if (root.inFlight) root.queue = [root.inFlight].concat(root.queue)
            root.inFlight = null
            root.pending = false
            root.status = "Preference worker stopped (" + code + "). Retry from diagnostics."
        }
    }
}

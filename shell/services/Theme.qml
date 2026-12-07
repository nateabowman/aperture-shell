pragma Singleton
import QtQuick
import Quickshell
Singleton {
 readonly property bool dark: Preferences.appearance.dark
 readonly property bool work: Preferences.appearance.work
 readonly property color base: dark ? "#202428" : "#f7f6f1"
 readonly property color surface: dark ? "#2b3035" : "#ffffff"
 readonly property color text: dark ? "#f5f4ee" : "#272c30"
 readonly property color muted: dark ? "#b5bec5" : "#59636a"
 readonly property color line: dark ? "#46515a" : "#dce0df"
 readonly property color orange: "#d66b22"
 readonly property color blue: dark ? "#75bcdf" : "#177da6"
 function scaleFor(screen) {
  var override=screen?Preferences.values.monitors[screen.name]:null
  return override && override.textScale!==undefined?override.textScale:Preferences.appearance.textScale
 }
 readonly property real scale: Preferences.appearance.textScale
 readonly property int duration: work || Preferences.motion.mode==="disabled" ? 0 : Preferences.motion.mode==="reduced" ? 80 : 160
}

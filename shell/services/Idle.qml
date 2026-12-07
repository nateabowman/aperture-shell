pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Wayland
Singleton {
 id:root
 IdleMonitor { timeout:Preferences.values.idle.lockAfter; enabled:Preferences.ready && Preferences.values.idle.enabled && !Facility.inhibitIdle; onIsIdleChanged:if(isIdle && !Facility.locked) Facility.lock(false) }
}

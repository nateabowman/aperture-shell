import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import qs.services
Scope {
 id:root
 property string message:"Enter your account password"
 property bool prompt:false
 property bool echo:false
 Connections { target:Facility; function onLockRequested() { root.message="Enter your account password";lock.locked=true;Facility.locked=true;acquire.restart() } }
 Timer {id:acquire;interval:5000;onTriggered:if(!lock.secure){lock.locked=false;Facility.locked=false;Facility.suspendAfterLock=false;Operations.state="failure";Operations.message="Compositor did not confirm the session lock. Suspend cancelled.";Facility.panel="session"}}
 PamContext {
  id:pam
  onPamMessage: { root.message=pam.message;root.prompt=pam.responseRequired;root.echo=pam.responseVisible }
  onCompleted: result=> {root.prompt=false;if(result===PamResult.Success) {lock.locked=false;Facility.locked=false} else root.message="Authentication failed. Try again."}
  onError: {root.prompt=false;root.message="Authentication error. Try again."}
 }
 WlSessionLock {
  id:lock
  onSecureStateChanged: if (secure && Facility.suspendAfterLock) { Facility.suspendAfterLock=false;Operations.run("Suspend",["systemctl","suspend"]) }
  WlSessionLockSurface {
   color:Theme.base
   onVisibleChanged:if(!visible)secret.text=""
   Column { anchors.centerIn:parent; width:Math.min(420,parent.width-48); spacing:24
    LabText { text:Theme.work?"Locked":"APERTURE / ACCESS CONTROL"; font.pixelSize:24 }
    LabText { width:parent.width; wrapMode:Text.Wrap; text:root.message }
    TextField { id:secret; width:parent.width; echoMode:root.echo?TextInput.Normal:TextInput.Password; enabled:root.prompt; focus:root.prompt; onAccepted:{var response=text;text="";root.prompt=false;pam.respond(response);response=""} }
    LabButton { text:pam.active?"Authenticating…":"Authenticate"; enabled:!pam.active; onClicked:pam.start() }
   }
  }
 }
}

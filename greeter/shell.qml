import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Services.Greetd
ShellRoot {
 id:root
 property string message:Greetd.available?"Identify yourself":"greetd unavailable — visual preview only"
 property bool responding:false
 property bool echo:false
 property var sessions:[]
 Process { running:true;command:["python3",Qt.resolvedUrl("sessions.py").toString().replace("file://", "")];stdout:StdioCollector { onStreamFinished: {try {root.sessions=JSON.parse(text)} catch(e) {root.message="Session enumeration failed"}} } }
 Connections { target:Greetd
  function onAuthMessage(message,error,responseRequired,echoResponse) {root.message=message;root.responding=responseRequired;root.echo=echoResponse;secret.text="";secret.forceActiveFocus()}
  function onAuthFailure(message) {root.message=message;root.responding=false;secret.text=""}
  function onError(error) {root.message=error;root.responding=false;secret.text=""}
  function onReadyToLaunch() {if(root.sessions[session.currentIndex]) Greetd.launch(root.sessions[session.currentIndex].argv)}
 }
 PanelWindow {
  anchors {top:true;bottom:true;left:true;right:true}
color:"#f7f6f1"
  WlrLayershell.keyboardFocus:WlrKeyboardFocus.Exclusive
  Column { anchors.centerIn:parent;width:420;spacing:24
   Text { text:"APERTURE / PERSONNEL INTAKE";font.pixelSize:24;color:"#272c30" }
   Text { width:parent.width;text:root.message;wrapMode:Text.Wrap }
   TextField { id:user;width:parent.width;placeholderText:"Username";enabled:!root.responding }
   ComboBox { id:session;width:parent.width;model:root.sessions;textRole:"name" }
   TextField { id:secret;width:parent.width;visible:root.responding;echoMode:root.echo?TextInput.Normal:TextInput.Password;onAccepted:{var s=text;text="";root.responding=false;Greetd.respond(s);s=""} }
   Button { text:root.responding?"Continue":"Sign in";enabled:Greetd.available && root.sessions.length>0;onClicked:{if(root.responding){var s=secret.text;secret.text="";root.responding=false;Greetd.respond(s);s=""}else Greetd.createSession(user.text)} }
   Button { text:"Cancel";onClicked:{secret.text="";root.responding=false;Greetd.cancelSession()} }
  }
 }
}

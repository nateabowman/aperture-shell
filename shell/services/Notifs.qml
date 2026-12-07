pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
Singleton {
 id:root
 property var popups:[]
 property var history:[]
 property var deadlines:({})
 readonly property bool quiet:Preferences.notifications.dnd || Facility.focusing || Facility.locked
 function drop(n) {
  popups=popups.filter(p=>p.id!==n.id)
  history=history.map(e=>e.id===n.id?{id:e.id,appName:e.appName,summary:e.summary,body:e.body,actions:[],notification:null,received:e.received}:e)
  var d=Object.assign({},deadlines);delete d[n.id];deadlines=d
 }
 function dismiss(entry) {if(entry.notification)entry.notification.dismiss();history=history.filter(e=>e.id!==entry.id)}
 onQuietChanged:if(quiet)popups=popups.filter(n=>!Facility.locked && Preferences.notifications.criticalBypass && n.urgency===NotificationUrgency.Critical)
 NotificationServer {
  id:server
  actionsSupported:true;bodySupported:true;bodyMarkupSupported:false;keepOnReload:true
  onNotification:n=>{
   n.tracked=true
   var d=Object.assign({},root.deadlines);d[n.id]=Date.now()+(n.expireTimeout>0?n.expireTimeout:5000);root.deadlines=d
   n.closed.connect(()=>root.drop(n))
   var entry={id:n.id,appName:n.appName,summary:n.summary,body:n.body,actions:n.actions,notification:n,received:Date.now()}
   root.history=[entry].concat(root.history.filter(e=>e.id!==n.id)).slice(0,Preferences.notifications.historyLimit)
   if((!root.quiet || (Preferences.notifications.criticalBypass && n.urgency===NotificationUrgency.Critical)) && !Facility.locked)
    root.popups=root.popups.filter(p=>p.id!==n.id).concat([n]).slice(-4)
  }
 }
 Timer {
  interval:500;running:server.trackedNotifications.values.length>0;repeat:true
  onTriggered:{var now=Date.now();server.trackedNotifications.values.slice().forEach(n=>{if(n.expireTimeout!==0 && root.deadlines[n.id]<=now)n.expire()})}
 }
}

# Verification — 2026-10-06

This is a development build. Verified means the named check actually ran. No successful hardware, login, boot or session-lock test is implied by an offscreen rendering.

| Area | Implementation / evidence | Acceptance status |
| --- | --- | --- |
| Independent project and session | Separate QML/services/helpers, namespace, Lua and UWSM entries | Files produced; actual login selection unverified |
| Target versions | Installed Hyprland 0.56.2 and Quickshell 0.3.1 inspected | Verified |
| Compositor config | `Hyprland --verify-config` for desktop and greeter | Both `config ok` |
| Preferences | Atomic persistence, private permissions, type/range/order validation, duplicate-key/size rejection, recovery, import/export/reset | Six automated tests pass |
| Install/reinstall/remove | User and system installers exercised under temporary roots, prior bytes/modes restored, local edits protected | Two automated tests pass; real installation intentionally not applied |
| Window identity / geometry | Stable ordering under reorder/close/reopen, stale-address rejection, scaled/rotated bounds, snap clamping | Four automated tests pass |
| Presentation | Production layout adapted to offscreen floating windows | Launcher light 1280×800, settings dark 800×600, controls work 1920×1080, light background and unavailable overview rendered and inspected |
| QML composition | Full shell including lock compiled with window adapter; greeter compiled separately | Offscreen load passes; Wayland-specific behavior unverified |
| Launcher | Desktop entry search, favorites/recents, keyboard handlers, real `execute()` call | Installed desktop entries displayed; real launch and key events unverified |
| Bars / tray / battery | Per-screen layer bars and event services | Live devices/tray unverified; bar wrapping at extreme text scales needs work |
| Overview | Monitor schematic, compositor toplevel captures, bounded visibility, keyboard focus/move, drag/drop, minimized access | Source implemented; live previews/drag/drop unverified |
| Audio | PipeWire object tracking and selection/volume/mute; wpctl key controls | PipeWire connection denied by sandbox; **no real audio operation verified** |
| Network / Bluetooth | Read-only status, native manager launches for authentication/pairing | Socket access denied; native UI interaction unverified; no custom in-shell agent |
| Brightness / power | Device discovery, brightnessctl changes, powerprofilesctl selections/status | Hardware operations unverified; brightness buttons currently target default device |
| Notifications | D-Bus server, actions, expiry, dismissal, bounded memory history, DND/critical policy | D-Bus blocked; protocol behavior unverified; persistent history not implemented |
| Focus / work / motion / cues | Reversible focus overlay, work suppression, local generated cues, local speech cooldown, brief opening opacity transition | Visual work mode checked; timer expiry/speech and interrupted animations unverified |
| Idle | Wayland idle-lock monitor and inhibitor | Runtime protocol unverified; dim/DPMS/timed suspend absent |
| Lock / suspend | Wayland session lock, PAM prompts, secret clearing, compositor-confirmed suspend gate, acquisition failure timeout | Compilation only; **security-critical live acceptance outstanding** |
| Session actions | Explicit confirmation and errors, UWSM logout / systemctl restart/shutdown | Not executed |
| Plymouth | Original actual-progress/message theme and prompt callbacks | Files staged; boot/VM rendering not exercised |
| greetd | Separate Quickshell greeter, masked/echoed prompts, error states, session enumeration and launch | Offscreen QML loads; actual greetd authentication unverified |
| Optional extraction | User-installed VPK path, external output, provenance hashes | Source checked against upstream API; no game files extracted |
| Demonstration | Capture instructions and timing disclosure supplied | **Requested working 20-second demo not produced** |
| OVERWATCH preservation | Initial full-file hashes captured; no APERTURE write commands target OVERWATCH | Concurrent drift detected; cannot claim byte-for-byte unchanged. See `overwatch-audit.json` |
| Efficiency / monitor removal | Event-based windows, visible-only hardware refresh, loader teardown on overview close, fallback panel screen | Source review only; CPU, mixed scaling and hot-unplug runtime checks outstanding |

The nested test attempted a private D-Bus socket at a temporary path and failed with `Operation not permitted`. Direct runtime attempts likewise could not create IPC sockets or connect to PipeWire. Docker socket access is also denied. Machine-wide activation was left untouched as requested.

Remaining implementation work: native in-shell NetworkManager authentication, fuller Bluetooth integration, per-device brightness selection, complete idle timing, application/operations error history, greeter selection persistence, scrollable bar behavior at extreme scaling, stronger panel interruption tests and additional monitor layout controls. Per-monitor text scaling is available in settings; mixed-scale runtime acceptance remains outstanding.

Before claiming release acceptance, run the nested compositor on an unrestricted local session, test small/large and mixed-scale monitors and unplug routing, verify real application launching and one reversible audio operation, then exercise PAM/lock/suspend failures and resume in a disposable VM. Test greetd success/failure and Plymouth prompt/progress in that VM. Finally measure idle CPU and capture the requested demo from those working surfaces.

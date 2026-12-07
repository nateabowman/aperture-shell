# APERTURE OS

An independent Quickshell desktop for Hyprland 0.56.2 / Quickshell 0.3.1. Warm laboratory surfaces, chamber workspaces, original diagrams and quiet audio cues. MIT code; no game assets required. Reviewed OVERWATCH service adaptations are attributed in NOTICE.

**Status: implemented development build, not live-session accepted.** Isolated tests and adapted offscreen layouts pass. This environment denies Unix sockets, preventing nested Wayland, D-Bus, PipeWire and authentication verification. No machine-wide configuration or active session was changed. Read [the verification matrix](docs/VERIFICATION.md) before using boot/login integration.

## Start and select a session

Required: `python3`, `qs`, `Hyprland`, `uwsm`. Runtime integrations: PipeWire/WirePlumber (`wpctl`, `pw-play`), NetworkManager (`nmcli`, `nm-connection-editor`), BlueZ with `blueman-manager` and its real authentication agent, `brightnessctl`, `powerprofilesctl`, PAM, UPower. Inter or another installed sans font is used with system fallback. `espeak` is optional for local announcements, which default off.

From this directory, review the installer output then apply:

```sh
python3 install.py install
python3 install.py install --apply
```

This copies an independent shell, session configuration and user session entry. It never edits OVERWATCH or your ordinary Hyprland configuration. Log out and select **APERTURE OS** in a session picker that reads user session entries. `~/.local/bin` should be on your PATH. To run a disposable nested session first:

```sh
python3 tests/nested.py --seconds 120
```

Do not start a second notification daemon in the same D-Bus session. Starting `shell/scripts/aperturectl start` inside your existing desktop is possible but will add its background/bar to that compositor; prefer the nested test or the independent session.

The standalone Lua configuration copies only the detected eDP-1 display (2560×1600 at 165 Hz, scale 1.6), flat pointer acceleration and terminal choice. Additional monitors use preferred mode. Change `~/.config/aperture/hyprland.lua` for your own hardware. Tiling is default; no titlebar plugin is loaded.

## Bindings and IPC

| Binding | Action |
| --- | --- |
| Super+Space | Equipment directory |
| Super+Tab | Chamber schematic / windows |
| Super+X / Super+Z | Controls / settings |
| Super+A | Notification history |
| Super+L | Lock |
| Super+Alt+C | Confirmed session actions |
| Super+Return | Kitty |
| Super+Q / Super+F | Close / fullscreen |
| Super+Alt+Space | Float / tile |
| Super+1…9 | Workspace (physical number-row keys) |
| Super+Shift+1…9 | Move window to workspace |
| Super+arrows | Focus direction |
| Super+mouse buttons | Move / resize |

`aperturectl` supports `start`, `stop`, `launcher`, `overview`, `controls`, `settings`, `notifications`, `session`, `diagnostics`, `lock`, `work`, `close`, `state`, `focus [minutes]` and volume controls. `focus 0` cancels. Stop refuses to quit while locked. IPC targets the APERTURE config path and current display; compositor operations inherit its instance signature. Window restore metadata uses a per-instance `aperture` runtime directory.

Launcher: type to search; arrows select; Enter launches; Escape closes; stars pin favorites. Favorites precede recent applications. Original application names and descriptions remain visible. Bottom actions reach shell panels. Overview: 1–9 select a workspace, arrows choose a window, Enter focuses, Alt+1–9 moves; drag cards to a workspace. Minimized windows remain accessible. Monitor schematic and previews use real compositor objects; missing previews are identified. Capture is bounded and restricted to visible cards, with only the selected card live. Closing destroys the overview and its capture objects.

## Preferences and policies

Versioned preferences live at `$XDG_CONFIG_HOME/aperture/preferences.json`, defaulting to `~/.config/aperture/preferences.json`. Writes are serialized, debounced, private, fsynced and atomically replaced; invalid imports are rejected. Corruption falls back to a validated last-good snapshot without immediately deleting the corrupt original. Settings provides import/export and appearance reset; the worker also supports per-section resets. Files may be inspected and restored from `preferences.last-good.json` while the shell is stopped.

Dark appearance, text scale, panel edge, motion, sound volume/cues, announcements, DND, critical bypass and idle lock are configurable. Work mode uses ordinary labels and suppresses decorative imagery, sounds, announcements and motion. Focus defaults to 25 minutes and temporarily suppresses noncritical popups without rewriting your DND preference. Critical bypass follows your configured policy. History is bounded, memory-only and preserves application content; actions remain available while a notification is live.

Network and Bluetooth actions launch native managers for their authentication agents. Hardware status reads only while the controls panel is open. Errors and pending command status are shown. The idle inhibitor lasts for this shell lifetime. Current automatic idle behavior locks after the configured interval; automatic dim, DPMS and timed suspend are not yet implemented.

Session locking uses `ext-session-lock-v1` and PAM's default configuration, handles echoed and secret prompts, and clears submitted fields. **PAM/lock behavior has not been exercised on a real compositor here.** Suspend runs only after compositor confirmation of the lock. Acquisition timeout cancels suspend and reports failure. Logout/restart/shutdown require an explicit labelled confirmation.

## Boot and login staging

Dependencies: greetd, Plymouth, Quickshell with greetd/PAM/session-lock support and Hyprland. Inspect the separate system installer:

```sh
python3 install.py install --scope system
sudo python3 install.py install --scope system --apply
```

It stages `/usr/share/aperture/greeter`, a Plymouth theme, a system session entry and `/etc/greetd/aperture.toml` **as an example**. It does not replace `/etc/greetd/config.toml`, restart greetd, switch the active Plymouth theme or rebuild the initramfs. Existing sessions stay installed. The greeter enumerates standard session directories and sends username, prompt responses and the selected argument array through greetd.

Activate only after disposable VM verification. Record your current greetd configuration, the output of `plymouth-set-default-theme`, and the distribution-specific initramfs process before changing them. Use the staged greetd example with an existing greeter account. Select the Plymouth theme with your distribution's tooling. Revert using those recorded values; no previous theme is hardcoded. The theme uses actual Plymouth messages/progress and authentication prompt callbacks; it never delays boot to finish an animation.

## Removal and recovery

```sh
python3 install.py remove
python3 install.py remove --apply
sudo python3 install.py remove --scope system --apply
```

Removal restores prior file bytes and permissions from private manifests. Reinstallation retains original backups. Local edits cause removal to stop before writing; preserve the edited file, restore the installed version or resolve the manifest deliberately. Empty APERTURE directories and user preferences are retained. Since installers do not activate system settings, they have no prior global theme or greetd selection to restore. If you activate them manually, undo those choices first using your recorded backups.

For a failed session, use a VT and select your prior session after logout. Never kill the shell while it holds a session lock: conforming compositors intentionally remain locked if the locker dies. Preferences can be recovered without replacing any unrelated config.

## Development, previews and optional assets

```sh
python3 -m unittest discover -s tests -v
Hyprland --verify-config -c "$PWD/hypr/hyprland.lua"
Hyprland --verify-config -c "$PWD/greeter/hyprland.lua"
python3 tests/preview.py --panel launcher --output /tmp/aperture.png
python3 tests/preview.py --panel settings --mode dark --width 800 --height 600
```

The preview adapts layer windows to offscreen floating windows in temporary XDG directories. It demonstrates production layout only; it does not simulate successful hardware, compositor or authentication operations. Captured layout images are under `docs/`.

Optional local game extraction, with Python [ValvePython/vpk](https://github.com/ValvePython/vpk) installed in a separate virtual environment:

```sh
python3 tools/extract_portal.py "/path/to/Portal 2" "/path/outside/repository/aperture-assets"
```

It extracts selected raw assets and records source path plus hashes. It refuses a repository destination. The default shell does not load these files. Do not redistribute extracted game content.

See [verification](docs/VERIFICATION.md) and [demo status](docs/DEMO.md) for outstanding acceptance work. The OVERWATCH audit observed concurrent changes from outside this task; its original hash inventory and drift report are retained, and no attempt was made to revert them.

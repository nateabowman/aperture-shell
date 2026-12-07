# Demonstration status

No live boot/login/desktop demo was produced: this execution environment cannot create the Unix sockets required for Wayland, D-Bus or greetd tests. The PNG files here are **adapted offscreen production layouts**, not evidence of a successful boot or authenticated login.

After disposable-VM acceptance, capture roughly 20 seconds from working surfaces:

| Edited timeline | Working surface |
| --- | --- |
| 0–3 s | Plymouth progress driven by actual VM boot |
| 3–6 s | greetd personnel intake with a disposable test account |
| 6–9 s | APERTURE desktop arrival |
| 9–12 s | Search and launch a real application |
| 12–16 s | Live compositor-backed overview; focus/move |
| 16–20 s | Actual equipment controls and restored audio level |

Use a Wayland screen recorder inside the VM or the VM viewer capture. Edit pauses explicitly. Include the caption “Edited timing · disposable test authentication · boot duration varies.” Do not imply every cold boot completes in 20 seconds. Never capture a real password or record a production account's authentication.

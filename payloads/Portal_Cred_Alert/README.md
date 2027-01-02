# Evil Portal Creds Alert

Get told, on the Pager itself, the moment someone submits to your evil portal. No need to
sit watching a log file or a laptop.

## What it does

Runs next to a live evil portal and watches the loot file the portal writes,
`/root/logs/credentials.json`. The instant a new submission lands it:

- buzzes (`VIBRATE`),
- turns the LED red,
- plays a short ringtone,
- pops an on-screen `ALERT` showing the captured fields - name, email, password, phone, and the
  client IP it came from (whichever the portal page collected).

Then it goes back to watching (LED green) for the next one. Leave it running; close the payload
to stop.

## Use it with the Evil Portal Wizard

1. Stand up a portal with the **Evil Portal Wizard**.
2. Launch **Evil Portal Creds Alert** and leave it open.
3. When a client fills in the portal page, the Pager buzzes and shows you what they typed.

The submissions are always saved to `/root/logs/credentials.json` too (one labelled block per
submit, blank-line separated), so you still have them after you close the alert.

## Notes

- Everything stays on the Pager - no network, no external push, no phone notification.
- It keys off the loot file growing, so it catches any submission the portal logs, whatever the
  portal page is.
- The ringtone is a built-in RTTTL tune; the LED and buzz work on the Pager hardware.

## Why a separate payload

This firmware has no built-in event for a web-portal submission (the evil portal's own `notify`
hook is dead because `/usr/bin/notify` is missing, and the native `pineapple_auth_captured` alert
is for enterprise EAP auth only, not the web form). Watching the loot file is the reliable way to
get a live on-device alert.

## Credits

Made by DaGromflomite. Claude (AI) helped write the code. Works alongside the Hak5 evil_portal
payloads and the Evil Portal Wizard.

# Evil Portal Creds Alert (v3.1)

On-device alert the instant someone submits to your evil portal: the Pager **buzzes**, the
**LED goes red**, a **ringtone** plays, and a full-screen box pops showing the captured fields
(name, email, password, phone, SSID, source IP). Everything stays on the Pager — no network,
no external push.

## Why three files (not a single payload)

This firmware has **no built-in event** for an evil-portal web-form submission, and the portal's
PHP runs as user `nobody`, which **cannot** reach the UI alert socket (`/tmp/api.sock` is
root-only). So the alert must be fired from a **root context**. This payload is therefore three
parts:

| File | Installs to | Role |
|---|---|---|
| `payload.sh` | `/root/payloads/alerts/handshake_captured/evil_portal_creds/payload.sh` | the alert handler (guarded: only acts on the `evil_portal_credentials` event) |
| `service/evilportal-alertd.sh` | `/root/evilportal-alertd.sh` | root dispatcher: polls the portal loot file, parses each new submission, fires the handler |
| `service/evilportal-alertd.init` | `/etc/init.d/evilportal-alertd` | procd service that runs the dispatcher at boot (respawn) |

The handler lives under `handshake_captured` so it appears in the Alerts dashboard and can be
toggled there, but it is guarded (`[ "$_ALERT" = evil_portal_credentials ] || exit 0`) so it
stays silent on real handshakes and only fires when our own dispatcher calls it.

## Install

```sh
# handler
mkdir -p /root/payloads/alerts/handshake_captured/evil_portal_creds
cp payload.sh /root/payloads/alerts/handshake_captured/evil_portal_creds/payload.sh

# dispatcher + service
cp service/evilportal-alertd.sh  /root/evilportal-alertd.sh
cp service/evilportal-alertd.init /etc/init.d/evilportal-alertd

chmod +x /root/evilportal-alertd.sh /etc/init.d/evilportal-alertd \
         /root/payloads/alerts/handshake_captured/evil_portal_creds/payload.sh

/etc/init.d/evilportal-alertd enable
/etc/init.d/evilportal-alertd start
```

## Upgrade survival

The handler and dispatcher live on `/mmc` (they survive a firmware upgrade). The init service
lives on the root overlay, which a firmware flash **wipes** — re-copy `evilportal-alertd.init`
to `/etc/init.d/` and `enable`/`start` it after any upgrade. This is automated in
`/root/restore-path-fixups.sh`.

## Notes

- Portal loot file watched: `/root/logs/credentials.json`. The dispatcher handles both the
  labeled multi-line block format and JSONL.
- Fires once per submission. Stays entirely on-device.
- Made by DaGromflomite; Claude (AI) helped write the code.

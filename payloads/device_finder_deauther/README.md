# Device Finder / Deauther

**Author:** DaGromflomite
**Category:** `recon/access_point` (targeted — launches from a selected AP in Recon)
**Version:** 1.1

## What it's for

You scan, a network looks empty — **0 connected clients** — but you're sure devices are on
it. They're not gone, they're **asleep** (802.11 power-save): associated but silent, so Recon
never sees them. You can't target a client you can't see.

This payload breaks that. It first reads how many clients are **actually associated** to the
AP straight from the AP's **own beacon** (the BSS Load / Station Count field) — which counts
the sleepers too — and tells you the number **without transmitting anything**. Then, only if
you choose to, it deauths (or channel-switches, or both) to wake and **surface** those clients
and grab any handshakes.

It never blind-sprays: you always see the count (or "unavailable" / "0") and decide.

## How it works

1. **Pick an AP in Recon → Device Finder / Deauther.** Target BSSID/channel come from the
   Recon selection (`_RECON_SELECTED_AP_*`).
2. **Silent count.** Locks the AP's channel (`PINEAPPLE_EXAMINE_BSSID`), samples its beacon,
   and parses the **BSS Load Station Count**. Reports e.g. *"reports 4 associated client(s)."*
3. **You decide — the count is on the decision screen itself** (v1.1), never hidden behind it.
   The action picker is titled *"Found N device(s) on &lt;SSID&gt;. Deauth now?"* and the confirm
   screen repeats the count. At 0 or unknown the title says so
   (e.g. *"&lt;SSID&gt;: 0 devices associated. Deauth now?"*) — pick an action to proceed, or
   cancel to bail. WPA3/PMF detected → warns plain deauth is ignored, steer to CSA.
4. **Action:** `Deauth all clients` / `Channel-Switch (CSA)` / `Combined (deauth + CSA)`.
5. **Capture + surface.** Holds the channel, runs a full-frame `tcpdump` capture while firing
   3 bursts, then lists the **client MACs that surfaced** and converts any handshake to
   hashcat 22000 (`hcxpcapngtool --all`). Reports clients surfaced + handshake crackable/none.

## Notes / limits

- **BSS Load is the AP's self-report.** Most consumer/ISP APs advertise it (verified on
  eerro-smedley, SpectrumSetup). Some don't (e.g. printers, some hidden/6GHz BSSIDs) — then
  you get no silent count and fall back to the deauth-probe.
- It gives a **count, not MAC addresses** — the MACs appear only after the deauth surfaces
  the clients.
- **WPA3/PMF** clients ignore plain deauth; use the **CSA** option there.
- Loot: `/root/loot/pcap/` (raw) and `/root/loot/handshakes/` (hashcat 22000). Empty runs
  discard their own pcap.

## Requirements

`wlan1mon` (start Wi-Fi Recon first), `tcpdump`, `python3`, and `hcxpcapngtool` (hcxtools) for
the 22000 conversion. All present on current Pager firmware.

## Validated

Field-tested on-device: captured **3 crackable handshakes** off a real multi-client AP. A lone,
far client (−86 dBm) correctly returned 0 surfaced / nothing crackable with no false positives.
Best results on a **strong-signal AP with multiple active clients** — a weak or lone client may
not reconnect after the deauth.

Authorized engagements only.

# Evil WPA Setup

Sets up the Pager's Evil WPA attack from one menu, instead of clicking through
PineAP > Evil WPA, Open AP, and SSID Pool by hand.

Pick a target, set the options, and it turns on a WPA access point on `wlan0wpa` and
leaves it running. Close the payload and the AP stays up. Turn it off in Settings when
you're done. While it's on, handshakes get saved to `/root/loot/handshakes/`.

## Steps

1. **Target** - "Clone nearby AP name" reads the recon scan and shows only the networks
   that are advertising right now (seen in the last 5 minutes), strongest signal first, so
   you clone a real AP whose clients are nearby. Or "Pick SSID from pool" lists the current
   pool.
2. **BSSID** - when you clone a nearby AP this defaults to **that AP's real BSSID**, which
   is what makes it a true twin and what gets the captured handshake filed under the real
   network (see the note below). You can fall back to the Pager's own MAC or type one in.
   From the pool there's no single real AP to clone, so it's own MAC or manual.
3. **WPA type** - WPA2 first, then WPA2/3, WPA3, WPA.
4. **Passphrase** - type it, 8 characters or more. Default is `12345678`.
5. **Hidden** - yes or no.
6. **Confirm** and it goes live.

## Notes

- The AP is written to the Pager's real wifi settings, so it keeps running after the
  payload exits and shows up as a toggle in Settings.
- The clone list only shows APs recon has heard in the last 5 minutes (`SCAN_WINDOW_SEC`
  at the top of the script). recon keeps months of old scans; without the window you'd be
  picking from thousands of networks that aren't on the air anymore.
- You don't turn capture on - pineapd already logs handshakes to the loot folder.
- **Use the real AP's BSSID when you clone.** A WPA twin is only a real clone when it
  carries the target's MAC, and the handshake you capture is then stamped with that MAC, so
  the cracked password lands against the real network instead of the Pager's address. The
  catch: if the real AP is still on the air with the same name and MAC, a client can get
  stuck between the two. Knock the real AP down so its clients roam to you - deauth it with
  `squanch_extended_deauth` (or `fenris`) and/or out-signal it. With the real AP off the
  air the collision is a non-issue and you get the handshake stamped correctly. Own-MAC is
  left in for when you just want an AP up and don't care about attribution.

## Versions

- **1.1** (current) - clone list now shows only currently-advertising APs (recency filter
  on the recon scan); cloning defaults to the target AP's real BSSID so loot maps to the
  right network.
- **1.0** - `versions/1.0/`. Clone list showed all recon history; defaulted to the Pager's
  own MAC. To downgrade, copy `versions/1.0/payload.sh` back over the live one.

## Credits

Made by DaGromflomite. Tested on a real Pager. Claude (AI) helped write the code.

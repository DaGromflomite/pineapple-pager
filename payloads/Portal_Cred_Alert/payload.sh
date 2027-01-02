#!/bin/bash
# Title: Evil Portal Creds Alert
# Description: Full-screen alert with the captured credentials the instant someone submits to the evil portal - buzz, red LED and a ringtone. Fires once per capture. Triggered by the evil_portal_credentials event.
# Author: DaGromflomite
# Version: 3.1

# This handler lives under handshake_captured so it shows in the Alerts dashboard
# and can be toggled there - but it must ONLY act on evil-portal captures, which
# our own service (evilportal-alertd) fires with $_ALERT=evil_portal_credentials.
# When pineapd runs it on a real handshake ($_ALERT=handshake_captured) it exits
# quietly and does nothing.
[ "$_ALERT" = "evil_portal_credentials" ] || exit 0

TONE="Alert:d=16,o=6,b=280:c,e,g,c7,g,c7"

MSG="CREDENTIALS CAPTURED"
[ -n "$_ALERT_PORTAL_NAME" ]  && MSG="$MSG\nname: $_ALERT_PORTAL_NAME"
MSG="$MSG\nemail: ${_ALERT_PORTAL_EMAIL:-?}\npass: ${_ALERT_PORTAL_PASSWORD:-?}"
[ -n "$_ALERT_PORTAL_PHONE" ] && MSG="$MSG\nphone: $_ALERT_PORTAL_PHONE"
[ -n "$_ALERT_PORTAL_SSID" ]  && MSG="$MSG\nssid: $_ALERT_PORTAL_SSID"
[ -n "$_ALERT_PORTAL_IP" ]    && MSG="$MSG\nfrom: $_ALERT_PORTAL_IP"

VIBRATE "$TONE" 2>/dev/null
LED RED 2>/dev/null
RINGTONE "$TONE" 2>/dev/null
ALERT "$MSG"
LED GREEN 2>/dev/null

#!/bin/bash
# Title: Evil Portal Creds Alert
# Description: Alerts on the Pager the instant someone submits to the evil portal - buzz, red LED, ringtone, and a pop-up showing the captured credentials on screen. The portal also saves every submission to /root/logs/credentials.json. Leave this running next to a live portal; close it to stop.
# Author: DaGromflomite
# Version: 2.0
# Category: interception

SINK="/root/logs/credentials.json"
TONE="Alert:d=16,o=6,b=280:c,e,g,c7,g,c7"
POLL=2

# last submission block (entries are blank-line separated) and a field out of it
last_block(){ awk 'BEGIN{RS="";ORS=""}{blk=$0}END{print blk}' "$SINK" 2>/dev/null; }
field(){ printf '%s\n' "$1" | grep -a -m1 "^$2:" | cut -d' ' -f2-; }

[ -f "$SINK" ] || { mkdir -p /root/logs 2>/dev/null; : > "$SINK"; }
BASE=$(wc -c < "$SINK" 2>/dev/null || echo 0); [ -z "$BASE" ] && BASE=0

LED GREEN 2>/dev/null
LOG "Watching for evil-portal captures."
LOG "A submission pops an alert here."
LOG "Close this payload to stop."

while true; do
    NOW=$(wc -c < "$SINK" 2>/dev/null || echo 0); [ -z "$NOW" ] && NOW=0
    if [ "$NOW" -gt "$BASE" ]; then
        BASE=$NOW
        BLK=$(last_block)
        EMAIL=$(field "$BLK" email); PASS=$(field "$BLK" password)
        NAME=$(field "$BLK" name); PHONE=$(field "$BLK" phone); IP=$(field "$BLK" ip)
        MSG="CREDENTIALS CAPTURED"
        [ -n "$NAME" ]  && MSG="$MSG\nname: $NAME"
        MSG="$MSG\nemail: ${EMAIL:-?}\npass: ${PASS:-?}"
        [ -n "$PHONE" ] && MSG="$MSG\nphone: $PHONE"
        [ -n "$IP" ]    && MSG="$MSG\nfrom: $IP"
        VIBRATE 2>/dev/null; LED RED 2>/dev/null; RINGTONE "$TONE" 2>/dev/null
        LOG "*** CREDENTIALS CAPTURED ***"
        ALERT "$MSG"
        LED GREEN 2>/dev/null
    fi
    sleep "$POLL"
done

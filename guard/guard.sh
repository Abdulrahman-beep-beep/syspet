#!/bin/bash
# guard.sh - PATREEKY's guard dog (SysPet)
# Event format (one line per event):  ts|check|severity|message
# Run from the repo root:  ./guard/guard.sh
# Test with one round only:  ONCE=1 ./guard/guard.sh

export LC_ALL=C                                   # same sort order for sort and comm

DATA_DIR=${DATA_DIR:-./data}                      # shared folder: events.log, usb_extra
BASE_DIR=${BASE_DIR:-./guard/baseline}            # "known good" lists
WHITELIST=${WHITELIST:-./guard/whitelist.txt}     # allowed high-CPU processes
FILES_LIST=${FILES_LIST:-./guard/files.list}      # files to watch with sha256sum
AUTH_LOG=${AUTH_LOG:-/var/log/auth.log}
INTERVAL=${INTERVAL:-10}                          # seconds between rounds
CPU_LIMIT=${CPU_LIMIT:-50}                        # % CPU that makes a process suspicious
LOGIN_LIMIT=${LOGIN_LIMIT:-3}                     # new failed logins that trigger an alert
ONCE=${ONCE:-0}

EVENTS="$DATA_DIR/events.log"

mkdir -p "$DATA_DIR" "$BASE_DIR"
touch "$EVENTS"

# alert <check> <severity> <message>
alert() {
  echo "$(date +%s)|$1|$2|$3" >> "$EVENTS"
  echo "[GUARD] $1 ($2): $3"
}

# report_new <check> <severity> <now_file> <baseline_file> <seen_file>
# Alerts once for each item that is in now_file but not in baseline_file.
# seen_file remembers what was already reported, so there is no spam.
report_new() {
  local check=$1 sev=$2 now=$3 base=$4 seen=$5 item
  touch "$seen"
  while read -r item; do
    [ -z "$item" ] && continue
    alert "$check" "$sev" "new item: $item"
    echo "$item" >> "$seen"
  done < <(comm -13 "$base" "$now" | grep -vxFf "$seen")
}

# ===== CHECK FUNCTIONS GO ABOVE THIS LINE =====

echo "[GUARD] PATREEKY is on watch (every ${INTERVAL}s). Events: $EVENTS"
while true; do
  # ===== CHECK CALLS GO HERE =====
  [ "$ONCE" = "1" ] && break
  sleep "$INTERVAL"
done

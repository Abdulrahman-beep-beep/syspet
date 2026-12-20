#!/bin/bash
# guard.sh - PATREEKY's guard dog (SysPet)
# Event format (one line per event):  ts|check|severity|message
# Run from the repo root:  ./guard/guard.sh
# Test with one round only:  ONCE=1 ./guard/guard.sh

export LC_ALL=C                                   

DATA_DIR=${DATA_DIR:-./data}                      
BASE_DIR=${BASE_DIR:-./guard/baseline}            
WHITELIST=${WHITELIST:-./guard/whitelist.txt}     
FILES_LIST=${FILES_LIST:-./guard/files.list}      
AUTH_LOG=${AUTH_LOG:-/var/log/auth.log}
INTERVAL=${INTERVAL:-10}                          
CPU_LIMIT=${CPU_LIMIT:-50}                        
LOGIN_LIMIT=${LOGIN_LIMIT:-3}                     
ONCE=${ONCE:-0}

EVENTS="$DATA_DIR/events.log"

mkdir -p "$DATA_DIR" "$BASE_DIR"
touch "$EVENTS"

alert() {
  echo "$(date +%s)|$1|$2|$3" >> "$EVENTS"
  echo "[GUARD] $1 ($2): $3"
}


report_new() {
  local check=$1 sev=$2 now=$3 base=$4 seen=$5 item
  touch "$seen"
  while read -r item; do
    [ -z "$item" ] && continue
    alert "$check" "$sev" "new item: $item"
    echo "$item" >> "$seen"
  done < <(comm -13 "$base" "$now" | grep -vxFf "$seen")
}

# ---------- Check 1: new listening ports ----------
check_ports() {
  local now="$DATA_DIR/ports.now" base="$BASE_DIR/ports.txt"
  ss -tuln | awk 'NR>1 {print $1":"$5}' | sort -u > "$now"
  if [ ! -f "$base" ]; then                       
    cp "$now" "$base"
    echo "[GUARD] ports baseline created ($(wc -l < "$base") entries)"
    return
  fi
  report_new ports high "$now" "$base" "$DATA_DIR/ports.seen"
}

# ===== CHECK FUNCTIONS GO ABOVE THIS LINE =====

echo "[GUARD] PATREEKY is on watch (every ${INTERVAL}s). Events: $EVENTS"
while true; do
  # ===== CHECK CALLS GO HERE =====
  check_ports
  [ "$ONCE" = "1" ] && break
  sleep "$INTERVAL"
done

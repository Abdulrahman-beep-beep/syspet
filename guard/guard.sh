#!/bin/bash
# guard.sh - PATREEKY's guard dog (SysPet)
# Checks: ports, usb, unknown high-CPU processes, changed files, failed logins.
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


usb_list() {
  local d
  for d in /sys/bus/usb/devices/*; do
    [ -r "$d/idVendor" ] && echo "$(cat "$d/idVendor"):$(cat "$d/idProduct")"
  done | sort -u
}

check_usb() {
  local now="$DATA_DIR/usb.now" base="$BASE_DIR/usb.txt"
  usb_list > "$now"
  if [ ! -f "$base" ]; then
    cp "$now" "$base"
    echo "[GUARD] usb baseline created ($(wc -l < "$base") devices)"
    echo 0 > "$DATA_DIR/usb_extra"
    return
  fi
  comm -13 "$base" "$now" | wc -l > "$DATA_DIR/usb_extra"   
  report_new usb high "$now" "$base" "$DATA_DIR/usb.seen"
}


check_cpu_procs() {
  local seen="$DATA_DIR/procs.seen" cpu name
  touch "$seen"
  while read -r cpu name; do
    case "$name" in ps|head|guard.sh) continue ;; esac   
    [ "${cpu%.*}" -ge "$CPU_LIMIT" ] || continue         
    grep -qxF "$name" "$WHITELIST" && continue          
    grep -qxF "$name" "$seen" && continue                
    alert procs medium "unknown process $name using ${cpu}% CPU"
    echo "$name" >> "$seen"
  done < <(ps -eo %cpu=,comm= --sort=-%cpu | head -6)
} 


check_file_integrity() {
  local base="$BASE_DIR/files.sha256"
  [ -f "$FILES_LIST" ] || return
  if [ ! -f "$base" ]; then                          
    xargs -a "$FILES_LIST" sha256sum > "$base" 2>/dev/null
    echo "[GUARD] file baseline created"
    return
  fi
  sha256sum -c "$base" 2>/dev/null | grep ': FAILED' | cut -d: -f1 | sort -u > "$DATA_DIR/files.now"
  : > "$DATA_DIR/files.empty"
  report_new integrity high "$DATA_DIR/files.now" "$DATA_DIR/files.empty" "$DATA_DIR/files.seen"
}


check_failed_logins() {
  local f="$DATA_DIR/logins.count" n prev
  [ -r "$AUTH_LOG" ] || return                    
  n=$(grep -c "Failed password" "$AUTH_LOG")
  prev=$(cat "$f" 2>/dev/null || echo "$n")       
  echo "$n" > "$f"
  if [ "$n" -ge $((prev + LOGIN_LIMIT)) ]; then
    alert logins medium "$((n - prev)) new failed logins"
  fi
}

echo "[GUARD] PATREEKY is on watch (every ${INTERVAL}s). Events: $EVENTS"
while true; do
  check_ports
  check_usb
  check_cpu_procs
  check_file_integrity
  check_failed_logins
  [ "$ONCE" = "1" ] && break
  sleep "$INTERVAL"
done

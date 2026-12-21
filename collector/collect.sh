#!/bin/bash

# Config 
INTERVAL=${INTERVAL:-5}
PROC_DIR=${PROC_DIR:-/proc}
DISK_PATH=${DISK_PATH:-/}
DATA_DIR=${DATA_DIR:-./data}
HISTORY_FILE=${HISTORY_FILE:-$DATA_DIR/history.csv}
ALERTS_FILE=${ALERTS_FILE:-$DATA_DIR/alerts.log}

# Thresholds 
CPU_TIRED=85
MEM_ALERT=85
DISK_LOW_GB=10
TEMP_FEVER=80
CPU_SLEEP=15

# CPU %
get_cpu() {
  read -r _ u1 n1 s1 i1 w1 q1 sq1 st1 _ < "$PROC_DIR/stat"
  sleep 1
  read -r _ u2 n2 s2 i2 w2 q2 sq2 st2 _ < "$PROC_DIR/stat"

  idle1=$((i1 + w1))
  idle2=$((i2 + w2))
  total1=$((u1 + n1 + s1 + i1 + w1 + q1 + sq1 + st1))
  total2=$((u2 + n2 + s2 + i2 + w2 + q2 + sq2 + st2))

  dtotal=$((total2 - total1))
  didle=$((idle2 - idle1))

  awk -v t="$dtotal" -v i="$didle" 'BEGIN { printf "%.1f", (t - i) * 100 / t }'
}

# Memory %
get_mem() {
  awk '/MemTotal/ {t=$2} /MemAvailable/ {a=$2} END { printf "%.1f", (t - a) * 100 / t }' "$PROC_DIR/meminfo"
}

# Disk free (GB)
get_disk() {
  df -BG "$DISK_PATH" | awk 'NR==2 {gsub("G","",$4); print $4}'
}

# Load average (1 min)
get_load() {
  awk '{print $1}' "$PROC_DIR/loadavg"
}

# Temperature (C)
get_temp() {
  local f=/sys/class/thermal/thermal_zone0/temp
  if [ -r "$f" ]; then
    awk '{printf "%.1f", $1/1000}' "$f"
  else
    echo "0"
  fi
}

# USB count (extra metric)
get_usb() {
  if command -v lsusb >/dev/null 2>&1; then
    lsusb 2>/dev/null | wc -l
  else
    echo "0"
  fi
}

# Mood and alert (priority order: first match wins)
# usage: get_mood cpu mem disk temp extra
get_mood() {
  local cpu=$1 mem=$2 disk=$3 temp=$4 extra=$5

  if [ "$extra" -ge 1 ]; then
    echo "scared,usb_new"
  elif awk -v t="$temp" -v th="$TEMP_FEVER" 'BEGIN{exit !(t >= th)}'; then
    echo "feverish,temp_high"
  elif awk -v c="$cpu" -v th="$CPU_TIRED" 'BEGIN{exit !(c >= th)}'; then
    echo "tired,cpu_high"
  elif awk -v d="$disk" -v th="$DISK_LOW_GB" 'BEGIN{exit !(d < th)}'; then
    echo "hungry,disk_low"
  elif awk -v m="$mem" -v th="$MEM_ALERT" 'BEGIN{exit !(m >= th)}'; then
    echo "happy,mem_high"
  elif awk -v c="$cpu" -v th="$CPU_SLEEP" 'BEGIN{exit !(c < th)}'; then
    echo "sleeping,none"
  else
    echo "happy,none"
  fi
}

# Collect all metrics and write one CSV line (+ alert line if needed)
write_line() {
  mkdir -p "$DATA_DIR"

  # if the file does not exist or is empty, write the header first
  if [ ! -s "$HISTORY_FILE" ]; then
    echo "ts,iso_time,host,cpu_pct,mem_pct,disk_free_gb,load1,temp_c,extra,mood,alert" >> "$HISTORY_FILE"
  fi

  local ts iso host cpu mem disk load temp extra mood alert result
  ts=$(date +%s)
  iso=$(date -Iseconds)
  host=$(hostname)
  cpu=$(get_cpu)
  mem=$(get_mem)
  disk=$(get_disk)
  load=$(get_load)
  temp=$(get_temp)
  extra=$(get_usb)
  result=$(get_mood "$cpu" "$mem" "$disk" "$temp" "$extra")
  mood=${result%%,*}
  alert=${result##*,}

  if [ "$alert" != "none" ]; then
    echo "$iso [$mood] $alert cpu=$cpu mem=$mem disk=$disk temp=$temp" >> "$ALERTS_FILE"
  fi

  printf '%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s\n' \
    "$ts" "$iso" "$host" "$cpu" "$mem" "$disk" "$load" "$temp" "$extra" "$mood" "$alert" \
    >> "$HISTORY_FILE"
}

# Main loop
while true; do
  write_line
  echo "$(date +%T) wrote a line"
  sleep "$INTERVAL"
done
EOF
#!/bin/bash
# Paths 
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
CONFIG_FILE=${CONFIG_FILE:-$SCRIPT_DIR/../config/thresholds.env}
INTERVAL=${INTERVAL:-5}
PROC_DIR=${PROC_DIR:-/proc}
DISK_PATH=${DISK_PATH:-/}
DATA_DIR=${DATA_DIR:-./data}
HISTORY_FILE=${HISTORY_FILE:-$DATA_DIR/history.csv}
ALERTS_FILE=${ALERTS_FILE:-$DATA_DIR/alerts.log}
EVENTS_FILE=${EVENTS_FILE:-$DATA_DIR/events.log}
PREDICTION_FILE=${PREDICTION_FILE:-$DATA_DIR/prediction.json}
TEMP_FILE=${TEMP_FILE:-/sys/class/thermal/thermal_zone0/temp}
 
# Thresholds
if [ ! -r "$CONFIG_FILE" ]; then
  echo "Cannot read $CONFIG_FILE" >&2
  exit 1
fi
source "$CONFIG_FILE"
 
# CPU %
get_cpu() {
  read -r _ u1 n1 s1 i1 w1 q1 sq1 st1 _ < "$PROC_DIR/stat"
  sleep 1
  read -r _ u2 n2 s2 i2 w2 q2 sq2 st2 _ < "$PROC_DIR/stat"
 
  idle1=$((i1 + w1))
  idle2=$((i2 + w2))
  total1=$((u1 + n1 + s1 + i1 + w1 + q1 + sq1 + st1))
  total2=$((u2 + n2 + s2 + i2 + w2 + q2 + sq2 + st2))
 
  awk -v t="$((total2 - total1))" -v i="$((idle2 - idle1))" \
    'BEGIN { printf "%.1f", (t > 0) ? (t - i) * 100 / t : 0 }'
}
 
# Memory %
get_mem() {
  awk '/MemTotal/ {t=$2} /MemAvailable/ {a=$2} END { printf "%.1f", (t - a) * 100 / t }' "$PROC_DIR/meminfo"
}
 
# Disk free (GB, two decimals so a 1 GB test is visible)
get_disk() {
  df -Pk "$DISK_PATH" | awk 'NR==2 { printf "%.2f", $4 / 1048576 }'
}
 
# Load average (1 min)
get_load() {
  awk '{print $1}' "$PROC_DIR/loadavg"
}
 
# Temperature (C)
get_temp() {
  local t
  if t=$(cat "$TEMP_FILE" 2>/dev/null) && [ -n "$t" ]; then
    awk -v t="$t" 'BEGIN { printf "%.1f", t / 1000 }'
  else
    echo "NA"
  fi
}
 
# Extra metric: number of open files on the whole system
get_open_files() {
  awk '{print $1}' "$PROC_DIR/sys/fs/file-nr"
}
 
# Number of lines in the guard dog's events file
count_events() {
  if [ -r "$EVENTS_FILE" ]; then
    awk 'END { print NR }' "$EVENTS_FILE"
  else
    echo 0
  fi
}
 
# True if the brain predicts trouble
is_worried() {
  [ -r "$PREDICTION_FILE" ] &&
    grep -Eq '"worried"[[:space:]]*:[[:space:]]*true' "$PREDICTION_FILE"
}
 
# ge A B  ->  true if A >= B (works with decimals)
ge() {
  awk -v a="$1" -v b="$2" 'BEGIN { exit !(a + 0 >= b + 0) }'
}
 
# Mood and alert (first match wins)
# usage: get_mood cpu load disk temp open_files new_events idle_count
get_mood() {
  local cpu=$1 load=$2 disk=$3 temp=$4 files=$5 events=$6 idle=$7
 
  if [ "$events" -gt 0 ]; then
    echo "scared,security_event"
  elif [ "$temp" != "NA" ] && ge "$temp" "$TEMP_FEVER"; then
    echo "feverish,temp_high"
  elif [ "$temp" = "NA" ] && ge "$files" "$OPEN_FILES_FEVER"; then
    echo "feverish,open_files_high"
  elif ge "$cpu" "$CPU_TIRED"; then
    echo "tired,cpu_high"
  elif ge "$load" "$LOAD_TIRED"; then
    echo "tired,load_high"
  elif ! ge "$disk" "$DISK_LOW_GB"; then
    echo "hungry,disk_low"
  elif is_worried; then
    echo "worried,prediction"
  elif [ "$idle" -ge "$SLEEP_SAMPLES" ]; then
    echo "sleeping,none"
  else
    echo "happy,none"
  fi
}
 
# State that must survive between loops
mkdir -p "$DATA_DIR"
idle_count=0
last_alert=none
last_events=$(count_events)   # old events do not scare the pet again
 
# get_cpu takes 1 second, so one loop lasts about INTERVAL + 1 seconds
SLEEP_SAMPLES=$(( (SLEEP_MINUTES * 60 + INTERVAL) / (INTERVAL + 1) ))
 
# "auto" disk threshold: saved once, so a restart does not move it
if [ "$DISK_LOW_GB" = "auto" ]; then
  if [ ! -s "$DATA_DIR/disk_threshold" ]; then
    awk -v d="$(get_disk)" 'BEGIN { printf "%.2f", d - 0.5 }' > "$DATA_DIR/disk_threshold"
  fi
  DISK_LOW_GB=$(cat "$DATA_DIR/disk_threshold")
fi
echo "hungry below ${DISK_LOW_GB} GB free"
 
# if the file does not exist or is empty, write the header first
if [ ! -s "$HISTORY_FILE" ]; then
  echo "ts,iso_time,host,cpu_pct,mem_pct,disk_free_gb,load1,temp_c,extra,mood,alert" > "$HISTORY_FILE"
fi
 
# Main loop
while true; do
  ts=$(date +%s)
  iso=$(date -Iseconds)
  host=$(hostname)
  cpu=$(get_cpu)
  mem=$(get_mem)
  disk=$(get_disk)
  load=$(get_load)
  temp=$(get_temp)
  extra=$(get_open_files)
 
  # new security events since the last loop
  events=$(count_events)
  if [ "$events" -lt "$last_events" ]; then
    last_events=0             # the file was cleared
  fi
  new_events=$((events - last_events))
  last_events=$events
 
  # rolling idle counter
  if ge "$cpu" "$CPU_SLEEP"; then
    idle_count=0
  else
    idle_count=$((idle_count + 1))
  fi
 
  result=$(get_mood "$cpu" "$load" "$disk" "$temp" "$extra" "$new_events" "$idle_count")
  mood=${result%%,*}
  alert=${result##*,}
 
  # alert only when it changes (every security event is always logged)
  if [ "$alert" != "none" ] && { [ "$alert" != "$last_alert" ] || [ "$alert" = "security_event" ]; }; then
    echo "$iso [$mood] $alert cpu=$cpu load=$load disk=$disk temp=$temp files=$extra" | tee -a "$ALERTS_FILE"
  fi
  last_alert=$alert
 
  printf '%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s\n' \
    "$ts" "$iso" "$host" "$cpu" "$mem" "$disk" "$load" "$temp" "$extra" "$mood" "$alert" \
    >> "$HISTORY_FILE"
 
  echo "$(date +%T) wrote a line ($mood)"
  sleep "$INTERVAL"
done
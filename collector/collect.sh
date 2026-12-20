#!/bin/bash

#Config
INTERVAL=5
PROC_DIR=/proc          
DISK_PATH=/       
DATA_DIR=./data                    
HISTORY_FILE="$DATA_DIR/history.csv"     

#CPU %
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

#Memory %
get_mem() {
  awk '/MemTotal/ {t=$2} /MemAvailable/ {a=$2} END { printf "%.1f", (t - a) * 100 / t }' "$PROC_DIR/meminfo"
}

#Disk free (GB)
get_disk() {
  df -BG "$DISK_PATH" | awk 'NR==2 {gsub("G","",$4); print $4}'
}

#Load average (1 min)
get_load() {
  awk '{print $1}' "$PROC_DIR/loadavg"
}

#Temperature (°C)
get_temp() {
  local f=/sys/class/thermal/thermal_zone0/temp
  if [ -r "$f" ]; then
    awk '{printf "%.1f", $1/1000}' "$f"
  else
    echo "0"     
  fi
}

#USB count (extra metric)
get_usb() {
  if command -v lsusb >/dev/null 2>&1; then
    lsusb 2>/dev/null | wc -l
  else
    echo "0"
  fi
}




write_line() {
  mkdir -p "$DATA_DIR"
  
  #if the file does not exist or empty write the header first
  if [ ! -s "$HISTORY_FILE" ]; then
    echo "ts,iso_time,host,cpu_pct,mem_pct,disk_free_gb,load1,temp_c,extra,mood,alert" >> "$HISTORY_FILE"
  fi

  local ts iso host cpu mem disk load temp extra mood alert
  ts=$(date +%s)
  iso=$(date -Iseconds)
  host=$(hostname)
  cpu=$(get_cpu)
  mem=$(get_mem)
  disk=$(get_disk)
  load=$(get_load)
  temp=$(get_temp)
  extra=$(get_usb)
  mood="happy"      
  alert="none"      

  printf '%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s\n' \
    "$ts" "$iso" "$host" "$cpu" "$mem" "$disk" "$load" "$temp" "$extra" "$mood" "$alert" \
    >> "$HISTORY_FILE"
}
write_line
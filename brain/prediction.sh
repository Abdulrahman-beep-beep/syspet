#!/bin/bash
HIST=${1:-/data/samplehistory.csv}
OUT=${2:-/data/prediction.json}
CONF=${CONF:-$(dirname "$0")/../config/thresholds.env}
[ -f "$CONF" ] && source "$CONF"          
WINDOW=${WINDOW:-600}                     
HORIZON=${HORIZON:-1800}                  

tail -n +2 "$HIST" | tail -n 5000 | awk -F, \
  -v window=$WINDOW -v horizon=$HORIZON \
  -v cpu_max=${CPU_MAX:-85} -v load_max=${LOAD_MAX:-2.0} \
  -v disk_min=${DISK_MIN_GB:-10} -v temp_max=${TEMP_MAX:-80} '
function forecast(a, s, n,   i, half, older, recent) {
  half = int(n / 2)
  for (i = s; i < s + half; i++) older += a[i]
  for (i = s + n - half; i < s + n; i++) recent += a[i]
  older = older / half
  recent = recent / half
  return recent + (recent - older) / half * steps
}
{ ts[NR]=$1; cpu[NR]=$4; disk[NR]=$6; load[NR]=$7; temp[NR]=$8 }
END {
  s = NR
  while (s > 1 && ts[s-1] >= ts[NR] - window) s--     # first row inside the time window
  n = NR - s + 1                                       # rows inside the window
  if (n < 6) { print "{\"worried\":false,\"reason\":\"not enough data\"}"; exit }
  interval = (ts[NR] - ts[s]) / (n - 1)                # seconds between rows
  steps = horizon / interval                           # rows in the next 30 min
  tmax = 0; for (i = s; i <= NR; i++) if (temp[i] > tmax) tmax = temp[i]   # 0 = no sensor
  c = forecast(cpu, s, n); l = forecast(load, s, n); d = forecast(disk, s, n)
  if (c > 100) c = 100
  if (c < 0) c = 0
  if (l < 0) l = 0
  worried = "true"
  if (c >= cpu_max)        reason = sprintf("cpu is heading to %.0f%% in 30 min", c)
  else if (l >= load_max)  reason = sprintf("load is heading to %.1f in 30 min", l)
  else if (d < disk_min)   reason = sprintf("free disk is heading to %.1f GB in 30 min", d)
  else if (tmax > 0 && forecast(temp, s, n) >= temp_max) reason = sprintf("temperature is heading to %.0f C in 30 min", forecast(temp, s, n))
  else { worried = "false"; reason = "all good for the next 30 min" }
  printf "{\"worried\":%s,\"reason\":\"%s\"}\n", worried, reason
}' > "$OUT.tmp" && mv "$OUT.tmp" "$OUT" && cat "$OUT"

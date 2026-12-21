#!/bin/bash
HIST=${1:-samplehistory.csv}
OUT=${2:-prediction.json}
WINDOW=${WINDOW:-600}    
HORIZON=1800            

tail -n +2 "$HIST" | tail -n 5000 | awk -F, -v window=$WINDOW -v horizon=$HORIZON '
function forecast(a, s, n,   i, half, older, recent) {
  half = int(n / 2)
  for (i = s; i < s + half; i++) older += a[i]
  for (i = s + n - half; i < s + n; i++) recent += a[i]
  older = older / half
  recent = recent / half
  return recent + (recent - older) / half * steps
}
{ ts[NR]=$1; cpu[NR]=$4; mem[NR]=$5; disk[NR]=$6; temp[NR]=$8 }
END {
  s = NR
  while (s > 1 && ts[s-1] >= ts[NR] - window) s--     # first row inside the time window
  n = NR - s + 1                                       # rows inside the window
  if (n < 6) { print "{\"worried\":false,\"reason\":\"not enough data\"}"; exit }
  interval = (ts[NR] - ts[s]) / (n - 1)                # seconds between rows
  steps = horizon / interval                           # rows in the next 30 min
  worried = "true"
  c = forecast(cpu, s, n); m = forecast(mem, s, n); d = forecast(disk, s, n); t = forecast(temp, s, n)
  if (c > 100) c = 100
  if (m > 100) m = 100
  if (c >= 85)      reason = sprintf("cpu is heading to %.0f%% in 30 min", c)
  else if (m >= 85) reason = sprintf("memory is heading to %.0f%% in 30 min", m)
  else if (t >= 80) reason = sprintf("temperature is heading to %.0f C in 30 min", t)
  else if (d < 10)  reason = sprintf("free disk is heading to %.1f GB in 30 min", d)
  else { worried = "false"; reason = "all good for the next 30 min" }
  printf "{\"worried\":%s,\"reason\":\"%s\"}\n", worried, reason
}' > "$OUT"
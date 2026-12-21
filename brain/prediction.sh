#!/bin/bash
HIST=${1:-samplehistory.csv}
OUT=${2:-prediction.json}
N=20        
STEPS=60    

tail -n +2 "$HIST" | tail -n $N | awk -F, -v n=$N -v steps=$STEPS '
function forecast(a,   i, half, older, recent) {
  half = n / 2
  for (i = 1; i <= half; i++) older += a[i]
  for (i = half + 1; i <= n; i++) recent += a[i]
  older = older / half
  recent = recent / half
  return recent + (recent - older) / half * steps
}
{ cpu[NR]=$4; mem[NR]=$5; disk[NR]=$6; temp[NR]=$8 }
END {
  if (NR < n) { print "{\"worried\":false,\"reason\":\"not enough data\"}"; exit }
  worried = "true"
  c = forecast(cpu); m = forecast(mem); d = forecast(disk); t = forecast(temp)
  if (c > 100) c = 100
  if (m > 100) m = 100
  if (c >= 85)      reason = sprintf("cpu is heading to %.0f%% in 30 min", c)
  else if (m >= 85) reason = sprintf("memory is heading to %.0f%% in 30 min", m)
  else if (t >= 80) reason = sprintf("temperature is heading to %.0f C in 30 min", t)
  else if (d < 10)  reason = sprintf("free disk is heading to %.1f GB in 30 min", d)
  else { worried = "false"; reason = "all good for the next 30 min" }
  printf "{\"worried\":%s,\"reason\":\"%s\"}\n", worried, reason
}' > "$OUT"

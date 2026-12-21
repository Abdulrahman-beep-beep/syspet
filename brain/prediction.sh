#!/bin/bash
HIST=${1:-${HIST:-/data/history.csv}}
OUT=${2:-${OUT:-/data/prediction.json}}
CONF=${CONF:-$(dirname "$0")/../config/thresholds.env}
[ -f "$CONF" ] && source "$CONF"

CPU_MAX=${CPU_MAX:-${CPU_TIRED:-85}}
LOAD_MAX=${LOAD_MAX:-${LOAD_TIRED:-2.0}}
TEMP_MAX=${TEMP_MAX:-${TEMP_FEVER:-80}}
if [ "${DISK_LOW_GB:-}" = auto ]; then
  DISK_MIN_GB=$(cat "${DATA_DIR:-/data}/disk_threshold" 2>/dev/null || echo 10)
else DISK_MIN_GB=${DISK_LOW_GB:-10}; fi

WINDOW=${WINDOW:-600}
HORIZON=${HORIZON:-1800}
MIN_SPAN=${MIN_SPAN:-$((WINDOW / 2))}
DAMP=${SLOPE_DAMP:-0.5}

tail -n +2 "$HIST" | tail -n 5000 | awk -F, \
  -v window="$WINDOW" -v horizon="$HORIZON" -v min_span="$MIN_SPAN" -v damp="$DAMP" \
  -v cpu_max="$CPU_MAX" -v load_max="$LOAD_MAX" -v disk_min="$DISK_MIN_GB" -v temp_max="$TEMP_MAX" '
function forecast(a, s, n, span,   i, half, older, recent) {
  half = int(n / 2)
  if (half < 1) return a[NR]
  for (i = s; i < s + half; i++) older += a[i]
  for (i = s + n - half; i < s + n; i++) recent += a[i]
  older /= half; recent /= half
  return (span < min_span) ? recent : recent + ((recent - older) / half) * steps * damp
}
{ if (NF >= 8 && $1 != "") { ts[++c]=$1+0; cpu[c]=$4+0; disk[c]=$6+0; load[c]=$7+0; temp[c]=$8+0 } }
END {
  if (c < 6) { print "{\"worried\":false,\"reason\":\"not enough data\"}"; exit }
  s = c; while (s > 1 && ts[s-1] >= ts[c] - window) s--
  n = c - s + 1; span = ts[c] - ts[s]
  if (n < 6 || span <= 0) { print "{\"worried\":false,\"reason\":\"not enough data\"}"; exit }
  steps = horizon / (span / (n - 1))
  tmax = 0; for (i = s; i <= c; i++) if (temp[i] > tmax) tmax = temp[i]
  cv = forecast(cpu,s,n,span); lv = forecast(load,s,n,span); dv = forecast(disk,s,n,span); tv = forecast(temp,s,n,span)
  cv = (cv > 100) ? 100 : (cv < 0 ? 0 : cv); lv = (lv < 0) ? 0 : lv; dv = (dv < 0) ? 0 : dv
  w = "true"
  if (cv >= cpu_max) r = sprintf("cpu is heading to %.0f%% in 30 min", cv)
  else if (lv >= load_max) r = sprintf("load is heading to %.1f in 30 min", lv)
  else if (dv < disk_min) r = sprintf("free disk is heading to %.1f GB in 30 min", dv)
  else if (tmax > 0 && tv >= temp_max) r = sprintf("temperature is heading to %.0f C in 30 min", tv)
  else { w = "false"; r = "all good for the next 30 min" }
  gsub(/\\/, "\\\\", r); gsub(/"/, "\\\"", r)
  printf "{\"worried\":%s,\"reason\":\"%s\"}\n", w, r
}' > "$OUT.tmp.$$" && mv "$OUT.tmp.$$" "$OUT" && cat "$OUT"
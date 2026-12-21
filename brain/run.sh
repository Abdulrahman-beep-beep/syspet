#!/bin/bash
cd "$(dirname "$0")" || exit 1
export CONF=${CONF:-../config/thresholds.env}
[ -f "$CONF" ] && source "$CONF"

CPU_MAX=${CPU_MAX:-${CPU_TIRED:-85}}
LOAD_MAX=${LOAD_MAX:-${LOAD_TIRED:-2.0}}
TEMP_MAX=${TEMP_MAX:-${TEMP_FEVER:-80}}
if [ "${DISK_LOW_GB:-}" = auto ]; then
  DISK_MIN_GB=$(cat "${DATA_DIR:-/data}/disk_threshold" 2>/dev/null || echo 10)
else DISK_MIN_GB=${DISK_LOW_GB:-10}; fi

export CPU_MAX LOAD_MAX TEMP_MAX DISK_MIN_GBgit 
HIST=${HIST:-/data/history.csv}
OUT=${OUT:-/data/prediction.json}

while true; do
  [ -f "$HIST" ] && ./prediction.sh "$HIST" "$OUT" || echo "waiting for $HIST ..."
  sleep "${INTERVAL:-10}"
done

#!/bin/bash
cd "$(dirname "$0")" || exit 1                
export CONF=${CONF:-../config/thresholds.env}  
[ -f "$CONF" ] && source "$CONF"
HIST=${HIST:-/data/samplehistory.csv}                
OUT=${OUT:-/data/prediction.json}             
 
while true; do
  if [ -f "$HIST" ]; then
    ./prediction.sh "$HIST" "$OUT"
  else
    echo "waiting for $HIST ..."
  fi
  sleep "${INTERVAL:-10}"
done
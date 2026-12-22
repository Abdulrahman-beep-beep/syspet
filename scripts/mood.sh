#!/bin/bash
# Manual mood switch for the demo.  Usage: ./scripts/mood.sh <mood> on|off
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1

THR=config/thresholds.env
BAK=/tmp/syspet-thr.bak

reload() { docker compose up -d --force-recreate --no-deps collector >/dev/null 2>&1; }
thr_set() { [ -f "$BAK" ] || cp "$THR" "$BAK"; sed -i "s/^$1=.*/$1=$2/" "$THR"; }
thr_restore() {
  if [ -f "$BAK" ]; then cp "$BAK" "$THR"; rm -f "$BAK"; reload; fi
}
rm_pred() { rm -f data/prediction.json 2>/dev/null || sudo rm -f data/prediction.json; }

usage() {
  echo "Usage: $0 <mood> on|off"
  echo "Moods: tired scared worried hungry hungry-th feverish sleeping"
  echo "       $0 reset   (restore everything)"
  exit 1
}

case "${1:-}:${2:-on}" in
  tired:on)
    for _ in $(seq "$(nproc)"); do nohup yes >/dev/null 2>&1 & done
    echo "CPU stress started on $(nproc) cores" ;;
  tired:off)
    pkill -x yes; echo "CPU stress stopped" ;;

  scared:on)
    docker compose exec -T guard bash -c 'echo "$(date +%s)|ports|high|manual demo" >> /data/events.log'
    echo "event written, the pet is scared for ~6 seconds" ;;
  scared:off)
    echo "scared ends by itself after one sample" ;;

  worried:on)
    docker compose stop brain >/dev/null 2>&1
    rm_pred
    echo '{"worried":true,"reason":"manual demo"}' > data/prediction.json
    echo "brain stopped, prediction.json says worried" ;;
  worried:off)
    rm_pred
    docker compose start brain >/dev/null 2>&1
    echo "brain started again" ;;

  hungry:on)
    fallocate -l 2G big.tmp && echo "big.tmp (2 GB) created" ;;
  hungry:off)
    rm -f big.tmp; echo "big.tmp removed" ;;

  hungry-th:on)
    thr_set DISK_LOW_GB 99999; reload; echo "disk threshold raised (demo)" ;;
  hungry-th:off)
    thr_restore; echo "thresholds restored" ;;

  feverish:on)
    thr_set TEMP_FEVER 1; thr_set OPEN_FILES_FEVER 100; reload
    echo "fever thresholds lowered (demo)" ;;
  feverish:off)
    thr_restore; echo "thresholds restored" ;;

  sleeping:on)
    thr_set SLEEP_MINUTES 1; reload
    docker compose stop brain >/dev/null 2>&1; rm_pred
    echo "leave the machine idle for about 1 minute" ;;
  sleeping:off)
    thr_restore
    docker compose start brain >/dev/null 2>&1
    echo "back to normal" ;;

  reset:*)
    pkill -x yes 2>/dev/null
    rm -f big.tmp
    rm_pred
    thr_restore
    docker compose start brain >/dev/null 2>&1
    echo "everything restored" ;;

  *) usage ;;
esac

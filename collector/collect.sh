#!/bin/bash

#Config 
INTERVAL=5

#CPU %
get_cpu() {
  read -r _ u1 n1 s1 i1 w1 q1 sq1 st1 _ < /proc/stat
  sleep 1
  read -r _ u2 n2 s2 i2 w2 q2 sq2 st2 _ < /proc/stat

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
  awk '/MemTotal/ {t=$2} /MemAvailable/ {a=$2} END { printf "%.1f", (t - a) * 100 / t }' /proc/meminfo
}

echo "CPU: $(get_cpu)%"
echo "MEM: $(get_mem)%"
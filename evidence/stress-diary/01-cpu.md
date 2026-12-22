# Experiment 1: CPU stress
User/Host: omarnakita@OmarAhmed
Date: 21 DEC 2026

# Commands
date 
for i in $(seq $(nproc)); do yes > /dev/null & done
pkill yes

# Timeline
BEFORE Mon Dec 21 02:35:31 EET 2026
AFTER  Mon Dec 21 02:36:31 EET 2026
# History lines
1797813354,2026-12-21T02:35:54+02:00,OmarAhmed,99.9,4.4,954,5.48,0,0,tired,cpu_high
1797813360,2026-12-21T02:36:00+02:00,OmarAhmed,99.9,4.4,954,6.33,0,0,tired,cpu_high
1797813366,2026-12-21T02:36:06+02:00,OmarAhmed,99.9,4.4,954,7.10,0,0,tired,cpu_high

## Observations
Idle CPU: 0.0 - 0.1
Peak CPU: 99.4 - 99.9
Mood changes: sleeping - tired

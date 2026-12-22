Log Format:
Format: 
     CSV with header (no spaces around commas)
Order:
      ts,iso_time,host,cpu_pct,mem_pct,disk_free_gb,load1,temp_c,extra,mood,alert
Example:
     ts,iso_time,host,cpu_pct,mem_pct,disk_free_gb,load1,temp_c,extra,mood,alert
     1766250000,2026-12-20T21:20:00+02:00,syspet-vm,14.2,48.5,62.1,0.45,51.0,0,happy,none


Thresholds:

Rules are checked in this order; the first match wins.

| Mood     | Rule                                     | Why                                        |
|----------|------------------------------------------|--------------------------------------------|
| Scared   | guard event in the last 60 s             | Long enough to notice (to be tested)       |
| Feverish | temp_c >= 80                             | Starting value; our WSL run had no sensor  |
| Tired    | cpu_pct >= 85 or load1 >= 8              | CPU stress: cpu 99.4-99.9, load up to 9.63 |
| Hungry   | disk_free_gb < 10                        | Starting value; disk test still needed     |
| Worried  | brain predicts trouble within 30 minutes | Warns us before a limit is reached         |
| Sleeping | cpu_pct < 15 for 3 minutes               | Idle CPU in our run was 0.0-1.0            |
| Happy    | everything else                          | Normal state                               |

RAM alert: mem_pct >= 85 logs an alert but has no mood of its own (memory test still needed).
These values come from one CPU run so far. We will revise them after every member's stress diary.


Personality:
Name:
    PATREEKY
Concept:
    A sysadmin penguin living inside the terminal, watching over system health like it's guarding its iced cave home.
How it talks:
    Calm, sarcastic, and obsessed with keeping things cool and quiet. Speaks in short emotions instead of long messages.
Signature habit:'
    Slowly waddles left and right across the screen when the system is quiet.

Mood Faces:
OmarOthman: 
       .--.
      /    \
     /  ^^  \ 
    /  \__/  \
   (          )
    \  _  _  /
       v  v
            Happy 

       .--.
      /    \   ~~
    ||  **  || 
    ||   o  ||
    \(--<>--)/
     \ _  _ /
       v  v
            Hungry


YassinAhmed: 
       .--.
      /    \
     / u  u \ zZz
    /   _    \
   (          )
    \  _  _  /
       v  v
            Sleeping            
       .--.
      /    \
     /  oO ;\  !!!
    /   <>   \
   (          )
    \  _  _  /
       v  v
            Scared


AhmedSameh: 
       .--.
      /    \
     / (> <)\  
    /   _    \
   (          )
    \  _  _  /
       v  v
            feverish

       .--.
      /    \
     /  ^ v \   
    /    _   \
   (          )
    \  _  _  /
       v  v
            tired 

AbdulrahmnaKarim: 
      .--.
     /    \
    / @ @ ;\  ??
   /   --   \
  (          )
   \  _  _  /
      v  v
            Worried




Extra Metric: 
folder count if there is extra folders it simulate high temprature.
Mood: scared


Report Style
Page: web/report.html (reached from the link "Last hour report" on the live page).
Same dark theme and monospace font as the live page, so it feels like the same pet.

Layout, top to bottom:
     Title "PATREEKY - Last Hour Report" and a link back to the live pet.
     A status line: how many samples are shown, or a note if the last hour is empty.
     Four cards: samples in the last hour, average CPU %, maximum CPU %, latest free disk (GB).
     A line chart (inline SVG, no library) of cpu_pct over the last hour, scale 0-100.
     A table of the latest 25 samples: time, host, CPU %, MEM %, disk GB, mood, alert.

Data: reads data/history.csv, keeps rows from the last 3600 seconds, refreshes every 5 seconds.
If there are no rows in the last hour, it shows the latest 30 rows instead.
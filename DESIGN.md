Log Format:
Format: 
     CSV with header (no spaces around commas)
Order:
      ts,iso_time,host,cpu_pct,mem_pct,disk_free_gb,load1,temp_c,extra,mood,alert
Example:
     ts,iso_time,host,cpu_pct,mem_pct,disk_free_gb,load1,temp_c,extra,mood,alert
     1766250000,2026-12-20T21:20:00+02:00,syspet-vm,14.2,48.5,62.1,0.45,51.0,0,happy,none


Thresholds:

Scared         New unknown USB device appears (extra >= 1)
Feverish       Temp reaches 80°C (temp_c >= 80)
Tired          CPU reaches 85% (cpu_pct >= 85)
Hungry         RAM reaches 85% (mem_pct >= 85)
Worried        Free disk drops below 10 GB (disk_free_gb < 10)
Sleeping       CPU stays under 15% (cpu_pct < 15)
Happy          Everything else is normal 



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
usb devices entries: It counts connected usb devices to spot hardware changes.
Mood: scared (if a new unknown usb device shows up)


E. Report Style (TBD / face)--------------------------faces
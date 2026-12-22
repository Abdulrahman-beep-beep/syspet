A. Log format
Chosen: CSV with a header and no spaces: ts,iso_time,host,cpu_pct,mem_pct,disk_free_gb,load1,temp_c,extra,mood,alert


B. Mood rules and thresholds
Chosen: the first matching rule wins, in this order: scared → feverish → tired → hungry → worried → sleeping → happy.
Tired is cpu >= 85 or load high. Your CPU stress run showed 99.4–99.9% CPU.
Sleeping is cpu < 15 for 3 minutes. Idle CPU in your run was 0.0–1.0%.


C. Personality
PATREEKY, a sarcastic sysadmin penguin that waddles when the system is quiet.

D. Extra metric
decided to make extra metric to be files >1 as to simulate fever or high temp in a better way where gaurd calculated the files and records it in events and senses fetches that reading form events log file
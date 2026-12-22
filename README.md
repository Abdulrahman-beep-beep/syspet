# SysPet: PATREEKY the penguin

PATREEKY is a penguin that lives in your computer. It reads the health of the machine
(CPU, memory, disk, load, temperature) and shows its mood on a web page.

# Team

| Part                                | What it does                                    | Owner 
| Senses (`collector/`)               | Collects the metrics and writes the history     | Omar Othman 
| Face (`web/`, `docker-compose.yml`) | Web page, report and Docker setup               | Abdulrahman karim 
| Brain (`brain/`)                    | Predicts trouble for the next 30 minutes        | Yassin Ahmed 
| Guard dog (`guard/`)                | Watches ports, USB, processes, files and logins | Ahmed Sameh 

Faces: Omar Othman (Happy, Hungry), Yassin Ahmed (Sleeping, Scared),
Ahmed Sameh (Feverish, Tired), Abdulrahman Karim (Worried).

# Run it
You need Docker on Linux, WSL or a Linux VM.

```bash
git clone <repository-url>
cd syspet
docker compose up --build
```

Live pet: http://localhost:8080
Last-hour report: http://localhost:8080/report.html

Stop with `docker compose down`.

# Moods

The first rule that matches wins. All thresholds are in `config/thresholds.env`.

| Mood      | When 
| Scared    | the guard dog found something suspicious 
| Feverish  | temperature is high (no sensor: too many open files) 
| Tired     | CPU or load is high 
| Hungry    | free disk space is low 
| Worried   | the brain predicts trouble 
| Sleeping  | CPU stays low for a few minutes 
| Happy     | everything else 

# Files

```
collector/  senses        brain/  brain        guard/  guard dog
web/        web page      config/ thresholds   data/   created at run time
evidence/   stress diary, bug stories, decisions
DESIGN.md   our design choices        AI_LOG.md   our use of AI tools
```

Log format: `ts,iso_time,host,cpu_pct,mem_pct,disk_free_gb,load1,temp_c,extra,mood,alert`
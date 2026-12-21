const DATA_URL = "data/history.csv";
const PREDICTION_URL = "data/prediction.json";

function parseCSV(text) {
    const lines = text.trim().split("\n");
    const head = lines[0].split(",").map(h => h.trim());
    return lines.slice(1).map(line => {
    const cells = line.split(",");
    const row = {};
    head.forEach((h, i) => { row[h] = (cells[i] || "").trim(); });
    return row;
    });   
}

async function loadRows() {
    const res = await fetch(DATA_URL + "?t=" + Date.now());
    if (!res.ok) throw new Error("no data");
    return parseCSV(await res.text());
}

function fallbackMood(d) {
    if (+d.extra >= 1)        return "scared";
    if (+d.temp_c >= 80)      return "feverish";
    if (+d.cpu_pct >= 85)     return "tired";
    if (+d.mem_pct >= 85)     return "hungry";
    if (+d.disk_free_gb < 10) return "worried";
    if (+d.cpu_pct < 15)      return "sleeping";
    return "happy";
}

function showCurrent(d) {
    const forced = new URLSearchParams(location.search).get("mood");
    let mood = forced || d.mood;
    if (!FACES[mood]) mood = fallbackMood(d);

    const face = document.getElementById("face");
    face.textContent = FACES[mood].art;
    face.classList.toggle("quiet", mood === "happy" || mood === "sleeping");

    document.getElementById("says").textContent = FACES[mood].says;
    document.getElementById("cpu").textContent  = d.cpu_pct;
    document.getElementById("mem").textContent  = d.mem_pct;
    document.getElementById("disk").textContent = d.disk_free_gb;
}

function showAlerts(rows) {
    const list = document.getElementById("alerts");
    list.innerHTML = "";
    rows
    .filter(r => r.alert && r.alert !== "none")
    .slice(-5)
    .reverse()
    .forEach(r => {
        const li = document.createElement("li");
        li.textContent = r.iso_time + "  " + r.alert;
        list.appendChild(li);
    });
}

async function showPrediction() {
    const el = document.getElementById("prediction");
    try {
        const res = await fetch(PREDICTION_URL + "?t=" + Date.now());
        if (!res.ok) { el.textContent = ""; return; }
        const p = await res.json();
        el.textContent = (p.worried ? "Worried: " : "Next 30 min: ") + p.reason;
    } catch {
        el.textContent = "";
    }
}

async function refresh() {
    try {
    const rows = await loadRows();
    showCurrent(rows[rows.length - 1]);   // آخر سطر = الحالة الحالية
    showAlerts(rows);
    } catch {
    document.getElementById("says").textContent = "No data yet... collector asleep?";
    }
    showPrediction();
}

refresh();
setInterval(refresh, 5000);
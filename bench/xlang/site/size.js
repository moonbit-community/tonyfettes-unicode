"use strict";

const byId = id => document.getElementById(id);
const bytes = n => n == null ? "N/A" : n.toLocaleString("en-US");
const short = commit => commit.commit.slice(0, 7);
const label = commit => `${short(commit)} · ${commit.subject}`;
const delta = (before, after) => {
  if (before == null || after == null) return "N/A";
  const d = after - before;
  const color = d > 0 ? "growth" : d < 0 ? "saving" : "muted";
  return `<span class="${color}">${d > 0 ? "+" : ""}${bytes(d)} B</span>`;
};

function renderSize(runs) {
  if (!runs?.length) {
    byId("status").textContent = "No size history available. The next benchmark comparison on main will publish the first measurements.";
    return;
  }
  byId("status").hidden = true;
  document.querySelector("main").hidden = false;
  runs.sort((a, b) => Date.parse(a.about.head.date) - Date.parse(b.about.head.date));
  const latest = runs.at(-1);
  let backend = "wasm-gc", metric = "raw";
  const api = byId("api"), head = byId("head"), base = byId("base");
  const changed = byId("changed");
  const values = (run, key) => run.cases[backend]?.[key]?.[metric] ?? [null, null];
  const environment = run => [run.about.toolchain, run.about.probe_version,
    metric === "gzip" ? run.about.gzip : ""].join("\n");
  const compiler = run => run.about.toolchain.split("\n").find(line => line.startsWith("moonc "))?.split(" ")[1] || "unknown";
  const keys = [...new Set(runs.flatMap(run => Object.values(run.cases).flatMap(Object.keys)))].sort();
  for (const key of keys) api.add(new Option(key, key));
  api.value = keys.includes("normalization/nfc") ? "normalization/nfc" : keys[0];
  for (let i = runs.length - 1; i >= 0; i--) head.add(new Option(label(runs[i].about.head), i));

  // A run carries a fresh measurement of its parent, even across compiler upgrades.
  function selectBuild() {
    const run = runs[head.value];
    base.replaceChildren(new Option("Parent · " + short(run.about.base), "parent"));
    for (let i = Number(head.value) - 1; i >= 0; i--) {
      base.add(new Option(label(runs[i].about.head), i));
    }
  }

  function drawComparison() {
    const run = runs[head.value];
    const other = base.value === "parent" ? null : runs[base.value];
    const warning = byId("warning");
    warning.hidden = !other || environment(run) === environment(other);
    warning.textContent = "These builds used different tools or probes. The delta can include changes to the build environment.";
    byId("build").textContent = `${label(run.about.head)} · moonc ${compiler(run)} · ${metric} bytes`;
    const rows = keys.map(key => {
      const [parent, after] = values(run, key);
      const before = other ? values(other, key)[1] : parent;
      return {key, before, after, magnitude: before == null || after == null ? 0 : Math.abs(after - before)};
    }).filter(r => (r.before != null || r.after != null) && (!changed.checked || r.before !== r.after));
    rows.sort((a, b) => changed.checked ? b.magnitude - a.magnitude : b.after - a.after);
    const max = Math.max(1, ...rows.map(r => r.after));
    const table = byId("sizes");
    table.innerHTML = '<thead><tr><th>API</th><th class="scale">Relative size</th><th>Base (B)</th><th>Build (B)</th><th>Change</th></tr></thead>';
    const body = table.createTBody();
    for (const {key, before, after} of rows) {
      const row = body.insertRow();
      row.classList.toggle("picked", key === api.value);
      const pick = el("button", {type: "button", textContent: key});
      pick.onclick = () => {
        api.value = key;
        draw();
        api.focus({preventScroll: true});
        api.scrollIntoView({block: "center"});
      };
      row.insertCell().append(pick);
      const bar = row.insertCell();
      bar.className = "scale";
      if (after != null) bar.innerHTML = `<div style="width:${100 * after / max}%"></div>`;
      row.insertCell().textContent = bytes(before);
      row.insertCell().textContent = bytes(after);
      row.insertCell().innerHTML = delta(before, after);
    }
    if (!rows.length) {
      const cell = body.insertRow().insertCell();
      cell.colSpan = 5;
      cell.textContent = "No changes for this selection.";
    }
  }

  // Start with the first measured parent so the first run already shows a delta.
  // Do not bridge missing APIs or changes in the build environment.
  function plot() {
    const series = [runs[0], ...runs];
    const points = series.map((run, i) => values(run, api.value)[i === 0 ? 0 : 1]);
    const data = points.filter(n => n != null);
    const box = byId("plot");
    if (!data.length) {
      box.textContent = "No measurements for this backend.";
      byId("point").textContent = "";
      return;
    }
    const width = box.clientWidth, left = 78;
    const min = Math.min(...data), max = Math.max(...data);
    const pad = Math.max(1, Math.ceil((max - min) / 8));
    const low = min - pad, high = max + pad;
    const y = n => 12 + (high - n) / (high - low) * 125;
    const x = i => left + (width - left - 10) * i / (series.length - 1);
    let svg = "";
    for (const n of [low, Math.round((low + high) / 2), high]) {
      svg += `<text x="0" y="${y(n) + 4}">${bytes(n)}</text><path d="M${left} ${y(n)}H${width - 8}" stroke="var(--rule)"/>`;
    }
    const details = [];
    let path = "";
    series.forEach((run, i) => {
      const n = points[i];
      if (n == null) return;
      const split = i > 0 && environment(run) !== environment(series[i - 1]);
      const commit = i === 0 ? run.about.base : run.about.head;
      details[i] = `${commit.date.slice(0, 10)} · ${label(commit)} · ${bytes(n)} B · moonc ${compiler(run)}${split ? " · build environment changed" : ""}`;
      path += `${split || points[i - 1] == null ? "M" : "L"}${x(i)} ${y(n)}`;
      svg += `<circle cx="${x(i)}" cy="${y(n)}" r="4" class="${split ? "break" : ""}" tabindex="0" data-i="${i}" aria-label="${escapeHtml(details[i])}"/>`;
    });
    svg += `<text x="${left}" y="164">${short(runs[0].about.base)}</text>`;
    svg += `<text text-anchor="end" x="${width - 6}" y="164">${short(latest.about.head)}</text>`;
    box.innerHTML = `<svg aria-label="Bytes by commit"><path d="${path}" fill="none" stroke="var(--good)" stroke-width="2"/>${svg}</svg>`;
    const show = i => { byId("point").textContent = details[i]; };
    show(points.findLastIndex(n => n != null));
    for (const point of box.querySelectorAll("circle")) {
      point.onpointerenter = point.onfocus = () => show(point.dataset.i);
    }
  }

  function draw() {
    const [before, after] = values(latest, api.value);
    byId("value").textContent = after == null ? "No current measurement" : `${bytes(after)} B`;
    byId("change").innerHTML = `Latest vs parent · ${delta(before, after)}`;
    plot();
    drawComparison();
    byId("history-label").textContent = `${api.value} · ${backend} · ${metric} bytes against each first parent. Orange points mark a change in tools or probes.`;
    byId("changes").innerHTML = '<thead><tr><th>Commit</th><th>Parent (B)</th><th>Build (B)</th><th>Change</th><th>moonc</th><th>Report</th></tr></thead><tbody>' +
      runs.slice().reverse().map(run => {
        const [a, b] = values(run, api.value);
        return `<tr>${commitCell(run.about.head)}<td>${bytes(a)}</td><td>${bytes(b)}</td><td>${delta(a, b)}</td><td>${escapeHtml(compiler(run))}</td><td><a href="size/runs/${run.about.head.commit}.json">JSON</a></td></tr>`;
      }).join("") + "</tbody>";
  }

  chips("backend", [["wasm-gc", "Wasm-GC"], ["wasm", "Wasm"], ["js", "JS"]], backend, v => { backend = v; draw(); });
  chips("metric", [["raw", "Raw"], ["gzip", "gzip"]], metric, v => { metric = v; draw(); });
  api.onchange = draw;
  head.onchange = () => { selectBuild(); drawComparison(); };
  base.onchange = changed.onchange = drawComparison;
  window.addEventListener("resize", plot);
  selectBuild();
  draw();
}

load("size/history.json").then(renderSize);

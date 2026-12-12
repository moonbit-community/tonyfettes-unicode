"use strict";

// The repository, from the Pages address <owner>.github.io/<repository>/.
const REPO = (() => {
  const owner = location.hostname.endsWith(".github.io") ? location.hostname.split(".")[0] : "";
  const name = location.pathname.split("/").filter(Boolean)[0];
  return owner && name ? `https://github.com/${owner}/${name}` : "";
})();

const css = name => `var(${name})`;
const el = (tag, attrs = {}, html = "") => {
  const e = document.createElement(tag);
  Object.assign(e, attrs);
  if (html) e.innerHTML = html;
  return e;
};
const escapeHtml = text => String(text).replace(/[&<>"']/g, c => `&#${c.charCodeAt(0)};`);
const remember = (key, value) => { try { localStorage.setItem(key, value); } catch (e) {} };
const recall = key => { try { return localStorage.getItem(key); } catch (e) { return null; } };

async function load(path) {
  try {
    const response = await fetch(path, { cache: "no-cache" });
    return response.ok ? await response.json() : null;
  } catch (e) {
    return null;
  }
}

function chips(target, options, current, onPick) {
  const group = document.getElementById(target);
  group.innerHTML = "";
  for (const [value, label] of options) {
    const b = el("button", { className: "chip", type: "button" }, escapeHtml(label));
    b.setAttribute("aria-pressed", value === current);
    b.onclick = () => {
      [...group.children].forEach(c => c.setAttribute("aria-pressed", c === b));
      onPick(value);
    };
    group.appendChild(b);
  }
}

// ---------------------------------------------------------------- history

// A commit of a history entry as a link, with the pull request it merged.
// `pick` is the checkbox that ticks the entry for combining.
function commitCell(commit, pick = "") {
  const sha = commit.commit || "";
  const short = sha.slice(0, 7);
  const subject = commit.subject || "";
  const merge = subject.match(/^Merge pull request #(\d+) from /);
  const squash = subject.match(/\(#(\d+)\)$/);
  const pr = merge ? merge[1] : squash ? squash[1] : null;
  const title = merge && commit.title ? commit.title : subject;
  const shaHtml = REPO && sha
    ? `<a class="sha" href="${REPO}/commit/${sha}">${short}</a>` : `<span class="sha">${short}</span>`;
  const titleHtml = REPO && pr
    ? `<a href="${REPO}/pull/${pr}">${escapeHtml(title)}</a>` : escapeHtml(title);
  const when = (commit.date || "").slice(0, 10);
  return `<td class="commit">${pick}${shaHtml}${titleHtml}<span class="when">${when}${commit.dirty ? " · uncommitted changes" : ""}</span></td>`;
}

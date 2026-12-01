"use strict";

const byId = id => document.getElementById(id);
const dialog = byId("detail");
const dayFormat = new Intl.DateTimeFormat("en-US", {
  weekday: "short", month: "short", day: "numeric", year: "numeric", timeZone: "America/Los_Angeles"
});
const timeFormat = new Intl.DateTimeFormat("en-US", {
  hour: "numeric", minute: "2-digit", timeZone: "America/Los_Angeles"
});
let archive = [];
let weeks = [];
let position = 0;

function element(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
}

function flag(country) {
  return [...country.toUpperCase()].map(c => String.fromCodePoint(127397 + c.charCodeAt(0))).join("");
}

function matchRow(match) {
  const button = element("button", "match");
  button.type = "button";
  button.setAttribute("aria-haspopup", "dialog");
  match.teams.forEach((team, index) => {
    const won = Number(team.score) > Number(match.teams[1 - index].score);
    const row = element("span", won ? "team winner" : "team");
    const emblem = element("span", "flag", flag(team.country));
    emblem.setAttribute("aria-hidden", "true");
    row.append(emblem, element("span", "name", team.name), element("span", "score", team.score));
    button.append(row);
  });
  const meta = element("span", "meta");
  meta.append(element("span", "", "Completed · " + timeFormat.format(new Date(match.utc)) + " PT"),
    element("span", "details-label", "Map scores"));
  button.append(meta);
  button.addEventListener("click", () => showDetail(match));
  return button;
}

function showDetail(match) {
  const title = element("h2", "", match.teams.map(t => t.name).join(" vs. "));
  title.id = "detail-title";
  const table = element("table");
  table.setAttribute("aria-label", "Map scores");
  const headRow = table.createTHead().insertRow();
  ["Map", ...match.teams.map(t => t.code)].forEach(label => {
    const th = element("th", "", label);
    th.scope = "col";
    headRow.append(th);
  });
  const body = table.createTBody();
  for (const map of match.maps) {
    const row = body.insertRow();
    row.insertCell().textContent = map.name;
    map.scores.forEach((score, index) => {
      row.append(element("td", score > map.scores[1 - index] ? "winner" : "", score));
    });
  }
  const link = element("a", "source", "Match report on VLR.gg");
  link.href = "https://www.vlr.gg/" + match.id + "/";
  byId("detail-content").replaceChildren(title,
    element("p", "detail-meta", dayFormat.format(new Date(match.utc)) + " · Final " + match.teams.map(t => t.score).join("–")),
    table, link);
  dialog.showModal();
  byId("close").focus();
}

function showWeek() {
  const week = weeks[position];
  const matches = archive.filter(match => match.week === week);
  const groups = new Map();
  for (const match of matches) {
    const day = dayFormat.format(new Date(match.utc));
    if (!groups.has(day)) groups.set(day, []);
    groups.get(day).push(match);
  }
  const sections = [];
  for (const [day, series] of groups) {
    const section = element("section", "day");
    const rows = element("div", "rows");
    rows.append(...series.map(matchRow));
    section.append(element("h2", "", day), rows);
    sections.push(section);
  }
  byId("days").replaceChildren(...sections);
  byId("week").textContent = "Week " + week;
  byId("status").className = "sr-only";
  byId("status").textContent = "Week " + week + ", " + matches.length + " completed matches";
  byId("previous").disabled = position === 0;
  byId("next").disabled = position === weeks.length - 1;
}

async function start() {
  const response = await fetch("../../valorantMatchTracker/Archive.json");
  if (!response.ok) throw Error("Archive unavailable");
  archive = await response.json();
  weeks = [...new Set(archive.map(match => match.week))].sort((a, b) => a - b);
  position = Math.min(1, weeks.length - 1);
  showWeek();
}
byId("previous").addEventListener("click", () => { position--; showWeek(); });
byId("next").addEventListener("click", () => { position++; showWeek(); });
byId("close").addEventListener("click", () => dialog.close());
dialog.addEventListener("click", event => {
  const rect = dialog.getBoundingClientRect();
  if (event.target === dialog && (event.clientX < rect.left || event.clientX > rect.right ||
      event.clientY < rect.top || event.clientY > rect.bottom)) dialog.close();
});
start().catch(() => {
  byId("status").textContent = "The archive could not be loaded. Refresh the page to try again.";
});

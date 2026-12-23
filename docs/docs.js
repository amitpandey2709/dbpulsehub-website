"use strict";
(function () {
  const $ = (s, r = document) => r.querySelector(s), $$ = (s, r = document) => [...r.querySelectorAll(s)];

  // copy buttons
  $$(".doc pre").forEach((pre) => {
    const b = document.createElement("button");
    b.type = "button"; b.className = "copy"; b.textContent = "Copy";
    b.onclick = async () => {
      try { await navigator.clipboard.writeText($("code", pre).textContent.trimEnd()); b.textContent = "Copied"; }
      catch { b.textContent = "Select and copy"; }
      setTimeout(() => (b.textContent = "Copy"), 1600);
    };
    const box = document.createElement("div"); box.className = "cb"; pre.replaceWith(box); box.append(pre, b);
  });

  // small screens: the page list is behind a button
  const menu = $("#menu"), tree = $("#tree");
  menu.onclick = () => menu.setAttribute("aria-expanded", String(tree.classList.toggle("open")));

  // highlight the current section in "On this page"
  const links = $$(".toc a"), heads = links.map((a) => document.getElementById(decodeURIComponent(a.hash.slice(1))));
  if (links.length) {
    const mark = () => {
      let i = heads.findLastIndex((h) => h.getBoundingClientRect().top < 120);
      if (innerHeight + scrollY >= document.documentElement.scrollHeight - 4) i = heads.length - 1;
      links.forEach((a, n) => a.classList.toggle("on", n === Math.max(i, 0)));
    };
    addEventListener("scroll", mark, { passive: true }); mark();
  }

  // search
  const q = $("#q"), hits = $("#hits"); let index;
  const add = (parent, tag, text) => { const e = document.createElement(tag); e.textContent = text; parent.append(e); return e; };
  async function search() {
    const words = q.value.toLowerCase().split(/\s+/).filter(Boolean);
    hits.replaceChildren(); hits.hidden = !words.length; tree.hidden = !!words.length;
    if (!words.length) return;
    try { index ||= await (await fetch("search.json")).json(); }
    catch { add(hits, "p", "Search is not available right now."); return; }
    const all = (s) => words.every((w) => s.toLowerCase().includes(w));
    const found = [];
    for (const p of index) {
      const head = p.h.find(([, n]) => all(n));
      const score = all(p.t) ? 3 : head ? 2 : all(p.t + " " + p.x) ? 1 : 0;
      if (score) found.push({ p, head, score });
    }
    found.sort((a, b) => b.score - a.score);
    hits.replaceChildren();
    if (!found.length) add(hits, "p", "No results. Try fewer words.");
    for (const { p, head, score } of found.slice(0, 12)) {
      const a = add(hits, "a", ""); a.href = p.u + (score === 2 ? "#" + head[0] : "");
      add(a, "b", p.t);
      const at = p.x.toLowerCase().indexOf(words[0]);
      add(a, "small", score === 2 ? head[1] : score === 1 && at >= 0 ? "… " + p.x.slice(Math.max(0, at - 30), at + 60) + " …" : p.g);
    }
  }
  q.oninput = search;
  q.onkeydown = (e) => {
    if (e.key === "Escape") { q.value = ""; search(); }
    if (e.key === "Enter") $("a", hits)?.click();
  };
  addEventListener("keydown", (e) => {
    if (e.key === "/" && !/^(INPUT|TEXTAREA)$/.test(document.activeElement.tagName)) { e.preventDefault(); q.focus(); }
  });
})();

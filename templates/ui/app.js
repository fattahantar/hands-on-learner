// Learning dashboard. Renders repo Markdown only. Never executes commands:
// code blocks have a Copy button and nothing else.
(function () {
  "use strict";

  const PROGRESS_KEY = "hol-progress:" + location.pathname;
  const navEl = document.getElementById("nav");
  const contentEl = document.getElementById("content");
  const servicesEl = document.getElementById("services");
  const summaryEl = document.getElementById("progress-summary");
  let pages = [];
  let files = [];
  let current = null;

  const progress = (() => {
    try { return JSON.parse(localStorage.getItem(PROGRESS_KEY) || "{}"); } catch (e) { return {}; }
  })();
  const saveProgress = () => localStorage.setItem(PROGRESS_KEY, JSON.stringify(progress));

  function updateSummary() {
    const labs = pages.filter((p) => p.group === "Labs");
    const done = labs.filter((p) => progress[p.path]).length;
    summaryEl.textContent = labs.length ? "Labs done: " + done + "/" + labs.length : "";
  }

  function buildNav() {
    navEl.replaceChildren();
    let lastGroup = null;
    let lastLevel = null;
    pages.forEach((p) => {
      if (p.group !== lastGroup) {
        const h = document.createElement("h2");
        h.textContent = p.group;
        navEl.appendChild(h);
        lastGroup = p.group;
        lastLevel = null;
      }
      if (p.level && p.level !== lastLevel) {
        const h = document.createElement("h3");
        h.textContent = p.level;
        navEl.appendChild(h);
        lastLevel = p.level;
      }
      const row = document.createElement("div");
      row.className = "item" + (current && current.path === p.path ? " active" : "");
      if (p.group === "Labs") {
        const box = document.createElement("input");
        box.type = "checkbox";
        box.checked = !!progress[p.path];
        box.setAttribute("aria-label", "Mark done: " + p.title);
        box.addEventListener("change", () => { progress[p.path] = box.checked; saveProgress(); updateSummary(); });
        row.appendChild(box);
      }
      const a = document.createElement("a");
      a.href = "#" + encodeURIComponent(p.path);
      a.textContent = p.title;
      row.appendChild(a);
      navEl.appendChild(row);
    });
    updateSummary();
  }

  function resolveRel(fromPath, href) {
    const base = fromPath.split("/").slice(0, -1);
    href.split("#")[0].split("/").forEach((part) => {
      if (part === "..") base.pop();
      else if (part && part !== ".") base.push(part);
    });
    return base.join("/");
  }

  function addCopyButtons() {
    contentEl.querySelectorAll("pre").forEach((pre) => {
      const code = pre.querySelector("code");
      if (!code) return;
      const btn = document.createElement("button");
      btn.className = "copy";
      btn.textContent = "Copy";
      btn.addEventListener("click", () => {
        navigator.clipboard.writeText(code.textContent).then(() => {
          btn.textContent = "Copied";
          setTimeout(() => { btn.textContent = "Copy"; }, 1200);
        });
      });
      pre.appendChild(btn);
    });
  }

  async function renderMermaid() {
    const blocks = contentEl.querySelectorAll("pre > code.language-mermaid");
    let i = 0;
    for (const code of blocks) {
      const holder = document.createElement("div");
      holder.className = "mermaid";
      const source = code.textContent;
      try {
        const { svg } = await window.mermaid.render("m" + Date.now() + "_" + i++, source);
        holder.innerHTML = window.DOMPurify.sanitize(svg, { USE_PROFILES: { svg: true, svgFilters: true }, ADD_TAGS: ["foreignObject"] });
      } catch (e) {
        holder.className = "error";
        holder.textContent = "Diagram could not be rendered.";
      }
      code.parentElement.replaceWith(holder);
    }
  }

  function pageLink(page, label, cls) {
    const a = document.createElement("a");
    a.className = "pager-link " + cls;
    a.href = "#" + encodeURIComponent(page.path);
    const dir = document.createElement("span");
    dir.className = "pager-dir";
    dir.textContent = label;
    const title = document.createElement("span");
    title.className = "pager-title";
    title.textContent = page.title;
    a.append(dir, title);
    return a;
  }

  // Previous / Next links at the bottom of every page, in navigation order.
  function addPager(index) {
    const bar = document.createElement("div");
    bar.className = "pager";
    bar.setAttribute("role", "navigation");
    bar.setAttribute("aria-label", "Page navigation");
    if (index > 0) bar.appendChild(pageLink(pages[index - 1], "\u2190 Previous", "prev"));
    if (index < pages.length - 1) bar.appendChild(pageLink(pages[index + 1], "Next \u2192", "next"));
    contentEl.appendChild(bar);
  }

  function go(offset) {
    const index = pages.indexOf(current) + offset;
    if (current && index >= 0 && index < pages.length) {
      location.hash = "#" + encodeURIComponent(pages[index].path);
    }
  }

  function onKey(e) {
    if (e.ctrlKey || e.metaKey || e.altKey || e.shiftKey) return;
    const tag = e.target && e.target.tagName;
    if (tag === "INPUT" || tag === "TEXTAREA" || tag === "SELECT" || (e.target && e.target.isContentEditable)) return;
    if (e.key === "ArrowLeft") go(-1);
    else if (e.key === "ArrowRight") go(1);
  }

  // Read-only viewer for a file that a page links to (YAML, shell scripts, and so on).
  // The text is set with textContent, so nothing in the file is ever interpreted as HTML.
  function showFile(file) {
    const parent = current || pages[0];
    const title = document.createElement("h1");
    title.textContent = file.path.split("/").pop();
    const meta = document.createElement("p");
    meta.className = "file-meta";
    if (parent) {
      const back = document.createElement("a");
      back.href = "#" + encodeURIComponent(parent.path);
      back.textContent = "\u2190 Back to " + parent.title;
      meta.append(back, document.createTextNode(" \u00b7 "));
    }
    meta.append(document.createTextNode(file.path));
    const pre = document.createElement("pre");
    const code = document.createElement("code");
    code.textContent = file.text;
    pre.appendChild(code);
    contentEl.replaceChildren(title, meta, pre);
    addCopyButtons();
    buildNav();
    navEl.classList.remove("open");
    window.scrollTo(0, 0);
  }

  async function show(path) {
    const file = files.find((f) => f.path === path);
    if (file) { showFile(file); return; }
    const page = pages.find((p) => p.path === path) || pages[0];
    if (!page) { contentEl.textContent = "No pages found. Run: python3 ui/build.py"; return; }
    current = page;
    const html = window.marked.parse(page.markdown, { gfm: true });
    contentEl.innerHTML = window.DOMPurify.sanitize(html);
    contentEl.querySelectorAll("a[href]").forEach((a) => {
      const href = a.getAttribute("href");
      if (/^https?:\/\//i.test(href)) { a.target = "_blank"; a.rel = "noopener noreferrer"; return; }
      if (href.startsWith("#") || /^[a-z][a-z0-9+.-]*:/i.test(href)) return;
      let target;
      try { target = resolveRel(page.path, decodeURIComponent(href)); } catch (e) { target = ""; }
      if (pages.some((p) => p.path === target) || files.some((f) => f.path === target)) {
        a.setAttribute("href", "#" + encodeURIComponent(target));
      } else {
        // Not something the dashboard can show. A normal link would request it from the
        // server and get a 404, so show it as plain text instead.
        a.removeAttribute("href");
        a.classList.add("unavailable");
        a.title = "Not shown in the dashboard. Open it from the repository.";
      }
    });
    addCopyButtons();
    await renderMermaid();
    addPager(pages.indexOf(page));
    buildNav();
    navEl.classList.remove("open");
    window.scrollTo(0, 0);
  }

  function checkServices(services) {
    servicesEl.replaceChildren();
    services.forEach((svc) => {
      const box = document.createElement("div");
      box.className = "svc";
      const dot = document.createElement("span");
      dot.className = "dot";
      const link = document.createElement("a");
      link.textContent = svc.name;
      if (/^http:\/\/(127\.0\.0\.1|localhost)(:\d+)?(\/|$)/.test(svc.url)) { link.href = svc.url; link.target = "_blank"; link.rel = "noopener noreferrer"; }
      box.append(dot, link);
      servicesEl.appendChild(box);
      const ctl = new AbortController();
      setTimeout(() => ctl.abort(), 2000);
      // no-cors: we only learn whether something answers, not what it says.
      fetch(svc.url, { mode: "no-cors", signal: ctl.signal })
        .then(() => dot.classList.add("up"))
        .catch(() => dot.classList.add("down"));
    });
  }

  async function init() {
    window.mermaid.initialize({ startOnLoad: false, securityLevel: "strict", theme: "default" });
    document.getElementById("menu").addEventListener("click", () => navEl.classList.toggle("open"));
    try {
      const res = await fetch("content.json", { cache: "no-store" });
      if (!res.ok) throw new Error("content.json missing");
      const data = await res.json();
      pages = data.pages || [];
      files = data.files || [];
      checkServices(data.services || []);
    } catch (e) {
      contentEl.textContent = "Could not load content.json. Run: python3 ui/build.py";
      return;
    }
    const open = () => show(decodeURIComponent(location.hash.slice(1)));
    window.addEventListener("hashchange", open);
    document.addEventListener("keydown", onKey);
    open();
  }

  init();
})();

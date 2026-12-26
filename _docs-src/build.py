"""Build the documentation site: pages/*.md -> ../docs/*.html, plus the search index and sitemap entries.

Two product doc sets share the chrome: AtyaDB Sight (pages/) and AtyaDB Control (pages-control/).
The docs home (/docs/, index.html) is a product chooser that links into each set.
"""
import html
import json
import re
import sys
from datetime import date
from pathlib import Path

import markdown

HERE = Path(__file__).resolve().parent
SITE, OUT = HERE.parent, HERE.parent / "docs"

NAV_SIGHT = [
    ("Getting started", [("introduction", "Introduction"), ("getting-started", "Quickstart"),
                         ("architecture", "Architecture"), ("cookbook", "Cookbook")]),
    ("Installation", [("install", "Overview"), ("install-linux", "Linux"), ("install-windows", "Windows"),
                      ("install-kubernetes", "Kubernetes"), ("install-offline", "Offline install"),
                      ("deployment", "Production deployment"), ("operations", "Operate and upgrade"),
                      ("configuration", "Configuration")]),
    ("Monitored databases", [("databases", "Connect a database"), ("postgresql", "PostgreSQL"),
                             ("mysql", "MySQL and MariaDB"), ("mongodb", "MongoDB"), ("redis", "Redis and Valkey"),
                             ("sqlserver", "SQL Server"), ("oracle", "Oracle"), ("cockroachdb", "CockroachDB"),
                             ("clickhouse", "ClickHouse"), ("cloud", "Cloud databases")]),
    ("Using AtyaDB Sight", [("using", "Find your way around"), ("activity", "Activity and blocking"),
                            ("query-performance", "Query performance"), ("events", "Events and schema changes"),
                            ("health", "Health and recommendations"), ("alerts", "Alerts and notifications"),
                            ("security", "Security and compliance"), ("ha-dr", "High availability and DR"),
                            ("backups", "Backups")]),
    ("Administration", [("admin", "Users and sign-in"), ("licensing", "Licences"), ("api", "API and automation")]),
    ("Reference", [("addons", "Add-ons"), ("troubleshooting", "Troubleshooting"), ("faq", "FAQ"),
                   ("releases", "Release notes")]),
]

NAV_CONTROL = [
    ("Getting started", [("control", "Overview"), ("control-quickstart", "Quickstart"),
                         ("control-architecture", "How it works")]),
    ("Operating your databases", [("control-findings", "Findings and investigations"),
                                  ("control-fixes", "Fixes, approvals and rollback"),
                                  ("control-specialists", "The specialists"),
                                  ("control-ai", "Agentic AI"),
                                  ("control-maintenance", "Maintenance, clean-up and passwords"),
                                  ("control-backups", "Backups and restore drills"),
                                  ("control-failover", "Failover and switchovers")]),
    ("Provisioning", [("control-provisioning", "Design a new database")]),
    ("Administration", [("control-install", "Install and upgrade"), ("control-admin", "Users, roles and approvals"),
                        ("control-licensing", "Licences and plans"), ("control-api", "API and automation")]),
    ("Reference", [("control-releases", "Release notes"), ("control-faq", "FAQ")]),
]

PRODUCTS = [
    {"key": "sight", "label": "AtyaDB Sight", "suffix": "AtyaDB Sight docs", "dir": "pages",
     "nav": NAV_SIGHT, "home": "introduction"},
    {"key": "control", "label": "AtyaDB Control", "suffix": "AtyaDB Control docs", "dir": "pages-control",
     "nav": NAV_CONTROL, "home": "control"},
]

# slug -> (product, group, order-within-product, nav)
INDEX = {}
for prod in PRODUCTS:
    order = [(s, label, group) for group, items in prod["nav"] for s, label in items]
    prod["order"] = order
    for i, (s, label, group) in enumerate(order):
        INDEX[s] = {"prod": prod, "group": group, "i": i, "label": label}

ICON = ("data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'>"
        "<text y='.9em' font-size='90'>%F0%9F%93%8A</text></svg>")
HEADER = (HERE / "header.html").read_text(encoding="utf-8")


def load(prod, slug):
    head, body = (HERE / prod["dir"] / f"{slug}.md").read_text(encoding="utf-8").split("\n\n", 1)
    meta = dict(line.split(": ", 1) for line in head.splitlines())
    return meta["title"], meta["desc"], body


def include(match):
    name, lang = match.group(1), match.group(2)
    code = (HERE / "scripts" / name).read_text(encoding="utf-8").strip()
    return f'<div class="script"><div class="script-n">{html.escape(name)}</div>\n\n```{lang}\n{code}\n```\n\n</div>'


def render(body):
    body = re.sub(r"\{\{script:([\w.-]+):(\w+)\}\}",
                  lambda m: include(m).replace('<div class="script">', '<div class="script" markdown="1">'), body)
    # fenced code inside a list item: Python-Markdown needs it as an indented block
    body = re.sub(r"(?ms)^ {4}```\w*\n(.*?)^ {4}```$", lambda m: re.sub(r"(?m)^(?=.)", "    ", m[1]), body)
    md = markdown.Markdown(extensions=["tables", "fenced_code", "toc", "admonition", "md_in_html", "sane_lists"],
                           extension_configs={"toc": {"toc_depth": "2-3"}})
    out = md.convert(body)
    out = re.sub(r'<p><img alt="([^"]*)" src="([^"]+)" ?/?></p>',
                 lambda m: (f'<figure><a href="{m[2]}"><img src="{m[2]}" alt="{m[1]}" loading="lazy" '
                            + ('width="1212" height="816" ' if m[2].endswith(".webp") else "")
                            + f'></a><figcaption>{m[1]}</figcaption></figure>'), out)
    if "```" in out or "{{" in out:
        sys.exit("Unrendered markup near: " + re.search(r".{0,80}(?:```|\{\{).{0,80}", out)[0])
    out = re.sub(r"<table>.*?</table>", lambda m: f'<div class="tw">{m[0]}</div>', out, flags=re.S)
    return out, md.toc_tokens


def href(slug):
    return "./" if slug == "index" else f"{slug}.html"


def sidebar(nav, active):
    out = []
    for group, items in nav:
        is_open = any(s == active for s, _ in items)
        links = "".join(f'<a href="{href(s)}"{" class=on aria-current=page" if s == active else ""}>{label}</a>'
                        for s, label in items)
        out.append(f'<details{" open" if is_open else ""}><summary>{group}</summary>{links}</details>')
    return "\n".join(out)


def page(prod, slug, title, desc, body, toc):
    info = INDEX[slug]
    group, order, i = info["group"], prod["order"], info["i"]
    prev = order[i - 1] if i else None
    nxt = order[i + 1] if i + 1 < len(order) else None
    pager = "".join(f'<a class="{cls}" href="{href(p[0])}"><small>{word}</small>{p[1]}</a>' if p else "<span></span>"
                    for cls, word, p in (("pv", "Previous", prev), ("nx", "Next", nxt)))
    contents = "".join(f'<a href="#{t["id"]}">{t["name"]}</a>' for t in toc)
    aside = f'<nav class="toc" aria-label="On this page"><b>On this page</b>{contents}</nav>' if len(toc) > 1 else "<div></div>"
    url = f"https://atyadb.com/docs/{slug}.html"
    e = lambda s: html.escape(s, quote=True)  # noqa: E731
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{e(title)} | {prod["suffix"]}</title>
<meta name="description" content="{e(desc)}">
<link rel="canonical" href="{url}">
<meta property="og:title" content="{e(title)} | {prod["suffix"]}">
<meta property="og:description" content="{e(desc)}">
<meta property="og:url" content="{url}">
<link rel="icon" href="{ICON}">
<link rel="stylesheet" href="docs.css?v=2">
<link rel="stylesheet" href="/nav.css">
</head>
<body class="docs">
{HEADER}
<div class="dl">
<aside class="ds">
<input id="q" type="search" placeholder="Search the docs" aria-label="Search the docs" autocomplete="off" data-scope="{prod["key"]}">
<div id="hits" hidden></div>
<button id="menu" type="button" aria-expanded="false">Browse the docs</button>
<nav id="tree" aria-label="Documentation">
<a class="tree-switch" href="{href(PRODUCTS[1]["home"]) if prod["key"] == "sight" else href(PRODUCTS[0]["home"])}">{"AtyaDB Control docs &rarr;" if prod["key"] == "sight" else "&larr; AtyaDB Sight docs"}</a>
{sidebar(prod["nav"], slug)}
</nav>
</aside>
<main class="doc">
<div class="bc"><a href="./">Docs</a> / {prod["label"]} / {group}</div>
<h1>{e(title)}</h1>
{body}
<nav class="pager" aria-label="Pages">{pager}</nav>
</main>
{aside}
</div>
<footer><div class="wrap">&copy; <span id="yr">{date.today().year}</span> AtyaDB &middot; <a href="/">atyadb.com</a> &middot; <a href="mailto:hello@atyadb.com">hello@atyadb.com</a></div></footer>
<script src="docs.js?v=2" defer></script>
</body>
</html>
"""


def hub():
    s_home, c_home = href(PRODUCTS[0]["home"]), href(PRODUCTS[1]["home"])
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Documentation | AtyaDB</title>
<meta name="description" content="Documentation for AtyaDB Sight, the agentless monitoring hub, and AtyaDB Control, the self-hosted virtual DBA.">
<link rel="canonical" href="https://atyadb.com/docs/">
<meta property="og:title" content="Documentation | AtyaDB">
<meta property="og:description" content="Documentation for AtyaDB Sight, the agentless monitoring hub, and AtyaDB Control, the self-hosted virtual DBA.">
<meta property="og:url" content="https://atyadb.com/docs/">
<link rel="icon" href="{ICON}">
<link rel="stylesheet" href="docs.css?v=2">
<link rel="stylesheet" href="/nav.css">
<style>
  .hubwrap{{max-width:1040px;margin:0 auto;padding:46px 20px 60px}}
  .hubhead{{text-align:center;margin-bottom:34px}}
  .hubhead h1{{font-size:clamp(28px,4vw,40px);color:#fff;margin:0 0 10px;letter-spacing:-.5px}}
  .hubhead p{{color:var(--muted);font-size:17px;max-width:620px;margin:0 auto}}
  .hubgrid{{display:grid;grid-template-columns:1fr 1fr;gap:22px}}
  @media(max-width:760px){{.hubgrid{{grid-template-columns:1fr}}}}
  .hubcard{{display:flex;flex-direction:column;background:linear-gradient(180deg,var(--panel),var(--panel2));
    border:1px solid var(--line);border-radius:18px;padding:30px 28px}}
  .hubcard:hover{{border-color:var(--brand)}}
  .hubcard .top{{display:flex;align-items:center;gap:14px}}
  .hubcard .ic{{width:46px;height:46px;border-radius:12px;flex:none;display:flex;align-items:center;justify-content:center;
    background:linear-gradient(135deg,var(--brand),var(--brand2));box-shadow:0 8px 20px rgba(56,214,176,.3)}}
  .hubcard .ic svg{{width:26px;height:26px}}
  .hubcard h2{{margin:0;color:#fff;font-size:22px}}
  .hubcard .lead{{color:var(--ink);font-size:15.5px;margin:18px 0 0}}
  .hubcard hr{{border:0;border-top:1px solid var(--line);margin:18px 0}}
  .hubcard ul{{list-style:none;padding:0;margin:0 0 20px;color:var(--muted);font-size:14.5px}}
  .hubcard ul li{{padding:5px 0 5px 20px;position:relative}}
  .hubcard ul li:before{{content:"\\2192";position:absolute;left:0;color:var(--brand2)}}
  .hubcard .go{{margin-top:auto;display:inline-flex;align-items:center;gap:8px;align-self:flex-start;
    background:linear-gradient(135deg,var(--brand),#3b6ddb);color:#fff;font-weight:700;padding:11px 20px;border-radius:9px}}
  .hubcard .go:hover{{text-decoration:none;filter:brightness(1.08)}}
  .hubmore{{text-align:center;color:var(--muted);font-size:14.5px;margin-top:30px}}
</style>
</head>
<body class="docs">
{HEADER}
<main class="hubwrap">
  <div class="hubhead">
    <h1>AtyaDB Documentation</h1>
    <p>Two self-hosted products, one platform. Pick the one you are running &mdash; each has its own guides and reference.</p>
  </div>
  <div class="hubgrid">
    <a class="hubcard" href="{s_home}">
      <div class="top">
        <span class="ic" aria-hidden="true"><svg viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3v18h18"/><path d="M7 14l3-4 3 3 4-6"/></svg></span>
        <h2>AtyaDB Sight</h2>
      </div>
      <p class="lead">Agentless monitoring &amp; observability for nine database engines. See health, performance, security, replication and backups in one place &mdash; nothing installed on your database servers.</p>
      <hr>
      <ul>
        <li>Quickstart, install and production deployment</li>
        <li>Connect PostgreSQL, MySQL, MongoDB and more</li>
        <li>Query performance, alerts and security evidence</li>
      </ul>
      <span class="go">Explore the Sight documentation &rarr;</span>
    </a>
    <a class="hubcard" href="{c_home}">
      <div class="top">
        <span class="ic" aria-hidden="true"><svg viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="3.2"/><path d="M19.4 15a1.6 1.6 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.6 1.6 0 0 0-1.8-.3 1.6 1.6 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.6 1.6 0 0 0-1-1.5 1.6 1.6 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.6 1.6 0 0 0 .3-1.8 1.6 1.6 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.6 1.6 0 0 0 1.5-1 1.6 1.6 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.6 1.6 0 0 0 1.8.3H9a1.6 1.6 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.6 1.6 0 0 0 1 1.5 1.6 1.6 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.6 1.6 0 0 0-.3 1.8V9a1.6 1.6 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.6 1.6 0 0 0-1.5 1z"/></svg></span>
        <h2>AtyaDB Control</h2>
      </div>
      <p class="lead">A self-hosted virtual DBA: it investigates problems, proposes the exact fix, and carries it out after your team approves &mdash; with checks, rollback and a tamper-evident audit log.</p>
      <hr>
      <ul>
        <li>Findings, approvals, rollback and the specialists</li>
        <li>Maintenance, backups, failover and provisioning</li>
        <li>Install, licences, roles and the API</li>
      </ul>
      <span class="go">Explore the Control documentation &rarr;</span>
    </a>
  </div>
  <p class="hubmore">New here? Start with the <a href="{s_home}">Sight introduction</a> or the <a href="{c_home}">Control overview</a>. Questions? <a href="mailto:hello@atyadb.com">hello@atyadb.com</a>.</p>
</main>
<footer><div class="wrap">&copy; <span id="yr">{date.today().year}</span> AtyaDB &middot; <a href="/">atyadb.com</a> &middot; <a href="mailto:hello@atyadb.com">hello@atyadb.com</a></div></footer>
<script>document.getElementById("yr").textContent=new Date().getFullYear();</script>
</body>
</html>
"""


def check(built):
    """Every internal link, anchor and image must resolve."""
    ids = {n: set(re.findall(r'\bid="([^"]+)"', t)) for n, t in built.items()}
    bad = []
    for name, text in built.items():
        for url in re.findall(r'(?:href|src)="([^"]+)"', text):
            if re.match(r"(https?:|mailto:|data:)", url):
                continue
            path, _, frag = url.partition("#")
            path = path.split("?")[0]
            if path in ("./", "/docs/"):
                target = "index.html"
            elif path == "":
                target = name
            elif path.startswith("/docs/"):
                target = path[6:]
            else:
                target = path
            if target in built:
                if frag and frag not in ids[target]:
                    bad.append(f"{name}: {url}")
            elif path == "/":
                if frag and f'id="{frag}"' not in (SITE / "index.html").read_text(encoding="utf-8"):
                    bad.append(f"{name}: {url}")
            elif not (SITE / target.lstrip("/") if path.startswith("/") else OUT / target).exists():
                bad.append(f"{name}: {url}")
    return bad


def sitemap(slugs):
    path = SITE / "sitemap.xml"
    text = re.sub(r"\s*<url>\s*<loc>https://atyadb\.com/docs/.*?</url>", "", path.read_text(encoding="utf-8"), flags=re.S)
    locs = ["https://atyadb.com/docs/"] + [f"https://atyadb.com/docs/{s}.html" for s in slugs]
    rows = "".join(f"\n  <url>\n    <loc>{loc}</loc>\n    <lastmod>{date.today()}</lastmod>\n  </url>" for loc in locs)
    path.write_text(text.replace("\n</urlset>", rows + "\n</urlset>"), encoding="utf-8", newline="\n")


def main():
    built, index, slugs = {}, [], []
    for prod in PRODUCTS:
        want = {s for s, _, _ in prod["order"]}
        have = {p.stem for p in (HERE / prod["dir"]).glob("*.md")}
        if want != have:
            sys.exit(f"{prod['key']} NAV and {prod['dir']}/ differ: {want ^ have}")
        for slug, _, group in prod["order"]:
            title, desc, src = load(prod, slug)
            body, toc = render(src)
            built[f"{slug}.html"] = page(prod, slug, title, desc, body, toc)
            text = html.unescape(re.sub(r"<[^>]+>", " ", re.sub(r"<pre>.*?</pre>", " ", body, flags=re.S)))
            index.append({"u": href(slug), "t": title, "g": f"{prod['label']} — {group}", "s": prod["key"],
                          "h": [[t["id"], html.unescape(t["name"])] for t in toc],
                          "x": re.sub(r"\s+", " ", text).strip()})
            slugs.append(slug)
    built["index.html"] = hub()
    bad = check(built)
    if bad:
        sys.exit("Broken links:\n  " + "\n  ".join(bad))
    for name, text in built.items():
        (OUT / name).write_text(text, encoding="utf-8", newline="\n")
    (OUT / "search.json").write_text(json.dumps(index, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    sitemap(slugs)
    print(f"{len(built)} pages built, all links resolve")


if __name__ == "__main__":
    main()

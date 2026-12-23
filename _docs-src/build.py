"""Build the documentation site: pages/*.md -> ../docs/*.html, plus the search index and sitemap entries."""
import html
import json
import re
import sys
from datetime import date
from pathlib import Path

import markdown

HERE = Path(__file__).resolve().parent
SITE, OUT = HERE.parent, HERE.parent / "docs"

NAV = [
    ("Getting started", [("index", "Introduction"), ("getting-started", "Quickstart"),
                         ("architecture", "Architecture"), ("cookbook", "Cookbook")]),
    ("Installation", [("install", "Overview"), ("install-linux", "Linux"), ("install-windows", "Windows"),
                      ("install-kubernetes", "Kubernetes"), ("install-offline", "Offline install"),
                      ("deployment", "Production deployment"), ("operations", "Operate and upgrade"),
                      ("configuration", "Configuration")]),
    ("Monitored databases", [("databases", "Connect a database"), ("postgresql", "PostgreSQL"),
                             ("mysql", "MySQL and MariaDB"), ("mongodb", "MongoDB"), ("redis", "Redis and Valkey"),
                             ("sqlserver", "SQL Server"), ("oracle", "Oracle"), ("cockroachdb", "CockroachDB"),
                             ("clickhouse", "ClickHouse"), ("cloud", "Cloud databases")]),
    ("Using DB Pulse Hub", [("using", "Find your way around"), ("activity", "Activity and blocking"),
                            ("query-performance", "Query performance"), ("events", "Events and schema changes"),
                            ("health", "Health and recommendations"), ("alerts", "Alerts and notifications"),
                            ("security", "Security and compliance"), ("ha-dr", "High availability and DR"),
                            ("backups", "Backups")]),
    ("Administration", [("admin", "Users and sign-in"), ("licensing", "Licences"), ("api", "API and automation")]),
    ("Reference", [("addons", "Add-ons"), ("troubleshooting", "Troubleshooting"), ("faq", "FAQ"),
                   ("releases", "Release notes")]),
]
ORDER = [(slug, label, group) for group, items in NAV for slug, label in items]
ICON = ("data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'>"
        "<text y='.9em' font-size='90'>%F0%9F%93%8A</text></svg>")
HEADER = (HERE / "header.html").read_text(encoding="utf-8")


def load(slug):
    head, body = (HERE / "pages" / f"{slug}.md").read_text(encoding="utf-8").split("\n\n", 1)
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


def sidebar(active):
    out = []
    for group, items in NAV:
        is_open = any(s == active for s, _ in items)
        links = "".join(f'<a href="{href(s)}"{" class=on aria-current=page" if s == active else ""}>{label}</a>'
                        for s, label in items)
        out.append(f'<details{" open" if is_open else ""}><summary>{group}</summary>{links}</details>')
    return "\n".join(out)


def page(i, slug, group, title, desc, body, toc):
    prev = ORDER[i - 1] if i else None
    nxt = ORDER[i + 1] if i + 1 < len(ORDER) else None
    pager = "".join(f'<a class="{cls}" href="{href(p[0])}"><small>{word}</small>{p[1]}</a>' if p else "<span></span>"
                    for cls, word, p in (("pv", "Previous", prev), ("nx", "Next", nxt)))
    contents = "".join(f'<a href="#{t["id"]}">{t["name"]}</a>' for t in toc)
    aside = f'<nav class="toc" aria-label="On this page"><b>On this page</b>{contents}</nav>' if len(toc) > 1 else "<div></div>"
    url = "https://dbpulsehub.com/docs/" + ("" if slug == "index" else f"{slug}.html")
    e = lambda s: html.escape(s, quote=True)  # noqa: E731
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{e(title)} | DB Pulse Hub docs</title>
<meta name="description" content="{e(desc)}">
<link rel="canonical" href="{url}">
<meta property="og:title" content="{e(title)} | DB Pulse Hub docs">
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
<input id="q" type="search" placeholder="Search the docs" aria-label="Search the docs" autocomplete="off">
<div id="hits" hidden></div>
<button id="menu" type="button" aria-expanded="false">Browse the docs</button>
<nav id="tree" aria-label="Documentation">
{sidebar(slug)}
</nav>
</aside>
<main class="doc">
<div class="bc"><a href="./">Docs</a> / {group}</div>
<h1>{e(title)}</h1>
{body}
<nav class="pager" aria-label="Pages">{pager}</nav>
</main>
{aside}
</div>
<footer><div class="wrap">&copy; <span id="yr">{date.today().year}</span> DB Pulse Hub &middot; <a href="/">dbpulsehub.com</a> &middot; <a href="mailto:hello@dbpulsehub.com">hello@dbpulsehub.com</a></div></footer>
<script src="docs.js?v=2" defer></script>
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


def sitemap():
    path = SITE / "sitemap.xml"
    text = re.sub(r"\s*<url>\s*<loc>https://dbpulsehub\.com/docs/.*?</url>", "", path.read_text(encoding="utf-8"), flags=re.S)
    rows = "".join(f"\n  <url>\n    <loc>https://dbpulsehub.com/docs/{'' if s == 'index' else s + '.html'}</loc>\n"
                   f"    <lastmod>{date.today()}</lastmod>\n  </url>" for s, _, _ in ORDER)
    path.write_text(text.replace("\n</urlset>", rows + "\n</urlset>"), encoding="utf-8", newline="\n")


def main():
    files = {p.stem for p in (HERE / "pages").glob("*.md")}
    if files != {s for s, _, _ in ORDER}:
        sys.exit(f"NAV and pages/ differ: {files ^ {s for s, _, _ in ORDER}}")
    built, index = {}, []
    for i, (slug, _, group) in enumerate(ORDER):
        title, desc, src = load(slug)
        body, toc = render(src)
        built[f"{slug}.html"] = page(i, slug, group, title, desc, body, toc)
        text = html.unescape(re.sub(r"<[^>]+>", " ", re.sub(r"<pre>.*?</pre>", " ", body, flags=re.S)))
        index.append({"u": href(slug), "t": title, "g": group, "h": [[t["id"], html.unescape(t["name"])] for t in toc],
                      "x": re.sub(r"\s+", " ", text).strip()})
    bad = check(built)
    if bad:
        sys.exit("Broken links:\n  " + "\n  ".join(bad))
    for name, text in built.items():
        (OUT / name).write_text(text, encoding="utf-8", newline="\n")
    (OUT / "search.json").write_text(json.dumps(index, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    sitemap()
    print(f"{len(built)} pages built, all links resolve")


if __name__ == "__main__":
    main()

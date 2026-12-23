# Documentation source

The pages in `../docs/` are generated from here. Edit the Markdown in `pages/`, then rebuild:

    py -m pip install markdown
    py build.py

- `pages/*.md`: one file per page. The first two lines are the title and the description for search engines.
- `NAV` in `build.py`: the sidebar and the page order. A new page must be added there.
- `scripts/`: the monitoring-user scripts, Compose file and Nginx config that pages show with `{{script:file:language}}`.
  Copy new versions from the product when they change.
- `../docs/img/`: screenshots of the product's demo mode.

`build.py` also updates the docs entries in `../sitemap.xml`, and stops if a link or anchor is broken.

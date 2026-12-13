# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Website for Beboerforeningen Østermarken (a residents' association in Odder). It is a Hugo static site with **all content in Danish**. Keep new text in Danish and match the existing tone: informal notices from the board ("bestyrelsen") to members.

## Commands

```sh
hugo server -D          # local preview with drafts, at http://localhost:1313
hugo --gc --minify      # production build into public/ (same as CI)
hugo new artikler/<slug>.md   # new article from archetypes/default.md (draft = true)
```

- There are no tests or linters. The check is a build that succeeds.
- Building needs **Dart Sass** (`sass`) on PATH, because Ananke compiles its CSS through `css.Sass`. Without it the build fails with "Dart Sass not found".
- CI pins Hugo extended **0.150.0**, Dart Sass 1.92.1 and Go 1.25.1. Newer local Hugo versions print deprecation warnings from the theme. These are harmless.
- The theme and plugins are Hugo Modules (see `go.mod`), not git submodules. The `themes/` directory is empty. Use `hugo mod get -u` to update them.

## Deployment

Every push to `main` runs `.github/workflows/hugo.yaml`, which builds the site and deploys it to GitHub Pages. Committing to `main` publishes to the live site. `public/` and `resources/_gen/` are gitignored, so never commit them.

## Structure and conventions

- **Theme:** Ananke v2 (`github.com/theNewDynamic/gohugo-theme-ananke/v2`). Overrides live in `layouts/`:
  - `partials/head-additions.html` adds favicons and the custom CSS in `static/css/`.
  - `robots.txt` allows indexing only when `HUGO_ENV=production`.
- **Other modules:**
  - `hugo-cloak-email` provides `{{< cloakemail "addr" >}}`. Use it for every email address in content.
  - `hugo-admonitions` provides GitHub-style callouts (`> [!NOTE]`, etc.).
- **Menu:** `sectionPagesMenu = 'main'` plus `menus: 'main'` in front matter build the top navigation. The top-level pages are `about/`, `arkiv.md`, `vedtægter.md`, `beredskabsplan2025.md` and the `artikler/` section, titled "Nyt fra bestyrelsen".
- **Articles** (`content/artikler/`) use TOML front matter (`+++`) with `date`, `draft`, `title` and `featured_image`. `featured_image` is a path relative to `static/`, for example `artikler/foo.png`, and the image file goes in `static/artikler/`. An article with attachments can be a page bundle instead (`artikler/<slug>/index.md` with PDFs next to it, linked relatively). `generalforsamling-2026/` is an example.
- `private: true` in front matter is an Ananke param that keeps a page out of search indexing.
- Link between pages with `{{< relref "file.md" >}}`.
- **Custom shortcodes** (`layouts/_shortcodes/`):
  - `list-files dir="…" regexp="…"` lists files under `static/<dir>`. The archive page uses it, so adding a PDF to `static/arkiv/referater/` or `static/arkiv/regnskaber/` makes it appear on the page with no other change. Follow the existing filename patterns (`Generalforsamling_YYYY.DD.MM.pdf`, `Regnskab_YYYY-YY.pdf`), because the list is sorted by name.
  - `table` wraps a markdown table with CSS classes and a caption.
- Bylaws PDFs are in `static/vedtægter/`, and `content/vedtægter.md` links to them.
- Filenames often contain Danish characters (æ, ø, å). Keep them as they are. CI sets `core.quotepath false` to handle them.

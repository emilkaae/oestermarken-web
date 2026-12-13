# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Website for Beboerforeningen Østermarken (a residents' association in Odder). It is a Hugo static site with **all content in Danish**. Keep new text in Danish and match the existing tone: informal notices from the board ("bestyrelsen") to members.

## Commands

**Always build and test the site in the Docker environment**, not on the host. Docker pins the same Hugo, Dart Sass and Go versions as CI, so a passing local build means CI will pass too.

```sh
docker compose up dev                 # live preview with drafts at http://localhost:1313
docker compose run --rm build         # production build into public/ (same as CI)
```

- Do not install or rely on a host Hugo or Dart Sass for building. Those are only for quick experiments.
- The build is the only check. There are no tests or linters, so a build with no `ERROR` and no new `WARN` lines is a pass.
- Create a new article with `hugo new artikler/<slug>.md` on the host, which only writes the file from `archetypes/default.md` (`draft = true`).
- The Docker setup is defined in `Dockerfile`, `docker-compose.yml` and `.dockerignore`. The Hugo and Dart Sass versions are `ARG`s in the Dockerfile, and CI reads the same pins in `.github/workflows/hugo.yaml`. Update both when bumping a version.
- Hugo Modules (theme and plugins, see `go.mod`) are fetched into the `hugo-cache` Docker volume. Run `hugo mod tidy` or `hugo mod get -u <module>` in the container when changing module versions.
- Known warnings that remain: Dart Sass deprecations from `hugo-admonitions` (third-party `_admonitions.scss`). They don't affect the output.

## Deployment

Every push to `main` runs `.github/workflows/hugo.yaml`, which builds the site and deploys it to GitHub Pages. Committing to `main` publishes to the live site. `public/` and `resources/_gen/` are gitignored, so never commit them.

## Structure and conventions

- **Theme:** Ananke v2 (`github.com/gohugo-ananke/ananke/v2`, requires Hugo 0.160+). It was previously published as `github.com/theNewDynamic/gohugo-theme-ananke/v2`. The `themes/` directory is empty because the theme is a Hugo Module.
- **Local template overrides** (`layouts/`, each copied from Ananke with one change, so re-copy them when upgrading Ananke):
  - `baseof.html`: `.Params.Title` → `.Title` (Hugo deprecation).
  - `_partials/hooks/header/description.html`: `.page.Params.description` → `.page.Description` (Hugo deprecation).
- `partials/head-additions.html` is a site hook, not an override. It adds favicons and the custom CSS in `static/css/`.
- **Robots and indexing:** Ananke sets `noindex, nofollow` on non-production builds (`hugo.IsProduction`) and on pages with `private: true`. There is no `robots.txt`, so production allows crawling. Don't reintroduce a `robots.txt` template with `HUGO_ENV`, which Hugo doesn't set.
- **Other modules:**
  - `hugo-cloak-email` provides `{{< cloakemail "addr" >}}`. Use it for every email address in content.
  - `hugo-admonitions` provides GitHub-style callouts (`> [!NOTE]`, etc.).
- **Locale:** `locale = 'da-DK'` in `hugo.toml`. Hugo 0.158+ replaced `languageCode` with `locale`.
- **Menu:** `sectionPagesMenu = 'main'` plus `menus: 'main'` in front matter build the top navigation. The top-level pages are `about/`, `arkiv.md`, `vedtægter.md`, `beredskabsplan2025.md` and the `artikler/` section, titled "Nyt fra bestyrelsen".
- **Articles** (`content/artikler/`) use TOML front matter (`+++`) with `date`, `draft`, `title` and `featured_image`. `featured_image` is a path relative to `static/`, for example `artikler/foo.png`, and the image file goes in `static/artikler/`. An article with attachments can be a page bundle instead (`artikler/<slug>/index.md` with PDFs next to it, linked relatively). `generalforsamling-2026/` is an example.
- Use `private = true` in front matter for pages that shouldn't be indexed, such as the board's internal pages and the general meeting notice.
- Link between pages with `{{< relref "file.md" >}}`.
- **Custom shortcodes** (`layouts/_shortcodes/`):
  - `list-files dir="…" regexp="…"` lists files under `static/<dir>`. The archive page uses it, so adding a PDF to `static/arkiv/referater/` or `static/arkiv/regnskaber/` makes it appear on the page with no other change. Follow the existing filename patterns (`Generalforsamling_YYYY.DD.MM.pdf`, `Regnskab_YYYY-YY.pdf`), because the list is sorted by name.
  - `table` wraps a markdown table with CSS classes and a caption.
- Bylaws PDFs are in `static/vedtægter/`, and `content/vedtægter.md` links to them.
- Filenames often contain Danish characters (æ, ø, å). Keep them as they are. CI sets `core.quotepath false` to handle them.

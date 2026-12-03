# BAM website – notes for Claude Code

Website for Börsgruppen Asset Management (BAM), the student-run investment fund at Linköping University.
Audience: partners/sponsors, employers/banks, and students. **English only.**

## How the site works

- Plain static site, **no build step, no framework, no npm**. Open `index.html` through a local server
  (`python3 -m http.server 8000`) and visit http://localhost:8000. Hosted on GitHub Pages.
- `index.html` holds all markup, CSS and the rendering script. Each page is a `<section data-view="...">`
  and the tabs use hash routing: `#home #about #analyses #portfolio #team #international #join`
  (tab labels: Home, About, Analyses, Portfolio, Organisation, International, Get involved – "Get involved" is last, far right, styled like the other tabs). Above ~1160px the tabs sit on the same row as the logo (below that, on their own row). At ≤700px the tabs fold into a menu button (hamburger) that closes on navigation.
  Partners are a section at the bottom of About (same `data-view="about"`); `#partners` still works and scrolls there.
  `#international` is BAM International, the one-semester programme for exchange students.
  A report opens in a full-screen viewer at `#a-<file>`. On desktop (>900px) the PDF fills the left and the summary is a navy panel on the right; on phones and narrow windows the summary sits on top. The summary shows sector · market, company, "Published" date, analysts,
  page count, an "Investment thesis" box from `thesis`, and buttons Read the pitch ↓ (stacked layout only) / Open in new tab / Download PDF. The
  `reports/<file>.pdf` reader has (no thumbnail pane; when stacked, a framed box max 960px wide, about 72% of the screen height) (touch devices get the cover linking to the PDF instead, and no "Read the pitch" button,
  since phones can't show a PDF inside a page). Empty thesis/sector/date hide their parts; reports with `last: true` show no date. The `pages/` images are no longer used by the site.
- **All content lives in `data/`** and is loaded with `fetch` at start-up (so the site must be served over http, not opened as a file).
  Edit the data files, not the script in `index.html`. Non-technical editors use **Pages CMS** (app.pagescms.org), configured by `.pages.yml`.
  - `data/content.json` – every static text on every page (headings, paragraphs, buttons, footer), grouped by page, plus `site`
    (general and partnerships email, LinkedIn/Börsgruppen/Nordnet links). In texts, `{email}` / `{partnerEmail}` insert those addresses,
    email addresses are auto-linked and `\n` becomes a line break.
  - `data/team.json` – `people`, in display order: group (`ceo` / `leadership` / `senior` / `junior`), name, role, programme, photo path
  - `data/analyses.json` – `reports`: company, analysts, date (publication date, shown in the viewer), sector, market, thesis, pdf and cover paths, page count,
    `file` (slug used in `#a-<file>`; falls back to a slug of the company name), `last`
  - `data/partners.json` – `partners`: name, logo path, `ratio` (optional, measured from the image if empty), `main: true` for the main sponsor
  - `data/portfolio.json` – holdings, benchmark name and `sample` (shows the "Sample data" label);
    `data/portfolio-series.csv` – daily rows `date,portfolio,benchmark`; with fewer than two rows the chart uses generated placeholder data
- How texts are wired: an element with `data-c="page.key"` gets its text from content.json; a container with `data-list="page.key"`
  is rebuilt with one copy of its existing child markup per list item, filling elements marked `data-f="title"` / `data-f="text"`;
  `data-href`, `data-mail` and `data-ph` set links, mailto addresses and placeholders. The HTML keeps the same text as a fallback.
  **When adding text to a page:** tag it, add the key to content.json, then run `python3 tools/build_cms_config.py` to regenerate `.pages.yml`.
- Asset paths in the JSON files are full paths (`img/team/x.jpg`); a bare file name is also accepted and gets the default folder.
- The home hero is centred and compact: a small line "Since 2017 · N active members" (N counted from `data/team.json`),
  a light-weight (300) h1 "Learn to invest by investing." with a small muted line "The student investment fund at Linköping University" (second line muted), no paragraph,
  and two buttons: Get involved (primary) and Read our analyses.
- Home below the hero: audience cards, How BAM works (4 steps), BAM International banner, partners, Join/Partner cards.
  (Latest analyses and Leadership sections were tried and removed at the team's request.)
- Footer: About BAM (logo, short text, LinkedIn/Börsgruppen/email icons), Explore links, Contact BAM, and a bottom bar
  with © year (set by script), reg. no. and the not-investment-advice note.

## Assets

- `img/team/<slug>.jpg` – portraits, 4:5, 600×750 JPG. Slug = name in lowercase ASCII with hyphens (`Carl Röjvall` → `carl-rojvall`).
- `img/analyses/<file>.jpg` – report cover (page 1), `reports/<file>.pdf` – the PDF. (`pages/` holds old page images, unused and kept out of git.)
- `img/partners/*.svg` – partner logos (SVG preferred). Set `ratio` (width/height from the SVG viewBox) in `data/partners.json`, or leave it empty.
- To add a report: upload the PDF and cover in Pages CMS, or run `tools/add_analysis.sh path/to/report.pdf <file-slug>`, which copies the PDF,
  renders the cover (poppler if installed, otherwise macOS `sips`) and prints a JSON entry for `data/analyses.json`.

## Design rules (agreed with the team – keep them)

- Font: **Bahnschrift** for everything except the logo (Barlow from Google Fonts as web fallback).
  Exception: the logo wordmark (BÖRSGRUPPEN / ASSET MANAGEMENT) is EB Garamond 400 (Google Fonts), matching the serif BAM
  under the griffin – no bold. Line boxes are trimmed to Garamond cap height (.657em) in the `.brand-t` CSS.
- Colours: navy `#132a48` and white only. **No red accent.** Light and dark mode via `light-dark()`.
- Logo in header and footer is a lockup: emblem (griffin `img/mark-white.png` with the serif BAM `img/bam-word-white.png`
  to its right, in the same proportions as the official logo `img/logo-navy.png`) | **BÖRSGRUPPEN** over spaced-out
  ASSET MANAGEMENT (`.brand`). The griffin is exactly as tall as the two text lines (top = top of the dots on Ö in
  BÖRSGRUPPEN, feet = baseline of ASSET MANAGEMENT); sizes via `--b --a --g`, smaller in the footer and at ≤420px
  so the menu button stays on the same row.
  A small script sets BÖRSGRUPPEN's letter-spacing so both lines are exactly the same width.
- Soft, not boxy: rounded cards (`--r`), buttons/tabs only slightly rounded (6px), navy gradients (`--grad-navy`) on page
  headers and the home hero (footer stays solid navy). The team photo fades up into the hero, with a hard bottom edge;
  subtle card gradients (`--grad-card`). Gradients stay within navy shades and white.
- Motion: content blocks fade/rise in on scroll (`.rv`, tagged by the script at the end of `index.html` – add new block
  selectors to its `SEL` list), page titles slide in on tab change. Everything is off with `prefers-reduced-motion`.
- Keep the analyses register simple: search box (company + analyst), cards with cover image, company name and analysts, 6 per page, newest first. No sector filters.
- Partner tiles show only the logo. Main sponsor (Länsförsäkringar Östgöta) is shown large above the others.
- Every page header (`.pagehead`) has the same height so the navy edge doesn't jump between tabs: one-line h1,
  intro of about 110 characters at most, nothing else inside. Put badges in `.ph-row` next to the h1.
- Team page: CEO alone on top, then leadership, senior and junior analysts in a centred grid.
- Every hoverable control has a visible hover state; the active tab is a white filled tab.
- Check changes on a phone width (390 px and 360 px) as well as desktop. The 7 tabs must fit on one line above 700px
  (phones use the menu button). Avoid an 8th tab; fold a new page into an existing one instead.

## Open items

- Securitas date (2026-12-25) is a typo on the report itself; it is pinned last with `last: true` in `data/analyses.json`.
  Arla Plast date (2025-01-12) may also be a typo – confirm with the analysts.
- BAM International page text is placeholder – to be revised with the whole group.
- Footer partnerships email `bam.external@borsgruppen.se` is a placeholder – create it or replace it with a real address.
- Join page "What we value" and "Your first semester" texts are placeholder – to be revised with the group.
- Portfolio page uses placeholder data. "Why partner" text on the Partners page is sample text.
- Four portraits (Erik Johnsson, Marc Perman, Ida Bergqvist, Gustaf Scharin) came from the old site in low resolution.

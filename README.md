# BAM – Börsgruppen Asset Management website

Static website (HTML, CSS, JavaScript). No build step, no framework.
All text and lists are stored in `data/`, so content can be changed without touching the code.

## Change content

### The easy way: Pages CMS (no code)

1. Go to <https://app.pagescms.org> and sign in with the GitHub account that has access to this repository.
2. Open the repository. The menu on the left has:
   - **Page texts** – every heading, paragraph and button on every page, grouped by page
   - **Organisation (people)** – names, roles, programmes and photos, in display order
   - **Analyses** – add a report: company, analysts, date, upload the PDF and the front-page image
   - **Partners** – logos, order, main sponsor
   - **Portfolio** – holdings, benchmark name, "Sample data" label
3. Edit and press **Save**. The site updates about a minute later.

In texts, write `{email}` to show the general email address (set once under *Email addresses and links*).
Email addresses become links automatically and a new line starts a new line on the page.

### Editing the files directly

Open a file on github.com, click the pencil, edit, then **Commit changes**.

| What | File |
|---|---|
| Every text on the site | `data/content.json` |
| Team members, roles, programmes, photos | `data/team.json` |
| Analyses (register and report viewer) | `data/analyses.json` |
| Partners and main sponsor | `data/partners.json` |
| Portfolio holdings and benchmark | `data/portfolio.json` |
| Portfolio chart: one row per day, `date,portfolio,benchmark` | `data/portfolio-series.csv` |

JSON needs straight double quotes around every text and a comma between items. If the site goes blank after an edit,
the JSON is probably broken: paste it into <https://jsonlint.com> to find the error.

Add a new report from the command line: `tools/add_analysis.sh report.pdf company-name`, then add the printed entry to `data/analyses.json`.

## Run locally

```bash
python3 -m http.server 8000
```

Open http://localhost:8000 (opening `index.html` directly doesn't work: the browser blocks loading the data files).

## Publish

1. Create a GitHub repository (ideally under a BAM organisation so several board members can have access) and push this folder.
2. Settings → Pages → Deploy from branch → `main`, folder `/`.
3. Custom domain (e.g. `bam.borsgruppen.se`): add it under Settings → Pages and create a CNAME record pointing to `<organisation>.github.io` with whoever manages the domain.

## For developers

- New text on a page: give the element `data-c="page.key"`, add the key to `data/content.json`, then run
  `python3 tools/build_cms_config.py` to update the CMS form (`.pages.yml`).
- Lists (cards, steps, rules): the container has `data-list="page.key"`, each item's fields `data-f="title"` / `data-f="text"`.
  The page builds one item per entry in the JSON list, copying the existing markup.
- More notes on design rules in `CLAUDE.md`.

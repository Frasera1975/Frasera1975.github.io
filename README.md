# Fraser Aitken: personal website

Built with [Quarto](https://quarto.org) and published to GitHub Pages by GitHub Actions. Every push to `main` rebuilds and redeploys the site, which takes about two minutes. This needs Settings → Pages → Source set to **GitHub Actions** (not "Deploy from a branch").

All text is in Markdown (`.qmd` files). You can edit them directly on github.com: open the file, click the pencil icon, edit, and commit. No software needed.

| Page         | File                |
|--------------|---------------------|
| About        | `index.qmd`         |
| Research     | `research.qmd`      |
| Publications | `publications.qmd` (list comes from `publications.bib`) |
| CV           | `cv.qmd`            |

## Add a paper

1. Get the BibTeX for the paper, from Google Scholar ("Cite", then "BibTeX") or with `curl -LH "Accept: application/x-bibtex" https://doi.org/<DOI>`.
2. Paste it into `publications.bib`. Give it a short key you'll recognise, e.g. `aitken2027touch`.
3. Commit. It appears on the Publications page, sorted by year, with your name in bold and a DOI link.
4. Optional: to show it as a key paper on the Research page, add its key to the `keys="..."` list under the right theme in `research.qmd`.

## Add a news item

News isn't set up yet. When you want it, the plan is a `news/` folder with one short Markdown file per item, listed automatically on a News page.

## Update the CV

1. Export your CV as a PDF and name it `cv.pdf`.
2. Upload it to the `files/` folder (on github.com: Add file → Upload files), replacing the old one.
3. If you changed an appointment, also update the short summary in `cv.qmd`.

## Add a photo, email or profile links

- Photo: the About page shows a placeholder (`images/avatar.svg`). To use a photo, upload it to `images/` and change the `image:` line in `index.qmd` to point to it.
- Email, ORCID, Google Scholar: fill in the commented-out entries under `links:` in `index.qmd` and remove the `#`s.

## A formatting tip

In a bulleted list, a line that starts with a year and a full stop (`- 2025. Title`) is read as a numbered list. Write it as `- 2025\. Title` instead, as in `cv.qmd`.

## Preview locally (optional)

Install Quarto, then run `quarto preview` in this folder.

## How publications are generated

`_extensions/pubs/pubs.lua` reads `publications.bib` and builds the lists. The name to highlight is set by `highlight-author` in `_quarto.yml`.

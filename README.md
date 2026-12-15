# stadt-geschichte-basel.github.io

This repository holds the source of the documentation platform of Stadt.Geschichte.Basel. The platform documents the work of the team for research data management (RDM) and public history. The pages are in German.

- Live site: <https://dokumentation.stadtgeschichtebasel.ch/>
- Product pages: <https://dokumentation.stadtgeschichtebasel.ch/products/products.html>
- Zenodo community: <https://zenodo.org/communities/stadt-geschichte-basel/>

## Purpose and status

Stadt.Geschichte.Basel is a research project on the history of Basel. The project ran until 31 December 2026. This platform is the entry point to its digital legacy.

- Since 31 December 2026, nobody maintains this repository. The team gives no support.
- The repository is archived and read-only on GitHub.
- The final release has its DOI on the Zenodo record that the GitHub release links. This file states no version and no DOI.
- The [long-term preservation strategy](https://dokumentation.stadtgeschichtebasel.ch/products/interna/langzeitarchivierung/) states where each part of the legacy is stored and how to cite it. It started as a plan in December 2025 and describes the completed state since December 2026.

<!-- Release owner: before the final tag, add the Concept DOI, the version and the release date to CITATION.cff (doi, version, date-released) and to the table in section 3.1 of the long-term preservation page. Zenodo copies the files at the tag, so update them before you tag. -->

## Archive contents

This repository contains the source of the site:

- Pages for products in `products/`: publications, data stories, teaching material, software, research data, talks and posters, community building and internal guidelines.
- Pages for nine volumes and 79 chapters of the open-access edition in `volumes/`.
- PDF files of talks, posters and reports in `assets/files/`.
- The Quarto theme `sgb-theme` in `_extensions/`.
- The R environment (`renv.lock`) and the build workflow (`.github/workflows/`).

This repository does not contain the rendered site, the research data, the software repositories or the books. The [long-term preservation page](https://dokumentation.stadtgeschichtebasel.ch/products/interna/langzeitarchivierung/) names where each one is stored: DaSCH, Zenodo, Software Heritage, emono, Hypotheses and the Swiss web archive (e-Helvetica).

## Repository structure

The layout follows the [Advanced Structure for Data Analysis](https://book.the-turing-way.org/project-design/pd-overview/project-repo/project-repo-advanced/) of _The Turing Way_, with Quarto additions.

```text
_quarto.yml          Quarto site configuration
*.qmd                Top-level pages: index, about, team
products/            Product pages by domain, plus products.qmd (overview)
volumes/             Generated pages for 9 volumes and 79 chapters
assets/              files/ (PDFs), img/ (images), js/ (one script)
_extensions/         Vendored Quarto extension sgb-theme v1.0.0, with fonts
scripts/             generate_volumes.py (regenerates volumes/)
tests/               pytest tests for the script
docs/                sample-index.qmd (page template) and example files
renv.lock, renv/     R package versions (R 4.4.3)
package.json         Node.js tools: Prettier, husky, commitizen, git-cliff
.github/             CI workflow, issue and pull request templates
.devcontainer/       Dev container definition
styles.css           Site styles
```

Other files: `CITATION.cff`, `LICENSE-AGPL.md`, `LICENSE-CCBY.md`, `CODE_OF_CONDUCT.md`, `CONTRIBUTING.md`, `SECURITY.md`, `ACCESSIBILITY.md`, `AGENTS.md` and `CHANGELOG.md`.

The build creates `_site/` (rendered site), `_freeze/` and `.quarto/`. Git does not track them.

## Installation and rendering

Rendering needs Quarto and R. Node.js and Python are optional.

| Tool    | Version used                                             | Needed for                                         |
| ------- | -------------------------------------------------------- | -------------------------------------------------- |
| Quarto  | 1.11.9 (last successful CI deploy, 9 December 2026)      | Rendering the site                                 |
| R       | 4.4.3 (`renv.lock`)                                      | One page: `products/interna/farbkonzept/index.qmd` |
| Node.js | 22 (CI)                                                  | Prettier format check only                         |
| Python  | 3.13 (`.python-version`); the script needs 3.12 or later | Regenerating `volumes/` only                       |

CI pins Quarto 1.11.9, R 4.4.3 and jampack 0.35.0. These versions built the site that is online.

1. Clone the repository.

   ```bash
   git clone https://github.com/Stadt-Geschichte-Basel/stadt-geschichte-basel.github.io.git
   cd stadt-geschichte-basel.github.io
   ```

2. Restore the R packages. Use R 4.4.3. Do not use R 4.6: `renv::restore()` fails there when it builds the package Matrix 1.7-2. CI restored the lockfile on R 4.4.3 without a package cache on 15 December 2026 (run 49566656186), and the render passed. A restore on a laptop with R 4.4 is not verified.

   ```bash
   Rscript -e 'install.packages("renv"); renv::restore()'
   ```

3. Render the site into `_site/`. The command `quarto render --to sgb-theme-html` gives the same site, because `_quarto.yml` declares only this format.

   ```bash
   quarto render
   ```

   Expected result: the message `Output created: _site/index.html`, 194 HTML files and about 365 MB. Most of the size is the PDF files in `assets/files/`. A render takes about 70 seconds on a laptop with the R packages installed. A render in CI takes about 3 minutes.

   Quarto creates `_freeze/` during the first render. If `_freeze/` holds the frozen result of `products/interna/farbkonzept/index.qmd` (the only page with R code), a full render needs no R packages. Git does not track `_freeze/`.

To preview the site with live reload, run `quarto preview`. The command `uv run quarto preview` also works, but `uv` is not needed.

### Check formatting (optional)

```bash
npm ci
npm run check
```

The command `npm ci` installs Prettier and husky. Rendering does not need them.

### Regenerate the volume pages (optional)

The script `scripts/generate_volumes.py` overwrites `volumes/`. It needs network access.

```bash
uv run scripts/generate_volumes.py
```

The repository has no `pyproject.toml` and no `uv.lock`. Do not run `uv sync`. The script header lists the dependencies, with lower bounds only: httpx, beautifulsoup4, lxml and pyyaml. Without `uv`, install them with `pip` and run `python3 scripts/generate_volumes.py`.

A rebuild on 15 December 2026 changed 69 of 89 files, because GitHub, DataCite and emono changed after the last run. Review the diff before you keep it. One DataCite record (`sgb-04.02-998032`) has swapped name parts and creates a wrong duplicate author.

Run the three offline tests with this command. Expected result: `3 passed`.

```bash
uv run --with pytest --with httpx --with beautifulsoup4 --with lxml --with pyyaml python -m pytest tests
```

### Serve a preserved HTML copy

Use any static web server. Serve the copy at the root of a host. The site works at a domain root. At a sub-path, pages, search and listings work, but 51 pages have links that start with `/` (for example `/assets/files/x.pdf`), and these links break.

```bash
python3 -m http.server 8000 --directory _site
```

Open <http://localhost:8000/>. Do not open the files from `file://`: Chrome blocks `quarto.js`, and the search is not verified there.

## Required external services

| When                    | Service                                                                               | Use                                        |
| ----------------------- | ------------------------------------------------------------------------------------- | ------------------------------------------ |
| Build                   | Posit Package Manager (`packagemanager.posit.co/cran/latest`)                         | R packages for `renv::restore()`           |
| Regeneration (optional) | DataCite API, GitHub raw files of `sgb-minimal-html`, emono.unibas.ch                 | `scripts/generate_volumes.py`              |
| CI only                 | GitHub Actions, GitHub Pages, npm registry (jampack 0.35.0 through `npx`)             | Build, optimisation and deploy             |
| View                    | Google Fonts (every page, through the Bootstrap CSS of the theme)                     | Font Source Sans Pro                       |
| View                    | MathJax and polyfill from jsDelivr and Cloudflare (12 pages, no formulas)             | Scripts that Quarto adds                   |
| View                    | YouTube (two talk pages), Spotify (podcast page)                                      | Embedded media                             |
| View                    | DOI resolvers, Zenodo, DaSCH, emono, Hypotheses, the portal and the research platform | Links to resources outside this repository |

Rendering needs no other remote data. The R page reads local CSV files, and the theme is vendored. The site has no analytics.

Practical alternatives for the services at view time:

- Google Fonts: the theme loads the font with an `@import`. Block the request, and the browser uses a fallback font. The theme is a vendored extension and was not changed.
- MathJax and polyfill: the 12 pages contain no formulas. Set `html-math-method: plain` in `_quarto.yml` to remove both scripts. This change is not tested on all pages.
- YouTube and Spotify: use a plain link to the original instead of the embed.
- Regeneration of `volumes/`: the committed pages are the result of the last run. Rendering does not need the services.

## Citation

Cite the documentation corpus with `CITATION.cff`. GitHub shows it under "Cite this repository".

- The DOI of the corpus is on the Zenodo record of the final release. The GitHub release links it.
- Cite each software product with its own Concept DOI. Product pages state the DOIs where they exist.
- Each product page has its own citation block at the end.

## Licenses

| Part                                                                | License                                  | Details                                                            |
| ------------------------------------------------------------------- | ---------------------------------------- | ------------------------------------------------------------------ |
| Quarto implementation: configuration, scripts, styles, workflow     | AGPL-3.0                                 | [LICENSE-AGPL.md](LICENSE-AGPL.md)                                 |
| Project content and data: text, tables and figures of the project   | CC BY 4.0                                | [LICENSE-CCBY.md](LICENSE-CCBY.md)                                 |
| Extension `sgb-theme` in `_extensions/`                             | AGPL-3.0-or-later                        | [DOI record](https://doi.org/10.5281/zenodo.24786116)              |
| Chapter texts in `volumes/`                                         | CC BY-NC 4.0                             | The `license` field of each page. Publisher and authors set it.    |
| Product pages with a `license` field                                | License of the DOI record of the product | Values differ: CC BY 4.0, CC BY-SA 4.0, CC BY-NC-ND 4.0, MIT, AGPL |
| Third-party material: some files in `assets/files/`, embedded media | The terms of the rights holders          | Check each file and each embed before reuse.                       |
| Euclid Circular B web fonts                                         | Outside these licenses: see below        | `_extensions/Stadt-Geschichte-Basel/sgb-theme/assets/fonts/`       |

The `license` field of a product page repeats the license of the DOI record. That license governs the deposited resource, for example a handbook, a data story or a software release.

The project holds a license for the Euclid Circular B web fonts. The fonts stay in project artefacts, including archives. The code license and the content license do not cover them. Reusers need their own license.

## Accessibility

The project targets WCAG 2.2 level AA. [ACCESSIBILITY.md](ACCESSIBILITY.md) gives the reference text. The [accessibility statement](https://dokumentation.stadtgeschichtebasel.ch/products/interna/barrierefreiheit/) of the site describes the accessibility status of the site.

## Known limitations

- `_quarto.yml` sets `freeze: true`, but `_freeze/` is not committed. A clean build runs the R code and needs the R packages.
- The page field `date-modified: last-modified` shows the build date, not the date of the last edit.
- jampack is an optional optimisation that CI runs. It was not run locally.
- Product pages describe the state at their date. Later changes, for example the move of the research data to DaSCH, appear on the [long-term preservation page](https://dokumentation.stadtgeschichtebasel.ch/products/interna/langzeitarchivierung/).
- External links, embeds and archives can change or disappear. Prefer DOIs.

## Contact and responsibility

Write to info@stadtgeschichtebasel.ch. The address is expected to stay reachable until the end of 2031. The project gives no support and does not promise an answer. The repository accepts no contributions. See [CONTRIBUTING.md](CONTRIBUTING.md) for forks and [SECURITY.md](SECURITY.md) for security concerns.

## Authors and acknowledgment

- **Stadt.Geschichte.Basel** - [Stadt-Geschichte-Basel](https://github.com/Stadt-Geschichte-Basel)
- **Moritz Mähr** - [maehr](https://github.com/maehr), head of digital until the end of 2025
- **Moritz Twente** - [mtwente](https://github.com/mtwente), data steward until October 2025

The [team page](https://dokumentation.stadtgeschichtebasel.ch/team.html) lists all team members and their roles. See also the list of [contributors](https://github.com/Stadt-Geschichte-Basel/stadt-geschichte-basel.github.io/graphs/contributors) of this repository.

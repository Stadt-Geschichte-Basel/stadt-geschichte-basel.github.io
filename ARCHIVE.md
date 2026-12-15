# Archive and rebuild guide

This guide explains the archives of the documentation platform.
It shows how to read, serve and rebuild the site without the live services.
The official end date of the project is 31 December 2026. Nobody maintains the site after that date.

## Contents

- [The two archives](#the-two-archives)
- [Create the data archive](#create-the-data-archive)
- [Serve a preserved copy](#serve-a-preserved-copy)
- [Rebuild from the source archive](#rebuild-from-the-source-archive)
- [External services](#external-services)
- [Final rebuild](#final-rebuild)
- [What was tested](#what-was-tested)

## The two archives

The final release has two archives.
They hold different things.

| Archive        | File                                                     | Where it lives                       | Content                                                                       |
| -------------- | -------------------------------------------------------- | ------------------------------------ | ----------------------------------------------------------------------------- |
| Source archive | The Git tag and its source zip                           | GitHub release and Zenodo (own DOI)  | The files of this repository                                                  |
| Data archive   | `sgb-documentation-archive.tar.gz` and its checksum file | Release asset of the same GitHub tag | The rendered site, the frozen R output, a checksum file and a provenance file |

The Git tag and its source zip stay source-only.
Zenodo archives only the source zip of a GitHub release.
Zenodo does not archive release assets.
Thus the data archive has no DOI of its own.
Open decision: deposit the data archive on Zenodo as a second record, and link both records.

### Source archive

The source archive contains these files:

- The Quarto sources: `_quarto.yml`, `*.qmd`, `products/`, `styles.css`.
- The generated volume pages in `volumes/`. They are committed.
- The images and PDF files in `assets/` (about 330 MB).
- The vendored theme `_extensions/Stadt-Geschichte-Basel/sgb-theme/`, with its fonts.
- The lock files `renv.lock`, `package-lock.json` and `scripts/generate_volumes.py.lock`.
- The build workflow in `.github/workflows/` and the dev container in `.devcontainer/`.
- The documents `README.md`, `CITATION.cff`, `CHANGELOG.md`, `SECURITY.md`, `ACCESSIBILITY.md` and this file.

The source archive does not contain these files:

- The rendered site `_site/` and the frozen R output `_freeze/`.
- The cache `.quarto/` and the installed packages (`renv/library/`, `node_modules/`).
- Secrets. The repository holds none.

The lock files pin versions.
They do not contain the packages.
`renv::restore()` downloads the R packages from Posit Package Manager.

### Data archive

The data archive has this layout:

```text
sgb-documentation-archive/
  PROVENANCE.txt   tag, source commit, both CI run numbers, tool versions, creation time
  SHA256SUMS       checksums of all other files
  _site/           the rendered site, as deployed (after jampack)
  _freeze/         frozen output of the two pages with R chunks
```

The data archive has no external data and no extra figures.
The site needs no input outside the source archive.
The R page reads local CSV files, and `volumes/` is committed.

The size is about 360 MB (320 MB as `.tar.gz`).
About 330 MB are the PDF files from `assets/files/`.
They are also in the source archive.
The data archive keeps them, so that `_site/` is a complete copy that you can serve at once.

The CI workflow `.github/workflows/quarto-publish.yml` builds the data.
Every run uploads the artifact `built-site` (the `_site/` folder).
The run on `main` after the merge also deploys this site.
The data archive takes `_site/` from this run, so it is the copy that was deployed.
Pages show the build date. A build on another day differs from the deployed site.
Do not take `_site/` from the release run.

A run that a published release starts also uploads `frozen-output` (the `_freeze/` folder).
This run builds the tagged commit. It does not deploy.

GitHub keeps both artifacts for 90 days.
Create the data archive within this period.

### Rights

- The data archive adds no media to the site.
  It holds what the public site shows.
- Third-party material in `assets/files/` and embedded media keep their own terms.
- The volume texts are CC BY-NC 4.0. The README lists the licenses and the exceptions.
- The Euclid Circular B web fonts stay in `_site/`, as in the source archive.
  They are outside the code license and the content license.
  Reusers need their own font license.

## Create the data archive

Create the data archive after two CI runs have passed:
the run on `main` that deployed the tagged commit, and the run that the release started.
The tag must point to a commit on `main`.
You need the GitHub CLI (`gh`), logged in, and `shasum`.

Save the commands in a file, for example `make-archive.sh`, and run it with `bash -eu make-archive.sh`.
The option `-e` stops the script at the first error.
The script needs a new output folder. It stops when the folder exists.

```bash
TAG=<final tag>
SHA=$(git rev-parse "$TAG^{commit}")
SITE_RUN=$(gh run list --workflow quarto-publish.yml --event push --branch main \
  --commit "$SHA" --status success --json databaseId --jq '.[0].databaseId // empty')
FREEZE_RUN=$(gh run list --workflow quarto-publish.yml --event release \
  --commit "$SHA" --status success --json databaseId --jq '.[0].databaseId // empty')
test -n "$SITE_RUN" && test -n "$FREEZE_RUN"
OUT=sgb-documentation-archive

mkdir "$OUT"
gh run download "$SITE_RUN" --name built-site --dir "$OUT/_site"
gh run download "$FREEZE_RUN" --name frozen-output --dir "$OUT/_freeze"
test -f "$OUT/_site/index.html"
test -f "$OUT/_freeze/products/interna/farbkonzept/index/execute-results/html.json"
{
  echo "tag: $TAG"
  echo "source commit: $SHA"
  echo "CI run of _site (deployed): $SITE_RUN"
  echo "CI run of _freeze (release): $FREEZE_RUN"
  echo "created: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "Quarto 1.11.9, R 4.4.3, jampack 0.35.0 (see .github/workflows/quarto-publish.yml)"
} > "$OUT/PROVENANCE.txt"
(cd "$OUT" && find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 shasum -a 256 > SHA256SUMS)
tar -czf "$OUT.tar.gz" "$OUT"
shasum -a 256 "$OUT.tar.gz" > "$OUT.tar.gz.sha256"
```

The two `test -f` lines check the entry point of the site and the frozen R output.
The checksum files cover only files that exist.
Thus these checks must stop an incomplete archive.

Check the archive in a new folder:

```bash
shasum -a 256 -c sgb-documentation-archive.tar.gz.sha256
mkdir check && tar -xzf sgb-documentation-archive.tar.gz -C check
(cd check/sgb-documentation-archive && shasum -a 256 -c SHA256SUMS | grep -v ': OK')
```

The first command must print `OK`.
The last command must print nothing.

Attach `sgb-documentation-archive.tar.gz` and `sgb-documentation-archive.tar.gz.sha256` to the GitHub release of the tag.
Do not add them to the Git tree.

## Serve a preserved copy

The preserved `_site/` folder is static.
Any web server can serve it.

```bash
tar -xzf sgb-documentation-archive.tar.gz
python3 -m http.server 8000 --directory sgb-documentation-archive/_site
```

Open `http://localhost:8000/` in a browser.

- Serve the folder at the root of a host.
  At a sub-path, 66 links on 51 pages break.
  They start with `/assets/` or `/products/`, for example the embedded PDF viewers.
- Do not open the files from `file://`.
  Chrome blocks `quarto.js`, and the search is not verified there.
- Canonical links and citation links still name `https://dokumentation.stadtgeschichtebasel.ch`.
  A local copy does not change them.

## Rebuild from the source archive

A rebuild needs Quarto only.
It needs no network access.
The theme is vendored.
R is needed for two pages.
`products/interna/farbkonzept/index.qmd` runs R code.
`docs/sample-index.qmd` has an R chunk that does not run, but Quarto then uses knitr.

| Tool       | Version tested          | Use                                   |
| ---------- | ----------------------- | ------------------------------------- |
| Quarto     | 1.11.9                  | Render the site                       |
| R          | 4.4.3 (`renv.lock`)     | Render the two pages with R chunks    |
| jampack    | 0.35.0 (`npx`, CI only) | Optimise the deployed site (optional) |
| Node.js    | 22 (CI)                 | Prettier check only                   |
| Python, uv | 3.13, uv 0.13.15        | Regenerate `volumes/` only (optional) |

### Without R (recommended)

Use the frozen output from the data archive.
`_quarto.yml` sets `freeze: true`.
With `_freeze/` in place, Quarto does not run R.

```bash
tar -xzf sgb-documentation-archive.tar.gz
unzip source-archive.zip && cd <folder>
cp -R ../sgb-documentation-archive/_freeze .
quarto render
```

The result is in `_site/`.

### With R

Use R 4.4.3. R 4.6 fails: `renv::restore()` cannot build Matrix 1.7-2 there.
The restore needs Posit Package Manager.

```bash
Rscript -e 'install.packages("renv"); renv::restore()'
quarto render
```

### The result differs from the deployed copy

`quarto render` does not run jampack.
Thus the HTML and the images differ from the deployed site.
To get the same result, run `npx @divriots/jampack@0.35.0 ./_site`.
It needs the npm registry.
For the exact deployed copy, use `_site/` from the data archive. It comes from the deployment run.

### Regenerate the volume pages (optional)

`volumes/` is committed.
A rebuild does not need to regenerate it.
The script `scripts/generate_volumes.py` regenerates it from DataCite, GitHub and emono.
The README describes the command and a known problem with the result.

## External services

### Needed to build

| Service                                                       | Use                                |
| ------------------------------------------------------------- | ---------------------------------- |
| Posit Package Manager (`packagemanager.posit.co/cran/latest`) | R packages for `renv::restore()`   |
| npm registry                                                  | jampack, in CI only                |
| DataCite API, GitHub raw files of `sgb-minimal-html`, emono   | Regenerating `volumes/` (optional) |

Rendering needs no other remote data.
The site has no analytics.

### Needed to view

The site loads these resources from other hosts.
Without them, the pages still work.

| Resource                                          | Host                                   | Pages                      | Effect when the host is gone     |
| ------------------------------------------------- | -------------------------------------- | -------------------------- | -------------------------------- |
| Font Source Sans Pro (`@import` in the theme CSS) | fonts.googleapis.com                   | Every page                 | The browser uses a fallback font |
| Font Source Code Pro                              | fonts.googleapis.com                   | Corporate identity         | The browser uses a fallback font |
| MathJax and polyfill scripts, added by Quarto     | cdn.jsdelivr.net, cdnjs.cloudflare.com | 12 pages, without formulas | No visible effect                |
| YouTube video                                     | www.youtube.com                        | Two talk pages             | The frame stays empty            |
| Spotify player                                    | open.spotify.com                       | Podcast page               | The frame stays empty            |

The scan of the rendered site (15 December 2026) found no other resource that loads from another host.
The site embeds no figure from sgb-figures and no image from DaSCH.
The `og:image` tags name the live domain. Only link previews read them.

### Links that name other services

These links do not load automatically.
They fail when the service is gone.
The page text still names the identifier.

- DOI links (`doi.org`) and Zenodo records.
- DaSCH project 0856 and its ARKs (`ark.dasch.swiss`).
- Software Heritage, the Swiss web archive (e-Helvetica), emono and Hypotheses.
- The portal and the research platform.

### Alternatives

- Fonts: the theme is vendored and was not changed. Block the request, and the browser uses a fallback font.
- MathJax and polyfill: set `html-math-method: plain` in `_quarto.yml`. The 12 pages have no formulas. This change is not tested on all pages.
- YouTube and Spotify: replace the embed with a plain link.

## Final rebuild

Rebuild the site once more before the final archive.
The release owner does these steps.
This repository does not do them.

1. Wait until the other repositories publish their final DOIs. The pages name Concept DOIs. Check that no page needs a new version DOI.
2. Publish a release candidate of this repository, if it has no Concept DOI yet.
3. Add the DOI, the version and the release date to `CITATION.cff`, to the README and to the table in section 3.1 of the long-term preservation page.
4. Merge. Wait for the CI run on `main`. It deploys the site and keeps `built-site`. Do not push more commits to `main` before the tag.
5. Sign the final tag on the merged commit. Publish the GitHub release.
6. Wait for the CI run that the release started. It keeps `frozen-output`.
7. Create and check the data archive. Attach it to the release.

## What was tested

Date: 15 December 2026. Computer: macOS, Apple silicon.

| Check                                                                                                       | Result                                                                                                      |
| ----------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------- |
| `quarto render` without R and without network (R off the `PATH`, dead proxy), with `_freeze/`               | Exit code 0. 195 HTML files (before `ARCHIVE.md` was added), 365 MB, 61 seconds. The R page shows its plot. |
| Data archive from the CI artifact `built-site` (run 49566656186, a pull request run) and a local `_freeze/` | 320 MB `.tar.gz`. All checksums OK after unpacking.                                                         |
| `gh run list` (by branch and commit) and `gh run download` for `built-site`                                 | Found run 49566656186. Downloaded 329 files.                                                                |
| The creation script with stand-ins for `gh` (download fails, empty `_freeze/`, existing folder)             | The script stops with exit code 1 each time and writes no archive.                                          |
| Serve the unpacked `_site/` with `python3 -m http.server`                                                   | HTTP 200 for five sample pages and one PDF. `wget --spider --recursive` found no broken links.              |
| Scan of the rendered site for resources from other hosts                                                    | Result in the table above.                                                                                  |
| axe-core 4.14.1 with Chrome 159 on four pages, at 1280 px and 320 CSS px                                    | No horizontal scroll. Known findings only: see the accessibility statement.                                 |

Not tested:

- The release run of the workflow, with the upload of `frozen-output` and its download. Only a published release starts it.
- The queries `gh run list --event push` and `--event release`. They need the runs of a real release.
- A restore of `renv.lock` on a laptop with R 4.4.
- Screen readers.
- Serving the site at a sub-path. It is known to break some links.

# Archive and rebuild guide

This guide explains the archives of the documentation platform.
It shows how to read, serve and rebuild the site without the live services.
The official end date of the project is 31 December 2026. Nobody maintains the site after that date.

## Contents

- [What the archives contain](#what-the-archives-contain)
- [Create the website archive](#create-the-website-archive)
- [Verify the website archive](#verify-the-website-archive)
- [Rebuild from preserved inputs](#rebuild-from-preserved-inputs)
- [Serve a preserved site](#serve-a-preserved-site)
- [External dependencies](#external-dependencies)
- [Zenodo and long-term deposit](#zenodo-and-long-term-deposit)
- [Final release](#final-release)
- [What was tested](#what-was-tested)

## What the archives contain

The final release has two archives.
They hold different things.

### Source archive

The source archive is the Git tag of the release and its source zip.
Zenodo archives this zip.
It contains these files:

- The Quarto sources: `_quarto.yml`, `*.qmd`, `products/`, `styles.css`.
- The generated volume pages in `volumes/`. They are committed.
- The images and PDF files in `assets/` (about 330 MB).
- The vendored theme `_extensions/Stadt-Geschichte-Basel/sgb-theme/`, with its fonts.
- The lock files `renv.lock`, `package-lock.json` and `scripts/generate_volumes.py.lock`.
- The workflows in `.github/workflows/`, the script `.github/scripts/make_archive.sh` and the dev container in `.devcontainer/`.
- The documents `README.md`, `CITATION.cff`, `CHANGELOG.md`, `SECURITY.md`, `ACCESSIBILITY.md` and this file.

The source archive does not contain these files:

- The rendered site `_site/` and the frozen R output `_freeze/`.
- The cache `.quarto/` and the installed packages (`renv/library/`, `node_modules/`).
- Secrets. The repository holds none.

The lock files pin versions.
They do not contain the packages.
`renv::restore()` downloads the R packages from Posit Package Manager.

### Website archive

The website archive is complete.
It holds the rendered site as jampack optimised it, and the frozen output of the two pages with R chunks.
The workflow `.github/workflows/archive.yml` builds it in CI, only when a final release is published.
It skips a pre-release.
The workflow attaches it to the GitHub release of the same tag.
The file is `sgb-documentation-archive.tar.gz`. The checksum file is `sgb-documentation-archive.tar.gz.sha256`.
The Git tag and its source zip stay source-only.
Zenodo archives only the source zip of a GitHub release. It does not archive release assets.
See [Zenodo and long-term deposit](#zenodo-and-long-term-deposit) for the plan for the website archive.

The website archive has this layout:

```text
sgb-documentation-archive/
  ARCHIVE.md        this guide
  PROVENANCE.txt    repository, release tag, commit, CI run, creation time (UTC), tools, upstream sources
  SHA256SUMS        checksums of all other files
  _site/            the rendered site (after jampack)
  _freeze/          frozen output of the two pages with R chunks
```

The folder `_freeze/` has the same name as in the source tree.
Thus you can copy it into a source tree to rebuild.

The website archive has no external data and no extra figures.
The site needs no input outside the source archive.
The R page reads local CSV files, and `volumes/` is committed.

The size is about 360 MB (320 MB as `.tar.gz`).
About 330 MB are the PDF files from `assets/files/`.
They are also in the source archive.
The website archive keeps them, so that `_site/` is a complete copy that you can serve at once.

### Rights

- The website archive adds no media to the site.
  It holds what the public site shows.
- Third-party material in `assets/files/` and embedded media keep their own terms.
- The volume texts are CC BY-NC 4.0. The README lists the licenses and the exceptions.
- The Euclid Circular B web fonts stay in `_site/`, as in the source archive.
  They are outside the code license and the content license.
  Reusers need their own font license.

## Create the website archive

The workflow `.github/workflows/archive.yml` creates the website archive.
It runs only when a GitHub release is published, and not for a pre-release.
It has no manual trigger. Normal pushes and pull requests create no website archive.
The deploy workflow `.github/workflows/quarto-publish.yml` stays independent. It does not make or upload the archive.

The workflow does these steps:

1. It checks out the release tag.
2. It repeats the build of the deploy workflow: Quarto 1.11.9, R 4.4.3 with the packages of `renv.lock`, `quarto render --to sgb-theme-html`, and `npx @divriots/jampack@0.35.0 ./_site`.
3. It runs `.github/scripts/make_archive.sh`. The script packs `_site/` and `_freeze/` of this same run.
4. The script checks the archive before it ends.
5. The workflow attaches `sgb-documentation-archive.tar.gz` and `sgb-documentation-archive.tar.gz.sha256` to the release.

The script stops if `_site/index.html` is missing.
It also stops if the frozen R output `_freeze/products/interna/farbkonzept/index/execute-results/html.json` is missing.
The checksum files cover only files that exist.
Thus these checks must stop an incomplete archive.

The archive comes from this CI run, not from a local build.
`PROVENANCE.txt` in the archive names the run and the commit.
The pages show the build date.
The archived `_site/` comes from the release run. Thus its build date can differ from the deployed site.
Publish the release after the final deploy, so that the archive and the live site hold the same content.

To repeat a failed run, use "Re-run all jobs" on the workflow run in the Actions tab.
The upload replaces files of the same name.
Publish the final release as a release, not as a pre-release.
Changing a pre-release to a release does not start the workflow.

To test the script by hand, build the site first. Then run the script from the repository root:

```bash
quarto render --to sgb-theme-html
npx @divriots/jampack@0.35.0 ./_site
RELEASE_TAG=<tag> bash .github/scripts/make_archive.sh
```

The script needs Python 3 (standard library only), `git`, and `sha256sum` or `shasum`.
The script reads the tool versions for `PROVENANCE.txt`. A missing tool shows as "not installed".
A local build is a test only. Use the archive from the release.

## Verify the website archive

The script runs these checks. You can repeat them in the folder that holds the archive, after the copy to its final place:

```bash
shasum -a 256 -c sgb-documentation-archive.tar.gz.sha256
mkdir check && tar -xzf sgb-documentation-archive.tar.gz -C check
(cd check/sgb-documentation-archive && shasum -a 256 -c SHA256SUMS | grep -v ': OK')
```

The first command must print `OK`.
The last command must print nothing.
On Linux, use `sha256sum` instead of `shasum -a 256`.

## Rebuild from preserved inputs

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
| Node.js    | 22 (CI)                 | Prettier check and jampack            |
| Python, uv | 3.13, uv 0.13.15        | Regenerate `volumes/` only (optional) |

### Without R (recommended)

Use the frozen output from the website archive.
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

### The result differs from the preserved copy

`quarto render` does not run jampack.
Thus the HTML and the images differ from the preserved `_site/`.
To get the same result, run `npx @divriots/jampack@0.35.0 ./_site`.
It needs the npm registry.
If the registry is gone, use `_site/` from the website archive.

### Regenerate the volume pages (optional)

`volumes/` is committed.
A rebuild does not need to regenerate it.
The script `scripts/generate_volumes.py` regenerates it from DataCite, GitHub and emono.
The README describes the command and a known problem with the result.

## Serve a preserved site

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

## External dependencies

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

## Zenodo and long-term deposit

The GitHub–Zenodo integration archives the tagged source and keeps its DOIs. This guide does not change it.
The website archive and its `.sha256` file stay attached to the GitHub release.
At project closure, the project team deposits the three website archives and their three `.sha256` files by hand in ONE collective Zenodo record.
The proposed title is "Stadt.Geschichte.Basel – Website Archives (2026)".
The record has one DOI. No website archive has its own DOI.
The project uses no Zenodo API automation and stores no Zenodo credentials in GitHub Actions.
The DOI of the collective record does not exist yet.
The decision is in [issue 213](https://github.com/Stadt-Geschichte-Basel/stadtgeschichtebasel.ch/issues/213#issuecomment-7763428466).
The three website archives are `sgb-portal-archive.tar.gz` (portal), `sgb-documentation-archive.tar.gz` (this repository) and `sgb-research-archive.tar.gz` (research platform).

## Final release

The release owner does these steps.
This repository does not do them.

1. Wait until the other repositories publish their final DOIs. The pages name Concept DOIs. Check that no page needs a new version DOI.
2. Publish a pre-release candidate of this repository, if it has no Concept DOI yet. A pre-release creates no website archive.
3. Add the DOI, the version and the release date to `CITATION.cff`, to the README and to the table in section 3.1 of the long-term preservation page.
4. Merge. Wait for the CI run on `main`. It deploys the site. Do not push more commits to `main` before the tag.
5. Sign the final tag on the merged commit. Publish the GitHub release as a release, not as a pre-release.
6. Wait for the archive workflow. It builds the website archive and attaches it to the release.
7. Check the archive as described in [Verify the website archive](#verify-the-website-archive).
8. At project closure, deposit the archive in the collective Zenodo record (see [Zenodo and long-term deposit](#zenodo-and-long-term-deposit)).

## What was tested

Date: 16 December 2026. Computer: macOS, Apple silicon.
The tests ran in a copy of the repository, with the working tree of this branch (Quarto 1.11.9, Node.js 26.15.0, R 4.6.2 on the laptop).

### Tested locally

| Check                                                                                                         | Result                                                                                                                                            |
| ------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| `quarto render --to sgb-theme-html` with R off the `PATH` and the existing `_freeze/`                         | Exit code 0. 196 HTML files, 86 seconds.                                                                                                          |
| `npx @divriots/jampack@0.35.0 ./_site` on that output                                                         | Exit code 0. 49 seconds. 371 MB became 360 MB. Three known alt-text notices.                                                                      |
| `RELEASE_TAG=v-test bash .github/scripts/make_archive.sh` on the optimised site                               | Exit code 0. 320 MB `.tar.gz`. The built-in checks passed. The archive has one top folder and 354 checksum lines.                                 |
| `PROVENANCE.txt` of that run                                                                                  | Seven keys in the right order. R shows as "not installed" (R was off the `PATH`). With R on the `PATH`, it shows the version.                     |
| External checksum and internal `SHA256SUMS` after unpacking in a new folder                                   | All OK. The last verify command printed nothing.                                                                                                  |
| Script with no `_site/`, with an empty `_freeze/`, with no `_freeze/`, and in a tree without a commit         | Exit code 1 each time, with a message. No archive file is left.                                                                                   |
| A changed byte in the `.tar.gz`, and a changed file after unpacking                                           | The external check fails. The internal check prints `FAILED` for the file.                                                                        |
| Serve the unpacked `_site/` with `python3 -m http.server`                                                     | HTTP 200 for the home page, `ARCHIVE.html`, the preservation page, the R page, two other pages and one PDF (4.8 MB). HTTP 404 for a missing page. |
| The CI link check on the served copy: `wget --spider --recursive --no-parent`                                 | "Found no broken links." 206 files.                                                                                                               |
| Rebuild from the archive: new source copy without `_freeze/`, the `_freeze/` of the archive, R off the `PATH` | Exit code 0. 196 HTML files, 84 seconds. The R page keeps its output.                                                                             |
| `actionlint` on `archive.yml` and `quarto-publish.yml` (Docker)                                               | No error. Only shellcheck notices (quoting, grouped redirects) in the "Configure R environment" step, which both files share.                     |
| `npm run check` (Prettier)                                                                                    | Passes.                                                                                                                                           |

### Not tested

- The archive workflow on GitHub: the Ubuntu runner, `r-lib/actions/setup-renv`, the render in CI and `gh release upload`. Only a published release starts it.
- The re-run of a failed workflow run.
- A restore of `renv.lock` on a laptop with R 4.4.
- Screen readers.
- Serving the site at a sub-path. It is known to break some links.
- The Zenodo deposit. It does not exist yet.

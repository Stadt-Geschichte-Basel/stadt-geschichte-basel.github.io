# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0](https://github.com/Stadt-Geschichte-Basel/stadt-geschichte-basel.github.io/releases/tag/v1.0.0) - 2026-12-31

### Archival preparation

- Added `ARCHIVE.md`: source archive, website archive, rebuild, serving a preserved copy and external dependencies.
- Added the workflow `archive.yml`. It builds the website archive `sgb-documentation-archive.tar.gz` (`_site/` and `_freeze/`) and its checksum file in CI when a final release is published. It attaches both files to the release.
- Added `scripts/generate_volumes.py.lock`.
- Updated the long-term preservation page with the completed archive state, identifiers and citation advice.
- Added `ACCESSIBILITY.md` and updated the accessibility statement.
- Rewrote `README.md`, `CITATION.cff`, `CONTRIBUTING.md` and `SECURITY.md` for the archived state.
- Removed repository actions that need maintenance.
- Added the Concept DOI [10.5281/zenodo.25724389](https://doi.org/10.5281/zenodo.25724389) to `CITATION.cff`, the README and the long-term preservation page.

### Documentation

- Docs for Zenodo added
- Fixed various typos and replaced favicon

### Features

- Initial version

## [0.0.2](https://github.com/Stadt-Geschichte-Basel/stadt-geschichte-basel.github.io/compare/v0.0.1...v0.0.2) - 2020-02-26

### Documentation

- ...

## [0.0.1](https://github.com/Stadt-Geschichte-Basel/stadt-geschichte-basel.github.io/releases/tag/v0.0.1) - 2020-01-13

### Features

- ...

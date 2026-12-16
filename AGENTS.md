# Agent Guidelines for stadt-geschichte-basel.github.io

This document provides guidance for AI agents (like GitHub Copilot, custom bots, or LLMs) working with this repository. Following these guidelines will improve the developer experience and ensure consistency across contributions.

## Repository Overview

This repository contains the documentation platform for Stadt.Geschichte.Basel, focusing on research data management (RDM) and public history. The project uses **Quarto** to build a documentation website from Markdown and QMD (Quarto Markdown) files.

**Key Information:**

- **Project Type**: Documentation website built with Quarto
- **Primary Languages**: Quarto Markdown (`.qmd`), R, Python, JavaScript
- **Deployment**: GitHub Pages (published to `https://dokumentation.stadtgeschichtebasel.ch/`)
- **Licenses**: Code (AGPL-3.0), Data/Content (CC BY 4.0)

## Archived State

- The official end date of the project is 31 December 2026. Nobody maintains this repository after that date.
- After the final release is accepted, the repository is read-only. Acceptance means the website archive is attached and checked, and the central backup is confirmed. Only fixes that the reproduction of the site needs are in scope.
- Do not edit `volumes/` by hand. The script `scripts/generate_volumes.py` generates it.
- Do not create a DOI, a version or a release.
- The README states the status, the versions used and the licenses. Keep it consistent with this file.

## Purpose & Audience

- **Purpose**: Provide public-facing documentation of methods, guidelines, products, and activities of Stadt.Geschichte.Basel, with reproducible and citable outputs when appropriate.
- **Audience**: Researchers, cultural heritage professionals, educators, students, and partners. Content under `products/interna/` primarily serves internal workflows and team collaboration.
- **Publication**: Built with Quarto and deployed via GitHub Pages. Rendered output lives in `_site/`; cached, reproducible artifacts are stored in `_freeze/`.

## Technology Stack

### Core Technologies

- **Quarto**: Static site generator for scientific and technical publishing
- **R**: Statistical computing and data analysis (managed with `renv`)
- **Python**: One optional script that regenerates `volumes/` (run with `uv`, inline script metadata, lockfile `scripts/generate_volumes.py.lock`, no `pyproject.toml`)
- **Node.js**: JavaScript tooling, linting, and formatting

### Package Managers

- **npm**: Node.js packages (`package.json`)
- **uv**: Runs `scripts/generate_volumes.py` with its inline dependencies (the repository has no `pyproject.toml`; the script has its own lockfile)
- **renv**: R packages (`renv.lock`)

## Repository Structure

The repository follows [The Turing Way's Advanced Structure for Data Analysis](https://book.the-turing-way.org/project-design/pd-overview/project-repo/project-repo-advanced/):

```text
├── assets/          # Images, figures, and other media files
├── docs/            # Documentation files and assets
├── products/        # Final products (reports, papers, presentations)
├── renv/            # R environment and package dependencies
├── _extensions/     # Quarto extensions (custom themes)
├── _quarto.yml      # Main Quarto configuration
├── *.qmd            # Quarto markdown content files
└── styles.css       # Custom CSS styles
```

### Content Architecture

- **Top-level pages**: `index.qmd`, `about.qmd`, `team.qmd` are public entry points without DOIs.
- **Products**: Under `products/` grouped by domain (e.g., `publications/`, `talks-posters/`, `research-data/`). These may be citable and often carry DOIs in YAML.
- **Interna**: `products/interna/` holds internal or process documentation; typically not citable and should not carry DOIs.
- **Build artifacts**: `_site/` (rendered site), `_freeze/` (cached outputs for reproducibility), `site_libs/` (client libs). Do not edit these by hand.

## Development Workflow

### Initial Setup

```bash
# Install Node.js dependencies
npm install

# Python needs no setup. Only the script scripts/generate_volumes.py and its tests use it (uv run --locked scripts/generate_volumes.py)

# Setup R environment
Rscript -e 'install.packages("renv"); renv::restore()'
```

### Common Commands

| Command             | Description                               |
| ------------------- | ----------------------------------------- |
| `npm run check`     | Check if all files are properly formatted |
| `npm run format`    | Auto-format all files with Prettier       |
| `npm run commit`    | Run commit message wizard (commitizen)    |
| `npm run changelog` | Rewrites CHANGELOG.md (do not run)        |
| `quarto preview`    | Preview documentation locally             |
| `quarto render`     | Build the documentation site              |
| `quarto check`      | Check Quarto installation and setup       |

### Recommended Development Environment

**GitHub Codespaces** is the preferred development environment. It provides a pre-configured container with all necessary tools:

- Node.js with npm
- Python with uv
- R with renv
- Quarto

The container installs R 4.4.3 and Quarto 1.11.9. These match `renv.lock` and CI.

## Repository Conventions

### Commit Messages

This project uses [Conventional Commits](https://www.conventionalcommits.org/):

```text
<type>(<scope>): <description>

[optional body]

[optional footer]
```

**Types**: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`, `ci`

Use `npm run commit` to ensure proper formatting.

### Code Formatting

- **Prettier** is used for all file formatting
- Configuration: `.prettierrc`
- Always run `npm run format` before committing
- Pre-commit hooks enforce formatting (via Husky)

### File Naming

- Use lowercase with hyphens for file names: `my-document.qmd`
- Quarto files use `.qmd` extension for markdown with embedded code
- Standard markdown files use `.md` extension

## Multilingual Content

- **Default language**: German (`de`). Keep German as the baseline unless a page requires additional languages.
- **Page-level language**: Set `lang: de` (or `en`, etc.) in page YAML. Translate `title`, `description`, and other metadata per language.

## Agent-Specific Guidance

### When Working with Content

1. **Respect Dual Licensing**: Code changes (AGPL-3.0), content changes (CC BY 4.0)
2. **Language**: Primary language is German; maintain consistency
3. **Content Structure**: Follow existing patterns in `.qmd` files
4. **YAML Front Matter**: Include title, description, and other metadata as seen in existing files

### Citation & DOI Policy

- **Every product page is citable**: All pages under `products/**` carry `citation:` (either `true` for a locally generated citation or a structured block when a canonical reference exists) plus `appendix-cite-as: display`, so a uniform citation appendix renders site-wide.
- **When to add a DOI**: Citable outputs (e.g., `products/publications/*`, `products/talks-posters/*`) should include a `doi:` in YAML if a DOI exists (typically Zenodo or publisher DOI).
- **License fields**: Add `license:` only when the DOI record states a license (verify via the DataCite/Zenodo/Crossref API). Pages without a DOI get a local citation and **no** license field.
- **Internal pages**: Do not add DOIs to internal or purely informational pages (e.g., `products/interna/*`, top-level landing pages); they still carry `citation: true`.
- **Links**: Use the canonical resolver form `https://doi.org/<doi>` in content and references.

### When Working with Code

1. **Dependencies**:
   - Always check for existing packages before adding new ones
   - Update lock files: `package-lock.json`, `renv.lock`
   - Test that new dependencies work in the Codespace environment

2. **Quarto Configuration**:
   - Main config: `_quarto.yml`
   - Theme customizations: `_extensions/Stadt-Geschichte-Basel/sgb-theme/`
   - Don't modify Quarto settings without understanding their impact

3. **Testing Changes**:
   - Always preview locally with `quarto preview`
   - Check formatting with `npm run check`
   - Verify links are not broken

### Executable Code in Pages

- **R**: Some pages contain R code chunks (```{r}). Execution occurs during Quarto render. Use `renv`to manage packages; prefer`freeze: auto` in YAML for reproducibility.
- **Python**: Python execution is currently uncommon/not required; only add Python chunks (```{python}) if justified and declare the dependencies. The repository has no `pyproject.toml`.
- **Avoid heavy ops**: Keep chunks deterministic and resource-light; avoid network calls during build. Cache results or precompute and store artifacts under `assets/` when necessary.

### When Modifying Documentation Structure

1. Update `_quarto.yml` if adding/removing pages or changing navigation
2. Maintain consistency in sidebar structure
3. Update README.md if workflow changes
4. Consider breadcrumb navigation paths

## Common Tasks for Agents

### Adding a New Documentation Page

1. Create new `.qmd` file in appropriate directory
2. Add YAML front matter (title, description, etc.)
   - Template: see [docs/sample-index.qmd](docs/sample-index.qmd) for a canonical example
3. Add entry to `_quarto.yml` sidebar section
4. Preview with `quarto preview`
5. Format with `npm run format`

### Fixing Formatting Issues

1. Run `npm run check` to identify issues
2. Run `npm run format` to auto-fix
3. For Quarto-specific issues, check with `quarto check`

### Updating Dependencies

**Node.js:**

```bash
npm update
npm run check
```

**Python:** Edit the `dependencies` list in the header of `scripts/generate_volumes.py`. Then run `uv lock --script scripts/generate_volumes.py`.

**R:**

```bash
Rscript -e 'renv::update()'
```

### Creating New Products/Outputs

1. Place in `products/` directory
2. Follow existing naming and structure conventions
3. Update `products/products.qmd` if it's a new category
4. Update sidebar in `_quarto.yml`

## Troubleshooting

### Quarto Won't Render

- Check `quarto check` output
- Verify that the R environment is restored (`renv::restore()`)
- Check for syntax errors in `.qmd` files

### Formatting Conflicts

- Prettier may conflict with some generated files
- Check `.prettierrc` for exclusions
- Add problematic files to ignore patterns if needed

### Build Failures

- Check that npm and renv are in sync
- Clear cache: delete `_site/`, `_freeze/` and `.quarto/`, then render again
- Verify environment matches `.devcontainer/devcontainer.json`

## Resources

- [Quarto Documentation](https://quarto.org/docs/)
- [The Turing Way](https://the-turing-way.netlify.app/)
- [Conventional Commits](https://www.conventionalcommits.org/)
- [Contributing Guidelines](CONTRIBUTING.md)
- [Code of Conduct](CODE_OF_CONDUCT.md)
- [Security Policy](SECURITY.md)

## Quick Reference for Agents

### Before Making Changes

- [ ] Read README.md for project overview
- [ ] Check CONTRIBUTING.md for contribution guidelines
- [ ] Understand the technology stack (Quarto + R + Python + Node.js)
- [ ] Set up local environment or use Codespace

### During Development

- [ ] Make minimal, focused changes
- [ ] Test locally with `quarto preview`
- [ ] Run `npm run check` to verify formatting
- [ ] Use `npm run commit` for conventional commit messages

### Before Submitting

- [ ] Run `npm run format` to fix formatting
- [ ] Preview the full site build
- [ ] Update relevant documentation
- [ ] Check that no sensitive data is committed
- [ ] Verify licenses are respected (Code: AGPL-3.0, Content: CC BY 4.0)

---

**Last Updated**: 2026-12-16
**Maintained By**: [@Stadt-Geschichte-Basel](https://github.com/Stadt-Geschichte-Basel)

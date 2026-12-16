# Contributing

The official end date of the project Stadt.Geschichte.Basel is 31 December 2026. After the final release, this repository is archived and read-only.

## Status

- Nobody reviews issues or pull requests.
- Nobody maintains the repository after 31 December 2026.
- The project gives no support. See the [README](README.md) for the contact address.

## Reuse and forks

You can fork the repository and reuse it under its licenses. The [README](README.md#licenses) lists the licenses and the exceptions. Check them before you reuse a file.

Follow the [code of conduct](CODE_OF_CONDUCT.md) in all communication that concerns this project.

## If you fork

- Use [Conventional Commits](https://www.conventionalcommits.org/) for commit messages.
- Run `npm ci` once to install Prettier and husky.
- Run `npm run format` before you commit. The pre-commit hook runs `npm run check`.
- Do not run `npm run changelog`. It overwrites the hand-edited `CHANGELOG.md`.
- Do not edit `volumes/` by hand. Run `uv run --locked scripts/generate_volumes.py` instead.
- Do not reuse the Euclid Circular B fonts without your own license.

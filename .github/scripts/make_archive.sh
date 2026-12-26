#!/usr/bin/env bash
# Build the documentation website archive from the rendered site and the frozen R output in the current tree.
# Run it after "quarto render --to sgb-theme-html" and "npx @divriots/jampack@0.35.0 ./_site".
# The archive workflow runs it. See ARCHIVE.md.
# Output: sgb-documentation-archive.tar.gz and sgb-documentation-archive.tar.gz.sha256 in the current folder.
# The script checks the archive before it ends. A failed check stops it with a non-zero exit code.
set -euo pipefail

OUT=sgb-documentation-archive
# The frozen results of the two pages with R chunks. A rebuild without R needs both.
FROZEN=_freeze/products/interna/farbkonzept/index/execute-results/html.json
FROZEN2=_freeze/docs/sample-index/execute-results/html.json

test -f _site/index.html || { echo "_site/index.html is missing. Build the site first." >&2; exit 1; }
for frozen in "$FROZEN" "$FROZEN2"; do
  test -f "$frozen" || { echo "$frozen is missing. Render the site with R first." >&2; exit 1; }
done

COMMIT=$(git rev-parse HEAD)
rm -f "$OUT.tar.gz" "$OUT.tar.gz.sha256"
# Stage the files outside the project. Quarto must not find them in the next render.
STAGE=$(mktemp -d)
CHECK=$(mktemp -d)
trap 'rm -rf "$STAGE" "$CHECK"' EXIT
mkdir "$STAGE/$OUT"
cp -R _site "$STAGE/$OUT/_site"
cp -R _freeze "$STAGE/$OUT/_freeze"
cp ARCHIVE.md "$STAGE/$OUT/ARCHIVE.md"

if [ -n "${GITHUB_RUN_ID:-}" ]; then
  RUN_INFO="${GITHUB_SERVER_URL}/${GITHUB_REPOSITORY}/actions/runs/${GITHUB_RUN_ID}"
else
  RUN_INFO="local build"
fi
# Read the tool versions. A missing tool must not stop the script.
QUARTO_VERSION=$(quarto --version 2>/dev/null || echo "not installed")
R_VERSION=$(R --version 2>/dev/null | head -n 1 || true)
R_VERSION=${R_VERSION:-R not installed}
NODE_VERSION=$(node --version 2>/dev/null || echo "not installed")
JAMPACK_VERSION=$(grep -o 'jampack@[0-9][0-9.]*' .github/workflows/archive.yml | head -n 1 | cut -d@ -f2 || true)
RENV_VERSION=$(python3 -c 'import json; print(json.load(open("renv.lock"))["Packages"]["renv"]["Version"])' 2>/dev/null || echo "unknown")
{
  echo "repository: ${GITHUB_REPOSITORY:-$(git config --get remote.origin.url || echo unknown)}"
  echo "release tag: ${RELEASE_TAG:-$(git describe --tags --always)}"
  echo "commit: $COMMIT"
  echo "CI run: $RUN_INFO"
  echo "created (UTC): $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "tools: Quarto $QUARTO_VERSION, $R_VERSION, jampack ${JAMPACK_VERSION:-unknown}, Node.js $NODE_VERSION, renv $RENV_VERSION (renv.lock)"
  echo "upstream sources: Posit Package Manager (https://packagemanager.posit.co/cran/latest) for the R packages; npm registry (https://registry.npmjs.org) for jampack; DataCite API, GitHub raw files of sgb-minimal-html and emono only to regenerate volumes/ (optional); at view time the site loads fonts (fonts.googleapis.com), MathJax and polyfill (cdn.jsdelivr.net, cdnjs.cloudflare.com), YouTube and Spotify embeds"
} > "$STAGE/$OUT/PROVENANCE.txt"

SUM=$(command -v sha256sum || echo "shasum -a 256")
(cd "$STAGE/$OUT" && find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 $SUM > SHA256SUMS)
COPYFILE_DISABLE=1 tar -czf "$OUT.tar.gz" -C "$STAGE" "$OUT"
$SUM "$OUT.tar.gz" > "$OUT.tar.gz.sha256"

# Check the finished archive: the external checksum, the unpacked files and the internal checksums.
$SUM -c "$OUT.tar.gz.sha256"
tar -xzf "$OUT.tar.gz" -C "$CHECK"
(cd "$CHECK/$OUT" && $SUM -c SHA256SUMS > /dev/null)
for required in ARCHIVE.md PROVENANCE.txt SHA256SUMS _site/index.html "$FROZEN" "$FROZEN2"; do
  test -e "$CHECK/$OUT/$required" || { echo "Missing in the archive: $required" >&2; exit 1; }
done
echo "Wrote and checked $OUT.tar.gz"

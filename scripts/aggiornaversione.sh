#!/usr/bin/env bash
# Release di spettro-sdr, lanciata a mano invece del workflow GitHub.
# La versione è quella di custom_components/spettro/manifest.json, che deve coincidere con VERSION in const.py.
# Crea la release v<versione> se manca, con le note generate da GitHub.
set -euo pipefail
cd "$(dirname "$0")/.."
DRY_RUN="${DRY_RUN:-0}"
if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "Ci sono modifiche non committate: committa o annulla prima della release." >&2
  exit 1
fi
git checkout -q main
git pull -q --ff-only origin main
manifest=$(grep -oP "\"version\"\s*:\s*\"\K[^\"]+" custom_components/spettro/manifest.json | head -1)
const=$(sed -n 's/^VERSION = "\(.*\)"/\1/p' custom_components/spettro/const.py)
if [ "$manifest" != "$const" ]; then
  echo "manifest.json ($manifest) e const.py ($const) non coincidono" >&2
  exit 1
fi
TAG="v$manifest"
if gh release view "$TAG" >/dev/null 2>&1; then
  echo "$TAG ha già la sua release"
  exit 0
fi
echo "Creo la release $TAG"
if [ "$DRY_RUN" = 1 ]; then echo "[dry-run] gh release create $TAG"; exit 0; fi
gh release create "$TAG" --target "$(git rev-parse HEAD)" --title "$TAG" --generate-notes
echo "Release $TAG pubblicata."

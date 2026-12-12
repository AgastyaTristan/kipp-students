#!/usr/bin/env bash
# Render situs Quarto lalu isi branch gh-pages dengan hasilnya.
#   ./scripts/publish-gh-pages.sh            -> render + siapkan worktree gh-pages (tanpa commit)
#   ./scripts/publish-gh-pages.sh --commit   -> sama, lalu commit di gh-pages (lokal)
#   ./scripts/publish-gh-pages.sh --push     -> commit lalu push ke origin/gh-pages
#
# Isi gh-pages: situs hasil render di root (/portfolio/week-03.html, /course/..., dst.)
# ditambah salinan yang sama di /docs/ agar tautan lama /docs/... tetap berfungsi.
set -euo pipefail

MODE="${1:-}"
ROOT="$(git rev-parse --show-toplevel)"
WT="$ROOT/.tmp/gh-pages"
cd "$ROOT"

quarto render

git fetch origin gh-pages
if [ -d "$WT" ]; then git worktree remove --force "$WT"; fi
mkdir -p "$ROOT/.tmp"
git worktree add -B gh-pages "$WT" origin/gh-pages

find "$WT" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
rsync -a --exclude '.tmp' docs/ "$WT/"
rsync -a --exclude '.tmp' docs/ "$WT/docs/"
touch "$WT/.nojekyll"
git -C "$WT" add -A

echo "Worktree gh-pages siap di: $WT"
git -C "$WT" status --short | tail -n 5

if [ "$MODE" = "--commit" ] || [ "$MODE" = "--push" ]; then
  git -C "$WT" commit -m "publish: situs Quarto dari main $(git rev-parse --short HEAD)" || echo "Tidak ada perubahan untuk di-commit."
fi
if [ "$MODE" = "--push" ]; then
  git -C "$WT" push origin gh-pages
fi

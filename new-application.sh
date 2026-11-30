#!/bin/bash
# Scaffold a per-company cover letter under the gitignored applications/ dir.
#
# Usage: ./new-application.sh <company> [role-slug]
# Example: ./new-application.sh netflix sr-swe-ads
#
# Creates applications/<company>[-<role-slug>]/ with:
#   cover-letter.tex  - a copy of the generic master at the repo root
#   awesome-cv.cls    - symlink to the repo-root class file
#   env.tex           - symlink to the repo-root contact info
#
# Build with: cd applications/<dir> && latexmk -xelatex cover-letter.tex
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 <company> [role-slug]" >&2
  exit 1
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COMPANY="$(echo "$1" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '-' | sed 's/-$//')"
SLUG="$COMPANY"
if [ $# -ge 2 ] && [ -n "$2" ]; then
  ROLE="$(echo "$2" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '-' | sed 's/-$//')"
  SLUG="$COMPANY-$ROLE"
fi

DIR="$ROOT/applications/$SLUG"
if [ -e "$DIR" ]; then
  echo "Error: $DIR already exists." >&2
  exit 1
fi

mkdir -p "$DIR"
cp "$ROOT/cover-letter.tex" "$DIR/cover-letter.tex"
ln -s "$ROOT/awesome-cv.cls" "$DIR/awesome-cv.cls"
ln -s "$ROOT/env.tex" "$DIR/env.tex"

echo "Created $DIR"
echo "Next: edit $DIR/cover-letter.tex (fill the % TODO: blocks), then:"
echo "  cd $DIR && latexmk -xelatex cover-letter.tex"

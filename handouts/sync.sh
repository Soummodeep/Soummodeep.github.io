#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

export TEXINPUTS="$SCRIPT_DIR//:$REPO_ROOT:"

echo "Checking for updated LaTeX handouts (soummo.sty)..."

changed=0
while IFS= read -r -d '' texfile; do
    dir="$(dirname "$texfile")"
    base="$(basename "$texfile" .tex)"
    pdffile="$dir/$base.pdf"

    # Only compile if the PDF is missing/empty, .tex is newer, or soummo.sty / Infinity.png changed
    if [ ! -s "$pdffile" ] \
        || [ "$texfile" -nt "$pdffile" ] \
        || [ "$SCRIPT_DIR/soummo.sty" -nt "$pdffile" ] \
        || [ "$SCRIPT_DIR/Infinity.png" -nt "$pdffile" ]; then
        echo "Compiling $texfile..."
        (
            cd "$dir"
            latexmk -pdf -interaction=nonstopmode -halt-on-error "$base.tex"
            latexmk -c "$base.tex"
        )
        changed=1
    fi
done < <(find "$SCRIPT_DIR" -type f -name "*.tex" -print0)

# Existing git sync commands follow below
cd "$REPO_ROOT"
git add .
if [ "$changed" -eq 1 ] || ! git diff --cached --quiet; then
    git diff --cached --quiet || git commit -m "${1:-Update handouts and site}"
fi
git push

#!/usr/bin/env bash
set -e

echo "Checking for updated LaTeX handouts..."

find handouts -type f -name "*.tex" | while read -r texfile; do
    dir=$(dirname "$texfile")
    base=$(basename "$texfile" .tex)
    pdffile="$dir/$base.pdf"

    # Only compile if the PDF doesn't exist or the .tex file was modified more recently
    if [ ! -f "$pdffile" ] || [ "$texfile" -nt "$pdffile" ]; then
        echo "Compiling $texfile..."
        (
            cd "$dir"
            latexmk -pdf -interaction=nonstopmode -halt-on-error "$base.tex"
            latexmk -c "$base.tex"
        )
    fi
done

# Existing git sync commands follow below
git add .
git commit -m "${1:-Update handouts and site}"
git push

#!/bin/sh
# Build the book from its editable LaTeX source. No LyX or shell escape needed.
set -eu
src=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
out=${1:-"$src/build"}
mkdir -p "$out"
cd "$out"
export TEXINPUTS=".:${src}:${TEXINPUTS:-}" BIBINPUTS=".:${src}:${BIBINPUTS:-}"

# bibtopic calls its bibliography os01.1, not os01. The index and TOC can
# move pages, so stop only when the files that feed the next pass are stable.
previous=''
for pass in 1 2 3 4 5 6 7 8; do
    pdflatex -no-shell-escape -interaction=nonstopmode -file-line-error \
        -halt-on-error "$src/os01.tex"
    bibtex os01.1
    makeindex os01.idx
    current=$(cksum os01.aux os01.1.aux os01.1.bbl os01.toc os01.idx os01.ind)
    if [ "$previous" = "$current" ]; then
        if grep -Eq 'There were undefined (references|citations)|Citation .* undefined|Reference .* undefined' os01.log; then
            echo 'Unresolved references; inspect os01.log' >&2
            exit 1
        fi
        printf 'Built %s/os01.pdf\n' "$(pwd)"
        exit 0
    fi
    previous=$current
done
echo 'References or index did not stabilize; inspect os01.log' >&2
exit 1

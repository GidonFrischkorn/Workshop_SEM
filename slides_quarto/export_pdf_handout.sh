#!/usr/bin/env bash
# Export the rendered session decks to PDF via headless Chrome
# (tools/print_pdf.mjs; needs Node >= 22).
#   handout: each slide followed by a page with its speaker notes
#   slides:  one page per slide, final fragment state
# Usage: ./export_pdf_handout.sh [program] [deck ...]
#        ./export_pdf_handout.sh 2027-01            -> all decks of the program
#        ./export_pdf_handout.sh 2027-01 d2-am      -> one deck
set -euo pipefail
cd "$(dirname "$0")/.."
PROGRAM="${1:-2027-01}"; shift || true
SRC="_output/slides_quarto/sessions/$PROGRAM"
OUT="_output/pdf_handout/$PROGRAM"
NODE="${NODE:-$(command -v node)}"
mkdir -p "$OUT"

DECKS=("$@")
if [ ${#DECKS[@]} -eq 0 ]; then
  DECKS=($(cd "$SRC" && ls *.html | sed 's/\.html$//'))
fi

for deck in "${DECKS[@]}"; do
  echo "== $deck"
  "$NODE" slides_quarto/tools/print_pdf.mjs "$SRC/$deck.html" "$OUT/${deck}_handout.pdf" --handout
  "$NODE" slides_quarto/tools/print_pdf.mjs "$SRC/$deck.html" "$OUT/${deck}_slides.pdf"
done

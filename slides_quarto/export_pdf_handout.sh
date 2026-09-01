#!/usr/bin/env bash
# Phase D: export all rendered decks to PDF handouts via decktape.
# decktape drives headless Chrome over a local HTTP server (file:// breaks
# the OJS runtime, and reveal needs a server anyway). Slides print in their
# final fragment state; uncounted static-fallback slides stand in for the
# OJS demos; editable chrome is hidden via the navigator.webdriver hook in
# assets/uzh-badge.html.
# Usage: ./export_pdf_handout.sh [deck-basename ...]  (default: all 9 decks)
set -euo pipefail
cd "$(dirname "$0")"

OUT="../_output/pdf_handout"
SRV="../_output/slides_quarto"
PORT=8123
mkdir -p "$OUT"

python3 -m http.server "$PORT" --directory "$SRV" >/dev/null 2>&1 &
SERVER_PID=$!
trap 'kill $SERVER_PID 2>/dev/null' EXIT
sleep 1

DECKS=("$@")
if [ ${#DECKS[@]} -eq 0 ]; then
  DECKS=(01_WhySEM_ModelSpecification 02_CFA_FactorStructures
         03_ModelFitting_Evaluation 04_Mediation_Invariance_Troubleshooting
         05_BayesianSEM_Reporting 06_Assignment
         07A_RegressionAsSEM 07B_DAGs_CausalSEM 07D_BayesianSEM)
fi

for deck in "${DECKS[@]}"; do
  echo "== $deck"
  decktape reveal --size 1280x720 --pause 500 \
    "http://localhost:$PORT/$deck.html" "$OUT/$deck.pdf"
done

#!/usr/bin/env bash
# Fire up the workshop presentation: serve the rendered decks on
# localhost:8123 and open the deck list in the default browser.
# (file:// URLs break the OJS runtime — decks 03 and 07D need a server.)
# Usage: ./present.sh            -> opens the deck list
#        ./present.sh 03         -> opens the deck whose name starts with 03
set -euo pipefail
cd "$(dirname "$0")/../_output/slides_quarto"
PORT=8123

if ! lsof -ti tcp:$PORT >/dev/null 2>&1; then
  python3 -m http.server $PORT >/dev/null 2>&1 &
  disown
  sleep 1
fi

target=""
if [ $# -ge 1 ]; then
  target=$(ls "${1}"*.html 2>/dev/null | head -1 || true)
fi
open "http://localhost:$PORT/${target}"

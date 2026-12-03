#!/usr/bin/env bash
# Present the workshop: serve the rendered session decks on localhost:8123 and
# open one in the default browser. (The decks are self-contained HTML; the
# server is for the OJS demos, which need http:// rather than file://.)
# Usage: ./present.sh                 -> opens the folder listing of all decks
#        ./present.sh d2-am           -> opens sessions/<program>/d2-am.html
#        ./present.sh 00              -> opens the design-system reference deck
set -euo pipefail
cd "$(dirname "$0")/../_output/slides_quarto"
PORT=8123

if ! lsof -ti tcp:$PORT >/dev/null 2>&1; then
  python3 -m http.server $PORT >/dev/null 2>&1 &
  disown
  sleep 1
fi

target="sessions/"
if [ $# -ge 1 ]; then
  target=$(find sessions -name "${1}*.html" | sort | head -1 || true)
fi
open "http://localhost:$PORT/${target}"

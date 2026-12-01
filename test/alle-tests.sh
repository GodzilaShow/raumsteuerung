#!/usr/bin/env bash
# Alle Tests: Companion-Konfiguration, Tablet-Seite, Chaos.
# Die Mocks führen die Buttons aus Raum5_Companion.companionconfig aus.
# Voraussetzungen: node, python3 (oder python), Playwright global
# (`npm i -g playwright` mit eigenem Chromium oder `npm i -g playwright-core` – nutzt dann den installierten Edge).
set -uo pipefail
cd "$(dirname "$0")/.."
export NODE_PATH="${NODE_PATH:-$(npm root -g)}"
# Eigene Ports: Auf dem Raum-PC belegen der echte Companion (8000) und server.ps1 (8080) die Standardports.
# Liefen die Tests dort mit 8000/8080, drückten sie die Knöpfe im ECHTEN Raum.
export API_PORT="${API_PORT:-8100}" PAGE_PORT="${PAGE_PORT:-8180}"
if (exec 3<>/dev/tcp/127.0.0.1/"$API_PORT") 2>/dev/null; then
  echo "Port $API_PORT ist schon belegt (echter Companion oder alter Mock?) - Abbruch, damit kein echtes Gerät geschaltet wird."; exit 1
fi
# Windows: "python3" ist oft nur der Store-Platzhalter -> das erste Python nehmen, das wirklich läuft
PY=""
for p in python3 python py; do
  if command -v "$p" >/dev/null 2>&1 && "$p" -c 'import sys' >/dev/null 2>&1; then PY="$p"; break; fi
done
node test/mock-companion.js --config Raum5_Companion.companionconfig > /dev/null 2>&1 & M1=$!
trap 'kill $M1 2>/dev/null' EXIT
sleep 1
rc=0
echo "== Companion-Konfiguration"
if [ -n "$PY" ]; then "$PY" -I test/check-companion-config.py | tail -1 || rc=1; else echo "übersprungen: kein Python gefunden"; rc=1; fi
if node -e "try{require('playwright')}catch(e){require('playwright-core')}" >/dev/null 2>&1; then
  echo "== Tablet-Seite";             node test/functional.js | tail -1 || rc=1
  echo "== Chaos (Störungen + Zufallsbedienung)"; node test/chaos.js | tail -1 || rc=1
else
  echo "== Tablet-Seite / Chaos: übersprungen – Playwright fehlt (npm i -g playwright-core)"; rc=1
fi
exit $rc

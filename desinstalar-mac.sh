#!/bin/bash
# Devuelve la forma de pegar que tenía Handy antes. No borra tu lista de palabras.
set -euo pipefail
AJUSTES="${AJUSTES:-$HOME/Library/Application Support/com.pais.handy/settings_store.json}"
DESTINO="${DESTINO:-$HOME/Library/Application Support/HandyCorrector}"
AQUI="$(cd "$(dirname "$0")" && pwd)"
[ -f "$AJUSTES" ] || { echo "No encontré los ajustes de Handy. No cambié nada."; exit 1; }
osascript -l JavaScript "$AQUI/mac/ajustes.js" revisar "$AJUSTES" >/dev/null
ABIERTO=no
if pgrep -xi handy >/dev/null; then ABIERTO=si; pkill -xi handy || true; sleep 2; fi
BIEN=si
osascript -l JavaScript "$AQUI/mac/ajustes.js" quitar "$AJUSTES" "$DESTINO/ajustes-de-handy-antes.json" || BIEN=no
[ "$ABIERTO" = si ] && open -a Handy
[ "$BIEN" = si ] || exit 1
echo "Listo. Handy vuelve a pegar como antes."

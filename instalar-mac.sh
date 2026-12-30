#!/bin/bash
# Instala el corrector y lo conecta a Handy. Solo Mac.
set -euo pipefail
AJUSTES="${AJUSTES:-$HOME/Library/Application Support/com.pais.handy/settings_store.json}"
DESTINO="${DESTINO:-$HOME/Library/Application Support/HandyCorrector}"
AQUI="$(cd "$(dirname "$0")" && pwd)"
[ "$(uname)" = Darwin ] || { echo "Este instalador es para Mac. En Windows usa instalar.ps1."; exit 1; }
[ -f "$AJUSTES" ] || { echo "No encontré los ajustes de Handy. Instala Handy, ábrelo una vez, haz un dictado y vuelve a intentar."; exit 1; }

mkdir -p "$DESTINO"
cat "$AQUI/mac/HandyCorrector.sh" > "$DESTINO/HandyCorrector.sh"
cat "$AQUI/mac/corrector.js" > "$DESTINO/corrector.js"
chmod 755 "$DESTINO/HandyCorrector.sh"
# Si ya tenías tu lista, no se toca.
[ -f "$DESTINO/palabras.txt" ] || cat "$AQUI/palabras.txt" > "$DESTINO/palabras.txt"

ESTADO="$(osascript -l JavaScript "$AQUI/mac/ajustes.js" revisar "$AJUSTES")"
ABIERTO=no
PID="$(pgrep -xi handy | head -1 || true)"
if [ -n "$PID" ]; then
  ABIERTO=si
  APP="$(ps -o comm= -p "$PID" | sed 's|/Contents/MacOS/.*||')"
  pkill -xi handy || true; sleep 2
fi
# Al reinstalar no se pisa la copia de cómo estaba Handy antes.
if [ "$ESTADO" = no ] || [ ! -f "$DESTINO/ajustes-de-handy-antes.json" ]; then cp "$AJUSTES" "$DESTINO/ajustes-de-handy-antes.json"; fi
BIEN=si
osascript -l JavaScript "$AQUI/mac/ajustes.js" poner "$AJUSTES" "$DESTINO/HandyCorrector.sh" || BIEN=no
if [ "$ABIERTO" = si ]; then open "$APP"; fi
[ "$BIEN" = si ] || exit 1
echo "Listo. Tu lista de palabras está en: $DESTINO/palabras.txt"
[ "$ABIERTO" = si ] || echo "Abre Handy para usarlo."

#!/bin/bash
# Pega en TextEdit y comprueba el texto y que se conserve lo que estaba copiado.
set -euo pipefail
export LANG=en_US.UTF-8
limite() { perl -e 'alarm shift; exec @ARGV' "$@"; }
D="$(mktemp -d)/Prueba ñ"; mkdir -p "$D"; cp mac/HandyCorrector.sh mac/corrector.js palabras.txt "$D/"; chmod +x "$D/HandyCorrector.sh"
printf 'lo que tenía copiado' | pbcopy
: > /tmp/hoja.txt; open -a TextEdit /tmp/hoja.txt; sleep 5
limite 15 osascript -e 'tell application "TextEdit" to activate' || echo 'activar: sin respuesta'
sleep 2
echo 'corrector:'; time limite 20 env -u LANG "$D/HandyCorrector.sh" 'Hoy abrí cloud code, ¿cierto? Mañana go high level: ñandú 😀 "comillas" y $HOME.'
sleep 1; screencapture -x /tmp/pantalla.png || true
[ "$(pbpaste)" = 'lo que tenía copiado' ] && echo 'Portapapeles conservado'
echo 'leer:'; limite 15 osascript -e 'tell application "TextEdit" to get text of document 1' | tee /tmp/r
printf 'Hoy abrí Claude Code, ¿cierto? Mañana GoHighLevel: ñandú 😀 "comillas" y $HOME.\n' | diff /tmp/r -

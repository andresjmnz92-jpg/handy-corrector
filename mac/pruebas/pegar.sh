#!/bin/bash
# Pega en TextEdit y comprueba el texto y que se conserve lo que estaba copiado.
set -euo pipefail
export LANG=en_US.UTF-8
limite() { perl -e 'alarm shift; exec @ARGV' "$@"; }
D="$(mktemp -d)/Prueba ñ"; mkdir -p "$D"; cp mac/HandyCorrector.sh mac/corrector.js palabras.txt "$D/"; chmod +x "$D/HandyCorrector.sh"
printf 'lo que tenía copiado' | pbcopy
: > /tmp/hoja.txt; open -a TextEdit /tmp/hoja.txt; sleep 5
echo 'corrector:'; time limite 20 env -u LANG "$D/HandyCorrector.sh" 'Hoy abrí cloud code, ¿cierto? Mañana go high level: ñandú 😀 "comillas" y $HOME.'
sleep 1; screencapture -x /tmp/pantalla.png || true
[ "$(pbpaste)" = 'lo que tenía copiado' ] && echo 'Portapapeles conservado'
# Guarda con Comando+S y lee el archivo.
limite 15 osascript -l JavaScript -e 'ObjC.import("CoreGraphics"); for (const a of [true, false]) { const e = $.CGEventCreateKeyboardEvent($(), 1, a); $.CGEventSetFlags(e, 0x100000); $.CGEventPost(0, e); delay(0.05); }'
sleep 3; echo 'leer:'; cat /tmp/hoja.txt; echo
printf 'Hoy abrí Claude Code, ¿cierto? Mañana GoHighLevel: ñandú 😀 "comillas" y $HOME.' | diff /tmp/hoja.txt -

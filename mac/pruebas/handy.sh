#!/bin/bash
# Instala Handy de verdad, conecta el corrector, reinicia Handy y comprueba que respete el ajuste.
set -euo pipefail
S="$HOME/Library/Application Support/com.pais.handy/settings_store.json"
V='osascript -l JavaScript mac/ajustes.js revisar'
gh release download v0.10.3 -R cjpais/Handy -p '*aarch64.dmg' -O /tmp/h.dmg
hdiutil attach -quiet -nobrowse -mountpoint /tmp/h /tmp/h.dmg; cp -R /tmp/h/Handy.app /Applications/; hdiutil detach -quiet /tmp/h
open /Applications/Handy.app; for i in $(seq 30); do [ -f "$S" ] && break; sleep 1; done; sleep 4; ls -l "$S"; pgrep -xil handy
grep -oE '"(paste_method|external_script_path)" *: *[^,}]*' "$S"; cp "$S" /tmp/antes.json
bash instalar-mac.sh; sleep 6; pgrep -xil handy; [ "$($V "$S")" = puesto ]
bash instalar-mac.sh; sleep 6; [ "$($V "$S")" = puesto ]
grep -oE '"(paste_method|external_script_path)" *: *[^,}]*' "$S"
bash desinstalar-mac.sh; sleep 4; [ "$($V "$S")" = no ]
grep -oE '"(paste_method|external_script_path)" *: *[^,}]*' "$S"
diff <(grep -oE '"(paste_method|external_script_path)" *: *[^,}]*' /tmp/antes.json) <(grep -oE '"(paste_method|external_script_path)" *: *[^,}]*' "$S")
pkill -xi handy || true

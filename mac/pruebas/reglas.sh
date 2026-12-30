#!/bin/bash
# Las reglas dan lo mismo que en Windows, sin idioma configurado y en una ruta con tilde.
set -euo pipefail
T="$(mktemp -d)/Prueba ñ"; mkdir -p "$T"; cp mac/HandyCorrector.sh mac/corrector.js palabras.txt "$T/"; chmod +x "$T/HandyCorrector.sh"
env -i "$T/HandyCorrector.sh" --prueba "$PWD/ejemplos.txt" | tee "$T/a"
diff "$T/a" - <<'X'
Quiero que Claude Code me ayude con GoHighLevel.
Le pregunté a ChatGPT cómo conectar n8n.
El dominio está en Cloudflare, no en Google Cloud.
Uso Adobe Creative Cloud y cloud computing en el código del computador, ¿cierto?
X
printf 'si corre => Sikorre # mi marca\r\nc++ => C++\nchat (gpt => ChatGPT\nprecio => US$0 $&\n\\bfoo(?= bar)\\b => FOO\nano => X\n' > "$T/palabras.txt"
printf 'Si corre vende. si corremos. uso c++ y chat (gpt, precio foo bar ñano 😀 "a"\n' > "$T/e"
env -i "$T/HandyCorrector.sh" --prueba "$T/e" | tee "$T/a"
printf 'Sikorre vende. si corremos. uso C++ y ChatGPT, US$0 $& FOO bar ñano 😀 "a"\n' | diff "$T/a" -

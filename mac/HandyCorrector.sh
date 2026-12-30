#!/bin/sh
# Handy llama a este archivo con el texto dictado.
exec /usr/bin/osascript -l JavaScript "$(dirname "$0")/corrector.js" "$@"

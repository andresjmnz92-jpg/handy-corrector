# El prompt

Úsalo con **Claude Code** o **Codex**, que pueden trabajar en tu computador. Copia todo lo que está en el cuadro y pégalo.

```text
Quiero dictar con Handy y que escriba bien los nombres que uso: marcas, herramientas y personas.

Usa este proyecto: https://github.com/andresjmnz92-jpg/handy-corrector
Mira si tengo Windows o Mac y usa solo los archivos de mi sistema:
- Windows: HandyCorrector.cs, instalar.ps1 y desinstalar.ps1. La carpeta instalada es %LOCALAPPDATA%\HandyCorrector y los datos de Handy están en %APPDATA%\com.pais.handy
- Mac: mac/corrector.js, instalar-mac.sh y desinstalar-mac.sh. La carpeta instalada es ~/Library/Application Support/HandyCorrector y los datos de Handy están en ~/Library/Application Support/com.pais.handy

Lee primero README.md y esos archivos, y dime en pocas líneas qué van a cambiar en mi computador.

Haz esto en orden:

1. Revisa si tengo Handy. Si no, dame el enlace oficial (https://handy.computer) y espera a que lo instale, baje un modelo y haga un dictado de prueba.
2. Pregúntame qué palabras me escribe mal y cómo van. Si te doy permiso, busca más en el historial de Handy, el archivo history.db. Ábrelo solo para leer. Antes de pedirme permiso, avísame que lo que leas ahí se envía a la empresa de la IA que estoy usando.
3. Descarga el proyecto. Agrega mis palabras a palabras.txt, una regla por línea: lo que oye mal => lo correcto.
4. Cuida las palabras normales. Si lo que oye mal también es una frase común, haz la regla más precisa o pregúntame. Por ejemplo, "si corre" puede ser mi marca o una frase normal.
5. Pídeme permiso y corre el instalador. Si Handy está abierto, lo cierra y lo vuelve a abrir.
6. Si yo ya tenía una lista palabras.txt en la carpeta instalada, el instalador no la cambia. Agrega ahí las reglas nuevas.
7. Prueba desde la carpeta instalada. En Windows: HandyCorrector.exe --prueba entrada.txt salida.txt. En Mac: ./HandyCorrector.sh --prueba entrada.txt, con la ruta completa del archivo; muestra el resultado en la Terminal. Usa frases con mis palabras y también frases normales que no deben cambiar. Muéstrame el antes y el después.
8. Pídeme que dicte una frase real. No digas que quedó listo hasta que yo confirme que salió bien. En Mac, si no se escribe nada, revisa conmigo que Handy tenga el permiso de Accesibilidad.

Reglas:
- No muestres ni copies las claves que haya en settings_store.json.
- No publiques mi historial, mis audios ni mis ajustes.
- Si algo falla, corre el desinstalador para dejar Handy como estaba y dime qué pasó.
```

## Para agregar palabras después

```text
Handy me escribe "[COMO SALE MAL]" cuando digo "[COMO VA]".
Agrega la regla en palabras.txt (en Windows está en %LOCALAPPDATA%\HandyCorrector; en Mac, en ~/Library/Application Support/HandyCorrector), pruébala con --prueba y revisa que no dañe frases normales.
```

## Si usas el chat normal de Claude o ChatGPT

El chat de la página no puede instalar nada en tu computador. Instala con los pasos del [README](README.md) y pídele solo las reglas:

```text
Escribe reglas para un archivo palabras.txt. Cada línea es: lo que oye mal => texto correcto. Cambia palabras completas y no distingue mayúsculas.
Ejemplo: cloud code => Claude Code
Solo si hace falta más precisión, usa a la izquierda una expresión regular sencilla, que sirva en .NET y en ICU.
Mis palabras: Handy escribe "[COMO SALE MAL]" y debe ser "[COMO VA]".
Avísame si alguna regla puede dañar una frase normal en español.
```

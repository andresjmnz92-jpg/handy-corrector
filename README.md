# Handy Corrector

[Handy](https://handy.computer) es un programa gratis para dictar: hablas y escribe por ti. Pero suele fallar con los nombres. Este corrector los arregla antes de que aparezcan en la pantalla.

| Handy oye | Sale escrito |
|---|---|
| Quiero que cloud code me ayude con go high level. | Quiero que Claude Code me ayude con GoHighLevel. |
| Le pregunté a chat gpd cómo conectar ene ocho ene. | Le pregunté a ChatGPT cómo conectar n8n. |
| El dominio está en cloud flare, no en Google Cloud. | El dominio está en Cloudflare, no en Google Cloud. |

El corrector no usa IA ni internet. No guarda lo que dices. Funciona en Windows y en Mac.

## Instálalo con IA

Copia el [prompt](PROMPT.md) y pégalo en Claude Code o Codex. Te ayuda con la instalación y con tu lista de palabras.

## Instálalo a mano en Windows

1. Instala [Handy](https://handy.computer), baja un modelo y haz un dictado de prueba.
2. [Descarga este proyecto](https://github.com/andresjmnz92-jpg/handy-corrector/archive/refs/heads/main.zip) y extrae el ZIP.
3. Abre la carpeta donde está `instalar.ps1`. Haz clic en la barra de la dirección, escribe `powershell` y pulsa Enter.
4. Pega esto y pulsa Enter:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\instalar.ps1
   ```

5. Dicta: «Quiero usar Claude Code y GoHighLevel».

El instalador arma el programa en tu computador con una herramienta que ya trae Windows, guarda una copia de los ajustes de Handy y lo reinicia. Aquí no hay ningún `.exe`: puedes leer [todo el código](HandyCorrector.cs) antes de usarlo.

## Instálalo a mano en Mac

1. Instala [Handy](https://handy.computer), baja un modelo y haz un dictado de prueba. Dale el permiso de **Accesibilidad** cuando lo pida.
2. [Descarga este proyecto](https://github.com/andresjmnz92-jpg/handy-corrector/archive/refs/heads/main.zip) y abre el ZIP.
3. Abre la app **Terminal**. Escribe `cd ` (con el espacio), arrastra la carpeta del proyecto a la ventana y pulsa Enter.
4. Pega esto y pulsa Enter:

   ```bash
   bash instalar-mac.sh
   ```

5. Dicta: «Quiero usar Claude Code y GoHighLevel».

No instala nada más: usa herramientas que ya trae el Mac. Guarda una copia de los ajustes de Handy y, si estaba abierto, lo reinicia. Puedes leer [todo el código](mac/corrector.js) antes de usarlo.

**Si no se escribe nada,** pulsa Comando + V: el texto queda copiado. Luego revisa que Handy esté activado en **Ajustes del Sistema > Privacidad y seguridad > Accesibilidad**.

## Agrega tus palabras

En Windows, pulsa Windows + R, pega esto y dale Enter:

```text
notepad %LOCALAPPDATA%\HandyCorrector\palabras.txt
```

En Mac, pega esto en la Terminal:

```bash
open -e "$HOME/Library/Application Support/HandyCorrector/palabras.txt"
```

Escribe una regla por línea y guarda:

```text
si corre => Sikorre
```

A la izquierda va lo que Handy oye mal; a la derecha, lo que debe escribir. Cambia palabras completas y funciona desde el siguiente dictado.

**Ojo con las frases normales.** Esa regla también cambia «si corre rápido». Si la palabra equivocada es común, pídele a la IA una regla más precisa.

## Cómo funciona

1. Handy pasa tu voz a texto.
2. Le entrega el texto a este programa.
3. El programa aplica las reglas de `palabras.txt`.
4. Escribe el resultado donde tengas el cursor.

## ¿Y las «Palabras personalizadas» de Handy?

Pruébalas primero: están en **Avanzado**. A mí no me alcanzaron. Con Parakeet Ultra, Handy le pasa la lista al modelo y [se salta su propio corrector](https://github.com/cjpais/Handy/blob/bd77b22ee33231114da09aff91b37810b9d0e955/src-tauri/src/managers/transcription.rs#L1724). Mi marca siguió saliendo mal.

## Lo que debes saber

- **Handy solo muestra esta opción en Linux.** En Windows y en Mac también está, pero hay que activarla en el archivo de ajustes, y eso hace el instalador. Una actualización de Handy podría dañarla.
- **Windows:** lo probé dictando en Windows 10 con Handy 0.10.3 y Parakeet Ultra. No lo he probado en Windows 11.
- **Mac:** lo probé en macOS 15 y 26, en computadores de GitHub, con Handy 0.10.3: instala, corrige, pega y se quita. Falta probarlo dictando con un micrófono.
- Arregla palabras de tu lista, no frases mal dichas.
- En Windows, si dictas en una ventana abierta como administrador, puede que no se escriba nada. El texto queda en el historial de Handy.
- No borres la carpeta `HandyCorrector` mientras lo uses. Está en `%LOCALAPPDATA%` en Windows y en `~/Library/Application Support` en Mac. Handy dejaría de escribir.
- Ahí queda la copia de tus ajustes. Si pusiste claves en Handy, también están en esa copia: no la compartas.

## Quitarlo

En Windows:

```powershell
powershell -ExecutionPolicy Bypass -File .\desinstalar.ps1
```

En Mac:

```bash
bash desinstalar-mac.sh
```

También puedes ir en Handy a **Avanzado > Método de pegado** y escoger **Portapapeles**.

---

Hecho por [Andrés Jiménez](https://sikorre.com), con ayuda de Claude. Handy es un proyecto de [CJ Pais](https://github.com/cjpais/Handy); este corrector no es oficial. Licencia [MIT](LICENSE).

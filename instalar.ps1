# Arma el corrector en tu computador y lo conecta a Handy. Solo Windows.
param(
  [string]$Ajustes = "$env:APPDATA\com.pais.handy\settings_store.json",
  [string]$Destino = "$env:LOCALAPPDATA\HandyCorrector",
  [switch]$SinReiniciar
)
$ErrorActionPreference = 'Stop'
$utf8 = New-Object System.Text.UTF8Encoding($false)
if (-not $PSBoundParameters.ContainsKey('Ajustes')) {
  $h = Get-Process handy -ErrorAction SilentlyContinue | Where-Object Path | Select-Object -First 1
  if ($h) {
    $portatil = Join-Path (Split-Path $h.Path) 'Data\settings_store.json'
    if (Test-Path $portatil) { $Ajustes = $portatil }
  }
}
if (-not (Test-Path $Ajustes)) { throw "No encontré los ajustes de Handy. Instala Handy, ábrelo una vez, haz un dictado y vuelve a intentar." }

$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if (-not (Test-Path $csc)) { throw "No encontré el compilador de .NET Framework 4 en $csc" }

New-Item -ItemType Directory -Force $Destino | Out-Null
$exe = Join-Path $Destino 'HandyCorrector.exe'
& $csc -nologo -target:winexe -codepage:65001 "-out:$exe" (Join-Path $PSScriptRoot 'HandyCorrector.cs')
if ($LASTEXITCODE -ne 0) { throw 'No se pudo armar el programa.' }

# Si ya tenías tu lista, no se toca.
$lista = Join-Path $Destino 'palabras.txt'
if (-not (Test-Path $lista)) { Copy-Item (Join-Path $PSScriptRoot 'palabras.txt') $lista }

$abierto = $null
if (-not $SinReiniciar) {
  $p = Get-Process handy -ErrorAction SilentlyContinue
  if ($p) { $abierto = ($p | Where-Object Path | Select-Object -First 1).Path; $p | Stop-Process -Force; Start-Sleep 2 }
}
try {
  $texto = [IO.File]::ReadAllText($Ajustes)
  if ($texto -notmatch '"paste_method"\s*:\s*"[^"]*"' -or $texto -notmatch '"external_script_path"\s*:\s*(null|"[^"]*")') {
    throw 'Esta versión de Handy guarda los ajustes de otra forma. No cambié nada.'
  }
  $copia = Join-Path $Destino 'ajustes-de-handy-antes.json'
  $ruta = ConvertTo-Json $exe
  # Al reinstalar no se pisa la copia de cómo estaba Handy antes.
  if (-not ($texto.Contains($ruta) -and (Test-Path $copia))) { Copy-Item $Ajustes $copia -Force }
  $texto = [regex]::Replace($texto, '("paste_method"\s*:\s*)"[^"]*"', { param($m) $m.Groups[1].Value + '"external_script"' })
  $texto = [regex]::Replace($texto, '("external_script_path"\s*:\s*)(null|"[^"]*")', { param($m) $m.Groups[1].Value + $ruta })
  $null = $texto | ConvertFrom-Json
  [IO.File]::WriteAllText($Ajustes, $texto, $utf8)
} finally { if ($abierto) { Start-Process $abierto } }

Write-Host "Listo. Tu lista de palabras está en: $lista"
if (-not $abierto -and -not $SinReiniciar) { Write-Host 'Abre Handy para usarlo.' }

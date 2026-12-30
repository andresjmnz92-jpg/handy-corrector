# Devuelve la forma de pegar que tenía Handy antes. No borra tu lista de palabras.
param(
  [string]$Ajustes = "$env:APPDATA\com.pais.handy\settings_store.json",
  [string]$Destino = "$env:LOCALAPPDATA\HandyCorrector",
  [switch]$SinReiniciar
)
$ErrorActionPreference = 'Stop'
$reMetodo = '("paste_method"\s*:\s*)("[^"]*")'
$reRuta = '("external_script_path"\s*:\s*)(null|"[^"]*")'
$h = Get-Process handy -ErrorAction SilentlyContinue | Where-Object Path | Select-Object -First 1
if ($h -and -not $PSBoundParameters.ContainsKey('Ajustes')) {
  $portatil = Join-Path (Split-Path $h.Path) 'Data\settings_store.json'
  if (Test-Path $portatil) { $Ajustes = $portatil }
}
if (-not (Test-Path $Ajustes)) { throw 'No encontré los ajustes de Handy. No cambié nada.' }

# Lo que había antes; si no hay copia, Ctrl+V.
$metodo = '"ctrl_v"'; $ruta = 'null'
$copia = Join-Path $Destino 'ajustes-de-handy-antes.json'
if (Test-Path $copia) {
  $antes = [IO.File]::ReadAllText($copia)
  $m = [regex]::Match($antes, $reMetodo); $r = [regex]::Match($antes, $reRuta)
  if ($m.Success -and $r.Success -and -not $r.Groups[2].Value.Contains('HandyCorrector.exe')) { $metodo = $m.Groups[2].Value; $ruta = $r.Groups[2].Value }
}

$abierto = $null
if (-not $SinReiniciar -and $h) { $abierto = $h.Path; Get-Process handy | Stop-Process -Force; Start-Sleep 2 }
try {
  $texto = [IO.File]::ReadAllText($Ajustes)
  if ($texto -notmatch $reMetodo -or $texto -notmatch $reRuta) { throw 'Esta versión de Handy guarda los ajustes de otra forma. No cambié nada.' }
  $texto = [regex]::Replace($texto, $reMetodo, { param($x) $x.Groups[1].Value + $metodo })
  $texto = [regex]::Replace($texto, $reRuta, { param($x) $x.Groups[1].Value + $ruta })
  $null = $texto | ConvertFrom-Json
  [IO.File]::WriteAllText($Ajustes, $texto, (New-Object System.Text.UTF8Encoding($false)))
} finally { if ($abierto) { Start-Process $abierto } }
Write-Host "Listo. Handy vuelve a pegar como antes ($($metodo.Trim('"')))."

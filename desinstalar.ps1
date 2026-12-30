# Devuelve Handy a su forma normal de pegar (Ctrl+V). No borra tu lista de palabras.
param([string]$Ajustes = "$env:APPDATA\com.pais.handy\settings_store.json", [switch]$SinReiniciar)
$ErrorActionPreference = 'Stop'
$abierto = $null
if (-not $SinReiniciar) {
  $p = Get-Process handy -ErrorAction SilentlyContinue
  if ($p) { $abierto = ($p | Where-Object Path | Select-Object -First 1).Path; $p | Stop-Process -Force; Start-Sleep 2 }
}
try {
  $texto = [IO.File]::ReadAllText($Ajustes)
  $texto = [regex]::Replace($texto, '("paste_method"\s*:\s*)"[^"]*"', { param($m) $m.Groups[1].Value + '"ctrl_v"' })
  $texto = [regex]::Replace($texto, '("external_script_path"\s*:\s*)(null|"[^"]*")', { param($m) $m.Groups[1].Value + 'null' })
  $null = $texto | ConvertFrom-Json
  [IO.File]::WriteAllText($Ajustes, $texto, (New-Object System.Text.UTF8Encoding($false)))
} finally { if ($abierto) { Start-Process $abierto } }
Write-Host 'Listo. Handy vuelve a pegar con Ctrl+V.'

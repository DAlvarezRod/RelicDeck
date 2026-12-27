# Busca datos personales antes de publicar. No muestra lo que encuentra: solo dónde está.
$Raiz = Split-Path $PSScriptRoot
$reglas = [ordered]@{
  'IP de una red local' = '\b(192\.168|10\.\d{1,3}|172\.(1[6-9]|2\d|3[01]))\.\d{1,3}\.\d{1,3}\b'
  'Dirección MAC'       = '\b([0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}\b'
  'Carpeta de usuario'  = '(?i)[a-z]:\\{1,2}users\\{1,2}[^\\%\s"]+'
  'Correo'              = '[A-Za-z0-9._+-]+@[A-Za-z0-9-]+\.[A-Za-z]{2,}'
  'Clave o token'       = 'gh[pousr]_[A-Za-z0-9]{20}|github_pat_|sk-[A-Za-z0-9_-]{16}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30}|-----BEGIN [A-Z ]*PRIVATE KEY|01000000d08c9ddf'
}
$permitidos = '192.168.1.50', 'peter.hull@oikoi.com'
$n = 0
$privados = 'config.json', 'config.json.nuevo', 'config.anterior.json', '*.clave', '*.log'
foreach ($f in Get-ChildItem $Raiz -Recurse -File -Force | Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' -and $_.FullName -ne $PSCommandPath }) {
  $r = $f.FullName.Substring($Raiz.Length + 1)
  if (@($privados | Where-Object { $f.Name -like $_ }).Count) { Write-Host "  $r`: archivo personal. Git lo ignora, pero no lo subas a mano" -ForegroundColor Yellow; continue }
  if ($f.Extension -in '.png', '.woff', '.woff2') { continue }
  $i = 0
  foreach ($l in [IO.File]::ReadAllLines($f.FullName)) {
    $i++
    foreach ($k in $reglas.Keys) { foreach ($m in [regex]::Matches($l, $reglas[$k])) { if ($m.Value -notin $permitidos) { $n++; Write-Host "  $r`:$i  $k" -ForegroundColor Red } } }
  }
}
if ($n) { Write-Host "$n cosas por revisar antes de publicar" -ForegroundColor Red; exit 1 }
Write-Host 'No encontré datos personales en los archivos del proyecto.' -ForegroundColor Green

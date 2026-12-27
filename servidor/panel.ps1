# RelicDeck - Copyright 2026 David Esteban Álvarez Rodríguez
# Licencia Apache 2.0. Consulta LICENSE y NOTICE.
#
# Servidor del panel (Windows PowerShell 5.1). Solo ejecuta los botones de config.json:
# el dispositivo manda el número del botón, nunca una orden libre.
param(
  [switch]$NoAbrir,
  [int]$Puerto = 8780,
  # Estos dos solo los usan las pruebas.
  [string]$Datos = (Split-Path $PSScriptRoot),
  [string]$Sistema = (Join-Path $PSScriptRoot 'windows.ps1')
)
$ErrorActionPreference = 'Stop'
. $Sistema
. (Join-Path $PSScriptRoot 'config.ps1')

$Web = Join-Path (Split-Path $PSScriptRoot) 'web'
$Local = "http://localhost:$Puerto"
$ArchivoConfig = Join-Path $Datos 'config.json'
$ArchivoCodigo = Join-Path $Datos 'panel.clave'
$ArchivoObs = Join-Path $Datos 'obs.clave'

# ---------- Configuracion: se vuelve a leer sola cuando cambia el archivo ----------
$script:Panel = $null
$script:ErrorConfig = ''
$script:FechaConfig = $null
function Update-Config {
  if (-not (Test-Path -LiteralPath $ArchivoConfig)) { Copy-Item (Join-Path (Split-Path $PSScriptRoot) 'config.ejemplo.json') $ArchivoConfig }
  $fecha = (Get-Item -LiteralPath $ArchivoConfig).LastWriteTimeUtc
  if ($fecha -eq $script:FechaConfig) { return }
  try {
    $script:Panel = ConvertTo-Panel ([IO.File]::ReadAllText($ArchivoConfig))
    $script:ErrorConfig = ''
  } catch {
    $script:ErrorConfig = "$($_.Exception.Message)"
    Write-Host "  config.json: $script:ErrorConfig" -ForegroundColor Yellow
    # Sin una configuracion buena anterior, se usa la de ejemplo para que el panel siga vivo.
    if (-not $script:Panel) { $script:Panel = ConvertTo-Panel ([IO.File]::ReadAllText((Join-Path (Split-Path $PSScriptRoot) 'config.ejemplo.json'))) }
  }
  $script:FechaConfig = $fecha
}

function Save-Config([string]$Texto) {
  $null = ConvertTo-Panel $Texto
  if (Test-Path -LiteralPath $ArchivoConfig) { Copy-Item -LiteralPath $ArchivoConfig (Join-Path $Datos 'config.anterior.json') -Force }
  $nuevo = "$ArchivoConfig.nuevo"
  [IO.File]::WriteAllText($nuevo, $Texto, (New-Object Text.UTF8Encoding $false))
  Move-Item -LiteralPath $nuevo $ArchivoConfig -Force
  $script:FechaConfig = $null
  Update-Config
}

# ---------- Codigo de conexion y firma ----------
function Get-Hex([byte[]]$b) { [BitConverter]::ToString($b).Replace('-', '').ToLowerInvariant() }
function Get-Sha256([byte[]]$b) { $h = [Security.Cryptography.SHA256]::Create(); try { , $h.ComputeHash($b) } finally { $h.Dispose() } }
function Get-Ahora { [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds() }

function New-Codigo {
  # 16 caracteres de un alfabeto de 32: 80 bits al azar. Sin I, L, O ni U para no confundirse.
  $letras = '0123456789ABCDEFGHJKMNPQRSTVWXYZ'
  $b = New-Object byte[] 16
  $r = [Security.Cryptography.RandomNumberGenerator]::Create()
  try { $r.GetBytes($b) } finally { $r.Dispose() }
  Save-Secreto $ArchivoCodigo (-join ($b | ForEach-Object { $letras[$_ -band 31] }))
}
function Set-Clave {
  if (-not (Test-Path -LiteralPath $ArchivoCodigo)) { New-Codigo }
  $script:Codigo = Read-Secreto $ArchivoCodigo
  $script:Clave = Get-Sha256 ([Text.Encoding]::UTF8.GetBytes("relicdeck-v1|$script:Codigo"))
}

$Inicio = Get-Ahora
$script:Usados = @{}
# Devuelve '' si la firma vale; si no, el motivo: 'codigo' u 'hora'.
function Test-Firma($q, [byte[]]$Cuerpo) {
  $t = 0L; $n = $q.Headers['X-N']; $f = $q.Headers['X-F']
  if (-not [long]::TryParse($q.Headers['X-T'], [ref]$t) -or $n -cnotmatch '^[0-9a-f]{32}$' -or $f -cnotmatch '^[0-9a-f]{64}$') { return 'codigo' }
  $texto = "$($q.HttpMethod)`n$($q.Url.AbsolutePath)`n$t`n$n`n$(Get-Hex (Get-Sha256 $Cuerpo))"
  $h = New-Object Security.Cryptography.HMACSHA256 -ArgumentList (, $script:Clave)
  try { $bien = Get-Hex $h.ComputeHash([Text.Encoding]::UTF8.GetBytes($texto)) } finally { $h.Dispose() }
  $dif = 0
  for ($i = 0; $i -lt 64; $i++) { $dif = $dif -bor ([int]$bien[$i] -bxor [int]$f[$i]) }
  if ($dif) { return 'codigo' }
  $ahora = Get-Ahora
  # Tampoco vale una orden anterior al arranque: al reiniciar se olvida cuales se usaron.
  if ([Math]::Abs($ahora - $t) -gt 30000 -or $t -lt $Inicio -or $script:Usados.ContainsKey($n)) { return 'hora' }
  foreach ($v in @($script:Usados.Keys)) { if ($ahora - $script:Usados[$v] -gt 90000) { $script:Usados.Remove($v) } }
  $script:Usados[$n] = $ahora
  ''
}

# ---------- Direcciones y dispositivos ----------
function Get-Direcciones {
  if (-not $script:EnRed) { return @() }
  $ips = @()
  foreach ($r in [Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()) {
    if ($r.OperationalStatus -ne 'Up' -or $r.NetworkInterfaceType -eq 'Loopback') { continue }
    $p = $r.GetIPProperties()
    # Con puerta de enlace: descarta las redes internas de maquinas virtuales.
    if (-not @($p.GatewayAddresses | Where-Object { $_.Address.AddressFamily -eq 'InterNetwork' -and "$($_.Address)" -ne '0.0.0.0' }).Count) { continue }
    $ips += @($p.UnicastAddresses | Where-Object { $_.Address.AddressFamily -eq 'InterNetwork' } | ForEach-Object { "http://$($_.Address):$Puerto" })
  }
  $ips
}
$script:Dispositivos = @{}
function Add-Dispositivo($q) {
  $u = "$($q.UserAgent)"
  $que = if ($u -match 'iPhone') { 'iPhone' } elseif ($u -match 'iPad') { 'iPad' } elseif ($u -match 'Android (\d+(\.\d+)*)') { "Android $($Matches[1])" } elseif ($u -match 'Windows') { 'Windows' } else { 'Otro dispositivo' }
  $script:Dispositivos["$($q.RemoteEndPoint.Address)"] = @{ nombre = $que; visto = (Get-Ahora) }
}

# ---------- Estado y botones ----------
$script:Grabando = $false
$script:ObsRevisado = [datetime]::MinValue
$script:Musica = $null
$script:MusicaRevisada = [datetime]::MinValue
function Get-Estado {
  if (((Get-Date) - $script:ObsRevisado).TotalSeconds -ge 5) {
    $script:ObsRevisado = Get-Date
    $script:Grabando = $false
    if (@($script:Panel.acciones.Values | Where-Object { $_.tipo -eq 'obs' }).Count -and (Test-Obs)) { try { $script:Grabando = Invoke-Obs 'GetRecordStatus' $ArchivoObs } catch { } }
  }
  if (((Get-Date) - $script:MusicaRevisada).TotalMilliseconds -ge 1000) { $script:Musica = Get-Musica; $script:MusicaRevisada = Get-Date }
  @{ version = $script:Panel.version; volumen = (Get-Volumen); micApagado = (Get-MicApagado); grabando = $script:Grabando; musica = $script:Musica }
}

$script:Despues = $null
function Invoke-Boton($a, $Valor) {
  if ($a.tipo -in 'app', 'web', 'programa', 'grupo', 'atajo', 'captura', 'obs' -and (Test-Bloqueado)) { return @{ error = 'Desbloquea el PC primero' } }
  switch ($a.tipo) {
    { $_ -in 'app', 'web', 'programa', 'grupo' } {
      $faltan = @()
      foreach ($d in $a.abre) {
        $ok = $false
        try {
          $ok = switch ($d.clase) { 'app' { Open-App $d.valor } 'web' { Open-Web $d.valor } 'programa' { Open-Programa $d.valor $d.argumentos } }
        } catch { Write-Host "  No pude abrir $($d.nombre): $_" -ForegroundColor Yellow }
        if (-not $ok) { $faltan += $d.nombre }
      }
      return @{ faltan = @($faltan) }
    }
    'atajo' { Send-Teclas $a.teclas; return @{} }
    { $_ -in 'anterior', 'pausa', 'siguiente' } { Invoke-Musica $a.tipo; $script:MusicaRevisada = [datetime]::MinValue; return @{} }
    'volumen' {
      if (($Valor -isnot [int] -and $Valor -isnot [long]) -or $Valor -lt 0 -or $Valor -gt 100) { return @{ error = 'Volumen no válido' } }
      Set-Volumen $Valor; return @{}
    }
    'microfono' { return @{ micApagado = (Switch-Mic) } }
    'captura' { Start-Captura; return @{} }
    'bloquear' { Lock-Equipo; return @{} }
    'suspender' {
      if (-not (Test-Suspension)) { return @{ error = 'Este PC no permite suspenderse así' } }
      # Primero se responde al dispositivo y luego se suspende.
      $script:Despues = { Suspend-Equipo }; return @{}
    }
    'obs' {
      if (-not (Test-Obs)) {
        if (Open-App 'OBS Studio') { return @{ aviso = 'Abriendo OBS. Toca otra vez cuando cargue' } }
        return @{ error = 'OBS no está instalado' }
      }
      try { $script:Grabando = Invoke-Obs 'ToggleRecord' $ArchivoObs } catch {
        if ("$_" -match 'FALTA_CLAVE') { return @{ error = 'Abre «Configurar OBS» en el PC' } }
        return @{ error = 'OBS no responde. Activa su servidor WebSocket' }
      }
      return @{ grabando = $script:Grabando }
    }
    'pomodoro' { return @{} }
  }
}

# ---------- Peticiones ----------
$Html = 'text/html; charset=utf-8'; $Js = 'text/javascript; charset=utf-8'
$Archivos = @{
  '/' = @('index.html', $Html); '/panel.css' = @('panel.css', 'text/css; charset=utf-8'); '/panel.js' = @('panel.js', $Js)
  '/firma.js' = @('firma.js', $Js); '/iconos.js' = @('iconos.js', $Js); '/icono.png' = @('icono.png', 'image/png')
}
foreach ($n in 'pixelify', 'pixelify-bold', 'vt323') { foreach ($x in 'woff', 'woff2') { $Archivos["/fuentes/$n.$x"] = @("fuentes/$n.$x", "font/$x") } }
$SoloPC = @{ '/ajustes' = @('ajustes.html', $Html); '/ajustes.js' = @('ajustes.js', $Js) }

function Send-Bytes($Ctx, [int]$Codigo, [byte[]]$Bytes, [string]$Tipo) {
  $r = $Ctx.Response
  $r.StatusCode = $Codigo
  $r.ContentType = $Tipo
  $r.Headers['Cache-Control'] = 'no-store'
  $r.Headers['X-Content-Type-Options'] = 'nosniff'
  $r.Headers['X-Frame-Options'] = 'SAMEORIGIN'
  $r.Headers['Referrer-Policy'] = 'no-referrer'
  $r.Headers['Content-Security-Policy'] = "default-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; frame-ancestors 'self'; base-uri 'none'; form-action 'none'"
  $r.ContentLength64 = $Bytes.Length
  $r.OutputStream.Write($Bytes, 0, $Bytes.Length)
  $r.Close()
}
function Send-Json($Ctx, [int]$Codigo, $Objeto) { Send-Bytes $Ctx $Codigo ([Text.Encoding]::UTF8.GetBytes(($Objeto | ConvertTo-Json -Depth 8 -Compress))) 'application/json; charset=utf-8' }
function Send-Archivo($Ctx, $a) { Send-Bytes $Ctx 200 ([IO.File]::ReadAllBytes((Join-Path $Web $a[0]))) $a[1] }

function Read-Cuerpo($q, [int]$Max) {
  $largo = $q.ContentLength64
  if ($largo -le 0) { return , (New-Object byte[] 0) }
  if ($largo -gt $Max) { throw 'Petición demasiado grande' }
  $b = New-Object byte[] $largo
  $van = 0
  while ($van -lt $largo) {
    $t = $q.InputStream.ReadAsync($b, $van, $largo - $van)
    if (-not $t.Wait(2000)) { throw 'La petición tardó demasiado' }
    if ($t.Result -eq 0) { throw 'Petición incompleta' }
    $van += $t.Result
  }
  , $b
}

function Get-Ajustes {
  $ahora = Get-Ahora
  @{
    config = [IO.File]::ReadAllText($ArchivoConfig); error = $script:ErrorConfig
    codigo = ($script:Codigo -replace '(.{4})(?!$)', '$1-'); direcciones = @(Get-Direcciones); enRed = $script:EnRed; arranque = [bool](Get-Arranque)
    dispositivos = @($script:Dispositivos.Keys | ForEach-Object { $d = $script:Dispositivos[$_]; @{ ip = $_; nombre = $d.nombre; hace = [int](($ahora - $d.visto) / 1000) } })
  }
}

function Invoke-Peticion($Ctx) {
  $q = $Ctx.Request
  $ruta = $q.Url.AbsolutePath
  $metodo = $q.HttpMethod
  # "Desde el PC" exige las dos cosas: que la conexion sea interna y que la pagina se haya pedido
  # como localhost. Lo segundo impide que otra web se haga pasar por el panel (DNS rebinding).
  $enPC = [Net.IPAddress]::IsLoopback($q.RemoteEndPoint.Address) -and $q.Headers['Host'] -in "localhost:$Puerto", "127.0.0.1:$Puerto"

  if ($metodo -eq 'GET' -and $Archivos.ContainsKey($ruta)) { Send-Archivo $Ctx $Archivos[$ruta]; return }
  if ($metodo -eq 'GET' -and $ruta -eq '/salud') { Send-Json $Ctx 200 @{ panel = 'relicdeck' }; return }
  if ($SoloPC.ContainsKey($ruta)) {
    if ($enPC -and $metodo -eq 'GET') { Send-Archivo $Ctx $SoloPC[$ruta] }
    else { Send-Bytes $Ctx 403 ([Text.Encoding]::UTF8.GetBytes("Los ajustes solo se abren en el PC: $Local/ajustes")) 'text/plain; charset=utf-8' }
    return
  }

  # Otra pagina web no puede enviar esta cabecera sin un permiso que aqui nunca se da.
  $o = $q.Headers['Origin']
  if ($q.Headers['X-Panel'] -ne '1' -or ($o -and $o -ne "http://$($q.Headers['Host'])")) { Send-Json $Ctx 403 @{ error = 'No permitido' }; return }

  if ($ruta -in '/api/ajustes', '/api/codigo', '/api/arranque', '/api/apps') {
    if (-not $enPC) { Send-Json $Ctx 403 @{ error = 'Los ajustes solo se cambian desde el PC' }; return }
    $cuerpo = Read-Cuerpo $q 200000
    $texto = [Text.Encoding]::UTF8.GetString($cuerpo)
    switch ("$metodo $ruta") {
      'GET /api/ajustes' { Send-Json $Ctx 200 (Get-Ajustes); return }
      'POST /api/ajustes' {
        try { Save-Config $texto } catch { Send-Json $Ctx 400 @{ error = "$($_.Exception.Message)" }; return }
        Send-Json $Ctx 200 (Get-Ajustes); return
      }
      'POST /api/codigo' { New-Codigo; Set-Clave; $script:Dispositivos = @{}; Send-Json $Ctx 200 (Get-Ajustes); return }
      'POST /api/arranque' { Set-Arranque ([bool]($texto | ConvertFrom-Json).activo); Send-Json $Ctx 200 (Get-Ajustes); return }
      'GET /api/apps' { Send-Json $Ctx 200 @{ apps = @(Get-Apps | ForEach-Object { $_.Nombre } | Sort-Object -Unique) }; return }
    }
    Send-Json $Ctx 404 @{ error = 'No existe' }; return
  }

  $cuerpo = Read-Cuerpo $q 1000
  # Desde el PC no hace falta firma, pero si llega una tiene que ser buena.
  if (-not $enPC -or $q.Headers['X-F']) {
    $motivo = Test-Firma $q $cuerpo
    if ($motivo) { Send-Json $Ctx 401 @{ error = 'Código incorrecto'; motivo = $motivo; hora = (Get-Ahora) }; return }
    Add-Dispositivo $q
  }
  if ($metodo -eq 'GET' -and $ruta -eq '/api/panel') { Send-Json $Ctx 200 $script:Panel.publico; return }
  if ($metodo -eq 'GET' -and $ruta -eq '/api/estado') { Send-Json $Ctx 200 (Get-Estado); return }
  if ($metodo -eq 'POST' -and $ruta -eq '/api/accion' -and $cuerpo.Length) {
    $d = [Text.Encoding]::UTF8.GetString($cuerpo) | ConvertFrom-Json
    # Si los botones cambiaron mientras tanto, no se pulsa ninguno por error.
    if ("$($d.version)" -ne $script:Panel.version) { Send-Json $Ctx 409 @{ error = 'El panel cambió' }; return }
    $a = $script:Panel.acciones["$($d.id)"]
    if (-not $a) { Send-Json $Ctx 404 @{ error = 'Ese botón no existe' }; return }
    Send-Json $Ctx 200 (Invoke-Boton $a $d.valor)
    return
  }
  Send-Json $Ctx 404 @{ error = 'No existe' }
}

# ---------- Arranque ----------
Update-Config
Set-Clave

function Start-Escucha([string]$Prefijo) {
  $s = New-Object System.Net.HttpListener
  $s.Prefixes.Add($Prefijo)
  try { $s.Start(); $s } catch { $s.Close(); $null }
}
$ya = $false
try { $ya = (Invoke-RestMethod "$Local/salud" -TimeoutSec 3).panel -eq 'relicdeck' } catch { }
if ($ya) {
  Write-Host 'El panel ya está en marcha. Te abro los ajustes.' -ForegroundColor Green
  if (-not $NoAbrir) { Start-Process "$Local/ajustes" }
  exit 0
}
$script:EnRed = $true
$Servidor = Start-Escucha "http://+:$Puerto/"
if (-not $Servidor) {
  # Sin el permiso de Instalar.cmd, el panel funciona solo en este PC.
  $script:EnRed = $false
  $Servidor = Start-Escucha "$Local/"
}
if (-not $Servidor) {
  Write-Host "Otro programa está usando el puerto $Puerto." -ForegroundColor Yellow
  exit 1
}

Write-Host ''
Write-Host '  RELICDECK EN MARCHA' -ForegroundColor Green
Write-Host "  Ajustes:     $Local/ajustes"
if ($script:EnRed) { Get-Direcciones | ForEach-Object { Write-Host "  Dispositivo: $_" } }
else { Write-Host '  Tu red todavía no puede entrar: cierra esto y abre Instalar.cmd' -ForegroundColor Yellow }
Write-Host '  Cierra esta ventana para apagar el panel.'
Write-Host ''
if (-not $NoAbrir) { Start-Process "$Local/ajustes" }

try {
  while ($true) {
    $espera = $Servidor.GetContextAsync()
    # La espera corta deja que Ctrl+C funcione.
    while (-not $espera.Wait(1000)) { }
    $ctx = $espera.Result
    try { Update-Config; Invoke-Peticion $ctx } catch {
      Write-Host "  Error: $_" -ForegroundColor Yellow
      try { Send-Json $ctx 500 @{ error = 'Falló la acción en el PC' } } catch { try { $ctx.Response.Abort() } catch { } }
    }
    if ($script:Despues) { $f = $script:Despues; $script:Despues = $null; try { & $f } catch { Write-Host "  Error: $_" -ForegroundColor Yellow } }
  }
} finally { $Servidor.Close() }

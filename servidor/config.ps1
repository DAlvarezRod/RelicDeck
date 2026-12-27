# RelicDeck - Copyright 2026 David Esteban Álvarez Rodríguez
# Licencia Apache 2.0. Consulta LICENSE y NOTICE.
#
# Lee config.json, comprueba que todo tenga sentido y separa lo que ve el dispositivo
# (nombres, íconos y colores) de lo que solo sabe el PC (qué abre cada botón).

$Colores = 'fondo', 'marco', 'pantalla', 'tinta', 'boton', 'texto', 'acento'
$Iconos = 'app', 'web', 'libro', 'ia', 'codigo', 'chat', 'correo', 'musica', 'video', 'juego', 'carpeta', 'nota', 'calendario', 'campana', 'estrella', 'corazon', 'casa', 'rayo', 'teclado', 'globo', 'reloj', 'microfono', 'grabar', 'camara', 'candado', 'luna', 'anterior', 'pausa', 'siguiente'
$Fijos = @{
  anterior = @('Anterior', 'anterior'); pausa = @('Pausa', 'pausa'); siguiente = @('Siguiente', 'siguiente')
  volumen = @('Volumen', 'musica'); microfono = @('Micrófono', 'microfono'); captura = @('Captura', 'camara')
  bloquear = @('Bloquear PC', 'candado'); suspender = @('Suspender PC', 'luna'); obs = @('Grabar OBS', 'grabar')
  pomodoro = @('Pomodoro', 'reloj')
}
$PorDefecto = @{ app = 'app'; web = 'web'; programa = 'app'; grupo = 'estrella'; atajo = 'teclado' }

function Get-Campo($Objeto, [string]$Nombre) {
  if ($Objeto -isnot [System.Management.Automation.PSCustomObject]) { return $null }
  $p = $Objeto.PSObject.Properties[$Nombre]
  # La coma evita que PowerShell desarme las listas de un solo elemento.
  if ($p) { return , $p.Value }
}

function Get-Texto($Objeto, [string]$Nombre, [int]$Max, [string]$Donde, [switch]$Obligatorio) {
  $v = Get-Campo $Objeto $Nombre
  if ($null -eq $v -or $v -eq '') {
    if ($Obligatorio) { throw "$Donde`: falta «$Nombre»" }
    return ''
  }
  if ($v -isnot [string]) { throw "$Donde`: «$Nombre» debe ser un texto" }
  if ($v.Length -gt $Max) { throw "$Donde`: «$Nombre» es demasiado largo (máximo $Max)" }
  if ($v -match '[\x00-\x1f]') { throw "$Donde`: «$Nombre» tiene caracteres no válidos" }
  $v
}

function Get-Combo([string]$Texto) {
  $t = @{
    ctrl = 0x11; control = 0x11; alt = 0x12; shift = 0x10; mayus = 0x10; win = 0x5B
    space = 0x20; espacio = 0x20; enter = 0x0D; tab = 0x09; esc = 0x1B; supr = 0x2E; inicio = 0x24; fin = 0x23
    repag = 0x21; avpag = 0x22; izquierda = 0x25; arriba = 0x26; derecha = 0x27; abajo = 0x28; impr = 0x2C
  }
  $vks = @()
  foreach ($p in ($Texto -split '\+' | ForEach-Object { $_.Trim().ToLowerInvariant() })) {
    if ($t.ContainsKey($p)) { $vks += $t[$p] }
    elseif ($p -match '^[a-z0-9]$') { $vks += [int][char]$p.ToUpperInvariant() }
    elseif ($p -match '^f([1-9]|1\d|2[0-4])$') { $vks += 0x6F + [int]$p.Substring(1) }
    else { throw "no reconozco la tecla «$p»" }
  }
  if ($vks.Count -gt 5) { throw 'el atajo tiene demasiadas teclas' }
  , [byte[]]$vks
}

function Get-Destino($e, [string]$Donde) {
  $app = Get-Texto $e 'app' 120 $Donde
  $web = Get-Texto $e 'web' 1000 $Donde
  $programa = Get-Texto $e 'programa' 400 $Donde
  if (@($app, $web, $programa | Where-Object { $_ }).Count -ne 1) { throw "$Donde`: indica una sola cosa que abrir: «app», «web» o «programa»" }
  if ($app) { return @{ clase = 'app'; valor = $app; nombre = $app } }
  if ($web) {
    $u = $null
    if (-not [Uri]::TryCreate($web, [UriKind]::Absolute, [ref]$u) -or $u.Scheme -notin 'http', 'https') { throw "$Donde`: la página debe empezar por https:// o http://" }
    return @{ clase = 'web'; valor = $u.AbsoluteUri; nombre = $u.Host -replace '^www\.' }
  }
  @{ clase = 'programa'; valor = $programa; argumentos = (Get-Texto $e 'argumentos' 1000 $Donde); nombre = (($programa -split '[\\/]')[-1] -replace '\.[^.]+$') }
}

function ConvertTo-Panel([string]$Texto) {
  try { $c = $Texto | ConvertFrom-Json } catch { throw 'No es un archivo JSON válido. Revisa comas, comillas y llaves' }
  if ($c -isnot [System.Management.Automation.PSCustomObject]) { throw 'El archivo debe empezar con { y terminar con }' }

  $tema = Get-Campo $c 'tema'
  $base = Get-Texto $tema 'base' 20 'Tema'
  if (-not $base) { $base = 'retro' }
  if ($base -notin 'retro', 'azul', 'claro') { throw "Tema: no existe «$base». Usa retro, azul o claro" }
  $publicoTema = @{ base = $base.ToLowerInvariant() }
  foreach ($n in $Colores) {
    $v = Get-Texto $tema $n 7 'Tema'
    if ($v) { if ($v -notmatch '^#[0-9a-fA-F]{6}$') { throw "Tema: «$n» debe ser un color como #2b1a4a" }; $publicoTema[$n] = $v }
  }

  $cabecera = Get-Texto $c 'cabecera' 20 'Cabecera'
  if (-not $cabecera) { $cabecera = 'cancion' }
  if ($cabecera -notin 'cancion', 'texto', 'hora') { throw 'Cabecera: usa cancion, texto o hora' }
  $mensaje = Get-Texto $c 'textoCabecera' 160 'Cabecera'

  $listaFilas = Get-Campo $c 'filas'
  if ($listaFilas -isnot [array] -or $listaFilas.Count -lt 1 -or $listaFilas.Count -gt 6) { throw 'Debe haber entre 1 y 6 filas de botones' }
  $acciones = @{}
  $filas = @()
  for ($f = 0; $f -lt $listaFilas.Count; $f++) {
    $alto = Get-Texto $listaFilas[$f] 'alto' 10 "Fila $($f + 1)"
    if (-not $alto) { $alto = 'normal' }
    if ($alto -notin 'grande', 'normal') { throw "Fila $($f + 1): «alto» debe ser grande o normal" }
    $lista = Get-Campo $listaFilas[$f] 'botones'
    if ($lista -isnot [array] -or $lista.Count -lt 1 -or $lista.Count -gt 8) { throw "Fila $($f + 1): debe tener entre 1 y 8 botones" }
    $botones = @()
    for ($b = 0; $b -lt $lista.Count; $b++) {
      $x = $lista[$b]
      $donde = "Fila $($f + 1), botón $($b + 1)"
      $tipo = (Get-Texto $x 'tipo' 20 $donde -Obligatorio).ToLowerInvariant()
      $nombre = Get-Texto $x 'nombre' 30 $donde
      $icono = Get-Texto $x 'icono' 20 $donde
      $color = Get-Texto $x 'color' 7 $donde
      if ($color -and $color -notmatch '^#[0-9a-fA-F]{6}$') { throw "$donde`: el color debe ser como #2b1a4a" }
      $a = @{ tipo = $tipo }
      $extra = @{}
      if ($Fijos.ContainsKey($tipo)) {
        if (-not $nombre) { $nombre = $Fijos[$tipo][0] }
        if (-not $icono) { $icono = $Fijos[$tipo][1] }
        if ($tipo -eq 'pomodoro') {
          $m = Get-Campo $x 'minutos'
          if ($null -eq $m) { $m = 25 }
          if (($m -isnot [int] -and $m -isnot [long]) -or $m -lt 1 -or $m -gt 180) { throw "$donde`: los minutos van de 1 a 180" }
          $extra.minutos = [int]$m
        }
      } elseif ($tipo -in 'app', 'web', 'programa') {
        $d = Get-Destino $x $donde
        if ($d.clase -ne $tipo) { throw "$donde`: falta «$tipo»" }
        $a.abre = @($d)
        if (-not $nombre) { $nombre = $d.nombre }
      } elseif ($tipo -eq 'grupo') {
        if (-not $nombre) { throw "$donde`: falta «nombre»" }
        $abre = Get-Campo $x 'abre'
        if ($abre -isnot [array] -or $abre.Count -lt 1 -or $abre.Count -gt 8) { throw "$donde`: un grupo abre entre 1 y 8 cosas" }
        $a.abre = @($abre | ForEach-Object { Get-Destino $_ $donde })
        $extra.detalle = @($a.abre | ForEach-Object { $_.nombre })
      } elseif ($tipo -eq 'atajo') {
        $teclas = Get-Texto $x 'teclas' 60 $donde -Obligatorio
        try { $a.teclas = Get-Combo $teclas } catch { throw "$donde`: $($_.Exception.Message)" }
        if (-not $nombre) { $nombre = $teclas }
      } else { throw "$donde`: no existe el tipo «$tipo»" }
      if (-not $icono) { $icono = $PorDefecto[$tipo] }
      if ($icono -notin $Iconos) { throw "$donde`: no existe el ícono «$icono»" }
      if ($nombre.Length -gt 30) { $nombre = $nombre.Substring(0, 30) }
      $id = "$f-$b"
      $a.nombre = $nombre
      $acciones[$id] = $a
      $p = @{ id = $id; tipo = $tipo; nombre = $nombre; icono = $icono.ToLowerInvariant() } + $extra
      if ($color) { $p.color = $color }
      $botones += $p
    }
    $filas += @{ alto = $alto.ToLowerInvariant(); botones = @($botones) }
  }
  $h = [Security.Cryptography.SHA256]::Create()
  try { $v = [BitConverter]::ToString($h.ComputeHash([Text.Encoding]::UTF8.GetBytes($Texto))).Replace('-', '').Substring(0, 12).ToLowerInvariant() } finally { $h.Dispose() }
  @{
    version = $v
    acciones = $acciones
    publico = @{ version = $v; tema = $publicoTema; cabecera = $cabecera.ToLowerInvariant(); textoCabecera = $mensaje; filas = @($filas) }
  }
}

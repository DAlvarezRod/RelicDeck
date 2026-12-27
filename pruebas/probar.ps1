# Pruebas de RelicDeck. Enciende el servidor real en otro puerto con Windows simulado:
# no abre programas, no cambia el volumen y no toca tu configuración.
$ErrorActionPreference = 'Stop'
$Raiz = Split-Path $PSScriptRoot
$Puerto = 8791
$Url = "http://localhost:$Puerto"
$Datos = Join-Path ([IO.Path]::GetTempPath()) "relicdeck-$([Guid]::NewGuid().ToString('N'))"
$null = New-Item -ItemType Directory $Datos
$script:Bien = 0; $script:Mal = 0
function Test-Que([string]$Nombre, [bool]$Ok) {
  if ($Ok) { $script:Bien++; Write-Host "  bien  $Nombre" -ForegroundColor Green } else { $script:Mal++; Write-Host "  MAL   $Nombre" -ForegroundColor Red }
}

Write-Host "Windows PowerShell $($PSVersionTable.PSVersion)"
Write-Host 'Configuración'
. (Join-Path $Raiz 'servidor/config.ps1')
function Get-Fallo([string]$Json) { try { $null = ConvertTo-Panel $Json; '' } catch { "$($_.Exception.Message)" } }
function Get-Uno([string]$Boton) { "{`"filas`":[{`"botones`":[$Boton]}]}" }
$ejemplo = [IO.File]::ReadAllText((Join-Path $Raiz 'config.ejemplo.json'))
Test-Que 'el ejemplo es válido' ((Get-Fallo $ejemplo) -eq '')
$readme = [IO.File]::ReadAllText((Join-Path $Raiz 'docs/configuracion.md'))
Test-Que 'el ejemplo de la guía es válido' ((Get-Fallo ([regex]::Match($readme, '(?s)```json\r?\n(.*?)```').Groups[1].Value)) -eq '')
Test-Que 'una fila con un solo botón' ((ConvertTo-Panel (Get-Uno '{"tipo":"pausa"}')).publico.filas[0].botones.Count -eq 1)
Test-Que 'un grupo con una sola cosa' (@((ConvertTo-Panel (Get-Uno '{"tipo":"grupo","nombre":"A","abre":[{"app":"X"}]}')).acciones['0-0'].abre).Count -eq 1)
Test-Que 'acentos y símbolos en nombres' ((ConvertTo-Panel (Get-Uno '{"tipo":"app","app":"Ñandú & <b>\"1\"</b>"}')).acciones['0-0'].abre[0].valor -eq 'Ñandú & <b>"1"</b>')
Test-Que 'el dispositivo no recibe rutas ni teclas' ((ConvertTo-Json (ConvertTo-Panel (Get-Uno '{"tipo":"programa","nombre":"A","programa":"C:\\secreto\\x.exe","argumentos":"-z"}')).publico -Depth 8) -notmatch 'secreto|-z')
Test-Que 'atajo Ctrl+Shift+M' (((ConvertTo-Panel (Get-Uno '{"tipo":"atajo","teclas":"Ctrl+Shift+M"}')).acciones['0-0'].teclas -join ',') -eq '17,16,77')
foreach ($m in @(
    @('JSON roto', '{ "filas": [', 'JSON'), @('sin filas', '{}', 'filas'), @('texto suelto', '"hola"', 'empezar'),
    @('tipo inventado', (Get-Uno '{"tipo":"borrar"}'), 'no existe el tipo'), @('página con otro protocolo', (Get-Uno '{"tipo":"web","web":"file:///c:/x"}'), 'https'),
    @('javascript en una página', (Get-Uno '{"tipo":"web","web":"javascript:alert(1)"}'), 'https'), @('color no válido', (Get-Uno '{"tipo":"pausa","color":"red;}"}'), 'color'),
    @('ícono inventado', (Get-Uno '{"tipo":"pausa","icono":"zzz"}'), 'ícono'), @('tecla inventada', (Get-Uno '{"tipo":"atajo","teclas":"Ctrl+Hola"}'), 'hola'),
    @('minutos fuera de rango', (Get-Uno '{"tipo":"pomodoro","minutos":999}'), 'minutos'), @('app sin nombre', (Get-Uno '{"tipo":"app"}'), 'una sola cosa'))) {
  Test-Que "rechaza: $($m[0])" ((Get-Fallo $m[1]) -match $m[2])
}

Write-Host 'Servidor'
$exe = (Get-Process -Id $PID).Path
$panel = Join-Path $Raiz 'servidor/panel.ps1'; $falso = Join-Path $PSScriptRoot 'windows-falso.ps1'
$proceso = Start-Process $exe -PassThru -NoNewWindow -RedirectStandardOutput (Join-Path $Datos 'salida.txt') -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$panel`" -NoAbrir -Puerto $Puerto -Datos `"$Datos`" -Sistema `"$falso`""
function Send-Peticion([string]$Metodo, [string]$Ruta, [string]$Cuerpo = '', [hashtable]$Cab = @{ 'X-Panel' = '1' }) {
  $r = [Net.HttpWebRequest]::Create($Url + $Ruta); $r.Method = $Metodo; $r.Timeout = 8000; $r.Proxy = $null
  foreach ($k in $Cab.Keys) { $r.Headers[$k] = $Cab[$k] }
  if ($Metodo -eq 'POST') { $b = [Text.Encoding]::UTF8.GetBytes($Cuerpo); $r.ContentLength = $b.Length; $s = $r.GetRequestStream(); $s.Write($b, 0, $b.Length); $s.Close() }
  try { $x = $r.GetResponse() } catch { $e = $_.Exception; while ($e -and $e -isnot [Net.WebException]) { $e = $e.InnerException }; if (-not $e -or -not $e.Response) { throw }; $x = $e.Response }
  $l = New-Object IO.StreamReader($x.GetResponseStream(), [Text.Encoding]::UTF8); $t = $l.ReadToEnd(); $c = [int]$x.StatusCode; $x.Close()
  $j = $null; try { $j = $t | ConvertFrom-Json } catch { }
  @{ codigo = $c; texto = $t; json = $j }
}
function Get-Hex2([byte[]]$b) { [BitConverter]::ToString($b).Replace('-', '').ToLowerInvariant() }
function New-Firma([string]$Codigo, [string]$Metodo, [string]$Ruta, [string]$Cuerpo = '', [long]$Mas = 0) {
  $sha = [Security.Cryptography.SHA256]::Create(); $u = [Text.Encoding]::UTF8
  $h = New-Object Security.Cryptography.HMACSHA256 -ArgumentList (, $sha.ComputeHash($u.GetBytes("relicdeck-v1|$Codigo")))
  $t = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds() + $Mas; $n = [Guid]::NewGuid().ToString('N')
  @{ 'X-Panel' = '1'; 'X-T' = "$t"; 'X-N' = $n; 'X-F' = (Get-Hex2 $h.ComputeHash($u.GetBytes("$Metodo`n$Ruta`n$t`n$n`n$(Get-Hex2 $sha.ComputeHash($u.GetBytes($Cuerpo)))"))) }
}
function Get-Diario { $f = Join-Path $Datos 'diario.txt'; if (Test-Path $f) { @(Get-Content $f -Encoding UTF8)[-1] } }

try {
  for ($i = 0; $i -lt 40; $i++) { Start-Sleep -Milliseconds 500; try { if ((Send-Peticion GET '/salud').codigo -eq 200) { break } } catch { } }
  Test-Que 'arranca y crea su configuración' ((Test-Path (Join-Path $Datos 'config.json')) -and (Test-Path (Join-Path $Datos 'panel.clave')))
  $cod = (Get-Content (Join-Path $Datos 'panel.clave') -Raw).Trim()
  Test-Que 'el código tiene 16 caracteres claros' ($cod -cmatch '^[0-9A-HJKMNP-TV-Z]{16}$')
  $v = (Send-Peticion GET '/api/panel').json.version
  function Press([string]$Id, [string]$Extra = '') { Send-Peticion POST '/api/accion' "{`"version`":`"$v`",`"id`":`"$Id`"$Extra}" }

  $f = New-Firma $cod GET '/api/estado'
  Test-Que 'acepta una orden bien firmada' ((Send-Peticion GET '/api/estado' '' $f).codigo -eq 200)
  $r = Send-Peticion GET '/api/estado' '' $f
  Test-Que 'rechaza la misma orden repetida' ($r.codigo -eq 401 -and $r.json.motivo -eq 'hora')
  $r = Send-Peticion GET '/api/estado' '' (New-Firma '0000000000000000' GET '/api/estado')
  Test-Que 'rechaza otro código' ($r.codigo -eq 401 -and $r.json.motivo -eq 'codigo')
  Test-Que 'rechaza una firma de otra dirección' ((Send-Peticion GET '/api/panel' '' (New-Firma $cod GET '/api/estado')).codigo -eq 401)
  Test-Que 'rechaza una orden alterada' ((Send-Peticion POST '/api/accion' "{`"version`":`"$v`",`"id`":`"2-4`"}" (New-Firma $cod POST '/api/accion' "{`"version`":`"$v`",`"id`":`"1-1`"}")).codigo -eq 401)
  $r = Send-Peticion GET '/api/estado' '' (New-Firma $cod GET '/api/estado' '' -60000)
  Test-Que 'rechaza una hora vieja y dice la correcta' ($r.codigo -eq 401 -and $r.json.motivo -eq 'hora' -and $r.json.hora -gt 0)
  Test-Que 'rechaza peticiones de otra página web' ((Send-Peticion GET '/api/estado' '' @{ 'X-Panel' = '1'; Origin = 'http://otra.example' }).codigo -eq 403)
  Test-Que 'rechaza peticiones sin la marca del panel' ((Send-Peticion GET '/api/ajustes' '' @{}).codigo -eq 403)
  Test-Que 'no entrega archivos del proyecto' ((Send-Peticion GET '/config.json').codigo -ne 200 -and (Send-Peticion GET '/panel.clave').codigo -ne 200 -and (Send-Peticion GET '/../servidor/panel.ps1').codigo -ne 200)

  $null = Press '0-0'; Test-Que 'un grupo abre todo' ((Get-Diario) -eq 'app Bloc de notas')
  $null = Press '1-3' ',"valor":55'; Test-Que 'volumen' ((Get-Diario) -eq 'volumen 55')
  Test-Que 'rechaza un volumen imposible' ([bool](Press '1-3' ',"valor":500').json.error)
  Test-Que 'rechaza un volumen que no es número' ([bool](Press '1-3' ',"valor":"5; calc"').json.error)
  Test-Que 'un botón que no existe' ((Press '9-9').codigo -eq 404)
  Test-Que 'un botón de una versión anterior' ((Send-Peticion POST '/api/accion' '{"version":"vieja","id":"0-0"}').codigo -eq 409)
  $null = New-Item (Join-Path $Datos 'bloqueado') -ItemType File
  Test-Que 'con el PC bloqueado no abre nada' ((Press '0-0').json.error -match 'Desbloquea'); Remove-Item (Join-Path $Datos 'bloqueado')

  $todos = '{"filas":[{"botones":[{"tipo":"suspender"},{"tipo":"obs"},{"tipo":"atajo","teclas":"F5"},{"tipo":"app","app":"No existe"},{"tipo":"programa","programa":"C:\\x\\y.exe","argumentos":"-a \"b c\""},{"tipo":"bloquear"},{"tipo":"captura"},{"tipo":"microfono"}]}]}'
  $r = Send-Peticion POST '/api/ajustes' $todos
  Test-Que 'guarda los ajustes y conserva los anteriores' ($r.codigo -eq 200 -and (Test-Path (Join-Path $Datos 'config.anterior.json')))
  $v = (Send-Peticion GET '/api/panel').json.version
  Test-Que 'suspender responde antes de suspender' ((Press '0-0').codigo -eq 200); Start-Sleep -Milliseconds 600; Test-Que 'suspender' ((Get-Diario) -eq 'suspender')
  Test-Que 'OBS graba' ((Press '0-1').json.grabando -eq $true)
  $null = Press '0-2'; Test-Que 'atajo F5' ((Get-Diario) -eq 'teclas 116')
  Test-Que 'avisa de una app que no encuentra' (@((Press '0-3').json.faltan)[0] -eq 'No existe')
  $null = Press '0-4'; Test-Que 'programa con argumentos' ((Get-Diario) -eq 'programa C:\x\y.exe [-a "b c"]')
  $null = Press '0-5'; Test-Que 'bloquear' ((Get-Diario) -eq 'bloquear')
  Test-Que 'no guarda ajustes con errores' ((Send-Peticion POST '/api/ajustes' '{"filas":[]}').codigo -eq 400 -and (Send-Peticion GET '/api/panel').json.version -eq $v)
  Start-Sleep -Milliseconds 1100; [IO.File]::WriteAllText((Join-Path $Datos 'config.json'), '{ roto')
  Test-Que 'un config.json roto no apaga el panel' ((Send-Peticion GET '/api/panel').json.version -eq $v -and (Send-Peticion GET '/api/ajustes').json.error -match 'JSON')
  $viejo = New-Firma $cod GET '/api/estado'; $null = Send-Peticion POST '/api/codigo'
  Test-Que 'cambiar el código anula el anterior' ((Send-Peticion GET '/api/estado' '' $viejo).codigo -eq 401)
} catch { Test-Que "las pruebas terminan (se detuvieron: $_)" $false } finally {
  Stop-Process -Id $proceso.Id -Force -ErrorAction SilentlyContinue
  Start-Sleep -Milliseconds 500
  Remove-Item -LiteralPath $Datos -Recurse -Force -ErrorAction SilentlyContinue
}
Write-Host ''
Write-Host "$script:Bien bien, $script:Mal mal" -ForegroundColor $(if ($script:Mal) { 'Red' } else { 'Green' })
exit $script:Mal

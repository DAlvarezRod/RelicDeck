# RelicDeck - Copyright 2026 David Esteban Álvarez Rodríguez
# Licencia Apache 2.0. Consulta LICENSE y NOTICE.
#
# Todo lo que depende de Windows: sonido, teclas, música, programas, OBS y arranque.
# Las pruebas cambian este archivo por uno simulado (pruebas/windows-falso.ps1).

# ---------- Audio, teclas multimedia, bloqueo y conexion con OBS ----------
Add-Type -TypeDefinition @'
using System;
using System.Net.WebSockets;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;

namespace RelicDeck {
  [ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")]
  class MMDeviceEnumerator { }

  [ComImport, Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
  interface IMMDeviceEnumerator {
    [PreserveSig] int EnumAudioEndpoints(int flow, int mask, out IntPtr devices);
    [PreserveSig] int GetDefaultAudioEndpoint(int flow, int role, out IMMDevice device);
  }

  [ComImport, Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
  interface IMMDevice {
    [PreserveSig] int Activate(ref Guid iid, int ctx, IntPtr p, [MarshalAs(UnmanagedType.IUnknown)] out object o);
  }

  [ComImport, Guid("5CDF2C82-841E-4546-9722-0CF74078229A"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
  interface IAudioEndpointVolume {
    [PreserveSig] int RegisterControlChangeNotify(IntPtr n);
    [PreserveSig] int UnregisterControlChangeNotify(IntPtr n);
    [PreserveSig] int GetChannelCount(out uint c);
    [PreserveSig] int SetMasterVolumeLevel(float db, ref Guid ctx);
    [PreserveSig] int SetMasterVolumeLevelScalar(float v, ref Guid ctx);
    [PreserveSig] int GetMasterVolumeLevel(out float db);
    [PreserveSig] int GetMasterVolumeLevelScalar(out float v);
    [PreserveSig] int SetChannelVolumeLevel(uint ch, float db, ref Guid ctx);
    [PreserveSig] int SetChannelVolumeLevelScalar(uint ch, float v, ref Guid ctx);
    [PreserveSig] int GetChannelVolumeLevel(uint ch, out float db);
    [PreserveSig] int GetChannelVolumeLevelScalar(uint ch, out float v);
    [PreserveSig] int SetMute([MarshalAs(UnmanagedType.Bool)] bool m, ref Guid ctx);
    [PreserveSig] int GetMute([MarshalAs(UnmanagedType.Bool)] out bool m);
  }

  public static class Audio {
    // flow: 0 = altavoces, 1 = microfono. role: 0 = general, 2 = llamadas.
    static IAudioEndpointVolume Get(int flow, int role) {
      IMMDeviceEnumerator en = (IMMDeviceEnumerator)(object)new MMDeviceEnumerator();
      IMMDevice dev;
      Marshal.ThrowExceptionForHR(en.GetDefaultAudioEndpoint(flow, role, out dev));
      Guid iid = typeof(IAudioEndpointVolume).GUID;
      object o;
      Marshal.ThrowExceptionForHR(dev.Activate(ref iid, 23, IntPtr.Zero, out o));
      return (IAudioEndpointVolume)o;
    }
    public static int GetVolume() {
      float v;
      Marshal.ThrowExceptionForHR(Get(0, 0).GetMasterVolumeLevelScalar(out v));
      return (int)Math.Round(v * 100);
    }
    public static void SetVolume(int percent) {
      Guid g = Guid.Empty;
      float v = Math.Max(0, Math.Min(100, percent)) / 100f;
      Marshal.ThrowExceptionForHR(Get(0, 0).SetMasterVolumeLevelScalar(v, ref g));
    }
    public static bool GetMicMute() {
      bool m;
      Marshal.ThrowExceptionForHR(Get(1, 0).GetMute(out m));
      return m;
    }
    public static void SetMicMute(bool mute) {
      Guid g = Guid.Empty;
      Marshal.ThrowExceptionForHR(Get(1, 0).SetMute(mute, ref g));
      Marshal.ThrowExceptionForHR(Get(1, 2).SetMute(mute, ref g));
    }
  }

  public static class Win {
    [DllImport("user32.dll")] static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
    [DllImport("user32.dll")] public static extern bool LockWorkStation();
    [DllImport("powrprof.dll")] [return: MarshalAs(UnmanagedType.I1)] public static extern bool IsPwrSuspendAllowed();
    [DllImport("powrprof.dll")] [return: MarshalAs(UnmanagedType.I1)] public static extern bool SetSuspendState([MarshalAs(UnmanagedType.I1)] bool hibernate, [MarshalAs(UnmanagedType.I1)] bool force, [MarshalAs(UnmanagedType.I1)] bool disableWake);
    public static void Combo(byte[] vks) {
      foreach (byte v in vks) keybd_event(v, 0, 0, UIntPtr.Zero);
      Thread.Sleep(40);
      for (int i = vks.Length - 1; i >= 0; i--) keybd_event(vks[i], 0, 2, UIntPtr.Zero);
    }
    public static void Key(byte vk) {
      keybd_event(vk, 0, 1, UIntPtr.Zero);
      keybd_event(vk, 0, 3, UIntPtr.Zero);
    }
  }

  public sealed class Obs : IDisposable {
    readonly ClientWebSocket ws = new ClientWebSocket();
    static CancellationToken Limit() { return new CancellationTokenSource(2000).Token; }
    public void Connect(string url) { ws.ConnectAsync(new Uri(url), Limit()).GetAwaiter().GetResult(); }
    public void Send(string json) {
      byte[] b = Encoding.UTF8.GetBytes(json);
      ws.SendAsync(new ArraySegment<byte>(b), WebSocketMessageType.Text, true, Limit()).GetAwaiter().GetResult();
    }
    public string Receive() {
      byte[] b = new byte[16384];
      using (System.IO.MemoryStream all = new System.IO.MemoryStream()) {
        while (true) {
          WebSocketReceiveResult r = ws.ReceiveAsync(new ArraySegment<byte>(b), Limit()).GetAwaiter().GetResult();
          if (r.MessageType == WebSocketMessageType.Close) throw new Exception("OBS cerro la conexion");
          all.Write(b, 0, r.Count);
          if (r.EndOfMessage) return Encoding.UTF8.GetString(all.ToArray());
        }
      }
    }
    public void Dispose() { ws.Dispose(); }
  }
}
'@

# ---------- Musica: lee la cancion y controla el reproductor ----------
$script:Medios = $null
$script:AsTask = $null
try {
  Add-Type -AssemblyName System.Runtime.WindowsRuntime
  $script:AsTask = @([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
      $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and
      $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
  $null = [Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager, Windows.Media.Control, ContentType = WindowsRuntime]
} catch { $script:AsTask = $null }

function Esperar($Operacion, [type]$Tipo) {
  $t = $script:AsTask.MakeGenericMethod($Tipo).Invoke($null, @($Operacion))
  if (-not $t.Wait(1500)) { throw 'Windows tardo demasiado en responder' }
  $t.Result
}

function Get-Sesion {
  if (-not $script:AsTask) { return $null }
  if (-not $script:Medios) {
    $script:Medios = Esperar ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager]::RequestAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager])
  }
  # Si varias apps suenan, se prefiere la que esta sonando y, si no, Spotify.
  $todas = @($script:Medios.GetSessions())
  foreach ($s in $todas) { if ("$($s.GetPlaybackInfo().PlaybackStatus)" -eq 'Playing') { return $s } }
  foreach ($s in $todas) { if ($s.SourceAppUserModelId -match 'spotify') { return $s } }
  $script:Medios.GetCurrentSession()
}

function Get-Musica {
  try {
    $s = Get-Sesion
    if (-not $s) { return $null }
    $p = Esperar ($s.TryGetMediaPropertiesAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties])
    return @{ titulo = [string]$p.Title; artista = [string]$p.Artist; sonando = ("$($s.GetPlaybackInfo().PlaybackStatus)" -eq 'Playing') }
  } catch { return $null }
}

function Invoke-Musica($Orden) {
  try {
    $s = Get-Sesion
    if ($s) {
      $op = switch ($Orden) {
        'anterior' { $s.TrySkipPreviousAsync() }
        'siguiente' { $s.TrySkipNextAsync() }
        'pausa' { $s.TryTogglePlayPauseAsync() }
      }
      if (Esperar $op ([bool])) { return }
    }
  } catch { }
  $tecla = @{ anterior = 0xB1; siguiente = 0xB0; pausa = 0xB3 }[$Orden]
  [RelicDeck.Win]::Key([byte]$tecla)
}

# ---------- Sonido y teclas ----------
function Get-Volumen { try { [RelicDeck.Audio]::GetVolume() } catch { $null } }
function Set-Volumen([int]$Valor) { [RelicDeck.Audio]::SetVolume($Valor) }
function Get-MicApagado { try { [RelicDeck.Audio]::GetMicMute() } catch { $null } }
function Switch-Mic {
  $m = -not [RelicDeck.Audio]::GetMicMute()
  [RelicDeck.Audio]::SetMicMute($m)
  $m
}
function Send-Teclas([byte[]]$Teclas) { [RelicDeck.Win]::Combo($Teclas) }
function Test-Bloqueado { [bool](Get-Process -Name 'LogonUI' -ErrorAction SilentlyContinue) }
function Lock-Equipo { $null = [RelicDeck.Win]::LockWorkStation() }
function Test-Suspension { [RelicDeck.Win]::IsPwrSuspendAllowed() }
function Suspend-Equipo { $null = [RelicDeck.Win]::SetSuspendState($false, $false, $false) }
function Start-Captura { Start-Process 'ms-screenclip:' }

# ---------- Programas y paginas ----------
$script:Apps = $null
function Get-Apps {
  if (-not $script:Apps) {
    $script:Apps = @((New-Object -ComObject Shell.Application).NameSpace('shell:AppsFolder').Items() |
        ForEach-Object { [pscustomobject]@{ Nombre = $_.Name; Id = $_.Path } })
  }
  $script:Apps
}
function Open-App([string]$Nombre) {
  # Una app recien instalada puede no estar en la lista guardada: se vuelve a leer una vez.
  foreach ($vez in 1, 2) {
    $apps = @(Get-Apps)
    $a = $apps | Where-Object { $_.Nombre -eq $Nombre } | Select-Object -First 1
    if (-not $a) { $a = $apps | Where-Object { $_.Nombre.StartsWith($Nombre, [StringComparison]::CurrentCultureIgnoreCase) } | Select-Object -First 1 }
    if ($a) { Start-Process 'explorer.exe' -ArgumentList "`"shell:AppsFolder\$($a.Id)`""; return $true }
    $script:Apps = $null
  }
  $false
}
function Open-Web([string]$Url) { Start-Process $Url; $true }
function Open-Programa([string]$Ruta, [string]$Argumentos) {
  $r = [Environment]::ExpandEnvironmentVariables($Ruta)
  if (-not (Test-Path -LiteralPath $r -PathType Leaf)) { return $false }
  $p = @{ FilePath = $r; WorkingDirectory = (Split-Path $r) }
  if ($Argumentos) { $p.ArgumentList = $Argumentos }
  Start-Process @p
  $true
}

# ---------- Secretos: cifrados por Windows para este usuario ----------
function Save-Secreto([string]$Archivo, [string]$Texto) {
  ConvertTo-SecureString $Texto -AsPlainText -Force | ConvertFrom-SecureString | Set-Content -LiteralPath $Archivo
}
function Read-Secreto([string]$Archivo) {
  $s = (Get-Content -LiteralPath $Archivo -Raw).Trim() | ConvertTo-SecureString
  (New-Object System.Net.NetworkCredential('', $s)).Password
}

# ---------- OBS ----------
$ObsPuerto = 4455
function Test-Obs { [bool](Get-Process -Name 'obs64' -ErrorAction SilentlyContinue) }
function Get-Sha([string]$t) {
  $h = [System.Security.Cryptography.SHA256]::Create()
  try { [Convert]::ToBase64String($h.ComputeHash([Text.Encoding]::UTF8.GetBytes($t))) } finally { $h.Dispose() }
}
function Invoke-Obs([string]$Peticion, [string]$ArchivoClave) {
  $o = New-Object RelicDeck.Obs
  try {
    $o.Connect("ws://127.0.0.1:$ObsPuerto")
    $hola = ($o.Receive() | ConvertFrom-Json).d
    $ident = @{ rpcVersion = 1; eventSubscriptions = 0 }
    if ($hola.authentication) {
      if (-not (Test-Path -LiteralPath $ArchivoClave)) { throw 'FALTA_CLAVE' }
      $clave = Read-Secreto $ArchivoClave
      $ident.authentication = Get-Sha ((Get-Sha ($clave + $hola.authentication.salt)) + $hola.authentication.challenge)
    }
    $o.Send((@{ op = 1; d = $ident } | ConvertTo-Json -Compress))
    $null = $o.Receive()
    $o.Send((@{ op = 6; d = @{ requestType = $Peticion; requestId = 'panel' } } | ConvertTo-Json -Compress))
    $r = ($o.Receive() | ConvertFrom-Json).d
    if (-not $r.requestStatus.result) { throw "OBS rechazo la orden ($($r.requestStatus.code))" }
    [bool]$r.responseData.outputActive
  } finally { $o.Dispose() }
}

# ---------- Iniciar con Windows ----------
$AccesoArranque = Join-Path ([Environment]::GetFolderPath('Startup')) 'RelicDeck.lnk'
function Get-Arranque { Test-Path -LiteralPath $AccesoArranque }
function Set-Arranque([bool]$Activo) {
  if (-not $Activo) { if (Get-Arranque) { Remove-Item -LiteralPath $AccesoArranque }; return }
  $l = (New-Object -ComObject WScript.Shell).CreateShortcut($AccesoArranque)
  $l.TargetPath = Join-Path $env:SystemRoot 'System32\conhost.exe'
  $l.Arguments = "--headless powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$(Join-Path $PSScriptRoot 'vigilante.ps1')`""
  $l.WorkingDirectory = Split-Path $PSScriptRoot
  $l.Description = 'RelicDeck'
  $l.Save()
}

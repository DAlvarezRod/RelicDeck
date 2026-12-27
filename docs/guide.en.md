# RelicDeck guide

The detailed version of the [README](../README.en.md). The panel, the settings page and the other guides are in Spanish; the labels you need are translated here.

## Starting automatically

On the settings page, turn on **Iniciar con Windows** (start with Windows). From the next time you sign in, the panel starts without any window and restarts itself if it fails.

If the PC's address changes from time to time, reserve its IP in your router's settings. This is usually called *address reservation* or *static DHCP*.

## Customization

Open `http://localhost:8780/ajustes` **on the PC**. From there you can:

- choose a theme (Retro, Azul/blue or Claro/light) and change its colors
- add, remove and reorder buttons
- choose each button's name, icon, color and action
- see how it looks on a tablet and on a phone before saving
- decide whether the header shows the song, your own text or just the time
- see which devices are connected and change the code

The settings only open on the PC itself. A connected device can press your buttons, but it cannot change what they do or add programs.

Everything is saved in `config.json`, which you can also edit by hand:

```json
{
  "tema": { "base": "retro", "fondo": "#2b1a4a", "pantalla": "#b9ea68" },
  "cabecera": "cancion",
  "filas": [
    {
      "alto": "grande",
      "botones": [
        {
          "tipo": "grupo",
          "nombre": "Study",
          "icono": "libro",
          "abre": [
            { "web": "https://en.wikipedia.org" },
            { "app": "Spotify" }
          ]
        }
      ]
    },
    {
      "alto": "normal",
      "botones": [
        { "tipo": "anterior" },
        { "tipo": "pausa" },
        { "tipo": "siguiente" },
        { "tipo": "volumen" }
      ]
    }
  ]
}
```

| Type | What it does |
|---|---|
| `app` | Opens a program by its Start menu name |
| `web` | Opens a page in the PC's browser |
| `programa` | Runs a file, with arguments if needed |
| `grupo` | Opens several things with one tap |
| `atajo` | Presses a key combination |
| `anterior`, `pausa`, `siguiente`, `volumen` | Previous, pause, next and volume |
| `microfono`, `captura`, `bloquear`, `suspender` | Microphone, screenshot, lock and suspend |
| `obs` | Starts or stops recording in OBS |
| `pomodoro` | Timer on the panel itself |

The full list of options and icons is in [docs/configuracion.md](configuracion.md) (Spanish).

### OBS

You need OBS Studio 28 or later. In OBS, open **Tools → WebSocket Server Settings** and enable the server. Then open **`Configurar OBS.cmd`** on the PC and type the password that OBS shows. It is stored encrypted for your Windows user.

## Full screen and kiosk mode

| Device | Full screen | Keeping it on the panel |
|---|---|---|
| Android 6 or later | Tap **⛶** on the panel | Pin the screen from the security settings, or use a kiosk browser |
| Android 4.4 to 5 | Tap **⛶**, if your browser allows it | Depends on the model. Many kiosk browsers no longer run on these versions |
| iPhone and iPad | In Safari, **Share → Add to Home Screen**, then open the panel from that icon. It may ask for the code again | [Guided Access](https://support.apple.com/en-us/111795), included in iOS |
| Others | The browser's full-screen option | Depends on the system |

To keep the screen from turning off, change the timeout in the device's settings. The panel cannot prevent it by itself.

## Advanced option: unlock and have everything ready

The idea: you pick up the tablet, unlock it, the panel appears and the PC is already waiting. It has three independent parts. Use the ones your hardware allows.

**1. Showing the panel when you unlock**

- **Android:** an automation app such as MacroDroid can open the browser when you unlock. Keep a single tab open, the panel's.
- **iPhone and iPad:** the panel cannot be opened automatically on unlock. Leave Guided Access on so the panel is the last thing shown.

**2. Waking the PC**

- The panel **cannot turn on the PC**. The PC itself serves it, and a browser cannot send the wake signal (Wake-on-LAN).
- On Android you can use a Wake-on-LAN app, by itself or from your automation. Some routers can also send the signal.
- The PC, its network card and its BIOS must support it. It works best with a **network cable**; many computers do not allow it over Wi-Fi.
- Microsoft [only supports it from sleep or hibernation](https://learn.microsoft.com/en-us/troubleshoot/windows-client/setup-upgrade-and-drivers/wake-on-lan-feature), not from shutdown. Some computers manage it from shutdown thanks to their BIOS.
- To see which sleep states your PC has, run `powercfg /a`.

**3. Unlocking the PC**

- A **USB fingerprint reader compatible with Windows Hello** unlocks the PC. It does not open the panel or trigger a different action per finger.
- The panel never types your password or bypasses the lock screen.
- While the PC is locked, buttons that open programs do not work.

If the PC is off, the device cannot load the panel. If you leave the page open, it normally reconnects by itself when the PC comes back. On old devices the browser may show its error page in the meantime: reload it once.

## Security

- The panel only accepts connections from your local network, and only from devices that have the code.
- The code **does not travel over the network**. The device uses it to sign each command, and a copied command does not work a second time.
- The panel only runs the buttons you configured. It does not accept free-form commands.
- The code and the OBS password are stored encrypted on the PC.

**What it does not protect:**

- The connection is HTTP, not encrypted. Someone on your Wi-Fi could see which buttons you press or the title of the song.
- Someone who controls your network could alter the page. **Use it only on a network you trust**, never on public Wi-Fi.
- Anyone holding a connected device can press its buttons. If you lose it, change the code in the settings.
- **Do not open the panel's port on your router.**

An old device no longer gets security patches. Ideally, use it only for the panel, with no accounts or personal data. More details in [docs/seguridad.md](seguridad.md) (Spanish).

## Take care of the battery

Leaving an old device plugged in all day can damage its battery. If it swells, if the screen lifts or if it gets very hot, **unplug it and stop using it**. Lower the brightness and, if the device allows it, limit charging to 80%.

## Common problems

| What happens | What to check |
|---|---|
| The address does not open | That the PC is on, that both use the same Wi-Fi, and that Windows has the network marked as **Private** |
| It says **SIN CONEXIÓN** (no connection) | That `Iniciar.cmd` is open or **Iniciar con Windows** is on. If the address changed, check it in the settings |
| After restarting the PC, the browser shows its error page | Reload the page once |
| It asks for the code again | That you are not using a private tab and have not cleared the browser's data |
| It says the code is not correct | That it is the one currently shown in the settings. It changes if you click **Cambiar el código** (change the code) |
| A button does not open its program | That the name is the same as in the Start menu |

## Does it work with a broken screen?

The device needs a **visible picture** and a **working touchscreen**.

| Condition | Does it work? |
|---|---|
| Cracked glass, but picture and touch work | Yes. Cover it with a screen protector or clear tape so you don't cut yourself |
| Picture works, but touch fails | Only if it accepts a USB mouse, usually through an OTG adapter |
| Touch works, but there is no picture | Unreliable: you would be tapping blind. It may work if you mirror the screen to a TV |
| No picture and no touch | No, not until it is repaired |

More details in [docs/dispositivos.md](dispositivos.md#pantallas-rotas) (Spanish).

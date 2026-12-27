# RelicDeck

[Español](README.md) · **English**

Turn an old tablet or phone into a button panel for your Windows PC. Created by David Esteban Álvarez Rodríguez.

![Two Samsung tablets showing RelicDeck in front of a laptop: a white Galaxy Tab 3 Lite and a Galaxy Tab A8](docs/relicdeck.jpg)

*The same panel on a Galaxy Tab 3 Lite running Android 4.4.4 (left) and a Galaxy Tab A8 running Android 14 (right).*

The device only needs a browser and the same Wi-Fi as the PC. Nothing gets installed on it, there are no accounts, and nothing goes through the internet.

> The panel, the settings page and the guides in `docs/` are currently in Spanish only. This page translates the labels you will need.

## What it can do

- Open programs and web pages, one per button or several at once.
- Control music: previous, pause, next and volume.
- Show the time, the date and the song that is playing.
- Mute the microphone, take a screenshot, lock or suspend the PC.
- Start and stop recording in OBS Studio.
- Send keyboard shortcuts, such as `Ctrl+Shift+M`.
- Run a Pomodoro timer.

You choose the colors, the buttons, their order, their icons and what each one does. It is all done from a settings page, without touching code.

## What you need

- **PC:** Windows 10 (version 1809 or later) or Windows 11. Nothing else to install: it uses the PowerShell that ships with Windows.
- **Device:** a tablet or phone with a browser. The goal is to support Android 4.4 and iOS 9 onwards.
- **Network:** both on the same home Wi-Fi. Guest networks usually stop devices from seeing each other.

Mac and Linux are not supported as the controlled PC.

### Does it work with a broken screen?

The device needs a **visible picture** and a **working touchscreen**.

| Condition | Does it work? |
|---|---|
| Cracked glass, but picture and touch work | Yes. Cover it with a screen protector or clear tape so you don't cut yourself |
| Picture works, but touch fails | Only if it accepts a USB mouse, usually through an OTG adapter |
| Touch works, but there is no picture | Unreliable: you would be tapping blind. It may work if you mirror the screen to a TV |
| No picture and no touch | No, not until it is repaired |

More details in [docs/dispositivos.md](docs/dispositivos.md#pantallas-rotas) (Spanish).

## Installation

### 1. On the PC

1. Download the project with **Code → Download ZIP** and extract it to a permanent folder, such as `Documents\relicdeck`.
2. Double-click **`Instalar.cmd`** (install). Windows asks for administrator permission once, to let your local network reach the panel's port. It opens nothing to the internet.
3. Double-click **`Iniciar.cmd`** (start). The settings page opens in the PC's browser and shows two things:
   - the panel's **address**, similar to `http://192.168.1.50:8780`
   - the **code** (*código*) to connect your device

If Windows warns you that the file came from the internet, make sure you downloaded it from this repository before continuing.

### 2. On the tablet or phone

1. Connect it to the same Wi-Fi as the PC.
2. Open the browser and type the **address**.
3. Type the 16-character **code** and tap **Conectar** (connect). You are only asked the first time.

You can now tap the buttons.

### 3. Starting automatically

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

The full list of options and icons is in [docs/configuracion.md](docs/configuracion.md) (Spanish).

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

An old device no longer gets security patches. Ideally, use it only for the panel, with no accounts or personal data. More details in [docs/seguridad.md](docs/seguridad.md) (Spanish).

## Take care of the battery

Leaving an old device plugged in all day can damage its battery. If it swells, if the screen lifts or if it gets very hot, **unplug it and stop using it**. Lower the brightness and, if the device allows it, limit charging to 80%.

## Tested devices

| Device | System | Browser | Result |
|---|---|---|---|
| Samsung Galaxy Tab A8 (SM-X200) | Android 14 | Chrome | Works |
| Samsung Galaxy Tab 3 Lite (SM-T116BU) | Android 4.4.4 | Chrome | Works |

Tried it on another one? Open an issue with the model, the system version, the browser and what worked.

## Common problems

| What happens | What to check |
|---|---|
| The address does not open | That the PC is on, that both use the same Wi-Fi, and that Windows has the network marked as **Private** |
| It says **SIN CONEXIÓN** (no connection) | That `Iniciar.cmd` is open or **Iniciar con Windows** is on. If the address changed, check it in the settings |
| After restarting the PC, the browser shows its error page | Reload the page once |
| It asks for the code again | That you are not using a private tab and have not cleared the browser's data |
| It says the code is not correct | That it is the one currently shown in the settings. It changes if you click **Cambiar el código** (change the code) |
| A button does not open its program | That the name is the same as in the Start menu |

## Uninstalling

Open **`Desinstalar.cmd`** (uninstall). It removes the automatic start and the network permission. Then delete the folder.

## License

Copyright 2026 David Esteban Álvarez Rodríguez.

The code, design and guides in this repository are released under the [Apache License 2.0](LICENSE). In short, and without replacing the license:

- You can use, study, modify and share them, including commercially.
- If you distribute them, include the license, keep the authorship notices and the [NOTICE](NOTICE) file, and state which files you changed.
- What you contribute to this project is under the same license, and you remain the author of your contribution.

**Exception:** the Pixelify Sans and VT323 fonts do not belong to this project. They use the [SIL Open Font License 1.1](web/fuentes/OFL.txt).

### Name and logo

The license covers the code, not the brand. The name **RelicDeck** and its logo (`web/icono.png`) belong to David Esteban Álvarez Rodríguez.

- Any fork or modified version you publish must use **another name and another logo**.
- Do not use David's name to promote your version or to suggest that he endorses it.
- You may say where it comes from. For example: *"Based on RelicDeck, by David Esteban Álvarez Rodríguez"*, with a link to this repository.
- A fork made only to propose changes here may keep the name.

### Official version

David reserves the right to publish the official version of RelicDeck on the App Store, Google Play and other stores. None exists today: if you find an app with this name that is not linked from here, it is not official.

### No warranty

This software is provided **"AS IS"**, without warranties of any kind, express or implied. You use it at your own risk. To the extent permitted by law, its authors are not liable for damages arising from its use. The full terms are in sections 7 and 8 of the [license](LICENSE).

This project is not affiliated with Elgato, Samsung, Apple, Google, Microsoft, Spotify or the OBS Project. Their names belong to their owners.

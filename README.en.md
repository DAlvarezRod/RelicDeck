# RelicDeck

[Español](README.md) · **English**

**Your old tablet is now a remote control for your computer.**

![Two Samsung tablets showing RelicDeck in front of a laptop: a white Galaxy Tab 3 Lite and a Galaxy Tab A8](docs/relicdeck.jpg)

*The same panel on a Galaxy Tab 3 Lite running Android 4.4.4 (left) and a Galaxy Tab A8 running Android 14 (right).*

You tap a button on the tablet and something happens on the computer: a program opens, the song changes or the volume goes up. You choose the buttons and the colors.

It is free, needs no accounts and installs nothing on the tablet.

> The panel and its settings are in Spanish. This page tells you what each word means.

## What you need

1. A computer with **Windows 10 or 11**. It does not work with a Mac.
2. An **old tablet or phone** that turns on, shows a picture and reacts when you touch it. Broken screen? [See if it works](docs/guide.en.md#does-it-work-with-a-broken-screen).
3. Both on **the same Wi-Fi**, the one in your home.

## How to install it

**On the computer**

1. At the top of this page, click the green **Code** button and then **Download ZIP**.
2. Right-click what you downloaded and choose **Extract All**. Keep it somewhere you won't delete it.
3. Open the folder and double-click **`Instalar.cmd`** (install). Windows will ask for permission: say **yes**.
4. Double-click **`Iniciar.cmd`** (start). You will see an **address** and a **code** (*código*).

A black window stays open. **Don't close it:** if you do, RelicDeck turns off.

**On the tablet**

5. Open the browser, such as Chrome or Safari, and type the **address**.
6. Type the **code** and tap **Conectar** (connect).

Done! Tap a button and look at your computer. 🎉

To fill the whole screen, tap **⛶**. On iPhone and iPad, [do it this way](docs/guide.en.md#full-screen-and-kiosk-mode).

## Make it yours

On the computer, open `http://localhost:8780/ajustes`. There you can change the colors, add and remove buttons, and choose what each one does.

Tired of opening it every time? Tick **Iniciar con Windows** (start with Windows) and it will turn on by itself.

## Important rules

- 🏠 Use it **only on your home Wi-Fi**. Never in a café, a hotel or a school.
- 🤫 **Don't share the code.** Anyone who has it and is on your Wi-Fi can press your buttons.
- 🚪 **Don't open port 8780 on your router.**
- 🔋 If the tablet **swells or gets very hot**, unplug it and stop using it.

[Why, and what it does and doesn't protect](docs/guide.en.md#security)

## Not working?

| What happens | What to do |
|---|---|
| The page does not open | Check that both use the same Wi-Fi and that the black window is still open |
| It says the code is not correct | Copy it again from the settings |
| It says **SIN CONEXIÓN** (no connection) | Open `Iniciar.cmd` on the computer |
| You see an error page | Reload it once |

[More problems and fixes](docs/guide.en.md#common-problems)

## Where we tested it

| Device | System | Browser | Result |
|---|---|---|---|
| Samsung Galaxy Tab A8 (SM-X200) | Android 14 | Chrome | Works |
| Samsung Galaxy Tab 3 Lite (SM-T116BU) | Android 4.4.4 | Chrome | Works |

Tried it on another one? [Tell us](https://github.com/DAlvarezRod/RelicDeck/issues).

## How to remove it

Double-click **`Desinstalar.cmd`** (uninstall) and then delete the folder.

## Learn more

- [The detailed guide in English](docs/guide.en.md)
- [Every button, icon and option](docs/configuracion.md) (Spanish)

## Who made it and what you can do with it

**David Esteban Álvarez Rodríguez** made it. Copyright 2026.

You can use it, change it and share it, even to make money. If you share it, **say who made it**: include the [LICENSE](LICENSE) and [NOTICE](NOTICE) files, keep the authorship notices and state which files you changed. The full rules are the [Apache License 2.0](LICENSE).

The Pixelify Sans and VT323 fonts belong to other people and have [their own license](web/fuentes/OFL.txt).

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

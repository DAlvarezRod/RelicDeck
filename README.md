# RelicDeck

**Español** · [English](README.en.md)

**Tu tablet vieja ahora es un control remoto para tu computador.**

![Dos tablets Samsung con RelicDeck en pantalla, delante de un portátil: una Galaxy Tab 3 Lite blanca y una Galaxy Tab A8](docs/relicdeck.jpg)

*El mismo panel en una Galaxy Tab 3 Lite con Android 4.4.4 (izquierda) y en una Galaxy Tab A8 con Android 14 (derecha).*

Tocas un botón en la tablet y pasa algo en el computador: se abre un programa, cambia la canción o sube el volumen. Tú eliges los botones y los colores.

Es gratis, no pide cuentas y no instala nada en la tablet.

## Qué necesitas

1. Un computador con **Windows 10 u 11**. No funciona con Mac.
2. Una **tablet o un teléfono viejo** que encienda, se vea y responda cuando lo tocas. ¿Tiene la pantalla rota? [Mira si sirve](docs/dispositivos.md#pantallas-rotas).
3. Que los dos estén en **el mismo Wi-Fi**, el de tu casa.

## Cómo se instala

**En el computador**

1. Arriba en esta página, toca el botón verde **Code** y luego **Download ZIP**.
2. Haz clic derecho en lo que se descargó y elige **Extraer todo**. Guárdalo donde no lo vayas a borrar.
3. Abre la carpeta y haz doble clic en **`Instalar.cmd`**. Windows pedirá permiso: di que **sí**.
4. Haz doble clic en **`Iniciar.cmd`**. Verás una **dirección** y un **código**.

Se queda abierta una ventana negra. **No la cierres:** si la cierras, RelicDeck se apaga.

**En la tablet**

5. Abre el navegador, como Chrome o Safari, y escribe la **dirección**.
6. Escribe el **código** y toca **Conectar**.

¡Listo! Toca un botón y mira tu computador. 🎉

Para verlo en toda la pantalla, toca **⛶**. En iPhone y iPad [se hace así](docs/dispositivos.md#iphone-y-ipad).

## Hazlo tuyo

En el computador, abre `http://localhost:8780/ajustes`. Ahí puedes cambiar los colores, poner y quitar botones, y elegir qué hace cada uno.

¿Cansado de abrirlo cada vez? Marca **Iniciar con Windows** y se encenderá solo.

## Reglas importantes

- 🏠 Úsalo **solo en el Wi-Fi de tu casa**. Nunca en el de un café, un hotel o un colegio.
- 🤫 **No compartas el código.** Quien lo tenga y esté en tu Wi-Fi puede tocar tus botones.
- 🚪 **No abras el puerto 8780 en tu router.**
- 🔋 Si la tablet **se hincha o se calienta mucho**, desconéctala y no la uses más.

[Por qué, y qué protege y qué no](docs/seguridad.md)

## ¿No funciona?

| Qué pasa | Qué hacer |
|---|---|
| La página no abre | Mira que los dos usen el mismo Wi-Fi y que la ventana negra siga abierta |
| Dice que el código no es correcto | Cópialo otra vez de los ajustes |
| Dice **SIN CONEXIÓN** | Abre `Iniciar.cmd` en el computador |
| Sale una página de error | Recárgala una vez |

[Más problemas y soluciones](docs/problemas.md)

## Dónde lo hemos probado

| Dispositivo | Sistema | Navegador | Resultado |
|---|---|---|---|
| Samsung Galaxy Tab A8 (SM-X200) | Android 14 | Chrome | Funciona |
| Samsung Galaxy Tab 3 Lite (SM-T116BU) | Android 4.4.4 | Chrome | Funciona |

¿Lo probaste en otro? [Cuéntanos](https://github.com/DAlvarezRod/RelicDeck/issues).

## Cómo se quita

Haz doble clic en **`Desinstalar.cmd`** y después borra la carpeta.

## Para saber más

- [Todos los botones, íconos y opciones](docs/configuracion.md)
- [Preparar tu tablet o teléfono](docs/dispositivos.md)
- [Que se abra solo al desbloquear, y despertar el computador](docs/ritual.md)

## Quién lo hizo y qué puedes hacer con él

Lo hizo **David Esteban Álvarez Rodríguez**. Copyright 2026.

Puedes usarlo, cambiarlo y compartirlo, incluso para ganar dinero. Si lo compartes, **di quién lo hizo**: incluye los archivos [LICENSE](LICENSE) y [NOTICE](NOTICE), conserva los avisos de autoría e indica qué archivos cambiaste. Las reglas completas son la [Licencia Apache 2.0](LICENSE).

Las letras Pixelify Sans y VT323 son de otras personas y tienen [su propia licencia](web/fuentes/OFL.txt).

### Nombre y logo

La licencia cubre el código, no la marca. El nombre **RelicDeck** y su logo (`web/icono.png`) son de David Esteban Álvarez Rodríguez.

- Cualquier fork o versión modificada que publiques debe usar **otro nombre y otro logo**.
- No uses el nombre de David para promocionar tu versión ni para dar a entender que la respalda.
- Sí puedes decir de dónde viene. Por ejemplo: *«Basado en RelicDeck, de David Esteban Álvarez Rodríguez»*, con un enlace a este repositorio.
- Un fork hecho solo para proponer cambios aquí puede conservar el nombre.

### Versión oficial

David se reserva publicar la versión oficial de RelicDeck en App Store, Google Play y otras tiendas. Hoy no existe ninguna: si encuentras una app con este nombre que no esté enlazada desde aquí, no es oficial.

### Sin garantías

Este software se entrega **«TAL CUAL» («AS IS»)**, sin garantías de ningún tipo, expresas o implícitas. Lo usas bajo tu propia responsabilidad. En la medida en que la ley lo permita, sus autores no responden por daños derivados de usarlo. Los términos completos están en las secciones 7 y 8 de la [licencia](LICENSE).

Este proyecto no está afiliado a Elgato, Samsung, Apple, Google, Microsoft, Spotify ni OBS Project. Sus nombres pertenecen a sus dueños.

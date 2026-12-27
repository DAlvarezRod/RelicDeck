# RelicDeck

**Español** · [English](README.en.md)

Convierte una tablet o un teléfono viejo en un panel de botones para tu PC con Windows. Creado por David Esteban Álvarez Rodríguez.

![Dos tablets Samsung con RelicDeck en pantalla, delante de un portátil: una Galaxy Tab 3 Lite blanca y una Galaxy Tab A8](docs/relicdeck.jpg)

*El mismo panel en una Galaxy Tab 3 Lite con Android 4.4.4 (izquierda) y en una Galaxy Tab A8 con Android 14 (derecha).*

El dispositivo solo necesita un navegador y estar en el mismo Wi-Fi que el PC. No se instala nada en él, no hay cuentas y nada pasa por internet.

## Qué puede hacer

- Abrir programas y páginas, uno por botón o varios a la vez.
- Controlar la música: anterior, pausa, siguiente y volumen.
- Mostrar la hora, la fecha y la canción que suena.
- Silenciar el micrófono, capturar la pantalla, bloquear o suspender el PC.
- Iniciar y detener la grabación de OBS Studio.
- Enviar atajos de teclado, como `Ctrl+Shift+M`.
- Llevar un Pomodoro.

Tú decides los colores, los botones, su orden, sus íconos y lo que hace cada uno. Se cambia desde una pantalla de ajustes, sin tocar código.

## Qué necesitas

- **PC:** Windows 10 (versión 1809 o posterior) o Windows 11. No hay que instalar nada más: usa el PowerShell que ya trae Windows.
- **Dispositivo:** una tablet o un teléfono con navegador. El objetivo es que funcione desde Android 4.4 y iOS 9.
- **Red:** los dos en el mismo Wi-Fi de casa. Las redes de invitados suelen impedir que los dispositivos se vean entre sí.

Mac y Linux no están soportados como PC controlado.

### ¿Sirve con la pantalla rota?

El dispositivo necesita que **la imagen se vea** y que **el táctil responda**.

| Estado | ¿Sirve? |
|---|---|
| Vidrio agrietado, pero con imagen y táctil | Sí. Cúbrelo con un protector o cinta transparente para no cortarte |
| Se ve, pero el táctil falla | Solo si acepta un ratón USB, casi siempre con un adaptador OTG |
| El táctil responde, pero no se ve | Poco confiable: pulsarías a ciegas. Puede servir si duplicas la pantalla en un televisor |
| Sin imagen ni táctil | No, hasta repararlo |

Más detalles en [docs/dispositivos.md](docs/dispositivos.md#pantallas-rotas).

## Instalación

### 1. En el PC

1. Descarga el proyecto con **Code → Download ZIP** y descomprímelo en una carpeta fija, por ejemplo `Documentos\relicdeck`.
2. Abre **`Instalar.cmd`** con doble clic. Windows pedirá permiso de administrador una vez, para dejar entrar conexiones de tu red local al puerto del panel. No abre nada hacia internet.
3. Abre **`Iniciar.cmd`**. Se abrirá la pantalla de ajustes en el navegador del PC, con dos datos:
   - la **dirección** del panel, parecida a `http://192.168.1.50:8780`
   - el **código** para conectar tu dispositivo

Si Windows avisa de que el archivo viene de internet, revisa que lo descargaste de este repositorio antes de continuar.

### 2. En la tablet o el teléfono

1. Conéctalo al mismo Wi-Fi que el PC.
2. Abre el navegador y escribe la **dirección**.
3. Escribe el **código** de 16 caracteres. Solo se pide la primera vez.

Ya puedes tocar los botones.

### 3. Para que arranque solo

En la pantalla de ajustes, activa **Iniciar con Windows**. A partir de la próxima vez que inicies sesión, el panel se encenderá sin ventanas y se reiniciará si falla.

Si la dirección del PC cambia de vez en cuando, reserva su IP en la configuración de tu router. Suele llamarse *reserva de direcciones* o *DHCP estático*.

## Personalización

Abre `http://localhost:8780/ajustes` **en el PC**. Desde ahí puedes:

- elegir un tema (Retro, Azul o Claro) y cambiar sus colores
- agregar, quitar y ordenar botones
- elegir el nombre, el ícono, el color y la acción de cada botón
- ver cómo queda, en tablet y en teléfono, antes de guardar
- decidir si la cabecera muestra la canción, un texto tuyo o solo la hora
- ver qué dispositivos están conectados y cambiar el código

Los ajustes solo se abren desde el propio PC. Un dispositivo conectado puede pulsar tus botones, pero no puede cambiar qué hacen ni agregar programas.

Todo se guarda en `config.json`, que también puedes editar a mano:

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
          "nombre": "Estudio",
          "icono": "libro",
          "abre": [
            { "web": "https://es.wikipedia.org" },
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
    },
    {
      "alto": "normal",
      "botones": [
        { "tipo": "pomodoro", "minutos": 25 },
        { "tipo": "microfono" },
        { "tipo": "atajo", "nombre": "Silenciar", "icono": "campana", "teclas": "Ctrl+Shift+M" },
        { "tipo": "bloquear" }
      ]
    }
  ]
}
```

| Tipo | Qué hace |
|---|---|
| `app` | Abre un programa por el nombre que tiene en el menú Inicio |
| `web` | Abre una página en el navegador del PC |
| `programa` | Ejecuta un archivo, con argumentos si los necesita |
| `grupo` | Abre varias cosas con un toque |
| `atajo` | Pulsa una combinación de teclas |
| `anterior`, `pausa`, `siguiente`, `volumen` | Música y sonido |
| `microfono`, `captura`, `bloquear`, `suspender` | Controles del PC |
| `obs` | Inicia o detiene la grabación de OBS |
| `pomodoro` | Temporizador en el propio panel |

La lista completa de opciones e íconos está en [docs/configuracion.md](docs/configuracion.md).

### OBS

Necesitas OBS Studio 28 o posterior. En OBS, abre **Herramientas → Ajustes del servidor WebSocket** y activa el servidor. Después abre **`Configurar OBS.cmd`** en el PC y escribe la contraseña que muestra OBS. Se guarda cifrada para tu usuario de Windows.

## Pantalla completa y modo quiosco

| Dispositivo | Pantalla completa | Para que no se salga del panel |
|---|---|---|
| Android 6 o posterior | Toca **⛶** en el panel | Fija la pantalla desde los ajustes de seguridad, o usa un navegador de quiosco |
| Android 4.4 a 5 | Toca **⛶**, si tu navegador lo permite | Depende del modelo. Muchos navegadores de quiosco ya no funcionan en estas versiones |
| iPhone y iPad | En Safari, **Compartir → Agregar a inicio** y abre el panel desde ese ícono. Puede pedirte el código otra vez | [Acceso guiado](https://support.apple.com/es-lamr/111795), incluido en iOS |
| Otros | La opción de pantalla completa del navegador | Depende del sistema |

Para que la pantalla no se apague, cambia el tiempo de espera en los ajustes del dispositivo. El panel no puede impedirlo por su cuenta.

Los pasos de cada sistema están en [docs/dispositivos.md](docs/dispositivos.md).

## Opción avanzada: desbloquear y que todo esté listo

La idea: tomas la tablet, la desbloqueas, aparece el panel y el PC ya te está esperando. Tiene tres partes independientes. Usa las que tu equipo permita.

**1. Que el panel aparezca al desbloquear**

- **Android:** una app de automatización, como MacroDroid, puede abrir el navegador al desbloquear. Deja una sola pestaña, la del panel.
- **iPhone y iPad:** no se puede abrir el panel automáticamente al desbloquear. Deja Acceso guiado activo para que sea lo último que se vio.

**2. Que el PC despierte**

- El panel **no puede encender el PC**. Lo sirve el propio PC, y un navegador no puede enviar la señal de encendido (Wake-on-LAN).
- En Android puedes usar una app de Wake-on-LAN, sola o desde tu automatización. Algunos routers también envían la señal.
- El PC, su tarjeta de red y su BIOS tienen que admitirlo. Funciona mejor con **cable de red**; por Wi-Fi muchos equipos no lo permiten.
- Microsoft [solo lo admite desde suspensión o hibernación](https://learn.microsoft.com/es-es/troubleshoot/windows-client/setup-upgrade-and-drivers/wake-on-lan-feature), no desde apagado. Algunos equipos lo logran desde apagado gracias a su BIOS.
- Para ver qué estados de suspensión tiene tu PC, ejecuta `powercfg /a`.

**3. Que el PC se desbloquee**

- Un **lector de huella USB compatible con Windows Hello** desbloquea el PC. No abre el panel ni da una acción distinta a cada dedo.
- El panel nunca escribe tu contraseña ni salta la pantalla de bloqueo.
- Mientras el PC está bloqueado, los botones que abren programas no funcionan.

Si el PC está apagado, el dispositivo no puede cargar el panel. Si dejas la página abierta, normalmente se reconecta sola cuando el PC vuelve. En dispositivos viejos, el navegador puede mostrar su página de error mientras tanto: recárgala una vez.

La guía completa está en [docs/ritual.md](docs/ritual.md).

## Seguridad

- El panel solo acepta conexiones de tu red local, y solo de dispositivos que tengan el código.
- El código **no viaja por la red**. El dispositivo lo usa para firmar cada orden, y una orden copiada no sirve por segunda vez.
- El panel solo ejecuta los botones que tú configuraste. No acepta órdenes libres.
- El código y la contraseña de OBS se guardan cifrados en el PC.

**Lo que no protege:**

- La conexión es HTTP, sin cifrar. Alguien dentro de tu Wi-Fi podría ver qué botones pulsas o el título de la canción.
- Alguien con control de tu red podría alterar la página. **Úsalo solo en una red de confianza**, nunca en Wi-Fi públicos.
- Quien tenga en la mano un dispositivo conectado puede pulsar sus botones. Si lo pierdes, cambia el código en los ajustes.
- **No abras el puerto del panel en tu router.**

Un dispositivo viejo ya no recibe parches. Lo ideal es dejarlo solo para el panel, sin cuentas ni datos personales. Más detalles en [docs/seguridad.md](docs/seguridad.md).

## Cuida la batería

Un dispositivo viejo conectado todo el día puede dañar su batería. Si se hincha, si la pantalla se levanta o si se calienta mucho, **desconéctalo y deja de usarlo**. Baja el brillo y, si el dispositivo lo permite, limita la carga al 80 %.

## Dispositivos probados

| Dispositivo | Sistema | Navegador | Resultado |
|---|---|---|---|
| Samsung Galaxy Tab A8 (SM-X200) | Android 14 | Chrome | Funciona |
| Samsung Galaxy Tab 3 Lite (SM-T116BU) | Android 4.4.4 | Chrome | Funciona |

¿Lo probaste en otro? Abre un *issue* con el modelo, la versión del sistema, el navegador y qué funcionó.

## Problemas frecuentes

| Qué pasa | Qué revisar |
|---|---|
| La dirección no abre | Que el PC esté encendido, que los dos usen el mismo Wi-Fi y que en Windows la red esté marcada como **Privada** |
| Dice **SIN CONEXIÓN** | Que `Iniciar.cmd` esté abierto o **Iniciar con Windows** esté activo. Si la dirección cambió, míralo en los ajustes |
| Tras reiniciar el PC, el navegador muestra su página de error | Recarga la página una vez |
| Pide el código otra vez | Que no uses una pestaña privada ni hayas borrado los datos del navegador |
| Dice que el código no es correcto | Que sea el que aparece ahora en los ajustes. Cambia si pulsas **Cambiar el código** |
| Un botón no abre su programa | Que el nombre sea igual al del menú Inicio |

## Desinstalar

Abre **`Desinstalar.cmd`**. Quita el arranque automático y el permiso de red. Después borra la carpeta.

## Licencia

Copyright 2026 David Esteban Álvarez Rodríguez.

El código, el diseño y las guías de este repositorio se publican bajo la [Licencia Apache 2.0](LICENSE). En resumen, y sin sustituir a la licencia:

- Puedes usarlo, estudiarlo, modificarlo y compartirlo, también con fines comerciales.
- Si lo distribuyes, incluye la licencia, conserva los avisos de autoría y el archivo [NOTICE](NOTICE), e indica qué archivos cambiaste.
- Lo que aportes a este proyecto queda bajo la misma licencia, y la autoría de tu aporte sigue siendo tuya.

**Excepción:** las fuentes Pixelify Sans y VT323 no son de este proyecto. Usan la [SIL Open Font License 1.1](web/fuentes/OFL.txt).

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

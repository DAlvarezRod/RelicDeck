# Desbloquear y que todo esté listo

Son tres partes independientes. Cada una depende de tu equipo, así que empieza por la primera y sigue solo si te sirve.

## 1. El panel aparece al desbloquear (Android)

Con una app de automatización como MacroDroid:

- **Cuándo:** pantalla desbloqueada.
- **Qué hace:** abrir la aplicación del navegador. **No** uses «abrir sitio web»: crea una pestaña nueva cada vez.
- **Batería:** sin restricciones para la app de automatización, o Android la cerrará.

En el navegador, deja una sola pestaña: la del panel.

En iPhone y iPad no hay una forma equivalente. Con Acceso guiado, el panel sigue siendo lo que ves al encender la pantalla.

## 2. El PC despierta (Wake-on-LAN)

El panel no puede hacerlo: vive en el PC, y un navegador no puede enviar esa señal. La envía otra cosa, como una app de Wake-on-LAN en Android o algunos routers.

**Comprueba primero si tu PC puede**

1. Abre PowerShell y ejecuta `powercfg /a`. Si no aparece ningún estado de suspensión ni hibernación disponible, tu PC solo podría despertar desde apagado, y eso depende de la BIOS.
2. Ejecuta `powercfg /devicequery wake_programmable`. Tu tarjeta de red debería estar en la lista.
3. En la BIOS busca **Wake on LAN**, **PME** o **Power on by PCI-E**.

**Configúralo**

1. Conecta el PC al router **por cable**.
2. En el **Administrador de dispositivos**, abre tu tarjeta de red. En **Administración de energía**, permite que reactive el equipo solo con un paquete mágico.
3. Anota su dirección física (MAC) con `Get-NetAdapter`.
4. Escribe esa MAC en la app o el router, suspende el PC y prueba.

Microsoft [admite Wake-on-LAN desde suspensión o hibernación, no desde apagado](https://learn.microsoft.com/es-es/troubleshoot/windows-client/setup-upgrade-and-drivers/wake-on-lan-feature). El **inicio rápido** también suele impedirlo.

**No** abras puertos en el router para despertar el PC desde fuera de casa.

## 3. El PC se desbloquea (Windows Hello)

- Necesitas un lector de huella USB o una cámara compatible con **Windows Hello**. Se configura en **Configuración → Cuentas → Opciones de inicio de sesión**.
- El lector desbloquea Windows. No ejecuta una acción distinta por dedo.
- El panel nunca escribe tu contraseña.

## 4. El panel ya está encendido

Activa **Iniciar con Windows** en los ajustes. El panel arranca al **iniciar sesión**, no antes. Si solo suspendes o bloqueas el PC, sigue en marcha.

## Cómo queda

Desbloqueas el dispositivo, aparece el panel, el PC despierta y pones el dedo en el lector. El panel se reconecta solo en unos segundos. Si el navegador se quedó en su página de error, recárgala una vez: pasa sobre todo en dispositivos con poca memoria.

# Seguridad

## Cómo funciona

- El servidor escucha en el puerto **8780**. `Instalar.cmd` crea una regla de firewall solo para redes **privadas** y solo para tu **red local**.
- Cada PC genera un código al azar de 16 caracteres (80 bits). Lo escribes en el dispositivo y no viaja por la red.
- El dispositivo firma cada orden con HMAC-SHA256. La firma incluye la hora y un número único: una orden copiada, alterada o de hace más de 30 segundos se rechaza.
- El dispositivo envía el número de un botón, nunca una orden. El PC decide qué abre según tu `config.json`.
- Los ajustes solo se abren como `localhost` desde el propio PC, y otras páginas web no pueden usarlos.
- El código y la contraseña de OBS se guardan cifrados con tu usuario de Windows.
- El panel no se ejecuta como administrador. Solo lo pide `Instalar.cmd`, para el permiso de red.
- No envía estadísticas ni se conecta a ningún servicio.

## Qué no protege

- **La conexión no está cifrada.** Quien esté en tu Wi-Fi podría ver qué botones pulsas y qué canción suena.
- **La página tampoco está cifrada.** Alguien que controle tu red podría cambiarla y quedarse con el código cuando lo escribas. Conéctalo solo en una red de confianza.
- **El dispositivo guarda el código** en su navegador. Si lo pierdes o lo regalas, cambia el código.
- **Otras personas con sesión en el mismo PC** podrían abrir los ajustes mientras el panel está encendido.
- **Un botón `programa` ejecuta lo que le digas.** Pon solo archivos que conozcas, y revisa cualquier `config.json` ajeno antes de usarlo.

## Nunca

- Abras el puerto 8780 en tu router ni lo publiques con un túnel.
- Compartas tu `config.json`, los archivos `.clave` ni los `.log`. Git ya los ignora.

## Avisar de un problema

Si encuentras un fallo de seguridad, no lo cuentes en un *issue* público. Usa **Security → Report a vulnerability** en el repositorio.

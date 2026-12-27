# Configuración

Lo más fácil es usar la pantalla de ajustes: `http://localhost:8780/ajustes` en el PC. Esta página es para quien prefiera editar `config.json` a mano. El panel lee los cambios solo, sin reiniciarlo.

Si el archivo tiene un error, el panel sigue con la última versión buena y los ajustes te dicen qué corregir. Cada vez que guardas desde los ajustes, la versión anterior queda en `config.anterior.json`.

## Ejemplo completo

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

## Aspecto

| Campo | Valores |
|---|---|
| `tema.base` | `retro`, `azul` o `claro` |
| `tema.fondo`, `marco`, `pantalla`, `tinta`, `boton`, `texto`, `acento` | Un color como `#2b1a4a`. Opcionales: cambian el del tema |
| `cabecera` | `cancion`, `texto` o `hora` |
| `textoCabecera` | Lo que se muestra con `"cabecera": "texto"`. Hasta 160 caracteres |

`tinta` es el color de las letras dentro de la pantalla. `acento` es el de los íconos y luces.

## Filas y botones

Entre 1 y 6 filas, con entre 1 y 8 botones cada una. `alto` puede ser `normal` o `grande`. En un teléfono en vertical, las filas largas se reparten en varios renglones.

Todos los botones aceptan:

| Campo | Qué es |
|---|---|
| `tipo` | Obligatorio. Qué hace el botón |
| `nombre` | Hasta 30 caracteres |
| `icono` | Uno de la lista de abajo |
| `color` | Un color como `#4fd482`. El texto se ajusta para que se lea |

Y según el tipo:

| Tipo | Campos | Ejemplo |
|---|---|---|
| `app` | `app`: el nombre en el menú Inicio | `{ "tipo": "app", "app": "Spotify" }` |
| `web` | `web`: una dirección `https://` o `http://` | `{ "tipo": "web", "web": "https://es.wikipedia.org" }` |
| `programa` | `programa`: la ruta. `argumentos`: opcional | `{ "tipo": "programa", "programa": "%ProgramFiles%\\Carpeta\\x.exe" }` |
| `grupo` | `nombre` y `abre`: de 1 a 8 cosas, cada una con `app`, `web` o `programa` | `{ "tipo": "grupo", "nombre": "Clase", "abre": [{ "app": "Spotify" }] }` |
| `atajo` | `teclas`: hasta 5, unidas con `+` | `{ "tipo": "atajo", "teclas": "Ctrl+Shift+M" }` |
| `pomodoro` | `minutos`: de 1 a 180 | `{ "tipo": "pomodoro", "minutos": 25 }` |
| `anterior`, `pausa`, `siguiente`, `volumen`, `microfono`, `captura`, `bloquear`, `suspender`, `obs` | Ninguno más | `{ "tipo": "bloquear" }` |

En JSON, las barras de las rutas de Windows se escriben dobles: `C:\\Carpeta\\programa.exe`.

### Teclas para `atajo`

`Ctrl`, `Alt`, `Shift`, `Win`, letras, números, `F1` a `F24`, `Enter`, `Tab`, `Esc`, `Espacio`, `Supr`, `Inicio`, `Fin`, `RePag`, `AvPag`, `Izquierda`, `Derecha`, `Arriba`, `Abajo` e `Impr`.

Windows no deja que un programa envíe `Ctrl+Alt+Supr` ni `Win+L`. Para bloquear el PC, usa el tipo `bloquear`. Los atajos tampoco llegan a programas abiertos como administrador.

### Íconos

`app`, `web`, `libro`, `ia`, `codigo`, `chat`, `correo`, `musica`, `video`, `juego`, `carpeta`, `nota`, `calendario`, `campana`, `estrella`, `corazon`, `casa`, `rayo`, `teclado`, `globo`, `reloj`, `microfono`, `grabar`, `camara`, `candado`, `luna`, `anterior`, `pausa`, `siguiente`.

Son dibujos propios del proyecto. No se incluyen logos de otras marcas.

## OBS

Necesitas OBS Studio 28 o posterior. En OBS, abre **Herramientas → Ajustes del servidor WebSocket** y activa el servidor. Después abre **`Configurar OBS.cmd`** en el PC y escribe la contraseña que muestra OBS. Se guarda cifrada para tu usuario de Windows.

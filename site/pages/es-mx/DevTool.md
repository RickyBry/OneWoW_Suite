**OneWoW DevTools** es un **inspector de desarrollador** opcional. Sirve para trabajo de addons, explorar la interfaz y resolver problemas — no hace falta para jugar.

**Requiere:** núcleo [OneWoW](Home). Activa **DevTools** en [Gestionar funciones](Getting-Started) (está en el grupo de utilidades, no en la lista habitual de funciones).

**Abrir:** `/1wdt` (ver [Comandos](Slash-Commands))

La ventana se puede redimensionar. Se recuerdan tamaño y posición. **Se cierra al entrar en combate**.

---

## Para quién es

* Autores de addons que necesitan inspeccionar marcos, eventos o errores de Lua
* Quienes exploran texturas, fuentes y colores
* Quien persigue un conflicto o un error de Lua

Si solo quieres Bags, QoL y el resto de la suite de jugador, deja DevTools apagado.

---

## Qué puedes hacer

Pestañas, en este orden: **Frame**, **Events**, **Errors**, **Monitor**, **Globals**, **Textures**, **Fonts**, **Sounds**, **Colors**, **Layout**, **Editor**, **Settings**.

### Frame

Elige un marco bajo el cursor, recorre el árbol padre/hijo, busca por nombre y copia detalles. Los secretos de combate (12.0+) se ocultan cuando no se pueden leer.

### Events

Inicia, pausa y filtra un registro de eventos en vivo. Manguera opcional (todos los eventos — ruidosa).

### Errors

Errores de Lua de la sesión con trazas y copia. Lista flotante DEVMODE opcional (`/1wdt devmode`). Si está instalado **!BugGrabber**, las mismas capturas aparecen aquí.

### Monitor

Memoria por addon y columnas opcionales de CPU / perfilador del motor.

### Globals

Recorre globales, tablas `Enum` y datos de addons. Marcadores y ayudas de copia. Los secretos siguen ocultos.

### Textures, Fonts, Sounds, Colors, Layout

Recorre atlas, objetos de fuente, sonidos, selectores de color y una cuadrícula en pantalla.

### Editor

Fragmentos de Lua dentro del juego. **Run** ejecuta Lua a nivel de addon — solo ejecuta código que entiendas.

### Settings

Tema, idioma (los 11 idiomas de la suite) y botón del minimapa.

---

## Consejos

* Actívalo solo cuando lo necesites. Es una utilidad, no parte del conjunto de jugador predeterminado.
* La ventana no se queda abierta en combate.
* Errores y detalles de marcos se copian mejor desde aquí que desde el spam del chat.

## Relacionado

* [Primeros pasos](Getting-Started)
* [Comandos](Slash-Commands)
* [Developers](Developers)

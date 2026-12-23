Instala **OneWoW** (obligatorio) y solo las carpetas `OneWoW_*` opcionales que quieras. No hace falta copiar todos los addons del paquete.

## Obtener el paquete

| Origen | Notas |
|--------|--------|
| **CurseForge** | Instala y actualiza como cualquier otro addon |
| **Discord** | El bot de la comunidad entrega un zip con la misma forma que CurseForge |
| **GitHub** | Vale si ya clonas repositorios — esta página no enseña git |

Sitio y comunidad: [https://onewow.net/](https://onewow.net/)

## Pon las carpetas en AddOns

1. Descomprime el zip hasta ver carpetas llamadas `OneWoW`, `OneWoW_Bags`, `OneWoW_QoL` — no una carpeta extra envolviendo todo.
2. Copia esas carpetas a:

 ```text
 World of Warcraft\_retail_\Interface\AddOns\
 ```

3. En la pantalla de selección de personaje, abre **AddOns** y activa `OneWoW` más los módulos opcionales que hayas instalado.
4. Entra (o `/reload` si ya estabas en el mundo).
5. Escribe `/1w` para abrir el hub.
6. Usa **Gestionar funciones** para activar o desactivar módulos opcionales. Desactivar una función la **descarga** — no solo la oculta.

## Qué significa cada carpeta

| Tipo | Ejemplos | Notas |
|------|----------|--------|
| **Obligatorio** | `OneWoW` | Hub central e interfaz compartida |
| **Módulos de función** | `OneWoW_Bags`, `OneWoW_QoL`, `OneWoW_AltTracker`, `OneWoW_Catalog`, `OneWoW_Trackers`, `OneWoW_Notes`, `OneWoW_ShoppingList`, `OneWoW_Mail`, `OneWoW_DirectDeposit` | Actívalos en Gestionar funciones |
| **Datos de Catalog** | `OneWoW_CatDB_*` | Paquetes CatDB (un addon por expansion, Otros y profesiones) — actívalos con Catalog|
| **Datos de AltTracker** | `OneWoW_AltTracker_*` | Datos acompañantes de AltTracker — actívalos con AltTracker |
| **Herramientas** | `OneWoW_Utility_DevTool` | Inspector de desarrollador opcional, dentro del juego |

Si una función se ve vacía tras activarla, confirma que sus carpetas de datos también están en `AddOns` y activadas.

## Relacionado

* [Primeros pasos](Getting-Started)
* [FAQ](FAQ)

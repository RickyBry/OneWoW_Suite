**OneWoW Direct Deposit** mantiene el oro y los objetos elegidos moviéndose entre tus bolsas y bancos de forma automática — sobre todo el **Banco de la banda guerrera**.

**Requiere:** núcleo [OneWoW](Home). Activa **Direct Deposit** en [Gestionar funciones](Getting-Started).

**Abrir:** `/1wdd` (ver [Comandos](Slash-Commands)). Depósito manual: `/1wdd deposit`; pausa/parada: `/1wdd pause` o `stop`.

---

## Objetivos de oro

* Define cuánto oro debe conservar cada personaje
* Déjalo en blanco para ignorar el objetivo de oro hasta que pongas un valor; usa **0** para depositar todo el oro en la banda guerrera cuando el depósito esté activado
* Al abrir el banco: deposita el exceso en la banda guerrera, o retira si estás por debajo del objetivo
* Valores predeterminados de toda la cuenta con anulaciones por personaje (útil para alts banco frente a personajes principales)

---

## Depósito automático de objetos

* Monta una lista por ID de objeto, arrastrando, o con **atajos de añadido rápido** al pasar el ratón por un objeto de las bolsas
* Destino por objeto: Banco de la banda guerrera, Banco personal o Banco de hermandad
* Los depósitos se ejecutan al abrir un banco coincidente
* **Deposit Now** o `/1wdd deposit` para un barrido bajo demanda; `/1wdd pause` o `stop` para parar a mitad
* Las descripciones pueden mostrar el destino en cola de los objetos listados

### Barrido de ligados a la banda guerrera

Opcional: al abrir un banco, deposita en el Banco de la banda guerrera todos los objetos ligados a la banda guerrera de las bolsas. Los que ya están en tu lista por objeto siguen su propia ruta.

Excepciones a conservar:

* **Keep by Keyword** — expresión como `#potion | #flask` (el mismo lenguaje que [la búsqueda de Bags](Bags-Search-Syntax))
* **Keep Specific Items** — deja siempre esos ID de objeto en las bolsas

---

## Atajos de teclado

En **Menú de juego → Teclado → OneWoW Direct Deposit** (también resumido dentro del addon):

* Abrir o cerrar la ventana
* Depositar objetos ahora
* Añadido rápido a Banco personal / de la banda guerrera / de hermandad al pasar el ratón por un objeto

---

## Consejos

* Pon un objetivo de oro cómodo en tu principal y `0` (o un pequeño colchón) en los alts de farmeo.
* Usa Keep-by-Keyword para que los consumibles que quieres en las bolsas sobrevivan a un barrido de ligados a la banda guerrera.

## Relacionado

* [Sintaxis de búsqueda de Bags](Bags-Search-Syntax)
* [Comandos](Slash-Commands)
* [Primeros pasos](Getting-Started)

**OneWoW Shopping List** sigue lo que necesitas comprar, fabricar o farmear — y muestra lo que ya tienes en este personaje o en toda la cuenta.

**Requiere:** núcleo [OneWoW](Home). Activa **Shopping List** en [Gestionar funciones](Getting-Started).

**Abrir:** `/1wsl` (ver [Comandos](Slash-Commands))

---

## Listas y colores de estado

* Varias listas (**Main List** fijada más las tuyas); favoritos, cambiar nombre, importar/exportar
* Añade objetos por ID, arrastra desde las bolsas o pega una lista (los nombres sin resolver se pueden corregir con **Scan All**)
* Cantidades por objeto más un multiplicador de lista que escala todo
* Colores de estado: **verde** (este personaje lo cubre), **azul** (la banda guerrera / los alts lo cubren), **amarillo** (parcial), **rojo** (nada)
* Pasa el ratón para ver ubicaciones exactas; clic derecho para mover objetos o empezar un pedido de fabricación

Extras de comando: `show` / `hide` / `help` / `add <itemID>` en cualquier alias de Shopping List.

---

## Fabricación

En la página de fabricación de profesión:

* **Make List** / **Add to Active** / **Add to List** — mete los componentes de la receta en una lista (**Mayús+clic** para fijar el recuento)
* El **Craft** verde de una fila crea una sublista `Craft: …` de componentes (se fusiona si vuelves a pedir fabricación)

Con **OneWoW_CatDB_TradeSkillDB** instalado, Craft puede elegir recetas y mostrar qué personajes las conocen; los componentes por calidad se tratan como intercambiables al escanear. Los **pedidos** de fabricación tienen botones parecidos para “pasar componentes a la lista”.

---

## Bolsas, descripciones y alts

* Icono de carrito en huecos de bolsa que están en una lista; búsqueda opcional en la casa de subastas y botones de bolsa “abrir Shopping List” (todo se puede desactivar)
* Las descripciones muestran lo necesario frente a lo poseído cuando el objeto está en una lista
* **Search Alts** (por lista) cuenta bolsas/bancos de alts y bancos de hermandad conocidos; el banco de la banda guerrera siempre cuenta
* Sin **Storage** de AltTracker, el escaneo se limita a las bolsas de este personaje + banco de la banda guerrera
* Aviso de botín en el chat cuando cae un objeto de la lista (reutilización corta por objeto)

---

## Consejos

* Activa Shopping List en Gestionar funciones aunque dejes el hub de AltTracker apagado — Storage puede cargarse igual para el escaneo de alts.
* Mantén los datos **Tradeskills** de Catalog si dependes de Craft / el selector de recetas.

## Relacionado

* [Bags](Bags)
* [Catalog](Catalog)
* [AltTracker](AltTracker)
* [Comandos](Slash-Commands)

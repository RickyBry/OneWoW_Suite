Questions fréquentes sur l'installation et l'usage de OneWoW. D'autres entrées s'ajouteront au fil du support communautaire.

## Installation et dossiers

### Ai-je besoin de chaque dossier `OneWoW_*` ?

Non. Installez **OneWoW** (obligatoire) plus les fonctions optionnelles que vous voulez. Voir [Installation](Install).

### Catalog ou AltTracker a l'air vide

Ces fonctions ont besoin de leurs dossiers de données associés (`OneWoW_CatDB_*` / `OneWoW_AltTracker_*`), présents et activés. Les données Catalog sont les packs CatDB (un addon par extension, Autre et metiers). Activez la fonction parente dans **Gérer les fonctionnalités** ; les associés se chargent avec elle. Voir [Catalog](Catalog) et [AltTracker](AltTracker).

### Où récupérer le paquet ?

CurseForge ou le zip du bot communautaire Discord — même organisation. Site : [https://onewow.net/](https://onewow.net/).

## Gérer les fonctionnalités

### J'ai désactivé un module, mais on le sent encore « là »

Désactiver dans **Gérer les fonctionnalités** **décharge** l'add-on — il n'est pas seulement masqué. S'il apparaît encore, vérifiez que le dossier n'est pas forcé uniquement dans la liste Add-ons de la sélection des personnages, puis `/reload`.

### Puis-je utiliser Shopping List sans AltTracker ?

Oui. Activez Shopping List dans Gérer les fonctionnalités ; Storage peut se charger pour le scan des alts/banques même si le hub AltTracker est éteint. Voir [Shopping List](Shopping-List).

## Recherche et mots-clés

### Pourquoi les mots-clés `#` localisés d'un autre add-on ne marchent pas ?

Les mots-clés OneWoW sont **uniquement en anglais** (`#epic`, `#armor`, …). Importez les dialectes de catégories étrangers via Bags **Importer depuis...** pour les convertir. Voir [Syntaxe de recherche](Bags-Search-Syntax).

### Les commandes slash ne font rien

La fonction doit être **installée et activée**. Ouvrez [Commandes slash](Slash-Commands) pour la liste, puis vérifiez Gérer les fonctionnalités.

## Conflits et aide

### Bags contre les sacs par défaut / d'autres add-ons de sacs

N'activez qu'une UI de sacs principale, celle que vous voulez vraiment, sinon raccourcis et cadres se chevauchent. OneWoW Bags s'ouvre avec `/1wbags` (voir [Bags](Bags)).

### Où demander de l'aide ?

[https://onewow.net/support/](https://onewow.net/support/) liste tous les canaux : docs de ce site, e-mail, Discord, commentaires CurseForge et tickets GitHub. Choisissez-en un. Préférez cela à l'édition de l'interface wiki GitHub.

## Voir aussi

* [Installation](Install)
* [Premiers pas](Getting-Started)
* [Commandes slash](Slash-Commands)

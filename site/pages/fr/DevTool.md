**OneWoW DevTools** est un **inspecteur développeur** optionnel. Il sert au travail d'add-on, à explorer l'UI et au dépannage — pas obligatoire pour jouer.

**Prérequis :** noyau [OneWoW](Home). Activez **DevTools** dans [Gérer les fonctionnalités](Getting-Started) (groupe utilitaire, pas la liste de fonctions habituelle).

**Ouvrir :** `/1wdt` (voir [Commandes slash](Slash-Commands))

La fenêtre est redimensionnable. Taille et position sont mémorisées. Elle **se ferme quand vous entrez en combat**.

---

## À qui ça s'adresse

* Auteurs d'add-ons qui doivent inspecter cadres, événements ou erreurs Lua
* Bricoleurs d'UI qui parcourent textures, polices et couleurs
* Quiconque chasse un conflit ou une erreur Lua

Si vous voulez seulement Bags, QoL et le reste de la suite joueur, laissez DevTools éteint.

---

## Ce que vous pouvez faire

Onglets, dans l'ordre : **Frame**, **Events**, **Errors**, **Monitor**, **Globals**, **Textures**, **Fonts**, **Sounds**, **Colors**, **Layout**, **Editor**, **Settings**.

### Frame

Choisir un cadre sous le curseur, parcourir l'arbre parent/enfant, chercher par nom et copier les détails. Les secrets de combat (12.0+) sont masqués quand ils ne sont pas lisibles.

### Events

Démarrer, mettre en pause et filtrer un journal d'événements en direct. Firehose optionnel (tous les événements — bruyant).

### Errors

Erreurs Lua de la session avec traces de pile et copie. Liste flottante DEVMODE optionnelle (`/1wdt devmode`). Si **!BugGrabber** est installé, les mêmes captures s'affichent ici.

### Monitor

Mémoire par add-on et colonnes CPU / profileur moteur optionnelles.

### Globals

Parcourir les globales, tables `Enum` et données d'add-on. Signets et aides à la copie. Les secrets restent masqués.

### Textures, Fonts, Sounds, Colors, Layout

Parcourir atlas, objets de police, sons, sélecteurs de couleur et une grille à l'écran.

### Editor

Extraits Lua en jeu. **Run** exécute du Lua au niveau add-on — n'exécutez que du code que vous comprenez.

### Settings

Thème, langue (les 11 locales de la suite) et bouton de minicarte.

---

## Conseils

* Ne l'activez que quand vous en avez besoin. C'est un utilitaire, pas le set joueur par défaut.
* La fenêtre ne reste pas ouverte en combat.
* Erreurs et détails de cadres se copient plus sûrement d'ici que depuis le spam du chat.

## Voir aussi

* [Premiers pas](Getting-Started)
* [Commandes slash](Slash-Commands)
* [Développeurs](Developers)

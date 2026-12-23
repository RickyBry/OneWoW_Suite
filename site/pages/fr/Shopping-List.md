**OneWoW Shopping List** suit ce que vous devez acheter, fabriquer ou farmer — et montre ce que vous possédez déjà sur ce personnage ou sur le compte.

**Prérequis :** noyau [OneWoW](Home). Activez **Shopping List** dans [Gérer les fonctionnalités](Getting-Started).

**Ouvrir :** `/1wsl` (voir [Commandes slash](Slash-Commands))

---

## Listes et couleurs d'état

* Plusieurs listes (**Liste principale** épinglée plus les vôtres) ; favoris, renommer, import/export
* Ajouter des objets par ID, glisser depuis les sacs, ou coller une liste (les noms non résolus se corrigent avec **Scanner tout**)
* Quantités par objet plus un multiplicateur de liste qui multiplie tout
* Couleurs d'état : **vert** (ce personnage couvre), **bleu** (le bataillon / les alts couvrent), **jaune** (partiel), **rouge** (rien)
* État au survol pour les emplacements exacts ; clic droit pour déplacer des objets ou lancer une commande d'artisanat

Extras slash : `show` / `hide` / `help` / `add <itemID>` sur n'importe quel alias Shopping List.

---

## Artisanat

Sur la page de fabrication du métier :

* **Faire une liste** / **Ajouter à * Liste** / **Ajouter à la liste** — pousser les composants d'une recette dans une liste (**Maj+clic** pour fixer le nombre de fabrications)
* **FABRIQUER** vert sur une ligne crée une sous-liste `Craft: …` de composants (fusionne si vous relancez la commande)

Avec **OneWoW_CatDB_TradeSkillDB** installé, FABRIQUER peut choisir des recettes et montrer quels personnages les connaissent ; les composants par palier de qualité sont traités comme interchangeables au scan. Les **commandes** d'artisanat ont des boutons similaires « pousser les composants vers la liste ».

---

## Sacs, infobulles et alts

* Icône panier sur les emplacements de sac présents sur une liste ; recherche HV optionnelle et boutons de sac « ouvrir Shopping List » (tout désactivable)
* Les infobulles montrent besoin vs possédé quand l'objet est listé
* **Recherche alts** (par liste) compte sacs/banques des alts et banques de guilde connues ; la banque de bataillon compte toujours
* Sans **Storage** d'AltTracker, le scan se limite aux sacs de ce personnage + banque de bataillon
* Alerte de butin en chat quand un objet listé drop (court temps de recharge par objet)

---

## Conseils

* Activez Shopping List dans Gérer les fonctionnalités même si le hub AltTracker reste éteint — Storage peut quand même se charger pour le scan d'alts.
* Gardez les données Catalog **Tradeskills** si vous comptez sur FABRIQUER / le sélecteur de recettes.

## Voir aussi

* [Bags](Bags)
* [Catalog](Catalog)
* [AltTracker](AltTracker)
* [Commandes slash](Slash-Commands)

**OneWoW Direct Deposit** fait circuler automatiquement l'or et des objets choisis entre vos sacs et vos banques — surtout la **banque de bataillon**.

**Prérequis :** noyau [OneWoW](Home). Activez **Direct Deposit** dans [Gérer les fonctionnalités](Getting-Started).

**Ouvrir :** `/1wdd` (voir [Commandes slash](Slash-Commands)). Dépôt manuel : `/1wdd deposit` ; pause/arrêt : `/1wdd pause` ou `stop`.

---

## Objectifs d'or

* Fixer combien d'or chaque personnage doit garder
* Laisser vide pour ignorer le ciblage d'or jusqu'à ce que vous entriez une valeur ; **0** dépose tout l'or vers le bataillon quand le dépôt est activé
* À l'ouverture de la banque : déposer l'excédent vers le bataillon, ou retirer si vous êtes sous l'objectif
* Défauts à l'échelle du compte avec overrides par personnage (pratique pour alts banque vs mains)

---

## Dépôt automatique d'objets

* Construire une liste par ID d'objet, glisser-déposer, ou **raccourcis d'ajout rapide** en survolant un objet de sac
* Destination par objet : Banque de bataillon, Banque personnelle ou Banque de guilde
* Les dépôts s'exécutent à l'ouverture d'une banque correspondante
* **Déposer Maintenant** ou `/1wdd deposit` pour un passage à la demande ; `/1wdd pause` ou `stop` pour interrompre en cours
* Les infobulles peuvent afficher la destination en file pour les objets listés

### Balayage des objets liés au bataillon

Optionnel : à l'ouverture d'une banque, déposer chaque objet lié au bataillon des sacs dans la banque de bataillon. Les objets déjà sur votre liste par objet gardent leur propre routage.

Exceptions à conserver :

* **Conserver par Mot-Clé** — expression du type `#potion | #flask` (même langage que [la recherche Bags](Bags-Search-Syntax))
* **Conserver des Objets Spécifiques** — laisser toujours ces ID d'objet dans les sacs

---

## Raccourcis

Sous **Menu de jeu → Raccourcis → OneWoW Direct Deposit** (aussi résumé dans l'add-on) :

* Bascule de la fenêtre
* Déposer les objets maintenant
* Ajout rapide vers Banque personnelle / Banque de bataillon / Banque de guilde en survolant un objet

---

## Conseils

* Fixez un objectif d'or confortable sur le main et `0` (ou une petite réserve) sur les alts de farm.
* Utilisez Conserver par Mot-Clé pour que les consommables que vous voulez dans les sacs survivent à un balayage des objets liés au bataillon.

## Voir aussi

* [Syntaxe de recherche Bags](Bags-Search-Syntax)
* [Commandes slash](Slash-Commands)
* [Premiers pas](Getting-Started)

Installez **OneWoW** (obligatoire) plus uniquement les dossiers `OneWoW_*` optionnels dont vous avez besoin. Vous n'êtes pas obligé de copier tous les add-ons du paquet.

## Récupérer le paquet

| Source | Remarques |
|--------|-----------|
| **CurseForge** | Installez et mettez à jour comme n'importe quel autre add-on |
| **Discord** | Commande du bot communautaire qui donne un zip au même format que CurseForge |
| **GitHub** | Convient si vous clonez déjà des dépôts — cette page n'enseigne pas git |

Site et communauté : [https://onewow.net/](https://onewow.net/)

## Placer les dossiers dans AddOns

1. Décompressez le zip jusqu'à voir des dossiers nommés `OneWoW`, `OneWoW_Bags`, `OneWoW_QoL` — pas un dossier enveloppe en plus autour de tout.
2. Copiez ces dossiers ici :

 ```text
 World of Warcraft\_retail_\Interface\AddOns\
 ```

3. À l'écran de sélection des personnages, ouvrez **Add-ons** et activez `OneWoW` plus les modules optionnels installés.
4. Connectez-vous (ou `/reload` si vous étiez déjà en jeu).
5. Tapez `/1w` pour ouvrir le hub.
6. Utilisez **Gérer les fonctionnalités** pour activer ou désactiver les modules optionnels. Désactiver une fonction **décharge** le module — il n'est pas seulement masqué.

## Ce que signifient les dossiers

| Type | Exemples | Remarques |
|------|----------|-----------|
| **Obligatoire** | `OneWoW` | Hub central et UI partagée |
| **Modules de fonctions** | `OneWoW_Bags`, `OneWoW_QoL`, `OneWoW_AltTracker`, `OneWoW_Catalog`, `OneWoW_Trackers`, `OneWoW_Notes`, `OneWoW_ShoppingList`, `OneWoW_Mail`, `OneWoW_DirectDeposit` | Activer dans Gérer les fonctionnalités |
| **Données Catalog** | `OneWoW_CatDB_*` | Packs CatDB (un addon par extension, Autre et metiers) — activer avec Catalog|
| **Données AltTracker** | `OneWoW_AltTracker_*` | Données associées à AltTracker — activer avec AltTracker |
| **Outils** | `OneWoW_Utility_DevTool` | Inspecteur développeur optionnel en jeu |

Si une fonction semble vide après activation, vérifiez que ses dossiers de données associés sont bien présents sous `AddOns` et activés.

## Voir aussi

* [Premiers pas](Getting-Started)
* [FAQ](FAQ)

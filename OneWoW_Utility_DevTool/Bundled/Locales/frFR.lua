-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

local ADDON_NAME, ns = ...

OneWoW.Locale:Register("OneWoW", "frFR", {
    ["ADDON_TITLE"] = "OneWoW",
    -- Name shown on Baganator's corner-widget list.
    ["BAGANATOR_WIDGET_LABEL"] = "Incrustations OneWoW",
    -- Machine-drafted.
    ["PICKER_TITLE"] = "Sélecteur d'icônes",
    ["PICKER_BACKGROUNDS"] = "Arrière-plans",
    ["PICKER_FRAMES"] = "Cadres",
    ["PICKER_ICONS"] = "Icônes",
    ["PICKER_ADVANCED"] = "Commandes avancées",
    ["PICKER_SPECIAL"] = "Options spéciales",
    ["PICKER_PRESETS"] = "Modèles prédéfinis",
    ["PICKER_LINK"] = "Lier au modèle",
    ["PICKER_COPY"] = "Utiliser une copie",
    ["PICKER_LINK_HINT"] = "Les modifications de ce modèle s'appliquent aux icônes liées. Modifier l'icône en crée une copie.",
    ["PICKER_SAVE_AS"] = "Enregistrer sous",
    ["PICKER_DELETE_PROMPT"] = "Supprimer ce modèle enregistré ?",
    ["PICKER_DELETED_HINT"] = "Les icônes liées conserveront leur dernière apparence.",
    ["PICKER_NAME"] = "Nom du modèle",
    ["PICKER_FAVORITE_NAME"] = "Nommez ce favori, puis appuyez sur Entrée ou cliquez sur Enregistrer sous.",
    ["PICKER_BAD_NAME"] = "Saisissez un nom qui n'est pas déjà utilisé.",
    ["PICKER_BAD_IMPORT"] = "Code de modèle invalide.",
    ["PICKER_CODE"] = "Collez ici un code de modèle.",
    ["PICKER_RESET_LAYER"] = "Réinitialiser le calque",
    ["PICKER_RESET_ALL"] = "Tout réinitialiser",
    ["PICKER_RESTORE"] = "Utiliser le modèle par défaut",
    ["PICKER_NO_ICON"] = "Aucune icône",
    ["PICKER_NO_CUSTOM_ICON"] = "Aucune icône personnalisée",
    ["PICKER_ORIGINAL"] = "Original",
    ["PICKER_TRANSPARENT"] = "Transparent",
    ["PICKER_CONTEXT"] = "Aperçu sur",
    ["PICKER_NOTES"] = "Liste des notes",
    ["PICKER_ITEM"] = "Objet dans le sac",
    ["PICKER_VISIBLE"] = "Visible",
    ["PICKER_THEME"] = "Thème",
    ["PICKER_QUALITY"] = "Qualité d'objet",
    ["PICKER_NOTE_COLOR"] = "Couleur de la note",
    ["PICKER_TIP_ORIGINAL"] = "Conserve les couleurs d'origine de ce calque.",
    ["PICKER_TIP_CUSTOM"] = "Choisissez une teinte pour ce calque. Cliquez sur l'échantillon pour la modifier plus tard.",
    ["PICKER_TIP_THEME"] = "Utilise la couleur d'accent principale du thème. Elle change avec le thème.",
    ["PICKER_TIP_THEME2"] = "Utilise la couleur d'accent secondaire du thème. Elle change avec le thème.",
    ["PICKER_TIP_CLASS"] = "Utilise la couleur de la classe du personnage.",
    ["PICKER_TIP_QUALITY"] = "Utilise la couleur correspondant à la qualité de l'objet.",
    ["PICKER_TIP_NOTE"] = "Utilise la couleur attribuée à la note.",
    ["PICKER_TIP_RARITY"] = "Utilise la couleur correspondant à la rareté actuelle.",
    ["PICKER_TIP_FACTION"] = "Utilise la couleur de la faction.",
    ["PICKER_ANGLE"] = "Rotation",
    ["PICKER_THICKNESS"] = "Épaisseur",
    ["PICKER_FLIP_X"] = "Retourner horizontalement",
    ["PICKER_FLIP_Y"] = "Retourner verticalement",
    ["PICKER_SHAPE"] = "Forme",
    ["PICKER_ADDITIVE"] = "Fusion additive",
    ["PICKER_PULSE"] = "Pulsation",
    ["PICKER_FADE"] = "Fondu",
    ["PICKER_BOUNCE"] = "Rebond",
    ["PICKER_SHAKE"] = "Secousse",
    ["PICKER_FLOAT"] = "Flottement",
    ["PICKER_BREATHE"] = "Lueur pulsée",
    ["PICKER_ORBIT"] = "Orbite",
    ["PICKER_SPARKLE"] = "Étincelles",
    ["PICKER_SHIMMER"] = "Chatoiement",
    ["PICKER_INTENSITY"] = "Intensité",
    ["PICKER_REVERSE"] = "Inverser le sens",
    ["PICKER_DELAY"] = "Délai de répétition (s)",
    ["PICKER_RECENT"] = "Utilisés récemment",
    ["PICKER_ATLASES"] = "Atlas de Blizzard",
    ["PICKER_GAME"] = "Icônes du jeu",
    ["PICKER_GAME_ONLY"] = "Seules les icônes de Blizzard sont autorisées. Choisissez une icône du jeu ou saisissez son ID de fichier.",
    ["PICKER_CREST_ONLY"] = "Choisissez un blason OneWoW.",
    ["PICKER_INPUT"] = "Atlas, ID de fichier, chemin ou nom de fichier",
    ["PICKER_CUSTOM_HELP"] = "Images personnalisées",
    ["PICKER_CUSTOM_STEPS"] = "Placez une image fixe au format PNG, TGA ou BLP directement dans ce dossier :\n%s\n\nDans le champ du bas, saisissez le nom du fichier avec son extension (par exemple MyIcon.png), puis cliquez sur %s.",
    ["PICKER_CUSTOM_SIZE"] = "Évitez les images animées. Privilégiez un fichier léger et essayez une taille de 128x128 pixels. Les grandes images occupent plus de mémoire une fois chargées.",
    ["PICKER_INVALID"] = "Image indisponible.",
    ["PICKER_EMPTY"] = "Aucune image correspondante.",
    ["PICKER_PRESET_GOLD"] = "Or légendaire",
    ["PICKER_PRESET_RARE"] = "Ennemi rare",
    ["PICKER_PRESET_DANGER"] = "PNJ dangereux",
    ["PICKER_PRESET_QUEST"] = "Marqueur de quête",
    ["PICKER_PRESET_TREASURE"] = "Coffre au trésor",
    ["PICKER_PRESET_NOTE"] = "Note importante",
    ["PICKER_PRESET_COLLECT"] = "Objet de collection manquant",
    ["PICKER_PRESET_UPGRADE"] = "Amélioration d'équipement",
    ["PICKER_ARTWORK"] = "Image",
    ["PICKER_LAYERS"] = "Calques",
    ["PICKER_LAYER"] = "Calque",
    -- UI Test window (DevTool)
    ["UITEST_TITLE"] = "Test de l'interface",
    ["DEBUG_PANEL_TITLE"] = "Débogage",
    -- Machine-drafted.
    ["DEBUG_ICON_WATCH"] = "Icône sous le curseur",
    ["DEBUG_ICON_WATCH_TIP"] = "Survolez une icône OneWoW. Un clic copie le chemin du média. Clic droit ou Echap arrête.",
    ["DEBUG_ICON_NONE"] = "Aucune icône OneWoW",
    ["DEBUG_ICON_MISSING"] = "Manquant: %s",
    ["DEBUG_MISSING_PINK"] = "Medias OneWoW manquants en rose",
    ["DEBUG_MISSING_PINK_TIP"] = "Peint en rose un fichier media OneWoW manquant. Les autres addons ne sont pas touches. Desactive tant que vous ne l'activez pas.",
    -- Machine-drafted.
    ["DEBUG_IDR_TITLE"] = "Revue du createur d icones",
    ["DEBUG_IDR_HINT"] = "Cliquez une ligne pour ouvrir cet écran.",
    ["DEBUG_IDR_UNMARKED"] = "Non marque",
    ["DEBUG_IDR_COUNTS"] = "%d garder, %d supprimer, %d non marques",
    ["DEBUG_IDR_FILTER_ALL"] = "Tous les emplacements",
    ["DEBUG_IDR_LOC_TODO"] = "Ligne de liste",
    ["DEBUG_IDR_LOC_NOTE_PROPS"] = "Proprietes de la note",
    ["DEBUG_IDR_LOC_SECTION_MENU"] = "Menu d en-tete de section",
    ["DEBUG_IDR_LOC_STEP_MENU"] = "Menu de ligne d etape",
    ["DEBUG_IDR_LOC_USER_OVERLAY"] = "Superposition utilisateur",
    ["DEBUG_IDR_LOC_SECTION"] = "Section",
    ["DEBUG_IDR_LOC_GROUP"] = "Icone de groupe",
    ["DEBUG_IDR_DOES_SHORTCUT"] = "Definit l icone du raccourci de recherche selectionne",
    ["DEBUG_IDR_DOES_STANDALONE"] = "Ouvre un createur d icones autonome sans cible",
    ["DEBUG_IDR_DOES_NOTE"] = "Definit l icone de cette note",
    ["DEBUG_IDR_DOES_TODO"] = "Definit l icone d un element de liste",
    ["DEBUG_IDR_DOES_CATEGORY"] = "Definit l icone d une categorie",
    ["DEBUG_IDR_DOES_PIN"] = "Definit l apparence de ce pin",
    ["DEBUG_IDR_DOES_PACK"] = "Definit l apparence partagee d un pack de pins",
    ["DEBUG_IDR_DOES_TRACKER_LIST"] = "Definit l icone de cette liste",
    ["DEBUG_IDR_DOES_TRACKER_SECTION"] = "Definit l icone de cette section",
    ["DEBUG_IDR_DOES_TRACKER_STEP"] = "Definit l icone de cette etape",
    ["DEBUG_IDR_DOES_CURSOR"] = "Definit cette apparence de curseur",
    ["DEBUG_IDR_DOES_OVERLAY"] = "Definit cette icone de superposition",
    ["DEBUG_IDR_DOES_BLIZZARD"] = "Ouvre le selecteur d icone unique sur les fenetres d icones Blizzard",
    ["DEBUG_IDR_DOES_BAG_SECTION"] = "Definit cette icone de section",
    ["DEBUG_IDR_DOES_BAG_CATEGORY"] = "Definit cette icone de categorie",
    ["DEBUG_IDR_DOES_BAG_GROUP"] = "Definit cette icone de groupe",
    ["DEBUG_IDR_DOES_BANK_TAB"] = "Choisit l icone de l onglet de banque",
    ["DEBUG_IDR_DOES_SHIPMENT"] = "Definit cette icone d envoi",
    ["DEBUG_IDR_DOES_SHOP_LIST"] = "Definit cette icone de liste",
    ["DEBUG_IDR_DOES_FARM_GROUP"] = "Definit l icone de ce groupe de farm",
    ["DEBUG_IDR_HINT_SHORTCUT"] = "Selectionnez un raccourci, puis utilisez le lien Createur d icones.",
    ["DEBUG_IDR_HINT_ADD_NOTE"] = "Cliquez Ajouter une note pour voir le bouton Createur d icones.",
    ["DEBUG_IDR_HINT_NOTE_PROPS"] = "Ouvrez les proprietes de la note pour voir le bouton Createur d icones.",
    ["DEBUG_IDR_HINT_NOTE_CAT"] = "Cliquez Gerer les categories pour voir les icones de categorie.",
    ["DEBUG_IDR_HINT_WAYPINS_OFF"] = "Les OneWay Pins sont desactives. Activez-les pour revoir cet emplacement.",
    ["DEBUG_IDR_HINT_PACK_LOOK"] = "Ouvrez un pack de pins, puis Apparence du pack.",
    ["DEBUG_IDR_HINT_RIGHT_CLICK"] = "Clic droit sur la ligne ou la cellule nommee dans cette entree.",
    ["DEBUG_IDR_HINT_EDIT_LIST"] = "Cliquez Modifier sur la liste selectionnee.",
    ["DEBUG_IDR_HINT_EDIT_SECTION"] = "Cliquez Modifier sur une section.",
    ["DEBUG_IDR_HINT_EDIT_STEP"] = "Cliquez Modifier sur une etape.",
    ["DEBUG_IDR_HINT_OVERLAY_UPGRADE"] = "Selectionnez Superposition d amelioration d equipement.",
    ["DEBUG_IDR_HINT_OVERLAY_USER"] = "Selectionnez une superposition utilisateur.",
    ["DEBUG_IDR_HINT_MACROS"] = "Ouvrez un selecteur d icone de macro pour voir le bouton Createur d icones.",
    ["DEBUG_IDR_HINT_GROUP_BY"] = "Selectionnez une categorie et reglez Grouper par sur autre chose que aucun.",
    ["DEBUG_IDR_HINT_BANK_TAB"] = "Clic droit sur un onglet de banque, puis cliquez l icone d onglet.",
    ["DEBUG_IDR_HINT_SHIPMENT"] = "Selectionnez un envoi.",
    ["DEBUG_IDR_HINT_SHOP_LIST"] = "Clic droit sur une liste, puis Icone de liste.",
    ["DEBUG_IDR_HINT_FARM"] = "Clic droit sur un en-tete de groupe de farm.",
    ["UITEST_CORE"] = "Cœur",
    ["UITEST_SCREENS"] = "Écrans",
    ["UITEST_POPUPS"] = "Fenêtres",
    ["UITEST_CONFIRMS"] = "Confirmations",
    ["UITEST_CAT_MAIN"] = "Principal",
    ["UITEST_CAT_DIALOGS"] = "Dialogues",
    ["UITEST_CAT_CONFIRMATIONS"] = "Confirmations",
    ["UITEST_CAT_BUTTONS"] = "Boutons",
    ["UITEST_CAT_CONTROLS"] = "Contrôles",
    ["UITEST_BUTTON_VIEW"] = "Aperçu du bouton",
    ["UITEST_CONTROL_VIEW"] = "Aperçu du contrôle",
    ["UITEST_PREVIEW_LANG"] = "Langue du test",
    ["UITEST_HINT"] = "Les dialogues et les confirmations ouvrent la vraie fenêtre. Leurs boutons ne font que fermer. Les lignes de bouton et de contrôle montrent le contrôle de l'addon. Elles ne prennent pas de clic.",
    ["UITEST_COPY_LINK"] = "Copier le lien",
    ["UITEST_COPY_TEXT"] = "Copier le texte",
    ["UITEST_PASTE"] = "Coller",
    ["UITEST_AUCTIONATOR"] = "Avis Auctionator",
    ["UITEST_TSM"] = "Avis TSM",
    ["UITEST_CATALOG_REPORT"] = "Rapport du catalogue",
    ["UITEST_DELETE_ROLE"] = "Supprimer le rôle",
    ["UITEST_DELETE_SHORTCUT"] = "Supprimer le raccourci",
    ["UITEST_SAMPLE"] = "Exemple",
    ["UITEST_TOAST"] = "Alerte",
    ["UITEST_TOAST_INSTANCE"] = "Alerte d'instance",
    ["POPUP_TRIM"] = "Bordure d'accent sur les popups",
    ["DROP_SHADOW"] = "Ombres portées",
    ["TITLE_BAR_FILL"] = "Remplissage de la barre de titre",
    ["TITLE_BAR"] = "Barre de titre",
    ["TITLE_BAR_NORMAL"] = "Normale",
    ["TITLE_BAR_THIN"] = "Fine",
    ["HUB_NAV"] = "Navigation",
    ["HUB_NAV_DESC"] = "Menus ou onglets en haut de la fenêtre.",
    ["HUB_NAV_DROPDOWNS"] = "Menus",
    ["HUB_NAV_TABS"] = "Onglets",

    -- Addon loader (ns:GetLoadFailureText); other tokens use Blizzard ADDON_* constants
    ["LOAD_FAIL_COMBAT"] = "Impossible de charger cet addon en combat - réessayez une fois le combat terminé.",
    ["LOAD_FAIL_OPTED_OUT"] = "Cet addon est désactivé en douceur pour ce personnage - activez-le d'abord dans Gérer les fonctionnalités.",
    ["LOAD_FAIL_UNKNOWN"] = "Cet addon n'a pas pu être chargé.",

    ["HOME_TAB"] = "Accueil",
    ["SEARCH_NO_RESULTS"] = "Aucun paramètre ou fonctionnalité correspondant.",
    ["PROFILES_SUBTAB"] = "Profils",

    -- Profiles
    ["PROFILES_SETTINGS_TITLE"] = "Reglages de l'interface et des addons",
    ["PROFILES_SETTINGS_DESC"] = "Enregistre le theme, la langue, les overlays, les reglages du portail et toutes les options QoL de OneWoW. Exportez pour partager, ou importez depuis un autre joueur.",
    ["PROFILES_NAME"] = "Nom du profil",
    ["PROFILES_SAVE"] = "Enregistrer le profil",
    ["PROFILES_IMPORT_PROFILE"] = "Importer un profil",
    ["PROFILES_IMPORT"] = "Importer",
    ["PROFILES_EMPTY"] = "Aucun profil pour l'instant. Enregistrez-en un au-dessus.",
    ["PROFILES_DEFAULT_BADGE"] = "Defaut du compte - se met a jour seul",
    ["PROFILES_ACTIVE"] = "Actif",
    ["PROFILES_UPDATED"] = "Mis a jour : %s",
    ["PROFILES_SAVED_AT"] = "Enregistre : %s",
    ["PROFILES_CORE"] = "Noyau",
    ["PROFILES_CORE_DETAIL"] = "Noyau (%s)",
    ["PROFILES_QOL"] = "QoL (%d modules)",
    ["PROFILES_CVARS"] = "%d CVars",
    ["PROFILES_EXPORT"] = "Exporter",
    ["PROFILES_LOAD"] = "Charger",
    ["PROFILES_RESTORE_NOW"] = "Restaurer maintenant",
    ["PROFILES_SELECT_ALL"] = "Tout selectionner",
    ["PROFILES_DELETE_TITLE"] = "Supprimer le profil",
    ["PROFILES_DELETE_MSG"] = "Supprimer le profil de reglages %s ? C'est definitif.",
    ["PROFILES_NAME_EMPTY"] = "Le nom du profil ne peut pas etre vide.",
    ["PROFILES_NAME_RESERVED"] = "Le nom %s est reserve.",
    ["PROFILES_SAVED_OK"] = "Profil de reglages enregistre : %s",
    ["PROFILES_IMPORTED_OK"] = "Profil de reglages importe : %s",
    ["PROFILES_IMPORT_FAIL"] = "Echec de l'import : %s",
    ["PROFILES_EXPORT_TITLE"] = "Exporter le profil : %s",
    ["PROFILES_EXPORT_HINT"] = "Selectionnez tout et copiez (Ctrl+A, Ctrl+C) pour partager ce profil :",
    ["PROFILES_EXPORT_FILE"] = "-- Profil de réglages OneWoW\n-- Version : 1\n",
    ["PROFILES_IMPORT_TITLE"] = "Importer un profil de reglages d'interface et d'addons",
    ["PROFILES_IMPORT_HINT"] = "Collez les donnees exportees ci-dessous, puis cliquez sur Importer :",
    ["PROFILES_ERR_EMPTY"] = "Saisie vide",
    ["PROFILES_ERR_PARSE"] = "Erreur de lecture",
    ["PROFILES_ERR_EXEC"] = "Erreur d'execution",
    ["PROFILES_ERR_FORMAT"] = "Format invalide",
    ["PROFILES_ERR_UNKNOWN"] = "Erreur inconnue",
    ["PROFILES_IMPORTED_NAME"] = "Importe",
    ["PROFILES_IMPORTED_DEFAULT"] = "Defaut importe",
    ["PROFILES_CHAR_TITLE"] = "Sauvegarde du personnage",
    ["PROFILES_CHAR_DESC"] = "Sauvegarde l'ensemble du personnage : raccourcis, macros, reglages du jeu, addons actives et donnees OneWoW. Exportez pour restaurer sur un reroll ou partager.",
    ["PROFILES_CHAR_KEYBINDS"] = "Raccourcis",
    ["PROFILES_CHAR_ACC_MACROS"] = "Macros du compte",
    ["PROFILES_CHAR_CHAR_MACROS"] = "Macros du personnage",
    ["PROFILES_CHAR_GAME"] = "Reglages du jeu",
    ["PROFILES_CHAR_ADDON_SET"] = "Ensemble d'addons",
    ["PROFILES_CHAR_ADDON_SETTINGS"] = "Reglages des addons",
    ["PROFILES_CHAR_WITH_COUNT"] = "%s (%d)",
    ["PROFILES_CHAR_EMPTY"] = "Aucun profil de personnage pour l'instant.",
    ["PROFILES_CHAR_SAVED_BY"] = "Enregistre par %s",
    ["PROFILES_CHAR_KEYBINDS_N"] = "Raccourcis (%d)",
    ["PROFILES_CHAR_ACC_MACROS_N"] = "Macros du compte (%d)",
    ["PROFILES_CHAR_CHAR_MACROS_N"] = "Macros du personnage (%d)",
    ["PROFILES_CHAR_CVARS_N"] = "CVars (%d)",
    ["PROFILES_CHAR_ADDONS_N"] = "Addons (%d)",
    ["PROFILES_CHAR_SETTINGS_N"] = "Reglages des addons (%d)",
    ["PROFILES_CHAR_RESTORE"] = "Restaurer",
    ["PROFILES_CHAR_DELETE_TITLE"] = "Supprimer le profil de personnage",
    ["PROFILES_CHAR_DELETE_MSG"] = "Supprimer le profil de personnage %s ? C'est definitif.",
    ["PROFILES_CHAR_SAVED_OK"] = "Profil de personnage enregistre : %s",
    ["PROFILES_CHAR_DELETED"] = "Profil de personnage supprime : %s",
    ["PROFILES_CHAR_RESTORED"] = "Profil de personnage restaure : %s",
    ["PROFILES_CHAR_RESULT"] = "- %s",
    ["PROFILES_CHAR_RELOAD"] = "Un rechargement de l'interface est necessaire pour appliquer les changements.",
    ["PROFILES_CHAR_RELOAD_TITLE"] = "Rechargement requis",
    ["PROFILES_CHAR_RELOAD_MSG"] = "Un rechargement de l'interface est necessaire pour appliquer les reglages restaures. Recharger maintenant ?",
    ["PROFILES_CHAR_RELOAD_NOW"] = "Recharger maintenant",
    ["PROFILES_CHAR_RESTORE_TITLE"] = "Restaurer le profil : %s",
    ["PROFILES_CHAR_SELECT"] = "Choisissez quoi restaurer :",
    ["PROFILES_CHAR_EXPORT_HINT"] = "Selectionnez tout et copiez (Ctrl+A, Ctrl+C) pour partager ce profil :",
    ["PROFILES_CHAR_EXPORT_FILE"] = "-- Profil de personnage OneWoW\n-- Version : 1\n",
    ["PROFILES_CHAR_IMPORT_TITLE"] = "Importer un profil de personnage",
    ["PROFILES_CHAR_IMPORTED"] = "Profil de personnage importe : %s",
    ["PROFILES_CHAR_MACRO_SKIP"] = "Limite de macros atteinte, ignore : %s",
    ["PROFILES_CHAR_ERR_NAME"] = "Nom de profil manquant",
    ["PROFILES_CHAR_N_KEYBINDS"] = "%d raccourcis",
    ["PROFILES_CHAR_N_ACC_MACROS"] = "%d macros du compte",
    ["PROFILES_CHAR_N_CHAR_MACROS"] = "%d macros du personnage",
    ["PROFILES_CHAR_N_GAME"] = "%d reglages du jeu",
    ["PROFILES_CHAR_N_ADDON_SET"] = "%d changements de l'ensemble d'addons",
    ["PROFILES_CHAR_N_SETTINGS"] = "%d reglages d'addons",
    ["MANAGE_FEATURES_SUBTAB"] = "Gérer les fonctionnalités",

    -- Roles & Alts settings tab
    ["ROLES_ALTS_SUBTAB"] = "Rôles et alts",
    ["ROLES_ALTS_TITLE"] = "Rôles et alts",
    ["ROLES_ALTS_DESC"] = "Créez des rôles (comme Artisans ou Mains), assignez-y des personnages et gérez ceux que OneWoW suit. Les rôles permettent aux infobulles d'afficher les infos d'alt uniquement pour les personnages qui vous intéressent.",
    ["ROLES_ALTS_NEED_AT"] = "Les rôles et les rerolls nécessitent OneWoW AltTracker.",
    ["ROLES_ALTS_INSTALL"] = "Installer",
    ["ROLES_SECTION"] = "Rôles",
    ["ROLES_SECTION_DESC"] = "Regroupez vos personnages en rôles nommés. Un personnage peut appartenir à plusieurs rôles. Les infobulles avec filtrage d'alt peuvent cibler ces rôles.",
    ["ROLE_PRIORITY_DESC"] = "Dans \"Gérer les fonctionnalités\", le premier rôle qui définit une fonctionnalité l'emporte. Les choix du personnage priment sur les rôles.",
    ["ROLE_MOVE_UP"] = "Monter le rôle",
    ["ROLE_MOVE_DOWN"] = "Descendre le rôle",
    ["ROLES_NEW_BTN"] = "+ Nouveau rôle",
    ["ROLES_NONE"] = "Aucun rôle pour l'instant. Créez-en un pour commencer.",
    ["ROLES_MEMBER_COUNT"] = "%d personnage(s)",
    ["ROLES_ASSIGN_BTN"] = "Assigner",
    ["ROLES_NEW_TITLE"] = "Nouveau rôle",
    ["ROLES_RENAME_TITLE"] = "Renommer le rôle",
    ["ROLES_NAME_LABEL"] = "Nom du rôle",
    ["ROLES_DELETE_CONFIRM"] = "Supprimer le rôle \"%s\" ? Les données des personnages sont conservées ; seul le regroupement par rôle est supprimé.",
    ["ROLES_ASSIGN_NONE"] = "Aucun personnage trouvé.",
    ["CHAR_LIST_TITLE"] = "Listes de personnages",
    ["CHAR_LIST_DESC"] = "Choisissez les informations affichées lors de la sélection d'un personnage dans OneWoW. Le nom apparaît toujours, accompagné du royaume en cas d'homonymie. Les membres de la guilde n'apparaissent que si vous pouvez sélectionner d'autres joueurs.",
    ["CHAR_LIST_GUILD"] = "Inclure les membres de la guilde",
    ["CHAR_LIST_COLOR"] = "Utiliser les couleurs de classe dans les listes",
    ["CHAR_LIST_REALM"] = "Afficher le royaume",
    ["CHAR_LIST_LEVEL"] = "Afficher le niveau",
    ["CHAR_LIST_RANK"] = "Afficher le grade de guilde",
    ["CHARS_SECTION"] = "Personnages",
    ["CHARS_SECTION_DESC"] = "Chaque personnage pour lequel OneWoW a des données. Sélectionnez les personnages supprimés ou renommés en jeu et retirez-les de toutes les bases OneWoW. Un rechargement de l'interface suit la suppression.",
    ["CHARS_NEED_ALTTRACKER"] = "Chargez AltTracker pour afficher et gérer vos personnages.",
    ["CHARS_REMOVE_BTN"] = "Supprimer la sélection",
    ["CHARS_COUNT"] = "%d personnages trouvés dans toutes les bases",
    ["CHARS_NONE"] = "Aucun personnage trouvé dans une base.",
    ["CHARS_ROLES_LABEL"] = "Rôles :",
    ["CHARS_NO_ROLES"] = "-",
    ["CHARS_REMOVE_CONFIRM_TITLE"] = "Confirmer la suppression",
    ["CHARS_REMOVE_CONFIRM"] = "Supprimer définitivement %d personnage(s) de TOUTES les bases OneWoW ?\n\n|cFFFF6666%s|r\n\nCette action est irréversible. Un rechargement de l'interface suivra.",
    ["CHARS_REMOVE_NONE_SELECTED"] = "Aucun personnage sélectionné.",
    ["SETTINGS_ROLES_ALTS_POINTER"] = "Les rôles de personnages, le filtrage d'alt des infobulles et la suppression des personnages effacés des bases OneWoW se gèrent dans Paramètres / %s.",
    ["SETTINGS_ROLES_ALTS_BTN"] = "Ouvrir Rôles et alts",
    ["HOME_STANDALONE_ADDONS"] = "Addons autonomes",
    ["HOME_STATUS_NOT_FOUND"] = "Introuvable",
    ["PLACEHOLDER_ENABLE_POINTER"] = "Activer depuis",
    ["AGGREGATOR_PLACEHOLDER_DESC"] = "Cette vue combine les données de plusieurs extensions. Activez l'une des sources ci-dessous dans Gérer les fonctionnalités pour voir des objets.",
    ["HOME_MINIMAP_PLACEHOLDER"] = "Bientôt disponible",

    ["MODULE_ALTTRACKER"] = "AltTracker",
    ["MODULE_CATALOG"] = "Catalog",
    ["MODULE_DIRECTDEPOSIT"] = "Direct Deposit",
    ["MODULE_NOTES"] = "Notes",
    ["MODULE_QOL"] = "QoL",
    ["MODULE_SHOPPINGLIST"] = "Shopping List",
    ["MODULE_TRACKERS"] = "Trackers",

    ["MODULE_BAGS"] = "Bags",
    ["MODULE_DEVTOOLS"] = "DevTools",

    ["MINIMAP_TOOLTIP_HINT"] = "Cliquez pour basculer OneWoW",
    ["MINIMAP_MODULES_LOADED"] = "%d modules chargés",
    ["MINIMAP_RIGHT_CLICK"] = "Clic droit pour les options",

    -- CopyPaste dialog (ns.CopyPaste)
    ["COPYPASTE_HINT_COPY"] = "Appuyez sur Ctrl+C pour copier",
    ["COPYPASTE_HINT_COPY_MAC"] = "Appuyez sur Cmd+C pour copier",

    ["WIZARD_TITLE"] = "Bienvenue dans OneWoW",
    ["MANAGE_SCOPE_LABEL"] = "Appliquer à :",
    ["MANAGE_SCOPE_ALL"] = "Tous les personnages",
    ["MANAGE_INHERIT"] = "Rétablir les réglages hérités",
    ["MANAGE_CUSTOMIZED"] = "Personnalisé",
    ["MANAGE_ROLE_PREFIX"] = "Rôle : %s",
    ["MANAGE_OFFLINE_HINT"] = "Les choix enregistrés prendront effet à la prochaine connexion. Les add-ons désactivés dans WoW doivent être réactivés dans la liste des add-ons.",
    ["MANAGE_SCOPE_HELP"] = "Les personnages héritent des réglages des rôles, puis de ceux de \"Tous les personnages\". Le bouton \"Rétablir les réglages hérités\" restaure ces réglages lorsque vous appliquez les modifications.",
    ["MANAGE_RESET_PENDING"] = "Les réglages hérités seront rétablis lorsque vous appliquerez les modifications.",
    ["MANAGE_ROLE_MISSING"] = "Ce rôle a été supprimé. Sélectionnez une autre cible.",
    ["MANAGE_CURRENT"] = "%s (actuel)",
    ["MANAGE_KEEP_EDITS"] = "Transférer uniquement les modifications non enregistrées à la nouvelle sélection ou les abandonner ?",
    ["MANAGE_ROLE_HINT"] = "Ce rôle prime sur \"Tous les personnages\". Les rôles plus prioritaires et les choix individuels gardent la priorité. Les modifications prendront effet à la prochaine connexion.",
    ["MANAGE_ACCOUNT_HINT"] = "Ces réglages s'appliquent par défaut à tous les personnages. Les réglages propres à chaque rôle et personnage sont conservés.",
    ["WIZARD_HERO_TITLE"] = "Composez votre configuration OneWoW",
    ["WIZARD_HERO_SUBTITLE"] = "Choisissez les addons que vous utilisez vraiment. OneWoW gère les modules de données de support.",
    ["WIZARD_HERO_DESC"] = "Commencez par un préréglage, puis affinez chaque carte de fonctionnalité. Les addons décochés sont entièrement désactivés après rechargement et ne consomment ni mémoire, ni CPU, ni SavedVariables.",
    ["WIZARD_HERO_CALLOUT"] = "Assistant de configuration intelligent",
    ["WIZARD_PRESET_MINIMAL"] = "Minimal",
    ["WIZARD_PRESET_MANUAL"] = "Manuel",
    ["WIZARD_APPLY_TOOLTIP"] = "Appliquer sans recharger. Réactiver une fonctionnalité désactivée en douceur la charge maintenant. Les fonctionnalités décochées cessent de se charger au prochain rechargement ou à la prochaine connexion.",
    ["WIZARD_APPLY_BLOCKED_TOOLTIP"] = "Utilisez Appliquer et recharger : réactiver un addon désactivé dans la liste d'addons de WoW nécessite un rechargement.",
    ["WIZARD_APPLY_NO_CHANGES_TOOLTIP"] = "Aucune modification en attente à appliquer.",
    ["WIZARD_APPLY_RELOAD"] = "Appliquer et recharger",
    ["WIZARD_APPLY_RELOAD_TOOLTIP"] = "Écrire les modifications dans la liste d'addons de WoW et recharger maintenant. À utiliser pour désactiver complètement une fonctionnalité dans la liste de WoW, ou pour en réactiver une qui y est désactivée.",
    ["WIZARD_APPLY_RELOAD_SOFT_ONLY_TOOLTIP"] = "Aucun rechargement nécessaire. Utilisez Appliquer ou le bouton Charger l'addon de chaque ligne pour l'activation/désactivation en douceur.",
    ["WIZARD_LOAD_ADDON"] = "Charger l'addon",
    ["WIZARD_LOAD_ADDON_TOOLTIP"] = "Charger cette fonctionnalité maintenant, sans rechargement.",
    ["WIZARD_LOAD_DATA_ADDONS"] = "Charger les addons de données",
    ["WIZARD_LOAD_DATA_ADDONS_TOOLTIP"] = "Charger cette fonctionnalité et ses addons de données sélectionnés maintenant, sans rechargement.",
    ["WIZARD_DONT_SHOW_AGAIN"] = "Ne plus afficher",
    ["WIZARD_GROUP_FEATURES"] = "Fonctionnalités principales",
    ["WIZARD_SUMMARY_SELECTED"] = "Addons sélectionnés",
    ["WIZARD_SUMMARY_SELECTED_FORMAT"] = "%d / %d",
    ["WIZARD_SUMMARY_DATA"] = "Modules de données",
    ["WIZARD_SUMMARY_DATA_FORMAT"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_CATALOG"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_ALTTRACKER"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_ALSO_REQUIRED"] = "Also required: %s",
    ["WIZARD_STORE_BUNDLED"] = "Bundled",
    ["WIZARD_STORE_REQUIRED_BY"] = "Required by %s",
    ["WIZARD_WHATS_AFFECTED"] = "What's affected?",
    ["WIZARD_CAT_DATA_JOURNAL_DESC"] = "Instance and encounter data for the Journal tab and item search.",
    ["WIZARD_CAT_DATA_QUESTS_DESC"] = "Base de quêtes et suivi d'achèvement pour cette extension et la précédente.",
    ["WIZARD_CAT_DATA_QUESTS_ARCHIVE_DESC"] = "Données de quêtes de Classic à Dragonflight. Chargées quand vous parcourez d'anciennes extensions, cherchez toutes les quêtes ou consultez les récompenses.",
    ["WIZARD_CAT_DATA_VENDORS_DESC"] = "PNJ, marchands, rencontres et details vendeur de la recherche d'objets.",
    ["WIZARD_CAT_DATA_TRADESKILLS_DESC"] = "Recipe database; required by Shopping List craft features.",
    ["WIZARD_CAT_DATA_ITEMDB_DESC"] = "Noms et identite des objets pour la recherche d'objets, le butin du journal, les marchands et les recettes.",
    ["WIZARD_CAT_DATA_ERA_DESC"] = "Lieux, PNJ, quetes, objets et epingles de carte pour cette extension. Ouvrir un onglet Catalog charge ces donnees. Decochez un sujet pour le passer.",
    ["WIZARD_CAT_DATA_OTHER_DESC"] = "Lignes Catalog non assignees. Elles passent dans une extension des que nous en connaissons une.",
    ["WIZARD_AFFECTED_JOURNAL_TITLE"] = "Disabling Journal Data",
    ["WIZARD_AFFECTED_JOURNAL_BODY"] = "In Catalog:\n• Journal tab empty\n• Item Search drop filter and drop details\n• Collection status on journal loot\n• Navigate-to-instance from toasts\n\nElsewhere:\n• QoL Item Tracker - no instance/encounter lines on item tooltips\n• QoL - no collection grid on instance-entry toasts or ESC instance panel",
    ["WIZARD_AFFECTED_QUESTS_TITLE"] = "Disabling Quests Data",
    ["WIZARD_AFFECTED_QUESTS_BODY"] = "In Catalog:\n• Quests tab empty (including active-quest views)\n• Item Search quest-reward filter and details\n• Open-to-quest navigation\n\nElsewhere:\n• Notes - no associated-quest list on NPCs\n• Journal - no View Quest or quest completion on journal loot (also needs Quests)\n• AltTracker settings - quest completion not listed for character purge\n• QoL Item Tracker - no quest reward lines on item tooltips",
    ["WIZARD_AFFECTED_QUESTS_ARCHIVE_TITLE"] = "Désactiver les archives de quêtes",
    ["WIZARD_AFFECTED_QUESTS_ARCHIVE_BODY"] = "Dans Catalog:\n• Les quêtes de Classic à Dragonflight manquent dans l'onglet Quêtes, la recherche et les récompenses de Item Search\n\nCette extension et la précédente fonctionnent toujours avec le pack Quêtes.",
    ["WIZARD_AFFECTED_VENDORS_TITLE"] = "Disabling NPC Database",
    ["WIZARD_AFFECTED_VENDORS_BODY"] = "In Catalog:\n• NPCs tab empty\n• Item Search vendor filter and sold-by details\n• Open-to-NPC navigation\n\nElsewhere:\n• Core - no Open NPC in Catalog on NPC context menus\n• QoL Item Tracker - no vendor lines on item tooltips",
    ["WIZARD_AFFECTED_TRADESKILLS_TITLE"] = "Disabling Tradeskills Data",
    ["WIZARD_AFFECTED_TRADESKILLS_BODY"] = "In Catalog:\n• Tradeskills tab empty\n• Item Search crafted filter and recipe details (including known-by alts)\n\nElsewhere:\n• ShoppingList - no craft detection, craft orders, recipe picker, or crafting-quality inventory rollup\n• QoL Professions Panel - no supplemental alt recipe data from tradeskill scans\n• QoL Item Tracker - no profession lines on item tooltips",
    ["WIZARD_AFFECTED_CATALOG_TITLE"] = "Desactiver Catalog",
    ["WIZARD_AFFECTED_CATALOG_BODY"] = "Catalog lui-meme :\n• Tous les onglets Catalog vides\n• Aucune donnee d'extension, Autre ou metiers ne se charge\n\nAilleurs :\n• Les cartes de zone ESC et AFK n'ont plus de donnees de zone ou de donjon\n• Les infobulles d'objet n'affichent plus drop, vendeur, quete ou recette\n• Le panneau Metiers QoL n'a plus de recettes Catalog\n• Detection d'artisanat, commandes et choix de recettes de ShoppingList sont vides\n• Lieux de metier et recettes connues d'AltTracker sont limites\n\nUtilisez Appliquer et recharger pour retirer Catalog de la memoire s\'il a deja ete charge cette session.",
    ["WIZARD_AFFECTED_ITEMDB_TITLE"] = "Desactiver la base d'objets",
    ["WIZARD_AFFECTED_ITEMDB_BODY"] = "Dans Catalog :\n• Les noms et les lignes de recherche d'objets s'amenuisent\n• Le butin du journal, le stock des marchands et les recettes perdent les noms d'objets fournis jusqu'au remplissage en direct\n\nAilleurs :\n• Le suivi d'objets QoL et les autres ecrans qui joignent l'identite d'un objet attendent les noms en direct",
    ["WIZARD_SUMMARY_RELOAD"] = "État de rechargement",
    ["WIZARD_SUMMARY_PENDING"] = "Modifications en attente",
    ["WIZARD_RELOAD_TEXT"] = "Sélection de fonctionnalités enregistrée. Recharger l'interface pour appliquer ?",
    ["WIZARD_RELOAD_NOW"] = "Recharger maintenant",
    ["WIZARD_FEATURE_ALTTRACKER"] = "AltTracker",
    ["WIZARD_FEATURE_ALTTRACKER_DESC"] = "Tableau de bord multi-personnages pour la progression, l'or, les métiers, la banque, les enchères et les verrous.",
    ["WIZARD_FEATURE_CATALOG"] = "Catalog",
    ["WIZARD_FEATURE_CATALOG_DESC"] = "Encyclopedie de la suite : journaux, PNJ, metiers, quetes, sources d'objets, objets de collection et logement. Les autres fenetres OneWoW utilisent aussi ces donnees.",
    ["WIZARD_FEATURE_NOTES"] = "Notes",
    ["WIZARD_FEATURE_NOTES_DESC"] = "Prenez des notes pour les personnages, joueurs, PNJ, zones, objets et OneWay Pins.",
    ["WIZARD_FEATURE_WAYPINS"] = "OneWay Pins",
    ["WIZARD_FEATURE_WAYPINS_DESC"] = "Reperes personnalises sur la carte du monde et la minicarte. Desactive l'onglet, les icones et les menus d'ajout. Les epingles enregistrees restent.",
    ["WIZARD_FEATURE_TRACKERS"] = "Trackers",
    ["WIZARD_FEATURE_TRACKERS_DESC"] = "Créez des listes de suivi personnalisées, des guides, des quotidiennes, des hebdomadaires et des tâches.",
    ["WIZARD_FEATURE_QOL"] = "QoL",
    ["WIZARD_FEATURE_QOL_DESC"] = "Pack de fonctionnalités : ramassage auto, réparation auto, coordonnées, montures, panneaux et options d'interface.",
    ["WIZARD_FEATURE_BAGS"] = "Bags",
    ["WIZARD_FEATURE_BAGS_DESC"] = "Interface unifiée pour sacs, banque et banque de guilde avec catégories, tri et imports.",
    ["WIZARD_FEATURE_SHOPPINGLIST"] = "Shopping List",
    ["WIZARD_FEATURE_SHOPPINGLIST_DESC"] = "Listes d'achats et de matériaux d'artisanat tenant compte des métiers et de l'inventaire des rerolls.",
    ["WIZARD_FEATURE_DIRECTDEPOSIT"] = "Direct Deposit",
    ["WIZARD_FEATURE_DIRECTDEPOSIT_DESC"] = "Automatise les transferts d'or et d'objets entre votre personnage et la banque du bataillon.",
    ["WIZARD_FEATURE_MAIL"] = "Mail",
    ["WIZARD_FEATURE_MAIL_DESC"] = "Remplace la boîte aux lettres avec collecte sélective, carnet d'adresses et envois logistiques aux rerolls.",
    ["WIZARD_FEATURE_DEVTOOL"] = "DevTool",
    ["WIZARD_FEATURE_DEVTOOL_DESC"] = "Utilitaires de développement pour l'inspection de cadres, les événements, les erreurs, les variables globales et la navigation dans l'atlas.",

    ["HOME_COMMAND_OPTIONS"] = "Options de commandes",
    ["HOME_SUMMARY_FORMAT"] = "%d addons chargés | %d nécessitent une attention",
    ["HOME_SUMMARY_FORMAT_ONE"] = "%d addons chargés | %d nécessite une attention",
    ["HOME_ATTENTION_LOAD_PENDING"] = "%s est activé mais non chargé. Chargez-le dans Gérer les fonctionnalités.",
    ["HOME_ATTENTION_RELOAD"] = "%s est activé. Vous avez des changements et devez recharger l'interface pour les appliquer.",
    ["HOME_ATTENTION_DIMINISHED"] = "%s fonctionne sans %s. Certaines fonctionnalités sont limitées - voir Gérer les fonctionnalités.",
    ["HOME_ATTENTION_BROKEN"] = "%s ne peut pas se charger : %s",
    ["HOME_ATTENTION_DISMISS"] = "Ignorer",
    ["HOME_NOT_INSTALLED"] = "Non installé",
    ["FEATURE_GET_MISSING"] = "%s n'est pas installé. Copiez le lien CurseForge, installez-le, puis rechargez l'interface.",
    ["FEATURE_GET_PACK_MISSING"] = "%s n'est pas installé. Il est fourni avec %s. Copiez le lien CurseForge, installez-le, puis rechargez l'interface.",
    ["FEATURE_GET_DISABLED"] = "%s est installé mais désactivé. Activez-le pour l'utiliser.",
    ["FEATURE_GET_HARD_DISABLED"] = "%s est désactivé dans la liste des add-ons. Activez-le, puis rechargez l'interface. Vous pouvez aussi copier le lien CurseForge pour le réinstaller.",
    ["FEATURE_GET_NOT_LOADED"] = "%s est activé mais non chargé. Chargez-le maintenant.",
    ["FEATURE_GET_LOAD_FAILED"] = "%s n'a pas pu se charger : %s",
    ["FEATURE_GET_LINKS"] = "Liens",
    ["FEATURE_GET_COPY"] = "Copier",
    ["FEATURE_GET_SITE_CURSEFORGE"] = "CurseForge",
    ["FEATURE_GET_SITE_WAGO"] = "Wago",
    ["FEATURE_GET_SITE_WOWINTERFACE"] = "WoW Interface",
    ["FEATURE_GET_NO_LINK"] = "Pas encore de lien",
    ["FEATURE_GET_RELOAD_HINT"] = "Copiez un lien ci-dessous, installez l'addon, puis rechargez l'interface.",
    ["HOME_WHATS_NEW"] = "Nouveautés",
    ["WHATS_NEW_TITLE"] = "Nouveautés - %s",
    ["WHATS_NEW_DONT_SHOW"] = "Ne plus afficher tant qu'un addon n'est pas mis à jour",
    ["WHATS_NEW_NO_NOTES"] = "Aucune note pour cette version.",
    ["WHATS_NEW_UPDATED"] = "Mis à jour",
    ["WHATS_NEW_FOOTER"] = "La liste ci-dessus contient chaque changement de cet addon. Le bouton Notes de version ouvre la copie du wiki.",
    ["WHATS_NEW_URL"] = "https://github.com/RickyBry/OneWoW_Suite/wiki/Release-Notes",
    ["WHATS_NEW_RELEASE_NOTES_BTN"] = "Notes de version",
    ["WHATS_NEW_H_HOME_BODY"] = "\" Nécessite une attention \" sur l'accueil ne liste que les vrais problèmes (écart de version, échecs de chargement, packs de données manquants) - pas les fonctions que vous avez désactivées. Vous pouvez ignorer les éléments non critiques.",
    ["WHATS_NEW_H_SLASH_TITLE"] = "Commandes slash",
    ["WHATS_NEW_H_SLASH_BODY"] = "Certaines commandes ont changé. Si vous les utilisiez dans des macros, mettez-les à jour. Barre des sacs : /1wbb. Copier le texte : /1wcopytext ou /1wct.",
    ["WHATS_NEW_H_HUBSEARCH_TITLE"] = "Recherche du hub",
    ["WHATS_NEW_H_HUBSEARCH_BODY"] = "Saisissez du texte dans la zone de recherche de la barre de titre OneWoW pour ouvrir un réglage, une fonction ou une fenêtre. Les questions courtes fonctionnent : essayez popup pins.",
    ["WHATS_NEW_H_SETTINGS_TITLE"] = "Réglages",
    ["WHATS_NEW_H_SETTINGS_BODY"] = "Les commandes Activé/Désactivé sont un seul bouton qui montre l'état (vert doux Activé, Désactivé atténué en rouge). Les lignes placent titre et description à gauche et Activé/Désactivé à droite - dans Bags, fonctions QoL, infobulles, etc.",
    ["WHATS_NEW_H_PORTALS_TITLE"] = "QoL - Portails",
    ["WHATS_NEW_H_PORTALS_BODY"] = "Les portails Échap gardent le menu de la saison 1 et ajoutent une rangée saison 2 que vous pouvez afficher ou masquer. Les téléportations de donjons de Saison Midnight 2 sont incluses. Les portails inconnus peuvent apparaître assombris, et vous pouvez redimensionner les icônes Échap depuis les réglages ou pendant que le menu est ouvert.",
    ["WHATS_NEW_H_TOOLTIPS_TITLE"] = "QoL - Infobulles",
    ["WHATS_NEW_H_TOOLTIPS_BODY"] = "Le suivi d'objets n'affiche plus les quêtes cachées ou internes sous Où le trouver, et n'affiche plus les ID de quête ou de haut fait sur ces lignes. Si Catalog est activé mais que ces données ne sont pas en mémoire, la ligne indique Donnees du catalogue non chargees.",
    ["WHATS_NEW_H_TRADESKILLS_TITLE"] = "Catalog - Tradeskills",
    ["WHATS_NEW_H_TRADESKILLS_BODY"] = "Les recettes de métier sont à jour de Classic jusqu'à Midnight (correctif 12.1), avec les matériaux, les rangs de compétence et où apprendre une recette quand nous le savons. Les noms suivent la langue du jeu. Les quantités possédé/besoin, Sous la main et J'ai les matériaux s'appliquent toujours quand Storage est disponible.",
    ["WHATS_NEW_H_QUESTS_TITLE"] = "Catalog - Quests",
    ["WHATS_NEW_H_QUESTS_BODY"] = "Les quetes se chargent avec chaque extension que vous activez. Les listes de Classic jusqu'a Midnight (correctif 12.1) ont les points et le texte que nous avons. Ouvrir une quete, changer d'extension ou de filtres de progression, parler aux donneurs de quetes et rendre les recompenses ne bloque plus. Cliquez le nom du donneur ou du rendu pour ouvrir cette personne dans les PNJ de Catalog. Une quete que vous prenez et que nous n'avons pas livree est enregistree.",
    ["WHATS_NEW_H_VENDORS_TITLE"] = "Catalog - Vendors",
    ["WHATS_NEW_H_VENDORS_BODY"] = "L'onglet Vendors liste les marchands de Classic a Midnight avant que vous les visitiez. Les noms, zones et noms d'objets se remplissent a mesure que vous les consultez, et les prix en or s'affichent pour les articles de boutique habituels. Les marchands de logement, intendants, JcJ, guilde et gouffres sont livrés avec un type. Ouvrir un marchand complete encore le reste. Filtrez par extension, zone, monnaie ou type.",
    ["WHATS_NEW_H_MAIL_BODY"] = "À la boîte aux lettres, WoW UI / One UI bascule vers la boîte aux lettres WoW par défaut et revient sans désactiver Courrier. WoW UI ignore la récupération auto et l'envoi auto des envois. /1wmail ou la minicarte ramène à One UI.",
    ["WHATS_NEW_H_AUTOMOUNT_TITLE"] = "Monture auto",
    ["WHATS_NEW_H_AUTOMOUNT_BODY"] = "Monture auto se met en pause en combat et dans les autres situations où les auras sont restreintes, détecte la furtivité sans scanner les buffs secrets, et ne provoque plus d'erreur quand les données d'aura sont restreintes. Les infobulles de Montures des joueurs utilisent la même protection.",
    ["WHATS_NEW_H_JOURNAL_TITLE"] = "Catalog - Journal",
    ["WHATS_NEW_H_JOURNAL_BODY"] = "Le butin du Journal correspond au Guide de l'aventurier. Les fiches Monde listent les boss hors instance et les rares, chacun avec son butin, plus les hauts faits Explorer et Aventurier de cette extension. Le type d'instance liste aussi les Zones et les Villes. Le hub Monde reste la liste complete ; une epingle sur un rare, un boss ou un haut fait ouvre la fiche du lieu quand la zone est connue. Les villes et les zones exterieures de toutes les extensions sont livrees avec le Journal. Les fiches montrent boss, rares, objets et hauts faits. Un butin qui tombe sur plusieurs rares apparait sur chacun. Les extras avec un boss ou un rare connu vont sur cette rencontre ; le reste reste sous Butin général. Les icones Source marquent le Guide ou les donnees OneWoW. Quand AllTheThings est charge, le Journal affiche ATT detecte et peut ajouter ce qu'il a en direct. Les Gouffres restent sur The War Within et Midnight, avec Gouffres abondants. Ouvrir le Journal et les fiches ne bloque plus.",
    ["WHATS_NEW_H_BAGS_UI_BODY"] = "Dans les réglages Sacs >> Général, vous pouvez remplacer indépendamment les sacs, la banque (personnelle et bataillon ensemble) et la banque de guilde. Recherchez #disenchantable (#de) pour les objets désenchantables, et #midnights1 / #midnights2 pour l'équipement de Saison Midnight 1 et 2.",
    ["WHATS_NEW_H_CRAFTORDERS_TITLE"] = "QoL - Commandes d'artisanat",
    ["WHATS_NEW_H_CRAFTORDERS_BODY"] = "Vous fournissez montre les composants que vous avez déjà. Cochez N'afficher que les composants qu'il me manque pour les masquer. La colonne Or peut n'afficher que l'or. Survolez une ligne pour l'argent et le cuivre. L'option est sous Colonnes.",
    ["WHATS_NEW_H_ICONBROWSER_TITLE"] = "QoL - Navigateur d'icônes",
    ["WHATS_NEW_H_ICONBROWSER_BODY"] = "Les fonctionnalités QoL incluent le Navigateur d'icônes. Recherchez et filtrez les icônes des macros, onglets de banque, onglets de banque de guilde, ensembles d'équipement et tenues de transmogrification.",
    ["WHATS_NEW_H_ALTTRACKER_BODY"] = "Les raids de Progression comptent les boss d'apres les verrouillages de raid et le Guide de l'aventurier. La grotte des Marees inclut le boss Monde de la semaine. Les colonnes mythiques + utilisent les cartes de cette saison, donc les meilleurs runs s'affichent sans coller aux noms anglais.",
    ["WHATS_NEW_H_TRACKERS_BODY"] = "Lancer un combat de boss dans un ancien donjon ou raid ne provoque plus d'erreur.",
    ["WHATS_NEW_H_WAYPOINTS_BODY"] = "La flèche de passage sous QoL choisit où un clic envoie une coordonnée : l'épingle de la carte Blizzard, ou TomTom quand cet addon est activé. TomTom affiche Non détecté tant qu'il n'est pas chargé. Le même choix couvre les étapes de suivi, OneWay Pins, les vendeurs, les PNJ et la pierre de foyer.",
    ["WHATS_NEW_H_WAYPINS_TITLE"] = "Nouvelle fonctionnalite - OneWay Pins",
    ["WHATS_NEW_H_WAYPINS_BODY"] = "Enregistrez banques, etablis, vendeurs et tout autre reperage. Les epingles restent sur la carte du monde et la minicarte avec vos icones. Ouvrez Notes >> OneWay Pins, ou le bouton d'epingle OneWoW sur la carte du monde. Clic droit sur votre cadre d'unite pour poser une epingle a vos pieds, ou sur le cadre de n'importe quel PNJ pour l'epingler. Trouver un lieu cherche les PNJ d'une zone. Afficher la liste d'epingles dans la zone (active par defaut) ouvre une liste des epingles marquees Afficher sur la fenetre epinglee. Aucune epingle marquee, aucune liste. La liste fonctionne sans note. Faites-la glisser pour enregistrer sa position ou survolez-la et choisissez Ancrer aux notes de zone pour suivre une note de zone épinglée. Les animations de pins sur la minicarte sont desactivees par defaut. Activez ou desactivez OneWay Pins dans Gerer les fonctionnalites sous Notes. Carte, clic et taille sont dans le panneau de reglages OneWay Pins. Desactivez le menu clic carte dans ce panneau si vous ne voulez pas de clic carte. Active, l'ajout utilise Ctrl-Droit par defaut.",
    ["WHATS_NEW_H_PINPACKS_TITLE"] = "Notes - Packs d'épingles",
    ["WHATS_NEW_H_PINPACKS_BODY"] = "Regroupez des OneWay Pins dans un pack. Une ligne de l'onglet Pins représente tout le groupe. Les packs importés se gèrent comme les vôtres : ajoutez, supprimez, renommez et réordonnez. Clic droit sur une épingle ou un pack pour plus d'actions. Désactivez un pack pour cacher toutes ses épingles sur la carte. Définissez l'apparence du pack, ou donnez à une épingle sa propre icône, son fond et son effet. Importez ou exportez une chaîne, ou envoyez une épingle dans un pack.",
    ["WHATS_NEW_H_DATABASE_TITLE"] = "Base de donnees mise a jour",
    ["WHATS_NEW_H_DATABASE_BODY"] = "Accueil et Gerer les fonctionnalites listent les donnees Catalog par extension, plus Autre et Metiers. Activez une extension pour l'utiliser dans chaque onglet Catalog. Ouvrir Zones, PNJ, Quetes ou Recherche d'objets charge ces donnees. Decochez un sujet sous une extension si cet onglet doit le passer.",
    ["WHATS_NEW_H_ESC_TITLE"] = "Menu ECHAP",
    ["WHATS_NEW_H_ESC_BODY"] = "ECHAP affiche maintenant Carte Personnage, Carte Zone et Portails. Courrier, Durabilite et alertes d'encheres sont sur la carte Personnage : survolez pour les details, cliquez pour ouvrir. La carte Zone garde les icones Alerte objet ; survolez Notes pour la note de zone. Si le Catalogue des zones n'est pas charge, la carte le dit : clic gauche ouvre quand meme la zone, clic droit charge le pack et actualise la carte. AFK et les alertes d'instance utilisent la meme note. Les alertes et le bloc de notes de zone sont partis.",
    ["WHATS_NEW_H_AFK_TITLE"] = "Panneau AFK",
    ["WHATS_NEW_H_AFK_BODY"] = "Votre personnage sur l'écran AFK reste dans l'espace du milieu et ne recouvre plus les cartes Personnage, Zone ou Info. Les quêtes hebdomadaires d'Enchantement, de Minage, d'Herboristerie et de Dépeçage s'affichent comme terminées une fois rendues.",
    ["WHATS_NEW_H_CATALOG_TABS_TITLE"] = "Catalog - Objets de collection et logement",
    ["WHATS_NEW_H_CATALOG_TABS_BODY"] = "Catalog a des onglets Objets de collection et Logement a cote de la recherche d'objets. Les objets de collection listent transmog, montures, mascottes et jouets avec le statut de collection. Le logement liste le decor et les quantites possedees. Un clic sur un vendeur, un butin ou une quete ouvre cet onglet Catalog.",
    ["WHATS_NEW_H_CATALOG_NPCS_TITLE"] = "Catalogue - PNJ",
    ["WHATS_NEW_H_CATALOG_NPCS_BODY"] = "L'onglet PNJ du Catalogue liste les marchands, maitres, donneur de quetes, rares et boss. Les cartes de rencontre montrent le type, la quete de kill, les quetes liees, le butin et le lieu. Cliquez une quete, Voir le butin ou un lieu pour ouvrir Quetes, Zones ou la carte.",
    ["WHATS_NEW_H_FARMING_LIST_TITLE"] = "Liste de courses - Farming",
    ["WHATS_NEW_H_FARMING_LIST_BODY"] = "La liste de courses a un onglet Farming : une liste de compte groupee par lieu d'obtention. Un avis vendeur et la recherche a l'hotel des ventes indiquent quand vous pouvez acheter au lieu de farmer. L'intention Farming des collectibles Notes ajoute l'objet quand on peut le resoudre.",
    ["WHATS_NEW_H_FARM_MAIL_BODY"] = "Courrier et Liste de courses affichent la même liste d'envois rapides et avancés. Vous pouvez créer et modifier les deux types aux deux endroits. Par défaut, les nouveaux envois rapides attendent votre vérification à la boîte aux lettres OneWoW. Cliquez sur Activité >> Traiter pour les envoyer.",
    ["WHATS_NEW_H_COLLECTOR_TITLE"] = "QoL - Collecteur de boutons de minicarte",
    ["WHATS_NEW_H_COLLECTOR_BODY"] = "La rangee de minicarte OneWoW peut ajouter les boutons Mail, Settings et Portals. Activez ou desactivez chacun dans les parametres du collecteur. Un clic droit sur l'icone OneWoW propose aussi Ouvrir Mail quand Mail est charge.",
    ["WHATS_NEW_H_VERSIONCHECK_TITLE"] = "Avis de mise à jour",
    ["WHATS_NEW_H_VERSIONCHECK_BODY"] = "Si quelqu'un près de vous a une OneWoW plus récente, une ligne de chat, une fenêtre et Accueil > Nécessite votre attention vous le disent. Téléchargez via CurseForge ou onewow.net.",
    ["WHATS_NEW_H_NAV_TITLE"] = "Retour et suivant",
    ["WHATS_NEW_H_NAV_BODY"] = "La barre de titre OneWoW a maintenant Retour et Suivant. Ils retiennent les dernières sections et onglets ouverts pendant cette session, ainsi que la quête, le PNJ ou le vendeur consultés. Fermer la fenêtre efface l'historique.",
    ["WHATS_NEW_H_AUCTIONS_TITLE"] = "AltTracker - Ventes",
    ["WHATS_NEW_H_AUCTIONS_BODY"] = "Les alertes d'enchères expirées ne comptent que les ventes encore en attente à l'hôtel des ventes ou dans le courrier, pas chaque vente expirée de l'historique. Les analyses complètes démarrent dès que les prix sont prêts, au lieu de rester sur Waiting for auction data.",
    ["WHATS_NEW_H_AHPRICES_TITLE"] = "AltTracker - Prix de l'HdV",
    ["WHATS_NEW_H_AHPRICES_BODY"] = "Les prix d'enchères enregistrés par une analyse trop courte ont été effacés, y compris les lignes qui montraient toutes le même montant. Ouvre l'hôtel des ventes et lance une analyse. Elle attend la liste complète. Tu peux en relancer une après 5 minutes. Avant 15 minutes, un avertissement s'affiche, car l'hôtel des ventes peut l'ignorer.",
    ["WHATS_NEW_H_ATITEMS_TITLE"] = "AltTracker - Objets",
    ["WHATS_NEW_H_ATITEMS_BODY"] = "Cliquez un emplacement sacs, banque, bataillon ou guilde dans Objets pour ouvrir cet inventaire dans l Explorateur Bags. L onglet Banque n existe plus.",
    ["WHATS_NEW_H_BAGSEXPLORER_TITLE"] = "Bags - Explorateur",
    ["WHATS_NEW_H_BAGSEXPLORER_BODY"] = "Sacs, banque et Explorateur utilisent les memes panneaux arrondis OneWoW. Les reglages de chrome ont des interrupteurs Explorateur pour la recherche, l en-tete et la liste des personnages. L Explorateur ouvre toujours un inventaire enregistre en lecture seule.",
    ["WHATS_NEW_H_CATALOG_BODY"] = "Les récompenses de quête apprises dans un dialogue apparaissent ensuite comme sources d'objet. Les lignes de source vides indiquent Donnees du catalogue non chargees quand Catalog est activé mais que ces données ne sont pas en mémoire. Ouvrir la fenêtre de métier ne provoque plus d'erreur quand les données Tradeskills ne sont pas encore chargées.",
    ["WHATS_NEW_H_FIRSTOPEN_TITLE"] = "Texte des fenêtres",
    ["WHATS_NEW_H_FIRSTOPEN_BODY"] = "Le texte des boutons et des libellés s'affiche dès la première ouverture d'une fenêtre, y compris Nouveautés et les commandes Client, au lieu de rester vide tant que cette police n'a pas déjà servi.",
    ["WHATS_NEW_H_ESCGOLD_TITLE"] = "QoL - Carte Personnage",
    ["WHATS_NEW_H_ESCGOLD_BODY"] = "La carte Personnage peut n'afficher que l'or, sans argent ni cuivre. L'option est sous Carte Personnage dans les réglages du Panneau du menu ECHAP.",
    ["WHATS_NEW_H_QUESTAUTO_TITLE"] = "QoL - Automatisation des quêtes",
    ["WHATS_NEW_H_QUESTAUTO_BODY"] = "L'automatisation des quêtes peut exiger MAJ, CTRL ou ALT avant l'acceptation automatique, le rendu ou le dialogue de quête. Laissez-la désactivée : maintenir cette touche ignore ces actions, y compris le rendu.",
    ["WHATS_NEW_H_SHIPMENTS_BODY"] = "Chaque envoi propose Autres royaumes sous la cible. Envoyer ne change pas. Annuler l'envoi n'envoie rien quand quelqu'un hors de ce groupe de royaumes ne peut pas recevoir la lettre entière, et Activité indique qui. Objets du bataillon seulement envoie toujours la lettre entière à ce groupe de royaumes, et les objets du bataillon à vos personnages sur d'autres royaumes.",
    -- machine-drafted
    ["WHATS_NEW_H_RETAILQUESTS_BODY"] = "La liste des quêtes inclut les quêtes ajoutées avec la dernière mise à jour.",
    ["WHATS_NEW_H_QUESTSTATUS_TITLE"] = "Statut de quête",
    ["WHATS_NEW_H_QUESTSTATUS_BODY"] = "L'icône de la liste de quêtes indique le statut le plus fort : terminée pour votre Bataillon, terminée sur ce personnage, active sur ce personnage, terminée sur un alt suivi, active sur un alt suivi, ou pas commencée. Une marque rouge signifie qu'un autre statut s'applique aussi. Survolez l'icône pour voir lesquels. L'étoile des favoris est au milieu, à droite.",
    ["WHATS_NEW_H_QUESTDIALOG_TITLE"] = "Dialogues de quête",
    ["WHATS_NEW_H_QUESTDIALOG_BODY"] = "Les dialogues de quête ne signalent plus d'erreur lorsque Catalog est désactivé.",
    ["WHATS_NEW_H_FOREVER_BODY"] = "Le catalogue Forever liste maintenant les zones, quêtes, objets, PNJ et recettes de ce jeu. Alt Tracker enregistre vos personnages sur Forever. Mythique+, Grand coffre et les autres colonnes de Retail restent sur Retail.",
    ["WHATS_NEW_H_CATALOG_ERA_TITLE"] = "Catalog - Extension actuelle",
    ["WHATS_NEW_H_CATALOG_ERA_BODY"] = "Catalog ne charge que l'extension où vous vous trouvez : ses onglets s'ouvrent plus vite et utilisent moins de mémoire. Choisissez une extension ou Tout dans un filtre, ou tapez au moins deux lettres dans Recherche d'objets, pour charger le reste. Dans cette zone liste toujours chaque donjon, raid et Gouffre de votre carte.",
    ["WHATS_NEW_H_MAPPINS_TITLE"] = "Notes - Repères de carte",
    ["WHATS_NEW_H_MAPPINS_BODY"] = "Les OneWay Pins rangent les trésors, les rares, les vendeurs, les glyphes, les fêtes, les portails et les autres sortes de pins de chaque extension dans leur propre paquet. Active ou désactive un paquet dans l'onglet Pins. Les paquets des extensions que tu n'utilisais pas encore commencent désactivés. Tes propres pins ne changent pas. Fais glisser la liste d'épingles pour la détacher et enregistrer sa position. Survole la liste pour réactiver Ancrer aux notes de zone.",
    ["WHATS_NEW_H_MIDNIGHTPACKS_TITLE"] = "Notes - Paquets de pins Midnight",
    ["WHATS_NEW_H_MIDNIGHTPACKS_BODY"] = "Les OneWay Pins ne listent plus que les paquets Midnight. Les listes des anciennes extensions ne sont pas incluses. Importe une chaîne de paquet si tu veux encore ces pins. Tes propres pins ne changent pas.",
    ["WHATS_NEW_H_CHARACTER_LISTS_BODY"] = "Configurez vos autres personnages sans vous déconnecter. Dans les paramètres, choisissez un rôle ou un personnage dans Appliquer à. Vous pouvez aussi classer les rôles par priorité et prévisualiser les listes de personnages.",
    ["WHATS_NEW_H_ICONDESIGN_BODY"] = "Créez des icônes pour vos notes, vos repères sur la carte, vos superpositions et bien plus encore. Arrondissez, animez et colorez séparément le fond, le cadre et l'icône. Liez plusieurs icônes à un modèle pour les mettre à jour ensemble ou utilisez une copie que vous pouvez modifier séparément. La liste d'illustrations comprend maintenant les dossiers d'icônes organisés.",
    ["WHATS_NEW_H_SEARCH_TITLE"] = "Recherche",
    ["WHATS_NEW_H_SEARCH_BODY"] = "Assignez Recherche dans les raccourcis OneWoW pour ouvrir la recherche de n'importe ou. Les resultats montrent le nom d'abord, puis ce que c'est et ou cela se trouve, par groupes. Un objet montre s'il est collecte et ou une copie est rangee, y compris rerolls, banques et courrier. Un objet fabrique peut nommer qui peut le faire. La recherche trouve aussi mascottes, jouets et transmog, y compris ceux que vous n'avez pas. Cliquez un resultat pour lire sa description. Cliquez l'interrupteur, le curseur ou la valeur pour le changer. Alt-clic ouvre toujours la page. Tapez un nom de reglage, par exemple Afficher les addons desactives, pour trouver et changer cette option. Tapez mount pour lister vos montures, ou tapez un nom pour trouver objets, PNJ, quetes et reglages. La bande sous la liste montre le resultat selectionne.",
    ["WHATS_NEW_H_SEASONAL_TITLE"] = "Écu saisonnier",
    ["WHATS_NEW_H_SEASONAL_BODY"] = "Thème - Icône peut utiliser Saisonnier. Choisissez un jeu de fêtes US, EU ou Asie, activez ou non le calendrier du jeu, et prenez un écu de secours pour les jours calmes. La Voile d'hiver peut rester en décembre, et Noël prend le 25 décembre.",
    ["CMD_TOGGLE_ONEWOW"] = "Basculer OneWoW",
    ["CMD_KEYWORD_HELP"] = "Ouvrir l'aide des mots-clés de recherche",
    ["CMD_OPEN_ALTTRACKER"] = "Ouvrir AltTracker",
    ["CMD_OPEN_NOTES"] = "Ouvrir Notes",
    ["CMD_OPEN_CATALOG"] = "Ouvrir Catalog",
    ["CMD_OPEN_TRACKERS"] = "Ouvrir Trackers",
    ["CMD_OPEN_BAGS"] = "Ouvrir Bags",
    ["CMD_BAGS_EXPORT"] = "Exporter les paramètres Bags",
    ["CMD_OPEN_MAIL"] = "Ouvrir Mail",
    ["CMD_OPEN_DD"] = "Ouvrir Direct Deposit",
    ["CMD_MANUAL_DEPOSIT"] = "Dépôt manuel",
    ["CMD_DEPOSIT_PAUSE"] = "Mettre le dépôt en pause",
    ["CMD_OPEN_QOL"] = "Ouvrir QoL",
    ["CMD_OPEN_SL"] = "Ouvrir Shopping List",
    ["CMD_SL_ADD"] = "Ajouter l'objet à la liste active",
    ["CMD_OPEN_DEVTOOLS"] = "Ouvrir DevTools",
    ["CMD_BAG_BAR"] = "Afficher ou masquer la barre des sacs",
    ["CMD_COPY_TEXT"] = "Copier le texte sous le curseur",

    ["RESET_UI_SECTION"] = "Fenêtre - Réinitialiser la disposition",
    ["RESET_UI_DESC"] = "Réinitialise la fenêtre OneWoW à sa taille et sa position par défaut.",
    ["RESET_UI_BTN"] = "Réinitialiser la fenêtre",

    ["VALUE_AUCTIONATOR_POPUP_TEXT"] = "Auctionator est désormais la source des prix de l'hôtel des ventes dans les infobulles OneWoW. OneWoW a désactivé les lignes d'infobulle d'Auctionator qui se chevauchaient. Scannez l'HV avec Auctionator pour actualiser les prix. Les boutons du scanner HV complet de OneWoW sont masqués tant que cette option est activée.",
    ["VALUE_TSM_POPUP_TEXT"] = "OneWoW affichera une ligne de prix TSM dans les infobulles. Pour éviter les informations en double, ouvrez TSM > Settings > Tooltip Settings et désactivez \" Enable TSM tooltips \", ou effacez les lignes d'infobulle TSM dont vous n'avez pas besoin.",

    ["HOME_STATUS_ALL"] = "Activé pour tous les personnages",
    ["HOME_STATUS_SOME"] = "Activé pour certains personnages",
    ["HOME_STATUS_NOTLOADED"] = "Activé, mais non chargé. Chargez-le dans Gérer les fonctionnalités.",
    ["HOME_STATUS_PENDING_DISABLE"] = "Activé et chargé, mais ne se chargera pas au prochain rechargement.",
    ["HOME_STATUS_NONE"] = "Désactivé pour ce personnage",
    ["HOME_MANAGE_POINTER"] = "Activez ou désactivez les fonctionnalités dans",
    ["HOME_MANAGE_LINK"] = "Gérer les fonctionnalités",
    ["HOME_VERSION_MISMATCH_NOTICE"] = "Certains addons OneWoW sont obsolètes et ne correspondent pas à la version %s du noyau. Veuillez retélécharger la suite OneWoW complète afin que tous les addons soient à la même version.",
    ["HOME_VERSION_MISMATCH_NAMED"] = "Obsolète : %s. Réinstallez la suite pour mettre tous les addons à %s.",
    ["HOME_REMOTE_UPDATE"] = "Une version plus récente de OneWoW est disponible (%s). Vous avez %s. Téléchargez-la sur onewow.net.",
    ["VERSION_CHECK_CHAT"] = "Une version plus récente de OneWoW est disponible (%s). Téléchargez-la sur onewow.net.",
    ["VERSION_CHECK_POPUP_TITLE"] = "Mise à jour OneWoW disponible",
    ["VERSION_CHECK_POPUP_BODY"] = "Une version plus récente de OneWoW est disponible.\n\nVous avez : %s\nPlus récente : %s\n\nTéléchargez la suite depuis onewow.net (CurseForge ou le zip du site).",
    ["VERSION_CHECK_DONT_SHOW"] = "Ne plus afficher pour cette version",
    ["VERSION_CHECK_DOWNLOAD_BTN"] = "Télécharger",

    ["DATA_MOD_ACCOUNTING"] = "Accounting",
    ["DATA_MOD_AUCTIONS"] = "Auctions",
    ["DATA_MOD_CHARACTER"] = "Character",
    ["DATA_MOD_COLLECTIONS"] = "Collections",
    ["DATA_MOD_ENDGAME"] = "EndGame",
    ["DATA_MOD_PROFESSIONS"] = "Professions",
    ["DATA_MOD_STORAGE"] = "Storage",

    ["CAT_MOD_ZONEDB"] = "Base de zones",
    ["CAT_MOD_NPCDB"] = "Base de PNJ",
    ["CAT_MOD_ITEMDB"] = "Base d'objets",
    ["CAT_MOD_QUESTDB_CURRENT"] = "Base de quetes",
    ["CAT_MOD_QUESTDB_ARCHIVE"] = "Archives des quetes (CatDB)",
    ["CAT_MOD_TRADESKILLDB"] = "Base de metiers",
    ["CAT_MOD_CATDB"] = "Donnees du catalogue",
    ["CAT_MOD_ERA_CLASSIC"] = "World of Warcraft",
    ["CAT_MOD_ERA_FOREVER"] = "Forever",
    ["CAT_MOD_ERA_BURNINGCRUSADE"] = "The Burning Crusade",
    ["CAT_MOD_ERA_WOTLK"] = "Wrath of the Lich King",
    ["CAT_MOD_ERA_CATACLYSM"] = "Cataclysm",
    ["CAT_MOD_ERA_MOP"] = "Mists of Pandaria",
    ["CAT_MOD_ERA_WOD"] = "Warlords of Draenor",
    ["CAT_MOD_ERA_LEGION"] = "Legion",
    ["CAT_MOD_ERA_BFA"] = "Battle for Azeroth",
    ["CAT_MOD_ERA_SHADOWLANDS"] = "Shadowlands",
    ["CAT_MOD_ERA_DRAGONFLIGHT"] = "Dragonflight",
    ["CAT_MOD_ERA_TWW"] = "The War Within",
    ["CAT_MOD_ERA_MIDNIGHT"] = "Midnight",
    ["CAT_MOD_ERA_OTHER"] = "Autre",
    ["CAT_MOD_TOPIC_HUBS"] = "Villes et plaques tournantes",
    ["CAT_MOD_TOPIC_ZONE"] = "Zones et donjons",
    ["CAT_MOD_TOPIC_ZONE_EXTRA"] = "Rencontres restantes",
    ["CAT_MOD_TOPIC_NPC"] = "PNJ",
    ["CAT_MOD_TOPIC_QUEST"] = "Quetes",
    ["CAT_MOD_TOPIC_MAPPIN"] = "Epingles de carte",

    ["HOME_UTILITIES"] = "Utilitaires",
    ["HOME_SPECIAL_THANKS"] = "Remerciements spéciaux",
    ["HOME_THANKS_NAMES"] = "MacMode, SnerkDevil, tiradox, kellzilla, et tous les bêta-testeurs",
    ["HUB_NAV_FAVS"] = "Préf.",
    ["HUB_NAV_CHOOSE_FAVORITE"] = "Choisir une page préférée",
    ["SUBNAV_FAVORITE_TIP"] = "Cliquez pour ajouter cette page aux préférées ou la retirer. En mode onglets, faites glisser les pages sous Préf. pour les réorganiser.",

    ["MODULE_ONEWOW"] = "OneWoW",

    ["UNIT_CTX_HEADER"] = "OneWoW",
    ["UNIT_CTX_ADD_PLAYER_NOTE"] = "Ajouter une note",
    ["UNIT_CTX_ADD_MOUNT_INFO"] = "Ajouter des infos de monture",
    ["UNIT_CTX_MATCH_MOUNT"] = "Assortir la monture",
    ["UNIT_CTX_ADD_NPC_NOTE"] = "Ajouter une note",
    ["UNIT_CTX_EDIT_NPC_NOTE"] = "Modifier la note",
    ["UNIT_CTX_UPDATE_LOCATION"] = "Mettre à jour l'emplacement",
    ["UNIT_CTX_ADD_WAYPIN"] = "Ajouter un OneWay Pin",
    ["UNIT_CTX_ADD_WAYPIN_HERE"] = "Ajouter un OneWay Pin ici",
    ["UNIT_CTX_OPEN_VENDOR_DETAILS"] = "Ouvrir le PNJ dans le Catalogue",
    ["UNIT_CTX_NOTES_NOT_LOADED"] = "OneWoW Notes n'est pas chargé.",
    ["UNIT_CTX_PLAYMOUNTS_NOT_LOADED"] = "QoL Play Mounts n'est pas chargé.",
    ["UNIT_CTX_TARGET_NOT_PLAYER"] = "La cible n'est pas un joueur.",
    ["UNIT_CTX_PLAYER_EXISTS"] = "Une note de joueur existe déjà : %s",
    ["UNIT_CTX_NPC_LOC_UPDATED"] = "Emplacement mis à jour pour %s (%.1f, %.1f) dans %s",
    ["UNIT_CTX_NPC_LOC_FAILED"] = "Impossible de déterminer l'emplacement actuel.",
    ["UNIT_CTX_PLAYER_NOT_MOUNTED"] = "%s n'est pas sur une monture.",
    ["UNIT_CTX_MOUNT_NOT_COLLECTED"] = "Vous n'avez pas %s dans votre collection.",
    ["UNIT_CTX_CANNOT_MATCH_FORM"] = "Impossible d'assortir %s (forme de déplacement).",
    ["UNIT_CTX_CANNOT_FLYING"] = "Impossible de changer de monture en vol.",
    ["UNIT_CTX_MATCHING_MOUNT"] = "Monture assortie : %s",
    ["UNIT_CTX_MOUNT_INFO_APPENDED"] = "Infos de monture ajoutées à la note pour %s.",
    ["UNIT_CTX_MOUNT_INFO_ALREADY_RECORDED"] = "Infos de monture déjà enregistrées pour %s.",
    ["UNIT_CTX_MOUNT_INFO_CREATED"] = "Note créée avec les infos de monture pour %s.",
    ["UNIT_CTX_MOUNT_MOVEMENT_FORM"] = "Forme de déplacement : %s",
    ["UNIT_CTX_MOUNT_LABEL"] = "Monture : %s",
    ["UNIT_CTX_MOUNT_SOURCE"] = "Source : %s",
    ["UNIT_CTX_MOUNT_STATUS"] = "Statut : %s",
    ["UNIT_CTX_MOUNT_UNIDENTIFIED"] = "Impossible d'identifier la monture de %s.",

    ["BINDING_HEADER_ONEWOW"] = "|cFF00FF00OneWoW|r",
    ["BINDING_NAME_ONEWOW_TOGGLE"] = "Basculer la fenêtre OneWoW",
    ["BINDING_NAME_ONEWOW_RELOAD_UI"] = "Recharger l'interface",
    ["BINDING_NAME_ONEWOW_MARK_ITEM_JUNK"] = "Marquer l'objet comme rebut",
    ["BINDING_NAME_ONEWOW_MARK_ITEM_PROTECTED"] = "Marquer l'objet comme protégé",
    ["BINDING_NAME_ONEWOW_SEARCH"] = "Recherche",
    ["SEARCH_HINT_CHECK"] = "Cliquez l'interrupteur pour le changer. Alt-clic : afficher cette option.",
    ["SEARCH_HINT_OPEN"] = "Clic : ouvrir.",
    ["SEARCH_HINT_MOUNT"] = "Clic : invoquer.",
    ["SEARCH_HINT_CATALOG"] = "Clic : Catalog.",
    ["SEARCH_HINT_QUEST"] = "Clic : quête.",
    ["SEARCH_HINT_NPC"] = "Clic : PNJ.",
    ["SEARCH_HINT_ZONE"] = "Clic : zone.",
    ["SEARCH_HINT_ACHIEVEMENT"] = "Clic : haut fait.",
    ["SEARCH_HINT_USE"] = "Clic : utiliser.",
    ["SEARCH_HINT_TOYBOX"] = "Clic : coffre à jouets.",
    ["SEARCH_HINT_SPELL"] = "Clic : grimoire.",
    ["SEARCH_HINT_TITLE"] = "Clic : titre.",
    ["SEARCH_HINT_BAGS"] = "Clic : sacs.",
    ["SEARCH_HINT_MAIL"] = "Clic : courrier.",
    ["SEARCH_HINT_NOTE"] = "Clic : note.",
    ["SEARCH_HINT_PIN"] = "Clic : repere.",
    ["SEARCH_HINT_TRACKER"] = "Clic : suivi.",
    ["SEARCH_HINT_LIST"] = "Clic : liste d'achats.",
    ["SEARCH_HINT_CHARACTER"] = "Clic : personnage.",
    ["SEARCH_HINT_HOUSING"] = "Clic : logis.",
    ["SEARCH_HINT_MOUNTS"] = "Clic : montures.",
    ["SEARCH_HINT_PETS"] = "Clic : mascotte.",
    ["SEARCH_HINT_TRANSMOG"] = "Clic : apparences.",
    ["SEARCH_HINT_STORAGE"] = "Clic : objets.",
    ["SEARCH_HINT_SLIDER"] = "Utilisez - et + pour changer. Alt-clic : afficher cette option.",
    ["SEARCH_HINT_DROPDOWN"] = "Cliquez la valeur pour la changer. Alt-clic : afficher cette option.",
    ["SEARCH_KNOWN"] = "Connu",
    ["SEARCH_NOT_KNOWN"] = "Inconnu",
    ["SEARCH_ALT_COLLECTED"] = "Collecte sur un reroll",
    ["SEARCH_DRAG"] = "Glisser pour déplacer.",
    -- machine-drafted
    ["SEARCH_GRIP_MENU"] = "Clic droit pour choisir quand la barre reste affichée.",
    ["SEARCH_IDLE_SHOW"] = "Toujours afficher",
    ["SEARCH_IDLE_DIM"] = "Inactif - Atténuer",
    ["SEARCH_IDLE_HIDE"] = "Inactif - Masquer",
    ["SEARCH_IDLE_PRESS"] = "Appuyez sur %s pour afficher",
    ["SEARCH_IDLE_PRESS_TWO"] = "Appuyez sur %s ou %s pour afficher",
    ["SEARCH_IDLE_UNBOUND"] = "Définissez une touche dans %s pour afficher",
    ["SEARCH_LINE_PLACE"] = "Lieu",
    ["SEARCH_LINE_BOSS"] = "Boss",
    ["SEARCH_LINE_ACHIEVEMENT"] = "Haut fait",
    ["SEARCH_LINE_TOY"] = "Jouet",
    ["SEARCH_LINE_PET"] = "Mascotte",
    ["SEARCH_LINE_SPELL"] = "Sort",
    ["SEARCH_LINE_TITLE"] = "Titre",
    ["SEARCH_LINE_BAG"] = "Sacs : %d",
    ["SEARCH_LINE_BANK"] = "Banque : %d",
    ["SEARCH_LINE_WARBAND"] = "Banque du bataillon : %d",
    ["SEARCH_LINE_NOTE"] = "Note",
    ["SEARCH_LINE_PIN"] = "Repere",
    ["SEARCH_LINE_TRACKER"] = "Suivi",
    ["SEARCH_LINE_LIST"] = "Liste d'achats",
    ["SEARCH_LINE_CHARACTER"] = "Personnage",
    ["SEARCH_LINE_RECIPE"] = "Recette",
    ["SEARCH_LINE_HOUSING"] = "Logis",
    ["SEARCH_LINE_MAIL"] = "Courrier",
    ["SEARCH_LINE_GOLD"] = "Or",
    ["SEARCH_LINE_VENDOR"] = "Vendeur : %s",
    ["SEARCH_LINE_ZONE"] = "Zone : %s",
    ["SEARCH_LINE_COST"] = "Coût : %s",
    ["SEARCH_LINE_ILVL"] = "Niveau d'objet %d",
    ["SEARCH_LINE_COUNT"] = "Vous avez %d",
    ["SEARCH_LINE_NPC"] = "PNJ",
    ["SEARCH_LINE_QUEST"] = "Quête",
    ["SEARCH_LINE_TRANSMOG"] = "Apparences",
    ["SEARCH_LINE_STORAGE"] = "Stockage",
    ["SEARCH_LINE_CRAFTER"] = "%s - %s",
    ["SEARCH_LINE_MADE_BY"] = "Peut etre fabrique par %s",
    ["SEARCH_STATE_ON"] = "Oui",
    ["SEARCH_STATE_OFF"] = "Non",
    ["SEARCH_FILTER"] = "Filtre",
    ["SEARCH_FILTER_SHOW"] = "Afficher les resultats pour",
    ["SEARCH_FILTER_OPTIONS"] = "Options OneWoW",
    ["SEARCH_FILTER_NPC"] = "PNJ",
    ["SEARCH_FILTER_LOCATION"] = "Lieux",
    ["SEARCH_FILTER_ITEM"] = "Objets",
    ["SEARCH_FILTER_QUEST"] = "Quêtes",
    ["SEARCH_FILTER_MOUNT"] = "Montures",
    ["SEARCH_FILTER_COLLECTIBLE"] = "Objets de collection",
    ["SEARCH_FILTER_SPELL"] = "Sorts",
    ["SEARCH_FILTER_SAVED"] = "Notes et listes",
    ["SEARCH_FILTER_ONLY"] = "Afficher seulement",
    ["SEARCH_FILTER_ALL"] = "Tout",
    ["SEARCH_FILTER_OWNED"] = "Ce que j'ai",
    ["SEARCH_FILTER_MISSING"] = "Ce que je n'ai pas",

    ["SEARCH_SHORTCUTS_SUBTAB"] = "Search Shortcuts",
    ["SEARCH_SHORTCUTS_TITLE"] = "Search Shortcuts",
    ["SEARCH_SHORTCUTS_DESC"] = "Un raccourci est un nom court pour une recherche. Tapez #name pour un mot-clé personnel, ou SAVED(Name) pour une expression enregistrée, dans toute recherche OneWoW. Les catégories de sacs sont listées ici pour voir leurs noms. Modifiez-les dans Sacs.",
    ["SEARCH_SHORTCUT_ALIAS_DELETE"] = "Supprimer le mot-clé personnalisé #%s ?",
    ["SEARCH_SHORTCUT_SAVED_DELETE"] = "Supprimer l'expression enregistrée %s ?",
    ["SEARCH_SHORTCUTS_FILTER_ALL_TYPES"] = "Tous les types",
    ["SEARCH_SHORTCUTS_FILTER_PLACEHOLDER"] = "Filtrer par nom ou expression",
    ["SEARCH_SHORTCUTS_NEW_TOKEN"] = "Mot-clé personnalisé",
    ["SEARCH_SHORTCUTS_NEW_SAVED"] = "Expression enregistrée",
    ["SEARCH_SHORTCUTS_LINT_LINK"] = "Vérifier les références brisées",
    ["SEARCH_SHORTCUTS_TYPE_TOKEN"] = "Mot-clé personnalisé",
    ["SEARCH_SHORTCUTS_TYPE_SAVED"] = "Expression enregistrée",
    ["SEARCH_SHORTCUTS_TYPE_CATEGORY"] = "Catégorie des sacs",
    ["SEARCH_SHORTCUTS_SELECT_PLACEHOLDER"] = "Sélectionnez un raccourci à modifier",
    ["SEARCH_SHORTCUTS_EXPRESSION_LABEL"] = "Expression",
    ["SEARCH_SHORTCUTS_INSERT_KEYWORD"] = "Insérer un mot-clé...",
    ["SEARCH_SHORTCUTS_INSERT_KEYWORD_TIP"] = "Choisissez un mot-clé intégré à insérer à la position du curseur dans l'expression. Les alias servent à la recherche ; le nom principal est toujours inséré.",
    ["SEARCH_SHORTCUTS_TOKEN_HINT"] = "Lettres, chiffres, tiret bas",
    ["SEARCH_SHORTCUTS_USED_BY"] = "Utilisé par",
    ["SEARCH_SHORTCUTS_USED_BY_NONE"] = "Rien ne référence ceci pour le moment.",
    ["SEARCH_SHORTCUTS_MORE_REFS"] = "+%d de plus",
    ["SEARCH_SHORTCUTS_REFS_HEADER"] = "%d référence(s) :",
    ["SEARCH_SHORTCUTS_OPEN_IN_BAGS"] = "Ouvrir dans les sacs",
    ["SEARCH_SHORTCUTS_BAGS_UNAVAILABLE"] = "Les sacs ne sont pas disponibles. Activez-les dans Gérer les fonctionnalités.",
    ["SEARCH_SHORTCUTS_EMPTY_SEARCH"] = "Aucun raccourci ne correspond à ce filtre.",
    ["CATALOG_WRITE_PROCEED"] = "Enregistrer quand même",
    ["CATALOG_WRITE_PROCEED_DELETE"] = "Supprimer quand même",
    ["CATALOG_WRITE_PROCEED_RENAME"] = "Renommer quand même",
    ["CATALOG_WRITE_PROCEED_CLAIM"] = "Utiliser ce nom",
    ["CATALOG_WRITE_BREAKS_DELETE"] = "Supprimer \" %1$s \" cassera %2$d référence(s) :",
    ["CATALOG_WRITE_BREAKS_RECLAIM"] = "Le nom \" %1$s \" sert encore d'ancien nom. Le reprendre change silencieusement le sens de %2$d référence(s) :",
    ["CATALOG_WRITE_BREAKS_CAPPED"] = "Renommer supprime le plus ancien nom \" %1$s \" pour faire de la place, et %2$d référence(s) l'utilisent encore :",
    ["CATALOG_WRITE_SAFE_DELETE"] = "Supprimer \" %s \" ne casse rien pour l'instant.",
    ["CATALOG_WRITE_SAFE_RECLAIM"] = "Reprendre le nom \" %s \" ne change rien pour l'instant.",
    ["CATALOG_WRITE_SAFE_CAPPED"] = "Abandonner l'ancien nom \" %s \" ne casse rien pour l'instant.",
    ["CATALOG_WRITE_RECLAIM_TAIL"] = "Si la nouvelle entrée est supprimée plus tard, ce nom ne renverra plus à rien - l'ancienne redirection ne revient pas.",
    ["CATALOG_WRITE_RESTORABLE_HEADER"] = "Pas cassé maintenant, mais enregistré dans des états auxquels vous pouvez revenir :",
    ["CATALOG_WRITE_RESTORABLE_TAIL"] = "Rien ne change tant qu'un de ces états n'est pas chargé - le texte ci-dessus revient alors sans rien derrière.",
    ["CATALOG_WRITE_MORE"] = "... et %d de plus",
    ["CATALOG_WRITE_INCOMPLETE"] = "%1$d autre(s) addon(s) non chargé(s), cette liste peut donc être incomplète : %2$s",
    ["SEARCH_SHORTCUTS_EMPTY"] = "Nothing here yet.",
    ["SEARCH_SHORTCUTS_EMPTY_FILTERED"] = "Nothing of this kind yet.",
    ["SEARCH_SHORTCUTS_FILTER_TOKEN"] = "Mots-clés",
    ["SEARCH_SHORTCUTS_FILTER_SAVED"] = "Expressions",
    ["SEARCH_SHORTCUTS_FILTER_CATEGORY"] = "Catégories des sacs",
    ["SEARCH_SHORTCUTS_USAGE"] = "%d use(s)",
    ["SEARCH_SHORTCUTS_FORMER_NAMES"] = "Répond aussi à %s",
    ["SEARCH_SHORTCUTS_DUPLICATE_TITLE"] = "%s already holds this exact expression.",
    ["SEARCH_SHORTCUTS_DUPLICATE_BODY"] = "Two copies of one rule drift apart the moment you edit one of them. Point this at %s instead?",
    ["SEARCH_SHORTCUTS_DUPLICATE_ACCEPT"] = "Use a reference",
    ["SEARCH_SHORTCUTS_DUPLICATE_KEEP"] = "Keep both",
    ["SEARCH_SHORTCUTS_SHADOWED_TIP"] = "A built-in keyword of this name was registered later and wins, so this entry never matches. Rename it to get it back - the expression is kept either way.",
    ["CATALOG_LINT_BUTTON"] = "Vérifier les références",
    ["CATALOG_LINT_TITLE"] = "Vérification des références",
    ["CATALOG_LINT_CLEAN"] = "Toutes les références se résolvent et rien d'autre ne semble incorrect.",
    ["CATALOG_LINT_HEADER"] = "%d référence(s) à examiner :",
    ["CATALOG_LINT_EXTRAS_HEADER"] = "Autres problèmes détectés :",
    ["CATALOG_LINT_INCOMPLETE"] = "%1$d addon(s) non chargé(s), ce résultat est donc incomplet : %2$s",
    ["CATALOG_LINT_STATUS_MISSING"] = "entrée inexistante - faute de frappe, ou supprimée",
    ["CATALOG_LINT_STATUS_FORMER"] = "se résout via un ancien nom",
    ["CATALOG_LINT_STATUS_EMPTY"] = "l'entrée existe mais ne contient aucune règle",
    ["CATALOG_PRUNE_BUTTON"] = "Élaguer les anciens noms",
    ["CATALOG_PRUNE_TITLE"] = "Élaguer les anciens noms",
    ["CATALOG_PRUNE_NONE"] = "Chaque ancien nom est encore référencé quelque part. Rien à élaguer.",
    ["CATALOG_PRUNE_BLOCKED"] = "Vérification impossible en toute sécurité : ces addons possèdent des expressions mais ne sont pas chargés - %s. Chargez-les, ou utilisez /1wsc prune apply force.",
    ["CATALOG_PRUNE_HEADER"] = "%d ancien(s) nom(s) ne sont référencés par rien et peuvent être supprimés :",
    ["CATALOG_PRUNE_TAIL"] = "Un ancien nom n'existe que pour que les textes plus anciens continuent de se résoudre. En supprimer un libère un emplacement sur son entrée ; tout ce qui sera écrit ensuite avec ce nom cessera de correspondre.",
    ["CATALOG_PRUNE_ITEM"] = "%1$s - ancien nom de %2$s",
    ["CATALOG_PRUNE_CONFIRM"] = "Élaguer",
    ["SAVED_SEARCH_INVALID_NAME"] = "Names can only use letters, numbers, spaces, -, _, and +.",
    ["SAVED_SEARCH_DUPLICATE_NAME"] = "A named expression with that name already exists.",
    ["SAVED_SEARCH_EMPTY_QUERY"] = "Enter an expression before saving.",
    ["SAVED_SEARCH_NOT_FOUND"] = "Named expression not found.",
    ["ALIAS_INVALID"] = "Invalid alias.",
    ["ALIAS_INVALID_NAME"] = "Alias names can only use letters, numbers, and underscores.",
    ["ALIAS_COLLIDES_BUILTIN"] = "That name is already a built-in keyword and cannot be used as an alias.",
    ["ALIAS_DUPLICATE"] = "An alias with that name already exists.",

    -- Status cards (You / Here / Alerts)
    ["STATUSCARD_ITEM_ALERT"] = "Alerte objet",
    ["STATUSCARD_ITEM_ALERT_MANY"] = "Tous !",
    ["STATUSCARD_NOTES_HERE"] = "Notes ici",
    ["STATUSCARD_SOURCE_EMPTY"] = "Rien ici",
    ["STATUSCARD_CLICK_OPEN_FORMAT"] = "Cliquer pour ouvrir %s",
    ["STATUSCARD_LISTS_MORE_FORMAT"] = "+%d autres objets",
    ["STATUSCARD_CACHE_AVAILABLE"] = "Cache disponible",
    ["STATUSCARD_NO_GUILD"] = "Aucune guilde",
    ["STATUSCARD_NO_COLLECTIONS"] = "Aucun objet de collection pour cet endroit",
    ["STATUSCARD_RARES_FORMAT"] = "%d rares",
    ["STATUSCARD_COLLECTED_FORMAT"] = "%d/%d collectes",
    ["STATUSCARD_MISSING_FORMAT"] = "%d manquants",
    ["STATUSCARD_TMOGS_FORMAT"] = "Transmog: %d/%d",
    ["STATUSCARD_MOUNTS_FORMAT"] = "Montures: %d/%d",
    ["STATUSCARD_PETS_FORMAT"] = "Mascottes: %d/%d",
    ["STATUSCARD_TOYS_FORMAT"] = "Jouets: %d/%d",
    ["STATUSCARD_RECIPES_FORMAT"] = "Recettes: %d/%d",
    ["STATUSCARD_HOUSING_FORMAT"] = "Logement: %d/%d",
    ["STATUSCARD_QUESTS_FORMAT"] = "Quêtes: %d/%d",
    ["STATUSCARD_CITY"] = "Ville",
    ["STATUSCARD_INSTANCE"] = "INSTANCE",
    ["STATUSCARD_CLICK_CHARACTER"] = "Cliquez pour ouvrir la fiche de personnage",
    ["STATUSCARD_CLICK_CATALOG"] = "Cliquez pour ouvrir cette zone dans le Catalogue",
    ["STATUSCARD_ZONES_NOT_LOADED"] = "Catalogue des zones non charge",
    ["CATALOG_NOT_ENABLED"] = "Catalogue non active",
    ["CATALOG_NOT_LOADED"] = "Donnees du catalogue non chargees",
    ["STATUSCARD_CLICK_LOAD_ZONES"] = "Clic droit pour charger maintenant",
    ["STATUSCARD_ZONE_NOTES"] = "NOTES DE ZONE",
    ["STATUSCARD_ZONE_TODOS"] = "Tâches:",
    ["STATUSCARD_WAYPINS"] = "ONEWAY PINS",
    ["STATUSCARD_ADD_ZONE_NOTE"] = "Ajouter une note",
    ["STATUSCARD_NO_ZONE_NOTES"] = "Aucune note de zone pour cet endroit",
    ["STATUSCARD_NO_NOTES"] = "Aucune note",
    ["STATUSCARD_AFK_TIME"] = "AFK : %s",
    ["STATUSCARD_ALERTS"] = "ALERTES",
    ["STATUSCARD_NO_ALERTS"] = "Aucune alerte pour le moment",
    ["STATUSCARD_MAIL_WAITING"] = "Courrier en attente",
    ["STATUSCARD_AUCTIONS_EXPIRING_FORMAT"] = "%d enchères expirent bientôt",
    ["STATUSCARD_AUCTIONS_EXPIRED_FORMAT"] = "%d enchères expirées",
    ["STATUSCARD_AUCTIONS_GOLD_FORMAT"] = "Or d'enchère en attente: %s",
    ["STATUSCARD_ALTS_MAIL_FORMAT"] = "Courrier en attente sur %d alts",
    ["STATUSCARD_NO_MAIL"] = "Aucun courrier non lu",
    ["STATUSCARD_DURABILITY_FORMAT"] = "Durabilite equipee : %d%%",
    ["STATUSCARD_DURABILITY_LOW"] = "La durabilite est faible (%d%%)",
    ["STATUSCARD_WEEKLY_RESET"] = "Reset hebdomadaire",
    ["STATUSCARD_DAILY_RESET"] = "Reset quotidien",
    ["STATUSCARD_LABELED_VALUE"] = "%s : %s",
    ["STATUSCARD_NOT_YET_ACCEPTED"] = "Pas encore acceptee",
    ["STATUSCARD_RESTED"] = "XP reposee",
    ["STATUSCARD_FULLY_RESTED"] = "Pleinement repose",
    ["STATUSCARD_TIP_VENDOR_REPAIR"] = "Les vendeurs reparent, ils ne font pas que vendre.",
    ["STATUSCARD_TIP_HEARTH_BIND"] = "Liez votre pierre de foyer a une auberge que vous utilisez souvent.",
    ["STATUSCARD_TIP_MAIL_WAIT"] = "Le courrier reste 30 jours dans la boite aux lettres.",
    ["STATUSCARD_TIP_BANK_GEAR"] = "Les sacs se remplissent - mettez l'equipement inutilise a la banque.",
    -- Search help, font faces, and chat lines.
    -- Machine-drafted.
    ["FONT_FACE_DEFAULT"] = "WoW par défaut",
    ["GUI_EDIT_BOX"] = "Champ de saisie",
    ["GUI_TOGGLE_ON"] = "Activé",
    ["GUI_TOGGLE_OFF"] = "Désactivé",
    ["KW_CAT_GRAMMAR"] = "Syntaxe et opérateurs",
    ["KW_CAT_BIND"] = "Liaison",
    ["KW_CAT_GEAR"] = "Équipement",
    ["KW_CAT_WEAPON"] = "Armes",
    ["KW_CAT_SLOT"] = "Emplacement d'équipement",
    ["KW_CAT_CLASS"] = "Classe / spécialisation",
    ["KW_CAT_STAT"] = "Caractéristiques",
    ["KW_CAT_SOCKET"] = "Châsses / gemmes",
    ["KW_CAT_CONSUM"] = "Consommables",
    ["KW_CAT_PROF"] = "Métiers / recettes",
    ["KW_CAT_COLLECT"] = "Objets de collection (jouets / montures / mascottes)",
    ["KW_CAT_TRANSMOG"] = "Transmog / Catalyseur",
    ["KW_CAT_UPGRADE"] = "Améliorations",
    ["KW_CAT_STATE"] = "État de l'objet",
    ["KW_CAT_CONTEXT"] = "Contexte de l'objet",
    ["KW_HELP_WINDOW_TITLE"] = "Mots-clés et syntaxe de recherche",
    ["KW_HELP_FOOTER"] = "Cliquez sur un mot-clé pour l'insérer dans le champ de recherche. Combinez avec & | ! (or and / or / not).",
    ["KW_HELP_FILTER_PLACEHOLDER"] = "Filtrer les mots-clés (p. ex. mount, boe, rare)...",
    ["KW_HELP_BUTTON_TITLE"] = "Aide à la recherche",
    ["KW_HELP_BUTTON_DESC"] = "Recherche par nom d'objet ou #keywords. Combinez avec & | ! (or and / or / not). id= sert pour l'ID d'objet ; un nombre seul correspond à l'ilvl. Cliquez pour les puces de mots-clés.",
    ["KW_HELP_SEARCH_DESC"] = "Recherche par nom d'objet ou #keywords. Combinez avec & | ! (or and / or / not). id= sert pour l'ID d'objet ; un nombre seul correspond à l'ilvl. Le bouton ? ouvre les puces de mots-clés.",
    ["KW_GRAMMAR_AND"] = "Les deux conditions doivent correspondre (par défaut).",
    ["KW_GRAMMAR_OR"] = "L'une ou l'autre condition peut correspondre.",
    ["KW_GRAMMAR_NOT"] = "Inverse une condition.",
    ["KW_GRAMMAR_GROUP"] = "Utilisez des parenthèses pour grouper les termes.",
    ["KW_GRAMMAR_RARE"] = "Correspond à tous les objets de qualité rare.",
    ["KW_GRAMMAR_BOUND"] = "Correspond aux objets liés OU liés au bataillon.",
    ["KW_GRAMMAR_MIX"] = "Exemple qui mélange OR et AND.",
    ["KW_GRAMMAR_ILVL"] = "Comparaisons et plages de propriétés numériques.",
    ["KW_GRAMMAR_PRICE"] = "Valeurs en or, argent et cuivre : 50g, 10s 5c, ou cuivre brut.",
    ["KW_GRAMMAR_NAME"] = "Correspondance 'contient' sur le nom de l'objet (le texte seul fait la même chose).",
    ["KW_GRAMMAR_COMPLEX"] = "Exemple complexe : objets épiques d'ilvl 600 ou plus qui ne sont pas liés.",
    ["VERSION_NEARBY_LINE"] = "À proximité : %s (%d)",
    ["VERSION_NEARBY_PARTY"] = "groupe",
    ["VERSION_NEARBY_RAID"] = "raid",
    ["VERSION_NEARBY_INSTANCE"] = "instance",
    ["VERSION_NEARBY_GUILD"] = "guilde",
    ["VERSION_NEARBY_YELL"] = "portée du cri",
    ["VERSION_NEARBY_WHISPER"] = "chuchoter",
    ["VERSION_NEARBY_BN"] = "Battle.net",
    ["UPGRADE_PAWN_DETECTED_CHAT"] = "Pawn détecté - la détection d'amélioration utilise le mode %s.",
    ["UPGRADE_PAWN_MISSING_CHAT"] = "Pawn introuvable - la détection d'amélioration est passée au niveau d'objet.",
    ["LOCALE_REPORT_TITLE"] = "Langue OneWoW",
    ["LOCALE_REPORT_NONE"] = "(aucune)",
    ["LOCALE_REPORT_ACTIVE"] = "langue active : %s",
    ["LOCALE_REPORT_SUPPORTED"] = "pris en charge : %s",
    ["LOCALE_REPORT_SCOPE"] = "%s : %d clés [%s]",
    ["LOCALE_REPORT_NO_COLLISIONS"] = "Aucune collision shared/scope.",
    ["LOCALE_REPORT_COLLISIONS"] = "%d collisions shared/scope :",
    ["LOCALE_REPORT_DEFINES"] = "%s définit la clé shared %s",
    ["LOCALE_REPORT_UNKNOWN"] = "Langues inconnues (absentes de SUPPORTED) : ",
    ["FONT_FACE_ACTIONMAN"] = "Action Man",
    ["FONT_FACE_ADVENTURE"] = "Adventure",
    ["FONT_FACE_ATKINSON"] = "Atkinson Hyperlegible",
    ["FONT_FACE_BAZOOKA"] = "Bazooka",
    ["FONT_FACE_BLACKCHANCERY"] = "Black Chancery",
    ["FONT_FACE_CELESTIA"] = "Celestia Medium Redux",
    ["FONT_FACE_CONTINUUM"] = "Continuum Medium",
    ["FONT_FACE_DEJAVUSANS"] = "DejaVu Sans",
    ["FONT_FACE_DEJAVUSERIF"] = "DejaVu Serif",
    ["FONT_FACE_DIABLOHEAVY"] = "Diablo Heavy",
    ["FONT_FACE_DIEDIDIE"] = "DieDieDie",
    ["FONT_FACE_DORISPP"] = "DorisPP",
    ["FONT_FACE_EXPRESSWAY"] = "Expressway",
    ["FONT_FACE_FITZGERALD"] = "Fitzgerald",
    ["FONT_FACE_GENTIUMPLUS"] = "Gentium Plus",
    ["FONT_FACE_HACK"] = "Hack",
    ["FONT_FACE_HOMESPUN"] = "Homespun",
    ["FONT_FACE_HOOKEDUP"] = "All Hooked Up",
    ["FONT_FACE_LATO"] = "Lato",
    ["FONT_FACE_LIBERATIONMONO"] = "Liberation Mono",
    ["FONT_FACE_LIBERATIONSANS"] = "Liberation Sans",
    ["FONT_FACE_LIBERATIONSERIF"] = "Liberation Serif",
    ["FONT_FACE_POPPINSSEMIBOLD"] = "Poppins SemiBold",
    ["FONT_FACE_PTSANS"] = "PT Sans Narrow",
    ["FONT_FACE_ROBOTOCONDENSED"] = "Roboto Condensed Bold",
    ["FONT_FACE_SFATARIAN"] = "SF Atarian System",
    ["FONT_FACE_SFCOVINGTON"] = "SF Covington",
    ["FONT_FACE_SFMOVIEPOSTER"] = "SF Movie Poster",
    ["FONT_FACE_SFWONDERCOMIC"] = "SF Wonder Comic",
    ["FONT_FACE_SWFIT"] = "SWF!T",
    ["FONT_FACE_TEXGYRE"] = "TeX Gyre Adventor",
    ["FONT_FACE_TEXGYREBOLD"] = "TeX Gyre Adventor Bold",
    ["FONT_FACE_WENQUANYI"] = "WenQuanYi Zen Hei",
    ["FONT_FACE_YELLOWJACKET"] = "Yellowjacket",
    -- Locale-ui: keyword help, load banner, and debug slash chat.
    -- Machine-drafted.
    ["KW_HELP_ALIASES"] = "Alias : %s",
    ["KW_HELP_CLICK_INSERT"] = "Cliquez pour insérer dans le champ de recherche.",
    ["CHAT_LOADED_BANNER"] = "|cFF00FF00OneWoW|r |cFF888888v.%s|r: %s |cFF00FF00chargé|r - /1w",
    ["COMPARTMENT_TITLE"] = "|cFFFFD1001WoW|r",
    ["TRACE_DUMP_HEADER"] = " dump - enregistrement %s, %d événement(s)",
    ["TRACE_DUMP_EMPTY"] = "  (aucun événement - /1wtrace on, puis /reload pour capturer le démarrage)",
    ["TRACE_ENABLED"] = ": |cFF00FF00activé|r. /reload pour capturer le démarrage, puis /1wtrace dump",
    ["TRACE_DISABLED"] = ": désactivé. /1wtrace dump fonctionne toujours.",
    ["TRACE_CLEARED"] = ": anneau vide.",
    ["TRACE_USAGE"] = ": usage : /1wtrace on | off | clear | dump  (enregistrement %s)",
    ["PE_DEBUG_NO_DATA"] = ":   (pas de données d'infobulle)",
    ["PE_DEBUG_LINE_COUNT"] = ":   %d lignes",
    ["PE_DEBUG_LINE"] = ":   [%d] type=%s gray=%s season=%s",
    ["PE_DEBUG_LEFT"] = ":        left=%q",
    ["PE_DEBUG_RIGHT"] = ":       right=%q",
    ["PE_DEBUG_STRIPPED"] = ":     stripped=%q",
    ["PE_DEBUG_LEFTCOLOR"] = ":        leftColor=%s",
    ["PE_DEBUG_HEADER"] = ": === Debug infobulle ===",
    ["PE_DEBUG_ITEM"] = ": itemID=%s bag=%s slot=%s",
    ["PE_DEBUG_HYPERLINK"] = ": hyperlink=%s",
    ["PE_DEBUG_SEASON_LABEL"] = ": currentSeasonLabel=%q",
    ["PE_DEBUG_MPLUS"] = ": M+ display=%s milestone=%s reward=%s uiDisplay=%s global=%s expansionOrdinal=%s",
    ["PE_DEBUG_SEASONINFO"] = ": SeasonInfo displayUID=%s displayExp=%s LE_CURRENT=%s itemExpansion=%s",
    ["PE_DEBUG_TT_TEXT"] = ": GetTooltipText len=%d text=%q",
    ["PE_DEBUG_TT_HYPERLINK"] = ": GetTooltipTextByHyperlink len=%d text=%q",
    ["PE_DEBUG_PROPS_EXP"] = ": props.expansionID=%s isEquipment=%s",
    ["PE_DEBUG_USABLE"] = ": IsUsableItem=%s props.isUsable=%s",
    ["PE_DEBUG_USABILITY"] = ": needsFallback=%s directUse=%s combine=%s combineReady=%s teachable=%s learnable=%s isRecipe=%s unmetReqs=%s canClassEquip=%s",
    ["PE_DEBUG_REAGENT"] = ":   reagent %d: %s=%s owned=%d required=%d",
    ["PE_DEBUG_SEASON_PROPS"] = ": props.isCurrentSeason=%s resolved=%s tooltipMissing=%s",
    ["PE_DEBUG_MIDNIGHT_PROPS"] = ": props.isMidnightS1=%s isMidnightS2=%s namedResolved=%s",
    ["PE_DEBUG_MIDNIGHT_LABELS"] = ": midnightS1Label=%q mention=%s midnightS2Label=%q mention=%s",
    ["PE_DEBUG_SEASON_MENTION"] = ": CheckSeasonTooltipMention=%s",
    ["PE_DEBUG_CLASSES"] = ": eligibleClasses={%s} isGearToken=%s playerClass=%s #myclass=%s",
    ["PE_DEBUG_NEED_TARGET"] = ": survolez un emplacement de sac / un objet d'infobulle, prenez un objet, ou passez itemID / lien d'objet",
    ["PE_DEBUG_BAG_FRESH"] = "C_TooltipInfo.GetBagItem (frais)",
    ["PE_DEBUG_BAG_CACHED"] = "GetTooltipData (cache)",
    ["PE_DEBUG_LINK_FRESH"] = "C_TooltipInfo.GetHyperlink (frais)",
    ["PE_DEBUG_LINK_CACHED"] = "GetTooltipDataByHyperlink (cache)",
    ["SC_LINT_ROW"] = "  [%s] %s(%s) - %s  |cFF888888(%s: %s)|r",
    ["SC_SOURCES_HEADER"] = "%d source(s), %d expression(s) visible(s) :",
    ["SC_SOURCES_ERROR"] = "  |cFFFF5555%s|r - %s |cFFFF5555(Enumerate errored)|r",
    ["SC_SOURCES_ROW"] = "  %s - %s |cFF888888(%d)|r",
    ["SC_SOURCES_ABSENT"] = "|cFFFFAA00non charges, leurs sources sont absentes :|r %s",
    ["SC_PRUNE_DONE"] = "%d ancien(s) nom(s) élagué(s) :",
    ["SC_PRUNE_DRY"] = "%d ancien(s) nom(s) seraient élagués :",
    ["SC_PRUNE_APPLY_HINT"] = "lancez |cFFFFFFFF/1wsc prune apply|r pour les retirer.",
    ["SC_USAGE"] = "usage :",
    ["SC_USAGE_LINT"] = "  |cFFFFFFFF/1wsc lint|r - lister les références cassées, périmées et sans règle",
    ["SC_USAGE_SOURCES"] = "  |cFFFFFFFF/1wsc sources|r - lister les magasins enregistrés et combien d'expressions chacun voit",
    ["SC_USAGE_PRUNE"] = "  |cFFFFFFFF/1wsc prune|r - montrer quels anciens noms ne sont plus référencés",
    ["SC_USAGE_PRUNE_APPLY"] = "  |cFFFFFFFF/1wsc prune apply|r - les retirer vraiment",
    ["SC_USAGE_PRUNE_FORCE"] = "  |cFFFFFFFF/1wsc prune apply force|r - ignorer le garde-fou des addons non charges",
    ["TT_ACHIEVEMENT_ID"] = "  |cFFFFDD00AchievementID|r |cFFFFFFFF%d|r",
    ["DEBUG_PANEL_ERROR"] = "|cffff3333Panneau de debug OneWoW :|r %s",
    ["PUNCH_DEBUG_NEED_TARGET"] = "survolez l'infobulle d'un cache/coffre, ou passez itemID (ex. /1wpunch 257026)",
    ["PUNCH_DEBUG_HEADER"] = "=== Debug liste punch ===",
    ["PUNCH_DEBUG_CACHE"] = "cacheItemID=%d name=%q class=%s classID=%s",
    ["PUNCH_DEBUG_NO_ENTRY"] = "pas de CACHE_ENTRIES pour cet itemID",
    ["PUNCH_DEBUG_GROUP"] = "group=%s mode=%s",
    ["PUNCH_DEBUG_MISSING_GROUP"] = "missing CONTENT_GROUPS.%s",
    ["PUNCH_DEBUG_RAW"] = "rawContents=%d - per-item:",
    ["PUNCH_DEBUG_STATUS_COLLECTED"] = "status collected=%s",
    ["PUNCH_DEBUG_STATUS_NA"] = "status=notApplicable",
    ["PUNCH_DEBUG_STATUS_NIL"] = "status=nil",
    ["PUNCH_DEBUG_ROW"] = "  [%d] %d %q flag=%s allowed=%s %s",
    ["PUNCH_DEBUG_FILTER"] = "filter: allowed=%d denied=%d filtered=%s",
    ["PUNCH_DEBUG_COLLECTION"] = "collection among raw: collected=%d missing=%d noStatus=%d",
    ["PUNCH_DEBUG_NO_SUMMARY"] = "GetPunchListSummary result=nil",
    ["PUNCH_DEBUG_SUMMARY"] = "summary cacheName=%q missingCount=%d",
    ["PUNCH_DEBUG_MISSING_ROW"] = "  missing[%d] %d %q quality=%s",
    ["PUNCH_DEBUG_EMPTY"] = "(aucun manquant >> l'infobulle affiche Tout collectionné)",
    -- Machine-drafted.
    ["WHATS_NEW_ALL_CHANGES"] = "Tous les changements",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TITLE"] = "OneWoW R7",
    -- Machine-drafted.
    ["WHATS_NEW_R7_CORE_BODY"] = "C'est une mise à jour majeure. Chaque fenêtre a été réécrite, le code a été optimisé, chaque addon fonctionne avec Core seulement, et chaque addon se charge sur Retail et WoW Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SEARCH_BODY"] = "La recherche trouve objets, PNJ, quêtes, montures, familiers, apparences et réglages. Un résultat d'objet indique si vous l'avez et où une copie est rangée. Cliquez un résultat de réglage pour le changer.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ICONDESIGN_BODY"] = "Créez des icônes pour les notes, les épingles, les sacs, le courrier et le reste de la suite. Enregistrez un design et réutilisez-le.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ALTS_BODY"] = "Depuis le personnage que vous jouez, appliquez les choix de fonctionnalités à chaque personnage, à un rôle ou à un alt.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_REWRITE_TITLE"] = "Réécriture",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOL_BODY"] = "QoL a été réécrit et optimisé. Il fonctionne avec Core seulement, sur Retail et Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOLFEAT_TITLE"] = "Quest Plates et minicarte",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOLFEAT_BODY"] = "Quest Plates est de retour. Cliquez une icône de minicarte collectée pour ouvrir cet addon, et cliquez à nouveau pour le fermer.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DEVTOOL_BODY"] = "Dev Tools a été réécrit et optimisé. Il se charge sur Retail et Forever, et il peut fonctionner avec OneWoW désactivé.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ALTTRACKER_BODY"] = "AltTracker a été réécrit et optimisé. Il fonctionne avec Core seulement, sur Retail et Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ATFEAT_TITLE"] = "Objets, courrier et ventes",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ATFEAT_BODY"] = "Les sacs et banques enregistrés s'ouvrent dans Bags Explorer. Un Mail vers un alt affiche En transit. Les analyses d'enchères attendent la liste complète.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_CATALOG_BODY"] = "Catalog a été réécrit et optimisé. Il fonctionne avec Core seulement, sur Retail et Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_BAGS_BODY"] = "Bags a été réécrit et optimisé. Il fonctionne avec Core seulement, sur Retail et Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_BAGSFEAT_BODY"] = "Explorer ouvre les sacs ou la banque d'un alt enregistré. Banque personnelle, banque de bataillon et banque de guilde partagent une seule fenêtre Banque.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAIL_BODY"] = "Mail a été réécrit et optimisé. Il fonctionne avec Core seulement, sur Retail et Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAILFEAT_TITLE"] = "Envois",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAILFEAT_BODY"] = "Mail et Shopping List partagent les mêmes envois rapides et avancés.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SL_BODY"] = "Shopping List a été réécrit et optimisé. Il fonctionne avec Core seulement, sur Retail et Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SLFEAT_TITLE"] = "Fabrication et banques",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SLFEAT_BODY"] = "Fabriquer montre combien vous possédez, dont vous avez besoin et ce qui vous manque encore. Votre banque personnelle compte dans ce que vous possédez.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DD_BODY"] = "Direct Deposit a été réécrit et optimisé. Il fonctionne avec Core seulement, sur Retail et Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DDFEAT_TITLE"] = "Or et objets",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DDFEAT_BODY"] = "Les règles d'or peuvent déposer, retirer ou les deux, avec un aperçu. Les listes d'objets sont séparées en liés au bataillon, à conserver et à déposer.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRACKERS_BODY"] = "Trackers a été réécrit et optimisé. Il fonctionne avec Core seulement, sur Retail et Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRFEAT_TITLE"] = "Filtres et épingles",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRFEAT_BODY"] = "Un suivi peut masquer des sections selon la faction, le métier ou le calendrier. Épinglez, modifiez ou marquez comme favori depuis la ligne.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTES_BODY"] = "Notes a été réécrit et optimisé. Il fonctionne avec Core seulement, sur Retail et Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTESFEAT_TITLE"] = "Épingles et notes",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTESFEAT_BODY"] = "Recherchez les OneWay Pins, ancrez la liste d'épingles à une note de zone, et modifiez une note épinglée depuis l'épingle.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_001"] = "C'est une mise à jour majeure.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_002"] = "Chaque fenêtre OneWoW a été réécrite.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_003"] = "Chaque addon fonctionne avec Core seulement. Vous n'avez plus besoin de la suite complète.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_004"] = "Le code de chaque addon a été optimisé.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_005"] = "Chaque addon se charge sur Retail et sur WoW Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_006"] = "Beaucoup de nouvelles fonctionnalités arrivent dans cette version. Les notes ci-dessous listent chaque changement.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_007"] = "Les fenêtres d'addon, les lignes de liste et les barres utilisent les panneaux OneWoW arrondis partagés. Les cases carrées de l'habillage privé ont disparu.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_008"] = "Les pages du hub partagent une même marge depuis le bord de la fenêtre. Résumé, Réglages et les pages partagées commencent au même endroit.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_009"] = "Le grand écu de l'Accueil est celui choisi dans Thème - Icône. Changer ce choix met l'Accueil à jour.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_010"] = "Les cartes d'addon de l'Accueil utilisent les images des fonctionnalités. Le bouton d'effacement de la recherche utilise l'image d'effacement de la fenêtre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_011"] = "Nouveautés liste chaque addon installé à gauche. Cet addon montre ses notes R7 et chaque changement de cette version. Mettre à jour un addon le rouvre, sur cet addon. Chaque addon montre sa propre version.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_012"] = "L'Accueil montre la version propre de chaque addon. Les addons n'ont plus besoin de correspondre entre eux, et une version différente n'apparaît plus sous Nécessite une attention.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_013"] = "Chaque carte d'addon sur l'Accueil liste les commandes de cet addon. La description, les commandes et la version ne se superposent plus.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_014"] = "Fermer, Réglages, Favori et les autres images de fenêtre s'affichent à nouveau après la réorganisation des dossiers d'icônes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_015"] = "Les icônes de superposition, de collection de l'Accueil et d'alerte d'objet qui utilisaient encore les anciennes images rondes dorées utilisent maintenant le jeu de remplacement.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_016"] = "La recherche trouve plus de réglages, y compris Afficher les addons désactivés sur le Collecteur de boutons de minicarte. Tapez le nom de l'option et changez-la depuis le résultat.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_017"] = "La recherche du hub trouve les PNJ, objets, quêtes, recettes, familiers, jouets, montures et apparences de Catalog, y compris ceux que vous n'avez pas. Un résultat d'objet montre l'état de collection et où une copie est rangée sur ce personnage, un alt, une banque, le courrier ou la banque de bataillon. Un objet ou une recette fabriquée peut nommer qui peut le faire, par exemple Valmark - Couturier.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_018"] = "La recherche du hub et la barre de recherche flottante montrent d'abord le nom du résultat, puis ce que c'est et où cela se trouve. Les résultats sont groupés, avec une bande de détails sous la liste.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_019"] = "Cliquez un résultat de recherche pour lire sa description. Cliquez l'interrupteur, le curseur ou la valeur de cette ligne pour le changer. Alt-clic ouvre toujours cette page.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_020"] = "La recherche trouve les options d'Affichage, les fonctionnalités d'infobulle et de superposition, Bags, Mail, Direct Deposit, Notes, Trackers, Shopping List et d'autres réglages QoL, et beaucoup peuvent être changés depuis le résultat.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_021"] = "La barre de recherche flottante s'affiche d'abord en haut au centre de l'écran. Faites-la glisser pour la déplacer, ou faites un clic droit sur l'écu pour l'atténuer ou la masquer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_022"] = "Les résultats de réglages utilisent l'image de remplacement des engrenages ronds dorés.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_023"] = "Les favoris n'occupent plus une ligne à part. Choisissez Favoris dans le premier menu, puis une page dans le second. En mode onglets, ouvrez Préf. après Réglages. Faites glisser les pages pour les réordonner.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_024"] = "Le menu du clic droit du bouton de minicarte OneWoW reste à l'écran, même près d'un coin. Les menus d'en-tête de tableau et les sous-menus aussi.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_025"] = "Navigation sur Affichage bascule le haut de la fenêtre entre menus et onglets. Les onglets se partagent la largeur de chaque ligne. Le choix est mémorisé.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_026"] = "Le menu des sections liste seulement les addons chargés. Les favoris d'un addon non chargé restent enregistrés et reparaissent quand il se charge.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_027"] = "Les menus du clic droit utilisent la même fenêtre thématique que le reste de OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_028"] = "Les réglages qui activent ou désactivent quelque chose utilisent maintenant le même interrupteur Activé / Désactivé. Les filtres et les choix de liste restent des cases à cocher.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_029"] = "Dans Gérer les fonctionnalités, utilisez Appliquer à depuis n'importe quel personnage pour définir les défauts de tous les personnages, d'un rôle ou d'un alt. Les changements hors ligne prennent effet à la connexion. Rétablir les réglages hérités ramène un personnage ou un rôle à ses choix hérités.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_030"] = "Dans Rôles et alts, placez les rôles par ordre de priorité et prévisualisez les Listes de personnages. Choisissez couleurs de classe, royaume, niveau et grade de guilde. Les membres de la guilde peuvent apparaître dans Mail sans devenir des cibles de vos réglages.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_031"] = "Les curseurs suivent maintenant les glissements gauche et droite et s'alignent sur leurs propres pas. Monter ou descendre la souris ne fait plus sauter la valeur.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_032"] = "Réglages liste ses pages à gauche. La page choisie s'ouvre à droite. Notes, AltTracker, Catalog et Trackers y apparaissent quand ils sont installés.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_033"] = "La liste des réglages à gauche est un quart plus étroite, pour laisser plus de place à la page à côté.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_034"] = "La taille de police va maintenant dans les deux sens. Boutons, menus, interrupteurs, champs de recherche, montants d'or, en-têtes et lignes de liste grandissent et rétrécissent avec elle, et le libellé Recherche reste dans le champ.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_035"] = "Les listes de Catalog, Notes, Réglages et QoL partagent une même ligne. L'icône est au même endroit. Recherche d'objets, Notes et la plupart de ces listes ont deux lignes. Les quêtes en ont trois. Les options de point de repère sont dans Réglages.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_036"] = "Les lignes de progression des raids et de la Grande chambre forte s'ouvrent à nouveau.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_037"] = "Les panneaux, cartes, alertes et la recherche n'ont plus de barre de couleur à gauche.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_038"] = "La taille de police se glisse sans reconstruire la page. La nouvelle taille s'applique quand vous relâchez le curseur, et elle va de -10 à +32. Zéro reste marqué sur la piste.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_039"] = "Sur Affichage, Langue, Navigation et Bouton de la minicarte s'empilent à côté de Thème. Police et Monnaie sont côte à côte, avec Réinitialiser la fenêtre en bas. Titres et descriptions s'alignent à gauche, et les menus montrent votre sélection sans second libellé.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_040"] = "Les interrupteurs d'affichage des valeurs bougent quand vous cliquez dessus.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_041"] = "Le coréen, le chinois et le russe montrent leur propre nom dans la liste des langues.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_042"] = "Changer de langue affiche les lettres de cette langue dans les panneaux, menus, boutons et la recherche. Une police qui n'a pas ces lettres se rabat sur une police qui les a.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_043"] = "Les ombres douces suivent les coins arrondis des fenêtres, menus et panneaux quand ils changent de taille.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_044"] = "Affichage a un interrupteur Ombres portées sous Thème - Couleur. Le désactiver retire l'ombre des fenêtres, menus, panneaux et curseurs.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_045"] = "Les menus utilisent la même flèche que Retour et Suivant, plus petite et pointée vers le bas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_046"] = "Le filtre de recherche du hub utilise cette même flèche, et sa liste de filtres s'ouvre dans le menu partagé.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_047"] = "Les panneaux Rôles et alts grandissent avec le texte, et ce texte utilise toute la largeur de chaque panneau.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_048"] = "Rôles et alts vous demande d'installer ou d'activer AltTracker. Activer allume aussi les addons de données d'AltTracker. Rôles et Personnages restent éteints tant qu'il ne tourne pas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_049"] = "Personnages et rôles sont chacun listés sur deux colonnes. Un rôle montre les personnages qui lui sont assignés.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_050"] = "La poignée de redimensionnement de la fenêtre suit le coin arrondi.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_051"] = "Les onglets favoris utilisent les mêmes boutons que le reste du hub.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_052"] = "Search Shortcuts explique quoi taper, et sa liste et son éditeur utilisent les panneaux partagés.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_053"] = "Les pages de réglages commencent au même endroit. Profils utilise ces mêmes panneaux pour les profils de réglages et la sauvegarde de personnage.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_054"] = "Gérer les fonctionnalités utilise ces mêmes panneaux. Chaque fonctionnalité garde son icône, son nom, sa description et son interrupteur. Ses sous-addons sont dans de petites bulles, trois de front, en colonnes égales. Les addons autonomes sont deux de front. Tant qu'une extension est active, sa carte a une flèche qui ouvre les interrupteurs de sujet. Survoler une fonctionnalité ou un sous-addon montre ce qu'il fait.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_055"] = "Ouvrir Gérer les fonctionnalités ne fige plus le jeu.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_056"] = "Appliquer et recharger utilise le rechargement actuel. Recharger maintenant, et la touche Recharger l'interface, rechargent l'interface.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_057"] = "La zone de recherche du hub, le menu de minicarte, les cartes d'état et les alertes utilisent les panneaux partagés. Le panneau Test de l'interface peut montrer une alerte et une alerte d'instance.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_058"] = "Les fenêtres affichent 1W au lieu de OneWoW quand la taille de police est +4 ou plus.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_059"] = "Les dialogues de confirmation placent le titre dans la barre de titre, et Supprimer utilise le bouton de danger.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_060"] = "Les fenêtres peuvent être déplacées par la barre de titre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_061"] = "La barre de défilement est à côté des panneaux et n'est plus sur le bord de la fenêtre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_062"] = "Les barres de titre montrent l'icône et le nom OneWoW à gauche, le nom de la page au centre, et Fermer à droite. Les fenêtres étroites raccourcissent le nom en 1W.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_063"] = "L'écu de la barre de titre est un peu plus grand. Une barre de titre fine garde le plus petit écu.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_064"] = "Fermer sur ces barres de titre utilise un X. L'icône OneWoW noire utilise l'écu.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_065"] = "Thème - Icône est un menu : Neutre, Horde 1 et 2, Alliance 1 et 2, Argent 1 et 2, Noir 1 et 2, et Saisonnier.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_066"] = "Saisonnier vous laisse choisir les fêtes US, EU ou Asie, activer ou non le calendrier du jeu, et choisir un écu de secours dans cette même liste. La Voile d'hiver peut rester tout décembre, et Noël prend le 25 décembre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_067"] = "Le bouton de filtre de recherche utilise l'image de filtre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_068"] = "Un favori activé utilise l'étoile pleine, colorée avec l'accent du thème. Un favori inactif utilise l'étoile vide et reste atténué.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_069"] = "Les barres de titre sont en haut de la fenêtre, sur la fenêtre principale et sur les dialogues.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_070"] = "Les pages gardent la même largeur quand une barre de défilement est visible. La barre est sur le bord droit, et la page descend plus près du bas de la fenêtre. Les longues listes font de même.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_071"] = "Les panneaux de réglages laissent maintenant un espace égal des deux côtés, y compris les trois onglets de Direct Deposit. Les réglages de Catalog et Trackers s'adaptent à la fenêtre quand vous la redimensionnez.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_072"] = "Une petite flèche vers le bas rebondit en bas de la barre de défilement quand il reste quelque chose à voir. Elle reste au même endroit si vous masquez la barre et disparaît quand vous atteignez le bas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_073"] = "La recherche du hub est dans la barre de titre de la fenêtre principale, à gauche de Retour et Suivant.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_074"] = "Retour et Suivant utilisent les nouvelles flèches. Ils suivent le thème comme Fermer, et un bouton inutilisable reste atténué.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_075"] = "Une barre de titre fine réduit Retour, Suivant et le bouton de réduction d'une note épinglée avec Fermer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_076"] = "En mode Fine, le fond de la barre de titre suit maintenant les coins arrondis de la fenêtre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_077"] = "Réglez la barre de titre sur Aucun et utilisez le menu à côté de l'écu pour les boutons cachés. Clic droit sur l'écu pour changer la barre de titre ou fermer la fenêtre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_078"] = "Les résultats de recherche s'ouvrent sur la barre où vous avez tapé. La barre flottante garde sa liste avec elle, et la barre du hub garde la sienne.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_079"] = "Cliquer hors d'une barre de recherche l'efface. Fermer le hub efface aussi la recherche du hub.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_080"] = "Les résultats de recherche d'objets de collection montrent Collecté ou Non collecté à droite. Une recette qu'un alt connaît montre Collecté sur un alt. Les titres montrent Connu ou Inconnu.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_081"] = "La ligne sous un résultat de recherche indique ce que c'est, puis d'où cela vient. Une monture du Comptoir se lit Monture - Comptoir. Le décor de logis fait de même. Les lignes de source en plus restent sur l'infobulle.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_082"] = "L'aide de la recherche utilise l'icône de question.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_083"] = "Ajouter aux favoris enregistre tout le design, y compris ses calques, couleurs et effets. Nommez-le et appuyez sur Entrée. Retrouvez-le sous Modèles prédéfinis dans la liste des favoris.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_084"] = "Choisissez Personnalisé pour les instructions d'image. Le point d'interrogation ouvre le guide même après avoir ajouté des images. Survolez un choix de couleur pour voir ce qu'il fait.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_085"] = "Icon Designer s'ouvre sur le design actuel. Si vous n'en avez pas choisi, ouvrir le sélecteur et cliquer OK n'ajoute plus d'icône. Utiliser le modèle par défaut restaure l'illustration d'origine, ou choisissez Aucune icône pour une liste qui commence sans icône.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_086"] = "Personnalisez les icones des notes, des reperes de carte, des overlays et des raccourcis de recherche. Icon Designer reste sur ces listes creees par le joueur, ainsi que sur les libelles de sacs, les trackers, les listes de courses, les envois de courrier et les onglets de banque.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_087"] = "Navigation, Favoris, les cartes d'addon de l'Accueil et les notifications utilisent leurs icônes standard. Navigation sur Affichage ne bascule plus qu'entre onglets et menus.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_088"] = "Arrondissez, animez et colorez séparément le fond, le cadre et l'icône. Choisissez une couleur personnalisée pour chaque calque, ou utilisez Thème 1 ou Thème 2 pour suivre votre thème.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_089"] = "Choisissez Lier au modèle pour mettre à jour chaque icône liée quand vous changez le modèle. Choisissez Utiliser une copie pour garder cette icône indépendante.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_090"] = "Ouvrez Options spéciales pour changer la taille des épingles ou déplacer une superposition sur un objet.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_091"] = "Modifiez les icônes de superposition, les indicateurs d'amélioration d'équipement et les marqueurs de curseur dans Icon Designer. Votre illustration actuelle reste en place tant que vous ne la changez pas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_092"] = "Dans Réglages, choisissez un écu OneWoW. Dans les fenêtres Blizzard prises en charge, y compris les macros, utilisez Icon Designer pour chercher et filtrer les icônes du jeu. Blizzard enregistre une seule icône, pas un design en calques.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_093"] = "La liste d'illustrations comprend les dossiers d'icônes organisés, comme Lettres, Chiffres et Blasons. Blasons montre chaque écu, y compris les images US, EU, Asie, fêtes WoW et autres. Bags & Items, Marqueurs de carte, Icônes de quête et les autres listes correspondantes montrent à la fois les images d'origine et les nouvelles images de dossier.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_094"] = "Tous montre chaque image, y compris les icônes du jeu. Le menu des catégories commence par Tous, Utilisés récemment, Personnalisé et OneWoW, puis les autres listes par ordre de nom.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_095"] = "Les designs enregistrés qui utilisaient les anciens dossiers d'icônes gardent leurs images.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_096"] = "Les designs enregistrés qui nommaient encore les anciennes images rondes dorées à la racine Media chargent maintenant le jeu de remplacement.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_097"] = "Le point d'interrogation à côté de Recherche ouvre l'Aide des mots-clés avec la barre de titre habituelle et le bouton Fermer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_098"] = "Prévisualisez les couleurs avec le sélecteur de couleur OneWoW. Utilisez la roue, saisissez des valeurs RVB ou hex, ou choisissez une couleur de thème. Marquez des couleurs d'une étoile pour les réutiliser à côté de vos choix récents.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_099"] = "Les fenêtres utilisent un bord de la couleur d'accent. Désactivez-le sous Réglages, Thème de couleur.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_100"] = "Faites glisser les fenêtres flottantes, y compris Nouveautés, par leur barre de titre dans OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_101"] = "L'invite Pawn, et les avis Auctionator et TSM, utilisent le même dialogue de confirmation que le reste de OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_102"] = "Nouveautés et l'avis de version se ferment avec le bouton Fermer normal.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_103"] = "Les dialogues de copie vous disent comment copier dans votre langue.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_104"] = "Les résultats de recherche s'ouvrent dans le panneau partagé.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_105"] = "Les alertes utilisent le panneau partagé. L'ancre des alertes est traduite.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_106"] = "Cliquer la poignée de redimensionnement ne fait plus sauter la fenêtre. Le glissement garde le coin supérieur gauche en place.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_107"] = "Faites glisser le coin inférieur droit de Mail, Direct Deposit ou Shopping List pour le redimensionner. Chaque fenêtre mémorise sa propre taille.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_108"] = "Le hub, Shopping List, Direct Deposit, Bags et les fenêtres de banque ne se réduisent que s'ils sortiraient de l'écran. Ils reviennent à votre taille préférée quand il y a de nouveau de la place.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_109"] = "Les icônes de la liste des add-ons montrent le blason doré OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_110"] = "L'emplacement d'une fonction désactivée dans le hub utilise le grand blason neutre.",
    ["WHATS_NEW_C_CORE_111"] = "Sur Accueil et Gérer les fonctionnalités, cliquez un addon non installé pour copier son lien CurseForge. Cliquez un addon installé mais désactivé pour l'activer.",
    ["WHATS_NEW_C_CORE_112"] = "La fenêtre pour obtenir un addon montre l'icône, la description, le statut et les liens à copier.",
    ["WHATS_NEW_C_CORE_113"] = "Activer une fonctionnalité que WoW ne peut pas charger avant un rechargement demande maintenant de recharger l'interface et propose un bouton Recharger.",
    ["WHATS_NEW_C_CORE_114"] = "Les icones des autres addons ne deviennent plus roses. Un media OneWoW manquant reste sans marque tant que vous n'activez pas le marqueur rose dans le panneau de debogage.",
    ["WHATS_NEW_C_CORE_115"] = "Icon Designer reste sur les notes, les reperes, les trackers, les libelles de sacs, les listes de courses, les overlays, le marqueur de curseur, les raccourcis de recherche, les envois de courrier et les onglets de banque. Les boutons en trop dans Catalogue, AltTracker, Direct Deposit et la plupart des tuiles QoL ont disparu.",

    ["WHATS_NEW_H_GETADDON_TITLE"] = "Obtenir les addons depuis Accueil",
    ["WHATS_NEW_H_GETADDON_BODY"] = "Si vous n'avez installé que OneWoW, Accueil liste quand même les autres addons. Cliquez un addon non installé pour copier son lien CurseForge. Cliquez un addon installé mais désactivé pour l'activer. Gérer les fonctionnalités fait de même.",
    ["WHATS_NEW_H_ICONTRIM_TITLE"] = "Moins de boutons Icon Designer",

    ["WHATS_NEW_H_ICONTRIM_BODY"] = "Icon Designer reste la ou vous creez vos notes, listes, reperes, overlays et raccourcis. Catalogue, AltTracker, Direct Deposit et la plupart des tuiles QoL gardent leurs icones d'origine.",

    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_001"] = "QoL a été réécrit et optimisé. Il fonctionne avec Core seulement, sur Retail et Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_002"] = "Fonctionnalités QoL liste ses modules plus serrés à gauche. Chaque bulle garde le nom et la description, avec le même écart que les autres listes QoL.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_003"] = "Aide aux gemmes, l'invite de collecte des boutons de minicarte et les statistiques d'instance utilisent la barre de titre standard et le bouton Fermer. L'écran AFK utilise le même en-tête et garde ses commandes de sortie habituelles.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_004"] = "Ouvrir QoL dans le menu de minicarte et l'icône QoL du Collecteur mènent tous deux à Fonctionnalités QoL. L'icône Portails va directement à Portails.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_005"] = "Cliquez une icône améliorée dans le Collecteur de boutons de minicarte pour ouvrir sa page ou sa fenêtre. Cliquez à nouveau pour la fermer. L'icône OneWoW va à l'Accueil, et une icône Dev Tools rouge va à Erreurs.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_006"] = "Quest Plates est de retour sous Fonctionnalités, Combat. Un monstre qui compte encore pour une quête que vous avez montre une icône de quête sur sa barre d'info, avec le pourcentage ou le nombre de victimes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_007"] = "Mascotte de compagnie, Aide aux gemmes et Clé mythique se chargent sur Retail. Mascotte de compagnie, Consommables de niveau, Outils de pêche, Rangs de sorts et Guide de route se chargent sur Forever. Ils étaient présents mais pas dans la liste de chargement.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_008"] = "Désactiver Types d'objet masque maintenant le type d'objet dans les infobulles même quand Collections est activé. L'état de collection s'affiche toujours.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_009"] = "Le bouton de restauration de Donjons et raids montre l'icône Donjons et raids.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_010"] = "Les détails des fonctionnalités ne cherchent plus une image d'aperçu qui n'a jamais été fournie.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_011"] = "L'onglet Portails ne provoque plus d'erreur lorsqu'il affiche les icônes de portail.",
    ["WHATS_NEW_H_QOL_QUEST_TITLE"] = "Outils de quete",
    ["WHATS_NEW_H_QOL_QUEST_BODY"] = "Les outils de quete peuvent ignorer les quetes journalieres, hebdomadaires, de bas niveau et payantes, prendre une quete dans la fenetre de dialogue et ne suivre que la zone actuelle. Clic droit sur une quete suivie pour l'epingler.",
    ["WHATS_NEW_H_QOL_MINIMAP_TITLE"] = "Outils de minicarte",
    ["WHATS_NEW_H_QOL_MINIMAP_BODY"] = "Les outils de minicarte peuvent tourner avec l'orientation, afficher la sous-zone et masquer le suivi, le courrier et le calendrier jusqu'au survol. Le collecteur a une disposition en eventail optionnelle.",
    ["WHATS_NEW_H_QOL_VENDOR_TITLE"] = "Achat marchand et copie de texte",
    ["WHATS_NEW_H_QOL_VENDOR_BODY"] = "Maj-clic sur un objet du marchand pour acheter une pile ou le maximum que vous pouvez porter. Copier le texte peut copier une fenetre de discussion, copier les adresses web et Discord, et afficher le niveau d'objet sur les liens du chat.",
    ["WHATS_NEW_C_QOL_012"] = "Les outils de quete peuvent ignorer les quetes journalieres, hebdomadaires, de bas niveau et celles qui coutent de l'or ou une monnaie, prendre une quete dans la fenetre de dialogue, fermer une quete deja donnee et ne suivre que les quetes de la zone actuelle. Clic droit sur une quete suivie pour l'epingler.",
    ["WHATS_NEW_C_QOL_013"] = "Le butin rapide termine un cadavre en espacant les clics de case, et peut confirmer le butin lie quand vous etes seul.",
    ["WHATS_NEW_C_QOL_014"] = "La reparation auto peut essayer votre or ou la banque de guilde si la premiere bourse ne peut pas payer.",
    ["WHATS_NEW_C_QOL_015"] = "Copier le texte peut copier une fenetre de discussion, transformer les adresses web et Discord en liens de copie, et afficher le niveau d'objet sur les liens d'objet du chat.",
    ["WHATS_NEW_C_QOL_016"] = "Avance rapide peut masquer ou couper le son de la tete parlante sur Retail.",
    ["WHATS_NEW_C_QOL_017"] = "Map (Mini) Tools can rotate with facing, show the subzone, hide tracking mail and calendar until hover, show difficulty as text, show framerate and latency, add a Great Vault button, open the micro menu from a click, and hide the minimap while mounted or in housing.",
    ["WHATS_NEW_C_QOL_018"] = "Le collecteur de boutons de minicarte a une disposition en eventail optionnelle.",
    ["WHATS_NEW_C_QOL_019"] = "Vendor Panel can Shift-click a merchant item to buy a stack or the max you can carry. Forever can refill equipped ammunition.",
    ["WHATS_NEW_C_QOL_020"] = "Les ID techniques peuvent s'afficher sur une seule ligne qui se replie.",
    ["WHATS_NEW_C_QOL_021"] = "Forever Map (World) Tools can show travel pins and zone levels.",
    ["WHATS_NEW_C_QOL_022"] = "La monte auto sur Forever peut afficher l'ETA du trajet aerien.",
    ["WHATS_NEW_C_QOL_023"] = "Les infobulles d'ID techniques n'affichent plus d'erreur lorsque vous survolez un sort, un objet ou une autre source d'ID.",
    ["WHATS_NEW_C_QOL_024"] = "Outils de minicarte: tourner avec l'orientation indique que c'est mieux sur une carte ronde. Les icones de debug gardent leur place apres masquage, peuvent se placer un peu hors de la carte, masquent le nom de zone et l'horloge pendant le placement, et Reinitialiser les positions les remet.",
    ["WHATS_NEW_C_QOL_025"] = "Icon Designer reste sur le marqueur central du curseur, les overlays et le selecteur d'icones de macro. Les tuiles du collecteur, les outils de carte, la barre de sacs, les barres de quete, les portails et les autres pieces du curseur gardent leur illustration d'origine.",

    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_001"] = "Dev Tools a été réécrit et optimisé. Il se charge sur Retail et Forever, et il peut fonctionner avec OneWoW désactivé.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_002"] = "Test de l'interface liste les écrans Core, les fenêtres et les boîtes de confirmation. Ouvrez-le avec /1wdt test, ou l'onglet Test de l'interface. Les aperçus de confirmation ne font que se fermer. Bienvenue est la vraie fenêtre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_003"] = "La fenêtre utilise la même barre de titre que la fenêtre OneWoW principale. Les onglets sont sous cette barre, et la poignée de redimensionnement suit le coin arrondi.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_004"] = "Les onglets DevTool utilisent les mêmes boutons à largeur de texte que les pages favorites du hub.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_005"] = "L'onglet Événements, le sélecteur d'événements et la fenêtre d'import utilisent les panneaux, boutons et barre de défilement partagés.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_006"] = "Erreurs, Monitor, Globals, Textures et Polices utilisent les panneaux, boutons et barre de défilement partagés. Leurs listes et libellés suivent la taille de police.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_007"] = "L'onglet Erreurs garde un écart égal entre les options, la liste d'erreurs, les détails et l'analyse.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_008"] = "Démarrer de Monitor reste allumé tant qu'il tourne, et Arrêter l'arrête. La liste montre les icônes d'addon, comprend les addons désactivés, et l'infobulle liste ce que fait l'addon.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_009"] = "Les noms d'addon s'arrêtent avant les chiffres. Les graphiques de mémoire vont de la valeur basse à la valeur haute. Afficher les activés, activé par défaut, masque les addons désactivés. Le profilage CPU demande avec la confirmation partagée.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_010"] = "Surveiller cet addon s'ouvre dans une fenêtre partagée, avec un graphique de mémoire en direct. L'onglet Monitor montre le même genre de graphique pour toute la session.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_011"] = "Cette fenêtre place la mémoire, sa part et le changement depuis l'ouverture dans une bulle. Direct et le graphique de mémoire sont dans la suivante. CPU actuel, moyenne et pic ont leur propre bulle et graphique. Le score de pics a un graphique sous les autres chiffres.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_012"] = "L'inspecteur de cadres utilise les panneaux et boutons partagés. La hiérarchie et les détails du cadre suivent la taille de police et la langue.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_013"] = "Test de l'interface ajoute un onglet DevTool à côté de Core. Chaque bouton ouvre cet écran DevTool, ou la fenêtre que cet écran utilise, pour vérifier la vraie disposition.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_014"] = "L'onglet Test de l'interface liste ces sections sur l'onglet lui-même.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_015"] = "DevTool fonctionne avec OneWoW désactivé. Il garde une copie des fenêtres partagées, et refresh_bundled_gui.py met cette copie à jour avant une version.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_016"] = "Avec OneWoW désactivé, DevTool se charge quand il est activé et place son propre bouton sur la minicarte. Ouvrez-le avec /1wdt.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_017"] = "Avec OneWoW désactivé, le bouton de minicarte utilise le blason neutre.",
    ["WHATS_NEW_C_DEV_018"] = "Les reglages peuvent ouvrir le panneau de debogage OneWoW, et l'ouvrir a la connexion, sans modifier le drapeau du noyau.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_001"] = "AltTracker a été réécrit et optimisé. Il fonctionne avec Core seulement, sur Retail et Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_002"] = "Sur Finances, Revenus, Dépenses, Bénéfice et Bourse utilisent les mêmes panneaux arrondis et ombres portées que les cartes en dessous. Ombres portées sur Affichage éteint toujours ces ombres.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_003"] = "Cliquez une ligne de Finances n'importe où sur la ligne pour développer ou réduire ses détails.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_004"] = "L'onglet Banque a disparu. Ouvrez un inventaire enregistré de sacs, banque, bataillon ou guilde depuis Bags Explorer, ou cliquez un lieu sur Objets.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_005"] = "Objets s'ouvre avec la barre de recherche, les filtres et la liste complète d'objets. Vous n'avez pas besoin de redimensionner la fenêtre d'abord. L'onglet n'a plus de seconde barre de défilement autour de la liste d'objets. Recherche et tri réutilisent la liste pendant le chargement des prix d'enchères.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_006"] = "Ventes s'ouvre avec la barre de recherche, les filtres et la liste d'enchères. Vous n'avez pas besoin de redimensionner la fenêtre d'abord.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_007"] = "Quand vous envoyez un courrier à un alt suivi, voyez l'expéditeur et le contenu marqués En transit dès que l'envoi réussit, même avant de vous connecter à cet alt.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_008"] = "Développer un personnage sur Métiers liste compétences, équipement et recettes dans un bloc court. Chaque ligne n'est haute que comme son texte, et les libellés restent dans votre langue. Quand la liste de recettes n'est pas chargée, ce métier montre combien de recettes sont enregistrées, et le total de recettes en haut fait de même au lieu de finir en /0.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_009"] = "Les lignes développées de Progression et Verrouillages colorent ces lignes au lieu d'imprimer le nom de la couleur après les mots.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_010"] = "Les listes de personnages donnent à chaque colonne la place de son texte complet avant de partager la largeur en plus. Sur Équipement, Force et les autres caractéristiques s'élargissent avec la fenêtre jusqu'à ce que le nombre tienne. Une fois la fenêtre assez large, chaque colonne reste sur la ligne.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_011"] = "Sur Équipement, développer un personnage nomme chaque emplacement au-dessus de son équipement.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_012"] = "Modifier un montant d'or utilise les mêmes icônes de pièces ou lettres, le même groupement et les mêmes couleurs de chiffres que Affichage - Monnaie.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_013"] = "Le panneau de prix de l'hôtel des ventes utilise la même fenêtre, police et couleurs que le reste de OneWoW, et son texte suit votre langue.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_014"] = "L'onglet des prix s'affiche à nouveau sur l'hôtel des ventes quand vous l'ouvrez.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_015"] = "Analyser l'hôtel des ventes lance l'analyse, et vous dit quand elle est encore en recharge. Le panneau est séparé en analyse, analyse auto et source des prix.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_016"] = "Les prix de l'hôtel des ventes d'une analyse arrêtée trop tôt sont effacés, y compris les objets qui montraient tous le même prix en or. Analysez à nouveau à l'hôtel des ventes. La lecture commence dès que l'hôtel envoie la liste. Le panneau de prix montre ce royaume, quand la dernière analyse s'est terminée, combien d'enchères elle a lues, combien de prix elle a enregistrés, et quand vous pouvez analyser à nouveau. Cliquez Prochaine analyse pour en lancer une. Vous pouvez analyser à nouveau après 5 minutes. Dans les 15 minutes, un avertissement s'affiche d'abord, car l'hôtel des ventes peut ne pas envoyer une nouvelle liste.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_017"] = "Les données de prix HV sont un menu sur le panneau de l'hôtel des ventes et dans les réglages de valeur des infobulles. Il liste OneWoW, Auctionator et TradeSkillMaster, et chaque ligne montre si cette source est installée. Une source non installée reste dans la liste et ne peut pas être choisie. Survolez-la pour voir pourquoi.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_018"] = "Le panneau de prix de l'hôtel des ventes défile quand la police est plus grande. Analyser l'hôtel des ventes est aussi large que son libellé. Dernière analyse, prochaine analyse, enchères et prix utilisent la couleur de texte normale, et Prochaine analyse montre une marque de souris car un clic lance une analyse.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_019"] = "Les entrées d'or pour réparations, courrier, vendeurs et les autres sources suivies suivent votre langue, y compris celles déjà enregistrées.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_020"] = "AltTracker et les cartes AFK et Échap comptent maintenant le courrier lu encore dans votre boîte de réception, ignorent le courrier expiré, et montrent quand vous avez tout récupéré. Les détails Mail passent à la ligne et listent chaque message chargé, pas seulement les 20 premiers.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_021"] = "Les messages d'enregistrement et de restauration des barres d'action suivent votre langue.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_022"] = "Les réglages AltTracker peuvent garder le personnage que vous jouez en haut des listes de personnages. Épingler le personnage actuel est activé par défaut, après les favoris. Désactivez-le pour trier seulement selon la colonne choisie.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_023"] = "Ces réglages listent chaque base enregistrée sur deux colonnes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_024"] = "Les alertes de temps de l'hôtel des ventes, la marque XP désactivée et les icônes de donjon de repli s'affichent à nouveau.",
    ["WHATS_NEW_C_AT_025"] = "AltTracker n'ouvre plus Icon Designer depuis les noms de personnages, les lignes de classe, les monnaies, les metiers, la concentration ou le temps de recharge du scan d'hotel des ventes. Ces lignes gardent les icones du jeu.",

    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_001"] = "Catalog a été réécrit et optimisé. Il fonctionne avec Core seulement, sur Retail et Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_002"] = "Les fenêtres, listes et réglages de Catalog utilisent la disposition OneWoW partagée.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_003"] = "La recherche Catalog trouve les entrées dans la fenêtre Catalog. La recherche du hub trouve aussi les objets, PNJ, quêtes, recettes et objets de collection de Catalog.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_004"] = "Les listes Catalog utilisent les lignes partagées. Recherche d'objets et la plupart des listes ont deux lignes. Les quêtes en ont trois.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_005"] = "Les cartes, listes et entrées de journal de Catalog peuvent utiliser les illustrations d'Icon Designer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_006"] = "Les lignes de quête utilisent le statut le plus fort comme icône : terminée pour votre Bataillon, terminée sur ce personnage, active sur ce personnage, terminée sur un alt suivi, active sur un alt suivi, ou pas commencée. Une marque rouge signifie qu'un autre statut s'applique aussi. Survolez l'icône pour voir lequel. L'étoile des favoris est au milieu, à droite.",
    ["WHATS_NEW_C_CAT_007"] = "Les reglages du Catalogue n'offrent plus Icon Designer pour les favoris, les etiquettes de collection ou les icones de statut de quete. Ces marques gardent leur illustration d'origine.",

    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_001"] = "Bags a été réécrit et optimisé. Il fonctionne avec Core seulement, sur Retail et Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_002"] = "Le stockage de la banque de bataillon lit maintenant chaque onglet de bataillon. Ouvrez la banque de bataillon une fois pour qu'Explorer puisse montrer les objets de chaque onglet.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_003"] = "Les vues Sac et Onglet d'Explorer gardent chaque emplacement dans sa section de sac ou d'onglet, et montrent chaque onglet de bataillon enregistré plus le sac de composants.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_004"] = "Bags Explorer et Bank Explorer utilisent la même liste. Banque de bataillon et Banque de guilde restent en haut, puis le personnage actuel, puis les alts. Ouvrez un personnage pour choisir Bags, Banque, ou la banque de guilde de ce personnage.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_005"] = "Désactiver Bordure de qualité dans Explorer retire les bordures tout de suite.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_006"] = "Les emplacements vides d'Explorer utilisent le même fond sombre que les emplacements de banque.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_007"] = "Le bouton Explorer dit Passer à Explorer, ou Passer à Bags / Passer à la banque tant qu'Explorer est ouvert.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_008"] = "Espacement vertical des catégories change aussi l'écart en vue Catégorie compacte.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_009"] = "Superpositions d'objets, Bordure de qualité et Afficher les emplacements vides ont un interrupteur Explorer. Inutilisables, assombrir la camelote, superposition camelote et les autres options Tous actualisent aussi Explorer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_010"] = "Les réglages qui s'appliquent à chaque fenêtre montrent Tous au-dessus de l'interrupteur.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_011"] = "Historique de recherche peut garder jusqu'à 50 recherches. Le défaut reste 10.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_012"] = "Bags, Banque et Explorer utilisent les mêmes panneaux OneWoW arrondis que le reste de la suite. Les groupes de catégories, la recherche et les barres de sacs et de banque ne dessinent plus de cases carrées.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_013"] = "Les réglages d'habillage ont un interrupteur Explorer à côté de Bags et Banque pour la barre de recherche, la barre d'en-tête et le filtre d'extension. Afficher la liste Explorer masque la liste des personnages à gauche.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_014"] = "Les interrupteurs d'habillage des sacs, de la banque et d'Explorer actualisent tous la fenêtre ouverte de la même façon.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_015"] = "Les emplacements de sacs et de banque utilisent un fond plus sombre et un bord plus épais. Explorer n'éclaire plus chaque emplacement avec la lueur de nouvel objet.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_016"] = "Les emplacements d'Explorer n'utilisent plus le cadre bleu d'emplacement de sac de Blizzard. Les emplacements vides sont le même emplacement OneWoW sombre que le reste de Bags.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_017"] = "Explorer montre les mêmes superpositions, bordures de qualité, camelote assombrie et voile d'inutilisable que les sacs et banques en direct.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_018"] = "Les réglages Bags donnent aux interrupteurs Bags et Banque leur propre espace de ligne, pour que libellés et interrupteurs ne se chevauchent plus.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_019"] = "Déplacer des objets dans la banque met à jour la fenêtre de banque de la même façon que les sacs.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_020"] = "Cliquer un onglet de banque, puis passer à Catégorie ou Liste, ne laisse plus les autres sections d'onglet à l'écran.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_021"] = "Les objets d'Explorer restent dans la fenêtre Bags ou Banque.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_022"] = "Les réglages d'affichage sont séparés en Affichage des objets et Placement des catégories. Les libellés s'alignent à gauche.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_023"] = "Banque de guilde montre à nouveau le menu de vue, la recherche, le bouton de catégorie, les icônes d'onglet, l'or et les commandes de dépôt.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_024"] = "Les réglages Bags groupent les options partagées. Superpositions et Bordure de qualité ont chacune un interrupteur Bags et un interrupteur Banque. Désactiver les superpositions laisse les bordures de qualité en place.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_025"] = "Banque, Banque de bataillon et Banque de guilde s'ouvrent en vue Onglet, pour que les objets restent dans leurs emplacements et que vous puissiez laisser des trous. La vue Liste trie toujours. L'écart des catégories compactes s'applique aux sacs et aux banques.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_026"] = "Fermeture automatique ferme les sacs et la banque quand vous quittez un vendeur, une banque ou une banque de guilde.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_027"] = "Les listes déroulantes s'ouvrent assez larges pour les noms d'objets complets, y compris Extension.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_028"] = "Bags et Banque partagent un même affichage d'inventaire. Banque personnelle, banque de bataillon et banque de guilde s'ouvrent dans la même fenêtre Banque.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_029"] = "Explorer ouvre les sacs d'un personnage enregistré, ou une banque personnelle, de bataillon ou de guilde enregistrée, en vue lecture seule de ces fenêtres. Choisissez un personnage ou une guilde dans la liste latérale. /1wbags explore l'ouvre aussi.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_030"] = "Les réglages Bags commencent par Utilisation. Remplacement complet garde les sacs et banques OneWoW. Explorer uniquement laisse les sacs en direct à Blizzard ou à un autre addon, et les touches de sacs, le bouton de minicarte et /1wbags ouvrent Explorer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_031"] = "Affichage, habillage, catégories et superpositions sont groupés ensemble. La vue onglet de banque est libellée Onglet. La banque de guilde a la vue Catégorie.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_032"] = "Avec la barre de titre masquée, ouvrez Réglages, Shopping List et Direct Deposit depuis le menu à côté de l'écu dans Bags, Banque et Banque de guilde.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_033"] = "Bags, banque, banque de guilde et le journal de banque de guilde suivent la barre de titre. Fine, normale et aucune rendent cet espace aux objets. Faites glisser la barre de titre pour déplacer la fenêtre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_034"] = "Catégories, réglages, nettoyage, la liste de courses, le dépôt direct, enregistrer la recherche et déposer les objets correspondants utilisent les nouvelles icônes.",
    ["WHATS_NEW_C_BAGS_035"] = "Les marques d'origine du gestionnaire de categories gardent leurs points d'origine. Les icones de groupe se changent toujours dans le gestionnaire. Un clic droit sur un en-tete de groupe dans la vue des sacs n'ouvre plus Icon Designer. Les icones d'onglet de banque utilisent toujours le selecteur d'icone unique.",

    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_001"] = "Mail a été réécrit et optimisé. Il fonctionne avec Core seulement, sur Retail et Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_002"] = "Mail et Shopping List montrent les mêmes envois. Créez ou modifiez n'importe quel envoi dans l'une ou l'autre fenêtre. Supprimer vous avertit qu'il retire l'envoi des deux, sans retirer les objets Farming ni rappeler le courrier.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_003"] = "Choisissez Envoi rapide (caisse) pour envoyer plusieurs objets à un alt suivi. Déposez des objets ou saisissez leurs ID et réglez chaque quantité. Jusqu'à l'objectif reprend les envois partiels. Jusqu'à l'arrêt se répète à chaque visite de boîte aux lettres.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_004"] = "Les nouveaux envois rapides attendent Activité >> Traiter à la boîte aux lettres de l'expéditeur. Désactivez Vérifier avant l'envoi pour envoyer automatiquement. Les commandes Farming existantes continuent d'envoyer automatiquement.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_005"] = "Choisissez Envoi avancé (enveloppe) pour les rôles, l'or, les horaires, et soit des règles de recherche soit une liste d'objets précis. Paramètres avancés convertit un envoi rapide sans perdre son expéditeur ni sa progression.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_006"] = "La boîte aux lettres se réduit pour garder chaque onglet et bouton à l'écran, y compris sur les appareils portables et aux plus grandes échelles d'interface. Vous pouvez toujours la déplacer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_007"] = "Les boutons de la boîte de réception passent à la ligne quand la fenêtre devient étroite. Utilisez Récupérer par pour le courrier d'enchères et les autres catégories. Cochez une lettre pour voir Récupérer la sélection, Renvoi et Supprimer. Annuler apparaît pendant la récupération.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_008"] = "Ouvrez les réglages Mail depuis l'engrenage à côté de Fermer, ou à côté des onglets si vous masquez la barre de titre. Réglez la récupération automatique d'or et d'objets ici, ou passez à la boîte aux lettres WoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_009"] = "Activez Mode sécurisé à côté de À pour confirmer les destinataires inconnus avant l'envoi. Annuler garde votre brouillon. Mode sécurisé commence désactivé.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_010"] = "Mail vous empêche de vous envoyer un courrier à vous-même. Activité montre la raison quand WoW refuse un envoi, au lieu de signaler un délai dépassé.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_011"] = "La barre Récupérer de la boîte de réception groupe Tout, Or, Objets et Récupérer par, avec le tri par expiration à droite. Une boîte de réception vide montre un message et des lignes atténuées.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_012"] = "Rédiger vous donne plus de place pour écrire. Les pièces jointes utilisent les mêmes emplacements que Bags, et le bouton Envoyer montre l'affranchissement.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_013"] = "Survoler un envoi ne provoque plus d'erreur.",
    ["WHATS_NEW_C_MAIL_014"] = "Les reglages du courrier n'ouvrent plus Icon Designer pour les sources d'adresse ou les marques d'activite. Les icones d'envoi restent. Les icones de role gardent seulement le nom du role.",

    -- Machine-drafted.
    ["WHATS_NEW_C_SL_001"] = "Shopping List a été réécrit et optimisé. Il fonctionne avec Core seulement, sur Retail et Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_002"] = "Ouvrez Réglages depuis l'engrenage à côté de Fermer. Si vous masquez la barre de titre, l'engrenage passe à côté des onglets.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_003"] = "Retour depuis Réglages ramène vos objets à l'écran.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_004"] = "Favoris, comptes et commandes de liste s'alignent à droite. Courses et Farming utilisent la même surbrillance de sélection que les autres listes OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_005"] = "Les commandes d'artisanat dans la barre latérale montrent l'icône Fabriquer suivie de l'objet que vous fabriquez.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_006"] = "Fabriquer montre les recettes à côté de leurs matériaux, y compris combien vous possédez, dont vous avez besoin et ce qui vous manque encore. Les recettes connues apparaissent d'abord. Les colonnes s'empilent dans les fenêtres étroites.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_007"] = "Votre banque personnelle compte maintenant avec vos sacs et la banque de bataillon même si Recherche alts est désactivé. Activez-le pour inclure les sacs et banques des autres personnages et toutes les banques de guilde suivies.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_008"] = "Des bords courbes plus doux montrent combien vous possédez pour chaque liste, commande d'artisanat ou objet. Cliquez un objet de courses pour voir où vous avez des copies.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_009"] = "Les noms d'objets de courses s'alignent à gauche et restent sur une ligne. Les comptes apparaissent dès l'ouverture de la liste, sous les noms plus longs.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_010"] = "Farming montre sa description au-dessus des deux colonnes et groupe les objets par source. Sélectionnez un objet pour les lieux et les sources. Créer un envoi remplit l'objet et la quantité pour un envoi rapide.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_011"] = "Quantités et actions restent dans les mêmes colonnes. L'icône Fabriquer s'atténue quand il n'y a pas de recette. L'étoile et la poubelle correspondent à Notes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_012"] = "Survolez un objet Courses ou Farming pour les raccourcis sous son infobulle. Farming explique comment les objets de tout OneWoW sont groupés par source.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_013"] = "Clic droit sur une liste, puis Icone de liste pour la changer. Choisissez Aucune icone pour la retirer.",
    ["WHATS_NEW_C_SL_014"] = "Les listes de courses gardent une icone de liste. Les icones de rappel et de fin ont disparu. Les groupes de farm ont toujours une icone de groupe.",

    -- Machine-drafted.
    ["WHATS_NEW_C_DD_001"] = "Direct Deposit a été réécrit et optimisé. Il fonctionne avec Core seulement, sur Retail et Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DD_002"] = "Sur Or, choisissez la règle du compte ou un remplacement de personnage, réglez le montant à conserver, et choisissez dépôt, retrait ou les deux. Un aperçu montre ce qui se passera à la banque et vous avertit si aucun n'est choisi.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DD_003"] = "Objets sépare les objets et composants liés au bataillon, les objets à conserver, et la liste de dépôt. Déposer les objets maintenant ne déplace que les objets listés.",
    ["WHATS_NEW_C_DD_004"] = "Direct Deposit n'offre plus Icon Designer sur l'or, le bataillon, les objets a garder ou la liste d'objets. Les messages de depot utilisent la coche standard, et les lignes d'objet gardent l'icone de l'objet.",

    -- Machine-drafted.
    ["WHATS_NEW_C_TR_001"] = "Trackers a été réécrit et optimisé. Il fonctionne avec Core seulement, sur Retail et Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_002"] = "Modifiez, épinglez, supprimez ou marquez un suivi comme favori depuis sa ligne. Vous pouvez aussi l'épingler depuis la barre d'outils de détails. Choisissez Modifier pour changer son icône.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_003"] = "Chaque suivi a des lignes séparées pour son titre, les détails de catégorie et la progression. Supprimer un suivi demande une confirmation.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_004"] = "Dans Nouveau, les modèles montrent des icônes en couleurs complètes et grandissent pour tenir leurs descriptions.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_005"] = "Survolez un suivi épinglé pour régler son opacité, verrouiller le déplacement ou le redimensionnement, ou masquer sa barre de défilement. Chaque suivi montre la barre au besoin par défaut. La molette fonctionne encore avec la barre masquée.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_006"] = "Un suivi épinglé a le même bouton de réduction et le même X que les autres fenêtres épinglées. Double-cliquez ou Maj+clic sur la barre de titre pour le réduire ou le restaurer. Réduit, il ne montre que la barre de titre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_007"] = "Un suivi épinglé passe au premier plan quand vous l'ouvrez. Cliquez une fenêtre épinglée pour la mettre devant le hub.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_008"] = "Modifier sur un suivi comprend maintenant Faction, métier et événement du calendrier. Ceux-ci masquent les sections sans correspondance sur le suivi épinglé. Une section réglée sur Alliance ou Horde le montre sur son en-tête.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_009"] = "Si rien sur un suivi épinglé ne s'applique à ce personnage, l'épingle le dit au lieu de rester vide.",
    ["WHATS_NEW_C_TR_010"] = "Creer une liste personnalisee ne demande plus d'icone. Definissez l'icone plus tard depuis Modifier la liste.",

    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_001"] = "Notes a été réécrit et optimisé. Il fonctionne avec Core seulement, sur Retail et Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_002"] = "Notes, Joueurs, PNJ, Zones, OneWay Pins, Objets et Objets de collection ne font plus défiler toute la page. La liste défile encore quand elle a plus d'entrées qu'il n'en tient.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_003"] = "Les sept onglets Notes alignent le panneau de commandes, la zone de recherche, la liste et les barres d'état. Quand les boutons ont besoin de plus de place, ouvrez Ajouter pour les trouver.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_004"] = "Les panneaux de l'éditeur utilisent votre thème. Les couleurs d'épingle apparaissent toujours sur les entrées de liste et les notes flottantes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_005"] = "Cherchez au-dessus de la liste OneWay Pins pour filtrer épingles et packs. Si seules des épingles dans un pack correspondent, ouvrir le pack montre ces épingles. Afficher les packs désactivés est sur le panneau de commandes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_006"] = "Réglages sur l'onglet OneWay Pins s'ouvre à nouveau.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_007"] = "Fenêtre de zone épinglée reste sur le panneau de commandes Zones. Survolez-le pour voir qu'il montre ou masque chaque fenêtre de zone flottante. Le même interrupteur est toujours dans les réglages Notes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_008"] = "Détacher une note de sous-zone laisse sa note de zone parente et la liste OneWay Pins à l'écran.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_009"] = "Cliquez Modifier sur une note épinglée ou une note de zone pour la modifier, ou sur la liste d'épingles pour ouvrir OneWay Pins. Si la barre de titre est masquée, choisissez Modifier dans le menu à côté de l'écu.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_010"] = "Survolez une note épinglée ou une note de zone pour son propre curseur d'opacité, Verrouiller le déplacement, Verrouiller le redimensionnement et Masquer la barre de défilement. Le texte de la note et la liste de tâches masquent leurs barres de défilement par défaut. Vous pouvez toujours faire défiler les deux avec la molette.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_011"] = "La liste OneWay Pins a les mêmes commandes au survol dans la couleur du dialogue Épingles. Elle garde ses propres réglages et fonctionne sans note de zone.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_012"] = "Avec Ancrer aux notes de zone activé par défaut, la liste passe du côté où il y a plus de place quand vous faites glisser la note. Faites glisser la liste elle-même pour la détacher et enregistrer une position séparée.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_013"] = "Double-cliquez ou Maj+clic sur la barre de titre OneWay Pins pour réduire ou restaurer la liste. Elle reste ancrée à la même note de zone quand vous réduisez ou restaurez l'une ou l'autre fenêtre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_014"] = "Afficher les notes de zone sur la liste utilise maintenant le même interrupteur que Fenêtre de zone épinglée dans Réglages. Il montre ou masque toutes les fenêtres de zone sans changer les notes que vous avez épinglées.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_015"] = "Les icônes de liste brillent dans la couleur de la note ou de la classe, ou suivent la qualité d'objet quand elle est disponible. La lueur tient maintenant les plus petits membres d'ensemble dans Objets de collection. Les icônes drapeau, boussole, épingle, alerte et étoile s'affichent à nouveau pour PNJ et Zones.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_016"] = "Les icônes drapeau et boussole des notes utilisent les images rondes dorées de remplacement.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_017"] = "Les boutons de réduction et d'ouverture d'une note épinglée correspondent à Fermer : même taille, et ils suivent le thème au lieu de rester vifs.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_018"] = "Les notes épinglées, les notes de zone, la liste OneWay Pins et les suivis épinglés partagent le même bouton de réduction, le même X et le même double-clic. Réduite, chaque fenêtre ne montre que la barre de titre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_019"] = "Supprimer sur une note utilise l'image de poubelle. Épingler utilise l'image d'épingle, les propriétés de note utilisent l'image de réglages, et l'alerte utilise l'image d'alerte. Créer un point de repère sur un PNJ utilise l'image de chemin. Réinitialiser, ajouter et supprimer sur une tâche utilisent ces images. Gérer les catégories utilise l'image de gestion, l'aide utilise l'image d'aide, et le tri utilise l'image de tri.",
    ["WHATS_NEW_C_NOTES_020"] = "Les OneWay Pins ne listent plus que les paquets Midnight. Classic jusqu'à The War Within, et Other, ne sont plus inclus. Importe une chaîne de paquet si tu veux encore ces pins. Tes propres pins ne changent pas.",
    ["WHATS_NEW_C_NOTES_021"] = "Les icones d'alerte des joueurs, PNJ, zones et objets gardent l'image d'alerte standard. Icon Designer reste sur les notes, joueurs, PNJ, zones, leurs categories, les listes et les reperes.",
    ["WHATS_NEW_C_NOTES_022"] = "Les lignes de liste et les lignes de categorie utilisent l'image du designer pour Icon Designer. Apres avoir choisi une icone, la ligne montre encore l'icone choisie.",
    ["WHATS_NEW_C_NOTES_023"] = "Les objets et les collectibles gardent l'icone de l'objet ou du collectible. Ajouter un objet et Proprietes de l'objet montrent cette icone et n'ouvrent pas Icon Designer.",

})

-- app_texts_fr.e
-- Version française de app_texts.e : tous les textes visibles par l'utilisateur.
-- Pour l'utiliser, remplacer le contenu de app_texts.e par celui de ce fichier.
-- Le caractère & désigne la lettre utilisée avec la touche Alt.
-- Le texte après la tabulation (\t) est le raccourci clavier affiché.

public constant
	APP_NAME = "Euphoria IDE",

	MENU_FILE     = "&Fichier",
	MENU_NEW      = "&Nouveau\tCtrl+N",
	MENU_OPEN     = "&Ouvrir...\tCtrl+O",
	MENU_SAVE     = "&Enregistrer\tCtrl+S",
	MENU_SAVE_AS  = "Enregistrer &sous...\tCtrl+Maj+S",
	MENU_SAVE_ALL = "&Tout enregistrer\tCtrl+Alt+S",
	MENU_CLOSE    = "&Fermer l'onglet\tCtrl+W",
	MENU_EXIT     = "&Quitter\tAlt+F4",

	MENU_EDIT       = "É&dition",
	MENU_UNDO       = "&Annuler\tCtrl+Z",
	MENU_REDO       = "&Rétablir\tCtrl+Y",
	MENU_CUT        = "Co&uper\tCtrl+X",
	MENU_COPY       = "&Copier\tCtrl+C",
	MENU_PASTE      = "C&oller\tCtrl+V",
	MENU_SELECT_ALL = "&Tout sélectionner\tCtrl+A",

	MENU_SHOW_SUGGESTIONS = "Afficher les &suggestions\tCtrl+Espace",
	MENU_SHOW_PARAMETERS  = "Afficher les para&mètres\tCtrl+Maj+Espace",

	MENU_ADD_INCLUDE      = "&Insérer l'include manquant\tCtrl+I",
	MENU_TOGGLE_COMMENT   = "Commenter / &décommenter\tCtrl+K",

	MENU_SEARCH        = "&Recherche",
	MENU_FIND          = "&Rechercher...\tCtrl+F",
	MENU_FIND_NEXT     = "Rechercher le &suivant\tF3",
	MENU_FIND_PREVIOUS = "Rechercher le &précédent\tMaj+F3",
	MENU_GO_TO_DECLARATION = "Aller à la &déclaration\tF12",
	MENU_GO_BACK           = "Re&venir\tCtrl+F12",
	MENU_REPLACE       = "R&emplacer...\tCtrl+H",

	MENU_PROGRAM      = "&Programme",
	MENU_RUN          = "&Exécuter\tF5",
	MENU_RUN_WITH_PARAMETERS = "Exécuter avec des &paramètres...\tCtrl+F5",
	MENU_STOP         = "&Arrêter\tMaj+F5",
	MENU_CHECK_SYNTAX = "&Vérifier la syntaxe\tF7",
	MENU_GO_TO_ERROR  = "Aller à l'erreur / à l'appelant &suivant\tF4",
	MENU_OPEN_CONSOLE = "Ouvrir une &console dans le dossier du fichier\tF9",

	MENU_VIEW         = "&Affichage",
	MENU_TOGGLE_ROUTINE_LIST = "Afficher ou masquer la &liste des routines\tF8",
	MENU_SORT_ROUTINE_LIST   = "&Trier la liste des routines\tMaj+F8",
	MENU_NEXT_TAB     = "Onglet &suivant\tCtrl+Tab",
	MENU_PREVIOUS_TAB = "Onglet &précédent\tCtrl+Maj+Tab",

	MENU_SETTINGS         = "Para&mètres",
	MENU_CHOOSE_INTERPRETER = "&Choisir l'interpréteur Euphoria...",
	MENU_COLORS_AND_FONT  = "Couleurs et &police...",

	MENU_HELP          = "A&ide",
	MENU_HELP_FOR_WORD = "Aide sur le &mot au curseur\tF1",
	MENU_HELP_CONTENTS = "&Sommaire du manuel",
	MENU_CHOOSE_MANUAL = "&Choisir un manuel...",
	TEXT_AUTOMATIC_MANUAL = "Automatique (manuel de l'interpréteur)",

	-- Fenêtre « Couleurs et police »
	SETTINGS_TITLE        = "Couleurs et police",
	SETTINGS_COLOR_LIST   = "Élément :",
	SETTINGS_CHANGE_COLOR = "Modifier la &couleur...",
	SETTINGS_BOLD         = "&Gras",
	SETTINGS_PREVIEW      = "Aperçu :",
	SETTINGS_PREVIEW_COMMENT = "Commentaire",
	SETTINGS_PREVIEW_ERROR = "Exemple de message d'erreur",
	SETTINGS_FONT         = "Police : %s, %d pt",
	SETTINGS_CHANGE_FONT  = "Modifier la &police...",
	SETTINGS_COLOR_SCHEME = "Réinitialiser toutes les couleurs :",
	SETTINGS_LIGHT_COLORS = "C&lair",
	SETTINGS_DARK_COLORS  = "&Sombre",
	SETTINGS_OK           = "OK",
	SETTINGS_CANCEL       = "Annuler",

	-- Fenêtre « Exécuter avec des paramètres »
	PARAMETERS_TITLE  = "Exécuter avec des paramètres",
	PARAMETERS_LABEL  = "Paramètres, comme dans l'invite de commandes :",
	PARAMETERS_RUN    = "&Exécuter",
	PARAMETERS_CANCEL = "Annuler",

	-- Même ordre que COLOR_... dans color_settings.e
	COLOR_NAMES = {
		"Texte normal", "Arrière-plan", "Commentaire", "Texte entre guillemets", "Nombre",
		"Mot-clé", "Routine intégrée", "Opérateur",
		"Sélection", "Ligne actuelle", "Numéro de ligne", "Numéro de ligne : fond",
		"Message d'erreur", "Message d'erreur : fond", "Flèche d'erreur",
		"Parenthèses : niveau 1", "Parenthèses : niveau 2", "Parenthèses : niveau 3", "Paire au curseur"
	},

	UNTITLED_NAME = "Sans titre %d",
	STATUS_CURSOR = "Ligne %d, colonne %d",
	STATUS_NOT_FOUND = "« %s » est introuvable.",
	STATUS_SEARCH_WRAPPED = "La recherche a continué au-delà de la fin du fichier.",
	STATUS_REPLACED = "%d occurrence(s) remplacée(s).",
	STATUS_RUNNING = "En cours : %s",
	STATUS_CHECKING = "Vérification de la syntaxe : %s",
	STATUS_PROGRAM_FINISHED = "Le programme est terminé.",
	STATUS_PROGRAM_STOPPED = "Le programme a été arrêté.",
	STATUS_PROGRAM_FAILED = "Terminé avec un code d'erreur, mais sans nouveau fichier d'erreur ex.err.",
	STATUS_NO_PROGRAM = "Aucun programme en cours.",
	STATUS_NO_FOLDER = "Le fichier n'a pas encore de dossier. Veuillez d'abord l'enregistrer.",
	STATUS_SYNTAX_OK = "Aucune erreur de syntaxe trouvée.",
	STATUS_NO_ERROR_REPORT = "Aucun fichier d'erreur ex.err trouvé.",
	STATUS_ERROR_LOCATION = "Erreur : emplacement %d sur %d (F4 = emplacement suivant)",

	STATUS_NO_NAME = "Il n'y a pas de nom au curseur.",
	STATUS_NO_DECLARATION = "Aucune déclaration de « %s » trouvée.",
	STATUS_BUILTIN_NAME = "« %s » est intégré à Euphoria (F1 = aide).",
	STATUS_NO_PREVIOUS_LOCATION = "Il n'y a pas d'emplacement précédent.",
	-- Includes manquants. %s : nom ou fichier include
	TEXT_OR = " ou ",
	OFFER_INCLUDE = "insérer include %s",
	CALL_TIP_MISSING_INCLUDE = "Include manquant : %s (Ctrl+I pour l'insérer)",
	STATUS_MISSING_INCLUDE = "« %s » nécessite un include : %s (Ctrl+I pour l'insérer)",
	STATUS_NO_MISSING_INCLUDE = "Le nom au curseur ne nécessite aucun autre include de la bibliothèque standard.",
	STATUS_INCLUDE_ADDED = "Inséré : include %s",

	STATUS_INTERPRETER = "Interpréteur : %s",

	STATUS_NO_HELP = "Aucune aide trouvée pour « %s ».",
	STATUS_MANUAL = "Manuel : %s",
	STATUS_NO_HELP_FILES = "Le manuel est introuvable : %s",
	STATUS_NO_BROWSER = "Impossible d'ouvrir le navigateur.",

	ERROR_NOTE_CALLER = "Appelé depuis cette ligne. Erreur :\n",

	FILTER_EUPHORIA_FILES = "Fichiers Euphoria (*.ex;*.exw;*.e;*.ew)",
	FILTER_ALL_FILES      = "Tous les fichiers (*.*)",
	FILTER_INTERPRETER    = "Interpréteur Euphoria (eui*.exe)",
	FILTER_PROGRAMS       = "Tous les programmes (*.exe)",

	-- Première ligne de settings.txt et de session.txt
	SETTINGS_FILE_HEADER = "Paramètres de l'IDE Euphoria. Couleurs : #RRGGBB, gras : 0 ou 1.",
	SESSION_FILE_HEADER = "Dernière session de l'IDE Euphoria. Réécrit à la fermeture.",

	-- Erreurs graves qui empêchent l'IDE de fonctionner
	CRASH_NO_LIBRARY = "Bibliothèque introuvable : %s",
	CRASH_NO_WINDOWS_FUNCTION = "Fonction Windows introuvable : %s",
	CRASH_NO_WINDOW_CLASS = "Impossible d'enregistrer la classe de fenêtre : %s",
	CRASH_NO_WINDOW = "Impossible de créer la fenêtre : %s",
	CRASH_NO_SCINTILLA = "Impossible de charger Scintilla : %s",

	-- %s est remplacé par le nom du fichier.
	ASK_SAVE_CHANGES = "Enregistrer les modifications de « %s » ?",
	ASK_OVERWRITE_CHANGED_FILE =
		"Le fichier « %s » a été modifié ou supprimé en dehors de l'IDE.\n\n" &
		"Enregistrer quand même et remplacer la version sur le disque ?",
	ASK_STOP_RUNNING_PROGRAM = "Un programme est encore en cours. L'arrêter et relancer ?",
	ASK_CHOOSE_INTERPRETER = "L'interpréteur Euphoria est introuvable.\n\n" &
		"Voulez-vous choisir eui.exe maintenant ?",
	ERROR_NOT_A_PROGRAM = "Ce n'est pas un fichier programme (.exe) :\n%s",
	ERROR_CANNOT_START = "Impossible de démarrer Euphoria :\n%s",
	ERROR_CANNOT_OPEN_CONSOLE = "Impossible d'ouvrir une console dans ce dossier :\n%s",
	ERROR_CANNOT_OPEN = "Impossible d'ouvrir le fichier « %s ».",
	ERROR_CANNOT_SAVE = "Impossible d'enregistrer le fichier « %s ».",
	ERROR_ALREADY_OPEN = "Le fichier « %s » est déjà ouvert dans un autre onglet.",
	INFO_ENCODING_CHANGED =
		"Le fichier « %s » contient des caractères qui n'existent pas dans le codage ANSI.\n\n" &
		"Il sera donc enregistré en UTF-8."

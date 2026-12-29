-- app_texts.e
-- Alle Texte, die der Benutzer sieht. Zum Übersetzen nur diese Datei ändern.
-- Das Zeichen & markiert den Buchstaben für die Alt-Taste.
-- Der Text nach dem Tabulator (\t) ist das angezeigte Tastenkürzel.

public constant
	APP_NAME = "Euphoria IDE",

	MENU_FILE     = "&Datei",
	MENU_NEW      = "&Neu\tStrg+N",
	MENU_OPEN     = "Ö&ffnen...\tStrg+O",
	MENU_SAVE     = "&Speichern\tStrg+S",
	MENU_SAVE_AS  = "Speichern &unter...\tStrg+Umschalt+S",
	MENU_SAVE_ALL = "&Alle speichern\tStrg+Alt+S",
	MENU_CLOSE    = "Tab s&chließen\tStrg+W",
	MENU_EXIT     = "&Beenden\tAlt+F4",

	MENU_EDIT       = "&Bearbeiten",
	MENU_UNDO       = "&Rückgängig\tStrg+Z",
	MENU_REDO       = "&Wiederholen\tStrg+Y",
	MENU_CUT        = "&Ausschneiden\tStrg+X",
	MENU_COPY       = "&Kopieren\tStrg+C",
	MENU_PASTE      = "&Einfügen\tStrg+V",
	MENU_SELECT_ALL = "Alles &markieren\tStrg+A",

	MENU_SHOW_SUGGESTIONS = "&Vorschläge anzeigen\tStrg+Leertaste",
	MENU_SHOW_PARAMETERS  = "&Parameter anzeigen\tStrg+Umschalt+Leertaste",

	MENU_ADD_INCLUDE      = "Fehlendes &Include einfügen\tStrg+I",
	MENU_TOGGLE_COMMENT   = "Kommen&tar ein/aus\tStrg+K",

	MENU_SEARCH        = "&Suchen",
	MENU_FIND          = "&Suchen...\tStrg+F",
	MENU_FIND_NEXT     = "Weitersuche&n\tF3",
	MENU_FIND_PREVIOUS = "Rück&wärts suchen\tUmschalt+F3",
	MENU_GO_TO_DECLARATION = "Zur &Deklaration\tF12",
	MENU_GO_BACK           = "Zu&rück zur vorigen Stelle\tStrg+F12",
	MENU_REPLACE       = "&Ersetzen...\tStrg+H",

	MENU_PROGRAM      = "&Programm",
	MENU_RUN          = "&Starten\tF5",
	MENU_RUN_WITH_PARAMETERS = "&Mit Parametern starten...\tStrg+F5",
	MENU_STOP         = "&Beenden\tUmschalt+F5",
	MENU_CHECK_SYNTAX = "Syntax &prüfen\tF7",
	MENU_GO_TO_ERROR  = "&Fehlerstelle / nächster Aufrufer\tF4",
	MENU_OPEN_CONSOLE = "&Konsole im Dateiordner öffnen\tF9",

	MENU_VIEW         = "&Ansicht",
	MENU_TOGGLE_ROUTINE_LIST = "&Routinenliste ein/aus\tF8",
	MENU_SORT_ROUTINE_LIST   = "Routinenliste &sortieren\tUmschalt+F8",
	MENU_NEXT_TAB     = "&Nächster Tab\tStrg+Tab",
	MENU_PREVIOUS_TAB = "&Vorheriger Tab\tStrg+Umschalt+Tab",

	MENU_SETTINGS         = "&Einstellungen",
	MENU_CHOOSE_INTERPRETER = "&Euphoria-Interpreter auswählen...",
	MENU_COLORS_AND_FONT  = "&Farben und Schrift...",

	MENU_HELP          = "&Hilfe",
	MENU_HELP_FOR_WORD = "Hilfe zum &Wort am Cursor\tF1",
	MENU_HELP_CONTENTS = "&Inhaltsverzeichnis des Handbuchs",
	MENU_CHOOSE_MANUAL = "&Handbuch auswählen...",
	TEXT_AUTOMATIC_MANUAL = "Automatisch (Handbuch beim Interpreter)",

	-- Fenster "Farben und Schrift"
	SETTINGS_TITLE        = "Farben und Schrift",
	SETTINGS_COLOR_LIST   = "Element:",
	SETTINGS_CHANGE_COLOR = "Fa&rbe ändern...",
	SETTINGS_BOLD         = "&Fett",
	SETTINGS_PREVIEW      = "Vorschau:",
	SETTINGS_PREVIEW_COMMENT = "Kommentar",
	SETTINGS_PREVIEW_ERROR = "Beispiel für eine Fehlermeldung",
	SETTINGS_FONT         = "Schrift: %s, %d Punkt",
	SETTINGS_CHANGE_FONT  = "&Schrift ändern...",
	SETTINGS_COLOR_SCHEME = "Alle Farben zurücksetzen auf:",
	SETTINGS_LIGHT_COLORS = "&Hell",
	SETTINGS_DARK_COLORS  = "&Dunkel",
	SETTINGS_OK           = "OK",
	SETTINGS_CANCEL       = "Abbrechen",

	-- Fenster "Mit Parametern starten"
	PARAMETERS_TITLE  = "Mit Parametern starten",
	PARAMETERS_LABEL  = "Parameter, wie in der Eingabeaufforderung:",
	PARAMETERS_RUN    = "&Starten",
	PARAMETERS_CANCEL = "Abbrechen",

	-- Dieselbe Reihenfolge wie COLOR_... in color_settings.e
	COLOR_NAMES = {
		"Normaler Text", "Hintergrund", "Kommentar", "Text in Anführungszeichen", "Zahl",
		"Schlüsselwort", "Eingebaute Routine", "Operator",
		"Markierung", "Aktuelle Zeile", "Zeilennummer", "Zeilennummer: Hintergrund",
		"Fehlermeldung", "Fehlermeldung: Hintergrund", "Fehlerpfeil",
		"Klammern: 1. Ebene", "Klammern: 2. Ebene", "Klammern: 3. Ebene", "Klammerpaar am Cursor"
	},

	UNTITLED_NAME = "Unbenannt %d",
	STATUS_CURSOR = "Zeile %d, Spalte %d",
	STATUS_NOT_FOUND = "\"%s\" wurde nicht gefunden.",
	STATUS_SEARCH_WRAPPED = "Die Suche ist über das Dateiende hinaus weitergegangen.",
	STATUS_REPLACED = "%d Stelle(n) ersetzt.",
	STATUS_RUNNING = "Läuft: %s",
	STATUS_CHECKING = "Syntax wird geprüft: %s",
	STATUS_PROGRAM_FINISHED = "Das Programm ist beendet.",
	STATUS_PROGRAM_STOPPED = "Das Programm wurde abgebrochen.",
	STATUS_PROGRAM_FAILED = "Beendet mit Fehlercode, aber ohne neue Fehlerdatei ex.err.",
	STATUS_NO_PROGRAM = "Es läuft kein Programm.",
	STATUS_NO_FOLDER = "Die Datei hat noch keinen Ordner. Bitte zuerst speichern.",
	STATUS_SYNTAX_OK = "Keine Syntaxfehler gefunden.",
	STATUS_NO_ERROR_REPORT = "Keine Fehlerdatei ex.err gefunden.",
	STATUS_ERROR_LOCATION = "Fehler: Stelle %d von %d (F4 = nächste Stelle)",

	STATUS_NO_NAME = "Am Cursor steht kein Name.",
	STATUS_NO_DECLARATION = "Keine Deklaration von \"%s\" gefunden.",
	STATUS_BUILTIN_NAME = "\"%s\" ist in Euphoria eingebaut (F1 = Hilfe).",
	STATUS_NO_PREVIOUS_LOCATION = "Es gibt keine vorige Stelle.",
	-- Fehlende Includes. %s: Name bzw. Include-Datei
	TEXT_OR = " oder ",
	OFFER_INCLUDE = "include %s einfügen",
	CALL_TIP_MISSING_INCLUDE = "Include fehlt: %s (Strg+I fügt es ein)",
	STATUS_MISSING_INCLUDE = "\"%s\" braucht ein Include: %s (Strg+I fügt es ein)",
	STATUS_NO_MISSING_INCLUDE = "Zum Namen am Cursor fehlt kein Include der Standardbibliothek.",
	STATUS_INCLUDE_ADDED = "Eingefügt: include %s",

	STATUS_INTERPRETER = "Interpreter: %s",

	STATUS_NO_HELP = "Keine Hilfe zu \"%s\" gefunden.",
	STATUS_MANUAL = "Handbuch: %s",
	STATUS_NO_HELP_FILES = "Das Handbuch fehlt: %s",
	STATUS_NO_BROWSER = "Der Browser kann nicht geöffnet werden.",

	ERROR_NOTE_CALLER = "Aufruf aus dieser Zeile. Fehler:\n",

	FILTER_EUPHORIA_FILES = "Euphoria-Dateien (*.ex;*.exw;*.e;*.ew)",
	FILTER_ALL_FILES      = "Alle Dateien (*.*)",
	FILTER_INTERPRETER    = "Euphoria-Interpreter (eui*.exe)",
	FILTER_PROGRAMS       = "Alle Programme (*.exe)",

	-- Erste Zeile in settings.txt und session.txt
	SETTINGS_FILE_HEADER = "Einstellungen der Euphoria IDE. Farben: #RRGGBB, fett: 0 oder 1.",
	SESSION_FILE_HEADER = "Letzte Sitzung der Euphoria IDE. Wird beim Beenden neu geschrieben.",

	-- Schwere Fehler, nach denen die IDE nicht weiterlaufen kann
	CRASH_NO_LIBRARY = "Bibliothek nicht gefunden: %s",
	CRASH_NO_WINDOWS_FUNCTION = "Windows-Funktion nicht gefunden: %s",
	CRASH_NO_WINDOW_CLASS = "Fensterklasse kann nicht registriert werden: %s",
	CRASH_NO_WINDOW = "Fenster kann nicht erzeugt werden: %s",
	CRASH_NO_SCINTILLA = "Scintilla kann nicht geladen werden: %s",

	-- %s wird durch den Dateinamen ersetzt.
	ASK_SAVE_CHANGES = "Änderungen in \"%s\" speichern?",
	ASK_OVERWRITE_CHANGED_FILE =
		"Die Datei \"%s\" wurde außerhalb der IDE geändert oder gelöscht.\n\n" &
		"Trotzdem speichern und den Stand auf der Festplatte ersetzen?",
	ASK_STOP_RUNNING_PROGRAM = "Es läuft noch ein Programm. Beenden und neu starten?",
	ASK_CHOOSE_INTERPRETER = "Der Euphoria-Interpreter wurde nicht gefunden.\n\n" &
		"Möchtest du eui.exe jetzt auswählen?",
	ERROR_NOT_A_PROGRAM = "Das ist keine Programmdatei (.exe):\n%s",
	ERROR_CANNOT_START = "Euphoria kann nicht gestartet werden:\n%s",
	ERROR_CANNOT_OPEN_CONSOLE = "In diesem Ordner kann keine Konsole geöffnet werden:\n%s",
	ERROR_CANNOT_OPEN = "Die Datei \"%s\" kann nicht geöffnet werden.",
	ERROR_CANNOT_SAVE = "Die Datei \"%s\" kann nicht gespeichert werden.",
	ERROR_ALREADY_OPEN = "Die Datei \"%s\" ist bereits in einem anderen Tab geöffnet.",
	INFO_ENCODING_CHANGED =
		"Die Datei \"%s\" enthält Zeichen, die es in der ANSI-Kodierung nicht gibt.\n\n" &
		"Sie wird deshalb als UTF-8 gespeichert."

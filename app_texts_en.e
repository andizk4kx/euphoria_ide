-- app_texts_en.e
-- English version of app_texts.e: all texts the user can see.
-- To use it, replace the contents of app_texts.e with this file.
-- The character & marks the letter used with the Alt key.
-- The text after the tab character (\t) is the displayed keyboard shortcut.

public constant
	APP_NAME = "Euphoria IDE",

	MENU_FILE     = "&File",
	MENU_NEW      = "&New\tCtrl+N",
	MENU_OPEN     = "&Open...\tCtrl+O",
	MENU_SAVE     = "&Save\tCtrl+S",
	MENU_SAVE_AS  = "Save &As...\tCtrl+Shift+S",
	MENU_SAVE_ALL = "Save A&ll\tCtrl+Alt+S",
	MENU_CLOSE    = "&Close Tab\tCtrl+W",
	MENU_EXIT     = "E&xit\tAlt+F4",

	MENU_EDIT       = "&Edit",
	MENU_UNDO       = "&Undo\tCtrl+Z",
	MENU_REDO       = "&Redo\tCtrl+Y",
	MENU_CUT        = "Cu&t\tCtrl+X",
	MENU_COPY       = "&Copy\tCtrl+C",
	MENU_PASTE      = "&Paste\tCtrl+V",
	MENU_SELECT_ALL = "Select &All\tCtrl+A",

	MENU_SHOW_SUGGESTIONS = "Show &Suggestions\tCtrl+Space",
	MENU_SHOW_PARAMETERS  = "Show Para&meters\tCtrl+Shift+Space",

	MENU_ADD_INCLUDE      = "Insert Missing &Include\tCtrl+I",
	MENU_TOGGLE_COMMENT   = "Toggle C&omment\tCtrl+K",

	MENU_SEARCH        = "&Search",
	MENU_FIND          = "&Find...\tCtrl+F",
	MENU_FIND_NEXT     = "Find &Next\tF3",
	MENU_FIND_PREVIOUS = "Find Pre&vious\tShift+F3",
	MENU_GO_TO_DECLARATION = "Go to &Declaration\tF12",
	MENU_GO_BACK           = "Go &Back\tCtrl+F12",
	MENU_REPLACE       = "&Replace...\tCtrl+H",

	MENU_PROGRAM      = "&Program",
	MENU_RUN          = "&Run\tF5",
	MENU_RUN_WITH_PARAMETERS = "Run with &Parameters...\tCtrl+F5",
	MENU_STOP         = "&Stop\tShift+F5",
	MENU_CHECK_SYNTAX = "&Check Syntax\tF7",
	MENU_GO_TO_ERROR  = "Go to &Error / Next Caller\tF4",
	MENU_OPEN_CONSOLE = "&Open Console in File Folder\tF9",

	MENU_VIEW         = "&View",
	MENU_TOGGLE_ROUTINE_LIST = "Toggle &Routine List\tF8",
	MENU_SORT_ROUTINE_LIST   = "&Sort Routine List\tShift+F8",
	MENU_NEXT_TAB     = "&Next Tab\tCtrl+Tab",
	MENU_PREVIOUS_TAB = "&Previous Tab\tCtrl+Shift+Tab",

	MENU_SETTINGS         = "Se&ttings",
	MENU_CHOOSE_INTERPRETER = "Choose &Euphoria Interpreter...",
	MENU_COLORS_AND_FONT  = "&Colors and Font...",

	MENU_HELP          = "&Help",
	MENU_HELP_FOR_WORD = "Help for &Word at Cursor\tF1",
	MENU_HELP_CONTENTS = "Manual &Contents",
	MENU_CHOOSE_MANUAL = "Choose &Manual...",
	TEXT_AUTOMATIC_MANUAL = "Automatic (manual next to the interpreter)",

	-- "Colors and Font" window
	SETTINGS_TITLE        = "Colors and Font",
	SETTINGS_COLOR_LIST   = "Element:",
	SETTINGS_CHANGE_COLOR = "&Change Color...",
	SETTINGS_BOLD         = "&Bold",
	SETTINGS_PREVIEW      = "Preview:",
	SETTINGS_PREVIEW_COMMENT = "Comment",
	SETTINGS_PREVIEW_ERROR = "Example of an error message",
	SETTINGS_FONT         = "Font: %s, %d pt",
	SETTINGS_CHANGE_FONT  = "Change &Font...",
	SETTINGS_COLOR_SCHEME = "Reset all colors to:",
	SETTINGS_LIGHT_COLORS = "&Light",
	SETTINGS_DARK_COLORS  = "&Dark",
	SETTINGS_OK           = "OK",
	SETTINGS_CANCEL       = "Cancel",

	-- "Run with Parameters" window
	PARAMETERS_TITLE  = "Run with Parameters",
	PARAMETERS_LABEL  = "Parameters, as at the command prompt:",
	PARAMETERS_RUN    = "&Run",
	PARAMETERS_CANCEL = "Cancel",

	-- Same order as COLOR_... in color_settings.e
	COLOR_NAMES = {
		"Normal text", "Background", "Comment", "Quoted text", "Number",
		"Keyword", "Built-in routine", "Operator",
		"Selection", "Current line", "Line number", "Line number: background",
		"Error message", "Error message: background", "Error arrow",
		"Brackets: level 1", "Brackets: level 2", "Brackets: level 3", "Bracket pair at cursor"
	},

	UNTITLED_NAME = "Untitled %d",
	STATUS_CURSOR = "Line %d, Column %d",
	STATUS_NOT_FOUND = "\"%s\" was not found.",
	STATUS_SEARCH_WRAPPED = "The search continued past the end of the file.",
	STATUS_REPLACED = "%d occurrence(s) replaced.",
	STATUS_RUNNING = "Running: %s",
	STATUS_CHECKING = "Checking syntax: %s",
	STATUS_PROGRAM_FINISHED = "The program has finished.",
	STATUS_PROGRAM_STOPPED = "The program was stopped.",
	STATUS_PROGRAM_FAILED = "Finished with an error code, but without a new error file ex.err.",
	STATUS_NO_PROGRAM = "No program is running.",
	STATUS_NO_FOLDER = "The file has no folder yet. Please save it first.",
	STATUS_SYNTAX_OK = "No syntax errors found.",
	STATUS_NO_ERROR_REPORT = "No error file ex.err found.",
	STATUS_ERROR_LOCATION = "Error: location %d of %d (F4 = next location)",

	STATUS_NO_NAME = "There is no name at the cursor.",
	STATUS_NO_DECLARATION = "No declaration of \"%s\" found.",
	STATUS_BUILTIN_NAME = "\"%s\" is built into Euphoria (F1 = help).",
	STATUS_NO_PREVIOUS_LOCATION = "There is no previous location.",
	-- Missing includes. %s: name or include file
	TEXT_OR = " or ",
	OFFER_INCLUDE = "insert include %s",
	CALL_TIP_MISSING_INCLUDE = "Missing include: %s (Ctrl+I inserts it)",
	STATUS_MISSING_INCLUDE = "\"%s\" needs an include: %s (Ctrl+I inserts it)",
	STATUS_NO_MISSING_INCLUDE = "The name at the cursor needs no further include from the standard library.",
	STATUS_INCLUDE_ADDED = "Inserted: include %s",

	STATUS_INTERPRETER = "Interpreter: %s",

	STATUS_NO_HELP = "No help found for \"%s\".",
	STATUS_MANUAL = "Manual: %s",
	STATUS_NO_HELP_FILES = "The manual is missing: %s",
	STATUS_NO_BROWSER = "The browser cannot be opened.",

	ERROR_NOTE_CALLER = "Called from this line. Error:\n",

	FILTER_EUPHORIA_FILES = "Euphoria files (*.ex;*.exw;*.e;*.ew)",
	FILTER_ALL_FILES      = "All files (*.*)",
	FILTER_INTERPRETER    = "Euphoria interpreter (eui*.exe)",
	FILTER_PROGRAMS       = "All programs (*.exe)",

	-- First line of settings.txt and session.txt
	SETTINGS_FILE_HEADER = "Settings of the Euphoria IDE. Colors: #RRGGBB, bold: 0 or 1.",
	SESSION_FILE_HEADER = "Last session of the Euphoria IDE. Rewritten on exit.",

	-- Severe errors that prevent the IDE from running
	CRASH_NO_LIBRARY = "Library not found: %s",
	CRASH_NO_WINDOWS_FUNCTION = "Windows function not found: %s",
	CRASH_NO_WINDOW_CLASS = "Window class cannot be registered: %s",
	CRASH_NO_WINDOW = "Window cannot be created: %s",
	CRASH_NO_SCINTILLA = "Scintilla cannot be loaded: %s",

	-- %s is replaced by the file name.
	ASK_SAVE_CHANGES = "Save changes to \"%s\"?",
	ASK_OVERWRITE_CHANGED_FILE =
		"The file \"%s\" was changed or deleted outside the IDE.\n\n" &
		"Save anyway and replace the version on disk?",
	ASK_STOP_RUNNING_PROGRAM = "A program is still running. Stop it and start again?",
	ASK_CHOOSE_INTERPRETER = "The Euphoria interpreter was not found.\n\n" &
		"Do you want to choose eui.exe now?",
	ERROR_NOT_A_PROGRAM = "This is not a program file (.exe):\n%s",
	ERROR_CANNOT_START = "Euphoria cannot be started:\n%s",
	ERROR_CANNOT_OPEN_CONSOLE = "A console cannot be opened in this folder:\n%s",
	ERROR_CANNOT_OPEN = "The file \"%s\" cannot be opened.",
	ERROR_CANNOT_SAVE = "The file \"%s\" cannot be saved.",
	ERROR_ALREADY_OPEN = "The file \"%s\" is already open in another tab.",
	INFO_ENCODING_CHANGED =
		"The file \"%s\" contains characters that do not exist in ANSI encoding.\n\n" &
		"It will therefore be saved as UTF-8."

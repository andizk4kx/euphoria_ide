-- app_texts_es.e
-- Versión española de app_texts.e: todos los textos visibles para el usuario.
-- Para usarla, sustituir el contenido de app_texts.e por el de este archivo.
-- El carácter & marca la letra que se usa con la tecla Alt.
-- El texto después del tabulador (\t) es el atajo de teclado mostrado.

public constant
	APP_NAME = "Euphoria IDE",

	MENU_FILE     = "&Archivo",
	MENU_NEW      = "&Nuevo\tCtrl+N",
	MENU_OPEN     = "&Abrir...\tCtrl+O",
	MENU_SAVE     = "&Guardar\tCtrl+S",
	MENU_SAVE_AS  = "Guardar &como...\tCtrl+Mayús+S",
	MENU_SAVE_ALL = "Guardar &todo\tCtrl+Alt+S",
	MENU_CLOSE    = "Cerrar pe&staña\tCtrl+W",
	MENU_EXIT     = "Sa&lir\tAlt+F4",

	MENU_EDIT       = "&Editar",
	MENU_UNDO       = "&Deshacer\tCtrl+Z",
	MENU_REDO       = "&Rehacer\tCtrl+Y",
	MENU_CUT        = "Cor&tar\tCtrl+X",
	MENU_COPY       = "&Copiar\tCtrl+C",
	MENU_PASTE      = "&Pegar\tCtrl+V",
	MENU_SELECT_ALL = "&Seleccionar todo\tCtrl+A",

	MENU_SHOW_SUGGESTIONS = "Mostrar s&ugerencias\tCtrl+Espacio",
	MENU_SHOW_PARAMETERS  = "Mostrar pará&metros\tCtrl+Mayús+Espacio",

	MENU_ADD_INCLUDE      = "&Insertar el include que falta\tCtrl+I",
	MENU_TOGGLE_COMMENT   = "C&omentar / descomentar\tCtrl+K",

	MENU_SEARCH        = "&Buscar",
	MENU_FIND          = "&Buscar...\tCtrl+F",
	MENU_FIND_NEXT     = "Buscar &siguiente\tF3",
	MENU_FIND_PREVIOUS = "Buscar &anterior\tMayús+F3",
	MENU_GO_TO_DECLARATION = "Ir a la &declaración\tF12",
	MENU_GO_BACK           = "&Volver\tCtrl+F12",
	MENU_REPLACE       = "&Reemplazar...\tCtrl+H",

	MENU_PROGRAM      = "&Programa",
	MENU_RUN          = "&Ejecutar\tF5",
	MENU_RUN_WITH_PARAMETERS = "Ejecutar con &parámetros...\tCtrl+F5",
	MENU_STOP         = "&Detener\tMayús+F5",
	MENU_CHECK_SYNTAX = "&Comprobar la sintaxis\tF7",
	MENU_GO_TO_ERROR  = "&Ir al error / a la siguiente llamada\tF4",
	MENU_OPEN_CONSOLE = "Abrir una co&nsola en la carpeta del archivo\tF9",

	MENU_VIEW         = "&Ver",
	MENU_TOGGLE_ROUTINE_LIST = "Mostrar u ocultar la &lista de rutinas\tF8",
	MENU_SORT_ROUTINE_LIST   = "&Ordenar la lista de rutinas\tMayús+F8",
	MENU_NEXT_TAB     = "Pestaña &siguiente\tCtrl+Tab",
	MENU_PREVIOUS_TAB = "Pestaña &anterior\tCtrl+Mayús+Tab",

	MENU_SETTINGS         = "&Configuración",
	MENU_CHOOSE_INTERPRETER = "Elegir el &intérprete de Euphoria...",
	MENU_COLORS_AND_FONT  = "&Colores y fuente...",

	MENU_HELP          = "A&yuda",
	MENU_HELP_FOR_WORD = "Ayuda sobre la &palabra en el cursor\tF1",
	MENU_HELP_CONTENTS = "&Contenido del manual",
	MENU_CHOOSE_MANUAL = "&Elegir un manual...",
	TEXT_AUTOMATIC_MANUAL = "Automático (manual del intérprete)",

	-- Ventana «Colores y fuente»
	SETTINGS_TITLE        = "Colores y fuente",
	SETTINGS_COLOR_LIST   = "Elemento:",
	SETTINGS_CHANGE_COLOR = "Cambiar &color...",
	SETTINGS_BOLD         = "&Negrita",
	SETTINGS_PREVIEW      = "Vista previa:",
	SETTINGS_PREVIEW_COMMENT = "Comentario",
	SETTINGS_PREVIEW_ERROR = "Ejemplo de un mensaje de error",
	SETTINGS_FONT         = "Fuente: %s, %d pt",
	SETTINGS_CHANGE_FONT  = "Cambiar &fuente...",
	SETTINGS_COLOR_SCHEME = "Restablecer todos los colores:",
	SETTINGS_LIGHT_COLORS = "C&laro",
	SETTINGS_DARK_COLORS  = "&Oscuro",
	SETTINGS_OK           = "Aceptar",
	SETTINGS_CANCEL       = "Cancelar",

	-- Ventana «Ejecutar con parámetros»
	PARAMETERS_TITLE  = "Ejecutar con parámetros",
	PARAMETERS_LABEL  = "Parámetros, como en el símbolo del sistema:",
	PARAMETERS_RUN    = "&Ejecutar",
	PARAMETERS_CANCEL = "Cancelar",

	-- El mismo orden que COLOR_... en color_settings.e
	COLOR_NAMES = {
		"Texto normal", "Fondo", "Comentario", "Texto entre comillas", "Número",
		"Palabra clave", "Rutina integrada", "Operador",
		"Selección", "Línea actual", "Número de línea", "Número de línea: fondo",
		"Mensaje de error", "Mensaje de error: fondo", "Flecha de error",
		"Paréntesis: nivel 1", "Paréntesis: nivel 2", "Paréntesis: nivel 3", "Pareja en el cursor"
	},

	UNTITLED_NAME = "Sin título %d",
	STATUS_CURSOR = "Línea %d, columna %d",
	STATUS_NOT_FOUND = "No se encontró «%s».",
	STATUS_SEARCH_WRAPPED = "La búsqueda continuó más allá del final del archivo.",
	STATUS_REPLACED = "%d aparición(es) reemplazada(s).",
	STATUS_RUNNING = "En ejecución: %s",
	STATUS_CHECKING = "Comprobando la sintaxis: %s",
	STATUS_PROGRAM_FINISHED = "El programa ha terminado.",
	STATUS_PROGRAM_STOPPED = "Se detuvo el programa.",
	STATUS_PROGRAM_FAILED = "Terminó con un código de error, pero sin un nuevo archivo de error ex.err.",
	STATUS_NO_PROGRAM = "No hay ningún programa en ejecución.",
	STATUS_NO_FOLDER = "El archivo aún no tiene carpeta. Guárdelo primero.",
	STATUS_SYNTAX_OK = "No se encontraron errores de sintaxis.",
	STATUS_NO_ERROR_REPORT = "No se encontró el archivo de error ex.err.",
	STATUS_ERROR_LOCATION = "Error: posición %d de %d (F4 = posición siguiente)",

	STATUS_NO_NAME = "No hay ningún nombre en el cursor.",
	STATUS_NO_DECLARATION = "No se encontró ninguna declaración de «%s».",
	STATUS_BUILTIN_NAME = "«%s» está integrado en Euphoria (F1 = ayuda).",
	STATUS_NO_PREVIOUS_LOCATION = "No hay ninguna posición anterior.",
	-- Includes que faltan. %s: nombre o archivo include
	TEXT_OR = " o ",
	OFFER_INCLUDE = "insertar include %s",
	CALL_TIP_MISSING_INCLUDE = "Falta un include: %s (Ctrl+I lo inserta)",
	STATUS_MISSING_INCLUDE = "«%s» necesita un include: %s (Ctrl+I lo inserta)",
	STATUS_NO_MISSING_INCLUDE = "El nombre en el cursor no necesita ningún otro include de la biblioteca estándar.",
	STATUS_INCLUDE_ADDED = "Insertado: include %s",

	STATUS_INTERPRETER = "Intérprete: %s",

	STATUS_NO_HELP = "No se encontró ayuda para «%s».",
	STATUS_MANUAL = "Manual: %s",
	STATUS_NO_HELP_FILES = "Falta el manual: %s",
	STATUS_NO_BROWSER = "No se puede abrir el navegador.",

	ERROR_NOTE_CALLER = "Llamado desde esta línea. Error:\n",

	FILTER_EUPHORIA_FILES = "Archivos de Euphoria (*.ex;*.exw;*.e;*.ew)",
	FILTER_ALL_FILES      = "Todos los archivos (*.*)",
	FILTER_INTERPRETER    = "Intérprete de Euphoria (eui*.exe)",
	FILTER_PROGRAMS       = "Todos los programas (*.exe)",

	-- Primera línea de settings.txt y session.txt
	SETTINGS_FILE_HEADER = "Configuración del IDE de Euphoria. Colores: #RRGGBB, negrita: 0 o 1.",
	SESSION_FILE_HEADER = "Última sesión del IDE de Euphoria. Se reescribe al salir.",

	-- Errores graves que impiden que el IDE funcione
	CRASH_NO_LIBRARY = "No se encontró la biblioteca: %s",
	CRASH_NO_WINDOWS_FUNCTION = "No se encontró la función de Windows: %s",
	CRASH_NO_WINDOW_CLASS = "No se puede registrar la clase de ventana: %s",
	CRASH_NO_WINDOW = "No se puede crear la ventana: %s",
	CRASH_NO_SCINTILLA = "No se puede cargar Scintilla: %s",

	-- %s se sustituye por el nombre del archivo.
	ASK_SAVE_CHANGES = "¿Guardar los cambios en «%s»?",
	ASK_OVERWRITE_CHANGED_FILE =
		"El archivo «%s» se modificó o se eliminó fuera del IDE.\n\n" &
		"¿Guardar de todos modos y reemplazar la versión del disco?",
	ASK_STOP_RUNNING_PROGRAM = "Todavía hay un programa en ejecución. ¿Detenerlo e iniciar de nuevo?",
	ASK_CHOOSE_INTERPRETER = "No se encontró el intérprete de Euphoria.\n\n" &
		"¿Desea elegir eui.exe ahora?",
	ERROR_NOT_A_PROGRAM = "Este no es un archivo de programa (.exe):\n%s",
	ERROR_CANNOT_START = "No se puede iniciar Euphoria:\n%s",
	ERROR_CANNOT_OPEN_CONSOLE = "No se puede abrir una consola en esta carpeta:\n%s",
	ERROR_CANNOT_OPEN = "No se puede abrir el archivo «%s».",
	ERROR_CANNOT_SAVE = "No se puede guardar el archivo «%s».",
	ERROR_ALREADY_OPEN = "El archivo «%s» ya está abierto en otra pestaña.",
	INFO_ENCODING_CHANGED =
		"El archivo «%s» contiene caracteres que no existen en la codificación ANSI.\n\n" &
		"Por eso se guardará como UTF-8."

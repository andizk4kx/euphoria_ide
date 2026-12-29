-- windows_api.e
-- Dünne Schicht über der Windows-API (64 Bit).
--
-- Regeln in diesem Modul:
--   * Handles, Zeiger, WPARAM und LPARAM sind 8 Byte groß -> immer C_POINTER.
--   * Text ist im ganzen Programm UTF-8. Erst hier wird er in das UTF-16
--     umgewandelt, das Windows erwartet (Funktionen mit "W" am Ende).

include std/dll.e
include std/machine.e
include std/error.e
include std/math.e
include app_texts.e

------------------------------------------------------------------------------
-- Konstanten
------------------------------------------------------------------------------

public constant
	-- Fensternachrichten
	WM_DESTROY = #0002, WM_SIZE = #0005, WM_SETFOCUS = #0007, WM_CLOSE = #0010,
	WM_QUERYENDSESSION = #0011, WM_SETFONT = #0030, WM_NOTIFY = #004E,
	WM_COMMAND = #0111, WM_TIMER = #0113, WM_CTLCOLORLISTBOX = #0134, WM_CTLCOLORSTATIC = #0138,
	WM_GETTEXT = #000D, WM_GETTEXTLENGTH = #000E,
	WM_SETREDRAW = #000B, WM_APP = #8000,

	-- Fensterstile
	WS_CHILD = #40000000, WS_VISIBLE = #10000000,
	WS_CLIPSIBLINGS = #04000000, WS_CLIPCHILDREN = #02000000,
	WS_OVERLAPPEDWINDOW = #00CF0000,
	WS_BORDER = #00800000, WS_VSCROLL = #00200000, WS_TABSTOP = #00010000,
	SW_HIDE = 0, SW_SHOWNORMAL = 1, SW_SHOWMAXIMIZED = 3,

	-- Bedienelemente in Dialogen
	BS_DEFPUSHBUTTON = 1, BS_AUTOCHECKBOX = 3,
	BM_GETCHECK = #00F0, BM_SETCHECK = #00F1,
	ES_AUTOHSCROLL = #0080, EM_SETSEL = #00B1,
	LBS_NOTIFY = 1,
	LB_ADDSTRING = #0180, LB_SETCURSEL = #0186, LB_GETCURSEL = #0188,
	LB_RESETCONTENT = #0184,
	LBN_SELECTION_CHANGED = 1, LBN_DOUBLE_CLICKED = 2,

	-- Menü
	MF_STRING = #0000, MF_POPUP = #0010, MF_SEPARATOR = #0800, MF_CHECKED = #0008,

	-- Tastenkürzel
	KEY_SHIFT = #04, KEY_CTRL = #08, KEY_ALT = #10,
	VK_TAB = #09, VK_SPACE = #20, VK_F1 = #70, VK_F3 = #72, VK_F4 = #73, VK_F5 = #74, VK_F7 = #76, VK_F8 = #77, VK_F9 = #78, VK_F12 = #7B,

	-- Meldungsfenster
	MB_OK = #00, MB_YESNOCANCEL = #03, MB_YESNO = #04,
	MB_ICONERROR = #10, MB_ICONWARNING = #30, MB_ICONINFORMATION = #40,
	ANSWER_CANCEL = 2, ANSWER_YES = 6, ANSWER_NO = 7,

	-- Zeichenkodierungen (Codepages)
	CODE_PAGE_ANSI = 0, CODE_PAGE_UTF8 = 65001

constant
	CW_USEDEFAULT = #80000000,
	WS_DIALOG_FRAME = #80C80000,   -- eigenes Fenster mit Titel und Schließen-Knopf
	LOGPIXELSX = 88,
	DC_BRUSH = 18,
	TPM_RETURN_CHOICE = #0100,
	ASSOCSTR_EXECUTABLE = 2,
	SHELL_EXECUTE_SUCCESS = 33,    -- ab diesem Wert hat ShellExecute funktioniert
	IDC_ARROW = 32512,
	IDI_APPLICATION = 32512,
	IMAGE_ICON = 1,
	LOAD_FROM_FILE = #0010,
	SM_CXICON = 11,        -- Größe des großen Symbols (Alt+Tab)
	SM_CXSMICON = 49,      -- Größe des kleinen Symbols (Titelzeile)
	COLOR_BUTTON_FACE = 15,
	TAB_AND_BAR_CLASSES = #0C,
	SPI_GETNONCLIENTMETRICS = #29,
	MB_ERR_INVALID_CHARS = #08,
	WC_NO_BEST_FIT_CHARS = #0400,
	ACCELERATOR_IS_VIRTUAL_KEY = #01,

	-- Größen und Feldpositionen der 64-Bit-Strukturen in Byte
	SIZE_OF_MSG = 48,
	SIZE_OF_RECT = 16,
	SIZE_OF_WINDOWPLACEMENT = 44,
	OFFSET_SHOW_COMMAND = 8,
	OFFSET_NORMAL_POSITION = 28,
	SIZE_OF_WNDCLASSEX = 80,
	SIZE_OF_ACCELERATOR = 6,
	SIZE_OF_NONCLIENTMETRICS = 504,
	OFFSET_OF_MESSAGE_FONT = 408,
	SIZE_OF_LOGFONT = 92,
	MAX_FACE_NAME_CHARACTERS = 31,
	MAX_PATH_CHARACTERS = 32768,
	DIALOG_EDGE_DISTANCE = 40

------------------------------------------------------------------------------
-- Funktionen aus den Windows-DLLs
------------------------------------------------------------------------------

public function open_library(sequence library_name)
	atom library = open_dll(library_name)
	if library = 0 then
		crash(CRASH_NO_LIBRARY, {library_name})
	end if
	return library
end function

public function link_function(atom library, sequence function_name, sequence parameter_types, atom result_type)
	integer function_id = define_c_func(library, function_name, parameter_types, result_type)
	if function_id = -1 then
		crash(CRASH_NO_WINDOWS_FUNCTION, {function_name})
	end if
	return function_id
end function

constant
	P = C_POINTER, I = C_INT, U = C_UINT,

	user32   = open_library("user32.dll"),
	kernel32 = open_library("kernel32.dll"),
	gdi32    = open_library("gdi32.dll"),
	shell32  = open_library("shell32.dll"),
	shlwapi  = open_library("shlwapi.dll"),
	comctl32 = open_library("comctl32.dll"),

	xRegisterClassEx        = link_function(user32, "RegisterClassExW", {P}, I),
	xCreateWindowEx         = link_function(user32, "CreateWindowExW", {U, P, P, U, I, I, I, I, P, P, P, P}, P),
	xDefWindowProc          = link_function(user32, "DefWindowProcW", {P, U, P, P}, P),
	xDestroyWindow          = link_function(user32, "DestroyWindow", {P}, I),
	xShowWindow             = link_function(user32, "ShowWindow", {P, I}, I),
	xMoveWindow             = link_function(user32, "MoveWindow", {P, I, I, I, I, I}, I),
	xGetClientRect          = link_function(user32, "GetClientRect", {P, P}, I),
	xGetWindowPlacement     = link_function(user32, "GetWindowPlacement", {P, P}, I),
	xSetWindowPlacement     = link_function(user32, "SetWindowPlacement", {P, P}, I),
	xGetWindowRect          = link_function(user32, "GetWindowRect", {P, P}, I),
	xSetWindowText          = link_function(user32, "SetWindowTextW", {P, P}, I),
	xSetFocus               = link_function(user32, "SetFocus", {P}, P),
	xSendMessage            = link_function(user32, "SendMessageW", {P, U, P, P}, P),
	xGetMessage             = link_function(user32, "GetMessageW", {P, P, U, U}, I),
	xTranslateMessage       = link_function(user32, "TranslateMessage", {P}, I),
	xDispatchMessage        = link_function(user32, "DispatchMessageW", {P}, P),
	xPostQuitMessage        = link_function(user32, "PostQuitMessage", {I}, I),
	xCreateMenu             = link_function(user32, "CreateMenu", {}, P),
	xCreatePopupMenu        = link_function(user32, "CreatePopupMenu", {}, P),
	xAppendMenu             = link_function(user32, "AppendMenuW", {P, U, P, P}, I),
	xCreateAcceleratorTable = link_function(user32, "CreateAcceleratorTableW", {P, I}, P),
	xTranslateAccelerator   = link_function(user32, "TranslateAcceleratorW", {P, P, P}, I),
	xMessageBox             = link_function(user32, "MessageBoxW", {P, P, P, U}, I),
	xEnableWindow           = link_function(user32, "EnableWindow", {P, I}, I),
	xInvalidateRect         = link_function(user32, "InvalidateRect", {P, P, I}, I),
	xScreenToClient         = link_function(user32, "ScreenToClient", {P, P}, I),
	xGetCursorPos           = link_function(user32, "GetCursorPos", {P}, I),
	xClientToScreen         = link_function(user32, "ClientToScreen", {P, P}, I),
	xTrackPopupMenu         = link_function(user32, "TrackPopupMenu", {P, U, I, I, I, P, P}, I),
	xDestroyMenu            = link_function(user32, "DestroyMenu", {P}, I),
	xGetDC                  = link_function(user32, "GetDC", {P}, P),
	xReleaseDC              = link_function(user32, "ReleaseDC", {P, P}, I),
	xMessageBeep            = link_function(user32, "MessageBeep", {U}, I),
	xIsWindowEnabled        = link_function(user32, "IsWindowEnabled", {P}, I),
	xSetForegroundWindow    = link_function(user32, "SetForegroundWindow", {P}, I),
	xSetTimer               = link_function(user32, "SetTimer", {P, P, U, P}, P),
	xKillTimer              = link_function(user32, "KillTimer", {P, P}, I),
	xIsDialogMessage        = link_function(user32, "IsDialogMessageW", {P, P}, I),
	xRegisterWindowMessage  = link_function(user32, "RegisterWindowMessageW", {P}, U),
	xLoadCursor             = link_function(user32, "LoadCursorW", {P, P}, P),
	xLoadImage              = link_function(user32, "LoadImageW", {P, P, U, I, I, U}, P),
	xGetSystemMetrics       = link_function(user32, "GetSystemMetrics", {I}, I),
	xLoadIcon               = link_function(user32, "LoadIconW", {P, P}, P),
	xSystemParametersInfo   = link_function(user32, "SystemParametersInfoW", {U, U, P, U}, I),
	xSetProcessDPIAware     = link_function(user32, "SetProcessDPIAware", {}, I),
	xGetModuleHandle        = link_function(kernel32, "GetModuleHandleW", {P}, P),
	xGetFullPathName        = link_function(kernel32, "GetFullPathNameW", {P, U, P, P}, U),
	xCompareIgnoreCase      = link_function(kernel32, "lstrcmpiW", {P, P}, I),
	xMultiByteToWideChar    = link_function(kernel32, "MultiByteToWideChar", {U, U, P, I, P, I}, I),
	xWideCharToMultiByte    = link_function(kernel32, "WideCharToMultiByte", {U, U, P, I, P, I, P, P}, I),
	xDeleteObject           = link_function(gdi32, "DeleteObject", {P}, I),
	xCreateFontIndirect     = link_function(gdi32, "CreateFontIndirectW", {P}, P),
	xGetDeviceCaps          = link_function(gdi32, "GetDeviceCaps", {P, I}, I),
	xGetStockObject         = link_function(gdi32, "GetStockObject", {I}, P),
	xSetTextColor           = link_function(gdi32, "SetTextColor", {P, U}, U),
	xSetBkColor             = link_function(gdi32, "SetBkColor", {P, U}, U),
	xSetDCBrushColor        = link_function(gdi32, "SetDCBrushColor", {P, U}, U),
	xShellExecute           = link_function(shell32, "ShellExecuteW", {P, P, P, P, P, I}, P),
	xAssocQueryString       = link_function(shlwapi, "AssocQueryStringW", {U, U, P, P, P, P}, I),
	xInitCommonControlsEx   = link_function(comctl32, "InitCommonControlsEx", {P}, I)

public constant PROGRAM_INSTANCE = c_func(xGetModuleHandle, {NULL})

------------------------------------------------------------------------------
-- Textumwandlung
------------------------------------------------------------------------------

-- Wandelt Bytes der angegebenen Codepage in UTF-16-Werte um.
-- Ergebnis: Sequenz, oder -1 wenn die Bytes keine gültige Kodierung sind.
public function bytes_to_utf16(sequence bytes, integer code_page)
	if length(bytes) = 0 then
		return ""
	end if

	integer flags = 0
	if code_page = CODE_PAGE_UTF8 then
		flags = MB_ERR_INVALID_CHARS
	end if

	object utf16 = -1
	atom source = allocate_data(length(bytes))
	poke(source, bytes)
	integer unit_count = c_func(xMultiByteToWideChar, {code_page, flags, source, length(bytes), NULL, 0})
	if unit_count > 0 then
		atom target = allocate_data(unit_count * 2)
		c_func(xMultiByteToWideChar, {code_page, flags, source, length(bytes), target, unit_count})
		utf16 = peek2u({target, unit_count})
		free(target)
	end if
	free(source)
	return utf16
end function

-- Wandelt UTF-16-Werte in Bytes der angegebenen Codepage um.
-- Ergebnis: {bytes, is_lossless}. is_lossless ist 0, wenn Zeichen fehlen.
public function utf16_to_bytes(sequence utf16, integer code_page)
	if length(utf16) = 0 then
		return {"", 1}
	end if

	integer flags = 0
	atom used_default_character = NULL
	if code_page != CODE_PAGE_UTF8 then
		flags = WC_NO_BEST_FIT_CHARS
		used_default_character = allocate_data(4)
		poke4(used_default_character, 0)
	end if

	atom source = allocate_data(length(utf16) * 2)
	poke2(source, utf16)
	integer byte_count = c_func(xWideCharToMultiByte,
		{code_page, flags, source, length(utf16), NULL, 0, NULL, NULL})
	atom target = allocate_data(byte_count + 1)
	c_func(xWideCharToMultiByte,
		{code_page, flags, source, length(utf16), target, byte_count, NULL, used_default_character})
	sequence bytes = peek({target, byte_count})
	free(target)
	free(source)

	integer is_lossless = 1
	if used_default_character != NULL then
		is_lossless = (peek4u(used_default_character) = 0)
		free(used_default_character)
	end if
	return {bytes, is_lossless}
end function

-- Euphorias open() und dir() erwarten Dateinamen in ANSI, nicht in UTF-8.
public function utf8_to_ansi(sequence text)
	sequence result = utf16_to_bytes(bytes_to_utf16(text, CODE_PAGE_UTF8), CODE_PAGE_ANSI)
	return result[1]
end function

public function ansi_to_utf8(sequence text)
	sequence result = utf16_to_bytes(bytes_to_utf16(text, CODE_PAGE_ANSI), CODE_PAGE_UTF8)
	return result[1]
end function

-- Legt einen UTF-8-Text als nullterminierten UTF-16-Text im Speicher ab.
-- Der Aufrufer muss den Speicher mit free() freigeben.
public function allocate_wide_text(sequence text)
	return allocate_wstring(bytes_to_utf16(text, CODE_PAGE_UTF8))
end function

public function peek_wide_text(atom address)
	sequence result = utf16_to_bytes(peek_wstring(address), CODE_PAGE_UTF8)
	return result[1]
end function

------------------------------------------------------------------------------
-- Nachrichten
------------------------------------------------------------------------------

public function send_message(atom window, atom message, atom wParam = 0, atom lParam = 0)
	return c_func(xSendMessage, {window, message, wParam, lParam})
end function

-- Wie send_message, aber lParam ist ein Text (wird als UTF-16 übergeben).
public procedure send_text_message(atom window, atom message, atom wParam, sequence text)
	atom wide_text = allocate_wide_text(text)
	c_func(xSendMessage, {window, message, wParam, wide_text})
	free(wide_text)
end procedure

public function default_window_procedure(atom window, atom message, atom wParam, atom lParam)
	return c_func(xDefWindowProc, {window, message, wParam, lParam})
end function

public procedure post_quit_message()
	c_func(xPostQuitMessage, {0})
end procedure

-- Nummer einer Nachricht, die Windows unter einem Namen verwaltet.
public function register_window_message(sequence message_name)
	atom wide_name = allocate_wide_text(message_name)
	atom message = c_func(xRegisterWindowMessage, {wide_name})
	free(wide_name)
	return message
end function

-- Eigene Fenster neben dem Hauptfenster, z.B. "Suchen".
sequence open_dialogs = {}

public procedure add_open_dialog(atom dialog)
	open_dialogs = append(open_dialogs, dialog)
end procedure

public procedure remove_open_dialog(atom dialog)
	integer index = find(dialog, open_dialogs)
	if index > 0 then
		open_dialogs = remove(open_dialogs, index)
	end if
end procedure

-- Tasten wie Tab, Eingabe und Esc gehören dem Dialog, wenn er aktiv ist.
function is_handled_by_dialog(atom message)
	for index = 1 to length(open_dialogs) do
		if c_func(xIsDialogMessage, {open_dialogs[index], message}) then
			-- Der Dialog kann jetzt geschlossen sein, deshalb sofort zurück.
			return 1
		end if
	end for
	return 0
end function

-- Verarbeitet Nachrichten, bis das Programm beendet wird.
public procedure run_message_loop(atom window, atom accelerator_table)
	atom message = allocate_data(SIZE_OF_MSG)
	while c_func(xGetMessage, {message, NULL, 0, 0}) > 0 do
		if not is_handled_by_dialog(message)
		and not c_func(xTranslateAccelerator, {window, accelerator_table, message}) then
			c_func(xTranslateMessage, {message})
			c_func(xDispatchMessage, {message})
		end if
	end while
	free(message)
end procedure

------------------------------------------------------------------------------
-- Fenster
------------------------------------------------------------------------------

public procedure initialize_windows_ui()
	c_func(xSetProcessDPIAware, {})
	atom settings = allocate_data(8)
	poke4(settings, {8, TAB_AND_BAR_CLASSES})
	c_func(xInitCommonControlsEx, {settings})
	free(settings)
end procedure

-- Symbol aller Fenster, das ab jetzt registrierte Fensterklassen benutzen.
atom large_icon = c_func(xLoadIcon, {NULL, IDI_APPLICATION})
atom small_icon = large_icon

-- Sucht das Symbol zuerst als Ressource in der laufenden .exe, dann als Datei.
-- Ergebnis: Handle, oder NULL wenn es beides nicht gibt.
function load_icon(sequence resource_name, sequence icon_path, integer size)
	atom wide_name = allocate_wide_text(resource_name)
	atom icon = c_func(xLoadImage, {PROGRAM_INSTANCE, wide_name, IMAGE_ICON, size, size, 0})
	free(wide_name)
	if icon = NULL then
		atom wide_path = allocate_wide_text(icon_path)
		icon = c_func(xLoadImage, {NULL, wide_path, IMAGE_ICON, size, size, LOAD_FROM_FILE})
		free(wide_path)
	end if
	return icon
end function

-- Muss vor register_window_class() aufgerufen werden.
-- Ohne Ressource und Datei bleibt es beim Standardsymbol von Windows.
public procedure use_program_icon(sequence resource_name, sequence icon_path)
	atom new_large_icon = load_icon(resource_name, icon_path, c_func(xGetSystemMetrics, {SM_CXICON}))
	atom new_small_icon = load_icon(resource_name, icon_path, c_func(xGetSystemMetrics, {SM_CXSMICON}))
	if new_large_icon != NULL and new_small_icon != NULL then
		large_icon = new_large_icon
		small_icon = new_small_icon
	end if
end procedure

public procedure register_window_class(sequence class_name, atom window_procedure)
	atom window_class = allocate_data(SIZE_OF_WNDCLASSEX)
	mem_set(window_class, 0, SIZE_OF_WNDCLASSEX)
	poke4(window_class, SIZE_OF_WNDCLASSEX)
	poke_pointer(window_class + 8, window_procedure)
	poke_pointer(window_class + 24, PROGRAM_INSTANCE)
	poke_pointer(window_class + 32, large_icon)
	poke_pointer(window_class + 40, c_func(xLoadCursor, {NULL, IDC_ARROW}))
	poke_pointer(window_class + 48, COLOR_BUTTON_FACE + 1)
	atom wide_name = allocate_wide_text(class_name)
	poke_pointer(window_class + 64, wide_name)
	poke_pointer(window_class + 72, small_icon)
	if c_func(xRegisterClassEx, {window_class}) = 0 then
		crash(CRASH_NO_WINDOW_CLASS, {class_name})
	end if
	free(wide_name)
	free(window_class)
end procedure

function create_window(sequence class_name, sequence title, atom style, sequence position_and_size, atom parent, atom menu)
	atom wide_class = allocate_wide_text(class_name)
	atom wide_title = allocate_wide_text(title)
	atom window = c_func(xCreateWindowEx,
		{0, wide_class, wide_title, style} & position_and_size & {parent, menu, PROGRAM_INSTANCE, NULL})
	free(wide_title)
	free(wide_class)
	if window = NULL then
		crash(CRASH_NO_WINDOW, {class_name})
	end if
	return window
end function

public function create_top_level_window(sequence class_name, sequence title, atom menu)
	return create_window(class_name, title, or_bits(WS_OVERLAPPEDWINDOW, WS_CLIPCHILDREN),
		{CW_USEDEFAULT, CW_USEDEFAULT, CW_USEDEFAULT, CW_USEDEFAULT}, NULL, menu)
end function

-- Größe und Position werden später mit move_window() gesetzt.
public function create_child_window(sequence class_name, atom parent, atom extra_style = 0)
	atom style = or_all({WS_CHILD, WS_CLIPSIBLINGS, extra_style})
	return create_window(class_name, "", style, {0, 0, 0, 0}, parent, NULL)
end function

-- Dialogfenster mit der angegebenen Innengröße, mittig über dem Hauptfenster.
public function create_dialog_window(sequence class_name, sequence title, atom owner, integer width, integer height)
	atom dialog = create_window(class_name, title, or_bits(WS_DIALOG_FRAME, WS_CLIPCHILDREN),
		{0, 0, width, height}, owner, NULL)
	-- Rahmen und Titelzeile kommen zur Innengröße dazu.
	sequence inner_size = get_client_size(dialog)
	integer outer_width = 2 * width - inner_size[1]
	integer outer_height = 2 * height - inner_size[2]

	sequence owner_edges = get_window_edges(owner)
	integer x = floor((owner_edges[1] + owner_edges[3] - outer_width) / 2)
	integer y = floor((owner_edges[2] + owner_edges[4] - outer_height) / 2)
	if x < 0 then
		x = 0
	end if
	if y < 0 then
		y = 0
	end if
	move_window(dialog, x, y, outer_width, outer_height)
	return dialog
end function

-- Bedienelement in einem Dialog, z.B. "BUTTON", "STATIC" oder "LISTBOX".
-- position_and_size gilt für 96 dpi und wird an den Bildschirm angepasst.
public function create_control(atom dialog, sequence class_name, sequence text, integer control_number, atom style, sequence position_and_size)
	atom control = create_window(class_name, text, or_all({WS_CHILD, WS_VISIBLE, style}),
		scale_to_screen(position_and_size), dialog, control_number)
	send_message(control, WM_SETFONT, get_system_font(), 0)
	return control
end function

public procedure destroy_window(atom window)
	c_func(xDestroyWindow, {window})
end procedure

public procedure show_window(atom window, integer show_command)
	c_func(xShowWindow, {window, show_command})
end procedure

public procedure move_window(atom window, integer x, integer y, integer width, integer height)
	c_func(xMoveWindow, {window, x, y, width, height, 1})
end procedure

-- Ergebnis: {SW_..., links, oben, rechts, unten}
-- Die Position gilt für das nicht maximierte Fenster.
public function get_window_placement(atom window)
	atom placement = allocate_data(SIZE_OF_WINDOWPLACEMENT)
	mem_set(placement, 0, SIZE_OF_WINDOWPLACEMENT)
	poke4(placement, SIZE_OF_WINDOWPLACEMENT)
	c_func(xGetWindowPlacement, {window, placement})
	integer show_command = peek4u(placement + OFFSET_SHOW_COMMAND)
	if show_command != SW_SHOWMAXIMIZED then
		show_command = SW_SHOWNORMAL   -- nicht minimiert starten
	end if
	sequence position = peek4s({placement + OFFSET_NORMAL_POSITION, 4})
	free(placement)
	return show_command & position
end function

-- Zeigt das Fenster an der Position aus get_window_placement(). Windows sorgt
-- dafür, dass es sichtbar bleibt, wenn ein Bildschirm inzwischen fehlt.
public procedure set_window_placement(atom window, sequence window_placement)
	atom placement = allocate_data(SIZE_OF_WINDOWPLACEMENT)
	mem_set(placement, 0, SIZE_OF_WINDOWPLACEMENT)
	poke4(placement, SIZE_OF_WINDOWPLACEMENT)
	poke4(placement + OFFSET_SHOW_COMMAND, window_placement[1])
	poke4(placement + OFFSET_NORMAL_POSITION, window_placement[2..5])
	c_func(xSetWindowPlacement, {window, placement})
	free(placement)
end procedure

-- Ergebnis: {links, oben, rechts, unten} auf dem Bildschirm.
function get_window_edges(atom window)
	atom rectangle = allocate_data(SIZE_OF_RECT)
	c_func(xGetWindowRect, {window, rectangle})
	sequence edges = peek4s({rectangle, 4})
	free(rectangle)
	return edges
end function

-- Schiebt einen Dialog an den rechten Rand, damit er weniger Text verdeckt.
public procedure move_dialog_to_right_edge(atom dialog, atom owner)
	sequence dialog_edges = get_window_edges(dialog)
	sequence owner_edges = get_window_edges(owner)
	integer width = dialog_edges[3] - dialog_edges[1]
	integer height = dialog_edges[4] - dialog_edges[2]
	integer x = owner_edges[3] - width - DIALOG_EDGE_DISTANCE
	if x > owner_edges[1] then
		move_window(dialog, x, dialog_edges[2], width, height)
	end if
end procedure

public procedure set_window_text(atom window, sequence text)
	atom wide_text = allocate_wide_text(text)
	c_func(xSetWindowText, {window, wide_text})
	free(wide_text)
end procedure

public function get_window_text(atom window)
	integer character_count = send_message(window, WM_GETTEXTLENGTH) + 1   -- mit Null am Ende
	atom buffer = allocate_data(character_count * 2)
	send_message(window, WM_GETTEXT, character_count, buffer)
	sequence text = peek_wide_text(buffer)
	free(buffer)
	return text
end function

public procedure set_focus(atom window)
	c_func(xSetFocus, {window})
end procedure

public procedure bring_to_front(atom window)
	c_func(xSetForegroundWindow, {window})
end procedure

-- Solange ein Meldungsfenster oder Dateidialog offen ist, ist das Hauptfenster gesperrt.
public function is_window_enabled(atom window)
	return c_func(xIsWindowEnabled, {window})
end function

public procedure play_warning_sound()
	c_func(xMessageBeep, {MB_ICONWARNING})
end procedure

-- Das Fenster bekommt ab jetzt regelmäßig die Nachricht WM_TIMER.
public procedure start_timer(atom window, integer timer_number, integer milliseconds)
	c_func(xSetTimer, {window, timer_number, milliseconds, NULL})
end procedure

public procedure stop_timer(atom window, integer timer_number)
	c_func(xKillTimer, {window, timer_number})
end procedure

-- Ergebnis: {Breite, Höhe} der Innenfläche.
public function get_client_size(atom window)
	atom rectangle = allocate_data(SIZE_OF_RECT)
	c_func(xGetClientRect, {window, rectangle})
	sequence size = peek4s({rectangle + 8, 2})
	free(rectangle)
	return size
end function

public procedure enable_window(atom window, integer is_enabled)
	c_func(xEnableWindow, {window, is_enabled})
end procedure

public procedure redraw_window(atom window)
	c_func(xInvalidateRect, {window, NULL, 1})
end procedure

-- Rechnet eine Position im Fenster in eine Position auf dem Bildschirm um.
public function client_to_screen(atom window, integer x, integer y)
	atom point = allocate_data(8)
	poke4(point, {x, y})
	c_func(xClientToScreen, {window, point})
	sequence screen_position = peek4s({point, 2})
	free(point)
	return screen_position
end function

-- Umgekehrt: von der Position auf dem Bildschirm {x, y} zur Position im Fenster.
public function screen_to_client(atom window, sequence screen_position)
	atom point = allocate_data(8)
	poke4(point, screen_position)
	c_func(xScreenToClient, {window, point})
	sequence position = peek4s({point, 2})
	free(point)
	return position
end function

-- Ergebnis: {x, y} des Mauszeigers auf dem Bildschirm.
public function get_mouse_position()
	atom point = allocate_data(8)
	c_func(xGetCursorPos, {point})
	sequence position = peek4s({point, 2})
	free(point)
	return position
end function

-- Farben für den Text eines Bedienelements, in der Reihenfolge von Windows.
public procedure set_text_colors(atom device_context, atom text_color, atom background_color)
	c_func(xSetTextColor, {device_context, text_color})
	c_func(xSetBkColor, {device_context, background_color})
end procedure

-- Antwort auf WM_CTLCOLORSTATIC: füllt ein Bedienelement mit einer Farbe.
public function get_background_brush(atom device_context, atom windows_color)
	c_func(xSetDCBrushColor, {device_context, windows_color})
	return c_func(xGetStockObject, {DC_BRUSH})
end function

atom screen_dpi = 0

-- 96 bei normaler Darstellung, mehr bei vergrößerter (z.B. 144 bei 150 %).
public function get_screen_dpi()
	if screen_dpi = 0 then
		atom device_context = c_func(xGetDC, {NULL})
		screen_dpi = c_func(xGetDeviceCaps, {device_context, LOGPIXELSX})
		c_func(xReleaseDC, {NULL, device_context})
	end if
	return screen_dpi
end function

-- Passt Größen, die für 96 dpi gedacht sind, an den Bildschirm an.
public function scale_to_screen(object size)
	return floor(size * get_screen_dpi() / 96)
end function

atom system_font = NULL

-- Schrift, die Windows für Dialoge und Meldungen verwendet.
public function get_system_font()
	if system_font = NULL then
		atom metrics = allocate_data(SIZE_OF_NONCLIENTMETRICS)
		mem_set(metrics, 0, SIZE_OF_NONCLIENTMETRICS)
		poke4(metrics, SIZE_OF_NONCLIENTMETRICS)
		c_func(xSystemParametersInfo, {SPI_GETNONCLIENTMETRICS, SIZE_OF_NONCLIENTMETRICS, metrics, 0})
		system_font = c_func(xCreateFontIndirect, {metrics + OFFSET_OF_MESSAGE_FONT})
		free(metrics)
	end if
	return system_font
end function

-- Position des Schriftnamens in der Struktur LOGFONTW
public constant OFFSET_FACE_NAME = 28

-- Schriftgröße in Pixel, abhängig von der Bildschirmauflösung.
public function points_to_pixels(integer point_size)
	return floor(point_size * get_screen_dpi() / 72 + 0.5)
end function

-- Beschreibung einer Schrift (LOGFONTW). Der Aufrufer gibt sie mit free() frei.
public function allocate_font_description(sequence font_name, integer point_size)
	atom font_description = allocate_data(SIZE_OF_LOGFONT)
	mem_set(font_description, 0, SIZE_OF_LOGFONT)
	-- Eine negative Höhe bedeutet: Höhe der Buchstaben in Pixel.
	poke4(font_description, -points_to_pixels(point_size))
	sequence utf16_name = bytes_to_utf16(font_name, CODE_PAGE_UTF8)
	if length(utf16_name) <= MAX_FACE_NAME_CHARACTERS then
		poke2(font_description + OFFSET_FACE_NAME, utf16_name)
	end if
	return font_description
end function

-- Wird die Schrift nicht mehr gebraucht, muss sie mit delete_font() weg.
public function create_font(sequence font_name, integer point_size)
	atom font_description = allocate_font_description(font_name, point_size)
	atom font = c_func(xCreateFontIndirect, {font_description})
	free(font_description)
	return font
end function

public procedure delete_font(atom font)
	c_func(xDeleteObject, {font})
end procedure

-- Ergebnis: ANSWER_YES, ANSWER_NO oder ANSWER_CANCEL (je nach Knöpfen).
public function show_message_box(atom owner, sequence title, sequence text, atom buttons_and_icon)
	atom wide_title = allocate_wide_text(title)
	atom wide_text = allocate_wide_text(text)
	integer answer = c_func(xMessageBox, {owner, wide_text, wide_title, buttons_and_icon})
	free(wide_text)
	free(wide_title)
	return answer
end function

------------------------------------------------------------------------------
-- Menü und Tastenkürzel
------------------------------------------------------------------------------

public function create_menu_bar()
	return c_func(xCreateMenu, {})
end function

public function add_submenu(atom menu_bar, sequence text)
	atom submenu = c_func(xCreatePopupMenu, {})
	atom wide_text = allocate_wide_text(text)
	c_func(xAppendMenu, {menu_bar, MF_POPUP, submenu, wide_text})
	free(wide_text)
	return submenu
end function

public procedure add_menu_item(atom menu, integer command, sequence text, atom flags = MF_STRING)
	atom wide_text = allocate_wide_text(text)
	c_func(xAppendMenu, {menu, flags, command, wide_text})
	free(wide_text)
end procedure

-- Ein einzelnes & würde Windows als Alt-Taste deuten.
public function escape_ampersands(sequence text)
	sequence escaped_text = ""
	for position = 1 to length(text) do
		escaped_text &= text[position]
		if text[position] = '&' then
			escaped_text &= '&'
		end if
	end for
	return escaped_text
end function

public procedure add_menu_separator(atom menu)
	c_func(xAppendMenu, {menu, MF_SEPARATOR, 0, NULL})
end procedure

-- Zeigt ein Auswahlmenü. position: {x, y} auf dem Bildschirm.
-- checked_index: Dieser Text bekommt ein Häkchen, 0 = keiner.
-- Ergebnis: Nummer des gewählten Textes, oder 0 bei Abbruch.
public function ask_with_popup_menu(atom owner, sequence texts, sequence position, integer checked_index = 0)
	atom menu = c_func(xCreatePopupMenu, {})
	for index = 1 to length(texts) do
		if index = checked_index then
			add_menu_item(menu, index, texts[index], MF_CHECKED)
		else
			add_menu_item(menu, index, texts[index])
		end if
	end for
	integer choice = c_func(xTrackPopupMenu, {menu, TPM_RETURN_CHOICE, position[1], position[2], 0, owner, NULL})
	c_func(xDestroyMenu, {menu})
	return choice
end function

-- shortcuts: Liste aus {Zusatztasten, Taste, Befehl}
public function create_accelerator_table(sequence shortcuts)
	atom table = allocate_data(length(shortcuts) * SIZE_OF_ACCELERATOR)
	atom entry_address = table
	for index = 1 to length(shortcuts) do
		integer modifiers = shortcuts[index][1]
		poke2(entry_address, {or_bits(modifiers, ACCELERATOR_IS_VIRTUAL_KEY), shortcuts[index][2], shortcuts[index][3]})
		entry_address += SIZE_OF_ACCELERATOR
	end for
	atom accelerator_table = c_func(xCreateAcceleratorTable, {table, length(shortcuts)})
	free(table)
	return accelerator_table
end function

------------------------------------------------------------------------------
-- Dateinamen
------------------------------------------------------------------------------

public function get_full_path(sequence path)
	atom wide_path = allocate_wide_text(path)
	atom buffer = allocate_data(MAX_PATH_CHARACTERS * 2)
	integer character_count = c_func(xGetFullPathName, {wide_path, MAX_PATH_CHARACTERS, buffer, NULL})
	sequence full_path = path
	if character_count > 0 and character_count < MAX_PATH_CHARACTERS then
		full_path = peek_wide_text(buffer)
	end if
	free(buffer)
	free(wide_path)
	return full_path
end function

-- Ordner einer Datei, ohne \ am Ende. "" wenn der Pfad keinen Ordner enthält.
-- (Euphorias dirname() lässt den Laufwerksbuchstaben weg.)
public function get_folder(sequence path)
	for position = length(path) to 1 by -1 do
		if path[position] = '\\' or path[position] = '/' then
			return path[1..position-1]
		end if
	end for
	return ""
end function

-- Der Ordner, in dem die IDE liegt (euphoria_ide.exw oder die .exe).
public function get_program_folder()
	sequence arguments = command_line()
	return get_folder(get_full_path(ansi_to_utf8(arguments[2])))
end function

-- Windows unterscheidet bei Dateinamen nicht zwischen Groß und Klein.
public function is_same_path(sequence first_path, sequence second_path)
	atom first_wide = allocate_wide_text(first_path)
	atom second_wide = allocate_wide_text(second_path)
	integer is_same = (c_func(xCompareIgnoreCase, {first_wide, second_wide}) = 0)
	free(second_wide)
	free(first_wide)
	return is_same
end function

------------------------------------------------------------------------------
-- Browser
------------------------------------------------------------------------------

-- Ergebnis: Programmdatei des Standardbrowsers, oder "" wenn keine bekannt ist.
function find_default_browser()
	atom protocol = allocate_wide_text("https")
	atom action = allocate_wide_text("open")
	atom path_buffer = allocate_data(MAX_PATH_CHARACTERS * 2)
	atom character_count = allocate_data(4)
	poke4(character_count, MAX_PATH_CHARACTERS)
	sequence browser_path = ""
	if c_func(xAssocQueryString, {0, ASSOCSTR_EXECUTABLE, protocol, action, path_buffer, character_count}) = 0 then
		browser_path = peek_wide_text(path_buffer)
	end if
	free(character_count)
	free(path_buffer)
	free(action)
	free(protocol)
	return browser_path
end function

-- parameters = "" bedeutet: Datei mit dem zugeordneten Programm öffnen.
function shell_open(sequence file, sequence parameters)
	atom wide_file = allocate_wide_text(file)
	atom wide_parameters = allocate_wide_text(parameters)
	atom result = c_func(xShellExecute, {NULL, NULL, wide_file, wide_parameters, NULL, SW_SHOWNORMAL})
	free(wide_parameters)
	free(wide_file)
	return result >= SHELL_EXECUTE_SUCCESS
end function

-- Wandelt einen Dateipfad in eine Browseradresse um, z.B. file:///C:/mein%20Ordner
function path_to_url(sequence path)
	sequence url = "file:///"
	for index = 1 to length(path) do
		integer character = path[index]
		if character = '\\' then
			url &= '/'
		elsif character <= ' ' or character > 126 or find(character, "%#?\"") then
			url &= sprintf("%%%02x", character)
		else
			url &= character
		end if
	end for
	return url
end function

-- address: Seite mit Sprungmarke, z.B. "std_io.html#_1468_printf".
-- Öffnet man die Datei nur mit ShellExecute, geht die Sprungmarke verloren.
-- Deshalb bekommt der Browser die vollständige Adresse direkt übergeben.
public function open_in_browser(sequence folder, sequence address)
	sequence browser_path = find_default_browser()
	if length(browser_path) > 0 then
		if shell_open(browser_path, '"' & path_to_url(folder) & '/' & address & '"') then
			return 1
		end if
	end if

	sequence page = address
	integer anchor = find('#', page)
	if anchor > 0 then
		page = page[1..anchor-1]
	end if
	return shell_open(folder & '\\' & page, "")
end function

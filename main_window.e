-- main_window.e
-- Hauptfenster: Menü, Tastenkürzel, Statuszeile und Verteilung der Befehle.

include std/dll.e
include std/machine.e
include std/filesys.e
include std/text.e
include windows_api.e
include document_tabs.e
include editor.e
include find_replace.e
include program_runner.e
include error_navigation.e
include settings_dialog.e
include parameter_dialog.e
include color_settings.e
include context_help.e
include code_completion.e
include missing_include.e
include declaration_navigation.e
include interpreter.e
include file_dialogs.e
include session.e
include routine_list.e
include manuals.e
include app_texts.e

constant WINDOW_CLASS_NAME = "EuphoriaIdeMainWindow"

-- Befehle aus Menü und Tastenkürzeln
enum
	COMMAND_NEW = 101,
	COMMAND_OPEN,
	COMMAND_SAVE,
	COMMAND_SAVE_AS,
	COMMAND_SAVE_ALL,
	COMMAND_CLOSE_TAB,
	COMMAND_EXIT,
	COMMAND_UNDO,
	COMMAND_REDO,
	COMMAND_CUT,
	COMMAND_COPY,
	COMMAND_PASTE,
	COMMAND_SELECT_ALL,
	COMMAND_SHOW_SUGGESTIONS,
	COMMAND_SHOW_PARAMETERS,
	COMMAND_ADD_INCLUDE,
	COMMAND_TOGGLE_COMMENT,
	COMMAND_FIND,
	COMMAND_FIND_NEXT,
	COMMAND_FIND_PREVIOUS,
	COMMAND_REPLACE,
	COMMAND_GO_TO_DECLARATION,
	COMMAND_GO_BACK,
	COMMAND_RUN,
	COMMAND_RUN_WITH_PARAMETERS,
	COMMAND_STOP,
	COMMAND_CHECK_SYNTAX,
	COMMAND_GO_TO_ERROR,
	COMMAND_OPEN_CONSOLE,
	COMMAND_COLORS_AND_FONT,
	COMMAND_CHOOSE_INTERPRETER,
	COMMAND_HELP_FOR_WORD,
	COMMAND_HELP_CONTENTS,
	COMMAND_CHOOSE_MANUAL,
	COMMAND_NEXT_TAB,
	COMMAND_PREVIOUS_TAB,
	COMMAND_TOGGLE_ROUTINE_LIST,
	COMMAND_SORT_ROUTINE_LIST

constant KEYBOARD_SHORTCUTS = {
	{KEY_CTRL,             'N',    COMMAND_NEW},
	{KEY_CTRL,             'O',    COMMAND_OPEN},
	{KEY_CTRL,             'S',    COMMAND_SAVE},
	{KEY_CTRL + KEY_SHIFT, 'S',    COMMAND_SAVE_AS},
	{KEY_CTRL + KEY_ALT,   'S',    COMMAND_SAVE_ALL},
	{KEY_CTRL,             'W',    COMMAND_CLOSE_TAB},
	{KEY_CTRL,             VK_F4,  COMMAND_CLOSE_TAB},
	{KEY_CTRL,             VK_SPACE, COMMAND_SHOW_SUGGESTIONS},
	{KEY_CTRL + KEY_SHIFT, VK_SPACE, COMMAND_SHOW_PARAMETERS},
	{KEY_CTRL,             'I',    COMMAND_ADD_INCLUDE},
	{KEY_CTRL,             'K',    COMMAND_TOGGLE_COMMENT},
	{0,                    VK_F1,  COMMAND_HELP_FOR_WORD},
	{KEY_CTRL,             'F',    COMMAND_FIND},
	{0,                    VK_F3,  COMMAND_FIND_NEXT},
	{KEY_SHIFT,            VK_F3,  COMMAND_FIND_PREVIOUS},
	{KEY_CTRL,             'H',    COMMAND_REPLACE},
	{0,                    VK_F12, COMMAND_GO_TO_DECLARATION},
	{KEY_CTRL,             VK_F12, COMMAND_GO_BACK},
	{0,                    VK_F5,  COMMAND_RUN},
	{KEY_CTRL,             VK_F5,  COMMAND_RUN_WITH_PARAMETERS},
	{KEY_SHIFT,            VK_F5,  COMMAND_STOP},
	{0,                    VK_F7,  COMMAND_CHECK_SYNTAX},
	{0,                    VK_F8,  COMMAND_TOGGLE_ROUTINE_LIST},
	{KEY_SHIFT,            VK_F8,  COMMAND_SORT_ROUTINE_LIST},
	{0,                    VK_F4,  COMMAND_GO_TO_ERROR},
	{0,                    VK_F9,  COMMAND_OPEN_CONSOLE},
	{KEY_CTRL,             VK_TAB, COMMAND_NEXT_TAB},
	{KEY_CTRL + KEY_SHIFT, VK_TAB, COMMAND_PREVIOUS_TAB}
	-- Strg+Z, Y, X, C, V und A behandelt Scintilla selbst.
}

constant
	SB_SETPARTS = #0404,
	SB_SETTEXT = #040B,
	STATUS_PART_CURSOR = 0,
	STATUS_PART_ENCODING = 1,
	STATUS_PART_MESSAGE = 2,
	STATUS_PART_WIDTHS = {220, 330, 0},   -- rechte Kanten; der letzte Teil geht bis zum Rand

	PROGRAM_TIMER = 1,
	PROGRAM_TIMER_MILLISECONDS = 200,

	-- Die Routinenliste folgt dem Text erst nach einer kurzen Tipppause.
	ROUTINE_LIST_TIMER = 2,
	ROUTINE_LIST_TIMER_MILLISECONDS = 250

atom main_window = NULL
atom status_bar = NULL
sequence shown_typing_hint = ""
sequence last_program_path = ""   -- das zuletzt gestartete Programm

------------------------------------------------------------------------------
-- Anzeige aktualisieren
------------------------------------------------------------------------------

procedure update_status_bar()
	atom editor = get_active_editor()
	if editor != NULL then
		sequence cursor_location = get_cursor_location(editor)
		send_text_message(status_bar, SB_SETTEXT, STATUS_PART_CURSOR, sprintf(STATUS_CURSOR, cursor_location))
		send_text_message(status_bar, SB_SETTEXT, STATUS_PART_ENCODING, get_active_encoding_name())
		start_timer(main_window, ROUTINE_LIST_TIMER, ROUTINE_LIST_TIMER_MILLISECONDS)
	end if
end procedure

procedure show_status_message(sequence text)
	send_text_message(status_bar, SB_SETTEXT, STATUS_PART_MESSAGE, text)
end procedure

-- Hinweis beim Tippen. Andere Meldungen bleiben stehen, bis es etwas Neues gibt.
procedure show_typing_hint(sequence hint)
	if not equal(hint, shown_typing_hint) then
		shown_typing_hint = hint
		show_status_message(hint)
	end if
end procedure

procedure update_window_title()
	set_window_text(main_window, get_active_display_name() & " - " & APP_NAME)
end procedure

procedure resize_child_windows()
	sequence window_size = get_client_size(main_window)
	send_message(status_bar, WM_SIZE)   -- die Statuszeile ordnet sich selbst an
	sequence status_bar_size = get_client_size(status_bar)
	integer height = window_size[2] - status_bar_size[2]
	integer list_width = place_routine_list(window_size[1], height)
	resize_document_area(list_width, window_size[1] - list_width, height)
end procedure

procedure use_new_settings()
	apply_settings_to_all_documents()
	use_editor_font_in_routine_list()
	resize_child_windows()   -- die Breite der Liste hängt von der Schrift ab
	if not save_settings() then
		show_message_box(main_window, APP_NAME, sprintf(ERROR_CANNOT_SAVE, {get_settings_path()}),
			or_bits(MB_OK, MB_ICONERROR))
	end if
end procedure

------------------------------------------------------------------------------
-- Interpreter und Sitzung
------------------------------------------------------------------------------

procedure store_session()
	sequence session = {
		get_chosen_interpreter(),
		get_window_placement(main_window),
		get_open_files(),
		get_active_path(),
		is_routine_list_visible(),
		get_chosen_manual(),
		get_program_parameters()
	}
	if not save_session(session) then
		show_message_box(main_window, APP_NAME, sprintf(ERROR_CANNOT_SAVE, {get_session_path()}),
			or_bits(MB_OK, MB_ICONERROR))
	end if
end procedure

procedure ask_for_interpreter()
	sequence interpreter_path = ask_interpreter(main_window, get_interpreter())
	if length(interpreter_path) = 0 then
		return
	end if

	if choose_interpreter(interpreter_path) then
		store_session()
		show_status_message(sprintf(STATUS_INTERPRETER, {get_interpreter()}))
	else
		show_message_box(main_window, APP_NAME, sprintf(ERROR_NOT_A_PROGRAM, {interpreter_path}),
			or_bits(MB_OK, MB_ICONERROR))
	end if
end procedure

-- Zeigt alle gefundenen Handbücher in einem Auswahlmenü.
procedure ask_for_manual()
	sequence manuals = find_manuals()
	sequence texts = {TEXT_AUTOMATIC_MANUAL}
	for index = 1 to length(manuals) do
		texts = append(texts, escape_ampersands(manuals[index]))
	end for

	-- Ohne Auswahl ist find() = 0, das Häkchen steht dann bei "Automatisch".
	integer checked_index = find(get_chosen_manual(), manuals) + 1
	integer choice = ask_with_popup_menu(main_window, texts, get_mouse_position(), checked_index)
	if choice = 0 then
		return
	elsif choice = 1 then
		choose_manual("")
	else
		choose_manual(manuals[choice - 1])
	end if
	store_session()
	show_status_message(sprintf(STATUS_MANUAL, {get_manual_folder()}))
end procedure

-- Ergebnis: 1 wenn ein Interpreter bekannt ist. Sonst darf der Benutzer ihn auswählen.
function ensure_interpreter()
	if length(get_interpreter()) = 0 then
		integer answer = show_message_box(main_window, APP_NAME, ASK_CHOOSE_INTERPRETER,
			or_bits(MB_YESNO, MB_ICONWARNING))
		if answer = ANSWER_YES then
			ask_for_interpreter()
		end if
	end if
	return length(get_interpreter()) > 0
end function

-- Fragt nach ungespeicherten Änderungen und merkt sich die Sitzung.
-- Ergebnis: 0 wenn der Benutzer weiterarbeiten möchte.
function prepare_exit()
	if not confirm_close_all() then
		return 0
	end if
	store_session()
	return 1
end function

------------------------------------------------------------------------------
-- Programme starten
------------------------------------------------------------------------------

-- Include-Dateien kann man nicht allein starten. Ist eine davon aktiv,
-- startet F5 das zuletzt gestartete Programm noch einmal.
function choose_program_to_run()
	sequence active_path = get_active_path()
	sequence extension = fileext(active_path)
	integer is_include_file = is_same_path(extension, "e") or is_same_path(extension, "ew")
	if is_include_file and length(last_program_path) > 0 then
		return last_program_path
	end if
	last_program_path = active_path
	return active_path
end function

-- mode: RUN_PROGRAM oder CHECK_SYNTAX
procedure start_active_program(integer mode, sequence parameters = "")
	if not ensure_interpreter() then
		return
	end if
	if is_program_running() then
		integer answer = show_message_box(main_window, APP_NAME, ASK_STOP_RUNNING_PROGRAM,
			or_bits(MB_YESNO, MB_ICONWARNING))
		if answer != ANSWER_YES then
			return
		end if
		stop_program()
	end if
	if not save_documents_before_run() then
		return
	end if

	sequence program_path = get_active_path()
	sequence status_text = STATUS_CHECKING
	if mode = RUN_PROGRAM then
		program_path = choose_program_to_run()
		status_text = STATUS_RUNNING
	end if

	forget_error()
	if start_program(program_path, mode, parameters) then
		show_status_message(sprintf(status_text, {trim(filename(program_path) & ' ' & parameters)}))
		start_timer(main_window, PROGRAM_TIMER, PROGRAM_TIMER_MILLISECONDS)
	else
		show_message_box(main_window, APP_NAME, sprintf(ERROR_CANNOT_START, {program_path}),
			or_bits(MB_OK, MB_ICONERROR))
	end if
end procedure

procedure stop_running_program()
	if is_program_running() then
		stop_program()
		stop_timer(main_window, PROGRAM_TIMER)
		show_status_message(STATUS_PROGRAM_STOPPED)
	else
		show_status_message(STATUS_NO_PROGRAM)
	end if
end procedure

-- Wird vom Timer aufgerufen, solange ein Programm läuft.
procedure watch_running_program()
	-- Nicht dazwischenfunken, während der Benutzer eine Frage beantwortet.
	if not is_window_enabled(main_window) then
		return
	end if

	integer result = check_program_result()
	if result = RESULT_NOT_FINISHED then
		return
	end if
	stop_timer(main_window, PROGRAM_TIMER)

	if result = RESULT_ERROR then
		show_status_message(go_to_first_error(get_working_folder()))
		update_window_title()
		update_status_bar()
		bring_to_front(main_window)
	elsif result = RESULT_FAILED then
		show_status_message(STATUS_PROGRAM_FAILED)
	elsif get_running_mode() = CHECK_SYNTAX then
		show_status_message(STATUS_SYNTAX_OK)
	else
		show_status_message(STATUS_PROGRAM_FINISHED)
	end if
end procedure

-- F4: die nächste Stelle des aktuellen Fehlers. Ohne aktuellen Fehler wird
-- ex.err aus dem Ordner der aktiven Datei gelesen.
procedure go_to_error()
	if has_error() then
		show_status_message(go_to_next_error_location())
	else
		sequence active_folder = get_folder(get_active_path())
		show_status_message(go_to_first_error(active_folder))
	end if
end procedure

-- F9: eine Eingabeaufforderung im Ordner der aktiven Datei.
procedure open_console_in_file_folder()
	sequence active_path = get_active_path()
	if length(active_path) = 0 then
		show_status_message(STATUS_NO_FOLDER)
		return
	end if

	sequence folder = get_folder(active_path)
	if not open_console(folder) then
		show_message_box(main_window, APP_NAME, sprintf(ERROR_CANNOT_OPEN_CONSOLE, {folder}),
			or_bits(MB_OK, MB_ICONERROR))
	end if
end procedure

------------------------------------------------------------------------------
-- Nachrichten verarbeiten
------------------------------------------------------------------------------

procedure execute_command(integer command)
	atom editor = get_active_editor()

	switch command do
		case COMMAND_NEW then
			new_document()
		case COMMAND_OPEN then
			ask_and_open_documents()
		case COMMAND_SAVE then
			save_active_document()
		case COMMAND_SAVE_AS then
			save_active_document_as()
		case COMMAND_SAVE_ALL then
			save_all_documents()
		case COMMAND_CLOSE_TAB then
			close_active_document()
		case COMMAND_EXIT then
			send_message(main_window, WM_CLOSE)
			return   -- das Fenster kann jetzt geschlossen sein

		case COMMAND_UNDO then
			undo(editor)
		case COMMAND_REDO then
			redo(editor)
		case COMMAND_CUT then
			cut_selection(editor)
		case COMMAND_COPY then
			copy_selection(editor)
		case COMMAND_PASTE then
			paste_clipboard(editor)
		case COMMAND_SELECT_ALL then
			select_all(editor)

		case COMMAND_SHOW_SUGGESTIONS then
			request_suggestions(editor)
		case COMMAND_SHOW_PARAMETERS then
			update_call_tip(editor)
		case COMMAND_TOGGLE_COMMENT then
			toggle_selected_comments(editor)
		case COMMAND_ADD_INCLUDE then
			show_status_message(add_missing_include(main_window, editor))
			refresh_call_tip(editor)

		case COMMAND_FIND then
			open_find_dialog(main_window, editor)
		case COMMAND_FIND_NEXT then
			show_status_message(find_again(main_window, editor, 0))
		case COMMAND_FIND_PREVIOUS then
			show_status_message(find_again(main_window, editor, 1))
		case COMMAND_REPLACE then
			open_replace_dialog(main_window, editor)
		case COMMAND_GO_TO_DECLARATION then
			show_status_message(go_to_declaration(editor))
		case COMMAND_GO_BACK then
			show_status_message(go_back())

		case COMMAND_RUN then
			start_active_program(RUN_PROGRAM)
		case COMMAND_RUN_WITH_PARAMETERS then
			open_parameter_dialog(main_window)
		case COMMAND_STOP then
			stop_running_program()
		case COMMAND_CHECK_SYNTAX then
			start_active_program(CHECK_SYNTAX)
		case COMMAND_GO_TO_ERROR then
			go_to_error()
		case COMMAND_OPEN_CONSOLE then
			open_console_in_file_folder()

		case COMMAND_COLORS_AND_FONT then
			open_settings_dialog(main_window)
		case COMMAND_CHOOSE_INTERPRETER then
			ask_for_interpreter()

		case COMMAND_HELP_FOR_WORD then
			show_status_message(show_help_for_word(main_window, get_word_at_cursor(editor),
				get_screen_position_below_cursor(editor)))
		case COMMAND_HELP_CONTENTS then
			show_status_message(show_help_contents())
		case COMMAND_CHOOSE_MANUAL then
			ask_for_manual()

		case COMMAND_NEXT_TAB then
			activate_neighbor_tab(1)
		case COMMAND_TOGGLE_ROUTINE_LIST then
			toggle_routine_list()
			resize_child_windows()
		case COMMAND_SORT_ROUTINE_LIST then
			if not is_routine_list_visible() then
				toggle_routine_list()
				resize_child_windows()
			end if
			sort_routine_list()
		case COMMAND_PREVIOUS_TAB then
			activate_neighbor_tab(-1)
	end switch

	update_window_title()
	update_status_bar()
end procedure

-- Kontextmenü der Tabs: {Text, Befehl}
constant TAB_MENU = {
	{MENU_SAVE,    COMMAND_SAVE},
	{MENU_SAVE_AS, COMMAND_SAVE_AS},
	{MENU_CLOSE,   COMMAND_CLOSE_TAB},
	{MENU_OPEN_CONSOLE, COMMAND_OPEN_CONSOLE}
}

-- Der angeklickte Tab wird zuerst aktiviert, danach gelten die normalen Befehle.
procedure show_tab_menu()
	sequence mouse_position = get_mouse_position()
	if not activate_tab_at(mouse_position) then
		return
	end if
	update_window_title()
	update_status_bar()

	sequence texts = {}
	for index = 1 to length(TAB_MENU) do
		texts = append(texts, TAB_MENU[index][1])
	end for
	integer choice = ask_with_popup_menu(main_window, texts, mouse_position)
	if choice > 0 then
		execute_command(TAB_MENU[choice][2])
	end if
end procedure

-- notification zeigt auf eine NMHDR-Struktur: Absender (0), Kennung (8), Code (16)
procedure handle_notification(atom notification)
	atom sender = peek_pointer(notification)
	integer notification_code = peek4s(notification + 16)

	switch notification_code do
		case NOTIFY_TAB_SELECTED then
			activate_clicked_tab()
			update_window_title()
			update_status_bar()

		case NOTIFY_RIGHT_CLICK then
			show_tab_menu()

		case NOTIFY_STYLE_NEEDED then
			handle_editor_notification(sender, notification_code, notification)

		case NOTIFY_CHARACTER_ADDED then
			handle_editor_notification(sender, notification_code, notification)
			if sender = get_active_editor() and is_active_document_euphoria() then
				show_typing_hint(handle_typed_character(sender, get_typed_character(notification)))
			end if

		case NOTIFY_SUGGESTION_ACCEPTED then
			handle_suggestion_accepted(sender, get_accepted_text(notification))

		case NOTIFY_OFFER_ACCEPTED then
			handle_offer_accepted(sender)

		case NOTIFY_SAVE_POINT_REACHED then
			update_tab_text_of_editor(sender)

		case NOTIFY_SAVE_POINT_LEFT then
			-- Die erste Änderung nach dem Speichern: Der Fehler wird gerade behoben.
			clear_error(sender)
			update_tab_text_of_editor(sender)

		case NOTIFY_CURSOR_OR_VIEW_CHANGED then
			update_line_number_width(sender)
			highlight_brackets_at_cursor(sender)
			update_status_bar()
			if sender = get_active_editor() then
				handle_cursor_moved(sender)
			end if
	end switch
end procedure

function main_window_procedure(atom window, atom message, atom wParam, atom lParam)
	if message = FIND_DIALOG_MESSAGE then
		show_status_message(handle_find_dialog(get_active_editor(), lParam))
		return 0
	end if

	switch message do
		case PARAMETERS_ACCEPTED_MESSAGE then
			start_active_program(RUN_PROGRAM, get_program_parameters())
			return 0

		case SETTINGS_CHANGED_MESSAGE then
			use_new_settings()
			return 0

		case WM_TIMER then
			if wParam = PROGRAM_TIMER then
				watch_running_program()
			elsif wParam = ROUTINE_LIST_TIMER then
				stop_timer(main_window, ROUTINE_LIST_TIMER)
				update_routine_list()
			end if
			return 0

		case WM_CTLCOLORLISTBOX then
			if is_routine_list(lParam) then
				return get_routine_list_brush(wParam)
			end if

		case WM_SIZE then
			if status_bar != NULL then
				resize_child_windows()
			end if
			return 0

		case WM_SETFOCUS then
			if get_active_editor() != NULL then
				set_focus(get_active_editor())
			end if
			return 0

		case WM_COMMAND then
			-- lParam = 0: Der Befehl kommt aus Menü oder Tastenkürzel.
			if lParam = 0 then
				execute_command(and_bits(wParam, #FFFF))
			elsif is_routine_list(lParam) then
				handle_routine_list_event(floor(and_bits(wParam, #FFFF0000) / #10000))
			end if
			return 0

		case WM_NOTIFY then
			handle_notification(lParam)
			return 0

		case WM_QUERYENDSESSION then
			return prepare_exit()

		case WM_CLOSE then
			if prepare_exit() then
				destroy_window(window)
			end if
			return 0

		case WM_DESTROY then
			post_quit_message()
			return 0
	end switch

	return default_window_procedure(window, message, wParam, lParam)
end function

------------------------------------------------------------------------------
-- Fenster aufbauen
------------------------------------------------------------------------------

function create_main_menu()
	atom menu_bar = create_menu_bar()

	atom file_menu = add_submenu(menu_bar, MENU_FILE)
	add_menu_item(file_menu, COMMAND_NEW, MENU_NEW)
	add_menu_item(file_menu, COMMAND_OPEN, MENU_OPEN)
	add_menu_separator(file_menu)
	add_menu_item(file_menu, COMMAND_SAVE, MENU_SAVE)
	add_menu_item(file_menu, COMMAND_SAVE_AS, MENU_SAVE_AS)
	add_menu_item(file_menu, COMMAND_SAVE_ALL, MENU_SAVE_ALL)
	add_menu_separator(file_menu)
	add_menu_item(file_menu, COMMAND_CLOSE_TAB, MENU_CLOSE)
	add_menu_item(file_menu, COMMAND_EXIT, MENU_EXIT)

	atom edit_menu = add_submenu(menu_bar, MENU_EDIT)
	add_menu_item(edit_menu, COMMAND_UNDO, MENU_UNDO)
	add_menu_item(edit_menu, COMMAND_REDO, MENU_REDO)
	add_menu_separator(edit_menu)
	add_menu_item(edit_menu, COMMAND_CUT, MENU_CUT)
	add_menu_item(edit_menu, COMMAND_COPY, MENU_COPY)
	add_menu_item(edit_menu, COMMAND_PASTE, MENU_PASTE)
	add_menu_separator(edit_menu)
	add_menu_item(edit_menu, COMMAND_SELECT_ALL, MENU_SELECT_ALL)

	add_menu_separator(edit_menu)
	add_menu_item(edit_menu, COMMAND_SHOW_SUGGESTIONS, MENU_SHOW_SUGGESTIONS)
	add_menu_item(edit_menu, COMMAND_SHOW_PARAMETERS, MENU_SHOW_PARAMETERS)
	add_menu_item(edit_menu, COMMAND_ADD_INCLUDE, MENU_ADD_INCLUDE)
	add_menu_item(edit_menu, COMMAND_TOGGLE_COMMENT, MENU_TOGGLE_COMMENT)

	atom search_menu = add_submenu(menu_bar, MENU_SEARCH)
	add_menu_item(search_menu, COMMAND_FIND, MENU_FIND)
	add_menu_item(search_menu, COMMAND_FIND_NEXT, MENU_FIND_NEXT)
	add_menu_item(search_menu, COMMAND_FIND_PREVIOUS, MENU_FIND_PREVIOUS)
	add_menu_item(search_menu, COMMAND_REPLACE, MENU_REPLACE)
	add_menu_separator(search_menu)
	add_menu_item(search_menu, COMMAND_GO_TO_DECLARATION, MENU_GO_TO_DECLARATION)
	add_menu_item(search_menu, COMMAND_GO_BACK, MENU_GO_BACK)

	atom program_menu = add_submenu(menu_bar, MENU_PROGRAM)
	add_menu_item(program_menu, COMMAND_RUN, MENU_RUN)
	add_menu_item(program_menu, COMMAND_RUN_WITH_PARAMETERS, MENU_RUN_WITH_PARAMETERS)
	add_menu_item(program_menu, COMMAND_STOP, MENU_STOP)
	add_menu_separator(program_menu)
	add_menu_item(program_menu, COMMAND_CHECK_SYNTAX, MENU_CHECK_SYNTAX)
	add_menu_item(program_menu, COMMAND_GO_TO_ERROR, MENU_GO_TO_ERROR)
	add_menu_separator(program_menu)
	add_menu_item(program_menu, COMMAND_OPEN_CONSOLE, MENU_OPEN_CONSOLE)

	atom view_menu = add_submenu(menu_bar, MENU_VIEW)
	add_menu_item(view_menu, COMMAND_NEXT_TAB, MENU_NEXT_TAB)
	add_menu_item(view_menu, COMMAND_PREVIOUS_TAB, MENU_PREVIOUS_TAB)
	add_menu_separator(view_menu)
	add_menu_item(view_menu, COMMAND_TOGGLE_ROUTINE_LIST, MENU_TOGGLE_ROUTINE_LIST)
	add_menu_item(view_menu, COMMAND_SORT_ROUTINE_LIST, MENU_SORT_ROUTINE_LIST)

	atom settings_menu = add_submenu(menu_bar, MENU_SETTINGS)
	add_menu_item(settings_menu, COMMAND_COLORS_AND_FONT, MENU_COLORS_AND_FONT)
	add_menu_item(settings_menu, COMMAND_CHOOSE_INTERPRETER, MENU_CHOOSE_INTERPRETER)

	atom help_menu = add_submenu(menu_bar, MENU_HELP)
	add_menu_item(help_menu, COMMAND_HELP_FOR_WORD, MENU_HELP_FOR_WORD)
	add_menu_item(help_menu, COMMAND_HELP_CONTENTS, MENU_HELP_CONTENTS)
	add_menu_separator(help_menu)
	add_menu_item(help_menu, COMMAND_CHOOSE_MANUAL, MENU_CHOOSE_MANUAL)

	return menu_bar
end function

procedure create_status_bar(atom font)
	status_bar = create_child_window("msctls_statusbar32", main_window, WS_VISIBLE)
	send_message(status_bar, WM_SETFONT, font, 0)
	atom part_widths = allocate_data(4 * length(STATUS_PART_WIDTHS))
	sequence right_edges = scale_to_screen(STATUS_PART_WIDTHS)
	right_edges[$] = -1   -- bis zum Rand
	poke4(part_widths, right_edges)
	send_message(status_bar, SB_SETPARTS, length(STATUS_PART_WIDTHS), part_widths)
	free(part_widths)
end procedure

-- Zeigt das Hauptfenster und kehrt erst zurück, wenn es geschlossen wurde.
-- session: die letzte Sitzung, siehe session.e
public procedure run_main_window(sequence session, sequence files_to_open)
	register_window_class(WINDOW_CLASS_NAME, call_back(routine_id("main_window_procedure")))
	main_window = create_top_level_window(WINDOW_CLASS_NAME, APP_NAME, create_main_menu())

	create_tab_control(main_window, get_system_font())
	create_status_bar(get_system_font())
	create_routine_list(main_window, session[SESSION_ROUTINE_LIST])
	choose_interpreter(session[SESSION_INTERPRETER])   -- wirkungslos, wenn es ihn nicht mehr gibt
	choose_manual(session[SESSION_MANUAL])
	set_program_parameters(session[SESSION_PARAMETERS])
	new_document()
	resize_child_windows()
	if length(session[SESSION_WINDOW]) > 0 then
		set_window_placement(main_window, session[SESSION_WINDOW])
	else
		show_window(main_window, SW_SHOWNORMAL)
	end if

	restore_open_files(session[SESSION_FILES], session[SESSION_ACTIVE_FILE])
	for index = 1 to length(files_to_open) do
		open_document(files_to_open[index])
	end for
	update_window_title()
	update_status_bar()

	run_message_loop(main_window, create_accelerator_table(KEYBOARD_SHORTCUTS))
end procedure

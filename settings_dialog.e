-- settings_dialog.e
-- Fenster "Farben und Schrift" mit Vorschau.
-- Änderungen gelten zuerst nur für die Vorschau. Erst bei OK werden sie
-- übernommen; dann bekommt das Hauptfenster SETTINGS_CHANGED_MESSAGE.

include std/dll.e
include std/math.e
include windows_api.e
include color_settings.e
include color_font_dialogs.e
include editor.e
include app_texts.e

public constant SETTINGS_CHANGED_MESSAGE = WM_APP + 1

constant
	WINDOW_CLASS_NAME = "EuphoriaIdeSettingsDialog",
	DIALOG_WIDTH = 660,
	DIALOG_HEIGHT = 418,

	PREVIEW_TEXT =
		"-- " & SETTINGS_PREVIEW_COMMENT & "\n" &
		"include std/io.e\n" &
		"constant NAME = \"Euphoria\"\n" &
		"integer count = 10 + #FF\n" &
		"\n" &
		"for index = 1 to count do\n" &
		"\tprintf(1, \"%s\\n\", {NAME[1..3]})\n" &
		"end for\n",
	PREVIEW_SELECTED_WORD = "count",
	PREVIEW_ERROR_LINE = 7

-- Nummern der Bedienelemente
constant
	CONTROL_OK = 1,       -- 1 und 2 sind von Windows für Eingabe und Esc festgelegt
	CONTROL_CANCEL = 2,
	CONTROL_COLOR_LIST = 101,
	CONTROL_CHANGE_COLOR = 102,
	CONTROL_BOLD = 103,
	CONTROL_CHANGE_FONT = 104,
	CONTROL_LIGHT_COLORS = 105,
	CONTROL_DARK_COLORS = 106,
	CONTROL_LABEL = 107

atom owner_window = NULL
atom dialog = NULL
atom color_list = NULL
atom color_sample = NULL
atom bold_checkbox = NULL
atom font_label = NULL
atom preview = NULL
integer is_class_registered = 0
sequence edited_settings = {}   -- Kopie, die im Dialog bearbeitet wird

------------------------------------------------------------------------------
-- Anzeige
------------------------------------------------------------------------------

function get_selected_color_index()
	return send_message(color_list, LB_GETCURSEL) + 1
end function

procedure show_selected_color()
	integer color_index = get_selected_color_index()
	redraw_window(color_sample)
	enable_window(bold_checkbox, find(color_index, COLORS_WITH_BOLD) > 0)
	send_message(bold_checkbox, BM_SETCHECK, edited_settings[SETTING_BOLD_FLAGS][color_index])
end procedure

procedure show_edited_settings()
	set_window_text(font_label,
		sprintf(SETTINGS_FONT, {edited_settings[SETTING_FONT_NAME], edited_settings[SETTING_FONT_SIZE]}))
	apply_settings(preview, edited_settings)
	show_selected_color()
end procedure

------------------------------------------------------------------------------
-- Bedienung
------------------------------------------------------------------------------

procedure change_selected_color()
	integer color_index = get_selected_color_index()
	atom new_color = ask_color(dialog, edited_settings[SETTING_COLORS][color_index])
	if new_color >= 0 then
		edited_settings[SETTING_COLORS][color_index] = new_color
		show_edited_settings()
	end if
end procedure

procedure change_bold()
	integer color_index = get_selected_color_index()
	edited_settings[SETTING_BOLD_FLAGS][color_index] = send_message(bold_checkbox, BM_GETCHECK)
	show_edited_settings()
end procedure

procedure change_font()
	sequence new_font = ask_font(dialog, edited_settings[SETTING_FONT_NAME], edited_settings[SETTING_FONT_SIZE])
	if length(new_font) > 0 then
		edited_settings[SETTING_FONT_NAME] = new_font[1]
		edited_settings[SETTING_FONT_SIZE] = new_font[2]
		show_edited_settings()
	end if
end procedure

procedure change_all_colors(sequence colors)
	edited_settings[SETTING_COLORS] = colors
	show_edited_settings()
end procedure

procedure close_dialog()
	-- Zuerst das Hauptfenster freigeben, sonst holt Windows ein fremdes Fenster nach vorn.
	enable_window(owner_window, 1)
	remove_open_dialog(dialog)
	destroy_window(dialog)
	dialog = NULL
	set_focus(owner_window)
end procedure

procedure accept_settings()
	set_settings(edited_settings)
	close_dialog()
	send_message(owner_window, SETTINGS_CHANGED_MESSAGE)
end procedure

procedure execute_control(integer control_number, integer event)
	switch control_number do
		case CONTROL_COLOR_LIST then
			if event = LBN_SELECTION_CHANGED then
				show_selected_color()
			elsif event = LBN_DOUBLE_CLICKED then
				change_selected_color()
			end if
		case CONTROL_CHANGE_COLOR then
			change_selected_color()
		case CONTROL_BOLD then
			change_bold()
		case CONTROL_CHANGE_FONT then
			change_font()
		case CONTROL_LIGHT_COLORS then
			change_all_colors(LIGHT_COLORS)
		case CONTROL_DARK_COLORS then
			change_all_colors(DARK_COLORS)
		case CONTROL_OK then
			accept_settings()
		case CONTROL_CANCEL then
			close_dialog()
	end switch
end procedure

function settings_dialog_procedure(atom window, atom message, atom wParam, atom lParam)
	switch message do
		case WM_COMMAND then
			execute_control(and_bits(wParam, #FFFF), floor(and_bits(wParam, #FFFF0000) / #10000))
			return 0

		case WM_CTLCOLORSTATIC then
			-- Das Farbfeld wird in der ausgewählten Farbe gezeichnet.
			if lParam = color_sample and color_sample != NULL then
				atom color = edited_settings[SETTING_COLORS][get_selected_color_index()]
				return get_background_brush(wParam, swap_red_and_blue(color))
			end if

		case WM_NOTIFY then
			-- Die Vorschau ist ein normaler Editor und braucht Syntaxfarben.
			handle_editor_notification(peek_pointer(lParam), peek4s(lParam + 16), lParam)
			return 0

		case WM_CLOSE then
			close_dialog()
			return 0
	end switch

	return default_window_procedure(window, message, wParam, lParam)
end function

------------------------------------------------------------------------------
-- Aufbau
------------------------------------------------------------------------------

-- position_and_size: {x, y, Breite, Höhe}
function add_button(integer control_number, sequence text, sequence position_and_size)
	return create_control(dialog, "BUTTON", text, control_number, WS_TABSTOP, position_and_size)
end function

function add_label(sequence text, sequence position_and_size, atom style = 0)
	return create_control(dialog, "STATIC", text, CONTROL_LABEL, style, position_and_size)
end function

procedure create_controls()
	add_label(SETTINGS_COLOR_LIST, {12, 12, 200, 18})
	color_list = create_control(dialog, "LISTBOX", "", CONTROL_COLOR_LIST,
		or_all({WS_TABSTOP, WS_BORDER, WS_VSCROLL, LBS_NOTIFY}), {12, 32, 210, 256})
	for index = 1 to length(COLOR_NAMES) do
		send_text_message(color_list, LB_ADDSTRING, 0, COLOR_NAMES[index])
	end for
	send_message(color_list, LB_SETCURSEL, COLOR_KEYWORD - 1)

	color_sample = add_label("", {12, 300, 48, 26}, WS_BORDER)
	add_button(CONTROL_CHANGE_COLOR, SETTINGS_CHANGE_COLOR, {68, 300, 154, 26})
	bold_checkbox = create_control(dialog, "BUTTON", SETTINGS_BOLD, CONTROL_BOLD,
		or_bits(WS_TABSTOP, BS_AUTOCHECKBOX), {12, 334, 210, 22})

	add_label(SETTINGS_PREVIEW, {238, 12, 200, 18})
	font_label = add_label("", {238, 304, 250, 20})
	add_button(CONTROL_CHANGE_FONT, SETTINGS_CHANGE_FONT, {494, 300, 154, 26})
	add_label(SETTINGS_COLOR_SCHEME, {238, 340, 180, 20})
	add_button(CONTROL_LIGHT_COLORS, SETTINGS_LIGHT_COLORS, {494, 334, 73, 26})
	add_button(CONTROL_DARK_COLORS, SETTINGS_DARK_COLORS, {575, 334, 73, 26})

	create_control(dialog, "BUTTON", SETTINGS_OK, CONTROL_OK,
		or_bits(WS_TABSTOP, BS_DEFPUSHBUTTON), {450, 380, 95, 28})
	add_button(CONTROL_CANCEL, SETTINGS_CANCEL, {553, 380, 95, 28})
end procedure

procedure create_preview()
	preview = create_editor(dialog)
	set_highlighting(preview, 1)
	set_editor_text(preview, PREVIEW_TEXT)
	show_error(preview, PREVIEW_ERROR_LINE, SETTINGS_PREVIEW_ERROR)
	find_text(preview, PREVIEW_SELECTED_WORD, 1, 1, 0)
	highlight_bracket_pair(preview, match("(", PREVIEW_TEXT) - 1)
	set_editor_read_only(preview)
	sequence position_and_size = scale_to_screen({238, 32, 410, 256})
	move_window(preview, position_and_size[1], position_and_size[2], position_and_size[3], position_and_size[4])
	show_window(preview, SW_SHOWNORMAL)
end procedure

public procedure open_settings_dialog(atom owner)
	if not is_class_registered then
		register_window_class(WINDOW_CLASS_NAME, call_back(routine_id("settings_dialog_procedure")))
		is_class_registered = 1
	end if

	owner_window = owner
	edited_settings = get_settings()
	color_sample = NULL
	dialog = create_dialog_window(WINDOW_CLASS_NAME, SETTINGS_TITLE, owner,
		scale_to_screen(DIALOG_WIDTH), scale_to_screen(DIALOG_HEIGHT))
	create_controls()
	create_preview()
	show_edited_settings()

	add_open_dialog(dialog)
	enable_window(owner, 0)
	show_window(dialog, SW_SHOWNORMAL)
	set_focus(color_list)
end procedure

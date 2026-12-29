-- routine_list.e
-- Die Leiste links neben dem Editor: alle Routinen der aktiven Datei.
-- Ein Klick springt zur Routine. Normalerweise stehen sie in der Reihenfolge
-- im Text; auf Wunsch werden sie einmalig nach Namen sortiert.

include std/dll.e
include std/math.e
include std/sort.e
include std/text.e
include windows_api.e
include color_settings.e
include document_tabs.e
include editor.e
include symbol_index.e
include source_scanner.e
include declaration_navigation.e

constant
	LIST_WIDTH_CHARACTERS = 24,
	CHARACTER_WIDTH_RATIO = 0.55,  -- Breite zu Höhe bei Schriften mit fester Breite
	SCROLL_BAR_WIDTH = 24,
	LIST_NUMBER = 201,             -- Nummer des Bedienelements
	LBS_ANY_HEIGHT = #0100         -- Höhe nicht auf ganze Zeilen runden

-- Felder eines Eintrags
enum
	ROUTINE_NAME,
	ROUTINE_LINE

atom list_window = NULL
atom list_font = NULL
integer is_visible = 1
sequence shown_routines = {}      -- Liste aus {Name, Zeile}, wie in der Leiste
atom shown_editor = NULL          -- zu diesem Editor gehört der Inhalt
integer has_own_order = 0         -- 1 = wurde sortiert, nicht mehr wie im Text

------------------------------------------------------------------------------
-- Reihenfolge der Einträge
------------------------------------------------------------------------------

function get_names(sequence routines)
	sequence names = {}
	for index = 1 to length(routines) do
		names = append(names, routines[index][ROUTINE_NAME])
	end for
	return names
end function

-- Groß- und Kleinschreibung spielt keine Rolle.
public function sort_by_name(sequence routines)
	sequence sortable = {}
	for index = 1 to length(routines) do
		sortable = append(sortable, {lower(routines[index][ROUTINE_NAME]), routines[index]})
	end for
	sortable = sort(sortable)
	for index = 1 to length(sortable) do
		routines[index] = sortable[index][2]
	end for
	return routines
end function

-- Behält die Reihenfolge der alten Liste bei. Neue Routinen kommen ans Ende,
-- gelöschte fallen weg, die Zeilen werden aus der neuen Liste übernommen.
public function keep_order(sequence old_routines, sequence new_routines)
	sequence remaining = new_routines
	sequence remaining_names = get_names(new_routines)
	sequence result = {}
	for index = 1 to length(old_routines) do
		integer position = find(old_routines[index][ROUTINE_NAME], remaining_names)
		if position > 0 then
			result = append(result, remaining[position])
			remaining = remaining[1..position-1] & remaining[position+1..$]
			remaining_names = remaining_names[1..position-1] & remaining_names[position+1..$]
		end if
	end for
	return result & remaining
end function

------------------------------------------------------------------------------
-- Fenster
------------------------------------------------------------------------------

-- Übernimmt Schriftart und Größe aus den Einstellungen des Editors.
public procedure use_editor_font_in_routine_list()
	atom old_font = list_font
	sequence settings = get_settings()
	list_font = create_font(settings[SETTING_FONT_NAME], settings[SETTING_FONT_SIZE])
	send_message(list_window, WM_SETFONT, list_font, 1)
	if old_font != NULL then
		delete_font(old_font)
	end if
	redraw_window(list_window)
end procedure

public procedure create_routine_list(atom parent, integer is_visible_at_start)
	is_visible = is_visible_at_start
	list_window = create_control(parent, "LISTBOX", "", LIST_NUMBER,
		or_all({WS_BORDER, WS_VSCROLL, LBS_NOTIFY, LBS_ANY_HEIGHT}), {0, 0, 0, 0})
	use_editor_font_in_routine_list()
end procedure

public function is_routine_list(atom window)
	return window = list_window and list_window != NULL
end function

public function is_routine_list_visible()
	return is_visible
end function

public procedure toggle_routine_list()
	is_visible = not is_visible
end procedure

-- Bei größerer Schrift wird die Leiste breiter.
function get_list_width()
	sequence settings = get_settings()
	integer character_height = points_to_pixels(settings[SETTING_FONT_SIZE])
	return floor(LIST_WIDTH_CHARACTERS * character_height * CHARACTER_WIDTH_RATIO)
		+ scale_to_screen(SCROLL_BAR_WIDTH)
end function

-- Ordnet die Leiste am linken Rand an. Ergebnis: ihre Breite, 0 wenn sie aus ist.
public function place_routine_list(integer window_width, integer height)
	if not is_visible then
		show_window(list_window, SW_HIDE)
		return 0
	end if
	integer width = get_list_width()
	if width > window_width / 2 then
		width = floor(window_width / 2)
	end if
	move_window(list_window, 0, 0, width, height)
	show_window(list_window, SW_SHOWNORMAL)
	return width
end function

------------------------------------------------------------------------------
-- Inhalt
------------------------------------------------------------------------------

-- Ergebnis: Nummer des markierten Eintrags ab 1, 0 wenn keiner markiert ist.
function get_selected_index()
	atom index = send_message(list_window, LB_GETCURSEL) + 1
	if index < 1 or index > length(shown_routines) then
		return 0
	end if
	return index
end function

procedure show_routines(sequence routines)
	integer has_new_names = not equal(get_names(routines), get_names(shown_routines))
	shown_routines = routines
	if not has_new_names then
		return   -- höchstens die Zeilen haben sich geändert
	end if

	send_message(list_window, WM_SETREDRAW, 0)   -- erst am Ende neu zeichnen
	send_message(list_window, LB_RESETCONTENT)
	for index = 1 to length(routines) do
		send_text_message(list_window, LB_ADDSTRING, 0, routines[index][ROUTINE_NAME])
	end for
	send_message(list_window, WM_SETREDRAW, 1)
	redraw_window(list_window)
end procedure

-- Markiert die Routine, in der der Cursor steht.
procedure select_current_routine()
	sequence cursor_location = get_cursor_location(get_active_editor())
	integer current_index = 0
	integer current_line = 0
	for index = 1 to length(shown_routines) do
		integer line = shown_routines[index][ROUTINE_LINE]
		if line <= cursor_location[1] and line > current_line then
			current_index = index
			current_line = line
		end if
	end for

	-- Windows zählt ab 0; -1 bedeutet: nichts markieren.
	if get_selected_index() != current_index then
		send_message(list_window, LB_SETCURSEL, current_index - 1)
	end if
end procedure

-- Ergebnis: Liste aus {Name, Zeile} in der Reihenfolge im Text.
function read_routines()
	sequence routines = {}
	if is_active_document_euphoria() then
		sequence symbols = get_active_routines()
		for index = 1 to length(symbols) do
			routines = append(routines, {symbols[index][SYMBOL_NAME], symbols[index][SYMBOL_FIRST_LINE]})
		end for
	end if
	return routines
end function

-- Gleicht die Liste mit dem Text und der Cursorposition ab.
-- Nach einem Tab-Wechsel gilt wieder die Reihenfolge im Text.
public procedure update_routine_list()
	if not is_visible then
		return
	end if

	if get_active_editor() != shown_editor then
		shown_editor = get_active_editor()
		has_own_order = 0
	end if
	sequence routines = read_routines()
	if has_own_order then
		routines = keep_order(shown_routines, routines)
	end if
	show_routines(routines)
	select_current_routine()
end procedure

-- Sortiert die Liste einmal nach Namen. Ist sie schon sortiert,
-- kommt wieder die Reihenfolge im Text.
public procedure sort_routine_list()
	update_routine_list()
	sequence sorted_routines = sort_by_name(shown_routines)
	if has_own_order and equal(sorted_routines, shown_routines) then
		has_own_order = 0
		show_routines(read_routines())
	else
		has_own_order = 1
		show_routines(sorted_routines)
	end if
	select_current_routine()
end procedure

------------------------------------------------------------------------------
-- Ereignisse
------------------------------------------------------------------------------

-- Der Benutzer hat eine Routine ausgewählt. Danach kann er gleich weitertippen.
public procedure handle_routine_list_event(integer event)
	if event = LBN_SELECTION_CHANGED or event = LBN_DOUBLE_CLICKED then
		integer index = get_selected_index()
		if index > 0 then
			go_to_routine(shown_routines[index][ROUTINE_NAME], shown_routines[index][ROUTINE_LINE])
		end if
		set_focus(get_active_editor())
	end if
end procedure

-- Antwort auf WM_CTLCOLORLISTBOX: dieselben Farben wie im Editor.
public function get_routine_list_brush(atom device_context)
	sequence settings = get_settings()
	atom text_color = swap_red_and_blue(settings[SETTING_COLORS][COLOR_TEXT])
	atom background_color = swap_red_and_blue(settings[SETTING_COLORS][COLOR_BACKGROUND])
	set_text_colors(device_context, text_color, background_color)
	return get_background_brush(device_context, background_color)
end function

-- editor.e
-- Das Textfeld (Scintilla). Nur dieses Modul spricht mit Scintilla.
-- "editor" ist überall das Fenster-Handle eines Scintilla-Fensters.

include std/dll.e
include std/machine.e
include std/filesys.e
include std/error.e
include std/sequence.e
include std/text.e
include windows_api.e
include syntax_highlighter.e
include color_settings.e
include app_texts.e
include comment_toggle.e
include block_completion.e

-- Befehle, siehe https://www.scintilla.org/ScintillaDoc.html
constant
	SCI_ADDTEXT = 2001, SCI_CLEARALL = 2004, SCI_GETLENGTH = 2006,
	SCI_GETCURRENTPOS = 2008, SCI_REDO = 2011, SCI_SELECTALL = 2013,
	SCI_SETSAVEPOINT = 2014, SCI_GOTOPOS = 2025, SCI_GETENDSTYLED = 2028,
	SCI_SETEOLMODE = 2031, SCI_STARTSTYLING = 2032, SCI_SETTABWIDTH = 2036,
	SCI_SETCODEPAGE = 2037, SCI_STYLECLEARALL = 2050, SCI_STYLESETFORE = 2051,
	SCI_STYLESETBACK = 2052, SCI_STYLESETBOLD = 2053, SCI_STYLESETSIZE = 2055,
	SCI_STYLESETFONT = 2056, SCI_SETSELBACK = 2068, SCI_SETCARETFORE = 2069,
	SCI_ASSIGNCMDKEY = 2070, SCI_SETSTYLINGEX = 2073, SCI_SETLINESTATE = 2092,
	SCI_GETLINESTATE = 2093, SCI_SETCARETLINEVISIBLE = 2096,
	SCI_SETCARETLINEBACK = 2098, SCI_SETLINEINDENTATION = 2126,
	SCI_GETLINEINDENTATION = 2127, SCI_GETLINEINDENTPOSITION = 2128,
	SCI_GETCOLUMN = 2129, SCI_GETLINEENDPOSITION = 2136, SCI_GETLINECOUNT = 2154, SCI_GETMODIFY = 2159,
	SCI_LINEFROMPOSITION = 2166, SCI_POSITIONFROMLINE = 2167, SCI_NULL = 2172,
	SCI_EMPTYUNDOBUFFER = 2175, SCI_UNDO = 2176, SCI_CUT = 2177,
	SCI_COPY = 2178, SCI_PASTE = 2179, SCI_SETMARGINLEFT = 2155,
	SCI_SETMARGINWIDTHN = 2242,
	SCI_SETSCROLLWIDTH = 2274, SCI_TEXTWIDTH = 2276,
	SCI_SETSCROLLWIDTHTRACKING = 2516, SCI_GETCHARACTERPOINTER = 2520,
	SCI_SETLEXER = 4001, SCI_SETREADONLY = 2171,
	SCI_SETCARETLINEVISIBLEALWAYS = 2655, SCI_SETMARGINTYPEN = 2240,

	-- Wort und Bildschirmposition am Cursor
	SCI_GETCHARAT = 2007, SCI_POINTXFROMPOSITION = 2164, SCI_POINTYFROMPOSITION = 2165,
	SCI_WORDSTARTPOSITION = 2266, SCI_WORDENDPOSITION = 2267, SCI_TEXTHEIGHT = 2279,

	-- Vorschlagsliste und Parameteranzeige
	SCI_AUTOCSHOW = 2100, SCI_AUTOCCANCEL = 2101, SCI_AUTOCACTIVE = 2102,
	SCI_AUTOCSETIGNORECASE = 2115, SCI_AUTOCSETMAXHEIGHT = 2210, SCI_AUTOCSETORDER = 2660,
	SCI_AUTOCSETSEPARATOR = 2106, SCI_USERLISTSHOW = 2117,
	SCI_CALLTIPSHOW = 2200, SCI_CALLTIPCANCEL = 2201, SCI_CALLTIPACTIVE = 2202,
	SCI_CALLTIPSETHLT = 2204, SCI_CALLTIPSETFOREHLT = 2207, SCI_CALLTIPUSESTYLE = 2212,
	LIST_ORDER_CUSTOM = 2,        -- Scintilla behält unsere Reihenfolge
	LIST_SEPARATOR = '\n',
	OFFER_LIST = 1,               -- Kennung für SCI_USERLISTSHOW
	SUGGESTION_LIST_HEIGHT = 10,  -- Zeilen

	-- Klammerpaar am Cursor
	SCI_GETSTYLEAT = 2010, SCI_BRACEHIGHLIGHT = 2351, SCI_BRACEBADLIGHT = 2352,
	SCI_BRACEMATCH = 2353, SCI_GETLEXER = 4002,
	NO_POSITION = -1,

	-- Zeilen einfügen
	SCI_INSERTTEXT = 2003, SCI_GETEOLMODE = 2030, SCI_GETFIRSTVISIBLELINE = 2152,

	-- Suchen und Ersetzen
	SCI_BEGINUNDOACTION = 2078, SCI_ENDUNDOACTION = 2079,
	SCI_GETSELECTIONSTART = 2143, SCI_GETSELECTIONEND = 2145,
	SCI_SETSEL = 2160, SCI_SETTARGETSTART = 2190, SCI_GETTARGETSTART = 2191,
	SCI_SETTARGETEND = 2192, SCI_GETTARGETEND = 2193, SCI_REPLACETARGET = 2194,
	SCI_SEARCHINTARGET = 2197, SCI_SETSEARCHFLAGS = 2198,
	SEARCH_WHOLE_WORD = 2, SEARCH_MATCH_CASE = 4,

	-- Fehler anzeigen
	SCI_MARKERDEFINE = 2040, SCI_MARKERSETFORE = 2041, SCI_MARKERSETBACK = 2042,
	SCI_MARKERADD = 2043, SCI_MARKERDELETEALL = 2045,
	SCI_LINESONSCREEN = 2370, SCI_SETFIRSTVISIBLELINE = 2613,
	SCI_ANNOTATIONSETTEXT = 2540, SCI_ANNOTATIONSETSTYLE = 2542,
	SCI_ANNOTATIONCLEARALL = 2547, SCI_ANNOTATIONSETVISIBLE = 2548,
	ANNOTATION_BOXED = 2,
	MARKER_SHAPE_ARROW = 2,
	ERROR_MARKER = 0,

	SCLEX_CONTAINER = 0,     -- wir färben selbst (Meldung NOTIFY_STYLE_NEEDED)
	SCLEX_NULL = 1,          -- keine Einfärbung
	SCINTILLA_STYLE_DEFAULT = 32,
	SCINTILLA_STYLE_LINE_NUMBER = 33,
	SCINTILLA_STYLE_BRACKET_PAIR = 34,
	SCINTILLA_STYLE_SINGLE_BRACKET = 35,
	SCINTILLA_STYLE_CALL_TIP = 38,
	SCINTILLA_STYLE_ERROR = 40,
	SCINTILLA_CTRL_KEY = 2,
	ALL_STYLE_BITS = #FF,

	EOL_CRLF = 0, EOL_CR = 1, EOL_LF = 2,
	LINE_ENDINGS = {"\r\n", "\r", "\n"},   -- in derselben Reihenfolge

	LINE_NUMBER_MARGIN = 0,
	SYMBOL_MARGIN = 1,
	MARGIN_WITH_TEXT_BACKGROUND = 2,
	SYMBOL_MARGIN_WIDTH = 14,
	TAB_WIDTH = 4,
	TEXT_LEFT_PADDING = 6,

	-- Feldpositionen in SCNotification (64 Bit)
	OFFSET_POSITION = 24,
	OFFSET_CHARACTER = 28,
	OFFSET_TEXT = 40

-- Welche Farbe gehört zu welcher Textart?
constant STYLE_COLORS = {
	{STYLE_NORMAL,   COLOR_TEXT},
	{STYLE_COMMENT,  COLOR_COMMENT},
	{STYLE_STRING,   COLOR_STRING},
	{STYLE_NUMBER,   COLOR_NUMBER},
	{STYLE_KEYWORD,  COLOR_KEYWORD},
	{STYLE_BUILTIN,  COLOR_BUILTIN},
	{STYLE_OPERATOR, COLOR_OPERATOR},
	{STYLE_BRACKET_1, COLOR_BRACKET_1},
	{STYLE_BRACKET_2, COLOR_BRACKET_2},
	{STYLE_BRACKET_3, COLOR_BRACKET_3}
}

-- Meldungen von Scintilla an das Hauptfenster
public constant
	NOTIFY_STYLE_NEEDED = 2000,
	NOTIFY_CHARACTER_ADDED = 2001,
	NOTIFY_SAVE_POINT_REACHED = 2002,
	NOTIFY_SAVE_POINT_LEFT = 2003,
	NOTIFY_CURSOR_OR_VIEW_CHANGED = 2007,
	NOTIFY_OFFER_ACCEPTED = 2014,
	NOTIFY_SUGGESTION_ACCEPTED = 2022

-- Lädt Scintilla. Danach kennt Windows die Fensterklasse "Scintilla".
public procedure load_scintilla(sequence program_folder)
	sequence library_path = program_folder & "\\scintilla\\SciLexer64.dll"
	if open_dll(utf8_to_ansi(library_path)) = 0 then
		crash(CRASH_NO_SCINTILLA, {library_path})
	end if
end procedure

------------------------------------------------------------------------------
-- Editor einrichten
------------------------------------------------------------------------------

-- Scintilla erwartet 8-Bit-Text, nicht UTF-16.
function send_byte_text(atom editor, integer message, atom wParam, sequence text)
	atom address = allocate_string(text)
	atom result = send_message(editor, message, wParam, address)
	free(address)
	return result
end function

-- Passt die Breite der Zeilennummern an die Anzahl der Zeilen an.
public procedure update_line_number_width(atom editor)
	integer line_count = send_message(editor, SCI_GETLINECOUNT)
	sequence widest_number = repeat('9', length(sprintf("%d", line_count)) + 1)
	if length(widest_number) < 4 then
		widest_number = "9999"
	end if
	integer width = send_byte_text(editor, SCI_TEXTWIDTH, SCINTILLA_STYLE_LINE_NUMBER, widest_number)
	send_message(editor, SCI_SETMARGINWIDTHN, LINE_NUMBER_MARGIN, width)
end procedure

-- Übernimmt Farben und Schrift. settings: siehe color_settings.e
public procedure apply_settings(atom editor, sequence settings)
	-- Windows-Farben und Fettschrift, abrufbar mit COLOR_...
	sequence colors = {}
	for index = 1 to length(settings[SETTING_COLORS]) do
		colors = append(colors, swap_red_and_blue(settings[SETTING_COLORS][index]))
	end for
	sequence bold_flags = settings[SETTING_BOLD_FLAGS]

	-- Erst den Grundstil setzen und auf alle Stile übertragen ...
	send_byte_text(editor, SCI_STYLESETFONT, SCINTILLA_STYLE_DEFAULT, settings[SETTING_FONT_NAME])
	send_message(editor, SCI_STYLESETSIZE, SCINTILLA_STYLE_DEFAULT, settings[SETTING_FONT_SIZE])
	send_message(editor, SCI_STYLESETFORE, SCINTILLA_STYLE_DEFAULT, colors[COLOR_TEXT])
	send_message(editor, SCI_STYLESETBACK, SCINTILLA_STYLE_DEFAULT, colors[COLOR_BACKGROUND])
	send_message(editor, SCI_STYLECLEARALL)

	-- ... danach die einzelnen Textarten einfärben.
	for index = 1 to length(STYLE_COLORS) do
		integer style = STYLE_COLORS[index][1]
		integer color_index = STYLE_COLORS[index][2]
		send_message(editor, SCI_STYLESETFORE, style, colors[color_index])
		send_message(editor, SCI_STYLESETBOLD, style, bold_flags[color_index])
	end for

	send_message(editor, SCI_STYLESETFORE, SCINTILLA_STYLE_LINE_NUMBER, colors[COLOR_LINE_NUMBER])
	send_message(editor, SCI_STYLESETBACK, SCINTILLA_STYLE_LINE_NUMBER, colors[COLOR_LINE_NUMBER_BACKGROUND])
	send_message(editor, SCI_SETCARETFORE, colors[COLOR_TEXT])
	send_message(editor, SCI_SETCARETLINEBACK, colors[COLOR_CURRENT_LINE])
	send_message(editor, SCI_SETSELBACK, 1, colors[COLOR_SELECTION])

	send_message(editor, SCI_STYLESETFORE, SCINTILLA_STYLE_BRACKET_PAIR, colors[COLOR_TEXT])
	send_message(editor, SCI_STYLESETBACK, SCINTILLA_STYLE_BRACKET_PAIR, colors[COLOR_BRACKET_PAIR])
	send_message(editor, SCI_STYLESETBOLD, SCINTILLA_STYLE_BRACKET_PAIR, 1)
	send_message(editor, SCI_STYLESETFORE, SCINTILLA_STYLE_SINGLE_BRACKET, colors[COLOR_ERROR_TEXT])
	send_message(editor, SCI_STYLESETBACK, SCINTILLA_STYLE_SINGLE_BRACKET, colors[COLOR_ERROR_BACKGROUND])

	send_message(editor, SCI_STYLESETFORE, SCINTILLA_STYLE_CALL_TIP, colors[COLOR_TEXT])
	send_message(editor, SCI_STYLESETBACK, SCINTILLA_STYLE_CALL_TIP, colors[COLOR_LINE_NUMBER_BACKGROUND])
	send_message(editor, SCI_CALLTIPUSESTYLE)
	send_message(editor, SCI_CALLTIPSETFOREHLT, colors[COLOR_KEYWORD])

	send_message(editor, SCI_STYLESETFORE, SCINTILLA_STYLE_ERROR, colors[COLOR_ERROR_TEXT])
	send_message(editor, SCI_STYLESETBACK, SCINTILLA_STYLE_ERROR, colors[COLOR_ERROR_BACKGROUND])
	send_message(editor, SCI_MARKERSETFORE, ERROR_MARKER, colors[COLOR_ERROR_MARKER])
	send_message(editor, SCI_MARKERSETBACK, ERROR_MARKER, colors[COLOR_ERROR_MARKER])

	update_line_number_width(editor)
end procedure

-- Ohne diese Einstellung fügt z.B. Strg+E ein unsichtbares Steuerzeichen ein.
procedure disable_unused_ctrl_keys(atom editor)
	sequence unused_letters = "BEFGHIJKMNOPQRSW"
	for index = 1 to length(unused_letters) do
		send_message(editor, SCI_ASSIGNCMDKEY, unused_letters[index] + SCINTILLA_CTRL_KEY * #10000, SCI_NULL)
	end for
end procedure

public function create_editor(atom parent)
	atom editor = create_child_window("Scintilla", parent)
	send_message(editor, SCI_SETCODEPAGE, CODE_PAGE_UTF8)
	send_message(editor, SCI_SETTABWIDTH, TAB_WIDTH)
	send_message(editor, SCI_SETMARGINWIDTHN, SYMBOL_MARGIN, SYMBOL_MARGIN_WIDTH)
	send_message(editor, SCI_SETMARGINTYPEN, SYMBOL_MARGIN, MARGIN_WITH_TEXT_BACKGROUND)
	send_message(editor, SCI_MARKERDEFINE, ERROR_MARKER, MARKER_SHAPE_ARROW)
	send_message(editor, SCI_ANNOTATIONSETVISIBLE, ANNOTATION_BOXED)
	send_message(editor, SCI_SETMARGINLEFT, 0, TEXT_LEFT_PADDING)
	send_message(editor, SCI_SETSCROLLWIDTH, 1)
	send_message(editor, SCI_SETSCROLLWIDTHTRACKING, 1)
	send_message(editor, SCI_AUTOCSETIGNORECASE, 1)
	send_message(editor, SCI_AUTOCSETORDER, LIST_ORDER_CUSTOM)
	send_message(editor, SCI_AUTOCSETSEPARATOR, LIST_SEPARATOR)
	send_message(editor, SCI_AUTOCSETMAXHEIGHT, SUGGESTION_LIST_HEIGHT)
	disable_unused_ctrl_keys(editor)
	send_message(editor, SCI_SETCARETLINEVISIBLE, 1)
	send_message(editor, SCI_SETCARETLINEVISIBLEALWAYS, 1)
	apply_settings(editor, get_settings())
	return editor
end function

public procedure set_highlighting(atom editor, integer is_enabled)
	if is_enabled then
		send_message(editor, SCI_SETLEXER, SCLEX_CONTAINER)
	else
		send_message(editor, SCI_SETLEXER, SCLEX_NULL)
	end if
end procedure

------------------------------------------------------------------------------
-- Text
------------------------------------------------------------------------------

function read_text_range(atom editor, integer start, integer byte_count)
	if byte_count <= 0 then
		return ""
	end if
	return peek({send_message(editor, SCI_GETCHARACTERPOINTER) + start, byte_count})
end function

public function get_editor_text(atom editor)
	return read_text_range(editor, 0, send_message(editor, SCI_GETLENGTH))
end function

-- Neue Zeilen sollen dasselbe Zeilenende bekommen wie der vorhandene Text.
function detect_line_ending(sequence text)
	integer line_feed = find('\n', text)
	if line_feed = 0 then
		if find('\r', text) then
			return EOL_CR
		end if
		return EOL_CRLF
	elsif line_feed > 1 and text[line_feed - 1] = '\r' then
		return EOL_CRLF
	end if
	return EOL_LF
end function

-- Fügt Zeilen vor der Zeile (ab 1 gezählt) ein. Der Cursor bleibt an seiner
-- Textstelle, und der sichtbare Ausschnitt verschiebt sich nicht.
public procedure insert_lines(atom editor, integer line_number, sequence new_lines)
	sequence line_ending = LINE_ENDINGS[send_message(editor, SCI_GETEOLMODE) + 1]
	sequence text = join(new_lines, line_ending)
	integer insert_position
	if line_number > send_message(editor, SCI_GETLINECOUNT) then
		insert_position = send_message(editor, SCI_GETLENGTH)
		text = line_ending & text
	else
		insert_position = send_message(editor, SCI_POSITIONFROMLINE, line_number - 1)
		text &= line_ending
	end if

	integer cursor_position = send_message(editor, SCI_GETCURRENTPOS)
	integer first_visible_line = send_message(editor, SCI_GETFIRSTVISIBLELINE)
	send_byte_text(editor, SCI_INSERTTEXT, insert_position, text)
	if cursor_position = insert_position then
		-- Genau an der Einfügestelle würde der Cursor vor dem neuen Text bleiben.
		send_message(editor, SCI_GOTOPOS, cursor_position + length(text))
	end if
	if line_number <= first_visible_line then
		send_message(editor, SCI_SETFIRSTVISIBLELINE, first_visible_line + length(new_lines))
	end if
end procedure

-- Ersetzt den gesamten Inhalt. Danach gilt der Text als nicht geändert.
public procedure set_editor_text(atom editor, sequence text)
	send_message(editor, SCI_CLEARALL)
	send_message(editor, SCI_SETEOLMODE, detect_line_ending(text))
	send_byte_text(editor, SCI_ADDTEXT, length(text), text)
	send_message(editor, SCI_EMPTYUNDOBUFFER)
	send_message(editor, SCI_SETSAVEPOINT)
	send_message(editor, SCI_GOTOPOS, 0)
	update_line_number_width(editor)
end procedure

public function is_editor_modified(atom editor)
	return send_message(editor, SCI_GETMODIFY) != 0
end function

public function is_editor_empty(atom editor)
	return send_message(editor, SCI_GETLENGTH) = 0
end function

public procedure mark_editor_as_saved(atom editor)
	send_message(editor, SCI_SETSAVEPOINT)
end procedure

public procedure set_editor_read_only(atom editor)
	send_message(editor, SCI_SETREADONLY, 1)
end procedure

-- Ergebnis: das Wort am Cursor, "?" für die Kurzform von print, sonst "".
public function get_word_at_cursor(atom editor)
	integer position = send_message(editor, SCI_GETCURRENTPOS)
	integer word_start = send_message(editor, SCI_WORDSTARTPOSITION, position, 1)
	integer word_end = send_message(editor, SCI_WORDENDPOSITION, position, 1)
	if word_end > word_start then
		return read_text_range(editor, word_start, word_end - word_start)
	elsif send_message(editor, SCI_GETCHARAT, position) = '?' then
		return "?"
	end if
	return ""
end function

-- line zählt hier wie bei Scintilla ab 0.
function read_line(atom editor, integer line)
	integer line_start = send_message(editor, SCI_POSITIONFROMLINE, line)
	return read_text_range(editor, line_start, send_message(editor, SCI_GETLINEENDPOSITION, line) - line_start)
end function

-- Die ganze Zeile, in der der Cursor steht.
public function get_current_line(atom editor)
	return read_line(editor, send_message(editor, SCI_LINEFROMPOSITION, send_message(editor, SCI_GETCURRENTPOS)))
end function

-- Setzt den Cursor in die Zeile (ab 1 gezählt) und zeigt sie in der Mitte.
public procedure go_to_line(atom editor, integer line_number)
	integer line = line_number - 1
	send_message(editor, SCI_GOTOPOS, send_message(editor, SCI_GETLINEINDENTPOSITION, line))
	integer first_visible_line = line - floor(send_message(editor, SCI_LINESONSCREEN) / 2)
	if first_visible_line < 0 then
		first_visible_line = 0
	end if
	send_message(editor, SCI_SETFIRSTVISIBLELINE, first_visible_line)
end procedure

-- Ergebnis: {x, y} auf dem Bildschirm, direkt unter dem Cursor.
public function get_screen_position_below_cursor(atom editor)
	integer position = send_message(editor, SCI_GETCURRENTPOS)
	integer line = send_message(editor, SCI_LINEFROMPOSITION, position)
	integer x = send_message(editor, SCI_POINTXFROMPOSITION, 0, position)
	integer y = send_message(editor, SCI_POINTYFROMPOSITION, 0, position)
	return client_to_screen(editor, x, y + send_message(editor, SCI_TEXTHEIGHT, line))
end function

-- Ergebnis: {Zeile, Spalte}, beide ab 1 gezählt.
public function get_cursor_location(atom editor)
	integer position = send_message(editor, SCI_GETCURRENTPOS)
	integer line = send_message(editor, SCI_LINEFROMPOSITION, position)
	integer column = send_message(editor, SCI_GETCOLUMN, position)
	return {line + 1, column + 1}
end function

public procedure undo(atom editor)
	send_message(editor, SCI_UNDO)
end procedure

public procedure redo(atom editor)
	send_message(editor, SCI_REDO)
end procedure

public procedure cut_selection(atom editor)
	send_message(editor, SCI_CUT)
end procedure

public procedure copy_selection(atom editor)
	send_message(editor, SCI_COPY)
end procedure

public procedure paste_clipboard(atom editor)
	send_message(editor, SCI_PASTE)
end procedure

public procedure select_all(atom editor)
	send_message(editor, SCI_SELECTALL)
end procedure

------------------------------------------------------------------------------
-- Suchen und Ersetzen
------------------------------------------------------------------------------

public enum
	FIND_NOTHING,
	FIND_SUCCESS,
	FIND_WRAPPED_AROUND   -- gefunden, aber erst nach dem Sprung über das Dateiende

public function get_selected_text(atom editor)
	integer start = send_message(editor, SCI_GETSELECTIONSTART)
	return read_text_range(editor, start, send_message(editor, SCI_GETSELECTIONEND) - start)
end function

procedure set_search_options(atom editor, integer is_case_sensitive, integer is_whole_word)
	integer flags = 0
	if is_case_sensitive then
		flags += SEARCH_MATCH_CASE
	end if
	if is_whole_word then
		flags += SEARCH_WHOLE_WORD
	end if
	send_message(editor, SCI_SETSEARCHFLAGS, flags)
end procedure

-- Sucht zwischen zwei Positionen; rückwärts, wenn from_position größer ist.
-- Ergebnis: {Anfang, Ende} der Fundstelle, oder {} wenn nichts gefunden wurde.
-- Scintilla merkt sich die Fundstelle zum Ersetzen (SCI_REPLACETARGET).
function search_range(atom editor, sequence search_text, integer from_position, integer to_position)
	send_message(editor, SCI_SETTARGETSTART, from_position)
	send_message(editor, SCI_SETTARGETEND, to_position)
	atom found_position = send_byte_text(editor, SCI_SEARCHINTARGET, length(search_text), search_text)
	if found_position < 0 or found_position > send_message(editor, SCI_GETLENGTH) then
		return {}
	end if
	return {send_message(editor, SCI_GETTARGETSTART), send_message(editor, SCI_GETTARGETEND)}
end function

-- Sucht ab der Markierung und markiert die Fundstelle. Ergebnis: FIND_...
public function find_text(atom editor, sequence search_text, integer is_case_sensitive, integer is_whole_word, integer is_backward)
	integer document_end = send_message(editor, SCI_GETLENGTH)
	integer start = send_message(editor, SCI_GETSELECTIONEND)
	integer first_end = document_end
	integer wrapped_start = 0
	if is_backward then
		start = send_message(editor, SCI_GETSELECTIONSTART)
		first_end = 0
		wrapped_start = document_end
	end if

	set_search_options(editor, is_case_sensitive, is_whole_word)
	integer result = FIND_SUCCESS
	sequence found = search_range(editor, search_text, start, first_end)
	if length(found) = 0 then
		result = FIND_WRAPPED_AROUND
		found = search_range(editor, search_text, wrapped_start, first_end)
	end if
	if length(found) = 0 then
		return FIND_NOTHING
	end if
	send_message(editor, SCI_SETSEL, found[1], found[2])
	return result
end function

-- Ersetzt die Markierung, aber nur wenn sie wirklich der gesuchte Text ist.
public procedure replace_selection(atom editor, sequence search_text, sequence replacement, integer is_case_sensitive, integer is_whole_word)
	integer selection_start = send_message(editor, SCI_GETSELECTIONSTART)
	integer selection_end = send_message(editor, SCI_GETSELECTIONEND)
	set_search_options(editor, is_case_sensitive, is_whole_word)
	sequence found = search_range(editor, search_text, selection_start, selection_end)
	if equal(found, {selection_start, selection_end}) then
		send_byte_text(editor, SCI_REPLACETARGET, length(replacement), replacement)
		integer new_position = selection_start + length(replacement)
		send_message(editor, SCI_SETSEL, new_position, new_position)
	end if
end procedure

-- Ersetzt im ganzen Dokument. Strg+Z macht alles auf einmal rückgängig.
-- Ergebnis: Anzahl der ersetzten Stellen.
public function replace_all(atom editor, sequence search_text, sequence replacement, integer is_case_sensitive, integer is_whole_word)
	integer count = 0
	set_search_options(editor, is_case_sensitive, is_whole_word)
	send_message(editor, SCI_BEGINUNDOACTION)
	sequence found = search_range(editor, search_text, 0, send_message(editor, SCI_GETLENGTH))
	while length(found) > 0 do
		send_byte_text(editor, SCI_REPLACETARGET, length(replacement), replacement)
		count += 1
		found = search_range(editor, search_text, found[1] + length(replacement), send_message(editor, SCI_GETLENGTH))
	end while
	send_message(editor, SCI_ENDUNDOACTION)
	return count
end function

------------------------------------------------------------------------------
-- Vorschlagsliste und Parameteranzeige (gesteuert von code_completion.e)
------------------------------------------------------------------------------

-- Der Teil des Wortes links vom Cursor.
public function get_word_before_cursor(atom editor)
	integer position = send_message(editor, SCI_GETCURRENTPOS)
	integer word_start = send_message(editor, SCI_WORDSTARTPOSITION, position, 1)
	return read_text_range(editor, word_start, position - word_start)
end function

-- Bei "map:pu" das Wort vor dem Doppelpunkt, sonst "".
public function get_namespace_at_cursor(atom editor)
	integer position = send_message(editor, SCI_GETCURRENTPOS)
	integer colon = send_message(editor, SCI_WORDSTARTPOSITION, position, 1) - 1
	if colon < 1 then
		return ""
	elsif send_message(editor, SCI_GETCHARAT, colon) != ':' then
		return ""
	end if
	integer word_start = send_message(editor, SCI_WORDSTARTPOSITION, colon, 1)
	return read_text_range(editor, word_start, colon - word_start)
end function

-- Scintilla speichert je Zeile eine Zahl. Darin stecken zwei Werte:
-- {Zustand am Zeilenende (STATE_...), Anzahl der offenen Klammern}
constant STATE_COUNT = 4

function pack_line_state(sequence line_state)
	return line_state[1] + line_state[2] * STATE_COUNT
end function

function unpack_line_state(integer packed_state)
	return {remainder(packed_state, STATE_COUNT), floor(packed_state / STATE_COUNT)}
end function

-- Zustand am Anfang der Zeile (STATE_...). line zählt ab 0.
function get_start_state(atom editor, integer line)
	if line = 0 then
		return STATE_NORMAL
	end if
	sequence line_state = unpack_line_state(send_message(editor, SCI_GETLINESTATE, line - 1))
	return line_state[1]
end function

-- Der Text vor dem Cursor, höchstens line_count Zeilen.
-- Ergebnis: {Text, Zustand am Anfang des Textes (STATE_...)}
public function get_lines_before_cursor(atom editor, integer line_count)
	integer position = send_message(editor, SCI_GETCURRENTPOS)
	integer first_line = send_message(editor, SCI_LINEFROMPOSITION, position) - line_count + 1
	if first_line < 0 then
		first_line = 0
	end if
	integer start = send_message(editor, SCI_POSITIONFROMLINE, first_line)
	return {read_text_range(editor, start, position - start), get_start_state(editor, first_line)}
end function

public function is_suggestion_list_open(atom editor)
	return send_message(editor, SCI_AUTOCACTIVE) != 0
end function

public procedure close_suggestion_list(atom editor)
	send_message(editor, SCI_AUTOCCANCEL)
end procedure

-- entered_length: so viele Zeichen des Namens sind schon getippt.
public procedure show_suggestion_list(atom editor, integer entered_length, sequence texts)
	send_byte_text(editor, SCI_AUTOCSHOW, entered_length, join(texts, {LIST_SEPARATOR}))
end procedure

-- Eine Liste mit einem einzigen Angebot. Eingabe oder Tab nimmt es an
-- (NOTIFY_OFFER_ACCEPTED), Esc oder Weitertippen lehnt es ab.
public procedure show_offer(atom editor, sequence text)
	send_byte_text(editor, SCI_USERLISTSHOW, OFFER_LIST, text)
end procedure

-- Der gewählte Text aus NOTIFY_SUGGESTION_ACCEPTED.
public function get_accepted_text(atom notification)
	return peek_string(peek_pointer(notification + OFFSET_TEXT))
end function

-- Schließt die Liste und ersetzt das angefangene Wort durch den Namen.
public procedure complete_word(atom editor, sequence name)
	close_suggestion_list(editor)
	integer position = send_message(editor, SCI_GETCURRENTPOS)
	integer word_start = send_message(editor, SCI_WORDSTARTPOSITION, position, 1)
	send_message(editor, SCI_SETTARGETSTART, word_start)
	send_message(editor, SCI_SETTARGETEND, position)
	send_byte_text(editor, SCI_REPLACETARGET, length(name), name)
	send_message(editor, SCI_GOTOPOS, word_start + length(name))
end procedure

public function is_call_tip_open(atom editor)
	return send_message(editor, SCI_CALLTIPACTIVE) != 0
end function

public procedure close_call_tip(atom editor)
	send_message(editor, SCI_CALLTIPCANCEL)
end procedure

public procedure show_call_tip(atom editor, sequence text)
	send_byte_text(editor, SCI_CALLTIPSHOW, send_message(editor, SCI_GETCURRENTPOS), text)
end procedure

-- range: {erstes Zeichen, letztes Zeichen} ab 1 gezählt, oder {} für keine Hervorhebung.
public procedure highlight_call_tip(atom editor, sequence range)
	if length(range) = 0 then
		range = {1, 0}
	end if
	send_message(editor, SCI_CALLTIPSETHLT, range[1] - 1, range[2])
end procedure

------------------------------------------------------------------------------
-- Auskommentieren
------------------------------------------------------------------------------

-- Kommentiert alle markierten Zeilen aus oder ein, ohne Markierung nur die
-- aktuelle Zeile. Strg+Z macht alles auf einmal rückgängig.
public procedure toggle_selected_comments(atom editor)
	integer selection_start = send_message(editor, SCI_GETSELECTIONSTART)
	integer selection_end = send_message(editor, SCI_GETSELECTIONEND)
	integer has_selection = selection_end > selection_start
	integer first_line = send_message(editor, SCI_LINEFROMPOSITION, selection_start)
	integer last_line = send_message(editor, SCI_LINEFROMPOSITION, selection_end)

	-- Endet die Markierung am Anfang einer Zeile, gehört diese nicht mehr dazu.
	if last_line > first_line and send_message(editor, SCI_POSITIONFROMLINE, last_line) = selection_end then
		last_line -= 1
	end if

	integer block_start = send_message(editor, SCI_POSITIONFROMLINE, first_line)
	integer block_end = send_message(editor, SCI_GETLINEENDPOSITION, last_line)
	sequence old_text = read_text_range(editor, block_start, block_end - block_start)
	sequence new_text = join(toggle_comments(split(old_text, '\n')), '\n')
	if equal(new_text, old_text) then
		return   -- nur leere Zeilen
	end if

	send_message(editor, SCI_SETTARGETSTART, block_start)
	send_message(editor, SCI_SETTARGETEND, block_end)
	send_byte_text(editor, SCI_REPLACETARGET, length(new_text), new_text)

	if has_selection then
		-- Der Block bleibt markiert, damit man gleich wieder umschalten kann.
		send_message(editor, SCI_SETSEL, block_start, block_start + length(new_text))
	else
		integer new_position = selection_start + length(new_text) - length(old_text)
		if new_position < block_start then
			new_position = block_start
		end if
		send_message(editor, SCI_SETSEL, new_position, new_position)
	end if
end procedure

------------------------------------------------------------------------------
-- Fehler anzeigen
------------------------------------------------------------------------------

public procedure clear_error(atom editor)
	send_message(editor, SCI_MARKERDELETEALL, ERROR_MARKER)
	send_message(editor, SCI_ANNOTATIONCLEARALL)
end procedure

-- Springt zur Zeile (ab 1 gezählt), markiert sie und zeigt den Text darunter.
public procedure show_error(atom editor, integer line_number, sequence error_text)
	integer line = line_number - 1
	clear_error(editor)
	send_message(editor, SCI_MARKERADD, line, ERROR_MARKER)
	send_byte_text(editor, SCI_ANNOTATIONSETTEXT, line, error_text)
	send_message(editor, SCI_ANNOTATIONSETSTYLE, line, SCINTILLA_STYLE_ERROR)
	go_to_line(editor, line_number)
end procedure

------------------------------------------------------------------------------
-- Reaktion auf Meldungen von Scintilla
------------------------------------------------------------------------------

-- Scintilla fragt nur nach Farben für den sichtbaren Teil des Textes.
-- Gefärbt wird immer ab dem Anfang der ersten ungefärbten Zeile.
procedure highlight_until(atom editor, integer end_position)
	integer first_line = send_message(editor, SCI_LINEFROMPOSITION, send_message(editor, SCI_GETENDSTYLED))
	integer last_line = send_message(editor, SCI_LINEFROMPOSITION, end_position)
	integer first_position = send_message(editor, SCI_POSITIONFROMLINE, first_line)

	sequence line_state = {STATE_NORMAL, 0}
	if first_line > 0 then
		line_state = unpack_line_state(send_message(editor, SCI_GETLINESTATE, first_line - 1))
	end if

	sequence all_styles = {}
	integer line_start = first_position
	for line = first_line to last_line do
		integer next_line_start = send_message(editor, SCI_POSITIONFROMLINE, line + 1)
		if line = last_line and next_line_start <= line_start then
			next_line_start = send_message(editor, SCI_GETLENGTH)
		end if
		sequence line_text = read_text_range(editor, line_start, next_line_start - line_start)
		sequence highlighted = highlight_line(line_text, line_state[1])
		sequence bracketed = color_brackets(line_text, highlighted[1], line_state[2])
		all_styles &= bracketed[1]
		line_state = {highlighted[2], bracketed[2]}
		send_message(editor, SCI_SETLINESTATE, line, pack_line_state(line_state))
		line_start = next_line_start
	end for

	if length(all_styles) > 0 then
		atom style_buffer = allocate_data(length(all_styles))
		poke(style_buffer, all_styles)
		send_message(editor, SCI_STARTSTYLING, first_position, ALL_STYLE_BITS)
		send_message(editor, SCI_SETSTYLINGEX, length(all_styles), style_buffer)
		free(style_buffer)
	end if
end procedure

-- Steht an der Position eine Klammer, wird das ganze Paar hervorgehoben.
-- Eine Klammer ohne Partner erscheint in den Farben einer Fehlermeldung.
-- Ergebnis: 1 wenn dort eine Klammer steht (nicht in Texten und Kommentaren).
public function highlight_bracket_pair(atom editor, integer position)
	if position < 0 or send_message(editor, SCI_GETLEXER) != SCLEX_CONTAINER then
		return 0
	elsif not find(send_message(editor, SCI_GETCHARAT, position), "(){}[]") then
		return 0
	end if
	if send_message(editor, SCI_GETENDSTYLED) <= position then
		highlight_until(editor, position)
	end if
	integer style = send_message(editor, SCI_GETSTYLEAT, position)
	if style != STYLE_OPERATOR and not find(style, BRACKET_STYLES) then
		return 0
	end if

	atom partner = send_message(editor, SCI_BRACEMATCH, position)
	if partner < 0 or partner > send_message(editor, SCI_GETLENGTH) then
		send_message(editor, SCI_BRACEBADLIGHT, position)
	else
		send_message(editor, SCI_BRACEHIGHLIGHT, position, partner)
	end if
	return 1
end function

-- Prüft die Klammer links und rechts vom Cursor.
public procedure highlight_brackets_at_cursor(atom editor)
	integer position = send_message(editor, SCI_GETCURRENTPOS)
	if not highlight_bracket_pair(editor, position - 1)
	and not highlight_bracket_pair(editor, position) then
		send_message(editor, SCI_BRACEHIGHLIGHT, NO_POSITION, NO_POSITION)
	end if
end procedure

-- Übernimmt nach der Eingabetaste die Einrückung der vorherigen Zeile.
procedure indent_new_line(atom editor)
	integer line = send_message(editor, SCI_LINEFROMPOSITION, send_message(editor, SCI_GETCURRENTPOS))
	if line > 0 then
		integer indentation = send_message(editor, SCI_GETLINEINDENTATION, line - 1)
		if indentation > 0 then
			send_message(editor, SCI_SETLINEINDENTATION, line, indentation)
			send_message(editor, SCI_GOTOPOS, send_message(editor, SCI_GETLINEINDENTPOSITION, line))
		end if
	end if
end procedure

-- Steht das Ende des Blocks schon im Text? Entscheidend ist die erste Zeile
-- darunter, die nicht weiter eingerückt ist als die öffnende Zeile.
function is_block_closed(atom editor, integer opening_line, sequence closing_line)
	integer opening_indentation = send_message(editor, SCI_GETLINEINDENTATION, opening_line)
	for line = opening_line + 1 to send_message(editor, SCI_GETLINECOUNT) - 1 do
		integer indentation = send_message(editor, SCI_GETLINEINDENTATION, line)
		if indentation <= opening_indentation then
			sequence text = read_line(editor, line)
			integer start_state = get_start_state(editor, line)
			if is_block_boundary(text, start_state) then
				return indentation = opening_indentation and is_closing_line(text, start_state, closing_line)
			end if
		end if
	end for
	return 0
end function

-- Öffnet die Zeile über dem Cursor einen Block, wird die neue Zeile eine Stufe
-- weiter eingerückt. Fehlt das Ende des Blocks noch, kommt es darunter.
-- Strg+Z entfernt das eingefügte Ende wieder.
procedure complete_block(atom editor)
	integer line = send_message(editor, SCI_LINEFROMPOSITION, send_message(editor, SCI_GETCURRENTPOS))
	if line = 0 or send_message(editor, SCI_GETLEXER) != SCLEX_CONTAINER then
		return
	end if
	integer opening_line = line - 1
	sequence closing_lines = get_closing_lines(read_line(editor, opening_line), get_start_state(editor, opening_line))
	if length(closing_lines) = 0 or length(trim(read_line(editor, line))) > 0 then
		return
	end if

	integer opening_indentation = send_message(editor, SCI_GETLINEINDENTATION, opening_line)
	send_message(editor, SCI_BEGINUNDOACTION)
	if not is_block_closed(editor, opening_line, closing_lines[$]) then
		sequence line_ending = LINE_ENDINGS[send_message(editor, SCI_GETEOLMODE) + 1]
		-- Dieselbe Einrückung wie die öffnende Zeile, Tabulatoren oder Leerzeichen
		sequence opening_text = read_line(editor, opening_line)
		sequence indentation = opening_text[1..length(opening_text) - length(trim_head(opening_text))]
		sequence text = ""
		for index = 1 to length(closing_lines) do
			text &= line_ending & indentation & closing_lines[index]
		end for
		send_byte_text(editor, SCI_INSERTTEXT, send_message(editor, SCI_GETLINEENDPOSITION, line), text)
	end if
	send_message(editor, SCI_SETLINEINDENTATION, line, opening_indentation + TAB_WIDTH)
	send_message(editor, SCI_GOTOPOS, send_message(editor, SCI_GETLINEINDENTPOSITION, line))
	send_message(editor, SCI_ENDUNDOACTION)
end procedure

-- Das getippte Zeichen aus der Meldung NOTIFY_CHARACTER_ADDED.
public function get_typed_character(atom notification)
	return peek4s(notification + OFFSET_CHARACTER)
end function

-- Erledigt, was den Editor allein betrifft.
-- Titel und Statuszeile aktualisiert das Hauptfenster.
public procedure handle_editor_notification(atom editor, integer notification_code, atom notification)
	if notification_code = NOTIFY_STYLE_NEEDED then
		highlight_until(editor, peek4s(notification + OFFSET_POSITION))

	elsif notification_code = NOTIFY_CHARACTER_ADDED then
		-- Bei CR+LF kommt die Meldung zweimal; das letzte Zeichen zählt.
		if get_typed_character(notification) = '\n' then
			indent_new_line(editor)
			complete_block(editor)
		end if
	end if
end procedure

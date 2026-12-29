-- missing_include.e
-- Erkennt Namen aus der Standardbibliothek, deren Include noch fehlt,
-- und fügt die passende Include-Zeile ein.

include std/sequence.e
include windows_api.e
include text_file.e
include editor.e
include source_scanner.e
include symbol_index.e
include standard_library.e
include app_texts.e

-- Ergebnis: Liste der Einträge LIBRARY_..., oder {} wenn der Name schon
-- bekannt ist oder nicht zur Standardbibliothek gehört.
public function find_missing_symbols(sequence namespace_name, sequence name, integer line_number)
	-- Zuerst die schnelle Prüfung: Die meisten Namen stehen nicht in der Bibliothek.
	sequence library_matches = find_library_symbols(namespace_name, name)
	if length(library_matches) = 0 then
		return {}
	elsif length(find_symbol(namespace_name, name, line_number)) > 0 then
		return {}
	end if
	return library_matches
end function

-- Ergebnis: "std/regex.e oder std/sequence.e"
public function describe_includes(sequence symbols)
	sequence paths = {}
	for index = 1 to length(symbols) do
		paths = append(paths, symbols[index][LIBRARY_INCLUDE])
	end for
	return join(paths, TEXT_OR)
end function

-- Text für die Statuszeile, oder "" wenn kein Include fehlt.
public function get_missing_include_hint(sequence namespace_name, sequence name, integer line_number)
	sequence symbols = find_missing_symbols(namespace_name, name, line_number)
	if length(symbols) = 0 then
		return ""
	end if
	return sprintf(STATUS_MISSING_INCLUDE, {name, describe_includes(symbols)})
end function

-- Fügt die Zeile bei den anderen Includes ein. Der Cursor bleibt im Text stehen.
public procedure insert_include(atom editor, sequence include_path)
	sequence place = find_include_place(get_editor_text(editor))
	sequence new_lines = {"include " & include_path}
	if place[PLACE_NEEDS_BLANK_BEFORE] then
		new_lines = prepend(new_lines, "")
	end if
	if place[PLACE_NEEDS_BLANK_AFTER] then
		new_lines = append(new_lines, "")
	end if
	insert_lines(editor, place[PLACE_LINE], new_lines)
end procedure

constant CALL_SEARCH_LINES = 40   -- so weit oben darf ein mehrzeiliger Aufruf beginnen

-- Ergebnis: siehe find_enclosing_call() in source_scanner.e
public function find_call_at_cursor(atom editor)
	sequence before_cursor = get_lines_before_cursor(editor, CALL_SEARCH_LINES)
	return find_enclosing_call(before_cursor[1], before_cursor[2])
end function

-- Strg+I: für den Namen am Cursor, sonst für den Aufruf, in dem der Cursor steht.
-- Ergebnis: Text für die Statuszeile.
public function add_missing_include(atom owner, atom editor)
	sequence cursor_location = get_cursor_location(editor)
	sequence name = get_word_at_cursor(editor)
	sequence symbols = find_missing_symbols(get_namespace_at_cursor(editor), name, cursor_location[1])
	if length(symbols) = 0 then
		sequence enclosing_call = find_call_at_cursor(editor)
		if length(enclosing_call) > 0 then
			symbols = find_missing_symbols(enclosing_call[1], enclosing_call[2], cursor_location[1])
		end if
	end if
	if length(symbols) = 0 then
		return STATUS_NO_MISSING_INCLUDE
	end if

	integer choice = 1
	if length(symbols) > 1 then
		sequence paths = {}
		for index = 1 to length(symbols) do
			paths = append(paths, symbols[index][LIBRARY_INCLUDE])
		end for
		choice = ask_with_popup_menu(owner, paths, get_screen_position_below_cursor(editor))
		if choice = 0 then
			return ""
		end if
	end if
	insert_include(editor, symbols[choice][LIBRARY_INCLUDE])
	return sprintf(STATUS_INCLUDE_ADDED, {symbols[choice][LIBRARY_INCLUDE]})
end function

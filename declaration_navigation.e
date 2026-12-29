-- declaration_navigation.e
-- F12: springt zur Deklaration des Namens am Cursor, auch in andere Dateien.
-- Strg+F12: zurück zur vorigen Stelle.
-- Alle Sprungfunktionen liefern den Text für die Statuszeile.

include document_tabs.e
include editor.e
include source_scanner.e
include symbol_index.e
include missing_include.e
include app_texts.e

sequence previous_locations = {}   -- Liste aus {Pfad, Zeile}, die neueste zuletzt

-- Neue Dokumente ohne Datei kann man später nicht wiederfinden, sie werden ausgelassen.
procedure remember_location()
	if length(get_active_path()) > 0 then
		sequence cursor_location = get_cursor_location(get_active_editor())
		previous_locations = append(previous_locations, {get_active_path(), cursor_location[1]})
	end if
end procedure

-- Steht der Cursor in einer Include-Zeile, wird die Include-Datei geöffnet.
-- Ergebnis: vollständiger Pfad, oder "" wenn es keine Include-Zeile ist.
function find_include_at_cursor(atom editor)
	sequence source = scan_source(get_current_line(editor))
	if length(source[SOURCE_INCLUDES]) = 0 then
		return ""
	end if
	return find_include_file(source[SOURCE_INCLUDES][1][INCLUDE_PATH], get_active_path())
end function

public function go_to_declaration(atom editor)
	sequence include_file = find_include_at_cursor(editor)
	if length(include_file) > 0 then
		remember_location()
		open_document(include_file)
		return ""
	end if

	sequence name = get_word_at_cursor(editor)
	if length(name) = 0 then
		return STATUS_NO_NAME
	end if
	sequence cursor_location = get_cursor_location(editor)
	sequence symbol = find_symbol(get_namespace_at_cursor(editor), name, cursor_location[1])
	if length(symbol) = 0 then
		sequence hint = get_missing_include_hint(get_namespace_at_cursor(editor), name, cursor_location[1])
		if length(hint) > 0 then
			return hint
		end if
		return sprintf(STATUS_NO_DECLARATION, {name})
	elsif length(symbol[SYMBOL_PATH]) = 0 and symbol[SYMBOL_FIRST_LINE] = 0 then
		return sprintf(STATUS_BUILTIN_NAME, {name})
	end if

	remember_location()
	if length(symbol[SYMBOL_PATH]) > 0 then
		if not open_document(symbol[SYMBOL_PATH]) then
			return ""
		end if
	end if
	go_to_line(get_active_editor(), symbol[SYMBOL_FIRST_LINE])
	find_text(get_active_editor(), name, 1, 1, 0)   -- markiert den Namen
	return ""
end function

-- Springt im aktiven Dokument zu einer Routine und markiert ihren Namen.
public procedure go_to_routine(sequence name, integer line_number)
	remember_location()
	go_to_line(get_active_editor(), line_number)
	find_text(get_active_editor(), name, 1, 1, 0)
end procedure

public function go_back()
	if length(previous_locations) = 0 then
		return STATUS_NO_PREVIOUS_LOCATION
	end if
	sequence location = previous_locations[$]
	previous_locations = previous_locations[1..$-1]
	if open_document(location[1]) then
		go_to_line(get_active_editor(), location[2])
	end if
	return ""
end function

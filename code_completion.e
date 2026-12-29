-- code_completion.e
-- Hilfe beim Tippen im aktiven Dokument:
--   * Vorschlagsliste für angefangene Namen
--   * Parameteranzeige nach der öffnenden Klammer
-- Beides kennt auch Namen der Standardbibliothek, deren Include noch fehlt,
-- und bietet dann an, es einzufügen.

include std/text.e
include std/sort.e
include euphoria/keywords.e as euphoria_words
include windows_api.e
include text_file.e
include syntax_highlighter.e
include source_scanner.e
include symbol_index.e
include standard_library.e
include missing_include.e
include editor.e
include app_texts.e

constant
	MINIMUM_PREFIX_LENGTH = 3,    -- ab so vielen Buchstaben erscheint die Liste von selbst
	MAX_CALL_TIP_WIDTH = 90,

	-- Danach denkt man sich einen neuen Namen aus; Vorschläge würden stören.
	NAMING_WORDS = {"integer", "atom", "sequence", "object", "procedure", "function",
		"type", "constant", "enum", "for", "as", "namespace"}

-- Felder eines Vorschlags
enum
	SUGGESTION_TEXT,      -- so steht er in der Liste
	SUGGESTION_NAME,
	SUGGESTION_INCLUDE    -- "" wenn der Name schon benutzt werden kann

sequence shown_suggestions = {}       -- Inhalt der zuletzt gezeigten Liste
sequence offered_include = ""         -- Include zum zuletzt gewählten Vorschlag
integer is_offer_waiting = 0          -- das Angebot dafür ist noch nicht zu sehen
integer is_call_tip_wanted = 0        -- der Cursor steht in einem Aufruf
integer is_call_tip_covered = 0       -- die Vorschlagsliste hat die Anzeige verdrängt
sequence shown_call_tip = ""

------------------------------------------------------------------------------
-- Vorschlagsliste
------------------------------------------------------------------------------

-- Groß- und Kleinschreibung spielt keine Rolle.
function has_prefix(sequence name, sequence lower_prefix)
	if length(name) < length(lower_prefix) then
		return 0
	end if
	return equal(lower(name[1..length(lower_prefix)]), lower_prefix)
end function

function sort_ignoring_case(sequence names)
	for index = 1 to length(names) do
		names[index] = {lower(names[index]), names[index]}
	end for
	names = sort(names)
	for index = 1 to length(names) do
		names[index] = names[index][2]
	end for
	return names
end function

-- Ergebnis: sortierte Namen ohne Wiederholungen.
function select_names(sequence names, sequence prefix)
	sequence lower_prefix = lower(prefix)
	sequence matching_names = {}
	for index = 1 to length(names) do
		if has_prefix(names[index], lower_prefix) then
			matching_names = append(matching_names, names[index])
		end if
	end for

	matching_names = sort_ignoring_case(matching_names)
	sequence unique_names = {}
	for index = 1 to length(matching_names) do
		if index = 1 then
			unique_names = append(unique_names, matching_names[index])
		elsif not equal(matching_names[index], matching_names[index - 1]) then
			unique_names = append(unique_names, matching_names[index])
		end if
	end for
	return unique_names
end function

function get_symbol_names(sequence symbols)
	sequence names = {}
	for index = 1 to length(symbols) do
		names = append(names, symbols[index][SYMBOL_NAME])
	end for
	return names
end function

-- Namen der Standardbibliothek, die noch ein Include brauchen.
-- known_names können ohne Include benutzt werden und fehlen deshalb hier.
function select_library_suggestions(sequence symbols, sequence prefix, sequence known_names)
	sequence lower_prefix = lower(prefix)
	sequence suggestions = {}
	for index = 1 to length(symbols) do
		sequence name = symbols[index][LIBRARY_NAME]
		if has_prefix(name, lower_prefix) and not find(name, known_names) then
			sequence include_path = symbols[index][LIBRARY_INCLUDE]
			suggestions = append(suggestions, {name & "  (" & include_path & ")", name, include_path})
		end if
	end for
	return suggestions
end function

-- Zuerst kommen die Namen, die man sofort benutzen kann, danach die übrigen
-- der Standardbibliothek. Ergebnis: {Vorschläge, angefangenes Wort}
function find_suggestions(atom editor)
	sequence prefix = get_word_before_cursor(editor)
	sequence namespace_name = get_namespace_at_cursor(editor)
	sequence names = {}
	sequence library = {}
	if length(namespace_name) > 0 then
		names = get_symbol_names(get_namespace_symbols(namespace_name))
		if not find(namespace_name, get_namespaces()) then
			library = get_library_namespace_symbols(namespace_name)
		end if
	else
		sequence cursor_location = get_cursor_location(editor)
		names = get_symbol_names(get_visible_symbols(cursor_location[1]))
			& euphoria_words:keywords & get_namespaces()
		library = get_library_symbols()
	end if

	sequence known_names = select_names(names, prefix)
	sequence suggestions = {}
	for index = 1 to length(known_names) do
		suggestions = append(suggestions, {known_names[index], known_names[index], ""})
	end for
	return {suggestions & select_library_suggestions(library, prefix, known_names), prefix}
end function

function has_suggestion(sequence suggestions, sequence name)
	for index = 1 to length(suggestions) do
		if equal(suggestions[index][SUGGESTION_NAME], name) then
			return 1
		end if
	end for
	return 0
end function

procedure show_suggestions(atom editor, sequence suggestions, sequence prefix)
	if length(suggestions) = 0 then
		return
	end if
	shown_suggestions = suggestions
	sequence texts = {}
	for index = 1 to length(suggestions) do
		texts = append(texts, suggestions[index][SUGGESTION_TEXT])
	end for
	if is_call_tip_open(editor) then
		is_call_tip_covered = 1
	end if
	show_suggestion_list(editor, length(prefix), texts)
end procedure

-- Strg+Leertaste: zeigt die Liste auch bei kurzen oder leeren Wörtern.
public procedure request_suggestions(atom editor)
	sequence suggestions = find_suggestions(editor)
	show_suggestions(editor, suggestions[1], suggestions[2])
end procedure

-- Soll die Liste an dieser Stelle von selbst erscheinen?
function is_suggestion_useful(atom editor, sequence prefix)
	sequence before_cursor = get_lines_before_cursor(editor, 1)
	sequence result = split_into_tokens(before_cursor[1], before_cursor[2])
	sequence tokens = result[1]

	-- Endet die Zeile nicht mit dem Wort, steht der Cursor in einem Text,
	-- einem Kommentar oder einer Zahl.
	if length(tokens) = 0 then
		return 0
	elsif not equal(tokens[$], prefix) then
		return 0
	elsif find("include", tokens) then
		return 0
	elsif length(tokens) > 1 and find(tokens[$-1], NAMING_WORDS) then
		return 0
	end if
	return 1
end function

procedure suggest_while_typing(atom editor)
	sequence prefix = get_word_before_cursor(editor)
	if is_suggestion_list_open(editor) then
		-- Das Wort ist fertig getippt: Liste schließen, damit die
		-- Eingabetaste wieder eine neue Zeile beginnt.
		if has_suggestion(shown_suggestions, prefix) then
			close_suggestion_list(editor)
		end if
	elsif length(prefix) >= MINIMUM_PREFIX_LENGTH and is_suggestion_useful(editor, prefix) then
		sequence suggestions = find_suggestions(editor)
		if not has_suggestion(suggestions[1], prefix) then
			show_suggestions(editor, suggestions[1], prefix)
		end if
	end if
end procedure

procedure suggest_after_namespace(atom editor)
	sequence namespace_name = get_namespace_at_cursor(editor)
	if not is_suggestion_useful(editor, ":") then
		return
	elsif find(namespace_name, get_namespaces())
	or length(get_library_namespace_symbols(namespace_name)) > 0 then
		request_suggestions(editor)
	end if
end procedure

-- Ist das Wort fertig getippt, fehlt aber sein Include? Ergebnis: Hinweis oder "".
function get_typing_hint(atom editor)
	sequence name = get_word_before_cursor(editor)
	if length(name) < MINIMUM_PREFIX_LENGTH or not is_suggestion_useful(editor, name) then
		return ""
	end if
	sequence cursor_location = get_cursor_location(editor)
	return get_missing_include_hint(get_namespace_at_cursor(editor), name, cursor_location[1])
end function

------------------------------------------------------------------------------
-- Angebot, das fehlende Include einzufügen
------------------------------------------------------------------------------

-- Bei bekannten Namen fügt Scintilla den Vorschlag selbst ein. Bei den anderen
-- steht die Include-Datei mit in der Liste und darf nicht in den Text.
public procedure handle_suggestion_accepted(atom editor, sequence accepted_text)
	for index = 1 to length(shown_suggestions) do
		sequence suggestion = shown_suggestions[index]
		if equal(suggestion[SUGGESTION_TEXT], accepted_text) then
			if length(suggestion[SUGGESTION_INCLUDE]) > 0 then
				complete_word(editor, suggestion[SUGGESTION_NAME])
				-- Scintilla schließt gerade die Vorschlagsliste. Das Angebot
				-- erscheint deshalb erst in handle_cursor_moved().
				offered_include = suggestion[SUGGESTION_INCLUDE]
				is_offer_waiting = 1
			end if
			return
		end if
	end for
end procedure

public procedure handle_offer_accepted(atom editor)
	insert_include(editor, offered_include)
end procedure

------------------------------------------------------------------------------
-- Parameteranzeige
------------------------------------------------------------------------------

-- Wo steht der Parameter in der Signatur?
-- Ergebnis: {erstes Zeichen, letztes Zeichen}, oder {} wenn es ihn nicht gibt.
public function find_parameter_range(sequence signature, integer parameter_number)
	integer first = find('(', signature) + 1
	integer current_number = 1
	integer depth = 0
	integer is_inside_text = 0
	for position = first to length(signature) do
		integer character = signature[position]
		if character = '"' then
			is_inside_text = not is_inside_text
		elsif is_inside_text then
			-- Klammern und Kommas in Texten zählen nicht.
		elsif depth = 0 and (character = ',' or character = ')') then
			if current_number = parameter_number then
				if position = first then
					return {}   -- leere Parameterliste
				end if
				return {first, position - 1}
			end if
			current_number += 1
			first = position + 2   -- Komma und Leerzeichen überspringen
		elsif find(character, "({[") then
			depth += 1
		elsif find(character, ")}]") then
			depth -= 1
		end if
	end for
	return {}
end function

procedure hide_call_tip(atom editor)
	is_call_tip_wanted = 0
	is_call_tip_covered = 0
	close_call_tip(editor)
end procedure

-- Zeigt die Parameter des Aufrufs, in dem der Cursor steht.
public procedure update_call_tip(atom editor)
	sequence enclosing_call = find_call_at_cursor(editor)
	if length(enclosing_call) = 0 then
		hide_call_tip(editor)
		return
	end if
	sequence cursor_location = get_cursor_location(editor)
	sequence symbol = find_symbol(enclosing_call[1], enclosing_call[2], cursor_location[1])
	sequence missing_symbols = find_missing_symbols(enclosing_call[1], enclosing_call[2], cursor_location[1])
	sequence signature = ""
	if length(symbol) > 0 then
		signature = symbol[SYMBOL_SIGNATURE]
	elsif length(missing_symbols) > 0 then
		signature = missing_symbols[1][LIBRARY_SIGNATURE]
	end if
	if length(signature) = 0 then
		hide_call_tip(editor)   -- unbekannt, oder eine Variable und keine Routine
		return
	end if

	sequence call_tip = wrap_text(signature, MAX_CALL_TIP_WIDTH)
	if length(missing_symbols) > 0 then
		call_tip &= '\n' & sprintf(CALL_TIP_MISSING_INCLUDE, {describe_includes(missing_symbols)})
	end if

	is_call_tip_wanted = 1
	is_call_tip_covered = 0
	if not is_call_tip_open(editor) or not equal(call_tip, shown_call_tip) then
		shown_call_tip = call_tip
		show_call_tip(editor, call_tip)
	end if
	highlight_call_tip(editor, find_parameter_range(signature, enclosing_call[3]))
end procedure

-- Nach dem Einfügen eines Includes: Der Hinweis darauf soll verschwinden.
public procedure refresh_call_tip(atom editor)
	if is_call_tip_wanted then
		update_call_tip(editor)
	end if
end procedure

------------------------------------------------------------------------------
-- Ereignisse aus dem Hauptfenster
------------------------------------------------------------------------------

-- Ergebnis: Hinweis für die Statuszeile, oder "".
public function handle_typed_character(atom editor, integer character)
	is_offer_waiting = 0
	if is_word_character(character) then
		suggest_while_typing(editor)
		return get_typing_hint(editor)
	elsif character = ':' then
		suggest_after_namespace(editor)
	elsif character = '(' or character = ',' or (character = ')' and is_call_tip_wanted) then
		update_call_tip(editor)
	end if
	return ""
end function

public procedure handle_cursor_moved(atom editor)
	if is_offer_waiting then
		is_offer_waiting = 0
		show_offer(editor, sprintf(OFFER_INCLUDE, {offered_include}))
		return
	end if
	if not is_call_tip_wanted or is_suggestion_list_open(editor) then
		return
	elsif is_call_tip_open(editor) or is_call_tip_covered then
		update_call_tip(editor)
	else
		is_call_tip_wanted = 0   -- mit Esc geschlossen: nicht wieder öffnen
	end if
end procedure

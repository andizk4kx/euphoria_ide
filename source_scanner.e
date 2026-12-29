-- source_scanner.e
-- Findet in Euphoria-Quelltext alles, was einen Namen bekommt: Routinen,
-- Parameter, Variablen, Konstanten und Includes. Grundlage der Vorschläge.
--
-- Der Quelltext ist beim Tippen meistens unvollständig. Deshalb wird nicht
-- streng geprüft, sondern jede Zeile einzeln betrachtet: Beginnt sie mit einer
-- Deklaration, wird diese gelesen, sonst wird die Zeile übersprungen.
-- Wie syntax_highlighter.e kennt dieses Modul keine Fenster und ist einzeln
-- testbar (siehe tests\test_source_scanner.ex).

include syntax_highlighter.e
include text_file.e
include euphoria/keywords.e as euphoria_words

-- Felder eines Symbols
public enum
	SYMBOL_NAME,
	SYMBOL_SCOPE,       -- SCOPE_...
	SYMBOL_SIGNATURE,   -- "function add(integer a, integer b)", sonst ""
	SYMBOL_FIRST_LINE,  -- sichtbar ab dieser Zeile ...
	SYMBOL_LAST_LINE    -- ... bis zu dieser; 0 = bis zum Dateiende

public enum
	SCOPE_LOCAL,        -- nur in dieser Datei oder Routine
	SCOPE_EXPORT,       -- auch in Dateien, die diese Datei einbinden
	SCOPE_PUBLIC,       -- wie export, wird aber mit "public include" weitergereicht
	SCOPE_GLOBAL        -- überall

-- Felder eines Includes
public enum
	INCLUDE_PATH,       -- wie im Quelltext angegeben
	INCLUDE_NAMESPACE,  -- Name hinter "as", sonst ""
	INCLUDE_IS_PUBLIC

-- Felder des Ergebnisses von scan_source()
public enum
	SOURCE_NAMESPACE,   -- Name hinter "namespace", sonst ""
	SOURCE_INCLUDES,
	SOURCE_SYMBOLS

constant
	SCOPE_WORDS = {"export", "public", "global", "override"},
	SCOPE_OF_WORD = {SCOPE_EXPORT, SCOPE_PUBLIC, SCOPE_GLOBAL, SCOPE_GLOBAL},
	ROUTINE_WORDS = {"procedure", "function", "type"},
	BUILTIN_TYPES = {"integer", "atom", "sequence", "object"},
	DECLARATION_WORDS = SCOPE_WORDS & ROUTINE_WORDS & BUILTIN_TYPES &
		{"constant", "enum", "for", "include", "namespace", "end"}

------------------------------------------------------------------------------
-- Zerlegen in Wörter und Zeichen
------------------------------------------------------------------------------

function is_identifier(sequence token)
	if length(token) = 0 then
		return 0
	end if
	return is_word_character(token[1]) and not is_digit(token[1])
end function

function is_keyword(sequence token)
	return find(token, euphoria_words:keywords) > 0
end function

-- Ein Name, den man selbst vergeben kann.
function is_name(sequence token)
	return is_identifier(token) and not is_keyword(token)
end function

function is_space(integer character)
	return character = ' ' or character = '\t'
end function

-- Zerlegt eine Zeile. Kommentare fallen weg, "Texte" bleiben ein Stück.
-- Ergebnis: {Liste der Stücke, Zustand am Zeilenende}
public function split_into_tokens(sequence line, integer start_state)
	sequence highlighted = highlight_line(line, start_state)
	sequence styles = highlighted[1]
	sequence tokens = {}
	integer position = 1
	while position <= length(line) do
		integer last = position
		integer style = styles[position]
		if style = STYLE_COMMENT or style = STYLE_STRING or style = STYLE_NUMBER then
			while last < length(line) and styles[last + 1] = style do
				last += 1
			end while
		elsif is_word_character(line[position]) then
			last = find_word_end(line, position)
		end if
		if style = STYLE_STRING and not find(line[position], "\"'`") then
			-- Fortsetzung eines mehrzeiligen Textes: als Text kenntlich machen
			tokens = append(tokens, '`' & line[position..last])
		elsif style != STYLE_COMMENT and not is_space(line[position]) then
			tokens = append(tokens, line[position..last])
		end if
		position = last + 1
	end while
	return {tokens, highlighted[2]}
end function

------------------------------------------------------------------------------
-- Lesen des Quelltextes, Stück für Stück über Zeilen hinweg
------------------------------------------------------------------------------

sequence source_lines = {}
integer line_number = 0
integer line_state = STATE_NORMAL    -- Zustand am Ende der aktuellen Zeile
sequence line_tokens = {}
integer token_index = 0

procedure read_line_tokens()
	sequence result = split_into_tokens(source_lines[line_number], line_state)
	line_tokens = result[1]
	line_state = result[2]
	token_index = 1
end procedure

-- Das nächste Stück, ohne es zu verbrauchen. "" am Ende des Quelltextes.
function peek_token()
	while token_index > length(line_tokens) do
		if line_number >= length(source_lines) then
			return ""
		end if
		line_number += 1
		read_line_tokens()
	end while
	return line_tokens[token_index]
end function

function read_token()
	sequence token = peek_token()
	token_index += 1
	return token
end function

------------------------------------------------------------------------------
-- Deklarationen
------------------------------------------------------------------------------

sequence symbols = {}
sequence includes = {}
sequence file_namespace = ""
integer first_routine_symbol = 0    -- 0 = außerhalb einer Routine

procedure add_symbol(sequence name, integer scope, sequence signature = "")
	symbols = append(symbols, {name, scope, signature, line_number, 0})
end procedure

-- Bei "end function" usw. verlieren Parameter und Variablen der Routine ihre Gültigkeit.
procedure close_routine()
	if first_routine_symbol > 0 then
		for index = first_routine_symbol to length(symbols) do
			symbols[index][SYMBOL_LAST_LINE] = line_number
		end for
		first_routine_symbol = 0
	end if
end procedure

-- Überspringt den Wert hinter "=". Er endet beim Komma, bei der schließenden
-- Klammer der Parameterliste oder dort, wo eine neue Anweisung beginnt:
-- Zwei Werte ohne Operator dazwischen können nicht zusammengehören.
-- Ergebnis: der übersprungene Text.
function skip_value()
	sequence value_text = ""
	integer depth = 0
	integer previous_was_value = 0
	while 1 do
		sequence token = peek_token()
		if length(token) = 0 then
			exit
		end if

		integer is_opening = find(token[1], "({[") > 0
		integer is_closing = find(token[1], ")}]") > 0
		integer is_value = is_word_character(token[1]) or find(token[1], "\"'`#$") > 0
		if is_value and find(token, OPERATOR_WORDS) then
			is_value = 0
		end if

		if depth = 0 then
			if is_closing or equal(token, ",") then
				exit
			elsif is_value and (previous_was_value or is_keyword(token)) then
				exit
			end if
		end if

		if is_opening then
			depth += 1
		elsif is_closing then
			depth -= 1
		end if
		if is_value and previous_was_value then
			value_text &= ' '
		end if
		value_text &= token
		previous_was_value = is_value or is_closing
		read_token()
	end while
	return value_text
end function

-- Liest "a = 1, b, c = {2, 3}" hinter integer, constant oder enum.
procedure read_name_list(integer scope)
	while is_name(peek_token()) do
		add_symbol(read_token(), scope)
		if equal(peek_token(), "=") then
			read_token()
			skip_value()
		end if
		if not equal(peek_token(), ",") then
			exit
		end if
		read_token()
	end while
end procedure

-- Liest "(integer a, types:number b = 1)".
-- Ergebnis: {Text der Parameterliste, Namen der Parameter}
function read_parameters()
	sequence text = "("
	sequence names = {}
	if not equal(peek_token(), "(") then
		return {"", {}}
	end if
	read_token()

	sequence previous_token = "("
	while 1 do
		sequence token = peek_token()
		if length(token) = 0 or equal(token, ")") then
			read_token()
			exit
		elsif is_keyword(token) then
			exit   -- die Klammer fehlt noch, hier beginnt schon die nächste Anweisung
		end if
		read_token()

		if equal(token, "=") then
			text &= " = " & skip_value()
		elsif equal(token, ",") then
			text &= ", "
		elsif is_identifier(token) and is_identifier(previous_token) then
			-- Zwei Namen hintereinander: Typ und Parametername
			text &= ' ' & token
			names = append(names, token)
		else
			text &= token
		end if
		previous_token = token
	end while
	return {text & ")", names}
end function

procedure read_routine(sequence routine_word, integer scope)
	close_routine()   -- falls das "end" der vorigen Routine noch fehlt
	if not is_name(peek_token()) then
		return
	end if
	sequence name = read_token()
	integer declaration_line = line_number
	sequence parameters = read_parameters()

	add_symbol(name, scope, routine_word & ' ' & name & parameters[1])
	symbols[$][SYMBOL_FIRST_LINE] = declaration_line
	first_routine_symbol = length(symbols) + 1
	for index = 1 to length(parameters[2]) do
		add_symbol(parameters[2][index], SCOPE_LOCAL)
		symbols[$][SYMBOL_FIRST_LINE] = declaration_line
	end for
end procedure

procedure read_enum(integer scope)
	if equal(peek_token(), "type") then
		read_token()
		sequence name = read_token()
		add_symbol(name, scope, "type " & name & "(object x)")
	end if
	if equal(peek_token(), "by") then
		read_token()
		skip_value()
	end if
	read_name_list(scope)
end procedure

-- Der Pfad enthält / und . und wird deshalb direkt aus der Zeile gelesen.
procedure read_include(integer scope)
	sequence line = source_lines[line_number]
	integer position = match("include", line) + length("include")
	while position <= length(line) and is_space(line[position]) do
		position += 1
	end while
	if position > length(line) then
		return
	end if

	integer path_end = length(line)
	if line[position] = '"' then
		position += 1
		integer closing_quote = find('"', line, position)
		if closing_quote > 0 then
			path_end = closing_quote - 1
		end if
	else
		for index = position to length(line) do
			if is_space(line[index]) then
				path_end = index - 1
				exit
			end if
		end for
	end if

	sequence include_namespace = ""
	integer as_index = find("as", line_tokens)
	if as_index > 0 and as_index < length(line_tokens) then
		include_namespace = line_tokens[as_index + 1]
	end if
	includes = append(includes, {line[position..path_end], include_namespace, scope = SCOPE_PUBLIC})
	token_index = length(line_tokens) + 1
end procedure

procedure read_declaration()
	integer scope = SCOPE_LOCAL
	sequence token = read_token()
	integer scope_index = find(token, SCOPE_WORDS)
	if scope_index > 0 then
		scope = SCOPE_OF_WORD[scope_index]
		token = read_token()
	end if

	if find(token, ROUTINE_WORDS) then
		read_routine(token, scope)
	elsif equal(token, "end") then
		if find(peek_token(), ROUTINE_WORDS) then
			close_routine()
		end if
	elsif equal(token, "include") then
		read_include(scope)
	elsif equal(token, "namespace") then
		file_namespace = read_token()
	elsif equal(token, "constant") then
		read_name_list(scope)
	elsif equal(token, "enum") then
		read_enum(scope)
	elsif equal(token, "for") then
		if is_name(peek_token()) then
			add_symbol(read_token(), SCOPE_LOCAL)
		end if
	elsif is_name(token) then
		-- "integer count" oder ein eigener Typ: "number count", "types:number count"
		if equal(peek_token(), ":") then
			read_token()
			read_token()
		end if
		read_name_list(scope)
	end if
end procedure

-- Schnelle Vorprüfung, damit nicht jede Zeile zerlegt werden muss.
-- Eine Deklaration beginnt mit einem bestimmten Schlüsselwort
-- oder mit zwei Namen hintereinander (Typ und Variablenname).
function can_be_declaration(sequence line)
	integer first = 1
	while first <= length(line) and is_space(line[first]) do
		first += 1
	end while
	if first > length(line) then
		return 0
	elsif not is_word_character(line[first]) then
		return 0
	end if

	integer last = find_word_end(line, first)
	sequence word = line[first..last]
	if find(word, DECLARATION_WORDS) then
		return 1
	elsif is_keyword(word) then
		return 0
	end if

	integer next = last + 1
	if next < length(line) and line[next] = ':' then
		next = find_word_end(line, next) + 1   -- Namensraum vor dem Typ
	end if
	if next >= length(line) then
		return 0
	elsif not is_space(line[next]) then
		return 0
	end if
	while next < length(line) and is_space(line[next]) do
		next += 1
	end while
	return is_word_character(line[next]) and not is_digit(line[next])
end function

-- Nur in solchen Zeilen kann ein mehrzeiliger Kommentar oder Text beginnen.
function can_change_state(sequence line)
	if match("/*", line) then
		return 1
	elsif find('`', line) then
		return 1
	end if
	return match("\"\"\"", line) > 0
end function

------------------------------------------------------------------------------
-- Aufruf am Cursor
------------------------------------------------------------------------------

-- Findet die Routine, in deren Klammern der Text endet.
-- Beispiel: "x = find(1, {2, " -> {"", "find", 2}
-- Ergebnis: {Namensraum, Name, Nummer des Parameters}, oder {} wenn keine Klammer offen ist.
public function find_enclosing_call(sequence text, integer start_state)
	sequence open_brackets = {}   -- je offener Klammer: {Namensraum, Name, Nummer}
	sequence lines = split_lines(text)
	integer state = start_state
	sequence last_tokens = {"", "", "", ""}

	for line_index = 1 to length(lines) do
		sequence result = split_into_tokens(lines[line_index], state)
		state = result[2]
		for index = 1 to length(result[1]) do
			sequence token = result[1][index]
			if find(token[1], "({[") and length(token) = 1 then
				sequence bracket = {"", "", 1}
				integer is_call = token[1] = '(' and is_name(last_tokens[4])
				if is_call and not find(last_tokens[3], ROUTINE_WORDS) then
					bracket[2] = last_tokens[4]
					if equal(last_tokens[3], ":") then
						bracket[1] = last_tokens[2]
					end if
				end if
				open_brackets = append(open_brackets, bracket)
			elsif find(token[1], ")}]") then
				if length(open_brackets) > 0 then
					open_brackets = open_brackets[1..$-1]
				end if
			elsif token[1] = ',' then
				if length(open_brackets) > 0 then
					open_brackets[$][3] += 1
				end if
			elsif is_keyword(token) and not find(token, OPERATOR_WORDS) then
				open_brackets = {}   -- eine neue Anweisung hat begonnen
			end if
			last_tokens = last_tokens[2..4] & {token}
		end for
	end for

	for index = length(open_brackets) to 1 by -1 do
		if length(open_brackets[index][2]) > 0 then
			return open_brackets[index]
		end if
	end for
	return {}
end function

------------------------------------------------------------------------------
-- Platz für eine neue Include-Zeile
------------------------------------------------------------------------------

-- Felder des Ergebnisses von find_include_place()
public enum
	PLACE_LINE,                 -- vor dieser Zeile (ab 1 gezählt) einfügen
	PLACE_NEEDS_BLANK_BEFORE,   -- Leerzeile davor nötig
	PLACE_NEEDS_BLANK_AFTER     -- Leerzeile danach nötig

function is_blank(sequence line)
	for index = 1 to length(line) do
		if not is_space(line[index]) then
			return 0
		end if
	end for
	return 1
end function

-- Der Platz ist hinter dem letzten Include am Dateianfang. Gibt es dort keins,
-- dann hinter dem ersten Kommentarblock, "namespace" und "with"/"without".
-- Includes in ifdef-Blöcken zählen nicht, sie gelten nur unter einer Bedingung.
public function find_include_place(sequence source_text)
	sequence lines = split_lines(source_text)
	integer last_include = 0
	integer header_end = 0
	integer is_first_comment = 1   -- noch im ersten Kommentarblock
	integer ifdef_depth = 0
	integer state = STATE_NORMAL

	for index = 1 to length(lines) do
		sequence result = split_into_tokens(lines[index], state)
		sequence tokens = result[1]
		integer is_inside_comment = state != STATE_NORMAL
		state = result[2]

		if index = 1 and match("#!", lines[index]) = 1 then
			header_end = index   -- Startzeile für Unix
		elsif length(tokens) = 0 then
			if is_blank(lines[index]) and not is_inside_comment then
				is_first_comment = is_first_comment and header_end = 0
			elsif is_first_comment and ifdef_depth = 0 then
				header_end = index
			end if
		elsif equal(tokens[1], "ifdef") then
			ifdef_depth += not find("end", tokens)   -- auch einzeilig möglich
			is_first_comment = 0
		elsif ifdef_depth > 0 then
			if equal(tokens[1], "end") and find("ifdef", tokens) then
				ifdef_depth -= 1
			end if
		elsif find("include", tokens) = 1
		or (find("include", tokens) = 2 and find(tokens[1], SCOPE_WORDS)) then
			last_include = index
			is_first_comment = 0
		elsif find(tokens[1], {"namespace", "with", "without"}) then
			header_end = index
			is_first_comment = 0
		else
			exit   -- hier beginnt das eigentliche Programm
		end if
	end for

	if last_include > 0 then
		return {last_include + 1, 0, 0}
	end if
	integer needs_blank_after = 0
	if header_end < length(lines) then
		needs_blank_after = not is_blank(lines[header_end + 1])
	end if
	return {header_end + 1, header_end > 0, needs_blank_after}
end function

-- Ergebnis: siehe SOURCE_...
public function scan_source(sequence source_text)
	source_lines = split_lines(source_text)
	line_number = 0
	line_state = STATE_NORMAL
	symbols = {}
	includes = {}
	file_namespace = ""
	first_routine_symbol = 0

	line_tokens = {}
	token_index = 1
	while line_number < length(source_lines) do
		-- Hat die letzte Deklaration bis in diese Zeile hineingelesen, ohne
		-- etwas davon zu verbrauchen, dann beginnt hier eine neue Anweisung.
		integer is_line_already_read = (token_index = 1 and length(line_tokens) > 0)
		if not is_line_already_read then
			line_number += 1
			line_tokens = {}
		end if

		sequence line = source_lines[line_number]
		if not is_line_already_read and (line_state != STATE_NORMAL or can_change_state(line)) then
			read_line_tokens()
			is_line_already_read = 1
		end if

		if can_be_declaration(line) then
			if not is_line_already_read then
				read_line_tokens()
			end if
			if length(line_tokens) > 0 then
				read_declaration()
			end if
		else
			line_tokens = {}   -- Zeile ohne Deklaration: erledigt
		end if
	end while

	return {file_namespace, includes, symbols}
end function

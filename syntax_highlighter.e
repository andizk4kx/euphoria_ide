-- syntax_highlighter.e
-- Zerlegt Euphoria-Quelltext in farbige Bestandteile.
-- Dieses Modul kennt weder Fenster noch Scintilla und ist deshalb
-- einzeln testbar (siehe tests\test_syntax_highlighter.ex).

include euphoria/keywords.e as euphoria_words

-- Arten von Text. Die Farben dazu stehen in color_settings.e.
public constant
	STYLE_NORMAL   = 0,
	STYLE_COMMENT  = 1,
	STYLE_STRING   = 2,
	STYLE_NUMBER   = 3,
	STYLE_KEYWORD  = 4,
	STYLE_BUILTIN  = 5,
	STYLE_OPERATOR = 6,

	-- Klammerpaare bekommen je nach Verschachtelung abwechselnd diese Stile.
	STYLE_BRACKET_1 = 7,
	STYLE_BRACKET_2 = 8,
	STYLE_BRACKET_3 = 9,
	BRACKET_STYLES = {STYLE_BRACKET_1, STYLE_BRACKET_2, STYLE_BRACKET_3},

	-- Schlüsselwörter, die innerhalb eines Ausdrucks stehen
	OPERATOR_WORDS = {"and", "or", "xor", "not"}

-- Zustand am Zeilenende: Was läuft in der nächsten Zeile weiter?
public constant
	STATE_NORMAL        = 0,
	STATE_BLOCK_COMMENT = 1,  -- /* ... */
	STATE_RAW_STRING    = 2,  -- ` ... `
	STATE_TRIPLE_STRING = 3   -- """ ... """

constant
	STATE_TERMINATORS = {"*/", "`", "\"\"\""},
	STATE_STYLES = {STYLE_COMMENT, STYLE_STRING, STYLE_STRING}

public function is_digit(integer character)
	return character >= '0' and character <= '9'
end function

public function is_word_character(integer character)
	return (character >= 'a' and character <= 'z')
		or (character >= 'A' and character <= 'Z')
		or is_digit(character)
		or character = '_'
end function

-- Zeichen an der Position, oder 0 hinter dem Zeilenende.
function character_at(sequence line, integer position)
	if position > length(line) then
		return 0
	end if
	return line[position]
end function

function starts_with_at(sequence line, integer position, sequence text)
	integer last = position + length(text) - 1
	if last > length(line) then
		return 0
	end if
	return equal(line[position..last], text)
end function

public function find_word_end(sequence line, integer start)
	integer position = start
	while is_word_character(character_at(line, position + 1)) do
		position += 1
	end while
	return position
end function

-- "..." und '...' enden spätestens am Zeilenende. \ schützt das nächste Zeichen.
function find_quote_end(sequence line, integer start)
	integer quote = line[start]
	integer position = start + 1
	while position <= length(line) do
		if line[position] = '\\' then
			position += 1
		elsif line[position] = quote then
			return position
		end if
		position += 1
	end while
	return length(line)
end function

-- Erkennt 12, 1_000, 3.14, 1.5e-10, #FF, 0xFF, 0b101. Bei 1..5 endet die Zahl vor "..".
function find_number_end(sequence line, integer start)
	if line[start] = '#' or (line[start] = '0' and find(character_at(line, start + 1), "xXbBtTdD")) then
		return find_word_end(line, start)
	end if

	integer position = start
	integer has_decimal_point = (line[start] = '.')
	while 1 do
		integer next_character = character_at(line, position + 1)
		if is_word_character(next_character) then
			position += 1
		elsif next_character = '.' and not has_decimal_point and character_at(line, position + 2) != '.' then
			has_decimal_point = 1
			position += 1
		elsif find(next_character, "+-") and find(line[position], "eE") and is_digit(character_at(line, position + 2)) then
			position += 1
		else
			return position
		end if
	end while
end function

function get_word_style(sequence word)
	if find(word, euphoria_words:keywords) then
		return STYLE_KEYWORD
	elsif find(word, euphoria_words:builtins) then
		return STYLE_BUILTIN
	end if
	return STYLE_NORMAL
end function

-- Bestimmt den Stil für jedes Zeichen einer Zeile.
-- start_state: Zustand am Ende der vorherigen Zeile.
-- Ergebnis: {Liste der Stile, Zustand am Zeilenende}
public function highlight_line(sequence line, integer start_state)
	sequence styles = repeat(STYLE_NORMAL, length(line))
	integer state = start_state
	integer position = 1      -- Anfang des aktuellen Bestandteils
	integer search_from = 1   -- ab hier wird das Ende eines mehrzeiligen Bestandteils gesucht

	while position <= length(line) do
		integer character = line[position]
		integer last = position
		integer style = STYLE_NORMAL

		if state != STATE_NORMAL then
			sequence terminator = STATE_TERMINATORS[state]
			integer found = match(terminator, line, search_from)
			style = STATE_STYLES[state]
			if found then
				last = found + length(terminator) - 1
				state = STATE_NORMAL
			else
				last = length(line)
			end if

		elsif starts_with_at(line, position, "/*") then
			state = STATE_BLOCK_COMMENT
			search_from = position + 2
			continue

		elsif starts_with_at(line, position, "\"\"\"") then
			state = STATE_TRIPLE_STRING
			search_from = position + 3
			continue

		elsif character = '`' then
			state = STATE_RAW_STRING
			search_from = position + 1
			continue

		elsif starts_with_at(line, position, "--") or (position = 1 and starts_with_at(line, 1, "#!")) then
			style = STYLE_COMMENT
			last = length(line)

		elsif character = '"' or character = '\'' then
			style = STYLE_STRING
			last = find_quote_end(line, position)

		elsif is_digit(character) or character = '#'
		or (character = '.' and is_digit(character_at(line, position + 1))) then
			style = STYLE_NUMBER
			last = find_number_end(line, position)

		elsif is_word_character(character) then
			last = find_word_end(line, position)
			style = get_word_style(line[position..last])

		elsif starts_with_at(line, position, "..") then
			style = STYLE_OPERATOR
			last = position + 1

		elsif character = '?' then
			style = STYLE_BUILTIN

		elsif find(character, "+-*/=<>!&(){}[],.:;$|~") then
			style = STYLE_OPERATOR
		end if

		styles[position..last] = style
		position = last + 1
	end while

	return {styles, state}
end function

function get_bracket_style(integer depth)
	return BRACKET_STYLES[remainder(depth - 1, length(BRACKET_STYLES)) + 1]
end function

-- Färbt Klammern paarweise: Öffnende und schließende bekommen denselben Stil.
-- styles: Ergebnis von highlight_line() für diese Zeile.
-- start_depth: Anzahl der offenen Klammern am Ende der vorherigen Zeile.
-- Ergebnis: {neue Liste der Stile, offene Klammern am Zeilenende}
public function color_brackets(sequence line, sequence styles, integer start_depth)
	integer depth = start_depth
	integer position = 1
	while position <= length(line) do
		if styles[position] = STYLE_OPERATOR then
			if find(line[position], "({[") then
				depth += 1
				styles[position] = get_bracket_style(depth)
			elsif find(line[position], ")}]") and depth > 0 then
				styles[position] = get_bracket_style(depth)
				depth -= 1
			end if
		elsif styles[position] = STYLE_KEYWORD then
			-- Mit einem Schlüsselwort beginnt eine neue Anweisung. Vergessene
			-- Klammern davor sollen den restlichen Text nicht verfärben.
			integer word_end = find_word_end(line, position)
			if not find(line[position..word_end], OPERATOR_WORDS) then
				depth = 0
			end if
			position = word_end
		end if
		position += 1
	end while
	return {styles, depth}
end function

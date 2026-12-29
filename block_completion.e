-- block_completion.e
-- Erkennt, ob eine Zeile einen Block öffnet, und kennt die Zeilen, die ihn
-- schließen, z.B. "for index = 1 to 10 do" -> "end for".
-- Dieses Modul bearbeitet nur Text und kennt keinen Editor; es ist einzeln
-- testbar (siehe tests\test_block_completion.ex).

include syntax_highlighter.e
include source_scanner.e

constant
	-- {erstes Wort, letztes Wort, schließende Zeilen}
	STATEMENT_BLOCKS = {
		{"for",    "do",   {"end for"}},
		{"while",  "do",   {"end while"}},
		{"loop",   "do",   {"\tuntil ", "end loop"}},
		{"if",     "then", {"end if"}},
		{"ifdef",  "then", {"end ifdef"}},
		{"switch", "do",   {"end switch"}}
	},
	ROUTINE_WORDS = {"function", "procedure", "type"},
	SCOPE_WORDS = {"export", "public", "global", "override"},

	-- Diese Wörter stehen auf gleicher Höhe wie der Anfang ihres Blocks,
	-- beenden ihn aber nicht.
	MIDDLE_WORDS = {"else", "elsif", "elsedef", "elsifdef", "case"}

-- Schließt die letzte Klammer der Zeile alle geöffneten?
function has_complete_parameter_list(sequence tokens)
	integer depth = 0
	for index = 1 to length(tokens) do
		if equal(tokens[index], "(") then
			depth += 1
		elsif equal(tokens[index], ")") then
			depth -= 1
		end if
	end for
	return depth = 0 and equal(tokens[$], ")")
end function

-- line_state: Zustand am Anfang der Zeile (STATE_...).
-- Ergebnis: Liste der Zeilen, die den Block schließen, relativ zur Einrückung
-- der öffnenden Zeile. {} wenn die Zeile keinen Block öffnet.
public function get_closing_lines(sequence line, integer line_state)
	sequence result = split_into_tokens(line, line_state)
	sequence tokens = result[1]
	if result[2] != STATE_NORMAL then
		return {}   -- ein mehrzeiliger Text oder Kommentar läuft weiter
	end if
	if length(tokens) > 0 and find(tokens[1], SCOPE_WORDS) then
		tokens = tokens[2..$]
	end if
	if length(tokens) = 0 then
		return {}
	end if

	if find(tokens[1], ROUTINE_WORDS) then
		if has_complete_parameter_list(tokens) then
			return {"end " & tokens[1]}
		end if
		return {}
	end if
	for index = 1 to length(STATEMENT_BLOCKS) do
		sequence block = STATEMENT_BLOCKS[index]
		if equal(tokens[1], block[1]) and equal(tokens[$], block[2]) then
			return block[3]
		end if
	end for
	return {}
end function

-- Leere Zeilen, Kommentare und z.B. "else" sagen nichts darüber, wo ein Block endet.
public function is_block_boundary(sequence line, integer line_state)
	sequence result = split_into_tokens(line, line_state)
	sequence tokens = result[1]
	if length(tokens) = 0 then
		return 0
	end if
	return not find(tokens[1], MIDDLE_WORDS)
end function

-- Beginnt die Zeile mit derselben Anweisung wie closing_line, z.B. "end for"?
public function is_closing_line(sequence line, integer line_state, sequence closing_line)
	sequence line_result = split_into_tokens(line, line_state)
	sequence closing_result = split_into_tokens(closing_line, STATE_NORMAL)
	sequence line_tokens = line_result[1]
	sequence closing_tokens = closing_result[1]
	if length(line_tokens) < length(closing_tokens) then
		return 0
	end if
	return equal(line_tokens[1..length(closing_tokens)], closing_tokens)
end function

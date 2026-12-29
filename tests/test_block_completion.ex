-- test_block_completion.ex
-- Prüft das Erkennen von Blöcken. Aufruf: eui test_block_completion.ex

include ../syntax_highlighter.e
include ../block_completion.e

integer failure_count = 0

procedure check(sequence test_name, object actual, object expected)
	if not equal(actual, expected) then
		failure_count += 1
		printf(1, "FEHLER bei: %s\n", {test_name})
		? actual
	end if
end procedure

procedure check_block(sequence line, sequence expected_closing_lines)
	check(line, get_closing_lines(line, STATE_NORMAL), expected_closing_lines)
end procedure

check_block("for index = 1 to 10 do", {"end for"})
check_block("\twhile x < 3 do   -- Kommentar", {"end while"})
check_block("loop do", {"\tuntil ", "end loop"})
check_block("if (x = 1)then", {"end if"})
check_block("ifdef WINDOWS then", {"end ifdef"})
check_block("switch name with fallthru do", {"end switch"})
check_block("function add(integer a, integer b = max({1, 2}))", {"end function"})
check_block("public procedure show()", {"end procedure"})
check_block("type positive(object x)", {"end type"})

check_block("", {})
check_block("-- for index = 1 to 10 do", {})
check_block("puts(1, \"if x then\")", {})
check_block("elsif x then", {})
check_block("end for", {})
check_block("if x then return end if", {})
check_block("for i = 1 to 3 do ? i end for", {})
check_block("function add(integer a,", {})
check_block("function add(integer a = f(1)", {})
check_block("forward procedure show()", {})
check_block("public constant A = 1", {})
check_block("public", {})
check_block("if x then /* offen", {})
check("Im Kommentar", get_closing_lines("if x then", STATE_BLOCK_COMMENT), {})

check("Leere Zeile", is_block_boundary("  ", STATE_NORMAL), 0)
check("Kommentar", is_block_boundary("-- x", STATE_NORMAL), 0)
check("else", is_block_boundary("else", STATE_NORMAL), 0)
check("Anweisung", is_block_boundary("x = 1", STATE_NORMAL), 1)

check("Ende", is_closing_line("\tend  if -- x", STATE_NORMAL, "end if"), 1)
check("Anderes Ende", is_closing_line("end for", STATE_NORMAL, "end if"), 0)
check("Kurze Zeile", is_closing_line("end", STATE_NORMAL, "end if"), 0)

if failure_count = 0 then
	puts(1, "Alle Tests bestanden.\n")
else
	printf(1, "%d Test(s) fehlgeschlagen.\n", {failure_count})
	abort(1)
end if

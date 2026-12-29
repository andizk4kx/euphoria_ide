-- test_syntax_highlighter.ex
-- Prüft die Farberkennung ohne Fenster. Aufruf: eui test_syntax_highlighter.ex
-- Jeder Buchstabe im erwarteten Text steht für den Stil des Zeichens darüber:
--   . normal   c Kommentar   s Text   n Zahl   k Schlüsselwort   b eingebaut   o Operator

include ../syntax_highlighter.e

constant STYLE_LETTERS = ".csnkbo"
integer failure_count = 0

procedure check(sequence line, sequence expected, integer start_state = STATE_NORMAL, integer expected_state = STATE_NORMAL)
	sequence result = highlight_line(line, start_state)
	sequence actual = ""
	for index = 1 to length(result[1]) do
		actual &= STYLE_LETTERS[result[1][index] + 1]
	end for
	if not equal(actual, expected) or result[2] != expected_state then
		failure_count += 1
		printf(1, "FEHLER\n  Zeile:    %s\n  erwartet: %s (Zustand %d)\n  erhalten: %s (Zustand %d)\n",
			{line, expected, expected_state, actual, result[2]})
	end if
end procedure

check("",                      "")
check("integer x = 5",         "bbbbbbb...o.n")
check("end if -- fertig",      "kkk.kk.ccccccccc")
check("x -= 1",                "..oo.n")
check("s[1..5]",               ".onoono")
check("s[2..$]",               ".onoooo")
check("a=1.5e-10+.5",          ".onnnnnnnonn")
check("#FF 0xAB 1_000",        "nnn.nnnn.nnnnn")
check("0xE+1",                 "nnnon")
check("puts(1,\"a\\\"b--\")",  "bbbbonosssssssso")
check("'\\'' & '\"'",          "ssss.o.sss")
check("\"offen",               "ssssss")
check("? 1",                   "b.n")
check("variable1 forx",        "..............")
check("#!/usr/bin/eui",        "cccccccccccccc")
check("a /* b */ c",           "..ccccccc..")
check("/*/ x",                 "ccccc", STATE_NORMAL, STATE_BLOCK_COMMENT)
check("x */ if",               "cccc.kk", STATE_BLOCK_COMMENT)
check("`a -- b",               "sssssss", STATE_NORMAL, STATE_RAW_STRING)
check("if` if",                "sss.kk", STATE_RAW_STRING)
check("\"\"\"a \"b\"",         "ssssssss", STATE_NORMAL, STATE_TRIPLE_STRING)
check("x\"\"\" to",            "ssss.kk", STATE_TRIPLE_STRING)
check("\"\"\"a\"\"\" & \"\"",  "sssssss.o.ss")

-- Klammern: Ziffern stehen für die Ebene, o für andere Operatoren.
constant BRACKET_LETTERS = ".csnkbo123"

procedure check_brackets(sequence line, sequence expected, integer start_depth = 0, integer expected_depth = 0)
	sequence highlighted = highlight_line(line, STATE_NORMAL)
	sequence result = color_brackets(line, highlighted[1], start_depth)
	sequence actual = ""
	for index = 1 to length(result[1]) do
		actual &= BRACKET_LETTERS[result[1][index] + 1]
	end for
	if not equal(actual, expected) or result[2] != expected_depth then
		failure_count += 1
		printf(1, "FEHLER\n  Zeile:    %s\n  erwartet: %s (Tiefe %d)\n  erhalten: %s (Tiefe %d)\n",
			{line, expected, expected_depth, actual, result[2]})
	end if
end procedure

check_brackets("f(a[1],{2})",      ".1.2n2o2n21")
check_brackets("(((())))",         "12311321")
check_brackets("f(1,",             ".1no", 0, 1)
check_brackets("{2})",             "2n21", 1)
check_brackets("(\")\" & x",       "1sss.o..", 0, 1)
check_brackets(")x(",              "o.1", 0, 1)
check_brackets("(a and (b))",      "1..kkk.2.21")
check_brackets("if (a) then",      "kk.1.1.kkkk", 5)

if failure_count = 0 then
	puts(1, "Alle Tests bestanden.\n")
else
	printf(1, "%d Test(s) fehlgeschlagen.\n", {failure_count})
	abort(1)
end if

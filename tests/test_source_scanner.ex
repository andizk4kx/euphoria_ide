-- test_source_scanner.ex
-- Prüft das Finden von Namen im Quelltext. Aufruf: eui test_source_scanner.ex

include ../source_scanner.e

integer failure_count = 0

procedure check(sequence test_name, object actual, object expected)
	if not equal(actual, expected) then
		failure_count += 1
		printf(1, "FEHLER bei: %s\n  erwartet: ", {test_name})
		print(1, expected)
		puts(1, "\n  erhalten: ")
		print(1, actual)
		puts(1, "\n")
	end if
end procedure

function get_names(sequence source_text)
	sequence source = scan_source(source_text)
	sequence names = {}
	for index = 1 to length(source[SOURCE_SYMBOLS]) do
		names = append(names, source[SOURCE_SYMBOLS][index][SYMBOL_NAME])
	end for
	return names
end function

function get_first_signature(sequence source_text)
	sequence source = scan_source(source_text)
	return source[SOURCE_SYMBOLS][1][SYMBOL_SIGNATURE]
end function

-- Namen
check("Variablen", get_names("integer a = 1, b, c = f(1, 2)\nsequence d = {1, {2, 3}}, e\nx = 5\nfoo(a, b)"),
	{"a", "b", "c", "d", "e"})
check("Konstanten über mehrere Zeilen", get_names("public constant\n\tA = 1, -- x, y\n\tB = {\"q, r\",\n\t\t2},\n\tC = A & B,\n\t$\ninteger d"),
	{"A", "B", "C", "d"})
check("Konstante ohne Komma am Ende", get_names("constant A = 1 + 2\nconstant B = -A\nputs(1, B)\natom c"), {"A", "B", "c"})
check("Wert mit and und not", get_names("constant A = x and not y, B = 2\nif A then"), {"A", "B"})
check("Enum", get_names("enum type color RED, GREEN = 5, BLUE end type\nenum by 2 X, Y\n"), {"color", "RED", "GREEN", "BLUE", "X", "Y"})
check("Eigene Typen", get_names("number n = 1\ntypes:number m\nfoo n\nn = 2\n"), {"n", "m", "n"})
check("Kommentare und Texte", get_names("/* integer a\ninteger b */ integer c\ninteger d = `\ninteger e\n`\ninteger f -- integer g"),
	{"c", "d", "f"})
check("Schleife", get_names("for index = 1 to 5 do\n\tinteger x\nend for"), {"index", "x"})
check("Unvollständig", get_names("integer\nprocedure\nfunction f(integer a,\nprocedure p()\nconstant A ="), {"f", "a", "p", "A"})

-- Signaturen
check("Signatur", get_first_signature("function  add( integer a,integer b = -1 , sequence s={ 1,2 } )\nend function"),
	"function add(integer a, integer b = -1, sequence s = {1,2})")
check("Signatur über mehrere Zeilen", get_first_signature("public procedure p(types:number n, -- Zahl\n\tobject o = \"a, b\")\nend procedure"),
	"procedure p(types:number n, object o = \"a, b\")")
check("Ohne Parameter", get_first_signature("procedure p()\nend procedure"), "procedure p()")

-- Gültigkeit
sequence source = scan_source("global function f(integer a)\n\tatom b\n\treturn b\nend function\nexport integer c")
check("Bereiche", source[SOURCE_SYMBOLS], {
	{"f", SCOPE_GLOBAL, "function f(integer a)", 1, 0},
	{"a", SCOPE_LOCAL, "", 1, 4},
	{"b", SCOPE_LOCAL, "", 2, 4},
	{"c", SCOPE_EXPORT, "", 5, 0}})

-- Includes
source = scan_source("namespace my\ninclude std/io.e\npublic include \"a b.e\" as ab -- x\ninclude c.e as c\n")
check("Namensraum", source[SOURCE_NAMESPACE], "my")
check("Includes", source[SOURCE_INCLUDES], {{"std/io.e", "", 0}, {"a b.e", "ab", 1}, {"c.e", "c", 0}})

-- Aufruf am Cursor
check("Erster Parameter", find_enclosing_call("printf(", 0), {"", "printf", 1})
check("Verschachtelt", find_enclosing_call("x = find(1, {2, ", 0), {"", "find", 2})
check("Innerer Aufruf fertig", find_enclosing_call("f(g(1, 2), h[3], ", 0), {"", "f", 3})
check("Namensraum im Aufruf", find_enclosing_call("map:put(m, ", 0), {"map", "put", 2})
check("Klammer im Text", find_enclosing_call("puts(1, \"a(b,\" & ", 0), {"", "puts", 2})
check("Über zwei Zeilen", find_enclosing_call("f(1,\n\t2,", 0), {"", "f", 3})
check("Alter offener Aufruf", find_enclosing_call("f(1,\nif x then g(", 0), {"", "g", 1})
check("Geschlossen", find_enclosing_call("f(1)", 0), {})
check("Deklaration", find_enclosing_call("function f(integer a, ", 0), {})
check("Rechenklammer", find_enclosing_call("f(1, (2 + ", 0), {"", "f", 2})

-- Platz für neue Includes: {Zeile, Leerzeile davor, Leerzeile danach}
check("Leere Datei", find_include_place(""), {1, 0, 0})
check("Nur Code", find_include_place("puts(1, x)\n"), {1, 0, 1})
check("Hinter dem letzten Include", find_include_place("-- a\ninclude a.e\n-- b\npublic include b.e\n\nx = 1\ninclude c.e"), {5, 0, 0})
check("Hinter dem Kopfkommentar", find_include_place("-- a\n-- b\n\n-- c\nx = 1"), {3, 1, 0})
check("Blockkommentar", find_include_place("/* include a.e\n\n*/\nx = 1"), {4, 1, 1})
check("Namespace und without", find_include_place("namespace my\nwithout warning\nx = 1"), {3, 1, 1})
check("Unix-Startzeile", find_include_place("#!/usr/bin/eui\nx = 1"), {2, 1, 1})
check("Include im ifdef", find_include_place("include a.e\nifdef WINDOWS then\n\tinclude b.e\nend ifdef\nx = 1"), {2, 0, 0})
check("Include hinter ifdef", find_include_place("ifdef WINDOWS then\n\tinclude b.e\nend ifdef\ninclude c.e\nx = 1"), {5, 0, 0})

if failure_count = 0 then
	puts(1, "Alle Tests bestanden.\n")
else
	printf(1, "%d Test(s) fehlgeschlagen.\n", {failure_count})
	abort(1)
end if

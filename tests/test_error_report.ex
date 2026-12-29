-- test_error_report.ex
-- Prüft das Lesen von ex.err. Aufruf: eui test_error_report.ex

include ../error_report.e

integer failure_count = 0

procedure check(sequence test_name, sequence report_text, sequence expected)
	sequence actual = parse_error_report(report_text)
	if not equal(actual, expected) then
		failure_count += 1
		printf(1, "FEHLER bei: %s\n", {test_name})
		? actual
	end if
end procedure

check("Laufzeitfehler mit Aufrufer",
	"C:\\a b\\lib.e:2 in procedure show() \r\nsubscript value 5 is out of bounds \r\n    s = {1,2}\r\n\r\n" &
	"... called from C:\\a b\\main.ex:13 in procedure main()  \r\n\r\n... called from C:\\a b\\main.ex:15 \r\n\r\n",
	{"subscript value 5 is out of bounds ",
		{{"C:\\a b\\lib.e", 2}, {"C:\\a b\\main.ex", 13}, {"C:\\a b\\main.ex", 15}}})

check("Syntaxfehler",
	"C:\\main.ex:3\r\n<0135>:: Syntax error - expected something\r\nputs(1,\"b\")\r\n   ^\r\n\r\n",
	{"Syntax error - expected something", {{"C:\\main.ex", 3}}})

check("Mehrzeiliger Fehlertext",
	"C:\\main.ex:7\n<0052>:: can't find 'x.e' in any of ...\n\tC:\\\n\tD:\\\n\ninclude x.e\n         ^\n",
	{"can't find 'x.e' in any of ...\n\tC:\\\n\tD:\\", {{"C:\\main.ex", 7}}})

check("Variable sieht aus wie eine Stelle",
	"main.ex:5\ntype_check failure, x is 7 \n\n url = http://host:80 \n",
	{"type_check failure, x is 7 ", {{"main.ex", 5}}})

check("Kein Fehlerbericht", "Hallo\nWelt: 12\n", {})
check("Leere Datei", "", {})

if failure_count = 0 then
	puts(1, "Alle Tests bestanden.\n")
else
	printf(1, "%d Test(s) fehlgeschlagen.\n", {failure_count})
	abort(1)
end if

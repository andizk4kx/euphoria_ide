-- test_session.ex
-- Prüft das Lesen und Schreiben der Sitzung. Aufruf: eui test_session.ex

include ../session.e

integer failure_count = 0

procedure check(sequence test_name, object actual, object expected)
	if not equal(actual, expected) then
		failure_count += 1
		printf(1, "FEHLER bei: %s\n", {test_name})
		? actual
	end if
end procedure

constant
	FULL_SESSION = {"C:\\eu = 4\\bin", {3, -8, -8, 1200, 800},
		{{"C:\\a b\\x = y.ex", 12}, {"D:\\z.e", 1}}, "D:\\z.e", 0, "C:\\ä b\\html_de", "\"a b.txt\" x = 1 -v"},
	EMPTY_SESSION = {"", {}, {}, "", 1, "", ""}

check("Speichern und Laden", parse_session(format_session(FULL_SESSION)), FULL_SESSION)
check("Leere Sitzung", parse_session(format_session(EMPTY_SESSION)), EMPTY_SESSION)
check("Leere Datei", parse_session(""), EMPTY_SESSION)
check("Ungültige Zeilen", parse_session("window = 1 2 x\nfile = abc\nfile = x C:\\a.ex\nfile = 5 \nunsinn\n = \n"), EMPTY_SESSION)

if failure_count = 0 then
	puts(1, "Alle Tests bestanden.\n")
else
	printf(1, "%d Test(s) fehlgeschlagen.\n", {failure_count})
	abort(1)
end if

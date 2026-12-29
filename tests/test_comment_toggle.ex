-- test_comment_toggle.ex
-- Prüft das Auskommentieren. Aufruf: eui test_comment_toggle.ex

include ../comment_toggle.e

integer failure_count = 0

procedure check(sequence test_name, sequence lines, sequence expected)
	sequence actual = toggle_comments(lines)
	if not equal(actual, expected) then
		failure_count += 1
		printf(1, "FEHLER bei: %s\n", {test_name})
		for index = 1 to length(actual) do
			printf(1, "  [%s]\n", {actual[index]})
		end for
	end if
end procedure

-- Ein- und wieder ausschalten muss den ursprünglichen Text ergeben.
procedure check_both_ways(sequence test_name, sequence lines, sequence commented_lines)
	check(test_name & " (ein)", lines, commented_lines)
	check(test_name & " (aus)", commented_lines, lines)
end procedure

check_both_ways("Eine Zeile", {"x = 1"}, {"-- x = 1"})
check_both_ways("Einrückung", {"\tif x then", "\t\ty = 1", "\tend if"}, {"\t-- if x then", "\t-- \ty = 1", "\t-- end if"})
check_both_ways("Leere Zeilen", {"a", "", "  ", "\r", "b\r"}, {"-- a", "", "  ", "\r", "-- b\r"})
check_both_ways("Vorhandener Kommentar", {"a", "-- alt", "b -- c"}, {"-- a", "-- -- alt", "-- b -- c"})
check_both_ways("Gemischte Einrückung", {"\ta", "    b"}, {"-- \ta", "--     b"})
check("Ohne Leerzeichen", {"--a", "\t--b", "--", "--\r"}, {"a", "\tb", "", "\r"})
check("Nur ein Leerzeichen", {"--   a"}, {"  a"})
check("Nur leere Zeilen", {"", "\t"}, {"", "\t"})
check("Minus ist kein Kommentar", {"-1"}, {"-- -1"})

if failure_count = 0 then
	puts(1, "Alle Tests bestanden.\n")
else
	printf(1, "%d Test(s) fehlgeschlagen.\n", {failure_count})
	abort(1)
end if

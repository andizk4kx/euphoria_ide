-- test_standard_library.ex
-- Prüft die Namen aus der Standardbibliothek. Aufruf: eui test_standard_library.ex

include ../standard_library.e

integer failure_count = 0

procedure check(sequence namespace_name, sequence name, sequence expected_includes)
	sequence symbols = find_library_symbols(namespace_name, name)
	sequence includes = {}
	for index = 1 to length(symbols) do
		includes = append(includes, symbols[index][LIBRARY_INCLUDE])
	end for
	if not equal(includes, expected_includes) then
		failure_count += 1
		printf(1, "FEHLER bei: %s\n", {name})
		for index = 1 to length(includes) do
			printf(1, "  erhalten: %s\n", {includes[index]})
		end for
	end if
end procedure

check("", "trim", {"std/text.e"})
check("", "split", {"std/regex.e", "std/sequence.e"})
check("regex", "split", {"std/regex.e"})
check("map", "new", {"std/map.e"})
check("", "message_box", {"std/win32/msgbox.e"})
check("", "free_code", {"std/machine.e"})     -- steht intern in memory.e
check("", "PINF", {"std/mathcons.e"})         -- zweimal deklariert (ifdef)
check("", "MMAP", {})                         -- nur unter Unix
check("", "printf", {})                       -- eingebaut
check("", "gibt_es_nicht", {})

if failure_count = 0 then
	puts(1, "Alle Tests bestanden.\n")
else
	printf(1, "%d Test(s) fehlgeschlagen.\n", {failure_count})
	abort(1)
end if

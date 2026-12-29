-- test_code_completion.ex
-- Prüft die Hervorhebung des aktuellen Parameters. Aufruf: eui test_code_completion.ex

include ../code_completion.e

integer failure_count = 0

procedure check(sequence signature, integer parameter_number, sequence expected)
	sequence range = find_parameter_range(signature, parameter_number)
	sequence actual = ""
	if length(range) = 2 then
		actual = signature[range[1]..range[2]]
	end if
	if not equal(actual, expected) then
		failure_count += 1
		printf(1, "FEHLER bei: %s\n  Parameter %d: %s\n", {signature, parameter_number, actual})
	end if
end procedure

constant SIGNATURE = "function f(integer a, sequence b = {1,2}, object c = \"x, (\", atom d = g(1, 2))"
check(SIGNATURE, 1, "integer a")
check(SIGNATURE, 2, "sequence b = {1,2}")
check(SIGNATURE, 3, "object c = \"x, (\"")
check(SIGNATURE, 4, "atom d = g(1, 2)")
check(SIGNATURE, 5, "")
check("procedure p()", 1, "")

if failure_count = 0 then
	puts(1, "Alle Tests bestanden.\n")
else
	printf(1, "%d Test(s) fehlgeschlagen.\n", {failure_count})
	abort(1)
end if

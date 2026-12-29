-- test_routine_list.ex
-- Prüft die Reihenfolge in der Routinenliste. Aufruf: eui test_routine_list.ex

include ../routine_list.e

integer failure_count = 0

procedure check(sequence test_name, sequence actual, sequence expected)
	if not equal(actual, expected) then
		failure_count += 1
		printf(1, "FEHLER bei: %s\n", {test_name})
		? actual
	end if
end procedure

check("Sortieren", sort_by_name({{"beta", 1}, {"Alpha", 5}, {"alpha", 3}, {"_x", 9}}),
	{{"_x", 9}, {"Alpha", 5}, {"alpha", 3}, {"beta", 1}})
check("Leere Liste", sort_by_name({}), {})
check("Neue ans Ende", keep_order({{"a", 5}, {"b", 1}}, {{"new", 1}, {"b", 3}, {"a", 7}}),
	{{"a", 7}, {"b", 3}, {"new", 1}})
check("Gelöschte weg", keep_order({{"a", 5}, {"b", 1}}, {{"b", 1}}), {{"b", 1}})
check("Gleiche Namen", keep_order({{"a", 1}, {"a", 4}}, {{"a", 2}, {"a", 5}}), {{"a", 2}, {"a", 5}})

if failure_count = 0 then
	puts(1, "Alle Tests bestanden.\n")
else
	printf(1, "%d Test(s) fehlgeschlagen.\n", {failure_count})
	abort(1)
end if

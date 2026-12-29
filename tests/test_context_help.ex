-- test_context_help.ex
-- Prüft die Suche im Stichwortverzeichnis. Aufruf: eui test_context_help.ex

include ../context_help.e

constant TEST_INDEX = parse_help_index(
	"<td><a href=\"#bm_A\">A</a></td><td><a href=\"index.html\">TOC</a></td>\n" &
	"<td><a href=\"syntax.html#_203_if\">if (Formal Syntax)</a></td>\n" &
	"<td><a href=\"lang_branch.html#_146_ifstatement\">if statement (Branching Statements)</a></td>\n" &
	"<td><a href=\"std_search.html#_2292_find\">find (Searching)</a></td>\n" &
	"<td><a href=\"std_regex.html#_3195_find\">find (Regular Expressions)</a></td>\n" &
	"<td><a href=\"std_io.html#_1453_\">##?## (I/O)</a></td>\n")

integer failure_count = 0

procedure check(sequence word, sequence expected_addresses)
	sequence entries = find_help_entries(TEST_INDEX, word)
	sequence addresses = {}
	for index = 1 to length(entries) do
		addresses = append(addresses, entries[index][3])
	end for
	if not equal(addresses, expected_addresses) then
		failure_count += 1
		printf(1, "FEHLER bei: %s\n", {word})
	end if
end procedure

check("if",      {"lang_branch.html#_146_ifstatement"})
check("elsif",   {"lang_branch.html#_146_ifstatement"})
check("find",    {"std_search.html#_2292_find", "std_regex.html#_3195_find"})
check("?",       {"std_io.html#_1453_"})
check("unknown", {})

if failure_count = 0 then
	puts(1, "Alle Tests bestanden.\n")
else
	printf(1, "%d Test(s) fehlgeschlagen.\n", {failure_count})
	abort(1)
end if

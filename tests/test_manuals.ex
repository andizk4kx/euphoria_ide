-- test_manuals.ex
-- Prüft Suche und Auswahl der Handbücher. Aufruf: eui test_manuals.ex
-- Das Programm liegt in tests, darum wird hier in tests\docs gesucht.

include std/filesys.e
include ../windows_api.e
include ../manuals.e

integer failure_count = 0

procedure check(sequence test_name, object actual, object expected)
	if not equal(actual, expected) then
		failure_count += 1
		printf(1, "FEHLER bei: %s\n", {test_name})
		? actual
	end if
end procedure

procedure create_folder(sequence folder, integer with_start_page)
	create_directory(folder)
	if with_start_page then
		integer file = open(folder & "\\index.html", "w")
		puts(file, "Test")
		close(file)
	end if
end procedure

constant
	DOCS_FOLDER = get_program_folder() & "\\docs",
	GERMAN_MANUAL = DOCS_FOLDER & "\\html_de",
	ENGLISH_MANUAL = DOCS_FOLDER & "\\html_en"

create_folder(DOCS_FOLDER, 0)
create_folder(ENGLISH_MANUAL, 1)
create_folder(GERMAN_MANUAL, 1)
create_folder(DOCS_FOLDER & "\\kein_handbuch", 0)

sequence manuals = find_manuals()
check("Handbücher neben dem Programm", manuals[1..2], {GERMAN_MANUAL, ENGLISH_MANUAL})
check("Ordner ohne Startseite", find(DOCS_FOLDER & "\\kein_handbuch", manuals), 0)

sequence automatic_manual = get_manual_folder()
choose_manual(GERMAN_MANUAL)
check("Gewähltes Handbuch", get_manual_folder(), GERMAN_MANUAL)
choose_manual(DOCS_FOLDER & "\\gibt_es_nicht")
check("Fehlendes Handbuch", get_manual_folder(), automatic_manual)
choose_manual("")
check("Automatische Wahl", get_manual_folder(), automatic_manual)

remove_directory(DOCS_FOLDER, 1)

if failure_count = 0 then
	puts(1, "Alle Tests bestanden.\n")
else
	printf(1, "%d Test(s) fehlgeschlagen.\n", {failure_count})
	abort(1)
end if

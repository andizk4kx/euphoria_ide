-- test_interpreter.ex
-- Prüft die Auswahl des Interpreters. Aufruf: eui test_interpreter.ex
-- Der Test legt leere .exe-Dateien im aktuellen Ordner an und löscht sie wieder.

include std/filesys.e
include std/io.e
include ../interpreter.e
include ../windows_api.e

constant TEST_FILES = {"test41.exe", "test41w.exe", "single.exe", "single2w.exe"}
integer failure_count = 0

procedure check(sequence chosen_name, sequence expected_console, sequence expected_window)
	sequence folder = get_full_path(".") & '\\'
	integer is_accepted = choose_interpreter(folder & chosen_name)
	if not is_accepted
	or not equal(get_console_interpreter(), folder & expected_console)
	or not equal(get_window_interpreter(), folder & expected_window) then
		failure_count += 1
		printf(1, "FEHLER bei: %s\n  Konsole: %s\n  Fenster: %s\n",
			{chosen_name, get_console_interpreter(), get_window_interpreter()})
	end if
end procedure

for index = 1 to length(TEST_FILES) do
	write_file(TEST_FILES[index], "")
end for

check("test41.exe", "test41.exe", "test41w.exe")
check("test41w.exe", "test41.exe", "test41w.exe")
check("single.exe", "single.exe", "single.exe")
check("single2w.exe", "single2w.exe", "single2w.exe")
if choose_interpreter(get_full_path("missing.exe")) or choose_interpreter("") then
	failure_count += 1
	puts(1, "FEHLER: fehlende Datei wurde angenommen\n")
end if

for index = 1 to length(TEST_FILES) do
	delete_file(TEST_FILES[index])
end for

if failure_count = 0 then
	puts(1, "Alle Tests bestanden.\n")
else
	printf(1, "%d Test(s) fehlgeschlagen.\n", {failure_count})
	abort(1)
end if

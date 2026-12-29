-- interpreter.e
-- Welcher Euphoria-Interpreter startet die Programme? Aus seinem Ordner ergeben
-- sich auch die mitgelieferten Include-Dateien und das Handbuch.
-- Der Interpreter wird von selbst gesucht, kann aber im Menü "Einstellungen"
-- festgelegt werden. Nötig ist das vor allem, wenn die IDE als .exe läuft.
--
-- Euphoria hat zwei Interpreter: eui.exe für Konsolenprogramme und euiw.exe
-- ("w" wie Windows) für Fensterprogramme. Gewählt wird einer davon, den
-- anderen findet die IDE im selben Ordner über den Namen mit oder ohne "w".
-- Das klappt auch bei umbenannten Dateien wie eui41.exe und eui41w.exe.

include std/filesys.e
include std/sequence.e
include windows_api.e

constant
	DEFAULT_INTERPRETER = "eui.exe",
	PROGRAM_EXTENSION = ".exe"

sequence arguments = command_line()
sequence chosen_interpreter = ""   -- vollständiger Pfad, im Menü festgelegt; "" = automatisch suchen
sequence found_interpreter = ""    -- vollständiger Pfad, automatisch gefunden

function is_program_file(sequence path)
	if not is_same_path(fileext(path), "exe") then
		return 0
	end if
	return file_exists(utf8_to_ansi(path))
end function

------------------------------------------------------------------------------
-- Suchen und Auswählen
------------------------------------------------------------------------------

function read_environment(sequence variable_name)
	object text = getenv(variable_name)
	if atom(text) then
		return ""
	end if
	return ansi_to_utf8(text)
end function

-- Sucht eui.exe zuerst neben dem laufenden Programm, dann dort, wohin die
-- Umgebungsvariablen EUDIR und PATH zeigen. Ergebnis: Pfad, oder "".
function search_interpreter()
	sequence folders = {
		get_folder(get_full_path(ansi_to_utf8(arguments[1]))),
		read_environment("EUDIR") & "\\bin"
	}
	folders &= split(read_environment("PATH"), ';')
	for index = 1 to length(folders) do
		sequence path = folders[index] & '\\' & DEFAULT_INTERPRETER
		if length(folders[index]) > 0 and is_program_file(path) then
			return path
		end if
	end for
	return ""
end function

-- Ergebnis: Pfad des gewählten oder gefundenen Interpreters, "" wenn keiner bekannt ist.
public function get_interpreter()
	if length(chosen_interpreter) > 0 then
		return chosen_interpreter
	end if
	if length(found_interpreter) = 0 then
		found_interpreter = search_interpreter()
	end if
	return found_interpreter
end function

public function get_chosen_interpreter()
	return chosen_interpreter
end function

-- Ergebnis: 1 wenn es die Programmdatei gibt und sie übernommen wurde.
public function choose_interpreter(sequence path)
	-- Ältere Sitzungen enthalten nur den Ordner.
	sequence path_in_folder = path & '\\' & DEFAULT_INTERPRETER
	if is_program_file(path) then
		chosen_interpreter = path
	elsif length(path) > 0 and is_program_file(path_in_folder) then
		chosen_interpreter = path_in_folder
	else
		return 0
	end if
	return 1
end function

------------------------------------------------------------------------------
-- Konsole oder Fenster
------------------------------------------------------------------------------

function remove_program_extension(sequence path)
	return path[1..$ - length(PROGRAM_EXTENSION)]
end function

function is_window_interpreter(sequence path)
	sequence name = remove_program_extension(path)
	return find(name[$], "wW") > 0
end function

-- Der Interpreter für .ex und für die Syntaxprüfung.
public function get_console_interpreter()
	sequence interpreter = get_interpreter()
	if is_window_interpreter(interpreter) then
		sequence name = remove_program_extension(interpreter)
		sequence partner = name[1..$-1] & PROGRAM_EXTENSION
		if is_program_file(partner) then
			return partner
		end if
	end if
	return interpreter
end function

-- Der Interpreter für .exw.
public function get_window_interpreter()
	sequence interpreter = get_interpreter()
	if not is_window_interpreter(interpreter) then
		sequence partner = remove_program_extension(interpreter) & 'w' & PROGRAM_EXTENSION
		if is_program_file(partner) then
			return partner
		end if
	end if
	return interpreter
end function

------------------------------------------------------------------------------
-- Zugehörige Ordner
------------------------------------------------------------------------------

public function get_include_folder()
	return get_full_path(get_folder(get_interpreter()) & "\\..\\include")
end function

public function get_docs_folder()
	return get_full_path(get_folder(get_interpreter()) & "\\..\\docs")
end function

-- Gehört die Datei zu den mitgelieferten Include-Dateien von Euphoria?
public function is_standard_include(sequence path)
	sequence include_folder = get_include_folder() & '\\'
	return length(path) > length(include_folder)
		and is_same_path(head(path, length(include_folder)), include_folder)
end function

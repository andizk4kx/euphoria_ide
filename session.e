-- session.e
-- Was sich die IDE bis zum nächsten Start merkt: offene Dateien,
-- Fensterposition und der gewählte Interpreter.
-- Gespeichert wird in session.txt im Programmordner, zum Beispiel:
--   interpreter = C:\euphoria\bin\eui.exe
--   window = 1 100 50 1200 800
--   file = 12 C:\programme\test.ex
--   active_file = C:\programme\test.ex
--   routine_list = 1
--   manual = C:\euphoria_ide\docs\html_de
--   parameters = eingabe.txt -v

include std/get.e
include text_file.e
include app_texts.e

-- Felder einer Sitzung
public enum
	SESSION_INTERPRETER,      -- vollständiger Pfad, "" = automatisch suchen
	SESSION_WINDOW,           -- siehe get_window_placement(), {} = unbekannt
	SESSION_FILES,            -- Liste aus {Pfad, Zeile}
	SESSION_ACTIVE_FILE,      -- Pfad, oder ""
	SESSION_ROUTINE_LIST,     -- 1 = die Routinenliste ist sichtbar
	SESSION_MANUAL,           -- Ordner des Handbuchs, "" = automatisch
	SESSION_PARAMETERS        -- zuletzt eingegebene Programmparameter

constant WINDOW_VALUE_COUNT = 5

function parse_numbers(sequence text)
	sequence numbers = {}
	sequence result = value(text, 1, GET_LONG_ANSWER)
	while result[1] = GET_SUCCESS and integer(result[2]) do
		numbers = append(numbers, result[2])
		text = text[result[3] + 1..$]
		result = value(text, 1, GET_LONG_ANSWER)
	end while
	return numbers
end function

-- Ergebnis: {Pfad, Zeile}, oder {} wenn der Eintrag ungültig ist.
function parse_file_entry(sequence text)
	integer separator = find(' ', text)
	if separator = 0 then
		return {}
	end if
	sequence numbers = parse_numbers(text[1..separator-1])
	if length(numbers) != 1 or separator = length(text) then
		return {}
	end if
	return {text[separator+1..$], numbers[1]}
end function

public function parse_session(sequence text)
	sequence session = {"", {}, {}, "", 1, "", ""}
	sequence lines = split_lines(text)
	for index = 1 to length(lines) do
		integer separator = match(" = ", lines[index])
		if separator > 0 then
			sequence key = lines[index][1..separator-1]
			sequence entry_text = lines[index][separator+3..$]
			if equal(key, "interpreter") then
				session[SESSION_INTERPRETER] = entry_text
			elsif equal(key, "active_file") then
				session[SESSION_ACTIVE_FILE] = entry_text
			elsif equal(key, "manual") then
				session[SESSION_MANUAL] = entry_text
			elsif equal(key, "parameters") then
				session[SESSION_PARAMETERS] = entry_text
			elsif equal(key, "routine_list") then
				session[SESSION_ROUTINE_LIST] = not equal(entry_text, "0")
			elsif equal(key, "window") then
				sequence numbers = parse_numbers(entry_text)
				if length(numbers) = WINDOW_VALUE_COUNT then
					session[SESSION_WINDOW] = numbers
				end if
			elsif equal(key, "file") then
				sequence file_entry = parse_file_entry(entry_text)
				if length(file_entry) > 0 then
					session[SESSION_FILES] = append(session[SESSION_FILES], file_entry)
				end if
			end if
		end if
	end for
	return session
end function

public function format_session(sequence session)
	sequence text = "-- " & SESSION_FILE_HEADER & "\r\n"
	text &= "interpreter = " & session[SESSION_INTERPRETER] & "\r\n"
	if length(session[SESSION_WINDOW]) = WINDOW_VALUE_COUNT then
		text &= sprintf("window = %d %d %d %d %d\r\n", session[SESSION_WINDOW])
	end if
	for index = 1 to length(session[SESSION_FILES]) do
		sequence file_entry = session[SESSION_FILES][index]
		text &= sprintf("file = %d %s\r\n", {file_entry[2], file_entry[1]})
	end for
	text &= "active_file = " & session[SESSION_ACTIVE_FILE] & "\r\n"
	text &= sprintf("routine_list = %d\r\n", session[SESSION_ROUTINE_LIST])
	text &= "manual = " & session[SESSION_MANUAL] & "\r\n"
	text &= "parameters = " & session[SESSION_PARAMETERS] & "\r\n"
	return text
end function

sequence session_path = ""

-- Beim ersten Start gibt es noch keine Datei; dann ist die Sitzung leer.
public function load_session(sequence program_folder)
	session_path = program_folder & "\\session.txt"
	object file_content = load_text_file(session_path)
	if atom(file_content) then
		return parse_session("")
	end if
	return parse_session(file_content[1])
end function

public function get_session_path()
	return session_path
end function

-- Ergebnis: 1 wenn gespeichert, sonst 0.
public function save_session(sequence session)
	return save_text_file(session_path, format_session(session), ENCODING_UTF8)
end function

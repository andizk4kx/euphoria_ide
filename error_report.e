-- error_report.e
-- Liest die Fehlerdatei ex.err, die Euphoria bei einem Fehler schreibt.
--
-- Laufzeitfehler:                          Syntaxfehler:
--   C:\lib.e:2 in procedure show()           C:\main.ex:3
--   subscript value 5 is out of bounds       <0135>:: Syntax error - ...
--       s = {1,2}                            puts(1,"b")
--   ... called from C:\main.ex:3 in ...         ^

include text_file.e
include windows_api.e

public constant ERROR_FILE_NAME = "ex.err"

constant
	CALLED_FROM = "... called from ",
	VARIABLE_INDENTATION = "    "

-- Felder des Fehlerberichts
public enum
	ERROR_MESSAGE,      -- Fehlertext, kann mehrere Zeilen haben
	ERROR_LOCATIONS     -- zuerst die Fehlerstelle, danach die Aufrufer

-- Felder einer Fehlerstelle
public enum
	LOCATION_PATH,
	LOCATION_LINE       -- ab 1 gezählt

function starts_with(sequence text, sequence prefix)
	return match(prefix, text) = 1
end function

-- Zerlegt "C:\datei.ex:12 in procedure x()".
-- Ergebnis: {Pfad, Zeile}, oder {} wenn der Text keine Fehlerstelle ist.
function parse_location(sequence text)
	-- Die ersten zwei Zeichen überspringen: Der Doppelpunkt in "C:" zählt nicht.
	for colon = 3 to length(text) do
		if text[colon] = ':' then
			integer line_number = 0
			integer position = colon + 1
			while position <= length(text) and text[position] >= '0' and text[position] <= '9' do
				line_number = line_number * 10 + text[position] - '0'
				position += 1
			end while
			if line_number > 0 and (position > length(text) or text[position] = ' ') then
				return {text[1..colon-1], line_number}
			end if
		end if
	end for
	return {}
end function

-- Relative Pfade beziehen sich auf den Ordner, in dem das Programm lief.
function make_absolute_path(sequence path, sequence folder)
	if length(path) >= 2 and (path[2] = ':' or path[1] = '\\') then
		return get_full_path(path)
	end if
	return get_full_path(folder & '\\' & path)
end function

-- Entfernt die Nummer am Anfang, z.B. "<0135>:: ".
function remove_message_number(sequence message_text)
	integer number_end = match(">:: ", message_text)
	if number_end > 0 and message_text[1] = '<' then
		return message_text[number_end + 4 .. $]
	end if
	return message_text
end function

function is_caret_line(sequence line)
	return length(line) > 0 and line[$] = '^' and find('^', line) = length(line)
end function

-- Der Fehlertext geht bis zur Leerzeile oder bis zur Liste der Variablen.
function read_message(sequence lines, integer first_line)
	sequence message_lines = {}
	for index = first_line to length(lines) do
		if length(lines[index]) = 0 then
			exit
		elsif is_caret_line(lines[index]) then
			-- Bei Syntaxfehlern folgen die Quelltextzeile und ein ^ darunter.
			-- Beides steht schon im Editor.
			if length(message_lines) > 1 then
				message_lines = message_lines[1..$-1]
			end if
			exit
		elsif starts_with(lines[index], VARIABLE_INDENTATION) and length(message_lines) > 0 then
			exit
		end if
		message_lines = append(message_lines, lines[index])
	end for

	sequence message_text = ""
	for index = 1 to length(message_lines) do
		if index > 1 then
			message_text &= '\n'
		end if
		message_text &= message_lines[index]
	end for
	return remove_message_number(message_text)
end function

-- Ergebnis: {ERROR_MESSAGE, ERROR_LOCATIONS}, oder {} wenn kein Fehler gefunden wurde.
public function parse_error_report(sequence report_text)
	sequence lines = split_lines(report_text)
	sequence message_text = ""
	sequence locations = {}

	for index = 1 to length(lines) do
		sequence location = {}
		if length(locations) = 0 then
			location = parse_location(lines[index])
			if length(location) > 0 then
				message_text = read_message(lines, index + 1)
			end if
		elsif starts_with(lines[index], CALLED_FROM) then
			location = parse_location(lines[index][length(CALLED_FROM) + 1 .. $])
		end if
		if length(location) > 0 then
			locations = append(locations, location)
		end if
	end for

	if length(locations) = 0 then
		return {}
	end if
	return {message_text, locations}
end function

-- Liest ex.err aus dem Ordner. Ergebnis wie parse_error_report().
public function load_error_report(sequence folder)
	object file_content = load_text_file(folder & "\\" & ERROR_FILE_NAME)
	if atom(file_content) then
		return {}
	end if
	sequence report = parse_error_report(file_content[1])
	if length(report) > 0 then
		for index = 1 to length(report[ERROR_LOCATIONS]) do
			sequence path = report[ERROR_LOCATIONS][index][LOCATION_PATH]
			report[ERROR_LOCATIONS][index][LOCATION_PATH] = make_absolute_path(path, folder)
		end for
	end if
	return report
end function

-- text_file.e
-- Textdateien lesen und schreiben. Im Programm ist Text immer UTF-8;
-- beim Speichern bekommt die Datei wieder ihre ursprüngliche Kodierung.

include std/io.e
include std/filesys.e
include windows_api.e

public enum
	ENCODING_UTF8,
	ENCODING_UTF8_BOM,
	ENCODING_ANSI

public constant ENCODING_NAMES = {"UTF-8", "UTF-8 BOM", "ANSI"}

constant UTF8_BOM = {#EF, #BB, #BF}

-- Ergebnis: {text, encoding}, oder -1 wenn die Datei nicht lesbar ist.
public function load_text_file(sequence path)
	object bytes = read_file(utf8_to_ansi(path))
	if atom(bytes) then
		return -1
	end if
	if length(bytes) >= 3 and equal(bytes[1..3], UTF8_BOM) then
		return {bytes[4..$], ENCODING_UTF8_BOM}
	end if
	if sequence(bytes_to_utf16(bytes, CODE_PAGE_UTF8)) then
		return {bytes, ENCODING_UTF8}
	end if
	return {ansi_to_utf8(bytes), ENCODING_ANSI}
end function

-- Prüft, ob der Text ohne Zeichenverlust in der Kodierung gespeichert werden kann.
public function can_encode(sequence text, integer encoding)
	if encoding != ENCODING_ANSI then
		return 1
	end if
	sequence result = utf16_to_bytes(bytes_to_utf16(text, CODE_PAGE_UTF8), CODE_PAGE_ANSI)
	return result[2]
end function

-- Ergebnis: 1 wenn gespeichert, sonst 0.
public function save_text_file(sequence path, sequence text, integer encoding)
	sequence bytes = text
	if encoding = ENCODING_ANSI then
		bytes = utf8_to_ansi(text)
	elsif encoding = ENCODING_UTF8_BOM then
		bytes = UTF8_BOM & text
	end if
	return write_file(utf8_to_ansi(path), bytes) = 1
end function

-- Zerlegt einen Text in Zeilen, ohne die Zeilenendezeichen.
public function split_lines(sequence text)
	sequence lines = {}
	integer line_start = 1
	integer line_feed = find('\n', text)
	while line_feed > 0 do
		integer line_end = line_feed - 1
		if line_end >= line_start and text[line_end] = '\r' then
			line_end -= 1
		end if
		lines = append(lines, text[line_start..line_end])
		line_start = line_feed + 1
		line_feed = find('\n', text, line_start)
	end while
	return append(lines, text[line_start..$])
end function

-- Bricht lange Texte an Leerzeichen um. Die Länge des Textes bleibt gleich.
public function wrap_text(sequence text, integer max_width)
	integer column = 0
	integer last_space = 0
	for index = 1 to length(text) do
		column += 1
		if text[index] = '\n' then
			column = 0
			last_space = 0
		elsif text[index] = ' ' then
			last_space = index
		end if
		if column > max_width and last_space > 0 then
			text[last_space] = '\n'
			column = index - last_space
			last_space = 0
		end if
	end for
	return text
end function

-- Größe und Änderungszeit der Datei. Ein anderer Wert als beim letzten Mal
-- bedeutet, dass ein anderes Programm die Datei geändert hat.
public function get_file_state(sequence path)
	return dir(utf8_to_ansi(path))
end function

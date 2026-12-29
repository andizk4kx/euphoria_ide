-- color_settings.e
-- Farben und Schrift des Editors: Standardwerte, Laden und Speichern.
-- Gespeichert wird in settings.txt im Programmordner, eine Einstellung pro Zeile:
--   keyword_color = #0033CC

include std/get.e
include text_file.e
include app_texts.e

-- Was eine eigene Farbe hat. Farben sind immer #RRGGBB (Rot, Grün, Blau).
-- COLOR_KEYS, LIGHT_COLORS, DARK_COLORS und COLOR_NAMES (app_texts.e)
-- haben dieselbe Reihenfolge.
public enum
	COLOR_TEXT,
	COLOR_BACKGROUND,
	COLOR_COMMENT,
	COLOR_STRING,
	COLOR_NUMBER,
	COLOR_KEYWORD,
	COLOR_BUILTIN,
	COLOR_OPERATOR,
	COLOR_SELECTION,
	COLOR_CURRENT_LINE,
	COLOR_LINE_NUMBER,
	COLOR_LINE_NUMBER_BACKGROUND,
	COLOR_ERROR_TEXT,
	COLOR_ERROR_BACKGROUND,
	COLOR_ERROR_MARKER,
	COLOR_BRACKET_1,
	COLOR_BRACKET_2,
	COLOR_BRACKET_3,
	COLOR_BRACKET_PAIR      -- Hintergrund des Klammerpaars am Cursor

constant COLOR_KEYS = {
	"text", "background", "comment", "string", "number", "keyword", "builtin", "operator",
	"selection", "current_line", "line_number", "line_number_background",
	"error_text", "error_background", "error_marker",
	"bracket_1", "bracket_2", "bracket_3", "bracket_pair"
}

public constant
	LIGHT_COLORS = {
		#1E1E1E, #FFFFFF, #007A33, #A31515, #B35900, #0033CC, #7A1FA2, #555555,
		#B5D7F8, #F2F7FC, #8A8A8A, #F3F3F3,
		#A00000, #FFE3E3, #D00000,
		#B35C00, #A626A4, #0B7285, #C5E8C5
	},
	DARK_COLORS = {
		#D4D4D4, #1E1E1E, #7CB668, #E0967A, #D9B36C, #6CB2F0, #C99BE0, #A8A8A8,
		#264F78, #2A2D2E, #858585, #252526,
		#FFB3B3, #5A1D1D, #FF6666,
		#FFD700, #DA70D6, #3FB8E0, #4B5A4B
	},

	-- Nur diese Textarten können fett dargestellt werden.
	COLORS_WITH_BOLD = {
		COLOR_TEXT, COLOR_COMMENT, COLOR_STRING, COLOR_NUMBER,
		COLOR_KEYWORD, COLOR_BUILTIN, COLOR_OPERATOR,
		COLOR_BRACKET_1, COLOR_BRACKET_2, COLOR_BRACKET_3
	},

	MINIMUM_FONT_SIZE = 6,
	MAXIMUM_FONT_SIZE = 72

-- Felder der Einstellungen
public enum
	SETTING_FONT_NAME,
	SETTING_FONT_SIZE,
	SETTING_COLORS,      -- eine Farbe je COLOR_...
	SETTING_BOLD_FLAGS   -- 1 = fett, je COLOR_...

function create_default_settings()
	sequence bold_flags = repeat(0, length(COLOR_KEYS))
	bold_flags[COLOR_KEYWORD] = 1
	return {"Consolas", 11, LIGHT_COLORS, bold_flags}
end function

sequence current_settings = create_default_settings()
sequence settings_path = ""

public function get_settings()
	return current_settings
end function

public procedure set_settings(sequence new_settings)
	current_settings = new_settings
end procedure

public function get_settings_path()
	return settings_path
end function

-- Windows erwartet Farben in der Reihenfolge Blau, Grün, Rot.
-- Die Funktion wandelt in beide Richtungen um.
public function swap_red_and_blue(atom color)
	integer first_byte = floor(color / #10000)
	integer green = and_bits(floor(color / #100), #FF)
	integer last_byte = and_bits(color, #FF)
	return last_byte * #10000 + green * #100 + first_byte
end function

------------------------------------------------------------------------------
-- Laden
------------------------------------------------------------------------------

-- Ergebnis: die Zahl, oder default_number wenn der Text keine gültige Zahl ist.
function read_number(sequence text, atom minimum, atom maximum, atom default_number)
	sequence result = value(text)
	if result[1] != GET_SUCCESS then
		return default_number
	elsif not integer(result[2]) then
		return default_number
	elsif result[2] < minimum or result[2] > maximum then
		return default_number
	end if
	return result[2]
end function

procedure apply_setting(sequence key, sequence text)
	if equal(key, "font_name") then
		if length(text) > 0 then
			current_settings[SETTING_FONT_NAME] = text
		end if
	elsif equal(key, "font_size") then
		current_settings[SETTING_FONT_SIZE] = read_number(text, MINIMUM_FONT_SIZE, MAXIMUM_FONT_SIZE,
			current_settings[SETTING_FONT_SIZE])
	else
		for index = 1 to length(COLOR_KEYS) do
			if equal(key, COLOR_KEYS[index] & "_color") then
				current_settings[SETTING_COLORS][index] = read_number(text, 0, #FFFFFF,
					current_settings[SETTING_COLORS][index])
			elsif equal(key, COLOR_KEYS[index] & "_bold") then
				current_settings[SETTING_BOLD_FLAGS][index] = read_number(text, 0, 1,
					current_settings[SETTING_BOLD_FLAGS][index])
			end if
		end for
	end if
end procedure

procedure apply_setting_lines(sequence lines)
	for index = 1 to length(lines) do
		integer separator = match(" = ", lines[index])
		if separator > 0 then
			apply_setting(lines[index][1..separator-1], lines[index][separator+3..$])
		end if
	end for
end procedure

function is_dark_color(atom color)
	integer red = floor(color / #10000)
	integer green = and_bits(floor(color / #100), #FF)
	integer blue = and_bits(color, #FF)
	return red + green + blue < 3 * 128
end function

-- Fehlt die Datei oder eine Zeile, gelten die Standardwerte.
public procedure load_settings(sequence program_folder)
	settings_path = program_folder & "\\settings.txt"
	object file_content = load_text_file(settings_path)
	if atom(file_content) then
		return
	end if
	sequence lines = split_lines(file_content[1])
	apply_setting_lines(lines)

	-- Fehlen in einer älteren Datei Farben, sollen sie zum Hintergrund passen.
	if is_dark_color(current_settings[SETTING_COLORS][COLOR_BACKGROUND]) then
		current_settings[SETTING_COLORS] = DARK_COLORS
		apply_setting_lines(lines)
	end if
end procedure

------------------------------------------------------------------------------
-- Speichern
------------------------------------------------------------------------------

-- Ergebnis: 1 wenn gespeichert, sonst 0.
public function save_settings()
	sequence text = "-- " & SETTINGS_FILE_HEADER & "\r\n"
	text &= sprintf("font_name = %s\r\n", {current_settings[SETTING_FONT_NAME]})
	text &= sprintf("font_size = %d\r\n", current_settings[SETTING_FONT_SIZE])
	for index = 1 to length(COLOR_KEYS) do
		text &= sprintf("%s_color = #%06x\r\n", {COLOR_KEYS[index], current_settings[SETTING_COLORS][index]})
		if find(index, COLORS_WITH_BOLD) then
			text &= sprintf("%s_bold = %d\r\n", {COLOR_KEYS[index], current_settings[SETTING_BOLD_FLAGS][index]})
		end if
	end for
	return save_text_file(settings_path, text, ENCODING_UTF8)
end function

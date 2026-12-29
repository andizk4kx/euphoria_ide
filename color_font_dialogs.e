-- color_font_dialogs.e
-- Die Windows-Dialoge zum Auswählen einer Farbe und einer Schrift.

include std/dll.e
include std/machine.e
include std/math.e
include windows_api.e
include color_settings.e

constant
	CC_START_WITH_COLOR = #0001,
	CC_SHOW_ALL = #0002,

	CF_SCREEN_FONTS = #00000001,
	CF_START_WITH_FONT = #00000040,
	CF_LIMIT_SIZE = #00002000,
	CF_FIXED_WIDTH_ONLY = #00004000,
	CF_MUST_EXIST = #00010000,
	CF_NO_STYLES = #00100000,
	CF_NO_SCRIPTS = #00800000,

	-- Aufbau der Struktur CHOOSECOLORW (64 Bit)
	SIZE_OF_CHOOSECOLOR = 72,
	OFFSET_COLOR_OWNER = 8,
	OFFSET_COLOR_RESULT = 24,
	OFFSET_CUSTOM_COLORS = 32,
	OFFSET_COLOR_FLAGS = 40,

	-- Aufbau der Struktur CHOOSEFONTW (64 Bit)
	SIZE_OF_CHOOSEFONT = 104,
	OFFSET_FONT_OWNER = 8,
	OFFSET_FONT_DESCRIPTION = 24,
	OFFSET_FONT_SIZE = 32,        -- in Zehntelpunkt
	OFFSET_FONT_FLAGS = 36,
	OFFSET_FONT_MINIMUM_SIZE = 92,

	comdlg32 = open_library("comdlg32.dll"),
	xChooseColor = link_function(comdlg32, "ChooseColorW", {C_POINTER}, C_INT),
	xChooseFont  = link_function(comdlg32, "ChooseFontW", {C_POINTER}, C_INT),

	-- Die 16 "benutzerdefinierten Farben" merkt sich Windows in diesem Speicher.
	custom_colors = allocate_data(16 * 4)

poke4(custom_colors, repeat(#FFFFFF, 16))

-- Ergebnis: die gewählte Farbe (#RRGGBB), oder -1 bei Abbruch.
public function ask_color(atom owner, atom initial_color)
	atom dialog_settings = allocate_data(SIZE_OF_CHOOSECOLOR)
	mem_set(dialog_settings, 0, SIZE_OF_CHOOSECOLOR)
	poke4(dialog_settings, SIZE_OF_CHOOSECOLOR)
	poke_pointer(dialog_settings + OFFSET_COLOR_OWNER, owner)
	poke4(dialog_settings + OFFSET_COLOR_RESULT, swap_red_and_blue(initial_color))
	poke_pointer(dialog_settings + OFFSET_CUSTOM_COLORS, custom_colors)
	poke4(dialog_settings + OFFSET_COLOR_FLAGS, or_bits(CC_START_WITH_COLOR, CC_SHOW_ALL))

	atom color = -1
	if c_func(xChooseColor, {dialog_settings}) then
		color = swap_red_and_blue(peek4u(dialog_settings + OFFSET_COLOR_RESULT))
	end if
	free(dialog_settings)
	return color
end function

-- Ergebnis: {Schriftname, Größe in Punkt}, oder {} bei Abbruch.
public function ask_font(atom owner, sequence initial_name, integer initial_size)
	atom font_description = allocate_font_description(initial_name, initial_size)
	atom dialog_settings = allocate_data(SIZE_OF_CHOOSEFONT)
	mem_set(dialog_settings, 0, SIZE_OF_CHOOSEFONT)
	poke4(dialog_settings, SIZE_OF_CHOOSEFONT)
	poke_pointer(dialog_settings + OFFSET_FONT_OWNER, owner)
	poke_pointer(dialog_settings + OFFSET_FONT_DESCRIPTION, font_description)
	poke4(dialog_settings + OFFSET_FONT_FLAGS, or_all({CF_SCREEN_FONTS, CF_START_WITH_FONT, CF_LIMIT_SIZE,
		CF_FIXED_WIDTH_ONLY, CF_MUST_EXIST, CF_NO_STYLES, CF_NO_SCRIPTS}))
	poke4(dialog_settings + OFFSET_FONT_MINIMUM_SIZE, {MINIMUM_FONT_SIZE, MAXIMUM_FONT_SIZE})

	sequence font = {}
	if c_func(xChooseFont, {dialog_settings}) then
		font = {
			peek_wide_text(font_description + OFFSET_FACE_NAME),
			floor(peek4s(dialog_settings + OFFSET_FONT_SIZE) / 10 + 0.5)
		}
	end if
	free(dialog_settings)
	free(font_description)
	return font
end function

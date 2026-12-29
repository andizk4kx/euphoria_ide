-- find_replace.e
-- Suchen und Ersetzen mit den Windows-Standarddialogen.
-- Der Dialog bleibt offen, während man im Editor weiterarbeitet. Bei jedem
-- Klick schickt er dem Hauptfenster die Nachricht FIND_DIALOG_MESSAGE.

include std/dll.e
include std/machine.e
include windows_api.e
include editor.e
include app_texts.e

constant
	FR_DOWN = #01,
	FR_WHOLE_WORD = #02,
	FR_MATCH_CASE = #04,
	FR_FIND_NEXT = #08,
	FR_REPLACE = #10,
	FR_REPLACE_ALL = #20,
	FR_DIALOG_CLOSED = #40,

	-- Aufbau der Struktur FINDREPLACEW (64 Bit)
	SIZE_OF_FINDREPLACE = 80,
	OFFSET_OWNER = 8,
	OFFSET_FLAGS = 24,
	OFFSET_SEARCH_TEXT = 32,
	OFFSET_REPLACEMENT = 40,
	OFFSET_SEARCH_TEXT_SIZE = 48,
	OFFSET_REPLACEMENT_SIZE = 50,
	TEXT_BUFFER_CHARACTERS = 1024,

	comdlg32 = open_library("comdlg32.dll"),
	xFindText    = link_function(comdlg32, "FindTextW", {C_POINTER}, C_POINTER),
	xReplaceText = link_function(comdlg32, "ReplaceTextW", {C_POINTER}, C_POINTER),

	-- Windows benutzt diesen Speicher, solange der Dialog offen ist.
	dialog_settings = allocate_data(SIZE_OF_FINDREPLACE),
	search_text_buffer = allocate_data(TEXT_BUFFER_CHARACTERS * 2),
	replacement_buffer = allocate_data(TEXT_BUFFER_CHARACTERS * 2)

public constant FIND_DIALOG_MESSAGE = register_window_message("commdlg_FindReplace")

atom dialog = NULL
sequence search_text = ""
sequence replacement = ""
integer is_case_sensitive = 0
integer is_whole_word = 0

procedure write_text_buffer(atom buffer, sequence text)
	sequence utf16 = bytes_to_utf16(text, CODE_PAGE_UTF8)
	if length(utf16) >= TEXT_BUFFER_CHARACTERS then
		utf16 = ""
	end if
	poke2(buffer, utf16 & 0)
end procedure

-- Öffnet den Dialog. Ein markiertes Wort wird als Suchtext übernommen.
procedure open_dialog(integer dialog_function, atom owner, atom editor)
	if dialog != NULL then
		remove_open_dialog(dialog)
		destroy_window(dialog)
	end if

	sequence selected_text = get_selected_text(editor)
	if length(selected_text) > 0 and find('\n', selected_text) = 0 then
		search_text = selected_text
	end if
	write_text_buffer(search_text_buffer, search_text)
	write_text_buffer(replacement_buffer, replacement)

	atom flags = FR_DOWN
	if is_case_sensitive then
		flags += FR_MATCH_CASE
	end if
	if is_whole_word then
		flags += FR_WHOLE_WORD
	end if

	mem_set(dialog_settings, 0, SIZE_OF_FINDREPLACE)
	poke4(dialog_settings, SIZE_OF_FINDREPLACE)
	poke_pointer(dialog_settings + OFFSET_OWNER, owner)
	poke4(dialog_settings + OFFSET_FLAGS, flags)
	poke_pointer(dialog_settings + OFFSET_SEARCH_TEXT, search_text_buffer)
	poke_pointer(dialog_settings + OFFSET_REPLACEMENT, replacement_buffer)
	poke2(dialog_settings + OFFSET_SEARCH_TEXT_SIZE, TEXT_BUFFER_CHARACTERS * 2)
	poke2(dialog_settings + OFFSET_REPLACEMENT_SIZE, TEXT_BUFFER_CHARACTERS * 2)

	dialog = c_func(dialog_function, {dialog_settings})
	add_open_dialog(dialog)
	move_dialog_to_right_edge(dialog, owner)
end procedure

public procedure open_find_dialog(atom owner, atom editor)
	open_dialog(xFindText, owner, editor)
end procedure

public procedure open_replace_dialog(atom owner, atom editor)
	open_dialog(xReplaceText, owner, editor)
end procedure

------------------------------------------------------------------------------
-- Ausführen. Alle Funktionen liefern den Text für die Statuszeile.
------------------------------------------------------------------------------

function find_next(atom editor, integer is_backward)
	integer result = find_text(editor, search_text, is_case_sensitive, is_whole_word, is_backward)
	if result = FIND_NOTHING then
		play_warning_sound()
		return sprintf(STATUS_NOT_FOUND, {search_text})
	elsif result = FIND_WRAPPED_AROUND then
		return STATUS_SEARCH_WRAPPED
	end if
	return ""
end function

-- Weitersuchen mit F3 und Umschalt+F3.
public function find_again(atom owner, atom editor, integer is_backward)
	if length(search_text) = 0 then
		open_find_dialog(owner, editor)
		return ""
	end if
	return find_next(editor, is_backward)
end function

-- Reagiert auf einen Klick im Dialog.
public function handle_find_dialog(atom editor, atom settings)
	atom flags = peek4u(settings + OFFSET_FLAGS)
	if and_bits(flags, FR_DIALOG_CLOSED) then
		remove_open_dialog(dialog)
		dialog = NULL
		return ""
	end if

	search_text = peek_wide_text(search_text_buffer)
	replacement = peek_wide_text(replacement_buffer)
	is_case_sensitive = and_bits(flags, FR_MATCH_CASE) != 0
	is_whole_word = and_bits(flags, FR_WHOLE_WORD) != 0

	if and_bits(flags, FR_REPLACE_ALL) then
		integer count = replace_all(editor, search_text, replacement, is_case_sensitive, is_whole_word)
		return sprintf(STATUS_REPLACED, count)
	elsif and_bits(flags, FR_REPLACE) then
		replace_selection(editor, search_text, replacement, is_case_sensitive, is_whole_word)
		return find_next(editor, 0)
	elsif and_bits(flags, FR_FIND_NEXT) then
		return find_next(editor, and_bits(flags, FR_DOWN) = 0)
	end if
	return ""
end function

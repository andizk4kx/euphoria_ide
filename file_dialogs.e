-- file_dialogs.e
-- Die Windows-Dialoge "Öffnen" und "Speichern unter".

include std/dll.e
include std/machine.e
include std/filesys.e
include std/math.e
include windows_api.e
include app_texts.e

constant
	OFN_OVERWRITEPROMPT = #00000002,
	OFN_HIDEREADONLY = #00000004,
	OFN_NOCHANGEDIR = #00000008,
	OFN_ALLOWMULTISELECT = #00000200,
	OFN_PATHMUSTEXIST = #00000800,
	OFN_FILEMUSTEXIST = #00001000,
	OFN_EXPLORER = #00080000,

	-- Aufbau der Struktur OPENFILENAMEW (64 Bit)
	SIZE_OF_OPENFILENAME = 152,
	OFFSET_OWNER = 8,
	OFFSET_FILTER = 24,
	OFFSET_FILTER_INDEX = 44,
	OFFSET_FILE_BUFFER = 48,
	OFFSET_FILE_BUFFER_SIZE = 56,
	OFFSET_FLAGS = 96,
	OFFSET_DEFAULT_EXTENSION = 104,

	FILE_BUFFER_CHARACTERS = 32768,
	FILTER_INDEX_EUPHORIA = 1,
	FILTER_INDEX_ALL = 2,

	-- Paare aus Beschreibung und Muster, jeweils mit 0 getrennt
	source_file_filter = allocate_wide_text(
		FILTER_EUPHORIA_FILES & 0 & "*.ex;*.exw;*.e;*.ew" & 0 &
		FILTER_ALL_FILES & 0 & "*.*" & 0),
	interpreter_filter = allocate_wide_text(
		FILTER_INTERPRETER & 0 & "eui*.exe" & 0 &
		FILTER_PROGRAMS & 0 & "*.exe" & 0),
	default_extension = allocate_wide_text("ex"),

	comdlg32 = open_dll("comdlg32.dll"),
	xGetOpenFileName = define_c_func(comdlg32, "GetOpenFileNameW", {C_POINTER}, C_INT),
	xGetSaveFileName = define_c_func(comdlg32, "GetSaveFileNameW", {C_POINTER}, C_INT)

-- Liest die nullgetrennte Liste aus dem Dialogpuffer.
function read_text_list(atom address)
	sequence texts = {}
	while peek2u(address) != 0 do
		texts = append(texts, peek_wide_text(address))
		address += (length(peek_wstring(address)) + 1) * 2
	end while
	return texts
end function

-- Ergebnis: Liste der Texte aus dem Dialog, {} bei Abbruch.
function run_file_dialog(integer dialog_function, atom owner, sequence suggested_name, integer filter_index, atom flags, atom filter = source_file_filter)
	atom file_buffer = allocate_data(FILE_BUFFER_CHARACTERS * 2)
	mem_set(file_buffer, 0, FILE_BUFFER_CHARACTERS * 2)
	poke2(file_buffer, bytes_to_utf16(suggested_name, CODE_PAGE_UTF8))

	atom settings = allocate_data(SIZE_OF_OPENFILENAME)
	mem_set(settings, 0, SIZE_OF_OPENFILENAME)
	poke4(settings, SIZE_OF_OPENFILENAME)
	poke_pointer(settings + OFFSET_OWNER, owner)
	poke_pointer(settings + OFFSET_FILTER, filter)
	poke4(settings + OFFSET_FILTER_INDEX, filter_index)
	poke_pointer(settings + OFFSET_FILE_BUFFER, file_buffer)
	poke4(settings + OFFSET_FILE_BUFFER_SIZE, FILE_BUFFER_CHARACTERS)
	poke4(settings + OFFSET_FLAGS, or_all({flags, OFN_EXPLORER, OFN_HIDEREADONLY, OFN_NOCHANGEDIR, OFN_PATHMUSTEXIST}))
	poke_pointer(settings + OFFSET_DEFAULT_EXTENSION, default_extension)

	sequence texts = {}
	if c_func(dialog_function, {settings}) then
		texts = read_text_list(file_buffer)
	end if
	free(settings)
	free(file_buffer)
	return texts
end function

-- Ergebnis: Liste der gewählten Dateien (vollständige Pfade), {} bei Abbruch.
public function ask_files_to_open(atom owner)
	sequence texts = run_file_dialog(xGetOpenFileName, owner, "", FILTER_INDEX_EUPHORIA,
		or_bits(OFN_ALLOWMULTISELECT, OFN_FILEMUSTEXIST))
	if length(texts) <= 1 then
		return texts
	end if

	-- Bei mehreren Dateien liefert Windows zuerst den Ordner, dann die Namen.
	sequence folder = texts[1]
	if folder[$] != '\\' then
		folder &= '\\'
	end if
	sequence paths = {}
	for index = 2 to length(texts) do
		paths = append(paths, folder & texts[index])
	end for
	return paths
end function

-- Ergebnis: vollständiger Pfad, "" bei Abbruch.
public function ask_file_to_save(atom owner, sequence suggested_name)
	integer filter_index = FILTER_INDEX_ALL
	if find('.', filename(suggested_name)) = 0 then
		filter_index = FILTER_INDEX_EUPHORIA
	end if
	sequence texts = run_file_dialog(xGetSaveFileName, owner, suggested_name, filter_index, OFN_OVERWRITEPROMPT)
	if length(texts) = 0 then
		return ""
	end if
	return texts[1]
end function

-- Ergebnis: vollständiger Pfad der gewählten Programmdatei, "" bei Abbruch.
public function ask_interpreter(atom owner, sequence current_path)
	sequence texts = run_file_dialog(xGetOpenFileName, owner, current_path, 1, OFN_FILEMUSTEXIST, interpreter_filter)
	if length(texts) = 0 then
		return ""
	end if
	return texts[1]
end function

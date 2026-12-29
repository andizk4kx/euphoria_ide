-- document_tabs.e
-- Verwaltet die geöffneten Dokumente und die Tab-Leiste.
-- Jeder Tab gehört zu genau einem Dokument mit eigenem Editor.
-- Tab-Nummer und Position in der Liste "documents" sind immer gleich.

include std/dll.e
include std/machine.e
include std/filesys.e
include windows_api.e
include file_dialogs.e
include text_file.e
include editor.e
include color_settings.e
include app_texts.e

-- Felder eines Dokuments
enum
	DOCUMENT_PATH,        -- vollständiger Pfad, "" wenn noch nie gespeichert
	DOCUMENT_NAME,        -- Name auf dem Tab
	DOCUMENT_EDITOR,      -- Handle des Editorfensters
	DOCUMENT_ENCODING,    -- ENCODING_... aus text_file.e
	DOCUMENT_FILE_STATE   -- Stand der Datei beim letzten Laden oder Speichern

constant
	EUPHORIA_EXTENSIONS = {"e", "ex", "exw", "ew", "exu", "eu", "edb"},

	TCM_DELETEITEM = #1308, TCM_GETCURSEL = #130B, TCM_SETCURSEL = #130C,
	TCM_HITTEST = #130D, TCM_ADJUSTRECT = #1328, TCM_SETITEM = #133D, TCM_INSERTITEM = #133E,
	TCIF_TEXT = #0001,

	-- Aufbau der Struktur TCITEMW (64 Bit)
	SIZE_OF_TAB_ITEM = 40,
	OFFSET_TAB_TEXT = 16,

	-- Struktur TCHITTESTINFO: x, y und ein Ergebnisfeld
	SIZE_OF_HIT_TEST = 12

public constant
	NOTIFY_TAB_SELECTED = -551,
	NOTIFY_RIGHT_CLICK = -5

sequence documents = {}
integer active_index = 0        -- 0 = kein Dokument
integer untitled_counter = 0
atom main_window = NULL
atom tab_control = NULL
sequence editor_area = {0, 0, 0, 0}   -- x, y, Breite, Höhe

------------------------------------------------------------------------------
-- Abfragen
------------------------------------------------------------------------------

public function get_active_editor()
	if active_index = 0 then
		return NULL
	end if
	return documents[active_index][DOCUMENT_EDITOR]
end function

public function get_active_encoding_name()
	if active_index = 0 then
		return ""
	end if
	return ENCODING_NAMES[documents[active_index][DOCUMENT_ENCODING]]
end function

-- Pfad des aktiven Dokuments, "" wenn es noch nie gespeichert wurde.
public function get_active_path()
	return documents[active_index][DOCUMENT_PATH]
end function

public function get_active_text()
	return get_editor_text(get_active_editor())
end function

public function is_active_document_euphoria()
	return is_euphoria_file(get_active_path())
end function

-- Text einer geöffneten Datei, auch mit ungespeicherten Änderungen.
-- Ergebnis: -1 wenn die Datei nicht geöffnet ist.
public function get_open_document_text(sequence path)
	integer index = find_document_by_path(path)
	if index = 0 then
		return -1
	end if
	return get_editor_text(documents[index][DOCUMENT_EDITOR])
end function

-- Pfad für die Titelzeile; bei neuen Dokumenten der vorläufige Name.
public function get_active_display_name()
	if active_index = 0 then
		return ""
	end if
	if length(documents[active_index][DOCUMENT_PATH]) > 0 then
		return documents[active_index][DOCUMENT_PATH]
	end if
	return documents[active_index][DOCUMENT_NAME]
end function

-- Ergebnis: Index des Dokuments, oder 0 wenn die Datei nicht geöffnet ist.
function find_document_by_path(sequence path)
	for index = 1 to length(documents) do
		if length(documents[index][DOCUMENT_PATH]) > 0
		and is_same_path(documents[index][DOCUMENT_PATH], path) then
			return index
		end if
	end for
	return 0
end function

function find_document_by_editor(atom editor)
	for index = 1 to length(documents) do
		if documents[index][DOCUMENT_EDITOR] = editor then
			return index
		end if
	end for
	return 0
end function

-- Neue Dokumente ohne Dateiendung gelten als Euphoria-Quelltext.
function is_euphoria_file(sequence path)
	if length(path) = 0 then
		return 1
	end if
	sequence extension = fileext(path)
	for index = 1 to length(EUPHORIA_EXTENSIONS) do
		if is_same_path(extension, EUPHORIA_EXTENSIONS[index]) then
			return 1
		end if
	end for
	return 0
end function

------------------------------------------------------------------------------
-- Tab-Leiste
------------------------------------------------------------------------------

public procedure create_tab_control(atom parent, atom font)
	main_window = parent
	tab_control = create_child_window("SysTabControl32", parent, WS_VISIBLE)
	send_message(tab_control, WM_SETFONT, font, 0)
end procedure

procedure send_tab_text(integer message, integer index, sequence text)
	atom item = allocate_data(SIZE_OF_TAB_ITEM)
	mem_set(item, 0, SIZE_OF_TAB_ITEM)
	atom wide_text = allocate_wide_text(text)
	poke4(item, TCIF_TEXT)
	poke_pointer(item + OFFSET_TAB_TEXT, wide_text)
	send_message(tab_control, message, index - 1, item)
	free(wide_text)
	free(item)
end procedure

-- Zeigt den Namen, bei ungespeicherten Änderungen mit einem * davor.
procedure update_tab_text(integer index)
	sequence text = documents[index][DOCUMENT_NAME]
	if is_editor_modified(documents[index][DOCUMENT_EDITOR]) then
		text = "*" & text
	end if
	send_tab_text(TCM_SETITEM, index, escape_ampersands(text))
end procedure

public procedure update_tab_text_of_editor(atom editor)
	integer index = find_document_by_editor(editor)
	if index > 0 then
		update_tab_text(index)
	end if
end procedure

function get_tab_bar_height(integer width)
	atom rectangle = allocate_data(16)
	poke4(rectangle, {0, 0, width, 1000})
	send_message(tab_control, TCM_ADJUSTRECT, 0, rectangle)
	integer height = peek4s(rectangle + 4)
	free(rectangle)
	return height
end function

procedure place_active_editor()
	if active_index > 0 then
		move_window(documents[active_index][DOCUMENT_EDITOR],
			editor_area[1], editor_area[2], editor_area[3], editor_area[4])
	end if
end procedure

-- Verteilt den Platz rechts von x auf Tab-Leiste und Editor.
public procedure resize_document_area(integer x, integer width, integer height)
	integer tab_bar_height = get_tab_bar_height(width)
	integer editor_height = height - tab_bar_height
	if editor_height < 0 then
		editor_height = 0
	end if
	move_window(tab_control, x, 0, width, tab_bar_height)
	editor_area = {x, tab_bar_height, width, editor_height}
	place_active_editor()
end procedure

public procedure activate_document(integer index)
	atom previous_editor = get_active_editor()
	active_index = index
	atom editor = documents[index][DOCUMENT_EDITOR]

	send_message(tab_control, TCM_SETCURSEL, index - 1)
	place_active_editor()
	show_window(editor, SW_SHOWNORMAL)
	if previous_editor != NULL and previous_editor != editor then
		show_window(previous_editor, SW_HIDE)
	end if
	set_focus(editor)
end procedure

-- Der Benutzer hat einen Tab angeklickt.
public procedure activate_clicked_tab()
	activate_document(send_message(tab_control, TCM_GETCURSEL) + 1)
end procedure

-- Aktiviert den Tab an der Bildschirmposition {x, y}.
-- Ergebnis: 0 wenn dort kein Tab ist, sonst 1.
public function activate_tab_at(sequence screen_position)
	atom hit_test = allocate_data(SIZE_OF_HIT_TEST)
	poke4(hit_test, screen_to_client(tab_control, screen_position) & 0)
	atom index = send_message(tab_control, TCM_HITTEST, 0, hit_test) + 1
	free(hit_test)
	if index < 1 or index > length(documents) then
		return 0
	end if
	activate_document(index)
	return 1
end function

-- step: 1 = nächster Tab, -1 = vorheriger Tab. Am Ende geht es vorn weiter.
public procedure activate_neighbor_tab(integer step)
	integer index = active_index + step
	if index > length(documents) then
		index = 1
	elsif index < 1 then
		index = length(documents)
	end if
	activate_document(index)
end procedure

------------------------------------------------------------------------------
-- Dokumente anlegen und öffnen
------------------------------------------------------------------------------

procedure show_file_message(sequence message_text, sequence name, atom icon)
	show_message_box(main_window, APP_NAME, sprintf(message_text, {name}), or_bits(MB_OK, icon))
end procedure

procedure add_document(sequence path, sequence name, sequence text, integer encoding)
	atom editor = create_editor(main_window)
	set_highlighting(editor, is_euphoria_file(path))
	set_editor_text(editor, text)

	object file_state = -1
	if length(path) > 0 then
		file_state = get_file_state(path)
	end if
	documents = append(documents, {path, name, editor, encoding, file_state})
	send_tab_text(TCM_INSERTITEM, length(documents), name)
	update_tab_text(length(documents))
	activate_document(length(documents))
end procedure

public procedure new_document()
	untitled_counter += 1
	add_document("", sprintf(UNTITLED_NAME, untitled_counter), "", ENCODING_UTF8)
end procedure

procedure remove_document(integer index)
	atom editor = documents[index][DOCUMENT_EDITOR]
	documents = remove(documents, index)
	send_message(tab_control, TCM_DELETEITEM, index - 1)

	-- Zuerst ein anderes Dokument zeigen, dann den alten Editor entfernen.
	active_index = 0
	if length(documents) = 0 then
		new_document()
	elsif index > length(documents) then
		activate_document(length(documents))
	else
		activate_document(index)
	end if
	destroy_window(editor)
end procedure

-- Ein leeres, unbenutztes "Unbenannt" verschwindet, sobald eine Datei geöffnet wird.
function is_unused_document(integer index)
	atom editor = documents[index][DOCUMENT_EDITOR]
	return length(documents[index][DOCUMENT_PATH]) = 0
		and is_editor_empty(editor)
		and not is_editor_modified(editor)
end function

-- Öffnet die Datei oder wechselt zu ihrem Tab, wenn sie schon offen ist.
-- Ergebnis: 1 bei Erfolg, sonst 0.
public function open_document(sequence path)
	sequence full_path = get_full_path(path)
	integer open_index = find_document_by_path(full_path)
	if open_index > 0 then
		activate_document(open_index)
		return 1
	end if

	object file_content = load_text_file(full_path)
	if atom(file_content) then
		show_file_message(ERROR_CANNOT_OPEN, full_path, MB_ICONERROR)
		return 0
	end if

	integer replaces_unused_document = 0
	if length(documents) = 1 then
		replaces_unused_document = is_unused_document(1)
	end if
	add_document(full_path, filename(full_path), file_content[1], file_content[2])
	if replaces_unused_document then
		remove_document(1)
	end if
	return 1
end function

public procedure ask_and_open_documents()
	sequence paths = ask_files_to_open(main_window)
	for index = 1 to length(paths) do
		open_document(paths[index])
	end for
end procedure

------------------------------------------------------------------------------
-- Dokumente speichern und schließen
-- Alle Funktionen liefern 1 bei Erfolg und 0 bei Abbruch oder Fehler.
------------------------------------------------------------------------------

function write_document(integer index, sequence path)
	atom editor = documents[index][DOCUMENT_EDITOR]
	sequence text = get_editor_text(editor)
	integer encoding = documents[index][DOCUMENT_ENCODING]

	if not can_encode(text, encoding) then
		show_file_message(INFO_ENCODING_CHANGED, path, MB_ICONINFORMATION)
		encoding = ENCODING_UTF8
	end if
	if not save_text_file(path, text, encoding) then
		show_file_message(ERROR_CANNOT_SAVE, path, MB_ICONERROR)
		return 0
	end if

	documents[index][DOCUMENT_PATH] = path
	documents[index][DOCUMENT_NAME] = filename(path)
	documents[index][DOCUMENT_ENCODING] = encoding
	documents[index][DOCUMENT_FILE_STATE] = get_file_state(path)
	set_highlighting(editor, is_euphoria_file(path))
	mark_editor_as_saved(editor)
	update_tab_text(index)
	return 1
end function

function save_document_as(integer index)
	sequence suggested_name = documents[index][DOCUMENT_PATH]
	if length(suggested_name) = 0 then
		suggested_name = documents[index][DOCUMENT_NAME]
	end if
	sequence path = ask_file_to_save(main_window, suggested_name)
	if length(path) = 0 then
		return 0
	end if

	integer open_index = find_document_by_path(path)
	if open_index > 0 and open_index != index then
		show_file_message(ERROR_ALREADY_OPEN, path, MB_ICONERROR)
		return 0
	end if
	return write_document(index, path)
end function

function save_document(integer index)
	sequence path = documents[index][DOCUMENT_PATH]
	if length(path) = 0 then
		return save_document_as(index)
	end if

	if not equal(get_file_state(path), documents[index][DOCUMENT_FILE_STATE]) then
		integer answer = show_message_box(main_window, APP_NAME,
			sprintf(ASK_OVERWRITE_CHANGED_FILE, {path}), or_bits(MB_YESNO, MB_ICONWARNING))
		if answer != ANSWER_YES then
			return 0
		end if
	end if
	return write_document(index, path)
end function

public procedure save_active_document()
	save_document(active_index)
end procedure

public procedure save_active_document_as()
	save_document_as(active_index)
end procedure

public procedure save_all_documents()
	integer original_index = active_index
	for index = 1 to length(documents) do
		if is_editor_modified(documents[index][DOCUMENT_EDITOR]) then
			activate_document(index)
			if not save_document(index) then
				return
			end if
		end if
	end for
	activate_document(original_index)
end procedure

-- Vor dem Starten: Das aktive Dokument muss als Datei vorliegen. Andere
-- geänderte Dateien werden mitgespeichert, weil das Programm sie einbinden kann.
public function save_documents_before_run()
	if length(documents[active_index][DOCUMENT_PATH]) = 0 then
		if not save_document_as(active_index) then
			return 0
		end if
	end if
	for index = 1 to length(documents) do
		if length(documents[index][DOCUMENT_PATH]) > 0
		and is_editor_modified(documents[index][DOCUMENT_EDITOR]) then
			if not save_document(index) then
				return 0
			end if
		end if
	end for
	return 1
end function

public procedure apply_settings_to_all_documents()
	for index = 1 to length(documents) do
		apply_settings(documents[index][DOCUMENT_EDITOR], get_settings())
	end for
end procedure

public procedure clear_all_errors()
	for index = 1 to length(documents) do
		clear_error(documents[index][DOCUMENT_EDITOR])
	end for
end procedure

-- Fragt bei ungespeicherten Änderungen nach. Ergebnis 0 = nicht schließen.
function confirm_close(integer index)
	if not is_editor_modified(documents[index][DOCUMENT_EDITOR]) then
		return 1
	end if
	activate_document(index)
	integer answer = show_message_box(main_window, APP_NAME,
		sprintf(ASK_SAVE_CHANGES, {documents[index][DOCUMENT_NAME]}),
		or_bits(MB_YESNOCANCEL, MB_ICONWARNING))
	if answer = ANSWER_YES then
		return save_document(index)
	end if
	return answer = ANSWER_NO
end function

public procedure close_active_document()
	if confirm_close(active_index) then
		remove_document(active_index)
	end if
end procedure

-- Vor dem Beenden. Ergebnis 0 = der Benutzer möchte weiterarbeiten.
public function confirm_close_all()
	for index = 1 to length(documents) do
		if not confirm_close(index) then
			return 0
		end if
	end for
	return 1
end function

------------------------------------------------------------------------------
-- Sitzung
------------------------------------------------------------------------------

-- Ergebnis: Liste aus {Pfad, Zeile des Cursors} aller gespeicherten Dokumente.
public function get_open_files()
	sequence open_files = {}
	for index = 1 to length(documents) do
		if length(documents[index][DOCUMENT_PATH]) > 0 then
			sequence cursor_location = get_cursor_location(documents[index][DOCUMENT_EDITOR])
			open_files = append(open_files, {documents[index][DOCUMENT_PATH], cursor_location[1]})
		end if
	end for
	return open_files
end function

-- Öffnet die Dateien der letzten Sitzung. Inzwischen gelöschte werden ausgelassen.
public procedure restore_open_files(sequence open_files, sequence active_file)
	for index = 1 to length(open_files) do
		if file_exists(utf8_to_ansi(open_files[index][1])) then
			if open_document(open_files[index][1]) then
				go_to_line(get_active_editor(), open_files[index][2])
			end if
		end if
	end for
	integer active_file_index = find_document_by_path(active_file)
	if active_file_index > 0 then
		activate_document(active_file_index)
	end if
end procedure

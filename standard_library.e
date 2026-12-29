-- standard_library.e
-- Alle Namen aus der Standardbibliothek (include\std mit Unterordnern), egal
-- ob das aktive Dokument sie einbindet. Damit kann die IDE auch Namen
-- vorschlagen, deren Include noch fehlt.
-- Gelesen wird beim ersten Gebrauch, danach nur nach einem Interpreterwechsel.

include std/filesys.e
include std/sort.e
include std/text.e
include windows_api.e
include text_file.e
include source_scanner.e
include interpreter.e

-- Felder eines Namens aus der Bibliothek
public enum
	LIBRARY_NAME,
	LIBRARY_INCLUDE,      -- "std/text.e", so wie es hinter "include" steht
	LIBRARY_NAMESPACE,    -- Namensraum der Datei, z.B. "map", sonst ""
	LIBRARY_SIGNATURE     -- wie SYMBOL_SIGNATURE

constant
	LIBRARY_FOLDER = "std",

	-- safe.e ersetzt memory.e nur bei der Fehlersuche. Beide bindet man nicht
	-- selbst ein, ihre öffentlichen Namen kommen mit machine.e.
	SKIPPED_INCLUDE = "std/safe.e",
	INTERNAL_INCLUDE = "std/memory.e",
	INTERNAL_INCLUDE_OWNER = "std/machine.e",

	-- Diese Namen aus machine.e gibt es unter Windows nicht.
	UNIX_NAMES = {"STDLIB", "MMAP", "MUNMAP", "MPROTECT", "MAP_PRIVATE", "MAP_FAILED", "MAP_ANONYMOUS"}

sequence library_symbols = {}
sequence library_include_folder = ""   -- zu diesem Ordner gehören die Namen

procedure add_library_file(sequence path, sequence include_path)
	object file_content = load_text_file(path)
	if atom(file_content) or equal(include_path, SKIPPED_INCLUDE) then
		return
	end if

	integer lowest_scope = SCOPE_EXPORT
	if equal(include_path, INTERNAL_INCLUDE) then
		include_path = INTERNAL_INCLUDE_OWNER
		lowest_scope = SCOPE_PUBLIC
	end if

	sequence source = scan_source(file_content[1])
	sequence known_names = UNIX_NAMES   -- wächst mit: In ifdef-Zweigen steht mancher Name mehrfach.
	for index = 1 to length(source[SOURCE_SYMBOLS]) do
		sequence symbol = source[SOURCE_SYMBOLS][index]
		if symbol[SYMBOL_SCOPE] >= lowest_scope and not find(symbol[SYMBOL_NAME], known_names) then
			known_names = append(known_names, symbol[SYMBOL_NAME])
			library_symbols = append(library_symbols, {symbol[SYMBOL_NAME], include_path,
				source[SOURCE_NAMESPACE], symbol[SYMBOL_SIGNATURE]})
		end if
	end for
end procedure

-- folder_name: Pfad ab dem Include-Ordner, z.B. "std/net"
procedure add_library_folder(sequence folder_name)
	sequence folder = library_include_folder & '\\' & folder_name
	object entries = dir(utf8_to_ansi(folder))
	if atom(entries) then
		return
	end if
	for index = 1 to length(entries) do
		sequence name = ansi_to_utf8(entries[index][D_NAME])
		if find('d', entries[index][D_ATTRIBUTES]) then
			if name[1] != '.' then
				add_library_folder(folder_name & '/' & name)
			end if
		elsif is_same_path(fileext(name), "e") then
			add_library_file(folder & '\\' & name, folder_name & '/' & name)
		end if
	end for
end procedure

function compare_ignoring_case(sequence first, sequence second)
	return compare({lower(first[LIBRARY_NAME]), first}, {lower(second[LIBRARY_NAME]), second})
end function

-- Alle Namen, alphabetisch sortiert. Leer, solange kein Interpreter bekannt ist.
public function get_library_symbols()
	if length(get_interpreter()) = 0 then
		return {}
	end if
	if not equal(library_include_folder, get_include_folder()) then
		library_include_folder = get_include_folder()
		library_symbols = {}
		add_library_folder(LIBRARY_FOLDER)
		library_symbols = custom_sort(routine_id("compare_ignoring_case"), library_symbols)
	end if
	return library_symbols
end function

-- Die Namen hinter einem Namensraum der Bibliothek, z.B. "map:".
public function get_library_namespace_symbols(sequence namespace_name)
	sequence symbols = get_library_symbols()
	sequence found_symbols = {}
	for index = 1 to length(symbols) do
		if equal(symbols[index][LIBRARY_NAMESPACE], namespace_name) then
			found_symbols = append(found_symbols, symbols[index])
		end if
	end for
	return found_symbols
end function

-- Ein Name kann in mehreren Dateien vorkommen. namespace_name darf "" sein.
public function find_library_symbols(sequence namespace_name, sequence name)
	sequence symbols = get_library_symbols()
	if length(namespace_name) > 0 then
		symbols = get_library_namespace_symbols(namespace_name)
	end if
	sequence found_symbols = {}
	for index = 1 to length(symbols) do
		if equal(symbols[index][LIBRARY_NAME], name) then
			found_symbols = append(found_symbols, symbols[index])
		end if
	end for
	return found_symbols
end function

-- symbol_index.e
-- Welche Namen sind im aktiven Dokument sichtbar? Dazu gehören eigene Namen,
-- die Namen aus eingebundenen Dateien und die eingebauten Routinen.

include std/filesys.e
include windows_api.e
include text_file.e
include source_scanner.e
include builtin_routines.e
include document_tabs.e
include interpreter.e

-- Wie eine Datei erreicht wird, bestimmt, welche ihrer Namen sichtbar sind.
constant
	REACHED_BY_GLOBAL = SCOPE_GLOBAL,           -- irgendwo eingebunden: nur global
	REACHED_BY_PUBLIC_INCLUDE = SCOPE_PUBLIC,   -- weitergereicht: public und global
	REACHED_DIRECTLY = SCOPE_EXPORT             -- selbst eingebunden: auch export

constant BUILTIN_NAMESPACE = "eu"

-- Zusätzliches Feld zu den SYMBOL_... aus source_scanner.e:
-- die Datei mit der Deklaration, "" = aktives Dokument oder eingebaut.
-- Bei eingebauten Routinen ist SYMBOL_FIRST_LINE = 0.
public constant SYMBOL_PATH = SYMBOL_LAST_LINE + 1

function create_builtin_symbols()
	sequence symbols = {}
	for index = 1 to length(BUILTIN_ROUTINES) do
		sequence routine_info = BUILTIN_ROUTINES[index]
		sequence signature = routine_info[ROUTINE_KIND] & ' ' & routine_info[ROUTINE_NAME] & routine_info[ROUTINE_PARAMETERS]
		symbols = append(symbols, {routine_info[ROUTINE_NAME], SCOPE_GLOBAL, signature, 0, 0, ""})
	end for
	return symbols
end function

constant BUILTIN_SYMBOLS = create_builtin_symbols()

------------------------------------------------------------------------------
-- Dateien lesen
------------------------------------------------------------------------------

-- Felder eines Eintrags im Zwischenspeicher
enum
	CACHE_PATH,
	CACHE_VERSION,   -- Text (bei geöffneten Dateien) oder Stand der Datei
	CACHE_SOURCE     -- Ergebnis von scan_source()

sequence cache = {}

-- Untersucht eine Datei, aber nur wenn sie sich seit dem letzten Mal geändert hat.
-- Bei geöffneten Dateien zählt der Text im Editor, auch wenn er noch nicht gespeichert ist.
-- Ergebnis: siehe SOURCE_... in source_scanner.e
function get_source(sequence path)
	object open_text = get_open_document_text(path)
	object version = open_text
	if atom(open_text) then
		version = get_file_state(path)
	end if

	integer cache_index = 0
	for index = 1 to length(cache) do
		if equal(cache[index][CACHE_PATH], path) then
			if equal(cache[index][CACHE_VERSION], version) then
				return cache[index][CACHE_SOURCE]
			end if
			cache_index = index
			exit
		end if
	end for

	sequence source = {"", {}, {}}
	if sequence(open_text) then
		source = scan_source(open_text)
	else
		object file_content = load_text_file(path)
		if sequence(file_content) then
			source = scan_source(file_content[1])
		end if
	end if

	if cache_index > 0 then
		cache[cache_index] = {path, version, source}
	else
		cache = append(cache, {path, version, source})
	end if
	return source
end function

-- Sucht eine Include-Datei wie Euphoria: neben der einbindenden Datei,
-- beim aktiven Dokument und zuletzt bei den mitgelieferten Dateien.
-- Ergebnis: vollständiger Pfad, oder "" wenn die Datei nicht gefunden wurde.
public function find_include_file(sequence include_path, sequence including_file)
	sequence folders = {
		get_folder(including_file),
		get_folder(get_active_path()),
		get_include_folder(),
		""   -- für vollständige Pfade
	}
	for index = 1 to length(folders) do
		sequence path = include_path
		if length(folders[index]) > 0 then
			path = folders[index] & '\\' & include_path
		end if
		path = get_full_path(path)
		if file_exists(utf8_to_ansi(path)) then
			return path
		end if
	end for
	return ""
end function

------------------------------------------------------------------------------
-- Namen sammeln
------------------------------------------------------------------------------

sequence found_symbols = {}
sequence visited_paths = {}
sequence visited_reaches = {}

procedure collect_file(sequence path, integer reach)
	-- Jede Datei nur einmal, außer sie wird jetzt auf direkterem Weg erreicht.
	integer visited_index = find(path, visited_paths)
	if visited_index = 0 then
		visited_paths = append(visited_paths, path)
		visited_reaches = append(visited_reaches, reach)
	elsif visited_reaches[visited_index] <= reach then
		return
	else
		visited_reaches[visited_index] = reach
	end if

	sequence source = get_source(path)
	for index = 1 to length(source[SOURCE_SYMBOLS]) do
		if source[SOURCE_SYMBOLS][index][SYMBOL_SCOPE] >= reach then
			found_symbols = append(found_symbols, source[SOURCE_SYMBOLS][index] & {path})
		end if
	end for

	for index = 1 to length(source[SOURCE_INCLUDES]) do
		sequence include_info = source[SOURCE_INCLUDES][index]
		sequence include_file = find_include_file(include_info[INCLUDE_PATH], path)
		if length(include_file) > 0 then
			if include_info[INCLUDE_IS_PUBLIC] and reach != REACHED_BY_GLOBAL then
				collect_file(include_file, REACHED_BY_PUBLIC_INCLUDE)
			elsif not is_standard_include(include_file) then
				-- Die mitgelieferten Dateien enthalten keine globalen Namen.
				collect_file(include_file, REACHED_BY_GLOBAL)
			end if
		end if
	end for
end procedure

-- Ergebnis: Liste aus {Pfad, Namensraum} der direkten Includes.
function get_active_includes(sequence active_source)
	sequence active_includes = {}
	for index = 1 to length(active_source[SOURCE_INCLUDES]) do
		sequence include_info = active_source[SOURCE_INCLUDES][index]
		sequence include_file = find_include_file(include_info[INCLUDE_PATH], get_active_path())
		if length(include_file) > 0 then
			sequence include_namespace = include_info[INCLUDE_NAMESPACE]
			if length(include_namespace) = 0 then
				sequence include_source = get_source(include_file)
				include_namespace = include_source[SOURCE_NAMESPACE]
			end if
			active_includes = append(active_includes, {include_file, include_namespace})
		end if
	end for
	return active_includes
end function

sequence last_active_text = ""
sequence last_active_source = {"", {}, {}}

function get_active_source()
	sequence active_text = get_active_text()
	if not equal(active_text, last_active_text) then
		last_active_text = active_text
		last_active_source = scan_source(active_text)
	end if
	return last_active_source
end function

-- Die Routinen des aktiven Dokuments in der Reihenfolge im Text.
public function get_active_routines()
	sequence active_source = get_active_source()
	sequence routines = {}
	for index = 1 to length(active_source[SOURCE_SYMBOLS]) do
		-- Nur Routinen haben eine Signatur.
		if length(active_source[SOURCE_SYMBOLS][index][SYMBOL_SIGNATURE]) > 0 then
			routines = append(routines, active_source[SOURCE_SYMBOLS][index])
		end if
	end for
	return routines
end function

-- Alle Namen, die man in der Zeile (ab 1 gezählt) benutzen kann.
public function get_visible_symbols(integer line_number)
	sequence active_source = get_active_source()
	found_symbols = BUILTIN_SYMBOLS
	visited_paths = {}
	visited_reaches = {}

	for index = 1 to length(active_source[SOURCE_SYMBOLS]) do
		sequence symbol = active_source[SOURCE_SYMBOLS][index]
		if symbol[SYMBOL_LAST_LINE] = 0
		or (line_number >= symbol[SYMBOL_FIRST_LINE] and line_number <= symbol[SYMBOL_LAST_LINE]) then
			-- Eigene Namen zuerst: Sie haben Vorrang vor gleichnamigen anderen.
			found_symbols = prepend(found_symbols, symbol & {""})
		end if
	end for

	sequence active_includes = get_active_includes(active_source)
	for index = 1 to length(active_includes) do
		collect_file(active_includes[index][1], REACHED_DIRECTLY)
	end for
	return found_symbols
end function

-- Die Namen hinter einem Namensraum, z.B. "map:".
public function get_namespace_symbols(sequence namespace_name)
	if equal(namespace_name, BUILTIN_NAMESPACE) then
		return BUILTIN_SYMBOLS
	end if

	found_symbols = {}
	visited_paths = {}
	visited_reaches = {}
	sequence active_includes = get_active_includes(get_active_source())
	for index = 1 to length(active_includes) do
		if equal(active_includes[index][2], namespace_name) then
			collect_file(active_includes[index][1], REACHED_DIRECTLY)
		end if
	end for
	return found_symbols
end function

-- Die Namensräume, die im aktiven Dokument benutzt werden können.
public function get_namespaces()
	sequence namespaces = {BUILTIN_NAMESPACE}
	sequence active_includes = get_active_includes(get_active_source())
	for index = 1 to length(active_includes) do
		if length(active_includes[index][2]) > 0 then
			namespaces = append(namespaces, active_includes[index][2])
		end if
	end for
	return namespaces
end function

-- Sucht einen Namen, wie er in der Zeile gültig ist. namespace_name darf "" sein.
-- Ergebnis: das Symbol, oder {} wenn der Name unbekannt ist.
public function find_symbol(sequence namespace_name, sequence name, integer line_number)
	sequence symbols
	if length(namespace_name) > 0 then
		symbols = get_namespace_symbols(namespace_name)
	else
		symbols = get_visible_symbols(line_number)
	end if
	for index = 1 to length(symbols) do
		if equal(symbols[index][SYMBOL_NAME], name) then
			return symbols[index]
		end if
	end for
	return {}
end function

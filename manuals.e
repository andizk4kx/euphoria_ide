-- manuals.e
-- Welches Handbuch öffnet F1? Zur Auswahl steht jeder Unterordner mit einer
-- index.html, und zwar in diesen beiden docs-Ordnern:
--   * neben der IDE, z.B. docs\html_de und docs\html_en
--   * beim Interpreter, z.B. C:\euphoria\docs\html
-- Ein neues Handbuch muss man also nur in einen docs-Ordner legen.

include std/filesys.e
include std/sort.e
include windows_api.e
include interpreter.e

constant
	DOCS_FOLDER_NAME = "docs",
	DEFAULT_MANUAL_NAME = "html"   -- so heißt das mitgelieferte Handbuch

public constant MANUAL_START_PAGE = "index.html"

sequence chosen_manual = ""   -- vollständiger Pfad des Ordners, "" = automatisch

function is_manual_folder(sequence folder)
	if length(folder) = 0 then
		return 0
	end if
	return file_exists(utf8_to_ansi(folder & '\\' & MANUAL_START_PAGE))
end function

-- Ergebnis: sortierte Liste der Handbücher in einem docs-Ordner.
function find_manuals_in(sequence docs_folder)
	sequence manuals = {}
	object entries = dir(utf8_to_ansi(docs_folder))
	if atom(entries) then
		return {}   -- der Ordner fehlt
	end if
	for index = 1 to length(entries) do
		sequence name = entries[index][D_NAME]
		if find('d', entries[index][D_ATTRIBUTES]) and not find(name, {".", ".."}) then
			sequence folder = docs_folder & '\\' & ansi_to_utf8(name)
			if is_manual_folder(folder) then
				manuals = append(manuals, folder)
			end if
		end if
	end for
	return sort(manuals)
end function

-- Ergebnis: vollständige Pfade aller Handbücher, zuerst die neben der IDE.
public function find_manuals()
	sequence ide_docs_folder = get_program_folder() & '\\' & DOCS_FOLDER_NAME
	sequence manuals = find_manuals_in(ide_docs_folder)
	if length(get_interpreter()) > 0 and not is_same_path(ide_docs_folder, get_docs_folder()) then
		manuals &= find_manuals_in(get_docs_folder())
	end if
	return manuals
end function

-- Ohne Auswahl gilt das Handbuch beim Interpreter, sonst das erste gefundene.
function get_automatic_manual()
	sequence default_manual = get_docs_folder() & '\\' & DEFAULT_MANUAL_NAME
	if is_manual_folder(default_manual) then
		return default_manual
	end if
	sequence manuals = find_manuals()
	if length(manuals) > 0 then
		return manuals[1]
	end if
	return default_manual
end function

-- Der Ordner, aus dem F1 die Hilfe öffnet. Gibt es das gewählte Handbuch
-- nicht mehr, gilt wieder die automatische Wahl.
public function get_manual_folder()
	if is_manual_folder(chosen_manual) then
		return chosen_manual
	end if
	return get_automatic_manual()
end function

public function get_chosen_manual()
	return chosen_manual
end function

-- folder = "" stellt die automatische Wahl wieder her.
public procedure choose_manual(sequence folder)
	chosen_manual = folder
end procedure

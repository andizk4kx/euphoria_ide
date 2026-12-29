-- error_navigation.e
-- "Goto Error": springt im Editor zu den Stellen aus der Fehlerdatei ex.err.
-- Alle Sprungfunktionen liefern den Text für die Statuszeile.

include document_tabs.e
include editor.e
include error_report.e
include text_file.e
include interpreter.e
include app_texts.e

constant MAX_MESSAGE_WIDTH = 80   -- Zeichen pro Zeile im roten Kasten

sequence current_report = {}     -- siehe error_report.e, {} = kein Fehler
integer current_location = 0

public function has_error()
	return length(current_report) > 0
end function

public procedure forget_error()
	current_report = {}
	clear_all_errors()
end procedure

function show_location(integer location_index)
	sequence locations = current_report[ERROR_LOCATIONS]
	sequence location = locations[location_index]
	sequence error_text = current_report[ERROR_MESSAGE]
	if location_index > 1 then
		error_text = ERROR_NOTE_CALLER & error_text
	end if

	current_location = location_index
	clear_all_errors()
	if open_document(location[LOCATION_PATH]) then
		show_error(get_active_editor(), location[LOCATION_LINE], wrap_text(error_text, MAX_MESSAGE_WIDTH))
	end if
	return sprintf(STATUS_ERROR_LOCATION, {location_index, length(locations)})
end function

-- Meistens liegt die Ursache im eigenen Code. Tritt der Fehler in einer
-- mitgelieferten Include-Datei auf, beginnt die Anzeige beim ersten eigenen Aufrufer.
function find_first_own_location()
	sequence locations = current_report[ERROR_LOCATIONS]
	for index = 1 to length(locations) do
		if not is_standard_include(locations[index][LOCATION_PATH]) then
			return index
		end if
	end for
	return 1
end function

public function go_to_first_error(sequence folder)
	current_report = load_error_report(folder)
	if not has_error() then
		return STATUS_NO_ERROR_REPORT
	end if
	return show_location(find_first_own_location())
end function

public function go_to_next_error_location()
	integer next_location = current_location + 1
	if next_location > length(current_report[ERROR_LOCATIONS]) then
		next_location = 1
	end if
	return show_location(next_location)
end function

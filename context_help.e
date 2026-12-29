-- context_help.e
-- F1: öffnet das Euphoria-Handbuch im Browser beim Wort unter dem Cursor.
-- Die passende Stelle steht im Stichwortverzeichnis des Handbuchs
-- (key_index.html), dort sieht ein Eintrag so aus:
--   <a href="std_io.html#_1468_printf">printf (I/O)</a>

include std/dll.e
include std/filesys.e
include windows_api.e
include text_file.e
include manuals.e
include app_texts.e

constant
	INDEX_FILE = "key_index.html",
	RELEASE_NOTES_PREFIX = "release_",   -- Versionshinweise helfen bei F1 nicht weiter

	LINK_START = "<a href=\"",
	LINK_MIDDLE = "\">",
	LINK_END = "</a>",

	-- Diese Wörter stehen nicht direkt im Verzeichnis: {Überschrift, Schlüsselwörter}
	KEYWORD_TOPICS = {
		{"if statement",             {"if", "then", "elsif", "else"}},
		{"ifdef statement",          {"ifdef", "elsifdef", "elsedef"}},
		{"switch statement",         {"switch", "case", "fallthru"}},
		{"for statement",            {"for", "to", "by"}},
		{"while statement",          {"while"}},
		{"loop until statement",     {"loop", "until"}},
		{"exit statement",           {"exit"}},
		{"break statement",          {"break"}},
		{"continue statement",       {"continue"}},
		{"retry statement",          {"retry"}},
		{"goto statement",           {"goto"}},
		{"Header Labels",            {"label"}},
		{"with entry statement",     {"entry"}},
		{"return statement",         {"return"}},
		{"include statement",        {"include", "as"}},
		{"with / without",           {"with", "without"}},
		{"procedures",               {"procedure"}},
		{"functions",                {"function"}},
		{"types",                    {"type"}},
		{"constants",                {"constant"}},
		{"enum",                     {"enum"}},
		{"Using namespaces",         {"namespace"}},
		{"Scope",                    {"global", "public", "export"}},
		{"The override qualifier",   {"override"}},
		{"Deprecation",              {"deprecate"}},
		{"Logical Operators",        {"and", "or", "xor", "not"}},
		{"Trace Screen",             {"trace"}}
	}

-- Felder eines Eintrags im Stichwortverzeichnis
enum
	ENTRY_WORD,       -- "printf"
	ENTRY_TITLE,      -- "printf (I/O)"
	ENTRY_ADDRESS     -- "std_io.html#_1468_printf"

sequence help_index = {}          -- wird beim ersten F1 geladen
sequence help_index_folder = ""   -- zu diesem Ordner gehört das Verzeichnis

------------------------------------------------------------------------------
-- Stichwortverzeichnis
------------------------------------------------------------------------------

public function parse_help_index(sequence html)
	sequence entries = {}
	integer position = match(LINK_START, html)
	while position > 0 do
		integer address_start = position + length(LINK_START)
		integer address_end = match(LINK_MIDDLE, html, address_start)
		integer title_end = match(LINK_END, html, address_start)
		if address_end > 0 and address_end < title_end then
			sequence address = html[address_start..address_end-1]
			sequence title = html[address_end + length(LINK_MIDDLE) .. title_end-1]
			integer word_end = match(" (", title)
			if word_end > 0 and find('#', address) > 1 then
				entries = append(entries, {title[1..word_end-1], title, address})
			end if
		end if
		position = match(LINK_START, html, address_start)
	end while
	return entries
end function

-- Ergebnis: Überschrift im Handbuch, oder "" wenn das Wort nicht in der Tabelle steht.
function get_keyword_topic(sequence word)
	for index = 1 to length(KEYWORD_TOPICS) do
		if find(word, KEYWORD_TOPICS[index][2]) then
			return KEYWORD_TOPICS[index][1]
		end if
	end for
	return ""
end function

-- Ergebnis: Liste der passenden Einträge.
public function find_help_entries(sequence entries, sequence word)
	sequence search_word = word
	sequence topic = get_keyword_topic(word)
	if length(topic) > 0 then
		search_word = topic
	elsif equal(word, "?") then
		search_word = "##?##"   -- so steht es im Verzeichnis
	end if

	sequence found_entries = {}
	for index = 1 to length(entries) do
		if equal(entries[index][ENTRY_WORD], search_word)
		and match(RELEASE_NOTES_PREFIX, entries[index][ENTRY_ADDRESS]) != 1 then
			found_entries = append(found_entries, entries[index])
		end if
	end for
	return found_entries
end function

------------------------------------------------------------------------------
-- Anzeigen. Die Funktionen liefern den Text für die Statuszeile.
------------------------------------------------------------------------------

function open_help_page(sequence address)
	if open_in_browser(get_manual_folder(), address) then
		return ""
	end if
	return STATUS_NO_BROWSER
end function

public function show_help_contents()
	if not file_exists(utf8_to_ansi(get_manual_folder() & '\\' & MANUAL_START_PAGE)) then
		return sprintf(STATUS_NO_HELP_FILES, {get_manual_folder()})
	end if
	return open_help_page(MANUAL_START_PAGE)
end function

-- menu_position: {x, y} auf dem Bildschirm, für das Auswahlmenü bei mehreren Treffern.
public function show_help_for_word(atom owner, sequence word, sequence menu_position)
	if length(word) = 0 then
		return show_help_contents()
	end if

	if length(help_index) = 0 or not equal(help_index_folder, get_manual_folder()) then
		object file_content = load_text_file(get_manual_folder() & '\\' & INDEX_FILE)
		if atom(file_content) then
			return sprintf(STATUS_NO_HELP_FILES, {get_manual_folder()})
		end if
		help_index = parse_help_index(file_content[1])
		help_index_folder = get_manual_folder()
	end if

	sequence entries = find_help_entries(help_index, word)
	if length(entries) = 0 then
		return sprintf(STATUS_NO_HELP, {word})
	end if

	integer choice = 1
	if length(entries) > 1 then
		sequence titles = {}
		for index = 1 to length(entries) do
			titles = append(titles, entries[index][ENTRY_TITLE])
		end for
		choice = ask_with_popup_menu(owner, titles, menu_position)
		if choice = 0 then
			return ""
		end if
	end if
	return open_help_page(entries[choice][ENTRY_ADDRESS])
end function

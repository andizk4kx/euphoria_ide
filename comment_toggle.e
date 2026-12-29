-- comment_toggle.e
-- Kommentiert einen Textblock mit "--" vor jeder Zeile aus oder ein.
-- Dieses Modul bearbeitet nur Text und kennt keinen Editor; es ist einzeln
-- testbar (siehe tests\test_comment_toggle.ex).

constant COMMENT_MARK = "--"

-- '\r' zählt mit, weil es bei Windows-Zeilenenden am Ende der Zeile steht.
function is_space(integer character)
	return find(character, " \t\r") > 0
end function

-- Ergebnis: Position des ersten sichtbaren Zeichens, oder 0 bei einer leeren Zeile.
function find_first_visible(sequence line)
	for position = 1 to length(line) do
		if not is_space(line[position]) then
			return position
		end if
	end for
	return 0
end function

function is_commented(sequence line)
	integer first = find_first_visible(line)
	return first > 0 and match(COMMENT_MARK, line) = first
end function

-- Leere Zeilen zählen nicht. Sind alle leer, gibt es nichts zu entfernen.
function is_block_commented(sequence lines)
	integer has_comment = 0
	for index = 1 to length(lines) do
		if is_commented(lines[index]) then
			has_comment = 1
		elsif find_first_visible(lines[index]) > 0 then
			return 0
		end if
	end for
	return has_comment
end function

-- Ergebnis: So viele Zeichen sind am Anfang beider Texte gleich.
function count_equal_start(sequence first_text, sequence second_text)
	integer count = 0
	while count < length(first_text) and count < length(second_text) do
		if first_text[count + 1] != second_text[count + 1] then
			exit
		end if
		count += 1
	end while
	return count
end function

-- Wie viele Leerzeichen und Tabulatoren am Anfang haben alle Zeilen gemeinsam?
function get_common_indentation(sequence lines)
	object common_indentation = -1   -- noch keine Zeile mit Text gefunden
	for index = 1 to length(lines) do
		integer first = find_first_visible(lines[index])
		if first > 0 then
			sequence indentation = lines[index][1..first-1]
			if sequence(common_indentation) then
				indentation = indentation[1..count_equal_start(common_indentation, indentation)]
			end if
			common_indentation = indentation
		end if
	end for
	if atom(common_indentation) then
		return 0
	end if
	return length(common_indentation)
end function

function add_comment(sequence line, integer indentation)
	if find_first_visible(line) = 0 then
		return line
	end if
	return line[1..indentation] & COMMENT_MARK & ' ' & line[indentation+1..$]
end function

-- Entfernt "--" und höchstens ein Leerzeichen dahinter.
function remove_comment(sequence line)
	if not is_commented(line) then
		return line
	end if
	integer first = find_first_visible(line)
	integer text_start = first + length(COMMENT_MARK)
	if text_start <= length(line) then
		if line[text_start] = ' ' then
			text_start += 1
		end if
	end if
	return line[1..first-1] & line[text_start..$]
end function

-- Sind schon alle Zeilen Kommentare, wird die Kommentierung entfernt, sonst
-- bekommt jede Zeile ein "--". Vorhandene Kommentare im Block bleiben so beim
-- Ein- und Ausschalten erhalten. Die Zeilen stehen ohne '\n' in der Liste.
public function toggle_comments(sequence lines)
	integer is_removing = is_block_commented(lines)
	integer indentation = get_common_indentation(lines)
	for index = 1 to length(lines) do
		if is_removing then
			lines[index] = remove_comment(lines[index])
		else
			lines[index] = add_comment(lines[index], indentation)
		end if
	end for
	return lines
end function

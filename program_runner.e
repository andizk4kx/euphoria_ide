-- program_runner.e
-- Startet Euphoria-Programme und beobachtet, wann sie fertig sind.
-- Es läuft immer höchstens ein Programm. Außerdem: Konsole öffnen (F9).

include std/dll.e
include std/machine.e
include std/filesys.e
include windows_api.e
include text_file.e
include error_report.e
include interpreter.e

public enum
	RUN_PROGRAM,          -- normal starten
	CHECK_SYNTAX          -- nur prüfen, nicht ausführen

public enum
	RESULT_NOT_FINISHED,  -- läuft noch, oder es wurde nichts gestartet
	RESULT_SUCCESS,
	RESULT_ERROR,         -- es gibt eine neue Datei ex.err
	RESULT_FAILED         -- Fehlercode, aber keine neue ex.err

constant
	CREATE_SUSPENDED = #00000004,
	CREATE_NEW_CONSOLE = #00000010,
	CREATE_NO_WINDOW = #08000000,
	WAIT_FINISHED = 0,

	-- Aufbau der Strukturen STARTUPINFOW und PROCESS_INFORMATION (64 Bit)
	SIZE_OF_STARTUPINFO = 104,
	SIZE_OF_PROCESS_INFORMATION = 24,
	OFFSET_THREAD = 8,

	P = C_POINTER, I = C_INT, U = C_UINT,
	kernel32 = open_library("kernel32.dll"),
	xCreateProcess       = link_function(kernel32, "CreateProcessW", {P, P, P, P, I, U, P, P, P, P}, I),
	xResumeThread        = link_function(kernel32, "ResumeThread", {P}, U),
	xWaitForSingleObject = link_function(kernel32, "WaitForSingleObject", {P, U}, U),
	xGetExitCodeProcess  = link_function(kernel32, "GetExitCodeProcess", {P, P}, I),
	xCloseHandle         = link_function(kernel32, "CloseHandle", {P}, I),
	xCreateJobObject     = link_function(kernel32, "CreateJobObjectW", {P, P}, P),
	xAssignProcessToJob  = link_function(kernel32, "AssignProcessToJobObject", {P, P}, I),
	xTerminateJobObject  = link_function(kernel32, "TerminateJobObject", {P, U}, I)

atom running_process = NULL
atom running_job = NULL          -- fasst das Programm und seine Unterprozesse zusammen
integer running_mode = RUN_PROGRAM
sequence working_folder = ""
object old_error_file_state = -1

------------------------------------------------------------------------------
-- Abfragen
------------------------------------------------------------------------------

public function is_program_running()
	return running_process != NULL
end function

public function get_running_mode()
	return running_mode
end function

public function get_working_folder()
	return working_folder
end function

------------------------------------------------------------------------------
-- Starten und Beenden
------------------------------------------------------------------------------

function quote(sequence text)
	return '"' & text & '"'
end function

-- Fensterprogramme (.exw) laufen ohne Konsole. Bei Konsolenprogrammen bleibt
-- das Fenster nach dem Ende offen (pause), damit die Ausgabe lesbar ist.
-- -batch verhindert, dass Euphoria nach einem Fehler auf eine Taste wartet.
-- parameters steht so in der Befehlszeile, wie es eingegeben wurde.
function build_command_line(sequence program_path, integer mode, sequence parameters)
	sequence console_command = quote(get_console_interpreter()) & " -batch "
	sequence program_call = quote(program_path) & ' ' & parameters
	if mode = CHECK_SYNTAX then
		return console_command & "-test " & quote(program_path)
	elsif is_same_path(fileext(program_path), "exw") then
		return quote(get_window_interpreter()) & " -batch " & program_call
	end if
	return "cmd.exe /c " & quote(console_command & program_call & " & pause")
end function

-- Startet einen Prozess im angegebenen Ordner. creation_flags: CREATE_...
-- Ergebnis: {Prozess, Hauptthread}, oder {} wenn der Start nicht geklappt hat.
-- Beide müssen später mit CloseHandle freigegeben werden.
function create_process(sequence command_line_text, sequence folder, atom creation_flags)
	atom startup_info = allocate_data(SIZE_OF_STARTUPINFO)
	mem_set(startup_info, 0, SIZE_OF_STARTUPINFO)
	poke4(startup_info, SIZE_OF_STARTUPINFO)
	atom process_information = allocate_data(SIZE_OF_PROCESS_INFORMATION)
	atom wide_command = allocate_wide_text(command_line_text)
	atom wide_folder = allocate_wide_text(folder)

	sequence handles = {}
	if c_func(xCreateProcess, {NULL, wide_command, NULL, NULL, 0,
			creation_flags, NULL, wide_folder, startup_info, process_information}) then
		handles = {peek_pointer(process_information), peek_pointer(process_information + OFFSET_THREAD)}
	end if

	free(wide_folder)
	free(wide_command)
	free(process_information)
	free(startup_info)
	return handles
end function

-- Ergebnis: 1 wenn das Programm gestartet wurde, sonst 0.
public function start_program(sequence program_path, integer mode, sequence parameters)
	running_mode = mode
	working_folder = get_folder(program_path)
	old_error_file_state = get_file_state(working_folder & '\\' & ERROR_FILE_NAME)

	atom window_flag = CREATE_NEW_CONSOLE
	if mode = CHECK_SYNTAX then
		window_flag = CREATE_NO_WINDOW
	end if
	sequence handles = create_process(build_command_line(program_path, mode, parameters),
		working_folder, or_bits(CREATE_SUSPENDED, window_flag))
	if length(handles) = 0 then
		return 0
	end if

	running_process = handles[1]
	atom main_thread = handles[2]
	-- Erst dem Job zuordnen, dann loslaufen lassen. So gehören auch
	-- alle später gestarteten Unterprozesse zum Job.
	running_job = c_func(xCreateJobObject, {NULL, NULL})
	c_func(xAssignProcessToJob, {running_job, running_process})
	c_func(xResumeThread, {main_thread})
	c_func(xCloseHandle, {main_thread})
	return 1
end function

-- Öffnet eine Eingabeaufforderung im angegebenen Ordner. Sie ist unabhängig
-- von der IDE und bleibt auch nach deren Ende offen.
-- Ergebnis: 1 wenn es geklappt hat, sonst 0.
public function open_console(sequence folder)
	-- Der \ am Ende ist bei einem Laufwerk nötig: "C:" allein meint einen anderen Ordner.
	sequence handles = create_process("cmd.exe", folder & '\\', CREATE_NEW_CONSOLE)
	for index = 1 to length(handles) do
		c_func(xCloseHandle, {handles[index]})
	end for
	return length(handles) > 0
end function

procedure forget_program()
	c_func(xCloseHandle, {running_process})
	c_func(xCloseHandle, {running_job})
	running_process = NULL
	running_job = NULL
end procedure

public procedure stop_program()
	if running_process != NULL then
		c_func(xTerminateJobObject, {running_job, 1})
		forget_program()
	end if
end procedure

function get_exit_code()
	atom exit_code_address = allocate_data(4)
	c_func(xGetExitCodeProcess, {running_process, exit_code_address})
	atom exit_code = peek4u(exit_code_address)
	free(exit_code_address)
	return exit_code
end function

-- Wird regelmäßig aufgerufen. Ergebnis: RESULT_...
-- Nach dem Ende wird das Ergebnis genau einmal gemeldet.
public function check_program_result()
	if running_process = NULL then
		return RESULT_NOT_FINISHED
	elsif c_func(xWaitForSingleObject, {running_process, 0}) != WAIT_FINISHED then
		return RESULT_NOT_FINISHED
	end if

	atom exit_code = get_exit_code()
	forget_program()

	object error_file_state = get_file_state(working_folder & '\\' & ERROR_FILE_NAME)
	if sequence(error_file_state) and not equal(error_file_state, old_error_file_state) then
		return RESULT_ERROR
	elsif exit_code != 0 then
		return RESULT_FAILED
	end if
	return RESULT_SUCCESS
end function

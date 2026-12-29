-- parameter_dialog.e
-- Fragt vor dem Start nach den Parametern für das Programm (Strg+F5).
-- Bei "Starten" bekommt das Hauptfenster PARAMETERS_ACCEPTED_MESSAGE.
-- Die Eingabe wird gemerkt und steht beim nächsten Mal wieder da.

include std/dll.e
include std/math.e
include windows_api.e
include app_texts.e

public constant PARAMETERS_ACCEPTED_MESSAGE = WM_APP + 2

constant
	WINDOW_CLASS_NAME = "EuphoriaIdeParameterDialog",
	DIALOG_WIDTH = 460,
	DIALOG_HEIGHT = 112,

	-- Nummern der Bedienelemente
	CONTROL_RUN = 1,      -- 1 und 2 sind von Windows für Eingabe und Esc festgelegt
	CONTROL_CANCEL = 2,
	CONTROL_PARAMETERS = 101,
	CONTROL_LABEL = 102

atom owner_window = NULL
atom dialog = NULL
atom parameter_field = NULL
integer is_class_registered = 0
sequence program_parameters = ""

public function get_program_parameters()
	return program_parameters
end function

public procedure set_program_parameters(sequence parameters)
	program_parameters = parameters
end procedure

procedure close_dialog()
	-- Zuerst das Hauptfenster freigeben, sonst holt Windows ein fremdes Fenster nach vorn.
	enable_window(owner_window, 1)
	remove_open_dialog(dialog)
	destroy_window(dialog)
	dialog = NULL
	set_focus(owner_window)
end procedure

procedure accept_parameters()
	program_parameters = get_window_text(parameter_field)
	close_dialog()
	send_message(owner_window, PARAMETERS_ACCEPTED_MESSAGE)
end procedure

function parameter_dialog_procedure(atom window, atom message, atom wParam, atom lParam)
	switch message do
		case WM_COMMAND then
			integer control_number = and_bits(wParam, #FFFF)
			if control_number = CONTROL_RUN then
				accept_parameters()
			elsif control_number = CONTROL_CANCEL then
				close_dialog()
			end if
			return 0

		case WM_CLOSE then
			close_dialog()
			return 0
	end switch

	return default_window_procedure(window, message, wParam, lParam)
end function

public procedure open_parameter_dialog(atom owner)
	if not is_class_registered then
		register_window_class(WINDOW_CLASS_NAME, call_back(routine_id("parameter_dialog_procedure")))
		is_class_registered = 1
	end if

	owner_window = owner
	dialog = create_dialog_window(WINDOW_CLASS_NAME, PARAMETERS_TITLE, owner,
		scale_to_screen(DIALOG_WIDTH), scale_to_screen(DIALOG_HEIGHT))
	create_control(dialog, "STATIC", PARAMETERS_LABEL, CONTROL_LABEL, 0, {12, 12, 436, 18})
	parameter_field = create_control(dialog, "EDIT", program_parameters, CONTROL_PARAMETERS,
		or_all({WS_TABSTOP, WS_BORDER, ES_AUTOHSCROLL}), {12, 34, 436, 24})
	create_control(dialog, "BUTTON", PARAMETERS_RUN, CONTROL_RUN,
		or_bits(WS_TABSTOP, BS_DEFPUSHBUTTON), {250, 74, 95, 28})
	create_control(dialog, "BUTTON", PARAMETERS_CANCEL, CONTROL_CANCEL, WS_TABSTOP, {353, 74, 95, 28})

	add_open_dialog(dialog)
	enable_window(owner, 0)
	show_window(dialog, SW_SHOWNORMAL)
	set_focus(parameter_field)
	send_message(parameter_field, EM_SETSEL, 0, -1)   -- alles markieren
end procedure

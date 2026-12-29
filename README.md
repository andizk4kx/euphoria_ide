# Euphoria IDE

An editor for OpenEuphoria, written in OpenEuphoria. Windows, 64-bit.

Other languages: [Deutsch](LIESMICH.md) · [Français](LISEZMOI.md) · [Español](LEEME.md)

**Requirement:** Euphoria (64-bit) is installed, and its `bin` folder with
`eui.exe` and `euiw.exe` is in the `PATH`.

**Start:** at the command prompt, in this folder:

    euiw euphoria_ide.exw
![euphoria_ide](./en.png)
## Keys

| Key | Action |
|---|---|
| F1 | Open the manual at the word under the cursor |
| Ctrl+Space | Show suggestions |
| Ctrl+Shift+Space | Show the parameters of the call at the cursor |
| Ctrl+K | Comment out the selected lines with `--`, or uncomment them |
| Ctrl+I | Insert the missing include for the name at the cursor |
| F8 | Show or hide the routine list on the left; a click jumps to the routine |
| Shift+F8 | Sort the routine list by name once; press again for the order in the text |
| F12 / Ctrl+F12 | Go to the declaration of the name at the cursor / go back |
| F5 / Shift+F5 | Run / stop the program |
| Ctrl+F5 | Run the program with parameters |
| F7 | Check the syntax without running the program |
| F4 | Go to the error, then to the next caller |
| F9 | Open a console in the folder of the current file |
| Ctrl+F / Ctrl+H | Find / replace |
| F3 / Shift+F3 | Find next / find previous |

Right-click a tab to save it, save it under another name, close it or open a console
in its folder.

F5 saves changed files before it runs the program. If an include file (`.e`,
`.ew`) is active, F5 runs the program that was started last.

Ctrl+F5 asks for the parameters first. Type them as you would at the command prompt,
with quotation marks around names that contain spaces. The IDE remembers them for the
next time. The program reads them with `command_line()`; they start at the third entry.

## Suggestions while typing

A list appears after three letters, or immediately after a namespace (`map:`).
Enter or Tab accepts a suggestion, Esc closes the list. It offers keywords,
built-in routines, names from the current file (parameters and local variables
only inside their routine) and names from included files.

Include files are searched for next to the including file, next to the active
file and in Euphoria's `include` folder. Paths from `eu.cfg` are not read.

### Names without an include

All names of the standard library (`include\std` and its subfolders) are
suggested too, even if their include is still missing. They are listed below the
known names, with the file in parentheses: `trim  (std/text.e)`. After you choose
one, the IDE offers `insert include std/text.e`: Enter or Tab accepts, Esc or
further typing declines.

If the name is already typed in full, the hint appears in the status bar or in
the parameter display. Ctrl+I then inserts the include; if several files match,
you choose one first. The new line goes after the last include at the top of the
file.

## Closing blocks automatically

Press Enter at the end of a line that opens a block, and the IDE inserts the matching
end and places the cursor (`|`) indented in between:

    for index = 1 to 10 do
        |
    end for

This works for `for`, `while`, `loop`, `if`, `ifdef`, `switch`, `function`, `procedure`
and `type`. If the end is already there, the new line is only indented. Ctrl+Z removes
the inserted end again. The head of the block must be on a single line.

## Settings

Menu "Settings" → "Colors and Font". The settings are stored in `settings.txt` in
the program folder. Delete that file to restore the defaults.

## Interpreter

The IDE looks for `eui.exe` next to the running interpreter, then uses the
environment variables `EUDIR` and `PATH`. To use a specific file, choose it with
"Settings" → "Choose Euphoria Interpreter". `.ex` files run with the console
version (`eui.exe`), `.exw` files with the window version (`euiw.exe`) from the
same folder. Renamed pairs such as `eui41.exe` and `eui41w.exe` work as well.
This folder also determines where the IDE finds the include files (`..\include`)
and the manual supplied with Euphoria (`..\docs\html`).

## Manual for F1

By default, F1 opens the manual next to the interpreter. To use another one,
choose it with "Help" → "Choose Manual". The IDE looks in two places and offers
every subfolder that contains an `index.html`:

- `docs` next to the IDE, e.g. `docs\html_de` and `docs\html_en`
- `..\docs` next to the interpreter

To add another manual, just put its folder in one of these places. F1 can only
find words if the folder also contains `key_index.html`.

## Session

On exit, the IDE stores the open files, the cursor lines, the window position,
the chosen interpreter and the chosen manual in `session.txt`.

## Building an .exe

At the command prompt, in this folder:

    eubind euphoria_ide.exw -out euphoria_ide.exe

The Open Watcom resource compiler `wrc` then writes the icon, manifest and version
information from `ide.rc` into the finished `.exe`. Run `owsetenv.bat` from the
Watcom folder first to set up the environment:

    wrc ide.rc euphoria_ide.exe

Warning W113 (old resources of the interpreter) is harmless here.

The `scintilla` folder must be next to the `.exe`.

## Icon

The windows use the icon `ICONA` from the `.exe` (a resource from `ide.rc`). If
there is none, `ide.ico` is loaded from the program folder.

## Interface language

All visible texts are in `app_texts.e`. To switch the language, copy one of
these files to `app_texts.e`:

| File | Language |
|---|---|
| `app_texts_en.e` | English |
| `app_texts_de.e` | German |
| `app_texts_fr.e` | French |
| `app_texts_es.e` | Spanish |

If you use the `.exe`, build it again afterwards.

## Modules

| File | Purpose |
|---|---|
| `euphoria_ide.exw` | Start file |
| `main_window.e` | Main window, menu, keyboard shortcuts, status bar |
| `document_tabs.e` | Open documents and tabs; open, save, close |
| `editor.e` | Text field; the only module that talks to Scintilla |
| `syntax_highlighter.e` | Recognizes comments, strings, numbers and keywords |
| `color_settings.e` | Colors and font: defaults, loading, saving |
| `settings_dialog.e` | "Colors and Font" window with preview |
| `color_font_dialogs.e` | Windows dialogs for choosing colors and fonts |
| `declaration_navigation.e` | F12: go to the declaration and back |
| `interpreter.e` | Finds the Euphoria interpreter and its folders |
| `session.e` | Loads and saves the last session |
| `code_completion.e` | Suggestion list and parameter display |
| `block_completion.e` | Detects which line opens a block and which end belongs to it |
| `routine_list.e` | Side bar with all routines of the active file |
| `symbol_index.e` | Collects the visible names, including those from includes |
| `standard_library.e` | All names of the standard library |
| `missing_include.e` | Detects missing includes and inserts them |
| `source_scanner.e` | Finds routines, variables and includes in the source code |
| `builtin_routines.e` | Table of the built-in routines |
| `context_help.e` | F1 help |
| `manuals.e` | Finds the manuals and remembers the chosen one |
| `program_runner.e` | Starts, monitors and stops programs |
| `parameter_dialog.e` | Window for entering the program parameters |
| `error_report.e` | Reads the error file `ex.err` |
| `error_navigation.e` | Goto error: jumps to the error locations |
| `find_replace.e` | Find and replace |
| `text_file.e` | Reads and writes files (UTF-8 and ANSI) |
| `file_dialogs.e` | "Open" and "Save As" dialogs |
| `windows_api.e` | Access to the Windows API |
| `app_texts.e` | All visible texts |
| `app_texts_*.e` | The same texts in each language |
| `comment_toggle.e` | Comments lines out and back in |
| `tests\` | Tests for the modules that have no window |
| `scintilla\` | Scintilla 3.5.4 with its license |

Inside the program all text is UTF-8. It is converted only in `windows_api.e` and
`text_file.e`.

# Quelltextdateien der Euphoria IDE

`.exw` ist die Startdatei, `.e` sind Include-Dateien, `.ex` sind Konsolenprogramme.

## Start und Hauptfenster

| Datei | Funktion |
|---|---|
| `euphoria_ide.exw` | Startdatei: lädt Symbol, Scintilla, Einstellungen und Sitzung und öffnet das Hauptfenster |
| `main_window.e` | Hauptfenster mit Menü, Tastenkürzeln und Statuszeile; verteilt die Befehle an die anderen Module |
| `document_tabs.e` | Verwaltet die geöffneten Dokumente und ihre Tabs: öffnen, speichern, schließen |
| `session.e` | Lädt und speichert die letzte Sitzung (`session.txt`): offene Dateien, Fensterposition, Interpreter, Handbuch |

## Editor und Farben

| Datei | Funktion |
|---|---|
| `editor.e` | Das Textfeld; spricht als einziges Modul mit Scintilla |
| `syntax_highlighter.e` | Zerlegt Quelltext in Kommentare, Texte, Zahlen, Schlüsselwörter usw. für die Farben |
| `comment_toggle.e` | Kommentiert Zeilen mit `--` aus und wieder ein (Strg+K) |
| `find_replace.e` | Suchen und Ersetzen mit den Windows-Dialogen |
| `color_settings.e` | Farben und Schrift: Standardwerte, Laden und Speichern (`settings.txt`) |
| `settings_dialog.e` | Fenster „Farben und Schrift“ mit Vorschau |
| `color_font_dialogs.e` | Windows-Dialoge zum Auswählen einer Farbe und einer Schrift |

## Namen, Vorschläge und Navigation

| Datei | Funktion |
|---|---|
| `source_scanner.e` | Findet Routinen, Parameter, Variablen, Konstanten und Includes im Quelltext |
| `symbol_index.e` | Ermittelt, welche Namen im aktiven Dokument sichtbar sind, auch aus Includes |
| `builtin_routines.e` | Tabelle der in Euphoria eingebauten Routinen mit ihren Parametern |
| `standard_library.e` | Liest alle Namen der Standardbibliothek (`include\std`) |
| `code_completion.e` | Vorschlagsliste beim Tippen und Anzeige der Parameter |
| `block_completion.e` | Erkennt, welche Zeile einen Block öffnet und welches Ende dazugehört (`end for` usw.) |
| `missing_include.e` | Erkennt fehlende Includes der Standardbibliothek und fügt sie ein (Strg+I) |
| `declaration_navigation.e` | Springt zur Deklaration eines Namens und zurück (F12, Strg+F12) |
| `routine_list.e` | Leiste mit allen Routinen der aktiven Datei (F8), auf Wunsch sortiert |

## Programme starten und Fehler finden

| Datei | Funktion |
|---|---|
| `interpreter.e` | Findet den Euphoria-Interpreter und die Ordner, die dazugehören |
| `program_runner.e` | Startet Programme, beobachtet sie und bricht sie ab (F5, F7); öffnet eine Konsole (F9) |
| `parameter_dialog.e` | Fenster zur Eingabe der Programmparameter (Strg+F5) |
| `error_report.e` | Liest die Fehlerdatei `ex.err` |
| `error_navigation.e` | Springt im Editor zu den Fehlerstellen (F4) |

## Hilfe

| Datei | Funktion |
|---|---|
| `context_help.e` | Öffnet das Handbuch beim Wort am Cursor (F1) |
| `manuals.e` | Findet die vorhandenen Handbücher und merkt sich die Auswahl |

## Grundlagen

| Datei | Funktion |
|---|---|
| `windows_api.e` | Zugriff auf die Windows-API: Fenster, Menüs, Umwandlung von Text und Pfaden |
| `file_dialogs.e` | Windows-Dialoge „Öffnen“ und „Speichern unter“ |
| `text_file.e` | Liest und schreibt Textdateien (UTF-8 und ANSI) |

## Texte der Oberfläche

| Datei | Funktion |
|---|---|
| `app_texts.e` | Alle sichtbaren Texte; nur diese Datei wird eingebunden |
| `app_texts_de.e` | Vorlage Deutsch |
| `app_texts_en.e` | Vorlage Englisch |
| `app_texts_fr.e` | Vorlage Französisch |
| `app_texts_es.e` | Vorlage Spanisch |

## Tests (Ordner `tests`)

Aufruf im Ordner `tests`, zum Beispiel `eui test_session.ex`.

| Datei | Prüft |
|---|---|
| `test_block_completion.ex` | Erkennen von Blöcken und ihrem Ende |
| `test_code_completion.ex` | Hervorhebung des aktuellen Parameters |
| `test_comment_toggle.ex` | Auskommentieren und wieder einschalten |
| `test_context_help.ex` | Suche im Stichwortverzeichnis des Handbuchs |
| `test_error_report.ex` | Lesen von `ex.err` |
| `test_interpreter.ex` | Auswahl des Interpreters |
| `test_manuals.ex` | Suche und Auswahl der Handbücher |
| `test_routine_list.ex` | Reihenfolge in der Routinenliste |
| `test_session.ex` | Lesen und Schreiben der Sitzung |
| `test_source_scanner.ex` | Finden von Namen im Quelltext |
| `test_standard_library.ex` | Finden von Namen der Standardbibliothek und ihrer Include-Dateien |
| `test_syntax_highlighter.ex` | Farberkennung |

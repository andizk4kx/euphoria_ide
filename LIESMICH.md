# Euphoria IDE

Editor für OpenEuphoria, geschrieben in OpenEuphoria. Windows, 64 Bit.

Andere Sprachen: [English](README.md) · [Français](LISEZMOI.md) · [Español](LEEME.md)

**Voraussetzung:** Euphoria (64 Bit) ist installiert, und sein Ordner `bin` mit
`eui.exe` und `euiw.exe` steht im `PATH`.

**Start:** in diesem Ordner in der Eingabeaufforderung:

    euiw euphoria_ide.exw

![euphoria_ide](./de.png)
## Tasten

| Taste | Wirkung |
|---|---|
| F1 | Handbuch zum Wort am Cursor öffnen |
| Strg+Leertaste | Vorschläge anzeigen |
| Strg+Umschalt+Leertaste | Parameter des Aufrufs am Cursor anzeigen |
| Strg+K | Markierte Zeilen mit `--` auskommentieren oder die Kommentierung entfernen |
| Strg+I | Fehlendes Include für den Namen am Cursor einfügen |
| F8 | Routinenliste links ein- oder ausblenden; ein Klick springt zur Routine |
| Umschalt+F8 | Routinenliste einmalig nach Namen sortieren, noch einmal: Reihenfolge im Text |
| F12 / Strg+F12 | Zur Deklaration des Namens am Cursor / zurück |
| F5 / Umschalt+F5 | Programm starten / beenden |
| Strg+F5 | Programm mit Parametern starten |
| F7 | Syntax prüfen, ohne das Programm auszuführen |
| F4 | Zur Fehlerstelle, danach zum nächsten Aufrufer |
| F9 | Konsole im Ordner der aktuellen Datei öffnen |
| Strg+F / Strg+H | Suchen / Ersetzen |
| F3 / Umschalt+F3 | Weitersuchen / rückwärts suchen |

Ein Rechtsklick auf einen Tab bietet Speichern, Speichern unter, Schließen und
die Konsole im Dateiordner an.

Beim Start mit F5 werden geänderte Dateien gespeichert. Ist eine Include-Datei
(`.e`, `.ew`) aktiv, startet F5 das zuletzt gestartete Programm.

Strg+F5 fragt vorher nach den Parametern. Sie werden wie in der Eingabeaufforderung
geschrieben, Namen mit Leerzeichen in Anführungszeichen. Die IDE merkt sie sich für
das nächste Mal. Das Programm liest sie mit `command_line()` ab dem dritten Eintrag.

## Vorschläge beim Tippen

Ab drei Buchstaben erscheint eine Liste, nach einem Namensraum (`map:`) sofort.
Eingabe oder Tab übernimmt, Esc schließt. Angeboten werden Schlüsselwörter,
eingebaute Routinen, Namen aus dieser Datei (Parameter und lokale Variablen nur
innerhalb ihrer Routine) und Namen aus eingebundenen Dateien.

Include-Dateien werden neben der einbindenden Datei, neben der aktiven Datei und
im Ordner `include` von Euphoria gesucht. Pfade aus `eu.cfg` werden nicht gelesen.

### Namen ohne Include

Auch alle Namen der Standardbibliothek (`include\std` mit Unterordnern) werden
vorgeschlagen, wenn ihr Include noch fehlt. Sie stehen unter den bekannten Namen,
mit der Datei in Klammern: `trim  (std/text.e)`. Nach der Auswahl erscheint das
Angebot `include std/text.e einfügen`: Eingabe oder Tab nimmt es an, Esc oder
Weitertippen lehnt es ab.

Ist der Name schon ganz getippt, steht der Hinweis in der Statuszeile oder in der
Parameteranzeige. Strg+I fügt das Include dann ein, bei mehreren passenden Dateien
nach einer Auswahl. Die neue Zeile kommt hinter das letzte Include am Dateianfang.

## Blöcke automatisch schließen

Die Eingabetaste am Ende einer Zeile, die einen Block öffnet, fügt das passende Ende
ein und setzt den Cursor (`|`) eingerückt dazwischen:

    for index = 1 to 10 do
        |
    end for

Das gilt für `for`, `while`, `loop`, `if`, `ifdef`, `switch`, `function`, `procedure`
und `type`. Steht das Ende schon im Text, wird nur eingerückt. Strg+Z entfernt das
eingefügte Ende wieder. Der Kopf des Blocks muss in einer Zeile stehen.

## Einstellungen

Menü „Einstellungen“ → „Farben und Schrift“. Gespeichert wird in `settings.txt`
im Programmordner. Wird die Datei gelöscht, gelten wieder die Standardwerte.

## Interpreter

Die IDE sucht `eui.exe` neben dem laufenden Interpreter, dann über die
Umgebungsvariablen `EUDIR` und `PATH`. Im Menü „Einstellungen“ →
„Euphoria-Interpreter auswählen“ lässt sich eine bestimmte Datei festlegen.
`.ex` startet mit der Konsolenversion (`eui.exe`), `.exw` mit der Fensterversion
(`euiw.exe`) aus demselben Ordner. Umbenannte Paare wie `eui41.exe` und
`eui41w.exe` funktionieren auch. Aus dem Ordner ergeben sich auch die Include-Dateien (`..\include`) und das
mitgelieferte Handbuch (`..\docs\html`).

## Handbuch für F1

Ohne Auswahl öffnet F1 das Handbuch beim Interpreter. Im Menü „Hilfe“ →
„Handbuch auswählen“ lässt sich ein anderes festlegen. Die IDE sucht an zwei
Stellen und bietet jeden Unterordner mit einer `index.html` an:

- `docs` neben der IDE, z.B. `docs\html_de` und `docs\html_en`
- `..\docs` beim Interpreter

Für ein weiteres Handbuch genügt es, seinen Ordner dort abzulegen. Damit F1 ein
Wort findet, braucht der Ordner auch die `key_index.html`.

## Sitzung

Beim Beenden merkt sich die IDE in `session.txt` die offenen Dateien, die
Cursorzeilen, die Fensterposition, den gewählten Interpreter und das gewählte Handbuch.

## Als .exe

In diesem Ordner in der Eingabeaufforderung:

    eubind euphoria_ide.exw -out euphoria_ide.exe

Symbol, Manifest und Versionsangaben aus `ide.rc` schreibt danach der
Ressourcen-Compiler `wrc` von Open Watcom in die fertige `.exe`. Vorher setzt
`owsetenv.bat` aus dem Watcom-Ordner die Umgebung:

    wrc ide.rc euphoria_ide.exe

Die Warnung W113 (alte Ressourcen des Interpreters) stört dabei nicht.

Neben der `.exe` muss der Ordner `scintilla` liegen.

## Symbol

Die Fenster benutzen das Symbol `ICONA` aus der `.exe` (Ressource aus `ide.rc`).
Gibt es dort keins, wird `ide.ico` aus dem Programmordner geladen.

## Sprache der Oberfläche

Alle sichtbaren Texte stehen in `app_texts.e`. Zum Wechseln der Sprache eine dieser
Dateien nach `app_texts.e` kopieren:

| Datei | Sprache |
|---|---|
| `app_texts_en.e` | Englisch |
| `app_texts_de.e` | Deutsch |
| `app_texts_fr.e` | Französisch |
| `app_texts_es.e` | Spanisch |

Wer die `.exe` benutzt, muss sie danach neu erstellen.

## Module

| Datei | Aufgabe |
|---|---|
| `euphoria_ide.exw` | Startdatei |
| `main_window.e` | Hauptfenster, Menü, Tastenkürzel, Statuszeile |
| `document_tabs.e` | Geöffnete Dokumente und Tabs, Öffnen/Speichern/Schließen |
| `editor.e` | Textfeld; spricht als einziges Modul mit Scintilla |
| `syntax_highlighter.e` | Erkennt Kommentare, Texte, Zahlen, Schlüsselwörter |
| `color_settings.e` | Farben und Schrift: Standardwerte, Laden, Speichern |
| `settings_dialog.e` | Fenster „Farben und Schrift“ mit Vorschau |
| `color_font_dialogs.e` | Windows-Dialoge zur Farb- und Schriftauswahl |
| `declaration_navigation.e` | F12: Sprung zur Deklaration und zurück |
| `interpreter.e` | Findet den Euphoria-Interpreter und seine Ordner |
| `session.e` | Letzte Sitzung laden und speichern |
| `code_completion.e` | Vorschlagsliste und Parameteranzeige |
| `block_completion.e` | Erkennt, welche Zeile einen Block öffnet und welches Ende dazugehört |
| `routine_list.e` | Leiste mit allen Routinen der aktiven Datei |
| `symbol_index.e` | Sammelt die sichtbaren Namen, auch aus Includes |
| `standard_library.e` | Alle Namen der Standardbibliothek |
| `missing_include.e` | Erkennt fehlende Includes und fügt sie ein |
| `source_scanner.e` | Findet Routinen, Variablen und Includes im Quelltext |
| `builtin_routines.e` | Tabelle der eingebauten Routinen |
| `context_help.e` | F1-Hilfe |
| `manuals.e` | Findet die Handbücher und merkt sich die Auswahl |
| `program_runner.e` | Programme starten, überwachen und abbrechen |
| `parameter_dialog.e` | Fenster zur Eingabe der Programmparameter |
| `error_report.e` | Liest die Fehlerdatei `ex.err` |
| `error_navigation.e` | Goto Error: springt zu den Fehlerstellen |
| `find_replace.e` | Suchen und Ersetzen |
| `text_file.e` | Dateien lesen und schreiben (UTF-8 und ANSI) |
| `file_dialogs.e` | Dialoge „Öffnen“ und „Speichern unter“ |
| `windows_api.e` | Zugriff auf die Windows-API |
| `app_texts.e` | Alle sichtbaren Texte |
| `app_texts_*.e` | Dieselben Texte in jeder Sprache |
| `comment_toggle.e` | Zeilen auskommentieren und wieder einschalten |
| `tests\` | Tests für die Module ohne Fenster |
| `scintilla\` | Scintilla 3.5.4 mit Lizenz |

Im Programm ist jeder Text UTF-8. Umgewandelt wird nur in `windows_api.e`
und `text_file.e`.

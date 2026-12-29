@echo off
rem Startet die Euphoria IDE. Dateien koennen als Parameter uebergeben werden.
rem Der Ordner bin von Euphoria muss im PATH stehen.
start "" euiw.exe "%~dp0euphoria_ide.exw" %*

@echo Open Watcom Build Environment (nur wrc)
@for %%I in ("%~dp0.") do @set "WATCOM=%%~fI"
@set "PATH=%WATCOM%\binnt64;%PATH%"
@set "INCLUDE=%WATCOM%\h\nt;%INCLUDE%"

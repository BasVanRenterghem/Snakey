@del /Q build
@echo.
@echo Compiling...
mkdir build
\cc65\bin\ca65 Snake.s -g -o build\Snake.o
@IF ERRORLEVEL 1 GOTO failure
@echo.
@echo Linking...
\cc65\bin\ld65 -o build\Snake.nes -C Snake.cfg build\Snake.o -m build\Snake.map.txt -Ln build\Snake.labels.txt --dbgfile build\Snake.nes.dbg
@IF ERRORLEVEL 1 GOTO failure
@echo.
@echo Success!
@GOTO endbuild
:failure
@echo.
@echo Build error!
@pause
:endbuild



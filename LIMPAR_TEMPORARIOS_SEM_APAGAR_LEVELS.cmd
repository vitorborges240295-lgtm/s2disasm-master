@echo off
setlocal
cd /d "%~dp0"
echo Limpando somente arquivos temporarios do build...
if exist "s2built.prev.bin" del /q "s2built.prev.bin"
if exist "s2.lst" del /q "s2.lst"
echo Arquivos de fases 1P e 2P preservados.
echo Execute build.bat para compilar.
pause

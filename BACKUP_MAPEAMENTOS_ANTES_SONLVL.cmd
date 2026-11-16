@echo off
setlocal
cd /d "%~dp0"
set "BAK=_BACKUP_MAPAS_HTZ_ANTES_16GV"
if not exist "mappings\16x16\HTZ.kos" (
 echo ERRO: execute este CMD na raiz do projeto, junto com s2.asm.
 pause
 exit /b 1
)
if exist "%BAK%\HTZ_16x16.kos" (
 echo Backup anterior encontrado em "%BAK%".
 echo Nao irei sobrescreve-lo. Para um novo backup, mova-o antes manualmente.
 pause
 exit /b 0
)
if not exist "%BAK%" mkdir "%BAK%"
copy /B /Y "mappings\16x16\HTZ.kos" "%BAK%\HTZ_16x16.kos" >nul
if exist "mappings\16x16\EHZ.kos" copy /B /Y "mappings\16x16\EHZ.kos" "%BAK%\EHZ_16x16.kos" >nul
if exist "mappings\128x128\EHZ_HTZ.kos" copy /B /Y "mappings\128x128\EHZ_HTZ.kos" "%BAK%\EHZ_HTZ_128x128.kos" >nul
if not exist "%BAK%\HTZ_16x16.kos" (
 echo ERRO: copia de seguranca falhou.
 pause
 exit /b 1
)
echo Backup criado em "%BAK%". Edite os chunks no SonLVL apenas agora.
pause

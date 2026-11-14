@echo off
setlocal EnableExtensions
cd /d "%~dp0"
echo LIMPEZA DA HILL TOP EXPERIMENTAL 2P
 echo Preserva arquivos originais e os atalhos contidos no s2.asm atualizado.
 echo.
 echo ATENCAO: Execute este CMD DENTRO DA PASTA DO PROJETO.
 echo Esta rotina remove somente arquivos temporarios especificos de HTZ.
choice /M "Apagar arquivos experimentais HTZ antigos"
if errorlevel 2 exit /b 0
for %%F in (
 "level\objects\HTZ_1_2P_16GA.bin"
 "level\objects\HTZ_2_2P_16GT.bin"
 "level\objects\HTZ_1_2P_REBUILD0.bin"
 "level\objects\HTZ_2_2P_REBUILD0.bin"
 "level\rings\HTZ_1_2P_16GC.bin"
 "level\rings\HTZ_2_2P_16GT.bin"
 "level\rings\HTZ_1_2P_REBUILD0.bin"
 "level\rings\HTZ_2_2P_REBUILD0.bin"
 "mappings\sprite\obj93_2p_16FJ.asm"
 "mappings\sprite\obj93_2p_HTZ2_zip16JP.asm"
 "mappings\sprite\obj95_2p_16FJ.asm"
 "mappings\sprite\obj97_2p_16FK.asm"
 "mappings\sprite\obj16_HTZ2P_RB5.asm"
 "mappings\sprite\obj20_a_HTZ2P_RB5.asm"
 "mappings\sprite\obj2D_HTZ2P_RB5.asm"
 "mappings\sprite\obj93_HTZ2P_REBUILD2.asm"
 "art\nemesis\HTZ Spiker body 16FP.nem"
 "art\nemesis\HTZ Spiker drill 16FP.nem"
) do if exist "%%~F" (echo Removendo %%~F & del /f /q "%%~F")
 echo.
 echo Concluido. Nao foram removidos arquivos originais HTZ 1P.
 pause

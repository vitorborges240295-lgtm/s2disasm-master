@echo off
setlocal
cd /d "%~dp0"
echo REMOCAO APENAS DOS ARQUIVOS ANTIGOS HTZ 2P QUE NAO SAO MAIS USADOS.
echo NENHUM ARQUIVO HTZ ORIGINAL 1P SERA EXCLUIDO.
if exist "level\objects\HTZ_1_2P_16GA.bin" del "level\objects\HTZ_1_2P_16GA.bin"
if exist "level\objects\HTZ_2_2P_16GT.bin" del "level\objects\HTZ_2_2P_16GT.bin"
if exist "level\rings\HTZ_1_2P_16GC.bin" del "level\rings\HTZ_1_2P_16GC.bin"
if exist "level\rings\HTZ_2_2P_16GT.bin" del "level\rings\HTZ_2_2P_16GT.bin"
if exist "mappings\sprite\obj93_2p_16FJ.asm" del "mappings\sprite\obj93_2p_16FJ.asm"
if exist "mappings\sprite\obj93_2p_HTZ2_zip16JP.asm" del "mappings\sprite\obj93_2p_HTZ2_zip16JP.asm"
if exist "mappings\sprite\obj95_2p_16FJ.asm" del "mappings\sprite\obj95_2p_16FJ.asm"
if exist "mappings\sprite\obj97_2p_16FK.asm" del "mappings\sprite\obj97_2p_16FK.asm"
if exist "art\nemesis\HTZ Spiker body 16FP.nem" del "art\nemesis\HTZ Spiker body 16FP.nem"
if exist "art\nemesis\HTZ Spiker drill 16FP.nem" del "art\nemesis\HTZ Spiker drill 16FP.nem"
echo Limpeza concluida. Os outros arquivos do projeto foram preservados.
pause

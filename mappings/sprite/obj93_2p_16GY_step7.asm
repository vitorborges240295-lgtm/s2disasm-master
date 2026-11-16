; 16HA: Spiker (HTZ 2P), seguindo o Passo 7 do Sonic Retro.
; ArtNem_Spiker transferido para VRAM $EC00 (indice 8x8 $760).
; NAO dividir tile manualmente: SonicMappingsVer=2 gera o indice 2P via tile>>1.
; NAO reduzir as alturas: SpriteSizes_2P no renderizador ajusta automaticamente.
; Formato, posicoes e dimensoes identicos ao obj93.asm original.
Map_obj93_16GY:	mappingsTable
	mappingsTableEntry.w	Map_obj93_16GY_000A
	mappingsTableEntry.w	Map_obj93_16GY_0024
	mappingsTableEntry.w	Map_obj93_16GY_003E
	mappingsTableEntry.w	Map_obj93_16GY_0050
	mappingsTableEntry.w	Map_obj93_16GY_0062

Map_obj93_16GY_000A:	spriteHeader
	spritePiece	-$C, 8, 3, 2, $760, 0, 0, 0, 0
	spritePiece	-8, -$18, 2, 4, $76C, 0, 0, 1, 0
	spritePiece	-8, 0, 2, 2, $3DE, 0, 0, 0, 0
Map_obj93_16GY_000A_End

Map_obj93_16GY_0024:	spriteHeader
	spritePiece	-$C, 8, 3, 2, $766, 0, 0, 0, 0
	spritePiece	-8, -$18, 2, 4, $76C, 0, 0, 1, 0
	spritePiece	-8, 0, 2, 2, $3DE, 0, 0, 0, 0
Map_obj93_16GY_0024_End

Map_obj93_16GY_003E:	spriteHeader
	spritePiece	-$C, 8, 3, 2, $760, 0, 0, 0, 0
	spritePiece	-8, 0, 2, 2, $3DE, 0, 0, 0, 0
Map_obj93_16GY_003E_End

Map_obj93_16GY_0050:	spriteHeader
	spritePiece	-$C, 8, 3, 2, $766, 0, 0, 0, 0
	spritePiece	-8, 0, 2, 2, $3DE, 0, 0, 0, 0
Map_obj93_16GY_0050_End

Map_obj93_16GY_0062:	spriteHeader
	spritePiece	-8, -$14, 2, 4, $76C, 0, 0, 1, 0
Map_obj93_16GY_0062_End

	even

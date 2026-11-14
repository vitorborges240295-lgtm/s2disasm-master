; 16GF - Rexon corpo, cabeca e bomba: 8x16 no 2P, offset 8x8 original
Map16FK_obj97:	mappingsTable
	mappingsTableEntry.w	Map16FK_obj97_0008
	mappingsTableEntry.w	Map16FK_obj97_0012
	mappingsTableEntry.w	Map16FK_obj97_001C
	mappingsTableEntry.w	Map16FK_obj97_0026

Map16FK_obj97_0008:	spriteHeader
	spritePiece	-$14, -6, 3, 1, 0, 0, 0, 0, 0
Map16FK_obj97_0008_End

Map16FK_obj97_0012:	spriteHeader
	spritePiece	-8, -8, 2, 1, 6, 0, 0, 0, 0
Map16FK_obj97_0012_End

Map16FK_obj97_001C:	spriteHeader
	spritePiece	-$10, -8, 4, 1, $A, 0, 0, 0, 0
Map16FK_obj97_001C_End

; 16GG: a bomba de Rexon usa a chama completa ja carregada em HTZ1.
; Base Rexon $37E + offset $30 = tile $3AE (HTZ Fireball1).
; Em modo 2P, 2x1 representa dois tiles de 8x16: 16x16 pixels.
; O antigo offset $12 apontava para o tile 19 que nao existe na arte Rexon.
Map16FK_obj97_0026:	spriteHeader
	spritePiece	-8, -8, 2, 1, $30, 0, 0, 0, 0
Map16FK_obj97_0026_End

	even

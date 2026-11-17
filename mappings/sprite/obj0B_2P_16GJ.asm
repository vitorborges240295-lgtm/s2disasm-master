; 16GJ: Obj0B CPZ 2P. Fixed sprites live in 8x16 level art, no PLC conflicts.
; Every entry uses spritePiece2P with an EXPLICIT 2P tile offset.
; Moving: VRAM $7600, 20 x 8x16 patterns. Absolute index $1D8.
; Stationary: VRAM $6C00, 8 x 8x16 patterns. Absolute index $1B0.
; CPZ 2P Obj0B uses art_tile index 0 with original palette/priority.
Map_Obj0B_2P16GJ: mappingsTable
	mappingsTableEntry.w Map_Obj0B_2P16GJ_0
	mappingsTableEntry.w Map_Obj0B_2P16GJ_1
	mappingsTableEntry.w Map_Obj0B_2P16GJ_2
	mappingsTableEntry.w Map_Obj0B_2P16GJ_3
	mappingsTableEntry.w Map_Obj0B_2P16GJ_4
Map_Obj0B_2P16GJ_0: spriteHeader
	spritePiece2P	-$10, -$10, 4, 1, $0, 0, 0, 0, 0, $1D8, 0, 0, 0, 0
	spritePiece2P	-$10, -8, 4, 3, $24, 0, 0, 0, 0, $1B0, 0, 0, 0, 0
Map_Obj0B_2P16GJ_0_End:

Map_Obj0B_2P16GJ_1: spriteHeader
	spritePiece2P	-$10, -$18, 4, 4, $4, 0, 0, 0, 0, $1DC, 0, 0, 0, 0
	spritePiece2P	-$10, -8, 4, 3, $24, 0, 0, 0, 0, $1B0, 0, 0, 0, 0
Map_Obj0B_2P16GJ_1_End:

Map_Obj0B_2P16GJ_2: spriteHeader
	spritePiece2P	-$10, -$C, 4, 4, $14, 0, 0, 0, 0, $1E4, 0, 0, 0, 0
	spritePiece2P	-$10, -8, 4, 3, $24, 0, 0, 0, 0, $1B0, 0, 0, 0, 0
Map_Obj0B_2P16GJ_2_End:

Map_Obj0B_2P16GJ_3: spriteHeader
	spritePiece2P	-$10, 0, 4, 4, $4, 0, 1, 0, 0, $1DC, 0, 1, 0, 0
	spritePiece2P	-$10, -8, 4, 3, $24, 0, 0, 0, 0, $1B0, 0, 0, 0, 0
Map_Obj0B_2P16GJ_3_End:

Map_Obj0B_2P16GJ_4: spriteHeader
	spritePiece2P	-$10, $10, 4, 1, $0, 0, 1, 0, 0, $1D8, 0, 1, 0, 0
	spritePiece2P	-$10, -8, 4, 3, $24, 0, 0, 0, 0, $1B0, 0, 0, 0, 0
Map_Obj0B_2P16GJ_4_End:

	even

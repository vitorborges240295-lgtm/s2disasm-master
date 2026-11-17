; 16GI: Obj0B / Chemical Plant ONLY - exact 8x16 interlace graphics.
; Every entry uses spritePiece2P with an EXPLICIT 2P tile offset.
; Moving: VRAM $7600, 20 x 8x16 patterns (40 x 8x8).
; Stationary: VRAM $B000, 8 x 8x16 patterns (16 x 8x8).
; Object base converted from $3B0 to $1D8; static offset $2C0-$1D8=$E8.
Map_Obj0B_2P16GI: mappingsTable
	mappingsTableEntry.w Map_Obj0B_2P16GI_0
	mappingsTableEntry.w Map_Obj0B_2P16GI_1
	mappingsTableEntry.w Map_Obj0B_2P16GI_2
	mappingsTableEntry.w Map_Obj0B_2P16GI_3
	mappingsTableEntry.w Map_Obj0B_2P16GI_4
Map_Obj0B_2P16GI_0: spriteHeader
	spritePiece2P	-$10, -$10, 4, 1, $0, 0, 0, 0, 0, $0, 0, 0, 0, 0
	spritePiece2P	-$10, -8, 4, 3, $24, 0, 0, 0, 0, $E8, 0, 0, 0, 0
Map_Obj0B_2P16GI_0_End:

Map_Obj0B_2P16GI_1: spriteHeader
	spritePiece2P	-$10, -$18, 4, 4, $4, 0, 0, 0, 0, $4, 0, 0, 0, 0
	spritePiece2P	-$10, -8, 4, 3, $24, 0, 0, 0, 0, $E8, 0, 0, 0, 0
Map_Obj0B_2P16GI_1_End:

Map_Obj0B_2P16GI_2: spriteHeader
	spritePiece2P	-$10, -$C, 4, 4, $14, 0, 0, 0, 0, $C, 0, 0, 0, 0
	spritePiece2P	-$10, -8, 4, 3, $24, 0, 0, 0, 0, $E8, 0, 0, 0, 0
Map_Obj0B_2P16GI_2_End:

Map_Obj0B_2P16GI_3: spriteHeader
	spritePiece2P	-$10, 0, 4, 4, $4, 0, 1, 0, 0, $4, 0, 1, 0, 0
	spritePiece2P	-$10, -8, 4, 3, $24, 0, 0, 0, 0, $E8, 0, 0, 0, 0
Map_Obj0B_2P16GI_3_End:

Map_Obj0B_2P16GI_4: spriteHeader
	spritePiece2P	-$10, $10, 4, 1, $0, 0, 1, 0, 0, $0, 0, 1, 0, 0
	spritePiece2P	-$10, -8, 4, 3, $24, 0, 0, 0, 0, $E8, 0, 0, 0, 0
Map_Obj0B_2P16GI_4_End:

	even

; ARZ Act 1 + Act 2, 2P ONLY. Obj82 rising/floating/falling platform.
; Pixel-exact remapping from obj82.asm to 8x16 interlace (two frames).
; ALL source tiles already exist in the 16UI atlas; no added art or DMA. 
Map_ARZ2P_Obj82_16UN: mappingsTable
	mappingsTableEntry.w Map_ARZ2P_Obj82_16UN_Frame0
	mappingsTableEntry.w Map_ARZ2P_Obj82_16UN_Frame1
Map_ARZ2P_Obj82_16UN_Frame0: spriteHeader
	spritePiece2P -$20, -$8, 4, 1, 0, 0, 0, 0, 0, $1EE, 0, 0, 3, 0
	spritePiece2P $0, -$8, 4, 1, 0, 0, 0, 0, 0, $1EE, 0, 0, 3, 0
Map_ARZ2P_Obj82_16UN_Frame0_End
Map_ARZ2P_Obj82_16UN_Frame1: spriteHeader
	spritePiece2P -$20, -$30, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 1, 0
	spritePiece2P $10, -$30, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 1, 0
	spritePiece2P -$10, -$30, 4, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 1, 0
	spritePiece2P -$10, -$20, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 1, 0
	spritePiece2P $0, -$20, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 1, 0
	spritePiece2P -$10, -$10, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 1, 0
	spritePiece2P $0, -$10, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 1, 0
	spritePiece2P -$10, $0, 4, 1, 0, 0, 0, 0, 0, $1D8, 0, 0, 1, 0
	spritePiece2P -$10, $10, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 1, 0
	spritePiece2P $0, $10, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 1, 0
	spritePiece2P -$10, $20, 4, 1, 0, 0, 0, 0, 0, $1DC, 0, 0, 1, 0
	spritePiece2P -$10, $30, 2, 1, 0, 0, 0, 0, 0, $1E0, 0, 0, 1, 0
Map_ARZ2P_Obj82_16UN_Frame1_End

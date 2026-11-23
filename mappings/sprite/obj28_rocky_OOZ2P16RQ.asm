; Oil Ocean 2P Rocky: three original frames in 8x16 interlace tiles.
; Two frames are one sprite, last split across two nonadjacent free tiles.
Map_Rocky_OOZ2P16RQ: mappingsTable
	mappingsTableEntry.w Map_Rocky_OOZ2P16RQ_frame0
	mappingsTableEntry.w Map_Rocky_OOZ2P16RQ_frame1
	mappingsTableEntry.w Map_Rocky_OOZ2P16RQ_frame2

Map_Rocky_OOZ2P16RQ_frame0: spriteHeader
	spritePiece2P	-8, -8, 2, 2, 0, 0, 0, 0, 0, $2D0, 0, 0, 0, 0
Map_Rocky_OOZ2P16RQ_frame0_End

Map_Rocky_OOZ2P16RQ_frame1: spriteHeader
	spritePiece2P	-8, -8, 1, 2, 0, 0, 0, 0, 0, $171, 0, 0, 0, 0
	spritePiece2P	0, -8, 1, 2, 0, 0, 0, 0, 0, $17C, 0, 0, 0, 0
Map_Rocky_OOZ2P16RQ_frame1_End

Map_Rocky_OOZ2P16RQ_frame2: spriteHeader
	spritePiece2P	-8, -12, 2, 4, 0, 0, 0, 0, 0, $2CC, 0, 0, 0, 0
Map_Rocky_OOZ2P16RQ_frame2_End
	even

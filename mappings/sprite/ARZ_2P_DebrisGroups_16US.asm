; 16US: ARZ 2P Act 1/2: full-fidelity 8x16 sprite chunks.
; Obj1F original 8 individual pieces -> 4 visually complete 32x16 chunks.
; Obj2B original 8-14 pieces -> 3-4 complete grouped chunks.
; No art, DPLC, VRAM or palette changes.

Map_ARZ2P_Obj1F_Groups16US: mappingsTable
	mappingsTableEntry.w Map_ARZ2P_Obj1F_Group0_16US
	mappingsTableEntry.w Map_ARZ2P_Obj1F_Group1_16US
	mappingsTableEntry.w Map_ARZ2P_Obj1F_Group2_16US
	mappingsTableEntry.w Map_ARZ2P_Obj1F_Group3_16US

Map_ARZ2P_Obj1F_Group0_16US: spriteHeader
	spritePiece2P -$20, -$10, 2, 1, 0, 0, 0, 0, 0, $1EE, 0, 0, 0, 0
	spritePiece2P -$10, -$10, 2, 1, 0, 0, 0, 0, 0, $1F0, 0, 0, 0, 0
Map_ARZ2P_Obj1F_Group0_16US_End

Map_ARZ2P_Obj1F_Group1_16US: spriteHeader
	spritePiece2P $0, -$10, 2, 1, 0, 0, 0, 0, 0, $1F0, 1, 0, 0, 0
	spritePiece2P $10, -$10, 2, 1, 0, 0, 0, 0, 0, $1EE, 1, 0, 0, 0
Map_ARZ2P_Obj1F_Group1_16US_End

Map_ARZ2P_Obj1F_Group2_16US: spriteHeader
	spritePiece2P -$20, $0, 2, 1, 0, 0, 0, 0, 0, $208, 0, 0, 0, 0
	spritePiece2P -$10, $0, 2, 1, 0, 0, 0, 0, 0, $20A, 0, 0, 0, 0
Map_ARZ2P_Obj1F_Group2_16US_End

Map_ARZ2P_Obj1F_Group3_16US: spriteHeader
	spritePiece2P $0, $0, 2, 1, 0, 0, 0, 0, 0, $20A, 1, 0, 0, 0
	spritePiece2P $10, $0, 2, 1, 0, 0, 0, 0, 0, $208, 1, 0, 0, 0
Map_ARZ2P_Obj1F_Group3_16US_End

; Four mapping-table slots for each rising height, but only 3 for frame 7.
; Unused frame 7 slot duplicates its final group pointer (never spawned).
Map_ARZ2P_Obj2B_Groups16US: mappingsTable
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F7_G0_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F7_G1_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F7_G2_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F7_G2_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F8_G0_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F8_G1_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F8_G2_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F8_G3_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F9_G0_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F9_G1_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F9_G2_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F9_G3_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F10_G0_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F10_G1_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F10_G2_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F10_G3_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F11_G0_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F11_G1_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F11_G2_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F11_G3_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F12_G0_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F12_G1_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F12_G2_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F12_G3_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F13_G0_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F13_G1_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F13_G2_16US
	mappingsTableEntry.w Map_ARZ2P_Obj2B_F13_G3_16US

Map_ARZ2P_Obj2B_F7_G0_16US: spriteHeader
	spritePiece2P -$20, -$18, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$18, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$18, 2, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P $0, -$18, 2, 1, 0, 0, 0, 0, 0, $1CA, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F7_G0_16US_End

Map_ARZ2P_Obj2B_F7_G1_16US: spriteHeader
	spritePiece2P -$10, -$8, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$8, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F7_G1_16US_End

Map_ARZ2P_Obj2B_F7_G2_16US: spriteHeader
	spritePiece2P -$10, $8, 2, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
	spritePiece2P $0, $8, 2, 1, 0, 0, 0, 0, 0, $1D0, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F7_G2_16US_End

Map_ARZ2P_Obj2B_F8_G0_16US: spriteHeader
	spritePiece2P -$20, -$1C, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$1C, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$1C, 2, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P $0, -$1C, 2, 1, 0, 0, 0, 0, 0, $1CA, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F8_G0_16US_End

Map_ARZ2P_Obj2B_F8_G1_16US: spriteHeader
	spritePiece2P -$10, -$C, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$C, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F8_G1_16US_End

Map_ARZ2P_Obj2B_F8_G2_16US: spriteHeader
	spritePiece2P -$10, -$4, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$4, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F8_G2_16US_End

Map_ARZ2P_Obj2B_F8_G3_16US: spriteHeader
	spritePiece2P -$10, $C, 2, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
	spritePiece2P $0, $C, 2, 1, 0, 0, 0, 0, 0, $1D0, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F8_G3_16US_End

Map_ARZ2P_Obj2B_F9_G0_16US: spriteHeader
	spritePiece2P -$20, -$20, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$20, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$20, 2, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P $0, -$20, 2, 1, 0, 0, 0, 0, 0, $1CA, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F9_G0_16US_End

Map_ARZ2P_Obj2B_F9_G1_16US: spriteHeader
	spritePiece2P -$10, -$10, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$10, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F9_G1_16US_End

Map_ARZ2P_Obj2B_F9_G2_16US: spriteHeader
	spritePiece2P -$10, $0, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, $0, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F9_G2_16US_End

Map_ARZ2P_Obj2B_F9_G3_16US: spriteHeader
	spritePiece2P -$10, $10, 2, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
	spritePiece2P $0, $10, 2, 1, 0, 0, 0, 0, 0, $1D0, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F9_G3_16US_End

Map_ARZ2P_Obj2B_F10_G0_16US: spriteHeader
	spritePiece2P -$20, -$24, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$24, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$24, 2, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P $0, -$24, 2, 1, 0, 0, 0, 0, 0, $1CA, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F10_G0_16US_End

Map_ARZ2P_Obj2B_F10_G1_16US: spriteHeader
	spritePiece2P -$10, -$14, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$14, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, -$4, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$4, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F10_G1_16US_End

Map_ARZ2P_Obj2B_F10_G2_16US: spriteHeader
	spritePiece2P -$10, $4, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, $4, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F10_G2_16US_End

Map_ARZ2P_Obj2B_F10_G3_16US: spriteHeader
	spritePiece2P -$10, $14, 2, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
	spritePiece2P $0, $14, 2, 1, 0, 0, 0, 0, 0, $1D0, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F10_G3_16US_End

Map_ARZ2P_Obj2B_F11_G0_16US: spriteHeader
	spritePiece2P -$20, -$28, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$28, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$28, 2, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P $0, -$28, 2, 1, 0, 0, 0, 0, 0, $1CA, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F11_G0_16US_End

Map_ARZ2P_Obj2B_F11_G1_16US: spriteHeader
	spritePiece2P -$10, -$18, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$18, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, -$8, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$8, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F11_G1_16US_End

Map_ARZ2P_Obj2B_F11_G2_16US: spriteHeader
	spritePiece2P -$10, $8, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, $8, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F11_G2_16US_End

Map_ARZ2P_Obj2B_F11_G3_16US: spriteHeader
	spritePiece2P -$10, $18, 2, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
	spritePiece2P $0, $18, 2, 1, 0, 0, 0, 0, 0, $1D0, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F11_G3_16US_End

Map_ARZ2P_Obj2B_F12_G0_16US: spriteHeader
	spritePiece2P -$20, -$2C, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$2C, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$2C, 2, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P $0, -$2C, 2, 1, 0, 0, 0, 0, 0, $1CA, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F12_G0_16US_End

Map_ARZ2P_Obj2B_F12_G1_16US: spriteHeader
	spritePiece2P -$10, -$1C, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$1C, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, -$C, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$C, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F12_G1_16US_End

Map_ARZ2P_Obj2B_F12_G2_16US: spriteHeader
	spritePiece2P -$10, $4, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, $4, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, $C, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, $C, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F12_G2_16US_End

Map_ARZ2P_Obj2B_F12_G3_16US: spriteHeader
	spritePiece2P -$10, $1C, 2, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
	spritePiece2P $0, $1C, 2, 1, 0, 0, 0, 0, 0, $1D0, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F12_G3_16US_End

Map_ARZ2P_Obj2B_F13_G0_16US: spriteHeader
	spritePiece2P -$20, -$30, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$30, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$30, 2, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P $0, -$30, 2, 1, 0, 0, 0, 0, 0, $1CA, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F13_G0_16US_End

Map_ARZ2P_Obj2B_F13_G1_16US: spriteHeader
	spritePiece2P -$10, -$20, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$20, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, -$10, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$10, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F13_G1_16US_End

Map_ARZ2P_Obj2B_F13_G2_16US: spriteHeader
	spritePiece2P -$10, $0, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, $0, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, $10, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, $10, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F13_G2_16US_End

Map_ARZ2P_Obj2B_F13_G3_16US: spriteHeader
	spritePiece2P -$10, $20, 2, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
	spritePiece2P $0, $20, 2, 1, 0, 0, 0, 0, 0, $1D0, 0, 0, 0, 0
Map_ARZ2P_Obj2B_F13_G3_16US_End

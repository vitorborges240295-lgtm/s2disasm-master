; 16UM: ARZ Act1/Act2 2P ONLY - Obj18, Obj23, Obj2B.
; Unmodified original mapping and KoS atlas remain in place.
; Supplementary graphics loaded at VRAM $8300, avoid overlap with Obj1F at $8200.

Map_ARZ2P_Platform16UM: mappingsTable
	mappingsTableEntry.w Map_ARZ2P_Platform16UM_Frame0
	mappingsTableEntry.w Map_ARZ2P_Platform16UM_Frame1
Map_ARZ2P_Platform16UM_Frame0: spriteHeader
	spritePiece2P -$20, -$10, 4, 1, 0, 0, 0, 0, 0, $1E2, 0, 0, 0, 0
	spritePiece2P -$20, $0, 4, 1, 0, 0, 0, 0, 0, $1E6, 0, 0, 0, 0
	spritePiece2P $0, -$10, 4, 1, 0, 0, 0, 0, 0, $1E2, 1, 0, 0, 0
	spritePiece2P $0, $0, 4, 1, 0, 0, 0, 0, 0, $1E6, 1, 0, 0, 0
	spritePiece2P -$20, $8, 4, 1, 0, 0, 0, 0, 0, $220, 0, 0, 0, 0
	spritePiece2P -$20, $18, 4, 1, 0, 0, 0, 0, 0, $1EA, 0, 0, 0, 0
	spritePiece2P $0, $8, 4, 1, 0, 0, 0, 0, 0, $224, 0, 0, 0, 0
	spritePiece2P $0, $18, 4, 1, 0, 0, 0, 0, 0, $228, 0, 0, 0, 0
Map_ARZ2P_Platform16UM_Frame0_End
Map_ARZ2P_Platform16UM_Frame1: spriteHeader
	spritePiece2P -$20, -$30, 4, 1, 0, 0, 0, 0, 0, $1E2, 0, 0, 0, 0
	spritePiece2P -$20, -$20, 4, 1, 0, 0, 0, 0, 0, $1E6, 0, 0, 0, 0
	spritePiece2P $0, -$30, 4, 1, 0, 0, 0, 0, 0, $1E2, 1, 0, 0, 0
	spritePiece2P $0, -$20, 4, 1, 0, 0, 0, 0, 0, $1E6, 1, 0, 0, 0
	spritePiece2P -$20, -$18, 4, 1, 0, 0, 0, 0, 0, $210, 0, 0, 0, 0
	spritePiece2P -$20, -$8, 4, 1, 0, 0, 0, 0, 0, $214, 0, 0, 0, 0
	spritePiece2P $0, -$18, 4, 1, 0, 0, 0, 0, 0, $218, 0, 0, 0, 0
	spritePiece2P $0, -$8, 4, 1, 0, 0, 0, 0, 0, $21C, 0, 0, 0, 0
	spritePiece2P -$20, $8, 4, 1, 0, 0, 0, 0, 0, $210, 0, 0, 0, 0
	spritePiece2P -$20, $18, 4, 1, 0, 0, 0, 0, 0, $214, 0, 0, 0, 0
	spritePiece2P $0, $8, 4, 1, 0, 0, 0, 0, 0, $218, 0, 0, 0, 0
	spritePiece2P $0, $18, 4, 1, 0, 0, 0, 0, 0, $21C, 0, 0, 0, 0
Map_ARZ2P_Platform16UM_Frame1_End

Map_ARZ2P_FallingPillar16UM: mappingsTable
	mappingsTableEntry.w Map_ARZ2P_FallingPillar16UM_Frame0
	mappingsTableEntry.w Map_ARZ2P_FallingPillar16UM_Frame1
	mappingsTableEntry.w Map_ARZ2P_FallingPillar16UM_Frame2
Map_ARZ2P_FallingPillar16UM_Frame0: spriteHeader
	spritePiece2P -$20, -$20, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$20, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$20, 4, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P -$10, -$10, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, $0, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, $10, 4, 1, 0, 0, 0, 0, 0, $1D8, 0, 0, 0, 0
Map_ARZ2P_FallingPillar16UM_Frame0_End
Map_ARZ2P_FallingPillar16UM_Frame1: spriteHeader
	spritePiece2P -$10, -$10, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, $0, 4, 1, 0, 0, 0, 0, 0, $1DC, 0, 0, 0, 0
	spritePiece2P -$10, $10, 2, 1, 0, 0, 0, 0, 0, $1E0, 0, 0, 0, 0
Map_ARZ2P_FallingPillar16UM_Frame1_End
Map_ARZ2P_FallingPillar16UM_Frame2: spriteHeader
	spritePiece2P -$10, $9, 4, 1, 0, 0, 0, 0, 0, $1D4, 0, 0, 1, 0
	spritePiece2P -$10, -$10, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, $0, 4, 1, 0, 0, 0, 0, 0, $1DC, 0, 0, 0, 0
	spritePiece2P -$10, $10, 2, 1, 0, 0, 0, 0, 0, $1E0, 0, 0, 0, 0
Map_ARZ2P_FallingPillar16UM_Frame2_End

Map_ARZ2P_RisingPillar16UM: mappingsTable
	mappingsTableEntry.w Map_ARZ2P_RisingPillar16UM_Frame0
	mappingsTableEntry.w Map_ARZ2P_RisingPillar16UM_Frame1
	mappingsTableEntry.w Map_ARZ2P_RisingPillar16UM_Frame2
	mappingsTableEntry.w Map_ARZ2P_RisingPillar16UM_Frame3
	mappingsTableEntry.w Map_ARZ2P_RisingPillar16UM_Frame4
	mappingsTableEntry.w Map_ARZ2P_RisingPillar16UM_Frame5
	mappingsTableEntry.w Map_ARZ2P_RisingPillar16UM_Frame6
	mappingsTableEntry.w Map_ARZ2P_RisingPillar16UM_Frame7
	mappingsTableEntry.w Map_ARZ2P_RisingPillar16UM_Frame8
	mappingsTableEntry.w Map_ARZ2P_RisingPillar16UM_Frame9
	mappingsTableEntry.w Map_ARZ2P_RisingPillar16UM_Frame10
	mappingsTableEntry.w Map_ARZ2P_RisingPillar16UM_Frame11
	mappingsTableEntry.w Map_ARZ2P_RisingPillar16UM_Frame12
	mappingsTableEntry.w Map_ARZ2P_RisingPillar16UM_Frame13
Map_ARZ2P_RisingPillar16UM_Frame0: spriteHeader
	spritePiece2P -$10, $10, 4, 1, 0, 0, 0, 0, 0, $1D4, 0, 0, 1, 0
	spritePiece2P -$20, -$18, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$18, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$18, 4, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P -$10, -$8, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, $8, 4, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
Map_ARZ2P_RisingPillar16UM_Frame0_End
Map_ARZ2P_RisingPillar16UM_Frame1: spriteHeader
	spritePiece2P -$10, $14, 4, 1, 0, 0, 0, 0, 0, $1D4, 0, 0, 1, 0
	spritePiece2P -$20, -$1C, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$1C, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$1C, 4, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P -$10, -$C, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, -$4, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, $C, 4, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
Map_ARZ2P_RisingPillar16UM_Frame1_End
Map_ARZ2P_RisingPillar16UM_Frame2: spriteHeader
	spritePiece2P -$10, $18, 4, 1, 0, 0, 0, 0, 0, $1D4, 0, 0, 1, 0
	spritePiece2P -$20, -$20, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$20, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$20, 4, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P -$10, -$10, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, $0, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, $10, 4, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
Map_ARZ2P_RisingPillar16UM_Frame2_End
Map_ARZ2P_RisingPillar16UM_Frame3: spriteHeader
	spritePiece2P -$10, $1C, 4, 1, 0, 0, 0, 0, 0, $1D4, 0, 0, 1, 0
	spritePiece2P -$20, -$24, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$24, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$24, 4, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P -$10, -$14, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, -$4, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, $4, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, $14, 4, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
Map_ARZ2P_RisingPillar16UM_Frame3_End
Map_ARZ2P_RisingPillar16UM_Frame4: spriteHeader
	spritePiece2P -$10, $20, 4, 1, 0, 0, 0, 0, 0, $1D4, 0, 0, 1, 0
	spritePiece2P -$20, -$28, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$28, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$28, 4, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P -$10, -$18, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, -$8, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, $8, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, $18, 4, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
Map_ARZ2P_RisingPillar16UM_Frame4_End
Map_ARZ2P_RisingPillar16UM_Frame5: spriteHeader
	spritePiece2P -$10, $24, 4, 1, 0, 0, 0, 0, 0, $1D4, 0, 0, 1, 0
	spritePiece2P -$20, -$2C, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$2C, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$2C, 4, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P -$10, -$1C, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, -$C, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, $4, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, $C, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, $1C, 4, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
Map_ARZ2P_RisingPillar16UM_Frame5_End
Map_ARZ2P_RisingPillar16UM_Frame6: spriteHeader
	spritePiece2P -$10, $28, 4, 1, 0, 0, 0, 0, 0, $1D4, 0, 0, 1, 0
	spritePiece2P -$20, -$30, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$30, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$30, 4, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P -$10, -$20, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, -$10, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, $0, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, $10, 4, 1, 0, 0, 0, 0, 0, $20C, 0, 0, 0, 0
	spritePiece2P -$10, $20, 4, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
Map_ARZ2P_RisingPillar16UM_Frame6_End
Map_ARZ2P_RisingPillar16UM_Frame7: spriteHeader
	spritePiece2P -$20, -$18, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$18, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$18, 2, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P $0, -$18, 2, 1, 0, 0, 0, 0, 0, $1CA, 0, 0, 0, 0
	spritePiece2P -$10, -$8, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$8, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, $8, 2, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
	spritePiece2P $0, $8, 2, 1, 0, 0, 0, 0, 0, $1D0, 0, 0, 0, 0
Map_ARZ2P_RisingPillar16UM_Frame7_End
Map_ARZ2P_RisingPillar16UM_Frame8: spriteHeader
	spritePiece2P -$20, -$1C, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$1C, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$1C, 2, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P $0, -$1C, 2, 1, 0, 0, 0, 0, 0, $1CA, 0, 0, 0, 0
	spritePiece2P -$10, -$C, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$C, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, -$4, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$4, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, $C, 2, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
	spritePiece2P $0, $C, 2, 1, 0, 0, 0, 0, 0, $1D0, 0, 0, 0, 0
Map_ARZ2P_RisingPillar16UM_Frame8_End
Map_ARZ2P_RisingPillar16UM_Frame9: spriteHeader
	spritePiece2P -$20, -$20, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$20, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$20, 2, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P $0, -$20, 2, 1, 0, 0, 0, 0, 0, $1CA, 0, 0, 0, 0
	spritePiece2P -$10, -$10, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$10, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, $0, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, $0, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, $10, 2, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
	spritePiece2P $0, $10, 2, 1, 0, 0, 0, 0, 0, $1D0, 0, 0, 0, 0
Map_ARZ2P_RisingPillar16UM_Frame9_End
Map_ARZ2P_RisingPillar16UM_Frame10: spriteHeader
	spritePiece2P -$20, -$24, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$24, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$24, 2, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P $0, -$24, 2, 1, 0, 0, 0, 0, 0, $1CA, 0, 0, 0, 0
	spritePiece2P -$10, -$14, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$14, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, -$4, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$4, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, $4, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, $4, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, $14, 2, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
	spritePiece2P $0, $14, 2, 1, 0, 0, 0, 0, 0, $1D0, 0, 0, 0, 0
Map_ARZ2P_RisingPillar16UM_Frame10_End
Map_ARZ2P_RisingPillar16UM_Frame11: spriteHeader
	spritePiece2P -$20, -$28, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$28, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$28, 2, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P $0, -$28, 2, 1, 0, 0, 0, 0, 0, $1CA, 0, 0, 0, 0
	spritePiece2P -$10, -$18, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$18, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, -$8, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$8, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, $8, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, $8, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, $18, 2, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
	spritePiece2P $0, $18, 2, 1, 0, 0, 0, 0, 0, $1D0, 0, 0, 0, 0
Map_ARZ2P_RisingPillar16UM_Frame11_End
Map_ARZ2P_RisingPillar16UM_Frame12: spriteHeader
	spritePiece2P -$20, -$2C, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$2C, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$2C, 2, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P $0, -$2C, 2, 1, 0, 0, 0, 0, 0, $1CA, 0, 0, 0, 0
	spritePiece2P -$10, -$1C, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$1C, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, -$C, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$C, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, $4, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, $4, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, $C, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, $C, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, $1C, 2, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
	spritePiece2P $0, $1C, 2, 1, 0, 0, 0, 0, 0, $1D0, 0, 0, 0, 0
Map_ARZ2P_RisingPillar16UM_Frame12_End
Map_ARZ2P_RisingPillar16UM_Frame13: spriteHeader
	spritePiece2P -$20, -$30, 2, 1, 0, 0, 0, 0, 0, $1C6, 0, 0, 0, 0
	spritePiece2P $10, -$30, 2, 1, 0, 0, 0, 0, 0, $1C6, 1, 0, 0, 0
	spritePiece2P -$10, -$30, 2, 1, 0, 0, 0, 0, 0, $1C8, 0, 0, 0, 0
	spritePiece2P $0, -$30, 2, 1, 0, 0, 0, 0, 0, $1CA, 0, 0, 0, 0
	spritePiece2P -$10, -$20, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$20, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, -$10, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, -$10, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, $0, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, $0, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, $10, 2, 1, 0, 0, 0, 0, 0, $1CC, 0, 0, 0, 0
	spritePiece2P $0, $10, 2, 1, 0, 0, 0, 0, 0, $75, 0, 0, 0, 0
	spritePiece2P -$10, $20, 2, 1, 0, 0, 0, 0, 0, $1CE, 0, 0, 0, 0
	spritePiece2P $0, $20, 2, 1, 0, 0, 0, 0, 0, $1D0, 0, 0, 0, 0
Map_ARZ2P_RisingPillar16UM_Frame13_End


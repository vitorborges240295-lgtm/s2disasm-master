; 20P -> 20Q: recovered from the exact ROM, fixed offsets.
; Assembled by s2.asm, not an IPS patch. Original source unavailable for recovered words.

; Rotina/entrada recuperada em $019BE4
	!org $019BE4
Coop20Q_019BE4:
	dc.w $4EF9,$003D,$8000

; Rotina/entrada recuperada em $02C782
	!org $02C782
Coop20Q_02C782:
	dc.w $4EF9,$003D,$82C0

; Rotina/entrada recuperada em $02C900
	!org $02C900
Coop20Q_02C900:
	dc.w $4EF9,$003D,$8240

; Rotina/entrada recuperada em $342682
	!org $342682
Coop20Q_342682:
	dc.w $4EF9,$003D,$8200

; Rotina/entrada recuperada em $3D601E
	!org $3D601E
Coop20Q_3D601E:
	dc.w $4EF9,$003D,$8340

; Rotina/entrada recuperada em $3D8000
	!org $3D8000
Coop20Q_3D8000:
	dc.w $4A28,$0001,$6B00,$00D8,$4A78,$FFD8,$6700,$00D0
	dc.w $1028,$0001,$0200,$00DC,$0C00,$0004,$6700,$0012
	dc.w $0C00,$0008,$6700,$000A,$0C00,$000C,$6600,$00B0
	dc.w $0C38,$0004,$FE10,$6600,$00A6,$0C38,$000C,$F600
	dc.w $6600,$009C,$4A38,$F7AA,$6600,$0094,$4A38,$FF60
	dc.w $6600,$008C,$3028,$000C,$9078,$EE04,$0640,$0040
	dc.w $0240,$07FF,$0C40,$0160,$6400,$0024,$4240,$1028
	dc.w $0019,$0640,$0020,$3240,$3028,$0008,$9078,$EE00
	dc.w $D049,$D2C9,$43E9,$0140,$B2C0,$6200,$0052,$3028
	dc.w $000C,$9078,$EE24,$0640,$0040,$0240,$07FF,$0C40
	dc.w $0160,$6400,$0024,$4240,$1028,$0019,$0640,$0020
	dc.w $3240,$3028,$0008,$9078,$EE20,$D049,$D2C9,$43E9
	dc.w $0140,$B2C0,$6200,$0018,$3028,$0018,$E248,$0240
	dc.w $0380,$3240,$43E9,$AC00,$0C51,$007E,$4E75,$3028
	dc.w $0018,$E248,$0240,$0380,$3240,$43E9,$AC00,$0C51
	dc.w $007E,$6406,$5451,$D2D1,$3288,$4E75

; Rotina/entrada recuperada em $3D8200
	!org $3D8200
Coop20Q_3D8200:
	dc.w $323C,$0013,$7400,$1428,$0016,$4EB9,$003C,$5D56
	dc.w $6600,$0008,$4EF9,$0002,$C128,$7400,$4EF9,$0002
	dc.w $C0B0

; Rotina/entrada recuperada em $3D8240
	!org $3D8240
Coop20Q_3D8240:
	dc.w $4A78,$FFD8,$6700,$0032,$4A68,$003A,$6700,$000C
	dc.w $5368,$003A,$4EF9,$0002,$C914,$4A68,$0038,$6700
	dc.w $0018,$1038,$FE05,$9028,$0028,$0200,$007F,$6700
	dc.w $0008,$4EF9,$0002,$C914,$4EB9,$0002,$C91C,$7000
	dc.w $4EF9,$0002,$C906

; Rotina/entrada recuperada em $3D82C0
	!org $3D82C0
Coop20Q_3D82C0:
	dc.w $4A78,$FFD8,$6700,$001C,$4A68,$0038,$6700,$0014
	dc.w $1038,$FE05,$0200,$003F,$6700,$0008,$4EF9,$0002
	dc.w $C796,$4EB9,$0002,$C7EA,$7000,$4EF9,$0002,$C788

; Rotina/entrada recuperada em $3D8340
	!org $3D8340
Coop20Q_3D8340:
	dc.w $3028,$000C,$9078,$B00C,$0640,$0040,$0C40,$0080
	dc.w $6500,$001C,$3028,$000C,$9078,$B04C,$0640,$0040
	dc.w $0C40,$0080,$6500,$0008,$4EF9,$0001,$9BE4,$3428
	dc.w $0008,$3602,$4EF9,$003D,$6024

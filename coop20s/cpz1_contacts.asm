    !org $3F0000
; The cooperative CPZ1 controls reuse native movement and animation. Only
; their contact search is selected here, so other acts keep their timing.
CPZ1SonicControl:
	tst.w	(Debug_mode_flag).w	; is debug cheat enabled?
	beq.s	+			; if not, branch
	btst	#button_B,(Ctrl_1_Press).w	; is button B pressed?
	beq.s	+			; if not, branch
	move.w	#1,(Debug_placement_mode).w	; change Sonic into a ring/item
	clr.b	(Control_Locked).w		; unlock control
	rts
; -----------------------------------------------------------------------
+	tst.b	(Control_Locked).w	; are controls locked?
	bne.s	+			; if yes, branch
	move.w	(Ctrl_1).w,(Ctrl_1_Logical).w	; copy new held buttons, to enable joypad control
+
	btst	#0,obj_control(a0)	; is Sonic interacting with another object that holds him in place or controls his movement somehow?
	bne.s	+			; if yes, branch to skip Sonic's control
	moveq	#0,d0
	move.b	status(a0),d0
	andi.w	#1<<status.player.in_air|1<<status.player.rolling,d0	; %0000 %0110
    move.l a1,-(sp)
    lea (Obj01_Modes).l,a1
    move.w (a1,d0.w),d1
    pea .sonicMoved(pc)
    pea (a1,d1.w)
    movea.l 8(sp),a1
    rts
.sonicMoved:
    addq.l #4,sp
+
	cmpi.w	#-$100,(Camera_Min_Y_pos).w	; is vertical wrapping enabled?
	bne.s	+				; if not, branch
	andi.w	#$7FF,y_pos(a0) 		; perform wrapping of Sonic's y position
+
	jsr (Sonic_Display).l	; display Sonic sprite and handle power-up expiration
	jsr (Sonic_Super).l		; handle Sonic in his Super form
	jsr (Sonic_RecordPos).l	; record Sonic's previous position for invincibility stars and Tails
	jsr (Sonic_Water).l		; handle Sonic while underwater
	move.b	(Primary_Angle).w,next_tilt(a0)	; update front collision hot spot
	move.b	(Secondary_Angle).w,tilt(a0)	; update rear collision hot spot
	tst.b	(WindTunnel_flag).w		; is Sonic in a wind tunnel?
	beq.s	+						; if not, branch
	tst.b	anim(a0)				; is current animation null/id_Walk?
	bne.s	+						; if not, branch
	move.b	prev_anim(a0),anim(a0)	;  make sure Sonic is in the correct animation while in a wind tunnel
+
	jsr (Sonic_Animate).l	; run Sonic's animation scripts
	tst.b	obj_control(a0)	; is object interactions ignore flag set?
	bmi.s	+				; if yes, branch
	bsr.w CPZ1TouchResponse	; handle object interactions with Sonic
+
	; TESTE 16ET: Sonic Super em duas cameras precisa de mappings 8x16
	; e arte preenchida para evitar partes trocadas durante a transformacao.
	; Na campanha normal e no 1P, preservar os mappings originais.
	tst.w	(Two_player_mode).w
	beq.s	.superMapDone16ET
	tst.b	(Super_Sonic_flag).w
	beq.s	.sonicNormalMap16ET
	move.l	#CoopSuper2P_Map,mappings(a0)
	bra.s	.superMapDone16ET
.sonicNormalMap16ET:
	move.l	#MapUnc_Sonic,mappings(a0)
.superMapDone16ET:
	jmp (LoadSonicDynPLC).l	; update Sonic's graphics if necessary


CPZ1TailsControl:
	cmpa.w	#MainCharacter,a0
	bne.s	CPZ1TailsControl_Joypad2
	move.w	(Ctrl_1_Logical).w,(Ctrl_2_Logical).w
	tst.b	(Control_Locked).w	; are controls locked?
	bne.s	CPZ1TailsControl_Part2	; if yes, branch
	move.w	(Ctrl_1).w,(Ctrl_2_Logical).w	; copy new held buttons, to enable joypad control
	move.w	(Ctrl_1).w,(Ctrl_1_Logical).w
	bra.s	CPZ1TailsControl_Part2
; ---------------------------------------------------------------------------
; loc_1B9D4:
CPZ1TailsControl_Joypad2:
	tst.b	(Control_Locked_P2).w
	bne.s	+
	move.w	(Ctrl_2).w,(Ctrl_2_Logical).w
+
CPZ1TailsControl_Part2:
	btst	#0,obj_control(a0)	; is Tails flying, or interacting with another object that holds him in place or controls his movement somehow?
	bne.s	+			; if yes, branch to skip Tails' control
	moveq	#0,d0
	move.b	status(a0),d0
	andi.w	#1<<status.player.in_air|1<<status.player.rolling,d0	; %0000 %0110
    move.l a1,-(sp)
    lea (Obj02_Modes).l,a1
    move.w (a1,d0.w),d1
    pea .tailsMoved(pc)
    pea (a1,d1.w)
    movea.l 8(sp),a1
    rts
.tailsMoved:
    addq.l #4,sp
+
	cmpi.w	#-$100,(Camera_Min_Y_pos).w	; is vertical wrapping enabled?
	bne.s	+				; if not, branch
	andi.w	#$7FF,y_pos(a0)			; perform wrapping of Sonic's y position
+
	jsr (Tails_Display).l
	jsr (Tails_RecordPos).l
	jsr (Tails_Water).l
	move.b	(Primary_Angle).w,next_tilt(a0)
	move.b	(Secondary_Angle).w,tilt(a0)
	tst.b	(WindTunnel_flag).w
	beq.s	+
	tst.b	anim(a0)
	bne.s	+
	move.b	prev_anim(a0),anim(a0)
+
	jsr (Tails_Animate).l
	tst.b	obj_control(a0)
	bmi.s	+
	bsr.w CPZ1TouchResponse
+
	jmp (LoadTailsDynPLC).l


CPZ1TouchResponse:
    jsr (JmpTo_Touch_Rings).l
    tst.b (Current_Boss_ID).w
    bne.s .boss
    move.w x_pos(a0),d2
	move.w	y_pos(a0),d3
	subi_.w	#8,d2
	moveq	#0,d5
	move.b	y_radius(a0),d5
	subq.b	#3,d5
	sub.w	d5,d3
    if fixBugs
	cmpi.b	#AniIDSonAni_Duck,anim(a0)	; is Sonic ducking?
    else
	; This logic only works for Sonic, not Tails. Also, it only applies
	; to the last frame of his ducking animation. This is a leftover from
	; Sonic 1, where Sonic's ducking animation only had one frame.
	cmpi.b	#$4D,mapping_frame(a0)	; is Sonic ducking?
    endif
	bne.s	.noDuck			; if not, branch
	addi.w	#$C,d3
	moveq	#$A,d5
; loc_3F592:
.noDuck:
    move.w #$10,d4
    add.w d5,d5
    cmpi.w #15,d2
    blo.s .stock
    cmpi.w #65511,d2
    bhi.s .stock
    bra.w Group0
.stock:
    lea (Dynamic_Object_RAM).w,a1
    move.w #111,d6
    jmp (Touch_Loop).l
.boss:
    jmp (Touch_Boss).l

; Examine collision flags four slots at a time. Empty groups have no
; interaction to resolve. Keep the native slot order and exact narrow phase.
CPZ1ContactGroup macro firstSlot,nextGroup
    move.b (Dynamic_Object_RAM+firstSlot*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+(firstSlot+1)*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+(firstSlot+2)*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+(firstSlot+3)*object_size+collision_flags).w,d0
    beq.w nextGroup
    endm

CPZ1ContactSlot macro slot,nextSlot,other,checked
    move.b (Dynamic_Object_RAM+slot*object_size+collision_flags).w,d0
    beq.s nextSlot
    move.w (Dynamic_Object_RAM+slot*object_size+x_pos).w,d1
    sub.w d2,d1
    cmpi.b #$8B,d0
    bne.s other
    ; The common 8-pixel hazard has a fixed horizontal contact bound.
    addq.w #7,d1
    cmpi.w #31,d1
    bhi.s nextSlot
    lea (Dynamic_Object_RAM+slot*object_size).w,a1
    lea (Touch_Sizes+$17).l,a2
    bsr.w CPZ1ContactHeight
    bra.s checked
other:
    ; Keep every candidate in range of any other unsigned width byte.
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.s nextSlot
    lea (Dynamic_Object_RAM+slot*object_size).w,a1
    bsr.w CPZ1ContactBox
checked:
    bcc.s nextSlot
    moveq #111-slot,d6
    jmp (Touch_ChkValue).l
    endm

Group0:
    CPZ1ContactGroup 0,Group1
Test0:
    CPZ1ContactSlot 0,Test1,ContactOther0,ContactChecked0
Test1:
    CPZ1ContactSlot 1,Test2,ContactOther1,ContactChecked1
Test2:
    CPZ1ContactSlot 2,Test3,ContactOther2,ContactChecked2
Test3:
    CPZ1ContactSlot 3,Group1,ContactOther3,ContactChecked3

Group1:
    CPZ1ContactGroup 4,Group2
Test4:
    CPZ1ContactSlot 4,Test5,ContactOther4,ContactChecked4
Test5:
    CPZ1ContactSlot 5,Test6,ContactOther5,ContactChecked5
Test6:
    CPZ1ContactSlot 6,Test7,ContactOther6,ContactChecked6
Test7:
    CPZ1ContactSlot 7,Group2,ContactOther7,ContactChecked7

Group2:
    CPZ1ContactGroup 8,Group3
Test8:
    CPZ1ContactSlot 8,Test9,ContactOther8,ContactChecked8
Test9:
    CPZ1ContactSlot 9,Test10,ContactOther9,ContactChecked9
Test10:
    CPZ1ContactSlot 10,Test11,ContactOther10,ContactChecked10
Test11:
    CPZ1ContactSlot 11,Group3,ContactOther11,ContactChecked11

Group3:
    CPZ1ContactGroup 12,Group4
Test12:
    CPZ1ContactSlot 12,Test13,ContactOther12,ContactChecked12
Test13:
    CPZ1ContactSlot 13,Test14,ContactOther13,ContactChecked13
Test14:
    CPZ1ContactSlot 14,Test15,ContactOther14,ContactChecked14
Test15:
    CPZ1ContactSlot 15,Group4,ContactOther15,ContactChecked15

Group4:
    CPZ1ContactGroup 16,Group5
Test16:
    CPZ1ContactSlot 16,Test17,ContactOther16,ContactChecked16
Test17:
    CPZ1ContactSlot 17,Test18,ContactOther17,ContactChecked17
Test18:
    CPZ1ContactSlot 18,Test19,ContactOther18,ContactChecked18
Test19:
    CPZ1ContactSlot 19,Group5,ContactOther19,ContactChecked19

Group5:
    CPZ1ContactGroup 20,Group6
Test20:
    CPZ1ContactSlot 20,Test21,ContactOther20,ContactChecked20
Test21:
    CPZ1ContactSlot 21,Test22,ContactOther21,ContactChecked21
Test22:
    CPZ1ContactSlot 22,Test23,ContactOther22,ContactChecked22
Test23:
    CPZ1ContactSlot 23,Group6,ContactOther23,ContactChecked23

Group6:
    CPZ1ContactGroup 24,Group7
Test24:
    CPZ1ContactSlot 24,Test25,ContactOther24,ContactChecked24
Test25:
    CPZ1ContactSlot 25,Test26,ContactOther25,ContactChecked25
Test26:
    CPZ1ContactSlot 26,Test27,ContactOther26,ContactChecked26
Test27:
    CPZ1ContactSlot 27,Group7,ContactOther27,ContactChecked27

Group7:
    CPZ1ContactGroup 28,Group8
Test28:
    CPZ1ContactSlot 28,Test29,ContactOther28,ContactChecked28
Test29:
    CPZ1ContactSlot 29,Test30,ContactOther29,ContactChecked29
Test30:
    CPZ1ContactSlot 30,Test31,ContactOther30,ContactChecked30
Test31:
    CPZ1ContactSlot 31,Group8,ContactOther31,ContactChecked31

Group8:
    CPZ1ContactGroup 32,Group9
Test32:
    CPZ1ContactSlot 32,Test33,ContactOther32,ContactChecked32
Test33:
    CPZ1ContactSlot 33,Test34,ContactOther33,ContactChecked33
Test34:
    CPZ1ContactSlot 34,Test35,ContactOther34,ContactChecked34
Test35:
    CPZ1ContactSlot 35,Group9,ContactOther35,ContactChecked35

Group9:
    CPZ1ContactGroup 36,Group10
Test36:
    CPZ1ContactSlot 36,Test37,ContactOther36,ContactChecked36
Test37:
    CPZ1ContactSlot 37,Test38,ContactOther37,ContactChecked37
Test38:
    CPZ1ContactSlot 38,Test39,ContactOther38,ContactChecked38
Test39:
    CPZ1ContactSlot 39,Group10,ContactOther39,ContactChecked39

Group10:
    CPZ1ContactGroup 40,Group11
Test40:
    CPZ1ContactSlot 40,Test41,ContactOther40,ContactChecked40
Test41:
    CPZ1ContactSlot 41,Test42,ContactOther41,ContactChecked41
Test42:
    CPZ1ContactSlot 42,Test43,ContactOther42,ContactChecked42
Test43:
    CPZ1ContactSlot 43,Group11,ContactOther43,ContactChecked43

Group11:
    CPZ1ContactGroup 44,Group12
Test44:
    CPZ1ContactSlot 44,Test45,ContactOther44,ContactChecked44
Test45:
    CPZ1ContactSlot 45,Test46,ContactOther45,ContactChecked45
Test46:
    CPZ1ContactSlot 46,Test47,ContactOther46,ContactChecked46
Test47:
    CPZ1ContactSlot 47,Group12,ContactOther47,ContactChecked47

Group12:
    CPZ1ContactGroup 48,Group13
Test48:
    CPZ1ContactSlot 48,Test49,ContactOther48,ContactChecked48
Test49:
    CPZ1ContactSlot 49,Test50,ContactOther49,ContactChecked49
Test50:
    CPZ1ContactSlot 50,Test51,ContactOther50,ContactChecked50
Test51:
    CPZ1ContactSlot 51,Group13,ContactOther51,ContactChecked51

Group13:
    CPZ1ContactGroup 52,Group14
Test52:
    CPZ1ContactSlot 52,Test53,ContactOther52,ContactChecked52
Test53:
    CPZ1ContactSlot 53,Test54,ContactOther53,ContactChecked53
Test54:
    CPZ1ContactSlot 54,Test55,ContactOther54,ContactChecked54
Test55:
    CPZ1ContactSlot 55,Group14,ContactOther55,ContactChecked55

Group14:
    CPZ1ContactGroup 56,Group15
Test56:
    CPZ1ContactSlot 56,Test57,ContactOther56,ContactChecked56
Test57:
    CPZ1ContactSlot 57,Test58,ContactOther57,ContactChecked57
Test58:
    CPZ1ContactSlot 58,Test59,ContactOther58,ContactChecked58
Test59:
    CPZ1ContactSlot 59,Group15,ContactOther59,ContactChecked59

Group15:
    CPZ1ContactGroup 60,Group16
Test60:
    CPZ1ContactSlot 60,Test61,ContactOther60,ContactChecked60
Test61:
    CPZ1ContactSlot 61,Test62,ContactOther61,ContactChecked61
Test62:
    CPZ1ContactSlot 62,Test63,ContactOther62,ContactChecked62
Test63:
    CPZ1ContactSlot 63,Group16,ContactOther63,ContactChecked63

Group16:
    CPZ1ContactGroup 64,Group17
Test64:
    CPZ1ContactSlot 64,Test65,ContactOther64,ContactChecked64
Test65:
    CPZ1ContactSlot 65,Test66,ContactOther65,ContactChecked65
Test66:
    CPZ1ContactSlot 66,Test67,ContactOther66,ContactChecked66
Test67:
    CPZ1ContactSlot 67,Group17,ContactOther67,ContactChecked67

Group17:
    CPZ1ContactGroup 68,Group18
Test68:
    CPZ1ContactSlot 68,Test69,ContactOther68,ContactChecked68
Test69:
    CPZ1ContactSlot 69,Test70,ContactOther69,ContactChecked69
Test70:
    CPZ1ContactSlot 70,Test71,ContactOther70,ContactChecked70
Test71:
    CPZ1ContactSlot 71,Group18,ContactOther71,ContactChecked71

Group18:
    CPZ1ContactGroup 72,Group19
Test72:
    CPZ1ContactSlot 72,Test73,ContactOther72,ContactChecked72
Test73:
    CPZ1ContactSlot 73,Test74,ContactOther73,ContactChecked73
Test74:
    CPZ1ContactSlot 74,Test75,ContactOther74,ContactChecked74
Test75:
    CPZ1ContactSlot 75,Group19,ContactOther75,ContactChecked75

Group19:
    CPZ1ContactGroup 76,Group20
Test76:
    CPZ1ContactSlot 76,Test77,ContactOther76,ContactChecked76
Test77:
    CPZ1ContactSlot 77,Test78,ContactOther77,ContactChecked77
Test78:
    CPZ1ContactSlot 78,Test79,ContactOther78,ContactChecked78
Test79:
    CPZ1ContactSlot 79,Group20,ContactOther79,ContactChecked79

Group20:
    CPZ1ContactGroup 80,Group21
Test80:
    CPZ1ContactSlot 80,Test81,ContactOther80,ContactChecked80
Test81:
    CPZ1ContactSlot 81,Test82,ContactOther81,ContactChecked81
Test82:
    CPZ1ContactSlot 82,Test83,ContactOther82,ContactChecked82
Test83:
    CPZ1ContactSlot 83,Group21,ContactOther83,ContactChecked83

Group21:
    CPZ1ContactGroup 84,Group22
Test84:
    CPZ1ContactSlot 84,Test85,ContactOther84,ContactChecked84
Test85:
    CPZ1ContactSlot 85,Test86,ContactOther85,ContactChecked85
Test86:
    CPZ1ContactSlot 86,Test87,ContactOther86,ContactChecked86
Test87:
    CPZ1ContactSlot 87,Group22,ContactOther87,ContactChecked87

Group22:
    CPZ1ContactGroup 88,Group23
Test88:
    CPZ1ContactSlot 88,Test89,ContactOther88,ContactChecked88
Test89:
    CPZ1ContactSlot 89,Test90,ContactOther89,ContactChecked89
Test90:
    CPZ1ContactSlot 90,Test91,ContactOther90,ContactChecked90
Test91:
    CPZ1ContactSlot 91,Group23,ContactOther91,ContactChecked91

Group23:
    CPZ1ContactGroup 92,Group24
Test92:
    CPZ1ContactSlot 92,Test93,ContactOther92,ContactChecked92
Test93:
    CPZ1ContactSlot 93,Test94,ContactOther93,ContactChecked93
Test94:
    CPZ1ContactSlot 94,Test95,ContactOther94,ContactChecked94
Test95:
    CPZ1ContactSlot 95,Group24,ContactOther95,ContactChecked95

Group24:
    CPZ1ContactGroup 96,Group25
Test96:
    CPZ1ContactSlot 96,Test97,ContactOther96,ContactChecked96
Test97:
    CPZ1ContactSlot 97,Test98,ContactOther97,ContactChecked97
Test98:
    CPZ1ContactSlot 98,Test99,ContactOther98,ContactChecked98
Test99:
    CPZ1ContactSlot 99,Group25,ContactOther99,ContactChecked99

Group25:
    CPZ1ContactGroup 100,Group26
Test100:
    CPZ1ContactSlot 100,Test101,ContactOther100,ContactChecked100
Test101:
    CPZ1ContactSlot 101,Test102,ContactOther101,ContactChecked101
Test102:
    CPZ1ContactSlot 102,Test103,ContactOther102,ContactChecked102
Test103:
    CPZ1ContactSlot 103,Group26,ContactOther103,ContactChecked103

Group26:
    CPZ1ContactGroup 104,Group27
Test104:
    CPZ1ContactSlot 104,Test105,ContactOther104,ContactChecked104
Test105:
    CPZ1ContactSlot 105,Test106,ContactOther105,ContactChecked105
Test106:
    CPZ1ContactSlot 106,Test107,ContactOther106,ContactChecked106
Test107:
    CPZ1ContactSlot 107,Group27,ContactOther107,ContactChecked107

Group27:
    CPZ1ContactGroup 108,NoHit
Test108:
    CPZ1ContactSlot 108,Test109,ContactOther108,ContactChecked108
Test109:
    CPZ1ContactSlot 109,Test110,ContactOther109,ContactChecked109
Test110:
    CPZ1ContactSlot 110,Test111,ContactOther110,ContactChecked110
Test111:
    CPZ1ContactSlot 111,NoHit,ContactOther111,ContactChecked111

NoHit:
    moveq #0,d0
    rts

; Equivalent CPZ shape test. On a miss, continue at the next slot in the
; same group. The native handler still resolves every actual collision.
CPZ1ContactBox:
    andi.w #$3F,d0
    add.w d0,d0
    lea (Touch_Sizes).l,a2
    adda.w d0,a2
    moveq #0,d1
    move.b (a2)+,d1
    move.w x_pos(a1),d0
    sub.w d1,d0
    sub.w d2,d0
    bcc.s .right
    add.w d1,d1
    add.w d1,d0
    bcc.s CPZ1ContactMiss
    bra.s CPZ1ContactHeight
.right:
    cmp.w d4,d0
    bhi.s CPZ1ContactMiss
CPZ1ContactHeight:
    moveq #0,d1
    move.b (a2)+,d1
    move.w y_pos(a1),d0
    sub.w d1,d0
    sub.w d3,d0
    bcc.s .bottom
    add.w d1,d1
    add.w d1,d0
    rts
.bottom:
    cmp.w d5,d0
    bhi.s CPZ1ContactMiss
    ori #1,ccr
    rts
CPZ1ContactMiss:
    andi #$FE,ccr
    rts

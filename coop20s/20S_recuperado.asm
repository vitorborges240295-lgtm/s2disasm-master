; 20R -> 20S: recovered from the exact ROM, fixed offsets.
; Assembled by s2.asm, not an IPS patch. Original source unavailable for recovered words.

	!org $019BE8
	dc.w $8400 ; $019BE8

	!org $019C02
	dc.w $4EF9,$003D,$8600 ; $019C02

	!org $01D528
	dc.w $4EF9,$003D,$8800 ; $01D528

	!org $01D580
	dc.w $4EF9,$003D,$8880 ; $01D580

	!org $01D630
	dc.w $4EF9,$003D,$8900 ; $01D630

	!org $01DA42
	dc.w $4EF9,$003D,$8980 ; $01DA42

	!org $01DA9A
	dc.w $4EF9,$003D,$8A00 ; $01DA9A

	!org $01DAF2
	dc.w $4EF9,$003D,$8A80 ; $01DAF2

	!org $3C5D5C
	dc.w $6006,$4E71,$4E71,$4E71 ; $3C5D5C

	!org $3D6016
	dc.w $6006,$4E71,$4E71,$4E71 ; $3D6016

	!org $3D6098
	dc.w $6006,$4E71,$4E71,$4E71 ; $3D6098

	!org $3D60C4
	dc.w $6006,$4E71,$4E71,$4E71 ; $3D60C4

; Routine at $3D8400
	!org $3D8400
Coop20S_3D8400:
	tst.b 1(a0)
	bmi.w Coop20S_3D8400_normal
	tst.w (Two_player_mode).w
	beq.w Coop20S_3D8400_normal
	move.b 1(a0),d0
	andi.b #$4C,d0
	beq.w Coop20S_3D8400_normal
	cmpi.b #$40,d0
	bcc.w Coop20S_3D8400_normal
	cmpi.b #$0C,(Game_Mode).w
	bne.w Coop20S_3D8400_normal
	cmpa.w #$B400,a0
	bcs.w Coop20S_3D8400_normal
	cmpa.w #$D000,a0
	bcc.w Coop20S_3D8400_normal
	move.w (Debug_placement_mode).w,d0
	or.b ($FFFFF7AA).w,d0
	or.b ($FFFFFF60).w,d0
	or.b ($FFFFF623).w,d0
	or.b ($FFFFF72C).w,d0
	tst.w d0
	bne.w Coop20S_3D8400_normal
	btst #4,1(a0)
	bne.w Coop20S_3D8400_explicit
	move.w y_pos(a0),d0
	sub.w (Camera_Y_pos).w,d0
	addi.w #64,d0
	andi.w #$7FF,d0
	cmpi.w #352,d0
	bcc.w Coop20S_3D8400_approx_cam2
	clr.w d0
	move.b width_pixels(a0),d0
	addi.w #32,d0
	movea.w d0,a1
	move.w x_pos(a0),d0
	sub.w (Camera_X_pos).w,d0
	add.w a1,d0
	adda.w a1,a1
	lea 320(a1),a1
	cmpa.w d0,a1
	bhi.w Coop20S_3D8400_normal
Coop20S_3D8400_approx_cam2:
	move.w y_pos(a0),d0
	sub.w (Camera_Y_pos_P2).w,d0
	addi.w #64,d0
	andi.w #$7FF,d0
	cmpi.w #352,d0
	bcc.w Coop20S_3D8400_reject
	clr.w d0
	move.b width_pixels(a0),d0
	addi.w #32,d0
	movea.w d0,a1
	move.w x_pos(a0),d0
	sub.w (Camera_X_pos_P2).w,d0
	add.w a1,d0
	adda.w a1,a1
	lea 320(a1),a1
	cmpa.w d0,a1
	bhi.w Coop20S_3D8400_normal
	bra.w Coop20S_3D8400_reject
Coop20S_3D8400_explicit:
	clr.w d0
	move.b y_radius(a0),d0
	addi.w #32,d0
	movea.w d0,a1
	move.w y_pos(a0),d0
	sub.w (Camera_Y_pos).w,d0
	add.w a1,d0
	andi.w #$7FF,d0
	adda.w a1,a1
	lea 224(a1),a1
	cmpa.w d0,a1
	bls.w Coop20S_3D8400_explicit_cam2
	clr.w d0
	move.b width_pixels(a0),d0
	addi.w #32,d0
	movea.w d0,a1
	move.w x_pos(a0),d0
	sub.w (Camera_X_pos).w,d0
	add.w a1,d0
	adda.w a1,a1
	lea 320(a1),a1
	cmpa.w d0,a1
	bhi.w Coop20S_3D8400_normal
Coop20S_3D8400_explicit_cam2:
	clr.w d0
	move.b y_radius(a0),d0
	addi.w #32,d0
	movea.w d0,a1
	move.w y_pos(a0),d0
	sub.w (Camera_Y_pos_P2).w,d0
	add.w a1,d0
	andi.w #$7FF,d0
	adda.w a1,a1
	lea 224(a1),a1
	cmpa.w d0,a1
	bls.w Coop20S_3D8400_reject
	clr.w d0
	move.b width_pixels(a0),d0
	addi.w #32,d0
	movea.w d0,a1
	move.w x_pos(a0),d0
	sub.w (Camera_X_pos_P2).w,d0
	add.w a1,d0
	adda.w a1,a1
	lea 320(a1),a1
	cmpa.w d0,a1
	bhi.w Coop20S_3D8400_normal
Coop20S_3D8400_reject:
	move.w priority(a0),d0
	lsr.w #1,d0
	andi.w #$380,d0
	movea.w d0,a1
	lea Object_Display_Lists(a1),a1
	cmpi.w #$7E,(a1)
	rts
Coop20S_3D8400_normal:
	move.w priority(a0),d0
	lsr.w #1,d0
	andi.w #$380,d0
	movea.w d0,a1
	lea Object_Display_Lists(a1),a1
	cmpi.w #$7E,(a1)
	bhs.s Coop20S_3D8400_return
	addq.w #2,(a1)
	adda.w (a1),a1
	move.w a0,(a1)
Coop20S_3D8400_return:
	rts
; DisplaySprite2 global 2P, ROM $3D8600

; Routine at $3D8600
	!org $3D8600
Coop20S_3D8600:
	tst.b 1(a1)
	bmi.w Coop20S_3D8600_normal
	tst.w (Two_player_mode).w
	beq.w Coop20S_3D8600_normal
	move.b 1(a1),d0
	andi.b #$4C,d0
	beq.w Coop20S_3D8600_normal
	cmpi.b #$40,d0
	bcc.w Coop20S_3D8600_normal
	cmpi.b #$0C,(Game_Mode).w
	bne.w Coop20S_3D8600_normal
	cmpa.w #$B400,a1
	bcs.w Coop20S_3D8600_normal
	cmpa.w #$D000,a1
	bcc.w Coop20S_3D8600_normal
	move.w (Debug_placement_mode).w,d0
	or.b ($FFFFF7AA).w,d0
	or.b ($FFFFFF60).w,d0
	or.b ($FFFFF623).w,d0
	or.b ($FFFFF72C).w,d0
	tst.w d0
	bne.w Coop20S_3D8600_normal
	btst #4,1(a1)
	bne.w Coop20S_3D8600_explicit
	move.w y_pos(a1),d0
	sub.w (Camera_Y_pos).w,d0
	addi.w #64,d0
	andi.w #$7FF,d0
	cmpi.w #352,d0
	bcc.w Coop20S_3D8600_approx_cam2
	clr.w d0
	move.b width_pixels(a1),d0
	addi.w #32,d0
	movea.w d0,a2
	move.w x_pos(a1),d0
	sub.w (Camera_X_pos).w,d0
	add.w a2,d0
	adda.w a2,a2
	lea 320(a2),a2
	cmpa.w d0,a2
	bhi.w Coop20S_3D8600_normal
Coop20S_3D8600_approx_cam2:
	move.w y_pos(a1),d0
	sub.w (Camera_Y_pos_P2).w,d0
	addi.w #64,d0
	andi.w #$7FF,d0
	cmpi.w #352,d0
	bcc.w Coop20S_3D8600_reject
	clr.w d0
	move.b width_pixels(a1),d0
	addi.w #32,d0
	movea.w d0,a2
	move.w x_pos(a1),d0
	sub.w (Camera_X_pos_P2).w,d0
	add.w a2,d0
	adda.w a2,a2
	lea 320(a2),a2
	cmpa.w d0,a2
	bhi.w Coop20S_3D8600_normal
	bra.w Coop20S_3D8600_reject
Coop20S_3D8600_explicit:
	clr.w d0
	move.b y_radius(a1),d0
	addi.w #32,d0
	movea.w d0,a2
	move.w y_pos(a1),d0
	sub.w (Camera_Y_pos).w,d0
	add.w a2,d0
	andi.w #$7FF,d0
	adda.w a2,a2
	lea 224(a2),a2
	cmpa.w d0,a2
	bls.w Coop20S_3D8600_explicit_cam2
	clr.w d0
	move.b width_pixels(a1),d0
	addi.w #32,d0
	movea.w d0,a2
	move.w x_pos(a1),d0
	sub.w (Camera_X_pos).w,d0
	add.w a2,d0
	adda.w a2,a2
	lea 320(a2),a2
	cmpa.w d0,a2
	bhi.w Coop20S_3D8600_normal
Coop20S_3D8600_explicit_cam2:
	clr.w d0
	move.b y_radius(a1),d0
	addi.w #32,d0
	movea.w d0,a2
	move.w y_pos(a1),d0
	sub.w (Camera_Y_pos_P2).w,d0
	add.w a2,d0
	andi.w #$7FF,d0
	adda.w a2,a2
	lea 224(a2),a2
	cmpa.w d0,a2
	bls.w Coop20S_3D8600_reject
	clr.w d0
	move.b width_pixels(a1),d0
	addi.w #32,d0
	movea.w d0,a2
	move.w x_pos(a1),d0
	sub.w (Camera_X_pos_P2).w,d0
	add.w a2,d0
	adda.w a2,a2
	lea 320(a2),a2
	cmpa.w d0,a2
	bhi.w Coop20S_3D8600_normal
Coop20S_3D8600_reject:
	move.w priority(a1),d0
	lsr.w #1,d0
	andi.w #$380,d0
	movea.w d0,a2
	lea Object_Display_Lists(a2),a2
	cmpi.w #$7E,(a2)
	rts
Coop20S_3D8600_normal:
	move.w priority(a1),d0
	lsr.w #1,d0
	andi.w #$380,d0
	movea.w d0,a2
	lea Object_Display_Lists(a2),a2
	cmpi.w #$7E,(a2)
	bhs.s Coop20S_3D8600_return
	addq.w #2,(a2)
	adda.w (a2),a2
	move.w a1,(a2)
Coop20S_3D8600_return:
	rts
; SolidObject_Always P1 fast rejection 2P, ROM $3D8800

; Routine at $3D8800
	!org $3D8800
Coop20S_3D8800:
	lea (MainCharacter).w,a1
	moveq #3,d6
	tst.w (Two_player_mode).w
	beq.s Coop20S_3D8800_full
	move.b status(a0),d6
	andi.b #$28,d6
	bne.s Coop20S_3D8800_full
	move.w x_pos(a1),d0
	sub.w x_pos(a0),d0
	add.w d1,d0
	bmi.s Coop20S_3D8800_skip
	move.w d1,d6
	add.w d6,d6
	cmp.w d6,d0
	bhi.s Coop20S_3D8800_skip
Coop20S_3D8800_full:
	moveq #3,d6
	jmp $01D52E.l
Coop20S_3D8800_skip:
	moveq #3,d6
	jmp $01D538.l
; SlopedSolid P1 fast rejection 2P, ROM $3D8880

; Routine at $3D8880
	!org $3D8880
Coop20S_3D8880:
	lea (MainCharacter).w,a1
	moveq #3,d6
	tst.w (Two_player_mode).w
	beq.s Coop20S_3D8880_full
	move.b status(a0),d6
	andi.b #$28,d6
	bne.s Coop20S_3D8880_full
	move.w x_pos(a1),d0
	sub.w x_pos(a0),d0
	add.w d1,d0
	bmi.s Coop20S_3D8880_skip
	move.w d1,d6
	add.w d6,d6
	cmp.w d6,d0
	bhi.s Coop20S_3D8880_skip
Coop20S_3D8880_full:
	moveq #3,d6
	jmp $01D586.l
Coop20S_3D8880_skip:
	moveq #3,d6
	jmp $01D590.l
; SolidObject45 P1 fast rejection 2P, ROM $3D8900

; Routine at $3D8900
	!org $3D8900
Coop20S_3D8900:
	lea (MainCharacter).w,a1
	moveq #3,d6
	tst.w (Two_player_mode).w
	beq.s Coop20S_3D8900_full
	move.b status(a0),d6
	andi.b #$28,d6
	bne.s Coop20S_3D8900_full
	move.w x_pos(a1),d0
	sub.w x_pos(a0),d0
	add.w d1,d0
	bmi.s Coop20S_3D8900_skip
	move.w d1,d6
	add.w d6,d6
	cmp.w d6,d0
	bhi.s Coop20S_3D8900_skip
Coop20S_3D8900_full:
	moveq #3,d6
	jmp $01D636.l
Coop20S_3D8900_skip:
	moveq #3,d6
	jmp $01D640.l
; SlopedPlatform P1 fast rejection 2P, ROM $3D8980

; Routine at $3D8980
	!org $3D8980
Coop20S_3D8980:
	lea (MainCharacter).w,a1
	moveq #3,d6
	tst.w (Two_player_mode).w
	beq.s Coop20S_3D8980_full
	btst #3,status(a0)
	bne.s Coop20S_3D8980_full
	tst.w y_vel(a1)
	bmi.s Coop20S_3D8980_skip
	move.w x_pos(a1),d0
	sub.w x_pos(a0),d0
	add.w d1,d0
	bmi.s Coop20S_3D8980_skip
	move.w d1,d6
	add.w d6,d6
	cmp.w d6,d0
	bcc.s Coop20S_3D8980_skip
Coop20S_3D8980_full:
	moveq #3,d6
	jmp $01DA48.l
Coop20S_3D8980_skip:
	moveq #3,d6
	jmp $01DA52.l
; PlatformObject2 P1 fast rejection 2P, ROM $3D8A00

; Routine at $3D8A00
	!org $3D8A00
Coop20S_3D8A00:
	lea (MainCharacter).w,a1
	moveq #3,d6
	tst.w (Two_player_mode).w
	beq.s Coop20S_3D8A00_full
	btst #3,status(a0)
	bne.s Coop20S_3D8A00_full
	tst.w y_vel(a1)
	bmi.s Coop20S_3D8A00_skip
	move.w x_pos(a1),d0
	sub.w x_pos(a0),d0
	add.w d1,d0
	bmi.s Coop20S_3D8A00_skip
	move.w d1,d6
	add.w d6,d6
	cmp.w d6,d0
	bcc.s Coop20S_3D8A00_skip
Coop20S_3D8A00_full:
	moveq #3,d6
	jmp $01DAA0.l
Coop20S_3D8A00_skip:
	moveq #3,d6
	jmp $01DAAA.l
; PlatformObjectD5 P1 fast rejection 2P, ROM $3D8A80

; Routine at $3D8A80
	!org $3D8A80
Coop20S_3D8A80:
	lea (MainCharacter).w,a1
	moveq #3,d6
	tst.w (Two_player_mode).w
	beq.s Coop20S_3D8A80_full
	btst #3,status(a0)
	bne.s Coop20S_3D8A80_full
	btst #3,status(a1)
	bne.s Coop20S_3D8A80_skip
	tst.w y_vel(a1)
	bmi.s Coop20S_3D8A80_skip
	move.w x_pos(a1),d0
	sub.w x_pos(a0),d0
	add.w d1,d0
	bmi.s Coop20S_3D8A80_skip
	move.w d1,d6
	add.w d6,d6
	cmp.w d6,d0
	bcc.s Coop20S_3D8A80_skip
Coop20S_3D8A80_full:
	moveq #3,d6
	jmp $01DAF8.l
Coop20S_3D8A80_skip:
	moveq #3,d6
	jmp $01DB02.l

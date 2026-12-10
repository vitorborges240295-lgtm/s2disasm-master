    !org $3FB000
CPZ2PairTopStart equ TempArray_LayerDef+$06
CPZ2PairTopCounts equ TempArray_LayerDef+$08
CPZ2PairDisabled equ TempArray_LayerDef+$0A
CPZ2WaterWorldStart equ TempArray_LayerDef+$0C
CPZ2WaterWorldCount equ TempArray_LayerDef+$0E
CPZ2WaterBulkLimitX equ 48
CPZ2WaterBulkLimitY equ 24

; Retain native per-viewport water surfaces and interlace boss mappings.
CPZ2BuildP1:
    lea (Object_Display_Lists).w,a4
    moveq #total_object_display_lists-1,d7
    tst.b (Level_started_flag).w
    beq.w CPZ2BuildP1_Stock
    move.w a2,(CPZ2PairTopStart).w
    move.b d5,(CPZ2PairTopCounts).w
    lea (Camera_X_pos).w,a6
.priority:
    move.w (a4),d6
    beq.w CPZ2BuildP1_NextPriority
    lea 2(a4),a5
    lsr.w #1,d6
    subq.w #1,d6
.object:
    movea.w (a5)+,a0
    cmpa.w #CPZ2P_WaterSurface1,a0
    beq.w CPZ2BuildP1_NextObject
    cmpa.w #CPZ2P_WaterSurface2,a0
    beq.w CPZ2BuildP1_NextObject
    tst.b id(a0)
    beq.w CPZ2BuildP1_NextObject
    moveq #0,d4
    move.b render_flags(a0),d4
    bclr #render_flags.on_screen,render_flags(a0)
    btst #render_flags.multi_sprite,d4
    bne.w CPZ2BuildP1_MultiDraw
    move.b d4,d1
    andi.b #1<<render_flags.level_fg|1<<render_flags.level_bg,d1
    beq.s .fixedPosition
    moveq #0,d0
    move.b width_pixels(a0),d0
    move.w x_pos(a0),d3
    sub.w (a6),d3
    move.w d3,d1
    add.w d0,d1
    bmi.w CPZ2BuildP1_NextObject
    move.w d3,d1
    sub.w d0,d1
    cmpi.w #screen_width,d1
    bge.w CPZ2BuildP1_NextObject
    addi.w #spriteScreenPositionX(0),d3
    move.w y_pos(a0),d2
    sub.w 4(a6),d2
    btst #render_flags.explicit_height,d4
    beq.s .approximateY
    moveq #0,d0
    move.b y_radius(a0),d0
    move.w d2,d1
    add.w d0,d1
    bmi.w CPZ2BuildP1_NextObject
    move.w d2,d1
    sub.w d0,d1
    cmpi.w #screen_height,d1
    bge.w CPZ2BuildP1_NextObject
    addi.w #spriteScreenPositionY2P(0),d2
    bra.s .mapping
.approximateY:
    addi.w #32,d2
    cmpi.w #screen_height+64,d2
    bhs.w CPZ2BuildP1_NextObject
    addi.w #spriteScreenPositionY2P(0)-32,d2
    bra.s .mapping
.fixedPosition:
    move.w y_pixel(a0),d2
    move.w x_pixel(a0),d3
    addi.w #spriteScreenPositionY2P(0)-spriteScreenPositionY(0),d2
.mapping:
    cmpi.b #ObjID_CPZBoss,id(a0)
    bne.s .readMapping
    jsr (CoopCPZ2BossMap16JA).l
.readMapping:
    movea.l mappings(a0),a1
    moveq #0,d1
    btst #render_flags.static_mappings,d4
    bne.s .draw
    move.b mapping_frame(a0),d1
    cmpi.b #ObjID_TailsSS,id(a0)
    bls.s .special
    cmpi.b #ObjID_BossExplosion,id(a0)
    beq.s .special
    ; CPZ2 uses the cooperative signpost face and the stock SAT page flags.
    cmpi.b #ObjID_Signpost,id(a0)
    bne.s .checkMonitor
    cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
    beq.s .special
.checkMonitor:
    cmpi.b #ObjID_Monitor,id(a0)
    bne.s .ordinary
    cmpi.b #1,subtype(a0)
    beq.s .life
    cmpi.b #2,subtype(a0)
    bne.s .ordinary
.life:
    cmpi.b #2,d1
    beq.s .setLife
    cmpi.b #3,d1
    bne.s .ordinary
.setLife:
    moveq #2,d1
.ordinary:
    add.w d1,d1
    adda.w (a1,d1.w),a1
    bra.s .pieces
.special:
    cmpi.b #ObjID_WaterSurface,id(a0)
    bne.s .nativeSpecial
    bsr.w CPZ2TryWaterSurface
    bcs.s .mark
.nativeSpecial:
    jsr (CoopSignRenderP1_19F).l
.pieces:
    move.w (a1)+,d1
    subq.w #1,d1
    bmi.s .mark
.draw:
    move.b d4,d0
    andi.b #3,d0
    bne.s .flip
    movea.w art_tile(a0),a3
    bsr.w CPZ2DrawSpriteNoFlip
    bra.s .mark
.flip:
    jsr (DrawSprite_2P).l
.mark:
    bset #render_flags.on_screen,render_flags(a0)
CPZ2BuildP1_NextObject:
    dbf d6,CPZ2BuildP1.object
CPZ2BuildP1_NextPriority:
    tst.b (CPZ2PriorityGate).w
    beq.s .endSaved
    lea (CPZ2PriorityEnds).w,a3
    move.w d7,d0
    add.w d0,d0
    move.w a2,(a3,d0.w)
.endSaved:
    cmpi.w #total_object_display_lists-1,d7
    bne.s .continue
    move.w a2,(CPZ2WaterWorldStart).w
    move.b d5,(CPZ2WaterWorldCount).w
.continue:
    lea object_display_list_size(a4),a4
    dbf d7,CPZ2BuildP1.priority
    move.b d5,(CPZ2PairTopCounts+1).w
    moveq #-1,d7
    jmp (CPZ2EarlyTopReady).l
CPZ2BuildP1_Stock:
    jmp (BuildSprites_P1_LevelLoop).l

CPZ2BuildP1_MultiDraw:
    cmpi.b #ObjID_Bridge,id(a0)
    beq.w CPZ2BuildP1_Bridge

	movem.l	a4-a6,-(sp)
	movea.l	a6,a4
	movea.w	art_tile(a0),a3
	movea.l	mappings(a0),a5
	moveq	#0,d0
	move.b	mainspr_width(a0),d0
	move.w	x_pos(a0),d3
	sub.w	(a4),d3
	move.w	d3,d1
	add.w	d0,d1
	bmi.w	CPZ2BuildP1_MultiDraw_NextObj
	move.w	d3,d1
	sub.w	d0,d1
	cmpi.w	#screen_width,d1
	bge.w	CPZ2BuildP1_MultiDraw_NextObj
	addi.w	#spriteScreenPositionX(0),d3
	btst	#4,d4
	beq.s	+
	moveq	#0,d0
	move.b	mainspr_height(a0),d0
	move.w	y_pos(a0),d2
	sub.w	4(a4),d2
	move.w	d2,d1
	add.w	d0,d1
	bmi.w	CPZ2BuildP1_MultiDraw_NextObj
	move.w	d2,d1
	sub.w	d0,d1
	cmpi.w	#screen_height,d1
	bge.w	CPZ2BuildP1_MultiDraw_NextObj
	addi.w	#spriteScreenPositionY2P(0),d2
	bra.s	++
+
	move.w	y_pos(a0),d2
	sub.w	4(a4),d2
	addi.w	#spriteScreenPositionY(0),d2
	cmpi.w	#spriteScreenPositionY(0-32),d2
	blo.s	CPZ2BuildP1_MultiDraw_NextObj
	cmpi.w	#spriteScreenPositionY(screen_height+32),d2
	bhs.s	CPZ2BuildP1_MultiDraw_NextObj
	addi.w	#spriteScreenPositionY2P(0)-spriteScreenPositionY(0),d2 ; Rebase from 1p to 2p coordinate space
+
	moveq	#0,d1
	move.b	mainspr_mapframe(a0),d1
	beq.s	+
	add.w	d1,d1
	movea.l	a5,a1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1
	subq.w	#1,d1
	bmi.s	+
	move.w	d4,-(sp)
	jsr	(ChkDrawSprite_2P).l
	move.w	(sp)+,d4
+
	ori.b	#1<<render_flags.on_screen,render_flags(a0)
	lea	subspr_data(a0),a6
	moveq	#0,d0
	move.b	mainspr_childsprites(a0),d0
	subq.w	#1,d0
	bcs.s	CPZ2BuildP1_MultiDraw_NextObj

-	swap	d0
	move.w	(a6)+,d3
	sub.w	(a4),d3
	addi.w	#spriteScreenPositionX(0),d3
	move.w	(a6)+,d2
	sub.w	4(a4),d2
	addi.w	#spriteScreenPositionY2P(0),d2
	addq.w	#1,a6
	moveq	#0,d1
	move.b	(a6)+,d1
	add.w	d1,d1
	movea.l	a5,a1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1
	subq.w	#1,d1
	bmi.s	+
	move.w	d4,-(sp)
	jsr	(ChkDrawSprite_2P).l
	move.w	(sp)+,d4
+
	swap	d0
	dbf	d0,-
; loc_16C7E:
CPZ2BuildP1_MultiDraw_NextObj:
	movem.l	(sp)+,a4-a6
	bra.w	CPZ2BuildP1_NextObject
; EHZ bridge children have a fixed, single-piece, 16x16 log mapping.
; Keep object culling and on-screen state, but bypass per-child mapping.
CPZ2BuildP1_Bridge:
    move.w x_pos(a0),d3
    sub.w (a6),d3
    addi.w #64,d3
    cmpi.w #screen_width+128,d3
    bhs.w CPZ2BuildP1_NextObject
    move.w y_pos(a0),d2
    sub.w 4(a6),d2
    addi.w #32,d2
    cmpi.w #screen_height+64,d2
    bhs.w CPZ2BuildP1_NextObject
    bset #render_flags.on_screen,render_flags(a0)
    moveq #0,d1
    move.b mainspr_childsprites(a0),d1
    beq.w CPZ2BuildP1_NextObject
    moveq #80,d0
    sub.b d5,d0
    bls.w CPZ2BuildP1_NextObject
    cmp.w d0,d1
    bls.s .count
    move.w d0,d1
.count:
    subq.w #1,d1
    move.w #spriteScreenPositionY2P(0)-8,d4
    sub.w 4(a6),d4
    move.w #spriteScreenPositionX(-8),d3
    sub.w (a6),d3
    move.w art_tile(a0),d2
    addq.w #2,d2
    lea subspr_data(a0),a3
.log:
    move.w (a3)+,d0
    add.w d3,d0
    andi.w #$1FF,d0
    bne.s .x
    moveq #1,d0
.x:
    move.w d0,6(a2)
    move.w (a3)+,d0
    add.w d4,d0
    move.w d0,(a2)+
    move.b #4,(a2)+
    addq.b #1,d5
    move.b d5,(a2)+
    move.w d2,(a2)+
    addq.w #2,a2
    addq.w #2,a3
    dbf d1,.log
    bra.w CPZ2BuildP1_NextObject


CPZ2BuildP2:
    lea (Object_Display_Lists).w,a4
    moveq #total_object_display_lists-1,d7
    tst.b (Level_started_flag).w
    beq.w CPZ2BuildP2_Stock
    bsr.w CPZ2TryBossPair
    bcs.w CPZ2FinishBossPair
    lea (Camera_X_pos_P2).w,a6
.priority:
    move.w (a4),d6
    beq.w CPZ2BuildP2_NextPriority
    jsr (CPZ2TryWorldPriority).l
    bcs.w CPZ2BuildP2_PriorityShared
    lea 2(a4),a5
    lsr.w #1,d6
    subq.w #1,d6
.object:
    movea.w (a5)+,a0
    cmpa.w #WaterSurface1,a0
    beq.w CPZ2BuildP2_NextObject
    cmpa.w #WaterSurface2,a0
    beq.w CPZ2BuildP2_NextObject
    tst.b id(a0)
    beq.w CPZ2BuildP2_NextObject
    moveq #0,d4
    move.b render_flags(a0),d4
    btst #render_flags.multi_sprite,d4
    bne.w CPZ2BuildP2_MultiDraw
    move.b d4,d1
    andi.b #1<<render_flags.level_fg|1<<render_flags.level_bg,d1
    beq.s .fixedPosition
    moveq #0,d0
    move.b width_pixels(a0),d0
    move.w x_pos(a0),d3
    sub.w (a6),d3
    move.w d3,d1
    add.w d0,d1
    bmi.w CPZ2BuildP2_NextObject
    move.w d3,d1
    sub.w d0,d1
    cmpi.w #screen_width,d1
    bge.w CPZ2BuildP2_NextObject
    addi.w #spriteScreenPositionX(0),d3
    move.w y_pos(a0),d2
    sub.w 4(a6),d2
    btst #render_flags.explicit_height,d4
    beq.s .approximateY
    moveq #0,d0
    move.b y_radius(a0),d0
    move.w d2,d1
    add.w d0,d1
    bmi.w CPZ2BuildP2_NextObject
    move.w d2,d1
    sub.w d0,d1
    cmpi.w #screen_height,d1
    bge.w CPZ2BuildP2_NextObject
    addi.w #spriteScreenPositionY2P(screen_height),d2
    bra.s .mapping
.approximateY:
    addi.w #32,d2
    cmpi.w #screen_height+64,d2
    bhs.w CPZ2BuildP2_NextObject
    addi.w #spriteScreenPositionY2P(screen_height)-32,d2
    bra.s .mapping
.fixedPosition:
    move.w y_pixel(a0),d2
    move.w x_pixel(a0),d3
    addi.w #spriteScreenPositionY2P(screen_height)-spriteScreenPositionY(0),d2
.mapping:
    cmpi.b #ObjID_CPZBoss,id(a0)
    bne.s .readMapping
    jsr (CoopCPZ2BossMap16JA).l
.readMapping:
    movea.l mappings(a0),a1
    moveq #0,d1
    btst #render_flags.static_mappings,d4
    bne.s .draw
    move.b mapping_frame(a0),d1
    cmpi.b #ObjID_TailsSS,id(a0)
    bls.s .special
    cmpi.b #ObjID_BossExplosion,id(a0)
    beq.s .special
    ; CPZ2 uses the cooperative signpost face and the stock SAT page flags.
    cmpi.b #ObjID_Signpost,id(a0)
    bne.s .checkMonitor
    cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
    beq.s .special
.checkMonitor:
    cmpi.b #ObjID_Monitor,id(a0)
    bne.s .ordinary
    cmpi.b #1,subtype(a0)
    beq.s .life
    cmpi.b #2,subtype(a0)
    bne.s .ordinary
.life:
    cmpi.b #2,d1
    beq.s .setLife
    cmpi.b #3,d1
    bne.s .ordinary
.setLife:
    moveq #3,d1
.ordinary:
    add.w d1,d1
    adda.w (a1,d1.w),a1
    bra.s .pieces
.special:
    cmpi.b #ObjID_WaterSurface,id(a0)
    bne.s .nativeSpecial
    bsr.w CPZ2TryWaterSurface
    bcs.s .mark
.nativeSpecial:
    jsr (CoopSignRenderP2_19F).l
.pieces:
    move.w (a1)+,d1
    subq.w #1,d1
    bmi.s .mark
.draw:
    move.b d4,d0
    andi.b #3,d0
    bne.s .flip
    movea.w art_tile(a0),a3
    bsr.w CPZ2DrawSpriteNoFlip
    bra.s .mark
.flip:
    jsr (DrawSprite_2P).l
.mark:
    bset #render_flags.on_screen,render_flags(a0)
CPZ2BuildP2_NextObject:
    dbf d6,CPZ2BuildP2.object
    tst.b (Teleport_flag).w
    bne.s CPZ2BuildP2_NextPriority
CPZ2BuildP2_PriorityShared:
    clr.w (a4)
CPZ2BuildP2_NextPriority:
    lea object_display_list_size(a4),a4
    cmpi.w #total_object_display_lists-1,d7
    bne.s .nextList
    bsr.w CPZ2TryWaterBulk
    bcs.s .finish
.nextList:
    dbf d7,CPZ2BuildP2.priority
.finish:
    moveq #-1,d7
    jmp (BuildSprites_P2_NextLevel+8).l
CPZ2BuildP2_Stock:
    jmp (BuildSprites_P2_LevelLoop).l

CPZ2FinishBossPair:
    lea (Object_Display_Lists_End).w,a4
    moveq #-1,d7
    jmp (BuildSprites_P2_NextLevel+8).l

CPZ2BuildP2_MultiDraw:
    cmpi.b #ObjID_Bridge,id(a0)
    beq.w CPZ2BuildP2_Bridge

	movem.l	a4-a6,-(sp)
	movea.l	a6,a4
	movea.w	art_tile(a0),a3
	movea.l	mappings(a0),a5
	moveq	#0,d0
	move.b	mainspr_width(a0),d0
	move.w	x_pos(a0),d3
	sub.w	(a4),d3
	move.w	d3,d1
	add.w	d0,d1
	bmi.w	CPZ2BuildP2_MultiDraw_NextObj
	move.w	d3,d1
	sub.w	d0,d1
	cmpi.w	#screen_width,d1
	bge.w	CPZ2BuildP2_MultiDraw_NextObj
	addi.w	#spriteScreenPositionX(0),d3
	btst	#4,d4
	beq.s	+
	moveq	#0,d0
	move.b	mainspr_height(a0),d0
	move.w	y_pos(a0),d2
	sub.w	4(a4),d2
	move.w	d2,d1
	add.w	d0,d1
	bmi.w	CPZ2BuildP2_MultiDraw_NextObj
	move.w	d2,d1
	sub.w	d0,d1
	cmpi.w	#screen_height,d1
	bge.w	CPZ2BuildP2_MultiDraw_NextObj
	addi.w	#spriteScreenPositionY2P(screen_height),d2
	bra.s	++
+
	move.w	y_pos(a0),d2
	sub.w	4(a4),d2
	addi.w	#spriteScreenPositionY(0),d2
	cmpi.w	#spriteScreenPositionY(0-32),d2
	blo.s	CPZ2BuildP2_MultiDraw_NextObj
	cmpi.w	#spriteScreenPositionY(screen_height+32),d2
	bhs.s	CPZ2BuildP2_MultiDraw_NextObj
	addi.w	#spriteScreenPositionY2P(screen_height)-spriteScreenPositionY(0),d2 ; Rebase from 1p to 2p coordinate space
+
	moveq	#0,d1
	move.b	mainspr_mapframe(a0),d1
	beq.s	+
	add.w	d1,d1
	movea.l	a5,a1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1
	subq.w	#1,d1
	bmi.s	+
	move.w	d4,-(sp)
	jsr	(ChkDrawSprite_2P).l
	move.w	(sp)+,d4
+
	ori.b	#1<<render_flags.on_screen,render_flags(a0)
	lea	subspr_data(a0),a6
	moveq	#0,d0
	move.b	mainspr_childsprites(a0),d0
	subq.w	#1,d0
	bcs.s	CPZ2BuildP2_MultiDraw_NextObj

-	swap	d0
	move.w	(a6)+,d3
	sub.w	(a4),d3
	addi.w	#spriteScreenPositionX(0),d3
	move.w	(a6)+,d2
	sub.w	4(a4),d2
	addi.w	#spriteScreenPositionY2P(screen_height),d2
	addq.w	#1,a6
	moveq	#0,d1
	move.b	(a6)+,d1
	add.w	d1,d1
	movea.l	a5,a1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1
	subq.w	#1,d1
	bmi.s	+
	move.w	d4,-(sp)
	jsr	(ChkDrawSprite_2P).l
	move.w	(sp)+,d4
+
	swap	d0
	dbf	d0,-
; loc_16D68:
CPZ2BuildP2_MultiDraw_NextObj:
	movem.l	(sp)+,a4-a6
	bra.w	CPZ2BuildP2_NextObject
; EHZ bridge children have a fixed, single-piece, 16x16 log mapping.
; Keep object culling and on-screen state, but bypass per-child mapping.
CPZ2BuildP2_Bridge:
    move.w x_pos(a0),d3
    sub.w (a6),d3
    addi.w #64,d3
    cmpi.w #screen_width+128,d3
    bhs.w CPZ2BuildP2_NextObject
    move.w y_pos(a0),d2
    sub.w 4(a6),d2
    addi.w #32,d2
    cmpi.w #screen_height+64,d2
    bhs.w CPZ2BuildP2_NextObject
    bset #render_flags.on_screen,render_flags(a0)
    moveq #0,d1
    move.b mainspr_childsprites(a0),d1
    beq.w CPZ2BuildP2_NextObject
    moveq #80,d0
    sub.b d5,d0
    bls.w CPZ2BuildP2_NextObject
    cmp.w d0,d1
    bls.s .count
    move.w d0,d1
.count:
    subq.w #1,d1
    move.w #spriteScreenPositionY2P(screen_height)-8,d4
    sub.w 4(a6),d4
    move.w #spriteScreenPositionX(-8),d3
    sub.w (a6),d3
    move.w art_tile(a0),d2
    addq.w #2,d2
    lea subspr_data(a0),a3
.log:
    move.w (a3)+,d0
    add.w d3,d0
    andi.w #$1FF,d0
    bne.s .x
    moveq #1,d0
.x:
    move.w d0,6(a2)
    move.w (a3)+,d0
    add.w d4,d0
    move.w d0,(a2)+
    move.b #4,(a2)+
    addq.b #1,d5
    move.b d5,(a2)+
    move.w d2,(a2)+
    addq.w #2,a2
    addq.w #2,a3
    dbf d1,.log
    bra.w CPZ2BuildP2_NextObject



CPZ2DrawSpriteNoFlip:
    ; Clamp the piece count once rather than testing it for every sprite.
    moveq #79,d0
    sub.b d5,d0
    bmi.s .done
    cmp.w d0,d1
    bls.s .draw
    move.w d0,d1
.draw:
    move.b (a1)+,d0
    ext.w d0
    add.w d2,d0
    move.w d0,(a2)+
    move.b (a1)+,d4
    move.b CPZ2SpriteSizes(pc,d4.w),(a2)+
    addq.b #1,d5
    move.b d5,(a2)+
    addq.w #2,a1
    move.w (a1)+,d0
    add.w a3,d0
    move.w d0,(a2)+
    move.w (a1)+,d0
    add.w d3,d0
    andi.w #$1FF,d0
    bne.s .x
    addq.w #1,d0
.x:
    move.w d0,(a2)+
    dbf d1,.draw
.done:
    rts
CPZ2SpriteSizes:
    dc.b 0,0,1,1,4,4,5,5,8,8,9,9,$C,$C,$D,$D

; Equal dry arena cameras use the same world culling and mappings.
; The rings and the post-render HUDs still use their native viewport paths.
CPZ2TryBossPair:
    tst.b (CPZ2PairDisabled).w
    bne.w .reject
    cmpi.b #6,(Dynamic_Resize_Routine).w
    bne.w .reject
    tst.b (Teleport_flag).w
    bne.w .reject
    tst.b (CPZ16HD_ActiveFlags).w
    bne.w .reject
    tst.b (CPZ16HD_NextFlags).w
    bne.w .reject
    move.w (Camera_X_pos).w,d0
    cmp.w (Camera_X_pos_P2).w,d0
    bne.w .reject
    move.w (Camera_Y_pos).w,d0
    cmp.w (Camera_Y_pos_P2).w,d0
    bne.w .reject
    movem.l d0-d4/d6-d7/a0-a1/a3-a6,-(sp)
    moveq #0,d1
    move.b (CPZ2PairTopCounts).w,d1
    moveq #0,d2
    move.b (CPZ2PairTopCounts+1).w,d2
    moveq #0,d0
    move.b d5,d0
    cmpi.w #80,d2
    blo.s .count
    ; A saturated top list is complete only when P2 starts equally full.
    cmp.w d1,d0
    bne.w .abort
.count:
    sub.w d1,d2
    bls.w .abort
    add.w d2,d0
    cmpi.w #80,d0
    bhi.w .abort
    move.w d2,d4
    lea (Object_Display_Lists).w,a4
    moveq #total_object_display_lists-1,d7
.priority:
    move.w (a4),d6
    beq.s .nextPriority
    lea 2(a4),a1
    lsr.w #1,d6
    subq.w #1,d6
.entry:
    movea.w (a1)+,a0
    cmpa.w #CPZ2P_WaterSurface1,a0
    beq.s .water
    cmpa.w #CPZ2P_WaterSurface2,a0
    beq.s .water
    cmpa.w #WaterSurface1,a0
    beq.s .water
    cmpa.w #WaterSurface2,a0
    beq.s .water
    cmpi.b #ObjID_Monitor,id(a0)
    beq.s .abort
.nextEntry:
    dbf d6,.entry
.nextPriority:
    lea object_display_list_size(a4),a4
    dbf d7,.priority
    bra.w CPZ2CopyBossPair
.water:
    ; The slots can remain listed above the waterline. Permit only slots
    ; both ordinary camera cullers would already reject vertically.
    tst.b id(a0)
    beq.s .nextEntry
    move.b render_flags(a0),d0
    btst #render_flags.multi_sprite,d0
    bne.s .abort
    move.b d0,d1
    andi.b #1<<render_flags.level_fg|1<<render_flags.level_bg,d1
    beq.s .abort
    move.w y_pos(a0),d1
    sub.w (Camera_Y_pos).w,d1
    btst #render_flags.explicit_height,d0
    beq.s .approximateWater
    moveq #0,d0
    move.b y_radius(a0),d0
    move.w d1,d2
    add.w d0,d2
    bmi.s .nextEntry
    sub.w d0,d1
    cmpi.w #screen_height,d1
    bge.s .nextEntry
    bra.s .abort
.approximateWater:
    addi.w #32,d1
    cmpi.w #screen_height+64,d1
    bhs.s .nextEntry
.abort:
    movem.l (sp)+,d0-d4/d6-d7/a0-a1/a3-a6
.reject:
    andi #$FE,ccr
    rts

CPZ2CopyBossPair:
    movea.w (CPZ2PairTopStart).w,a1
    moveq #0,d6
    move.b d5,d6
    moveq #0,d0
    move.b (CPZ2PairTopCounts).w,d0
    sub.l d0,d6
    ; Live links are 1..80 after applying the prefix delta. The low byte
    ; cannot carry or borrow into the size byte during this combined add.
    addi.l #screen_height<<16,d6
    add.b d4,d5
    move.w d4,d7
    lsr.w #1,d4
    beq.s .odd
    subq.w #1,d4
.twoSprites:
    movem.l (a1)+,d0-d3
    add.l d6,d0
    add.l d6,d2
    movem.l d0-d3,(a2)
    adda.w #16,a2
    dbf d4,.twoSprites
.odd:
    btst #0,d7
    beq.s .clearLists
    move.l (a1)+,d0
    add.l d6,d0
    move.l d0,(a2)+
    move.l (a1)+,(a2)+
.clearLists:
    lea (Object_Display_Lists).w,a4
    moveq #total_object_display_lists-1,d7
.clear:
    clr.w (a4)
    lea object_display_list_size(a4),a4
    dbf d7,.clear
    movem.l (sp)+,d0-d4/d6-d7/a0-a1/a3-a6
    ori #1,ccr
    rts


CPZ2TryWaterBulk:
    tst.b (CPZ2PairDisabled).w
    bne.w CPZ2WaterBulkMiss
    tst.b (Teleport_flag).w
    bne.w CPZ2WaterBulkMiss
    move.b (CPZ16HD_NextFlags).w,d0
    andi.b #$F,d0
    beq.w CPZ2WaterBulkMiss
    movem.l d0-d4/d6-d7/a0-a1/a3-a6,-(sp)
    lea (Camera_X_pos).w,a6
    move.w (a6),d3
    sub.w (Camera_X_pos_P2).w,d3
    move.w d3,d0
    addi.w #CPZ2WaterBulkLimitX,d0
    cmpi.w #CPZ2WaterBulkLimitX*2,d0
    bhi.w CPZ2WaterBulkAbort
    move.w 4(a6),d4
    sub.w (Camera_Y_pos_P2).w,d4
    move.w d4,d0
    addi.w #CPZ2WaterBulkLimitY,d0
    cmpi.w #CPZ2WaterBulkLimitY*2,d0
    bhi.w CPZ2WaterBulkAbort
    moveq #0,d1
    move.b (CPZ2WaterWorldCount).w,d1
    moveq #0,d2
    move.b (CPZ2PairTopCounts+1).w,d2
    cmpi.w #80,d2
    bhs.w CPZ2WaterBulkAbort
    sub.w d1,d2
    bls.w CPZ2WaterBulkAbort
    moveq #0,d0
    move.b d5,d0
    add.w d2,d0
    cmpi.w #80,d0
    bhi.w CPZ2WaterBulkAbort
    ; Save the already-rendered ordinary world count and the first list.
    movea.w d2,a3
    movea.l a4,a1
    moveq #total_object_display_lists-2,d7
.list:
    move.w (a4),d6
    beq.w .nextList
    lea 2(a4),a5
    lsr.w #1,d6
    subq.w #1,d6
.entry:
    movea.w (a5)+,a0
    move.b id(a0),d0
    beq.w .nextEntry
    cmpi.b #ObjID_WaterSurface,d0
    beq.w CPZ2WaterBulkAbort
    cmpi.b #ObjID_Signpost,d0
    beq.w CPZ2WaterBulkAbort
    cmpi.b #ObjID_BossExplosion,d0
    beq.w CPZ2WaterBulkAbort
    cmpi.b #ObjID_Monitor,d0
    bne.s .geometry
    move.b subtype(a0),d0
    subq.b #1,d0
    cmpi.b #1,d0
    bls.w CPZ2WaterBulkAbort
.geometry:
    move.b render_flags(a0),d0
    btst #render_flags.multi_sprite,d0
    bne.w CPZ2WaterBulkAbort
    andi.b #1<<render_flags.level_fg|1<<render_flags.level_bg,d0
    beq.w CPZ2WaterBulkAbort
    ; For positions in the level coordinate range the original signed
    ; X and Y comparisons reduce to one unsigned interval per axis.
    cmpi.w #$4000,x_pos(a0)
    bhs.w CPZ2WaterBulkAbort
    cmpi.w #$4000,y_pos(a0)
    bhs.w CPZ2WaterBulkAbort
    moveq #0,d0
    move.b width_pixels(a0),d0
    move.w d0,d1
    add.w d1,d1
    addi.w #screen_width,d1
    move.w x_pos(a0),d2
    sub.w (a6),d2
    add.w d0,d2
    cmp.w d1,d2
    bhs.s .xOutside
    add.w d3,d2
    cmp.w d1,d2
    bhs.w CPZ2WaterBulkAbort
    moveq #32,d0
    btst #render_flags.explicit_height,render_flags(a0)
    beq.s .y
    moveq #0,d0
    move.b y_radius(a0),d0
.y:
    move.w d0,d1
    add.w d1,d1
    addi.w #screen_height,d1
    move.w y_pos(a0),d2
    sub.w 4(a6),d2
    add.w d0,d2
    cmp.w d1,d2
    bhs.s .yOutside
    add.w d4,d2
    cmp.w d1,d2
    bhs.w CPZ2WaterBulkAbort
    bra.s .nextEntry
.yOutside:
    add.w d4,d2
    cmp.w d1,d2
    blo.w CPZ2WaterBulkAbort
    bra.s .nextEntry
.xOutside:
    add.w d3,d2
    cmp.w d1,d2
    blo.w CPZ2WaterBulkAbort
.nextEntry:
    dbf d6,.entry
.nextList:
    lea object_display_list_size(a4),a4
    dbf d7,.list
    movea.w (CPZ2WaterWorldStart).w,a0
    move.w a3,d6
    subq.w #1,d6
    tst.w d3
    beq.s .copy
    movea.l a0,a5
    move.w d6,d7
.checkX:
    ; A stored X of 1 can represent a true 1 or the forbidden 0.
    cmpi.w #1,6(a5)
    beq.w CPZ2WaterBulkAbort
    addq.l #8,a5
    dbf d7,.checkX
.copy:
CPZ2WaterBulkCopy equ *
    moveq #0,d1
    move.b d5,d1
    moveq #0,d2
    move.b (CPZ2WaterWorldCount).w,d2
    sub.w d2,d1
    ext.l d1
    addi.w #screen_height,d4
    swap d4
    clr.w d4
    add.l d1,d4
.sprite:
    move.l (a0)+,d0
    add.l d4,d0
    move.l d0,(a2)+
    move.w (a0)+,(a2)+
    move.w (a0)+,d0
    add.w d3,d0
    andi.w #$1FF,d0
    bne.s .writeX
    addq.w #1,d0
.writeX:
    move.w d0,(a2)+
    addq.b #1,d5
    dbf d6,.sprite
    moveq #total_object_display_lists-2,d7
.clear:
    clr.w (a1)
    lea object_display_list_size(a1),a1
    dbf d7,.clear
    movem.l (sp)+,d0-d4/d6-d7/a0-a1/a3-a6
    ori #1,ccr
    rts
CPZ2WaterBulkAbort:
    movem.l (sp)+,d0-d4/d6-d7/a0-a1/a3-a6
CPZ2WaterBulkMiss:
    andi #$FE,ccr
    rts

CPZ2TryWaterSurface:
    tst.b (CPZ2PairDisabled).w
    bne.s .stock
    cmpa.l #Map_CPZ_Water2P16GS,a1
    bne.s .stock
    cmpi.w #5,d1
    bhi.s .stock
    btst #render_flags.x_flip,d4
    bne.s .stock
    btst #render_flags.y_flip,d4
    bne.s .stock
    cmpi.b #77,d5
    bhi.s .stock
    cmpi.w #97,d3
    blo.s .stock
    cmpi.w #479,d3
    bhi.s .stock
    bra.s CPZ2DrawWaterSurfaceExact
.stock:
    andi #$FE,ccr
    rts

CPZ2DrawWaterSurfaceExact:
    lsl.w #2,d1
    move.l CPZ2WaterTiles(pc,d1.w),d1
    move.w art_tile(a0),d4
    add.w d4,d1
    swap d1
    add.w d4,d1
    moveq #0,d0
    move.w d2,d0
    subq.w #8,d0
    swap d0
    move.b d5,d0
    ori.w #$0C00,d0
    subi.w #96,d3
    addq.l #1,d0
    move.l d0,(a2)+
    move.w d1,(a2)+
    move.w d3,(a2)+
    swap d1
    addi.w #64,d3
    addq.l #1,d0
    move.l d0,(a2)+
    move.w d1,(a2)+
    move.w d3,(a2)+
    swap d1
    addi.w #64,d3
    addq.l #1,d0
    move.l d0,(a2)+
    move.w d1,(a2)+
    move.w d3,(a2)+
    addq.b #3,d5
    ori #1,ccr
    rts

CPZ2WaterTiles:
    dc.w 0,0,4,4,8,8,0,4,4,8,8,4

    if *>$3FC000
        error "CPZ2 sprite renderer exceeds its ROM space"
    endif

    include "coop20s/cpz2_priority_pair.asm"

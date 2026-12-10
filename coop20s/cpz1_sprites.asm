    !org $3F8000
CPZ1SelectFastP1:
    cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
    beq.w CPZ1BuildP1
    cmpi.w #chemical_plant_zone_act_2,(Current_ZoneAndAct).w
    bne.s .stock
    cmpi.b #GameModeID_Level,(Game_Mode).w
    beq.w CPZ2BuildP1
.stock:
    jmp (BuildSprites_P1_LevelLoop).l
CPZ1SelectFastP2:
    cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
    beq.w CPZ1BuildP2
    cmpi.w #chemical_plant_zone_act_2,(Current_ZoneAndAct).w
    bne.s .stock
    cmpi.b #GameModeID_Level,(Game_Mode).w
    beq.w CPZ2BuildP2
.stock:
    jmp (BuildSprites_P2_LevelLoop).l

CPZ1BuildP1:
    lea (Object_Display_Lists).w,a4
    moveq #total_object_display_lists-1,d7
    tst.b (Level_started_flag).w
    beq.w CPZ1BuildP1_Stock
    lea (Camera_X_pos).w,a6
.priority:
    move.w (a4),d6
    beq.w CPZ1BuildP1_NextPriority
    lea 2(a4),a5
    lsr.w #1,d6
    subq.w #1,d6
.object:
    movea.w (a5)+,a0
    tst.b id(a0)
    beq.w CPZ1BuildP1_NextObject
    moveq #0,d4
    move.b render_flags(a0),d4
    bclr #render_flags.on_screen,render_flags(a0)
    btst #render_flags.multi_sprite,d4
    bne.w CPZ1BuildP1_MultiDraw
    move.b d4,d1
    andi.b #1<<render_flags.level_fg|1<<render_flags.level_bg,d1
    beq.s .fixedPosition
    moveq #0,d0
    move.b width_pixels(a0),d0
    move.w x_pos(a0),d3
    sub.w (a6),d3
    move.w d3,d1
    add.w d0,d1
    bmi.w CPZ1BuildP1_NextObject
    move.w d3,d1
    sub.w d0,d1
    cmpi.w #screen_width,d1
    bge.w CPZ1BuildP1_NextObject
    addi.w #spriteScreenPositionX(0),d3
    move.w y_pos(a0),d2
    sub.w 4(a6),d2
    btst #render_flags.explicit_height,d4
    beq.s .approximateY
    moveq #0,d0
    move.b y_radius(a0),d0
    move.w d2,d1
    add.w d0,d1
    bmi.w CPZ1BuildP1_NextObject
    move.w d2,d1
    sub.w d0,d1
    cmpi.w #screen_height,d1
    bge.w CPZ1BuildP1_NextObject
    addi.w #spriteScreenPositionY2P(0),d2
    bra.s .mapping
.approximateY:
    addi.w #32,d2
    cmpi.w #screen_height+64,d2
    bhs.w CPZ1BuildP1_NextObject
    addi.w #spriteScreenPositionY2P(0)-32,d2
    bra.s .mapping
.fixedPosition:
    move.w y_pixel(a0),d2
    move.w x_pixel(a0),d3
    addi.w #spriteScreenPositionY2P(0)-spriteScreenPositionY(0),d2
.mapping:
    movea.l mappings(a0),a1
    moveq #0,d1
    btst #render_flags.static_mappings,d4
    bne.s .draw
    move.b mapping_frame(a0),d1
    cmpi.b #ObjID_TailsSS,id(a0)
    bls.s .special
    cmpi.b #ObjID_BossExplosion,id(a0)
    beq.s .special
    ; CPZ1 uses the cooperative signpost face and the stock SAT page flags.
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
    bsr.w CPZ1DrawSpriteNoFlip
    bra.s .mark
.flip:
    jsr (DrawSprite_2P).l
.mark:
    bset #render_flags.on_screen,render_flags(a0)
CPZ1BuildP1_NextObject:
    dbf d6,CPZ1BuildP1.object
CPZ1BuildP1_NextPriority:
    lea object_display_list_size(a4),a4
    dbf d7,CPZ1BuildP1.priority
    moveq #-1,d7
    jmp (CPZ1FinishTopSprites).l
CPZ1BuildP1_Stock:
    jmp (BuildSprites_P1_LevelLoop).l

CPZ1BuildP1_MultiDraw:
    cmpi.b #ObjID_Bridge,id(a0)
    beq.w CPZ1BuildP1_Bridge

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
	bmi.w	CPZ1BuildP1_MultiDraw_NextObj
	move.w	d3,d1
	sub.w	d0,d1
	cmpi.w	#screen_width,d1
	bge.w	CPZ1BuildP1_MultiDraw_NextObj
	addi.w	#spriteScreenPositionX(0),d3
	btst	#4,d4
	beq.s	+
	moveq	#0,d0
	move.b	mainspr_height(a0),d0
	move.w	y_pos(a0),d2
	sub.w	4(a4),d2
	move.w	d2,d1
	add.w	d0,d1
	bmi.w	CPZ1BuildP1_MultiDraw_NextObj
	move.w	d2,d1
	sub.w	d0,d1
	cmpi.w	#screen_height,d1
	bge.w	CPZ1BuildP1_MultiDraw_NextObj
	addi.w	#spriteScreenPositionY2P(0),d2
	bra.s	++
+
	move.w	y_pos(a0),d2
	sub.w	4(a4),d2
	addi.w	#spriteScreenPositionY(0),d2
	cmpi.w	#spriteScreenPositionY(0-32),d2
	blo.s	CPZ1BuildP1_MultiDraw_NextObj
	cmpi.w	#spriteScreenPositionY(screen_height+32),d2
	bhs.s	CPZ1BuildP1_MultiDraw_NextObj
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
	bcs.s	CPZ1BuildP1_MultiDraw_NextObj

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
CPZ1BuildP1_MultiDraw_NextObj:
	movem.l	(sp)+,a4-a6
	bra.w	CPZ1BuildP1_NextObject
; EHZ bridge children have a fixed, single-piece, 16x16 log mapping.
; Keep object culling and on-screen state, but bypass per-child mapping.
CPZ1BuildP1_Bridge:
    move.w x_pos(a0),d3
    sub.w (a6),d3
    addi.w #64,d3
    cmpi.w #screen_width+128,d3
    bhs.w CPZ1BuildP1_NextObject
    move.w y_pos(a0),d2
    sub.w 4(a6),d2
    addi.w #32,d2
    cmpi.w #screen_height+64,d2
    bhs.w CPZ1BuildP1_NextObject
    bset #render_flags.on_screen,render_flags(a0)
    moveq #0,d1
    move.b mainspr_childsprites(a0),d1
    beq.w CPZ1BuildP1_NextObject
    moveq #80,d0
    sub.b d5,d0
    bls.w CPZ1BuildP1_NextObject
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
    bra.w CPZ1BuildP1_NextObject


CPZ1BuildP2:
    lea (Object_Display_Lists).w,a4
    moveq #total_object_display_lists-1,d7
    tst.b (Level_started_flag).w
    beq.w CPZ1BuildP2_Stock
    lea (Camera_X_pos_P2).w,a6
.priority:
    move.w (a4),d6
    beq.w CPZ1BuildP2_NextPriority
    lea 2(a4),a5
    lsr.w #1,d6
    subq.w #1,d6
.object:
    movea.w (a5)+,a0
    tst.b id(a0)
    beq.w CPZ1BuildP2_NextObject
    moveq #0,d4
    move.b render_flags(a0),d4
    btst #render_flags.multi_sprite,d4
    bne.w CPZ1BuildP2_MultiDraw
    move.b d4,d1
    andi.b #1<<render_flags.level_fg|1<<render_flags.level_bg,d1
    beq.s .fixedPosition
    moveq #0,d0
    move.b width_pixels(a0),d0
    move.w x_pos(a0),d3
    sub.w (a6),d3
    move.w d3,d1
    add.w d0,d1
    bmi.w CPZ1BuildP2_NextObject
    move.w d3,d1
    sub.w d0,d1
    cmpi.w #screen_width,d1
    bge.w CPZ1BuildP2_NextObject
    addi.w #spriteScreenPositionX(0),d3
    move.w y_pos(a0),d2
    sub.w 4(a6),d2
    btst #render_flags.explicit_height,d4
    beq.s .approximateY
    moveq #0,d0
    move.b y_radius(a0),d0
    move.w d2,d1
    add.w d0,d1
    bmi.w CPZ1BuildP2_NextObject
    move.w d2,d1
    sub.w d0,d1
    cmpi.w #screen_height,d1
    bge.w CPZ1BuildP2_NextObject
    addi.w #spriteScreenPositionY2P(screen_height),d2
    bra.s .mapping
.approximateY:
    addi.w #32,d2
    cmpi.w #screen_height+64,d2
    bhs.w CPZ1BuildP2_NextObject
    addi.w #spriteScreenPositionY2P(screen_height)-32,d2
    bra.s .mapping
.fixedPosition:
    move.w y_pixel(a0),d2
    move.w x_pixel(a0),d3
    addi.w #spriteScreenPositionY2P(screen_height)-spriteScreenPositionY(0),d2
.mapping:
    movea.l mappings(a0),a1
    moveq #0,d1
    btst #render_flags.static_mappings,d4
    bne.s .draw
    move.b mapping_frame(a0),d1
    cmpi.b #ObjID_TailsSS,id(a0)
    bls.s .special
    cmpi.b #ObjID_BossExplosion,id(a0)
    beq.s .special
    ; CPZ1 uses the cooperative signpost face and the stock SAT page flags.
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
    bsr.w CPZ1DrawSpriteNoFlip
    bra.s .mark
.flip:
    jsr (DrawSprite_2P).l
.mark:
    bset #render_flags.on_screen,render_flags(a0)
CPZ1BuildP2_NextObject:
    dbf d6,CPZ1BuildP2.object
    tst.b (Teleport_flag).w
    bne.s CPZ1BuildP2_NextPriority
    clr.w (a4)
CPZ1BuildP2_NextPriority:
    lea object_display_list_size(a4),a4
    dbf d7,CPZ1BuildP2.priority
    moveq #-1,d7
    jmp (BuildSprites_P2_NextLevel+8).l
CPZ1BuildP2_Stock:
    jmp (BuildSprites_P2_LevelLoop).l

CPZ1BuildP2_MultiDraw:
    cmpi.b #ObjID_Bridge,id(a0)
    beq.w CPZ1BuildP2_Bridge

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
	bmi.w	CPZ1BuildP2_MultiDraw_NextObj
	move.w	d3,d1
	sub.w	d0,d1
	cmpi.w	#screen_width,d1
	bge.w	CPZ1BuildP2_MultiDraw_NextObj
	addi.w	#spriteScreenPositionX(0),d3
	btst	#4,d4
	beq.s	+
	moveq	#0,d0
	move.b	mainspr_height(a0),d0
	move.w	y_pos(a0),d2
	sub.w	4(a4),d2
	move.w	d2,d1
	add.w	d0,d1
	bmi.w	CPZ1BuildP2_MultiDraw_NextObj
	move.w	d2,d1
	sub.w	d0,d1
	cmpi.w	#screen_height,d1
	bge.w	CPZ1BuildP2_MultiDraw_NextObj
	addi.w	#spriteScreenPositionY2P(screen_height),d2
	bra.s	++
+
	move.w	y_pos(a0),d2
	sub.w	4(a4),d2
	addi.w	#spriteScreenPositionY(0),d2
	cmpi.w	#spriteScreenPositionY(0-32),d2
	blo.s	CPZ1BuildP2_MultiDraw_NextObj
	cmpi.w	#spriteScreenPositionY(screen_height+32),d2
	bhs.s	CPZ1BuildP2_MultiDraw_NextObj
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
	bcs.s	CPZ1BuildP2_MultiDraw_NextObj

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
CPZ1BuildP2_MultiDraw_NextObj:
	movem.l	(sp)+,a4-a6
	bra.w	CPZ1BuildP2_NextObject
; EHZ bridge children have a fixed, single-piece, 16x16 log mapping.
; Keep object culling and on-screen state, but bypass per-child mapping.
CPZ1BuildP2_Bridge:
    move.w x_pos(a0),d3
    sub.w (a6),d3
    addi.w #64,d3
    cmpi.w #screen_width+128,d3
    bhs.w CPZ1BuildP2_NextObject
    move.w y_pos(a0),d2
    sub.w 4(a6),d2
    addi.w #32,d2
    cmpi.w #screen_height+64,d2
    bhs.w CPZ1BuildP2_NextObject
    bset #render_flags.on_screen,render_flags(a0)
    moveq #0,d1
    move.b mainspr_childsprites(a0),d1
    beq.w CPZ1BuildP2_NextObject
    moveq #80,d0
    sub.b d5,d0
    bls.w CPZ1BuildP2_NextObject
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
    bra.w CPZ1BuildP2_NextObject



CPZ1DrawSpriteNoFlip:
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
    move.b CPZ1SpriteSizes(pc,d4.w),(a2)+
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
CPZ1SpriteSizes:
    dc.b 0,0,1,1,4,4,5,5,8,8,9,9,$C,$C,$D,$D


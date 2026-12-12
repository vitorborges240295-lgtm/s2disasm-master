; Fast 2P ARZ list walkers. Native top/bottom page selection, sign DMA,
; water IRQs, viewport visibility, and termination stay in control.
    !org $3F9400
ARZSelectP1:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    bne.s .stock
    cmpi.b #GameModeID_Level,(Game_Mode).w
    beq.w ARZBuildP1
.stock:
    jmp (BuildSprites_P1_LevelLoop).l

ARZSelectP2:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    bne.s .stock
    cmpi.b #GameModeID_Level,(Game_Mode).w
    beq.w ARZBuildP2
.stock:
    jmp (BuildSprites_P2_LevelLoop).l
ARZBuildP1:
    lea (Object_Display_Lists).w,a4
    moveq #total_object_display_lists-1,d7
    tst.b (Level_started_flag).w
    beq.w ARZBuildP1_Stock
    lea (Camera_X_pos).w,a6
.priority:
    move.w (a4),d6
    beq.w ARZBuildP1_NextPriority
    lea 2(a4),a5
    lsr.w #1,d6
    subq.w #1,d6
.object:
    movea.w (a5)+,a0
    cmpa.w #Dynamic_Object_RAM,a0
    bhs.s .present
    cmpa.w #CPZ2P_WaterSurface1,a0
    beq.w ARZBuildP1_NextObject
    cmpa.w #CPZ2P_WaterSurface2,a0
    beq.w ARZBuildP1_NextObject
.present:
    tst.b id(a0)
    beq.w ARZBuildP1_NextObject
    moveq #0,d4
    move.b render_flags(a0),d4
    bclr #render_flags.on_screen,render_flags(a0)
    btst #render_flags.multi_sprite,d4
    bne.w ARZBuildP1_MultiDraw
    move.b d4,d1
    andi.b #1<<render_flags.level_fg|1<<render_flags.level_bg,d1
    beq.s .fixedPosition
    moveq #0,d0
    move.b width_pixels(a0),d0
    move.w x_pos(a0),d3
    sub.w (a6),d3
    move.w d3,d1
    add.w d0,d1
    bmi.w ARZBuildP1_NextObject
    move.w d3,d1
    sub.w d0,d1
    cmpi.w #screen_width,d1
    bge.w ARZBuildP1_NextObject
    addi.w #spriteScreenPositionX(0),d3
    move.w y_pos(a0),d2
    sub.w 4(a6),d2
    btst #render_flags.explicit_height,d4
    beq.s .approximateY
    moveq #0,d0
    move.b y_radius(a0),d0
    move.w d2,d1
    add.w d0,d1
    bmi.w ARZBuildP1_NextObject
    move.w d2,d1
    sub.w d0,d1
    cmpi.w #screen_height,d1
    bge.w ARZBuildP1_NextObject
    addi.w #spriteScreenPositionY2P(0),d2
    bra.s .mapping
.approximateY:
    addi.w #32,d2
    cmpi.w #screen_height+64,d2
    bhs.w ARZBuildP1_NextObject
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
    cmpi.b #ObjID_Signpost,id(a0)
    beq.s .special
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
    bne.s .specialMapping
    bsr.w ARZDrawWaterSurface
    bcs.s .mark
.specialMapping:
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
    jsr (CPZ1DrawSpriteNoFlip).l
    bra.s .mark
.flip:
    jsr (DrawSprite_2P).l
.mark:
    bset #render_flags.on_screen,render_flags(a0)
ARZBuildP1_NextObject:
    dbf d6,ARZBuildP1.object
ARZBuildP1_NextPriority:
    lea object_display_list_size(a4),a4
    dbf d7,ARZBuildP1.priority
    moveq #-1,d7
    jmp (BuildSprites_P1_NextLevel+8).l
ARZBuildP1_Stock:
    jmp (BuildSprites_P1_LevelLoop).l

ARZBuildP1_MultiDraw:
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
	bmi.w	ARZBuildP1_MultiDraw_NextObj
	move.w	d3,d1
	sub.w	d0,d1
	cmpi.w	#screen_width,d1
	bge.w	ARZBuildP1_MultiDraw_NextObj
	addi.w	#spriteScreenPositionX(0),d3
	btst	#4,d4
	beq.s	+
	moveq	#0,d0
	move.b	mainspr_height(a0),d0
	move.w	y_pos(a0),d2
	sub.w	4(a4),d2
	move.w	d2,d1
	add.w	d0,d1
	bmi.w	ARZBuildP1_MultiDraw_NextObj
	move.w	d2,d1
	sub.w	d0,d1
	cmpi.w	#screen_height,d1
	bge.w	ARZBuildP1_MultiDraw_NextObj
	addi.w	#spriteScreenPositionY2P(0),d2
	bra.s	++
+
	move.w	y_pos(a0),d2
	sub.w	4(a4),d2
	addi.w	#spriteScreenPositionY(0),d2
	cmpi.w	#spriteScreenPositionY(0-32),d2
	blo.s	ARZBuildP1_MultiDraw_NextObj
	cmpi.w	#spriteScreenPositionY(screen_height+32),d2
	bhs.s	ARZBuildP1_MultiDraw_NextObj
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
	bcs.s	ARZBuildP1_MultiDraw_NextObj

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
ARZBuildP1_MultiDraw_NextObj:
	movem.l	(sp)+,a4-a6
	bra.w	ARZBuildP1_NextObject
ARZBuildP2:
    lea (Object_Display_Lists).w,a4
    moveq #total_object_display_lists-1,d7
    tst.b (Level_started_flag).w
    beq.w ARZBuildP2_Stock
    lea (Camera_X_pos_P2).w,a6
.priority:
    move.w (a4),d6
    beq.w ARZBuildP2_NextPriority
    lea 2(a4),a5
    lsr.w #1,d6
    subq.w #1,d6
.object:
    movea.w (a5)+,a0
    cmpa.w #Dynamic_Object_RAM,a0
    bhs.s .present
    cmpa.w #WaterSurface1,a0
    beq.w ARZBuildP2_NextObject
    cmpa.w #WaterSurface2,a0
    beq.w ARZBuildP2_NextObject
.present:
    tst.b id(a0)
    beq.w ARZBuildP2_NextObject
    moveq #0,d4
    move.b render_flags(a0),d4
    btst #render_flags.multi_sprite,d4
    bne.w ARZBuildP2_MultiDraw
    move.b d4,d1
    andi.b #1<<render_flags.level_fg|1<<render_flags.level_bg,d1
    beq.s .fixedPosition
    moveq #0,d0
    move.b width_pixels(a0),d0
    move.w x_pos(a0),d3
    sub.w (a6),d3
    move.w d3,d1
    add.w d0,d1
    bmi.w ARZBuildP2_NextObject
    move.w d3,d1
    sub.w d0,d1
    cmpi.w #screen_width,d1
    bge.w ARZBuildP2_NextObject
    addi.w #spriteScreenPositionX(0),d3
    move.w y_pos(a0),d2
    sub.w 4(a6),d2
    btst #render_flags.explicit_height,d4
    beq.s .approximateY
    moveq #0,d0
    move.b y_radius(a0),d0
    move.w d2,d1
    add.w d0,d1
    bmi.w ARZBuildP2_NextObject
    move.w d2,d1
    sub.w d0,d1
    cmpi.w #screen_height,d1
    bge.w ARZBuildP2_NextObject
    addi.w #spriteScreenPositionY2P(screen_height),d2
    bra.s .mapping
.approximateY:
    addi.w #32,d2
    cmpi.w #screen_height+64,d2
    bhs.w ARZBuildP2_NextObject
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
    cmpi.b #ObjID_Signpost,id(a0)
    beq.s .special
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
    bne.s .specialMapping
    bsr.w ARZDrawWaterSurface
    bcs.s .mark
.specialMapping:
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
    jsr (CPZ1DrawSpriteNoFlip).l
    bra.s .mark
.flip:
    jsr (DrawSprite_2P).l
.mark:
    bset #render_flags.on_screen,render_flags(a0)
ARZBuildP2_NextObject:
    dbf d6,ARZBuildP2.object
    tst.b (Teleport_flag).w
    bne.s ARZBuildP2_NextPriority
    clr.w (a4)
ARZBuildP2_NextPriority:
    lea object_display_list_size(a4),a4
    dbf d7,ARZBuildP2.priority
    moveq #-1,d7
    jmp (BuildSprites_P2_NextLevel+8).l
ARZBuildP2_Stock:
    jmp (BuildSprites_P2_LevelLoop).l

ARZBuildP2_MultiDraw:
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
	bmi.w	ARZBuildP2_MultiDraw_NextObj
	move.w	d3,d1
	sub.w	d0,d1
	cmpi.w	#screen_width,d1
	bge.w	ARZBuildP2_MultiDraw_NextObj
	addi.w	#spriteScreenPositionX(0),d3
	btst	#4,d4
	beq.s	+
	moveq	#0,d0
	move.b	mainspr_height(a0),d0
	move.w	y_pos(a0),d2
	sub.w	4(a4),d2
	move.w	d2,d1
	add.w	d0,d1
	bmi.w	ARZBuildP2_MultiDraw_NextObj
	move.w	d2,d1
	sub.w	d0,d1
	cmpi.w	#screen_height,d1
	bge.w	ARZBuildP2_MultiDraw_NextObj
	addi.w	#spriteScreenPositionY2P(screen_height),d2
	bra.s	++
+
	move.w	y_pos(a0),d2
	sub.w	4(a4),d2
	addi.w	#spriteScreenPositionY(0),d2
	cmpi.w	#spriteScreenPositionY(0-32),d2
	blo.s	ARZBuildP2_MultiDraw_NextObj
	cmpi.w	#spriteScreenPositionY(screen_height+32),d2
	bhs.s	ARZBuildP2_MultiDraw_NextObj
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
	bcs.s	ARZBuildP2_MultiDraw_NextObj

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
ARZBuildP2_MultiDraw_NextObj:
	movem.l	(sp)+,a4-a6
	bra.w	ARZBuildP2_NextObject

; The existing four native ARZ water frames use one repeated tile at y=-4.
; Emit the same pieces only when none needs X wrapping or SAT truncation.
; Everything else follows the ordinary mapping path.
ARZWaterPiece macro
    addq.l #1,d0
    move.l d0,(a2)+
    move.w d1,(a2)+
    move.w d3,(a2)+
    endm

ARZDrawWaterSurface:
    cmpa.l #Map_ARZ2P_Water16TO,a1
    bne.w .stock
    cmpi.w #3,d1
    bhi.w .stock
    move.b d4,d0
    andi.b #3,d0
    bne.w .stock
    cmpi.w #97,d3
    blo.w .stock
    cmpi.w #447,d3
    bhi.w .stock
    moveq #77,d0
    btst #1,d1
    beq.s .checkCapacity
    moveq #74,d0
.checkCapacity:
    cmp.b d0,d5
    bhi.w .stock
    move.w d1,d4
    andi.w #1,d1
    lsl.w #2,d1
    addi.w #$165,d1
    add.w art_tile(a0),d1
    moveq #0,d0
    move.w d2,d0
    subq.w #4,d0
    swap d0
    move.b d5,d0
    ori.w #$0C00,d0
    subi.w #96,d3
    ARZWaterPiece
    btst #1,d4
    bne.s .dense
    addi.w #64,d3
    ARZWaterPiece
    addi.w #64,d3
    ARZWaterPiece
    addq.b #3,d5
    ori #1,ccr
    rts
.dense:
    rept 5
    addi.w #32,d3
    ARZWaterPiece
    endm
    addq.b #6,d5
    ori #1,ccr
    rts
.stock:
    andi #$FE,ccr
    rts

    if *>$3FB000
        error "ARZ renderer exceeds reserved ROM"
    endif

; Casino gameplay's two stock priority traversals, with register-held
; cursors and offscreen checks. Leave SAT ownership and special mappings
; with the stock paths, including Casino's loaded explosion frame.
    !org ARZSelectP1.stock
    jmp (CNZSpriteSelectP1).l
    !org ARZSelectP2.stock
    jmp (CNZSpriteSelectP2).l

CNZSpriteWalker macro camera,viewport,lower,signRender,finish,groundDedup
    if groundDedup
        clr.w -(sp) ; last intact ground drawn in this viewport
    endif
    lea (camera).w,a6
.priority:
    move.w (a4),d6
    beq.w .nextPriority
    lea 2(a4),a5
    lsr.w #1,d6
    subq.w #1,d6
.object:
    movea.w (a5)+,a0
    cmpa.w #Dynamic_Object_RAM,a0
    bhs.s .present
    if lower
        cmpa.w #WaterSurface1,a0
        beq.w .nextObject
        cmpa.w #WaterSurface2,a0
        beq.w .nextObject
    else
        cmpa.w #CPZ2P_WaterSurface1,a0
        beq.w .nextObject
        cmpa.w #CPZ2P_WaterSurface2,a0
        beq.w .nextObject
    endif
.present:
    tst.b id(a0)
    beq.w .nextObject
    if ~~lower
        bclr #render_flags.on_screen,render_flags(a0)
    endif
    moveq #0,d4
    move.b render_flags(a0),d4
    btst #render_flags.multi_sprite,d4
    bne.w .multi
    move.b d4,d1
    andi.b #1<<render_flags.level_fg|1<<render_flags.level_bg,d1
    beq.s .fixedPosition
    moveq #0,d0
    move.b width_pixels(a0),d0
    move.w x_pos(a0),d3
    sub.w (a6),d3
    move.w d3,d1
    add.w d0,d1
    bmi.w .nextObject
    move.w d3,d1
    sub.w d0,d1
    cmpi.w #screen_width,d1
    bge.w .nextObject
    addi.w #spriteScreenPositionX(0),d3
    move.w y_pos(a0),d2
    sub.w 4(a6),d2
    btst #render_flags.explicit_height,d4
    beq.s .approximateY
    moveq #0,d0
    move.b y_radius(a0),d0
    move.w d2,d1
    add.w d0,d1
    bmi.w .nextObject
    move.w d2,d1
    sub.w d0,d1
    cmpi.w #screen_height,d1
    bge.w .nextObject
    addi.w #spriteScreenPositionY2P(viewport),d2
    bra.s .mapping
.approximateY:
    addi.w #32,d2
    cmpi.w #screen_height+64,d2
    bhs.w .nextObject
    addi.w #spriteScreenPositionY2P(viewport)-32,d2
    bra.s .mapping
.fixedPosition:
    move.w y_pixel(a0),d2
    move.w x_pixel(a0),d3
    addi.w #spriteScreenPositionY2P(viewport)-spriteScreenPositionY(0),d2
.mapping:
    movea.l mappings(a0),a1
    moveq #0,d1
    btst #render_flags.static_mappings,d4
    bne.s .draw
    move.b mapping_frame(a0),d1
    move.b id(a0),d0
    if groundDedup
        cmpi.b #ObjID_SmashableGround,d0
        beq.w .htzGround
    endif
    cmpi.b #ObjID_TailsSS,d0
    bls.s .specialMapping
    cmpi.b #ObjID_BossExplosion,d0
    beq.s .specialMapping
    cmpi.b #ObjID_RingPrize,d0
    beq.w .prize
    cmpi.b #ObjID_Monitor,d0
    bne.s .ordinaryMapping
    cmpi.b #1,subtype(a0)
    beq.s .lifeMonitor
    cmpi.b #2,subtype(a0)
    bne.s .ordinaryMapping
.lifeMonitor:
    cmpi.b #2,d1
    beq.s .lifeFrame
    cmpi.b #3,d1
    bne.s .ordinaryMapping
.lifeFrame:
    moveq #2+lower,d1
.ordinaryMapping:
    add.w d1,d1
    adda.w (a1,d1.w),a1
    bra.s .pieces
.specialMapping:
    jsr (signRender).l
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
.nextObject:
    dbf d6,.object
    if lower
        tst.b (Teleport_flag).w
        bne.s .nextPriority
        clr.w (a4)
    endif
.nextPriority:
    lea object_display_list_size(a4),a4
    dbf d7,.priority
    if groundDedup
        addq.l #2,sp
    endif
    jmp (finish+8).l

; ObjDC's eight stock ring mappings each contain one piece at Y=-8.
; This runs only after stock culling, and keeps the exact wrap, link,
; art-tile addition, frame-8 blank, and 80-piece SAT limit.
.prize:
    cmpa.l #Obj25_MapUnc_12382,a1
    bne.w .ordinaryMapping
    cmpi.b #8,d1
    bhi.w .ordinaryMapping
    beq.w .mark
    move.b d4,d0
    andi.b #3,d0
    bne.w .ordinaryMapping
    cmpi.b #80,d5
    bhs.w .mark
    lsl.w #3,d1
    lea .prizeFrames(pc,d1.w),a1
    subq.w #8,d2
    move.w d2,(a2)+
    move.b (a1),(a2)+
    addq.b #1,d5
    move.b d5,(a2)+
    move.w 2(a1),d0
    add.w art_tile(a0),d0
    move.w d0,(a2)+
    add.w 4(a1),d3
    andi.w #$1FF,d3
    bne.s .prizeX
    addq.w #1,d3
.prizeX:
    move.w d3,(a2)+
    bra.w .mark
.prizeFrames:
    dc.w $0400,$0000,-8,0
    dc.w $0400,$0002,-8,0
    dc.w $0000,$0004,-4,0
    dc.w $0400,$0802,-8,0
    dc.w $0400,$0005,-8,0
    dc.w $0400,$1805,-8,0
    dc.w $0400,$0805,-8,0
    dc.w $0400,$1005,-8,0

.multi:
    movem.l a4-a6,-(sp)
    movea.l a6,a4
    movea.w art_tile(a0),a3
    movea.l mappings(a0),a5
    moveq #0,d0
    move.b mainspr_width(a0),d0
    move.w x_pos(a0),d3
    sub.w (a4),d3
    move.w d3,d1
    add.w d0,d1
    bmi.w .finishMulti
    move.w d3,d1
    sub.w d0,d1
    cmpi.w #screen_width,d1
    bge.w .finishMulti
    addi.w #spriteScreenPositionX(0),d3
    move.w y_pos(a0),d2
    sub.w 4(a4),d2
    btst #render_flags.explicit_height,d4
    beq.s .approximateMultiY
    moveq #0,d0
    move.b mainspr_height(a0),d0
    move.w d2,d1
    add.w d0,d1
    bmi.w .finishMulti
    move.w d2,d1
    sub.w d0,d1
    cmpi.w #screen_height,d1
    bge.w .finishMulti
    addi.w #spriteScreenPositionY2P(viewport),d2
    bra.s .mainFrame
.approximateMultiY:
    addi.w #32,d2
    cmpi.w #screen_height+64,d2
    bhs.s .finishMulti
    addi.w #spriteScreenPositionY2P(viewport)-32,d2
.mainFrame:
    moveq #0,d1
    move.b mainspr_mapframe(a0),d1
    beq.s .children
    add.w d1,d1
    movea.l a5,a1
    adda.w (a1,d1.w),a1
    move.w (a1)+,d1
    subq.w #1,d1
    bmi.s .children
    move.w d4,-(sp)
    jsr (ChkDrawSprite_2P).l
    move.w (sp)+,d4
.children:
    bset #render_flags.on_screen,render_flags(a0)
    lea subspr_data(a0),a6
    moveq #0,d0
    move.b mainspr_childsprites(a0),d0
    subq.w #1,d0
    bcs.s .finishMulti
.child:
    swap d0
    move.w (a6)+,d3
    sub.w (a4),d3
    addi.w #spriteScreenPositionX(0),d3
    move.w (a6)+,d2
    sub.w 4(a4),d2
    addi.w #spriteScreenPositionY2P(viewport),d2
    addq.w #1,a6
    moveq #0,d1
    move.b (a6)+,d1
    add.w d1,d1
    movea.l a5,a1
    adda.w (a1,d1.w),a1
    move.w (a1)+,d1
    subq.w #1,d1
    bmi.s .nextChild
    move.w d4,-(sp)
    jsr (ChkDrawSprite_2P).l
    move.w (sp)+,d4
.nextChild:
    swap d0
    dbf d0,.child
.finishMulti:
    movem.l (sp)+,a4-a6
    bra.w .nextObject
    if groundDedup
; Intact Obj2F even mappings are nested suffixes. Skip a suffix only
; if the larger intact object already passed culling in this viewport.
; Keep every object's visibility flag, collision and break logic.
.htzGround:
    cmpi.b #2,routine(a0)
    bne.w .ordinaryMapping
    cmpi.b #8,d1
    bhi.w .ordinaryMapping
    btst #0,d1
    bne.w .ordinaryMapping
    cmpa.l #Obj2F_MapUnc_236FA,a1
    bne.w .ordinaryMapping
    move.b d4,d0
    andi.b #3,d0
    bne.w .ordinaryMapping
    tst.w (sp)
    beq.s .groundFull
    movea.w (sp),a3
    move.w x_pos(a0),d0
    cmp.w x_pos(a3),d0
    bne.s .groundFull
    move.w art_tile(a0),d0
    cmp.w art_tile(a3),d0
    bne.s .groundFull
    moveq #0,d0
    move.b mapping_frame(a3),d0
    cmp.w d1,d0
    bhs.s .groundFull
    sub.w d1,d0
    lsl.w #2,d0
    add.w y_pos(a0),d0
    cmp.w y_pos(a3),d0
    beq.w .mark
.groundFull:
    move.w a0,(sp)
    bra.w .ordinaryMapping
    endif
    endm

    !org $3EC500
CNZSpriteSelectP1:
    cmpi.b #casino_night_zone,(Current_Zone).w
    bne.s .stock
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .stock
    tst.b (Level_started_flag).w
    bne.s CNZSpriteTop
.stock:
    jmp (BuildSprites_P1_LevelLoop).l
CNZSpriteTop:
    CNZSpriteWalker Camera_X_pos,0,0,CoopSignRenderP1_19F,BuildSprites_P1_NextLevel,0

CNZSpriteSelectP2:
    cmpi.b #casino_night_zone,(Current_Zone).w
    bne.s .stock
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .stock
    tst.b (Level_started_flag).w
    bne.s CNZSpriteBottom
.stock:
    jmp (BuildSprites_P2_LevelLoop).l
CNZSpriteBottom:
    CNZSpriteWalker Camera_X_pos_P2,screen_height,1,CoopSignRenderP2_19F,BuildSprites_P2_NextLevel,0

    if *>$3ECB00
        error "Casino sprite walkers exceed reserved ROM"
    endif

; End of each P1 group, in reverse list priority order. Both palette banks
; occupy the second half of the unused space after level object RAM.
CPZ2PriorityEnds equ LevelOnly_Object_RAM_End+$20
CPZ2PriorityGate equ LevelOnly_Object_RAM_End+$30

    !org $3F8D00
CPZ2TryWorldPriority:
    tst.b (CPZ2PriorityGate).w
    beq.w CPZ2PriorityMiss
    cmpi.w #6,d6
    blo.w CPZ2PriorityMiss
    cmpi.w #total_object_display_lists-1,d7
    beq.w CPZ2PriorityMiss
    tst.b (CPZ2PairDisabled).w
    bne.w CPZ2PriorityMiss
    tst.b (Teleport_flag).w
    bne.w CPZ2PriorityMiss
    cmpi.b #4,(Dynamic_Resize_Routine).w
    bhs.w CPZ2PriorityMiss
    cmpi.b #80,(CPZ2PairTopCounts+1).w
    bhs.w CPZ2PriorityMiss
    movem.l d0-d4/d6-d7/a0-a1/a3-a6,-(sp)
    lea (Camera_X_pos).w,a6
    move.w (a6),d3
    sub.w (Camera_X_pos_P2).w,d3
    move.w d3,d0
    addi.w #96,d0
    cmpi.w #192,d0
    bhi.w CPZ2PriorityAbort
    move.w 4(a6),d4
    sub.w (Camera_Y_pos_P2).w,d4
    move.w d4,d0
    addi.w #96,d0
    cmpi.w #192,d0
    bhi.w CPZ2PriorityAbort
    lea (CPZ2PriorityEnds).w,a1
    move.w d7,d0
    add.w d0,d0
    move.w (a1,d0.w),d2
    move.w 2(a1,d0.w),d1
    movea.w d1,a3
    sub.w d1,d2
    lsr.w #3,d2
    cmpi.w #4,d2
    blo.w CPZ2PriorityAbort
    moveq #0,d0
    move.b d5,d0
    add.w d2,d0
    cmpi.w #80,d0
    bhi.w CPZ2PriorityAbort
    move.w d2,d7
    lea 2(a4),a5
    lsr.w #1,d6
    subq.w #1,d6
.entry:
    movea.w (a5)+,a0
    move.b id(a0),d0
    beq.w .next
    cmpi.b #ObjID_WaterSurface,d0
    beq.w CPZ2PriorityAbort
    cmpi.b #ObjID_Signpost,d0
    beq.w CPZ2PriorityAbort
    cmpi.b #ObjID_BossExplosion,d0
    beq.w CPZ2PriorityAbort
    cmpi.b #ObjID_Monitor,d0
    bne.s .geometry
    move.b subtype(a0),d0
    subq.b #1,d0
    cmpi.b #1,d0
    bls.w CPZ2PriorityAbort
.geometry:
    move.b render_flags(a0),d0
    btst #render_flags.multi_sprite,d0
    bne.w CPZ2PriorityAbort
    andi.b #1<<render_flags.level_fg|1<<render_flags.level_bg,d0
    beq.w CPZ2PriorityAbort
    cmpi.w #$4000,x_pos(a0)
    bhs.w CPZ2PriorityAbort
    cmpi.w #$4000,y_pos(a0)
    bhs.w CPZ2PriorityAbort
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
    bhs.w CPZ2PriorityAbort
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
    bhs.w CPZ2PriorityAbort
    bra.s .next
.yOutside:
    add.w d4,d2
    cmp.w d1,d2
    blo.w CPZ2PriorityAbort
    bra.s .next
.xOutside:
    add.w d3,d2
    cmp.w d1,d2
    blo.w CPZ2PriorityAbort
.next:
    dbf d6,.entry
    move.w d7,d6
    subq.w #1,d6
    tst.w d3
    beq.s .copy
    movea.l a3,a5
    move.w d6,d7
.checkX:
    cmpi.w #1,6(a5)
    beq.s CPZ2PriorityAbort
    addq.l #8,a5
    dbf d7,.checkX
.copy:
    ; The first old link was the P1 prefix plus one. Rebase the links
    ; together with Y, preserving priority, art, clipping and X wrapping.
    moveq #0,d1
    move.b d5,d1
    addq.w #1,d1
    moveq #0,d2
    move.b 3(a3),d2
    sub.w d2,d1
    ext.l d1
    addi.w #screen_height,d4
    swap d4
    clr.w d4
    add.l d1,d4
    movea.l a3,a0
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
    movem.l (sp)+,d0-d4/d6-d7/a0-a1/a3-a6
    ori #1,ccr
    rts
CPZ2PriorityAbort:
    movem.l (sp)+,d0-d4/d6-d7/a0-a1/a3-a6
CPZ2PriorityMiss:
    andi #$FE,ccr
    rts

    if *>$3F9100
        error "CPZ2 paired sprite priorities exceed reserved space"
    endif

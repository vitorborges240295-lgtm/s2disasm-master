    !org $3F8700
CPZ2RunCourseObjects:
    jsr (CPZ2UseGateRingRenderer).l
    bcc.s .native
    tst.b (Teleport_flag).w
    bne.s .native
    lea (Object_RAM).w,a0
    move.w #(LevelOnly_Object_RAM_End-Object_RAM)/object_size-1,d7
    moveq #0,d0
.scan:
    move.b (a0),d0
    lea next_object(a0),a0
    dbne d7,.scan
    beq.s .done
    lea -next_object(a0),a0
    moveq #0,d1
    lea .lookup(pc),a1
    move.b (a1,d0.w),d1
    beq.s .stockDispatch
    jsr .special(pc,d1.w)
    bra.s .advance
.stockDispatch:
    add.w d0,d0
    add.w d0,d0
    lea (Obj_Index-4).l,a1
    movea.l (a1,d0.w),a1
    jsr (a1)
.advance:
    moveq #0,d0
    lea next_object(a0),a0
    dbf d7,.scan
.done:
    rts
.native:
    jmp (RunObjects).l
.special:
    nop
.monitor:
    jmp (CPZ1MonitorCollision).l
.stairs:
    bra.w CPZ2CourseStairs
.block:
    bra.w CPZ2CourseBlock
.lookup:
    rept $26
    dc.b 0
    endm
    dc.b .monitor-.special
    rept $6B-$26-1
    dc.b 0
    endm
    dc.b .block-.special
    rept $78-$6B-1
    dc.b 0
    endm
    dc.b .stairs-.special
    rept $FF-$78
    dc.b 0
    endm
    even

CPZ2CourseStairs:
    cmpi.b #4,routine(a0)
    beq.s .place
    cmpi.b #2,routine(a0)
    bne.s .native
    moveq #0,d0
    move.b subtype(a0),d0
    andi.w #7,d0
    add.w d0,d0
    lea (Obj78_Types).l,a1
    move.w (a1,d0.w),d1
    jsr (a1,d1.w)
.place:
    movea.l objoff_3C(a0),a2
    moveq #0,d0
    move.b objoff_2F(a0),d0
    move.w (a2,d0.w),d0
    add.w objoff_32(a0),d0
    move.w d0,y_pos(a0)
    moveq #0,d1
    move.b width_pixels(a0),d1
    addi.w #11,d1
    bsr.s CPZ2CouldTouchSolid
    bcc.s .display
    moveq #$10,d2
    moveq #$11,d3
    move.w x_pos(a0),d4
    jsr (SolidObject).l
    swap d6
    or.b d6,objoff_2E(a2)
.display:
    jmp (DisplaySprite).l
.native:
    jmp (Obj78).l

CPZ2CourseBlock:
    cmpi.b #2,routine(a0)
    bne.s .native
    move.w x_pos(a0),-(sp)
    moveq #0,d0
    move.b subtype(a0),d0
    andi.w #$F,d0
    add.w d0,d0
    lea (Obj6B_Types).l,a1
    move.w (a1,d0.w),d1
    jsr (a1,d1.w)
    move.w (sp)+,d4
    tst.b render_flags(a0)
    bpl.s .display
    moveq #0,d1
    move.b width_pixels(a0),d1
    addi.w #11,d1
    bsr.s CPZ2CouldTouchSolid
    bcc.s .display
    moveq #0,d2
    move.b y_radius(a0),d2
    move.w d2,d3
    addq.w #1,d3
    jsr (SolidObject).l
.display:
    jmp (DisplaySprite).l
.native:
    jmp (Obj6B).l

; Preserve all standing and pushing transitions. For unoccupied solids,
; a collision cannot occur when both players miss the native X interval.
CPZ2CouldTouchSolid:
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.s .touch
    tst.b render_flags(a0)
    bpl.s .miss
    move.w x_pos(a0),d3
    sub.w d1,d3
    move.w d1,d2
    add.w d2,d2
    move.w (MainCharacter+x_pos).w,d0
    sub.w d3,d0
    cmp.w d2,d0
    bls.s .touch
    move.w (Sidekick+x_pos).w,d0
    sub.w d3,d0
    cmp.w d2,d0
    bls.s .touch
.miss:
    andi #$FE,ccr
    rts
.touch:
    ori #1,ccr
    rts
    if *>$3F8B00
        error "CPZ2 course object code exceeds reserved space"
    endif

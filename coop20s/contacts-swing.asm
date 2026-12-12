    !org ARZSwingNativeGeometry
    jmp (ARZSwingGeometry).l
    nop

    !org $3F7400
ARZSwingGeometry:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    bne.w .native
    tst.w (Two_player_mode).w
    beq.w .native
    jsr (CalcSine).l
    move.w objoff_38(a0),d2
    move.w objoff_3A(a0),d3
    moveq #0,d6
    movea.l objoff_30(a0),a1
    move.b mainspr_childsprites(a1),d6
    subq.w #1,d6
    bcs.s .done
    swap d0
    swap d1
    asr.l #4,d0
    asr.l #4,d1

    ; Add the fixed-point origin once. Extract the integer components
    ; without stacking and restoring both accumulators for each link.
    movem.l d2-d3,-(sp)
    moveq #0,d4
    moveq #0,d5
    move.w d2,d4
    move.w d3,d5
    swap d4
    swap d5
    lea subspr_data(a1),a2
.link:
    move.l d5,d3
    swap d3
    move.w d3,(a2)+
    move.l d4,d2
    swap d2
    move.w d2,(a2)+
    add.l d0,d4
    add.l d1,d5
    addq.w #next_subspr-4,a2
    dbf d6,.link

    movem.l (sp)+,d2-d3
    move.w sub6_x_pos(a1),d2
    move.w sub6_y_pos(a1),d3
    swap d5
    move.w d5,sub6_x_pos(a1)
    swap d5
    swap d4
    move.w d4,sub6_y_pos(a1)
    swap d4
    move.w d2,x_pos(a1)
    move.w d3,y_pos(a1)
    asr.l #1,d0
    asr.l #1,d1
    add.l d0,d4
    add.l d1,d5
    swap d4
    swap d5
    move.w d4,y_pos(a0)
    move.w d5,x_pos(a0)
.done:
    rts
.native:
    jsr (CalcSine).l
    move.w objoff_38(a0),d2
    jmp (ARZSwingNativeResume).l

    if *>$3F7800
        error "ARZ swing geometry exceeds its ROM reserve"
    endif

; Casino Night 2P ring prizes in flight. Update both 16.16 positions
; with the native subtraction and rounding, and run animation zero
; directly. Prize creation, countdown expiry and ring awards stay in
; the original code. Other animation states use the original path.
    !org ObjDC_Main
    jmp (CNZSlotRing).l

    !org $3F6700
CNZSlotRing:
    cmpi.b #casino_night_zone,(Current_Zone).w
    bne.w .native
    tst.w (Two_player_mode).w
    beq.w .native
    cmpi.w #1,casino_prize_display_delay(a0)
    bls.w .native
    tst.w anim(a0)
    bne.w .native
    cmpi.b #4,anim_frame(a0)
    bhi.w .native

    ; The prize's two fixed-point positions are followed by the two
    ; integer machine positions, in X then Y order.
    movem.l casino_prize_x_pos(a0),d0-d2
    move.l d2,d3
    clr.w d3
    swap d2
    clr.w d2

    move.l d0,d4
    sub.l d3,d4
    asr.l #4,d4
    sub.l d4,d0
    move.l d1,d4
    sub.l d2,d4
    asr.l #4,d4
    sub.l d4,d1

    movem.l d0-d1,casino_prize_x_pos(a0)
    swap d0
    move.w d0,x_pos(a0)
    swap d1
    move.w d1,y_pos(a0)

    ; Ani_objDC frame 0: 1,0,1,2,3,$FF. The native animation only
    ; applies the orientation to the sprite when its frame changes.
    subq.b #1,anim_frame_duration(a0)
    bpl.s .countdown
    moveq #0,d0
    move.b anim_frame(a0),d0
    cmpi.b #4,d0
    bne.s .setFrame
    moveq #0,d0
    clr.b anim_frame(a0)
.setFrame:
    move.b d0,mapping_frame(a0)
    move.b #1,anim_frame_duration(a0)
    addq.b #1,anim_frame(a0)
    move.b status(a0),d1
    andi.b #3,d1
    andi.b #$FC,render_flags(a0)
    or.b d1,render_flags(a0)
.countdown:
    subq.w #1,casino_prize_display_delay(a0)
    cmpi.b #3,priority(a0)
    bne.s .display
    lea (Object_Display_Lists+3*object_display_list_size).w,a1
    cmpi.w #object_display_list_size-2,(a1)
    bhs.s .done
    addq.w #2,(a1)
    adda.w (a1),a1
    move.w a0,(a1)
.done:
    rts
.display:
    jmp (DisplaySprite).l
.native:
    moveq #0,d1
    move.w casino_prize_machine_x_pos(a0),d1
    jmp (ObjDC_Main+6).l

    if *>$3F6900
        error "CNZ slot ring code exceeds reserved ROM"
    endif

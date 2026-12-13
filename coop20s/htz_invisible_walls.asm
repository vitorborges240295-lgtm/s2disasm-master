; Hill Top Act 2's invisible solids still run the original contacts
; for any rider, push or player who could reach their vertical bounds.
    !org Obj74_Main
    jmp (HTZInvisibleWall).l

    !org $3EDE80
HTZInvisibleWall:
    cmpi.w #hill_top_zone_act_2,(Current_ZoneAndAct).w
    bne.s .stock
    tst.w (Two_player_mode).w
    beq.s .stock
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.s .stock
    tst.b (MainCharacter+y_radius).w
    bmi.s .stock
    tst.b (Sidekick+y_radius).w
    bmi.s .stock

    ; A nonnegative signed player radius is at most 127. The native
    ; overlap check also shifts the bounding box upward by four pixels.
    moveq #0,d2
    move.b y_radius(a0),d2
    addi.w #132,d2
    move.w y_pos(a0),d3
    sub.w d2,d3
    add.w d2,d2
    move.w (MainCharacter+y_pos).w,d0
    sub.w d3,d0
    andi.w #$7FF,d0
    cmp.w d2,d0
    blo.s .stock
    move.w (Sidekick+y_pos).w,d0
    sub.w d3,d0
    andi.w #$7FF,d0
    cmp.w d2,d0
    blo.s .stock
    rts
.stock:
    moveq #0,d1
    move.b width_pixels(a0),d1
    jmp (Obj74_Main+6).l

    if *>$3EDF80
        error "Hill Top invisible wall code exceeds its ROM reserve"
    endif

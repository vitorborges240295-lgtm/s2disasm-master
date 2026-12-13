; Outside either player's landing width, a seesaw with no rider
; can finish without visiting the sloped-platform landing routine.
    !org Obj14_UpdateMappingAndCollision+4
    jmp (HTZSeesawContact).l

    !org $3EDA00
HTZSeesawContact:
    cmpi.w #hill_top_zone_act_1,(Current_ZoneAndAct).w
    bne.s .stock
    tst.w (Two_player_mode).w
    beq.s .stock
    move.b status(a0),d0
    andi.b #standing_mask,d0
    bne.s .stock
    moveq #0,d1
    move.b width_pixels(a0),d1
    move.w x_pos(a0),d2
    sub.w d1,d2
    add.w d1,d1
    move.w (MainCharacter+x_pos).w,d0
    sub.w d2,d0
    cmp.w d1,d0
    blo.s .stock
    move.w (Sidekick+x_pos).w,d0
    sub.w d2,d0
    cmp.w d1,d0
    blo.s .stock
    rts
.stock:
    lea (byte_21C8E).l,a2
    jmp (Obj14_UpdateMappingAndCollision+10).l

    if *>$3EDB00
        error "Hill Top seesaw contact exceeds its ROM reserve"
    endif

; Keep the original contact path whenever either player can touch
; stationary spikes or has an existing push or standing flag.
    !org Obj36
    jmp (HTZStaticSpikes).l

    !org $3EE300
HTZStaticSpikes:
    cmpi.w #hill_top_zone_act_1,(Current_ZoneAndAct).w
    bne.s .stock
    tst.w (Two_player_mode).w
    beq.s .stock
    tst.b subtype(a0)
    bne.s .stock
    move.b routine(a0),d0
    cmpi.b #2,d0
    beq.s .checkContact
    cmpi.b #4,d0
    beq.s .checkContact
    cmpi.b #6,d0
    bne.s .stock
.checkContact:
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.s .stock
    tst.b render_flags(a0)
    bpl.s .draw
    moveq #0,d1
    move.b width_pixels(a0),d1
    addi.w #11,d1
    move.w x_pos(a0),d2
    sub.w d1,d2
    add.w d1,d1
    move.w (MainCharacter+x_pos).w,d0
    sub.w d2,d0
    cmp.w d1,d0
    bls.s .stock
    move.w (Sidekick+x_pos).w,d0
    sub.w d2,d0
    cmp.w d1,d0
    bls.s .stock
.draw:
    jmp (DisplaySprite).l
.stock:
    moveq #0,d0
    move.b routine(a0),d0
    jmp (Obj36+6).l

    if *>$3EE400
        error "Hill Top stationary spikes exceed reserved ROM space"
    endif

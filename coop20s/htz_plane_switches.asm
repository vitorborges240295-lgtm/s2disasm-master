; Keep the native plane and priority transition whenever either player
; crosses the trigger. Stable side flags need no state update.
    !org Obj03
    jmp (HTZCheckPlaneSwitch).l

    !org $3EDF80
HTZCheckPlaneSwitch:
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .stock
    tst.w (Two_player_mode).w
    beq.s .stock
    cmpi.b #2,routine(a0)
    beq.s .horizontal
    cmpi.b #4,routine(a0)
    bne.s .stock
    move.w y_pos(a0),d1
    cmp.w (MainCharacter+y_pos).w,d1
    sls d2
    neg.b d2
    cmp.b planeswitch_p1_flag(a0),d2
    bne.s .stock
    cmp.w (Sidekick+y_pos).w,d1
    bra.s .secondPlayer
.horizontal:
    move.w x_pos(a0),d1
    cmp.w (MainCharacter+x_pos).w,d1
    sls d2
    neg.b d2
    cmp.b planeswitch_p1_flag(a0),d2
    bne.s .stock
    cmp.w (Sidekick+x_pos).w,d1
.secondPlayer:
    sls d2
    neg.b d2
    cmp.b planeswitch_p2_flag(a0),d2
    bne.s .stock
    rts
.stock:
    moveq #0,d0
    move.b routine(a0),d0
    jmp (Obj03+6).l

    if *>$3EE080
        error "Hill Top plane switch path exceeds its ROM reserve"
    endif

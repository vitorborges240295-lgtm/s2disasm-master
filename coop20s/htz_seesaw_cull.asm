; Reuse the exact viewport check after the seesaw and its ball have
; completed their logic. This jump table entry belongs only to Obj14.
    !org JmpTo_MarkObjGone2
    jmp (HTZDrawSeesaw).l

    !org $3EE080
HTZDrawSeesaw:
    cmpi.w #hill_top_zone_act_1,(Current_ZoneAndAct).w
    bne.s .stock
    tst.w (Two_player_mode).w
    beq.s .stock
    jmp (HTZCavePlatform.draw).l
.stock:
    jmp (MarkObjGone2).l

    if *>$3EE100
        error "Hill Top seesaw display code exceeds its ROM reserve"
    endif

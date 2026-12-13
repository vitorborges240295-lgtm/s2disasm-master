; Keep native ring, lava and boss setup. Use the verified direct-miss
; object scan for the two normal 2P Hill Top controller hitboxes.
    !org $46980
    jmp (HTZTouchDispatch).l
    nop

    !org $3EE400
HTZTouchDispatch:
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .native
    tst.w (Two_player_mode).w
    beq.s .native
    cmpi.w #15,d2
    blo.s .native
    cmpi.w #65511,d2
    bhi.s .native
    jmp (Group0).l
.native:
    jmp (CoopFPS_TouchFull).l

    if *>$3EE480
        error "Hill Top contact dispatch exceeds ROM reserve"
    endif

; Casino Night uses the standard 2P Plane A name tables and interlaced
; block rows. Reuse the live faster strip writer for the ordinary scroll
; flags. The two complete redraw paths remain at their native call sites.
    !org Draw_FG
    jmp (CNZForegroundP1).l
    !org Draw_FG_P2
    jmp (CNZForegroundP2).l

    !org $3EB200
CNZForegroundP1:
    cmpi.b #casino_night_zone,(Current_Zone).w
    bne.s .native
    tst.w (Two_player_mode).w
    beq.s .native
    tst.b (Level_started_flag).w
    beq.s .native
    jmp (ARZForegroundFromFlags).l
.native:
    jmp (ARZFGP1_19L).l

CNZForegroundP2:
    cmpi.b #casino_night_zone,(Current_Zone).w
    bne.s .native
    tst.w (Two_player_mode).w
    beq.s .native
    tst.b (Level_started_flag).w
    beq.s .native
    jmp (ARZForegroundFromFlags).l
.native:
    jmp (ARZFGP2_19L).l

    shared Draw_FG,Draw_FG_P2

    if *>$3EB300
        error "CNZ foreground dispatch exceeds reserved ROM"
    endif

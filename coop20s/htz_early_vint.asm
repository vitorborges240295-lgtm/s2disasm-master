; Publish the upper sprite table before the ordinary VBlank deadline
; while Hill Top 2P Act 2 is building the lower one. The common arm
; checks keep the regular path for unbounded queues or raster work.
    !org CoopSelectMainLoop.stock
    jmp (HTZEnterLevel).l
    !org Level_MainLoop
    jmp (HTZStartTick).l
    !org BuildSprites_P2
    jmp (HTZBeginBottom).l
    !org SatFinish17M
    jmp (HTZFinishBottom).l
    !org $868
    jsr (HTZCommitTop).l

    !org $3E9600
HTZEnterLevel:
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .native
    tst.w (Two_player_mode).w
    beq.s .native
    clr.b (CNZEarlyState).w
.native:
    jmp (CNZEnterLevel).l

HTZStartTick:
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .native
    jmp (CNZStartTick+8).l
.native:
    jmp (CNZStartTick).l

HTZBeginBottom:
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .native
    jmp (CNZBeginBottom+8).l
.native:
    jmp (CNZBeginBottom).l

HTZFinishBottom:
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s HTZFinishNative
    jsr (CoopAirSatP2_16WS).l
    jsr (SatFinish17M+6).l
HTZReadyBottom:
    jmp (CNZReadyBottom+8).l
HTZFinishNative:
    jmp (CNZFinishBottom).l

HTZCommitTop:
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .native
    jmp (CNZCommitTop+8).l
.native:
    jmp (CNZCommitTop).l

    shared HTZBeginBottom,HTZReadyBottom
    if *>$3E9800
        error "Hill Top scheduler exceeds reserved ROM"
    endif

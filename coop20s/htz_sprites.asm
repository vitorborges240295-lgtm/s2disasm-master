; Hill Top 2P uses the same priority walk as Casino Night. Keep the
; original special mapping and native multidraw dispatch, particularly
; for the Hill Top boss. Only select this during live gameplay.
    !org CNZSpriteSelectP1.stock
    jmp (HTZSpriteSelectP1).l
    !org CNZSpriteSelectP2.stock
    jmp (HTZSpriteSelectP2).l

    !org $3ED000
HTZSpriteSelectP1:
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .stock
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .stock
    tst.b (Level_started_flag).w
    bne.s HTZSpriteTop
.stock:
    jmp (BuildSprites_P1_LevelLoop).l

HTZSpriteTop:
    CNZSpriteWalker Camera_X_pos,0,0,CoopSignRenderP1_19F,BuildSprites_P1_NextLevel,1

HTZSpriteSelectP2:
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .stock
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .stock
    tst.b (Level_started_flag).w
    bne.s HTZSpriteBottom
.stock:
    jmp (BuildSprites_P2_LevelLoop).l

HTZSpriteBottom:
    CNZSpriteWalker Camera_X_pos_P2,screen_height,1,CoopSignRenderP2_19F,BuildSprites_P2_NextLevel,1

    if *>$3ED800
        error "Hill Top sprite walkers exceed reserved ROM"
    endif

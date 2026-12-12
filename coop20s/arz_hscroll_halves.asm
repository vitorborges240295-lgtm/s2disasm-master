; Replace arz_hscroll_dma.asm. Each segment depends on its own camera X
; and background world Y. P2 starts at entry 108 and owns the tail over
; the four entries it overwrites in the P1 producer.
    !org Vint_Level.arzVBlankDone16TF
    jmp (ARZMaybeUploadHScroll).l

    !org $3F7340
ARZMaybeUploadHScroll:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    bne.w .upload
    tst.w (Two_player_mode).w
    beq.w .upload
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .upload
    tst.b (Level_started_flag).w
    beq.s .upload
    tst.w (Game_paused).w
    bne.s .upload
    tst.b (Teleport_timer).w
    bne.s .upload
    tst.b (Screen_redraw_flag).w
    bne.s .upload
    ; A preceding legacy constant-HScroll mode needs its stock reset.
    tst.w ($FFFFE7D8).w
    bne.s .upload
    move.l d0,-(sp)
    move.w (Camera_X_pos).w,d0
    cmp.w (Camera_RAM_copy).w,d0
    bne.s .dirtyTop
    move.w (Camera_BG_Y_pos).w,d0
    cmp.w (Camera_BG_copy+4).w,d0
    bne.s .dirtyTop
    move.w (Camera_X_pos_P2).w,d0
    cmp.w (Camera_P2_copy).w,d0
    bne.s .onlyBottom
    move.w (Camera_BG_Y_pos_P2).w,d0
    cmp.w (Camera_P2_copy+12).w,d0
    bne.s .onlyBottom
    move.l (sp)+,d0
.neither:
    jmp (Vint_Level.arzVBlankDone16TF+6).l
.onlyBottom:
    move.l (sp)+,d0
    jmp (ARZScrollBottomOnly).l
.dirtyTop:
    move.w (Camera_X_pos_P2).w,d0
    cmp.w (Camera_P2_copy).w,d0
    bne.s .restore
    move.w (Camera_BG_Y_pos_P2).w,d0
    cmp.w (Camera_P2_copy+12).w,d0
    bne.s .restore
    move.l (sp)+,d0
    jmp (ARZScrollTopOnly).l
.restore:
    move.l (sp)+,d0
.upload:
    jsr ($3424F2).l
    jmp (Vint_Level.arzVBlankDone16TF+6).l

    if *>$3F7400
        error "ARZ HScroll DMA selector exceeds reserved ROM"
    endif

ARZScrollTopBytes equ 108*4
ARZScrollBottomBytes equ VRAM_Horiz_Scroll_Table_Size-ARZScrollTopBytes
ARZScrollNeither equ ARZMaybeUploadHScroll.neither

    !org $3F9A00
ARZScrollTopOnly:
    dma68kToVDP Horiz_Scroll_Buf,VRAM_Horiz_Scroll_Table,ARZScrollTopBytes,VRAM
    jmp (Vint_Level.arzVBlankDone16TF+6).l
ARZScrollBottomOnly:
    dma68kToVDP Horiz_Scroll_Buf+ARZScrollTopBytes,VRAM_Horiz_Scroll_Table+ARZScrollTopBytes,ARZScrollBottomBytes,VRAM
    jmp (Vint_Level.arzVBlankDone16TF+6).l

    shared ARZScrollNeither,ARZScrollTopOnly,ARZScrollBottomOnly
    if *>$3F9B00
        error "ARZ HScroll segment transfers exceed reserved ROM"
    endif

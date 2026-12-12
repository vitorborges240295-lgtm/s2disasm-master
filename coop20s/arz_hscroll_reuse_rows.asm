; ARZ split parallax always gives scanlines 108 onward to P2. The top
; producer need not rewrite the four entries supplied by the lower one.
; Keep the last complete RAM segment if its camera inputs are unchanged.
    !org ARZ2P_FillRows_16RW
    jmp (ARZMaybeFillRows).l

    !org $3F9B00
ARZMaybeFillRows:
    cmpa.w #Horiz_Scroll_Buf,a1
    bne.s .checkBottomAddress
    move.w #108-1,d2
.active:
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .native
    tst.b (Level_started_flag).w
    beq.s .native
    tst.w (Game_paused).w
    bne.s .native
    tst.b (Teleport_timer).w
    bne.s .native
    tst.b (Screen_redraw_flag).w
    bne.s .native
    tst.w ($FFFFE7D8).w
    bne.s .native
    cmpa.w #Horiz_Scroll_Buf,a1
    bne.s .bottom
    move.w (Camera_X_pos).w,d5
    cmp.w (Camera_RAM_copy).w,d5
    bne.s .native
    move.w (Camera_BG_Y_pos).w,d5
    cmp.w (Camera_BG_copy+4).w,d5
    bne.s .native
.topKept:
    rts
.bottom:
    move.w (Camera_X_pos_P2).w,d5
    cmp.w (Camera_P2_copy).w,d5
    bne.s .native
    move.w (Camera_BG_Y_pos_P2).w,d5
    cmp.w (Camera_P2_copy+12).w,d5
    bne.s .native
.bottomKept:
    rts
.checkBottomAddress:
    cmpa.w #Horiz_Scroll_Buf+108*4,a1
    beq.s .active
.native:
    jmp (ARZFill16WC).l

ARZScrollKeptTop equ ARZMaybeFillRows.topKept
ARZScrollKeptBottom equ ARZMaybeFillRows.bottomKept
    shared ARZScrollKeptTop,ARZScrollKeptBottom
    if *>$3F9C00
        error "ARZ HScroll segment fill exceeds reserved ROM"
    endif

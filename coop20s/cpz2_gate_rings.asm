    !org $3F9200
CPZ2RingWorldTop:
    bsr.w CPZ2UseGateRingRenderer
    bcc.s .stock
    st.b (CPZ2PriorityGate).w
    jsr (ARZSignTopBack19N).l
    moveq #0,d4
    move.l #$1D80F01,(a2)+
    move.l #1,(a2)+
    move.l #$1D80F02,(a2)+
    clr.l (a2)+
    jsr (BuildHUD_P1).l
    lea (Camera_X_pos).w,a3
    if fixBugs
    move.w #spriteScreenPositionY2P(-8),d6
    else
    move.w #spriteScreenPositionY(-8),d6
    endif
    movea.w (Ring_start_addr).w,a0
    movea.w (Ring_end_addr).w,a4
    bsr.w CPZ2BuildRings
    jmp (CPZ2BuildP1).l
.stock:
    clr.b (CPZ2PriorityGate).w
    jmp (BuildSprites).l

CPZ2RingWorldBottom:
    bsr.w CPZ2UseGateRingRenderer
    bcc.s .stock
    jsr (SatBottomBack17M).l
    moveq #0,d5
    moveq #0,d4
    jsr (BuildHUD_P2).l
    lea (Camera_X_pos_P2).w,a3
    if fixBugs
    move.w #spriteScreenPositionY2P(screen_height-8),d6
    else
    move.w #spriteScreenPositionY(screen_height-8),d6
    endif
    movea.w (Ring_start_addr_P2).w,a0
    movea.w (Ring_end_addr_P2).w,a4
    bsr.w CPZ2BuildRings
    jmp (CPZ2BuildP2).l
.stock:
    jmp (SatBottomBackStock17M).l

CPZ2UseGateRingRenderer:
    tst.b (Level_started_flag).w
    beq.s .fallback
    move.w (Camera_X_pos).w,d0
    subi.w #$0C00,d0
    cmpi.w #$0640,d0
    blo.s .same
    move.w (Camera_X_pos_P2).w,d0
    subi.w #$0C00,d0
    cmpi.w #$0640,d0
    bhs.s .fallback
.same:
    ori #1,ccr
    rts
.fallback:
    andi #$FE,ccr
    rts

CPZ2BuildRings:
    cmpa.l a0,a4
    beq.s .done
    move.w #128,d0
    sub.w (a3),d0
    movea.w d0,a5
    movea.w 4(a3),a6
    moveq #0,d7
    move.b (Rings_anim_frame).w,d7
    lsl.w #2,d7
    lea CPZ2RingPieces(pc),a1
.loop:
    ; Preserve the existing interlace renderer's legacy fallback after
    ; the first 32 total pieces, including its native clipping behavior.
    cmpi.b #32,d5
    bhs.s .native
    tst.w (a0)
    bmi.s .next
    move.w 4(a0),d2
    sub.w a6,d2
    addq.w #8,d2
    andi.w #$7FF,d2
    cmpi.w #$F0,d2
    bhs.s .next
    move.w 2(a0),d3
    add.w a5,d3
    move.w d3,d0
    subi.w #120,d0
    cmpi.w #336,d0
    bhs.s .next
    moveq #0,d1
    move.b 1(a0),d1
    beq.s .spinning
    lsl.w #2,d1
    bra.s .piece
.spinning:
    move.w d7,d1
.piece:
    cmpi.w #28,d1
    bhi.s .native
    add.w d6,d2
    addi.w #120,d2
    move.w d2,(a2)+
    move.b CPZ2RingSizes(pc,d1.w),(a2)+
    addq.b #1,d5
    move.b d5,(a2)+
    move.l (a1,d1.w),d0
    add.w d3,d0
    move.l d0,(a2)+
.next:
    addq.w #6,a0
    cmpa.l a0,a4
    bne.s .loop
.done:
    rts
.native:
    jmp (BuildRings_2P_Loop).l
CPZ2RingTile equ make_art_tile_2p(ArtTile_ArtNem_Ring,1,0)
CPZ2RingPieces:
    dc.w CPZ2RingTile,-8
    dc.w CPZ2RingTile+2,-8
    dc.w CPZ2RingTile+4,-4
    dc.w CPZ2RingTile+$802,-8
    dc.w CPZ2RingTile+5,-8
    dc.w CPZ2RingTile+$1805,-8
    dc.w CPZ2RingTile+$805,-8
    dc.w CPZ2RingTile+$1005,-8
CPZ2RingSizes:
    dc.l $04000000,$04000000,0,$04000000
    dc.l $04000000,$04000000,$04000000,$04000000

    if *>$3F9500
        error "CPZ2 ring sprite code exceeds reserved space"
    endif

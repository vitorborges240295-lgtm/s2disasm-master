; 20T - global variable-size SAT DMA + lossless ARZ adjacent-bank DMA + CPZ CRAM.
; All changes are in the 2P paths. No object layout/physics/ring changes.
; The 20S layout and all existing recovery overlays must remain intact.
; Two spare bytes already cleared by SatClear17M (page flags + 2 spare).
Coop20T_TopCount0 equ Sprite_Table_End+2
Coop20T_TopCount1 equ Sprite_Table_End+3

; Replace only the old tail jump. Original caller expects compare d5,80 CCR.
	!org CoopSuperHudLast16ZX
    jmp (Coop20T_TopPublish).l
; Extend existing bottom count capture to all 2P stages.
	!org ARZSignPublish19J
    jmp (Coop20T_BottomPublish).l
; New transfer functions keep full-DMA fallback for non-gameplay/invalid counts.
	!org SatTopFront17M
    jmp (Coop20T_TopFront).l
	!org SatBottomFront17M
    jmp (Coop20T_BottomFront).l
; Use the already proven straight-line ARZ palette transfer in CPZ too.
	!org CPZ16HD_CopyCRAM
    jmp (Coop20T_CopyCRAM).l
; Replace only entry to bank streamer, no other call sites changed.
	!org ARZ2P_StreamBanks_16SU
    jmp (Coop20T_StreamBanks).l

	!org $3D9000
Coop20T_TopPublish:
    jsr (CoopAirSatP1_16WS).l
    move.l d0,-(sp)
    move.w a2,d0
    tst.b (SatPage17M).w
    beq.s .page1
    subi.w #Sprite_Table&$FFFF,d0
    bsr.w Coop20T_Count
    move.b d0,(Coop20T_TopCount0).w
    bra.s .done
.page1:
    subi.w #SatAltTop17M&$FFFF,d0
    bsr.w Coop20T_Count
    move.b d0,(Coop20T_TopCount1).w
.done:
    move.l (sp)+,d0
    cmpi.b #80,d5
    rts

Coop20T_BottomPublish:
    tst.w (Two_player_mode).w
    beq.s .publish
    move.l d0,-(sp)
    move.w a2,d0
    tst.b (SatPage17M).w
    beq.s .page1
    subi.w #Sprite_Table_P2&$FFFF,d0
    bsr.w Coop20T_Count
    move.b d0,(ARZSignCount0_19J).w
    bra.s .done
.page1:
    subi.w #SatAltBottom17M&$FFFF,d0
    bsr.w Coop20T_Count
    move.b d0,(ARZSignCount1_19J).w
.done:
    move.l (sp)+,d0
.publish:
    st.b (SatPending17M).w
    rts

; Include the zero-link terminator. Reject unaligned/out-of-range pointers.
Coop20T_Count:
    cmpi.w #$280,d0
    bhs.s .full
    ; a2 must point on an 8-byte entry. Invalid => full upload.
    btst #0,d0
    bne.s .full
    btst #1,d0
    bne.s .full
    btst #2,d0
    bne.s .full
    lsr.w #3,d0
    addq.w #1,d0
    rts
.full:
    moveq #80,d0
    rts

; Only committed SAT during ordinary gameplay. No new data in menus/fades.
; d0,d1 preserved; a5 remains the control port, like original DMA macro.
Coop20T_TopFront:
    tst.w (Two_player_mode).w
    beq.w .stock
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .full
    tst.b (Level_started_flag).w
    beq.s .full
    movem.l d0-d1,-(sp)
    moveq #0,d0
    tst.b (SatPage17M).w
    bne.s .page1
    move.b (Coop20T_TopCount0).w,d0
    move.l #(($9600|((Sprite_Table>>9)&$FF))<<16)|($9500|((Sprite_Table>>1)&$FF)),d1
    bra.s .short
.page1:
    move.b (Coop20T_TopCount1).w,d0
    move.l #(($9600|((SatAltTop17M>>9)&$FF))<<16)|($9500|((SatAltTop17M>>1)&$FF)),d1
.short:
    bsr.w Coop20T_SatDMA
    movem.l (sp)+,d0-d1
    rts
.full:
    tst.b (SatPage17M).w
    beq.w .stock
    dma68kToVDP SatAltTop17M,VRAM_Sprite_Attribute_Table,VRAM_Sprite_Attribute_Table_Size,VRAM
    rts
.stock:
    jmp (SatTopStock17M).l

Coop20T_BottomFront:
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .full
    tst.b (Level_started_flag).w
    beq.s .full
    movem.l d0-d1,-(sp)
    moveq #0,d0
    tst.b (SatPage17M).w
    bne.s .page1
    move.b (ARZSignCount0_19J).w,d0
    move.l #(($9600|((Sprite_Table_P2>>9)&$FF))<<16)|($9500|((Sprite_Table_P2>>1)&$FF)),d1
    bra.s .short
.page1:
    move.b (ARZSignCount1_19J).w,d0
    move.l #(($9600|((SatAltBottom17M>>9)&$FF))<<16)|($9500|((SatAltBottom17M>>1)&$FF)),d1
.short:
    bsr.w Coop20T_SatDMA
    movem.l (sp)+,d0-d1
    rts
.full:
    tst.b (SatPage17M).w
    beq.s .stock
    dma68kToVDP SatAltBottom17M,VRAM_Sprite_Attribute_Table,VRAM_Sprite_Attribute_Table_Size,VRAM
    rts
.stock:
    dma68kToVDP Sprite_Table_P2,VRAM_Sprite_Attribute_Table,VRAM_Sprite_Attribute_Table_Size,VRAM
    rts

; d0=entries including terminator, d1=packed DMA source regs 96/95.
; RAM source high register $977F is common to all four SAT buffers.
; For large/unknown counts prefer the full-size transfer: the tiny savings
; near 80 entries would not pay for the dynamic length setup.
Coop20T_SatDMA:
    lea (VDP_control_port).l,a5
    tst.w d0
    beq.s .full
    cmpi.w #56,d0
    bhs.s .full
    lsl.w #2,d0
    ori.w #$9300,d0
    move.w #$9400,(a5)
    move.w d0,(a5)
    bra.s .source
.full:
    move.l #$94019340,(a5)
.source:
    move.l d1,(a5)
    move.w #$977F,(a5)
    move.w #((vdpComm(VRAM_Sprite_Attribute_Table,VRAM,DMA)>>16)&$FFFF),(a5)
    move.w #(vdpComm(VRAM_Sprite_Attribute_Table,VRAM,DMA)&$FFFF),(DMA_data_thunk).w
    move.w (DMA_data_thunk).w,(a5)
    rts

Coop20T_CopyCRAM:
    lea (VDP_data_port).l,a1
    move.l #vdpComm($0000,CRAM,WRITE),VDP_control_port-VDP_data_port(a1)
    rept 32
    move.l (a0)+,(a1)
    endm
    rts

; ARZ: identical result to the full bank, but use a precomputed contiguous
; byte interval covering every changed word for adjacent sectors. Full
; fallback on initial load, jumps, boundaries and unprofitable transitions.
Coop20T_StreamBanks:
    movem.l d0-d7/a0-a6,-(sp)
    jsr (ARZBossP2Sector16VV).l
    move.w ($FFFFE7F2).w,d1
    cmp.w d1,d0
    beq.s .p1
    move.w d0,($FFFFE7F2).w
    move.w #$800,d7
    bsr.w Coop20T_Bank
.p1:
    move.w (Camera_BG_Y_pos).w,d0
    asr.w #5,d0
    move.w ($FFFFE7F0).w,d1
    cmp.w d1,d0
    beq.s .done
    move.w d0,($FFFFE7F0).w
    moveq #0,d7
    bsr.w Coop20T_Bank
.done:
    movem.l (sp)+,d0-d7/a0-a6
    rts

; d0=new sector, d1=old, d7=bank offset.
Coop20T_Bank:
    tst.b (Level_started_flag).w
    beq.w .full
    tst.b (Screen_redraw_flag).w
    bne.w .full
    tst.b (Teleport_flag).w
    bne.w .full
    cmpi.w #-1,d1
    beq.w .full
    move.w d0,d2
    sub.w d1,d2
    cmpi.w #1,d2
    beq.s .adjacent
    cmpi.w #-1,d2
    bne.w .full
.adjacent:
    move.w d0,d3
    move.w d1,d4
    tst.w d7
    beq.s .sonic
    addi.w #32,d3
    addi.w #32,d4
    tst.b (Current_Act).w
    beq.s .tails1
    move.w #159,d6
    lea (ARZ2P_ROM_Banks_Tails_Act2_16UA).l,a0
    lea (Coop20T_DeltaTails2).l,a1
    bra.s .bounds
.tails1:
    move.w #127,d6
    lea (ARZ2P_ROM_Banks_Tails_16TF).l,a0
    lea (Coop20T_DeltaTails1).l,a1
    bra.s .bounds
.sonic:
    addi.w #16,d3
    addi.w #16,d4
    tst.b (Current_Act).w
    beq.s .sonic1
    move.w #79,d6
    lea (ARZ2P_ROM_Banks_Act2_16UA).l,a0
    lea (Coop20T_DeltaSonic2).l,a1
    bra.s .bounds
.sonic1:
    move.w #63,d6
    lea (ARZ2P_ROM_Banks_16SX).l,a0
    lea (Coop20T_DeltaSonic1).l,a1
.bounds:
    cmp.w d6,d3
    bhi.w .full
    cmp.w d6,d4
    bhi.w .full
    cmp.w d3,d4
    bls.s .lower
    move.w d3,d4
.lower:
    lsl.w #2,d4
    move.w (a1,d4.w),d5
    move.w 2(a1,d4.w),d6
    beq.s .done
    cmpi.w #$600,d6
    bhi.s .full
    ; No zero low byte of DMA length. Generator extends the interval
    ; when necessary. Avoid crossing 128 KiB source pages.
    moveq #0,d2
    move.w d3,d2
    lsl.l #8,d2
    lsl.l #3,d2
    adda.l d2,a0
    adda.w d5,a0
    move.l a0,d2
    andi.l #$1FFFF,d2
    moveq #0,d3
    move.w d6,d3
    add.l d3,d2
    cmpi.l #$20000,d2
    bhi.s .full
    add.w d7,d5
    addi.w #VRAM_Plane_B_Name_Table,d5
    move.w sr,-(sp)
    ori.w #$700,sr
    jsr (ARZDMASafeChunk17U).l
    move.w (sp)+,sr
.done:
    rts
.full:
    jmp (ARZ2P_DMA_Bank_16TF).l

Coop20T_DeltaSonic1:
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0010,$05F0
    dc.w $0020,$04E0
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0388,$0478
    dc.w $0288,$0578
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0500
    dc.w $0000,$0402
    dc.w $0000,$0300
    dc.w $0000,$0202
Coop20T_DeltaTails1:
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0010,$05F0
    dc.w $0120,$0460
    dc.w $00A0,$0460
    dc.w $0020,$0460
    dc.w $000A,$03F6
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0408,$03F8
    dc.w $0388,$0478
    dc.w $0308,$04F8
    dc.w $0288,$0578
    dc.w $0208,$05F2
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0580
    dc.w $0000,$0500
    dc.w $0000,$0480
    dc.w $0004,$03FC
    dc.w $0000,$0380
    dc.w $0000,$0300
    dc.w $0000,$0280
    dc.w $0000,$0202
    dc.w $0000,$0180
    dc.w $0000,$0100
Coop20T_DeltaSonic2:
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0788,$0054
    dc.w $0688,$0178
    dc.w $0588,$0278
    dc.w $0488,$0378
    dc.w $0388,$0478
    dc.w $0288,$0578
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0500
    dc.w $0000,$0402
    dc.w $0000,$0300
    dc.w $0000,$0202
    dc.w $0000,$0100
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0700,$0100
    dc.w $05FE,$0202
    dc.w $0500,$0300
    dc.w $03FE,$0402
    dc.w $0300,$0500
    dc.w $0000,$0800
    dc.w $0000,$0800
Coop20T_DeltaTails2:
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0788,$0054
    dc.w $0708,$00F8
    dc.w $0688,$0178
    dc.w $0608,$01F8
    dc.w $0588,$0278
    dc.w $0508,$02F8
    dc.w $0488,$0378
    dc.w $0408,$03F8
    dc.w $0388,$0478
    dc.w $0308,$04F8
    dc.w $0288,$0578
    dc.w $0208,$05F2
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0580
    dc.w $0000,$0500
    dc.w $0000,$0480
    dc.w $0004,$03FC
    dc.w $0000,$0380
    dc.w $0000,$0300
    dc.w $0000,$0280
    dc.w $0000,$0202
    dc.w $0000,$0180
    dc.w $0000,$0100
    dc.w $0000,$0080
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0000,$0000
    dc.w $0780,$0080
    dc.w $0700,$0100
    dc.w $0680,$0180
    dc.w $0600,$0180
    dc.w $0580,$0180
    dc.w $0500,$0300
    dc.w $0480,$0380
    dc.w $03FE,$0402
    dc.w $0380,$0480
    dc.w $0300,$0500
    dc.w $0280,$0580
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    dc.w $0000,$0800
    even
Coop20T_End:
    if Coop20T_End>$3E0000
        error "20T code exceeds reserved free ROM"
    endif

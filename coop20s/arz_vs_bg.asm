; Aquatic Ruin 2P (both acts) - Sonic 2 VS, SHC 2024 Demo.
; One cyclic Plane B for both views. Keep the host's 108/116 split,
; foreground, water interrupts, collision, palettes and 1P path intact.
; Include last so the two old sector upload paths cannot run.

    !org ARZ2P_StreamBanks_16SU
    jmp (RuinVSLoad).l

    !org ARZBossStreamBudget16VV
    jmp (RuinVSEndBanks).l

    !org ARZTryArm.banks
    moveq #0,d2
    bra.w ARZTryArm.checkQueue

    !org ARZBGAltitude16VY
    jmp (RuinVSHeight).l

    !org SwScrl_ARZ_2P_16RW+$20
    jsr (RuinVSPhaseP1).l
    nop

    !org ARZBossSelectP2Phase16VV
    jmp (RuinVSPhaseP2).l

    !org ARZRates16WC
    jmp (RuinVSRates).l

    !org ARZFill16WC
    lea (RuinVSHeights).l,a3
    bra.w ARZFill16WC.find

; Reuse space in the now obsolete 2P sector tables. The new assets
; stay together, aligned and inside a single 128 KiB DMA page.
    if ARZ2P_ROM_Banks_16SX<>$FD286
        error "Check the ARZ 2P bank location before applying this overlay"
    endif
    !org $100000
RuinVSHeight:
    subi.w #$1D0,d0
    tst.b (Current_Act).w
    beq.s .wrap
    asr.w #1,d0
    addi.w #$50,d0
.wrap:
    addq.w #1,d0
    andi.w #$1FE,d0
    rts

; d0 = foreground X. The caller already calculated 281*X/256 in d1.
; Duplicate the six rates for a viewport spanning the vertical wrap.
; Retain the demo's fixed point rounding at each band transition.
RuinVSRates:
    lea (TempArray_LayerDef).w,a2
    move.w d1,(a2)
    move.w d1,12(a2)
    clr.w 4(a2)
    clr.w 16(a2)
    ext.l d0
    asl.l #4,d0
    divs.w #10,d0
    ext.l d0
    asl.l #4,d0
    asl.l #8,d0
    move.l d0,d1
    swap d1
    add.l d1,d1
    move.w d1,6(a2)
    move.w d1,18(a2)
    swap d1
    add.l d0,d1
    add.l d0,d1
    swap d1
    move.w d1,8(a2)
    move.w d1,20(a2)
    swap d1
    add.l d0,d0
    add.l d0,d1
    swap d1
    move.w d1,2(a2)
    move.w d1,10(a2)
    move.w d1,14(a2)
    move.w d1,22(a2)
    rts

RuinVSHeights:
    dc.b 76,38,22,24,66,30
    dc.b 76,38,22,24,66,30
    even

; ARZInitialBanks17U owns the bus and masks interrupts on level load.
; 111 interlaced patterns are shared. The other 22 go into former
; backdrop slots unused by either foreground. Lengths are in bytes.
RuinVSLoad:
    movem.l d0-d7/a0-a6,-(sp)
    lea (RuinVSArt).l,a0
    move.w #$BC0,d5
    move.w #$100,d6
    jsr (ARZDMASafeChunk17U).l
    lea (RuinVSArt+$100).l,a0
    move.w #$1200,d5
    move.w #$100,d6
    jsr (ARZDMASafeChunk17U).l
    lea (RuinVSArt+$200).l,a0
    move.w #$1300,d5
    move.w #$100,d6
    jsr (ARZDMASafeChunk17U).l
    lea (RuinVSArt+$300).l,a0
    move.w #$1440,d5
    move.w #$C0,d6
    jsr (ARZDMASafeChunk17U).l
    lea (RuinVSArt+$3C0).l,a0
    move.w #$3140,d5
    move.w #$1C0,d6
    jsr (ARZDMASafeChunk17U).l
    move.l #$FFFFFFFF,($FFFFE7F0).w
    bsr.w RuinVSBankMode
    beq.s .sharedMap
    bsr.w RuinVSUpdateBanks
    move.w (Camera_BG_Y_pos).w,d0
    bsr.w RuinVSPhaseP1
    move.w (Camera_BG_Y_pos_P2).w,d0
    bsr.w RuinVSPhaseP2
    move.w d0,(Vscroll_Factor_P2_BG).w
    bra.s .done
.sharedMap:
    lea (RuinVSMap).l,a0
    moveq #0,d7
    jsr (ARZBankSafe17U).l
    lea (RuinVSMap+$800).l,a0
    move.w #$800,d7
    jsr (ARZBankSafe17U).l
.done:
    movem.l (sp)+,d0-d7/a0-a6
    rts

RuinVSMap: BINCLUDE "coop20s/arz_vs_map.bin"
RuinVSArt: BINCLUDE "coop20s/arz_vs_art.bin"
    if RuinVSArt-RuinVSMap<>$1000
        error "Expected a 64 by 32 Plane B"
    endif
    if *-RuinVSArt<>22*64
        error "Expected 22 ARZ 2P patterns"
    endif
    if *>$102000
        error "ARZ VS background exceeded the reserved bank"
    endif

; ARZ2 only, independent 256px banks after the first viewport reaches
; the locked approach. Preserve absolute BG Y and all original HScroll.
; The same fixed world-space boundary is seen in either viewport.
; Cache key = 32*variant + first row, -1 means the shared map is active.
RuinVSBankMode:
    tst.b (Current_Act).w
    beq.s .no
    tst.w ($FFFFE7F0).w
    bpl.s .yes
    cmpi.w #$2810,(Camera_X_pos).w
    bhs.s .yes
    cmpi.w #$2810,(Camera_X_pos_P2).w
    bhs.s .yes
.no:
    cmp.w d0,d0
    rts
.yes:
    tst.w (Two_player_mode).w
    rts

RuinVSPhaseP1:
    bsr.s RuinVSBankMode
    beq.s .shared
    andi.w #$1E,d0
    bra.s .store
.shared:
    andi.w #$1FE,d0
.store:
    move.w d0,(Vscroll_Factor_BG).w
    rts
RuinVSPhaseP2:
    bsr.s RuinVSBankMode
    beq.s .shared
    andi.w #$E,d0
    addi.w #$28,d0
    rts
.shared:
    subi.w #108*2,d0
    andi.w #$1FE,d0
    rts

; In normal VBlank only, after palette and before HScroll/SAT.
; No extra DMA in the ordinary part of the act or in Act 1.
RuinVSEndBanks:
    clr.b (ARZBossBGTransferCount16VV).w
    bsr.s RuinVSBankMode
    beq.s .done
    movem.l d0-d7/a0-a6,-(sp)
    bsr.s RuinVSUpdateBanks
    movem.l (sp)+,d0-d7/a0-a6
.done:
    rts

RuinVSUpdateBanks:
    move.w (Camera_BG_X_pos).w,d0
    move.w (Camera_BG_Y_pos).w,d1
    lsr.w #4,d1
    andi.w #$1E,d1
    bsr.s RuinVSVariantKey
    cmp.w ($FFFFE7F0).w,d0
    beq.s .p2
    move.w d0,($FFFFE7F0).w
    moveq #0,d7
    bsr.s RuinVSBankDMA
.p2:
    move.w (Camera_BG_X_pos_P2).w,d0
    move.w (Camera_BG_Y_pos_P2).w,d1
    lsr.w #4,d1
    andi.w #$1F,d1
    bsr.s RuinVSVariantKey
    cmp.w ($FFFFE7F2).w,d0
    beq.s .done
    move.w d0,($FFFFE7F2).w
    move.w #$800,d7
    bsr.s RuinVSBankDMA
.done:
    rts

; Left edge in BG world pixels, d1=first row. The bush band runs
; at 281/256 of the camera X. Remove plants starting at BG x=$2E60.
; Intermediate maps match pixel-for-pixel throughout their overlap.
RuinVSVariantKey:
    cmpi.w #$2D20,d0
    blo.s .normal
    cmpi.w #$2DC0,d0
    blo.s .first
    cmpi.w #$2E60,d0
    blo.s .second
    addi.w #$60,d1
    bra.s .normal
.second:
    addi.w #$40,d1
    bra.s .normal
.first:
    addi.w #$20,d1
.normal:
    move.w d1,d0
    rts
RuinVSBankDMA:
    move.w d0,d1
    andi.w #$1F,d1
    lsl.w #7,d1
    andi.w #$60,d0
    lsl.w #8,d0
    add.w d0,d1
    lea (RuinVSVariants).l,a0
    adda.w d1,a0
    addq.b #1,(ARZBossBGTransferCount16VV).w
    jmp (ARZBankSafe17U).l
    even
    if *>$102000
        error "ARZ local background code exceeds reserve"
    endif
; Old ARZ sector tables are no longer read by the VS background engine.
; One 128 KiB page; each 512x512 map duplicated for contiguous wrap.
    !org $120000
RuinVSVariants: BINCLUDE "coop20s/arz_vs_end_variants.bin"
    if *<>$128000
        error "ARZ local background variant size changed"
    endif

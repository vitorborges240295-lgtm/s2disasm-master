; Hill Top 2P: animate the existing cloud textures, not the cameras.
; Group 0: dynamic cloud lip ($EB00). Groups 1-4: repeating cloud sea.
; 16 phases of 2 pixels, one 256-byte group per tick. Retry rejected DMAs.
; Reuse the former cloud cache RAM. No new VRAM.
HTZCloudOffsets equ TempArray_LayerDef+$1C0
HTZCloudValid equ TempArray_LayerDef+$1E0

    !org Dynamic_HTZ.doCloudArt
    jmp (HTZCloudCache).l

    !org $3EBA00
HTZCloudCache:
    tst.w (Two_player_mode).w
    beq.w .native
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.w .native
    moveq #0,d0
    moveq #0,d1
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.w .initial
    tst.b (Level_started_flag).w
    beq.w .initial
    tst.b (HTZCloudValid).w
    bne.s .ready
    clr.l (HTZCloudOffsets).w
    st.b (HTZCloudValid).w
.ready:
    ; One idle tick after each complete five-transfer sweep.
    tst.b (HTZCloudOffsets+2).w
    beq.s .nextGroup
    subq.b #1,(HTZCloudOffsets+2).w
    bra.s .cached
.nextGroup:
    move.b (HTZCloudOffsets).w,d0
    cmpi.w #5,d0
    blo.s .groupOK
    clr.b (HTZCloudOffsets).w
    moveq #0,d0
.groupOK:
    move.b (HTZCloudOffsets+1).w,d1
    andi.w #15,d1
    lsl.w #2,d1
    move.w d0,d2
    lsl.w #6,d2
    add.w d2,d1
    add.w d0,d0
    move.w .destinations(pc,d0.w),d2
    lea (HTZCloudFramePointers).l,a1
    move.l (a1,d1.w),d1
    move.w #128,d3
    move.l (VDP_Command_Buffer_Slot).w,-(sp)
    jsr (QueueDMATransfer).l
    cmpa.l (sp)+,a1
    beq.s .cached
    addq.b #1,(HTZCloudOffsets).w
    cmpi.b #5,(HTZCloudOffsets).w
    blo.s .cached
    clr.b (HTZCloudOffsets).w
    addq.b #1,(HTZCloudOffsets+1).w
    move.b #1,(HTZCloudOffsets+2).w
    bra.s .cached
.initial:
    ; Keep initialization behaviour: load the dynamic lip once art is ready.
    clr.b (HTZCloudValid).w
    clr.l (HTZCloudOffsets).w
    move.l #HTZCloudBank0,d1
    move.w #$EB00,d2
    move.w #128,d3
    jsr (QueueDMATransfer).l
.cached:
    addq.w #2,a3
    jmp (Dynamic_Normal.customCounters).l
.native:
    lea (TempArray_LayerDef).w,a1
    move.w (Camera_X_pos).w,d2
    jmp (Dynamic_HTZ.doCloudArt+8).l
.destinations:
    dc.w $EB00,$6240,$6500,$68C0,$6B80

HTZCloudCacheHit equ HTZCloudCache.cached
HTZCloudPhaseStart equ Dynamic_HTZ.doCloudArt
HTZCloudPhaseEnd equ Dynamic_Normal.customCounters
    shared HTZCloudOffsets,HTZCloudCacheHit,HTZCloudPhaseStart,HTZCloudPhaseEnd
    if *>$3EBB00
        error "Hill Top cloud animation exceeds reserved ROM"
    endif

; Relocated from $2DB000, now occupied by Oil Ocean graphics.
; Each pointer selects one complete 256-byte DMA source in verified padding.
    !org $22B100
HTZCloudFramePointers:
    dc.l HTZCloudBank0+$0,HTZCloudBank0+$100,HTZCloudBank0+$200,HTZCloudBank0+$300
    dc.l HTZCloudBank0+$400,HTZCloudBank0+$500,HTZCloudBank0+$600,HTZCloudBank0+$700
    dc.l HTZCloudBank0+$800,HTZCloudBank0+$900,HTZCloudBank0+$A00,HTZCloudBank0+$B00
    dc.l HTZCloudBank0+$C00,HTZCloudBank0+$D00,HTZCloudBank0+$E00,HTZCloudBank0+$F00
    dc.l HTZCloudBank0+$1000,HTZCloudBank0+$1100,HTZCloudBank0+$1200,HTZCloudBank0+$1300
    dc.l HTZCloudBank0+$1400,HTZCloudBank0+$1500,HTZCloudBank0+$1600,HTZCloudBank0+$1700
    dc.l HTZCloudBank0+$1800,HTZCloudBank0+$1900,HTZCloudBank0+$1A00,HTZCloudBank0+$1B00
    dc.l HTZCloudBank0+$1C00,HTZCloudBank0+$1D00,HTZCloudBank1+$0,HTZCloudBank1+$100
    dc.l HTZCloudBank1+$200,HTZCloudBank1+$300,HTZCloudBank1+$400,HTZCloudBank1+$500
    dc.l HTZCloudBank1+$600,HTZCloudBank1+$700,HTZCloudBank1+$800,HTZCloudBank2+$0
    dc.l HTZCloudBank2+$100,HTZCloudBank2+$200,HTZCloudBank2+$300,HTZCloudBank2+$400
    dc.l HTZCloudBank2+$500,HTZCloudBank2+$600,HTZCloudBank2+$700,HTZCloudBank3+$0
    dc.l HTZCloudBank3+$100,HTZCloudBank3+$200,HTZCloudBank3+$300,HTZCloudBank3+$400
    dc.l HTZCloudBank3+$500,HTZCloudBank3+$600,HTZCloudBank3+$700,HTZCloudBank4+$0
    dc.l HTZCloudBank4+$100,HTZCloudBank4+$200,HTZCloudBank4+$300,HTZCloudBank4+$400
    dc.l HTZCloudBank4+$500,HTZCloudBank4+$600,HTZCloudBank5+$0,HTZCloudBank5+$100
    dc.l HTZCloudBank5+$200,HTZCloudBank5+$300,HTZCloudBank5+$400,HTZCloudBank5+$500
    dc.l HTZCloudBank5+$600,HTZCloudBank6+$0,HTZCloudBank6+$100,HTZCloudBank6+$200
    dc.l HTZCloudBank6+$300,HTZCloudBank6+$400,HTZCloudBank6+$500,HTZCloudBank7+$0
    dc.l HTZCloudBank7+$100,HTZCloudBank7+$200,HTZCloudBank7+$300,HTZCloudBank7+$400
    if *<>$22B240
        error "Hill Top frame pointer table size"
    endif
    !org $22B300
HTZCloudBank0:
    BINCLUDE "coop20s/htz_cloud_frames.bin",$0,$1E00
    if *<>$22D100
        error "Hill Top frame bank 0 size"
    endif
    !org $229700
HTZCloudBank1:
    BINCLUDE "coop20s/htz_cloud_frames.bin",$1E00,$900
    if *<>$22A000
        error "Hill Top frame bank 1 size"
    endif
    !org $2B3800
HTZCloudBank2:
    BINCLUDE "coop20s/htz_cloud_frames.bin",$2700,$800
    if *<>$2B4000
        error "Hill Top frame bank 2 size"
    endif
    !org $275800
HTZCloudBank3:
    BINCLUDE "coop20s/htz_cloud_frames.bin",$2F00,$800
    if *<>$276000
        error "Hill Top frame bank 3 size"
    endif
    !org $3EF900
HTZCloudBank4:
    BINCLUDE "coop20s/htz_cloud_frames.bin",$3700,$700
    if *<>$3F0000
        error "Hill Top frame bank 4 size"
    endif
    !org $2B6900
HTZCloudBank5:
    BINCLUDE "coop20s/htz_cloud_frames.bin",$3E00,$700
    if *<>$2B7000
        error "Hill Top frame bank 5 size"
    endif
    !org $3EB400
HTZCloudBank6:
    BINCLUDE "coop20s/htz_cloud_frames.bin",$4500,$600
    if *<>$3EBA00
        error "Hill Top frame bank 6 size"
    endif
    !org $3D9A00
HTZCloudBank7:
    BINCLUDE "coop20s/htz_cloud_frames.bin",$4B00,$500
    if *<>$3D9F00
        error "Hill Top frame bank 7 size"
    endif
    !org $3EBB00

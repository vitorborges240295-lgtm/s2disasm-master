; CPZ2-only scheduling for a complete split-screen image and water raster.
; No speculative art, object loading, or camera deformation before its VInt.
CPZ2PilotVintID equ VintID_UnusedE
CPZ2PilotLate equ TempArray_LayerDef+$05
CPZ2PilotState equ TempArray_LayerDef+$10
CPZ2PilotStartLatch equ TempArray_LayerDef+$11
CPZ2PilotPaletteLive equ TempArray_LayerDef+$12
CPZ2PilotPalettePrepared equ TempArray_LayerDef+$13
CPZ2PilotRaster equ TempArray_LayerDef+$14
CPZ2PilotPendingPress equ TempArray_LayerDef+$1C
CPZ2PilotInput equ TempArray_LayerDef+$20
CPZ2PilotNextInput equ TempArray_LayerDef+$24
CPZ2PilotVScroll equ TempArray_LayerDef+$28
CPZ2PilotCamera equ TempArray_LayerDef+$30
CPZ2PilotFlags equ TempArray_LayerDef+$70
CPZ2PilotDMA equ TempArray_LayerDef+$80
CPZ2PilotUnderwater equ TempArray_LayerDef+$100
CPZ2PilotNormal equ TempArray_LayerDef+$180
CPZ2PilotOtherUnderwater equ LevelOnly_Object_RAM_End+$100
CPZ2PilotOtherNormal equ CPZ2PilotOtherUnderwater+$80
CPZ2PilotDMAMaxEntries equ 9
CPZ2PilotWaiting equ 1
CPZ2PilotDelivered equ 2

    !org Vint_UnusedE
    jmp (CPZ2PilotVIntDispatch).l
    nop

    ; Water-only stock compare. All non-pilot cases return to the same CCR test.
    !org CPZ16HD_Snapshot+$2A
    jmp (CPZ2PilotSnapshot).l

    ; 20V's actual water tint already saves a0/a1. Relocate its source load.
    !org $3DF5D2
    jmp (CPZ2PilotWaterTint).l
    nop
    nop
    !org Coop20U_SplitPaletteHook
    jmp (CPZ2PilotDividerPalette).l
    !org LagNormal17V
    jmp (CPZ2PilotLagNormal).l
    !org LagUnderwater17V
    jmp (CPZ2PilotLagUnderwater).l
    !org ARZ2P_LagVScroll16VL
    jmp (CPZ2PilotLagTopScroll).l
    !org ARZ2P_LagP2VScroll16VL
    jmp (CPZ2PilotLagBottomScroll).l

    !org $3FC000
CPZ2PilotEnter:
    clr.l (CPZ2PilotState).w
    clr.l (CPZ2PilotRaster).w
    clr.w (CPZ2PilotPendingPress).w
    clr.w (CPZ2EarlyState).w
    clr.w (CPZ2HScrollValid).w
    st.b (CPZ2HScrollDirty).w
    ; CPZ2's sprite scratch invalidates a cached CPZ1 placement index.
    clr.l (CPZ1SectorIndexReady).w
    bra.s CPZ2PilotLoop

    !org $3FC020
CPZ2PilotLoop:
    tst.b (CPZ2EarlyState).w
    bne.w CPZ2EarlyAdvance
    bsr.w CPZ2PilotPause
    bsr.w CPZ2PilotWait
CPZ2PilotBeginUpdate:
    addq.w #1,(Level_frame_counter).w
    ; The native CPZ2 frame loop has been patched by 20M to this hook.
    jsr ($314B5C).l
    jsr (MoveSonicInDemo).l
    jsr (WaterEffects).l
    jsr (CPZ2RunObjects).l
    bsr.w CPZ2PilotJoin
    tst.w (Level_Inactive_flag).w
    bne.w CPZ2PilotRestart
    jsr (CPZ2DeformCamera).l
    jsr (UpdateWaterSurface).l
    jsr (RingsManager).l
    jsr (AniArt_Load).l
    jsr (PalCycle_Load).l
    jsr (RunPLC_RAM).l
    jsr (OscillateNumDo).l
    jsr (ChangeRingFrame).l
    jsr (CheckLoadSignpostArt).l
    jsr (CPZ2RingWorldTop).l
    bsr.w CPZ2EarlyFinishBottom
    jsr (ObjectsManager).l
    jmp (CPZ2PilotUpdateComplete).l

    !org $3FC0C0
CPZ2PilotUpdateComplete:
    cmpi.b #GameModeID_Level,(Game_Mode).w
    beq.w CPZ2PilotLoop
    clr.b (CPZ2PilotPaletteLive).w
    rts
CPZ2PilotRestart:
    clr.b (CPZ2PilotPaletteLive).w
    jmp (Level).l

CPZ2PilotPause:
    move.b (CPZ2PilotStartLatch).w,d0
    beq.s .stock
    clr.b (CPZ2PilotStartLatch).w
    btst #0,d0
    beq.s .second
    ori.b #button_start_mask,(Ctrl_1_Held).w
.second:
    btst #1,d0
    beq.s .pause
    ori.b #button_start_mask,(Ctrl_2_Held).w
.pause:
    ori.b #button_start_mask,(Ctrl_1_Press).w
.stock:
    jmp (PauseGame).l

CPZ2PilotCaptureStart:
    btst #button_start,(Ctrl_1_Press).w
    beq.s .second
    bset #0,(CPZ2PilotStartLatch).w
.second:
    btst #button_start,(Ctrl_2_Press).w
    beq.s .done
    bset #1,(CPZ2PilotStartLatch).w
.done:
    rts

CPZ2PilotWait:
    bsr.w CPZ2PilotTry
    bcc.s .stock
    move #$2300,sr
    rts
.stock:
    move.b #VintID_Level,(Vint_routine).w
    jsr (WaitForVint).l
CPZ2PilotMergePress:
    move.b (CPZ2PilotPendingPress).w,d0
    or.b d0,(Ctrl_1_Press).w
    move.b (CPZ2PilotPendingPress+1).w,d0
    or.b d0,(Ctrl_2_Press).w
    clr.w (CPZ2PilotPendingPress).w
    rts

CPZ2PilotTry:
    move.w sr,-(sp)
    ori.w #$700,sr
    movem.l d0-d7/a0-a2,-(sp)
    tst.b (CPZ2PilotState).w
    bne.w CPZ2PilotFallback
    tst.b (SatPending17M).w
    bne.s .satAvailable
    cmpi.b #CPZ2EarlyReady,(CPZ2EarlyState).w
    bne.w CPZ2PilotFallback
    ; Later in the scan, let the two tables complete before arming.
    move.b (VDP_control_port+4).l,d0
    cmpi.b #$D0,d0
    bhs.w CPZ2PilotFallback
.satAvailable:
    tst.b (Vint_routine).w
    bne.w CPZ2PilotFallback
    tst.b (Level_started_flag).w
    beq.w CPZ2PilotFallback
    tst.b (Water_flag).w
    beq.w CPZ2PilotFallback
    tst.w (Game_paused).w
    bne.w CPZ2PilotFallback
    tst.b (Teleport_timer).w
    bne.w CPZ2PilotFallback
    tst.b (Teleport_flag).w
    bne.w CPZ2PilotFallback
    tst.w (Level_Inactive_flag).w
    bne.w CPZ2PilotFallback
    tst.b (Do_Updates_in_H_int).w
    bne.w CPZ2PilotFallback
    move.b (MainCharacter+routine).w,d0
    subq.b #2,d0
    cmpi.b #6,d0
    bhi.w CPZ2PilotFallback
    move.b (Sidekick+routine).w,d0
    subq.b #2,d0
    cmpi.b #6,d0
    bhi.w CPZ2PilotFallback
    ; The frozen queue abuts the primary underwater palette.
    movea.l (VDP_Command_Buffer_Slot).w,a2
    cmpa.w #VDP_Command_Buffer+CPZ2PilotDMAMaxEntries*14,a2
    bhi.w CPZ2PilotFallback
    lea (VDP_Command_Buffer).w,a0
    lea (CPZ2PilotDMA).w,a1
.copyQueue:
    cmpa.l a2,a0
    beq.s .queueReady
    bhi.w CPZ2PilotFallback
    ; No RAM DMA source may be rewritten by the speculative update.
    move.b 9(a0),d0
    andi.b #$7F,d0
    cmpi.b #$20,d0
    bhs.w CPZ2PilotFallback
    move.l (a0)+,(a1)+
    move.l (a0)+,(a1)+
    move.l (a0)+,(a1)+
    move.w (a0)+,(a1)+
    bra.s .copyQueue
.queueReady:
    clr.w (a1)
    ; Finish all queue eligibility checks before touching input history.
    move.l (Ctrl_1).w,-(sp)
    jsr (ReadJoypads).l
    bsr.w CPZ2PilotCaptureStart
    tst.b (CPZ2PilotStartLatch).w
    beq.s .inputReady
    move.l (sp)+,(Ctrl_1).w
    bra.w CPZ2PilotFallback
.inputReady:
    addq.l #4,sp
    bsr.w CPZ2PilotMergePress
    move.l (Ctrl_1).w,(CPZ2PilotInput).w
    clr.w (VDP_Command_Buffer).w
    move.l #VDP_Command_Buffer,(VDP_Command_Buffer_Slot).w
    move.l (CPZ16HD_NextFlags).w,(CPZ2PilotRaster).w
    move.l (Vscroll_Factor).w,(CPZ2PilotVScroll).w
    move.l (Vscroll_Factor_P2).w,(CPZ2PilotVScroll+4).w
    movem.l (Camera_RAM).w,d0-d7
    movem.l d0-d7,(CPZ2PilotCamera).w
    movem.l (Camera_X_pos_P2).w,d0-d7
    movem.l d0-d7,(CPZ2PilotCamera+32).w
    movem.l (Scroll_flags).w,d0-d3
    movem.l d0-d3,(CPZ2PilotFlags).w
    lea (Underwater_palette).w,a0
    lea (CPZ2PilotUnderwater).w,a1
    moveq #1,d0
    cmp.b (CPZ2PilotPaletteLive).w,d0
    bne.s .paletteBankReady
    lea (CPZ2PilotOtherUnderwater).w,a1
    addq.b #1,d0
.paletteBankReady:
    move.b d0,(CPZ2PilotPalettePrepared).w
    rept 4
    movem.l (a0)+,d0-d7
    movem.l d0-d7,(a1)
    adda.w #32,a1
    endm
    lea (Normal_palette).w,a0
    rept 4
    movem.l (a0)+,d0-d7
    movem.l d0-d7,(a1)
    adda.w #32,a1
    endm
CPZ2PilotArm:
    move.b #CPZ2PilotWaiting,(CPZ2PilotState).w
    move.b #CPZ2PilotVintID,(Vint_routine).w
    bsr.w CPZ2PilotTryLate
    movem.l (sp)+,d0-d7/a0-a2
    move.w (sp)+,sr
    ori #1,ccr
    rts
CPZ2PilotFallback:
    movem.l (sp)+,d0-d7/a0-a2
    move.w (sp)+,sr
    andi #$FE,ccr
    rts

CPZ2PilotJoin:
    tst.b (CPZ2PilotState).w
    beq.s .done
    cmpi.b #CPZ2PilotWaiting,(CPZ2PilotState).w
    bne.s .delivered
    jsr (WaitForVint).l
.delivered:
    move.l (CPZ2PilotNextInput).w,(Ctrl_1).w
    clr.b (CPZ2PilotState).w
.done:
    rts

CPZ2PilotSnapshot:
    cmpi.b #CPZ2PilotVintID,(Vint_routine).w
    bne.s .stock
    cmpi.w #chemical_plant_zone_act_2,(Current_ZoneAndAct).w
    bne.s .stock
    cmpi.b #CPZ2PilotWaiting,(CPZ2PilotState).w
    bne.s .stock
    move.l (CPZ2PilotRaster).w,(CPZ16HD_ActiveFlags).w
    move.b (CPZ2PilotPalettePrepared).w,(CPZ2PilotPaletteLive).w
    ; Stock phase reset and exact earliest H-counter selection.
    jmp (CPZ16HD_Snapshot+$48).l
.stock:
    cmpi.w #chemical_plant_zone_act_2,(Current_ZoneAndAct).w
    bne.s .stockCompare
    tst.b (Vint_routine).w
    beq.s .stockCompare
    ; Stock level, pause, and fade each own the next palette. Stock lag
    ; retains the previously committed raster and its palette generation.
    clr.b (CPZ2PilotPaletteLive).w
.stockCompare:
    cmpi.b #VintID_Level,(Vint_routine).w
    jmp (CPZ16HD_Snapshot+$30).l

CPZ2PilotVIntDispatch:
    cmpi.w #chemical_plant_zone_act_2,(Current_ZoneAndAct).w
    bne.w CPZ2PilotUnusedE
    cmpi.b #CPZ2PilotWaiting,(CPZ2PilotState).w
    bne.w CPZ2PilotUnusedE
    stopZ80
    tst.b (CPZ2PilotLate).w
    beq.s .sample
    move.l (CPZ2PilotInput).w,(CPZ2PilotNextInput).w
    bra.s .inputDone
.sample:
    move.l (Ctrl_1).w,-(sp)
    move.l (CPZ2PilotInput).w,(Ctrl_1).w
    jsr (ReadJoypads).l
    bsr.w CPZ2PilotCaptureStart
    move.l (Ctrl_1).w,(CPZ2PilotNextInput).w
    move.b (Ctrl_1_Press).w,d0
    andi.b #$7F,d0
    move.b d0,(CPZ2PilotPendingPress).w
    move.b (Ctrl_2_Press).w,d0
    andi.b #$7F,d0
    move.b d0,(CPZ2PilotPendingPress+1).w
    move.l (sp)+,(Ctrl_1).w
.inputDone:
    move.l #vdpComm(0,VSRAM,WRITE),(VDP_control_port).l
    move.l (CPZ2PilotVScroll).w,(VDP_data_port).l
    btst #0,(CPZ16HD_ActiveFlags).w
    bne.s .topUnder
    bsr.w CPZ2PilotUploadNormal
    bra.s .paletteReady
.topUnder:
    bsr.w CPZ2PilotUploadUnderwater
.paletteReady:
    move.w (Hint_counter_reserve).w,(a5)
    move.w #$8200|(VRAM_Plane_A_Name_Table/$400),(VDP_control_port).l
    jsr (CPZ2CommitHScroll).l
    bsr.w CPZ2EarlyCommitTop
    lea (VDP_control_port).l,a5
    lea (CPZ2PilotDMA).w,a1
.queue:
    move.w (a1)+,d0
    beq.s .sound
    tst.b d0
    bne.s .checkType
    tst.b 1(a1)
    beq.s .skip
.checkType:
    btst #7,7(a1)
    bne.s .skip
    move.w d0,(a5)
    rept 6
    move.w (a1)+,(a5)
    endm
    bra.s .queue
.skip:
    lea 12(a1),a1
    bra.s .queue
.sound:
    tst.b (CPZ2PilotLate).w
    bne.s .soundDone
    jsr (sndDriverInput).l
.soundDone:
    startZ80
    movem.l (CPZ2PilotCamera).w,d0-d7
    movem.l d0-d7,(Camera_RAM_copy).w
    movem.l (CPZ2PilotCamera+32).w,d0-d7
    movem.l d0-d7,(Camera_P2_copy).w
    movem.l (CPZ2PilotFlags).w,d0-d3
    movem.l d0-d3,(Scroll_flags_copy).w
    move.l (CPZ2PilotVScroll+4).w,(Vscroll_Factor_P2_HInt).w
CPZ2PilotCommit:
    move.b #CPZ2PilotDelivered,(CPZ2PilotState).w
    cmpi.b #$5C,(Hint_counter_reserve+1).w
    blo.s .early
    jmp (CPZ2DoQuietUpdates).l
.early:
    jmp (CPZ2PilotEarlyStrips).l
    nop
CPZ2PilotUnusedE:
    jsr (Do_ControllerPal).l
    addq.b #1,(VIntSubE_RunCount).w
    jmp (Vint_UnusedE+8).l

; Until the final HInt has retired a pilot frame, every palette writer
; uses the same committed generation. Lag retains the existing raster.
CPZ2PilotWaterTint:
    lea (Underwater_palette).w,a0
    cmpi.w #chemical_plant_zone_act_2,(Current_ZoneAndAct).w
    bne.s .sourceReady
    tst.b (CPZ2PilotPaletteLive).w
    beq.s .sourceReady
    lea (CPZ2PilotUnderwater).w,a0
    cmpi.b #2,(CPZ2PilotPaletteLive).w
    bne.s .sourceReady
    lea (CPZ2PilotOtherUnderwater).w,a0
.sourceReady:
    lea (VDP_data_port).l,a1
    jmp ($3DF5DC).l

CPZ2PilotDividerPalette:
    cmpi.w #chemical_plant_zone_act_2,(Current_ZoneAndAct).w
    bne.s .stock
    tst.b (CPZ2PilotPaletteLive).w
    beq.s .stock
    cmpa.w #Underwater_palette,a0
    beq.s .under
    bsr.w CPZ2PilotUploadNormal
    jmp (Coop20U_SplitPaletteReturn).l
.under:
    bsr.w CPZ2PilotUploadUnderwater
    jmp (Coop20U_SplitPaletteReturn).l
.stock:
    cmpa.w #Underwater_palette,a0
    beq.s .stockUnder
    dma68kToVDP Normal_palette,$0000,palette_line_size*4,CRAM
    jmp (Coop20U_SplitPaletteReturn).l
.stockUnder:
    dma68kToVDP Underwater_palette,$0000,palette_line_size*4,CRAM
    jmp (Coop20U_SplitPaletteReturn).l

CPZ2PilotUploadNormal:
    cmpi.b #2,(CPZ2PilotPaletteLive).w
    beq.s .other
    dma68kToVDP CPZ2PilotNormal,$0000,palette_line_size*4,CRAM
    rts
.other:
    dma68kToVDP CPZ2PilotOtherNormal,$0000,palette_line_size*4,CRAM
    rts

CPZ2PilotUploadUnderwater:
    cmpi.b #2,(CPZ2PilotPaletteLive).w
    beq.s .other
    dma68kToVDP CPZ2PilotUnderwater,$0000,palette_line_size*4,CRAM
    rts
.other:
    dma68kToVDP CPZ2PilotOtherUnderwater,$0000,palette_line_size*4,CRAM
    rts

CPZ2PilotLagNormal:
    stopZ80
    cmpi.w #chemical_plant_zone_act_2,(Current_ZoneAndAct).w
    bne.s .stock
    tst.b (CPZ2PilotPaletteLive).w
    beq.s .stock
    bsr.w CPZ2PilotUploadNormal
    bra.s .done
.stock:
    dma68kToVDP Normal_palette,$0000,palette_line_size*4,CRAM
.done:
    startZ80
    rts

CPZ2PilotLagUnderwater:
    stopZ80
    cmpi.w #chemical_plant_zone_act_2,(Current_ZoneAndAct).w
    bne.s .stock
    tst.b (CPZ2PilotPaletteLive).w
    beq.s .stock
    bsr.w CPZ2PilotUploadUnderwater
    bra.s .done
.stock:
    dma68kToVDP Underwater_palette,$0000,palette_line_size*4,CRAM
.done:
    startZ80
    rts

; The lag VInt keeps the committed HScroll and split tables. The two
; viewport scroll words must retain the corresponding presentation too.
CPZ2PilotLagTopScroll:
    tst.w (Two_player_mode).w
    beq.s .stock
    cmpi.w #chemical_plant_zone_act_2,(Current_ZoneAndAct).w
    bne.s .arz
    tst.b (CPZ2PilotPaletteLive).w
    beq.s .stock
    move.l (CPZ2PilotVScroll).w,(VDP_data_port).l
    rts
.arz:
    jmp (ARZ2P_LagVScroll16VL+6).l
.stock:
    move.l (Vscroll_Factor).w,(VDP_data_port).l
    rts

CPZ2PilotLagBottomScroll:
    tst.w (Two_player_mode).w
    beq.s .stock
    cmpi.w #chemical_plant_zone_act_2,(Current_ZoneAndAct).w
    bne.s .arz
    tst.b (CPZ2PilotPaletteLive).w
    beq.s .stock
    rts
.arz:
    jmp (ARZ2P_LagP2VScroll16VL+6).l
.stock:
    move.l (Vscroll_Factor_P2).w,(Vscroll_Factor_P2_HInt).w
    rts

    !org $3FD200
CPZ2PilotTryLate:
    ; Reuse the blanking interval after a stock lag IRQ when the top table
    ; finishes a few lines late. The real IRQ has already serviced sound.
    btst #6,(Graphics_Flags).w
    bne.s .outside
    tst.w (Hint_flag).w
    beq.s .outside
    tst.b (SatPending17M).w
    beq.s .outside
    move.b (VDP_control_port+4).l,d0
    cmpi.b #$E1,d0
    blo.s .outside
    cmpi.b #$EA,d0
    bhi.s .outside
    movem.l d0-d7/a0-a6,-(sp)
    st.b (CPZ2PilotLate).w
    jsr (CPZ16HD_Snapshot).l
    clr.b (Vint_routine).w
    lea (VDP_control_port).l,a5
    jsr (CPZ2PilotVIntDispatch).l
    clr.b (CPZ2PilotLate).w
    movem.l (sp)+,d0-d7/a0-a6
.outside:
    rts


    !org $3FD7C0
CPZ2PilotEarlyStrips:
    ; Early water IRQs cannot interrupt this VInt. Only run the bounded
    ; foreground streamer while a complete safety margin remains.
    move.w (Camera_RAM_copy).w,d0
    subi.w #$0C00,d0
    cmpi.w #$0640,d0
    blo.s .inGate
    move.w (Camera_P2_copy).w,d0
    subi.w #$0C00,d0
    cmpi.w #$0640,d0
    bhs.w .defer
.inGate:
    btst #6,(Graphics_Flags).w
    bne.w .defer
    tst.w (Plc_PatternsLeft).w
    bne.w .defer
    tst.b (Screen_redraw_flag).w
    bne.w .defer
    tst.w (Scroll_flags_BG_copy).w
    bne.w .defer
    tst.l (Scroll_flags_BG2_copy).w
    bne.w .defer
    tst.b ($FFFFFF60).w
    bne.w .defer
    tst.b ($FFFFFF7E).w
    bne.w .defer
    tst.b (Update_HUD_lives).w
    bne.w .defer
    tst.b (Update_HUD_lives_2P).w
    bne.w .defer
    cmpi.b #9,(Timer_minute).w
    bhs.w .defer
    cmpi.l #$00090000,(Timer_2P).w
    bhs.w .defer
    moveq #0,d0
    move.b (Scroll_flags_copy).w,d0
    lsl.w #8,d0
    move.b (Scroll_flags_copy_P2).w,d0
    move.w d0,d1
    andi.w #$F0F0,d1
    bne.w .defer
    ; At most four strips across both views. More than two increase the
    ; time-to-interrupt requirement by eight scanlines per extra strip.
    moveq #24,d2
    move.w d0,d1
    subq.w #1,d1
    and.w d1,d0
    move.w d0,d1
    subq.w #1,d1
    and.w d1,d0
    beq.s .checkBeam
    addq.w #8,d2
    move.w d0,d1
    subq.w #1,d1
    and.w d1,d0
    beq.s .checkBeam
    addq.w #8,d2
    move.w d0,d1
    subq.w #1,d1
    and.w d1,d0
    bne.w .defer
.checkBeam:
    moveq #0,d0
    move.b (VDP_control_port+4).l,d0
    cmpi.w #$E0,d0
    blo.s .active
    subi.w #$100,d0
    bra.s .budget
.active:
    cmpi.w #8,d0
    bhs.w .defer
.budget:
    moveq #0,d1
    move.b (Hint_counter_reserve+1).w,d1
    sub.w d0,d1
    cmp.w d2,d1
    blt.w .defer
    jmp (CPZ2DoQuietUpdates).l
.defer:
    move.b #1,(Do_Updates_in_H_int).w
    rts

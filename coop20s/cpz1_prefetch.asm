VintID_CPZ1 equ VintID_Unused6

; Only Chemical Plant act 1 2P uses this snapshot. The game's CPZ1
; deformation uses the first word of TempArray_LayerDef for its phase.
CPZ1PrefetchState equ CPZ16HD_NextFlags
CPZ1JumpPending equ TempArray_LayerDef+$18
CPZ1JumpMask equ button_A_mask|button_B_mask|button_C_mask
CPZ1PrefetchInput equ TempArray_LayerDef+$20
CPZ1PrefetchNextInput equ TempArray_LayerDef+$24
CPZ1PrefetchVScroll equ TempArray_LayerDef+$28
CPZ1PrefetchCamera equ TempArray_LayerDef+$30
CPZ1PrefetchFlags equ TempArray_LayerDef+$70
CPZ1PrefetchDMA equ TempArray_LayerDef+$80
CPZ1PrefetchPalette equ TempArray_LayerDef+$180
CPZ1PrefetchWaiting equ 1
CPZ1PrefetchDelivered equ 2

    !org Vint_Unused6
    jmp (CPZ1VIntLevel).l

    !org $3EF000
CPZ1StartPrefetch:
    move.w sr,-(sp)
    ori.w #$700,sr
    movem.l d0-d7/a0-a2,-(sp)
    tst.b (CPZ1PrefetchState).w
    bgt.w .ordinary
    cmpi.b #CPZ1TopReady,(CPZ1SATState).w
    bne.w .ordinary
    tst.b (SatPending17M).w
    beq.w .ordinary
    tst.w (Two_player_mode).w
    beq.w .ordinary
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.w .ordinary
    tst.w (Game_paused).w
    bne.w .ordinary
    tst.b (Teleport_flag).w
    bne.w .ordinary
    tst.w (Level_Inactive_flag).w
    bne.w .ordinary
    cmpi.b #6,(MainCharacter+routine).w
    bhs.w .ordinary
    cmpi.b #6,(Sidekick+routine).w
    bhs.w .ordinary
    cmpi.b #VintID_CPZ1,(Vint_routine).w
    bne.w .ordinary
    tst.b (CPZ1StartPending).w
    bne.w .ordinary
    ; Prepare one physics update when the preceding image is queued. The
    ; join still waits for its real VInt before preparing another image.
    jsr (ReadJoypads).l
    move.l (Ctrl_1).w,(CPZ1PrefetchInput).w
    jsr (CPZ1CaptureButtons).l
    tst.b (CPZ1StartPending).w
    bne.w .ordinary
    movea.l (VDP_Command_Buffer_Slot).w,a2
    cmpa.w #VDP_Command_Buffer_Slot,a2
    bhi.w .ordinary
    lea (VDP_Command_Buffer).w,a0
    lea (CPZ1PrefetchDMA).w,a1
.copyQueue:
    cmpa.l a2,a0
    beq.s .queueReady
    bhi.w .ordinary
    ; The next update could overwrite a RAM source before VInt reads it.
    ; Keep the stock path for a source outside the 4 MiB ROM window.
    move.b 9(a0),d0
    andi.b #$7F,d0
    cmpi.b #$20,d0
    bhs.w .ordinary
    move.l (a0)+,(a1)+
    move.l (a0)+,(a1)+
    move.l (a0)+,(a1)+
    move.w (a0)+,(a1)+
    bra.s .copyQueue
.queueReady:
    clr.w (a1)
    clr.w (VDP_Command_Buffer).w
    move.l #VDP_Command_Buffer,(VDP_Command_Buffer_Slot).w
    move.l (Vscroll_Factor).w,(CPZ1PrefetchVScroll).w
    move.l (Vscroll_Factor_P2).w,(CPZ1PrefetchVScroll+4).w
    movem.l (Camera_RAM).w,d0-d7
    movem.l d0-d7,(CPZ1PrefetchCamera).w
    movem.l (Camera_X_pos_P2).w,d0-d7
    movem.l d0-d7,(CPZ1PrefetchCamera+32).w
    movem.l (Scroll_flags).w,d0-d3
    movem.l d0-d3,(CPZ1PrefetchFlags).w
    lea (Normal_palette).w,a0
    lea (CPZ1PrefetchPalette).w,a1
    rept 4
    movem.l (a0)+,d0-d7
    movem.l d0-d7,(a1)
    adda.w #32,a1
    endm
    move.l (CPZ1PrefetchInput).w,(Ctrl_1).w
    clr.b (CPZ1HoldHScroll).w
    move.b #CPZ1PrefetchWaiting,(CPZ1PrefetchState).w
    movem.l (sp)+,d0-d7/a0-a2
    move.w (sp)+,sr
    ori #1,ccr
    rts
.ordinary:
    movem.l (sp)+,d0-d7/a0-a2
    move.w (sp)+,sr
    andi #$FE,ccr
    rts

CPZ1VIntLevel:
    ; Keep the original VInt ID 6 behavior for other callers. Dry CPZ1
    ; publishes a saved frame only while its dedicated VInt is armed.
    cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
    bne.w .stock
    tst.w (Two_player_mode).w
    beq.w .stock
    stopZ80
    jsr (ReadJoypads).l
    jsr (CPZ1CaptureButtons).l
    cmpi.b #CPZ1PrefetchWaiting,(CPZ1PrefetchState).w
    bne.s .current
    move.l (Ctrl_1).w,(CPZ1PrefetchNextInput).w
    move.l (CPZ1PrefetchInput).w,(Ctrl_1).w
    move.l #vdpComm(0,VSRAM,WRITE),(VDP_control_port).l
    move.l (CPZ1PrefetchVScroll).w,(VDP_data_port).l
    dma68kToVDP CPZ1PrefetchPalette,$0000,palette_line_size*4,CRAM
    bra.s .paletteReady
.current:
    dma68kToVDP Normal_palette,$0000,palette_line_size*4,CRAM
.paletteReady:
    move.w (Hint_counter_reserve).w,(a5)
    move.w #$8200|(VRAM_Plane_A_Name_Table/$400),(VDP_control_port).l
    jsr ($3424F2).l
    jsr (CPZ1VIntCommitSAT).l
    bsr.s CPZ1PrefetchVIntQueue
    startZ80
    bsr.w CPZ1PrefetchVIntCamera
    jmp (Do_Updates).l
.stock:
    jmp (Do_ControllerPal).l

CPZ1PrefetchVIntQueue:
    cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
    bne.s .stock
    cmpi.b #CPZ1PrefetchWaiting,(CPZ1PrefetchState).w
    bne.s .stock
    lea (VDP_control_port).l,a5
    lea (CPZ1PrefetchDMA).w,a1
.loop:
    move.w (a1)+,d0
    beq.s .sound
    tst.b d0
    bne.s .mode
    tst.b 1(a1)
    beq.s .skip
.mode:
    btst #7,7(a1)
    bne.s .skip
    move.w d0,(a5)
    rept 6
    move.w (a1)+,(a5)
    endm
    bra.s .loop
.skip:
    lea 12(a1),a1
    bra.s .loop
.sound:
    jmp (sndDriverInput).l
.stock:
    jmp (ARZSignLevelQueue19N).l

CPZ1PrefetchVIntCamera:
    cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
    bne.s .stock
    cmpi.b #CPZ1PrefetchWaiting,(CPZ1PrefetchState).w
    bne.s .stock
    movem.l (CPZ1PrefetchCamera).w,d0-d7
    movem.l d0-d7,(Camera_RAM_copy).w
    movem.l (CPZ1PrefetchCamera+32).w,d0-d7
    movem.l d0-d7,(Camera_P2_copy).w
    movem.l (CPZ1PrefetchFlags).w,d0-d3
    movem.l d0-d3,(Scroll_flags_copy).w
    move.l (CPZ1PrefetchVScroll+4).w,(Vscroll_Factor_P2_HInt).w
    move.b #CPZ1PrefetchDelivered,(CPZ1PrefetchState).w
    rts
.stock:
    movem.l (Camera_RAM).w,d0-d7
    movem.l d0-d7,(Camera_RAM_copy).w
    movem.l (Camera_X_pos_P2).w,d0-d7
    movem.l d0-d7,(Camera_P2_copy).w
    movem.l (Scroll_flags).w,d0-d3
    movem.l d0-d3,(Scroll_flags_copy).w
    move.l (Vscroll_Factor_P2).w,(Vscroll_Factor_P2_HInt).w
    rts

CPZ1WaitForPrefetchedVInt:
    cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
    bne.s .stock
    tst.w (Level_Inactive_flag).w
    bne.s .restart
    cmpi.b #CPZ1PrefetchWaiting,(CPZ1PrefetchState).w
    bne.s .stock
    ; Advance camera and ring state before joining the previous frame.
    ; Keep its original HScroll buffer until the pending VInt uploads it.
    st.b (CPZ1HoldHScroll).w
.stock:
    tst.w (Level_Inactive_flag).w
    bne.s .restart
    jmp (CPZ1LevelAfterInactiveCheck).l
.restart:
    bsr.w CPZ1JoinPrefetch
    jmp (Level).l

CPZ1HoldHScroll equ TempArray_LayerDef+$1E

    !org CPZ2P_FillScroll16GA
    jmp (CPZ1PrefetchFillTop).l
    !org CPZ2P_FillScrollP2_16IX
    jmp (CPZ1PrefetchFillBottom).l

    !org $3EF600
CPZ1PrefetchFillTop:
    cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
    bne.s .stock
    tst.b (CPZ1HoldHScroll).w
    bne.s .held
.stock:
    jmp (CPZScrollTop17K).l
.held:
    rts

CPZ1PrefetchFillBottom:
    cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
    bne.s .stock
    tst.b (CPZ1HoldHScroll).w
    bne.s .held
.stock:
    jmp (CPZScrollBottom17K).l
.held:
    rts

CPZ1PrefetchBeforeArt:
    bsr.s CPZ1JoinPrefetch
    jsr (AniArt_Load).l
    jmp (PalCycle_Load).l

CPZ1JoinPrefetch:
    cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
    bne.s .done
    cmpi.b #CPZ1PrefetchWaiting,(CPZ1PrefetchState).w
    bne.s .checkDelivered
    jsr (WaitForVint).l
.checkDelivered:
    cmpi.b #CPZ1PrefetchDelivered,(CPZ1PrefetchState).w
    bne.s .done
    move.l (CPZ1PrefetchNextInput).w,(Ctrl_1).w
    clr.b (CPZ1PrefetchState).w
    clr.b (CPZ1SATState).w
    tst.b (CPZ1HoldHScroll).w
    beq.s .done
    clr.b (CPZ1HoldHScroll).w
    bsr.s CPZ1FillHeldHScroll
.done:
    rts

CPZ1FillHeldHScroll:
    movem.l d0-d7/a0-a6,-(sp)
    lea (Horiz_Scroll_Buf).w,a1
    move.w (Camera_X_pos).w,d0
    neg.w d0
    swap d0
    move.w (Camera_BG_Y_pos).w,d1
    lsr.w #1,d1
    move.w #111,d2
    move.w (Camera_BG_X_pos).w,d3
    neg.w d3
    move.w (Camera_BG2_X_pos).w,d4
    neg.w d4
    jsr (CPZScrollTop17K).l
    lea (Horiz_Scroll_Buf+108*4).w,a1
    move.w (Camera_X_pos_P2).w,d0
    neg.w d0
    swap d0
    move.w (Camera_BG_Y_pos_P2).w,d1
    lsr.w #1,d1
    move.w #115,d2
    move.w (Camera_BG_X_pos_P2).w,d3
    neg.w d3
    move.w (Camera_BG2_X_pos_P2).w,d4
    neg.w d4
    jsr (CPZScrollBottom17K).l
    movem.l (sp)+,d0-d7/a0-a6
    rts


; Remember a START press sampled by the lag or prefetched interrupt until
; the ordinary pause routine has had a chance to consume it.
CPZ1StartPending equ CPZ2P_MusicFlag16GV

    !org $3EF780
CPZ1PauseWithLatch:
    cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
    bne.s .stock
    tst.w (Two_player_mode).w
    beq.s .stock
    move.b (CPZ1StartPending).w,d0
    beq.s .stock
    clr.b (CPZ1StartPending).w
    btst #0,d0
    beq.s .second
    ori.b #button_start_mask,(Ctrl_1_Held).w
.second:
    btst #1,d0
    beq.s .pause
    ori.b #button_start_mask,(Ctrl_2_Held).w
.pause:
    clr.l (CPZ1JumpPending).w
    ori.b #button_start_mask,(Ctrl_1_Press).w
.stock:
    jmp (PauseGame).l

CPZ1CaptureButtons:
    ; A second poll clears the hardware's press byte for a held button.
    ; Accumulate both ports' jump edges until an update can use them.
    move.l (Ctrl_1).w,d0
    andi.l #((CPZ1JumpMask<<16)|CPZ1JumpMask),d0
    or.l d0,(CPZ1JumpPending).w
    btst #button_start,(Ctrl_1_Press).w
    beq.s .second
    bset #0,(CPZ1StartPending).w
.second:
    btst #button_start,(Ctrl_2_Press).w
    beq.s .done
    bset #1,(CPZ1StartPending).w
.done:
    rts

CPZ1ApplyJumpPresses:
    move.w sr,-(sp)
    ori.w #$700,sr
    move.l (CPZ1JumpPending).w,d0
    or.l d0,(Ctrl_1).w
    clr.l (CPZ1JumpPending).w
    ; A VInt during the object update restores this copy of the input.
    move.l (Ctrl_1).w,(CPZ1PrefetchInput).w
    move.w (sp)+,sr
    rts

; Redeem a missed level VBlank while the raster is still
; blanked, using the original level transfer and the existing paired SAT.
HTZLagStamp equ TempArray_LayerDef+$1E4
HTZLateCall equ TempArray_LayerDef+$1E8
HTZLateLastLine equ 247

    !org Vint_Lag
    jmp (HTZRecordLag).l
    !org HTZBeginBottom+8
    jmp (HTZStartLowerLate).l
    !org HTZStartTick+8
    jmp (HTZKeepArmedTick).l
    !org $88C
    jsr (HTZLateLevelQueue).l

    !org $3E9800
HTZRecordLag:
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .native
    tst.w (Two_player_mode).w
    beq.s .native
    move.l (Vint_runcount).w,(HTZLagStamp).w
.native:
    cmpi.b #GameModeID_TitleCard|GameModeID_Demo,(Game_Mode).w
    jmp (Vint_Lag+6).l

HTZStartLowerLate:
    tst.b (Level_started_flag).w
    beq.s .native
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .native
    jsr (CNZTryArm).l
    bsr.w HTZTryLateVInt
.native:
    jmp (SatBottomBackStock17M).l

; An armed frame may finish both SATs before VBlank. Keep the interrupt
; scheduled while the ordinary input wait begins to avoid a missed edge.
HTZKeepArmedTick:
    cmpi.b #CNZArmed,(CNZEarlyState).w
    bne.s .native
    tst.w (Two_player_mode).w
    beq.s .native
    move.w sr,-(sp)
    ori.w #$700,sr
    cmpi.b #CNZArmed,(CNZEarlyState).w
    bne.s .restore
    cmpi.b #VintID_Level,(Vint_routine).w
    bne.s .restore
    jsr (PauseGame).l
    move.w (sp)+,sr
    jsr (WaitForVint).l
    clr.b (CNZEarlyState).w
    jmp (Level_MainLoop+14).l
.restore:
    move.w (sp)+,sr
.native:
    jmp (CNZStartTick+8).l

HTZLateLevelQueue:
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .native
    tst.b (HTZLateCall).w
    beq.s .native
    tst.w (Two_player_mode).w
    beq.s .native
    jmp (ProcessDMAQueue).l
.native:
    jmp ($3137C0).l

HTZTryLateVInt:
    tst.b (Level_started_flag).w
    beq.w .done
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.w .done
    btst #6,(Graphics_Flags).w
    bne.w .done
    tst.w (Two_player_mode).w
    beq.w .done
    cmpi.w #1,(Hint_flag).w
    bne.w .done
    tst.b (Vint_routine).w
    bne.w .done
    tst.b (Do_Updates_in_H_int).w
    bne.w .done
    tst.b (CNZEarlyState).w
    bne.w .done
    tst.b (Teleport_timer).w
    bne.w .done
    tst.b (Teleport_flag).w
    bne.w .done
    tst.b (Screen_redraw_flag).w
    bne.w .done
    tst.w (Game_paused).w
    bne.w .done
    tst.w (Level_Inactive_flag).w
    bne.w .done
    cmpi.b #2,(MainCharacter+routine).w
    beq.s .player2
    cmpi.b #4,(MainCharacter+routine).w
    bne.w .done
.player2:
    cmpi.b #2,(Sidekick+routine).w
    beq.s .inputs
    cmpi.b #4,(Sidekick+routine).w
    bne.w .done
.inputs:
    btst #button_start,(Ctrl_1_Press).w
    bne.w .done
    btst #button_start,(Ctrl_2_Press).w
    bne.w .done
    cmpi.b #4,(Dynamic_Resize_Routine).w
    bhs.w .done
    tst.l (CoopSignPage0_19F).w
    bne.w .done
    cmpi.w #$2600,(Camera_X_pos).w
    bhs.w .done
    cmpi.w #$2600,(Camera_X_pos_P2).w
    bhs.w .done
    tst.w (Plc_PatternsLeft).w
    bne.w .done

    move.w sr,-(sp)
    ori.w #$700,sr
    movem.l d0-d7/a0-a6,-(sp)
    move.l (Vint_runcount).w,d0
    subq.l #1,d0
    cmp.l (HTZLagStamp).w,d0
    bne.w .restore
    move.b (VDP_control_port+4).l,d0
    ror.b #1,d0
    cmpi.b #224,d0
    blo.w .restore
    cmpi.b #HTZLateLastLine,d0
    bhi.w .restore
    move.w (VDP_control_port).l,d0
    btst #3,d0
    beq.w .restore
    movea.l (VDP_Command_Buffer_Slot).w,a1
    cmpa.w #VDP_Command_Buffer+6*14,a1
    bhi.w .restore
    lea (VDP_Command_Buffer).w,a0
    moveq #0,d1
.queue:
    cmpa.l a1,a0
    beq.s .ready
    bhi.w .restore
    tst.b 9(a0)
    bmi.w .restore
    moveq #0,d0
    move.b 3(a0),d0
    lsl.w #8,d0
    move.b 1(a0),d0
    tst.w d0
    beq.w .restore
    add.l d0,d1
    cmpi.l #768,d1
    bhi.w .restore
    lea 14(a0),a0
    bra.s .queue
.ready:
    move.b (VDP_control_port+4).l,d0
    ror.b #1,d0
    cmpi.b #HTZLateLastLine,d0
    bhi.w .restore
    cmpi.b #237,d0
    bls.s .publish
    cmpi.b #243,d0
    bhi.s .shortQueue
    cmpi.l #384,d1
    bhi.w .restore
    bra.s .publish
.shortQueue:
    cmpi.l #128,d1
    bhi.w .restore
.publish:
    move.l (Ctrl_1).w,(CNZOldPads).w
    move.b #CNZArmed,(CNZEarlyState).w
    st.b (HTZLateCall).w
.redeem:
    move.l #vdpComm(0,VSRAM,WRITE),(VDP_control_port).l
    jsr (ARZ2P_CommitVScroll16VL).l
    jsr (Vint_Level).l
    clr.b (HTZLateCall).w
.restore:
    movem.l (sp)+,d0-d7/a0-a6
    move.w (sp)+,sr
.done:
    rts

HTZLateRedemption equ HTZTryLateVInt.redeem
    shared HTZLateRedemption,HTZLateCall
    if *>$3E9C00
        error "HTZ late VBlank extension exceeds its ROM reserve"
    endif

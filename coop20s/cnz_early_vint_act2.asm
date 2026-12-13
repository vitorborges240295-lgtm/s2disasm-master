; At the start of Casino Night's lower SAT build, the upper SAT and the
; new camera state are complete. Allow the existing VBlank to publish
; them while the lower SAT is built, then flip the paired page before
; the ordinary split. The arena and signpost keep the normal path.
CNZEarlyState equ TempArray_LayerDef+$1EE
CNZOldPads equ TempArray_LayerDef+$1F0
CNZArmed equ 1
CNZTopOnly equ 2
CNZPaired equ 3

    !org CoopSelectMainLoop.stock
    jmp (CNZEnterLevel).l
    !org Level_MainLoop
    jmp (CNZStartTick).l
    !org BuildSprites_P2
    jmp (CNZBeginBottom).l
    !org SatFinish17M
    jmp (CNZFinishBottom).l
    !org $868
    jsr (CNZCommitTop).l

    !org $3E8800
CNZEnterLevel:
    cmpi.w #casino_night_zone_act_2,(Current_ZoneAndAct).w
    bne.s .native
    tst.w (Two_player_mode).w
    beq.s .native
    clr.b (CNZEarlyState).w
.native:
    jmp (ARZEnterMainLoop).l

CNZStartTick:
    cmpi.w #casino_night_zone_act_2,(Current_ZoneAndAct).w
    bne.s .native
    tst.w (Two_player_mode).w
    beq.s .native
    tst.b (CNZEarlyState).w
    beq.s .native
    move.w sr,-(sp)
    ori.w #$700,sr
    cmpi.b #CNZPaired,(CNZEarlyState).w
    bne.s .cancel
    clr.b (CNZEarlyState).w
    ; Pause reads the preceding tick's controls. Physics reads the new
    ; controls already sampled in the completed VBlank.
    move.l (Ctrl_1).w,-(sp)
    move.l (CNZOldPads).w,(Ctrl_1).w
    move.w 4(sp),sr
    jsr (PauseGame).l
    move.l (sp)+,(Ctrl_1).w
    addq.l #2,sp
    jmp (Level_MainLoop+14).l
.cancel:
    clr.b (Vint_routine).w
    clr.b (CNZEarlyState).w
    move.w (sp)+,sr
.native:
    jmp (ARZMainLoopGate).l

CNZBeginBottom:
    cmpi.w #casino_night_zone_act_2,(Current_ZoneAndAct).w
    bne.s .native
    tst.b (Level_started_flag).w
    beq.s .native
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .native
    bsr.w CNZTryArm
.native:
    jmp (SatBottomBackStock17M).l

CNZFinishBottom:
    jsr (CoopAirSatP2_16WS).l
    jsr (SatFinish17M+6).l
CNZReadyBottom:
    cmpi.w #casino_night_zone_act_2,(Current_ZoneAndAct).w
    bne.s .done
    cmpi.b #CNZTopOnly,(CNZEarlyState).w
    bne.s .done
    move.w sr,-(sp)
    ori.w #$700,sr
    not.b (SatPage17M).w
    clr.b (SatPending17M).w
    move.b #CNZPaired,(CNZEarlyState).w
    move.w (sp)+,sr
.done:
    rts

CNZCommitTop:
    cmpi.w #casino_night_zone_act_2,(Current_ZoneAndAct).w
    bne.s .native
    cmpi.b #CNZArmed,(CNZEarlyState).w
    bne.s .native
    tst.b (SatPending17M).w
    bne.s .paired
    move.b #CNZTopOnly,(CNZEarlyState).w
    not.b (SatPage17M).w
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .fullUpload
    ; Reuse the front-page transfer from the normal 20M lag path.
    jsr ($3151FC).l
    bra.s .uploadDone
.fullUpload:
    jsr (SatTopFront17M).l
.uploadDone:
    not.b (SatPage17M).w
    rts
.paired:
    move.b #CNZPaired,(CNZEarlyState).w
.native:
    jmp (ARZEarlyCommitTop).l

CNZTryArm:
.tracePRE:
    btst #6,(Graphics_Flags).w
    bne.w .done
    tst.w (Two_player_mode).w
    beq.w .done
    tst.w (Hint_flag).w
    bne.w .done
    tst.b (Do_Updates_in_H_int).w
    bne.w .done
    tst.b (Vint_routine).w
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
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .normalPlayers
    cmpi.b #2,(MainCharacter+routine).w
    beq.s .secondPlayer
    cmpi.b #4,(MainCharacter+routine).w
    bne.w .done
.secondPlayer:
    cmpi.b #2,(Sidekick+routine).w
    beq.s .playersReady
    cmpi.b #4,(Sidekick+routine).w
    bne.w .done
    bra.s .playersReady
.normalPlayers:
    cmpi.b #2,(MainCharacter+routine).w
    bne.w .done
    cmpi.b #2,(Sidekick+routine).w
    bne.w .done
.playersReady:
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
    movem.l d0-d4/a0-a2,-(sp)
.traceBEAM:
    move.b (VDP_control_port+4).l,d0
    ror.b #1,d0
    cmpi.b #164,d0
    blo.w .restore
    cmpi.b #221,d0
    bhi.w .restore
.traceDMA:
    ; There are no Plane B bank transfers in Casino Night.
    movea.l (VDP_Command_Buffer_Slot).w,a1
    cmpa.w #VDP_Command_Buffer+6*14,a1
    bhi.w .restore
    lea (VDP_Command_Buffer).w,a0
    moveq #0,d1
.queue:
    cmpa.l a1,a0
    beq.s .world
    bhi.w .restore
    tst.b 9(a0)
    bmi.w .restore
    moveq #0,d0
    move.b 3(a0),d0
    lsl.w #8,d0
    move.b 1(a0),d0
    ; A mode-68k transfer of 256 words has a zero low byte. Only a
    ; zero full length is the oversized transfer to reject.
    tst.w d0
    beq.w .restore
    add.l d0,d1
    cmpi.l #768,d1
    bhi.w .restore
    lea 14(a0),a0
    bra.s .queue
.world:
.traceWORLD:
    move.w (Ring_end_addr_P2).w,d0
    sub.w (Ring_start_addr_P2).w,d0
    cmpi.w #48*6,d0
    bhi.s .restore
.traceLIST:
    lea (Object_Display_Lists).w,a0
    moveq #total_object_display_lists-1,d4
    moveq #0,d2
    moveq #0,d3
.list:
    move.w (a0),d1
    beq.s .nextList
    add.w d1,d2
    cmpi.w #72,d2
    bhi.s .restore
    lea 2(a0),a1
    lsr.w #1,d1
    subq.w #1,d1
.entry:
    movea.w (a1)+,a2
    btst #render_flags.multi_sprite,render_flags(a2)
    beq.s .nextEntry
    moveq #0,d0
    move.b mainspr_childsprites(a2),d0
    add.w d0,d3
    cmpi.w #48,d3
    bhi.s .restore
.nextEntry:
    dbf d1,.entry
.nextList:
    lea object_display_list_size(a0),a0
    dbf d4,.list
.traceFINAL:
    move.b (VDP_control_port+4).l,d0
    ror.b #1,d0
    cmpi.b #223,d0
    bls.s .lineInTime
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .restore
    cmpi.b #229,d0
    bhi.s .restore
.lineInTime:
    cmpi.b #164,d0
    blo.s .restore
.traceARM:
    move.l (Ctrl_1).w,(CNZOldPads).w
    move.b #CNZArmed,(CNZEarlyState).w
    move.b #VintID_Level,(Vint_routine).w
.restore:
    movem.l (sp)+,d0-d4/a0-a2
    move.w (sp)+,sr
.done:
    rts

    shared CNZEarlyState,CNZBeginBottom,CNZReadyBottom,SatBottomFront17M
    if *>$3E9400
        error "CNZ early VBlank code exceeds reserved ROM"
    endif

HTZTracePRE equ CNZTryArm.tracePRE
    shared HTZTracePRE
HTZTraceBEAM equ CNZTryArm.traceBEAM
    shared HTZTraceBEAM
HTZTraceDMA equ CNZTryArm.traceDMA
    shared HTZTraceDMA
HTZTraceWORLD equ CNZTryArm.traceWORLD
    shared HTZTraceWORLD
HTZTraceLIST equ CNZTryArm.traceLIST
    shared HTZTraceLIST
HTZTraceFINAL equ CNZTryArm.traceFINAL
    shared HTZTraceFINAL
HTZTraceARM equ CNZTryArm.traceARM
    shared HTZTraceARM

; Experimental ARZ 2P scheduling. The top table is complete before
; arming VBlank. The bottom back page stays writable until its producer
; finishes and the pair is committed before the scanline-108 split.
ARZEarlyState equ TempArray_LayerDef+$1F8
ARZPreviousControls equ TempArray_LayerDef+$1FA
ARZRasterArmed equ 1
ARZRasterTopOnly equ 2
ARZRasterPaired equ 3

    !org CoopSelectMainLoop.stock
    jmp (ARZEnterMainLoop).l
    !org Level_MainLoop
    jmp (ARZMainLoopGate).l
    !org ARZBuildP1_NextPriority+10
    jmp (ARZEarlyFinishTop).l
    !org ARZBuildP2_NextPriority+10
    jmp (ARZEarlyFinishBottom).l
    !org $868
    jsr (ARZEarlyCommitTop).l

    !org $3F7A00
ARZEnterMainLoop:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    bne.s .done
    tst.w (Two_player_mode).w
    beq.s .done
    clr.b (ARZEarlyState).w
.done:
    jmp (Level_MainLoop).l

ARZMainLoopGate:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    bne.s .native
    tst.w (Two_player_mode).w
    beq.s .native
    tst.b (ARZEarlyState).w
    beq.s .native
    move.w sr,-(sp)
    ori.w #$700,sr
    cmpi.b #ARZRasterPaired,(ARZEarlyState).w
    bne.s .cancel
    clr.b (ARZEarlyState).w
    ; Preserve the ordinary pause check's input. The newly read pad
    ; belongs to the upcoming physics tick, just as after WaitForVint.
    move.l (Ctrl_1).w,-(sp)
    move.l (ARZPreviousControls).w,(Ctrl_1).w
    move.w 4(sp),sr
    jsr (PauseGame).l
    move.l (sp)+,(Ctrl_1).w
    addq.l #2,sp
    jmp (Level_MainLoop+14).l
.cancel:
    clr.b (Vint_routine).w
    clr.b (ARZEarlyState).w
    move.w (sp)+,sr
.native:
    jsr (PauseGame).l
    move.b #VintID_Level,(Vint_routine).w
    jmp (Level_MainLoop+10).l

ARZEarlyFinishTop:
    jsr (CoopSuperHudLast16ZX).l
    bhs.s .full
    move.l #0,(a2)
    bra.s .ready
.full:
    move.b #0,-5(a2)
.ready:
    bsr.w ARZTryArm
    jmp (BuildSprites_P2).l

ARZEarlyFinishBottom:
    jsr (SatFinish17M).l
    cmpi.b #ARZRasterTopOnly,(ARZEarlyState).w
    bne.s .done
    move.w sr,-(sp)
    ori.w #$700,sr
    not.b (SatPage17M).w
    clr.b (SatPending17M).w
    move.b #ARZRasterPaired,(ARZEarlyState).w
    move.w (sp)+,sr
.done:
    rts

ARZEarlyCommitTop:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    bne.s .native
    cmpi.b #ARZRasterArmed,(ARZEarlyState).w
    bne.s .native
    tst.b (SatPending17M).w
    bne.s .paired
    move.b #ARZRasterTopOnly,(ARZEarlyState).w
    not.b (SatPage17M).w
    jsr (SatTopFront17M).l
    not.b (SatPage17M).w
    rts
.paired:
    move.b #ARZRasterPaired,(ARZEarlyState).w
.native:
    jmp ($3151E6).l

ARZTryArm:
    ; Only a conservative NTSC window with no prior raster work left.
    btst #6,(Graphics_Flags).w
    bne.w .done
    tst.w (Hint_flag).w
    bne.w .done
    tst.b (Do_Updates_in_H_int).w
    bne.w .done
    tst.b (Vint_routine).w
    bne.w .done
    tst.b (ARZEarlyState).w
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
    bne.w .done
    cmpi.b #2,(Sidekick+routine).w
    bne.w .done
    btst #button_start,(Ctrl_1_Press).w
    bne.w .done
    btst #button_start,(Ctrl_2_Press).w
    bne.w .done
    cmpi.b #4,(Dynamic_Resize_Routine).w
    bhs.w .done
    ; Keep sign face changes, background bank changes, and optional
    ; decoding with the normal paired producer and VBlank sequence.
    tst.l (CoopSignPage0_19F).w
    bne.w .done
    tst.b (ARZSignCache19N).w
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
    move.b (VDP_control_port+4).l,d0
    ror.b #1,d0
    cmpi.b #176,d0
    blo.w .restore
    cmpi.b #216,d0
    bhi.w .restore
    move.b (CPZ16HD_NextFlags).w,d0
    btst #1,d0
    beq.s .banks
    cmpi.b #22,(CPZ16HD_NextTop).w
    blo.w .restore
.banks:
    moveq #0,d2
    jsr (ARZBossP2Sector16VV).l
    cmp.w ($FFFFE7F2).w,d0
    beq.s .checkP1Bank
    addq.b #1,d2
.checkP1Bank:
    move.w (Camera_BG_Y_pos).w,d0
    asr.w #5,d0
    cmp.w ($FFFFE7F0).w,d0
    beq.s .checkQueue
    tst.b d2
    bne.w .restore
.checkQueue:
    ; VBlank has room for at most one bank and 512 queued words.
    ; Ordinary character tiles use the original queue in its native order.
    movea.l (VDP_Command_Buffer_Slot).w,a1
    cmpa.w #VDP_Command_Buffer+4*14,a1
    bhi.w .restore
    lea (VDP_Command_Buffer).w,a0
    moveq #0,d1
.queueEntry:
    cmpa.l a1,a0
    beq.s .world
    bhi.w .restore
    tst.b 9(a0)
    bmi.w .restore
    moveq #0,d0
    move.b 3(a0),d0
    lsl.w #8,d0
    move.b 1(a0),d0
    beq.w .restore
    add.l d0,d1
    cmpi.l #512,d1
    bhi.w .restore
    lea 14(a0),a0
    bra.s .queueEntry
.world:
    move.w (Ring_end_addr_P2).w,d0
    sub.w (Ring_start_addr_P2).w,d0
    cmpi.w #48*6,d0
    bhi.s .restore
    lea (Object_Display_Lists).w,a0
    moveq #total_object_display_lists-1,d4
    moveq #0,d2
    moveq #0,d3
.list:
    move.w (a0),d1
    beq.s .nextList
    add.w d1,d2
    cmpi.w #64,d2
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
    move.b (VDP_control_port+4).l,d0
    ror.b #1,d0
    cmpi.b #219,d0
    bhi.s .restore
    cmpi.b #176,d0
    blo.s .restore
    move.l (Ctrl_1).w,(ARZPreviousControls).w
    move.b #ARZRasterArmed,(ARZEarlyState).w
    move.b #VintID_Level,(Vint_routine).w
.restore:
    movem.l (sp)+,d0-d4/a0-a2
    move.w (sp)+,sr
.done:
    rts

    if *>$3F8000
        error "ARZ early VBlank path exceeds reserved ROM"
    endif

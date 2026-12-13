MCZNoCull equ TempArray_LayerDef+$1C8
; Mystic Cave 2P. Keep the original 24 parallax rates, vertical
; offsets and seam. The bottom view owns the four overlapping lines.
MCZKeys equ TempArray_LayerDef+$1C0
    !org $DD94
    jmp (MCZCacheTop).l
    !org $DECA
    jmp (MCZCacheBottom).l
    !org $DE50
    move.w #108-1,d2
    !org $DE60
    jmp (MCZFillTop).l
    !org $DF96
    jmp (MCZFillBottom).l

    !org $3E9D00
; Cache by foreground X and the exact first BG half-line. The initial
; draw is cleared by Level, so never retain keys from that draw.
MCZCache macro offset,camX,bgY,resume,finished
    lea (MCZKeys+offset).w,a2
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .invalidate
    tst.b (Level_started_flag).w
    beq.s .invalidate
    move.w (camX).w,d0
    swap d0
    move.w (bgY).w,d0
    andi.w #$FFFE,d0
    cmp.l (a2),d0
    beq.s .reuse
    move.l d0,(a2)
    bra.s .build
.invalidate:
    move.l #-1,(a2)
.build:
    lea (TempArray_LayerDef).w,a2
    lea 30(a2),a3
    jmp (resume).l
.reuse:
    jmp (finished).l
    endm
MCZCacheTop:
    MCZCache 0,Camera_X_pos,Camera_BG_Y_pos,$DD9C,$DE8A
MCZCacheBottom:
    MCZCache 4,Camera_X_pos_P2,Camera_BG_Y_pos_P2,$DED2,MCZScrollDone
MCZScrollDone:
    rts
MCZFillTop:
    bsr.s MCZFillBands
    jmp ($DE8A).l
MCZFillBottom:
MCZFillBands:
    addq.w #1,d2
.next:
    sub.w d1,d2
    bhi.s .full
    add.w d2,d1
    moveq #0,d2
.full:
    neg.w d1
    add.w d1,d1
    jmp .last(pc,d1.w)
    rept 32
    move.l d0,(a1)+
    endm
.last:
    tst.w d2
    beq.s .done
    moveq #0,d1
    move.b (a3)+,d1
    move.w (a2)+,d0
    neg.w d0
    bra.s .next
.done:
    rts

; Select existing split-screen accelerators without moving any fixed
; code. Their own live-game, bounds and special-object checks remain.
MCZRoute macro entrypoint,original,fast
    !org entrypoint
    jmp (MCZNext).l
    !org MCZNext

    cmpi.b #mystic_cave_zone,(Current_Zone).w
    beq.s MCZNext+14
    jmp (original).l

    jmp (fast).l
MCZNext := *
    endm

MCZNext := *
    MCZRoute ARZSelectP1.stock,CNZSpriteSelectP1,MCZSelectTop
    MCZRoute ARZSelectP2.stock,CNZSpriteSelectP2,MCZSelectBottom
    MCZRoute Draw_FG,CNZForegroundP1,MCZFGP1
    MCZRoute Draw_FG_P2,CNZForegroundP2,MCZFGP2
    MCZRoute $46980,HTZTouchDispatch,HTZTouchDispatch+8
    MCZRoute $47DA0,HTZHUDTopNumbers,HTZHUDTopNumbers+10
    MCZRoute $47F0E,HTZHUDBottomNumbers,HTZHUDBottomNumbers+10
    MCZRoute $3D7840,CPZ1RingSAT,CPZ1RingSAT+10
; Hill Top 2P scheduler, including its pause, DMA and raster guards.
; The second table is prepared while the first is being published.
    MCZRoute CoopSelectMainLoop.stock,HTZEnterLevel,MCZEnter
    MCZRoute Level_MainLoop,HTZStartTick,MCZStart
    MCZRoute BuildSprites_P2,HTZBeginBottom,MCZBegin
    MCZRoute SatFinish17M,HTZFinishBottom,HTZFinishBottom+8
    MCZRoute Vint_Lag,HTZRecordLag,HTZRecordLag+8
    MCZRoute CPZ1ObjectDispatch.stock,RunObject,MCZRun
    !org $868
    jsr (MCZCommit).l
    !org $88C
    jsr (MCZQueue).l
    !org MCZNext
MCZEnter:
    tst.w (Two_player_mode).w
    beq.s .original
    clr.l (HTZLagStamp).w
    clr.b (HTZLateCall).w
    clr.b (CNZEarlyState).w
    move.l #-1,(MCZKeys).w
    move.l #-1,(MCZKeys+4).w
.original:
    jmp (CNZEnterLevel).l
MCZStart:
    tst.w (Two_player_mode).w
    beq.s .original
    jmp (HTZKeepArmedTick).l
.original:
    jmp (CNZStartTick).l
MCZBegin:
    cmpi.w #$2000,(Camera_X_pos).w
    bhs.s .noArm
    cmpi.w #$2000,(Camera_X_pos_P2).w
    bhs.s .noArm
    jmp (MCZSchedule).l
.noArm:
    jmp (SatBottomBackStock17M).l
MCZCommit:
    cmpi.b #mystic_cave_zone,(Current_Zone).w
    bne.s .original
    tst.w (Two_player_mode).w
    beq.s .original
    jmp (CNZCommitTop+8).l
.original:
    jmp (HTZCommitTop).l
MCZQueue:
    cmpi.b #mystic_cave_zone,(Current_Zone).w
    bne.s .original
    jmp (HTZLateLevelQueue+8).l
.original:
    jmp (HTZLateLevelQueue).l

; Only reached from EHZ2P_SelectObjectLoop.twoPlayers. Use a second
; index for live MCZ. Preserve empty slot handling and native ID order.
MCZRun:
    cmpi.b #GameModeID_Level,(Game_Mode).w
    beq.s .init
    jmp (RunObject).l
.init:
    move.w (Debug_placement_mode).w,d1
    or.b ($FFFFF7AA).w,d1
    or.b ($FFFFFF60).w,d1
    or.b (Teleport_flag).w,d1
    or.b ($FFFFF72C).w,d1
    tst.w d1
    sne (MCZNoCull).w
.scan:
    move.b (a0),d0
    beq.s .empty
.call:
    add.w d0,d0
    add.w d0,d0
    movea.l MCZIndex-4(pc,d0.w),a1
    jsr (a1)
    moveq #0,d0
    lea next_object(a0),a0
    dbf d7,.scan
    rts
.skip:
    lea next_object(a0),a0
    move.b (a0),d0
.empty:
    dbne d7,.skip
    bne.s .call
    lea next_object(a0),a0
    rts
MCZIndex:
    dc.l Obj01,Obj02,Obj03,Obj04,Obj05,Obj06,Obj07,Obj08 ; $01
    dc.l Obj09,Obj0A,Obj0B,Obj0C,Obj0D,Obj0E,Obj0F,Obj10 ; $09
    dc.l Obj11,Obj12,Obj13,Obj14,MCZSwing,Obj16,Obj17,Obj18 ; $11
    dc.l Obj19,Obj1A,Obj1B,Obj1C,Obj1D,Obj1E,MCZPlatform,Obj20 ; $19
    dc.l Obj21,Obj22,Obj23,Obj24,Obj25,MCZMonitor,Obj27,Obj28 ; $21
    dc.l Obj29,Obj2A,Obj2B,Obj2C,Obj2D,Obj2E,Obj2F,Obj30 ; $29
    dc.l Obj31,Obj32,Obj33,Obj34,Obj35,MCZSpikes,Obj37,Obj38 ; $31
    dc.l Obj39,Obj3A,Obj3B,Obj3C,Obj3D,Obj3E,Obj3F,MCZBoard ; $39
    dc.l MCZSpring,Obj42,Obj43,Obj44,Obj45,Obj46,Obj47,Obj48 ; $41
    dc.l Obj49,Obj4A,Obj4B,ObjNull,ObjNull,ObjNull,ObjNull,Obj50 ; $49
    dc.l Obj51,Obj52,Obj53,Obj54,Obj55,Obj56,Obj57,Obj58 ; $51
    dc.l Obj59,Obj5A,Obj5B,Obj5C,Obj5D,Obj5E,Obj5F,Obj60 ; $59
    dc.l Obj61,ObjNull,Obj63,Obj64,$3C5C84,Obj66,Obj67,$3D608A ; $61
    dc.l $3C5CAC,MCZCrate,Obj6B,Obj6C,Obj6D,Obj6E,Obj6F,Obj70 ; $69
    dc.l Obj71,Obj72,Obj73,$3C5CC0,MCZBrick,Obj76,Obj77,Obj78 ; $71
    dc.l Obj79,Obj7A,Obj7B,Obj7C,Obj7D,Obj7E,MCZVine,MCZMovingVine ; $79
    dc.l MCZBridge,Obj82,Obj83,Obj84,Obj85,Obj86,Obj87,Obj88 ; $81
    dc.l Obj89,Obj8A,Obj8B,$3D7940,Obj8D,Obj8D,Obj8F,Obj90 ; $89
    dc.l $3D79F0,$3D7AA0,Obj93,Obj94,Obj95,Obj94,Obj97,Obj98 ; $91
    dc.l Obj99,Obj9A,Obj9B,Obj9C,$3D7B50,MCZCrawlton,Obj9F,ObjA0 ; $99
    dc.l ObjA1,ObjA2,$3D7C00,$3D6008,$3D7CB0,$3D7D60,ObjA7,ObjA8 ; $A1
    dc.l ObjA9,ObjAA,ObjAB,ObjAC,ObjAD,ObjAE,ObjAF,ObjB0 ; $A9
    dc.l ObjB1,ObjB2,ObjB3,ObjB4,ObjB5,ObjB6,ObjB7,ObjB8 ; $B1
    dc.l ObjB9,ObjBA,ObjBB,ObjBC,ObjBD,ObjBE,ObjBF,ObjC0 ; $B9
    dc.l ObjC1,ObjC2,ObjC3,ObjC3,ObjC5,ObjC6,ObjC7,ObjC8 ; $C1
    dc.l ObjC9,ObjCA,ObjCB,ObjCC,ObjCD,ObjCE,ObjCF,ObjNull ; $C9
    dc.l ObjNull,ObjD2,ObjD3,ObjD4,ObjD5,ObjD6,ObjD7,ObjD8 ; $D1
    dc.l ObjD9,ObjDA,ObjDB,ObjDC ; $D9

; Skip two full collision calls only on proven misses. A rider,
; a push state or either player within range uses stock physics.
MCZBounds macro radius,stock
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.s stock
    move.w x_pos(a0),d1
    subi.w #radius,d1
    move.w (MainCharacter+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #radius*2,d0
    bls.s stock
    move.w (Sidekick+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #radius*2,d0
    bls.s stock
    endm
MCZPlatform:
    cmpi.b #2,routine(a0)
    bne.s .stock
    tst.b collapsing_platform_stood_on_flag(a0)
    bne.s .stock
    MCZBounds 32,.stock
    jmp (MCZDraw).l
.stock:
    jmp (Obj1F).l
MCZBoard:
    cmpi.b #2,routine(a0)
    bne.s .stock
    MCZBounds 39,.stock
    lea (Ani_obj40).l,a1
    jsr (AnimateSprite).l
    jmp (MCZDraw).l
.stock:
    jmp (Obj40).l
MCZVine:
    cmpi.b #2,routine(a0)
    bne.s .stock
    tst.l objoff_30(a0)
    bne.s .stock
    MCZBounds 12,.stock
    jmp (MCZDraw).l
.stock:
    jmp (Obj7F).l
MCZBrick:
    btst #render_flags.multi_sprite,render_flags(a0)
    bne.s .stock
    cmpi.b #4,routine(a0)
    bne.s .stock
    MCZBounds 64,.stock
    jmp (MCZDraw).l
.stock:
    jmp (Obj75).l
MCZBridge:
    btst #render_flags.multi_sprite,render_flags(a0)
    bne.s .stock
    cmpi.b #2,routine(a0)
    bne.s .stock
    tst.b objoff_36(a0)
    bne.s .stock
    lea (ButtonVine_Trigger).w,a2
    moveq #0,d0
    move.b subtype(a0),d0
    btst #0,(a2,d0.w)
    bne.s .stock
    MCZBounds 75,.stock
    jmp (MCZDraw).l
.stock:
    jmp (Obj81).l
    if *>$3EB000
        error "MCZ 2P code exceeds reserved ROM"
    endif
; Act-start graphics. Keep the ROM originals for every other consumer.
; Use the same two-pattern quota and VRAM addresses as the decoder.
    !org $3E3500
MCZArt:
    BINCLUDE "coop20s/mcz_art.bin"
MCZArtEnd:
    if MCZArtEnd-MCZArt<>$1000
        error "Expected 128 MCZ tiles"
    endif
    !org $1894
    jmp (MCZSetupPLC).l
    !org $1926
    jmp (MCZWritePLC).l
    !org $3E4500
MCZSetupPLC:
    movea.l (Plc_Buffer).w,a0
    cmpi.b #mystic_cave_zone,(Current_Zone).w
    bne.s .native
    tst.w (Two_player_mode).w
    beq.s .native
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .native
    cmpa.l #ArtNem_Explosion,a0
    beq.s .raw
    cmpa.l #ArtNem_SuperSonic_stars,a0
    beq.s .raw
    cmpa.l #ArtNem_Bubbles,a0
    beq.s .raw
    cmpa.l #ArtNem_Mouse,a0
    beq.s .raw
    cmpa.l #ArtNem_Chicken,a0
    beq.s .raw
    jmp (MCZBossPLC).l
.native:
    lea (NemDec_WriteAndStay).l,a3
    jmp ($189E).l
.raw:
    move.w (a0),d2
    andi.w #$7FFF,d2
    lea (MCZArt).l,a3
    cmpa.l #ArtNem_Mouse,a0
    beq.s .publish
    lea $280(a3),a3
    cmpa.l #ArtNem_Chicken,a0
    beq.s .publish
    lea $200(a3),a3
    cmpa.l #ArtNem_Explosion,a0
    beq.s .publish
    lea $880(a3),a3
    cmpa.l #ArtNem_Bubbles,a0
    beq.s .publish
    lea $140(a3),a3
.publish:
    move.l a3,(Plc_Buffer).w
    move.w d2,(Plc_PatternsLeft).w
    rts
MCZWritePLC:
    movea.l (Plc_Buffer).w,a0
    cmpa.l #MCZArt,a0
    blo.s .boss
    cmpa.l #MCZArtEnd,a0
    bhs.s .native
.tile:
    rept 8
    move.l (a0)+,(a4)
    endm
    subq.w #1,(Plc_PatternsLeft).w
    beq.s .pop
    subq.w #1,(Plc_FramePatternsLeft).w
    bne.s .tile
    move.l a0,(Plc_Buffer).w
    rts
.pop:
    jmp (ProcessDPLC_Pop).l
.boss:
    jmp (MCZWriteBoss).l
.native:
    movea.l (Plc_PtrNemCode).w,a3
    jmp ($192E).l

; The recovered Hill Top guard is already inside the shared live 2P
; camera checks. Use the same scroll as MCZ1 up to the boss approach.
    !org HTZCameraGate.otherZone
    jmp (MCZCamera).l
    !org $3E4600
MCZCamera:
    cmpi.w #mystic_cave_zone_act_2,(Current_ZoneAndAct).w
    bne.s .other
    tst.b (Dynamic_Resize_Routine).w
    bne.s .native
    cmpi.w #$2000,(Camera_X_pos).w
    bhs.s .native
    cmpi.w #$2000,(Camera_X_pos_P2).w
    bhs.s .native
    jmp ($34395A).l
.native:
    jmp ($343A18).l
.other:
    jmp ($343940).l
    if *>$3E5140
        error "MCZ camera exceeds reserve"
    endif

; Two of the 16EB Nemesis banks start at odd ROM addresses. Never
; read their headers with MOVE.W. Keep all five destinations in the PLC.
    !org $2B4000
MCZBossData:
    BINCLUDE "coop20s/mcz_boss.bin"
MCZBossEnd:
    if MCZBossEnd-MCZBossData<>326*32
        error "Unexpected MCZ boss graphics size"
    endif
    !org CoopPLCQuotaSafe.two
    jmp (MCZQuota).l
    !org $3EAA00
MCZQuota:
    cmpi.l #MCZBossData,(Plc_Buffer).w
    blo.s .normal
    cmpi.l #MCZBossEnd,(Plc_Buffer).w
    bhs.s .normal
    ; Eight tiles per VBlank. All banks finish before the spawn timer.
    move.w #8,(Plc_FramePatternsLeft).w
    moveq #0,d0
    move.w (Plc_Buffer+4).w,d0
    addi.w #$100,(Plc_Buffer+4).w
    jmp (ProcessDPLC_Main).l
.normal:
    move.w #2,(Plc_FramePatternsLeft).w
    jmp (CoopPLCQuotaSafe.two+6).l
MCZWriteBoss:
    cmpa.l #MCZBossData,a0
    blo.s .native
    cmpa.l #MCZBossEnd,a0
    bhs.s .native
    jmp (MCZWritePLC.tile).l
.native:
    jmp (MCZWritePLC.native).l
MCZBossPLC:
    cmpa.l #ArtNem_MCZBoss_CoopBank0_16EB,a0
    bne.s .next0
    lea (MCZBossData+$0).l,a3
    moveq #72,d2
    jmp (MCZSetupPLC.publish).l
.next0:
    cmpa.l #ArtNem_MCZBoss_CoopBank1_16EB,a0
    bne.s .next1
    lea (MCZBossData+$900).l,a3
    moveq #12,d2
    jmp (MCZSetupPLC.publish).l
.next1:
    cmpa.l #ArtNem_MCZBoss_CoopBank2_16EB,a0
    bne.s .next2
    lea (MCZBossData+$A80).l,a3
    moveq #84,d2
    jmp (MCZSetupPLC.publish).l
.next2:
    cmpa.l #ArtNem_MCZBoss_CoopBank3_16EB,a0
    bne.s .next3
    lea (MCZBossData+$1500).l,a3
    moveq #102,d2
    jmp (MCZSetupPLC.publish).l
.next3:
    cmpa.l #ArtNem_MCZBoss_CoopBank4_16EB,a0
    bne.s .next4
    lea (MCZBossData+$21C0).l,a3
    moveq #56,d2
    jmp (MCZSetupPLC.publish).l
.next4:
    jmp (MCZSetupPLC.native).l
    if *>$3EAC00
        error "MCZ boss PLC exceeds reserve"
    endif

; The HUD scans pending headers before the first tile transfer. Read
; the same 15-bit count bytewise so odd sources are safe here as well.
    !org $308994
    jsr (MCZReadCount).l
    !org $3EAC00
MCZReadCount:
    move.b (a0),d2
    lsl.w #8,d2
    move.b 1(a0),d2
    andi.w #$7FFF,d2
    rts

; Adapt the CNZ2 and HTZ guards. The raw art writer has fixed cost,
; so it is safe to use the normal early schedule with this queue.
    !org $3EA500
MCZSchedule:
    tst.b (Level_started_flag).w
    beq.s .native
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .native
    bsr.s MCZTryArm
    tst.b (CNZEarlyState).w
    bne.s .native
    jsr (HTZTryLateVInt).l
.native:
    jmp (SatBottomBackStock17M).l
MCZTryArm:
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
    cmpi.b #2,(MainCharacter+routine).w
    beq.s .secondPlayer
    cmpi.b #4,(MainCharacter+routine).w
    bne.w .done
.secondPlayer:
    cmpi.b #2,(Sidekick+routine).w
    beq.s .playersReady
    cmpi.b #4,(Sidekick+routine).w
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
    tst.w (Plc_PatternsLeft).w
    beq.s .plcReady
    cmpi.l #MCZArt,(Plc_Buffer).w
    blo.w .done
    cmpi.l #MCZArtEnd,(Plc_Buffer).w
    bhs.w .done
.plcReady:
    move.w sr,-(sp)
    ori.w #$700,sr
    movem.l d0-d4/a0-a2,-(sp)
.traceBEAM:
    move.b (VDP_control_port+4).l,d0
    ror.b #1,d0
    cmpi.b #158,d0
    blo.w .restore
    cmpi.b #221,d0
    bhi.w .restore
.traceDMA:
    ; Both MCZ backgrounds are preloaded into Plane B.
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
    cmpi.w #72,(MCZListSize).w
    bhi.s .restore
    ; Chains now cost less per child in both tables.
    cmpi.w #64,(MCZChildCount).w
    bhi.s .restore
.traceFINAL:
    move.b (VDP_control_port+4).l,d0
    ror.b #1,d0
    cmpi.b #225,d0
    bhi.s .restore
    cmpi.b #158,d0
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
    if *>$3EA800
        error "MCZ scheduler exceeds reserve"
    endif
; These tail calls serve only objects already dispatched by MCZRun.
; Outside ordinary gameplay retain the full shared draw checks.
    !org $3EA800
MCZDraw:
    btst #render_flags.explicit_height,render_flags(a0)
    bne.w .full
    tst.b render_flags(a0)
    bmi.s .queue
    tst.b (MCZNoCull).w
    bne.s .queue
    moveq #0,d3
    move.b width_pixels(a0),d3
    addi.w #32,d3
    move.w x_pos(a0),d4
    add.w d3,d4
    add.w d3,d3
    addi.w #320,d3
    move.w y_pos(a0),d5
    addi.w #64,d5
    move.w d4,d0
    sub.w (Camera_X_pos).w,d0
    cmp.w d3,d0
    bhs.s .lower
    move.w d5,d0
    sub.w (Camera_Y_pos).w,d0
    andi.w #$7FF,d0
    cmpi.w #352,d0
    blo.s .queue
.lower:
    sub.w (Camera_X_pos_P2).w,d4
    cmp.w d3,d4
    bhs.s .done
    sub.w (Camera_Y_pos_P2).w,d5
    andi.w #$7FF,d5
    cmpi.w #352,d5
    bhs.s .done
.queue:
    jmp (Coop20S_3D8400_normal).l
.done:
    rts
.full:
    jmp (DisplaySprite).l

MCZSpikes:
    tst.b routine(a0)
    beq.s .stock
    tst.b subtype(a0)
    bne.s .stock
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.s .stock
    tst.b render_flags(a0)
    bpl.w MCZDraw
    moveq #0,d1
    move.b width_pixels(a0),d1
    addi.w #11,d1
    move.w x_pos(a0),d2
    sub.w d1,d2
    add.w d1,d1
    move.w (MainCharacter+x_pos).w,d0
    sub.w d2,d0
    cmp.w d1,d0
    bls.s .stock
    move.w (Sidekick+x_pos).w,d0
    sub.w d2,d0
    cmp.w d1,d0
    bhi.w MCZDraw
.stock:
    moveq #0,d0
    move.b routine(a0),d0
    jmp (Obj36+6).l

MCZMonitor:
    cmpi.w #$0200,routine(a0)
    bne.s .stock
    MCZBounds 26,.stock
    lea (Ani_obj26).l,a1
    jsr (AnimateSprite).l
    bra.w MCZDraw
.stock:
    jmp (CPZ1MonitorCollision).l

MCZSpring:
    move.b routine(a0),d0
    beq.s .stock
    cmpi.b #6,d0
    bhi.s .stock
    MCZBounds 40,.stock
    lea ($1CD60).l,a1
    jsr (AnimateSprite).l
    bra.w MCZDraw
.stock:
    jmp (CPZ1Spring+10).l

MCZMovingVine:
    cmpi.b #2,routine(a0)
    bne.s .stock
    tst.l objoff_30(a0)
    bne.s .stock
    tst.b objoff_36(a0)
    bne.s .stock
    tst.w objoff_38(a0)
    bne.s .stock
    MCZBounds 16,.stock
    bra.w MCZDraw
.stock:
    jmp (Obj80).l
    if *>$3EB000
        error "MCZ display exceeds reserve"
    endif
; Based on Casino Night's 2P priority traversal. Tally the same list
; and child counts while building P1. The lower pass uses that budget
; without rereading all object slots with interrupts masked.
MCZListSize equ TempArray_LayerDef+$1CA
MCZChildCount equ MCZListSize+2
MCZWalker macro camera,viewport,lower,signRender,finish
    if ~~lower
        clr.l (MCZListSize).w
    endif
    lea (camera).w,a6
.priority:
    move.w (a4),d6
    beq.w .nextPriority
    if ~~lower
        add.w d6,(MCZListSize).w
    endif
    lea 2(a4),a5
    lsr.w #1,d6
    subq.w #1,d6
.object:
    movea.w (a5)+,a0
    cmpa.w #Dynamic_Object_RAM,a0
    bhs.s .present
    if lower
        cmpa.w #WaterSurface1,a0
        beq.w .nextObject
        cmpa.w #WaterSurface2,a0
        beq.w .nextObject
    else
        cmpa.w #CPZ2P_WaterSurface1,a0
        beq.w .nextObject
        cmpa.w #CPZ2P_WaterSurface2,a0
        beq.w .nextObject
    endif
.present:
    tst.b id(a0)
    beq.w .nextObject
    if ~~lower
        bclr #render_flags.on_screen,render_flags(a0)
    endif
    moveq #0,d4
    move.b render_flags(a0),d4
    btst #render_flags.multi_sprite,d4
    bne.w .multi
    move.b d4,d1
    andi.b #1<<render_flags.level_fg|1<<render_flags.level_bg,d1
    beq.s .fixedPosition
    moveq #0,d0
    move.b width_pixels(a0),d0
    move.w x_pos(a0),d3
    sub.w (a6),d3
    move.w d3,d1
    add.w d0,d1
    bmi.w .nextObject
    move.w d3,d1
    sub.w d0,d1
    cmpi.w #screen_width,d1
    bge.w .nextObject
    addi.w #spriteScreenPositionX(0),d3
    move.w y_pos(a0),d2
    sub.w 4(a6),d2
    btst #render_flags.explicit_height,d4
    beq.s .approximateY
    moveq #0,d0
    move.b y_radius(a0),d0
    move.w d2,d1
    add.w d0,d1
    bmi.w .nextObject
    move.w d2,d1
    sub.w d0,d1
    cmpi.w #screen_height,d1
    bge.w .nextObject
    addi.w #spriteScreenPositionY2P(viewport),d2
    bra.s .mapping
.approximateY:
    addi.w #32,d2
    cmpi.w #screen_height+64,d2
    bhs.w .nextObject
    addi.w #spriteScreenPositionY2P(viewport)-32,d2
    bra.s .mapping
.fixedPosition:
    move.w y_pixel(a0),d2
    move.w x_pixel(a0),d3
    addi.w #spriteScreenPositionY2P(viewport)-spriteScreenPositionY(0),d2
.mapping:
    movea.l mappings(a0),a1
    moveq #0,d1
    btst #render_flags.static_mappings,d4
    bne.s .draw
    move.b mapping_frame(a0),d1
    move.b id(a0),d0
    cmpi.b #ObjID_TailsSS,d0
    bls.s .specialMapping
    cmpi.b #ObjID_BossExplosion,d0
    beq.s .specialMapping
    cmpi.b #ObjID_RingPrize,d0
    beq.w .prize
    cmpi.b #ObjID_Monitor,d0
    bne.s .ordinaryMapping
    cmpi.b #1,subtype(a0)
    beq.s .lifeMonitor
    cmpi.b #2,subtype(a0)
    bne.s .ordinaryMapping
.lifeMonitor:
    cmpi.b #2,d1
    beq.s .lifeFrame
    cmpi.b #3,d1
    bne.s .ordinaryMapping
.lifeFrame:
    moveq #2+lower,d1
.ordinaryMapping:
    add.w d1,d1
    adda.w (a1,d1.w),a1
    bra.s .pieces
.specialMapping:
    jsr (signRender).l
.pieces:
    move.w (a1)+,d1
    subq.w #1,d1
    bmi.s .mark
.draw:
    move.b d4,d0
    andi.b #3,d0
    bne.s .flip
    movea.w art_tile(a0),a3
    jsr (CPZ1DrawSpriteNoFlip).l
    bra.s .mark
.flip:
    jsr (DrawSprite_2P).l
.mark:
    bset #render_flags.on_screen,render_flags(a0)
.nextObject:
    dbf d6,.object
    if lower
        tst.b (Teleport_flag).w
        bne.s .nextPriority
        clr.w (a4)
    endif
.nextPriority:
    lea object_display_list_size(a4),a4
    dbf d7,.priority
    jmp (finish+8).l

; ObjDC's eight stock ring mappings each contain one piece at Y=-8.
; This runs only after stock culling, and keeps the exact wrap, link,
; art-tile addition, frame-8 blank, and 80-piece SAT limit.
.prize:
    cmpa.l #Obj25_MapUnc_12382,a1
    bne.w .ordinaryMapping
    cmpi.b #8,d1
    bhi.w .ordinaryMapping
    beq.w .mark
    move.b d4,d0
    andi.b #3,d0
    bne.w .ordinaryMapping
    cmpi.b #80,d5
    bhs.w .mark
    lsl.w #3,d1
    lea .prizeFrames(pc,d1.w),a1
    subq.w #8,d2
    move.w d2,(a2)+
    move.b (a1),(a2)+
    addq.b #1,d5
    move.b d5,(a2)+
    move.w 2(a1),d0
    add.w art_tile(a0),d0
    move.w d0,(a2)+
    add.w 4(a1),d3
    andi.w #$1FF,d3
    bne.s .prizeX
    addq.w #1,d3
.prizeX:
    move.w d3,(a2)+
    bra.w .mark
.prizeFrames:
    dc.w $0400,$0000,-8,0
    dc.w $0400,$0002,-8,0
    dc.w $0000,$0004,-4,0
    dc.w $0400,$0802,-8,0
    dc.w $0400,$0005,-8,0
    dc.w $0400,$1805,-8,0
    dc.w $0400,$0805,-8,0
    dc.w $0400,$1005,-8,0

.multi:
    if ~~lower
        moveq #0,d0
        move.b mainspr_childsprites(a0),d0
        add.w d0,(MCZChildCount).w
    endif
    moveq #0,d0
    move.b mainspr_width(a0),d0
    move.w x_pos(a0),d3
    sub.w (a6),d3
    move.w d3,d1
    add.w d0,d1
    bmi.w .nextObject
    move.w d3,d1
    sub.w d0,d1
    cmpi.w #screen_width,d1
    bge.w .nextObject
    addi.w #spriteScreenPositionX(0),d3
    move.w y_pos(a0),d2
    sub.w 4(a6),d2
    btst #render_flags.explicit_height,d4
    beq.s .approximateMultiY
    moveq #0,d0
    move.b mainspr_height(a0),d0
    move.w d2,d1
    add.w d0,d1
    bmi.w .nextObject
    move.w d2,d1
    sub.w d0,d1
    cmpi.w #screen_height,d1
    bge.w .nextObject
    addi.w #spriteScreenPositionY2P(viewport),d2
    bra.s .mainFrame
.approximateMultiY:
    addi.w #32,d2
    cmpi.w #screen_height+64,d2
    bhs.w .nextObject
    addi.w #spriteScreenPositionY2P(viewport)-32,d2
.mainFrame:
    movem.l a4-a6,-(sp)
    movea.l a6,a4
    movea.w art_tile(a0),a3
    movea.l mappings(a0),a5
    moveq #0,d1
    move.b mainspr_mapframe(a0),d1
    beq.s .children
    add.w d1,d1
    movea.l a5,a1
    adda.w (a1,d1.w),a1
    move.w (a1)+,d1
    subq.w #1,d1
    bmi.s .children
    move.w d4,-(sp)
    jsr (ChkDrawSprite_2P).l
    move.w (sp)+,d4
.children:
    bset #render_flags.on_screen,render_flags(a0)
    lea subspr_data(a0),a6
    moveq #0,d0
    move.b mainspr_childsprites(a0),d0
    subq.w #1,d0
    bcs.w .finishMulti
    moveq #1,d1
    cmpa.l #Obj81_MapUnc_2A24E,a5
    beq.s .resolve
    cmpa.l #Obj75_MapUnc_28D8A,a5
    beq.s .resolve
    cmpa.l #Obj15_Obj7A_MapUnc_10256,a5
    bne.s .head
    ; The first link of a swing may be its two-piece anchor.
    cmpi.b #2,5(a6)
    bne.s .resolve
    move.w d0,-(sp)
    move.w (a6)+,d3
    sub.w (a4),d3
    addi.w #spriteScreenPositionX(0),d3
    move.w (a6)+,d2
    sub.w 4(a4),d2
    addi.w #spriteScreenPositionY2P(viewport),d2
    addq.w #2,a6
    lea (Map_obj7A_a_0024+2).l,a1
    moveq #1,d1
    moveq #0,d4
    jsr (CPZ1DrawSpriteNoFlip).l
    move.w (sp)+,d0
    subq.w #1,d0
    bcs.w .finishMulti
    moveq #1,d1
    bra.s .resolve
.head:
    cmpa.l #Obj9E_MapUnc_37FF2,a5
    bne.w .normal
    moveq #2,d1
.resolve:
    movea.l a5,a1
    move.w d1,d3
    add.w d3,d3
    adda.w (a1,d3.w),a1
    move.w 6(a1),d2
    add.w a3,d2
    move.w #spriteScreenPositionY2P(viewport)-8,d3
    sub.w 4(a4),d3
    movea.w d3,a1
.link:
    cmp.b 5(a6),d1
    bne.w .normal
    cmpi.b #80,d5
    bhs.w .finishMulti
    move.w (a6)+,d3
    sub.w (a4),d3
    addi.w #spriteScreenPositionX(0)-8,d3
    andi.w #$1FF,d3
    bne.s .nonzero
    addq.w #1,d3
.nonzero:
    move.w (a6)+,d4
    add.w a1,d4
    move.w d4,(a2)+
    move.b #4,(a2)+
    addq.b #1,d5
    move.b d5,(a2)+
    move.w d2,(a2)+
    move.w d3,(a2)+
    addq.l #2,a6
    dbf d0,.link
    bra.s .finishMulti
.normal:
    moveq #0,d4
    move.b render_flags(a0),d4
.child:
    swap d0
    move.w (a6)+,d3
    sub.w (a4),d3
    addi.w #spriteScreenPositionX(0),d3
    move.w (a6)+,d2
    sub.w 4(a4),d2
    addi.w #spriteScreenPositionY2P(viewport),d2
    addq.w #1,a6
    moveq #0,d1
    move.b (a6)+,d1
    add.w d1,d1
    movea.l a5,a1
    adda.w (a1,d1.w),a1
    move.w (a1)+,d1
    subq.w #1,d1
    bmi.s .nextChild
    move.w d4,-(sp)
    jsr (ChkDrawSprite_2P).l
    move.w (sp)+,d4
.nextChild:
    swap d0
    dbf d0,.child
.finishMulti:
    movem.l (sp)+,a4-a6
    bra.w .nextObject
    endm

    !org $3E4700
MCZSelectTop:
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .native
    tst.b (Level_started_flag).w
    bne.s MCZTop
.native:
    jmp (BuildSprites_P1_LevelLoop).l
MCZTop:
    MCZWalker Camera_X_pos,0,0,CoopSignRenderP1_19F,BuildSprites_P1_NextLevel
MCZSelectBottom:
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .native
    tst.b (Level_started_flag).w
    bne.s MCZBottom
.native:
    jmp (BuildSprites_P2_LevelLoop).l
MCZBottom:
    MCZWalker Camera_X_pos_P2,screen_height,1,CoopSignRenderP2_19F,BuildSprites_P2_NextLevel
    if *>$3E5140
        error "MCZ walkers exceed reserve"
    endif

    !org $3EAC40
; MCZ crates move on one axis by exactly one pixel per tick. Preserve
; the fractional position and the old X for players riding a crate.
MCZCrate:
    cmpi.b #4,routine(a0)
    bne.s .stock
    move.w x_pos(a0),-(sp)
    move.w x_vel(a0),d0
    beq.s .vertical
    asr.w #8,d0
    add.w d0,x_pos(a0)
    bra.s .wait
.vertical:
    move.w y_vel(a0),d0
    asr.w #8,d0
    add.w d0,y_pos(a0)
.wait:
    subq.w #1,objoff_34(a0)
    bne.s .ready
    jsr (loc_27CA2).l
.ready:
    tst.b render_flags(a0)
    bpl.s .draw
    MCZBounds 43,.hit
.draw:
    addq.l #2,sp
    bra.w MCZDraw
.hit:
    jmp (loc_27C7A).l
.stock:
    jmp (Obj6A).l

; Keep the parent and every link alive. A distant idle head cannot
; start an attack unless a player is within 128 px horizontally.
MCZCrawlton:
    cmpi.b #2,objoff_3B(a0)
    bne.s .other
    move.w x_pos(a0),d1
    subi.w #128,d1
    move.w (MainCharacter+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #256,d0
    bls.s .check
    move.w (Sidekick+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #256,d0
    bhi.w MCZDraw
.check:
    jmp (loc_37E42).l
.other:
    jmp (Obj9E).l

MCZSwing:
    btst #render_flags.multi_sprite,render_flags(a0)
    bne.s .chain
    cmpi.b #2,routine(a0)
    bne.s .stock
    move.w x_pos(a0),-(sp)
    jsr (sub_FE70).l
    MCZBounds 24,.contact
    addq.l #2,sp
    bra.w MCZDraw
.contact:
    jmp (Obj15_State2+8).l
.chain:
    move.w #object_display_list_size*4,d0
    jmp (DisplaySprite3).l
.stock:
    jmp (Obj15).l

    if *>$3EB000
        error "MCZ movement exceeds reserve"
    endif
; Chemical Plant 2's precomputed pairs, in two banks of 128 chunks.
; MCZ has no chunk animation. Read the live layout for every strip.
    !org $2B7000
MCZLowerChunks:
    BINCLUDE "coop20s/mcz_fg0.bin"
    if *<>$2BF000
        error "MCZ chunk bank 0 size"
    endif
    !org $2D3000
MCZUpperChunks:
    BINCLUDE "coop20s/mcz_fg1.bin"
    if *<>$2DB000
        error "MCZ chunk bank 1 size"
    endif
    !org $3E7000
MCZFGP1:
    tst.w (Two_player_mode).w
    beq.s .stock
    tst.b (Level_started_flag).w
    bne.s MCZStrips
.stock:
    jmp (ARZFGP1_19L).l
MCZFGP2:
    tst.w (Two_player_mode).w
    beq.s .stock
    tst.b (Level_started_flag).w
    bne.s MCZStrips
.stock:
    jmp (ARZFGP2_19L).l
MCZStrips:
    tst.b (a2)
    beq.s .done
    movem.l d0-d7/a0-a6,-(sp)
    move.l #vdpComm(VRAM_Plane_A_Name_Table,VRAM,WRITE),d7
    cmpi.w #vdpComm(VRAM_Plane_A_Name_Table_2P,VRAM,WRITE)>>16,d2
    bne.s .write
    move.l #vdpComm(VRAM_Plane_A_Name_Table_2P,VRAM,WRITE),d7
.write:
    lea (MCZLowerChunks).l,a1
    bsr.s MCZDrawForegroundStrips
    movem.l (sp)+,d0-d7/a0-a6
.done:
    rts

MCZDrawForegroundStrips:
    bclr #scroll_flag_fg_up,(a2)
    beq.s .down
    move.w 4(a3),d4
    subi.w #block_height,d4
    bsr.s MCZForegroundRow
.down:
    bclr #scroll_flag_fg_down,(a2)
    beq.s .left
    move.w 4(a3),d4
    addi.w #screen_height,d4
    bsr.s MCZForegroundRow
.left:
    bclr #scroll_flag_fg_left,(a2)
    beq.s .right
    move.w (a3),d5
    subi.w #block_width,d5
    bsr.w MCZForegroundColumn
.right:
    bclr #scroll_flag_fg_right,(a2)
    beq.s .done
    move.w (a3),d5
    addi.w #screen_width,d5
    bra.w MCZForegroundColumn
.done:
    rts

; For a horizontal strip the VDP auto-increments. Resolve the live layout
; once per chunk, reload the port address only on a name-table row wrap.
MCZForegroundRow:
    move.l a4,-(sp)
    move.w (a3),d5
    subi.w #block_width,d5
    jsr (CPZ2StreamCommand).l
    move.l d0,(a5)
    andi.l #$FF80FFFF,d0
    move.w d4,d3
    add.w d3,d3
    andi.w #$F00,d3
    adda.w d3,a4
    andi.w #$70,d4
    move.w d5,d6
    lsr.w #3,d6
    andi.w #$E,d6
    lsr.w #7,d5
    andi.w #$7F,d5
    moveq #1+screen_width/block_width+1,d1
    bsr.s .chunk
    adda.w d6,a0
    adda.w d6,a0
    lsr.w #1,d6
    neg.w d6
    addq.w #8,d6
    bra.s .run
.next:
    addq.w #1,d5
    andi.w #$7F,d5
    move.w d5,d3
    andi.w #3,d3
    bne.s .sameLine
    move.l d0,(a5)
.sameLine:
    bsr.s .chunk
    moveq #8,d6
    cmp.w d6,d1
    bhs.s .run
    move.w d1,d6
.run:
    sub.w d6,d1
    neg.w d6
    add.w d6,d6
    jmp .tail(pc,d6.w)
    rept 8
    move.l (a0)+,(a6)
    endm
.tail:
    tst.w d1
    bne.s .next
    movea.l (sp)+,a4
    rts
.chunk:
    moveq #0,d3
    move.b (a4,d5.w),d3
    lsl.w #8,d3
    add.w d4,d3
    add.w d4,d3
    bra.w MCZChunkAddress

MCZForegroundColumn:
    move.w 4(a3),d4
    subi.w #block_height,d4
    jsr (CPZ2StreamCommand).l
    move.l d0,d1
    moveq #1+screen_height/block_height+1-1,d6
    bsr.s .chunk
.write:
    move.l d1,(a5)
    move.l (a0),(a6)
    adda.w #chunk_width/block_width*4,a0
    addi.l #$00800000,d1
    andi.l #$EFFFFFFF,d1
    addi.w #block_height,d4
    move.w d4,d0
    andi.w #$70,d0
    bne.s .sameChunk
    bsr.s .chunk
.sameChunk:
    dbf d6,.write
    rts
.chunk:
    jsr (GetAddressOfBlockInChunk).l
    move.w a0,d3
    add.w d3,d3
MCZChunkAddress:
    tst.w d3
    bmi.s .high
    lea (a1,d3.w),a0
    rts
.high:
    lea (MCZUpperChunks+$8000).l,a0
    adda.w d3,a0
    rts
    if *>$3E7400
        error "MCZ foreground exceeds reserve"
    endif

; Keep the game's two constant horizontal scroll values for MTZ1/2.
; Use exactly the same split on the third approach. The guards at
; $34247C already check interlace, VDP split, gameplay and teleport.
    !org $3437B0
    jmp (MetroFlat).l
    !org $3FEA80
MetroFlat:
    cmpi.w #metropolis_zone_act_3,(Current_ZoneAndAct).w
    bne.s .ht
    cmpi.b #8,(Dynamic_Resize_Routine).w
    bhs.s .normal
    tst.b ($FFFFFF60).w
    beq.s .flat
.normal:
    moveq #0,d1
    rts
.ht:
    cmpi.w #hill_top_zone_act_1,(Current_ZoneAndAct).w
    beq.s .flat
    jmp ($3437B8).l
.flat:
    moveq #1,d1
    rts
    if *>$3FF000
        error "Metropolis scroll overflow"
    endif

; Both Metropolis viewports use the same page flip as Casino Night.
; Let its bounded VInt upload P1 while P2 finishes. Use ordinary
; timing in cutscenes, at the goal or during a redraw.
    !org MTZ16WU_BuildSprites_P2
    jmp (MetroBottom).l
    !org $279A00
MetroBottom:
    cmpi.b #wing_fortress_zone,(Current_Zone).w
    beq.s .native
    tst.b (Level_started_flag).w
    beq.s .native
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .native
    tst.b ($FFFFFF60).w
    bne.s .native
    tst.l (CoopSignPage0_19F).w
    bne.s .native
    bsr.s MetroArm
    tst.b (CNZEarlyState).w
    bne.s .native
    jsr (HTZTryLateVInt).l
.native:
    jmp (SatBottomBackMTZ17M).l
MetroArm:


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
    ; Both controllers are sampled by VInt even on the hurt and
    ; respawn paths. Stay on ordinary timing during a level reload.
    tst.b (Level_started_flag).w
    beq.w .done
    tst.w (Level_Inactive_flag).w
    bne.w .done
    btst #button_start,(Ctrl_1_Press).w
    bne.w .done
    btst #button_start,(Ctrl_2_Press).w
    bne.w .done
    tst.w (Plc_PatternsLeft).w
    beq.s .ok
    cmpi.l #MetroArt,(Plc_Buffer).w
    blo.w .done
    cmpi.l #MetroArtEnd,(Plc_Buffer).w
    blo.s .ok
    cmpi.l #MCZArt,(Plc_Buffer).w
    blo.w .done
    cmpi.l #MCZArtEnd,(Plc_Buffer).w
    bhs.w .done
.ok:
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
    ; Keep the DMA budget used for the two preloaded backgrounds.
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
    if *>$27A000
        error "Metro VInt overflow"
    endif

; Extend Hill Top's missed-blank recovery. Its validator checks
; interlace, the lag stamp, pending upload sizes and the remaining
; blank lines before committing a late pair of tables.
MetroStamp:
    cmpi.b #metropolis_zone,(Current_Zone).w
    beq.s .mtz
    cmpi.b #metropolis_zone_2,(Current_Zone).w
    bne.s .default
.mtz:
    jmp (HTZRecordLag+8).l
.default:
    jmp (HTZRecordLag).l
MetroQueue:
    cmpi.b #metropolis_zone,(Current_Zone).w
    beq.s .mtz
    cmpi.b #metropolis_zone_2,(Current_Zone).w
    bne.s .default
.mtz:
    jmp (HTZLateLevelQueue+8).l
.default:
    jmp (HTZLateLevelQueue).l
MetroEntry:
    cmpi.b #wing_fortress_zone,(Current_Zone).w
    beq.s .wf
    tst.w (Two_player_mode).w
    beq.s .wf
    clr.l (HTZLagStamp).w
    clr.b (HTZLateCall).w
.wf:
    jmp (CNZEnterLevel+8).l
    if *>$27A000
        error "Metropolis VInt overflow"
    endif
    !org WingOil+12*26+20
    jmp (MetroStamp).l
    !org WingOil+15*26+20
    jmp (MetroQueue).l

; Same live 2P traversal as Emerald Hill. d1 holds the zone byte from
; WingRun. Only use the per-act handlers outside the shared arena.
    !org $2DF200
MetroChoose:
    cmpi.b #metropolis_zone,d1
    beq.s .check
    cmpi.b #metropolis_zone_2,d1
    bne.s .native
.check:
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .native
    tst.b ($FFFFFF60).w
    bne.s .native
    tst.w (Two_player_mode).w
    bne.s MetroRun
.native:
    jmp (RunObject).l
MetroRun:
    move.w (Debug_placement_mode).w,d1
    or.b ($FFFFF7AA).w,d1
    or.b ($FFFFFF60).w,d1
    or.b (Teleport_flag).w,d1
    or.b ($FFFFF72C).w,d1
    tst.w d1
    sne (MCZNoCull).w
    bsr.w MetroBands
.scan:
    move.b (a0),d0
    beq.s .empty
.call:
    add.w d0,d0
    add.w d0,d0
    movea.l MetroIndex-4(pc,d0.w),a1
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
MetroIndex:
    dc.l Obj01,Obj02,Obj03,Obj04,Obj05,Obj06,Obj07,Obj08 ; $01
    dc.l Obj09,Obj0A,Obj0B,Obj0C,Obj0D,Obj0E,Obj0F,Obj10 ; $09
    dc.l Obj11,Obj12,Obj13,Obj14,Obj15,Obj16,Obj17,Obj18 ; $11
    dc.l Obj19,Obj1A,Obj1B,Metro1C,Obj1D,Obj1E,Obj1F,Obj20 ; $19
    dc.l Obj21,Obj22,Obj23,Obj24,Obj25,Metro26,Obj27,Obj28 ; $21
    dc.l Obj29,Obj2A,Obj2B,Obj2C,Metro2D,Obj2E,Obj2F,Obj30 ; $29
    dc.l Obj31,Obj32,Obj33,Obj34,Obj35,MCZSpikes,Obj37,Obj38 ; $31
    dc.l Obj39,Obj3A,Obj3B,Obj3C,Obj3D,Obj3E,Obj3F,Obj40 ; $39
    dc.l MCZSpring,Metro42,Obj43,Obj44,Obj45,Obj46,Obj47,Obj48 ; $41
    dc.l Obj49,Obj4A,Obj4B,ObjNull,ObjNull,ObjNull,ObjNull,Obj50 ; $49
    dc.l Obj51,Obj52,Obj53,Obj54,Obj55,Obj56,Obj57,Obj58 ; $51
    dc.l Obj59,Obj5A,Obj5B,Obj5C,Obj5D,Obj5E,Obj5F,Obj60 ; $59
    dc.l Obj61,ObjNull,Obj63,Obj64,Metro65,Metro66,Obj67,Metro68 ; $61
    dc.l Metro69,Obj6A,Metro6B,Metro6C,Metro6D,Obj6E,Obj6F,Obj70 ; $69
    dc.l Metro71,Obj72,Obj73,Metro74,Obj75,Obj76,Obj77,Obj78 ; $71
    dc.l Obj79,Obj7A,Obj7B,Obj7C,Obj7D,Obj7E,Obj7F,Obj80 ; $79
    dc.l Obj81,Obj82,Obj83,Obj84,Obj85,Obj86,Obj87,Obj88 ; $81
    dc.l Obj89,Obj8A,Obj8B,$3D7940,Obj8D,Obj8D,Obj8F,Obj90 ; $89
    dc.l $3D79F0,$3D7AA0,Obj93,Obj94,Obj95,Obj94,Obj97,Obj98 ; $91
    dc.l Obj99,Obj9A,Obj9B,Obj9C,$3D7B50,Obj9E,Obj9F,ObjA0 ; $99
    dc.l MetroA1,ObjA2,$3D7C00,MetroA4,$3D7CB0,$3D7D60,ObjA7,ObjA8 ; $A1
    dc.l ObjA9,ObjAA,ObjAB,ObjAC,ObjAD,ObjAE,ObjAF,ObjB0 ; $A9
    dc.l ObjB1,ObjB2,ObjB3,ObjB4,ObjB5,ObjB6,ObjB7,ObjB8 ; $B1
    dc.l ObjB9,ObjBA,ObjBB,ObjBC,ObjBD,ObjBE,ObjBF,ObjC0 ; $B9
    dc.l ObjC1,ObjC2,ObjC3,ObjC3,ObjC5,ObjC6,ObjC7,ObjC8 ; $C1
    dc.l ObjC9,ObjCA,ObjCB,ObjCC,ObjCD,ObjCE,ObjCF,ObjNull ; $C9
    dc.l ObjNull,ObjD2,ObjD3,ObjD4,ObjD5,ObjD6,ObjD7,ObjD8 ; $D1
    dc.l ObjD9,ObjDA,ObjDB,ObjDC ; $D9

; Definite misses only. Keep contacts for existing riders and
; pushing characters, including in the vertical wrap region.
MetroTestX macro near
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.s near
    move.w x_pos(a0),d2
    sub.w d1,d2
    move.w d1,d3
    add.w d1,d3
    move.w (MainCharacter+x_pos).w,d0
    sub.w d2,d0
    cmp.w d3,d0
    bls.s near
    move.w (Sidekick+x_pos).w,d0
    sub.w d2,d0
    cmp.w d3,d0
    bls.s near
    endm

; A visible object always goes back through the display queues so
; both viewports update bit 7, even on the frame it leaves the screen.
MetroDraw:
    move.b render_flags(a0),d0
    bmi.s .queue
    btst #render_flags.explicit_height,d0
    bne.s .full
    tst.b (MCZNoCull).w
    bne.s .queue
    move.b y_pos(a0),d0
    btst d0,(MetroBandMask).w
    beq.s .done
.x:
    moveq #0,d3
    move.b width_pixels(a0),d3
    move.w x_pos(a0),d4
    addi.w #32,d3
    add.w d3,d4
    add.w d3,d3
    addi.w #320,d3
    move.w d4,d0
    sub.w (Camera_X_pos).w,d0
    cmp.w d3,d0
    bhs.s .lower
    move.w y_pos(a0),d0
    sub.w (Camera_Y_pos).w,d0
    addi.w #64,d0
    andi.w #$7FF,d0
    cmpi.w #352,d0
    blo.s .queue
.lower:
    sub.w (Camera_X_pos_P2).w,d4
    cmp.w d3,d4
    bhs.s .done
    move.w y_pos(a0),d0
    sub.w (Camera_Y_pos_P2).w,d0
    addi.w #64,d0
    andi.w #$7FF,d0
    cmpi.w #352,d0
    bhs.s .done
.queue:
    jmp (Coop20S_3D8400_normal).l
.done:
    rts
.full:
    jmp (DisplaySprite).l


; One bit per 256-pixel row in the 2048-pixel world. A 352-pixel
; display window occupies two or three adjacent rows, including wrap.
; This byte is used by the MCZ background cache only in other zones.
MetroBandMask equ MCZKeys
MetroBand macro camera
    move.w (camera).w,d1
    subi.w #64,d1
    moveq #3,d0
    cmpi.b #160,d1
    bls.s +
    moveq #7,d0
+
    lsr.w #8,d1
    rol.b d1,d0
    endm
MetroBands:
    MetroBand Camera_Y_pos
    move.b d0,d2
    MetroBand Camera_Y_pos_P2
    or.b d2,d0
    move.b d0,(MetroBandMask).w
    moveq #0,d0
    rts
Metro1C:
    tst.b routine(a0)
    bne.w MetroDraw
    jmp (Obj1C).l
    if *>$2DF940
        error "Metropolis index overflow"
    endif
    !org $2B3400
MetroDrawFar:
    jmp (MetroDraw).l
; Only call exact solid routines when X and Y can both overlap.
; The vertical margin includes the character height and steps.
MetroBoth macro rx,ry,hit
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.w hit
    move.w x_pos(a0),d1
    subi.w #rx,d1
    move.w (MainCharacter+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #rx*2,d0
    bhi.s +
    move.w y_pos(a0),d0
    sub.w (MainCharacter+y_pos).w,d0
    addi.w #ry,d0
    andi.w #$7FF,d0
    cmpi.w #ry*2,d0
    bls.w hit
+
    move.w (Sidekick+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #rx*2,d0
    bhi.s +
    move.w y_pos(a0),d0
    sub.w (Sidekick+y_pos).w,d0
    addi.w #ry,d0
    andi.w #$7FF,d0
    cmpi.w #ry*2,d0
    bls.w hit
+
    endm
Metro65:
    cmpi.b #2,routine(a0)
    bne.w .other
    move.w x_pos(a0),objoff_2E(a0)
    moveq #0,d0
    move.b subtype(a0),d0
    beq.s .moved
    add.w d0,d0
    lea (off_26C7E).l,a1
    adda.w (a1,d0.w),a1
    jsr (a1)
.moved:
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.s .solid
    tst.b render_flags(a0)
    bmi.s .solid
    cmpi.b #4,subtype(a0)
    beq.s .solid
    cmpi.b #5,subtype(a0)
    bne.w .range
.solid:
    moveq #0,d1
    move.b width_pixels(a0),d1
    addq.w #5,d1
    MetroTestX .near
    bra.s .range
.near:
    jsr ($3D60BE).l
.range:
    move.w objoff_34(a0),d0
    andi.w #$FF80,d0
    move.w d0,d1
    sub.w (Camera_X_pos_coarse).w,d1
    cmpi.w #$280,d1
    bls.w MetroDrawFar
    sub.w (Camera_X_pos_coarse_P2).w,d0
    cmpi.w #$280,d0
    bls.w MetroDrawFar
    cmpi.b #4,subtype(a0)
    beq.s .ride
    cmpi.b #5,subtype(a0)
    bne.s .out
    cmpi.w #metropolis_zone_act_3,(Current_ZoneAndAct).w
    beq.w MetroDrawFar
.ride:
    move.b status(a0),d1
    andi.b #standing_mask,d1
    bne.w MetroDrawFar
.out:
    jmp (loc_26C66).l
.other:
    cmpi.b #6,routine(a0)
    bne.s .child
    move.w (MTZ_Platform_Cog_X).w,d0
    cmpi.w #metropolis_zone_act_3,(Current_ZoneAndAct).w
    bne.s .cog
    cmpi.w #$2000,x_pos(a0)
    bhs.s .cog
    lsr.w #8,d0
    bra.s .cog
.child:
    cmpi.b #4,routine(a0)
    bne.s .stock
    movea.l objoff_3C(a0),a1
    move.w objoff_3A(a1),d0
.cog:
    andi.w #7,d0
    lea (byte_26EBA).l,a1
    move.b (a1,d0.w),mapping_frame(a0)
    bra.w MetroDrawFar
.stock:
    jmp (Obj65).l

Metro66:
    cmpi.b #2,routine(a0)
    bne.s .stock
    MCZBounds 19,.near
    jmp (loc_2702C).l
.near:
    jmp (Obj66_Main).l
.stock:
    jmp (Obj66).l

Metro68:
    cmpi.b #2,routine(a0)
    bne.s .spike
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.s .near
    tst.b render_flags(a0)
    bpl.w MetroDrawFar
    MCZBounds 27,.near
    bra.w MetroDrawFar
.near:
    jmp (Obj68_Block).l
.spike:
    cmpi.b #4,routine(a0)
    bne.s .stock
    ; Skip only the zone check of the original owner validator.
    jsr (MTZ2P_CheckSpikeOwner16XC+8).l
    bne.s .delete
    tst.w spikearoundblock_waiting(a0)
    beq.s .move
    move.b (Level_frame_counter+1).w,d0
    andi.b #$3F,d0
    bne.w MetroDrawFar
.move:
    jsr (Obj68_Spike_Action).l
    moveq #0,d0
    move.b routine_secondary(a0),d0
    add.w d0,d0
    lea (Obj68_Spike_Directions).l,a1
    adda.w (a1,d0.w),a1
    jsr (a1)
    bra.w MetroDrawFar
.delete:
    jmp (DeleteObject).l
.stock:
    jmp (Obj68).l

Metro69:
    cmpi.b #2,routine(a0)
    bne.s .stock
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.s .near
    tst.b render_flags(a0)
    bpl.s .far
    MCZBounds 43,.near
.far:
    clr.b objoff_38(a0)
    clr.b objoff_3C(a0)
    andi.w #$7FF,y_pos(a0)
    bra.w MetroDrawFar
.near:
    jmp (Obj69_Main).l
.stock:
    jmp (Obj69).l

Metro6B:
    cmpi.b #2,routine(a0)
    bne.w .stock
    move.w x_pos(a0),-(sp)
    moveq #0,d0
    move.b subtype(a0),d0
    andi.w #15,d0
    beq.s .static
    add.w d0,d0
    lea (Obj6B_Types).l,a1
    adda.w (a1,d0.w),a1
    jsr (a1)
.static:
    move.w (sp)+,d4
    tst.b render_flags(a0)
    bpl.w MetroDrawFar
    moveq #0,d1
    move.b width_pixels(a0),d1
    addi.w #11,d1
    MetroTestX .near
    bra.w MetroDrawFar
.near:
    moveq #0,d2
    move.b y_radius(a0),d2
    move.w d2,d3
    addq.w #1,d3
    jsr (SolidObject).l
    bra.w MetroDrawFar
.stock:
    jmp (Obj6B).l

; Lava cups remain in their conveyor group. Always run the path
; update and retain the original collision test for a possible rider.
Metro6D:
    cmpi.b #2,routine(a0)
    bne.s .stock
    jsr (Obj6D_Action).l
    moveq #0,d0
    move.b floorspike_offset(a0),d0
    neg.w d0
    add.w floorspike_initial_y_pos(a0),d0
    move.w d0,y_pos(a0)
    bra.w MetroDrawFar
.stock:
    jmp (Obj6D).l
    if *>$2B4000
        error "Metropolis object overflow"
    endif

    !org $2DF940
; Retain the timer even when the two character collision calls are
; unnecessary. The riser and emission states use the game code.
Metro42:
    cmpi.b #2,routine(a0)
    bne.w .smoke
    MetroBoth 27,96,.near
    move.b routine_secondary(a0),d0
    beq.s .clock
    cmpi.b #4,d0
    bne.s .move
.clock:
    subq.w #1,objoff_32(a0)
    bpl.w MetroDraw
    move.w #$3B,objoff_32(a0)
    addq.b #2,routine_secondary(a0)
    bra.w MetroDraw
.move:
    jmp (loc_266E4).l
.near:
    jmp (loc_26688).l
.smoke:
    cmpi.b #4,routine(a0)
    bne.w .stock
    tst.b anim_frame_duration(a0)
    ble.s .stock
    subq.b #1,anim_frame_duration(a0)
    bra.w MetroDraw
.stock:
    jmp (Obj42).l

Metro74:
    cmpi.b #2,routine(a0)
    bne.w .stock
    moveq #0,d1
    move.b width_pixels(a0),d1
    addi.w #11,d1
    MetroTestX .maybe
    rts
.maybe:
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.s .near
    moveq #0,d2
    move.b y_radius(a0),d2
    addi.w #96,d2
    move.w y_pos(a0),d0
    add.w d2,d0
    add.w d2,d2
    move.w d0,d1
    sub.w (MainCharacter+y_pos).w,d0
    andi.w #$7FF,d0
    cmp.w d2,d0
    bls.s .near
    sub.w (Sidekick+y_pos).w,d1
    andi.w #$7FF,d1
    cmp.w d2,d1
    bls.s .near
    rts
.near:
    jmp (Obj74_Main).l
.stock:
    jmp (Obj74).l

Metro71:
    tst.b routine(a0)
    beq.s .stock
    move.b anim(a0),d0
    cmp.b prev_anim(a0),d0
    bne.s .animate
    tst.b anim_frame_duration(a0)
    ble.s .animate
    subq.b #1,anim_frame_duration(a0)
    bra.w MetroDraw
.animate:
    lea (Ani_obj71).l,a1
    jsr (AnimateSprite).l
    bra.w MetroDraw
.stock:
    jmp (Obj71).l

MetroA4:
    cmpi.b #2,routine(a0)
    bne.w .stock
    move.w y_pos(a0),d0
    sub.w (MainCharacter+y_pos).w,d0
    addi.w #64,d0
    cmpi.w #128,d0
    blo.s .near
    move.w y_pos(a0),d0
    sub.w (Sidekick+y_pos).w,d0
    addi.w #64,d0
    cmpi.w #128,d0
    bhs.w MetroDraw
.near:
    jmp ($3D836E).l
.stock:
    jmp (ObjA4).l

MetroA1:
    cmpi.b #2,routine(a0)
    bne.w .stock
    tst.b render_flags(a0)
    bmi.s .live
    jsr (ObjectMove).l
    jsr (ObjCheckFloorDist).l
    cmpi.w #-8,d1
    blt.s .turn
    cmpi.w #12,d1
    bge.s .turn
    add.w d1,y_pos(a0)
    lea (Ani_objA1).l,a1
    jsr (AnimateSprite).l
    bra.w MetroDraw
.turn:
    addq.b #2,routine(a0)
    move.b #$3B,objoff_2A(a0)
    bra.w MetroDraw
.live:
    jmp (ObjA1_Main).l
.stock:
    jmp (ObjA1).l
    if *>$2E0000
        error "Metropolis extra object overflow"
    endif

Metro26:
    cmpi.w #$0200,routine(a0)
    bne.w .stock
    MetroBoth 26,128,.stock
    moveq #0,d0
    move.b anim(a0),d0
    cmp.b prev_anim(a0),d0
    bne.s .animate
    subq.b #1,anim_frame_duration(a0)
    bpl.w MetroDraw
    ; Animations 1..9 all hold each frame for two ticks and have
    ; identical timing. Read the frame byte from the original table.
    subq.w #1,d0
    cmpi.w #8,d0
    bhi.s .again
    move.b #1,anim_frame_duration(a0)
    lsl.w #3,d0
    moveq #0,d1
    move.b anim_frame(a0),d1
    cmpi.b #6,d1
    blo.s .fetch
    moveq #0,d1
.fetch:
    add.w d1,d0
    lea (Ani_obj26_Sonic+1).l,a1
    move.b (a1,d0.w),mapping_frame(a0)
    addq.b #1,d1
    move.b d1,anim_frame(a0)
    move.b status(a0),d0
    andi.b #3,d0
    andi.b #$FC,render_flags(a0)
    or.b d0,render_flags(a0)
    bra.w MetroDraw
.again:
    addq.b #1,anim_frame_duration(a0)
.animate:
    lea (Ani_obj26).l,a1
    jsr (AnimateSprite).l
    bra.w MetroDraw
.stock:
    jmp (CPZ1MonitorCollision).l

Metro2D:
    cmpi.w #$0200,routine(a0)
    bne.w .stock
    tst.w objoff_30(a0)
    bne.w .stock
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.w .stock
    move.w objoff_32(a0),d0
    addi.w #128,d0
    move.w d0,d1
    sub.w (MainCharacter+y_pos).w,d0
    andi.w #$7FF,d0
    cmpi.w #256,d0
    blo.s .stock
    sub.w (Sidekick+y_pos).w,d1
    andi.w #$7FF,d1
    cmpi.w #256,d1
    bhs.w MetroDraw
.stock:
    jmp (Obj2D).l

MetroA0:
    cmpi.b #2,routine(a0)
    bne.w .stock
    movea.w objoff_2C(a0),a1
    cmpi.b #ObjID_Shellcracker,id(a1)
    bne.w .stock
    move.b routine_secondary(a0),d0
    beq.s .wait
    cmpi.b #4,d0
    beq.s .pause
    ; Both moving states are horizontal at +/-4, subpixels retained.
    tst.w y_vel(a0)
    bne.w .stock
    tst.b x_vel+1(a0)
    bne.w .stock
    move.b x_vel(a0),d1
    ext.w d1
    add.w d1,x_pos(a0)
    cmpi.b #2,d0
    bne.s .return
    subq.b #1,objoff_2A(a0)
    bgt.s .show
    addq.b #2,routine_secondary(a0)
    move.b #8,objoff_2A(a0)
    bra.s .show
.return:
    subq.b #1,objoff_2B(a0)
    bgt.s .show
    tst.w objoff_2E(a0)
    bne.s .delete
    clr.b mapping_frame(a1)
    st.b objoff_2C(a1)
.delete:
    jmp (DeleteObject).l
.pause:
    subq.b #1,objoff_2A(a0)
    bgt.s .show
    addq.b #2,routine_secondary(a0)
    neg.w x_vel(a0)
    bra.s .show
.wait:
    subq.b #1,objoff_2A(a0)
    bgt.s .show
    jsr (loc_381EA).l
.show:
    bra.w MetroDraw
.stock:
    jmp (ObjA0).l



; Hold the two viewport bounds in registers over each conveyor run.
; Do not look ahead past d7 or cross a non-cup object. All turns
; are still taken by the original routine, including fractional starts.
Metro6C:
    tst.b (MCZNoCull).w
    bne.w .stock
.setup:
    move.w (Camera_X_pos).w,d5
    subi.w #48,d5
    move.w (Camera_X_pos_P2).w,d6
    subi.w #48,d6
    move.w (Camera_Y_pos).w,d0
    subi.w #64,d0
    movea.w d0,a2
    move.w (Camera_Y_pos_P2).w,d0
    subi.w #64,d0
    movea.w d0,a3
    move.w (MainCharacter+x_pos).w,d0
    addi.w #16,d0
    movea.w d0,a4
    move.w (Sidekick+x_pos).w,d0
    addi.w #16,d0
    movea.w d0,a5
.loop:
    cmpi.b #2,routine(a0)
    bne.w .stock
    move.w x_pos(a0),d4
    move.w x_vel(a0),d0
    bne.s .slope
    move.w y_pos(a0),d2
    cmp.w objoff_36(a0),d2
    beq.s .turn
    ; A vertical leg takes one whole pixel per tick.
    move.b y_vel(a0),d0
    ext.w d0
    add.w d0,d2
    move.w d2,y_pos(a0)
    move.w d4,d3
    bra.s .solid
.slope:
    cmp.w objoff_34(a0),d4
    beq.s .turn
    ext.l d0
    asl.l #8,d0
    add.l d0,x_pos(a0)
    move.w y_vel(a0),d0
    ext.l d0
    asl.l #8,d0
    add.l d0,y_pos(a0)
    bra.s .moved
.turn:
    move.w d4,-(sp)
    jsr (loc_2817E).l
    move.w (sp)+,d4
.moved:
    move.w x_pos(a0),d3
    move.w y_pos(a0),d2
.solid:
    move.b status(a0),d0
    andi.b #standing_mask,d0
    bne.w .near
    move.w a4,d0
    sub.w d3,d0
    cmpi.w #32,d0
    blo.w .test
    move.w a5,d0
    sub.w d3,d0
    cmpi.w #32,d0
    blo.w .test
    tst.b render_flags(a0)
    bmi.s .queue
    move.b y_pos(a0),d0
    btst d0,(MetroBandMask).w
    beq.s .done
    move.w d3,d0
    sub.w d5,d0
    cmpi.w #416,d0
    bhs.s .lower
    move.w d2,d0
    sub.w a2,d0
    andi.w #$7FF,d0
    cmpi.w #352,d0
    blo.s .queue
.lower:
    sub.w d6,d3
    cmpi.w #416,d3
    bhs.s .done
    sub.w a3,d2
    andi.w #$7FF,d2
    cmpi.w #352,d2
    bhs.s .done
.queue:
    ; Obj6C_Init assigns priority 4. Preserve the normal queue cap
    ; and pointer order, even for a cup standing on the screen edge.
    lea ($FFFFAE00).w,a1
    cmpi.w #$7E,(a1)
    bhs.s .done
    addq.w #2,(a1)
    adda.w (a1),a1
    move.w a0,(a1)
.done:
    dbf d7,.nextSlot
    addq.w #1,d7
    rts
.nextSlot:
    lea next_object(a0),a0
    cmpi.b #$6C,(a0)
    beq.w .loop
    lea -next_object(a0),a0
    addq.w #1,d7
    rts
.test:
    moveq #16,d1
    moveq #8,d3
    jsr ($3DF920).l
    bra.w MetroDraw
.near:
    moveq #16,d1
    moveq #8,d3
    jsr (PlatformObject).l
    bra.w MetroDraw
.stock:
    jmp (Obj6C).l
    if *>$2E0000
        error "Metropolis fast object overflow"
    endif

; Preserve the shared priority list traversal and its stack. The stock
; object path takes over for compound, fixed, sign and arena sprites.
    !org $3D71EE
    jmp (MetroTopList).l
    !org $3D72DE
    jmp (MetroBottomList).l
    !org $29B400
MetroList macro lower,cam,other,legacy,drawold,finish,framehook
    cmpi.b #metropolis_zone,(Current_Zone).w
    beq.s .first
    cmpi.b #metropolis_zone_2,(Current_Zone).w
    bne.s .native
    cmpi.b #8,(Dynamic_Resize_Routine).w
    blo.s .first
.native:
    jmp (other).l
.again:
    movea.w (a4)+,a0
.first:
    if lower
    cmpa.w #0,a0
    beq.w .next
    endif
    cmpa.w #Dynamic_Object_RAM,a0
    bhs.s .dynamic
    if lower
    cmpa.w #$B380,a0
    beq.w .next
    cmpa.w #$B3C0,a0
    beq.w .next
    else
    cmpa.w #$B200,a0
    beq.w .next
    cmpa.w #$B240,a0
    beq.w .next
    endif
.dynamic:
    cmpi.b #$6C,(a0)
    beq.w .cup
    tst.b (a0)
    beq.w .next
    moveq #0,d4
    move.b render_flags(a0),d4
    if lower=0
    bclr #7,d4
    move.b d4,render_flags(a0)
    endif
.normal:
    move.b d4,d0
    andi.b #$4C,d0
    beq.s .fallback
    cmpi.b #$40,d0
    blo.s .single
.fallback:
    cmpi.b #$35,(a0)
    beq.w .stars
.standard:
    jmp (legacy).l
.single:
    moveq #0,d0
    move.b width_pixels(a0),d0
    move.w x_pos(a0),d3
    sub.w (cam).w,d3
    move.w d3,d1
    add.w d0,d1
    add.w d0,d0
    addi.w #320,d0
    cmp.w d0,d1
    bhs.w .next
    addi.w #128,d3
    move.w y_pos(a0),d2
    sub.w (cam+4).w,d2
    btst #4,d4
    bne.s .tall
    addi.w #32,d2
    andi.w #$7FF,d2
    cmpi.w #288,d2
    bhs.w .next
    addi.w #224+lower*224,d2
    bra.s .map
.tall:
    moveq #0,d0
    move.b y_radius(a0),d0
    add.w d0,d2
    andi.w #$7FF,d2
    move.w d0,d1
    add.w d0,d1
    addi.w #224,d1
    cmp.w d1,d2
    bhs.w .next
    sub.w d0,d2
    addi.w #256+lower*224,d2
.map:
    cmpi.b #$A0,(a0)
    beq.w .claw
    cmpi.b #$10,(a0)
    bls.s .character
    cmpi.b #$26,(a0)
    beq.s .monitor
    cmpi.b #$58,(a0)
    beq.w .old
    cmpi.b #$88,(a0)
    beq.w .old
    cmpi.b #$5D,(a0)
    bne.w .object
.old:
    jmp (drawold).l
.character:
    cmpi.b #$D,(a0)
    beq.w .old
    move.l mappings(a0),d0
    andi.l #$FFFFFF,d0
    movea.l d0,a1
    moveq #0,d1
    btst #5,d4
    bne.w .normalArt
    move.b mapping_frame(a0),d1
    jsr (framehook).l
    bra.w .count
.monitor:
    move.l mappings(a0),d0
    andi.l #$FFFFFF,d0
    movea.l d0,a1
    moveq #0,d1
    btst #5,d4
    bne.w .normalArt
    move.b mapping_frame(a0),d1
    if lower
    cmpi.b #2,d1
    else
    cmpi.b #3,d1
    endif
    bne.w .offset
    cmpi.b #1,subtype(a0)
    beq.w .icon
    cmpi.b #2,subtype(a0)
    bne.w .offset
.icon:
    moveq #2+lower,d1
    bra.w .offset
.object:
    ; Reuse the original address-checked mapping hash. The map
    ; contains both the source address and its interlaced variant.
    move.l mappings(a0),d0
    andi.l #$FFFFFF,d0
    movea.l d0,a1
    cmpa.l #$39556,a1
    beq.s .arena
    cmpa.l #$32924,a1
    bne.s .hash
.arena:
    cmpi.w #metropolis_zone_act_3,(Current_ZoneAndAct).w
    bne.s .hash
    cmpi.b #2,(Dynamic_Resize_Routine).w
    blo.s .hash
    jsr ($2B2F10).l
    suba.l a3,a3
    moveq #0,d1
    btst #5,d4
    bne.w .orient
    move.b mapping_frame(a0),d1
    add.w d1,d1
    adda.w (a1,d1.w),a1
    move.w (a1)+,d1
    subq.w #1,d1
    bmi.w .mark
    bra.w .orient
.hash:
    rol.w #1,d0
    andi.w #$3F8,d0
    lea ($3426B8).l,a3
    lea (a3,d0.w),a3
    cmpa.l (a3)+,a1
    bne.s .unmapped
    movea.l (a3),a1
.unmapped:
    moveq #0,d1
    btst #5,d4
    bne.s .art
    move.b mapping_frame(a0),d1
.offset:
    add.w d1,d1
    adda.w (a1,d1.w),a1
.count:
    move.w (a1)+,d1
    subq.w #1,d1
    bmi.s .mark
.art:
    cmpa.l #MTZ2P_MappingsStart16WU,a1
    blo.w .normalArt
    cmpa.l #MTZ2P_MappingsEnd16WU,a1
    bhs.w .normalArt
    move.w art_tile(a0),d0
    andi.w #$F800,d0
    movea.w d0,a3
    bra.s .orient
.normalArt:
    movea.w art_tile(a0),a3
.orient:
    move.w d4,d0
    andi.w #3,d0
    bne.s .flip
    jsr (CPZ1DrawSpriteNoFlip).l
    bra.s .mark
.flip:
    jsr (MTZ16WU_DrawSprite_2P+6).l
.mark:
    bset #7,render_flags(a0)
.next:
    subq.w #2,d6
    bne.w .again
    jmp (finish).l

; Lava cup. Standard frame 0 is two pieces at X-16 and X. Once
; clipped to [-16,335] both hardware coordinates are nonzero and
; within 9 bits. Preserve the normal per-piece limit at the tail.
.cup:
    if lower=0
    bclr #7,render_flags(a0)
    endif
    ; Obj6C_Init fixes the width at 16 and sets mapping frame 0.
    ; Test the X window before accessing the mapping table.
    move.w x_pos(a0),d3
    sub.w (cam).w,d3
    addi.w #16,d3
    cmpi.w #352,d3
    bhs.w .next
    move.w y_pos(a0),d2
    sub.w (cam+4).w,d2
    addi.w #32,d2
    andi.w #$7FF,d2
    cmpi.w #288,d2
    bhs.w .next
    moveq #0,d4
    move.b render_flags(a0),d4
    cmpi.b #78,d5
    bhi.w .normal
    move.b d4,d0
    andi.b #$7E,d0
    cmpi.b #4,d0
    bne.w .normal
    addi.w #216+lower*224,d2
    move.w art_tile(a0),d0
    andi.w #$F800,d0
    addi.w #$C2,d0
    swap d0
    addi.w #96,d3
    move.w d3,d0
    btst #0,d4
    beq.s .straight
    btst #27,d0
    bne.w .normal
    addi.l #$08000010,d0
    move.w d2,(a2)+
    move.b #4,(a2)+
    addq.b #1,d5
    move.b d5,(a2)+
    move.l d0,(a2)+
    subi.l #$08000010,d0
    bra.s .lastPiece
.straight:
    move.w d2,(a2)+
    move.b #4,(a2)+
    addq.b #1,d5
    move.b d5,(a2)+
    move.l d0,(a2)+
    addi.l #$08000010,d0
.lastPiece:
    move.w d2,(a2)+
    move.b #4,(a2)+
    addq.b #1,d5
    move.b d5,(a2)+
    move.l d0,(a2)+
    bra.w .mark

; Stock Shellcracker mappings 4 and 5 each have one centered piece.
; Same sprite link, palette, priority, X flip and 80-piece cap.
.claw:
    move.b d4,d0
    andi.b #$7E,d0
    cmpi.b #4,d0
    bne.w .object
    cmpi.l #Map_objA0,mappings(a0)
    bne.w .object
    cmpi.b #80,d5
    bhs.w .mark
    move.w art_tile(a0),d0
    andi.w #$F800,d0
    btst #0,d4
    beq.s .clawArt
    eori.w #$800,d0
.clawArt:
    cmpi.b #4,mapping_frame(a0)
    bne.s .hand
    addi.w #$7B,d0
    subq.w #4,d3
    subq.w #4,d2
    move.w d2,(a2)+
    clr.b (a2)+
    bra.s .piece
.hand:
    cmpi.b #5,mapping_frame(a0)
    bne.w .object
    addi.w #$63,d0
    subi.w #12,d3
    subi.w #12,d2
    move.w d2,(a2)+
    move.b #9,(a2)+
.piece:
    addq.b #1,d5
    move.b d5,(a2)+
    move.w d0,(a2)+
    move.w d3,(a2)+
    bra.w .mark
.stars:
    andi.b #$7F,d4
    cmpi.b #$44,d4
    bne.w .standard
    cmpi.b #2,mainspr_childsprites(a0)
    bne.w .standard
    tst.b $B(a0)
    bne.w .standard
    cmpi.l #Obj35_MapUnc_1DCBC,mappings(a0)
    bne.w .standard
    move.w x_pos(a0),d3
    sub.w (cam).w,d3
    moveq #0,d0
    move.b mainspr_width(a0),d0
    add.w d0,d3
    add.w d0,d0
    addi.w #320,d0
    cmp.w d0,d3
    bhs.w .next
    move.w y_pos(a0),d2
    sub.w (cam+4).w,d2
    addi.w #32,d2
    andi.w #$7FF,d2
    cmpi.w #288,d2
    bhs.w .next
    bset #7,render_flags(a0)
    movea.w art_tile(a0),a3
    lea MetroStarPieces(pc),a5
    lea $10(a0),a6
    rept 2
    move.w (a6)+,d3
    sub.w (cam).w,d3
    addi.w #128,d3
    move.w (a6)+,d2
    sub.w (cam+4).w,d2
    addi.w #$400,d2
    andi.w #$7FF,d2
    subi.w #$300-lower*224,d2
    addq.w #1,a6
    moveq #0,d1
    move.b (a6)+,d1
    beq.s +
    cmpi.b #80,d5
    bhs.w .next
    lsl.w #3,d1
    lea (a5,d1.w),a1
    add.w (a1)+,d2
    move.w d2,(a2)+
    move.w (a1)+,d0
    addq.b #1,d5
    move.b d5,d0
    move.w d0,(a2)+
    move.w (a1)+,d0
    add.w a3,d0
    move.w d0,(a2)+
    add.w (a1)+,d3
    andi.w #$1FF,d3
    bne.s *+4
    addq.w #1,d3
    move.w d3,(a2)+
+
    endm
    bra.w .next
    endm
; Eight one-piece frames in Obj35_MapUnc_1DCBC, using 2P sizes.
MetroStarPieces:
    dc.w 0,0,0,0
    dc.w -8,0,0,-4,-8,0,1,-4,-8,0,2,-4,-8,0,3,-4
    dc.w -8,0,4,-4,-8,$400,5,-8,-8,$400,7,-8,-16,$D00,9,-16
MetroTopList:
    MetroList 0,Camera_X_pos,$3D72CC,$2642EA,$2643CC,$26442A,$314D48
MetroBottomList:
    MetroList 1,Camera_X_pos_P2,$3D73A2,$2644D4,$26459A,$264612,$314D68
    if *>$29C000
        error "Metropolis sprite code overflow"
    endif

; Reuse the MCZ raw pattern writer at the original two-tile quota.
; Only the two animal banks differ. All counts and VRAM offsets stay
; in the existing pattern load queue.
    !org $307200
MetroArt:
    BINCLUDE "coop20s/mtz_art.bin"
MetroArtEnd:
    if *<>MetroArt+36*32
        error "Bad Metropolis pattern cache"
    endif
    !org $1894
    jmp (MetroPLC).l
    !org $1926
    jmp (MetroWrite).l
    !org $307680
MetroPLC:
    jsr (MTZ2P_IsZone16WU).l
    bne.s .other
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .other
    movea.l (Plc_Buffer).w,a0
    cmpa.l #ArtNem_Explosion,a0
    beq.s .common
    cmpa.l #ArtNem_SuperSonic_stars,a0
    beq.s .common
    cmpa.l #ArtNem_Bubbles,a0
    beq.s .common
    cmpa.l #ArtNem_Monkey,a0
    bne.s .eagle
    lea (MetroArt).l,a3
    moveq #20,d2
    jmp (MCZSetupPLC.publish).l
.eagle:
    cmpa.l #ArtNem_Eagle,a0
    bne.s .other
    lea (MetroArt+20*32).l,a3
    moveq #16,d2
    jmp (MCZSetupPLC.publish).l
.common:
    jmp (MCZSetupPLC.raw).l
.other:
    jmp (OilPLC).l
MetroWrite:
    movea.l (Plc_Buffer).w,a0
    cmpa.l #MetroArt,a0
    blo.s .native
    cmpa.l #MetroArtEnd,a0
    bhs.s .native
    jmp (MCZWritePLC.tile).l
.native:
    jmp (OilWrite).l
    if *>$307800
        error "Metropolis pattern helpers overflow"
    endif

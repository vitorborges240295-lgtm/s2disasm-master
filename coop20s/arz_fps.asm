; Aquatic Ruin, 2P NTSC. No changes to layout, respawn tables or object limits.
; Use the ARZ-only background bank released by arz_vs_bg.asm.
    !org Hill2Select.ordinary
    jmp (RuinDispatch).l
    !org $3E5CB4
    jmp (RuinContacts).l

    !org $102000
RuinContacts:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    beq.s .fast
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .normal
.fast:
    jmp (HTZTouchDispatch+8).l
.normal:
    jmp (CoopFPS_TouchFull).l

RuinDispatch:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    bne.s .ordinary
    tst.w (Two_player_mode).w
    beq.s .ordinary
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .ordinary
    tst.b (Level_started_flag).w
    beq.s .ordinary
    move.w (Debug_placement_mode).w,d1
    or.b ($FFFFF7AA).w,d1
    or.b ($FFFFFF60).w,d1
    or.b (Teleport_flag).w,d1
    or.b (Screen_redraw_flag).w,d1
    tst.w d1
    bne.s .ordinary
    clr.b (MCZNoCull).w
    bra.s RuinScan
.ordinary:
    jmp (RunObject).l

; Keep the original order and live lookups, including new children.
RuinScan:
    move.b (a0),d0
    beq.s .empty
.call:
    add.w d0,d0
    add.w d0,d0
    movea.l RuinIndex-4(pc,d0.w),a1
.run:
    jsr (a1)
    moveq #0,d0
    lea next_object(a0),a0
    dbf d7,RuinScan
    rts
.skip:
    lea next_object(a0),a0
    move.b (a0),d0
.empty:
    dbne d7,.skip
    bne.s .call
    lea next_object(a0),a0
    rts
RuinIndex:
    dc.l Obj01,Obj02,RuinPlane,Obj04,Obj05,Obj06,Obj07,Obj08 ; $01
    dc.l Obj09,Ruin0A,Obj0B,Obj0C,Obj0D,Obj0E,Obj0F,Obj10 ; $09
    dc.l Obj11,Obj12,Obj13,Obj14,Obj15,Obj16,Obj17,Ruin18 ; $11
    dc.l Obj19,Obj1A,Obj1B,Obj1C,Obj1D,Obj1E,MCZPlatform,Obj20 ; $19
    dc.l Obj21,Ruin22,Ruin23,Ruin24,Obj25,MCZMonitor,Obj27,Obj28 ; $21
    dc.l Obj29,Obj2A,Ruin2B,Ruin2C,Obj2D,Obj2E,Obj2F,Obj30 ; $29
    dc.l Obj31,Obj32,Obj33,Obj34,Obj35,MCZSpikes,Obj37,Obj38 ; $31
    dc.l Obj39,Obj3A,Obj3B,Obj3C,Obj3D,Obj3E,Obj3F,MCZBoard ; $39
    dc.l MCZSpring,Obj42,Obj43,Obj44,Obj45,Obj46,Obj47,Obj48 ; $41
    dc.l Obj49,Obj4A,Obj4B,ObjNull,ObjNull,ObjNull,ObjNull,Obj50 ; $49
    dc.l Obj51,Obj52,Obj53,Obj54,Obj55,Obj56,Obj57,Obj58 ; $51
    dc.l Obj59,Obj5A,Obj5B,Obj5C,Obj5D,Obj5E,Obj5F,Obj60 ; $59
    dc.l Obj61,ObjNull,Obj63,Obj64,$3C5C84,Obj66,Obj67,$3D608A ; $61
    dc.l $3C5CAC,Obj6A,Obj6B,Obj6C,Obj6D,Obj6E,Obj6F,Obj70 ; $69
    dc.l Obj71,Obj72,Obj73,$3C5CC0,Obj75,Obj76,Obj77,Obj78 ; $71
    dc.l Obj79,Obj7A,Obj7B,Obj7C,Obj7D,Obj7E,Obj7F,Obj80 ; $79
    dc.l Obj81,Obj82,Obj83,Obj84,Obj85,Obj86,Obj87,Obj88 ; $81
    dc.l Obj89,Obj8A,Obj8B,$3D795A,RuinGrounder,RuinGrounder,Ruin8F,RuinRocks ; $89
    dc.l $3D7A0A,$3D7AA0,Obj93,Obj94,Obj95,Obj94,Obj97,Obj98 ; $91
    dc.l Obj99,Obj9A,Obj9B,Obj9C,$3D7B50,Obj9E,Obj9F,ObjA0 ; $99
    dc.l ObjA1,ObjA2,$3D7C00,$3D6008,$3D7CB0,$3D7D60,ObjA7,ObjA8 ; $A1
    dc.l ObjA9,ObjAA,ObjAB,ObjAC,ObjAD,ObjAE,ObjAF,ObjB0 ; $A9
    dc.l ObjB1,ObjB2,ObjB3,ObjB4,ObjB5,ObjB6,ObjB7,ObjB8 ; $B1
    dc.l ObjB9,ObjBA,ObjBB,ObjBC,ObjBD,ObjBE,ObjBF,ObjC0 ; $B9
    dc.l ObjC1,ObjC2,ObjC3,ObjC3,ObjC5,ObjC6,ObjC7,ObjC8 ; $C1
    dc.l ObjC9,ObjCA,ObjCB,ObjCC,ObjCD,ObjCE,ObjCF,ObjNull ; $C9
    dc.l ObjNull,ObjD2,ObjD3,ObjD4,ObjD5,ObjD6,ObjD7,ObjD8 ; $D1
    dc.l ObjD9,ObjDA,ObjDB,ObjDC ; $D9


; Idle falling pillars have a 16px half width and an 11px solid margin.
; Keep the upper part's 128px trigger independent of its collision box.
Ruin23:
    cmpi.b #2,routine(a0)
    bne.w .normal
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.s .normal
    move.b routine_secondary(a0),d0
    beq.s .still
    cmpi.b #2,d0
    bne.s .normal
    ; Trigger the eight-tick countdown exactly on entering the 128px band.
    move.w x_pos(a0),d1
    subi.w #127,d1
    move.w (MainCharacter+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #255,d0
    blo.s .trigger
    move.w (Sidekick+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #255,d0
    bhs.w RuinDraw
.trigger:
    move.b #4,routine_secondary(a0)
    move.w #8,objoff_34(a0)
.still:
    move.w x_pos(a0),d1
    subi.w #27,d1
    move.w (MainCharacter+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #54,d0
    bls.s .contact
    move.w (Sidekick+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #54,d0
    bhi.w RuinDraw
.contact:
    moveq #27,d1
    moveq #0,d2
    move.b y_radius(a0),d2
    move.w d2,d3
    addq.w #1,d3
    move.w x_pos(a0),d4
    jsr (SolidObject).l
    bra.w RuinDraw
.normal:
    jmp (Obj23).l

; The 2P leaf trigger only needs the sound cooldown when neither
; character touched it. Retain the complete two-camera lifetime test.
Ruin2C:
    cmpi.b #2,routine(a0)
    bne.s .native
    tst.b collision_property(a0)
    bne.s .native
    move.w x_pos(a0),d0
    andi.w #$FF80,d0
    move.w d0,d1
    sub.w (Camera_X_pos_coarse).w,d0
    cmpi.w #$280,d0
    bls.s .ok
    sub.w (Camera_X_pos_coarse_P2).w,d1
    cmpi.w #$280,d1
    bhi.s .native
.ok:
    tst.b objoff_2E(a0)
    beq.s .done
    subq.b #1,objoff_2E(a0)
.done:
    rts
.native:
    jmp (Obj2C).l

; Use the regular movement function for each subtype. A zero sag angle
; adds zero to the height. Take the existing path for every rider.
Ruin18:
    cmpi.b #2,routine(a0)
    bne.s .stock
    tst.b obj18_y_offset(a0)
    bne.s .stock
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.s .stock
    move.w x_pos(a0),-(sp)
    jsr (Obj18_Move).l
    move.w obj18_y_actual(a0),y_pos(a0)
    move.w (sp)+,d4
    moveq #0,d1
    move.b width_pixels(a0),d1
    move.w x_pos(a0),d2
    sub.w d1,d2
    move.w d1,d3
    add.w d3,d3
    move.w (MainCharacter+x_pos).w,d0
    sub.w d2,d0
    cmp.w d3,d0
    bls.s .check
    move.w (Sidekick+x_pos).w,d0
    sub.w d2,d0
    cmp.w d3,d0
    bhi.w RuinDraw
.check:
    moveq #8,d3
    jsr (PlatformObject).l
    bra.w RuinDraw
.stock:
    jmp (Obj18).l

Ruin8F:
    cmpi.b #4,routine(a0)
    beq.w RuinFragments
    cmpi.b #2,routine(a0)
    bne.s .normal
    movea.w objoff_2C(a0),a1
    tst.b objoff_2B(a1)
    beq.w RuinDraw
.normal:
    jmp (Obj8F).l

Ruin22:
    cmpi.b #8,routine(a0)
    beq.w RuinArrow
    cmpi.b #2,routine(a0)
    bne.s .normal
    tst.b anim(a0)
    bne.s .normal
    move.w x_pos(a0),d1
    subi.w #63,d1
    move.w (MainCharacter+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #127,d0
    blo.s .normal
    move.w (Sidekick+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #127,d0
    blo.s .normal
    tst.b prev_anim(a0)
    bne.s .animate
    tst.b anim_frame_duration(a0)
    ble.s .animate
    subq.b #1,anim_frame_duration(a0)
    bra.s RuinDraw
.animate:
    lea (Ani_obj22).l,a1
    jsr (AnimateSprite).l
    bra.s RuinDraw
.normal:
    jmp (Obj22).l

; Same 32px margin and modulo as DisplaySprite. A previously visible
; object must always go back through both sprite passes.
RuinDraw:
    move.b render_flags(a0),d0
    bmi.s .show
    andi.b #$5C,d0
    cmpi.b #4,d0
    bne.s .other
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
    blo.s .show
.lower:
    sub.w (Camera_X_pos_P2).w,d4
    cmp.w d3,d4
    bhs.s .done
    sub.w (Camera_Y_pos_P2).w,d5
    andi.w #$7FF,d5
    cmpi.w #352,d5
    bhs.s .done
.show:
    jmp (Coop20S_3D8400_normal).l
.other:
    jmp (DisplaySprite).l
.done:
    rts

Ruin2B:
    cmpi.b #2,routine(a0)
    bne.s .stock
    ; A rising pillar tests both players in a 64px band. Finish its
    ; rise even after they have moved outside both collision checks.
    MCZBounds 64,.stock
    cmpi.b #2,routine_secondary(a0)
    bne.w RuinDraw
    jsr (loc_25B66).l
    bra.w RuinDraw
.stock:
    jmp (Obj2B).l

RuinGrounder:
    cmpi.b #8,routine(a0)
    bne.s .stock
    tst.w y_vel(a0)
    bne.s .stock
    tst.b x_vel+1(a0)
    bne.s .stock
    ; Exactly one whole-pixel velocity step. Keep the floor probe and
    ; the native reversal timer at every ledge, also outside both views.
    move.b x_vel(a0),d0
    ext.w d0
    add.w d0,x_pos(a0)
    jsr (ObjCheckFloorDist).l
    cmpi.w #-1,d1
    blt.s .turn
    cmpi.w #12,d1
    bge.s .turn
    add.w d1,y_pos(a0)
    lea (Ani_obj8D_a).l,a1
    jsr (AnimateSprite).l
    bra.s .display
.turn:
    addq.b #2,routine(a0)
    move.b #$3B,objoff_2A(a0)
.display:
    cmpi.b #ObjID_GrounderInWall2,id(a0)
    bne.w RuinDraw
    jmp (ARZGrounderDisplay16VI).l
.stock:
    jmp (Obj8D).l

RuinArrow:
    tst.w y_vel(a0)
    bne.s .regular
    tst.b x_vel+1(a0)
    bne.s .regular
    move.b x_vel(a0),d0
    ext.w d0
    add.w d0,x_pos(a0)
    btst #status.npc.x_flip,status(a0)
    bne.s .right
    moveq #-8,d3
    jsr (ObjCheckLeftWallDist).l
    bra.s .check
.right:
    moveq #8,d3
    jsr (ObjCheckRightWallDist).l
.check:
    tst.w d1
    bpl.w RuinDraw
    jmp (DeleteObject).l
.regular:
    jmp (Obj22_Arrow).l

RuinRocks:
    cmpi.b #2,routine(a0)
    beq.s RuinFragments
    jmp (Obj90).l
RuinFragments:
    tst.b render_flags(a0)
    bpl.s .outside
    jsr (ObjectMoveAndFall).l
    jmp (Coop20S_3D8400_normal).l
.outside:
    jmp (DeleteObject).l
; An ordinary bubble advances by -$88 in 8.8 each tick. The countdown,
; surfacing, breathing and air-source routines remain in the native handlers.
Ruin0A:
    cmpi.b #4,routine(a0)
    bne.w RuinAirNative
    tst.w obj0a_timer(a0)
    bne.w RuinAirNative
    tst.b (WindTunnel_flag).w
    bne.w RuinAirNative
    cmpi.l #$0000FF78,x_vel(a0)
    bne.w RuinAirNative
    move.w (Water_Level_1).w,d0
    cmp.w y_pos(a0),d0
    bhs.w RuinAirNative
    tst.b render_flags(a0)
    bpl.w RuinAirNative
    bsr.w RuinWobble
RuinBubbleQueue:
    lea (Object_Display_Lists+object_display_list_size).w,a1
    move.w (a1),d0
    cmpi.w #$7E,d0
    bhs.s .endList
    addq.w #2,d0
    move.w d0,(a1)
    move.w a0,(a1,d0.w)
.endList:
    rts
RuinAirNative:
    jmp (Obj0A).l

RuinWobble:
    moveq #$7F,d0
    and.b angle(a0),d0
    addq.b #1,angle(a0)
    lea (Obj0A_WobbleData).l,a1
    move.b (a1,d0.w),d0
    ext.w d0
    add.w objoff_30(a0),d0
    move.w d0,x_pos(a0)
    subi.l #$8800,y_pos(a0)
    rts

Ruin24:
    cmpi.b #1,subtype(a0)
    bhi.s .stock
    tst.b objoff_2E(a0) ; never cull an active breathing bubble
    bne.s .stock
    move.w x_pos(a0),d0
    sub.w (Camera_X_pos).w,d0
    addi.w #64,d0
    cmpi.w #448,d0
    bhi.s .second
    move.w y_pos(a0),d0
    sub.w (Camera_Y_pos).w,d0
    addi.w #64,d0
    andi.w #$7FF,d0
    cmpi.w #240,d0
    bls.s .stock
.second:
    move.w x_pos(a0),d0
    sub.w (Camera_X_pos_P2).w,d0
    addi.w #64,d0
    cmpi.w #448,d0
    bhi.s .delete
    move.w y_pos(a0),d0
    sub.w (Camera_Y_pos_P2).w,d0
    addi.w #64,d0
    andi.w #$7FF,d0
    cmpi.w #240,d0
    bls.s .stock
.delete:
    jmp (DeleteObject).l
.stock:
    cmpi.b #4,routine(a0)
    bne.s .native
    tst.b objoff_2E(a0)
    bne.s .native
    cmpi.l #$0000FF78,x_vel(a0)
    bne.s .native
    move.w (Water_Level_1).w,d0
    cmp.w y_pos(a0),d0
    bhs.s .native
    bsr.w RuinWobble
    move.w x_pos(a0),d0
    andi.w #$FF80,d0
    move.w d0,d1
    sub.w (Camera_X_pos_coarse).w,d0
    cmpi.w #$280,d0
    bls.w RuinDraw
    sub.w (Camera_X_pos_coarse_P2).w,d1
    cmpi.w #$280,d1
    bls.w RuinDraw
    jmp (DeleteObject).l
.native:
    jmp (Coop20U_Bubbles.stock).l

    if *>$103000
        error "ARZ object code overlaps interrupt handlers"
    endif
; Start the ordinary ARZ transfer as soon as the upper sprite page
; is complete. Keep the paired page protocol and the water IRQ checks.
    !org ARZTryArm
    jmp (RuinArm).l
    !org MetroStamp.default
    jmp (RuinStamp).l
    !org MetroQueue.default
    jmp (RuinQueue).l
    !org $103000
RuinStamp:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    beq.s .save
    jmp (HTZRecordLag).l
.save:
    jmp (HTZRecordLag+8).l
RuinQueue:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    beq.s .check
    jmp (HTZLateLevelQueue).l
.check:
    jmp (RuinDma).l

RuinArm:
    btst #6,(Graphics_Flags).w
    bne.w .done
    tst.b (Vint_routine).w
    bne.w .done
    tst.b (Do_Updates_in_H_int).w
    bne.w .done
    tst.b (ARZEarlyState).w
    bne.w .done
    tst.w (Teleport_timer).w
    bne.w .done
    tst.b (Screen_redraw_flag).w
    bne.w .done
    tst.w (Game_paused).w
    bne.w .done
    tst.w (Level_Inactive_flag).w
    bne.w .done
    btst #button_start,(Ctrl_1_Press).w
    bne.w .done
    btst #button_start,(Ctrl_2_Press).w
    bne.w .done
    cmpi.b #4,(Dynamic_Resize_Routine).w
    bhs.w .done
    tst.l (CoopSignPage0_19F).w
    bne.w .done
    tst.b (ARZSignCache19N).w
    bne.w .done
    cmpi.w #$2600,(Camera_X_pos).w
    bhs.w .done
    cmpi.w #$2600,(Camera_X_pos_P2).w
    bhs.w .done
    move.w sr,-(sp)
    ori.w #$700,sr
    movem.l d0-d2/a0-a1,-(sp)
    move.b (VDP_control_port+4).l,d0
    ror.b #1,d0
    cmpi.b #155,d0
    blo.w .restore
    move.b (CPZ16HD_NextFlags).w,d0
    btst #1,d0
    beq.s .queue
    cmpi.b #22,(CPZ16HD_NextTop).w
    blo.w .restore
.queue:
    movea.l (VDP_Command_Buffer_Slot).w,a1
    cmpa.w #VDP_Command_Buffer+6*14,a1
    bhi.w .restore
    lea (VDP_Command_Buffer).w,a0
    moveq #0,d1
.loop:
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
    bra.s .loop
.ready:
    move.b (VDP_control_port+4).l,d0
    ror.b #1,d0
    cmpi.b #224,d0
    bhs.s .late
    cmpi.b #155,d0
    blo.w .restore
    move.l (Ctrl_1).w,(ARZPreviousControls).w
    move.b #ARZRasterArmed,(ARZEarlyState).w
    move.b #VintID_Level,(Vint_routine).w
    bra.w .restore
.late:
    tst.w (Hint_flag).w
    beq.s .restore
    tst.w (Plc_PatternsLeft).w
    bne.s .restore
    ; A missed interrupt may only be recovered in the same blank.
    ; The timing window is shorter than HTZ's to allow for water.
    move.l (Vint_runcount).w,d0
    subq.l #1,d0
    cmp.l (HTZLagStamp).w,d0
    bne.s .restore
    move.b (VDP_control_port+4).l,d0
    ror.b #1,d0
    cmpi.b #224,d0
    blo.s .restore
    cmpi.b #236,d0
    bhi.s .restore
    move.w (VDP_control_port).l,d0
    btst #3,d0
    beq.s .restore
    movem.l d3-d7/a2-a6,-(sp)
    move.l (Ctrl_1).w,(ARZPreviousControls).w
    move.b #ARZRasterArmed,(ARZEarlyState).w
    st.b (HTZLateCall).w
    move.l #vdpComm(0,VSRAM,WRITE),(VDP_control_port).l
    move.b #VintID_Level,(Vint_routine).w
    jsr (ARZ2P_CommitVScroll16VL).l
    clr.b (Vint_routine).w
    jsr (Vint_Level).l
    clr.b (HTZLateCall).w
    movem.l (sp)+,d3-d7/a2-a6
.restore:
    movem.l (sp)+,d0-d2/a0-a1
    move.w (sp)+,sr
.done:
    rts
    if *>$103200
        error "ARZ interrupt section overflow"
    endif

; Overlap object logic with the wait for an already completed pair of
; sprite pages. Never execute a second update before publishing that pair.
RuinPending equ ARZEarlyState+1
    !org ARZEnterMainLoop+14
    clr.w (ARZEarlyState).w
    !org ARZMainLoopGate.cancel
    jmp (RuinArmedWait).l
    !org ARZMainLoopGate.native
    jmp (RuinWait).l
    !org $720
    jmp (RuinRead).l
    !org $492E
    jsr (RuinJoin).l

    !org $104000
RuinArmedWait:
    cmpi.b #ARZRasterArmed,(ARZEarlyState).w
    bne.s .reset
    cmpi.b #VintID_Level,(Vint_routine).w
    bne.s .reset
    jsr (PauseGame).l
    move.w (sp)+,sr
    jsr (WaitForVint).l
    clr.b (ARZEarlyState).w
    jmp (Level_MainLoop+14).l
.reset:
    clr.b (Vint_routine).w
    clr.b (ARZEarlyState).w
    move.w (sp)+,sr
RuinWait:
    jsr (PauseGame).l
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    bne.w .base
    tst.w (Two_player_mode).w
    beq.w .base
    btst #6,(Graphics_Flags).w
    bne.w .base
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.w .base
    tst.b (Level_started_flag).w
    beq.w .base
    tst.b (SatPending17M).w
    beq.w .base
    tst.b (Vint_routine).w
    bne.w .base
    tst.b (Screen_redraw_flag).w
    bne.w .base
    tst.b (Teleport_flag).w
    bne.w .base
    tst.w (Teleport_timer).w
    bne.w .base
    tst.w (Debug_placement_mode).w
    bne.w .base
    tst.w (Level_Inactive_flag).w
    bne.w .base
    tst.w (Game_paused).w
    bne.w .base
    move.b (MainCharacter+routine).w,d0
    cmpi.b #10,d0
    beq.s .MainCharacterOK
    cmpi.b #6,d0
    blo.s .MainCharacterOK
    bne.w .base
    ; The death arc is still active. Never prefetch a restart.
    move.w (Camera_Max_Y_pos).w,d0
    addi.w #$100,d0
    cmp.w (MainCharacter+y_pos).w,d0
    blt.w .base
.MainCharacterOK:
    move.b (Sidekick+routine).w,d0
    cmpi.b #10,d0
    beq.s .SidekickOK
    cmpi.b #6,d0
    blo.s .SidekickOK
    bne.w .base
    ; The death arc is still active. Never prefetch a restart.
    move.w (Tails_Max_Y_pos).w,d0
    addi.w #$100,d0
    cmp.w (Sidekick+y_pos).w,d0
    blt.w .base
.SidekickOK:
    cmpi.b #4,(Dynamic_Resize_Routine).w
    bhs.w .base
    tst.l (CoopSignPage0_19F).w
    bne.w .base
    tst.b (ARZSignCache19N).w
    bne.w .base
    cmpi.w #$2600,(Camera_X_pos).w
    bhs.w .base
    cmpi.w #$2600,(Camera_X_pos_P2).w
    bhs.w .base
    move.b (VDP_control_port+4).l,d0
    ror.b #1,d0
    cmpi.b #205,d0
    bls.s .active
    cmpi.b #229,d0
    blo.w .base
.active:
    ; Keep the complete list for this image, free the normal queue
    ; for the next tick. A DMA from mutable RAM must always wait.
    movea.l (VDP_Command_Buffer_Slot).w,a2
    cmpa.w #VDP_Command_Buffer+14*12,a2
    bhi.s .base
    lea (VDP_Command_Buffer).w,a0
    lea (CPZ1PrefetchDMA).w,a1
.copy:
    cmpa.l a2,a0
    beq.s .copied
    bhi.s .base
    cmpi.b #$20,9(a0)
    bhs.s .base
    move.l (a0)+,(a1)+
    move.l (a0)+,(a1)+
    move.l (a0)+,(a1)+
    move.w (a0)+,(a1)+
    bra.s .copy
.copied:
    clr.w (a1)
    move.w sr,-(sp)
    ori.w #$700,sr
    clr.w (VDP_Command_Buffer).w
    move.l #VDP_Command_Buffer,(VDP_Command_Buffer_Slot).w
    stopZ80
    jsr (ReadJoypads).l
    startZ80
    st.b (RuinPending).w
    move.b #VintID_Level,(Vint_routine).w
    move.w (sp)+,sr
    jmp (Level_MainLoop+14).l
.base:
    move.b #VintID_Level,(Vint_routine).w
    jmp (Level_MainLoop+10).l

RuinRead:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    bne.s .ordinary
    tst.w (Two_player_mode).w
    beq.s .ordinary
    tst.b (RuinPending).w
    bne.s .skip
.ordinary:
    jsr (ReadJoypads).l
.skip:
    tst.b ($FFFFF622).w
    jmp $728
RuinDma:
    tst.w (Two_player_mode).w
    beq.s .normal
    tst.b (RuinPending).w
    beq.s .normal
    lea (VDP_control_port).l,a5
    lea (CPZ1PrefetchDMA).w,a1
    jmp (CPZ1PrefetchVIntQueue.loop).l
.normal:
    jmp (HTZLateLevelQueue+8).l
RuinJoin:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    bne.s .done
    tst.w (Two_player_mode).w
    beq.s .done
    tst.b (RuinPending).w
    beq.s .done
    jsr (WaitForVint).l
    clr.b (RuinPending).w
.done:
    jmp ($2FF18C).l
    !org $3438F0
    jmp (RuinCheckWater).l
    !org $103200
RuinCheckWater:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    beq.s .next
    tst.b (Water_flag).w
    bne.s .native
.next:
    jmp $3438F8
.native:
    jmp $343A18

    !org HTZCameraGate.otherZone
    jmp (RuinCamera).l
RuinCameraEntry equ $103240
    !org RuinCameraEntry
RuinCamera:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    bne.s .old
    cmpi.w #$2600,(Camera_X_pos).w
    bhs.s .old
    cmpi.w #$2600,(Camera_X_pos_P2).w
    bhs.s .old
    tst.b (ARZBossApproachFlags16VW).w
    bne.s .old
    jmp $34395A
.old:
    jmp $343940
RuinPlane:
    jmp (HTZCheckPlaneSwitch+14).l
; Standard small air bubbles have one 8x16 piece at (-4,-8).
; Both players' maps use tiles 0,0,1,1 in frames 0..3. The large,
; collectable, animated source and countdown frames use full mappings.
    !org ARZBuildP1.object
    jmp (RuinTop).l
    !org ARZBuildP2.object
    jmp (RuinBottom).l
    !org $103400
RuinBubblePass macro viewOff,walker,nextObj
    cmpa.w #Object_Display_Lists+object_display_list_size,a4
    bne.w .checkRock
.loop:
    movea.w (a5)+,a0
    move.w (a0),d0
    andi.w #$FF7F,d0
    cmpi.w #$0A04,d0
    beq.s .size
    cmpi.w #$2404,d0
    bne.s .native
.size:
    moveq #0,d1
    move.b mapping_frame(a0),d1
    cmpi.b #4,d1
    bhs.s .native
    if viewOff=0
        bclr #render_flags.on_screen,render_flags(a0)
    endif
    move.w y_pos(a0),d2
    sub.w 4(a6),d2
    addi.w #32,d2
    cmpi.w #screen_height+64,d2
    bhs.s .skip
    move.w x_pos(a0),d3
    sub.w (a6),d3
    addi.w #16,d3
    cmpi.w #screen_width+32,d3
    bhs.s .skip
    bset #render_flags.on_screen,render_flags(a0)
    cmpi.b #80,d5
    bhs.s .skip
    addi.w #spriteScreenPositionY2P(viewOff)-40,d2
    move.w d2,(a2)+
    addq.b #1,d5
    moveq #0,d0
    move.b d5,d0
    move.w d0,(a2)+
    lsr.w #1,d1
    add.w art_tile(a0),d1
    move.w d1,(a2)+
    addi.w #spriteScreenPositionX(0)-20,d3
    move.w d3,(a2)+
.skip:
    dbf d6,.loop
    jmp (nextObj+4).l
.stock:
    movea.w (a5)+,a0
.native:
    cmpa.w #Dynamic_Object_RAM,a0
    jmp (walker+6).l
; Priority four also contains the two-piece breakable wall and its
; one-piece Grounder fragments. Emit exactly those mapped pieces.
.checkRock:
    cmpa.w #Object_Display_Lists+4*object_display_list_size,a4
    bne.s .stock
.debris:
    movea.w (a5)+,a0
    move.w (a0),d0
    andi.w #$FF7F,d0
    cmpi.w #$8F04,d0
    beq.s .wall
    cmpi.w #$9004,d0
    bne.s .native
    moveq #0,d1
    move.b mapping_frame(a0),d1
    cmpi.b #2,d1
    bhi.s .native
    moveq #8,d4
    bra.s .project
.wall:
    moveq #16,d4
.project:
    if viewOff=0
        move.b #4,render_flags(a0)
    endif
    move.w y_pos(a0),d2
    sub.w 4(a6),d2
    addi.w #32,d2
    cmpi.w #screen_height+64,d2
    bhs.w .nextRock
    move.w x_pos(a0),d3
    sub.w (a6),d3
    add.w d4,d3
    move.w d4,d0
    add.w d0,d0
    addi.w #screen_width,d0
    cmp.w d0,d3
    bhs.w .nextRock
    move.b #$84,render_flags(a0)
    cmpi.b #80,d5
    bhs.w .nextRock
    addi.w #spriteScreenPositionY2P(viewOff)-40,d2
    cmpi.w #16,d4
    beq.s .pair
    move.w art_tile(a0),d0
    addi.w #spriteScreenPositionX(0)-16,d3
    tst.b d1
    beq.s .large
    addq.w #4,d2
    addq.w #4,d3
    move.w d2,(a2)+
    clr.b (a2)+
    add.w d1,d0
    addi.w #$12A,d0
    bra.s .piece
.large:
    move.w d2,(a2)+
    move.b #4,(a2)+
    addi.w #$129,d0
.piece:
    addq.b #1,d5
    move.b d5,(a2)+
    move.w d0,(a2)+
    move.w d3,(a2)+
    bra.s .nextRock
.pair:
    addi.w #spriteScreenPositionX(0)-32,d3
    move.w art_tile(a0),d0
    addi.w #$4049,d0
    move.w d2,(a2)+
    move.b #4,(a2)+
    addq.b #1,d5
    move.b d5,(a2)+
    move.w d0,(a2)+
    move.w d3,(a2)+
    cmpi.b #80,d5
    bhs.s .nextRock
    addi.w #16,d3
    addq.w #2,d0
    move.w d2,(a2)+
    move.b #4,(a2)+
    addq.b #1,d5
    move.b d5,(a2)+
    move.w d0,(a2)+
    move.w d3,(a2)+
.nextRock:
    dbf d6,.debris
    jmp (nextObj+4).l
    endm
RuinTop:
    RuinBubblePass 0,ARZBuildP1.object,ARZBuildP1_NextObject
RuinBottom:
    RuinBubblePass screen_height,ARZBuildP2.object,ARZBuildP2_NextObject
; The ARZ 2P HUD and rings have the same mappings as Hill Top / CNZ.
    !org $3E5CFA
    jmp (RuinTopHud).l
    !org $3E5D4A
    jmp (RuinBottomHud).l
    !org CNZBuildRingsP1.native
    jmp (RuinRingsTop).l
    !org CNZBuildRingsP2.native
    jmp (RuinRingsBottom).l
    !org $103900
RuinTopHud:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    beq.s .fast
    moveq #0,d4
    move.w #$90,d3
    jmp $3E5D00
.fast:
    jmp (HTZHUDTopNumbers+10).l
RuinBottomHud:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    beq.s .fast
    moveq #0,d4
    move.w #$90,d3
    jmp $3E5D50
.fast:
    jmp (HTZHUDBottomNumbers+10).l
RuinRingsTop:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    bne.s .native
    jmp (CNZBuildRingsP1+16).l
.native:
    jmp (BuildRings_P1+8).l
RuinRingsBottom:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    bne.s .native
    jmp (CNZBuildRingsP2+16).l
.native:
    jmp (BuildRings_P2.stock16YQ+8).l
; The VS backdrop has six repeating bands. Write exactly the same
; foreground/background pair per raster line with a computed entry into
; the contiguous stores. Largest band is 76 rows. Keep the original
; final look-ahead on an exact boundary and the d7 preservation contract.
    !org ARZScrollBands17K
    jmp (RuinBands).l
    !org $105000
RuinBands:
    neg.w d1
    move.w d7,-(sp)
    move.w d2,d7
    addq.w #1,d7
    move.w (a2)+,d0
    neg.w d0
.next:
    sub.w d1,d7
    bmi.w .partial
    moveq #76,d2
    sub.w d1,d2
    add.w d2,d2
    jmp .full(pc,d2.w)
.full:
    rept 76
        move.l d0,(a1)+
    endm
    moveq #0,d1
    move.b (a3)+,d1
    move.w (a2)+,d0
    neg.w d0
    tst.w d7
    bne.w .next
    move.w (sp)+,d7
    rts
.partial:
    add.w d7,d1
    neg.w d7
    moveq #76,d2
    sub.w d1,d2
    add.w d2,d2
    move.w d7,d1
    jmp .tail(pc,d2.w)
.tail:
    rept 76
        move.l d0,(a1)+
    endm
    move.w (sp)+,d7
    rts

; Preserve VRAM addresses, order and the original tile quota. Reuse the
; decoded MCZ patterns and store just the ARZ-specific art in this bank.
    !org OilPLC.normal
    jmp (RuinPLC).l
    !org OilWrite.native
    jmp (RuinPLCWrite).l
    !org $105400
RuinPLC:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    bne.s .normal
    tst.w (Two_player_mode).w
    beq.s .normal
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .normal
    movea.l (Plc_Buffer).w,a0
    cmpa.l #ArtNem_Explosion,a0
    beq.s .shared
    cmpa.l #ArtNem_SuperSonic_stars,a0
    beq.s .shared
    cmpa.l #ARZCanopyLate16WI,a0
    bne.s .animals
    lea (RuinArt).l,a3
    bra.s .publish
.animals:
    cmpa.l #ArtNem_ARZ2P_Animals16VK_Main,a0
    bne.s .flicky
    lea (RuinArt+$C0).l,a3
    bra.s .publish
.flicky:
    cmpa.l #ArtNem_ARZ2P_Flicky16VK_Extra,a0
    bne.s .normal
    lea (RuinArt+$540).l,a3
.publish:
    move.w (a0),d2
    andi.w #$7FFF,d2
    jmp (MCZSetupPLC.publish).l
.shared:
    jmp (MCZSetupPLC.raw).l
.normal:
    jmp (MCZSetupPLC).l
RuinPLCWrite:
    cmpa.l #RuinArt,a0
    blo.s .stock
    cmpa.l #RuinArtEnd,a0
    bhs.s .stock
    jmp (MCZWritePLC.tile).l
.stock:
    jmp (MCZWritePLC).l
RuinArt: BINCLUDE "coop20s/arz_fps_art.bin"
RuinArtEnd:
    if RuinArtEnd-RuinArt<>$5C0
        error "Incorrect ARZ predecoded pattern sizes"
    endif
    if *>$106000
        error "ARZ predecoded patterns overflow"
    endif

; Oil Ocean 2P, extension to the split paths already used by Mystic Cave.
; Patch the non-MCZ jumps only. No layout, object, ring or rule changes.
    if MCZEnter<>$3E9F08
        error "Unexpected split-screen dispatcher"
    endif
OilNext := $3E7200
OilGate macro from,original,target
    !org from
    jmp (OilNext).l
    !org OilNext
    cmpi.b #oil_ocean_zone,(Current_Zone).w
    bne.s OilNext+20
    tst.w (Two_player_mode).w
    beq.s OilNext+20
    jmp (target).l
    jmp (original).l
OilNext := *
    endm
; MCZRoute emits a 20-byte selector. Offset 8 holds its default jump.
OilDefault equ MCZEnter-14*20+8
    OilGate OilDefault+0*20,CNZSpriteSelectP1,OilSelectTop
    OilGate OilDefault+1*20,CNZSpriteSelectP2,OilSelectBottom
    OilGate OilDefault+2*20,CNZForegroundP1,CNZForegroundP1+8
    OilGate OilDefault+3*20,CNZForegroundP2,CNZForegroundP2+8
    OilGate OilDefault+4*20,HTZTouchDispatch,OilTouch
    OilGate OilDefault+5*20,HTZHUDTopNumbers,HTZHUDTopNumbers+10
    OilGate OilDefault+6*20,HTZHUDBottomNumbers,HTZHUDBottomNumbers+10
    OilGate OilDefault+7*20,CPZ1RingSAT,CPZ1RingSAT+10
    OilGate OilDefault+8*20,HTZEnterLevel,MCZEnter
    OilGate OilDefault+9*20,HTZStartTick,MCZStart
    OilGate OilDefault+10*20,HTZBeginBottom,OilBottom
    OilGate OilDefault+11*20,HTZFinishBottom,HTZFinishBottom+8
    OilGate OilDefault+12*20,HTZRecordLag,HTZRecordLag+8
    OilGate OilDefault+13*20,RunObject,OilRun
    OilGate MCZCommit.original,HTZCommitTop,OilCommit
    OilGate MCZQueue.original,HTZLateLevelQueue,HTZLateLevelQueue+8
    if OilNext>$3E73A0
        error "Oil zone selectors overflow"
    endif
    !org $3E7E00
OilBottom:
    cmpi.w #oil_ocean_zone_act_2,(Current_ZoneAndAct).w
    bne.s .go
    cmpi.w #$2700,(Camera_X_pos).w
    bhs.s .stock
    cmpi.w #$2700,(Camera_X_pos_P2).w
    bhs.s .stock
.go:
    jmp (MCZSchedule).l
.stock:
    jmp (SatBottomBackStock17M).l

; Preserve live object order, including newly spawned child objects.
OilCommit:
    tst.w (Two_player_mode).w
    beq.s .stock
    jmp (CNZCommitTop+8).l
.stock:
    jmp (HTZCommitTop).l
    if *>$3E8000
        error "Oil scheduler dispatch overflow"
    endif

; OOZ 2P burner lifecycle: stock lid motion and flame animation are retained.
; A missing child can be retried; a stale child must not follow a recycled slot.
    !org $3E7E40
Oil33Checked:
    cmpi.b #2,routine(a0)
    beq.s .lid
    cmpi.b #4,routine(a0)
    beq.w Oil33Child
    jmp (Obj33).l
.lid:
    bsr.s Oil33EnsureFlame
    jmp (Oil33).l

Oil33EnsureFlame:
    move.l objoff_3C(a0),d0
    beq.s .missing
    movea.l d0,a1
    cmpa.w #Dynamic_Object_RAM,a1
    blo.s .invalid
    cmpa.w #Dynamic_Object_RAM_End,a1
    bhs.s .invalid
    cmpi.b #$33,id(a1)
    bne.s .invalid
    cmpi.b #4,routine(a1)
    bne.s .invalid
    cmpa.l objoff_3C(a1),a0
    beq.w .done
.invalid:
    clr.l objoff_3C(a0)
.missing:
    subq.b #1,objoff_38(a0)
    bpl.w .done
    move.b #7,objoff_38(a0)
    ; Adopt an existing child (including a stock initializer or old state).
    lea (Dynamic_Object_RAM).w,a1
    moveq #((Dynamic_Object_RAM_End-Dynamic_Object_RAM)/object_size)-1,d0
.scan:
    cmpi.b #$33,id(a1)
    bne.s .next
    cmpi.b #4,routine(a1)
    bne.s .next
    cmpa.l objoff_3C(a1),a0
    beq.s .link
.next:
    lea next_object(a1),a1
    dbf d0,.scan
    jsr (AllocateObjectAfterCurrent).l
    beq.s .create
    ; Use the native general allocator when there are no later slots.
    jsr (AllocateObject).l
    bne.s .done
.create:
    ; Match the original flame setup, anchored to the lid's resting height.
    move.b #$33,id(a1)
    move.b #4,routine(a1)
    move.w x_pos(a0),x_pos(a1)
    move.w objoff_30(a0),d0
    subi.w #$10,d0
    move.w d0,y_pos(a1)
    move.l #Map_obj33_b_2P16OW,mappings(a1)
    move.w #make_art_tile($2D0,3,0),art_tile(a1)
    jsr (Adjust2PArtPointer2).l
    move.b #1<<render_flags.level_fg,render_flags(a1)
    move.b #4,priority(a1)
    move.b #$10,width_pixels(a1)
    move.l a0,objoff_3C(a1)
.link:
    move.l a1,objoff_3C(a0)
.done:
    rts

Oil33Child:
    movea.l objoff_3C(a0),a1
    cmpa.w #Dynamic_Object_RAM,a1
    blo.s .delete
    cmpa.w #Dynamic_Object_RAM_End,a1
    bhs.s .delete
    cmpi.b #$33,id(a1)
    bne.s .delete
    cmpi.b #2,routine(a1)
    bne.s .delete
    move.w x_pos(a0),d0
    cmp.w x_pos(a1),d0
    bne.s .delete
    move.w objoff_30(a1),d0
    subi.w #$10,d0
    cmp.w y_pos(a0),d0
    bne.s .delete
    tst.l objoff_3C(a1)
    beq.s .adopt
    cmpa.l objoff_3C(a1),a0
    bne.s .delete
    bra.s .flame
.adopt:
    move.l a0,objoff_3C(a1)
.flame:
    jmp (Obj33_Flame).l
.delete:
    jmp (DeleteObject).l
    if *>$3E8000
        error "Oil burner recovery exceeds reserve"
    endif

    !org $3E73A0
OilRun:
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
    movea.l OilIndex-4(pc,d0.w),a1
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
OilIndex:
    dc.l Obj01,Obj02,Obj03,Obj04,Obj05,Obj06,Obj07,Obj08 ; $01
    dc.l Obj09,Obj0A,Obj0B,Obj0C,Obj0D,Obj0E,Obj0F,Obj10 ; $09
    dc.l Obj11,Obj12,Obj13,Obj14,Obj15,Obj16,Obj17,Obj18 ; $11
    dc.l Oil19,Obj1A,Obj1B,Oil1C,Obj1D,Obj1E,OilPlatform,Obj20 ; $19
    dc.l Obj21,Obj22,Obj23,Obj24,Obj25,MCZMonitor,Obj27,Obj28 ; $21
    dc.l Obj29,Obj2A,Obj2B,Obj2C,Obj2D,Obj2E,Obj2F,Obj30 ; $29
    dc.l Obj31,Obj32,Oil33Checked,Obj34,Obj35,MCZSpikes,Obj37,Obj38 ; $31
    dc.l Obj39,Obj3A,Obj3B,Obj3C,Oil3D,Obj3E,Oil3F,Obj40 ; $39
    dc.l MCZSpring,Obj42,Obj43,Obj44,Oil45,Obj46,Obj47,Oil48 ; $41
    dc.l Obj49,Oil4A,Obj4B,ObjNull,ObjNull,ObjNull,ObjNull,Oil50 ; $49
    dc.l Obj51,Obj52,Obj53,Obj54,Obj55,Obj56,Obj57,Obj58 ; $51
    dc.l Obj59,Obj5A,Obj5B,Obj5C,Obj5D,Obj5E,Obj5F,Obj60 ; $59
    dc.l Obj61,ObjNull,Obj63,Obj64,$3C5C84,Obj66,Obj67,$3D608A ; $61
    dc.l $3C5CAC,Obj6A,Obj6B,Obj6C,Obj6D,Obj6E,Obj6F,Obj70 ; $69
    dc.l Obj71,Obj72,Obj73,$3C5CC0,Obj75,Obj76,Obj77,Obj78 ; $71
    dc.l Obj79,Obj7A,Obj7B,Obj7C,Obj7D,Obj7E,Obj7F,Obj80 ; $79
    dc.l Obj81,Obj82,Obj83,Obj84,Obj85,Obj86,Obj87,Obj88 ; $81
    dc.l Obj89,Obj8A,Obj8B,$3D7940,Obj8D,Obj8D,Obj8F,Obj90 ; $89
    dc.l $3D79F0,$3D7AA0,Obj93,Obj94,Obj95,Obj94,Obj97,Obj98 ; $91
    dc.l Obj99,Obj9A,Obj9B,Obj9C,$3D7B50,Obj9E,Obj9F,ObjA0 ; $99
    dc.l ObjA1,ObjA2,$3D7C00,$3D6008,$3D7CB0,$3D7D60,ObjA7,ObjA8 ; $A1
    dc.l ObjA9,ObjAA,ObjAB,ObjAC,ObjAD,ObjAE,ObjAF,ObjB0 ; $A9
    dc.l ObjB1,ObjB2,ObjB3,ObjB4,ObjB5,ObjB6,ObjB7,ObjB8 ; $B1
    dc.l ObjB9,ObjBA,ObjBB,ObjBC,ObjBD,ObjBE,ObjBF,ObjC0 ; $B9
    dc.l ObjC1,ObjC2,ObjC3,ObjC3,ObjC5,ObjC6,ObjC7,ObjC8 ; $C1
    dc.l ObjC9,ObjCA,ObjCB,ObjCC,ObjCD,ObjCE,ObjCF,ObjNull ; $C9
    dc.l ObjNull,ObjD2,ObjD3,ObjD4,ObjD5,ObjD6,ObjD7,ObjD8 ; $D1
    dc.l ObjD9,ObjDA,ObjDB,ObjDC ; $D9
OilPlatform:
    cmpi.b #2,routine(a0)
    bne.s .stock
    tst.b collapsing_platform_stood_on_flag(a0)
    bne.s .stock
    MCZBounds 64,.stock
    jmp (MCZDraw).l
.stock:
    jmp (Obj1F).l
; Inactive launchers keep the precise original capture box, owner
; modes and long-distance unload. A live owner always takes Obj48.
Oil48:
    cmpi.b #2,routine(a0)
    bne.s .stock
    move.b objoff_2C(a0),d0
    or.b objoff_36(a0),d0
    bne.s .stock
    move.w x_pos(a0),d1
    subi.w #16,d1
    move.w (MainCharacter+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #32,d0
    blo.s .stock
    move.w (Sidekick+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #32,d0
    bhs.s OilLong
.stock:
    jmp (Obj48).l
OilLong:
    move.w x_pos(a0),d0
    andi.w #$FF00,d0
    addi.w #$100,d0
    move.w d0,d1
    sub.w (Camera_X_pos_coarse).w,d0
    cmpi.w #$300,d0
    bls.s .which
    sub.w (Camera_X_pos_coarse_P2).w,d1
    cmpi.w #$300,d1
    bls.s .which
    jmp (MarkObjGone_LongDistance_16OOZ+$2E).l
.which:
    cmpi.b #$48,id(a0)
    beq.w OilLauncher
    cmpi.b #$4A,id(a0)
    beq.w OilSmall
OilDraw:
    jmp (MCZDraw).l

Oil3D:
    cmpi.b #2,routine(a0)
    bne.s .stock
    MCZBounds 27,.stock
    bra.w OilDraw
.stock:
    jmp (Obj3D).l
Oil1C:
    tst.b routine(a0)
    bne.s OilDraw
    jmp (Obj1C).l
Oil19:
    tst.b routine(a0)
    beq.s .stock
    move.w x_pos(a0),-(sp)
    jsr (Obj19_Move).l
    move.w (sp)+,d4
    moveq #0,d1
    move.b width_pixels(a0),d1
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.s .test
    move.w x_pos(a0),d2
    sub.w d1,d2
    move.w d1,d3
    add.w d3,d3
    move.w (MainCharacter+x_pos).w,d0
    sub.w d2,d0
    cmp.w d3,d0
    bls.s .test
    move.w (Sidekick+x_pos).w,d0
    sub.w d2,d0
    cmp.w d3,d0
    bhi.s .draw
.test:
    moveq #$11,d3
    jsr (PlatformObject).l
.draw:
    bra.w OilDraw
.stock:
    jmp (Obj19).l
; Shot velocities are integral pixels. Fractional positions stay intact.
Oil4A:
    cmpi.b #2,routine(a0)
    bne.s .other
    moveq #0,d0
    move.b routine_secondary(a0),d0
    beq.s .waiting
    lea (Obj4A_Main_Index).l,a1
    move.w (a1,d0.w),d1
    jsr (a1,d1.w)
    bra.s .animate
.waiting:
    move.w x_pos(a0),d1
    subi.w #128,d1
    move.w (MainCharacter+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #256,d0
    bls.s .attack
    move.w (Sidekick+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #256,d0
    bhi.s .animate
.attack:
    jsr (Obj4A_WaitForCharacter).l
.animate:
    lea (Ani_obj4A).l,a1
    jsr (AnimateSprite).l
    bra.w OilSmall
.other:
    cmpi.b #6,routine(a0)
    beq.s .shot
    jmp (Obj4A).l
.shot:
    subq.w #1,objoff_2C(a0)
    bpl.s .done
    move.b x_vel(a0),d0
    ext.w d0
    add.w d0,x_pos(a0)
    lea (Ani_obj4A).l,a1
    jsr (AnimateSprite).l
    bra.w OilLong
.done:
    rts
Oil50:
    cmpi.b #6,routine(a0)
    beq.s .shot
    cmpi.b #4,routine(a0)
    beq.s .wing
    cmpi.b #2,routine(a0)
    bne.s .stock
    lea (Ani_obj50).l,a1
    jsr (AnimateSprite).l
    moveq #0,d0
    move.b routine_secondary(a0),d0
    beq.s .check
    lea (Obj50_Main_Index).l,a1
    move.w (a1,d0.w),d1
    jsr (a1,d1.w)
    bra.s .wingMove
.check:
    tst.b render_flags(a0)
    bpl.s .wingMove
    addq.b #2,routine_secondary(a0)
.wingMove:
    jsr (Obj50_ControlWing).l
    bra.w OilSmall
.stock:
    jmp (Obj50).l
.wing:
    movea.l Obj50_parent(a0),a1
    cmpi.b #ObjID_Aquis,id(a1)
    bne.s .delete
    btst #status.npc.no_balancing,status(a1)
    bne.s .delete
    lea (Ani_obj50).l,a1
    jsr (AnimateSprite).l
    bra.w OilDraw
.delete:
    jmp (DeleteObject).l
.shot:
    move.b x_vel(a0),d0
    ext.w d0
    add.w d0,x_pos(a0)
    addq.w #2,y_pos(a0)
    lea (Ani_obj50).l,a1
    jsr (AnimateSprite).l
    bra.w OilLong
; The shared camera dispatch has already rejected pauses, teleports,
; scroll locks and bosses. Return to the original OOZ controller well
; before the left-platform lock and exit sequences in act 2.
    !org MCZCamera.other
    jmp (OilCamera).l
    !org $3E7B00
OilCamera:
    cmpi.b #oil_ocean_zone,(Current_Zone).w
    bne.s .other
    tst.b (Dynamic_Resize_Routine).w
    bne.s .native
    cmpi.w #oil_ocean_zone_act_2,(Current_ZoneAndAct).w
    bne.s .fast
    cmpi.w #$2700,(Camera_X_pos).w
    bhs.s .native
    cmpi.w #$2700,(Camera_X_pos_P2).w
    bhs.s .native
.fast:
    jmp ($34395A).l
.native:
    jmp ($343A18).l
.other:
    jmp ($343940).l

; Dynamic OOZ sprites with known width and no explicit height.
; Test Y before X for the stacked floors, keeping the same guard band
; as the original 2P DisplaySprite. The priority queue is unchanged.
OilTest macro radius
    tst.b render_flags(a0)
    bmi.s .queue
    tst.b (MCZNoCull).w
    bne.s .queue
    move.w y_pos(a0),d1
    addi.w #64,d1
    move.w d1,d0
    sub.w (Camera_Y_pos).w,d0
    andi.w #$7FF,d0
    cmpi.w #352,d0
    bhs.s .lower
    move.w x_pos(a0),d0
    addi.w #32+radius,d0
    sub.w (Camera_X_pos).w,d0
    cmpi.w #384+2*radius,d0
    blo.s .queue
.lower:
    sub.w (Camera_Y_pos_P2).w,d1
    andi.w #$7FF,d1
    cmpi.w #352,d1
    bhs.s .done
    move.w x_pos(a0),d0
    addi.w #32+radius,d0
    sub.w (Camera_X_pos_P2).w,d0
    cmpi.w #384+2*radius,d0
    bhs.s .done
.queue:
    jmp (Coop20S_3D8400_normal).l
.done:
    rts
    endm
OilSmall:
    OilTest 16
OilLauncher:
    OilTest 40

; Do not enter either solid-object resolver for an unloaded spring
; when neither player is within the object's horizontal reach.
Oil45:
    cmpi.b #4,routine(a0)
    bne.s .stock
    move.w obj45_original_x_pos(a0),d0
    cmp.w x_pos(a0),d0
    bne.s .stock
    MCZBounds 31,.stock
    clr.b obj45_compress(a0)
    bra.w OilSmall
.stock:
    jmp (Obj45).l

; Both fans share their timer and animation. Run original wind logic
; for every player inside the horizontal reach, even off screen.
Oil3F:
    tst.b routine(a0)
    beq.w .stock
    btst #1,subtype(a0)
    bne.s .check
    subq.w #1,objoff_30(a0)
    bpl.s .check
    clr.w objoff_34(a0)
    move.w #120,objoff_30(a0)
    bchg #0,objoff_32(a0)
    beq.s .check
    move.w #180,objoff_30(a0)
.check:
    tst.b objoff_32(a0)
    beq.s .blow
    subq.b #1,anim_frame_duration(a0)
    bpl.w OilSmall
    cmpi.w #$400,objoff_34(a0)
    bhs.w OilSmall
    addi.w #$2A,objoff_34(a0)
    move.b objoff_34(a0),anim_frame_duration(a0)
    bra.s .animate
.blow:
    cmpi.b #4,routine(a0)
    bne.s .horizontal
    move.w x_pos(a0),d2
    subi.w #64,d2
    move.w (MainCharacter+x_pos).w,d0
    sub.w d2,d0
    cmpi.w #128,d0
    bhs.s .second
    lea (MainCharacter).w,a1
    jsr (loc_2A990).l
    move.w x_pos(a0),d2
    subi.w #64,d2
.second:
    move.w (Sidekick+x_pos).w,d0
    sub.w d2,d0
    cmpi.w #128,d0
    bhs.s .advance
    lea (Sidekick).w,a1
    jsr (loc_2A990).l
    bra.s .advance
.horizontal:
    lea (MainCharacter).w,a1
    jsr (loc_2A894).l
    lea (Sidekick).w,a1
    jsr (loc_2A894).l
.advance:
    subq.b #1,anim_frame_duration(a0)
    bpl.w OilSmall
    clr.b anim_frame_duration(a0)
.animate:
    move.b anim_frame(a0),d0
    addq.b #1,d0
    cmpi.b #6,d0
    blo.s .frame
    moveq #0,d0
.frame:
    move.b d0,anim_frame(a0)
    btst #0,subtype(a0)
    beq.s .draw
    addq.b #5,d0
.draw:
    move.b d0,mapping_frame(a0)
    bra.w OilSmall
.stock:
    jmp (Obj3F).l

Oil33:
    cmpi.b #2,routine(a0)
    bne.s .stock
    move.w x_pos(a0),-(sp)
    moveq #0,d0
    move.b routine_secondary(a0),d0
    lea (Obj33_Modes).l,a1
    move.w (a1,d0.w),d1
    jsr (a1,d1.w)
    move.w (sp)+,d4
    MCZBounds 35,.near
    bra.w OilDraw
.near:
    moveq #35,d1
    moveq #8,d2
    moveq #9,d3
    jsr (SolidObject).l
    bra.w OilDraw
.stock:
    jmp (Obj33).l
    if *>$3E7E00
        error "Oil object code exceeds reserve"
    endif

; Same pattern order and VDP destinations. Decode the graphic banks at
; build time. The three common queues are already resident in MCZArt.
    !org $2DB000
OilArt:
    BINCLUDE "coop20s/ooz_art.bin"
OilArtEnd:
OilBossArt equ OilArt+$1F00
    if *<>OilArt+$3A40
        error "Oil Ocean graphics bank size"
    endif
    if *>$2E0000
        error "Oil Ocean graphics overflow"
    endif
    !org $1894
    jmp (OilPLC).l
    !org $1926
    jmp (OilWrite).l
    !org CoopPLCQuotaSafe.two
    jmp (OilQuota).l
    !org MCZTryArm.plcReady-24
    jmp (OilArmCheck).l
    !org $3E8B00
OilPLC:
    cmpi.b #oil_ocean_zone,(Current_Zone).w
    bne.s .normal
    tst.w (Two_player_mode).w
    beq.s .normal
    cmpi.b #GameModeID_Level,(Game_Mode).w
    beq.s .oil
.normal:
    jmp (MCZSetupPLC).l
.oil:
    movea.l (Plc_Buffer).w,a0
    cmpa.l #ArtNem_Explosion,a0
    beq.s .common
    cmpa.l #ArtNem_SuperSonic_stars,a0
    beq.s .common
    cmpa.l #ArtNem_Bubbles,a0
    bne.s .check0
.common:
    jmp (MCZSetupPLC.raw).l
.check0:
    cmpa.l #ArtNem_Button,a0
    bne.s .check1
    lea (OilArt+$0).l,a3
    move.w #16,d2
    jmp (MCZSetupPLC.publish).l
.check1:
    cmpa.l #ArtNem_Spikes,a0
    bne.s .check2
    lea (OilArt+$200).l,a3
    move.w #8,d2
    jmp (MCZSetupPLC.publish).l
.check2:
    cmpa.l #ArtNem_HorizSpike,a0
    bne.s .check3
    lea (OilArt+$300).l,a3
    move.w #8,d2
    jmp (MCZSetupPLC.publish).l
.check3:
    cmpa.l #ArtNem_DignlSprng,a0
    bne.s .check4
    lea (OilArt+$400).l,a3
    move.w #32,d2
    jmp (MCZSetupPLC.publish).l
.check4:
    cmpa.l #ArtNem_VrtclSprng,a0
    bne.s .check5
    lea (OilArt+$800).l,a3
    move.w #20,d2
    jmp (MCZSetupPLC.publish).l
.check5:
    cmpa.l #ArtNem_HrzntlSprng,a0
    bne.s .check6
    lea (OilArt+$A80).l,a3
    move.w #12,d2
    jmp (MCZSetupPLC.publish).l
.check6:
    cmpa.l #ArtNem_OOZ_Aquis_2P16OW,a0
    bne.s .check7
    lea (OilArt+$C00).l,a3
    move.w #54,d2
    jmp (MCZSetupPLC.publish).l
.check7:
    cmpa.l #ArtNem_OOZ_Octus_2P16OW,a0
    bne.s .check8
    lea (OilArt+$12C0).l,a3
    move.w #58,d2
    jmp (MCZSetupPLC.publish).l
.check8:
    cmpa.l #ArtNem_Pecky2P16RQ,a0
    bne.s .check9
    lea (OilArt+$1A00).l,a3
    move.w #24,d2
    jmp (MCZSetupPLC.publish).l
.check9:
    cmpa.l #ArtNem_Rocky2P16RQ_Main6,a0
    bne.s .check10
    lea (OilArt+$1D00).l,a3
    move.w #12,d2
    jmp (MCZSetupPLC.publish).l
.check10:
    cmpa.l #ArtNem_Rocky2P16RQ_Extra6,a0
    bne.s .check11
    lea (OilArt+$1E80).l,a3
    move.w #2,d2
    jmp (MCZSetupPLC.publish).l
.check11:
    cmpa.l #ArtNem_Rocky2P16RQ_Extra7,a0
    bne.s .check12
    lea (OilArt+$1EC0).l,a3
    move.w #2,d2
    jmp (MCZSetupPLC.publish).l
.check12:
    cmpa.l #ArtNem_OOZBoss_2P16QO,a0
    bne.s .check13
    lea (OilArt+$1F00).l,a3
    move.w #218,d2
    jmp (MCZSetupPLC.publish).l
.check13:
    jmp (MCZSetupPLC.native).l
OilWrite:
    movea.l (Plc_Buffer).w,a0
    cmpa.l #OilArt,a0
    blo.s .native
    cmpa.l #OilArtEnd,a0
    bhs.s .native
    jmp (MCZWritePLC.tile).l
.native:
    jmp (MCZWritePLC).l
OilQuota:
    cmpi.l #OilBossArt,(Plc_Buffer).w
    blo.s .native
    cmpi.l #OilArtEnd,(Plc_Buffer).w
    bhs.s .native
    jmp (MCZQuota+20).l
.native:
    jmp (MCZQuota).l
OilArmCheck:
    cmpi.l #OilArt,(Plc_Buffer).w
    blo.s .done
    cmpi.l #OilArtEnd,(Plc_Buffer).w
    blo.s .ready
    cmpi.l #MCZArt,(Plc_Buffer).w
    blo.s .done
    cmpi.l #MCZArtEnd,(Plc_Buffer).w
    bhs.s .done
.ready:
    jmp (MCZTryArm.plcReady).l
.done:
    rts
    if *>$3E9400
        error "Oil pattern code overflow"
    endif
; OOZ uses the HTZ split FG and a common skyline at $C0. For each
; viewport reuse only constant rows, and rebuild the sun from the base
; BG value (never add the heat offset to a previous frame's ripple).
    !org SwScrl_OOZ_2P_BG_16OV
    jmp (OilHScroll).l
    !org $3FC800
OilHScroll:
    cmpi.w #$C0,(Camera_BG_Y_pos).w
    bne.s .fallback
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .fallback
    tst.b (Level_started_flag).w
    bne.s .level
.fallback:
    move.l #-1,(MCZKeys).w
    move.l #-1,(MCZKeys+4).w
    jmp (OOZSunRipple18J).l
.level:
    move.w (Camera_X_pos_diff).w,d4
    ext.l d4
    asl.l #6,d4
    moveq #0,d5
    jsr (SetHorizVertiScrollFlagsBG).l
    clr.b (Scroll_flags_BG).w
    move.w (Camera_BG_Y_pos).w,(Vscroll_Factor_BG).w
    andi.l #$FFFEFFFE,(Vscroll_Factor).w
    move.w (Camera_X_pos_diff_P2).w,d4
    ext.l d4
    asl.l #6,d4
    add.l d4,(Camera_BG_X_pos_P2).w
    move.w (Camera_Y_pos_P2).w,d0
    subi.w #screen_height,d0
    andi.w #$FFFE,d0
    move.w d0,(Vscroll_Factor_P2_FG).w
    move.w #$C0-screen_height,(Vscroll_Factor_P2_BG).w
    move.w (Camera_X_pos).w,d0
    neg.w d0
    swap d0
    move.w (Camera_BG_X_pos).w,d0
    neg.w d0
    move.w (Camera_X_pos_P2).w,d1
    neg.w d1
    swap d1
    move.w (Camera_BG_X_pos_P2).w,d1
    neg.w d1
    moveq #0,d2
    move.b (Vint_runcount+3).w,d2
    lsr.w #3,d2
    neg.w d2
    andi.w #$1F,d2
    lea (SwScrl_RippleData).l,a2
    lea 32(a2,d2.w),a2
    lea (Horiz_Scroll_Buf).w,a1
    lea (Horiz_Scroll_Buf+112*4).w,a3
    move.w d0,d4
    move.w d1,d5
OilOffset := 0
    rept 17
    move.b OilOffset(a2),d2
    ext.w d2
    add.w d2,d0
    add.w d2,d1
    move.l d0,(a1)+
    move.l d1,(a3)+
    move.w d4,d0
    move.w d5,d1
OilOffset := OilOffset-2
    endm
    cmp.l (MCZKeys).w,d0
    beq.w .lower
    move.l d0,(MCZKeys).w
    rept 91
    move.l d0,(a1)+
    endm
.lower:
    cmp.l (MCZKeys+4).w,d1
    beq.w .done
    move.l d1,(MCZKeys+4).w
    lea (Horiz_Scroll_Buf+108*4).w,a1
    rept 4
    move.l d1,(a1)+
    endm
    rept 95
    move.l d1,(a3)+
    endm
.done:
    rts
    if *>$3FD000
        error "Oil Ocean scroll overflow"
    endif

; Test X with an inclusive radius around the player's center. Compare
; the exact boxes for every candidate in normal slot order. All values
; in Touch_Sizes have a half width <=128. Invalid shapes go to the
; original narrow phase through a conservative 255+8 bound.
    !org $3F9C00
OilTouch:
    tst.w (Two_player_mode).w
    beq.s .native
    cmpi.w #256,d2
    blo.s .native
    cmpi.w #$FED0,d2
    bhi.s .native
    move.w d2,d6
    addq.w #8,d6
    lea OilBounds(pc),a3
    moveq #0,d0
    bra.w OilScan
.native:
    jmp (HTZTouchDispatch+8).l
OilBounds:
    rept 4
    dc.w 12,28,20,28,12,20,24,14,32,20,24,16,28,28,22,32
    dc.w 48,24,16,40,72,136,40,16,12,40,20,16,32,48,12,12
    dc.w 12,12,32,20,80,32,40,40,12,32,40,24,24,24,24,24
    dc.w 24,10,40,263,263,263,263,263,263,263,263,263,263,263,263,263
    endm
OilContact macro slot
    move.b (Dynamic_Object_RAM+slot*object_size+collision_flags).w,d0
    beq.s +++
    move.w (Dynamic_Object_RAM+slot*object_size+x_pos).w,d1
    sub.w d6,d1
    bpl.s +
    neg.w d1
+
    add.w d0,d0
    cmp.w (a3,d0.w),d1
    bhi.s +
    lsr.w #1,d0
    lea (Dynamic_Object_RAM+slot*object_size).w,a1
    jsr (CPZ1ContactBox).l
    bcc.s +
    moveq #111-slot,d6
    jmp (Touch_ChkValue).l
+
    moveq #0,d0
+
    endm
OilScan:
OilIndexSlot := 0
    rept 92
    OilContact OilIndexSlot
OilIndexSlot := OilIndexSlot+1
    endm
    jmp (OilTail).l
    if *>$3FB000
        error "Oil contacts overflow"
    endif
    !org $3E8D00
OilTail:
    rept 20
    OilContact OilIndexSlot
OilIndexSlot := OilIndexSlot+1
    endm
    moveq #0,d0
    rts
    if *>$3E9400
        error "Oil contacts overflow"
    endif

; Build a sprite table from pairs of packed longwords. These four
; banks have the same layout and frame offsets as the source maps.
; Long 1: signed Y, interlaced size, one-based link within the frame.
; Long 2: pattern attributes, X biased by 64. Check the safe X span
; before using a long add so X can neither wrap nor carry into art.
    !org $278500
OilMap00:
    BINCLUDE "coop20s/ooz_map00.bin"
    if *-OilMap00<>Map_obj50_2P16OW-Map_obj1F_b_2P16OW
        error "Oil map offsets"
    endif
    !org $2A6D00
OilMap01:
    BINCLUDE "coop20s/ooz_map01.bin"
    !org $2BF000
OilMap10:
    BINCLUDE "coop20s/ooz_map10.bin"
    if *-OilMap10<>ArtNem_OOZ_OOZPlatform_2P16OW-Map_obj50_2P16OW
        error "Oil map offsets"
    endif
    !org $2C3200
OilMap11:
    BINCLUDE "coop20s/ooz_map11.bin"
    !org $3E1680
; Small foreground pieces (including the animal and enemy frames)
; use the standard tile conversion and 9-bit X wrap without a loop.
OilSingle:
    cmpi.b #80,d5
    bhs.s .end
    move.b (a1)+,d0
    ext.w d0
    add.w d2,d0
    move.w d0,(a2)+
    move.b (a1)+,d4
    move.b OilSizes(pc,d4.w),(a2)+
    addq.b #1,d5
    move.b d5,(a2)+
    addq.w #2,a1
    move.w (a1)+,d0
    add.w art_tile(a0),d0
    move.w d0,(a2)+
    add.w (a1)+,d3
    andi.w #$1FF,d3
    bne.s .store
    addq.w #1,d3
.store:
    move.w d3,(a2)+
.end:
    rts
OilSizes:
    dc.b 0,0,1,1,4,4,5,5,8,8,9,9,12,12,13,13
OilPieces:
    tst.w d1
    bne.s .group
    andi.w #3,d4
    beq.s OilSingle
    jmp (DrawSprite_2P).l
.group:
    cmpi.w #4,d1
    blo.s .normal
    cmpi.w #43,d1
    bhi.s .normal
    move.b d4,d0
    andi.b #$22,d0
    bne.s .normal
    cmpi.w #65,d3
    blo.s .normal
    cmpi.w #447,d3
    bhi.s .normal
    cmpa.l #Map_obj1F_b_2P16OW,a1
    blo.s .normal
    cmpa.l #ArtNem_OOZ_OOZPlatform_2P16OW,a1
    bhs.s .normal
    btst #0,d4
    beq.s .forward
    btst #3,art_tile(a0)
    bne.s .normal
    cmpa.l #Map_obj50_2P16OW,a1
    bhs.s .secondM
    adda.l #OilMap01-Map_obj1F_b_2P16OW,a1
    bra.s .emit
.secondM:
    adda.l #OilMap11-Map_obj50_2P16OW,a1
    bra.s .emit
.forward:
    cmpa.l #Map_obj50_2P16OW,a1
    bhs.s .second
    adda.l #OilMap00-Map_obj1F_b_2P16OW,a1
    bra.s .emit
.second:
    adda.l #OilMap10-Map_obj50_2P16OW,a1
    bra.s .emit
.normal:
    move.b d4,d0
    andi.b #3,d0
    bne.s .flip
    movea.w art_tile(a0),a3
    jmp (CPZ1DrawSpriteNoFlip).l
.flip:
    jmp (DrawSprite_2P).l
.emit:
    moveq #79,d0
    sub.b d5,d0
    bmi.s .done
    cmp.w d0,d1
    bls.s .room
    move.w d0,d1
.room:
    swap d2
    moveq #0,d0
    move.b d5,d0
    move.w d0,d2
    subi.w #64,d3
    swap d3
    move.w art_tile(a0),d3
    swap d3
    addq.w #1,d1
    add.b d1,d5
    move.w d1,d0
    add.w d0,d0
    add.w d0,d1
    lsl.w #2,d1
    neg.w d1
    lea .return(pc),a3
    jmp (a3,d1.w)
.done:
    rts
    rept 44
    move.l (a1)+,d0
    add.l d2,d0
    move.l d0,(a2)+
    move.l (a1)+,d0
    add.l d3,d0
    move.l d0,(a2)+
    endm
.return:
    rts
OilWalker macro camera,viewport,lower,signRender,finish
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
    bra.s .object
.miss:
    if ~~lower
        bclr #render_flags.on_screen,render_flags(a0)
    endif
.skip:
    dbf d6,.object
    bra.w .endPriority
.object:
    movea.w (a5)+,a0
    if lower
        cmpa.w #WaterSurface1,a0
        beq.s .skip
        cmpa.w #WaterSurface2,a0
        beq.s .skip
    else
        cmpa.w #CPZ2P_WaterSurface1,a0
        beq.s .skip
        cmpa.w #CPZ2P_WaterSurface2,a0
        beq.s .skip
    endif
    move.w id(a0),d0
    cmpi.w #$100,d0
    blo.s .skip
    moveq #0,d4
    move.b d0,d4
    andi.b #$5C,d0
    cmpi.b #1<<render_flags.level_fg,d0
    bne.w .other
    ; Most of the level is vertically stacked. Reject the other
    ; viewport's floor before fetching width and the mapping pointer.
    move.w y_pos(a0),d2
    sub.w 4(a6),d2
    addi.w #32,d2
    cmpi.w #screen_height+64,d2
    bhs.s .miss
    moveq #0,d0
    move.b width_pixels(a0),d0
    move.w x_pos(a0),d3
    sub.w (a6),d3
    move.w d3,d1
    add.w d0,d1
    bmi.s .miss
    sub.w d0,d3
    cmpi.w #screen_width,d3
    bge.s .miss
    add.w d0,d3
    addi.w #spriteScreenPositionX(0),d3
    addi.w #spriteScreenPositionY2P(viewport)-32,d2
    movea.l mappings(a0),a1
    moveq #0,d1
    btst #render_flags.static_mappings,d4
    bne.s .draw
    move.b mapping_frame(a0),d1
    move.b id(a0),d0
    cmpi.b #ObjID_TailsSS,d0
    bls.s .special
    cmpi.b #ObjID_BossExplosion,d0
    beq.s .special
    cmpi.b #ObjID_RingPrize,d0
    beq.w .prize
    cmpi.b #ObjID_Monitor,d0
    beq.w .monitor
.ordinary:
    add.w d1,d1
    adda.w (a1,d1.w),a1
.pieces:
    move.w (a1)+,d1
    subq.w #1,d1
    bmi.s .mark
.draw:
    bsr.w OilPieces
.mark:
    bset #render_flags.on_screen,render_flags(a0)
    dbf d6,.object
.endPriority:
    if lower
        tst.b (Teleport_flag).w
        bne.s .nextPriority
        clr.w (a4)
    endif
.nextPriority:
    lea object_display_list_size(a4),a4
    dbf d7,.priority
    jmp (finish+8).l
.special:
    if ~~lower
        bclr #render_flags.on_screen,render_flags(a0)
        andi.b #$7F,d4
    endif
    jsr (signRender).l
    bra.s .pieces
.monitor:
    move.b subtype(a0),d0
    subq.b #1,d0
    cmpi.b #1,d0
    bhi.s .ordinary
    cmpi.b #2,d1
    beq.s .life
    cmpi.b #3,d1
    bne.s .ordinary
.life:
    moveq #2+lower,d1
    bra.s .ordinary
; Multi, explicit-height and fixed-position entries continue from
; MCZWalker.present. Preserve current priority, list pointer and count.
.other:
    if lower
        jmp ($3E4AE4).l
    else
        jmp ($3E4746).l
    endif
.prize:
    if lower
        jmp ($3E4C08).l
    else
        bclr #render_flags.on_screen,render_flags(a0)
        andi.b #$7F,d4
        jmp ($3E4868).l
    endif
    endm

OilSelectTop:
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .native
    tst.b (Level_started_flag).w
    bne.s OilTop
.native:
    jmp (BuildSprites_P1_LevelLoop).l
OilTop:
    OilWalker Camera_X_pos,0,0,CoopSignRenderP1_19F,BuildSprites_P1_NextLevel
OilSelectBottom:
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .native
    tst.b (Level_started_flag).w
    bne.s OilLower
.native:
    jmp (BuildSprites_P2_LevelLoop).l
OilLower:
    OilWalker Camera_X_pos_P2,screen_height,1,CoopSignRenderP2_19F,BuildSprites_P2_NextLevel
    if *>$3E2000
        error "Oil sprite renderer overflow"
    endif

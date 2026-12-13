; Initialized Hill Top 2P zipline scenery only goes through MarkObjGone
; to the display queue. Keep its initial setup and queue visibility rules.
    !org Obj1C
    jmp (HTZDrawZiplineScenery).l

    !org $3EDE00
HTZDrawZiplineScenery:
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .stock
    tst.w (Two_player_mode).w
    beq.s .stock
    cmpi.b #2,routine(a0)
    bne.s .stock
    jmp (HTZCavePlatform.draw).l
.stock:
    moveq #0,d0
    move.b routine(a0),d0
    jmp (Obj1C+6).l

    if *>$3EDE80
        error "Hill Top zipline scenery exceeds its ROM reserve"
    endif

; HTZ 2P, both acts: every layout lift returns along its cable, never falls.
; No changes to the native object size, layout or fixed engine addresses.
    if Obj16_Main+$26<>$26B14
        error "HTZ lift despawn hook moved"
    endif
    if Obj16_RunSecondaryRoutine<>$26B1E
        error "HTZ lift state hook moved"
    endif
    !org Obj16_Main+$26
    jmp (HTZReusableLiftKeep).l
    !org Obj16_RunSecondaryRoutine
    jmp (HTZReusableLiftDispatch).l

    !org $3EE480
HTZReusableLiftTest:
    tst.w (Two_player_mode).w
    beq.s .stock
    cmpi.b #hill_top_zone,(Current_Zone).w
    rts
.stock:
    moveq #1,d0
    rts

HTZReusableLiftDispatch:
    bsr.s HTZReusableLiftTest
    bne.s .stock
    moveq #0,d0
    move.b routine_secondary(a0),d0
    beq.s .wait
    cmpi.b #2,d0
    beq.s .slide
    cmpi.b #4,d0
    beq.s .endWait
    bra.w .return
.stock:
    moveq #0,d0
    move.b routine_secondary(a0),d0
    jmp (Obj16_RunSecondaryRoutine+6).l
.wait:
    jmp (Obj16_Wait).l
.slide:
    move.b status(a0),d0
    andi.b #standing_mask,d0
    beq.s .startReturn
    move.w (Level_frame_counter).w,d0
    andi.w #$F,d0
    bne.s .moveDown
    move.w #SndID_HTZLiftClick,d0
    jsr (PlaySound).l
.moveDown:
    jsr (JmpTo4_ObjectMove).l
    subq.w #1,objoff_34(a0)
    bne.s .done
    ; End of cable: remain attached, keep full mapping and stop.
    move.b #4,routine_secondary(a0)
    clr.l x_vel(a0)
.done:
    rts
.endWait:
    move.b status(a0),d0
    andi.b #standing_mask,d0
    bne.s .done
.startReturn:
    moveq #0,d0
    move.b subtype(a0),d0
    lsl.w #3,d0
    cmp.w objoff_34(a0),d0
    bls.s .reset
    move.b #6,routine_secondary(a0)
    move.w #-$200,x_vel(a0)
    btst #status.npc.x_flip,status(a0)
    beq.s .returnY
    neg.w x_vel(a0)
.returnY:
    move.w #-$100,y_vel(a0)
    rts
.return:
    jsr (JmpTo4_ObjectMove).l
    addq.w #1,objoff_34(a0)
    moveq #0,d0
    move.b subtype(a0),d0
    lsl.w #3,d0
    cmp.w objoff_34(a0),d0
    bhi.s .done
.reset:
    move.w objoff_30(a0),x_pos(a0)
    clr.w x_pos+2(a0)
    move.w objoff_32(a0),y_pos(a0)
    clr.w y_pos+2(a0)
    clr.l x_vel(a0)
    clr.b routine_secondary(a0)
    clr.b mapping_frame(a0)
    move.w d0,objoff_34(a0)
    rts

HTZReusableLiftKeep:
    bsr.w HTZReusableLiftTest
    bne.s .stock
    move.b status(a0),d0
    andi.b #standing_mask,d0
    bne.s .show
    ; All 14 placements have the dynamic-slot and respawn flags set.
    ; Retain each lift while its original sector is loaded.
    lea (Player_1_loaded_object_blocks).w,a1
    move.b objoff_30(a0),d0 ; high byte of original X = sector
    moveq #5,d1
.sectors:
    cmp.b (a1)+,d0
    beq.s .show
    dbf d1,.sectors
.stock:
    jmp (MarkObjGone_P1).l
.show:
    jmp (DisplaySprite).l

    if *>$3EE600
        error "HTZ reusable lift exceeds reserved ROM"
    endif

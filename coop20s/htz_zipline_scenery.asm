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

; HTZ1 2P: only the first lift returns along its cable, never falls.
; No changes to the native object size, layout or fixed engine addresses.
    if Obj16_Main+$26<>$26B14
        error "HTZ first lift despawn hook moved"
    endif
    if Obj16_RunSecondaryRoutine<>$26B1E
        error "HTZ first lift state hook moved"
    endif
    !org Obj16_Main+$26
    jmp (HTZFirstLiftKeep).l
    !org Obj16_RunSecondaryRoutine
    jmp (HTZFirstLiftDispatch).l

    !org $3EE480
HTZFirstLiftTest:
    tst.w (Two_player_mode).w
    beq.s .notFirst
    cmpi.w #hill_top_zone_act_1,(Current_ZoneAndAct).w
    bne.s .done
    cmpi.w #$1A0,objoff_30(a0)
    bne.s .done
    cmpi.w #$3BE,objoff_32(a0)
.done:
    rts
.notFirst:
    moveq #1,d0
    rts

HTZFirstLiftDispatch:
    bsr.s HTZFirstLiftTest
    bne.s .stock
    moveq #0,d0
    move.b routine_secondary(a0),d0
    beq.s .wait
    cmpi.b #2,d0
    beq.s .slide
    cmpi.b #4,d0
    beq.s .endWait
    bra.s .return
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
    cmpi.w #$A0,objoff_34(a0)
    bhs.s .reset
    move.b #6,routine_secondary(a0)
    move.w #-$200,x_vel(a0)
    move.w #-$100,y_vel(a0)
    rts
.return:
    jsr (JmpTo4_ObjectMove).l
    addq.w #1,objoff_34(a0)
    cmpi.w #$A0,objoff_34(a0)
    blo.s .done
.reset:
    move.l #$01A00000,x_pos(a0)
    move.l #$03BE0000,y_pos(a0)
    clr.l x_vel(a0)
    clr.b routine_secondary(a0)
    clr.b mapping_frame(a0)
    move.w #$A0,objoff_34(a0)
    rts

HTZFirstLiftKeep:
    bsr.w HTZFirstLiftTest
    bne.s .stock
    move.b status(a0),d0
    andi.b #standing_mask,d0
    bne.s .show
    ; Retain the single lift while its original sector is loaded.
    lea (Player_1_loaded_object_blocks).w,a1
    moveq #1,d0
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
        error "HTZ first lift exception exceeds reserved ROM"
    endif

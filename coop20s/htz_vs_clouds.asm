; Hill Top 2P, both acts. VS-style cloud bands in the old ARZ sector space
; freed by arz_vs_bg.asm. Keep the native single-player path and every
; other caller of SwScrl_HTZ_2P (including Oil Ocean).
    !org SwScrl_HTZ_2P
    jmp (SkySelect).l
    !org HTZCloudCache
    jmp (SkyLip).l

    !org $106000
SkyWind equ HTZCloudOffsets
SkyPending equ HTZCloudOffsets+2
SkySelect:
    cmpi.b #hill_top_zone,(Current_Zone).w
    beq.s .ht
.old:
    move.w (Camera_X_pos_diff).w,d4
    ext.l d4
    jmp (SwScrl_HTZ_2P+6).l
.ht:
    tst.w (Two_player_mode).w
    beq.s .old
    ; Both cameras are independent, with one wind clock per game tick.
    clr.b ($FFFFE7D9).w
    clr.b (Scroll_flags_BG).w
    move.w (Camera_BG_Y_pos).w,(Vscroll_Factor_BG).w
    andi.l #$FFFEFFFE,(Vscroll_Factor).w
    move.w #-screen_height,(Vscroll_Factor_P2_BG).w
    move.w (Camera_Y_pos_P2).w,d0
    subi.w #screen_height,d0
    andi.w #$FFFE,d0
    move.w d0,(Vscroll_Factor_P2_FG).w
    move.w (SkyWind).w,d4
    lea (Horiz_Scroll_Buf).w,a1
    move.w (Camera_X_pos).w,d0
    move.w d0,d1
    lsr.w #3,d1
    move.w d1,(Camera_BG_X_pos).w
    bsr.w SkyTop
    move.w (Camera_X_pos_P2).w,d0
    move.w d0,d1
    lsr.w #3,d1
    move.w d1,(Camera_BG_X_pos_P2).w
    bsr.w SkyBottom
    addq.w #4,(SkyWind).w
    ; The host calls Dynamic_HTZ only once every four ticks in 2P.
    ; Run the short fringe refresh here once per scroll update instead.
    tst.b (Level_started_flag).w
    beq.s .exit
    cmpi.b #GameModeID_Level,(Game_Mode).w
    beq.w SkyAnimate
.exit:
    rts
; Eight displacement bytes per X. The texture repeats every 32 pixels,
; so the complete phase repeats every 8192 units even on 16-bit wrap.
SkyWrite macro first,tail
    move.w d0,d1
    add.w d4,d1
    andi.w #$1FFF,d1
    lsl.w #3,d1
    lea (SkyRows+$8000).l,a2
    eori.w #$8000,d1
    adda.w d1,a2
    neg.w d0
    move.w d0,d1
    swap d0
    asr.w #3,d1
    move.w d1,d0
    cmp.l (a1),d0
    beq.w .same
    rept first
        move.l d0,(a1)+
    endm
    bra.s .bands
.same:
    lea first*4(a1),a1
.bands:
    clr.w d0
    move.b (a2)+,d0
    rept 2
        move.l d0,(a1)+
    endm
    move.b (a2)+,d0
    rept 3
        move.l d0,(a1)+
    endm
    move.b (a2)+,d0
    rept 3
        move.l d0,(a1)+
    endm
    move.b (a2)+,d0
    rept 4
        move.l d0,(a1)+
    endm
    move.b (a2)+,d0
    rept 5
        move.l d0,(a1)+
    endm
    move.b (a2)+,d0
    rept 7
        move.l d0,(a1)+
    endm
    move.b (a2)+,d0
    rept 8
        move.l d0,(a1)+
    endm
    move.b (a2)+,d0
    rept tail
        move.l d0,(a1)+
    endm
    rts
    endm
SkyTop:
    SkyWrite 64,12
SkyBottom:
    SkyWrite 68,16
; The two views share one mountain tilemap. Keep its cloud fringe
; independent of both players, with the seven VS wind rates. Assemble
; only changed rows in a 256-byte buffer, in the original tile order.
SkyPixels equ TempArray_LayerDef+$80
SkyShifts equ TempArray_LayerDef+$1B0
SkyPart macro slot,row,amount
    moveq #0,d0
    move.b (a1)+,d0
    cmp.b (SkyShifts+slot).w,d0
    beq.s .skip
    move.b d0,(SkyShifts+slot).w
    st.b (SkyPending).w
    lsl.w #8,d0
    lea (a0,d0.w),a4
    irp col,0,64,128,192
        move.l row*4+col(a4),row*4+col(a2)
        if amount>=2
            move.l row*4+4+col(a4),row*4+4+col(a2)
        endif
        if amount>=3
            move.l row*4+8+col(a4),row*4+8+col(a2)
        endif
    endm
.skip:
    endm
SkyLip:
    tst.w (Two_player_mode).w
    beq.w .native
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.w .native
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .init
    tst.b (Level_started_flag).w
    beq.s .init
    bra.s .done
.init:
    clr.w (SkyWind).w
    moveq #-1,d0
    move.l d0,(SkyShifts).w
    move.l d0,(SkyShifts+4).w
    moveq #0,d0
    bsr.w SkyAssemble
.done:
    addq.w #2,a3
    jmp (Dynamic_Normal.customCounters).l
.native:
    jmp (HTZCloudCache.native).l

SkyAnimate:
    move.w (SkyWind).w,d0
    subq.w #4,d0
    andi.w #$1FFC,d0
    add.w d0,d0
SkyAssemble:
    move.l a2,-(sp)
    lea (SkyTide).l,a1
    adda.w d0,a1
    lea (SkyLipArt).l,a0
    lea (SkyPixels).w,a2
    SkyPart 0,0,1
    SkyPart 1,1,1
    SkyPart 2,2,2
    SkyPart 3,4,3
    SkyPart 4,7,3
    SkyPart 5,10,3
    SkyPart 6,13,3
    movea.l (sp)+,a2
    tst.b (SkyPending).w
    beq.s .done
    move.l #SkyPixels&$FFFFFF,d1
    move.w #$EB00,d2
    move.w #128,d3
    move.l (VDP_Command_Buffer_Slot).w,-(sp)
    jsr (QueueDMATransfer).l
    cmpa.l (sp)+,a1
    beq.s .done
    clr.b (SkyPending).w
.done:
    rts
    if *>$106600
        error "Sky code out of bounds"
    endif
; Use the same fast camera gate for both acts in line-scroll mode.
    !org HTZCameraGate+16
    bra.s HTZCameraGate.fast
    !org $107000
SkyRows:
    BINCLUDE "coop20s/htz_vs_clouds.bin",0,$16000
SkyLipArt equ SkyRows+$10000
SkyTide equ SkyLipArt+$2000
    if *<>$11D000
        error "Unexpected HTZ VS lookup size"
    endif

; Reuse the project's existing, byte-identical raw copies for the
; three shared PLCs and both Hill Top animals, in 2P gameplay only.
    !org $307680
    jsr (SkyPLC).l
    !org $106600
SkyPLC:
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .normal
    tst.w (Two_player_mode).w
    beq.s .normal
    cmpi.b #hill_top_zone,(Current_Zone).w
    rts
.normal:
    jmp $263DBA.l

; Keep the 2P foreground strip writer when VDP line scroll is active.
; The original checks after $3437FA include 2P, level and transition flags.
    !org $3437F2
    jmp (SkyStrip).l
    !org $106620
SkyStrip:
    tst.b ($FFFFE7D8).w
    bne.s .fast
    cmpi.b #hill_top_zone,(Current_Zone).w
    beq.s .fast
    jmp $34389E.l
.fast:
    jmp $3437FA.l

; Apply the existing live 2P object traversal to both Hill Top acts.
    !org Hill2Select
    cmpi.b #hill_top_zone,(Current_Zone).w

; The extra 448-word horizontal table takes just over five blank
; lines. Bring all three late admission thresholds forward by six.
    !org HTZTryLateVInt.ready
    move.b (VDP_control_port+4).l,d0
    ror.b #1,d0
    cmpi.b #241,d0
    bhi.w HTZTryLateVInt.restore
    cmpi.b #231,d0
    bls.s HTZTryLateVInt.publish
    cmpi.b #237,d0
    bhi.s HTZTryLateVInt.shortQueue

; Use one PC-relative lookup per live object, including the original
; recovered handlers above $41. No batching, skipping or reordering.
    !org Hill2Scan
    jmp (SkyScan).l
    !org $106680
SkyScan:
    move.b (a0),d0
    beq.s .empty
.call:
    add.w d0,d0
    add.w d0,d0
    movea.l SkyIndex-4(pc,d0.w),a1
.run:
    jsr (a1)
    moveq #0,d0
    lea next_object(a0),a0
    dbf d7,SkyScan
    rts
.skip:
    lea next_object(a0),a0
    move.b (a0),d0
.empty:
    dbne d7,.skip
    bne.s .call
    lea next_object(a0),a0
    rts
SkyIndex:
    dc.l Obj01,Obj02,Obj03,Obj04,Obj05,Obj06,Obj07,Obj08 ; $01
    dc.l Obj09,Obj0A,Obj0B,Obj0C,Obj0D,Obj0E,Obj0F,Obj10 ; $09
    dc.l Obj11,Obj12,Obj13,Obj14,Obj15,Hill2Lift,Obj17,SkyPlatform ; $11
    dc.l Obj19,Obj1A,Obj1B,Hill2Stake,Obj1D,Obj1E,Obj1F,Obj20 ; $19
    dc.l Obj21,Obj22,Obj23,Obj24,Obj25,MCZMonitor,Obj27,Obj28 ; $21
    dc.l Obj29,Obj2A,Obj2B,Obj2C,Obj2D,Obj2E,Obj2F,Obj30 ; $29
    dc.l Hill2Lava,Obj32,Obj33,Obj34,Obj35,MCZSpikes,Obj37,Obj38 ; $31
    dc.l Obj39,Obj3A,Obj3B,Obj3C,Obj3D,Obj3E,Obj3F,Obj40 ; $39
    dc.l MCZSpring,Obj42,Obj43,Obj44,Obj45,Obj46,Obj47,Obj48 ; $41
    dc.l Obj49,Obj4A,Obj4B,ObjNull,ObjNull,ObjNull,ObjNull,Obj50 ; $49
    dc.l Obj51,Obj52,Obj53,Obj54,Obj55,Obj56,Obj57,Obj58 ; $51
    dc.l Obj59,Obj5A,Obj5B,Obj5C,Obj5D,Obj5E,Obj5F,Obj60 ; $59
    dc.l Obj61,ObjNull,Obj63,Obj64,$3C5C84,Obj66,Obj67,$3D608A ; $61
    dc.l $3C5CAC,Obj6A,Obj6B,Obj6C,Obj6D,Obj6E,Obj6F,Obj70 ; $69
    dc.l Obj71,Obj72,Obj73,SkyWall,Obj75,Obj76,Obj77,Obj78 ; $71
    dc.l Obj79,Obj7A,Obj7B,Obj7C,Obj7D,Obj7E,Obj7F,Obj80 ; $79
    dc.l Obj81,Obj82,Obj83,Obj84,Obj85,Obj86,Obj87,Obj88 ; $81
    dc.l Obj89,Obj8A,Obj8B,$3D7940,Obj8D,Obj8D,Obj8F,Obj90 ; $89
    dc.l $3D79F0,$3D7AA0,Obj93,Obj94,SkySol,Obj94,Obj97,Obj98 ; $91
    dc.l Obj99,Obj9A,Obj9B,Obj9C,$3D7B50,Obj9E,Obj9F,ObjA0 ; $99
    dc.l ObjA1,ObjA2,$3D7C00,$3D6008,$3D7CB0,$3D7D60,ObjA7,ObjA8 ; $A1
    dc.l ObjA9,ObjAA,ObjAB,ObjAC,ObjAD,ObjAE,ObjAF,ObjB0 ; $A9
    dc.l ObjB1,ObjB2,ObjB3,ObjB4,ObjB5,ObjB6,ObjB7,ObjB8 ; $B1
    dc.l ObjB9,ObjBA,ObjBB,ObjBC,ObjBD,ObjBE,ObjBF,ObjC0 ; $B9
    dc.l ObjC1,ObjC2,ObjC3,ObjC3,ObjC5,ObjC6,ObjC7,ObjC8 ; $C1
    dc.l ObjC9,ObjCA,ObjCB,ObjCC,ObjCD,ObjCE,ObjCF,ObjNull ; $C9
    dc.l ObjNull,ObjD2,ObjD3,ObjD4,ObjD5,ObjD6,ObjD7,ObjD8 ; $D1
    dc.l ObjD9,ObjDA,ObjDB,ObjDC ; $D9

SkyPlatform:
    cmpi.b #2,routine(a0)
    beq.s .top
    jmp (Hill2Platform).l
.top:
    ; Only shortcut the standing-contact check for an empty, level
    ; Act 2 platform with no horizontal movement and both players out
    ; of its X interval. Preserve the exact HTZCavePlatform Y update.
    tst.b (Current_Act).w
    beq.w .slow
    move.b status(a0),d0
    andi.b #standing_mask,d0
    bne.s .slow
    tst.b obj18_y_offset(a0)
    bne.s .slow
    moveq #0,d3
    move.b width_pixels(a0),d3
    move.w x_pos(a0),d2
    sub.w d3,d2
    move.w d3,d1
    add.w d1,d1
    move.w (MainCharacter+x_pos).w,d0
    sub.w d2,d0
    cmp.w d1,d0
    bls.s .slow
    move.w (Sidekick+x_pos).w,d0
    sub.w d2,d0
    cmp.w d1,d0
    bls.s .slow
    move.b subtype(a0),d0
    beq.s .pos
    cmpi.b #2,d0
    beq.s .osc
    cmpi.b #3,d0
    bne.s .slow
    tst.w obj18_delay(a0)
    bne.s .slow
    bra.s .pos
.osc:
    move.b angle(a0),d1
    subi.b #$40,d1
    ext.w d1
    add.w obj18_y_origin(a0),d1
    move.w d1,obj18_y_actual(a0)
    move.b (Oscillating_Data+$18).w,angle(a0)
.pos:
    move.w obj18_y_actual(a0),y_pos(a0)
    addi.w #32,d3
    moveq #64,d2
    jmp (Hill2Bounds).l
.slow:
    jmp (HTZCavePlatform).l

; Only a stationary invisible wall with no rider or pusher can return
; on an empty X interval. Include both endpoints as in SolidObject_cont.
SkyWall:
    cmpi.b #2,routine(a0)
    bne.s .init
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.s .full
    moveq #0,d1
    move.b width_pixels(a0),d1
    addi.w #11,d1
    move.w x_pos(a0),d2
    sub.w d1,d2
    add.w d1,d1
    move.w (MainCharacter+x_pos).w,d0
    sub.w d2,d0
    cmp.w d1,d0
    bls.s .full
    move.w (Sidekick+x_pos).w,d0
    sub.w d2,d0
    cmp.w d1,d0
    bls.s .full
    rts
.full:
    jmp (HTZInvisibleWall).l
.init:
    jmp (Obj74).l
; Same logic and native animation as Obj95 for orbiting fireballs.
; A pre-scaled pair of sine words replaces the per-sprite call and
; two shifts. Launch, parent deletion and all free flight stay native.
SkySol:
    cmpi.b #6,routine(a0)
    beq.s .orbit
    jmp (Obj95).l
.orbit:
    lea (Ani_obj95_b).l,a1
    jsr (AnimateSprite).l
    movea.l objoff_3C(a0),a1
    cmpi.b #ObjID_Sol,id(a1)
    bne.s .native
    cmpi.b #2,mapping_frame(a1)
    bne.s .move
    cmpi.b #$40,angle(a0)
    beq.s .native
.move:
    moveq #0,d0
    move.b angle(a0),d0
    add.w d0,d0
    add.w d0,d0
    lea SkyOrbit(pc,d0.w),a2
    move.w (a2)+,d0
    add.w x_pos(a1),d0
    move.w d0,x_pos(a0)
    move.w (a2),d0
    add.w y_pos(a1),d0
    move.w d0,y_pos(a0)
    move.b objoff_36(a1),d0
    add.b d0,angle(a0)
    moveq #64,d2
    moveq #40,d3
    jmp (Hill2Bounds).l
.native:
    jmp (Obj95_FireballUpdate+10).l
SkyOrbit:
    BINCLUDE "coop20s/htz_vs_clouds.bin",$16000,$400
    if *>$107000
        error "HTZ VS object table out of bounds"
    endif

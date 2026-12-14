; Wing Fortress P1 and Sky Chase Act 2 P2, NTSC split-screen.
; Inline the existing MCZ / OOZ / stock selectors so the new check
; replaces a pair of long jumps on the other stages. Keep stock
; continuations (including the two-player check) for every other ID.
    if OilRun<>$3E73A0
        error "Unexpected Oil Ocean dispatcher"
    endif
WingOil equ OilRun-16*26
WingPos := $3E5C00
WingRoute macro site,slot,compareTo,match,miss,chosen,previous
    !org site
    if slot=14
    jsr (WingPos).l
    else
    jmp (WingPos).l
    endif
    !org WingPos
WingBranch := WingPos+46
    if (slot=5)|(slot=6)
WingBranch := WingBranch+10
    endif
    if slot=7
WingBranch := WingBranch+6
    endif
    cmpi.b #mystic_cave_zone,(Current_Zone).w
    beq.s WingBranch
    cmpi.b #oil_ocean_zone,(Current_Zone).w
    beq.s WingBranch+6
    cmpi.w #wing_fortress_zone_act_1,(Current_ZoneAndAct).w
    ; The split MTZ acts ($400/$401/$500) share these bounded 2P
    ; services with the flight. Each service retains its 1P fallback.
    bhi.s *+10
    cmpi.w #metropolis_zone_act_1,(Current_ZoneAndAct).w
    bhs.s WingBranch+12
    if slot=7
    cmpi.w #compareTo,(Current_ZoneAndAct).w
    else
    cmpi.b #compareTo,(Current_Zone).w
    endif
    if slot=14
    bne.s WingBranch+18
    jmp (match).l
    jmp (MCZCommit+8).l
    else
    beq.s WingBranch+18
    if (slot=5)|(slot=6)
    moveq #0,d4
    move.w #$90,d3
    move.w #$188+(slot-5)*224,d2
    endif
    if slot=7
    movem.l d7/a5-a6,-(sp)
    move.w (a3),d0
    endif
    jmp (miss).l
    if *<>WingBranch
        error "Unexpected default route size"
    endif
    jmp (previous).l
    endif
    jmp (WingOil+slot*26+8).l
    jmp (chosen).l
    if slot=14
    jmp (miss).l
    else
    jmp (match).l
    endif
WingPos := *
    endm
    WingRoute Draw_FG,2,casino_night_zone,CNZForegroundP1+8,ARZFGP1_19L,CNZForegroundP1+8,MCZFGP1
    WingRoute Draw_FG_P2,3,casino_night_zone,CNZForegroundP2+8,ARZFGP2_19L,CNZForegroundP2+8,MCZFGP2
    WingRoute $46980,4,hill_top_zone,HTZTouchDispatch+8,CoopFPS_TouchFull,OilTouch,HTZTouchDispatch+8
    WingRoute $47DA0,5,hill_top_zone,HTZHUDTopNumbers+10,$47DA8,HTZHUDTopNumbers+10,HTZHUDTopNumbers+10
    WingRoute $47F0E,6,hill_top_zone,HTZHUDBottomNumbers+10,$47F16,HTZHUDBottomNumbers+10,HTZHUDBottomNumbers+10
    WingRoute $3D7840,7,$D00,CPZ1RingSAT+10,$3D7846,CPZ1RingSAT+10,CPZ1RingSAT+10
    WingRoute CoopSelectMainLoop.stock,8,hill_top_zone,HTZEnterLevel+8,CNZEnterLevel,MetroEntry,MCZEnter
    WingRoute Level_MainLoop,9,hill_top_zone,HTZStartTick+8,CNZStartTick,MCZStart,MCZStart
    WingRoute SatFinish17M,11,hill_top_zone,HTZFinishBottom+8,CNZFinishBottom,HTZFinishBottom+8,HTZFinishBottom+8
    WingRoute $868,14,hill_top_zone,HTZCommitTop+8,CNZCommitTop,OilCommit,MCZCommit+8
    if WingPos>$3E6000
        error "Wing dispatch overflow"
    endif

; The flight supplies its own lower sky. Build the final lines once.
; Leave the intro on the original scroller. No new cache RAM.
    !org SwScrl_WFZ+6
    jmp (WingScroll).l
    !org $3FE800
WingScroll:
    cmpi.b #1,(SCZ2FlightActive16YQ).w
    bne.s .intro
    tst.b (Level_started_flag).w
    beq.s .intro
    cmpi.b #GameModeID_Level,(Game_Mode).w
    beq.s .fly
.intro:
    jmp (SCZ2Scroll16YQ).l
.fly:
    move.w (Camera_Y_pos).w,d4
    asr.w #2,d4
    move.w d4,(Camera_BG_Y_pos).w
    move.w d4,(Vscroll_Factor_BG).w
    andi.l #$FFFEFFFE,(Vscroll_Factor).w
    move.w (Camera_X_pos).w,d4
    lsr.w #3,d4
    move.w d4,(Camera_BG_X_pos).w
    neg.w d4
    move.w (Camera_X_pos).w,d0
    neg.w d0
    swap d0
    move.w d4,d0
    lea (Horiz_Scroll_Buf).w,a1
    ; Native bottom owns rows 108..223. Neither half writes the other.
    cmp.l (a1),d0
    beq.w .bottom
    rept 108
    move.l d0,(a1)+
    endm
.bottom:
    move.w (Camera_Y_pos_P2).w,d4
    subi.w #screen_height,d4
    andi.w #$FFFE,d4
    move.w d4,(Vscroll_Factor_P2_FG).w
    move.w (SCZ2CloudY16YX).w,d4
    move.w d4,(Camera_BG_Y_pos_P2).w
    subi.w #screen_height,d4
    andi.w #$FFFE,d4
    move.w d4,(Vscroll_Factor_P2_BG).w
    move.w (SCZ2Cloud16YQ).w,d4
    lsr.w #1,d4
    move.w d4,(Camera_BG_X_pos_P2).w
    neg.w d4
    move.w #-$3000,d0
    swap d0
    move.w d4,d0
    lea (Horiz_Scroll_Buf+108*4).w,a1
    cmp.l (a1),d0
    beq.w .ready
    rept 116
    move.l d0,(a1)+
    endm
.ready:
    lea (Horiz_Scroll_Buf+224*4).w,a1
    moveq #-1,d1
    clr.w (Scroll_flags_BG).w
    clr.w (Scroll_flags_BG_P2).w
    rts
    if *>$3FF000
        error "Wing scroll overflow"
    endif

; The original scans 21 entries even for an unmapped sprite. Fold
; bits 2..7 and 6..11 of the untagged source address into six bits.
; Compare the full address before accepting the interlaced mapping.
    !org WFZ2P_SelectMap16XU
    jmp (WingMap).l
    !org $3ECB00
WingMap:
    movem.l d0-d1/a3,-(sp)
    move.l a1,d0
    andi.l #$FFFFFF,d0
    movea.l d0,a1
    move.w d0,d1
    lsr.w #4,d1
    eor.w d1,d0
    andi.w #$FC,d0
    add.w d0,d0
    lea WingMappings(pc,d0.w),a3
    cmpa.l (a3)+,a1
    bne.s .done
    movea.l (a3),a1
.done:
    movem.l (sp)+,d0-d1/a3
    rts
WingMappings:
    dc.l 0,0
    dc.l 0,0
    dc.l 0,0
    dc.l 0,0
    dc.l ObjB7_MapUnc_3B8E4,WFZ2P_objB7
    dc.l 0,0
    dc.l ObjC1_MapUnc_3C280,WFZ2P_objC1
    dc.l ObjBE_MapUnc_3BE46,WFZ2P_objBE
    dc.l 0,0
    dc.l ObjB4_MapUnc_3B3BE,WFZ2P_objB4
    dc.l 0,0
    dc.l Obj27_MapUnc_21120,WFZ2P_obj27
    dc.l 0,0
    dc.l ObjBD_MapUnc_3BD3E,WFZ2P_objBD
    dc.l 0,0
    dc.l ObjC2_MapUnc_3C3C2,WFZ2P_objC2
    dc.l 0,0
    dc.l 0,0
    dc.l 0,0
    dc.l 0,0
    dc.l 0,0
    dc.l ObjC0_MapUnc_3C098,WFZ2P_objC0
    dc.l 0,0
    dc.l ObjB8_Obj98_MapUnc_3BA46,WFZ2P_objB8
    dc.l 0,0
    dc.l 0,0
    dc.l Obj19_MapUnc_2222A,WFZ2P_obj19
    dc.l 0,0
    dc.l ObjBF_MapUnc_3BEE0,WFZ2P_objBF
    dc.l ObjB6_MapUnc_3B856,WFZ2P_objB6
    dc.l ObjBC_MapUnc_3BC08,WFZ2P_objBC
    dc.l ObjB9_MapUnc_3BB18,WFZ2P_objB9
    dc.l 0,0
    dc.l 0,0
    dc.l 0,0
    dc.l 0,0
    dc.l 0,0
    dc.l 0,0
    dc.l 0,0
    dc.l ObjB2_MapUnc_3AFF2,WFZ2P_objB2_a
    dc.l ObjAC_MapUnc_393CC,WFZ2P_objAC
    dc.l 0,0
    dc.l 0,0
    dc.l 0,0
    dc.l ObjB5_MapUnc_3B548,WFZ2P_objB5
    dc.l 0,0
    dc.l 0,0
    dc.l 0,0
    dc.l 0,0
    dc.l 0,0
    dc.l 0,0
    dc.l 0,0
    dc.l ObjAD_Obj98_MapUnc_395B4,WFZ2P_objAE
    dc.l 0,0
    dc.l ObjBA_MapUnc_3BB70,WFZ2P_objBA
    dc.l 0,0
    dc.l 0,0
    dc.l Obj80_MapUnc_29DD0,WFZ2P_obj80_b
    dc.l 0,0
    dc.l ObjB3_MapUnc_3B32C,WFZ2P_objB3
    dc.l 0,0
    dc.l 0,0
    dc.l 0,0
    dc.l 0,0
    if *>$3ED000
        error "Wing mapping overflow"
    endif

; The shared builder is also used by Metropolis. Keep its entire
; body intact. Select our own prologue at the existing WFZ check.
    !org BuildSprites_2P
    jmp (WingSpriteGate).l
    !org $275200
WingSpriteGate:
    tst.w (Two_player_mode).w
    beq.s .single
    cmpi.b #wing_fortress_zone,(Current_Zone).w
    beq.w .flight
    jmp (BuildSprites_2P+6).l
.single:
    cmpi.w #1,(Two_player_mode).w
    jmp (BuildSprites_2P+6).l
.flight:
    cmpi.w #wing_fortress_zone_act_1,(Current_ZoneAndAct).w
    bne.s .native
    cmpi.b #1,(SCZ2FlightActive16YQ).w
    bne.s .native
    tst.b (Level_started_flag).w
    beq.s .native
    cmpi.b #GameModeID_Level,(Game_Mode).w
    beq.s .head
.native:
    jmp (MTZ16WU_BuildSprites_2P).l
.head:
    jsr (ARZSignTopBack19N).l
    moveq #0,d4
    move.l #$01D80F01,(a2)+
    move.l #1,(a2)+
    move.l #$01D80F02,(a2)+
    move.l #0,(a2)+
    tst.b (Level_started_flag).w
    beq.w WingTop
    jsr ($47D5A).l
    jsr ($1AAA4).l
    bra.w WingTop

WingFinishTop:
    jsr ($31513A).l
    bhs.s .link
    move.l #0,(a2)
    bra.s .bottom
.link:
    move.b #0,-5(a2)
.bottom:
    jsr (WingSchedule).l
    jsr (SatBottomBackMTZ17M+8).l
    moveq #0,d5
    moveq #0,d4
    tst.b (Level_started_flag).w
    beq.w WingBottom
    jsr ($47EDC).l
    jsr ($1AABA).l
    bra.w WingBottom

WingList macro lower,cam,loopstart,legacy,finish
    lea (Object_Display_Lists).w,a4
    moveq #7,d7
.level:
    move.w (a4),d6
    beq.w .advance
    move.w a4,-(sp)
    addq.w #2,a4
.again:
    movea.w (a4)+,a0
    moveq #0,d4
    move.b render_flags(a0),d4
    if lower
    cmpa.w #MainCharacter,a0
    beq.w .skip
    move.b d4,d0
    andi.b #$C,d0
    beq.s .original
    cmpi.b #$B2,(a0)
    beq.s .world
    cmpi.b #$AC,(a0)
    bne.w .skip
    cmpi.b #$FD,subtype(a0)
    bne.w .skip
.world:
    cmpa.w #Dynamic_Object_RAM,a0
    blo.s .original
    else
    cmpi.b #$AC,(a0)
    bne.s .show
    cmpi.b #$FD,subtype(a0)
    beq.w .skip
.show:
    cmpa.w #Dynamic_Object_RAM,a0
    bhs.s .dynamic
    cmpa.w #MainCharacter,a0
    beq.s .dynamic
    cmpi.b #$35,(a0)
    bne.s .original
.stars:
    andi.b #$7F,d4
    cmpi.b #$44,d4
    bne.s .original
    cmpi.b #2,mainspr_childsprites(a0)
    bne.s .original
    tst.b $B(a0)
    bne.s .original
    cmpi.l #Obj35_MapUnc_1DCBC,mappings(a0)
    bne.s .original
    bsr.w WingStars
    bra.w .skip
.dynamic:
    tst.b (a0)
    beq.w .skip
    bclr #7,d4
    move.b d4,render_flags(a0)
    move.b d4,d0
    andi.b #$C,d0
    beq.s .original
    endif
    btst #6,d4
    beq.s .single
    if lower=0
    cmpi.b #$35,(a0)
    beq.s .stars
    endif
.original:
    jmp (legacy).l
.single:
    move.w x_pos(a0),d3
    sub.w (cam).w,d3
    moveq #0,d0
    move.b width_pixels(a0),d0
    move.w d3,d1
    add.w d0,d1
    add.w d0,d0
    addi.w #320,d0
    cmp.w d0,d1
    bhs.w .skip
    addi.w #128,d3
    move.w y_pos(a0),d2
    sub.w (cam+4).w,d2
    btst #4,d4
    bne.s .tall
    addi.w #32,d2
    andi.w #$7FF,d2
    cmpi.w #288,d2
    bhs.w .skip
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
    bhs.w .skip
    sub.w d0,d2
    addi.w #256+lower*224,d2
.map:
    cmpi.b #$88,(a0)
    bhi.w .lookup
    cmpi.b #$19,(a0)
    beq.w .lookup
    cmpi.b #$27,(a0)
    beq.w .lookup
    cmpi.b #$2E,(a0)
    beq.w .lookup
    cmpi.b #$37,(a0)
    beq.w .lookup
    if lower=0
    cmpi.b #$26,(a0)
    beq.s .monitor
    cmpi.b #$10,(a0)
    bhi.w .original
    movea.l mappings(a0),a1
    cmpa.l #MapUnc_Sonic,a1
    beq.s .hero
    jsr (WingMap).l
.hero:
    moveq #0,d1
    btst #5,d4
    bne.w .draw
    move.b mapping_frame(a0),d1
    jsr ($314D48).l
    bra.w .count
.monitor:
    movea.l mappings(a0),a1
    cmpa.l #Obj26_MapUnc_12D36,a1
    beq.s .boxMap
    jsr (WingMap).l
.boxMap:
    moveq #0,d1
    btst #5,d4
    bne.w .draw
    move.b mapping_frame(a0),d1
    cmpi.b #3,d1
    bne.w .normal
    cmpi.b #1,subtype(a0)
    beq.s .box
    cmpi.b #2,subtype(a0)
    bne.w .normal
.box:
    moveq #2,d1
    bra.w .normal
    else
    bra.w .original
    endif
.lookup:
    cmpi.l #ObjB8_Obj98_MapUnc_3BA46,mappings(a0)
    bne.s .hash
    lea (WFZ2P_objB8).l,a1
    bra.s .offset
.hash:
    move.l mappings(a0),d0
    andi.l #$FFFFFF,d0
    movea.l d0,a1
    move.w d0,d1
    lsr.w #4,d1
    eor.w d1,d0
    andi.w #$FC,d0
    add.w d0,d0
    lea (WingMappings).l,a3
    lea (a3,d0.w),a3
    cmpa.l (a3)+,a1
    bne.s .offset
    movea.l (a3),a1
.offset:
    moveq #0,d1
    btst #5,d4
    bne.w .draw
    move.b mapping_frame(a0),d1
.normal:
    add.w d1,d1
    adda.w (a1,d1.w),a1
.count:
    move.w (a1)+,d1
    subq.w #1,d1
    bmi.s .mark
.draw:
    cmpa.l #WFZ2P_MapStart16XU,a1
    blo.s .other
    cmpa.l #WFZ2P_MapEnd16XU,a1
    bhs.s .other
    move.w art_tile(a0),d0
    andi.w #$F800,d0
    movea.w d0,a3
    move.w d4,d0
    andi.w #3,d0
    bne.s .flip
    jsr (CPZ1DrawSpriteNoFlip).l
    bra.s .mark
.flip:
    jsr (MTZ16WU_DrawSprite_2P+6).l
    bra.s .mark
.other:
    jsr (MTZ16WU_DrawSprite_2P).l
.mark:
    bset #7,render_flags(a0)
.skip:
    subq.w #2,d6
    bne.w .again
    movea.w (sp)+,a4
    if lower
    tst.b (Teleport_flag).w
    bne.s .advance
    clr.w (a4)
    endif
.advance:
    lea object_display_list_size(a4),a4
    dbf d7,.level
    jmp (finish).l
    endm

WingTop:
    WingList 0,Camera_X_pos,MTZ16WU_BuildSprites_P1_LevelLoop,$2642EA,WingFinishTop
WingBottom:
    WingList 1,Camera_X_pos_P2,MTZ16WU_BuildSprites_P2_LevelLoop,$2644D4,$264628


; Obj35 uses four layers of two orbiting children. Keep all of them,
; including empty frames, the original wrapping and the 80-piece cap.
WingStars:
    move.b #$44,render_flags(a0)
    move.w x_pos(a0),d3
    sub.w (Camera_X_pos).w,d3
    moveq #0,d0
    move.b mainspr_width(a0),d0
    add.w d0,d3
    add.w d0,d0
    addi.w #320,d0
    cmp.w d0,d3
    bhs.w .done
    move.w y_pos(a0),d2
    sub.w (Camera_Y_pos).w,d2
    addi.w #32,d2
    andi.w #$7FF,d2
    cmpi.w #288,d2
    bhs.w .done
    bset #7,render_flags(a0)
    movea.w art_tile(a0),a3
    lea (Obj35_MapUnc_1DCBC).l,a5
    lea $10(a0),a6
    rept 2
    move.w (a6)+,d3
    sub.w (Camera_X_pos).w,d3
    addi.w #128,d3
    move.w (a6)+,d2
    sub.w (Camera_Y_pos).w,d2
    addi.w #$400,d2
    andi.w #$7FF,d2
    subi.w #$300,d2
    addq.w #1,a6
    moveq #0,d1
    move.b (a6)+,d1
    add.w d1,d1
    movea.l a5,a1
    adda.w (a1,d1.w),a1
    move.w (a1)+,d1
    subq.w #1,d1
    bmi.s *+8
    jsr (CPZ1DrawSpriteNoFlip).l
    endm
.done:
    rts
    if *>$276000
        error "Wing sprite code overflow"
    endif

; Same live object traversal as EHZ / MCZ. Only change dispatch for
; the split flight, with the private lower camera already established.
    !org CPZ1ObjectDispatch.stock
    jmp (WingRun).l
    !org $2DEB00
WingRun:
    ; Only reached from the 2P object loop. d1 is scratch here.
    move.b (Current_Zone).w,d1
    cmpi.b #mystic_cave_zone,d1
    beq.s .mcz
    cmpi.b #oil_ocean_zone,d1
    beq.s .oil
    cmpi.b #wing_fortress_zone,d1
    bne.s .normal
    tst.b (Current_Act).w
    bne.s .normal
    cmpi.b #1,(SCZ2FlightActive16YQ).w
    bne.s .normal
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .normal
    cmpi.w #SCZ2CamX16YQ,(Camera_X_pos_P2).w
    beq.s .init
.normal:
    jmp (MetroChoose).l
.mcz:
    jmp (MCZRun).l
.oil:
    jmp (OilRun).l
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
    movea.l WingIndex-4(pc,d0.w),a1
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
WingIndex:
    dc.l Obj01,Obj02,Obj03,Obj04,Obj05,Obj06,Obj07,Obj08 ; $01
    dc.l Obj09,Obj0A,Obj0B,Obj0C,Obj0D,Obj0E,Obj0F,Obj10 ; $09
    dc.l Obj11,Obj12,Obj13,Obj14,Obj15,Obj16,Obj17,Obj18 ; $11
    dc.l Oil19,Obj1A,Obj1B,Obj1C,Obj1D,Obj1E,Obj1F,Obj20 ; $19
    dc.l Obj21,Obj22,Obj23,Obj24,Obj25,MCZMonitor,Obj27,Obj28 ; $21
    dc.l Obj29,Obj2A,Obj2B,Obj2C,Obj2D,Obj2E,Obj2F,Obj30 ; $29
    dc.l Obj31,Obj32,Obj33,Obj34,Obj35,Obj36,Obj37,Obj38 ; $31
    dc.l Obj39,Obj3A,Obj3B,Obj3C,Obj3D,Obj3E,Obj3F,Obj40 ; $39
    dc.l Obj41,Obj42,Obj43,Obj44,Obj45,Obj46,Obj47,Obj48 ; $41
    dc.l Obj49,Obj4A,Obj4B,ObjNull,ObjNull,ObjNull,ObjNull,Obj50 ; $49
    dc.l Obj51,Obj52,Obj53,Obj54,Obj55,Obj56,Obj57,Obj58 ; $51
    dc.l Obj59,Obj5A,Obj5B,Obj5C,Obj5D,Obj5E,Obj5F,Obj60 ; $59
    dc.l Obj61,ObjNull,Obj63,Obj64,$3C5C84,Obj66,Obj67,$3D608A ; $61
    dc.l $3C5CAC,Obj6A,Obj6B,Obj6C,Obj6D,Obj6E,Obj6F,Obj70 ; $69
    dc.l Obj71,Obj72,Obj73,$3C5CC0,Obj75,Obj76,Obj77,Obj78 ; $71
    dc.l Obj79,Obj7A,Obj7B,Obj7C,Obj7D,Obj7E,Obj7F,Obj80 ; $79
    dc.l Obj81,Obj82,Obj83,Obj84,Obj85,Obj86,Obj87,Obj88 ; $81
    dc.l Obj89,Obj8A,Wing8B,$3D7940,Obj8D,Obj8D,Obj8F,Obj90 ; $89
    dc.l $3D79F0,$3D7AA0,Obj93,Obj94,Obj95,Obj94,Obj97,Wing98 ; $91
    dc.l Obj99,Obj9A,Obj9B,Obj9C,$3D7B50,Obj9E,Obj9F,ObjA0 ; $99
    dc.l ObjA1,ObjA2,$3D7C00,$3D6008,$3D7CB0,$3D7D60,ObjA7,ObjA8 ; $A1
    dc.l ObjA9,ObjAA,ObjAB,ObjAC,WingAD,ObjAE,ObjAF,ObjB0 ; $A9
    dc.l ObjB1,ObjB2,ObjB3,WingB4,ObjB5,ObjB6,ObjB7,WingB8 ; $B1
    dc.l ObjB9,ObjBA,ObjBB,ObjBC,WingBD,WingBE,ObjBF,ObjC0 ; $B9
    dc.l ObjC1,ObjC2,ObjC3,ObjC3,ObjC5,ObjC6,ObjC7,ObjC8 ; $C1
    dc.l ObjC9,ObjCA,ObjCB,ObjCC,ObjCD,ObjCE,ObjCF,ObjNull ; $C9
    dc.l ObjNull,ObjD2,ObjD3,ObjD4,ObjD5,ObjD6,ObjD7,ObjD8 ; $D1
    dc.l ObjD9,ObjDA,ObjDB,ObjDC ; $D9

; These level objects keep their normal draw bounds, including the
; 32-pixel margin. The private flight camera is at $3000. For small
; scenery on the fortress side, only the first camera is in reach.
WingDraw:
    tst.b render_flags(a0)
    bmi.s .queue
    tst.b (MCZNoCull).w
    bne.s .queue
    btst #render_flags.explicit_height,render_flags(a0)
    bne.s .full
    move.w x_pos(a0),d0
    cmpi.w #$2E00,d0
    bhs.s .full
    sub.w (Camera_X_pos).w,d0
    moveq #0,d1
    move.b width_pixels(a0),d1
    addi.w #32,d1
    add.w d1,d0
    add.w d1,d1
    addi.w #320,d1
    cmp.w d1,d0
    bhs.s .done
.checkY:
    move.w y_pos(a0),d0
    sub.w (Camera_Y_pos).w,d0
    addi.w #64,d0
    andi.w #$7FF,d0
    cmpi.w #352,d0
    bhs.s .done
.queue:
    jmp (Coop20S_3D8400_normal).l
.done:
    rts
.full:
    jmp (MCZDraw).l

; Belt platforms travel an integral pixel in Y. Keep movement, lifetime,
; animation, children and riders. Only bypass a definite horizontal miss.
WingBD:
    cmpi.w #$0404,routine(a0)
    bne.w .other
    subq.w #1,objoff_2A(a0)
    bmi.w .turn
    move.b y_vel(a0),d0
    ext.w d0
    add.w d0,y_pos(a0)
    ; Use the same horizontal distance for collision and clipping.
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.s .near
    move.w x_pos(a0),d4
    move.w d4,d1
    subi.w #35,d1
    move.w (MainCharacter+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #70,d0
    bls.s .near
    move.w (Sidekick+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #70,d0
    bls.s .near
    ; SubObjData sets 24px half width and default height.
    cmpi.w #$2E00,d4
    bhs.w WingDraw
    tst.b (MCZNoCull).w
    bne.w WingDraw.queue
    tst.b render_flags(a0)
    bmi.w WingDraw.queue
    sub.w (Camera_X_pos).w,d4
    addi.w #56,d4
    cmpi.w #432,d4
    blo.w WingDraw.checkY
    rts
.near:
    moveq #35,d1
    moveq #4,d2
    moveq #5,d3
    move.w x_pos(a0),d4
    jsr (PlatformObject).l
    bra.w WingDraw
.turn:
    addq.b #2,routine_secondary(a0)
    move.b #1,anim(a0)
    bra.w WingDraw
.other:
    cmpi.b #2,routine(a0)
    bne.s .child
    jmp (loc_3BC3C).l
.child:
    cmpi.b #4,routine(a0)
    bne.s .stock
    move.b routine_secondary(a0),d0
    cmpi.b #2,d0
    beq.s .anim
    cmpi.b #6,d0
    bne.s .stock
.anim:
    lea (Ani_objBD).l,a1
    jsr (AnimateSprite).l
    bra.w WingDraw
.stock:
    jmp (ObjBD).l

Wing8B:
    tst.b routine(a0)
    beq.s .stock
    jmp (Obj8B_Main).l
.stock:
    jmp (Obj8B).l
WingAD:
    tst.b routine(a0)
    beq.s .stock
    MCZBounds 27,.near
    bra.w WingDraw
.near:
    jmp (ObjAD_Main).l
.stock:
    jmp (ObjAD).l

WingB4:
    tst.b routine(a0)
    beq.w .stock
    ; Exact three-frame rotor sequence, two ticks per frame.
    ; Unexpected states still go through the full animation engine.
    tst.w anim(a0)
    bne.s .stock
    subq.b #1,anim_frame_duration(a0)
    bpl.s .sound
    move.b #1,anim_frame_duration(a0)
    moveq #0,d0
    move.b anim_frame(a0),d0
    cmpi.b #3,d0
    blo.s .frame
    moveq #0,d0
.frame:
    move.b d0,mapping_frame(a0)
    addq.b #1,d0
    move.b d0,anim_frame(a0)
    move.b status(a0),d0
    andi.b #3,d0
    andi.b #$FC,render_flags(a0)
    or.b d0,render_flags(a0)
.sound:
    move.b (Vint_runcount+3).w,d0
    andi.b #$1F,d0
    bne.w WingDraw
    moveq #signextendB(SndID_Helicopter),d0
    jsr (PlaySoundLocal).l
    bra.w WingDraw
.stock:
    jmp (ObjB4).l

Wing98:
    tst.b routine(a0)
    beq.s .stock
    tst.b render_flags(a0)
    bpl.s .delete
    movea.l objoff_2A(a0),a1
    jsr (a1)
    bra.w WingDraw
.delete:
    jmp (DeleteObject).l
.stock:
    jmp (Obj98).l

WingB8:
    cmpi.b #2,routine(a0)
    bne.w .other
    tst.b render_flags(a0)
    bpl.w WingDraw
    jmp (loc_3B980).l
.other:
    cmpi.b #4,routine(a0)
    bne.s .stock
    jsr (Obj_GetOrientationToPlayer).l
    moveq #0,d6
    addi.w #32,d2
    cmpi.w #64,d2
    blo.s .aim
    move.w d0,d6
    lsr.w #1,d6
    addq.w #1,d6
.aim:
    move.b d6,mapping_frame(a0)
    subq.w #1,objoff_2A(a0)
    bne.w WingDraw
    move.w #$60,objoff_2A(a0)
    jsr (loc_3B9D8).l
    bra.w WingDraw
.stock:
    jmp (ObjB8).l

WingBE:
    cmpi.b #2,routine(a0)
    bne.s .stock
    move.b (Vint_runcount+3).w,d0
    andi.b #$F0,d0
    cmp.b subtype(a0),d0
    bne.w WingDraw
    addq.b #2,routine(a0)
    clr.b anim(a0)
    move.w #$A0,objoff_2A(a0)
    bra.w WingDraw
.stock:
    jmp (ObjBE).l
    if *>$2E0000
        error "Wing object overflow"
    endif
; Both players keep one update per game tick. When P1 is ready near
; the end of active display, VInt may upload P1 while we finish P2.
; Reuse CNZ's paired buffer protocol with the actual Tornado state
; instead of testing for a running player in slot 2.
    !org $279800
WingSchedule:
    cmpi.w #wing_fortress_zone_act_1,(Current_ZoneAndAct).w
    bne.s .native
    cmpi.b #1,(SCZ2FlightActive16YQ).w
    bne.s .native
    tst.b (SCZ2EndState16YX).w
    bne.s .native
    tst.b (Level_started_flag).w
    beq.s .native
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .native
    bsr.s WingTryArm
.native:
    rts
WingTryArm:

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
    btst #button_start,(Ctrl_1_Press).w
    bne.w .done
    btst #button_start,(Ctrl_2_Press).w
    bne.w .done
    tst.w (Plc_PatternsLeft).w
    bne.w .done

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
        error "Flight scheduler overflow"
    endif

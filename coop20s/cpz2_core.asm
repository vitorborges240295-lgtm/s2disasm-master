; CPZ2 uses the stock VInt and water HInt. The dedicated loop keeps CPZ2
; camera dispatch out of every other act's frame path.
    !org $3F6900
CPZ2LevelLoop:
    jsr (PauseGame).l
    move.b #VintID_Level,(Vint_routine).w
    jsr (WaitForVint).l
CPZ2LogicStart:
    addq.w #1,(Level_frame_counter).w
    jsr (MoveSonicInDemo).l
    jsr (WaterEffects).l
CPZ2ObjectsStart:
    jsr (RunObjects).l
CPZ2ObjectsEnd:
    tst.w (Level_Inactive_flag).w
    bne.s CPZ2Restart
CPZ2ScrollStart:
    jsr (CPZ2DeformCamera).l
CPZ2ScrollEnd:
    jsr (UpdateWaterSurface).l
    jsr (RingsManager).l
    jsr (AniArt_Load).l
    jsr (PalCycle_Load).l
    jsr (RunPLC_RAM).l
    jsr (OscillateNumDo).l
    jsr (ChangeRingFrame).l
    jsr (CheckLoadSignpostArt).l
CPZ2SpritesStart:
    jsr (BuildSprites).l
CPZ2SpritesEnd:
    jsr (ObjectsManager).l
    jmp (CPZ2UpdateComplete).l
CPZ2Restart:
    jmp (Level).l

    !org $3F69F0
CPZ2UpdateComplete:
    cmpi.b #GameModeID_Level,(Game_Mode).w
    beq.w CPZ2LevelLoop
    rts

    !org $3F6A00
CPZ2DeformCamera:
    ; Keep exceptional states on the native dispatcher. The dedicated path
    ; reproduces both viewport updates, including the raised boss framing.
    tst.b (Deform_lock).w
    bne.w .stock
    tst.b ($FFFFFF60).w
    bne.w .stock
    tst.w (Player_mode).w
    bne.w .stock
    tst.w (Debug_placement_mode).w
    bne.w .stock
    tst.b (Scroll_lock).w
    bne.w .stock
    tst.b (Scroll_lock_P2).w
    bne.w .stock
    moveq #0,d0
    move.l d0,(Scroll_flags).w
    move.l d0,(Scroll_flags_BG2).w
    move.l d0,(Scroll_flags_P2).w
    move.l d0,(Scroll_flags_BG2_P2).w
    move.l d0,(Camera_X_pos_diff).w
    move.l d0,(Camera_X_pos_diff_P2).w
    jsr (CoopCPZ2Walls16JA).l

    lea (MainCharacter).w,a0
    lea (Camera_X_pos).w,a1
    lea (Camera_Boundaries).w,a2
    lea (Scroll_flags).w,a3
    lea (Camera_X_pos_diff).w,a4
    lea (Camera_Delay).w,a5
    lea (Sonic_Pos_Record_Buf).w,a6
    bsr.w CPZ2AllowCameraReturn
    jsr (ScrollHoriz).l
    jsr (CPZ2P_ClampCameraSonic16JB).l
    lea (Horiz_block_crossed_flag).w,a2
    jsr (SetHorizScrollFlags).l
    lea (Camera_Y_pos).w,a1
    lea (Camera_Boundaries).w,a2
    lea (Camera_Y_pos_diff).w,a4
    move.w (Camera_Y_pos_bias).w,d3
    cmpi.b #4,(Dynamic_Resize_Routine).w
    blo.s .p1Natural
    move.w (CPZ2P_BossCamTargetSonic16JQ).w,d0
    jsr (CPZ2P_BossLiftCamera16JQ).l
    bra.s .p1Flags
.p1Natural:
    jsr (ScrollVerti).l
.p1Flags:
    lea (Verti_block_crossed_flag).w,a2
    jsr (SetVertiScrollFlags).l

    lea (Sidekick).w,a0
    lea (Camera_X_pos_P2).w,a1
    lea (Camera_Boundaries_P2).w,a2
    lea (Scroll_flags_P2).w,a3
    lea (Camera_X_pos_diff_P2).w,a4
    lea (Camera_Delay_P2).w,a5
    lea (Tails_Pos_Record_Buf).w,a6
    bsr.s CPZ2AllowCameraReturn
    jsr (ScrollHoriz).l
    lea (Horiz_block_crossed_flag_P2).w,a2
    jsr (SetHorizScrollFlags).l
    lea (Camera_Y_pos_P2).w,a1
    lea (Camera_Boundaries_P2).w,a2
    lea (Camera_Y_pos_diff_P2).w,a4
    move.w (Camera_Y_pos_bias_P2).w,d3
    cmpi.b #4,(Dynamic_Resize_Routine).w
    blo.s .p2Natural
    move.w (CPZ2P_BossCamTargetTails16JQ).w,d0
    jsr (CPZ2P_BossLiftCamera16JQ).l
    bra.s .p2Flags
.p2Natural:
    jsr (ScrollVerti).l
.p2Flags:
    lea (Verti_block_crossed_flag_P2).w,a2
    jsr (SetVertiScrollFlags).l
    jsr (RunDynamicLevelEvents).l
    jsr (CPZ2P_ClosePostBossCameras16JI).l
    move.w (Camera_Y_pos).w,(Vscroll_Factor_FG).w
    move.w (Camera_BG_Y_pos).w,(Vscroll_Factor_BG).w
    move.l (Camera_X_pos).w,(Camera_X_pos_copy).w
    move.l (Camera_Y_pos).w,(Camera_Y_pos_copy).w
    jmp (CPZ2CachedScroll).l
.stock:
    clr.b (CPZ2HScrollValid).w
    st.b (CPZ2HScrollDirty).w
    jmp (DeformBgLayer).l

CPZ2AllowCameraReturn:
    cmpi.b #4,(Dynamic_Resize_Routine).w
    bhs.s .done
    cmpi.b #$A,routine(a0)
    bne.s .done
    clr.w Camera_Min_X_pos-Camera_Boundaries(a2)
.done:
    rts

; Most pipe pieces already point at an interlaced mapping. Keep the
; native conversion for all four unconverted mappings.
    !org CoopCPZ2BossMap16JA
    jmp (CPZ2ConvertBossMap).l

    !org $3FD400
CPZ2ConvertBossMap:
    tst.w (Two_player_mode).w
    beq.s .done
    cmpi.w #chemical_plant_zone_act_2,(Current_ZoneAndAct).w
    bne.s .done
    tst.b routine(a0)
    beq.s .done
    move.l mappings(a0),d0
    cmpi.l #Obj5D_MapUnc_2EEA0,d0
    bhi.s .done
    beq.s .partD
    cmpi.l #Obj5D_MapUnc_2EADC,d0
    beq.s .partA
    cmpi.l #Obj5D_MapUnc_2ED8C,d0
    beq.s .partB
    cmpi.l #Obj5D_MapUnc_2EE88,d0
    bne.s .done
    move.l #Obj5D_MapUnc_C16JA,mappings(a0)
    bra.s .converted
.partA:
    move.l #Obj5D_MapUnc_A16JA,mappings(a0)
    bra.s .converted
.partB:
    move.l #Obj5D_MapUnc_B16JA,mappings(a0)
    bra.s .converted
.partD:
    move.l #Obj5D_MapUnc_D16JA,mappings(a0)
.converted:
    andi.w #$E000,art_tile(a0)
.done:
    rts

; The last 32 bytes of the horizontal scroll allocation are spare. The
; active 2P image only reads the first $380 bytes of the buffer.
CPZ2HScrollKeys equ Horiz_Scroll_Buf+$3E0
CPZ2HScrollValid equ CPZ2HScrollKeys+16
CPZ2HScrollChanged equ CPZ2HScrollKeys+17
CPZ2HScrollDirty equ CPZ2HScrollKeys+18
    !org $3FD600
CPZ2CachedScroll:
	clr.b (CPZ2HScrollChanged).w
	; Animate the CPZ line-block ripple every eight frames.
	move.b	(Vint_runcount+3).w,d1
	andi.w	#7,d1
	bne.s	.noRippleTick16GA
	subq.w	#1,(TempArray_LayerDef).w
.noRippleTick16GA:
	; P1 BG1 horizontal parallax = camera delta / 8 (16.16 fixed).
	move.w	(Camera_X_pos_diff).w,d4
	ext.l	d4
	asl.l	#5,d4
	add.l	d4,(Camera_BG_X_pos).w
	; P1 BG2 parallax = camera delta / 2.
	move.w	(Camera_X_pos_diff).w,d4
	ext.l	d4
	asl.l	#7,d4
	add.l	d4,(Camera_BG2_X_pos).w
	; 16IW: P1 2P BG vertical = foreground Y / 8 (prevents
	; CPZ's 512px Plane B from wrapping into city rows at deep Y).
	move.w	(Camera_Y_pos).w,d4
	lsr.w	#3,d4
	move.w	d4,(Camera_BG_Y_pos).w
	move.w	d4,(Camera_BG2_Y_pos).w
	move.w	d4,(Vscroll_Factor_BG).w
	; P1 2P-interlace vertical scroll needs even pixel values.
	andi.l	#$FFFEFFFE,(Vscroll_Factor).w
	; P1 H-scroll values (112 lines).
	lea	(Horiz_Scroll_Buf).w,a1
	move.w	(Camera_X_pos).w,d0
	neg.w	d0
	swap	d0
	move.w	(Camera_BG_Y_pos).w,d1
	; 16GC: one H-scroll longword covers TWO physical scanlines in 2P.
	; Convert background camera Y from pixels to scroll-buffer entries.
	lsr.w	#1,d1
	move.w	#112-1,d2
	move.w	(Camera_BG_X_pos).w,d3
	neg.w	d3
	move.w	(Camera_BG2_X_pos).w,d4
	neg.w	d4
	move.w	(TempArray_LayerDef).w,d5
	andi.w	#$1F,d5
	bsr.w	CPZ2CachedTop

	; P2 uses its own BG1/BG2 scrolling and camera Y position.
	move.w	(Camera_X_pos_diff_P2).w,d4
	ext.l	d4
	asl.l	#5,d4
	add.l	d4,(Camera_BG_X_pos_P2).w
	move.w	(Camera_X_pos_diff_P2).w,d4
	ext.l	d4
	asl.l	#7,d4
	add.l	d4,(Camera_BG2_X_pos_P2).w
	; 16IW: match Sonic's 2P BG vertical parallax on Tails' camera.
	move.w	(Camera_Y_pos_P2).w,d4
	lsr.w	#3,d4
	move.w	d4,(Camera_BG_Y_pos_P2).w
	move.w	d4,(Camera_BG2_Y_pos_P2).w
	move.w	d4,(Vscroll_Factor_P2_BG).w
	subi.w	#screen_height,(Vscroll_Factor_P2_BG).w
	move.w	(Camera_Y_pos_P2).w,(Vscroll_Factor_P2_FG).w
	subi.w	#screen_height,(Vscroll_Factor_P2_FG).w
	andi.l	#$FFFEFFFE,(Vscroll_Factor_P2).w

	; Lower viewport overlaps the upper buffer by 4 rows (HTZ/CNZ 2P
	; convention) to prevent a seam around the H-int separator.
	lea	(Horiz_Scroll_Buf+(112-4)*4).w,a1
	move.w	(Camera_X_pos_P2).w,d0
	neg.w	d0
	swap	d0
	move.w	(Camera_BG_Y_pos_P2).w,d1
	; 16GC: same two-scanline conversion for Tails independently.
	lsr.w	#1,d1
	move.w	#112+4-1,d2
	move.w	(Camera_BG_X_pos_P2).w,d3
	neg.w	d3
	move.w	(Camera_BG2_X_pos_P2).w,d4
	neg.w	d4
	move.w	(TempArray_LayerDef).w,d5
	andi.w	#$1F,d5
	; 16IX: only the P2 horizontal band selection needs the overlap offset.
	bsr.w	CPZ2CachedBottom
	rts


CPZ2CachedTop:
    lea (CPZ2HScrollKeys).w,a2
    bsr.s CPZ2CheckScrollKey
    bne.s .draw
    btst #0,(CPZ2HScrollValid).w
    bne.s .unchanged
.draw:
    st.b (CPZ2HScrollChanged).w
    st.b (CPZ2HScrollDirty).w
    bset #0,(CPZ2HScrollValid).w
    jmp (CPZ2P_FillScroll16GA).l
.unchanged:
    rts
CPZ2CachedBottom:
    lea (CPZ2HScrollKeys+8).w,a2
    bsr.s CPZ2CheckScrollKey
    bne.s .draw
    ; The first four entries overlap the high end of the top viewport.
    tst.b (CPZ2HScrollChanged).w
    bne.s .draw
    btst #1,(CPZ2HScrollValid).w
    bne.s .unchanged
.draw:
    st.b (CPZ2HScrollDirty).w
    bset #1,(CPZ2HScrollValid).w
    jmp (CPZ2P_FillScrollP2_16IX).l
.unchanged:
    rts

; Compare the exact foreground and both parallax words, along with the
; background vertical band origin. Cache the unmodified inputs.
CPZ2CheckScrollKey:
    move.w d0,-(sp)
    swap d0
    cmp.w (a2),d0
    bne.s .changed
    cmp.w 2(a2),d1
    bne.s .changed
    cmp.w 4(a2),d3
    bne.s .changed
    cmp.w 6(a2),d4
    bne.s .changed
    swap d0
    move.w (sp)+,d0
    moveq #0,d6
    rts
.changed:
    move.w d0,(a2)+
    move.w d1,(a2)+
    move.w d3,(a2)+
    move.w d4,(a2)
    swap d0
    move.w (sp)+,d0
    moveq #1,d6
    rts

CPZ2CommitHScroll:
    tst.b (CPZ2HScrollDirty).w
    bne.s .upload
    tst.w ($FFFFE7D8).w
    beq.s .unchanged
.upload:
    clr.b (CPZ2HScrollDirty).w
    jmp ($3424F2).l
.unchanged:
    rts

    !org $3FDA00
CPZ2RunObjects:
    cmpi.b #4,(Dynamic_Resize_Routine).w
    blo.w CPZ2RunCourseObjects
    tst.b (Teleport_flag).w
    bne.w .native
    lea (Object_RAM).w,a0
    move.w #(LevelOnly_Object_RAM_End-Object_RAM)/object_size-1,d7
    moveq #0,d0
.scan:
    move.b (a0),d0
    lea next_object(a0),a0
    dbne d7,.scan
    beq.s .done
    lea -next_object(a0),a0
    cmpi.b #ObjID_TippingFloor,d0
    beq.s .trapdoor
    cmpi.b #ObjID_CPZBoss,d0
    beq.s .bossPiece
.dispatch:
    add.w d0,d0
    add.w d0,d0
    lea (Obj_Index-4).l,a1
    movea.l (a1,d0.w),a1
    jsr (a1)
.advance:
    moveq #0,d0
    lea next_object(a0),a0
    dbf d7,.scan
.done:
    rts
.trapdoor:
    jsr (CPZ2ArenaTrapdoor).l
    bra.s .advance
.bossPiece:
    cmpi.b #$E,routine(a0)
    bne.s .dispatch
    ; Mapping conversion is a no-op for already-converted pipe segments.
    cmpi.l #Obj5D_MapUnc_2EEA0,mappings(a0)
    bls.s .dispatch
    jsr (Obj5D_PipeSegment+6).l
    bra.s .advance
.native:
    jmp (RunObjects).l

CPZ2ArenaTrapdoor:
    move.b routine(a0),d0
    subq.b #2,d0
    beq.s .delay
    subq.b #2,d0
    bne.w .native
    bra.s .tick
.delay:
    move.b (Vint_runcount+3).w,d0
    add.b obj0B_delay(a0),d0
    bne.s .trapState
    addq.b #2,routine(a0)
.tick:
    subq.w #1,obj0B_duration_current(a0)
    bpl.s .animate
    move.w #$7F,obj0B_duration_current(a0)
    tst.b anim(a0)
    beq.s .switch
    move.w obj0B_duration_initial(a0),obj0B_duration_current(a0)
.switch:
    bchg #0,anim(a0)
.animate:
    lea (Ani_obj0B).l,a1
    jsr (AnimateSprite).l
.trapState:
    ; Keep the one stock transition that forces the arena flooring flat.
    tst.b (CPZ2P_BossExitState16JA).w
    beq.s .flat
    cmpi.w #$2A10,x_pos(a0)
    blo.s .flat
    cmpi.w #$2B70,x_pos(a0)
    bhi.s .flat
    clr.b mapping_frame(a0)
    clr.b anim(a0)
.flat:
    tst.b mapping_frame(a0)
    bne.s .opened
    ; Existing riders must always run the native platform code. With no
    ; rider, that code can only change state inside the same X interval.
    moveq #0,d1
    move.b width_pixels(a0),d1
    move.w x_pos(a0),d4
    move.b status(a0),d0
    andi.b #standing_mask,d0
    bne.s .platform
    move.w d1,d2
    add.w d2,d2
    move.w (MainCharacter+x_pos).w,d0
    sub.w d4,d0
    add.w d1,d0
    cmp.w d2,d0
    blo.s .platform
    move.w (Sidekick+x_pos).w,d0
    sub.w d4,d0
    add.w d1,d0
    cmp.w d2,d0
    bhs.s .display
.platform:
    moveq #$11,d3
    jsr (PlatformObject).l
.display:
    jmp (JmpTo3_MarkObjGone).l
.opened:
    jmp (CPZ2TrapdoorOpenNative).l
.native:
    jmp (Obj0B).l

    !org $3FDE00
CPZ2DoRasterUpdates:
    cmpi.w #chemical_plant_zone_act_2,(Current_ZoneAndAct).w
    bne.s CPZ2DoQuietUpdates.native
    tst.w (Two_player_mode).w
    beq.s CPZ2DoQuietUpdates.native
    tst.b (Level_started_flag).w
    beq.s CPZ2DoQuietUpdates.native
CPZ2DoQuietUpdates:
    ; Use native updates for redraws and pending background strips.
    tst.w (Plc_PatternsLeft).w
    bne.s .native
    tst.b (Screen_redraw_flag).w
    bne.s .native
    tst.w (Scroll_flags_BG_copy).w
    bne.s .native
    tst.l (Scroll_flags_BG2_copy).w
    bne.s .native
    move.b (Scroll_flags_copy).w,d0
    or.b (Scroll_flags_copy_P2).w,d0
    beq.s .hud
    jsr (CPZ2StreamForeground).l
.hud:
    jsr (ARZBossHudPLC16VV).l
    tst.w (Demo_Time_left).w
    beq.s .done
    subq.w #1,(Demo_Time_left).w
.done:
    rts
.native:
    jmp (Do_Updates).l

    include "coop20s/cpz2_foreground.asm"

    include "coop20s/cpz2_gate_objects.asm"

    include "coop20s/cpz2_gate_rings.asm"

    !org $3FE300
; Count exactly the original 144 slots without per-slot pointer updates,
; taken branches, or a logic frame's register save inside the loop.
CPZ2CountActiveSlots:
    moveq #0,d0
cpz2FpsSlot := Object_RAM
    rept (LevelOnly_Object_RAM_End-Object_RAM)/object_size
    tst.b (cpz2FpsSlot).w
    sne d2
    sub.b d2,d0
cpz2FpsSlot := cpz2FpsSlot+object_size
    endm
    moveq #-1,d2
    jmp ($314C00).l

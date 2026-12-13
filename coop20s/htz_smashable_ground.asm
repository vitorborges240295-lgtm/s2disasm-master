; HTZ 2P: a marked Obj2F represents the five nested ground layers.
; $40 is private to the grouped 2P layout; $80 retains the native plane rule.
; Bits 0/5 encode the first-to-second Y delta (00=8, 01=9, 20=4, 21=7).
; The native Init masks $1E, so neither flag affects the mapping stage.
; Stage 0,2,4,6,8 uses the stock collision/mapping/score path.
; No permanent allocation in the general pool; only transient fragments.
; Do not change the global 2P object manager.

    !org loc_234A4.restoreDone16IZ
    jmp (HTZGroupBreak).l

    ; Direct normal-act shortcut, separate from B+C+START checkpoint.
    ; Exact P1 LEFT+START in the normal 2P title dispatcher.
    !org ARZTestTitle19L
    jmp (HTZGroupTitle).l
    nop

    ; Obj32 scattered rocks: private hook, leaving the global fragmenter intact.
    !org JmpTo_BreakObjectToPieces
    jmp (HTZLooseRockFragments).l

    !org $3FF400
HTZGroupBreak:
    ; Replay the displaced native instruction for all modes/objects.
    andi.b #~standing_mask,status(a0)
    tst.w (Two_player_mode).w
    beq.w .native
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.w .native
    btst #6,subtype(a0)
    beq.w .native
    ; a1 = original scoring owner. Combo already restored by native code.
    ; Keep current OST address and main object-loop registers unchanged.
    movem.l d7/a3-a6,-(sp)
    move.l a1,-(sp)
    ; Decode the same broken frame and velocity sequence as stock Obj2F.
    moveq #0,d0
    move.b mapping_frame(a0),d0
    move.w d0,d1
    lsl.w #2,d0
    lea (Obj2F_FragmentVelocities).l,a4
    adda.w d0,a4
    addq.w #1,d1
    add.w d1,d1
    movea.l mappings(a0),a3
    adda.w (a3,d1.w),a3
    move.w (a3)+,d7
    subq.w #1,d7
    bmi.s .score
    ; HTZ 2P only: one visual fragment per layer.
    moveq #0,d7
.piece:
    jsr (AllocateObject).l
    bne.s .score
    ; Never allocate a fragment in a camera-owned sector. Native allocator
    ; searches only general slots in ordinary 2P mode.
    move.b #$2F,id(a1)
    move.b #4,routine(a1)
    move.l a3,mappings(a1)
    move.b render_flags(a0),render_flags(a1)
    bset #render_flags.static_mappings,render_flags(a1)
    move.w x_pos(a0),x_pos(a1)
    move.w y_pos(a0),y_pos(a1)
    move.w art_tile(a0),art_tile(a1)
    move.b priority(a0),priority(a1)
    move.b width_pixels(a0),width_pixels(a1)
    move.w (a4)+,x_vel(a1)
    move.w (a4)+,y_vel(a1)
    addq.l #8,a3
    dbf d7,.piece
.score:
    move.w #SndID_SlowSmash,d0
    jsr (PlaySound).l
    movea.l (sp)+,a3
    ; Always award the native owner-specific points even if fragment RAM is full.
    jsr (CoopSmashablePoints16IZ).l
    movem.l (sp)+,d7/a3-a6
    ; Remove both sides of any stale push relation with the destroyed layer.
    btst #p1_pushing_bit,status(a0)
    beq.s .p2Push
    bclr #status.player.pushing,(MainCharacter+status).w
.p2Push:
    btst #p2_pushing_bit,status(a0)
    beq.s .clearPush
    bclr #status.player.pushing,(Sidekick+status).w
.clearPush:
    andi.b #~pushing_mask,status(a0)
    cmpi.b #8,mapping_frame(a0)
    beq.s .finished
    ; Exact original first-to-second Y delta encoded in the layout.
    moveq #8,d0
    tst.b mapping_frame(a0)
    bne.s .advance
    btst #5,subtype(a0)
    beq.s .eightOrNine
    moveq #4,d0
    btst #0,subtype(a0)
    beq.s .advance
    moveq #7,d0
    bra.s .advance
.eightOrNine:
    btst #0,subtype(a0)
    beq.s .advance
    moveq #9,d0
.advance:
    add.w d0,y_pos(a0)
    addq.b #2,mapping_frame(a0)
    addq.b #2,subtype(a0)
    ; The native code cleared player on-object state before entering here.
    jmp (DisplaySprite).l
.finished:
    ; Keep the sector respawn bit set exactly as the broken original parent.
    ; Native sector unload clears it when both cameras leave the sector.
    jmp (DeleteObject).l
.native:
    jmp (loc_234A4.restoreDone16IZ+6).l

HTZGroupTitle:
    move.b (Ctrl_1_Held).w,d0
    andi.b #$7F,d0
    cmpi.b #button_left_mask,d0
    bne.s .stock
    move.w #hill_top_zone_act_2,(Current_ZoneAndAct).w
    clr.b (Current_Zone_2P).w
    move.b #1,(Current_Act_2P).w
    clr.b ($FFFFFF61).w
    clr.b (CoopContinueTestFlag19D).w
    ; Same seven-emerald configuration as the direct phase shortcuts.
    move.b #7,(Emerald_count).w
    clr.b (Got_Emerald).w
    move.l #$01010101,(Got_Emeralds_array).w
    move.l #$01010100,(Got_Emeralds_array+4).w
    rts
.stock:
    ; Replay the two instructions replaced by JMP+NOP.
    move.b (Ctrl_1_Held).w,d0
    andi.b #$7F,d0
    jmp (ARZTestTitle19L+8).l

 ; HTZ Obj32 2P: two complete vertical halves, no extra VRAM or permanent OST.
; The tile order is column-major. Each 24x32 half is made from original
; 8x16 interlace columns; the repeated lower-right tile needs a separate piece.
; Keep the stock allocator, origin, velocities, sound, and caller scoring.
HTZLooseRockFragments:
    cmpi.b #ObjID_BreakableRock,id(a0)
    bne.w .stock
    tst.w (Two_player_mode).w
    beq.w .stock
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.w .stock
    move.b #4,routine(a0)
    bclr #render_flags.static_mappings,render_flags(a0)
    move.l #HTZLooseRockHalfMap,mappings(a0)
    clr.b mapping_frame(a0)
    move.w #-$200,x_vel(a0)
    move.w #-$200,y_vel(a0)
    jsr (AllocateObjectAfterCurrent).l
    bne.s .sound
    move.b #ObjID_BreakableRock,id(a1)
    move.b #4,routine(a1)
    move.l #HTZLooseRockHalfMap,mappings(a1)
    move.b #1,mapping_frame(a1)
    move.b render_flags(a0),render_flags(a1)
    move.w x_pos(a0),x_pos(a1)
    move.w y_pos(a0),y_pos(a1)
    move.w art_tile(a0),art_tile(a1)
    move.b priority(a0),priority(a1)
    move.b width_pixels(a0),width_pixels(a1)
    move.w #$200,x_vel(a1)
    move.w #-$200,y_vel(a1)
.sound:
    jmp (loc_15E82).l
.stock:
    jmp (BreakObjectToPieces).l

HTZLooseRockHalfMap: mappingsTable
    mappingsTableEntry.w HTZLooseRockHalfLeft
    mappingsTableEntry.w HTZLooseRockHalfRight
HTZLooseRockHalfLeft: spriteHeader
    spritePiece -$18,-$10,3,2,0,0,0,0,0
    spritePiece -$18,0,3,2,$C,0,0,0,0
HTZLooseRockHalfLeft_End
HTZLooseRockHalfRight: spriteHeader
    spritePiece 0,-$10,3,2,6,0,0,0,0
    spritePiece 0,0,1,2,$12,0,0,0,0
    spritePiece 8,0,2,2,$10,0,0,0,0
HTZLooseRockHalfRight_End
    even

    if *>$3FF700
        error "HTZ grouped objects exceed reserved ROM"
    endif

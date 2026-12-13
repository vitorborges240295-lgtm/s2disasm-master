; Hill Top Act 2 top-solid platform updates with no current rider or sag.
; Reuse the original geometry on every possible landing and the original
; sprite queue rules for either viewport.
    !org Obj18_TopSolid
    jmp (HTZCavePlatform).l
    nop

    !org $3EDB00
HTZCavePlatform:
    cmpi.w #hill_top_zone_act_2,(Current_ZoneAndAct).w
    bne.w .stock
    tst.w (Two_player_mode).w
    beq.w .stock
    move.b status(a0),d0
    andi.b #standing_mask,d0
    bne.w .stock
    tst.b obj18_y_offset(a0)
    bne.w .stock
    move.b subtype(a0),d0
    beq.s .position
    cmpi.b #2,d0
    beq.s .oscillate
    cmpi.b #3,d0
    bne.w .stock
    ; With no rider and a stopped timer, the original falling mode
    ; does not write anything, including outside the cave corridor.
    tst.w obj18_delay(a0)
    bne.w .stock
    bra.s .position
.oscillate:
    move.b angle(a0),d1
    subi.b #$40,d1
    ext.w d1
    add.w obj18_y_origin(a0),d1
    move.w d1,obj18_y_actual(a0)
    move.b (Oscillating_Data+$18).w,angle(a0)
.position:
    move.w obj18_y_actual(a0),y_pos(a0)

    moveq #0,d1
    move.b width_pixels(a0),d1
    moveq #8,d3
    move.w x_pos(a0),d4
    move.w d4,d5
    sub.w d1,d5
    move.w d1,d6
    add.w d6,d6
    move.w y_pos(a0),d2
    subq.w #8,d2
    lea (MainCharacter).w,a1
    bsr.s .canLand
    bcs.s .bothPlayers
    lea (Sidekick).w,a1
    bsr.s .canLand
    bcc.s .draw
    moveq #p2_standing_bit,d6
    jsr (PlatformObject_SingleCharacter).l
    bra.s .draw
.bothPlayers:
    jsr (PlatformObject).l
    bra.s .draw
.canLand:
    move.w x_pos(a1),d0
    sub.w d5,d0
    cmp.w d6,d0
    bhs.s .notReachable
    tst.w y_vel(a1)
    bmi.s .notReachable
    move.b y_radius(a1),d0
    ext.w d0
    add.w y_pos(a1),d0
    addq.w #4,d0
    sub.w d2,d0
    cmpi.w #17,d0
.notReachable:
    rts

.draw:
    move.b render_flags(a0),d0
    bmi.w .enqueue
    andi.b #$5C,d0
    cmpi.b #1<<render_flags.level_fg,d0
    bne.w .nativeDraw
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .enqueue
    cmpa.w #Dynamic_Object_RAM,a0
    blo.s .enqueue
    cmpa.w #Dynamic_Object_RAM_End,a0
    bhs.s .enqueue
    move.w (Debug_placement_mode).w,d0
    or.b ($FFFFF7AA).w,d0
    or.b ($FFFFFF60).w,d0
    or.b ($FFFFF623).w,d0
    or.b ($FFFFF72C).w,d0
    bne.s .enqueue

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
    blo.s .enqueue
.lower:
    sub.w (Camera_X_pos_P2).w,d4
    cmp.w d3,d4
    bhs.s .culled
    sub.w (Camera_Y_pos_P2).w,d5
    andi.w #$7FF,d5
    cmpi.w #352,d5
    blo.s .enqueue
.culled:
    rts
.enqueue:
    jmp (Coop20S_3D8400_normal).l
.nativeDraw:
    jmp (DisplaySprite).l
.stock:
    move.b status(a0),d0
    andi.b #standing_mask,d0
    jmp (Obj18_TopSolid+8).l

    if *>$3EDE00
        error "Hill Top cave platform path exceeds its ROM reserve"
    endif

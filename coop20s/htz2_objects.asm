; Hill Top 2P, act 2. Retain the live traversal in slot order, including
; new objects allocated later in the same tick. The stock index remains
; authoritative for the higher IDs (including the Spiker and boss).
    !org MetroChoose.native
    jmp (Hill2Select).l

    !org $2D2A00
Hill2Select:
    cmpi.w #hill_top_zone_act_2,(Current_ZoneAndAct).w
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
    or.b ($FFFFF72C).w,d1
    tst.w d1
    bne.s .ordinary
    clr.b (MCZNoCull).w
    bra.s Hill2Scan
.ordinary:
    jmp (RunObject).l

Hill2Scan:
    move.b (a0),d0
    beq.s .empty
.call:
    add.w d0,d0
    add.w d0,d0
    cmpi.w #$41*4,d0
    bhi.s .high
    movea.l Hill2Index-4(pc,d0.w),a1
.run:
    jsr (a1)
    moveq #0,d0
    lea next_object(a0),a0
    dbf d7,Hill2Scan
    rts
.high:
    lea (Obj_Index-4).l,a1
    movea.l (a1,d0.w),a1
    bra.s .run
.skip:
    lea next_object(a0),a0
    move.b (a0),d0
.empty:
    dbne d7,.skip
    bne.s .call
    lea next_object(a0),a0
    rts
Hill2Index:
    dc.l Obj01,Obj02,Obj03,Obj04,Obj05,Obj06,Obj07,Obj08
    dc.l Obj09,Obj0A,Obj0B,Obj0C,Obj0D,Obj0E,Obj0F,Obj10
    dc.l Obj11,Obj12,Obj13,Obj14,Obj15,Hill2Lift,Obj17,Hill2Platform
    dc.l Obj19,Obj1A,Obj1B,Hill2Stake,Obj1D,Obj1E,Obj1F,Obj20
    dc.l Obj21,Obj22,Obj23,Obj24,Obj25,MCZMonitor,Obj27,Obj28
    dc.l Obj29,Obj2A,Obj2B,Obj2C,Obj2D,Obj2E,Obj2F,Obj30
    dc.l Hill2Lava,Obj32,Obj33,Obj34,Obj35,MCZSpikes,Obj37,Obj38
    dc.l Obj39,Obj3A,Obj3B,Obj3C,Obj3D,Obj3E,Obj3F,Obj40
    dc.l MCZSpring

; In 2P this marker has no per-tick work after initialization except
; for debug display. Collision flags remain live for both characters.
Hill2Lava:
    tst.b routine(a0)
    beq.s .init
    rts
.init:
    jmp (Obj31).l

; A stationary, unridden lift cannot move until a player boards it.
; Take the original routine on any X overlap and all moving states.
Hill2Lift:
    cmpi.w #$0200,routine(a0)
    bne.s .native
    move.b status(a0),d0
    andi.b #standing_mask,d0
    bne.s .native
    move.w x_pos(a0),d1
    subi.w #32,d1
    move.w (MainCharacter+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #64,d0
    blo.s .native
    move.w (Sidekick+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #64,d0
    blo.s .native
    ; Keep exactly the loaded-sector rule of HTZReusableLiftKeep.
    lea (Player_1_loaded_object_blocks).w,a1
    move.b objoff_30(a0),d0
    moveq #5,d1
.sectors:
    cmp.b (a1)+,d0
    beq.s .loaded
    dbf d1,.sectors
    jmp (MarkObjGone_P1).l
.native:
    jmp (Obj16).l
.loaded:
    moveq #96,d2
    moveq #64,d3
    bra.w Hill2Bounds

; 9A / 9B full-solid platforms. For an empty platform moving only in Y,
; both the previous and current X interval are identical. Preserve sag,
; riding, pushing and all potential contacts in the original handler.
Hill2Platform:
    cmpi.b #8,routine(a0)
    bne.s .native
    tst.b obj18_y_offset(a0)
    bne.s .native
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.s .native
    moveq #0,d3
    move.b width_pixels(a0),d3
    move.w d3,d1
    addi.w #11,d1
    move.w x_pos(a0),d2
    sub.w d1,d2
    add.w d1,d1
    move.w (MainCharacter+x_pos).w,d0
    sub.w d2,d0
    cmp.w d1,d0
    bls.s .native
    move.w (Sidekick+x_pos).w,d0
    sub.w d2,d0
    cmp.w d1,d0
    bls.s .native
    move.b angle(a0),d1
    cmpi.b #10,subtype(a0)
    beq.s .reverse
    cmpi.b #11,subtype(a0)
    bne.s .native
    neg.b d1
    addi.b #$40,d1
    bra.s .offset
.reverse:
    subi.b #$40,d1
.offset:
    ext.w d1
    asr.w #1,d1
    add.w obj18_y_origin(a0),d1
    move.w d1,obj18_y_actual(a0)
    move.w d1,y_pos(a0)
    move.b (Oscillating_Data+$18).w,angle(a0)
    moveq #80,d2
    addi.w #32,d3
    bra.s Hill2Bounds
.native:
    jmp (Obj18).l

Hill2Stake:
    tst.b routine(a0)
    beq.s .native
    moveq #0,d3
    move.b width_pixels(a0),d3
    addi.w #32,d3
    moveq #64,d2
    btst #render_flags.explicit_height,render_flags(a0)
    beq.s Hill2Bounds
    moveq #32,d2
    add.b y_radius(a0),d2
    bra.s Hill2Bounds
.native:
    jmp (Obj1C).l

; Same padded visibility tests as Coop20S_3D8400, including the
; vertical wrap, previous visibility bit, and normal priority queue.
; d2 = vertical extent + 32, d3 = width + 32.
Hill2Bounds:
    tst.b render_flags(a0)
    bmi.s .queue
    move.w x_pos(a0),d4
    add.w d3,d4
    add.w d3,d3
    addi.w #320,d3
    move.w d4,d0
    sub.w (Camera_X_pos).w,d0
    cmp.w d3,d0
    bhs.s .lower
    move.w y_pos(a0),d0
    sub.w (Camera_Y_pos).w,d0
    add.w d2,d0
    andi.w #$7FF,d0
    move.w d2,d1
    add.w d1,d1
    addi.w #224,d1
    cmp.w d1,d0
    blo.s .queue
.lower:
    sub.w (Camera_X_pos_P2).w,d4
    cmp.w d3,d4
    bhs.s .out
    move.w y_pos(a0),d0
    sub.w (Camera_Y_pos_P2).w,d0
    add.w d2,d0
    andi.w #$7FF,d0
    add.w d2,d2
    addi.w #224,d2
    cmp.w d2,d0
    bhs.s .out
.queue:
    jmp (Coop20S_3D8400_normal).l
.out:
    rts
    if *>$2D3000
        error "Hill Top 2P object code exceeds its ROM reserve"
    endif
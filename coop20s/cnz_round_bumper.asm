; Round bumpers keep their stock contact, scoring and animation script.
; Inline the ordinary animation countdown and constant-width visibility
; test when the object still has its normal Casino Night setup.
    !org loc_1F83E
    jmp (CNZRoundBumperTail).l

    !org $3E9C00
CNZRoundBumperTail:
    cmpi.w #casino_night_zone_act_1,(Current_ZoneAndAct).w
    bne.w .native
    tst.w (Two_player_mode).w
    beq.w .native
    moveq #0,d0
    move.b anim(a0),d0
    cmp.b prev_anim(a0),d0
    bne.s .newAnimation
    subq.b #1,anim_frame_duration(a0)
    bpl.s .draw
    ; The subtraction is already done. Continue at its native fallthrough.
    lea (Ani_obj44).l,a1
    jsr (Anim_Run+6).l
    bra.s .draw
.newAnimation:
    lea (Ani_obj44).l,a1
    jsr (AnimateSprite).l
.draw:
    move.b render_flags(a0),d0
    bmi.w .submit
    andi.b #$7C,d0
    cmpi.b #1<<render_flags.level_fg,d0
    bne.w .nativeDraw
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.w .nativeDraw
    cmpa.w #Dynamic_Object_RAM,a0
    blo.w .nativeDraw
    cmpa.w #Dynamic_Object_RAM_End,a0
    bhs.w .nativeDraw
    cmpi.b #16,width_pixels(a0)
    bne.w .nativeDraw
    move.w (Debug_placement_mode).w,d0
    or.b ($FFFFF7AA).w,d0
    or.b ($FFFFFF60).w,d0
    or.b ($FFFFF623).w,d0
    or.b ($FFFFF72C).w,d0
    bne.s .submit

    ; Compare exactly the two unsigned ranges in the original culler.
    ; Its width margin is the bumper's 16 pixels plus 32 extra pixels.
    move.w y_pos(a0),d0
    sub.w (Camera_Y_pos).w,d0
    addi.w #64,d0
    andi.w #$7FF,d0
    cmpi.w #352,d0
    bhs.s .lower
    move.w x_pos(a0),d0
    sub.w (Camera_X_pos).w,d0
    addi.w #48,d0
    cmpi.w #416,d0
    blo.s .submit
.lower:
    move.w y_pos(a0),d0
    sub.w (Camera_Y_pos_P2).w,d0
    addi.w #64,d0
    andi.w #$7FF,d0
    cmpi.w #352,d0
    bhs.s .reject
    move.w x_pos(a0),d0
    sub.w (Camera_X_pos_P2).w,d0
    addi.w #48,d0
    cmpi.w #416,d0
    bhs.s .reject
.submit:
    jmp (Coop20S_3D8400_normal).l
.reject:
    jmp (Coop20S_3D8400_reject).l
.nativeDraw:
    jmp (DisplaySprite).l
.native:
    lea (Ani_obj44).l,a1
    jmp (loc_1F83E+6).l

    if *>$3E9F00
        error "Casino Night round bumper code exceeds its ROM reserve"
    endif

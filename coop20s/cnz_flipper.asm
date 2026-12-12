; Keep the native launch and contact handlers for every flipper that
; can contact a player or still owns player state. Other flippers run
; the same animation and display path without redundant solid checks.
    !org Obj86
    jmp (CNZFlipperDispatch).l

    !org $3E9400
CNZFlipperDispatch:
    moveq #0,d0
    move.b routine(a0),d0
    tst.w (Two_player_mode).w
    beq.s .native
    cmpi.b #casino_night_zone,(Current_Zone).w
    bne.s .native
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .native
    cmpi.b #2,d0
    beq.s .upwards
    cmpi.b #4,d0
    bne.s .native
    moveq #$13,d2
    bra.s .bounds
.upwards:
    tst.w (Debug_placement_mode).w
    bne.s .display
    tst.w objoff_36(a0)
    bne.s .native
    tst.b objoff_38(a0)
    bne.s .native
    moveq #$23,d2
.bounds:
    move.b status(a0),d1
    andi.b #standing_mask|pushing_mask,d1
    bne.s .native

    ; Both native routines accept the same inclusive modular range from
    ; object X minus the half-width through object X plus the half-width.
    move.w x_pos(a0),d1
    sub.w d2,d1
    add.w d2,d2
    move.w (MainCharacter+x_pos).w,d3
    sub.w d1,d3
    cmp.w d2,d3
    bls.s .native
    move.w (Sidekick+x_pos).w,d3
    sub.w d1,d3
    cmp.w d2,d3
    bls.s .native
    lea (Ani_obj86).l,a1
    jsr (AnimateSprite).l
.display:
    jmp (DisplaySprite).l
.native:
    jmp (Obj86+6).l

    if *>$3E9600
        error "Casino Night flipper optimization exceeds its ROM reserve"
    endif

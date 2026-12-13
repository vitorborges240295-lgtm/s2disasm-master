; Faster sag arithmetic and empty contact checks for HTZ's 2P platforms.
; Platform movement, contacts, rendering and object updates keep their native paths.
    !org Obj18_Nudge
    jmp (HTZPlatformNudge).l
    nop
    !org JmpTo_PlatformObject
    jmp (HTZPlatformTopContact).l
    !org JmpTo_SolidObject
    jmp (HTZPlatformSolidContact).l

    !org $3ED900
HTZPlatformNudge:
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .stock
    tst.w (Two_player_mode).w
    beq.s .stock
    moveq #0,d0
    move.b obj18_y_offset(a0),d0
    beq.s .level
    add.w d0,d0
    lea (Sine_Data).l,a1
    move.w (a1,d0.w),d0
    ; The upper word of the original signed sine times $400 is sine >> 6.
    asr.w #6,d0
    add.w obj18_y_actual(a0),d0
    move.w d0,y_pos(a0)
    rts
.level:
    move.w obj18_y_actual(a0),y_pos(a0)
    rts
.stock:
    move.b obj18_y_offset(a0),d0
    jsr (CalcSine).l
    jmp (Obj18_Nudge+8).l

HTZPlatformTopContact:
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .stock
    tst.w (Two_player_mode).w
    beq.s .stock
    move.b status(a0),d0
    andi.b #standing_mask,d0
    bne.s .stock
    move.w x_pos(a0),d5
    sub.w d1,d5
    move.w d1,d6
    add.w d6,d6
    move.w y_pos(a0),d2
    sub.w d3,d2
    lea (MainCharacter).w,a1
    bsr.s .canReach
    bcs.s .stock
    lea (Sidekick).w,a1
    bsr.s .canReach
    bcs.s .stock
    rts
.stock:
    jmp (PlatformObject).l
.canReach:
    move.w x_pos(a1),d0
    sub.w d5,d0
    cmp.w d6,d0
    bhs.s .done
    ; Use the stock signed radius and 16-pixel landing window. Ignore
    ; the stock borrow check here so wraparound always uses the stock path.
    move.b y_radius(a1),d0
    ext.w d0
    add.w y_pos(a1),d0
    addq.w #4,d0
    sub.w d2,d0
    cmpi.w #17,d0
.done:
    rts

HTZPlatformSolidContact:
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .stock
    tst.w (Two_player_mode).w
    beq.s .stock
    tst.b render_flags(a0)
    bmi.s .stock
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.s .stock
    rts
.stock:
    jmp (SolidObject).l

    if *>$3EDA00
        error "Hill Top platform code exceeds its ROM reserve"
    endif

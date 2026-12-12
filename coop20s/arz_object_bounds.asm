; Exact broad phase for stock ARZ solids and shooter triggers.
    !org JmpTo23_SolidObject
    jmp (ARZObj82Solid).l

    !org Obj22_Main
    jmp (ARZObj22Main).l

    !org $3F7800
ARZObj82Solid:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    bne.s .native
    tst.w (Two_player_mode).w
    beq.s .native
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.s .native
    ; SolidObject's upper X limit is inclusive. A modular unsigned
    ; interval tests both its negative and above-limit cases.
    move.w x_pos(a0),d5
    sub.w d1,d5
    move.w d1,d6
    add.w d6,d6
    move.w (MainCharacter+x_pos).w,d0
    sub.w d5,d0
    cmp.w d6,d0
    bls.s .native
    move.w (Sidekick+x_pos).w,d0
    sub.w d5,d0
    cmp.w d6,d0
    bls.s .native
    ; Obj82 reads only the swapped contact mask after this call.
    moveq #0,d6
    rts
.native:
    jmp (SolidObject).l

ARZObj22Main:
    cmpi.b #aquatic_ruin_zone,(Current_Zone).w
    bne.s .stock
    tst.w (Two_player_mode).w
    beq.s .stock
    cmpi.b #2,anim(a0)
    beq.s .animate
    move.w x_pos(a0),d1
    sub.w #63,d1
    move.w (MainCharacter+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #127,d0
    blo.s .near
    move.w (Sidekick+x_pos).w,d0
    sub.w d1,d0
    cmpi.w #127,d0
    blo.s .near
    tst.b anim(a0)
    beq.s .animate
    move.b #2,anim(a0)
    bra.s .animate
.near:
    move.b #1,anim(a0)
.animate:
    jmp (Obj22_Animate).l
.stock:
    cmpi.b #2,anim(a0)
    jmp (Obj22_Main+6).l

    if *>$3F8000
        error "ARZ object bounds exceed reserved ROM"
    endif

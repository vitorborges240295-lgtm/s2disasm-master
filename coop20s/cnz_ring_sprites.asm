; Casino Night 2P: emit the stock ring sprite from its eight converted
; mappings. Collision, ring positions, animation timing and capacity are
; still owned by the original ring manager and sprite builder.
    !org BuildRings_P1
    jmp (CNZBuildRingsP1).l
    !org BuildRings_P2.stock16YQ
    jmp (CNZBuildRingsP2).l

    !org $3F6480
CNZBuildRingsP1:
    lea (Camera_X_pos).w,a3
    if fixBugs
        move.w #spriteScreenPositionY2P(-8),d6
    else
        move.w #spriteScreenPositionY(-8),d6
    endif
    cmpi.b #casino_night_zone,(Current_Zone).w
    bne.s .native
    movea.w (Ring_start_addr).w,a0
    movea.w (Ring_end_addr).w,a4
    bra.s CNZBuildRingSprites
.native:
    jmp (BuildRings_P1+8).l

CNZBuildRingsP2:
    lea (Camera_X_pos_P2).w,a3
    if fixBugs
        move.w #spriteScreenPositionY2P(screen_height-8),d6
    else
        move.w #spriteScreenPositionY(screen_height-8),d6
    endif
    cmpi.b #casino_night_zone,(Current_Zone).w
    bne.s .native
    movea.w (Ring_start_addr_P2).w,a0
    movea.w (Ring_end_addr_P2).w,a4
    bra.s CNZBuildRingSprites
.native:
    jmp (BuildRings_P2.stock16YQ+8).l

CNZBuildRingSprites:
    cmpa.l a0,a4
    beq.s .done
.ring:
    cmpi.b #80,d5
    bhs.s .done
    tst.w (a0)
    bmi.s .next
    move.w 4(a0),d2
    sub.w 4(a3),d2
    if fixBugs
        addq.w #8,d2
        andi.w #$7FF,d2
        cmpi.w #screen_height+8*2,d2
    else
        andi.w #$7FF,d2
        addi.w #spriteScreenPositionY(8),d2
        cmpi.w #spriteScreenPositionY(screen_height+8*2),d2
    endif
    bge.s .next
    moveq #0,d1
    move.b 1(a0),d1
    bne.s .haveFrame
    move.b (Rings_anim_frame).w,d1
.haveFrame:
    cmpi.b #8,d1
    bhs.s .native
    lsl.w #3,d1
    lea CNZRingFrames(pc,d1.w),a1
    add.w d6,d2
    subq.w #8,d2
    move.w d2,(a2)+
    move.b (a1),(a2)+
    addq.b #1,d5
    move.b d5,(a2)+
    move.w 2(a1),(a2)+
    move.w 2(a0),d3
    sub.w (a3),d3
    add.w 4(a1),d3
    move.w d3,(a2)+
.next:
    lea 6(a0),a0
    cmpa.l a0,a4
    bne.s .ring
.done:
    rts
.native:
    jmp (RingLimit2P17MResume).l

CNZRingBase equ make_art_tile_2p(ArtTile_ArtNem_Ring,1,0)
CNZRingFrames:
    dc.w $0400,CNZRingBase+$0000,spriteScreenPositionX(-8),0
    dc.w $0400,CNZRingBase+$0002,spriteScreenPositionX(-8),0
    dc.w $0000,CNZRingBase+$0004,spriteScreenPositionX(-4),0
    dc.w $0400,CNZRingBase+$0802,spriteScreenPositionX(-8),0
    dc.w $0400,CNZRingBase+$0005,spriteScreenPositionX(-8),0
    dc.w $0400,CNZRingBase+$1805,spriteScreenPositionX(-8),0
    dc.w $0400,CNZRingBase+$0805,spriteScreenPositionX(-8),0
    dc.w $0400,CNZRingBase+$1005,spriteScreenPositionX(-8),0

    if *>$3F6700
        error "CNZ ring sprite code exceeds reserved ROM"
    endif

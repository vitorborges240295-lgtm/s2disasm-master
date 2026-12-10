    !org $3F2400
CPZ2ForegroundPairs:
    BINCLUDE "coop20s/cpz2_foreground_pairs.bin"
    if *>$3F5F00
        error "CPZ2 foreground pairs exceed reserved ROM"
    endif

    !org $3FE100
CPZ2StreamForeground:
    lea (VDP_control_port).l,a5
    lea (VDP_data_port).l,a6
    lea (Level_Layout).w,a4
    lea (CPZ2ForegroundPairs).l,a1
    ; Match native order so overlapping row/column writes remain identical.
    lea (Scroll_flags_copy_P2).w,a2
    tst.b (a2)
    beq.s .p1
    lea (Camera_P2_copy).w,a3
    move.l #vdpComm(VRAM_Plane_A_Name_Table_2P,VRAM,WRITE),d7
    bsr.s CPZ2StreamView
.p1:
    lea (Scroll_flags_copy).w,a2
    tst.b (a2)
    beq.s .done
    lea (Camera_RAM_copy).w,a3
    move.l #vdpComm(VRAM_Plane_A_Name_Table,VRAM,WRITE),d7
    bra.s CPZ2StreamView
.done:
    rts

CPZ2StreamView:
    bclr #scroll_flag_fg_up,(a2)
    beq.s .down
    move.w 4(a3),d4
    subi.w #block_height,d4
    bsr.s CPZ2StreamRow
.down:
    bclr #scroll_flag_fg_down,(a2)
    beq.s .left
    move.w 4(a3),d4
    addi.w #screen_height,d4
    bsr.s CPZ2StreamRow
.left:
    bclr #scroll_flag_fg_left,(a2)
    beq.s .right
    move.w (a3),d5
    subi.w #block_width,d5
    bsr.w CPZ2StreamColumn
.right:
    bclr #scroll_flag_fg_right,(a2)
    beq.s .done
    move.w (a3),d5
    addi.w #screen_width,d5
    bra.w CPZ2StreamColumn
.done:
    rts

; d4/d5 are world Y/X. Return the two-player VRAM write command in d0.
CPZ2StreamCommand:
    moveq #0,d0
    move.w d4,d0
    andi.w #$1F0,d0
    lsl.w #3,d0
    move.w d5,d3
    andi.w #$1F0,d3
    lsr.w #2,d3
    or.w d3,d0
    swap d0
    or.l d7,d0
    rts

CPZ2StreamRow:
    move.l a4,-(sp)
    move.w (a3),d5
    subi.w #block_width,d5
    bsr.s CPZ2StreamCommand
    move.l d0,(a5)
    andi.l #$FF80FFFF,d0          ; command to restart at VRAM column zero
    move.w d4,d3
    add.w d3,d3
    andi.w #$F00,d3
    adda.w d3,a4                  ; live layout row, FG in its first half
    andi.w #$70,d4                ; block-row byte offset in the chunk
    move.w d5,d6
    lsr.w #3,d6
    andi.w #$E,d6                 ; first block's byte offset
    lsr.w #7,d5
    andi.w #$7F,d5                ; layout column index
    moveq #1+screen_width/block_width+1,d1
    bsr.s .chunk
    adda.w d6,a0
    tst.b d2
    beq.s .startCount
    adda.w d6,a0
.startCount:
    lsr.w #1,d6
    neg.w d6
    addq.w #8,d6                  ; blocks left in the first chunk
    bra.s .run
.next:
    addq.w #1,d5
    andi.w #$7F,d5
    move.w d5,d3
    andi.w #3,d3                  ; 4 chunks = 32 blocks = one VRAM row
    bne.s .sameLine
    move.l d0,(a5)
.sameLine:
    bsr.s .chunk
    moveq #8,d6
    cmp.w d6,d1
    bhs.s .run
    move.w d1,d6                  ; tail of the row
.run:
    sub.w d6,d1
    tst.b d2
    bne.s .directRun
    subq.w #1,d6
.liveRun:
    move.w (a0)+,d3               ; raw live chunk entry, including flips
    andi.w #$FFF,d3
    lsl.w #2,d3
    move.l (a1,d3.w),(a6)
    dbf d6,.liveRun
    bra.s .tail
.directRun:
    ; Eight one-word writes, entered at the first required tile pair.
    neg.w d6
    add.w d6,d6
    jmp .tail(pc,d6.w)
    rept 8
    move.l (a0)+,(a6)
    endm
.tail:
    tst.w d1
    bne.s .next
    movea.l (sp)+,a4
    rts
.chunk:
    moveq #0,d3
    move.b (a4,d5.w),d3
    cmpi.w #$EA,d3
    bhs.s .liveChunk
    lsl.w #8,d3
    add.w d4,d3
    add.w d4,d3
    lea (CPZ2ForegroundChunks).l,a0
    adda.l d3,a0
    moveq #1,d2
    rts
.liveChunk:
    ori.l #$FFFF0000,d3
    lsl.w #7,d3
    add.w d4,d3
    movea.l d3,a0
    moveq #0,d2
    rts

CPZ2StreamColumn:
    move.w 4(a3),d4
    subi.w #block_height,d4
    bsr.w CPZ2StreamCommand
    move.l d0,d1
    moveq #1+screen_height/block_height+1-1,d6
    bsr.s .chunk
.write:
    move.l d1,(a5)
    tst.b d2
    beq.s .live
    move.l (a0),(a6)
    adda.w #chunk_width/block_width*4,a0
    bra.s .advance
.live:
    move.w (a0),d3
    andi.w #$FFF,d3
    lsl.w #2,d3
    move.l (a1,d3.w),(a6)
    adda.w #chunk_width/block_width*2,a0
.advance:
    addi.l #$00800000,d1
    andi.l #$EFFFFFFF,d1          ; name-table row wraps every 32 rows
    addi.w #block_height,d4
    move.w d4,d0
    andi.w #$70,d0
    bne.s .sameChunk
    bsr.s .chunk
.sameChunk:
    dbf d6,.write
    rts
.chunk:
    jsr (GetAddressOfBlockInChunk).l
    moveq #0,d2
    moveq #0,d3
    move.w a0,d3
    cmpi.w #$EA*$80,d3
    bhs.s .done
    add.w d3,d3
    lea (CPZ2ForegroundChunks).l,a0
    adda.l d3,a0
    moveq #1,d2
.done:
    rts

    if *>$3FE400
        error "CPZ2 foreground streamer exceeds reserved ROM"
    endif
    !org $2C4000
CPZ2ForegroundChunks:
    BINCLUDE "coop20s/cpz2_foreground_chunks.bin"
    if *>$2D2A00
        error "CPZ2 foreground chunks exceed reserved ROM"
    endif


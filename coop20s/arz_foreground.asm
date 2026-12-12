; ARZ 2P's normal per-viewport strip update, after the original routine has
; reconciled the flags with the last camera drawn. Reads live block and
; chunk tables, including runtime edits. Large redraws and the boss catch-up
; path retain their own original writers.
    !org ARZFGDraw19L.native+10
    jmp (ARZForegroundFromFlags).l

    !org $3F6E00
ARZForegroundFromFlags:
    tst.b (a2)
    beq.s .done
    movem.l d0-d7/a0-a6,-(sp)
    move.l #vdpComm(VRAM_Plane_A_Name_Table,VRAM,WRITE),d7
    cmpi.w #vdpComm(VRAM_Plane_A_Name_Table_2P,VRAM,WRITE)>>16,d2
    bne.s .write
    move.l #vdpComm(VRAM_Plane_A_Name_Table_2P,VRAM,WRITE),d7
.write:
    lea (Block_Table).w,a1
    bsr.s ARZDrawForegroundStrips
    movem.l (sp)+,d0-d7/a0-a6
.done:
    rts

ARZDrawForegroundStrips:
    bclr #scroll_flag_fg_up,(a2)
    beq.s .down
    move.w 4(a3),d4
    subi.w #block_height,d4
    bsr.s ARZForegroundRow
.down:
    bclr #scroll_flag_fg_down,(a2)
    beq.s .left
    move.w 4(a3),d4
    addi.w #screen_height,d4
    bsr.s ARZForegroundRow
.left:
    bclr #scroll_flag_fg_left,(a2)
    beq.s .right
    move.w (a3),d5
    subi.w #block_width,d5
    bsr.w ARZForegroundColumn
.right:
    bclr #scroll_flag_fg_right,(a2)
    beq.s .done
    move.w (a3),d5
    addi.w #screen_width,d5
    bra.w ARZForegroundColumn
.done:
    rts

; For a horizontal strip the VDP auto-increments. Resolve the live layout
; once per chunk, reload the port address only on a name-table row wrap.
ARZForegroundRow:
    move.l a4,-(sp)
    move.w (a3),d5
    subi.w #block_width,d5
    jsr (CPZ2StreamCommand).l
    move.l d0,(a5)
    andi.l #$FF80FFFF,d0
    move.w d4,d3
    add.w d3,d3
    andi.w #$F00,d3
    adda.w d3,a4
    andi.w #$70,d4
    move.w d5,d6
    lsr.w #3,d6
    andi.w #$E,d6
    lsr.w #7,d5
    andi.w #$7F,d5
    moveq #1+screen_width/block_width+1,d1
    bsr.s .chunk
    adda.w d6,a0
    lsr.w #1,d6
    neg.w d6
    addq.w #8,d6
    bra.s .run
.next:
    addq.w #1,d5
    andi.w #$7F,d5
    move.w d5,d3
    andi.w #3,d3
    bne.s .sameLine
    move.l d0,(a5)
.sameLine:
    bsr.s .chunk
    moveq #8,d6
    cmp.w d6,d1
    bhs.s .run
    move.w d1,d6
.run:
    sub.w d6,d1
    subq.w #1,d6
.write:
    move.w (a0)+,d3
    move.w d3,d2
    andi.w #$3FF,d3
    lsl.w #3,d3
    move.l (a1,d3.w),d3
    andi.w #$0C00,d2
    bne.s .flip
.put:
    move.l d3,(a6)
    dbf d6,.write
    tst.w d1
    bne.s .next
    movea.l (sp)+,a4
    rts
.flip:
    add.w d2,d2                 ; block flags become VDP tile flags
    eor.w d2,d3
    swap d3
    eor.w d2,d3
    btst #11,d2
    bne.s .put
    swap d3
    bra.s .put
.chunk:
    moveq #-1,d3
    clr.w d3
    move.b (a4,d5.w),d3
    lsl.w #7,d3
    add.w d4,d3
    movea.l d3,a0
    rts

ARZForegroundColumn:
    move.w 4(a3),d4
    subi.w #block_height,d4
    jsr (CPZ2StreamCommand).l
    move.l d0,d1
    moveq #1+screen_height/block_height+1-1,d6
    jsr (GetAddressOfBlockInChunk).l
.write:
    move.l d1,(a5)
    move.w (a0),d3
    move.w d3,d2
    andi.w #$3FF,d3
    lsl.w #3,d3
    move.l (a1,d3.w),d3
    andi.w #$0C00,d2
    bne.s .flip
.put:
    move.l d3,(a6)
    adda.w #chunk_width/block_width*2,a0
    addi.l #$00800000,d1
    andi.l #$EFFFFFFF,d1
    addi.w #block_height,d4
    move.w d4,d0
    andi.w #$70,d0
    bne.s .sameChunk
    jsr (GetAddressOfBlockInChunk).l
.sameChunk:
    dbf d6,.write
    rts
.flip:
    add.w d2,d2
    eor.w d2,d3
    swap d3
    eor.w d2,d3
    btst #11,d2
    bne.s .put
    swap d3
    bra.s .put

    if *>$3F7300
        error "ARZ foreground writer exceeds reserved ROM"
    endif

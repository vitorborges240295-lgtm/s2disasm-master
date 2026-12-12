; Aquatic Ruin's 2P scroll filler has at most 116 output longwords.
; Retain the native band lookahead and output registers, and eliminate the
; per-row write branch. The calling path is SwScrl_ARZ_2P_16RW only.
    !org ARZScrollBands17K
    jmp (ARZWriteScrollBands).l

    !org $3F6C00
ARZWriteScrollBands:
    neg.w d1
    move.w (a2)+,d0
    neg.w d0
    move.l d7,-(sp)
    moveq #0,d7
    move.w d2,d7
    addq.l #1,d7
.nextBand:
    cmp.w d7,d1
    bhi.s .partial
    sub.w d1,d7
    move.w d1,d2
    bsr.s ARZWriteScrollRows
    moveq #0,d1
    move.b (a3)+,d1
    move.w (a2)+,d0
    tst.w d7
    beq.s .boundary
    neg.w d0
    bra.s .nextBand
.boundary:
    neg.w d0
    movem.l (sp)+,d7
    rts
.partial:
    move.w d7,d2
    bsr.s ARZWriteScrollRows
    sub.w d7,d1
    movem.l (sp)+,d7
    rts

; d2 = row count. Jump to the suffix that writes exactly that many rows.
ARZWriteScrollRows:
    neg.w d2
    add.w d2,d2
    addi.w #232,d2
    jmp .write(pc,d2.w)
.write:
    rept 116
    move.l d0,(a1)+
    endm
    move.w #-1,d2
    rts


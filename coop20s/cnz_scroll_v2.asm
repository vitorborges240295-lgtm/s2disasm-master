; Keep the CNZ split-screen band selection and ripple effect. Batch only
; the repeated constant writes in each band.
    !org SwScrl_CNZ_2P.rowLoop
    jmp (CNZWriteScrollBand).l

    !org $3EB000
CNZWriteScrollBand:
    ; The skyline contains several full eight-line bands. Keep their
    ; writes inline and leave the final row decrement to .nextRow.
    cmpi.w #8,d1
    bne.s .generic
    cmpi.w #7,d2
    blo.s .generic
    rept 8
    move.l d0,(a1)+
    endm
    subq.w #7,d2
    jmp (SwScrl_CNZ_2P.nextSegment).l

.generic:
    move.l d3,-(sp)
    move.w d2,d3
    addq.w #1,d3              ; remaining lines in the viewport
    cmp.w d3,d1
    bhi.s .partial

    move.w d1,d3
    sub.w d1,d2
    addq.w #1,d2              ; native .nextRow still performs its dbf
    clr.w d1
    bsr.s .writeBand
    movem.l (sp)+,d3
    jmp (SwScrl_CNZ_2P.nextSegment).l

.partial:
    sub.w d3,d1
    bsr.s .writeBand
    move.w #-1,d2
    tst.w d1
    movem.l (sp)+,d3
    rts

.writeBand:
    neg.w d3
    add.w d3,d3
    addi.w #116*2,d3
    jmp .writeRows(pc,d3.w)
.writeRows:
    rept 116
    move.l d0,(a1)+
    endm
    rts

    if *>$3EB200
        error "CNZ horizontal scroll writer exceeds reserved ROM"
    endif

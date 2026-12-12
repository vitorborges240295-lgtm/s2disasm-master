; Retain the constant lines only when both inputs to that view's prior
; build still match. The waterline always uses the live VINT ripple clock.
; CNZ's TempArray_LayerDef workspace uses the low scroll-rate words.
    if ~~fixBugs
CNZScrollCache equ TempArray_LayerDef+$1D8
CNZScrollViewSize equ 10
CNZScrollRippleStart equ 4
CNZScrollRippleBase equ 6
CNZScrollRipplePhase equ 8

    !org SwScrl_CNZ_2P.doBackground
    jmp (CNZScrollCheckCache).l

    !org SwScrl_CNZ_2P.isRipplingSegment
    jmp (CNZScrollRememberRipple).l

    !org $3EB300
CNZScrollCheckCache:
    lea (CNZScrollCache).w,a2
    cmpa.w #Horiz_Scroll_Buf,a1
    bne.s .p2
    ; P2 always supplies rows 108-223, including four overwritten rows.
    move.w #108-1,d2
    bra.s .guard
.p2:
    adda.w #CNZScrollViewSize,a2
.guard:
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .invalidate
    tst.b (Level_started_flag).w
    beq.s .invalidate
    cmp.w (a2),d0
    bne.s .build
    cmp.w 2(a2),d1
    bne.s .build
    tst.w CNZScrollRippleStart(a2)
    bne.s .reuse
.build:
    move.w d0,(a2)
    move.w d1,2(a2)
    bra.s .native
.invalidate:
    ; The title path clears the scroll buffer after DeformBgLayer.
    move.w #-1,(a2)
.native:
    clr.w CNZScrollRippleStart(a2)
    lsr.w #1,d1
    lea (TempArray_LayerDef).w,a2
    jmp (SwScrl_CNZ_2P.doBackground+6).l

.reuse:
    moveq #0,d1
    move.b (Vint_runcount+3).w,d1
    lsr.w #3,d1
    neg.w d1
    andi.w #$1F,d1
    cmp.b CNZScrollRipplePhase(a2),d1
    beq.s .done
    move.b d1,CNZScrollRipplePhase(a2)
    movea.w CNZScrollRippleStart(a2),a1
    move.w CNZScrollRippleBase(a2),d3
    lea (SwScrl_RippleData).l,a4
    lea (a4,d1.w),a4
    neg.w d0
    swap d0
    rept 8
    move.b (a4)+,d0
    ext.w d0
    add.w d3,d0
    move.l d0,(a1)+
    endm
.done:
    rts

CNZScrollRememberRipple:
    lea (CNZScrollCache).w,a4
    cmpa.w #Horiz_Scroll_Buf+108*4,a1
    blo.s .save
    adda.w #CNZScrollViewSize,a4
.save:
    move.w a1,CNZScrollRippleStart(a4)
    move.w d0,CNZScrollRippleBase(a4)
    move.w d0,d3
    move.b (Vint_runcount+3).w,d0
    lsr.w #3,d0
    neg.w d0
    andi.w #$1F,d0
    move.b d0,CNZScrollRipplePhase(a4)
    lea (SwScrl_RippleData).l,a4
    lea (a4,d0.w),a4
    move.w #8-1,d1
    jmp (SwScrl_CNZ_2P.rippleLoop).l

    shared CNZScrollCache

    if *>$3EB500
        error "CNZ cached scroll sections exceed reserved ROM"
    endif
    endif

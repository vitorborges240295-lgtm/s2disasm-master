; An armed VInt may use the finished top SAT while the CPU builds the
; lower table in the RAM back page. Commit the pair before the water HInt
; reads the lower page. The pilot owns this generation's two palettes.
CPZ2EarlyState equ TempArray_LayerDef+$04
CPZ2EarlyReady equ 1
CPZ2EarlyTopShown equ 2
CPZ2EarlyPairShown equ 3

    !org $3FD000
CPZ2EarlyTopReady:
    jsr (CoopSuperHudLast16ZX).l
    bhs.s .full
    move.l #0,(a2)
    bra.s .terminated
.full:
    move.b #0,-5(a2)
.terminated:
    move.b #CPZ2EarlyReady,(CPZ2EarlyState).w
    bsr.w CPZ2PilotTry
    bcs.s .lower
    clr.b (CPZ2EarlyState).w
.lower:
    jmp (CPZ2RingWorldBottom).l

CPZ2EarlyCommitTop:
    cmpi.b #CPZ2EarlyReady,(CPZ2EarlyState).w
    bne.s .full
    tst.b (SatPending17M).w
    bne.s .paired
    move.b #CPZ2EarlyTopShown,(CPZ2EarlyState).w
    not.b (SatPage17M).w
    jsr ($3151E6).l
    not.b (SatPage17M).w
    rts
.paired:
    move.b #CPZ2EarlyPairShown,(CPZ2EarlyState).w
.full:
    jmp ($3151E6).l

CPZ2EarlyFinishBottom:
    move.w sr,-(sp)
    ori.w #$700,sr
    cmpi.b #CPZ2EarlyTopShown,(CPZ2EarlyState).w
    bne.s .done
    tst.b (SatPending17M).w
    beq.s .done
    clr.b (SatPending17M).w
    not.b (SatPage17M).w
    move.b #CPZ2EarlyPairShown,(CPZ2EarlyState).w
.done:
    move.w (sp)+,sr
    rts

CPZ2EarlyAdvance:
    clr.b (CPZ2EarlyState).w
    cmpi.b #CPZ2PilotWaiting,(CPZ2PilotState).w
    beq.s .play
    bsr.w CPZ2PilotJoin
    tst.b (CPZ2PilotStartLatch).w
    beq.s .play
    bsr.w CPZ2PilotPause
    bsr.w CPZ2PilotWait
.play:
    jmp (CPZ2PilotBeginUpdate).l

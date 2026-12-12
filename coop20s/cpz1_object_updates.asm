    !org $3E6B00
CPZ1ObjectDispatch:
    cmpi.w #$0D00,($FFFFFE10).w
    bne.w .checkAct2
    cmpi.b #$0C,($FFFFF600).w
    bne.w .stock
    bra.s CPZ1DispatchScan
.checkAct2:
    cmpi.w #chemical_plant_zone_act_2,(Current_ZoneAndAct).w
    bne.s .stock
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .stock
    jmp (EHZ2P_SelectObjectLoop.scan).l
.stock:
    jmp (RunObject).l

CPZ1DispatchScan:
    move.b (a0),d0
    lea $40(a0),a0
    dbne d7,CPZ1DispatchScan
    beq.s CPZ1DispatchDone
    lea -$40(a0),a0
    cmpi.b #2,d0
    bls.w CPZ1DispatchPlayer
    cmpi.b #$1D,d0
    beq.s CPZ1CheckDropBatch
    cmpi.b #ObjID_Spring,d0
    beq.s CPZ1DispatchSpring
    cmpi.b #ObjID_Monitor,d0
    beq.s CPZ1DispatchMonitor
CPZ1DispatchObject:
    add.w d0,d0
    add.w d0,d0
    lea ($196B4).l,a1
    movea.l (a1,d0.w),a1
    jsr (a1)
CPZ1DispatchNext:
    moveq #0,d0
    lea $40(a0),a0
    dbf d7,CPZ1DispatchScan
CPZ1DispatchDone:
    rts
CPZ1DispatchSpring:
    jsr (CPZ1Spring).l
    bra.s CPZ1DispatchNext

CPZ1DispatchMonitor:
    jsr (CPZ1MonitorCollision).l
    bra.s CPZ1DispatchNext

CPZ1CheckDropBatch:
    ; Only consecutive dynamic slots with routine 8 share cached camera bounds.
    cmpa.w #$B400,a0
    blo.w CPZ1DispatchObject
    cmpa.w #$CFC0,a0
    bhs.w CPZ1DispatchObject
    tst.w d7
    beq.w CPZ1DispatchObject
    cmpi.b #8,$24(a0)
    bne.w CPZ1DispatchObject
    cmpi.b #$1D,$40(a0)
    bne.w CPZ1DispatchObject
    cmpi.b #8,$64(a0)
    bne.w CPZ1DispatchObject
    cmpi.w #$0D00,($FFFFFE10).w
    bne.w CPZ1DispatchObject
    tst.w ($FFFFFFD8).w
    beq.w CPZ1DispatchObject
    cmpi.b #$0C,($FFFFF600).w
    bne.w CPZ1DispatchObject
    move.w ($FFFFFE08).w,d1
    or.b ($FFFFF7AA).w,d1
    or.b ($FFFFFF60).w,d1
    or.b ($FFFFF623).w,d1
    or.b ($FFFFF72C).w,d1
    tst.w d1
    bne.w CPZ1DispatchObject

    move.w ($FFFFEE00).w,d2
    subi.w #40,d2
    move.w ($FFFFEE04).w,d3
    subi.w #64,d3
    move.w ($FFFFEE20).w,d4
    subi.w #40,d4
    move.w ($FFFFEE24).w,d5
    subi.w #64,d5
    lea ($FFFFAD80).w,a3

CPZ1AdvanceDrop:
    cmpi.w #$0308,$18(a0)
    bne.w CPZ1BatchExitObject
    move.b 1(a0),d0
    andi.b #$7F,d0
    cmpi.b #4,d0
    bne.w CPZ1BatchExitObject

    move.w $10(a0),d0
    beq.s .advanceY
    ext.l d0
    asl.l #8,d0
    add.l d0,8(a0)
.advanceY:
    move.w $12(a0),d0
    move.w d0,d1
    ext.l d0
    asl.l #8,d0
    add.l d0,$0C(a0)
    addi.w #$18,d1
    move.w d1,$12(a0)
    bne.s .soundCheck
    move.w $3A(a0),d0
    add.w $38(a0),d0
    move.w d0,8(a0)
.soundCheck:
    cmpi.w #$180,d1
    bne.s .bottomCheck
    move.w #$DA,d0
    jsr ($1578).l
.bottomCheck:
    move.w $30(a0),d0
    cmp.w $0C(a0),d0
    bhi.s .queueCheck
    move.w $34(a0),$12(a0)
    move.w $38(a0),8(a0)
    move.w #$DA,d0
    jsr ($1578).l

.queueCheck:
    tst.b 1(a0)
    bmi.s .queue
    move.w 8(a0),d0
    move.w d0,d1
    sub.w d2,d1
    cmpi.w #400,d1
    bhs.s .checkP2
    move.w $0C(a0),d1
    sub.w d3,d1
    andi.w #$7FF,d1
    cmpi.w #352,d1
    blo.s .queue
.checkP2:
    sub.w d4,d0
    cmpi.w #400,d0
    bhs.s .advance
    move.w $0C(a0),d1
    sub.w d5,d1
    andi.w #$7FF,d1
    cmpi.w #352,d1
    bhs.s .advance

.queue:
    cmpi.w #126,(a3)
    bhs.s .advance
    addq.w #2,(a3)
    move.w (a3),d0
    move.w a0,(a3,d0.w)

.advance:
    lea $40(a0),a0
    dbf d7,.continue
    rts
.continue:
    cmpa.w #$D000,a0
    bhs.s .leave
    cmpi.b #$1D,(a0)
    bne.s .leave
    cmpi.b #8,$24(a0)
    beq.w CPZ1AdvanceDrop
.leave:
    moveq #0,d0
    bra.w CPZ1DispatchScan

CPZ1BatchExitObject:
    moveq #$1D,d0
    bra.w CPZ1DispatchObject

CPZ1DispatchPlayer:
    cmpi.b #2,routine(a0)
    bne.w CPZ1DispatchObject
    cmpi.b #ObjID_Tails,d0
    beq.s .tails
    tst.w (Debug_placement_mode).w
    bne.w CPZ1DispatchObject
    jsr (CPZ1SonicControl).l
    bra.w CPZ1DispatchNext
.tails:
    cmpi.w #2,(Player_mode).w
    beq.w CPZ1DispatchObject
    jsr (CPZ1TailsControl).l
    bra.w CPZ1DispatchNext

    !org $2E3DA
    jmp (CPZ1StairContact).l

    !org $3E6E00
CPZ1Spring:
    cmpi.w #$0D00,($FFFFFE10).w
    bne.w .stock
    tst.w ($FFFFFFD8).w
    beq.w .stock
    moveq #0,d0
    move.b $24(a0),d0
    beq.w .dispatch
    cmpi.b #6,d0
    bhi.w .dispatch
    btst #0,d0
    bne.w .dispatch
    move.b $22(a0),d1
    andi.b #$78,d1
    bne.s .dispatch

    move.w 8(a0),d1
    subi.w #40,d1
    move.w ($FFFFB008).w,d2
    sub.w d1,d2
    cmpi.w #80,d2
    bhi.s .checkP2
    ; Solid radius + character radius + four pixels fits in +/-50.
    ; Include the same modulo-Y geometry and the separate horizontal boost.
    cmpi.b #32,($FFFFB016).w
    bhi.s .dispatch
    move.w ($FFFFB00C).w,d2
    sub.w $0C(a0),d2
    addi.w #50,d2
    andi.w #$7FF,d2
    cmpi.w #100,d2
    bls.s .dispatch
.checkP2:
    move.w ($FFFFB048).w,d2
    sub.w d1,d2
    cmpi.w #80,d2
    bhi.s .animate
    cmpi.b #32,($FFFFB056).w
    bhi.s .dispatch
    move.w ($FFFFB04C).w,d2
    sub.w $0C(a0),d2
    addi.w #50,d2
    andi.w #$7FF,d2
    cmpi.w #100,d2
    bls.s .dispatch
.animate:
    lea ($1CD60).l,a1
    jsr ($19C34).l
    jmp ($19A7E).l
.stock:
    moveq #0,d0
    move.b $24(a0),d0
.dispatch:
    jmp ($1C5AE).l

CPZ1StairContact:
    moveq #0,d1
    move.b $19(a0),d1
    addi.w #11,d1
    cmpi.w #$0D00,($FFFFFE10).w
    bne.s .stock
    tst.w ($FFFFFFD8).w
    beq.s .stock
    move.b $22(a0),d0
    andi.b #$78,d0
    bne.s .stock
    move.w d1,d2
    add.w d2,d2
    move.w 8(a0),d3
    sub.w d1,d3
    move.w ($FFFFB008).w,d0
    sub.w d3,d0
    cmp.w d2,d0
    bls.s .stock
    move.w ($FFFFB048).w,d0
    sub.w d3,d0
    cmp.w d2,d0
    bls.s .stock
    rts
.stock:
    jmp ($2E3E4).l

    !org $3EC480
; An idle monitor still animates and queues its sprite after two clear misses.
CPZ1MonitorCollision:
    cmpi.w #$0200,routine(a0)  ; routine 2, secondary routine 0
    bne.s .nativeRoutine
    move.b status(a0),d0
    andi.b #standing_mask|pushing_mask,d0
    bne.s .stock
    move.w x_pos(a0),d4
    lea (MainCharacter).w,a1
    bsr.s .couldTouch
    bcs.s .stock
    lea (Sidekick).w,a1
    bsr.s .couldTouch
    bcs.s .stock
    jmp (Obj26_Animate).l
.stock:
    jmp (SolidObject_Monitor).l
.nativeRoutine:
    jmp (Obj26).l
.couldTouch:
    move.w x_pos(a1),d0
    sub.w d4,d0
    addi.w #$1A,d0
    cmpi.w #$35,d0
    bcc.s .return
    moveq #0,d1
    move.b y_radius(a1),d1
    ext.w d1
    addi.w #$F,d1
    move.w y_pos(a1),d0
    sub.w y_pos(a0),d0
    addq.w #4,d0
    add.w d1,d0
    andi.w #$7FF,d0
    add.w d1,d1
    cmp.w d1,d0
.return:
    rts

    include "coop20s/arz_performance.asm"


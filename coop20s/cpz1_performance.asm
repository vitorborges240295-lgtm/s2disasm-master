    !org $3D7840
    jmp (CPZ1RingSAT).l

    !org $3E6700
CPZ1RingSAT:
    cmpi.w #$0D00,($FFFFFE10).w
    bne.w .stock
    tst.w ($FFFFFFD8).w
    beq.w .stock
    cmpi.b #32,d5
    bhs.w .return
    movem.l d6-d7/a5-a6,-(sp)
    move.w (a3),d0
    neg.w d0
    addi.w #128,d0
    movea.w d0,a5
    movea.w 4(a3),a6
    addi.w #120,d6
    moveq #0,d7
    move.b ($FFFFFEA3).w,d7
    lea .cells(pc),a1
.ring:
    tst.w (a0)
    bmi.s .next
    move.w 4(a0),d2
    sub.w a6,d2
    addq.w #8,d2
    andi.w #$7FF,d2
    cmpi.w #240,d2
    bhs.s .next
    move.w 2(a0),d3
    add.w a5,d3
    move.w d3,d0
    subi.w #120,d0
    cmpi.w #336,d0
    bhs.s .next
    moveq #0,d1
    move.b 1(a0),d1
    bne.s .frame
    move.b d7,d1
.frame:
    cmpi.w #7,d1
    bhi.s .invalidFrame
    add.w d6,d2
    move.w d2,(a2)+
    move.b .shape(pc,d1.w),d4
    move.b d4,(a2)+
    addq.b #1,d4
    addq.b #1,d5
    move.b d5,(a2)+
    lsl.w #2,d1
    move.l (a1,d1.w),d0
    add.w d3,d0
    move.l d0,(a2)+
    cmpi.b #32,d5
    bhs.s .full
.next:
    addq.w #6,a0
    cmpa.l a0,a4
    bne.s .ring
.done:
    movem.l (sp)+,d6-d7/a5-a6
.return:
    rts
.full:
    addq.w #6,a0
    bra.s .done
.invalidFrame:
    movem.l (sp)+,d6-d7/a5-a6
    jmp ($1AAE0).l
.stock:
    movem.l d7/a5-a6,-(sp)
    move.w (a3),d0
    jmp ($3D7846).l
.shape:
    dc.b 4,4,0,4,4,4,4,4
.cells:
    dc.w $235E,-8,$2360,-8,$2362,-4,$2B60,-8
    dc.w $2363,-8,$3B63,-8,$2B63,-8,$3363,-8

    !org $2728C
    jmp (CPZ1_MoveDroplet).l

    !org $272E8
    jmp (CPZ1_QueueDroplet).l

    !org $3E6500
CPZ1_MoveDroplet:
    cmpi.w #$0D00,($FFFFFE10).w
    bne.s .stock
    tst.w ($FFFFFFD8).w
    beq.s .stock
    ; The corridor form usually moves vertically. Preserve X motion if
    ; a nonzero velocity was supplied and keep the subpixel accumulation.
    move.w $10(a0),d0
    beq.s .advanceY
    ext.l d0
    asl.l #8,d0
    add.l d0,8(a0)
.advanceY:
    move.w $12(a0),d0
    ext.l d0
    asl.l #8,d0
    add.l d0,$0C(a0)
    addi.w #$18,$12(a0)
    bne.s .soundCheck
    move.w $3A(a0),d0
    add.w $38(a0),d0
    move.w d0,8(a0)
.soundCheck:
    cmpi.w #$180,$12(a0)
    bne.s .bottomCheck
    move.w #$DA,d0
    jsr ($1578).l
.bottomCheck:
    move.w $30(a0),d0
    cmp.w $0C(a0),d0
    bhi.s CPZ1_QueueDroplet
    move.w $34(a0),$12(a0)
    move.w $38(a0),8(a0)
    move.w #$DA,d0
    jsr ($1578).l
    bra.s CPZ1_QueueDroplet
.stock:
    jsr ($272FA).l
    addi.w #$18,$12(a0)
    jmp ($27296).l

CPZ1_QueueDroplet:
    cmpi.w #$0D00,($FFFFFE10).w
    bne.s .stock
    tst.w ($FFFFFFD8).w
    beq.s .stock
    cmpi.b #$0C,($FFFFF600).w
    bne.s .stock
    cmpi.w #$0308,$18(a0)
    bne.s .stock
    cmpa.w #$B400,a0
    blo.s .stock
    cmpa.w #$D000,a0
    bhs.s .stock
    cmpi.b #4,1(a0)
    beq.s .inWorld
    cmpi.b #$84,1(a0)
    beq.s .queue
.stock:
    jmp ($19A7E).l

.inWorld:
    move.w ($FFFFFE08).w,d0
    or.b ($FFFFF7AA).w,d0
    or.b ($FFFFFF60).w,d0
    or.b ($FFFFF623).w,d0
    or.b ($FFFFF72C).w,d0
    tst.w d0
    bne.s .queue
    ; Match the recovered DisplaySprite culling margins for radius 8.
    move.w 8(a0),d0
    sub.w ($FFFFEE00).w,d0
    addi.w #40,d0
    cmpi.w #400,d0
    bhs.s .checkP2
    move.w $0C(a0),d0
    sub.w ($FFFFEE04).w,d0
    addi.w #64,d0
    andi.w #$7FF,d0
    cmpi.w #352,d0
    blo.s .queue
.checkP2:
    move.w 8(a0),d0
    sub.w ($FFFFEE20).w,d0
    addi.w #40,d0
    cmpi.w #400,d0
    bhs.s .done
    move.w $0C(a0),d0
    sub.w ($FFFFEE24).w,d0
    addi.w #64,d0
    andi.w #$7FF,d0
    cmpi.w #352,d0
    bhs.s .done
.queue:
    lea ($FFFFAD80).w,a1
    cmpi.w #126,(a1)
    bhs.s .done
    addq.w #2,(a1)
    adda.w (a1),a1
    move.w a0,(a1)
.done:
    rts

; CPZ1 is dry and uses the fixed split. Reuse the dormant water IRQ shadow
; bytes, which level initialization clears. All other zones use stock timing.
CPZ1SATState equ CPZ16HD_NextTop
CPZ1VIntStamp equ CPZ16HD_NextSplit
CPZ1TopReady equ 1
CPZ1TopShown equ 2
CPZ1FrameShown equ 3

    !org $3EE100
CPZ1ArmTopVInt:
    ; P1's SAT has already received its terminator. P2 still renders to
    ; the back page, regardless of whether VInt runs before it is done.
    cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
    bne.s .stock
    tst.w (Two_player_mode).w
    beq.s .stock
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .stock
    tst.b (Level_started_flag).w
    beq.s .stock
    tst.b (Teleport_flag).w
    bne.s .stock
    tst.w (Game_paused).w
    bne.s .stock
    tst.b (Vint_routine).w
    bne.s .stock
    ; Signpost face artwork uses a shared upload. Keep its original timing.
    cmpi.w #$2500,(Camera_X_pos).w
    bhs.s .stock
    cmpi.w #$2500,(Camera_X_pos_P2).w
    bhs.s .stock
    move.b #CPZ1TopReady,(CPZ1SATState).w
    move.b #VintID_CPZ1,(Vint_routine).w
.stock:
    jmp (SatBottomBackStock17M).l

CPZ1VIntCommitSAT:
    cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
    bne.s .stock
    cmpi.b #CPZ1TopReady,(CPZ1SATState).w
    bne.s .stock
    move.b (Vint_runcount+3).w,(CPZ1VIntStamp).w
    tst.b (SatPending17M).w
    bne.s .full
    move.b #CPZ1TopShown,(CPZ1SATState).w
    ; VInt masks HInt. Select the finished top of the back page only for
    ; this transfer, then restore the page that P2 is still writing against.
    not.b (SatPage17M).w
    jsr ($3151E6).l
    not.b (SatPage17M).w
    rts
.full:
    move.b #CPZ1FrameShown,(CPZ1SATState).w
.stock:
    jmp ($3151E6).l

CPZ1PublishSpritesAndLoadObjects:
    cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
    bne.w .loadObjects
    move.w sr,-(sp)
    ori.w #$700,sr
    cmpi.b #CPZ1TopShown,(CPZ1SATState).w
    bne.s .armPaired
    tst.b (SatPending17M).w
    beq.s .resume
    ; The completed lower SAT can now be read at HInt. Start the next
    ; logic update against the other RAM page without overwriting either.
    clr.b (SatPending17M).w
    not.b (SatPage17M).w
    move.b #CPZ1FrameShown,(CPZ1SATState).w
    bra.s .resume
.armPaired:
    ; Near the signpost, wait until both SATs and both face codes are
    ; complete. VInt can still publish the pair before object loading ends.
    tst.b (CPZ1SATState).w
    bne.s .resume
    tst.b (SatPending17M).w
    beq.s .resume
    tst.b (Vint_routine).w
    bne.s .resume
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .resume
    tst.b (Level_started_flag).w
    beq.s .resume
    tst.b (Teleport_flag).w
    bne.s .resume
    tst.w (Game_paused).w
    bne.s .resume
    cmpi.w #$2500,(Camera_X_pos).w
    bhs.s .ready
    cmpi.w #$2500,(Camera_X_pos_P2).w
    blo.s .resume
.ready:
    move.b #CPZ1TopReady,(CPZ1SATState).w
    move.b #VintID_CPZ1,(Vint_routine).w
.resume:
    move.w (sp)+,sr
    tst.b (CPZ1OscPending).w
    beq.s .loadObjects
    clr.b (CPZ1OscPending).w
    movem.l d0-d4/a1-a2,-(sp)
    jsr (OscillateNumDo).l
    movem.l (sp)+,d0-d4/a1-a2
.loadObjects:
    jmp (ObjectsManager).l

CPZ1WaitForLevelVInt:
    cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
    bne.s .stock
    tst.w (Two_player_mode).w
    beq.s .stock
    cmpi.b #CPZ1TopReady,(CPZ1SATState).w
    bne.s .checkServed
    jsr (CPZ1StartPrefetch).l
    bcc.s .checkServed
    move #$2300,sr
    rts
.checkServed:
    move.w sr,-(sp)
    ori.w #$700,sr
    cmpi.b #CPZ1FrameShown,(CPZ1SATState).w
    bne.s .wait
    move.l d0,-(sp)
    move.b (CPZ1VIntStamp).w,d0
    addq.b #1,d0
    cmp.b (Vint_runcount+3).w,d0
    movem.l (sp)+,d0
    bne.s .wait
    clr.b (CPZ1SATState).w
    addq.l #2,sp
    move #$2300,sr
    rts
.wait:
    clr.b (CPZ1SATState).w
    addq.l #2,sp
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .stock
    tst.b (Level_started_flag).w
    beq.s .stock
    tst.b (Teleport_timer).w
    bne.s .stock
    tst.w (Game_paused).w
    bne.s .stock
    move.b #VintID_CPZ1,(Vint_routine).w
    jmp (WaitForVint).l
.stock:
    move.b #VintID_Level,(Vint_routine).w
    jmp (WaitForVint).l

; CPZ1 uses only the 224 entries before this unused HScroll tail.
CPZ1OscPending equ Horiz_Scroll_Buf+$3D0

    !org CPZUnloadOwners18X
    jmp (CPZ1UnloadOwners).l
    nop

    !org $3EC300
; Build a bitset of the six wanted sectors once per sector update. Each
; object still unloads in the original slot order with the original cleanup.
CPZ1UnloadOwners:
    cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
    beq.s .indexSectors
    cmpi.w #chemical_plant_zone_act_2,(Current_ZoneAndAct).w
    bne.w .stock
.indexSectors:
    movem.l d4-d5,-(sp)
    lea (Player_1_loaded_object_blocks).w,a0
    moveq #0,d4
    moveq #0,d5
    moveq #5,d7
    moveq #0,d6
.wanted:
    move.b (a0)+,d6
    cmpi.b #64,d6
    bhs.w .restoreStock
    btst #5,d6
    bne.s .upperSector
    bset d6,d4
    bra.s .nextSector
.upperSector:
    bset d6,d5
.nextSector:
    dbf d7,.wanted

    lea (Dynamic_Object_RAM).w,a1
    lea (CPZOwnerA18X+$28).w,a3
    lea (Object_Respawn_Table).w,a2
    moveq #((CPZPoolEnd18X-Dynamic_Object_RAM)/object_size)-1,d7
.loop:
    moveq #0,d6
    move.b (a3),d6
    beq.w .next
    tst.b id(a1)
    beq.w .clearTag
    subq.b #1,d6
    cmpi.b #64,d6
    bhs.s .outOfRange
    btst #5,d6
    bne.s .upperCheck
    btst d6,d4
    bne.s .next
    bra.s .outside
.upperCheck:
    btst d6,d5
    bne.s .next
    bra.s .outside
.outOfRange:
    jsr (CPZSectorWanted18X).l
    beq.s .next
.outside:
    ; A tube stays loaded until both travellers have finished using it.
    cmpi.b #ObjID_CPZSpinTube,id(a1)
    bne.s .remove
    move.b objoff_2C(a1),d0
    cmpi.b #2,d0
    beq.s .pin
    cmpi.b #4,d0
    beq.s .pin
    move.b objoff_36(a1),d0
    cmpi.b #2,d0
    beq.s .pin
    cmpi.b #4,d0
    bne.s .remove
.pin:
    st.b (CPZRetry18X).w
    bra.s .next
.remove:
    jsr (CPZReleaseOwner18X).l
    moveq #0,d0
    move.b respawn_index(a1),d0
    beq.s .erase
    bclr #7,2(a2,d0.w)
.erase:
    movea.l a1,a0
    moveq #0,d0
    moveq #15,d1
.clearSlot:
    move.l d0,(a0)+
    dbf d1,.clearSlot
.clearTag:
    clr.b (a3)
.next:
    lea next_object(a1),a1
    addq.w #1,a3
    move.w a3,d0
    andi.w #$3F,d0
    bne.s .advance
    lea $28(a3),a3
.advance:
    dbf d7,.loop
    movem.l (sp)+,d4-d5
    rts
.restoreStock:
    movem.l (sp)+,d4-d5
.stock:
    lea (Dynamic_Object_RAM).w,a1
    lea (CPZOwnerA18X+$28).w,a3
    jmp (CPZUnloadOwners18X+8).l


; Index CPZ1 placements in the scratch space after level object RAM.
; CPZ2 scans the ROM list: its sprite renderer uses that scratch space.
CPZ1SectorIndex equ LevelOnly_Object_RAM_End
CPZ1SectorIndexReady equ CPZ1SectorIndex+64*4
CPZ1SectorIndexSignature equ $43505A31

    !org CPZSectorCursor18X
    jmp (CPZ1SectorCursor).l

    !org $3F6200
CPZ1SectorCursor:
    lea (Objects_CPZ1_2P_16FW).l,a6
    tst.b (Current_Act).w
    bne.s .stock
    moveq #0,d0
    move.b d6,d0
    cmpi.w #64,d0
    bhs.s .scanStock
    cmpi.l #CPZ1SectorIndexSignature,(CPZ1SectorIndexReady).w
    beq.s .indexed
    bsr.s CPZ1MakeSectorIndex
.indexed:
    lea (CPZ1SectorIndex).w,a1
    lsl.w #2,d0
    move.w (a1,d0.w),(a2)
    bmi.s .done
    move.w 2(a1,d0.w),2(a2)
.done:
    rts
.stock:
    jmp (CPZSectorCursor18X+6).l
.scanStock:
    jmp (CPZSectorCursor18X.list).l

CPZ1MakeSectorIndex:
    movem.l d0-d3/a0-a1,-(sp)
    lea (CPZ1SectorIndex).w,a0
    moveq #-1,d1
    moveq #63,d0
.blank:
    move.l d1,(a0)+
    dbf d0,.blank
    lea (CPZ1SectorIndex).w,a0
    movea.l a6,a1
    moveq #1,d2
    moveq #0,d3
.entry:
    cmpi.w #$FFFF,(a1)
    beq.s .ready
    moveq #0,d0
    move.b (a1),d0
    cmp.b d1,d0
    beq.s .next
    move.b d0,d1
    cmpi.w #64,d0
    bhs.s .next
    lsl.w #2,d0
    move.w d3,(a0,d0.w)
    move.w d2,2(a0,d0.w)
.next:
    tst.b 2(a1)
    bpl.s .advance
    addq.w #1,d2
.advance:
    addq.w #6,d3
    addq.w #6,a1
    bra.s .entry
.ready:
    tst.b (Current_Act).w
    bne.s .restore
    move.l #CPZ1SectorIndexSignature,(CPZ1SectorIndexReady).w
.restore:
    movem.l (sp)+,d0-d3/a0-a1
    rts

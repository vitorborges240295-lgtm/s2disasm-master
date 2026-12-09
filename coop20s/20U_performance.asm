; 20U: preserve the 20T overlay layout. New routines only in free ROM.
    !org Obj24
    jmp (Coop20U_Bubbles).l
    !org Obj83_Main
    jmp (Coop20U_Rotate).l
    !org CPZScanFree18X
    jmp (Coop20U_Allocate).l
    !org Coop20U_SplitPaletteHook
    jmp (Coop20U_SplitPaletteDMA).l

    !org $3DA000
; Only decorative Obj24 children (subtype 0/1). Generators, breath bubbles,
; 1P and other subtypes always follow the original code.
Coop20U_Bubbles:
    tst.w (Two_player_mode).w
    beq.s .stock
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .stock
    cmpi.b #1,subtype(a0)
    bhi.s .stock
    tst.b objoff_2E(a0) ; never cull an active breathing bubble
    bne.s .stock
    move.w x_pos(a0),d0
    sub.w (Camera_X_pos).w,d0
    addi.w #64,d0
    cmpi.w #448,d0
    bhi.s .second
    move.w y_pos(a0),d0
    sub.w (Camera_Y_pos).w,d0
    addi.w #64,d0
    andi.w #$7FF,d0
    cmpi.w #240,d0
    bls.s .stock
.second:
    move.w x_pos(a0),d0
    sub.w (Camera_X_pos_P2).w,d0
    addi.w #64,d0
    cmpi.w #448,d0
    bhi.s .delete
    move.w y_pos(a0),d0
    sub.w (Camera_Y_pos_P2).w,d0
    addi.w #64,d0
    andi.w #$7FF,d0
    cmpi.w #240,d0
    bls.s .stock
.delete:
    jmp (DeleteObject).l
.stock:
    moveq #0,d0
    move.b routine(a0),d0
    jmp (Obj24+6).l

; Same pool, order and failure status; fuse test + loop branch.
Coop20U_Allocate:
.loop:
    tst.b id(a1)
    lea next_object(a1),a1
    dbeq d0,.loop
    bne.s .fail
    lea -next_object(a1),a1
    rts
.fail:
    moveq #1,d0
    rts

; Only the split divider: display is already off and Z80 bus acquired.
; Keep waterline CRAM CPU writes and IRQ timing unchanged.
Coop20U_SplitPaletteDMA:
    cmpa.w #Underwater_palette,a0
    beq.s .under
    dma68kToVDP Normal_palette,$0000,palette_line_size*4,CRAM
    bra.s .done
.under:
    dma68kToVDP Underwater_palette,$0000,palette_line_size*4,CRAM
.done:
    jmp (Coop20U_SplitPaletteReturn).l

; Coordinates are taken from the stock sine table and original fixed-point
; accumulator. All 12 positions remain exact. Keep original collision path.
Coop20U_WriteChain macro
    move.w (a3)+,d5
    move.w (a3)+,d4
    add.w d3,d5
    add.w d2,d4
    move.w d5,(a2)+
    move.w d4,(a2)+
    addq.w #next_subspr-4,a2
    endm
Coop20U_WritePlatform macro ptr
    move.w (a3)+,d5
    move.w (a3)+,d4
    add.w d3,d5
    add.w d2,d4
    movea.l ptr(a0),a1
    move.w d5,x_pos(a1)
    move.w d4,y_pos(a1)
    endm
Coop20U_Rotate:
    move.w x_pos(a0),-(sp)
    moveq #0,d0
    tst.w (Two_player_mode).w
    bne.s .fast
    jmp (Obj83_Main+6).l
.fast:
    move.l a3,-(sp)
    move.w Obj83_speed(a0),d0
    add.w d0,angle(a0)
    moveq #0,d0
    move.b angle(a0),d0
    lsl.w #6,d0
    lea (Coop20U_ChainTable).l,a3
    adda.w d0,a3
    move.w Obj83_initial_y_pos(a0),d2
    move.w Obj83_initial_x_pos(a0),d3
    movea.l Obj83_childobjptr_chains(a0),a1
    lea subspr_data(a1),a2
    move.w (a3)+,d5
    move.w (a3)+,d4
    add.w d3,d5
    add.w d2,d4
    move.w d5,x_pos(a1)
    move.w d4,y_pos(a1)
    rept 2
    Coop20U_WriteChain
    endm
    move.w (a3)+,d5
    move.w (a3)+,d4
    add.w d3,d5
    add.w d2,d4
    move.w d5,x_pos(a0)
    move.w d4,y_pos(a0)
    rept 3
    Coop20U_WriteChain
    endm
    Coop20U_WritePlatform Obj83_childobjptr_platform2
    rept 3
    Coop20U_WriteChain
    endm
    Coop20U_WritePlatform Obj83_childobjptr_platform3
    move.l (sp)+,a3
    moveq #-1,d6
    jmp (Coop20U_Obj83Collision).l
    even
Coop20U_ChainTable:
    BINCLUDE "coop20s/20U_obj83_table.bin"
    even
Coop20U_End:
    if Coop20U_End>$3E0000
        error "20U exceeds free ROM"
    endif
    shared Obj24,Obj83_Main,CPZScanFree18X,Coop20U_SplitPaletteHook,Coop20U_SplitPaletteReturn,Coop20U_Obj83Collision
    shared Coop20U_Bubbles,Coop20U_Rotate,Coop20U_Allocate,Coop20U_SplitPaletteDMA,Coop20U_ChainTable,Coop20U_End

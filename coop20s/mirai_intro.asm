; Cold/soft boot only. No game-mode slot or persistent RAM is consumed.
; Original VDP state is restored before the existing SEGA screen.
    !org $3DFB00
MiraiBoot:
    jsr (JoypadInit).l
    move #$2700,sr
    lea (VDP_control_port).l,a6
    move.w #$8114,(a6) ; display and VINT off
    move.l #vdpComm($200,VRAM,WRITE),(a6)
    lea (ArtNem_FontStuff).l,a0
    jsr (NemDec).l
    lea (VDP_data_port).l,a5
    lea (VDP_control_port).l,a6
    move.l #vdpComm($D00,VRAM,WRITE),(a6) ; $68-$6A: punctuation
    lea (MiraiPunctuation).l,a0
    moveq #23,d0
.punct:
    move.l (a0)+,(a5)
    dbf d0,.punct
    lea (Chunk_Table).l,a1
    lea (MapEng_MenuBack).l,a0
    move.w #$6000,d0
    jsr (EniDec).l
    lea (Chunk_Table).l,a1
    move.l #vdpComm($E000,VRAM,WRITE),d0
    moveq #39,d1
    moveq #27,d2
    jsr (PlaneMapToVRAM_H40).l
    lea (VDP_data_port).l,a5
    lea (VDP_control_port).l,a6
    lea (MiraiText).l,a2
.line:
    moveq #0,d0
    move.b (a2)+,d0
    bmi.s .textdone
    lsl.w #7,d0
    addi.w #$C002,d0
    jsr (sub_B29E).l
    move.l d0,(a6)
    bsr.w MiraiDrawLine
    bra.s .line
.textdone:
    bsr.w MiraiShowPrompt
    moveq #0,d5
    bsr.w MiraiLoadBG
    move.w #$8154,(a6) ; display on, poll VBlank ourselves
    moveq #0,d6
.fadein:
    bsr.w MiraiWaitVBlank
    bsr.w MiraiPalette
    addq.w #2,d6
    cmpi.w #16,d6
    bne.s .fadein
    jsr (ReadJoypads).l ; seed held state (do not dismiss with a held button)
    move.w #199,d6
    moveq #0,d7
.wait:
    bsr.w MiraiWaitVBlank
    jsr (ReadJoypads).l
    move.b (Ctrl_1_Press).w,d0
    or.b (Ctrl_2_Press).w,d0
    bne.s .dismiss
    addq.w #1,d7
    move.w d7,d0
    andi.w #31,d0
    bne.s .bg
    btst #5,d7
    bne.s .hide
    bsr.w MiraiShowPrompt
    bra.s .bg
.hide:
    move.l #vdpComm($C000+26*$80+5*2,VRAM,WRITE),(a6)
    moveq #28,d0
.blank:
    move.w #0,(a5)
    dbf d0,.blank
.bg:
    subq.w #1,d6
    bpl.s .wait
    addq.w #1,d5
    cmpi.w #6,d5
    blo.s .next
    moveq #0,d5
.next:
    bsr.w MiraiLoadBG
    moveq #5,d6
    tst.w d5
    beq.s .hold
    cmpi.w #3,d5
    bne.s .wait
.hold:
    move.w #199,d6
    bra.s .wait
.dismiss:
    moveq #14,d6
.fadeout:
    bsr.w MiraiWaitVBlank
    bsr.w MiraiPalette
    subq.w #2,d6
    bpl.s .fadeout
    move.w #$8114,(a6)
    jsr (VDPSetupGame).l
    ; Restore boot scratch RAM used by the 40x28 Enigma plane map.
    lea (Chunk_Table).l,a0
    moveq #0,d0
    move.w #559,d1
.clearMap:
    move.l d0,(a0)+
    dbf d1,.clearMap
    clr.b (Ctrl_1_Press).w
    clr.b (Ctrl_2_Press).w
    move.b #GameModeID_SegaScreen,(Game_Mode).w
    rts

MiraiWaitVBlank:
.end:
    move.w (a6),d0
    btst #3,d0
    bne.s .end
.start:
    move.w (a6),d0
    btst #3,d0
    beq.s .start
    rts

MiraiDrawLine:
    moveq #0,d0
.draw:
    move.b (a2)+,d0
    bmi.s .end
    move.w d0,(a5)
    bra.s .draw
.end:
    rts
MiraiShowPrompt:
    move.l #vdpComm($C000+26*$80+5*2,VRAM,WRITE),(a6)
    lea (MiraiPrompt).l,a2
    bra.s MiraiDrawLine

MiraiLoadBG:
    lea (MiraiBGFrames).l,a0
    moveq #0,d0
    move.b (a0,d5.w),d0
    lsl.w #5,d0
    lea (ArtUnc_MenuBack).l,a0
    adda.w d0,a0
    move.l #vdpComm($20,VRAM,WRITE),(a6)
    moveq #79,d0
.copy:
    move.l (a0)+,(a5)
    dbf d0,.copy
    rts
MiraiBGFrames:
    dc.b 0,10,20,30,20,10
    even

; Each RGB component is capped at d6 (0,2,...14). Same colors as
; the original menu at full brightness; no palette state leaks into SEGA.
MiraiPalette:
    lea (Pal_Menu).l,a0
    move.l #vdpComm(0,CRAM,WRITE),(a6)
    moveq #63,d4
.color:
    move.w (a0)+,d0
    moveq #0,d3
    moveq #2,d2
.channel:
    move.w d0,d1
    andi.w #$E,d1
    cmp.w d6,d1
    bls.s .ok
    move.w d6,d1
.ok:
    ror.w #4,d3
    or.w d1,d3
    lsr.w #4,d0
    dbf d2,.channel
    rol.w #8,d3
    ; after three rotations: R at bits 8..11, G at 12..15,
    ; B at 0..3; rol 8 puts R at 0, G at 4, B at 8.
    move.w d3,(a5)
    dbf d4,.color
    rts

MiraiPunctuation:
    BINCLUDE "coop20s/mirai_punctuation.bin"
    even
; Original credit font, except the I uses one complete outlined tile.
MiraiCompanyPtrs:
    dc.l MiraiCompanyText
    dc.w $C000+11*$80+4*2
    dc.l MiraiPresentsText
    dc.w $C000+15*$80+12*2
    dc.w -1
MiraiCompanyText:
    dc.b $05,$03,$04,$16,$17,$28,$29,$09,$0A,$00,$18,$19,$11,$22,$23,$01,$02,$11,$00,$05,$06,$1C,$1D,$18,$19,$1E,$1F,$01,$02,$1A,$1B,$30,$31,$FF
MiraiPresentsText:
    dc.b $05,$1E,$1F,$22,$23,$09,$0A,$24,$25,$09,$0A,$1A,$1B,$26,$27,$24,$25,$FF
    even
    if *>$3E0000
        error "Mirai intro exceeds reserve"
    endif
    include "coop20s/mirai_text.asm"

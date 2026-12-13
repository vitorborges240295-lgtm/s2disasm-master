; Emit the original HUD number mappings directly in Hill Top 2P.
; Keep the original flash selection, digit DMA and face routines.
    !org $47DA0
    jmp (HTZHUDTopNumbers).l
    nop
    !org $47F0E
    jmp (HTZHUDBottomNumbers).l
    nop

HTZHUDAppend macro value
    addq.b #1,d0
    move.l d0,(a2)+
    move.l value,(a2)+
    endm

HTZHUDNumbers macro viewport,minute,second,rings,resume,face
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.w .stock
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.w .stock
    tst.w (Two_player_mode).w
    beq.w .stock
    cmpi.b #71,d5
    bhi.w .stock
    cmpi.w #3,d1
    bhi.w .stock
    moveq #0,d7
    move.b (minute).w,d7
    cmpi.b #9,d7
    bhi.w .stock
    moveq #0,d6
    move.b (second).w,d6
    cmpi.b #59,d6
    bhi.w .stock
    moveq #0,d4
    move.w (rings).w,d4
    cmpi.w #99,d4
    bhi.w .stock

    lsl.w #4,d1
    lea (HTZHUDTextTiles).l,a3
    lea (a3,d1.w),a1
    move.l #((spriteScreenPositionY2P(screen_height/2+24)+viewport-128)<<16)|$0C00,d0
    move.b d5,d0
    HTZHUDAppend (a1)+
    addi.l #$00100000,d0
    HTZHUDAppend (a1)+
    andi.w #$00FF,d0
    HTZHUDAppend (a1)+
    move.b d0,d5

    lea (HTZHUDTwoDigits).l,a3
    move.l #(spriteScreenPositionY2P(screen_height/2-104)+viewport)<<16,d0
    move.b d5,d0
    addi.w #make_art_tile_2p(ArtTile_Art_HUD_Numbers_2P,0,1)+$2000,d7
    swap d7
    move.w #spriteScreenPositionX(56),d7
    HTZHUDAppend d7
    HTZHUDAppend #((make_art_tile_2p(ArtTile_Art_HUD_Numbers_2P,0,1)+$200A)<<16)|spriteScreenPositionX(64)
    lsl.w #3,d6
    lea (a3,d6.w),a1
    HTZHUDAppend (a1)+
    HTZHUDAppend (a1)+
    move.b d0,d5

    move.l #(spriteScreenPositionY2P(screen_height/2-88)+viewport)<<16,d0
    move.b d5,d0
    lsl.w #3,d4
    lea (a3,d4.w),a1
    cmpi.w #10*8,d4
    blo.s .onesOnly
    HTZHUDAppend (a1)+
    bra.s .ones
.onesOnly:
    addq.l #4,a1
.ones:
    HTZHUDAppend (a1)+
    move.b d0,d5
    ; Stock DrawSprite_2P_Loop replaces only the low byte of d4.
    ; Clear the ring-table index before it is reused for sprite size.
    moveq #0,d4
    jmp (face).l

.stock:
    moveq #0,d4
    move.w #spriteScreenPositionX(16),d3
    move.w #spriteScreenPositionY2P(screen_height/2+24)+viewport,d2
    jmp (resume).l
    endm

    !org $3EE900
HTZHUDTopNumbers:
    HTZHUDNumbers 0,Timer_minute,Timer_second,Ring_count,$47DA8,$47E1A
HTZHUDBottomNumbers:
    HTZHUDNumbers screen_height,Timer_minute_2P,Timer_second_2P,Ring_count_2P,$47F16,$47F88
HTZHUDTextTiles:
    ; Native text frames 0–3, with the original flash palettes.
    dc.w $A36D,$0090,$A369,$0090,$A365,$00B0,0,0
    dc.w $A36D,$0090,$8369,$0090,$8365,$00B0,0,0
    dc.w $836D,$0090,$A369,$0090,$A365,$00B0,0,0
    dc.w $836D,$0090,$8369,$0090,$8365,$00B0,0,0
HTZHUDTwoDigits:
    ; Fixed X positions include the omitted hundreds slot.
HTZHUDDigitArt equ make_art_tile_2p(ArtTile_Art_HUD_Numbers_2P,0,1)+$2000
HTZHUDPairValue := 0
    rept 100
    dc.l ((HTZHUDDigitArt+HTZHUDPairValue/10)<<16)|spriteScreenPositionX(72)
    dc.l ((HTZHUDDigitArt+HTZHUDPairValue-10*(HTZHUDPairValue/10))<<16)|spriteScreenPositionX(80)
HTZHUDPairValue := HTZHUDPairValue+1
    endm
    if *>$3EEE80
        error "Hill Top HUD number table exceeds reserved ROM"
    endif

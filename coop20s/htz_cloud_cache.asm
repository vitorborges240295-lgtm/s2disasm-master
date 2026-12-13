; Both 2P Hill Top acts use the same sixteen cloud row offsets. Reuse the
; prepared bytes when these inputs have not moved. Keep the original
; transfer queue, graphics destination and animation-counter handling.
HTZCloudOffsets equ TempArray_LayerDef+$1C0
HTZCloudValid equ TempArray_LayerDef+$1E0

    !org Dynamic_HTZ.doCloudArt
    jmp (HTZCloudCache).l

    !org $3EBA00
HTZCloudCache:
    tst.w (Two_player_mode).w
    beq.s .native
    cmpi.b #hill_top_zone,(Current_Zone).w
    bne.s .native
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .invalidate
    tst.b (Level_started_flag).w
    beq.s .invalidate
    tst.b (HTZCloudValid).w
    beq.s .newCloud
    lea (TempArray_LayerDef).w,a0
    lea (HTZCloudOffsets).w,a1
    rept 8
    cmpm.l (a0)+,(a1)+
    bne.s .newCloud
    endm
.cached:
    move.l a2,-(sp)
    jmp (Dynamic_HTZ.done).l
.newCloud:
    lea (TempArray_LayerDef).w,a0
    lea (HTZCloudOffsets).w,a1
    rept 8
    move.l (a0)+,(a1)+
    endm
    st.b (HTZCloudValid).w
    bra.s .native
.invalidate:
    clr.b (HTZCloudValid).w
.native:
    lea (TempArray_LayerDef).w,a1
    move.w (Camera_X_pos).w,d2
    jmp (Dynamic_HTZ.doCloudArt+8).l

HTZCloudCacheHit equ HTZCloudCache.cached
HTZCloudPhaseStart equ Dynamic_HTZ.doCloudArt
HTZCloudPhaseEnd equ Dynamic_Normal.customCounters
    shared HTZCloudOffsets,HTZCloudCacheHit,HTZCloudPhaseStart,HTZCloudPhaseEnd

    if *>$3EBB00
        error "Hill Top cloud cache exceeds reserved ROM"
    endif

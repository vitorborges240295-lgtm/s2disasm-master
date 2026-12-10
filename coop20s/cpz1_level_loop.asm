; Enter the cooperative CPZ1 loop once per load. Other acts retain the
; original main loop and the original sprite divider entry each frame.
    !org $48EE
    jmp (CoopSelectMainLoop).l

    !org $3F5F00
CoopSelectMainLoop:
    cmpi.b #oil_ocean_zone,(Current_Zone).w
    bne.s .checkCPZ1
    tst.w (Two_player_mode).w
    beq.s .stock
    jsr (OOZ2P_RestoreForegroundPNT16PC).l
    bra.s .stock
.checkCPZ1:
    cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
    bne.s .checkCPZ2
    tst.w (Two_player_mode).w
    beq.s .stock
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .stock
    clr.l (CPZ1JumpPending).w
    bra.w CPZ1LevelLoop
.stock:
    jmp (Level_MainLoop).l
.checkCPZ2:
    cmpi.w #chemical_plant_zone_act_2,(Current_ZoneAndAct).w
    bne.s .stock
    tst.w (Two_player_mode).w
    beq.s .stock
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .stock
    jmp (CPZ2PilotEnter).l

CPZ1FinishTopSprites:
    jsr (CoopSuperHudLast16ZX).l
    bhs.s .full
    move.l #0,(a2)
    bra.s .ready
.full:
    move.b #0,-5(a2)
.ready:
    jmp (CPZ1ArmTopVInt).l

    !org $3F6000
CPZ1LevelLoop:
    jsr (CPZ1PauseWithLatch).l
    jsr (CPZ1WaitForLevelVInt).l
    tst.l (CPZ1JumpPending).w
    beq.s .inputReady
    jsr (CPZ1ApplyJumpPresses).l
.inputReady:
    addq.w #1,(Level_frame_counter).w
    jsr ($314B5C).l
    jsr (MoveSonicInDemo).l
    jsr (WaterEffects).l
    jsr (RunObjects).l
    jmp (CPZ1WaitForPrefetchedVInt).l

CPZ1LevelAfterInactiveCheck:
    jsr (CPZ1DeformActiveCamera).l
    jsr (UpdateWaterSurface).l
    jsr (RingsManager).l
    jsr (CPZ1PrefetchBeforeArt).l
    jsr (RunPLC_RAM).l
    st.b (CPZ1OscPending).w
    jsr (ChangeRingFrame).l
    jsr (CheckLoadSignpostArt).l
    jsr (BuildSprites).l
    jsr (CPZ1PublishSpritesAndLoadObjects).l
    jmp (CPZ1LevelUpdateComplete).l

    !org $3F6100
CPZ1LevelUpdateComplete:
    cmpi.b #GameModeID_Level,(Game_Mode).w
    beq.w CPZ1LevelLoop
    rts

    !org $3F6300
; Reuse the recovered ordinary split-camera handler when none of the
; CPZ checkpoint-return or special camera modes can override native scroll.
CPZ1DeformActiveCamera:
    tst.b (Deform_lock).w
    bne.s .stock
    cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
    bne.s .stock
    tst.w (Two_player_mode).w
    beq.s .stock
    cmpi.b #GameModeID_Level,(Game_Mode).w
    bne.s .stock
    tst.b (Level_started_flag).w
    beq.s .stock
    tst.b ($FFFFF730).w
    bne.s .stock
    tst.b (Teleport_flag).w
    bne.s .stock
    tst.b ($FFFFFF60).w
    bne.s .stock
    tst.w (Player_mode).w
    bne.s .stock
    tst.w (Debug_placement_mode).w
    bne.s .stock
    tst.b (Scroll_lock).w
    bne.s .stock
    tst.b (Scroll_lock_P2).w
    bne.s .stock
    cmpi.b #$A,(MainCharacter+routine).w
    beq.s .stock
    cmpi.b #$A,(Sidekick+routine).w
    beq.s .stock
    jmp (CPZ1ClearCameraFlags).l
.stock:
    jmp ($56D6).l

    !org $3F6400
CPZ1ClearCameraFlags:
    ; Stock fast-camera initialization. CPZ1 never enters the boss arena
    ; walls dispatch on the guarded path, and the normal scroll starts here.
    moveq #0,d0
    move.l d0,($FFFFEE50).w
    move.l d0,($FFFFEE54).w
    move.l d0,($FFFFEE58).w
    move.l d0,($FFFFEE5C).w
    move.l d0,($FFFFEEB0).w
    move.l d0,($FFFFEEB8).w
    jmp ($34397A).l

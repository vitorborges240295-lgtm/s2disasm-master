; 16XR: MTZ3 cooperative arena. Source graphics loaded only after BOTH cameras
; pass irreversible entrance. Preserve the normal MTZ banks before that point.
MTZBossEvent16XR:
    cmpi.b #12,(Dynamic_Resize_Routine).w
    bhs.w .exit
    move.w #$2AB0,(Camera_Max_X_pos).w
    move.w #$2AB0,(Tails_Max_X_pos).w
    ; each camera reaches the first / second scroll transition independently
    move.w (Camera_X_pos).w,d0
    cmpi.w #$2530,d0
    blo.s .p2
    cmpi.w #$2980,d0
    blo.s .p1first
    cmp.w (Camera_Min_X_pos).w,d0
    bls.s .p1latched
    move.w d0,(Camera_Min_X_pos).w
.p1latched:
    move.w #$400,(Camera_Max_Y_pos_target).w
    cmpi.w #$400,(Camera_Y_pos).w
    blo.s .p2
    cmpi.w #$400,(Camera_Max_Y_pos).w
    bhi.s .p2
    move.w #$400,(Camera_Min_Y_pos).w
    bra.s .p2
.p1first:
    move.w #$450,(Camera_Max_Y_pos_target).w
.p2:
    move.w (Camera_X_pos_P2).w,d0
    cmpi.w #$2530,d0
    blo.s .dispatch
    move.w #$450,d1
    cmpi.w #$2980,d0
    blo.s .p2ease
    cmp.w (Tails_Min_X_pos).w,d0
    bls.s .p2latched
    move.w d0,(Tails_Min_X_pos).w
.p2latched:
    move.w #$400,d1
.p2ease:
    cmp.w (Tails_Max_Y_pos).w,d1
    bhs.s .p2lock
    move.w (Camera_Y_pos_P2).w,d0
    cmp.w d1,d0
    bls.s .p2set
    andi.w #$FFFE,d0
    subq.w #2,d0
    cmp.w d1,d0
    bhs.s .p2write
.p2set:
    move.w d1,d0
.p2write:
    move.w d0,(Tails_Max_Y_pos).w
.p2lock:
    cmpi.w #$400,d1
    bne.s .dispatch
    cmpi.w #$400,(Tails_Max_Y_pos).w
    bhi.s .dispatch
    cmpi.w #$400,(Camera_Y_pos_P2).w
    blo.s .dispatch
    move.w #$400,(Tails_Min_Y_pos).w
.dispatch:
    moveq #0,d0
    move.b (Dynamic_Resize_Routine).w,d0
    cmpi.b #2,d0
    beq.w .loadBoss
    cmpi.b #6,d0
    beq.w .waitBoss
    cmpi.b #8,d0
    beq.w .loadRelease
    cmpi.b #10,d0
    beq.w .waitCapsule
    tst.b d0
    bne.w .done
    ; no graphics replacement while either player can still see the approach
    cmpi.w #$2AB0,(Camera_X_pos).w
    bne.w .done
    cmpi.w #$2AB0,(Camera_X_pos_P2).w
    bne.w .done
    cmpi.w #$400,(Camera_Y_pos).w
    bne.w .done
    cmpi.w #$400,(Camera_Y_pos_P2).w
    bne.w .done
    cmpi.b #2,(MainCharacter+routine).w
    bne.w .done
    cmpi.b #2,(Sidekick+routine).w
    bne.w .done
    cmpi.w #$2AC8,(MainCharacter+x_pos).w
    blo.w .done
    cmpi.w #$2AC8,(Sidekick+x_pos).w
    blo.w .done
    ; avoid a live PLC writing during atlas load
    tst.l (Plc_Buffer).w
    bne.w .done
    tst.w (Plc_PatternsLeft).w
    bne.w .done
    move.w #$2AB0,(Camera_Min_X_pos).w
    move.w #$2AB0,(Tails_Min_X_pos).w
    move.w #$400,(Camera_Min_Y_pos).w
    move.w #$400,(Tails_Min_Y_pos).w
    move.b #2,(Dynamic_Resize_Routine).w
    move.b #7,(Current_Boss_ID).w
    clr.b (Boss_spawn_delay).w
    move.w #MusID_FadeOut,d0
    jmp (PlayMusic).l
.loadBoss:
    lea (MTZBossJobs16XR).l,a1
    bsr.w MTZBossDMAJob16XR
    bne.w .done
    ; original entrance delay, saturate at 90 while waiting for safe slots
    cmpi.b #90,(Boss_spawn_delay).w
    bhs.s .spawnBoss
    addq.b #1,(Boss_spawn_delay).w
    rts
.spawnBoss:
    jsr (ARZBossCountFree16VO).l
    cmpi.w #10,d0
    blo.w .done
    jsr (AllocateObject).l
    bne.w .done
    move.b #ObjID_MTZBoss,id(a1)
    move.b #6,(Dynamic_Resize_Routine).w
    move.w #MusID_Boss,d0
    jmp (PlayMusic).l
.waitBoss:
    tst.b (Boss_defeated_flag).w
    beq.w .done
    ; no reuse while any boss component or explosion still owns its tiles
    lea (Dynamic_Object_RAM).w,a1
    moveq #(Dynamic_Object_RAM_2P_End-Dynamic_Object_RAM)/object_size-1,d1
.scan:
    cmpi.b #ObjID_MTZBoss,id(a1)
    beq.w .done
    cmpi.b #ObjID_MTZBossOrb,id(a1)
    beq.w .done
    cmpi.b #ObjID_BossExplosion,id(a1)
    beq.w .done
    lea next_object(a1),a1
    dbf d1,.scan
    move.b #8,(Dynamic_Resize_Routine).w
    clr.b (Boss_spawn_delay).w
    rts
.loadRelease:
    lea (MTZReleaseJobs16XR).l,a1
    bsr.w MTZBossDMAJob16XR
    bne.w .done
    ; terminal DMA job already passed a VBlank before the next call
    jsr (ARZBossCountFree16VO).l
    cmpi.w #4,d0
    blo.w .done
    jsr (AllocateObject).l
    bne.w .done
    move.b #ObjID_EggPrison,id(a1)
    move.b #1,subtype(a1)
    move.w #$2C90,x_pos(a1)
    move.w #$04A0,y_pos(a1)
    move.b #10,(Dynamic_Resize_Routine).w
    rts
.waitCapsule:
    lea (Dynamic_Object_RAM).w,a1
    moveq #(Dynamic_Object_RAM_2P_End-Dynamic_Object_RAM)/object_size-1,d1
.capsule:
    cmpi.b #ObjID_EggPrison,id(a1)
    bne.s .next
    cmpi.b #1,subtype(a1)
    bne.s .next
    cmpi.b #2,routine(a1)
    bne.s .next
    cmpi.w #$2C90,x_pos(a1)
    bne.s .next
    move.b #12,(Dynamic_Resize_Routine).w
    clr.b (Current_Boss_ID).w
    bra.s .exit
.next:
    lea next_object(a1),a1
    dbf d1,.capsule
.done:
    rts
.exit:
    move.w #$2BF0,(Camera_Max_X_pos).w
    move.w #$2BF0,(Tails_Max_X_pos).w
    move.w (Camera_X_pos).w,d0
    cmp.w (Camera_Min_X_pos).w,d0
    bls.s .exitP2
    move.w d0,(Camera_Min_X_pos).w
.exitP2:
    move.w (Camera_X_pos_P2).w,d0
    cmp.w (Tails_Min_X_pos).w,d0
    bls.s .done
    move.w d0,(Tails_Min_X_pos).w
    rts

; count is an index only during DMA. Return Z at terminator. The caller's
; delay beyond 25 jobs must not index arbitrary ROM: check job count first.
MTZBossDMAJob16XR:
    moveq #0,d0
    move.b (Boss_spawn_delay).w,d0
    cmpi.b #2,(Dynamic_Resize_Routine).w
    bne.s .release
    cmpi.w #25,d0
    bhs.s .finished
    bra.s .job
.release:
    cmpi.w #13,d0
    bhs.s .finished
.job:
    ; QueueDMATransfer silently drops requests when the command buffer is full.
    ; Retry the same job on the next game frame instead of advancing the index.
    movea.l (VDP_Command_Buffer_Slot).w,a2
    cmpa.w #VDP_Command_Buffer_Slot,a2
    beq.s .retry
    lsl.w #3,d0
    adda.w d0,a1
    move.l (a1)+,d1
    move.w (a1)+,d2
    move.w (a1)+,d3
    jsr (QueueDMATransfer).l
    addq.b #1,(Boss_spawn_delay).w
.retry:
    moveq #1,d0
    rts
.finished:
    moveq #0,d0
    rts

; physical limits in addition to scroll bounds. Left wall per player.
MTZBossWalls16XR:
    tst.w (Two_player_mode).w
    beq.s .done
    cmpi.w #metropolis_zone_act_3,(Current_ZoneAndAct).w
    bne.s .done
    lea (MainCharacter).w,a0
    move.w (Camera_Min_X_pos).w,d1
    bsr.s .one
    lea (Sidekick).w,a0
    move.w (Tails_Min_X_pos).w,d1
.one:
    cmpi.b #2,routine(a0)
    beq.s .active
    cmpi.b #4,routine(a0)
    bne.s .done
.active:
    move.w #$2BD8,d0
    cmpi.b #12,(Dynamic_Resize_Routine).w
    blo.s .right
    move.w #$2D18,d0
.right:
    cmp.w x_pos(a0),d0
    bhs.s .left
    move.w d0,x_pos(a0)
    bra.s .stop
.left:
    cmpi.w #$2980,d1
    blo.s .done
    addi.w #$18,d1
    cmp.w x_pos(a0),d1
    bls.s .done
    move.w d1,x_pos(a0)
.stop:
    clr.w x_pos+2(a0)
    clr.w x_vel(a0)
    clr.w inertia(a0)
.done:
    rts

MTZBossRespawn16XR:
    tst.w (Two_player_mode).w
    beq.s .done
    cmpi.w #metropolis_zone_act_3,(Current_ZoneAndAct).w
    bne.s .done
    move.w (Camera_Min_X_pos).w,d2
    cmpa.l #Sidekick,a0
    bne.s .check
    move.w (Tails_Min_X_pos).w,d2
.check:
    cmpi.w #$2980,d2
    blo.s .done
    addi.w #$30,d2
    cmpi.w #$2AD0,d2
    bhs.s .set
    move.w #$2AD0,d2
.set:
    jmp (MTZBossRespawnCenter16XS).l ; same 6-byte footprint
.done:
    rts

MTZBossTargetX16XR:
    movem.l d1-d2/a1,-(sp)
    jsr (CoopBossSelectTarget16AS).l
    move.w x_pos(a1),d0
    movem.l (sp)+,d1-d2/a1
    rts
MTZBossDisplay16XR:
    tst.w (Two_player_mode).w
    beq.s .stock
    move.w #object_display_list_size*3,d0
    jmp (DisplaySprite3).l
.stock:
    jmp (DisplaySprite).l

MTZBossFlee16XR:
    move.w #$400,(Boss_X_vel).w
    move.w #-$40,(Boss_Y_vel).w
    move.b #1,(Boss_defeated_flag).w
    clr.b collision_flags(a0)
    cmpi.w #$2C40,(Boss_X_pos).w
    bhs.s .gone
    jsr (Boss_MoveObject).l
    jsr (loc_328C0).l
    move.w (Boss_Y_pos).w,y_pos(a0)
    move.w (Boss_X_pos).w,x_pos(a0)
    lea (Ani_obj53).l,a1
    jsr (AnimateBoss).l
    jsr (Obj54_AlignSprites).l
    jmp (MTZBossDisplay16XR).l
.gone:
    jmp (DeleteObject).l

; A1 is original mapping pointer. Preserve data registers; art_tile base is
; suppressed by the draw helper only for these absolute 8x16 mappings.
MTZBossSelectMap16XR:
    cmpa.l #Obj54_MapUnc_32DC6,a1
    bne.s .expl
    lea (MTZBossMap16XR).l,a1
    rts
.expl:
    cmpi.b #8,(Dynamic_Resize_Routine).w
    bhs.s .release
    cmpa.l #Obj58_MapUnc_2D50A,a1
    bne.s .done
    lea (MTZBossExplosionMap16XR).l,a1
    rts
.release:
    cmpa.l #Obj3E_MapUnc_3F436,a1
    bne.s .monkey
    lea (MTZCapsuleMap16XR).l,a1
    rts
.monkey:
    cmpa.l #Obj28_MapUnc_11E40,a1
    bne.s .eagle
    lea (MTZMonkeyMap16XR).l,a1
    rts
.eagle:
    cmpa.l #Obj28_MapUnc_11E1C,a1
    bne.s .small
    lea (MTZEagleMap16XR).l,a1
    rts
.small:
    cmpa.l #Obj27_MapUnc_21120,a1
    bne.s .done
    lea (MTZReleaseExplosionMap16XR).l,a1
.done:
    rts
    even

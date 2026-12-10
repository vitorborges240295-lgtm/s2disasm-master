; 20FPS laboratory revision: only 2P collision scan and Obj6C collision rejection.
; Fixed positions verified against the input RAR and original build.
; Preserve all existing labels, object list and original collision on possible contact.
    !org $2D2BC
    jmp (CoopFPS_Conveyor).l
    nop
    nop
    nop
    nop
    !org $3DF900
CoopFPS_Conveyor:
    moveq #0,d1
    move.b width_pixels(a0),d1
    moveq #8,d3
    move.w (sp)+,d4
    tst.w (Two_player_mode).w
    beq.s .stock
    cmpi.b #metropolis_zone,(Current_Zone).w
    beq.s .zone
    cmpi.b #metropolis_zone_2,(Current_Zone).w
    bne.s .stock
.zone:
    move.b status(a0),d0
    andi.b #$18,d0
    bne.s .stock
    move.w d1,d6
    add.w d6,d6
    move.w (MainCharacter+x_pos).w,d0
    sub.w x_pos(a0),d0
    add.w d1,d0
    cmp.w d6,d0
    bhs.s .p2
    ; If X overlaps, a possible Y overlap must also use the stock logic.
    move.w y_pos(a0),d0
    sub.w (MainCharacter+y_pos).w,d0
    addi.w #132,d0
    cmpi.w #271,d0
    bls.s .stock
.p2:
    move.w (Sidekick+x_pos).w,d0
    sub.w x_pos(a0),d0
    add.w d1,d0
    cmp.w d6,d0
    bhs.s .reject
    move.w y_pos(a0),d0
    sub.w (Sidekick+y_pos).w,d0
    addi.w #132,d0
    cmpi.w #271,d0
    bls.s .stock
.reject:
    moveq #4,d6
    rts
.stock:
    jmp (PlatformObject).l
    even
; Live scan callsites in the actual built ROM, confirmed by disassembly.
    !org $46980
    jmp (CoopFPS_TouchFull).l
    nop
    !org $46988
    jmp (CoopFPS_TouchResume).l
    nop
    !org $3E0000
CoopFPS_TouchFull:
    tst.w (Two_player_mode).w
    beq.s .stock
    bra.w CoopFPS_Group0
.stock:
    jmp ($342AB8).l
CoopFPS_TouchResume:
    tst.w (Two_player_mode).w
    beq.s .stock
    cmpi.w #111,d6
    bhi.s .stock
    ; Preserve X while indexing the exact remaining slot count.
    move.w sr,-(sp)
    move.w d6,d0
    add.w d0,d0
    move.w CoopFPS_ResumeTable(pc,d0.w),d0
    move.w (sp)+,ccr
    jmp CoopFPS_ResumeTable(pc,d0.w)
.stock:
    jmp ($314DC8).l
CoopFPS_ResumeTable:
    dc.w CoopFPS_Test111-CoopFPS_ResumeTable
    dc.w CoopFPS_Test110-CoopFPS_ResumeTable
    dc.w CoopFPS_Test109-CoopFPS_ResumeTable
    dc.w CoopFPS_Group27-CoopFPS_ResumeTable
    dc.w CoopFPS_Test107-CoopFPS_ResumeTable
    dc.w CoopFPS_Test106-CoopFPS_ResumeTable
    dc.w CoopFPS_Test105-CoopFPS_ResumeTable
    dc.w CoopFPS_Group26-CoopFPS_ResumeTable
    dc.w CoopFPS_Test103-CoopFPS_ResumeTable
    dc.w CoopFPS_Test102-CoopFPS_ResumeTable
    dc.w CoopFPS_Test101-CoopFPS_ResumeTable
    dc.w CoopFPS_Group25-CoopFPS_ResumeTable
    dc.w CoopFPS_Test99-CoopFPS_ResumeTable
    dc.w CoopFPS_Test98-CoopFPS_ResumeTable
    dc.w CoopFPS_Test97-CoopFPS_ResumeTable
    dc.w CoopFPS_Group24-CoopFPS_ResumeTable
    dc.w CoopFPS_Test95-CoopFPS_ResumeTable
    dc.w CoopFPS_Test94-CoopFPS_ResumeTable
    dc.w CoopFPS_Test93-CoopFPS_ResumeTable
    dc.w CoopFPS_Group23-CoopFPS_ResumeTable
    dc.w CoopFPS_Test91-CoopFPS_ResumeTable
    dc.w CoopFPS_Test90-CoopFPS_ResumeTable
    dc.w CoopFPS_Test89-CoopFPS_ResumeTable
    dc.w CoopFPS_Group22-CoopFPS_ResumeTable
    dc.w CoopFPS_Test87-CoopFPS_ResumeTable
    dc.w CoopFPS_Test86-CoopFPS_ResumeTable
    dc.w CoopFPS_Test85-CoopFPS_ResumeTable
    dc.w CoopFPS_Group21-CoopFPS_ResumeTable
    dc.w CoopFPS_Test83-CoopFPS_ResumeTable
    dc.w CoopFPS_Test82-CoopFPS_ResumeTable
    dc.w CoopFPS_Test81-CoopFPS_ResumeTable
    dc.w CoopFPS_Group20-CoopFPS_ResumeTable
    dc.w CoopFPS_Test79-CoopFPS_ResumeTable
    dc.w CoopFPS_Test78-CoopFPS_ResumeTable
    dc.w CoopFPS_Test77-CoopFPS_ResumeTable
    dc.w CoopFPS_Group19-CoopFPS_ResumeTable
    dc.w CoopFPS_Test75-CoopFPS_ResumeTable
    dc.w CoopFPS_Test74-CoopFPS_ResumeTable
    dc.w CoopFPS_Test73-CoopFPS_ResumeTable
    dc.w CoopFPS_Group18-CoopFPS_ResumeTable
    dc.w CoopFPS_Test71-CoopFPS_ResumeTable
    dc.w CoopFPS_Test70-CoopFPS_ResumeTable
    dc.w CoopFPS_Test69-CoopFPS_ResumeTable
    dc.w CoopFPS_Group17-CoopFPS_ResumeTable
    dc.w CoopFPS_Test67-CoopFPS_ResumeTable
    dc.w CoopFPS_Test66-CoopFPS_ResumeTable
    dc.w CoopFPS_Test65-CoopFPS_ResumeTable
    dc.w CoopFPS_Group16-CoopFPS_ResumeTable
    dc.w CoopFPS_Test63-CoopFPS_ResumeTable
    dc.w CoopFPS_Test62-CoopFPS_ResumeTable
    dc.w CoopFPS_Test61-CoopFPS_ResumeTable
    dc.w CoopFPS_Group15-CoopFPS_ResumeTable
    dc.w CoopFPS_Test59-CoopFPS_ResumeTable
    dc.w CoopFPS_Test58-CoopFPS_ResumeTable
    dc.w CoopFPS_Test57-CoopFPS_ResumeTable
    dc.w CoopFPS_Group14-CoopFPS_ResumeTable
    dc.w CoopFPS_Test55-CoopFPS_ResumeTable
    dc.w CoopFPS_Test54-CoopFPS_ResumeTable
    dc.w CoopFPS_Test53-CoopFPS_ResumeTable
    dc.w CoopFPS_Group13-CoopFPS_ResumeTable
    dc.w CoopFPS_Test51-CoopFPS_ResumeTable
    dc.w CoopFPS_Test50-CoopFPS_ResumeTable
    dc.w CoopFPS_Test49-CoopFPS_ResumeTable
    dc.w CoopFPS_Group12-CoopFPS_ResumeTable
    dc.w CoopFPS_Test47-CoopFPS_ResumeTable
    dc.w CoopFPS_Test46-CoopFPS_ResumeTable
    dc.w CoopFPS_Test45-CoopFPS_ResumeTable
    dc.w CoopFPS_Group11-CoopFPS_ResumeTable
    dc.w CoopFPS_Test43-CoopFPS_ResumeTable
    dc.w CoopFPS_Test42-CoopFPS_ResumeTable
    dc.w CoopFPS_Test41-CoopFPS_ResumeTable
    dc.w CoopFPS_Group10-CoopFPS_ResumeTable
    dc.w CoopFPS_Test39-CoopFPS_ResumeTable
    dc.w CoopFPS_Test38-CoopFPS_ResumeTable
    dc.w CoopFPS_Test37-CoopFPS_ResumeTable
    dc.w CoopFPS_Group9-CoopFPS_ResumeTable
    dc.w CoopFPS_Test35-CoopFPS_ResumeTable
    dc.w CoopFPS_Test34-CoopFPS_ResumeTable
    dc.w CoopFPS_Test33-CoopFPS_ResumeTable
    dc.w CoopFPS_Group8-CoopFPS_ResumeTable
    dc.w CoopFPS_Test31-CoopFPS_ResumeTable
    dc.w CoopFPS_Test30-CoopFPS_ResumeTable
    dc.w CoopFPS_Test29-CoopFPS_ResumeTable
    dc.w CoopFPS_Group7-CoopFPS_ResumeTable
    dc.w CoopFPS_Test27-CoopFPS_ResumeTable
    dc.w CoopFPS_Test26-CoopFPS_ResumeTable
    dc.w CoopFPS_Test25-CoopFPS_ResumeTable
    dc.w CoopFPS_Group6-CoopFPS_ResumeTable
    dc.w CoopFPS_Test23-CoopFPS_ResumeTable
    dc.w CoopFPS_Test22-CoopFPS_ResumeTable
    dc.w CoopFPS_Test21-CoopFPS_ResumeTable
    dc.w CoopFPS_Group5-CoopFPS_ResumeTable
    dc.w CoopFPS_Test19-CoopFPS_ResumeTable
    dc.w CoopFPS_Test18-CoopFPS_ResumeTable
    dc.w CoopFPS_Test17-CoopFPS_ResumeTable
    dc.w CoopFPS_Group4-CoopFPS_ResumeTable
    dc.w CoopFPS_Test15-CoopFPS_ResumeTable
    dc.w CoopFPS_Test14-CoopFPS_ResumeTable
    dc.w CoopFPS_Test13-CoopFPS_ResumeTable
    dc.w CoopFPS_Group3-CoopFPS_ResumeTable
    dc.w CoopFPS_Test11-CoopFPS_ResumeTable
    dc.w CoopFPS_Test10-CoopFPS_ResumeTable
    dc.w CoopFPS_Test9-CoopFPS_ResumeTable
    dc.w CoopFPS_Group2-CoopFPS_ResumeTable
    dc.w CoopFPS_Test7-CoopFPS_ResumeTable
    dc.w CoopFPS_Test6-CoopFPS_ResumeTable
    dc.w CoopFPS_Test5-CoopFPS_ResumeTable
    dc.w CoopFPS_Group1-CoopFPS_ResumeTable
    dc.w CoopFPS_Test3-CoopFPS_ResumeTable
    dc.w CoopFPS_Test2-CoopFPS_ResumeTable
    dc.w CoopFPS_Test1-CoopFPS_ResumeTable
    dc.w CoopFPS_Group0-CoopFPS_ResumeTable
CoopFPS_Group0:
    move.b (Dynamic_Object_RAM+0*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+1*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+2*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+3*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test0
CoopFPS_Group1:
    move.b (Dynamic_Object_RAM+4*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+5*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+6*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+7*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test4
CoopFPS_Group2:
    move.b (Dynamic_Object_RAM+8*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+9*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+10*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+11*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test8
CoopFPS_Group3:
    move.b (Dynamic_Object_RAM+12*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+13*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+14*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+15*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test12
CoopFPS_Group4:
    move.b (Dynamic_Object_RAM+16*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+17*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+18*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+19*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test16
CoopFPS_Group5:
    move.b (Dynamic_Object_RAM+20*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+21*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+22*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+23*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test20
CoopFPS_Group6:
    move.b (Dynamic_Object_RAM+24*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+25*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+26*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+27*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test24
CoopFPS_Group7:
    move.b (Dynamic_Object_RAM+28*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+29*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+30*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+31*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test28
CoopFPS_Group8:
    move.b (Dynamic_Object_RAM+32*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+33*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+34*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+35*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test32
CoopFPS_Group9:
    move.b (Dynamic_Object_RAM+36*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+37*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+38*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+39*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test36
CoopFPS_Group10:
    move.b (Dynamic_Object_RAM+40*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+41*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+42*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+43*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test40
CoopFPS_Group11:
    move.b (Dynamic_Object_RAM+44*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+45*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+46*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+47*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test44
CoopFPS_Group12:
    move.b (Dynamic_Object_RAM+48*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+49*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+50*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+51*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test48
CoopFPS_Group13:
    move.b (Dynamic_Object_RAM+52*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+53*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+54*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+55*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test52
CoopFPS_Group14:
    move.b (Dynamic_Object_RAM+56*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+57*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+58*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+59*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test56
CoopFPS_Group15:
    move.b (Dynamic_Object_RAM+60*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+61*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+62*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+63*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test60
CoopFPS_Group16:
    move.b (Dynamic_Object_RAM+64*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+65*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+66*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+67*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test64
CoopFPS_Group17:
    move.b (Dynamic_Object_RAM+68*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+69*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+70*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+71*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test68
CoopFPS_Group18:
    move.b (Dynamic_Object_RAM+72*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+73*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+74*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+75*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test72
CoopFPS_Group19:
    move.b (Dynamic_Object_RAM+76*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+77*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+78*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+79*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test76
CoopFPS_Group20:
    move.b (Dynamic_Object_RAM+80*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+81*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+82*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+83*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test80
CoopFPS_Group21:
    move.b (Dynamic_Object_RAM+84*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+85*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+86*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+87*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test84
CoopFPS_Group22:
    move.b (Dynamic_Object_RAM+88*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+89*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+90*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+91*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test88
CoopFPS_Group23:
    move.b (Dynamic_Object_RAM+92*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+93*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+94*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+95*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test92
CoopFPS_Group24:
    move.b (Dynamic_Object_RAM+96*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+97*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+98*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+99*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test96
CoopFPS_Group25:
    move.b (Dynamic_Object_RAM+100*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+101*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+102*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+103*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test100
CoopFPS_Group26:
    move.b (Dynamic_Object_RAM+104*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+105*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+106*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+107*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test104
CoopFPS_Group27:
    move.b (Dynamic_Object_RAM+108*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+109*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+110*object_size+collision_flags).w,d0
    or.b (Dynamic_Object_RAM+111*object_size+collision_flags).w,d0
    bne.w CoopFPS_Test108
CoopFPS_NoContact:
    lea (Dynamic_Object_RAM_End).w,a1
    move.w #-1,d6
    moveq #0,d0
    rts
CoopFPS_Test0:
    move.b (Dynamic_Object_RAM+0*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit0
CoopFPS_Test1:
    move.b (Dynamic_Object_RAM+1*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit1
CoopFPS_Test2:
    move.b (Dynamic_Object_RAM+2*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit2
CoopFPS_Test3:
    move.b (Dynamic_Object_RAM+3*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit3
    bra.w CoopFPS_Group1
CoopFPS_Hit0:
    move.w (Dynamic_Object_RAM+0*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test1
    lea (Dynamic_Object_RAM+0*object_size).w,a1
    move.w #111,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit1:
    move.w (Dynamic_Object_RAM+1*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test2
    lea (Dynamic_Object_RAM+1*object_size).w,a1
    move.w #110,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit2:
    move.w (Dynamic_Object_RAM+2*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test3
    lea (Dynamic_Object_RAM+2*object_size).w,a1
    move.w #109,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit3:
    move.w (Dynamic_Object_RAM+3*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group1
    lea (Dynamic_Object_RAM+3*object_size).w,a1
    move.w #108,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test4:
    move.b (Dynamic_Object_RAM+4*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit4
CoopFPS_Test5:
    move.b (Dynamic_Object_RAM+5*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit5
CoopFPS_Test6:
    move.b (Dynamic_Object_RAM+6*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit6
CoopFPS_Test7:
    move.b (Dynamic_Object_RAM+7*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit7
    bra.w CoopFPS_Group2
CoopFPS_Hit4:
    move.w (Dynamic_Object_RAM+4*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test5
    lea (Dynamic_Object_RAM+4*object_size).w,a1
    move.w #107,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit5:
    move.w (Dynamic_Object_RAM+5*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test6
    lea (Dynamic_Object_RAM+5*object_size).w,a1
    move.w #106,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit6:
    move.w (Dynamic_Object_RAM+6*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test7
    lea (Dynamic_Object_RAM+6*object_size).w,a1
    move.w #105,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit7:
    move.w (Dynamic_Object_RAM+7*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group2
    lea (Dynamic_Object_RAM+7*object_size).w,a1
    move.w #104,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test8:
    move.b (Dynamic_Object_RAM+8*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit8
CoopFPS_Test9:
    move.b (Dynamic_Object_RAM+9*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit9
CoopFPS_Test10:
    move.b (Dynamic_Object_RAM+10*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit10
CoopFPS_Test11:
    move.b (Dynamic_Object_RAM+11*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit11
    bra.w CoopFPS_Group3
CoopFPS_Hit8:
    move.w (Dynamic_Object_RAM+8*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test9
    lea (Dynamic_Object_RAM+8*object_size).w,a1
    move.w #103,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit9:
    move.w (Dynamic_Object_RAM+9*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test10
    lea (Dynamic_Object_RAM+9*object_size).w,a1
    move.w #102,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit10:
    move.w (Dynamic_Object_RAM+10*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test11
    lea (Dynamic_Object_RAM+10*object_size).w,a1
    move.w #101,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit11:
    move.w (Dynamic_Object_RAM+11*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group3
    lea (Dynamic_Object_RAM+11*object_size).w,a1
    move.w #100,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test12:
    move.b (Dynamic_Object_RAM+12*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit12
CoopFPS_Test13:
    move.b (Dynamic_Object_RAM+13*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit13
CoopFPS_Test14:
    move.b (Dynamic_Object_RAM+14*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit14
CoopFPS_Test15:
    move.b (Dynamic_Object_RAM+15*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit15
    bra.w CoopFPS_Group4
CoopFPS_Hit12:
    move.w (Dynamic_Object_RAM+12*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test13
    lea (Dynamic_Object_RAM+12*object_size).w,a1
    move.w #99,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit13:
    move.w (Dynamic_Object_RAM+13*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test14
    lea (Dynamic_Object_RAM+13*object_size).w,a1
    move.w #98,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit14:
    move.w (Dynamic_Object_RAM+14*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test15
    lea (Dynamic_Object_RAM+14*object_size).w,a1
    move.w #97,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit15:
    move.w (Dynamic_Object_RAM+15*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group4
    lea (Dynamic_Object_RAM+15*object_size).w,a1
    move.w #96,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test16:
    move.b (Dynamic_Object_RAM+16*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit16
CoopFPS_Test17:
    move.b (Dynamic_Object_RAM+17*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit17
CoopFPS_Test18:
    move.b (Dynamic_Object_RAM+18*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit18
CoopFPS_Test19:
    move.b (Dynamic_Object_RAM+19*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit19
    bra.w CoopFPS_Group5
CoopFPS_Hit16:
    move.w (Dynamic_Object_RAM+16*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test17
    lea (Dynamic_Object_RAM+16*object_size).w,a1
    move.w #95,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit17:
    move.w (Dynamic_Object_RAM+17*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test18
    lea (Dynamic_Object_RAM+17*object_size).w,a1
    move.w #94,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit18:
    move.w (Dynamic_Object_RAM+18*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test19
    lea (Dynamic_Object_RAM+18*object_size).w,a1
    move.w #93,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit19:
    move.w (Dynamic_Object_RAM+19*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group5
    lea (Dynamic_Object_RAM+19*object_size).w,a1
    move.w #92,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test20:
    move.b (Dynamic_Object_RAM+20*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit20
CoopFPS_Test21:
    move.b (Dynamic_Object_RAM+21*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit21
CoopFPS_Test22:
    move.b (Dynamic_Object_RAM+22*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit22
CoopFPS_Test23:
    move.b (Dynamic_Object_RAM+23*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit23
    bra.w CoopFPS_Group6
CoopFPS_Hit20:
    move.w (Dynamic_Object_RAM+20*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test21
    lea (Dynamic_Object_RAM+20*object_size).w,a1
    move.w #91,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit21:
    move.w (Dynamic_Object_RAM+21*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test22
    lea (Dynamic_Object_RAM+21*object_size).w,a1
    move.w #90,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit22:
    move.w (Dynamic_Object_RAM+22*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test23
    lea (Dynamic_Object_RAM+22*object_size).w,a1
    move.w #89,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit23:
    move.w (Dynamic_Object_RAM+23*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group6
    lea (Dynamic_Object_RAM+23*object_size).w,a1
    move.w #88,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test24:
    move.b (Dynamic_Object_RAM+24*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit24
CoopFPS_Test25:
    move.b (Dynamic_Object_RAM+25*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit25
CoopFPS_Test26:
    move.b (Dynamic_Object_RAM+26*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit26
CoopFPS_Test27:
    move.b (Dynamic_Object_RAM+27*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit27
    bra.w CoopFPS_Group7
CoopFPS_Hit24:
    move.w (Dynamic_Object_RAM+24*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test25
    lea (Dynamic_Object_RAM+24*object_size).w,a1
    move.w #87,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit25:
    move.w (Dynamic_Object_RAM+25*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test26
    lea (Dynamic_Object_RAM+25*object_size).w,a1
    move.w #86,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit26:
    move.w (Dynamic_Object_RAM+26*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test27
    lea (Dynamic_Object_RAM+26*object_size).w,a1
    move.w #85,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit27:
    move.w (Dynamic_Object_RAM+27*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group7
    lea (Dynamic_Object_RAM+27*object_size).w,a1
    move.w #84,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test28:
    move.b (Dynamic_Object_RAM+28*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit28
CoopFPS_Test29:
    move.b (Dynamic_Object_RAM+29*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit29
CoopFPS_Test30:
    move.b (Dynamic_Object_RAM+30*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit30
CoopFPS_Test31:
    move.b (Dynamic_Object_RAM+31*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit31
    bra.w CoopFPS_Group8
CoopFPS_Hit28:
    move.w (Dynamic_Object_RAM+28*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test29
    lea (Dynamic_Object_RAM+28*object_size).w,a1
    move.w #83,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit29:
    move.w (Dynamic_Object_RAM+29*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test30
    lea (Dynamic_Object_RAM+29*object_size).w,a1
    move.w #82,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit30:
    move.w (Dynamic_Object_RAM+30*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test31
    lea (Dynamic_Object_RAM+30*object_size).w,a1
    move.w #81,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit31:
    move.w (Dynamic_Object_RAM+31*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group8
    lea (Dynamic_Object_RAM+31*object_size).w,a1
    move.w #80,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test32:
    move.b (Dynamic_Object_RAM+32*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit32
CoopFPS_Test33:
    move.b (Dynamic_Object_RAM+33*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit33
CoopFPS_Test34:
    move.b (Dynamic_Object_RAM+34*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit34
CoopFPS_Test35:
    move.b (Dynamic_Object_RAM+35*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit35
    bra.w CoopFPS_Group9
CoopFPS_Hit32:
    move.w (Dynamic_Object_RAM+32*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test33
    lea (Dynamic_Object_RAM+32*object_size).w,a1
    move.w #79,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit33:
    move.w (Dynamic_Object_RAM+33*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test34
    lea (Dynamic_Object_RAM+33*object_size).w,a1
    move.w #78,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit34:
    move.w (Dynamic_Object_RAM+34*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test35
    lea (Dynamic_Object_RAM+34*object_size).w,a1
    move.w #77,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit35:
    move.w (Dynamic_Object_RAM+35*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group9
    lea (Dynamic_Object_RAM+35*object_size).w,a1
    move.w #76,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test36:
    move.b (Dynamic_Object_RAM+36*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit36
CoopFPS_Test37:
    move.b (Dynamic_Object_RAM+37*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit37
CoopFPS_Test38:
    move.b (Dynamic_Object_RAM+38*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit38
CoopFPS_Test39:
    move.b (Dynamic_Object_RAM+39*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit39
    bra.w CoopFPS_Group10
CoopFPS_Hit36:
    move.w (Dynamic_Object_RAM+36*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test37
    lea (Dynamic_Object_RAM+36*object_size).w,a1
    move.w #75,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit37:
    move.w (Dynamic_Object_RAM+37*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test38
    lea (Dynamic_Object_RAM+37*object_size).w,a1
    move.w #74,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit38:
    move.w (Dynamic_Object_RAM+38*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test39
    lea (Dynamic_Object_RAM+38*object_size).w,a1
    move.w #73,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit39:
    move.w (Dynamic_Object_RAM+39*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group10
    lea (Dynamic_Object_RAM+39*object_size).w,a1
    move.w #72,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test40:
    move.b (Dynamic_Object_RAM+40*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit40
CoopFPS_Test41:
    move.b (Dynamic_Object_RAM+41*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit41
CoopFPS_Test42:
    move.b (Dynamic_Object_RAM+42*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit42
CoopFPS_Test43:
    move.b (Dynamic_Object_RAM+43*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit43
    bra.w CoopFPS_Group11
CoopFPS_Hit40:
    move.w (Dynamic_Object_RAM+40*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test41
    lea (Dynamic_Object_RAM+40*object_size).w,a1
    move.w #71,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit41:
    move.w (Dynamic_Object_RAM+41*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test42
    lea (Dynamic_Object_RAM+41*object_size).w,a1
    move.w #70,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit42:
    move.w (Dynamic_Object_RAM+42*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test43
    lea (Dynamic_Object_RAM+42*object_size).w,a1
    move.w #69,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit43:
    move.w (Dynamic_Object_RAM+43*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group11
    lea (Dynamic_Object_RAM+43*object_size).w,a1
    move.w #68,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test44:
    move.b (Dynamic_Object_RAM+44*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit44
CoopFPS_Test45:
    move.b (Dynamic_Object_RAM+45*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit45
CoopFPS_Test46:
    move.b (Dynamic_Object_RAM+46*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit46
CoopFPS_Test47:
    move.b (Dynamic_Object_RAM+47*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit47
    bra.w CoopFPS_Group12
CoopFPS_Hit44:
    move.w (Dynamic_Object_RAM+44*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test45
    lea (Dynamic_Object_RAM+44*object_size).w,a1
    move.w #67,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit45:
    move.w (Dynamic_Object_RAM+45*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test46
    lea (Dynamic_Object_RAM+45*object_size).w,a1
    move.w #66,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit46:
    move.w (Dynamic_Object_RAM+46*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test47
    lea (Dynamic_Object_RAM+46*object_size).w,a1
    move.w #65,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit47:
    move.w (Dynamic_Object_RAM+47*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group12
    lea (Dynamic_Object_RAM+47*object_size).w,a1
    move.w #64,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test48:
    move.b (Dynamic_Object_RAM+48*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit48
CoopFPS_Test49:
    move.b (Dynamic_Object_RAM+49*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit49
CoopFPS_Test50:
    move.b (Dynamic_Object_RAM+50*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit50
CoopFPS_Test51:
    move.b (Dynamic_Object_RAM+51*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit51
    bra.w CoopFPS_Group13
CoopFPS_Hit48:
    move.w (Dynamic_Object_RAM+48*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test49
    lea (Dynamic_Object_RAM+48*object_size).w,a1
    move.w #63,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit49:
    move.w (Dynamic_Object_RAM+49*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test50
    lea (Dynamic_Object_RAM+49*object_size).w,a1
    move.w #62,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit50:
    move.w (Dynamic_Object_RAM+50*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test51
    lea (Dynamic_Object_RAM+50*object_size).w,a1
    move.w #61,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit51:
    move.w (Dynamic_Object_RAM+51*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group13
    lea (Dynamic_Object_RAM+51*object_size).w,a1
    move.w #60,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test52:
    move.b (Dynamic_Object_RAM+52*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit52
CoopFPS_Test53:
    move.b (Dynamic_Object_RAM+53*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit53
CoopFPS_Test54:
    move.b (Dynamic_Object_RAM+54*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit54
CoopFPS_Test55:
    move.b (Dynamic_Object_RAM+55*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit55
    bra.w CoopFPS_Group14
CoopFPS_Hit52:
    move.w (Dynamic_Object_RAM+52*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test53
    lea (Dynamic_Object_RAM+52*object_size).w,a1
    move.w #59,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit53:
    move.w (Dynamic_Object_RAM+53*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test54
    lea (Dynamic_Object_RAM+53*object_size).w,a1
    move.w #58,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit54:
    move.w (Dynamic_Object_RAM+54*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test55
    lea (Dynamic_Object_RAM+54*object_size).w,a1
    move.w #57,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit55:
    move.w (Dynamic_Object_RAM+55*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group14
    lea (Dynamic_Object_RAM+55*object_size).w,a1
    move.w #56,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test56:
    move.b (Dynamic_Object_RAM+56*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit56
CoopFPS_Test57:
    move.b (Dynamic_Object_RAM+57*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit57
CoopFPS_Test58:
    move.b (Dynamic_Object_RAM+58*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit58
CoopFPS_Test59:
    move.b (Dynamic_Object_RAM+59*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit59
    bra.w CoopFPS_Group15
CoopFPS_Hit56:
    move.w (Dynamic_Object_RAM+56*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test57
    lea (Dynamic_Object_RAM+56*object_size).w,a1
    move.w #55,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit57:
    move.w (Dynamic_Object_RAM+57*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test58
    lea (Dynamic_Object_RAM+57*object_size).w,a1
    move.w #54,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit58:
    move.w (Dynamic_Object_RAM+58*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test59
    lea (Dynamic_Object_RAM+58*object_size).w,a1
    move.w #53,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit59:
    move.w (Dynamic_Object_RAM+59*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group15
    lea (Dynamic_Object_RAM+59*object_size).w,a1
    move.w #52,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test60:
    move.b (Dynamic_Object_RAM+60*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit60
CoopFPS_Test61:
    move.b (Dynamic_Object_RAM+61*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit61
CoopFPS_Test62:
    move.b (Dynamic_Object_RAM+62*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit62
CoopFPS_Test63:
    move.b (Dynamic_Object_RAM+63*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit63
    bra.w CoopFPS_Group16
CoopFPS_Hit60:
    move.w (Dynamic_Object_RAM+60*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test61
    lea (Dynamic_Object_RAM+60*object_size).w,a1
    move.w #51,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit61:
    move.w (Dynamic_Object_RAM+61*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test62
    lea (Dynamic_Object_RAM+61*object_size).w,a1
    move.w #50,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit62:
    move.w (Dynamic_Object_RAM+62*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test63
    lea (Dynamic_Object_RAM+62*object_size).w,a1
    move.w #49,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit63:
    move.w (Dynamic_Object_RAM+63*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group16
    lea (Dynamic_Object_RAM+63*object_size).w,a1
    move.w #48,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test64:
    move.b (Dynamic_Object_RAM+64*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit64
CoopFPS_Test65:
    move.b (Dynamic_Object_RAM+65*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit65
CoopFPS_Test66:
    move.b (Dynamic_Object_RAM+66*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit66
CoopFPS_Test67:
    move.b (Dynamic_Object_RAM+67*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit67
    bra.w CoopFPS_Group17
CoopFPS_Hit64:
    move.w (Dynamic_Object_RAM+64*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test65
    lea (Dynamic_Object_RAM+64*object_size).w,a1
    move.w #47,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit65:
    move.w (Dynamic_Object_RAM+65*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test66
    lea (Dynamic_Object_RAM+65*object_size).w,a1
    move.w #46,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit66:
    move.w (Dynamic_Object_RAM+66*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test67
    lea (Dynamic_Object_RAM+66*object_size).w,a1
    move.w #45,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit67:
    move.w (Dynamic_Object_RAM+67*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group17
    lea (Dynamic_Object_RAM+67*object_size).w,a1
    move.w #44,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test68:
    move.b (Dynamic_Object_RAM+68*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit68
CoopFPS_Test69:
    move.b (Dynamic_Object_RAM+69*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit69
CoopFPS_Test70:
    move.b (Dynamic_Object_RAM+70*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit70
CoopFPS_Test71:
    move.b (Dynamic_Object_RAM+71*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit71
    bra.w CoopFPS_Group18
CoopFPS_Hit68:
    move.w (Dynamic_Object_RAM+68*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test69
    lea (Dynamic_Object_RAM+68*object_size).w,a1
    move.w #43,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit69:
    move.w (Dynamic_Object_RAM+69*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test70
    lea (Dynamic_Object_RAM+69*object_size).w,a1
    move.w #42,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit70:
    move.w (Dynamic_Object_RAM+70*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test71
    lea (Dynamic_Object_RAM+70*object_size).w,a1
    move.w #41,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit71:
    move.w (Dynamic_Object_RAM+71*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group18
    lea (Dynamic_Object_RAM+71*object_size).w,a1
    move.w #40,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test72:
    move.b (Dynamic_Object_RAM+72*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit72
CoopFPS_Test73:
    move.b (Dynamic_Object_RAM+73*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit73
CoopFPS_Test74:
    move.b (Dynamic_Object_RAM+74*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit74
CoopFPS_Test75:
    move.b (Dynamic_Object_RAM+75*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit75
    bra.w CoopFPS_Group19
CoopFPS_Hit72:
    move.w (Dynamic_Object_RAM+72*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test73
    lea (Dynamic_Object_RAM+72*object_size).w,a1
    move.w #39,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit73:
    move.w (Dynamic_Object_RAM+73*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test74
    lea (Dynamic_Object_RAM+73*object_size).w,a1
    move.w #38,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit74:
    move.w (Dynamic_Object_RAM+74*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test75
    lea (Dynamic_Object_RAM+74*object_size).w,a1
    move.w #37,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit75:
    move.w (Dynamic_Object_RAM+75*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group19
    lea (Dynamic_Object_RAM+75*object_size).w,a1
    move.w #36,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test76:
    move.b (Dynamic_Object_RAM+76*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit76
CoopFPS_Test77:
    move.b (Dynamic_Object_RAM+77*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit77
CoopFPS_Test78:
    move.b (Dynamic_Object_RAM+78*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit78
CoopFPS_Test79:
    move.b (Dynamic_Object_RAM+79*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit79
    bra.w CoopFPS_Group20
CoopFPS_Hit76:
    move.w (Dynamic_Object_RAM+76*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test77
    lea (Dynamic_Object_RAM+76*object_size).w,a1
    move.w #35,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit77:
    move.w (Dynamic_Object_RAM+77*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test78
    lea (Dynamic_Object_RAM+77*object_size).w,a1
    move.w #34,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit78:
    move.w (Dynamic_Object_RAM+78*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test79
    lea (Dynamic_Object_RAM+78*object_size).w,a1
    move.w #33,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit79:
    move.w (Dynamic_Object_RAM+79*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group20
    lea (Dynamic_Object_RAM+79*object_size).w,a1
    move.w #32,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test80:
    move.b (Dynamic_Object_RAM+80*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit80
CoopFPS_Test81:
    move.b (Dynamic_Object_RAM+81*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit81
CoopFPS_Test82:
    move.b (Dynamic_Object_RAM+82*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit82
CoopFPS_Test83:
    move.b (Dynamic_Object_RAM+83*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit83
    bra.w CoopFPS_Group21
CoopFPS_Hit80:
    move.w (Dynamic_Object_RAM+80*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test81
    lea (Dynamic_Object_RAM+80*object_size).w,a1
    move.w #31,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit81:
    move.w (Dynamic_Object_RAM+81*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test82
    lea (Dynamic_Object_RAM+81*object_size).w,a1
    move.w #30,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit82:
    move.w (Dynamic_Object_RAM+82*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test83
    lea (Dynamic_Object_RAM+82*object_size).w,a1
    move.w #29,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit83:
    move.w (Dynamic_Object_RAM+83*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group21
    lea (Dynamic_Object_RAM+83*object_size).w,a1
    move.w #28,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test84:
    move.b (Dynamic_Object_RAM+84*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit84
CoopFPS_Test85:
    move.b (Dynamic_Object_RAM+85*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit85
CoopFPS_Test86:
    move.b (Dynamic_Object_RAM+86*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit86
CoopFPS_Test87:
    move.b (Dynamic_Object_RAM+87*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit87
    bra.w CoopFPS_Group22
CoopFPS_Hit84:
    move.w (Dynamic_Object_RAM+84*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test85
    lea (Dynamic_Object_RAM+84*object_size).w,a1
    move.w #27,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit85:
    move.w (Dynamic_Object_RAM+85*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test86
    lea (Dynamic_Object_RAM+85*object_size).w,a1
    move.w #26,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit86:
    move.w (Dynamic_Object_RAM+86*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test87
    lea (Dynamic_Object_RAM+86*object_size).w,a1
    move.w #25,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit87:
    move.w (Dynamic_Object_RAM+87*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group22
    lea (Dynamic_Object_RAM+87*object_size).w,a1
    move.w #24,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test88:
    move.b (Dynamic_Object_RAM+88*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit88
CoopFPS_Test89:
    move.b (Dynamic_Object_RAM+89*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit89
CoopFPS_Test90:
    move.b (Dynamic_Object_RAM+90*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit90
CoopFPS_Test91:
    move.b (Dynamic_Object_RAM+91*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit91
    bra.w CoopFPS_Group23
CoopFPS_Hit88:
    move.w (Dynamic_Object_RAM+88*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test89
    lea (Dynamic_Object_RAM+88*object_size).w,a1
    move.w #23,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit89:
    move.w (Dynamic_Object_RAM+89*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test90
    lea (Dynamic_Object_RAM+89*object_size).w,a1
    move.w #22,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit90:
    move.w (Dynamic_Object_RAM+90*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test91
    lea (Dynamic_Object_RAM+90*object_size).w,a1
    move.w #21,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit91:
    move.w (Dynamic_Object_RAM+91*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group23
    lea (Dynamic_Object_RAM+91*object_size).w,a1
    move.w #20,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test92:
    move.b (Dynamic_Object_RAM+92*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit92
CoopFPS_Test93:
    move.b (Dynamic_Object_RAM+93*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit93
CoopFPS_Test94:
    move.b (Dynamic_Object_RAM+94*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit94
CoopFPS_Test95:
    move.b (Dynamic_Object_RAM+95*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit95
    bra.w CoopFPS_Group24
CoopFPS_Hit92:
    move.w (Dynamic_Object_RAM+92*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test93
    lea (Dynamic_Object_RAM+92*object_size).w,a1
    move.w #19,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit93:
    move.w (Dynamic_Object_RAM+93*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test94
    lea (Dynamic_Object_RAM+93*object_size).w,a1
    move.w #18,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit94:
    move.w (Dynamic_Object_RAM+94*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test95
    lea (Dynamic_Object_RAM+94*object_size).w,a1
    move.w #17,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit95:
    move.w (Dynamic_Object_RAM+95*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group24
    lea (Dynamic_Object_RAM+95*object_size).w,a1
    move.w #16,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test96:
    move.b (Dynamic_Object_RAM+96*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit96
CoopFPS_Test97:
    move.b (Dynamic_Object_RAM+97*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit97
CoopFPS_Test98:
    move.b (Dynamic_Object_RAM+98*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit98
CoopFPS_Test99:
    move.b (Dynamic_Object_RAM+99*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit99
    bra.w CoopFPS_Group25
CoopFPS_Hit96:
    move.w (Dynamic_Object_RAM+96*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test97
    lea (Dynamic_Object_RAM+96*object_size).w,a1
    move.w #15,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit97:
    move.w (Dynamic_Object_RAM+97*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test98
    lea (Dynamic_Object_RAM+97*object_size).w,a1
    move.w #14,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit98:
    move.w (Dynamic_Object_RAM+98*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test99
    lea (Dynamic_Object_RAM+98*object_size).w,a1
    move.w #13,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit99:
    move.w (Dynamic_Object_RAM+99*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group25
    lea (Dynamic_Object_RAM+99*object_size).w,a1
    move.w #12,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test100:
    move.b (Dynamic_Object_RAM+100*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit100
CoopFPS_Test101:
    move.b (Dynamic_Object_RAM+101*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit101
CoopFPS_Test102:
    move.b (Dynamic_Object_RAM+102*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit102
CoopFPS_Test103:
    move.b (Dynamic_Object_RAM+103*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit103
    bra.w CoopFPS_Group26
CoopFPS_Hit100:
    move.w (Dynamic_Object_RAM+100*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test101
    lea (Dynamic_Object_RAM+100*object_size).w,a1
    move.w #11,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit101:
    move.w (Dynamic_Object_RAM+101*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test102
    lea (Dynamic_Object_RAM+101*object_size).w,a1
    move.w #10,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit102:
    move.w (Dynamic_Object_RAM+102*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test103
    lea (Dynamic_Object_RAM+102*object_size).w,a1
    move.w #9,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit103:
    move.w (Dynamic_Object_RAM+103*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group26
    lea (Dynamic_Object_RAM+103*object_size).w,a1
    move.w #8,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test104:
    move.b (Dynamic_Object_RAM+104*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit104
CoopFPS_Test105:
    move.b (Dynamic_Object_RAM+105*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit105
CoopFPS_Test106:
    move.b (Dynamic_Object_RAM+106*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit106
CoopFPS_Test107:
    move.b (Dynamic_Object_RAM+107*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit107
    bra.w CoopFPS_Group27
CoopFPS_Hit104:
    move.w (Dynamic_Object_RAM+104*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test105
    lea (Dynamic_Object_RAM+104*object_size).w,a1
    move.w #7,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit105:
    move.w (Dynamic_Object_RAM+105*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test106
    lea (Dynamic_Object_RAM+105*object_size).w,a1
    move.w #6,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit106:
    move.w (Dynamic_Object_RAM+106*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test107
    lea (Dynamic_Object_RAM+106*object_size).w,a1
    move.w #5,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit107:
    move.w (Dynamic_Object_RAM+107*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Group27
    lea (Dynamic_Object_RAM+107*object_size).w,a1
    move.w #4,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Test108:
    move.b (Dynamic_Object_RAM+108*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit108
CoopFPS_Test109:
    move.b (Dynamic_Object_RAM+109*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit109
CoopFPS_Test110:
    move.b (Dynamic_Object_RAM+110*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit110
CoopFPS_Test111:
    move.b (Dynamic_Object_RAM+111*object_size+collision_flags).w,d0
    bne.w CoopFPS_Hit111
    bra.w CoopFPS_NoContact
CoopFPS_Hit108:
    move.w (Dynamic_Object_RAM+108*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test109
    lea (Dynamic_Object_RAM+108*object_size).w,a1
    move.w #3,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit109:
    move.w (Dynamic_Object_RAM+109*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test110
    lea (Dynamic_Object_RAM+109*object_size).w,a1
    move.w #2,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit110:
    move.w (Dynamic_Object_RAM+110*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_Test111
    lea (Dynamic_Object_RAM+110*object_size).w,a1
    move.w #1,d6
    jmp (Touch_CheckCollision).l
CoopFPS_Hit111:
    move.w (Dynamic_Object_RAM+111*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w CoopFPS_NoContact
    lea (Dynamic_Object_RAM+111*object_size).w,a1
    move.w #0,d6
    jmp (Touch_CheckCollision).l
    even
    if *>$400000
        error "CoopFPS scan exceeds reserved ROM"
    endif
    !org $400000

; Reuse the recovered camera path in Act 2 once full-plane scroll is live.
; Act 2 initialization and restart still use the native camera settings.
    !org $343938
    jmp (HTZCameraGate).l
    nop

    !org $3EBC00
HTZCameraGate:
    cmpi.w #hill_top_zone_act_1,(Current_ZoneAndAct).w
    beq.s .fast
    cmpi.w #hill_top_zone_act_2,(Current_ZoneAndAct).w
    bne.s .otherZone
    tst.b ($FFFFE7D8).w
    beq.s .native
.fast:
    jmp $34395A
.native:
    jmp $343A18
.otherZone:
    jmp $343940

    if *>$3EBD00
        error "Hill Top camera gate exceeds reserved ROM"
    endif

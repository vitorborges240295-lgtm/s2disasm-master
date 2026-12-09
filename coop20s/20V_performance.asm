; 20V - global contact search, ring broad phase, water preparatory IRQ.
; Fixed-layout overlays; keep all previous routines and ring spill limit.
    !org TouchScan17J
    jmp (Coop20V_TouchScan).l
    !org Touch_Rings_Loop
    jmp (Coop20V_RingScan).l
    !org CPZ16HD_HInt
    jmp (Coop20V_WaterIRQ).l

    !org Coop20V_P1Check
    cmpa.w #Dynamic_Object_RAM,a0
    bcc.s Coop20V_P1Sanity
    jmp (Coop20V_P1Reserved).l
    !org Coop20V_P2Check
    cmpa.w #Dynamic_Object_RAM,a0
    bcc.s Coop20V_P2Sanity
    jmp (Coop20V_P2Reserved).l
    !org Coop20V_MP1Check
    cmpa.w #Dynamic_Object_RAM,a0
    bcc.s Coop20V_MP1Sanity
    jmp (Coop20V_MP1Reserved).l
    !org Coop20V_MP2Check
    cmpa.w #Dynamic_Object_RAM,a0
    bcc.s Coop20V_MP2Sanity
    jmp (Coop20V_MP2Reserved).l
    !org SCZ2P2Filter16YQ
    jmp (Coop20V_FlightFilter).l

    !org $3DE200
Coop20V_TouchScan:
    tst.w (Two_player_mode).w
    beq.s .stock
    cmpi.w #111,d6
    bhi.s .stock
    ; Touch_Loop is the sole caller; its pointer and count are paired.
    move.w d6,d0
    lsl.w #2,d0
    jmp Coop20V_ScanTable(pc,d0.w)
.stock:
    lea collision_flags(a1),a1
    move.b (a1),d0
    jmp (TouchScan17J+6).l

Coop20V_ScanTable:
    bra.w Coop20V_Scan0
    bra.w Coop20V_Scan1
    bra.w Coop20V_Scan2
    bra.w Coop20V_Scan3
    bra.w Coop20V_Scan4
    bra.w Coop20V_Scan5
    bra.w Coop20V_Scan6
    bra.w Coop20V_Scan7
    bra.w Coop20V_Scan8
    bra.w Coop20V_Scan9
    bra.w Coop20V_Scan10
    bra.w Coop20V_Scan11
    bra.w Coop20V_Scan12
    bra.w Coop20V_Scan13
    bra.w Coop20V_Scan14
    bra.w Coop20V_Scan15
    bra.w Coop20V_Scan16
    bra.w Coop20V_Scan17
    bra.w Coop20V_Scan18
    bra.w Coop20V_Scan19
    bra.w Coop20V_Scan20
    bra.w Coop20V_Scan21
    bra.w Coop20V_Scan22
    bra.w Coop20V_Scan23
    bra.w Coop20V_Scan24
    bra.w Coop20V_Scan25
    bra.w Coop20V_Scan26
    bra.w Coop20V_Scan27
    bra.w Coop20V_Scan28
    bra.w Coop20V_Scan29
    bra.w Coop20V_Scan30
    bra.w Coop20V_Scan31
    bra.w Coop20V_Scan32
    bra.w Coop20V_Scan33
    bra.w Coop20V_Scan34
    bra.w Coop20V_Scan35
    bra.w Coop20V_Scan36
    bra.w Coop20V_Scan37
    bra.w Coop20V_Scan38
    bra.w Coop20V_Scan39
    bra.w Coop20V_Scan40
    bra.w Coop20V_Scan41
    bra.w Coop20V_Scan42
    bra.w Coop20V_Scan43
    bra.w Coop20V_Scan44
    bra.w Coop20V_Scan45
    bra.w Coop20V_Scan46
    bra.w Coop20V_Scan47
    bra.w Coop20V_Scan48
    bra.w Coop20V_Scan49
    bra.w Coop20V_Scan50
    bra.w Coop20V_Scan51
    bra.w Coop20V_Scan52
    bra.w Coop20V_Scan53
    bra.w Coop20V_Scan54
    bra.w Coop20V_Scan55
    bra.w Coop20V_Scan56
    bra.w Coop20V_Scan57
    bra.w Coop20V_Scan58
    bra.w Coop20V_Scan59
    bra.w Coop20V_Scan60
    bra.w Coop20V_Scan61
    bra.w Coop20V_Scan62
    bra.w Coop20V_Scan63
    bra.w Coop20V_Scan64
    bra.w Coop20V_Scan65
    bra.w Coop20V_Scan66
    bra.w Coop20V_Scan67
    bra.w Coop20V_Scan68
    bra.w Coop20V_Scan69
    bra.w Coop20V_Scan70
    bra.w Coop20V_Scan71
    bra.w Coop20V_Scan72
    bra.w Coop20V_Scan73
    bra.w Coop20V_Scan74
    bra.w Coop20V_Scan75
    bra.w Coop20V_Scan76
    bra.w Coop20V_Scan77
    bra.w Coop20V_Scan78
    bra.w Coop20V_Scan79
    bra.w Coop20V_Scan80
    bra.w Coop20V_Scan81
    bra.w Coop20V_Scan82
    bra.w Coop20V_Scan83
    bra.w Coop20V_Scan84
    bra.w Coop20V_Scan85
    bra.w Coop20V_Scan86
    bra.w Coop20V_Scan87
    bra.w Coop20V_Scan88
    bra.w Coop20V_Scan89
    bra.w Coop20V_Scan90
    bra.w Coop20V_Scan91
    bra.w Coop20V_Scan92
    bra.w Coop20V_Scan93
    bra.w Coop20V_Scan94
    bra.w Coop20V_Scan95
    bra.w Coop20V_Scan96
    bra.w Coop20V_Scan97
    bra.w Coop20V_Scan98
    bra.w Coop20V_Scan99
    bra.w Coop20V_Scan100
    bra.w Coop20V_Scan101
    bra.w Coop20V_Scan102
    bra.w Coop20V_Scan103
    bra.w Coop20V_Scan104
    bra.w Coop20V_Scan105
    bra.w Coop20V_Scan106
    bra.w Coop20V_Scan107
    bra.w Coop20V_Scan108
    bra.w Coop20V_Scan109
    bra.w Coop20V_Scan110
    bra.w Coop20V_Scan111
Coop20V_Scan111:
    tst.b (Dynamic_Object_RAM_End-112*object_size+collision_flags).w
    bne.s Coop20V_Hit111
Coop20V_Scan110:
    tst.b (Dynamic_Object_RAM_End-111*object_size+collision_flags).w
    bne.s Coop20V_Hit110
Coop20V_Scan109:
    tst.b (Dynamic_Object_RAM_End-110*object_size+collision_flags).w
    bne.s Coop20V_Hit109
Coop20V_Scan108:
    tst.b (Dynamic_Object_RAM_End-109*object_size+collision_flags).w
    bne.s Coop20V_Hit108
    bra.w Coop20V_Scan107
Coop20V_Hit111:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-112*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan110
    lea (Dynamic_Object_RAM_End-112*object_size).w,a1
    move.w #111,d6
    bra.w Coop20V_Contact
Coop20V_Hit110:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-111*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan109
    lea (Dynamic_Object_RAM_End-111*object_size).w,a1
    move.w #110,d6
    bra.w Coop20V_Contact
Coop20V_Hit109:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-110*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan108
    lea (Dynamic_Object_RAM_End-110*object_size).w,a1
    move.w #109,d6
    bra.w Coop20V_Contact
Coop20V_Hit108:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-109*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan107
    lea (Dynamic_Object_RAM_End-109*object_size).w,a1
    move.w #108,d6
    bra.w Coop20V_Contact
Coop20V_Scan107:
    tst.b (Dynamic_Object_RAM_End-108*object_size+collision_flags).w
    bne.s Coop20V_Hit107
Coop20V_Scan106:
    tst.b (Dynamic_Object_RAM_End-107*object_size+collision_flags).w
    bne.s Coop20V_Hit106
Coop20V_Scan105:
    tst.b (Dynamic_Object_RAM_End-106*object_size+collision_flags).w
    bne.s Coop20V_Hit105
Coop20V_Scan104:
    tst.b (Dynamic_Object_RAM_End-105*object_size+collision_flags).w
    bne.s Coop20V_Hit104
    bra.w Coop20V_Scan103
Coop20V_Hit107:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-108*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan106
    lea (Dynamic_Object_RAM_End-108*object_size).w,a1
    move.w #107,d6
    bra.w Coop20V_Contact
Coop20V_Hit106:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-107*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan105
    lea (Dynamic_Object_RAM_End-107*object_size).w,a1
    move.w #106,d6
    bra.w Coop20V_Contact
Coop20V_Hit105:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-106*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan104
    lea (Dynamic_Object_RAM_End-106*object_size).w,a1
    move.w #105,d6
    bra.w Coop20V_Contact
Coop20V_Hit104:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-105*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan103
    lea (Dynamic_Object_RAM_End-105*object_size).w,a1
    move.w #104,d6
    bra.w Coop20V_Contact
Coop20V_Scan103:
    tst.b (Dynamic_Object_RAM_End-104*object_size+collision_flags).w
    bne.s Coop20V_Hit103
Coop20V_Scan102:
    tst.b (Dynamic_Object_RAM_End-103*object_size+collision_flags).w
    bne.s Coop20V_Hit102
Coop20V_Scan101:
    tst.b (Dynamic_Object_RAM_End-102*object_size+collision_flags).w
    bne.s Coop20V_Hit101
Coop20V_Scan100:
    tst.b (Dynamic_Object_RAM_End-101*object_size+collision_flags).w
    bne.s Coop20V_Hit100
    bra.w Coop20V_Scan99
Coop20V_Hit103:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-104*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan102
    lea (Dynamic_Object_RAM_End-104*object_size).w,a1
    move.w #103,d6
    bra.w Coop20V_Contact
Coop20V_Hit102:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-103*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan101
    lea (Dynamic_Object_RAM_End-103*object_size).w,a1
    move.w #102,d6
    bra.w Coop20V_Contact
Coop20V_Hit101:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-102*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan100
    lea (Dynamic_Object_RAM_End-102*object_size).w,a1
    move.w #101,d6
    bra.w Coop20V_Contact
Coop20V_Hit100:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-101*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan99
    lea (Dynamic_Object_RAM_End-101*object_size).w,a1
    move.w #100,d6
    bra.w Coop20V_Contact
Coop20V_Scan99:
    tst.b (Dynamic_Object_RAM_End-100*object_size+collision_flags).w
    bne.s Coop20V_Hit99
Coop20V_Scan98:
    tst.b (Dynamic_Object_RAM_End-99*object_size+collision_flags).w
    bne.s Coop20V_Hit98
Coop20V_Scan97:
    tst.b (Dynamic_Object_RAM_End-98*object_size+collision_flags).w
    bne.s Coop20V_Hit97
Coop20V_Scan96:
    tst.b (Dynamic_Object_RAM_End-97*object_size+collision_flags).w
    bne.s Coop20V_Hit96
    bra.w Coop20V_Scan95
Coop20V_Hit99:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-100*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan98
    lea (Dynamic_Object_RAM_End-100*object_size).w,a1
    move.w #99,d6
    bra.w Coop20V_Contact
Coop20V_Hit98:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-99*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan97
    lea (Dynamic_Object_RAM_End-99*object_size).w,a1
    move.w #98,d6
    bra.w Coop20V_Contact
Coop20V_Hit97:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-98*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan96
    lea (Dynamic_Object_RAM_End-98*object_size).w,a1
    move.w #97,d6
    bra.w Coop20V_Contact
Coop20V_Hit96:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-97*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan95
    lea (Dynamic_Object_RAM_End-97*object_size).w,a1
    move.w #96,d6
    bra.w Coop20V_Contact
Coop20V_Scan95:
    tst.b (Dynamic_Object_RAM_End-96*object_size+collision_flags).w
    bne.s Coop20V_Hit95
Coop20V_Scan94:
    tst.b (Dynamic_Object_RAM_End-95*object_size+collision_flags).w
    bne.s Coop20V_Hit94
Coop20V_Scan93:
    tst.b (Dynamic_Object_RAM_End-94*object_size+collision_flags).w
    bne.s Coop20V_Hit93
Coop20V_Scan92:
    tst.b (Dynamic_Object_RAM_End-93*object_size+collision_flags).w
    bne.s Coop20V_Hit92
    bra.w Coop20V_Scan91
Coop20V_Hit95:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-96*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan94
    lea (Dynamic_Object_RAM_End-96*object_size).w,a1
    move.w #95,d6
    bra.w Coop20V_Contact
Coop20V_Hit94:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-95*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan93
    lea (Dynamic_Object_RAM_End-95*object_size).w,a1
    move.w #94,d6
    bra.w Coop20V_Contact
Coop20V_Hit93:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-94*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan92
    lea (Dynamic_Object_RAM_End-94*object_size).w,a1
    move.w #93,d6
    bra.w Coop20V_Contact
Coop20V_Hit92:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-93*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan91
    lea (Dynamic_Object_RAM_End-93*object_size).w,a1
    move.w #92,d6
    bra.w Coop20V_Contact
Coop20V_Scan91:
    tst.b (Dynamic_Object_RAM_End-92*object_size+collision_flags).w
    bne.s Coop20V_Hit91
Coop20V_Scan90:
    tst.b (Dynamic_Object_RAM_End-91*object_size+collision_flags).w
    bne.s Coop20V_Hit90
Coop20V_Scan89:
    tst.b (Dynamic_Object_RAM_End-90*object_size+collision_flags).w
    bne.s Coop20V_Hit89
Coop20V_Scan88:
    tst.b (Dynamic_Object_RAM_End-89*object_size+collision_flags).w
    bne.s Coop20V_Hit88
    bra.w Coop20V_Scan87
Coop20V_Hit91:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-92*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan90
    lea (Dynamic_Object_RAM_End-92*object_size).w,a1
    move.w #91,d6
    bra.w Coop20V_Contact
Coop20V_Hit90:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-91*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan89
    lea (Dynamic_Object_RAM_End-91*object_size).w,a1
    move.w #90,d6
    bra.w Coop20V_Contact
Coop20V_Hit89:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-90*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan88
    lea (Dynamic_Object_RAM_End-90*object_size).w,a1
    move.w #89,d6
    bra.w Coop20V_Contact
Coop20V_Hit88:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-89*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan87
    lea (Dynamic_Object_RAM_End-89*object_size).w,a1
    move.w #88,d6
    bra.w Coop20V_Contact
Coop20V_Scan87:
    tst.b (Dynamic_Object_RAM_End-88*object_size+collision_flags).w
    bne.s Coop20V_Hit87
Coop20V_Scan86:
    tst.b (Dynamic_Object_RAM_End-87*object_size+collision_flags).w
    bne.s Coop20V_Hit86
Coop20V_Scan85:
    tst.b (Dynamic_Object_RAM_End-86*object_size+collision_flags).w
    bne.s Coop20V_Hit85
Coop20V_Scan84:
    tst.b (Dynamic_Object_RAM_End-85*object_size+collision_flags).w
    bne.s Coop20V_Hit84
    bra.w Coop20V_Scan83
Coop20V_Hit87:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-88*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan86
    lea (Dynamic_Object_RAM_End-88*object_size).w,a1
    move.w #87,d6
    bra.w Coop20V_Contact
Coop20V_Hit86:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-87*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan85
    lea (Dynamic_Object_RAM_End-87*object_size).w,a1
    move.w #86,d6
    bra.w Coop20V_Contact
Coop20V_Hit85:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-86*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan84
    lea (Dynamic_Object_RAM_End-86*object_size).w,a1
    move.w #85,d6
    bra.w Coop20V_Contact
Coop20V_Hit84:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-85*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan83
    lea (Dynamic_Object_RAM_End-85*object_size).w,a1
    move.w #84,d6
    bra.w Coop20V_Contact
Coop20V_Scan83:
    tst.b (Dynamic_Object_RAM_End-84*object_size+collision_flags).w
    bne.s Coop20V_Hit83
Coop20V_Scan82:
    tst.b (Dynamic_Object_RAM_End-83*object_size+collision_flags).w
    bne.s Coop20V_Hit82
Coop20V_Scan81:
    tst.b (Dynamic_Object_RAM_End-82*object_size+collision_flags).w
    bne.s Coop20V_Hit81
Coop20V_Scan80:
    tst.b (Dynamic_Object_RAM_End-81*object_size+collision_flags).w
    bne.s Coop20V_Hit80
    bra.w Coop20V_Scan79
Coop20V_Hit83:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-84*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan82
    lea (Dynamic_Object_RAM_End-84*object_size).w,a1
    move.w #83,d6
    bra.w Coop20V_Contact
Coop20V_Hit82:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-83*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan81
    lea (Dynamic_Object_RAM_End-83*object_size).w,a1
    move.w #82,d6
    bra.w Coop20V_Contact
Coop20V_Hit81:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-82*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan80
    lea (Dynamic_Object_RAM_End-82*object_size).w,a1
    move.w #81,d6
    bra.w Coop20V_Contact
Coop20V_Hit80:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-81*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan79
    lea (Dynamic_Object_RAM_End-81*object_size).w,a1
    move.w #80,d6
    bra.w Coop20V_Contact
Coop20V_Scan79:
    tst.b (Dynamic_Object_RAM_End-80*object_size+collision_flags).w
    bne.s Coop20V_Hit79
Coop20V_Scan78:
    tst.b (Dynamic_Object_RAM_End-79*object_size+collision_flags).w
    bne.s Coop20V_Hit78
Coop20V_Scan77:
    tst.b (Dynamic_Object_RAM_End-78*object_size+collision_flags).w
    bne.s Coop20V_Hit77
Coop20V_Scan76:
    tst.b (Dynamic_Object_RAM_End-77*object_size+collision_flags).w
    bne.s Coop20V_Hit76
    bra.w Coop20V_Scan75
Coop20V_Hit79:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-80*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan78
    lea (Dynamic_Object_RAM_End-80*object_size).w,a1
    move.w #79,d6
    bra.w Coop20V_Contact
Coop20V_Hit78:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-79*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan77
    lea (Dynamic_Object_RAM_End-79*object_size).w,a1
    move.w #78,d6
    bra.w Coop20V_Contact
Coop20V_Hit77:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-78*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan76
    lea (Dynamic_Object_RAM_End-78*object_size).w,a1
    move.w #77,d6
    bra.w Coop20V_Contact
Coop20V_Hit76:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-77*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan75
    lea (Dynamic_Object_RAM_End-77*object_size).w,a1
    move.w #76,d6
    bra.w Coop20V_Contact
Coop20V_Scan75:
    tst.b (Dynamic_Object_RAM_End-76*object_size+collision_flags).w
    bne.s Coop20V_Hit75
Coop20V_Scan74:
    tst.b (Dynamic_Object_RAM_End-75*object_size+collision_flags).w
    bne.s Coop20V_Hit74
Coop20V_Scan73:
    tst.b (Dynamic_Object_RAM_End-74*object_size+collision_flags).w
    bne.s Coop20V_Hit73
Coop20V_Scan72:
    tst.b (Dynamic_Object_RAM_End-73*object_size+collision_flags).w
    bne.s Coop20V_Hit72
    bra.w Coop20V_Scan71
Coop20V_Hit75:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-76*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan74
    lea (Dynamic_Object_RAM_End-76*object_size).w,a1
    move.w #75,d6
    bra.w Coop20V_Contact
Coop20V_Hit74:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-75*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan73
    lea (Dynamic_Object_RAM_End-75*object_size).w,a1
    move.w #74,d6
    bra.w Coop20V_Contact
Coop20V_Hit73:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-74*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan72
    lea (Dynamic_Object_RAM_End-74*object_size).w,a1
    move.w #73,d6
    bra.w Coop20V_Contact
Coop20V_Hit72:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-73*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan71
    lea (Dynamic_Object_RAM_End-73*object_size).w,a1
    move.w #72,d6
    bra.w Coop20V_Contact
Coop20V_Scan71:
    tst.b (Dynamic_Object_RAM_End-72*object_size+collision_flags).w
    bne.s Coop20V_Hit71
Coop20V_Scan70:
    tst.b (Dynamic_Object_RAM_End-71*object_size+collision_flags).w
    bne.s Coop20V_Hit70
Coop20V_Scan69:
    tst.b (Dynamic_Object_RAM_End-70*object_size+collision_flags).w
    bne.s Coop20V_Hit69
Coop20V_Scan68:
    tst.b (Dynamic_Object_RAM_End-69*object_size+collision_flags).w
    bne.s Coop20V_Hit68
    bra.w Coop20V_Scan67
Coop20V_Hit71:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-72*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan70
    lea (Dynamic_Object_RAM_End-72*object_size).w,a1
    move.w #71,d6
    bra.w Coop20V_Contact
Coop20V_Hit70:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-71*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan69
    lea (Dynamic_Object_RAM_End-71*object_size).w,a1
    move.w #70,d6
    bra.w Coop20V_Contact
Coop20V_Hit69:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-70*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan68
    lea (Dynamic_Object_RAM_End-70*object_size).w,a1
    move.w #69,d6
    bra.w Coop20V_Contact
Coop20V_Hit68:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-69*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan67
    lea (Dynamic_Object_RAM_End-69*object_size).w,a1
    move.w #68,d6
    bra.w Coop20V_Contact
Coop20V_Scan67:
    tst.b (Dynamic_Object_RAM_End-68*object_size+collision_flags).w
    bne.s Coop20V_Hit67
Coop20V_Scan66:
    tst.b (Dynamic_Object_RAM_End-67*object_size+collision_flags).w
    bne.s Coop20V_Hit66
Coop20V_Scan65:
    tst.b (Dynamic_Object_RAM_End-66*object_size+collision_flags).w
    bne.s Coop20V_Hit65
Coop20V_Scan64:
    tst.b (Dynamic_Object_RAM_End-65*object_size+collision_flags).w
    bne.s Coop20V_Hit64
    bra.w Coop20V_Scan63
Coop20V_Hit67:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-68*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan66
    lea (Dynamic_Object_RAM_End-68*object_size).w,a1
    move.w #67,d6
    bra.w Coop20V_Contact
Coop20V_Hit66:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-67*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan65
    lea (Dynamic_Object_RAM_End-67*object_size).w,a1
    move.w #66,d6
    bra.w Coop20V_Contact
Coop20V_Hit65:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-66*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan64
    lea (Dynamic_Object_RAM_End-66*object_size).w,a1
    move.w #65,d6
    bra.w Coop20V_Contact
Coop20V_Hit64:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-65*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan63
    lea (Dynamic_Object_RAM_End-65*object_size).w,a1
    move.w #64,d6
    bra.w Coop20V_Contact
Coop20V_Scan63:
    tst.b (Dynamic_Object_RAM_End-64*object_size+collision_flags).w
    bne.s Coop20V_Hit63
Coop20V_Scan62:
    tst.b (Dynamic_Object_RAM_End-63*object_size+collision_flags).w
    bne.s Coop20V_Hit62
Coop20V_Scan61:
    tst.b (Dynamic_Object_RAM_End-62*object_size+collision_flags).w
    bne.s Coop20V_Hit61
Coop20V_Scan60:
    tst.b (Dynamic_Object_RAM_End-61*object_size+collision_flags).w
    bne.s Coop20V_Hit60
    bra.w Coop20V_Scan59
Coop20V_Hit63:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-64*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan62
    lea (Dynamic_Object_RAM_End-64*object_size).w,a1
    move.w #63,d6
    bra.w Coop20V_Contact
Coop20V_Hit62:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-63*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan61
    lea (Dynamic_Object_RAM_End-63*object_size).w,a1
    move.w #62,d6
    bra.w Coop20V_Contact
Coop20V_Hit61:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-62*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan60
    lea (Dynamic_Object_RAM_End-62*object_size).w,a1
    move.w #61,d6
    bra.w Coop20V_Contact
Coop20V_Hit60:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-61*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan59
    lea (Dynamic_Object_RAM_End-61*object_size).w,a1
    move.w #60,d6
    bra.w Coop20V_Contact
Coop20V_Scan59:
    tst.b (Dynamic_Object_RAM_End-60*object_size+collision_flags).w
    bne.s Coop20V_Hit59
Coop20V_Scan58:
    tst.b (Dynamic_Object_RAM_End-59*object_size+collision_flags).w
    bne.s Coop20V_Hit58
Coop20V_Scan57:
    tst.b (Dynamic_Object_RAM_End-58*object_size+collision_flags).w
    bne.s Coop20V_Hit57
Coop20V_Scan56:
    tst.b (Dynamic_Object_RAM_End-57*object_size+collision_flags).w
    bne.s Coop20V_Hit56
    bra.w Coop20V_Scan55
Coop20V_Hit59:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-60*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan58
    lea (Dynamic_Object_RAM_End-60*object_size).w,a1
    move.w #59,d6
    bra.w Coop20V_Contact
Coop20V_Hit58:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-59*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan57
    lea (Dynamic_Object_RAM_End-59*object_size).w,a1
    move.w #58,d6
    bra.w Coop20V_Contact
Coop20V_Hit57:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-58*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan56
    lea (Dynamic_Object_RAM_End-58*object_size).w,a1
    move.w #57,d6
    bra.w Coop20V_Contact
Coop20V_Hit56:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-57*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan55
    lea (Dynamic_Object_RAM_End-57*object_size).w,a1
    move.w #56,d6
    bra.w Coop20V_Contact
Coop20V_Scan55:
    tst.b (Dynamic_Object_RAM_End-56*object_size+collision_flags).w
    bne.s Coop20V_Hit55
Coop20V_Scan54:
    tst.b (Dynamic_Object_RAM_End-55*object_size+collision_flags).w
    bne.s Coop20V_Hit54
Coop20V_Scan53:
    tst.b (Dynamic_Object_RAM_End-54*object_size+collision_flags).w
    bne.s Coop20V_Hit53
Coop20V_Scan52:
    tst.b (Dynamic_Object_RAM_End-53*object_size+collision_flags).w
    bne.s Coop20V_Hit52
    bra.w Coop20V_Scan51
Coop20V_Hit55:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-56*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan54
    lea (Dynamic_Object_RAM_End-56*object_size).w,a1
    move.w #55,d6
    bra.w Coop20V_Contact
Coop20V_Hit54:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-55*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan53
    lea (Dynamic_Object_RAM_End-55*object_size).w,a1
    move.w #54,d6
    bra.w Coop20V_Contact
Coop20V_Hit53:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-54*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan52
    lea (Dynamic_Object_RAM_End-54*object_size).w,a1
    move.w #53,d6
    bra.w Coop20V_Contact
Coop20V_Hit52:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-53*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan51
    lea (Dynamic_Object_RAM_End-53*object_size).w,a1
    move.w #52,d6
    bra.w Coop20V_Contact
Coop20V_Scan51:
    tst.b (Dynamic_Object_RAM_End-52*object_size+collision_flags).w
    bne.s Coop20V_Hit51
Coop20V_Scan50:
    tst.b (Dynamic_Object_RAM_End-51*object_size+collision_flags).w
    bne.s Coop20V_Hit50
Coop20V_Scan49:
    tst.b (Dynamic_Object_RAM_End-50*object_size+collision_flags).w
    bne.s Coop20V_Hit49
Coop20V_Scan48:
    tst.b (Dynamic_Object_RAM_End-49*object_size+collision_flags).w
    bne.s Coop20V_Hit48
    bra.w Coop20V_Scan47
Coop20V_Hit51:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-52*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan50
    lea (Dynamic_Object_RAM_End-52*object_size).w,a1
    move.w #51,d6
    bra.w Coop20V_Contact
Coop20V_Hit50:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-51*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan49
    lea (Dynamic_Object_RAM_End-51*object_size).w,a1
    move.w #50,d6
    bra.w Coop20V_Contact
Coop20V_Hit49:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-50*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan48
    lea (Dynamic_Object_RAM_End-50*object_size).w,a1
    move.w #49,d6
    bra.w Coop20V_Contact
Coop20V_Hit48:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-49*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan47
    lea (Dynamic_Object_RAM_End-49*object_size).w,a1
    move.w #48,d6
    bra.w Coop20V_Contact
Coop20V_Scan47:
    tst.b (Dynamic_Object_RAM_End-48*object_size+collision_flags).w
    bne.s Coop20V_Hit47
Coop20V_Scan46:
    tst.b (Dynamic_Object_RAM_End-47*object_size+collision_flags).w
    bne.s Coop20V_Hit46
Coop20V_Scan45:
    tst.b (Dynamic_Object_RAM_End-46*object_size+collision_flags).w
    bne.s Coop20V_Hit45
Coop20V_Scan44:
    tst.b (Dynamic_Object_RAM_End-45*object_size+collision_flags).w
    bne.s Coop20V_Hit44
    bra.w Coop20V_Scan43
Coop20V_Hit47:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-48*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan46
    lea (Dynamic_Object_RAM_End-48*object_size).w,a1
    move.w #47,d6
    bra.w Coop20V_Contact
Coop20V_Hit46:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-47*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan45
    lea (Dynamic_Object_RAM_End-47*object_size).w,a1
    move.w #46,d6
    bra.w Coop20V_Contact
Coop20V_Hit45:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-46*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan44
    lea (Dynamic_Object_RAM_End-46*object_size).w,a1
    move.w #45,d6
    bra.w Coop20V_Contact
Coop20V_Hit44:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-45*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan43
    lea (Dynamic_Object_RAM_End-45*object_size).w,a1
    move.w #44,d6
    bra.w Coop20V_Contact
Coop20V_Scan43:
    tst.b (Dynamic_Object_RAM_End-44*object_size+collision_flags).w
    bne.s Coop20V_Hit43
Coop20V_Scan42:
    tst.b (Dynamic_Object_RAM_End-43*object_size+collision_flags).w
    bne.s Coop20V_Hit42
Coop20V_Scan41:
    tst.b (Dynamic_Object_RAM_End-42*object_size+collision_flags).w
    bne.s Coop20V_Hit41
Coop20V_Scan40:
    tst.b (Dynamic_Object_RAM_End-41*object_size+collision_flags).w
    bne.s Coop20V_Hit40
    bra.w Coop20V_Scan39
Coop20V_Hit43:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-44*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan42
    lea (Dynamic_Object_RAM_End-44*object_size).w,a1
    move.w #43,d6
    bra.w Coop20V_Contact
Coop20V_Hit42:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-43*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan41
    lea (Dynamic_Object_RAM_End-43*object_size).w,a1
    move.w #42,d6
    bra.w Coop20V_Contact
Coop20V_Hit41:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-42*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan40
    lea (Dynamic_Object_RAM_End-42*object_size).w,a1
    move.w #41,d6
    bra.w Coop20V_Contact
Coop20V_Hit40:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-41*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan39
    lea (Dynamic_Object_RAM_End-41*object_size).w,a1
    move.w #40,d6
    bra.w Coop20V_Contact
Coop20V_Scan39:
    tst.b (Dynamic_Object_RAM_End-40*object_size+collision_flags).w
    bne.s Coop20V_Hit39
Coop20V_Scan38:
    tst.b (Dynamic_Object_RAM_End-39*object_size+collision_flags).w
    bne.s Coop20V_Hit38
Coop20V_Scan37:
    tst.b (Dynamic_Object_RAM_End-38*object_size+collision_flags).w
    bne.s Coop20V_Hit37
Coop20V_Scan36:
    tst.b (Dynamic_Object_RAM_End-37*object_size+collision_flags).w
    bne.s Coop20V_Hit36
    bra.w Coop20V_Scan35
Coop20V_Hit39:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-40*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan38
    lea (Dynamic_Object_RAM_End-40*object_size).w,a1
    move.w #39,d6
    bra.w Coop20V_Contact
Coop20V_Hit38:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-39*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan37
    lea (Dynamic_Object_RAM_End-39*object_size).w,a1
    move.w #38,d6
    bra.w Coop20V_Contact
Coop20V_Hit37:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-38*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan36
    lea (Dynamic_Object_RAM_End-38*object_size).w,a1
    move.w #37,d6
    bra.w Coop20V_Contact
Coop20V_Hit36:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-37*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan35
    lea (Dynamic_Object_RAM_End-37*object_size).w,a1
    move.w #36,d6
    bra.w Coop20V_Contact
Coop20V_Scan35:
    tst.b (Dynamic_Object_RAM_End-36*object_size+collision_flags).w
    bne.s Coop20V_Hit35
Coop20V_Scan34:
    tst.b (Dynamic_Object_RAM_End-35*object_size+collision_flags).w
    bne.s Coop20V_Hit34
Coop20V_Scan33:
    tst.b (Dynamic_Object_RAM_End-34*object_size+collision_flags).w
    bne.s Coop20V_Hit33
Coop20V_Scan32:
    tst.b (Dynamic_Object_RAM_End-33*object_size+collision_flags).w
    bne.s Coop20V_Hit32
    bra.w Coop20V_Scan31
Coop20V_Hit35:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-36*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan34
    lea (Dynamic_Object_RAM_End-36*object_size).w,a1
    move.w #35,d6
    bra.w Coop20V_Contact
Coop20V_Hit34:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-35*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan33
    lea (Dynamic_Object_RAM_End-35*object_size).w,a1
    move.w #34,d6
    bra.w Coop20V_Contact
Coop20V_Hit33:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-34*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan32
    lea (Dynamic_Object_RAM_End-34*object_size).w,a1
    move.w #33,d6
    bra.w Coop20V_Contact
Coop20V_Hit32:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-33*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan31
    lea (Dynamic_Object_RAM_End-33*object_size).w,a1
    move.w #32,d6
    bra.w Coop20V_Contact
Coop20V_Scan31:
    tst.b (Dynamic_Object_RAM_End-32*object_size+collision_flags).w
    bne.s Coop20V_Hit31
Coop20V_Scan30:
    tst.b (Dynamic_Object_RAM_End-31*object_size+collision_flags).w
    bne.s Coop20V_Hit30
Coop20V_Scan29:
    tst.b (Dynamic_Object_RAM_End-30*object_size+collision_flags).w
    bne.s Coop20V_Hit29
Coop20V_Scan28:
    tst.b (Dynamic_Object_RAM_End-29*object_size+collision_flags).w
    bne.s Coop20V_Hit28
    bra.w Coop20V_Scan27
Coop20V_Hit31:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-32*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan30
    lea (Dynamic_Object_RAM_End-32*object_size).w,a1
    move.w #31,d6
    bra.w Coop20V_Contact
Coop20V_Hit30:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-31*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan29
    lea (Dynamic_Object_RAM_End-31*object_size).w,a1
    move.w #30,d6
    bra.w Coop20V_Contact
Coop20V_Hit29:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-30*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan28
    lea (Dynamic_Object_RAM_End-30*object_size).w,a1
    move.w #29,d6
    bra.w Coop20V_Contact
Coop20V_Hit28:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-29*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan27
    lea (Dynamic_Object_RAM_End-29*object_size).w,a1
    move.w #28,d6
    bra.w Coop20V_Contact
Coop20V_Scan27:
    tst.b (Dynamic_Object_RAM_End-28*object_size+collision_flags).w
    bne.s Coop20V_Hit27
Coop20V_Scan26:
    tst.b (Dynamic_Object_RAM_End-27*object_size+collision_flags).w
    bne.s Coop20V_Hit26
Coop20V_Scan25:
    tst.b (Dynamic_Object_RAM_End-26*object_size+collision_flags).w
    bne.s Coop20V_Hit25
Coop20V_Scan24:
    tst.b (Dynamic_Object_RAM_End-25*object_size+collision_flags).w
    bne.s Coop20V_Hit24
    bra.w Coop20V_Scan23
Coop20V_Hit27:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-28*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan26
    lea (Dynamic_Object_RAM_End-28*object_size).w,a1
    move.w #27,d6
    bra.w Coop20V_Contact
Coop20V_Hit26:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-27*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan25
    lea (Dynamic_Object_RAM_End-27*object_size).w,a1
    move.w #26,d6
    bra.w Coop20V_Contact
Coop20V_Hit25:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-26*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan24
    lea (Dynamic_Object_RAM_End-26*object_size).w,a1
    move.w #25,d6
    bra.w Coop20V_Contact
Coop20V_Hit24:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-25*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan23
    lea (Dynamic_Object_RAM_End-25*object_size).w,a1
    move.w #24,d6
    bra.w Coop20V_Contact
Coop20V_Scan23:
    tst.b (Dynamic_Object_RAM_End-24*object_size+collision_flags).w
    bne.s Coop20V_Hit23
Coop20V_Scan22:
    tst.b (Dynamic_Object_RAM_End-23*object_size+collision_flags).w
    bne.s Coop20V_Hit22
Coop20V_Scan21:
    tst.b (Dynamic_Object_RAM_End-22*object_size+collision_flags).w
    bne.s Coop20V_Hit21
Coop20V_Scan20:
    tst.b (Dynamic_Object_RAM_End-21*object_size+collision_flags).w
    bne.s Coop20V_Hit20
    bra.w Coop20V_Scan19
Coop20V_Hit23:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-24*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan22
    lea (Dynamic_Object_RAM_End-24*object_size).w,a1
    move.w #23,d6
    bra.w Coop20V_Contact
Coop20V_Hit22:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-23*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan21
    lea (Dynamic_Object_RAM_End-23*object_size).w,a1
    move.w #22,d6
    bra.w Coop20V_Contact
Coop20V_Hit21:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-22*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan20
    lea (Dynamic_Object_RAM_End-22*object_size).w,a1
    move.w #21,d6
    bra.w Coop20V_Contact
Coop20V_Hit20:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-21*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan19
    lea (Dynamic_Object_RAM_End-21*object_size).w,a1
    move.w #20,d6
    bra.w Coop20V_Contact
Coop20V_Scan19:
    tst.b (Dynamic_Object_RAM_End-20*object_size+collision_flags).w
    bne.s Coop20V_Hit19
Coop20V_Scan18:
    tst.b (Dynamic_Object_RAM_End-19*object_size+collision_flags).w
    bne.s Coop20V_Hit18
Coop20V_Scan17:
    tst.b (Dynamic_Object_RAM_End-18*object_size+collision_flags).w
    bne.s Coop20V_Hit17
Coop20V_Scan16:
    tst.b (Dynamic_Object_RAM_End-17*object_size+collision_flags).w
    bne.s Coop20V_Hit16
    bra.w Coop20V_Scan15
Coop20V_Hit19:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-20*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan18
    lea (Dynamic_Object_RAM_End-20*object_size).w,a1
    move.w #19,d6
    bra.w Coop20V_Contact
Coop20V_Hit18:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-19*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan17
    lea (Dynamic_Object_RAM_End-19*object_size).w,a1
    move.w #18,d6
    bra.w Coop20V_Contact
Coop20V_Hit17:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-18*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan16
    lea (Dynamic_Object_RAM_End-18*object_size).w,a1
    move.w #17,d6
    bra.w Coop20V_Contact
Coop20V_Hit16:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-17*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan15
    lea (Dynamic_Object_RAM_End-17*object_size).w,a1
    move.w #16,d6
    bra.w Coop20V_Contact
Coop20V_Scan15:
    tst.b (Dynamic_Object_RAM_End-16*object_size+collision_flags).w
    bne.s Coop20V_Hit15
Coop20V_Scan14:
    tst.b (Dynamic_Object_RAM_End-15*object_size+collision_flags).w
    bne.s Coop20V_Hit14
Coop20V_Scan13:
    tst.b (Dynamic_Object_RAM_End-14*object_size+collision_flags).w
    bne.s Coop20V_Hit13
Coop20V_Scan12:
    tst.b (Dynamic_Object_RAM_End-13*object_size+collision_flags).w
    bne.s Coop20V_Hit12
    bra.w Coop20V_Scan11
Coop20V_Hit15:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-16*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan14
    lea (Dynamic_Object_RAM_End-16*object_size).w,a1
    move.w #15,d6
    bra.w Coop20V_Contact
Coop20V_Hit14:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-15*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan13
    lea (Dynamic_Object_RAM_End-15*object_size).w,a1
    move.w #14,d6
    bra.w Coop20V_Contact
Coop20V_Hit13:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-14*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan12
    lea (Dynamic_Object_RAM_End-14*object_size).w,a1
    move.w #13,d6
    bra.w Coop20V_Contact
Coop20V_Hit12:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-13*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan11
    lea (Dynamic_Object_RAM_End-13*object_size).w,a1
    move.w #12,d6
    bra.w Coop20V_Contact
Coop20V_Scan11:
    tst.b (Dynamic_Object_RAM_End-12*object_size+collision_flags).w
    bne.s Coop20V_Hit11
Coop20V_Scan10:
    tst.b (Dynamic_Object_RAM_End-11*object_size+collision_flags).w
    bne.s Coop20V_Hit10
Coop20V_Scan9:
    tst.b (Dynamic_Object_RAM_End-10*object_size+collision_flags).w
    bne.s Coop20V_Hit9
Coop20V_Scan8:
    tst.b (Dynamic_Object_RAM_End-9*object_size+collision_flags).w
    bne.s Coop20V_Hit8
    bra.w Coop20V_Scan7
Coop20V_Hit11:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-12*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan10
    lea (Dynamic_Object_RAM_End-12*object_size).w,a1
    move.w #11,d6
    bra.w Coop20V_Contact
Coop20V_Hit10:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-11*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan9
    lea (Dynamic_Object_RAM_End-11*object_size).w,a1
    move.w #10,d6
    bra.w Coop20V_Contact
Coop20V_Hit9:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-10*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan8
    lea (Dynamic_Object_RAM_End-10*object_size).w,a1
    move.w #9,d6
    bra.w Coop20V_Contact
Coop20V_Hit8:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-9*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan7
    lea (Dynamic_Object_RAM_End-9*object_size).w,a1
    move.w #8,d6
    bra.w Coop20V_Contact
Coop20V_Scan7:
    tst.b (Dynamic_Object_RAM_End-8*object_size+collision_flags).w
    bne.s Coop20V_Hit7
Coop20V_Scan6:
    tst.b (Dynamic_Object_RAM_End-7*object_size+collision_flags).w
    bne.s Coop20V_Hit6
Coop20V_Scan5:
    tst.b (Dynamic_Object_RAM_End-6*object_size+collision_flags).w
    bne.s Coop20V_Hit5
Coop20V_Scan4:
    tst.b (Dynamic_Object_RAM_End-5*object_size+collision_flags).w
    bne.s Coop20V_Hit4
    bra.w Coop20V_Scan3
Coop20V_Hit7:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-8*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan6
    lea (Dynamic_Object_RAM_End-8*object_size).w,a1
    move.w #7,d6
    bra.w Coop20V_Contact
Coop20V_Hit6:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-7*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan5
    lea (Dynamic_Object_RAM_End-7*object_size).w,a1
    move.w #6,d6
    bra.w Coop20V_Contact
Coop20V_Hit5:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-6*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan4
    lea (Dynamic_Object_RAM_End-6*object_size).w,a1
    move.w #5,d6
    bra.w Coop20V_Contact
Coop20V_Hit4:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-5*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan3
    lea (Dynamic_Object_RAM_End-5*object_size).w,a1
    move.w #4,d6
    bra.w Coop20V_Contact
Coop20V_Scan3:
    tst.b (Dynamic_Object_RAM_End-4*object_size+collision_flags).w
    bne.s Coop20V_Hit3
Coop20V_Scan2:
    tst.b (Dynamic_Object_RAM_End-3*object_size+collision_flags).w
    bne.s Coop20V_Hit2
Coop20V_Scan1:
    tst.b (Dynamic_Object_RAM_End-2*object_size+collision_flags).w
    bne.s Coop20V_Hit1
Coop20V_Scan0:
    tst.b (Dynamic_Object_RAM_End-1*object_size+collision_flags).w
    bne.s Coop20V_Hit0
    bra.w Coop20V_NoContact
Coop20V_Hit3:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-4*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan2
    lea (Dynamic_Object_RAM_End-4*object_size).w,a1
    move.w #3,d6
    bra.w Coop20V_Contact
Coop20V_Hit2:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-3*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan1
    lea (Dynamic_Object_RAM_End-3*object_size).w,a1
    move.w #2,d6
    bra.w Coop20V_Contact
Coop20V_Hit1:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-2*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_Scan0
    lea (Dynamic_Object_RAM_End-2*object_size).w,a1
    move.w #1,d6
    bra.w Coop20V_Contact
Coop20V_Hit0:
    ; All stock collision widths are unsigned bytes (0..255).
    ; A modular X displacement outside [-255,271] cannot overlap.
    move.w (Dynamic_Object_RAM_End-1*object_size+x_pos).w,d0
    sub.w d2,d0
    addi.w #255,d0
    cmpi.w #526,d0
    bhi.w Coop20V_NoContact
    lea (Dynamic_Object_RAM_End-1*object_size).w,a1
    move.w #0,d6
    bra.w Coop20V_Contact
Coop20V_NoContact:
    lea (Dynamic_Object_RAM_End).w,a1
    move.w #-1,d6
    moveq #0,d0
    rts
Coop20V_Contact:
    ; Stock narrow phase, with direct resume into the remaining scan.
    ; The original special MTZ lava height check remains in its native code.
    move.b collision_flags(a1),d0
    andi.w #$3F,d0
    add.w d0,d0
    lea (Touch_Sizes).l,a2
    adda.w d0,a2
    moveq #0,d1
    move.b (a2)+,d1
    move.w x_pos(a1),d0
    sub.w d1,d0
    sub.w d2,d0
    bcc.s .right
    add.w d1,d1
    add.w d1,d0
    bcs.s .height
    bra.s .next
.right:
    cmp.w d4,d0
    bhi.s .next
.height:
    moveq #0,d1
    move.b (a2)+,d1
    cmpi.b #ObjID_LavaMarker,id(a1)
    beq.s .lava
    move.w y_pos(a1),d0
    sub.w d1,d0
    sub.w d3,d0
    bcc.s .below
    add.w d1,d1
    add.w d1,d0
    bcs.s .hit
    bra.s .next
.below:
    cmp.w d5,d0
    bhi.s .next
.hit:
    jmp (Touch_ChkValue).l
.lava:
    jmp (Coop20V_StockHeight).l
.next:
    subq.w #1,d6
    bmi.w Coop20V_NoContact
    move.w d6,d0
    lsl.w #2,d0
    lea (Coop20V_ScanTable).l,a2
    jmp (a2,d0.w)

; Exact horizontal overlap for normal 16-bit coordinates. For positions
; near either wrap boundary, retain the original carry-sensitive code.
; No sorting assumption: every ring remains eligible in original order.
Coop20V_RingScan:
    tst.w (Two_player_mode).w
    beq.s .stock
    cmpi.w #12,d2
    blo.s .stock
    cmpi.w #65513,d2
    bhi.s .stock
.loop:
    tst.w (a1)
    bne.s .next
    move.w 2(a1),d0
    sub.w d2,d0
    addq.w #6,d0
    cmpi.w #28,d0
    bls.s .hit
.next:
    addq.w #6,a1
    cmpa.l a1,a2
    bne.s .loop
    rts
.hit:
    jmp (Coop20V_RingY).l
.stock:
    tst.w (a1)
    bne.s .stockNext
    move.w 2(a1),d0
    sub.w d1,d0
    sub.w d2,d0
    bcc.s .stockRight
    add.w d6,d0
    bcs.s .hit
    bra.s .stockNext
.stockRight:
    cmp.w d4,d0
    bls.s .hit
.stockNext:
    addq.w #6,a1
    cmpa.l a1,a2
    bne.s .stock
    rts

 ; Water H-INT dispatcher, same phase machine and event ordering as 20U.
; Only save d0 on counter-only/split events; a0/a1 only during CRAM writes.
Coop20V_WaterIRQ:
    move.l d0,-(sp)
    moveq #0,d0
    move.b (CPZ16HD_Phase).w,d0
    addq.b #1,(CPZ16HD_Phase).w
    btst #1,(CPZ16HD_ActiveFlags).w
    bne.s .withTop
    tst.b d0
    beq.s .bottomPrepare
    cmpi.b #1,d0
    beq.w .split
    cmpi.b #2,d0
    beq.w .bottomColor
    bra.w .finish
.bottomPrepare:
    move.b (CPZ16HD_ActiveBottom).w,d0
    bra.w .counterReturn
.withTop:
    btst #4,(CPZ16HD_ActiveFlags).w
    bne.s .near
    tst.b d0
    beq.s .topPrepare
    cmpi.b #1,d0
    beq.s .topColor
    cmpi.b #2,d0
    beq.w .split
    cmpi.b #3,d0
    beq.w .bottomColor
    bra.w .finish
.topPrepare:
    move.b (CPZ16HD_ActiveSplit).w,d0
    bra.w .counterReturn
.topColor:
    moveq #0,d0
    move.b (CPZ16HD_ActiveBottom).w,d0
    btst #3,(CPZ16HD_ActiveFlags).w
    bne.s .topCounterReady
    move.w #223,d0
.topCounterReady:
    bra.s .paletteCounter
.near:
    tst.b d0
    beq.s .nearColor
    cmpi.b #1,d0
    beq.s .nearDummy
    cmpi.b #2,d0
    beq.s .split
    cmpi.b #3,d0
    beq.s .bottomColor
    bra.s .finish
.nearColor:
    move.b (CPZ16HD_ActiveSplit).w,d0
.paletteCounter:
    ori.w #$8A00,d0
    move.w d0,(VDP_control_port).l
    bsr.s .palette
    bra.s .return
.nearDummy:
    moveq #0,d0
    move.b (CPZ16HD_ActiveBottom).w,d0
    btst #3,(CPZ16HD_ActiveFlags).w
    bne.s .counterReturn
    move.w #223,d0
    bra.s .counterReturn
.split:
    move.w #$8ADF,(VDP_control_port).l
    btst #3,(CPZ16HD_ActiveFlags).w
    bne.s .keepFlag
    clr.w (Hint_flag).w
.keepFlag:
    move.l (sp)+,d0
    jmp (CPZ16HD_StockBody).l
.bottomColor:
    bsr.s .palette
.finish:
    clr.w (Hint_flag).w
    move.w #$8ADF,(VDP_control_port).l
    jsr (CPZ16HD_DeferredUpdates).l
    bra.s .return
.counterReturn:
    ori.w #$8A00,d0
    move.w d0,(VDP_control_port).l
.return:
    move.l (sp)+,d0
    rte
.palette:
    movem.l a0-a1,-(sp)
    lea (Underwater_palette).w,a0
    lea (VDP_data_port).l,a1
    move.l #vdpComm($0000,CRAM,WRITE),VDP_control_port-VDP_data_port(a1)
    rept 32
    move.l (a0)+,(a1)
    endm
    movem.l (sp)+,a0-a1
    rts
Coop20V_P1Reserved:
    cmpa.w #TitleCard_ActNumber,a0
    bne.s .surfaces
    cmpi.b #wing_fortress_zone,(Current_Zone).w
    bne.s .surfaces
    cmpi.b #ObjID_TitleCard,id(a0)
    beq.s .skip
.surfaces:
    cmpa.w #CPZ2P_WaterSurface1,a0
    beq.s .skip
    cmpa.w #CPZ2P_WaterSurface2,a0
    beq.s .skip
    jmp (Coop20V_P1Sanity).l
.skip:
    jmp (BuildSprites_P1_NextObj).l
Coop20V_P2Reserved:
    cmpa.w #WaterSurface1,a0
    beq.s .skip
    cmpa.w #WaterSurface2,a0
    beq.s .skip
    jmp (Coop20V_P2Sanity).l
.skip:
    jmp (BuildSprites_P2_NextObj).l
Coop20V_MP1Reserved:
    cmpa.w #TitleCard_ActNumber,a0
    bne.s .surfaces
    cmpi.b #wing_fortress_zone,(Current_Zone).w
    bne.s .surfaces
    cmpi.b #ObjID_TitleCard,id(a0)
    beq.s .skip
.surfaces:
    cmpa.w #CPZ2P_WaterSurface1,a0
    beq.s .skip
    cmpa.w #CPZ2P_WaterSurface2,a0
    beq.s .skip
    jmp (Coop20V_MP1Sanity).l
.skip:
    jmp (MTZ16WU_BuildSprites_P1_NextObj).l
Coop20V_MP2Reserved:
    cmpa.w #WaterSurface1,a0
    beq.s .skip
    cmpa.w #WaterSurface2,a0
    beq.s .skip
    jmp (Coop20V_MP2Sanity).l
.skip:
    jmp (MTZ16WU_BuildSprites_P2_NextObj).l
; Same WFZ/SCZ flight predicate, without the nested JSR/BSR/RTS chain.
Coop20V_FlightFilter:
    tst.w (Two_player_mode).w
    beq.s .allow
    cmpi.b #wing_fortress_zone,(Current_Zone).w
    bne.s .allow
    cmpi.b #1,(SCZ2FlightActive16YQ).w
    bne.s .allow
    cmpa.w #MainCharacter,a0
    beq.s .deny
    move.b render_flags(a0),d0
    andi.b #1<<render_flags.level_fg|1<<render_flags.level_bg,d0
    beq.s .allow
    cmpi.b #ObjID_Tornado,id(a0)
    beq.s .allow
    cmpi.b #ObjID_Balkiry,id(a0)
    bne.s .deny
    cmpi.b #$FD,subtype(a0)
    beq.s .allow
.deny:
    moveq #1,d0
    rts
.allow:
    moveq #0,d0
    rts
    even
Coop20V_End:
    if Coop20V_End>$3E0000
        error "20V exceeds reserved ROM space"
    endif
    shared Touch_Rings_Loop,Coop20V_RingY,Touch_NextRing,Touch_CheckCollision,CPZ16HD_HInt
    shared Coop20V_TouchScan,Coop20V_RingScan,Coop20V_WaterIRQ,Coop20V_End
    shared Coop20V_P1Check,Coop20V_P1Sanity,Coop20V_P2Check,Coop20V_P2Sanity
    shared Coop20V_MP1Check,Coop20V_MP1Sanity,Coop20V_MP2Check,Coop20V_MP2Sanity
    shared Coop20V_P1Reserved,Coop20V_P2Reserved,Coop20V_MP1Reserved,Coop20V_MP2Reserved
    shared SCZ2P2Filter16YQ,Coop20V_FlightFilter,TitleCard_ActNumber,CPZ2P_WaterSurface1,CPZ2P_WaterSurface2,WaterSurface1,WaterSurface2,Dynamic_Object_RAM,Dynamic_Object_RAM_End
    shared Coop20V_ScanTable,Coop20V_NoContact,Coop20V_Contact
    shared Touch_Sizes,Touch_ChkValue,Coop20V_StockHeight,Current_ZoneAndAct

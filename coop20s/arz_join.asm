; Native Obj15 geometry entry and first instruction after its setup.
ARZSwingNativeGeometry equ $1301E
ARZSwingNativeResume equ $13026

    !org CPZ1SelectFastP1.stock
    jmp (ARZSelectP1).l
    !org CPZ1SelectFastP2.stock
    jmp (ARZSelectP2).l

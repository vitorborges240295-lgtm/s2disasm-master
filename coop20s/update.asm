; Sonic 2 Coop 20S - source-integrated recovery, fixed layout.
; Source base: the supplied 19O-era s2disasm. Additional ROM contents recovered from 20M..20S.
; The original absolute layout MUST be retained. The native code below is assembled as part of s2.asm.
	if *<>$400000
		error "20S recovery requires the original 4 MiB layout"
	endif
	if StartOfRom<>$000000
		error "20S layout changed: StartOfRom"
	endif
	if DisplaySprite<>$019BE4
		error "20S layout changed: DisplaySprite"
	endif
	if DisplaySprite2<>$019C02
		error "20S layout changed: DisplaySprite2"
	endif
	if SolidObject_Always<>$01D528
		error "20S layout changed: SolidObject_Always"
	endif
	if SlopedSolid<>$01D580
		error "20S layout changed: SlopedSolid"
	endif
	if SolidObject45<>$01D630
		error "20S layout changed: SolidObject45"
	endif
	if PlatformObject<>$01D9EA
		error "20S layout changed: PlatformObject"
	endif
	if SlopedPlatform<>$01DA42
		error "20S layout changed: SlopedPlatform"
	endif
	include "coop20s/20M_recuperado.asm"
	include "coop20s/20N_recuperado.asm"
	include "coop20s/20O_recuperado.asm"
	include "coop20s/20P_recuperado.asm"
	include "coop20s/20Q_recuperado.asm"
	include "coop20s/20R_recuperado.asm"
	include "coop20s/20S_recuperado.asm"
	include "coop20s/20T_performance.asm"
	include "coop20s/20U_performance.asm"
	include "coop20s/20V_performance.asm"
	!org $400000

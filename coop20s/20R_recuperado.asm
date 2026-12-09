; 20Q -> 20R: recovered from the exact ROM, fixed offsets.
; Assembled by s2.asm, not an IPS patch. Original source unavailable for recovered words.

; Limite compartilhado Sonic/Tails 2P. 1P permanece 32.
	!org $3D7906
Coop20R_LimiteAneis:
	moveq #16,d0

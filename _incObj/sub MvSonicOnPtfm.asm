; ---------------------------------------------------------------------------
; Subroutine to	update Sonic's position when standing on a platform.
; Also matches his X-position for moving platforms.
;
; input:
;	d2.w = platform X-position of previous frame
;	d3.w = platform height (MoveWithPlatform_CustomHeight only)
; ---------------------------------------------------------------------------

MvSonicOnPtfm:	; custom platform height (in d3)
		lea		(v_player).w,a1		; get Sonic object
		move.w	obY(a0),d0			; get Y-position of platform
		sub.w	d3,d0				; subtract input height from platform Y-position
		bra.s	MoveWithPlatform	; skip over
; ===========================================================================

MvSonicOnPtfm2:	; assume platform height (fixed to 9px)
		lea		(v_player).w,a1		; get Sonic object
		move.w	obY(a0),d0			; get Y-position of platform
		subi.w	#9,d0				; subtract assumed height of 9px from platform Y-position
	; Sonic 2 uses a value stored to d3 instead of #9 (likely to account for Tails)
; ---------------------------------------------------------------------------

; MvSonic2:
MoveWithPlatform:
		tst.b	obCtrlLock(a1)		; are collisions disabled for Sonic?
		bmi.s	.return				; if yes, branch
		cmpi.b	#6,obRoutine(a1)	; is Sonic dead?
		bhs.s	.return				; if yes, branch
		tst.w	(v_debuguse).w		; is debug mode being used?
		bne.s	.return				; if yes, branch

		moveq	#0,d1
		move.b	obHeight(a1),d1		; get Sonic's current height
		sub.w	d1,d0				; d1 = Y-position so Sonic's feet are on the platform
		move.w	d0,obY(a1)			; set that as Sonic's new Y-position

		sub.w	obX(a0),d2			; d2 = X-delta of platform since last frame
		sub.w	d2,obX(a1)			; update Sonic's X-position to move with the platform
		move.w	obX(a1),d2			; copy for below

	; RetroKoH Move Shields with Sonic
; NOTE: I don't apply this to invincibiliity for two reasons:
; 1. It'd be a bit too complicated to apply to the main position, AND all of its subsprites.
; 2. With the trailing effect, it's not any sort of noticeable issue to have it lag behind slightly.
		lea		(v_shieldobj).w,a2
		tst.l	obAddr(a2)
		beq.s	.noShield
	; First, check to adjust for balancing
		move.w	d2,d3				; copy x-pos to d3 for later
		move.w	#$A,d1
		move.b	obStatus(a2),d4		; copy shield's status bit

	if CDBalancing
		cmpi.b	#aniID_Balance2,obAnim(a1)
		beq.s	.shift
		cmpi.b	#aniID_Balance3,obAnim(a1)
		bne.s	.noshift
		bchg	#staFacing,d4
		move.w	#4,d1
	else	
		cmpi.b	#aniID_Balance,obAnim(a1)
		bne.s	.noshift
	endif

	.shift:
		sub.w	d1,d2
		btst	#staFlipX,d4		; x-flip sprite bit
		beq.s	.noshift
		add.w	d1,d1
		add.w	d1,d2

	.noshift:
	; Finally, apply position
		move.w	d2,obX(a2)
		move.w	d0,obY(a2)
		move.w	d3,d2				; return original x-pos to d2
	; Move Shields with Sonic End
	
	.noShield:
	if SpinDashEnabled==1
	; RetroKoH Move Spindash dust with Sonic
		lea		(v_playerdust).w,a2
		cmpi.b	#1,obAnim(a2)
		bne.s	.return
		move.w	d2,obX(a2)
		move.w	d0,obY(a2)
	endif

	.return:
		rts	
; End of function MvSonicOnPtfm
; ===========================================================================
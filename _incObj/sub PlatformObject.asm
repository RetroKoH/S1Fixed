; ---------------------------------------------------------------------------
; Subroutine to detect collision with a platform, and update relevant flags.
; Platform height is assumed to be 8px.
;
; input:
;	d0.w = y position (Plat_NoXCheck_AltY only)
;	d1.w = platform width
; 
; output:
;	d2.w = Sonic's y position
;	a1 = address of OST of Sonic
;	a2 = address of OST of platform that Sonic is already on
; 
; usage:
;		moveq	#0,d1
;		move.b	obActWid(a0),d1
;		bsr.w	PlatformObject
; ---------------------------------------------------------------------------

PlatformObject:
		lea		(v_player).w,a1
		tst.w	obVelY(a1)				; is Sonic moving up/jumping?
		bmi.w	Plat_Exit				; if yes, branch

	; perform x-axis range check
		move.w	obX(a1),d0
		sub.w	obX(a0),d0				; d0 = Sonic's distance from centre of platform (-ve if left of centre)
		add.w	d1,d0
		bmi.w	Plat_Exit				; branch if Sonic is left of the platform
		add.w	d1,d1
		cmp.w	d1,d0
		bhs.w	Plat_Exit				; branch if Sonic is right of the platform

; jump here to skip x-position check
Plat_NoXCheck:
		move.w	obY(a0),d0
		subq.w	#8,d0					; assume platform is 8px tall

; jump here to skip x-position check and use custom y-position
; Platform3:
Plat_NoXCheck_AltY:
	; perform y-axis range check
		move.w	obY(a1),d2
		move.b	obHeight(a1),d1
		ext.w	d1
		add.w	d2,d1					; d1 = y pos of Sonic's bottom edge
		addq.w	#4,d1
		sub.w	d1,d0					; d0 = distance between top of platform and Sonic's bottom edge (-ve if below platform)
		bhi.w	Plat_Exit				; branch if Sonic is above platform
		cmpi.w	#-16,d0
		blo.w	Plat_Exit				; branch if Sonic is more than 16px below top of platform

		; FixBugs: Fix getting stuck on platforms when entering debug mode
		tst.w	(v_debuguse).w			; ++ is debug mode active?
		bne.w	Plat_Exit				; ++ if yes, prevent getting stuck to platform
		tst.b	obCtrlLock(a1)			; are collisions disabled for Sonic?
		bmi.w	Plat_Exit				; if yes, branch
		cmpi.b	#6,obRoutine(a1)		; is Sonic dead?
		bhs.w	Plat_Exit				; If yes, branch
		add.w	d0,d2
		addq.w	#3,d2
		move.w	d2,obY(a1)
		addq.b	#2,obRoutine(a0)		; increment object's routine counter

; jump here to skip all checks
Plat_NoCheck:
		btst	#staOnObj,obStatus(a1)	; is Sonic on a platform already?
		beq.s	.no
		movea.w	obPlatformAddr(a1),a2	; a2 = object being stood upon (RetroKoH obPlatform SST mod)
		bclr	#staSonicOnObj,obStatus(a2)
		clr.b	ob2ndRout(a2)
		cmpi.b	#4,obRoutine(a2)
		bne.s	.no
		subq.b	#2,obRoutine(a2)

	.no:
		move.w	a0,obPlatformAddr(a1)	; store current platform OST address to index
		clr.b	obAngle(a1)
		clr.w	obVelY(a1)
		move.w	obVelX(a1),obInertia(a1)
		btst	#staAir,obStatus(a1)	; is Sonic in the air/jumping?
		beq.s	.notinair				; if not, branch
		move.l	a0,-(sp)
		movea.l	a1,a0
		jsr		(Sonic_ResetOnFloor).l
		movea.l	(sp)+,a0

	.notinair:
		bset	#staOnObj,obStatus(a1)
		bset	#staSonicOnObj,obStatus(a0)

Plat_Exit:
		rts	
; End of function PlatformObject
; ===========================================================================

; ---------------------------------------------------------------------------
; Sloped platform subroutine (GHZ collapsing ledges and	SLZ seesaws)
;
; input:
;	d1.w = platform half width
;	a2 = address of heightmap data
; 
; output:
;	d2.w = Sonic's y position
;	d3.l = height of platform where Sonic is standing
;	a1 = address of OST of Sonic
; 
; usage:
;		move.w	#$30,d1					; width
;		lea	(Ledge_SlopeData).l,a2			; heightmap
;		bsr.w	SlopeObject
; ---------------------------------------------------------------------------
; See also: SlopeObject_AssumeStoodOn inside Object 1A - Collapsing GHZ Ledges

SlopeObject:
		lea		(v_player).w,a1
		tst.w	obVelY(a1)				; is Sonic moving up/jumping?
		bmi.w	Plat_Exit				; if yes, branch

		move.w	obX(a1),d0
		sub.w	obX(a0),d0
		add.w	d1,d0					; d0 = x pos of Sonic on platform
		bmi.s	Plat_Exit				; branch if Sonic is left of the platform
		add.w	d1,d1
		cmp.w	d1,d0
		bhs.s	Plat_Exit				; branch if Sonic is right of the platform

		btst	#renXFlip,obRender(a0)	; is object's sprite flipped horizontally?
		beq.s	.noflip					; if not, branch
		not.w	d0
		add.w	d1,d0					; reverse position if platform is xflipped

	; loc_754A:
	.noflip:
		lsr.w	#1,d0
		moveq	#0,d3
		move.b	(a2,d0.w),d3			; get byte from heightmap
		move.w	obY(a0),d0
		sub.w	d3,d0
		bra.w	Plat_NoXCheck_AltY		; detect y collision and make Sonic stand on the platform
; End of function SlopeObject
; ===========================================================================

; ---------------------------------------------------------------------------
; Alternate version of PlatformObject with custom solidity height input,
; instead of assuming 8px (only used by swinging platforms on chain links)
;
; input:
;	d1 = platform width
;	d3 = platform height
; ---------------------------------------------------------------------------

; Swing_Solid:
PlatformObject_CustomHeight:
		lea		(v_player).w,a1
		tst.w	obVelY(a1)				; is Sonic moving up/jumping?
		bmi.w	Plat_Exit				; if yes, branch

		move.w	obX(a1),d0
		sub.w	obX(a0),d0
		add.w	d1,d0
		bmi.w	Plat_Exit				; branch if Sonic is left of the platform
		add.w	d1,d1
		cmp.w	d1,d0
		bhs.w	Plat_Exit				; branch if Sonic is right of the platform

		move.w	obY(a0),d0
		sub.w	d3,d0
		bra.w	Plat_NoXCheck_AltY		; use custom platform height defined in d3
; End of function PlatformObject_CustomHeight
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine allowing Sonic to walk or jump off a platform
; 
; input:
;	d1 = platform width/2
; ---------------------------------------------------------------------------

ExitPlatform:
		move.w	d1,d2						; copy input width to d2
; ---------------------------------------------------------------------------

ExitPlatform2:
		add.w	d2,d2						; double input platform width
		lea		(v_player).w,a1				; load Sonic player object

		; s1disasm FixBugs: Fix getting stuck on platforms when entering debug mode
		tst.w	(v_debuguse).w				; is debug mode active?
		bne.s	.exitedPlatform				; if yes, exit platform right away

		btst	#staAir,obStatus(a1)		; Is Sonic in the air?
		bne.s	.exitedPlatform				; if yes, branch and clear bits

		move.w	obX(a1),d0					; get Sonic's X-position
		sub.w	obX(a0),d0					; subtract platform's X-position
		add.w	d1,d0						; add half platform width
		bmi.s	.exitedPlatform				; if Sonic is to the left of the platform, branch
		cmp.w	d2,d0						; is Sonic to the right of the platform?
		blo.s	.return						; if not, stay on platform

	.exitedPlatform:
		bclr	#staOnObj,obStatus(a1)		; Clear Sonic's obObj bit
		move.b	#2,obRoutine(a0)			; reset platform to "Sonic is not standing on me" routine (always second)
		bclr	#staSonicOnObj,obStatus(a0)	; Clear the object's standing bit

	.return:
		rts	
; End of function ExitPlatform
; ===========================================================================
; ---------------------------------------------------------------------------
; Object - Water splash (LZ)
; Reworked by RetroKoH to only spawn once at level start
; ---------------------------------------------------------------------------

Splash:
		_move.l	#Spla_Hide,obAddr(a0)
		move.l	#Map_Splash,obMap(a0)
		move.w	#priority1,obPriority(a0)		; RetroKoH/Devon S3K+ Priority Manager
		move.b	#$10,obDispWid(a0)
		move.w	#make_art_tile(ArtTile_Splash,2,0),obGfx(a0)
		rts
; ===========================================================================

; New routine for MoDule Exit Water Jump Height fix
Spla_Wait:
		btst	#staWater,(v_player+obStatus).w	; is Sonic actually underwater?
		bne.s	.cancel							; if yes, cancel splash
	; if not, check whether we should splash
	; Per MoDule's guide, Sonic can be below the water surface but not be underwater IF
	; jumping pushes his Y coordinate below the water's surface. His guide fixes speed being
	; curtailed jumping out of this shallow water, but that also cancels the splash, which seems weird.
		move.w	(v_waterpos_actual).w,d0
		cmp.w	(v_player+obY).w,d0				; has Sonic reached the surface?
		blt.s	Spla_Hide						; if still below it, wait
		
		move.w	#sfx_Splash,d0
		jsr		(QueueSound2).w
		bra.s	Spla_Activate					; quick-start the splash animation

	.cancel:
		obj_addr	#Spla_Hide					; if Sonic doesn't reach the surface, cancel splash

Spla_Hide:
		rts										; hide on init, or when animation is complete
; ===========================================================================

Spla_Activate:
		obj_addr	#Spla_Display
		ori.b	#4,obRender(a0)
		move.w	(v_player+obX).w,obX(a0)		; copy X-axis position from Sonic
		clr.w	obAniFrame(a0)					; reset animation and frame duration
; ---------------------------------------------------------------------------

Spla_Display:
		tst.b	obRoutine(a0)					; did animation finish?
		bne.s	.hide							; if yes, branch and hide object
		move.w	(v_waterpos_actual).w,obY(a0)	; copy Y-axis position from water height
		lea		Ani_Splash(pc),a1
		jsr		(AnimateSprite).w
		jmp		(DisplaySprite).l
; ===========================================================================

	.hide:
		clr.b	obRoutine(a0)
		obj_addr	#Spla_Hide
		rts
; ===========================================================================
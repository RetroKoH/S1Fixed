; ---------------------------------------------------------------------------
; Object 4F - Splats enemy (Unused)
; Imported from prototype, modified to work similarly to the 2013 remake
; ---------------------------------------------------------------------------
; OST Constants
obSplat_BounceCt:			equ objoff_30		; 1 byte | number of bounces before turning
; ---------------------------------------------------------------------------

Splats:
		moveq	#0,d0
		move.b	obRoutine(a0),d0
		move.w	Splats_Index(pc,d0.w),d1
		jmp		Splats_Index(pc,d1.w)
; ===========================================================================
Splats_Index:	offsetTable
		offsetTableEntry.w Splats_Main
		offsetTableEntry.w Splats_Move
		offsetTableEntry.w Splats_Fall
; ===========================================================================

Splats_Main:	; Routine 0
		addq.b	#2,obRoutine(a0)
		move.l	#Map_Splats,obMap(a0)
		move.w	#make_art_tile(ArtTile_Splats,0,0),obGfx(a0)
		move.b	#4,obRender(a0)
		move.w	#priority4,obPriority(a0)	; RetroKoH/Devon S3K+ Priority Manager
		move.w	#$140C,d0
		move.b	d0,obDispWid(a0)
		move.w	d0,obHeight(a0)				; also sets obWidth
		move.w	d0,obColHeight(a0)			; Collision Hitbox (20x12)
		move.b	#colEnemy,obColType(a0)
		clr.w	obVelY(a0)
		
		tst.b	obSubtype(a0)
		beq.s	.subtype00
		move.b	#2,obSplat_BounceCt(a0)

	.subtype00:
		move.w	#-$100,obVelX(a0)			; move left
		btst	#staFlipX,obStatus(a0)		; is Splats facing left?
		beq.s	Splats_Move					; if yes, branch
		move.w	#$100,obVelX(a0)			; move right
		bset	#renXFlip,obRender(a0)		; face right

Splats_Move:	; Routine 4
		bsr.w	ObjectFall

		move.b	#1,obFrame(a0)
		tst.w	obVelY(a0)
		bmi.s	.chk_walls					; branch if Splats is moving up
		move.b	#0,obFrame(a0)
		jsr		(ObjFloorDist).l
		tst.w	d1
		bpl.s	.chk_walls					; branch if Splats is above the floor

	.bounce:
		add.w	d1,obY(a0)					; align to floor
		move.w	#-$400,obVelY(a0)			; bounce upward

		tst.b	obSubtype(a0)
		beq.s	.chk_walls
		subq.b	#1,obSplat_BounceCt(a0)		; decrement bounces before next turn

	.chk_walls:
		bsr.w	Splats_ChkWalls				; d0 = 1 if wall is found, 0 otherwise
		beq.s	.chk_bounce_turn

		tst.w	obVelX(a0)
		bpl.s	.align_wall
		neg.w	d1							; push right when moving left

	.align_wall:
		add.w	d1,obX(a0)
		bra.s	.turn
; ---------------------------------------------------------------------------

	.chk_bounce_turn:
		tst.b	obSubtype(a0)
		beq.s	.display
		tst.b	obSplat_BounceCt(a0)		; bounces remaining?
		bne.s	.display					; if yes, branch

	.turn:
		move.b	#2,obSplat_BounceCt(a0)
		neg.w	obVelX(a0)
		bchg	#renXFlip,obRender(a0)		; change direction
		bchg	#staFlipX,obStatus(a0)

	.display:
		bra.w	RememberState
; ===========================================================================

Splats_Fall:	; Routine 6
		bsr.w	ObjectFall
		tst.b	obRender(a0)				; is Splats on-screen?
		bpl.w	DeleteObject				; if not, branch
		bra.w	RememberState
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to detect collision with walls
;
; output:
;	d0.l = 1 when wall is found; 0 otherwise
;	d1.w = distance to wall
; ---------------------------------------------------------------------------

Splats_ChkWalls:
		move.w	(v_framecount).w,d0
		add.w	d7,d0
		andi.w	#3,d0					; subroutine only runs every 4th frame (different for each Splats)
		bne.s	.no_wall				; branch if not on specific frame

		moveq	#0,d3
		move.b	obDispWid(a0),d3
		tst.w	obVelX(a0)
		beq.s	.no_wall
		bmi.s	.moving_left

		jsr		(ObjHitWallRight).l
		tst.w	d1
		bpl.s	.no_wall				; branch if Splats hasn't hit wall

	.found_wall:
		moveq	#1,d0
		rts
; ===========================================================================

	.moving_left:
		not.w	d3
		jsr		(ObjHitWallLeft).l
		tst.w	d1
		bmi.s	.found_wall

	.no_wall:
		moveq	#0,d0
		rts
; ===========================================================================
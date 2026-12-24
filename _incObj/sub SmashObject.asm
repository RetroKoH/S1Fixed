; ---------------------------------------------------------------------------
; Subroutine to	smash a	block (GHZ/SLZ walls [Obj3C] and MZ blocks [Obj51])
; ---------------------------------------------------------------------------

SmashObject:
		moveq	#0,d0
		move.b	obFrame(a0),d0
		add.w	d0,d0
		movea.l	obMap(a0),a3
		adda.w	(a3,d0.w),a3
	; S2 BuildSprites
; This is actually where we set the number of fragments to be created.
; The original game set it in the object code itself.
		move.w	(a3)+,d1						; amount of pieces the frame consists of
		subq.w	#2,d1							; set iterator based on piece count, and decrement for the first part created
	; S2 BuildSprites End
		bset	#renRawMap,obRender(a0)			; fragment is a single sprite part
		_move.l	obAddr(a0),d4
		move.b	obRender(a0),d5

	; RetroKoH Mass Object Load Optimization; Built off of Spirituinsanum's Ring Loss Optimization
	; Init the first fragment right away (which is already created)
		move.b	#4,obRoutine(a0)
		move.l	a3,obMap(a0)					; Set appropriate mapping
		move.l	(a4)+,obVelX(a0)				; move the data contained in the array to obVelX and obVelY, and increment the address in a4

	; Here we begin what's replacing FindFreeObj/SingleObjLoad.
	; Slight improvement by Malachi
		lea		(v_lvlobjspace-object_size).w,a1
		move.w	#v_lvlobjcount,d3

	.loop:
	; REMOVE FindFreeObj. It's the routine that causes such slowdown
		lea		object_size(a1),a1
		tst.l	obAddr(a1)						; is object RAM	slot empty?
		dbeq	d3,.loop						; branch correction again.
		bne.s	.endloop						; we're moving this line here.

	.loadfrag:
		move.b	#4,obRoutine(a1)
		_move.l	d4,obAddr(a1)					; Obj3C or Obj51
		addq.w	#6,a3							; S3K BuildSprites Change: 5 > 6
		move.l	a3,obMap(a1)					; Set appropriate mapping
		move.b	d5,obRender(a1)					; Set render flags accordingly
		move.w	obX(a0),obX(a1)					; match position
		move.w	obY(a0),obY(a1)
		move.w	obGfx(a0),obGfx(a1)
		move.w	obPriority(a0),obPriority(a1)	; RetroKoH/Devon S3K+ Priority Manager
		move.b	obDispWid(a0),obDispWid(a1)
		move.l	(a4)+,obVelX(a1)				; move the data contained in the array to obVelX and obVelY, and increment the address in a4
		cmpa.l	a0,a1							; has this fragment's RAM space already been passed over by the Object Manager?
		bhs.s	.loc_D268						; if not, branch.

	; We run this to ensure that all fragments move at the same rate
		move.l	a0,-(sp)
		movea.l	a1,a0
		bsr.w	SpeedToPos
		add.w	d2,obVelY(a0)
		movea.l	(sp)+,a0
		bsr.w	DisplaySprite1

	.loc_D268:
		subq.w	#1,d3							; account for the slot just used
		bmi.s	.endloop						; stop if there are no slots left to scan
		dbf		d1,.loop						; repeat for number of fragments (space permitting)

	.endloop:
		move.w	#sfx_Collapse,d0				; Should be sfx_WallSmash, but the sound is different
		jmp		(QueueSound2).w					; play smashing sound
; End of function SmashObject
; ===========================================================================

; Smashed block	fragment speeds
Smash_FragSpd1:	dc.w $400, -$500	; x-move speed,	y-move speed
		dc.w $600, -$100
		dc.w $600, $100
		dc.w $400, $500
		dc.w $600, -$600
		dc.w $800, -$200
		dc.w $800, $200
		dc.w $600, $600

Smash_FragSpd2:	dc.w -$600, -$600
		dc.w -$800, -$200
		dc.w -$800, $200
		dc.w -$600, $600
		dc.w -$400, -$500
		dc.w -$600, -$100
		dc.w -$600, $100
		dc.w -$400, $500
; ===========================================================================

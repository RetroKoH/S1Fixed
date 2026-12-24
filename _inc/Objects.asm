; ---------------------------------------------------------------------------
; Object code execution subroutine
; ---------------------------------------------------------------------------

ExecuteObjects:
		lea		(v_objspace).w,a0			; set address for object RAM
		moveq	#v_allobjcount,d7

	if ~~ActiveDeathSequence				; RetroKoH Active Death Sequence Mod
		cmpi.b	#6,(v_player+obRoutine).w	; has Sonic just died?
		bhs.s	ObjectsDisplayOnly			; if yes, branch
	endif

; Uses longwords instead of byte IDs. We clear out obRender from the OSTs pulled
RunObject:
		move.l	#$FFFFFF,d0					; load bitmask for object addresses to remove obRender
		and.l	obAddr(a0),d0				; load object address from RAM
		beq.s	.next_object				; branch if 0
		movea.l	d0,a1
		jsr		(a1)						; run the object's code directly

	.next_object:
		lea		object_size(a0),a0			; next object
		dbf		d7,RunObject
		rts	
; ===========================================================================

; Special section for Special Stage (since we only ever use two objects here)
SpecialObjects:
		moveq	#1,d7						; only running the first two objects
		lea		(v_player).w,a0				; start with Sonic
		bra.s	RunObject					; we will follow up with the debug object
; ===========================================================================

; The following only runs if objects are meant to freeze when Sonic dies.
	if ~~ActiveDeathSequence				; RetroKoH Active Death Sequence Mod
ObjectsDisplayOnly:
	; RHS Drowning Fix
		cmpi.b	#$A,(v_player+obRoutine).w	; Has Sonic drowned?
		beq.s	RunObject					; If so, run objects a little longer
	; Drowning Fix End
		moveq	#v_rsvobjcount,d7			; Run through reserved obj space (before level objects)
		bsr.s	RunObject
		moveq	#v_lvlobjcount,d7			; Run through level obj space

	.display:
		move.l	#$FFFFFF,d0					; load bitmask for object addresses to remove obRender
		and.l	obAddr(a0),d0				; load object address from RAM
		beq.s	.next_object				; if there's no object, branch
		tst.b	obRender(a0)				; was the object displayed on the previous frame?
		bpl.s	.next_object				; if not, skip it

	; If this is a multi-sprite object, then we cannot use its 'priority'
	; value to display it as it's being used for coordinate data.
	; This fix is applied from s2disasm.
		pea		.next_object(pc)			; continue the display-only loop after queuing the sprite
		btst	#renMultiDraw,obRender(a0)	; is this a multi-sprite object?
		beq.w	DisplaySprite				; if not, display using the object's 'priority' value.
		move.w	#priority4,d0				; use priority 4 for multi-sprite objects
		bra.w	DisplaySprite2

	.next_object:
		lea		object_size(a0),a0			; next level object
		dbf		d7,.display
		rts
	endif
; End of function ExecuteObjects
; ===========================================================================
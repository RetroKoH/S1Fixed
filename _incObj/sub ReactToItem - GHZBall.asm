; ---------------------------------------------------------------------------
; Subroutine for GHZ Ball ($19) to react to obColType(a0)
; Simply an abbreviated version of ReactToItem
; ---------------------------------------------------------------------------

GHZBall_ReactToItem:
		nop	
		move.w	obX(a0),d2				; load ball's x-axis position
		move.w	obY(a0),d3				; load ball's y-axis position
		subq.w	#8,d2
		moveq	#0,d5
		move.b	obHeight(a0),d5			; load ball's height
		subq.b	#3,d5
		sub.w	d5,d3
		moveq	#$10,d4
		add.w	d5,d5

	.chkobjecttype:
		lea		(v_lvlobjspace).w,a1	; set object RAM start address
		move.w	#(v_lvlobjend-v_lvlobjspace)/$40-1,d6

	.loop:
		; is this a giant ball? (d1 = obAddr)?
		cmp_addr	#GiantBall,obAddr(a1),d1
		beq.s	.next					; if yes, branch
		tst.b	obRender(a1)
		bpl.s	.next
		move.b	obColType(a1),d0		; Get its collision_flags
		bne.s	.proximity				; If it actually has collision, branch

	.next:
		lea		object_size(a1),a1		; next object RAM
		dbf		d6,.loop				; repeat $5F more times

		moveq	#0,d0
		rts	
; ===========================================================================

	.proximity:
		andi.w	#$3F,d0
		add.w	d0,d0
		lea		Touch_Sizes-2,a2
		adda.w	d0,a2				; (HAME: Replace lea instruction)
		moveq	#0,d1
		move.b	(a2)+,d1
		move.w	obX(a1),d0
		sub.w	d1,d0
		sub.w	d2,d0
		bcc.s	.outsidex			; branch if not touching
		add.w	d1,d1
		add.w	d1,d0
		bcs.s	.withinx			; branch if touching
		bra.s	.next
; ===========================================================================

	.outsidex:
		cmp.w	d4,d0
		bhi.s	.next

	.withinx:
		moveq	#0,d1
		move.b	(a2)+,d1
		move.w	obY(a1),d0
		sub.w	d1,d0
		sub.w	d3,d0
		bcc.s	.outsidey			; branch if not touching
		add.w	d1,d1
		add.w	d0,d1
		bcs.s	TouchBall_ChkValue	; branch if touching
		bra.s	.next
; ===========================================================================

	.outsidey:
		cmp.w	d5,d0
		bhi.s	.next	

TouchBall_ChkValue:
		move.b	obColType(a1),d0	; load collision type
		cmpi.b	#colEnemy,d0		; is this a badnik?
		beq.w	BallReact_Enemy		; if yes, branch
		
		cmpi.b	#colSpecial,d0		; check special collision
		bne.s	.exit				; if not, branch
		cmp_addr #Monitor,obAddr(a1),d1	; is this a monitor?
		beq.s	BallReact_Monitor	; if yes, branch

	.exit:
		rts
; ===========================================================================

BallReact_Monitor:
		addq.b	#2,obRoutine(a1)	; advance the monitor's routine counter
		rts	
; ===========================================================================

BallReact_Enemy:
		bset	#7,obStatus(a1)
		moveq	#0,d0
		move.w	(v_itembonus).w,d0
		addq.w	#2,(v_itembonus).w			; add 2 to item bonus counter
		cmpi.w	#6,d0
		blo.s	.bonusokay
		moveq	#6,d0						; max bonus is lvl6

	.bonusokay:
		move.w	d0,objoff_3E(a1)
		move.w	.points(pc,d0.w),d0
		cmpi.w	#$20,(v_itembonus).w		; have 16 enemies been destroyed?
		blo.s	.lessthan16					; if not, branch
		move.w	#1000,d0					; fix bonus to 10000
		move.w	#$A,objoff_3E(a1)

	.lessthan16:
		jsr		(AddPoints).l
		_move.l	#ExplosionItem,obAddr(a1)	; change object to explosion
		clr.b	obRoutine(a1)
		rts
; End of function GHZBall_ReactToItem
; ===========================================================================

.points:	dc.w 10, 20, 50, 100	; points awarded div 10
; ===========================================================================

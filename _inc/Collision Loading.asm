; ---------------------------------------------------------------------------
; Collision index pointer loading subroutine
; ---------------------------------------------------------------------------

ColIndexLoad:
		move.l	#v_collision1&$FFFFFF,(v_collindex).w ; select the first table even when reusing collision RAM
		moveq	#0,d0

	if DynamicCollision
		move.w	(v_zone).w,d0				; get zone and act
		ror.b	#2,d0						; lsl.b	#6,d0 > Filter Optimized Shifting
		lsr.w	#4,d0
		add.w	d0,d0						; multiply by two, since each level has two collision files
	else
		move.b	(v_zone).w,d0				; get zone
		lsl.w	#3,d0						; each zone has two longword pointers
	endif

	if SkipLevelArtLoad
	; QuickRestart skips collision decompression if all 3 checks pass
		move.w	d0,d1						; copy zone offset key to d1
		addq.w	#1,d1						; reserve zero for an empty cache
		tst.b	(f_deathflag).w				; is quick restart death flag set?
		beq.s	.load						; if not, load collision
		cmp.w	(v_colloaded).w,d1			; check current loaded level/act key
		bne.s	.load						; if not matching, load collision
		tst.b	(f_restart).w				; is this a direct level restart (after end of level)?
		beq.s	.load						; if not, load collision
		rts									; return if we don't need to reload collision

	.load:
		move.w	d1,-(sp)					; store key in the stack until collision has been loaded
	endif

		move.w	d0,-(sp)
		movea.l	ColPointers(pc,d0.w),a0		; MJ: get first collision set
		lea		(v_collision1).w,a1
		bsr.w	KosPlusDec
		move.w	(sp)+,d0
		movea.l	ColPointers+4(pc,d0.w),a0	; MJ: get second collision set
		lea		(v_collision2).w,a1

	if SkipLevelArtLoad
		bsr.w	KosPlusDec
		move.w	(sp)+,(v_colloaded).w		; save key to memory
		rts
	else
		bra.w	KosPlusDec
	endif
; End of function ColIndexLoad
; ===========================================================================

	if DynamicCollision

; ---------------------------------------------------------------------------
; Collision index pointers
; ---------------------------------------------------------------------------
ColPointers:
		dc.l Col_GHZ1_1		; MJ: each act now has two entries (8 per zone)
		dc.l Col_GHZ1_2
		dc.l Col_GHZ2_1
		dc.l Col_GHZ2_2
		dc.l Col_GHZ3_1
		dc.l Col_GHZ3_2
		dc.l Col_GHZ1_1
		dc.l Col_GHZ1_2
		dc.l Col_LZ1_1
		dc.l Col_LZ1_2
		dc.l Col_LZ2_1
		dc.l Col_LZ2_2
		dc.l Col_LZ3_1
		dc.l Col_LZ3_2
		dc.l Col_SBZ3_1		; Technically LZ4
		dc.l Col_SBZ3_2
		dc.l Col_MZ1_1
		dc.l Col_MZ1_2
		dc.l Col_MZ2_1
		dc.l Col_MZ2_2
		dc.l Col_MZ3_1
		dc.l Col_MZ3_2
		dc.l Col_MZ1_1
		dc.l Col_MZ1_2
		dc.l Col_SLZ1_1
		dc.l Col_SLZ1_2
		dc.l Col_SLZ2_1
		dc.l Col_SLZ2_2
		dc.l Col_SLZ3_1
		dc.l Col_SLZ3_2
		dc.l Col_SLZ1_1
		dc.l Col_SLZ1_2
		dc.l Col_SYZ1_1
		dc.l Col_SYZ1_2
		dc.l Col_SYZ2_1
		dc.l Col_SYZ2_2
		dc.l Col_SYZ3_1
		dc.l Col_SYZ3_2
		dc.l Col_SYZ1_1
		dc.l Col_SYZ1_2
		dc.l Col_SBZ1_1
		dc.l Col_SBZ1_2
		dc.l Col_SBZ2_1
		dc.l Col_SBZ2_2
		dc.l Col_FZ_1		; Technically SBZ3
		dc.l Col_FZ_2
		dc.l Col_SBZ1_1
		dc.l Col_SBZ1_2
		zonewarning ColPointers,$20
;		dc.l Col_GHZ_1 ; Pointers for Ending are missing by default.
;		dc.l Col_GHZ_2
; ===========================================================================

	else

; ---------------------------------------------------------------------------
; Collision index pointers
; ---------------------------------------------------------------------------
ColPointers:
		dc.l Col_GHZ_1	; MJ: each zone now has two entries
		dc.l Col_GHZ_2
		dc.l Col_LZ_1
		dc.l Col_LZ_2
		dc.l Col_MZ_1
		dc.l Col_MZ_2
		dc.l Col_SLZ_1
		dc.l Col_SLZ_2
		dc.l Col_SYZ_1
		dc.l Col_SYZ_2
		dc.l Col_SBZ_1
		dc.l Col_SBZ_2
		zonewarning ColPointers,8
;		dc.l Col_GHZ_1 ; Pointers for Ending are missing by default.
;		dc.l Col_GHZ_2
; ===========================================================================

	endif

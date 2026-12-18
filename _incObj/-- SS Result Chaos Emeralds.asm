; ---------------------------------------------------------------------------
; X-axis positions for chaos emeralds
; ---------------------------------------------------------------------------

	if ~~SevenEmeralds
SSRC_PosData:
	; 6 emeralds
		dc.w $110	; blue
		dc.w $128	; yellow
		dc.w $F8	; pink
		dc.w $140	; green
		dc.w $E0	; red
		dc.w $158	; gray
	else
SSRC_PosData:
	; 7 emeralds
		dc.w $120	; blue
		dc.w $138	; yellow
		dc.w $108	; pink
		dc.w $150	; green
		dc.w $F0	; red
		dc.w $168	; gray
		dc.w $D8	; cyan
	endif
; ===========================================================================

; ---------------------------------------------------------------------------
; Object - chaos emeralds from the special stage results screen
; ---------------------------------------------------------------------------

SSRChaos:
		movea.l	a0,a1						; replace current object with 1st emerald
		lea		SSRC_PosData(pc),a2

	if SSResultsSlots
		moveq	#emldCount-1,d1				; 5 (or 6 if SevenEmeralds is on)
	else
		moveq	#0,d1
		move.b	(v_emeralds).w,d1			; d1 is number of emeralds
		subq.b	#1,d1						; subtract 1 from d1
		bcs.w	DeleteObject				; if you have 0	emeralds, branch
	endif

		moveq	#0,d2						; bit in emerald array to check
		lea		(v_emldlist).w,a3			; a3 = bitfield that tells which emeralds we do/don't have (loading to a3 instead of dx saves 4 cycles)

	.loop:
	if ~~SSResultsSlots
		btst	d2,(a3)						; did you get the emerald? (Using a bitfield saves 8 cycles here)
		beq.s   .next_emerald				; if not, skip and check for the next emerald
	endif

		move.w	(a2)+,obX(a1)				; set x-position
		move.w	#$F0,obScreenY(a1)			; set y-position

		move.b	d2,obFrame(a1)				; set frame

	if SSResultsSlots
		btst	d2,(a3)						; did you get the emerald? (Using a bitfield saves 8 cycles here)
		bne.s   .have_emerald				; if yes, branch
		addq.b	#emldCount,obFrame(a1)		; set to one of the new empty frames

	.have_emerald:
	endif

		_move.l	#SSRC_Flash,obAddr(a1)		; load the flash object (also clears obRender)
		move.l	#Map_SSRC,obMap(a1)
		move.w	#make_art_tile(ArtTile_SS_Results_Emeralds,0,1),obGfx(a1)
		move.w	#priority0,obPriority(a1)	; RetroKoH/Devon S3K+ Priority Manager
		lea		object_size(a1),a1			; next object
		addq.b  #1,d2						; check for the next emerald
		dbf		d1,.loop					; loop for d1 number of	emeralds

	if ~~SSResultsSlots
		bra.s	SSRC_Flash

	.next_emerald:
		addq.b	#1,d2						; skip this bit without consuming a slot
		bra.s	.loop
	endif
; ===========================================================================

SSRC_Flash:
	if SSResultsSlots
		moveq	#emldCount-1,d0				; last filled emerald frame
		cmp.b	obFrame(a0),d0
		bcs.w	DisplaySprite				; empty slots always draw
	endif

		btst	#0,(v_framebyte).w			; Odd frame? (Think of it as 'every other number' logic)
		bne.w	DisplaySprite				; if yes, display
		rts									; if not, flicker
; ===========================================================================
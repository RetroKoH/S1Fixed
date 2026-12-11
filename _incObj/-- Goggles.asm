; ---------------------------------------------------------------------------
; Object - Goggles
; ---------------------------------------------------------------------------
; OST Constants
obGoggle_PrevFrame:	equ objoff_3D		; 
obGoggle_Parent:	equ objoff_3E		; 2 bytes | OST address of Sonic (or character wearing the Goggles)
; ---------------------------------------------------------------------------

GogglesItem:
		_move.l	#Goggles_Display,obAddr(a0)
		move.l	#Map_Goggles,obMap(a0)
		move.b	#4,obRender(a0)
		move.w	#priority1,obPriority(a0)	; RetroKoH/Devon S3K+ Priority Manager
		move.b	#$10,obDispWid(a0)
		move.w	#make_art_tile(ArtTile_Goggles,0,0),obGfx(a0)
		move.b	#1,obFrame(a0)
		rts	
; ===========================================================================

Goggles_Display:
		btst	#sta2ndGoggles,(v_player+obStatus2nd).w	; does Sonic have Goggles?
		beq.s	.delete									; if not, branch
		
		movea.w	obGoggle_Parent(a0),a1					; a1 = player
		move.w	obX(a1),obX(a0)
		move.w	obY(a1),obY(a0)
		move.b	obFrame(a1),obFrame(a0)
		moveq	#(maskFlipX+maskFlipY),d0
		and.b	obRender(a1),d0							; get Sonic's X/Y flips
		andi.b	#$FC,obRender(a0)						; clear Goggles' x/y flips
		or.b	d0,obRender(a0)							; combine Sonic's x/yflip bits to Goggles' obRender
		bsr.s	Goggles_LoadGfx							; RetroKoH VRAM Overhaul
		jmp		(DisplaySprite).l
; ===========================================================================

; Remove the Goggles (Will be removed upon exiting water)
	.delete:
		jmp		(DeleteObject).l
; ===========================================================================

; ---------------------------------------------------------------------------
; Goggles dynamic pattern loading subroutine -- RetroKoH VRAM Overhaul
; ---------------------------------------------------------------------------

Goggles_LoadGfx:
		moveq	#0,d0
		move.b	obFrame(a0),d0				; load frame number
		cmp.b	obGoggle_PrevFrame(a0),d0	; has frame changed?
		beq.s	.nochange					; if not, branch and exit

		move.b	d0,obGoggle_PrevFrame(a0)	; update frame number for next check
		lea		GogglesDynPLC(pc),a2
		add.w	d0,d0
		adda.w	(a2,d0.w),a2
		moveq	#0,d5
		move.w	(a2)+,d5					; read "number of entries" value -- S3k: .b to .w
		bmi.s	.nochange					; if zero, branch
		move.w	#(ArtTile_Goggles*tile_size),d4

	.readentry:
		moveq	#0,d1
		move.w	(a2)+,d1	; S3K .b to .w
		move.w	d1,d3		; S3K
		lsl.w	#4,d3		; S3K
		andi.w	#$F0,d3
		addi.w	#$10,d3
		lsr.w	#4,d1
		lsl.l	#5,d1
		add.l	#Art_Goggles,d1
		move.w	d4,d2
		add.w	d3,d4
		add.w	d3,d4
		jsr		(QueueDMATransfer).w
		dbf		d5,.readentry	; repeat for number of entries

	.nochange:
		rts
; ===========================================================================
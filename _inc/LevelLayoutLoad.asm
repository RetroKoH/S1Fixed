; ---------------------------------------------------------------------------
; Subroutine to load level art and data
; Clownacy Level Art Loading + Filter's Optimized Level Data Loader
; KoH Update:
;	Makes more efficient use of LevelHeaders
;	Handles level layout loading, removing the LevelLayoutLoad subroutine
; ---------------------------------------------------------------------------

LevelDataLoad:
	; Using a4, since PalLoad_Fade reuses a2 and a3.
		lea		(LevelHeaders).l,a4			; a4 = LevelHeaders address
		adda.w	(v_levelheader_id).w,a4		; a2 = LevelHeaders + zone offset (HAME: Replace lea instruction)

	if SkipLevelArtLoad
		tst.b	(f_deathflag).w				; are we restarting from death?
		bne.s	LevelDataLoad_2				; if yes, don't load level art
	endif

	; Load Level Art
	; The high byte of each art and block address holds a PLC ID. We need to clear this byte before using the address.
		move.l	(a4),d0						; d0 = first PLC ID and art pointer (auto-increment removed)
		andi.l	#$FFFFFF,d0					; filter out the high byte (first PLC ID), leaving the address of the zone's art in d0
		movea.l	d0,a0						; a0 = address of the zone's art (SOURCE)
		lea		(v_ram_start).l,a1			; a1 = StartOfRAM (in this context, an art buffer) (DESTINATION)
		bsr.w	KosPlusDec					; decompress a0 to a1

	; Transfer the art backwards in $1000-byte pages.
	; E.g. if $2400 bytes of art, send $2000-23FF first, then $1000-1FFF, then $0000-0FFF.
		move.w	a1,d7
		subq.w	#1,d7						; d7 = offset of the last byte of art
		bcs.s	LevelDataLoad_2				; if there was no art, branch

		move.w	d7,d3						; copy the last byte's offset to d3
		andi.w	#$F000,d7					; d7 = start of this transfer
		eor.w	d7,d3						; only keep the last 3 nybbles
		addq.w	#1,d3						; count the last byte (total number of bytes to load)
		lsr.w	#1,d3						; divide by 2, since DMA counts words

	.loop:
		move.w	d7,d2						; d2 = address in VRAM (DESTINATION)
		move.l	#$FF0000,d1					; d1 = start of RAM
		move.w	d7,d1						; move d7 to d1, overwriting the last word of $00's with d7, this turns d1 into 'StartOfRAM'+'However many $1000 bytes the decompressed art is', d1 becomes the 'source address'
		jsr		(QueueDMATransfer).w		; use d1, d2, and d3 to locate the decompressed art and ready for transfer to VRAM
		move.b	#$C,(v_vbla_routine).w
		bsr.w	WaitForVBlank
;		bsr.w	RunPLC					; no longer call this here
		move.w	#$800,d3					; Force the DMA transfer length to be $1000/2 (the first cycle is dynamic because the art's DMA'd backwards)
		subi.w	#$1000,d7					; previous page
		bcc.s	.loop						; loop for each $1000 bytes the decompressed art is
; fallthrough (We keep the next label purely for the QuickRestart mod)

LevelDataLoad_2:
		move.l	4(a4),(v_16x16).l			; store the ROM address for the block mappings (Mercury Blocks In ROM)
		clr.b	(v_16x16).l					; strip the PLC ID from the high byte
		move.l	8(a4),(v_128x128).l			; store the ROM address for the chunk mappings (Mercury Chunks In ROM)

	; Load Level Layout (replaces the previous LevelLayoutLoad call)
	if SkipLevelArtLoad
	; QuickRestart skips layout decompression if all 4 checks pass
		move.w	(v_zone).w,d1				; get zone and act
		addq.w	#1,d1						; reserve zero for an empty cache

		tst.b	(f_deathflag).w				; is quick restart death flag set?
		beq.s	.loadlayout					; if not, load layout
		tst.b	(f_restart).w				; is this a direct level restart (after end of level)?
		beq.s	.loadlayout					; if not, load layout
		tst.b	(f_layoutchanged).w			; did the layout change (LZ3)?
		bne.s	.loadlayout					; if yes, load layout
		cmp.w	(v_layoutloaded).w,d1		; check current loaded level/act key
		beq.s	.getpal						; if matching, skip loading the layout
	endif

	.loadlayout:
		move.l	$C(a4),d0					; get palette ID and level layout address
		andi.l	#$FFFFFF,d0					; remove palette ID, leaving just the layout pointer
		movea.l	d0,a0						; a0 = level layout (SOURCE)
		lea		(v_lvllayout).w,a1			; a1 = layout RAM (DESTINATION)
		bsr.w	KosPlusDec					; MJ: decompress layout

	if SkipLevelArtLoad
		move.w	d1,(v_layoutloaded).w		; save key to memory
		clr.b	(f_layoutchanged).w			; clear dirty flag (for LZ3)
	endif

	; Load Level Palette (removed a ton of logic below this, thanks to the new headers)
	.getpal:
		moveq	#0,d0
		move.b	$C(a4),d0					; load palette ID byte
		bsr.w	PalLoad_Fade				; load palette (based on d0)

	; The ending has no 2nd PLC. Check header before continuing.
		cmpi.w	#End_Header,(v_levelheader_id).w	; check for ending, since 0 now points to GHZ
		beq.s	.skipPLC					; don't load PLCs here

		moveq	#0,d0
		move.b	4(a4),d0					; get 2nd level PLC index
		bra.w	AddLevelPLC					; load pattern load cues

	.skipPLC:
		rts	
; End of function LevelDataLoad
; ===========================================================================
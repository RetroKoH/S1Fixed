; ---------------------------------------------------------------------------
; Subroutine to load level art and data
; Clownacy Level Art Loading + Filter's Optimized Level Data Loader
; ---------------------------------------------------------------------------

LevelDataLoad:
		moveq	#0,d0
		move.w	(v_levelheader_id).w,d0		; load previously stored level header ID -- RetroKoH
		lea		(LevelHeaders).l,a2			; a2 = LevelHeaders address
		adda.w	d0,a2						; a2 = LevelHeaders + zone offset (HAME: Replace lea instruction)
		move.l	a2,-(sp)					; store LevelHeader location for future use (Data Load)

		move.l	(a2)+,d0					; d0 = 1st longword of data that a2 points to, (zone's first PLC ID and art address).

	if SkipLevelArtLoad
		tst.b	(f_deathflag).w				; are we restarting from death?
		bne		LevelDataLoad_2				; if yes, don't load level art
	endif

	; The auto increment was pointless as a2 is overwritten later, and nothing reads from a2 before then
		andi.l	#$FFFFFF,d0					; Filter out the high byte, which contains the first PLC ID, leaving the address of the zone's art in d0
		movea.l	d0,a0						; a0 = address of the zone's art (SOURCE)
		lea		(v_ram_start).l,a1			; a1 = StartOfRAM (in this context, an art buffer) (DESTINATION)
		bsr.w	KosPlusDec					; Decompress a0 to a1

	; Move a word of a1 to d3, note that a1 doesn't exactly contain the address of v_128x128/StartOfRAM anymore, after KosDec, a1 now contains v_128x128/StartOfRAM + the size of the file decompressed to it, d3 now contains the length of the file that was decompressed
		move.w	a1,d3
		move.w	d3,d7						; Move d3 to d7, for use in seperate calculations
		andi.w	#$FFF,d3					; Remove the high nibble of the high byte of the length of decompressed file, this nibble is how many $1000 bytes the decompressed art is
		lsr.w	#1,d3						; Half the value of 'length of decompressed file', d3 becomes the 'DMA transfer length'
		rol.w	#4,d7						; Rotate (left) length of decompressed file by one nibble
		andi.w	#$F,d7						; Only keep the low nibble of low byte (the same one filtered out of d3 above), this nibble is how many $1000 bytes the decompressed art is
 
.loop:
		move.w	d7,d2						; Move d7 to d2, note that the ahead dbf removes 1 byte from d7 each time it loops, meaning that the following calculations will have different results each time
		moveq	#12,d0
		lsl.w	d0,d2						; Shift (left) d2 by $C, making it high nibble of the high byte, d2 is now the size of the decompressed file rounded down to the nearest $1000 bytes, d2 becomes the 'destination address'
		move.l	#$FFFFFF,d1					; Fill d1 with $FF
		move.w	d2,d1						; Move d2 to d1, overwriting the last word of $FF's with d2, this turns d1 into 'StartOfRAM'+'However many $1000 bytes the decompressed art is', d1 becomes the 'source address'
		jsr		(QueueDMATransfer).w		; Use d1, d2, and d3 to locate the decompressed art and ready for transfer to VRAM
		move.w	d7,-(sp)					; Store d7 in the Stack
		move.b	#$C,(v_vbla_routine).w
		bsr.w	WaitForVBlank
;		bsr.w	RunPLC
		move.w	(sp)+,d7					; Restore d7 from the Stack
		move.w	#$800,d3					; Force the DMA transfer length to be $1000/2 (the first cycle is dynamic because the art's DMA'd backwards)
		dbf		d7,.loop					; Loop for each $1000 bytes the decompressed art is
; fallthrough (We keep the next label purely for the QuickRestart mod)

LevelDataLoad_2:
	; Mercury Blocks In ROM
		move.l	(a2)+,(v_16x16).l			; store the ROM address for the block mappings
		andi.l	#$FFFFFF,(v_16x16).l

	; Mercury Chunks In ROM
		move.l	(a2)+,(v_128x128).l			; store the ROM address for the chunk mappings
		bsr.w	LevelLayoutLoad

	; Load Level Palette
		move.b	(a2),d0						; load palette ID byte
	
; We won't use the NewSBZ3LevelArt toggle here, because the LZ Palette
; is always overwritten in Scrap Brain 3
		cmpi.w	#(id_LZ<<8)+3,(v_zone).w	; is level SBZ3 (LZ4) ?
		bne.s	.notSBZ3Pal					; if not, branch
		moveq	#palid_SBZ3,d0				; use SBZ3 palette
		bra.s	.loadpal					; load the exact SBZ3 palette ID

.notSBZ3Pal:
		cmpi.b	#id_SBZ,(v_zone).w			; is this Scrap Brain?
		bne.s	.normalpal					; if not, branch
		cmpi.w	#(id_SBZ<<8)+1,(v_zone).w	; is level SBZ2?
		beq.s	.isSBZorFZ					; if yes, branch
		cmpi.w	#(id_SBZ<<8)+2,(v_zone).w	; is level FZ?
		bne.s	.normalpal					; if not, branch

.isSBZorFZ:
	if DynamicPalettes
		moveq	#palid_SBZ2,d0				; use SBZ2/FZ palette
		bra.s	.loadpal

.normalpal:
		add.b	(v_act).w,d0				; set palette based on act
	else
		moveq	#palid_SBZ2,d0				; use SBZ2/FZ palette
.normalpal:
	endif

.loadpal:
		bsr.w	PalLoad_Fade				; load palette (based on d0)
		movea.l	(sp)+,a2
		addq.w	#4,a2						; read number for 2nd PLC

		cmpi.w	#End_Header,(v_levelheader_id).w	; check for ending, since 0 now points to GHZ
		beq.s	.skipPLC					; don't load PLCs here

		moveq	#0,d0
		move.b	(a2),d0						; get 2nd level PLC index
		bra.w	AddLevelPLC					; load pattern load cues

.skipPLC:
		rts	
; End of function LevelDataLoad
; ===========================================================================

; ---------------------------------------------------------------------------
; Level	layout loading subroutine -- Modified to use longword pointers
; ---------------------------------------------------------------------------

LevelLayoutLoad:
		move.w	(v_zone).w,d0				; get zone and act
		ror.b	#2,d0						; lsl.b	#6,d0 > Filter Optimized Shifting
		lsr.w	#4,d0

	if SkipLevelArtLoad
	; QuickRestart skips layout decompression if all 4 checks pass
		move.w	d0,d1						; copy zone offset key to d1
		addq.w	#1,d1						; reserve zero for an empty cache
		tst.b	(f_deathflag).w				; is quick restart death flag set?
		beq.s	.load						; if not, load layout
		tst.b	(f_restart).w				; is this a direct level restart (after end of level)?
		beq.s	.load						; if not, load layout
		tst.b	(f_layoutchanged).w			; did the layout change (LZ3)?
		bne.s	.load						; if yes, load layout
		cmp.w	(v_layoutloaded).w,d1		; check current loaded level/act key
		bne.s	.load						; if not matching, load layout
		rts									; return if we don't need to reload layout

	.load:
		move.w	d1,-(sp)					; store key in the stack until layout has been loaded
	endif

		lea		(Level_Index).l,a0
		movea.l	(a0,d0.w),a0				; for longword pointers - RetroKoH
		;adda.w	(a0,d0.w),a0				; for wordlength pointers
		lea		(v_lvllayout).w,a1
	if SkipLevelArtLoad
		bsr.w	KosPlusDec					; MJ: decompress layout
		move.w	(sp)+,(v_layoutloaded).w	; save key to memory
		clr.b	(f_layoutchanged).w			; clear dirty flag (for LZ3)
		rts
	else
		bra.w	KosPlusDec					; MJ: decompress layout
	endif
; End of function LevelLayoutLoad
; ===========================================================================
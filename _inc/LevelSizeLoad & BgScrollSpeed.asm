; ---------------------------------------------------------------------------
; Subroutine to	load level boundaries and start	locations
; Now also initializes level functions (DLEs, animated art, pal cycling)
; ---------------------------------------------------------------------------

LevelSizeLoad:
	; Preemptive zone/act indexing
		move.w	(v_zone).w,d6
		ror.b	#2,d6		; lsl.b	#6,d0 > Filter Optimized Shifting
		lsr.w	#5,d6		; d6 = (zone * 4 + act) * 2 (Used w/ standard act-specific pointers)

		move.w	d6,d5
		lsr.w	#3,d5		; discard act and word scaling
		add.w	d5,d5		; d5 = zone * 2 (Used w/ standard zone-specific pointers)
; ---------------------------------------------------------------------------
; Now that pointers are determined, they can be used repeated for each setup,
; instead of being recalculated each time they are needed.

		bsr.w	DLE_Init			; act-specific
		bsr.w	PaletteCycle_Init	; zone-specific (can be act-specific)
		bsr.w	DeformLayers_Init	; zone-specific (can be act-specific)
		; AnimateLevelGfx_Init		; zone-specific (can be act-specific)

		moveq	#0,d0
		move.w	d0,(v_dle_routine).w		; Now word-length so we don't need to clear d0 elsewhere -- Filter Optimized DLE Manager

		cmpi.b	#id_Title,(v_gamemode).w
		bne.s	.level
		
	; load left/right boundaries (word-length each)
		move.l	#$24BF,d0
		move.l	d0,(v_limitleft).w			; load left & right boundaries (2 bytes each)
		move.l	d0,(v_limitleft_target).w	; load left & right target boundaries (2 bytes each)

	; load top/bottom boundaries (word-length each)
		move.l	#$0300,d0
		move.l	d0,(v_limittop).w			; load top & bottom boundaries (2 bytes each)
		move.l	d0,(v_limittop_target).w	; load top & bottom target boundaries (2 bytes each)
		bra.s	.handle_layout

	.level:
		jsr		(AnimateLevelGfx_Init).l	; for levels only, not the title screen (move this up under DLE_Init if you want anim art in the title screen)

	; d6 contains zone+act index from above. This is multiplied by 4 to get ID multiplied by 8.
		add.w	d6,d6						; d6*2 (4 bytes per StartLocArray entry, used later)
		move.w	d6,d0						; copy to d0 for use w/ LevelSizeArray
		add.w	d0,d0						; d0 = zone/act id multiplied by 8 (Hivebrain optimization)
		lea		LevelSizeArray(pc,d0.w),a0	; load level boundaries

	; load left/right boundaries (word-length each)
		move.l	(a0)+,d0
		move.l	d0,(v_limitleft).w			; load left & right boundaries (2 bytes each)
		move.l	d0,(v_limitleft_target).w	; load left & right target boundaries (2 bytes each)

	; load top/bottom boundaries (word-length each)
		move.l	(a0)+,d0
		move.l	d0,(v_limittop).w			; load top & bottom boundaries (2 bytes each)
		move.l	d0,(v_limittop_target).w	; load top & bottom target boundaries (2 bytes each)

	.handle_layout:
	; Handle Vertical Wrapping (DeltaW S3K Layout Manager)
		move.w	#$7C,(v_layout_rowmask).w	; set layout height to $20 rows
		move.w	#$FF0,(v_screenposy_mask).w	; set level height to $1000 pixels
		tst.w	(v_limittop).w				; is vertical wrapping enabled?
		bpl.s	.noWrap						; if not, branch
		move.w	#$3C,(v_layout_rowmask).w	; set layout height to $10 rows
		move.w	#$7F0,(v_screenposy_mask).w	; set level height to $800 pixels

	.noWrap:
		move.w	#$60,(v_lookshift).w		; default camera shift = $60 (changes when Sonic looks up/down)
	
	if CDCamera
		move.w	#160,(v_camera_pan).w		; reset the horizontal camera pan value to 160 pixels
	endif

		bra.w	LevSz_ChkLamp
; ===========================================================================

; ---------------------------------------------------------------------------
; Level size array - 4 values per act (Hivebrain optimization)
; Macro provided by DeltaW
; ---------------------------------------------------------------------------

lvlsize macro left,right,top,bottom
	dc.w left+screen_margin, right, top, bottom
	endm

LevelSizeArray:
		;           |---------------------------------Left boundary
		;           |      |--------------------------Right boundary
		;           |      |      |-------------------Top boundary
		;           |      |      |      |------------Bottom boundary
		; GHZ       |      |      |      |
		lvlsize $0000, $24BF, $0000, $0300
		lvlsize $0000, $1EBF, $0000, $0300
		lvlsize $0000, $2960, $0000, $0300
		lvlsize $0000, $2ABF, $0000, $0300
		; LZ
		lvlsize $0000, $19BF, $0000, $0530
		lvlsize $0000, $10AF, $0000, $0720
		lvlsize $0000, $202F, LevelYWrapTop, LevelYWrapSize
		lvlsize $0000, $20BF, $0000, $0720
		; MZ
		lvlsize $0000, $17BF, $0000, $01D0
		lvlsize $0000, $18BF, $0000, $0520		; Act 2 right boundary expanded slightly.
		lvlsize $0000, $1800, $0000, $0720
		lvlsize $0000, $16BF, $0000, $0720
		; SLZ
		lvlsize $0000, $1FBF, $0000, $0640
		lvlsize $0000, $1FBF, $0000, $0640
		lvlsize $0000, $2000, $0000, $06C0
		lvlsize $0000, $3EC0, $0000, $0720
		; SYZ
		lvlsize $0000, $22C0, $0000, $0420
		lvlsize $0000, $28C0, $0000, $0520
		lvlsize $0000, $2C00, $0000, $0620
		lvlsize $0000, $2EC0, $0000, $0620
		; SBZ
		lvlsize $0000, $21C0, $0000, $0720
		lvlsize $0000, $1E40, LevelYWrapTop, LevelYWrapSize
		lvlsize $2080, $2460, $0510, $0510
		lvlsize $0000, $3EC0, $0000, $0720
		zonewarning LevelSizeArray,$20
		; Ending
		lvlsize $0000, $0500, $0110, $0110
		lvlsize $0000, $0DC0, $0110, $0110
		lvlsize $0000, $2FFF, $0000, $0320
		lvlsize $0000, $2FFF, $0000, $0320

; ---------------------------------------------------------------------------
; Ending start location array
; ---------------------------------------------------------------------------
EndingStLocArray:
		include	"_inc/Start Location Array - Ending.asm"
; ===========================================================================

LevSz_ChkLamp:
		tst.b	(v_lastlamp).w					; have any lampposts been hit?
		beq.s	LevSz_StartLoc					; if not, branch

		jsr		(Lamp_LoadInfo).l
		move.w	(v_player+obX).w,d1
		move.w	(v_player+obY).w,d0
		bra.s	LevSz_SkipStartPos
; ===========================================================================

LevSz_StartLoc:
	; Selbi Title Screen Positioning Fix
		cmpi.b	#id_Title,(v_gamemode).w		; is this the title screen?
		bne.s	LevSz_NotTitle					; if not, branch
		move.w	#$0050+screen_margin,d1			; X coordinate (this also dictates the little delay before the title screen starts scrolling)
		move.w	#$03B0,d0						; Y coordinate
		move.w	d1,(v_player+obX).w				; set X coordinate
		move.w	d0,(v_player+obY).w				; set Y coordinate
		bra.s	LevSz_SkipStartPos				; skip normal logic

LevSz_NotTitle:
	; Title Screen Positioning Fix End
	
	; d6 contains zone+act index from above.
		;lea	StartLocArray(pc,d6.w),a1		; MJ: load Sonic's start location address (If the table were close enough, you could do this)
		lea		StartLocArray,a1
		adda.w	d6,a1 							; MJ: load Sonic's start location address (But we will do this instead)

		tst.w	(f_demo).w						; is ending demo mode on?
		bpl.s	LevSz_SonicPos					; if not, branch

		move.w	(v_creditsnum).w,d0
		subq.w	#1,d0
		lsl.w	#2,d0
		lea		EndingStLocArray(pc,d0.w),a1	; load Sonic's start location

LevSz_SonicPos:
		moveq	#0,d1
		move.w	(a1)+,d1
		move.w	d1,(v_player+obX).w		; set Sonic's position on x-axis
		moveq	#0,d0
		move.w	(a1),d0
		move.w	d0,(v_player+obY).w		; set Sonic's position on y-axis

		move.b	(v_gamemode).w,d2		; MJ: load game mode
		andi.w	#$FC,d2					; MJ: keep in range
		cmpi.b	#4,d2					; MJ: is screen mode at title?
		bne.s	SetScreen				; MJ: if not, branch
		move.w	#$50,d1					; MJ: set positions for title screen
		move.w	#$3B0,d0				; MJ: ''
		move.w	d1,(v_player+obX).w		; MJ: save to object 1 so title screen follows
		move.w	d0,(v_player+obY).w		; MJ: ''
		move.w	d1,d3
		swap	d3
		move.w	d0,d3

SetScreen:
LevSz_SkipStartPos:
	if CameraDashLag	; Camera Lag applied when dashing
		clr.b	(v_cameralag).w
		clr.w	(v_trackpos).w			; reset Sonic's position tracking index
		lea		(v_tracksonic).w,a2		; load the tracking array into a2
		moveq	#63,d2					; begin a 64-step loop
	.looppoint:
		move.l	d3,(a2)+				; fill in X and Y -- RetroKoH optimization
		dbf		d2,.looppoint			; loop
	endif

		subi.w	#160,d1					; is Sonic more than 160px from left edge?
		bcc.s	SetScr_WithinLeft		; if yes, branch
		moveq	#0,d1

SetScr_WithinLeft:
		move.w	(v_limitright).w,d2
		cmp.w	d2,d1					; is Sonic inside the right edge?
		blo.s	SetScr_WithinRight		; if yes, branch
		move.w	d2,d1

SetScr_WithinRight:
		move.w	d1,(v_screenposx).w 	; set horizontal screen position

		subi.w	#96,d0					; is Sonic within 96px of upper edge?
		bcc.s	SetScr_WithinTop		; if yes, branch
		moveq	#0,d0

SetScr_WithinTop:
		cmp.w	(v_limitbtm).w,d0 ; is Sonic above the bottom edge?
		blt.s	SetScr_WithinBottom ; if yes, branch
		move.w	(v_limitbtm).w,d0

SetScr_WithinBottom:
		move.w	d0,(v_screenposy).w ; set vertical screen position
		bra.s	BgScrollSpeed

; ===========================================================================
; ---------------------------------------------------------------------------
; Sonic start location array
; ---------------------------------------------------------------------------
StartLocArray:	include	"_inc/Start Location Array - Levels.asm"
; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to	set scroll speed of some backgrounds
; ---------------------------------------------------------------------------

BgScrollSpeed:
		tst.b	(v_lastlamp).w
		bne.s	loc_6206

		move.w	d0,(v_bgscreenposy).w
		move.w	d0,(v_bg2screenposy).w
		move.w	d1,(v_bgscreenposx).w
		move.w	d1,(v_bg2screenposx).w
		move.w	d1,(v_bg3screenposx).w

loc_6206:
	; d5 contains zone index from LevelSizeLoad
		move.w	BgScroll_Index(pc,d5.w),d2
		jmp		BgScroll_Index(pc,d2.w)
; End of function BgScrollSpeed
; ===========================================================================
; ---------------------------------------------------------------------------
; Offset index for BG scrolling code
; ---------------------------------------------------------------------------

BgScroll_Index:	offsetTable
		offsetTableEntry.w	BgScroll_GHZ
		offsetTableEntry.w	BgScroll_LZ
		offsetTableEntry.w	BgScroll_MZ
		offsetTableEntry.w	BgScroll_SLZ
		offsetTableEntry.w	BgScroll_SYZ
		offsetTableEntry.w	BgScroll_SBZ
		zonewarning BgScroll_Index,2
		offsetTableEntry.w	BgScroll_End
; ===========================================================================

BgScroll_GHZ:
		clr.l	(v_bgscreenposx).w
		clr.l	(v_bgscreenposy).w
		clr.l	(v_bg2screenposy).w
		clr.l	(v_bg3screenposy).w
		lea	(v_bgscroll_buffer).w,a2
		clr.l	(a2)+
		clr.l	(a2)+
		clr.l	(a2)+
		rts
; ===========================================================================

BgScroll_LZ:
		asr.l	#1,d0
		move.w	d0,(v_bgscreenposy).w
		rts	
; ===========================================================================

BgScroll_MZ:
		rts	
; ===========================================================================

BgScroll_SLZ:
		asr.l	#1,d0
		addi.w	#$C0,d0
		move.w	d0,(v_bgscreenposy).w
		clr.l	(v_bgscreenposx).w
		rts	
; ===========================================================================

BgScroll_SYZ:
		asl.l	#4,d0
		move.l	d0,d2
		asl.l	#1,d0
		add.l	d2,d0
		asr.l	#8,d0
		addq.w	#1,d0
		move.w	d0,(v_bgscreenposy).w
		clr.l	(v_bgscreenposx).w
		rts	
; ===========================================================================

BgScroll_SBZ:
		andi.w	#$7F8,d0
		asr.w	#3,d0
		addq.w	#1,d0
		move.w	d0,(v_bgscreenposy).w
		rts	
; ===========================================================================

BgScroll_End:
		move.w	(v_screenposx).w,d0
		asr.w	#1,d0
		move.w	d0,(v_bgscreenposx).w
		move.w	d0,(v_bg2screenposx).w
		asr.w	#2,d0
		move.w	d0,d1
		add.w	d0,d0
		add.w	d1,d0
		move.w	d0,(v_bg3screenposx).w
		clr.l	(v_bgscreenposy).w
		clr.l	(v_bg2screenposy).w
		clr.l	(v_bg3screenposy).w
		lea	(v_bgscroll_buffer).w,a2
		clr.l	(a2)+
		clr.l	(a2)+
		clr.l	(a2)+
		rts
; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to	do special water effects in Labyrinth Zone
; ---------------------------------------------------------------------------

LZWaterFeatures:
		cmpi.b	#id_LZ,(v_zone).w ; check if level is LZ
		bne.s	.notlabyrinth	; if not, branch
		tst.b   (f_nobgscroll).w
		bne.s	.setheight
		cmpi.b	#6,(v_player+obRoutine).w ; has Sonic just died?
		bhs.s	.setheight	; if yes, skip other effects

		bsr.w	LZWindTunnels
		bsr.w	LZWaterSlides
		bsr.w	LZDynamicWater

.setheight:
		clr.b	(f_water_pal_full).w
		moveq	#0,d0
		move.b	(v_oscillate+2).w,d0
		lsr.w	#1,d0
		add.w	(v_waterpos_base).w,d0
		move.w	d0,(v_waterpos_actual).w
	; LZ3 Palette Split fix
		bsr.w	LZWaterCameraY
		sub.w	d1,d0
	; LZ3 Palette Split Fix end
		bcc.s	.isbelow
		tst.w	d0
		bpl.s	.isbelow	; if water is below top of screen, branch

		move.b	#223,(v_hbla_line).w
		move.b	#1,(f_water_pal_full).w ; screen is all underwater

.isbelow:
		cmpi.w	#223,d0		; is water within 223 pixels of top of screen?
		blo.s	.isvisible	; if yes, branch
		move.w	#223,d0

.isvisible:
		move.b	d0,(v_hbla_line).w ; set water surface as on-screen

.notlabyrinth:
		rts	
; ===========================================================================

; ---------------------------------------------------------------------------
; Initial water heights
; ---------------------------------------------------------------------------

WaterHeight:
		dc.w $B8	; Labyrinth 1
		dc.w $328	; Labyrinth 2
		dc.w $900	; Labyrinth 3
		dc.w $228	; Scrap Brain 3
		even
; ===========================================================================

; ---------------------------------------------------------------------------
; Labyrinth dynamic water routines
; ---------------------------------------------------------------------------

LZDynamicWater:
		moveq	#0,d0
		move.b	(v_act).w,d0
		add.w	d0,d0
		move.w	DynWater_Index(pc,d0.w),d0
		jsr		DynWater_Index(pc,d0.w)
		moveq	#0,d1
		move.b	(f_water).w,d1
		move.w	(v_waterpos_target).w,d0
		sub.w	(v_waterpos_base).w,d0
		beq.s	.exit		; if water level is correct, branch
		bcc.s	.movewater	; if water level is too high, branch
		neg.w	d1		; set water to move up instead

.movewater:
		add.w	d1,(v_waterpos_base).w ; move water up/down

.exit:
		rts
; ===========================================================================

DynWater_Index:	offsetTable
		offsetTableEntry.w	DynWater_LZ1
		offsetTableEntry.w	DynWater_LZ2
		offsetTableEntry.w	DynWater_LZ3
		offsetTableEntry.w	DynWater_SBZ3
; ===========================================================================

DynWater_LZ1:
		move.w	(v_screenposx).w,d0
		move.b	(v_water_routine).w,d2
		bne.s	.routine2
		move.w	#$B8,d1		; water height
		cmpi.w	#$600,d0	; has screen reached next position?
		blo.s	.setwater	; if not, branch
		move.w	#$108,d1
		cmpi.w	#$200,(v_player+obY).w ; is Sonic above $200 y-axis?
		blo.s	.sonicishigh	; if yes, branch
		cmpi.w	#$C00,d0
		blo.s	.setwater
		move.w	#$318,d1
		cmpi.w	#$1080,d0
		blo.s	.setwater
		move.b	#$80,(f_switch+5).w
		move.w	#$5C8,d1
		cmpi.w	#$1380,d0
		blo.s	.setwater
		move.w	#$3A8,d1
		cmp.w	(v_waterpos_base).w,d1 ; has water reached last height?
		bne.s	.setwater	; if not, branch
		move.b	#1,(v_water_routine).w ; use second routine next

.setwater:
		move.w	d1,(v_waterpos_target).w
		rts	
; ===========================================================================

.sonicishigh:
		cmpi.w	#$C80,d0
		blo.s	.setwater
		move.w	#$E8,d1
		cmpi.w	#$1500,d0
		blo.s	.setwater
		move.w	#$108,d1
		bra.s	.setwater
; ===========================================================================

.routine2:
		subq.b	#1,d2
		bne.s	.skip
		cmpi.w	#$2E0,(v_player+obY).w ; is Sonic above $2E0 y-axis?
		bhs.s	.skip		; if not, branch
		move.w	#$3A8,d1
		cmpi.w	#$1300,d0
		blo.s	.setwater2
		move.w	#$108,d1
		move.b	#2,(v_water_routine).w

.setwater2:
		move.w	d1,(v_waterpos_target).w

.skip:
		rts	
; ===========================================================================

DynWater_LZ2:
		move.w	(v_screenposx).w,d0
		move.w	#$328,d1
		cmpi.w	#$500,d0
		blo.s	.setwater
		move.w	#$3C8,d1
		cmpi.w	#$B00,d0
		blo.s	.setwater
		move.w	#$428,d1

.setwater:
		move.w	d1,(v_waterpos_target).w
		rts	
; ===========================================================================

DynWater_LZ3:
		move.w	(v_screenposx).w,d0
		move.b	(v_water_routine).w,d2
		bne.s	.routine2

		move.w	#$900,d1
		cmpi.w	#$600,d0					; has screen reached position?
		blo.s	.setWaterTarget				; if not, branch
		cmpi.w	#$3C0,(v_player+obY).w
		blo.s	.setWaterTarget
		cmpi.w	#$600,(v_player+obY).w		; is Sonic in a y-axis range?
		bhs.s	.setWaterTarget				; if not, branch

		move.w	#$4C8,d1					; set new water height
		movea.w	(v_lvllayout_fg+(layout_row_ptrs*5)).w,a2 ; get address of layout row
		move.w	#$F8F9,$C(a2)				; update level layout
		move.b	#1,(v_water_routine).w		; use second routine next

	if SkipLevelArtLoad
		clr.b	(f_layoutchanged).w			; original layout has been restored, clear flag
	endif

		move.w	#sfx_Rumbling,d0
		bsr.w	QueueSound2					; play sound $B7 (rumbling)

	.setWaterTarget:
		move.w	d1,(v_waterpos_target).w
		move.w	d1,(v_waterpos_base).w		; change water height instantly
		rts	
; ===========================================================================

.routine2:
		subq.b	#1,d2
		bne.s	.routine3
		move.w	#$4C8,d1
		cmpi.w	#$760,d0					; has screen reached next position? (Tweaked to fix a minor water level bug)
		blo.s	.setwater2
		move.w	#$308,d1
		cmpi.w	#$1400,d0
		blo.s	.setwater2
		cmpi.w	#$508,(v_waterpos_target).w
		beq.s	.sonicislow
		cmpi.w	#$600,(v_player+obY).w	; is Sonic below $600 y-axis?
		bhs.s	.sonicislow				; if yes, branch
		cmpi.w	#$280,(v_player+obY).w
		bhs.s	.setwater2

.sonicislow:
		move.w	#$508,d1
		move.w	d1,(v_waterpos_base).w
		cmpi.w	#$1770,d0
		blo.s	.setwater2
		move.b	#2,(v_water_routine).w

.setwater2:
		move.w	d1,(v_waterpos_target).w
		rts	
; ===========================================================================

.routine3:
		subq.b	#1,d2
		bne.s	.routine4
		move.w	#$508,d1
		cmpi.w	#$1860,d0
		blo.s	.setwater3
		move.w	#$188,d1
		cmpi.w	#$1AF0,d0
		bhs.s	.loc_3DC6
		cmp.w	(v_waterpos_base).w,d1
		bne.s	.setwater3

.loc_3DC6:
		move.b	#3,(v_water_routine).w

.setwater3:
		move.w	d1,(v_waterpos_target).w
		rts	
; ===========================================================================

.routine4:
		subq.b	#1,d2
		bne.s	.routine5
		move.w	#$188,d1
		cmpi.w	#$1AF0,d0
		blo.s	.setwater4
		move.w	#$900,d1
		cmpi.w	#$1BC0,d0
		blo.s	.setwater4
		move.b	#4,(v_water_routine).w
		move.w	#$608,(v_waterpos_target).w
		move.w	#$7C0,(v_waterpos_base).w
		; Removed (This is now called in LZ3's DLE)
		rts	
; ===========================================================================

.setwater4:
		move.w	d1,(v_waterpos_target).w
		move.w	d1,(v_waterpos_base).w
		rts	
; ===========================================================================

.routine5:
		cmpi.w	#$1E00,d0	; has screen passed final position?
		blo.s	.dontset	; if not, branch
		move.w	#$128,(v_waterpos_target).w

.dontset:
		rts	
; ===========================================================================

DynWater_SBZ3:
		move.w	#$228,d1
		cmpi.w	#$F00,(v_screenposx).w
		blo.s	.setwater
		move.w	#$4C8,d1

.setwater:
		move.w	d1,(v_waterpos_target).w
		rts
; ===========================================================================

; ---------------------------------------------------------------------------
; Labyrinth Zone "wind tunnels"	subroutine
; ---------------------------------------------------------------------------

LZWindTunnels:
		tst.w	(v_debuguse).w	; is debug mode	being used?
		bne.w	.quit			; if yes, branch
		lea		(WindTunnelsCoordinates+8).l,a2
		moveq	#0,d0
		move.b	(v_act).w,d0	; get act number
		lsl.w	#3,d0			; multiply by 8
		adda.w	d0,a2			; add to address for data
		moveq	#0,d1
		tst.b	(v_act).w		; is act number 1?
		bne.s	.notact1		; if not, branch

		moveq	#1,d1
		subq.w	#8,a2			; use different data for act 1

	.notact1:
		lea		(v_player).w,a1

	.chksonic:
	; check for current wind tunnel if Sonic is inside it
		move.w	obX(a1),d0
		cmp.w	(a2),d0
		blo.w	.chknext			; branch, if Sonic is too far left
		cmp.w	4(a2),d0
		bhs.w	.chknext			; branch, if Sonic is too far right
		move.w	obY(a1),d2
		cmp.w	2(a2),d2
		blo.w	.chknext			; branch, if Sonic is too far up
		cmp.w	6(a2),d2
		bhs.w	.chknext			; branch if Sonic is too far down
		move.w	d0,d1				; FixBugs
		move.b	(v_vbla_byte).w,d0
		andi.b	#$3F,d0				; does VInt counter fall on 0, $40, $80 or $C0?
		bne.s	.skipsound			; if not, branch
		move.w	#sfx_Waterfall,d0
		jsr		(QueueSound2).w		; play rushing water sound (only every $40 frames; broken)

	.skipsound:
		tst.b	(f_wtunnelallow).w		; are wind tunnels disabled?
		bne.w	.quit					; if yes, branch
		cmpi.b	#4,obRoutine(a1)		; is Sonic hurt/dying?
		bhs.w	.leavehurt				; if yes, branch
		move.b	#1,(f_wtunnelmode).w	; affects character animation and bubble movement
		move.w	d1,d0					; FixBugs
		subi.w	#$80,d0
		cmp.w	(a2),d0
		bhs.s	.movesonic
		moveq	#2,d0
		cmpi.b	#1,(v_act).w			; is act number 2?
		bne.s	.notact2				; if not, branch
		neg.w	d0

	.notact2:
		add.w	d0,obY(a1)				; adjust Sonic's y-axis for curve of tunnel

	.movesonic:
		addq.w	#4,obX(a1)					; nudge Sonic to the right
		move.l	#$4000000,obVelX(a1)		; move Sonic to the right and stop vertical movement
		move.b	#aniID_Float2,obAnim(a1)	; use floating animation
		bset	#staAir,obStatus(a1)
	; DeltaW/RetroKoH Wind Tunnel Fix
		clr.b	obJumping(a1)				; if we were jumping, we aren't anymore
		bclr	#staSpin,obStatus(a1)		; clear rolling state
		move.w	#$E07,obHeight(a1)			; set rolling height though
	; Wind Tunnel Fix end
		btst	#bitUp,(v_jpadheld_dup).w		; is up pressed?
		beq.s	.down						; if not, branch
		subq.w	#1,obY(a1)					; move Sonic up

	.down:
		btst	#bitDn,(v_jpadheld_dup).w		; is down being pressed?
		beq.s	.end						; if not, branch
		addq.w	#1,obY(a1)					; move Sonic down

	; RetroKoH Floor Check (This prevents a floor clip in LZ3)
		move.l	a0,-(sp)
		movea.l	a1,a0						; a0 = Sonic
		jsr		(Sonic_FindFloor).l
		tst.w	d1
		bpl.s	.skip
		subq.w	#1,obY(a0)

	.skip:
		movea.l	(sp)+,a0
	; Floor Check end

	.end:
		rts	
; ===========================================================================

	.chknext:
		addq.w	#8,a2					; use second set of values (act 1 only)
		dbf		d1,.chksonic			; on act 1, repeat for a second tunnel
	; when all wind tunnels have been checked
		tst.b	(f_wtunnelmode).w		; is Sonic still in a tunnel?
		beq.s	.quit					; if yes, branch
		move.b	#aniID_Walk,obAnim(a1)	; use walking animation
		move.w	#$1309,obHeight(a1)		; set default height -- DeltaW/RetroKoH Wind Tunnel Fix
		addq.w	#5,obY(a1)				; pop Sonic's position down slightly -- DeltaW/RetroKoH Wind Tunnel Fix

	.leavehurt:
		clr.b	(f_wtunnelmode).w		; finish tunnel

	.quit:
		rts	
; End of function LZWindTunnels
; ===========================================================================

		;    left, top,  right, bottom boundaries
WindTunnelsCoordinates:
		dc.w $A80, $300, $C10,  $380 ; act 1 values (set 1)
		dc.w $F80, $100, $1410,	$180 ; act 1 values (set 2)
		dc.w $460, $400, $710,  $480 ; act 2 values
		dc.w $A20, $600, $1610, $6E0 ; act 3 values
		dc.w $C80, $600, $13D0, $680 ; SBZ act 3 values
		even
; ===========================================================================

; ---------------------------------------------------------------------------
; Labyrinth Zone water slide subroutine
; ---------------------------------------------------------------------------

LZWaterSlides:
		lea		(v_player).w,a1
		btst	#staAir,obStatus(a1)	; is Sonic in the air?
		bne.s	loc_3F6A				; if yes, branch and ignore water slides

		lea		(v_lvllayout_fg).w,a2	; load FG layout address
		move.w	obY(a1),d0				; MJ: Load Y position
		lsr.w	#5,d0					; DW S3K: divide Y by $20
		and.w	(v_layout_rowmask).w,d0	; DW S3K: keep within layout height
		move.w	(a2,d0.w),d0			; DW S3K: get address of layout row
		move.w	obX(a1),d1				; MJ: Load Y position
		lsr.w	#7,d1					; MJ: divide X position by 80 (00 = 0, 80 = 1, etc)
		add.w	d1,d0					; MJ: add together
		movea.w	d0,a2					; DW S3K: Load address of layout
		move.b	(a2),d0					; DW S3K: collect correct chunk ID based on the position of Sonic
		lea		Slide_Chunks_End(pc),a2
		moveq	#Slide_Chunks_End-Slide_Chunks-1,d1

loc_3F62:
		cmp.b	-(a2),d0				; MJ: does the chunk match?
		dbeq	d1,loc_3F62				; MJ: if not, loop
		beq.s	LZSlide_Move			; MJ: if so, branch

loc_3F6A:
		tst.b	(f_slidemode).w
		beq.s	locret_3F7A
		move.b	#5,obLRLock(a1)
		clr.b	(f_slidemode).w

locret_3F7A:
		rts	
; ===========================================================================

LZSlide_Move:
		cmpi.w	#3,d1
		bhs.s	loc_3F84
		nop	

loc_3F84:
		bclr	#staFacing,obStatus(a1)
		move.b	Slide_Speeds(pc,d1.w),d0
		move.b	d0,obInertia(a1)
		bpl.s	loc_3F9A
		bset	#staFacing,obStatus(a1)

loc_3F9A:
		clr.b	obInertia+1(a1)
		move.b	#aniID_WaterSlide,obAnim(a1)	; use Sonic's "sliding" animation
		move.b	#1,(f_slidemode).w				; set water slide flag
		moveq	#$1F,d0
;		and.b	(v_vbla_byte).w,d0				; reversed instructions to save cycles (Filter)
;		bne.s	locret_3FBE
;		move.w	#sfx_Waterfall,d0
;		jmp		(QueueSound2).w					; play water sound (broken)

locret_3FBE:
		rts	
; End of function LZWaterSlides
; ===========================================================================

; byte_3FC0:
Slide_Speeds:
		dc.b  10,  10,  10,  10				; MJ: Values for speed, format XX00 = Speed in $14(a-)
		dc.b -10, -10, -10, -10
		dc.b  11,  11,  11,  11
		dc.b -11, -11, -11, -11
		dc.b -12, -12, -12, -12
		dc.b -11
		even

Slide_Chunks:
		dc.b $05,$06,$09,$0A				; MJ: Chunks to read (128x128 ID's)
		dc.b $FA,$FB,$FC,$FD
		dc.b $0B,$0C,$0D,$0E
		dc.b $15,$16,$F8,$F9
		dc.b $19,$1A,$1B,$1C
		dc.b $17

; byte_3FCF:
Slide_Chunks_End
		even
; ===========================================================================

	if S3KUnderwaterPalette
; ===========================================================================

LZ_WaterTransition:
		dc.w $13	; # of entries - 1
		dc.w $62
		dc.w $68
		dc.w $7A
		dc.w $6E
		dc.w $74
		dc.w $42
		dc.w $48
		dc.w $4E
		dc.w $54
		dc.w $5A
		dc.w 2
		dc.w 8
		dc.w $E
		dc.w $14
		dc.w $1A
		dc.w $34
		dc.w $22
		dc.w $3A
		dc.w $2E
		dc.w $28
; ===========================================================================
	endif
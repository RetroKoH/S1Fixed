; ---------------------------------------------------------------------------
; Objects - On-screen cards
; ---------------------------------------------------------------------------
; OST Constants
obCard_DisplayX:		equ objoff_30		; 2 bytes | position for card to display on
obCard_FinalX:			equ objoff_32		; 2 bytes | position for card to finish on
obCard_Timer:			equ objoff_34		; 2 bytes | delay timer
; ---------------------------------------------------------------------------

; ---------------------------------------------------------------------------
; Title	card position configuration
; Format:
; 4 bytes per item (AAAA BBBB); AAAA < obX and obTCard_FinalX; BBBB < obTCard_DisplayX
; 4 items per level (GREEN HILL, ZONE, ACT X, oval)
; ---------------------------------------------------------------------------
TitleCardMap:    macro    x
        dc.w	0, $120, $FEB8+x, $F8+x, $3D0+x, $110+x, $1D0+x, $110+x
        endm

TCard_Config:
		TitleCardMap 	$44	;0,	$120, $FEFC, $13C, $414, $154, $214, $154 ; GHZ
		TitleCardMap 	$3C	;0,	$120, $FEF4, $134, $40C, $14C, $20C, $14C ; LZ
		TitleCardMap 	$28	;0,	$120, $FEE0, $120, $3F8, $138, $1F8, $138 ; MZ
		TitleCardMap 	$44	;0,	$120, $FEFC, $13C, $414, $154, $214, $154 ; SLZ

	if ProtoZoneNames
		TitleCardMap 	$3C	;0,	$120, $FF04, $144, $41C, $15C, $21C, $15C ; SZ (Sparkling)
		TitleCardMap 	$44	;0,	$120, $FF04, $144, $41C, $15C, $21C, $15C ; CWZ (Clock Work)
	else
		TitleCardMap 	$4C	;0,	$120, $FF04, $144, $41C, $15C, $21C, $15C ; SYZ
		TitleCardMap 	$4C	;0,	$120, $FF04, $144, $41C, $15C, $21C, $15C ; SBZ
	endif

		dc.w	0,	$120, $FEE4, $124, $62C, $3EC, $1EC, $12C ;TitleCardMap 	$18 (Unused, this causes issues)
; ===========================================================================

; ---------------------------------------------------------------------------
; Title Card data (y-pos, routine, frame)
; ---------------------------------------------------------------------------
TCard_ItemData:
	; y-axis position
	; routine number, frame	number (changes)
		dc.w $D0
		dc.b 2,	0		; zone name (frame number changes)
		dc.w $E4
		dc.b 2,	7		; "ZONE"
		dc.w $EA
		dc.b 2,	8		; act number (frame number changes)
		dc.w $E0
		dc.b 2,	$B		; oval
; ===========================================================================

; ---------------------------------------------------------------------------
; Object - zone title cards
; ---------------------------------------------------------------------------

TitleCard:
	; RetroKoH/LavaGaming Object Routine Optimization
		move.b	obRoutine(a0),d0
		subq.b	#2,d0
		beq.w	TCard_MoveIn
		bpl.w	TCard_Wait		; Routines 4/6
	; Object Routine Optimization End
; ---------------------------------------------------------------------------

TCard_Main:	; Routine 0
		moveq	#0,d0
		move.b	(v_visualzone).w,d0				; get visual zone (Final = 6)
		lsl.w	#4,d0							; multiply zone by 16
		lea		TCard_Config(pc),a2				; x-position configuration (different for each zone)
		adda.w	d0,a2							; jump to relevant data
		lea		TCard_ItemData(pc),a3			; additional data (y-position, routine, frame)
		lea		(Map_Card).l,a4
		moveq	#3,d1							; there are 4 items (minus 1 for 1st loop)
		_move.l	#TitleCard,d2
		moveq	#60,d3							; title card display time
		bsr.w	Card_InitPieces

		move.b	(v_visualzone).w,obFrame(a0)	; set the zone-name mapping for the first card object
		move.b	(v_visualact).w,d0
		add.b	d0,object_size*2+obFrame(a0)	; set the act mapping is the third card object
; ---------------------------------------------------------------------------

TCard_MoveIn:	; Routine 2
		bsr.w	Card_Enter
		bra.w	Card_Display
; ===========================================================================

TCard_Wait:	; Routine 4/6
		lea		TCard_MoveOut(pc),a1
		bra.w	Card_Wait
; ===========================================================================

TCard_MoveOut:
		tst.b	obRender(a0)				; is the piece on-screen?
		bpl.s	TCard_ChangeArt				; if not, branch
		lea		TCard_ChangeArt(pc),a1		; set code for reaching destination
		bra.w	Card_Exit
; ===========================================================================

TCard_ChangeArt:
		cmpi.b	#4,obRoutine(a0)			; is this the main object? (routine 4)
		bne.w	DeleteObject				; if not, branch

		moveq	#plcid_Explode,d0
		jsr		(AddPLC).w					; load explosion patterns
		moveq	#0,d0
		move.b	(v_zone).w,d0
		addi.w	#plcid_GHZAnimals,d0
		jsr		(AddPLC).w					; load animal patterns
		bra.w	DeleteObject
; ===========================================================================

; ---------------------------------------------------------------------------
; Stage Result card position configuration
; ---------------------------------------------------------------------------
		;    x-start,	x-main
Got_Config:
		dc.w 4,			$124		; "SONIC HAS"
		dc.w -$120,		$120		; "PASSED"
		dc.w $40C,		$14C		; "ACT" 1/2/3

	if ~~ExtraBonuses
		dc.w $520,		$120		; score
		dc.w $540,		$120		; time bonus
		dc.w $560,		$120		; ring bonus
		dc.w $20C,		$14C		; oval -- Modified to accomodate toggles
	else
									; score not displayed w/ extra bonuses
		dc.w $520,	$120			; time bonus (shifted left at start)
		dc.w $540,	$120			; ring bonus (shifted left at start)

		if CoolBonusEnabled
			dc.w $560,	$120		; cool bonus
		endif

		dc.w $20C,	$14C			; oval -- Modified to accomodate Cool Bonus toggle

		if PerfectBonusEnabled
			dc.w $560+($20*CoolBonusEnabled),	$120	; perfect
		endif
	endif
; ===========================================================================

; ---------------------------------------------------------------------------
; Stage Result card data (y-pos, routine, frame)
; ---------------------------------------------------------------------------
Got_ItemData:
	; y-axis position
	; routine number, frame	number (changes)
		dc.w $BC			; "SONIC HAS"
		dc.b 2,	0
		dc.w $D0			; "PASSED"
		dc.b 2,	1
		dc.w $D6			; "ACT" 1/2/3 -- Modified to accomodate toggles
		dc.b 2,	got_pieces

	if ~~ExtraBonuses
	
		dc.w $EC			; score
		dc.b 2,	2

		dc.w $FC			; time bonus
		dc.b 2,	3

		dc.w $10C			; ring bonus
		dc.b 2,	4

		dc.w $CC			; oval -- Modified to accomodate toggles
		dc.b 2,	(got_pieces-1)

	else
	
		dc.w $F0			; time bonus
		dc.b 2,	2

		dc.w $100		; ring bonus
		dc.b 2,	3

		if CoolBonusEnabled
			dc.w $110	; cool bonus
			dc.b 2,	4
		endif

		dc.w $CC			; oval -- Modified to accomodate Cool Bonus toggle
		dc.b 2,	(got_pieces-1)
		
		if PerfectBonusEnabled
			dc.w $110+($10*CoolBonusEnabled)		; perfect
			dc.b 2,	got_pieces+3
		endif

	endif

; ---------------------------------------------------------------------------
; Object - "SONIC HAS PASSED" title card (Really need to rename all of this)
; ---------------------------------------------------------------------------

	if (~~CoolBonusEnabled)&(PerfectBonusEnabled)
got_pieces = 5
	else
got_pieces = 6	
	endif

GotThroughCard:
		moveq	#0,d0
		move.b	obRoutine(a0),d0
		move.w	Got_Index(pc,d0.w),d1
		jmp		Got_Index(pc,d1.w)
; ===========================================================================
Got_Index:	offsetTable
		offsetTableEntry.w Got_Main
		offsetTableEntry.w Got_MoveIn
		offsetTableEntry.w Got_Wait
		offsetTableEntry.w Got_Bonus
		offsetTableEntry.w Got_Wait
		offsetTableEntry.w Got_NextLevel
		offsetTableEntry.w Got_Wait
		offsetTableEntry.w Got_SBZ2_MoveOut
		offsetTableEntry.w Got_Boundary
; ===========================================================================

Got_Main:	; Routine 0
		tst.l	(v_plc_buffer).w				; are the pattern load cues empty?
		beq.s	.plc_free						; if yes, branch
		rts	
; ===========================================================================

	.plc_free:
		moveq	#got_pieces,d1
		
	if PerfectBonusEnabled
		tst.w	(v_perfectringsleft).w			; did you score a Perfect?
		bne.s	.init_pieces
		addq.w	#1,d1							; if yes, add 1	to d1 (number of sprites)
	endif

	.init_pieces:
		lea		Got_Config(pc),a2				; x-position configuration
		lea		Got_ItemData(pc),a3				; additional data (y-position, routine, frame)
		lea		(Map_Got).l,a4
		_move.l	#GotThroughCard,d2
		moveq	#0,d3							; set the exit X (no timer)
		bsr.w	Card_InitPieces

		move.b	(v_act).w,d0
		add.b	d0,object_size*2+obFrame(a0)	; Act is the third piece
; ---------------------------------------------------------------------------

Got_MoveIn:	; Routine 2
		bsr.w	Card_Enter
		beq.s	.at_target

	.chk_visible:
		bra.w	Card_Display
; ===========================================================================

	.sbz2_ending:
		move.b	#$E,obRoutine(a0)				; -> Got_SBZ2_MoveOut
		bra.w	Got_SBZ2_MoveOut
; ===========================================================================

	.at_target:
		cmpi.b	#$E,(v_endcardring+obRoutine).w	; is ring bonus object on routine Has_MoveBack?
		beq.s	.sbz2_ending					; if yes, branch
		cmpi.b	#4,obFrame(a0)					; is object the ring bonus?
		bne.s	.chk_visible					; if not, branch

		addq.b	#2,obRoutine(a0)				; goto Has_Wait next, and then Has_Bonus
		move.w	#180,obCard_Timer(a0)			; set time delay to 3 seconds
; ---------------------------------------------------------------------------

Got_Wait:	; Routine 4, 8, $C
		lea		Got_TimeUp(pc),a1
		bra.w	Card_Wait
; ===========================================================================

Got_TimeUp:
		addq.b	#2,obRoutine(a0)
		bra.w	DisplaySprite
; ===========================================================================

Got_Bonus:	; Routine 6
		bsr.w	DisplaySprite
		lea		Card_LevelBonuses(pc),a1
		bsr.w	Card_TallyBonuses
		bne.s	.exit							; tally is still running
		addq.b	#2,obRoutine(a0)				; goto Has_Wait next, and then Has_NextLevel

	if ~~SMSResults
		cmpi.w	#(id_SBZ<<8)+1,(v_zone).w		; is current level SBZ2?
		bne.s	.not_sbz2						; if not, branch
		addq.b	#4,obRoutine(a0)				; if yes, goto Has_Wait next, and then Has_MoveBack for SBZ2

	.not_sbz2:
		move.w	#180,obCard_Timer(a0)			; set time delay to 3 seconds
	endif

	.exit:
		rts	
; ===========================================================================

Got_NextLevel:	; Routine $A
		move.b	(v_zone).w,d0
		andi.w	#7,d0
		lsl.w	#3,d0
		move.b	(v_act).w,d1
		andi.w	#3,d1
		add.w	d1,d1
		add.w	d1,d0						; combine zone/act numbers into single value
		move.w	LevelOrder(pc,d0.w),d0		; load level from level order array
		move.w	d0,(v_zone).w				; set level number
		tst.w	d0
		bne.s	.valid_level				; branch if not 0
		move.b	#id_Sega,(v_gamemode).w		; if no next level is set, return to the SEGA screen
		bra.w	DisplaySprite				; display sprite for one more frame before returning to SEGA
; ===========================================================================

	.valid_level:
	if CoolBonusEnabled
		move.b	#CoolBonusHits,(v_hitscount).w	; set hits count for next cool bonus
	endif

		clr.b	(v_lastlamp).w				; clear	lamppost counter
		tst.b	(f_bigring).w				; has Sonic jumped into	a giant	ring?
		beq.s	.restart					; if not, branch
		move.b	#id_Special,(v_gamemode).w	; set game mode to Special Stage (10)
		bra.w	DisplaySprite
; ===========================================================================

	.restart:
		move.b	#1,(f_restart).w			; restart level
		bra.w	DisplaySprite
; ===========================================================================

; ---------------------------------------------------------------------------
; Level	order array
; ---------------------------------------------------------------------------
LevelOrder:
	if OriginalLevelOrder
		; Green Hill Zone
		dc.b id_GHZ, 1	; Act 1
		dc.b id_GHZ, 2	; Act 2
		dc.b id_LZ, 0	; Act 3
		dc.b 0, 0

		; Labyrinth Zone
		dc.b id_LZ, 1	; Act 1
		dc.b id_LZ, 2	; Act 2
		dc.b id_MZ, 0	; Act 3
		dc.b id_SBZ, 2	; Scrap Brain Zone Act 3

		; Marble Zone
		dc.b id_MZ, 1	; Act 1
		dc.b id_MZ, 2	; Act 2
		dc.b id_SLZ, 0	; Act 3
		dc.b 0, 0

		; Star Light Zone
		dc.b id_SLZ, 1	; Act 1
		dc.b id_SLZ, 2	; Act 2
		dc.b id_SYZ, 0	; Act 3
		dc.b 0, 0

		; Spring Yard Zone
		dc.b id_SYZ, 1	; Act 1
		dc.b id_SYZ, 2	; Act 2
		dc.b id_SBZ, 0	; Act 3
		dc.b 0, 0

		; Scrap Brain Zone
		dc.b id_SBZ, 1	; Act 1
		dc.b id_LZ, 3	; Act 2
		dc.b 0, 0	; Final Zone
		dc.b 0, 0
		even
		zonewarning LevelOrder,8
	else
		; Green Hill Zone
		dc.b id_GHZ, 1	; Act 1
		dc.b id_GHZ, 2	; Act 2
		dc.b id_MZ, 0	; Act 3
		dc.b 0, 0

		; Labyrinth Zone
		dc.b id_LZ, 1	; Act 1
		dc.b id_LZ, 2	; Act 2
		dc.b id_SLZ, 0	; Act 3
		dc.b id_SBZ, 2	; Scrap Brain Zone Act 3

		; Marble Zone
		dc.b id_MZ, 1	; Act 1
		dc.b id_MZ, 2	; Act 2
		dc.b id_SYZ, 0	; Act 3
		dc.b 0, 0

		; Star Light Zone
		dc.b id_SLZ, 1	; Act 1
		dc.b id_SLZ, 2	; Act 2
		dc.b id_SBZ, 0	; Act 3
		dc.b 0, 0

		; Spring Yard Zone
		dc.b id_SYZ, 1	; Act 1
		dc.b id_SYZ, 2	; Act 2
		dc.b id_LZ, 0	; Act 3
		dc.b 0, 0

		; Scrap Brain Zone
		dc.b id_SBZ, 1	; Act 1
		dc.b id_LZ, 3	; Act 2
		dc.b 0, 0	; Final Zone
		dc.b 0, 0
		even
		zonewarning LevelOrder,8
	endif
; ===========================================================================

Got_SBZ2_MoveOut:	; Routine $E
		lea		Got_SBZ2(pc),a1
		bra.w	Card_Exit
; ===========================================================================

Got_SBZ2:
		cmpi.b	#4,obFrame(a0)
		bne.w	DeleteObject
		addq.b	#2,obRoutine(a0)
		clr.b	(f_lockctrl).w			; unlock controls
		
	if AmbienceMode
		rts
	else
		move.w	#bgm_FZ,d0
		move.b	d0,(v_lastbgmplayed).w	; store last played music
		jmp		(QueueSound1).w			; play FZ music
	endif
; ===========================================================================

Got_Boundary:	; Routine $10
		addq.w	#2,(v_limitright).w
		cmpi.w	#$2100,(v_limitright).w
		beq.w	DeleteObject
		rts	
; ===========================================================================

; ---------------------------------------------------------------------------
; Shared results card tally
; ---------------------------------------------------------------------------

Card_LevelBonuses:
		dc.w v_timebonus&$FFFF, v_ringbonus&$FFFF
	if CoolBonusEnabled
		dc.w v_coolbonus&$FFFF
	endif
	if PerfectBonusEnabled
		dc.w v_perfectbonus&$FFFF
	endif
		dc.w 0

Card_SpecialBonuses:
		dc.w v_ringbonus&$FFFF
	if PerfectBonusEnabled
		dc.w v_perfectbonus&$FFFF
	endif
		dc.w 0
	
; ---------------------------------------------------------------------------
; Object - special stage results screen
; ---------------------------------------------------------------------------

SSResult:
		moveq	#0,d0
		move.b	obRoutine(a0),d0
		move.w	SSR_Index(pc,d0.w),d1
		jmp		SSR_Index(pc,d1.w)
; ===========================================================================

SSR_Index:	offsetTable
		offsetTableEntry.w SSR_Main
		offsetTableEntry.w SSR_Move
		offsetTableEntry.w SSR_Wait
		offsetTableEntry.w SSR_RingBonus
		offsetTableEntry.w SSR_Wait
		offsetTableEntry.w SSR_Exit
		offsetTableEntry.w SSR_Wait
		offsetTableEntry.w SSR_Continue
		offsetTableEntry.w SSR_Wait
		offsetTableEntry.w SSR_Exit
		offsetTableEntry.w SSR_ContAni
; ===========================================================================

SSR_Main:	; Routine 0
		tst.l	(v_plc_buffer).w			; are the pattern load cues empty?
		beq.s	.plc_free					; if yes, branch
		rts	
; ===========================================================================

	.plc_free:
		moveq	#3+(1*PerfectBonusEnabled),d1	; 3 (or 4) additional items

	if SpecialStagesWithAllEmeralds
		btst	#7,(v_continues).w
		beq.s	.init_pieces				; if no, branch
	else	; SpecialStagesWithAllEmeralds else
		cmpi.w	#50,(v_rings).w				; do you have 50 or more rings?
		blo.s	.init_pieces				; if no, branch
	endif	; SpecialStagesWithAllEmeralds end

		addq.w	#1,d1						; if yes, add 1	to d1 (number of sprites)

	.init_pieces:
		lea		SSR_Config(pc),a2			; x-position configuration
		lea		SSR_ItemData(pc),a3			; additional data (y-position, routine, frame)
		lea		(Map_SSR).l,a4
		_move.l	#SSResult,d2
		moveq	#-1,d3						; no exit X or initial timer
		bsr.w	Card_InitPieces
; ---------------------------------------------------------------------------

		moveq	#7,d0
		move.b	(v_emeralds).w,d1
		beq.s	.skip_emeralds				; branch if you have no chaos emeralds
		moveq	#0,d0						; use "CHAOS EMERALDS" text
		cmpi.b	#emldCount,d1				; do you have all chaos	emeralds?
		bne.s	.skip_emeralds				; if not, branch
		moveq	#8,d0						; use "SONIC GOT THEM ALL" text
		move.w	#$18,obX(a0)
		move.w	#$118,obCard_DisplayX(a0) 	; change position of text

	.skip_emeralds:
		move.b	d0,obFrame(a0)				; set frame for 1st object
; ---------------------------------------------------------------------------

SSR_Move:	; Routine 2
		bsr.w	Card_Enter
		beq.s	.at_target

	.chk_visible:
		bra.w	Card_Display
; ===========================================================================

	.at_target:
		cmpi.b	#2,obFrame(a0)				; is object the ring bonus?
		bne.s	.chk_visible				; if not, branch

		addq.b	#2,obRoutine(a0)			; goto SSR_Wait next, and then SSR_RingBonus
		move.w	#180,obCard_Timer(a0)		; set time delay to 3 seconds
		_move.l	#SSRChaos,(v_ssresemeralds+obAddr).w	; load chaos emerald object

SSR_Wait:	; Routine 4, 8, $C, $10
		lea		SSR_TimeUp(pc),a1
		bra.w	Card_Wait
; ===========================================================================

SSR_TimeUp:
		addq.b	#2,obRoutine(a0)
		bra.w	DisplaySprite
; ===========================================================================

SSR_RingBonus:	; Routine 6
		bsr.w	DisplaySprite
		lea		Card_SpecialBonuses(pc),a1	; load bonuses to be tallied
		bsr.w	Card_TallyBonuses			; tally up bonuses
		bne.s	.exit						; if tally is still running, branch

		addq.b	#2,obRoutine(a0)			; if tally is finished, advance routine
		move.w	#180,obCard_Timer(a0)		; set time delay to 3 seconds
		cmpi.w	#50,(v_rings).w				; do you have at least 50 rings?
		blo.s	.exit						; if not, branch

		move.w	#60,obCard_Timer(a0)		; set time delay to 1 second
		addq.b	#4,obRoutine(a0)			; goto "SSR_Continue" routine

	.exit:
		rts	
; ===========================================================================

SSR_Exit:	; Routine $A, $12
		move.b	#1,(f_restart).w			; set level restart flag
		bra.w	DisplaySprite
; ===========================================================================

SSR_Continue:	; Routine $E
		move.b	#4,(v_ssrescontinue+obFrame).w	; make mini-Sonic sprite appear
		move.b	#$14,(v_ssrescontinue+obRoutine).w	; "CONTINUE" object goto SSR_ContAni next
		move.w	#sfx_Continue,d0
		jsr		(QueueSound2).w				; play continues jingle
		addq.b	#2,obRoutine(a0)			; goto SSR_Wait next, and then SSR_Exit
		move.w	#360,obCard_Timer(a0)		; set time delay to 6 seconds
		bra.w	DisplaySprite
; ===========================================================================

SSR_ContAni:	; Routine $14
		moveq	#$F,d0						; SCE Optimization
		and.b	(v_vbla_byte).w,d0			; get bits 0-3 of byte that increments every frame
		bne.w	DisplaySprite				; branch if any bits are set
		bchg	#0,obFrame(a0)				; Sonic moves his foot every 16th frame
		bra.w	DisplaySprite
; ===========================================================================

; ---------------------------------------------------------------------------
; Special Result card position configuration
; ---------------------------------------------------------------------------
		;    x-start,	x-main
SSR_Config:
		dc.w $20,		$120	; "CHAOS EMERALDS"
		dc.w $320,		$120	; SCORE
		dc.w $360,		$120	; RING BONUS
		dc.w $1EC,		$11C	; Oval
	if PerfectBonusEnabled
		dc.w $3A0,		$120	; PERFECT
		dc.w $3E0,		$120	; CONTINUE (Shifted right)
	else
		dc.w $3A0,		$120	; CONTINUE
	endif

; ===========================================================================

; ---------------------------------------------------------------------------
; Title Card data (y-pos, routine, frame)
; ---------------------------------------------------------------------------
SSR_ItemData:
	; y-axis position
	; routine number, frame	number (changes)
		dc.w $C4	; "CHAOS EMERALDS"
		dc.b 2,	0
		dc.w $118	; SCORE
		dc.b 2,	1
		dc.w $128	; RING BONUS
		dc.b 2,	2
		dc.w $C4	; Oval
		dc.b 2,	3
	if PerfectBonusEnabled
		dc.w $138	; PERFECT
		dc.b 2,	9
		dc.w $148	; CONTINUE (Bumped down)
		dc.b 2,	6
	else
		dc.w $138	; CONTINUE
		dc.b 2,	6
	endif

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
		moveq	#emldCount-1,d1				; 5 (or 6 if SevenEmeralds is on).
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

		_move.l	#SSRChaos,obAddr(a1)
		move.w	(a2)+,obX(a1)				; set x-position
		move.w	#$F0,obScreenY(a1)			; set y-position

		move.b	d2,obFrame(a1)				; set frame

	if SSResultsSlots
		btst	d2,(a3)						; did you get the emerald? (Using a bitfield saves 8 cycles here)
		bne.s   .have_emerald				; if not, skip and check for the next emerald
		addq.b	#emldCount,obFrame(a1)		; set to one of the new empty frames

	.have_emerald:
	endif

		_move.l	#SSRC_Flash,obAddr(a1)
		move.l	#Map_SSRC,obMap(a1)
		move.w	#make_art_tile(ArtTile_SS_Results_Emeralds,0,1),obGfx(a1)
		clr.b	obRender(a1)
		move.w	#priority0,obPriority(a1)	; RetroKoH/Devon S3K+ Priority Manager
		lea		object_size(a1),a1			; next object
		addq.b  #1,d2						; check for the next emerald
		dbf		d1,.loop					; loop for d1 number of	emeralds

		bra.s	SSRC_Flash
; ===========================================================================

	.next_emerald:
		addq.b	#1,d2						; check for the next emerald
		addq.b  #1,d1						; +1 to the loop, to continue checking for the rest of the emeralds
		dbf		d1,.loop					; loop for d1 number of	emeralds
; ---------------------------------------------------------------------------

SSRC_Flash:
	if SSResultsSlots
		moveq	#emldCount-1,d0
		cmp.b	obFrame(a0),d0
		bcs.w	DisplaySprite
	endif

		btst	#0,(v_framebyte).w			; Odd frame? (Think of it as 'every other number' logic)
		bne.w	DisplaySprite				; if yes, display
		rts									; if not, flicker
; ===========================================================================

; ---------------------------------------------------------------------------
; Shared card routines
; ---------------------------------------------------------------------------

; ---- Initialize card ---------------------
; a0 = first piece slot, a2 = X records, a3 = Y/routine/frame records, a4 = mappings
; d1.w = piece count -1
; d2.l = object address
; d3.w = title card timer (>0), 0 for exit X only, -1 to skip both
Card_InitPieces:
		movea.l	a0,a1							; replace current object with 1st from list

	.loop:
		_move.l	d2,obAddr(a1)
		move.w	(a2)+,d0
		move.w	d0,obX(a1)						; load start x-position
		move.w	(a2)+,obCard_DisplayX(a1)		; load main x-position
		
		move.w	(a3)+,obScreenY(a1)				; load y-position
		move.b	(a3)+,obRoutine(a1)				; move-in routine
		move.b	(a3)+,obFrame(a1)				; set frame number

		move.l	a4,obMap(a1)					; set mappings
		move.w	#make_art_tile(ArtTile_Title_Card,0,1),obGfx(a1)
		clr.b	obRender(a1)
		move.w	#priority0,obPriority(a1)		; RetroKoH/Devon S3K+ Priority Manager

		tst.w	d3								; was a time or exit value given?
		bmi.s	.next_piece						; if not, branch
		beq.s	.set_exit_x						; if 00, we will only set an exit X (no timer)
		move.b	#$78,obDispWid(a1)
		move.w	d3,obCard_Timer(a1)

	.set_exit_x:
		move.w	d0,obCard_FinalX(a1)			; set to exit toward their starting X

	.next_piece:
		lea		object_size(a1),a1
		dbf		d1,.loop						; repeat for all pieces

		rts
; ===========================================================================

; ---- Move toward d0 (DisplayX) at speed d1 ---------------------
	; Z is set if the piece was already at its target
Card_Enter:
		move.w	obCard_DisplayX(a0),d0		; get target moving-in X-position
	if SmoothTitleCards
		move.w	d0,d1						; start from the display X
		sub.w	obX(a0),d1					; calculate difference to current X-position
		bpl.s	.pos						; is result positive? if yes, branch
		neg.w	d1							; otherwise, make it positive

	.pos:
		lsr.w	#3,d1						; divide difference by 8
		addq.w	#1,d1						; set lower cap speed to 1px/frame
	else
		moveq	#16,d1						; set horizontal speed to 16px right
	endif
	; fallthrough
; ---------------------------------------------------------------------------

; ---- Move toward d0 (DisplayX) at speed d1 ---------------------
Card_MoveStep:
		cmp.w	obX(a0),d0					; has item reached the target position?
		beq.s	.at_target					; if yes, branch and stop
		bge.s	.step						; if not, branch and move
		neg.w	d1							; move the opposite way instead

	.step:
		add.w	d1,obX(a0)					; update position
		tst.w	d1							; moving to X = 0 must leave Z clear

	.at_target:
		rts
; ===========================================================================

; ---- Draw the card if X is in range ------------------------------
Card_Display:
		move.w	obX(a0),d0
		bmi.s	.no_display					; branch if item is outside left of screen
		cmpi.w	#$80+320+64,d0				; has item moved beyond	$200 on	x-axis?
		bhs.s	.no_display					; if yes, branch
		bra.w	DisplaySprite

	.no_display:
		rts
; ===========================================================================

Card_Wait:
        tst.w   obCard_Timer(a0)
        beq.s   .time_up
        subq.w  #1,obCard_Timer(a0)
        bra.w   DisplaySprite

.time_up:
        jmp     (a1)
; ===========================================================================

Card_Exit:
	if SmoothTitleCards
		move.w	obCard_DisplayX(a0),d1		; get target moving-in X-position
		sub.w	obX(a0),d1					; calculate difference to current X-position
		bpl.s	.positive					; is result positive? if yes, branch
		neg.w	d1							; otherwise, make it positive

	.positive:
		lsr.w	#2,d1						; divide difference by 4
		addq.w	#1,d1						; set lower cap speed to 1px/frame
	else
		moveq	#32,d1						; set to move 32px right
	endif

		move.w	obCard_FinalX(a0),d0
		bsr.s	Card_MoveStep
		beq.s	.finish

	; .checkOffScreen:
		move.w	obX(a0),d0
		cmpi.w	#$80+320+64,d0				; has item moved beyond	$200 on	x-axis?
	; Title Card offscreen display fix (To-Do: Credit who did this?)
		bgt.s	.offscreen					; if yes, branch
		cmpi.w	#$80-64+16,d0				; has card moved beyond $50 on the x-axis (to the left)?
		bgt.w	DisplaySprite				; if not, display card
	; Title Card offscreen display fix end
; ===========================================================================

	.offscreen:
	if ~~SmoothTitleCards
		rts									; fixed-speed pieces keep moving on later updates
	endif

	.finish:
		jmp	(a1)

	.display:
		jmp	(DisplaySprite).l
; ===========================================================================

Card_TallyBonuses:
	; Normal or Faster Tally Mode
	if SpeedUpScoreTally<>2		; Faster/Normal Score Tally
		moveq	#10,d1						; set score decrement to 10
	endif
	; Faster Tally Mode (Speed-up by ABC)
	if SpeedUpScoreTally==1		; Faster Score Tally
		move.b	(v_jpadheld_actual).w,d0
		andi.b	#btnABC,d0					; is A, B or C pressed?
		beq.s	.start						; if not, branch
		moveq	#100,d1						; increase score decrement to 100
	.start:
	endif

		move.b	#1,(f_endactbonus).w		; set bonus update flag
		moveq	#0,d0						; total points to transfer this frame

	.next:
		move.w	(a1)+,d2					; move bonus score value to d2 (e.g. Ring Bonus)
		beq.s	.award						; if no bonus to be awarded, branch
		movea.w	d2,a2						; load bonus' address to a2
	if SpeedUpScoreTally==2		; Instant Score Tally
		add.w	(a2),d0						; add value to points transfer
		clr.w	(a2)						; clear bonus now that it's added
	else						; Faster/Normal Score Tally
		move.w	(a2),d2						; move bonus value to d2
		beq.s	.next						; if no bonus to be awarded, branch
		if SpeedUpScoreTally==1	; Faster Score Tally
			cmp.w	d2,d1						; compare this bonus to score decrement
			blt.s	.subtract					; if it's greater or equal, branch
			move.w	d2,d1						; else, set the decrement to the remaining bonus
		.subtract:
		endif
		add.w	d1,d0						; add decrement to score
		sub.w	d1,(a2)						; subtract decrement from cool bonus
	endif
		bra.s	.next

	.award:
	if SpeedUpScoreTally==2		; Instant Score Tally
		jsr		(AddPoints).l				; add to score
	else						; Faster/Normal Score Tally
		tst.w	d0							; is there any bonus?
		beq.s	.finished					; if no, branch

		jsr		(AddPoints).l				; add d0 to score and update counter
		moveq	#3,d0
		and.b	(v_vbla_byte).w,d0			; read bits 0-1 of VBla byte -- SCE Optimization
		bne.s	.counting					; branch if either are set
		move.w	#sfx_Switch,d0
		jsr		(QueueSound2).w				; play "blip" sound

	.counting:
		moveq	#1,d0
		rts

	.finished:
	endif
		move.w	#sfx_Cash,d0
		jsr		(QueueSound2).w				; play "ker-ching" sound
		moveq	#0,d0
		rts
; ===========================================================================
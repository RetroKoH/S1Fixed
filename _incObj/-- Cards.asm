; ---------------------------------------------------------------------------
; Objects - Screen cards
; ---------------------------------------------------------------------------
; OST Constants
obCard_DisplayX:		equ objoff_30		; 2 bytes | position for card to display on
obCard_FinalX:			equ objoff_32		; 2 bytes | position for card to finish on
obCard_Timer:			equ objoff_34		; 2 bytes | delay timer

; Card subtypes
CardType_Title:				equ 0
CardType_GotThrough:		equ 1
CardType_SpecialResults:	equ 2
; ---------------------------------------------------------------------------

; Entry points used by the screens to spawn the first piece
TitleCard:
		moveq	#CardType_Title,d0
		bra.s	Card_SetType

GotThroughCard:
		moveq	#CardType_GotThrough,d0
		bra.s	Card_SetType

SSResult:
		moveq	#CardType_SpecialResults,d0

Card_SetType:
		move.b	d0,obSubtype(a0)
		_move.l	#ScreenCard,obAddr(a0)
; ---------------------------------------------------------------------------

; The actual object starts here
ScreenCard:
		moveq	#0,d0
		move.b	obRoutine(a0),d0
		move.w	Card_Index(pc,d0.w),d1
		jmp		Card_Index(pc,d1.w)
; ===========================================================================

Card_Index:		offsetTable
		offsetTableEntry.w	Card_Main				; $00
		offsetTableEntry.w	Card_MoveIn				; $02
		offsetTableEntry.w	Card_TitleNameWait		; $04 -- title cards' name pieces jump here (instructed by GM_Level)
		offsetTableEntry.w	Card_Wait				; $06 -- other title pieces wait
		offsetTableEntry.w	Card_WaitFinish			; $08 -- wait to finish results
		offsetTableEntry.w	Card_FinishResults		; $0A
		offsetTableEntry.w	Card_WaitSBZ2			; $0C -- wait to leave SBZ2
		offsetTableEntry.w	Card_SBZ2MoveOut		; $0E
		offsetTableEntry.w	Card_Boundary			; $10
		offsetTableEntry.w	Card_WaitTally			; $12 -- wait to start tallying bonuses
		offsetTableEntry.w	Card_Tally				; $14
		offsetTableEntry.w	Card_WaitContinue		; $16 -- wait to show Continue
		offsetTableEntry.w	Card_Continue			; $18
		offsetTableEntry.w	Card_ContAni			; $1A
		offsetTableEntry.w	Card_ResultsHold		; $1C -- settled results piece
; ===========================================================================

Card_Main:	; Routine 0
		move.b	obSubtype(a0),d0					; is this a zone title card?
		beq.s	TCard_Main							; if yes, branch
		cmpi.b	#CardType_GotThrough,d0				; is this a stage results card?
		beq.w	Got_Main							; if yes, branch
		bra.w	SSR_Main							; go to SS results card
; ===========================================================================

TCard_Main:
		moveq	#0,d0
		move.b	(v_visualzone).w,d0					; get visual zone (Final = 6)
		lsl.w	#4,d0								; multiply zone by 16
		lea		TCard_Config(pc),a2					; x-position configuration (different for each zone)
		adda.w	d0,a2								; jump to relevant data
		lea		TCard_ItemData(pc),a3				; additional data (y-position, routine, frame)
		lea		(Map_Card).l,a4
		moveq	#3,d1								; there are 4 items (minus 1 for 1st loop)
		moveq	#60,d3								; title card display time
		bsr.w	Card_InitPieces

		move.b	(v_visualzone).w,obFrame(a0)		; set the zone-name mapping for the first card object
		move.b	(v_visualact).w,d0
		add.b	d0,object_size*2+obFrame(a0)		; set the ACT frame on the third piece
		bra.w	Card_MoveIn
; ===========================================================================

; ---------------------------------------------------------------------------
; Title	card position configuration
; Format:
; 4 bytes per item (AAAA BBBB); AAAA < obX and obTCard_FinalX; BBBB < obTCard_DisplayX
; 4 items per zone (zone name, ZONE, ACT X, oval)
; ---------------------------------------------------------------------------
TitleCardMap:    macro    x
        dc.w	0, $120, $FEB8+x, $F8+x, $3D0+x, $110+x, $1D0+x+Widescreen*$40, $110+x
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

	; Final Zone keeps ACT off-screen. It still moves $240 so GM_Level sees it arrive with ZONE
	; For this reason, I don't use the macro here
		dc.w	0,	$120, $FEE4, $124, $62C, $3EC, $1EC+Widescreen*$40, $12C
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

; Get number of pieces based on bonus mods enabled
	if (~~CoolBonusEnabled)&(PerfectBonusEnabled)
got_pieces = 5
	else
got_pieces = 6	
	endif

Got_Main:
		moveq	#got_pieces,d1
		
	if PerfectBonusEnabled
		tst.w	(v_perfectringsleft).w			; did you score a Perfect?
		bne.s	.init_pieces					; if no, branch
		addq.w	#1,d1							; if yes, include the last (Perfect) piece
	endif

	.init_pieces:
		lea		Got_Config(pc),a2				; x-position configuration
		lea		Got_ItemData(pc),a3				; additional data (y-position, routine, frame)
		lea		(Map_Got).l,a4
		moveq	#0,d3							; set the exit X (no timer)
		bsr.w	Card_InitPieces

		move.b	(v_visualact).w,d0				; use in case you want this card in SBZ3
		add.b	d0,object_size*2+obFrame(a0)	; set the ACT frame on the third piece
		bra.w	Card_MoveIn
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
		dc.w $20C+Widescreen*$40,	$14C		; oval -- Modified to accomodate toggles
	else
									; score not displayed w/ extra bonuses
		dc.w $520,		$120		; time bonus (shifted left at start)
		dc.w $540,		$120		; ring bonus (shifted left at start)

		if CoolBonusEnabled
			dc.w $560,	$120		; cool bonus
		endif

		dc.w $20C+Widescreen*$40,	$14C		; oval -- Modified to accomodate Cool Bonus toggle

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
	
		dc.w $EC+($10*SMSResults)	; score
		dc.b 2,	2

		dc.w $FC+($10*SMSResults)	; time bonus
		dc.b 2,	3

		dc.w $10C+($10*SMSResults)	; ring bonus
		dc.b 2,	4

		dc.w $CC	; oval -- Modified to accomodate toggles
		dc.b 2,	(got_pieces-1)

	else
	
		dc.w $F0+($10*SMSResults)	; time bonus
		dc.b 2,	2

		dc.w $100+($10*SMSResults)	; ring bonus
		dc.b 2,	3

		if CoolBonusEnabled
			dc.w $110+($10*SMSResults)	; cool bonus
			dc.b 2,	4
		endif

		dc.w $CC	; oval -- Modified to accomodate Cool Bonus toggle
		dc.b 2,	(got_pieces-1)
		
		if PerfectBonusEnabled
			dc.w $110+($10*CoolBonusEnabled)+($10*SMSResults)	; perfect
			dc.b 2,	got_pieces+3
		endif

	endif
; ===========================================================================

SSR_Main:
		moveq	#3+(1*PerfectBonusEnabled),d1	; 3 (or 4) additional items

	if SpecialStagesWithAllEmeralds
		btst	#7,(v_continues).w			; is the Continue flag set?
		beq.s	.init_pieces				; if no, branch
	else	; SpecialStagesWithAllEmeralds else
		cmpi.w	#50,(v_rings).w				; do you have 50 or more rings?
		blo.s	.init_pieces				; if no, branch
	endif	; SpecialStagesWithAllEmeralds end

		addq.w	#1,d1						; if yes, add the Continue piece at the end

	.init_pieces:
		lea		SSR_Config(pc),a2			; x-position configuration
		lea		SSR_ItemData(pc),a3			; additional data (y-position, routine, frame)
		lea		(Map_SSR).l,a4
		moveq	#-1,d3						; no exit X or initial timer
		bsr.w	Card_InitPieces
; ---------------------------------------------------------------------------

		moveq	#7,d0						; use "SPECIAL STAGE" text if no emeralds
		move.b	(v_emeralds).w,d1
		beq.s	.skip_emeralds				; branch if you have no chaos emeralds
		moveq	#0,d0						; use "CHAOS EMERALDS" text
		cmpi.b	#emldCount,d1				; do you have all chaos	emeralds?
		bne.s	.skip_emeralds				; if not, branch
		moveq	#8,d0						; use "SONIC GOT THEM ALL" text
		move.w	#$18,obX(a0)				; shift the all-emeralds heading left 8px
		move.w	#$118,obCard_DisplayX(a0) 	; shift display X by the same amount

	.skip_emeralds:
		move.b	d0,obFrame(a0)				; set frame for 1st object
		bra.w	Card_MoveIn
; ===========================================================================

; ---------------------------------------------------------------------------
; Special Result card position configuration
; ---------------------------------------------------------------------------
		;    x-start,	x-main
SSR_Config:
		dc.w $20,		$120	; "CHAOS EMERALDS"
		dc.w $320,		$120	; SCORE
		dc.w $360,		$120	; RING BONUS
		dc.w $1EC+Widescreen*$40,	$11C	; Oval
	if PerfectBonusEnabled
		dc.w $3A0,		$120	; PERFECT
		dc.w $3E0,		$120	; CONTINUE (Shifted right)
	else
		dc.w $3A0,		$120	; CONTINUE
	endif
; ===========================================================================

; ---------------------------------------------------------------------------
; Special Result data (y-pos, routine, frame)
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
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to initialize the on-screen card
;
; a0 = first piece slot with obSubtype set, a2 = X records, a3 = Y/routine/frame records
; a4 = mappings, d1.w = piece count -1
; d3.w = title card timer (>0), 0 for exit X only (Got), -1 to skip both (SSR)
; ---------------------------------------------------------------------------
Card_InitPieces:
		movea.l	a0,a1							; replace current object with 1st from list

	.loop:
		_move.l	#ScreenCard,obAddr(a1)			; load object address (and clear obRender)
		move.b	obSubtype(a0),obSubtype(a1)
		move.w	(a2)+,d0
		move.w	d0,obX(a1)						; load start x-position
		move.w	(a2)+,obCard_DisplayX(a1)		; load main x-position
		
		move.w	(a3)+,obScreenY(a1)				; load y-position
		move.b	(a3)+,obRoutine(a1)				; move-in routine
		move.b	(a3)+,obFrame(a1)				; set frame number

		move.l	a4,obMap(a1)					; set mappings
		move.w	#make_art_tile(ArtTile_Title_Card,0,1),obGfx(a1)
		move.w	#priority0,obPriority(a1)		; RetroKoH/Devon S3K+ Priority Manager

		tst.w	d3								; was a time or exit value given?
		bmi.s	.next_piece						; if not, branch (SSR card)
		beq.s	.set_exit_x						; if 00, we will only set an exit X (Got card)
		move.b	#$78,obDispWid(a1)
		move.w	d3,obCard_Timer(a1)

	.set_exit_x:
		move.w	d0,obCard_FinalX(a1)			; set to exit toward their starting X

	.next_piece:
		lea		object_size(a1),a1
		dbf		d1,.loop						; repeat for all pieces

		rts
; ===========================================================================

Card_MoveIn:	; Routine 2
		bsr.s	Card_Enter
		bne.w	Card_Display					; if the card is moving, branch
	
	; if the card is in place...
		move.b	obSubtype(a0),d0
		beq.w	Card_Display					; title card holds here until GM_Level starts the wait
		cmpi.b	#CardType_GotThrough,d0			; is this a stage results card?
		beq.w	Got_Arrived						; if yes, branch
		bra.w	SSR_Arrived						; go to SS results card
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to move the card to its target x-position
;
; d0.w = target x-position, d1.w = x-speed
; Z is set if the piece was already at its target
; ---------------------------------------------------------------------------
	
Card_Enter:
		move.w	obCard_DisplayX(a0),d0			; get target moving-in X-position
	if SmoothTitleCards
		move.w	d0,d1							; start from the display X
		sub.w	obX(a0),d1						; calculate difference to current X-position
		bpl.s	.pos							; if the result is non-negative, branch
		neg.w	d1								; otherwise, make it positive

	.pos:
		lsr.w	#3,d1							; divide difference by 8
		addq.w	#1,d1							; set lower cap speed to 1px/frame
	else	; SmoothTitleCards else
		moveq	#16,d1							; set horizontal speed to 16px right
	endif	; SmoothTitleCards end
	; fallthrough
; ---------------------------------------------------------------------------

; ---- Move toward d0 (DisplayX) at speed d1 ---------------------
Card_MoveStep:
		cmp.w	obX(a0),d0						; has item reached the target position?
		beq.s	.at_target						; if yes, branch and stop
		bge.s	.step							; if moving right, branch
		neg.w	d1								; move the opposite way instead

	.step:
		add.w	d1,obX(a0)						; update position
		tst.w	d1								; moving to target position leaves Z clear

	.at_target:
		rts
; ===========================================================================

; For Level Results Cards
; (Frame 4 is the tally piece in v_endcardring. It can be RING BONUS, COOL BONUS, or the oval)
Got_Arrived:
		cmpi.b	#$E,(v_endcardring+obRoutine).w	; has SBZ2 move-out started? (_SBZ2MoveOut)
		beq.s	Card_StartSBZ2MoveOut			; if yes, branch

		cmpi.b	#4,obFrame(a0)					; does this piece control the results tally?
		bne.s	Card_SetResultsHold				; if not, branch
		bra.w	Card_StartResultsWait
; ===========================================================================

; For Special Results Cards
SSR_Arrived:
		cmpi.b	#2,obFrame(a0)					; is this the RING BONUS piece?
		bne.s	Card_SetResultsHold				; if not, branch

		_move.l	#SSRChaos,(v_ssresemeralds+obAddr).w	; load results emerald(s) as RING BONUS arrives
		bra.w	Card_StartResultsWait
; ===========================================================================

Card_SetResultsHold:
		move.b	#$1C,obRoutine(a0)				; this piece has reached its target
		bra.s	Card_Display
; ===========================================================================

Card_ResultsHold:	; Routine $1C
		cmpi.b	#CardType_GotThrough,obSubtype(a0)	; is this the standard level results card?
		bne.s	Card_Display					; if no, branch for SSR (only display)
		cmpi.b	#$E,(v_endcardring+obRoutine).w	; has SBZ2 move-out started?
		bne.s	Card_Display					; if not, branch

Card_StartSBZ2MoveOut:
		move.b	#$E,obRoutine(a0)				; -> _SBZ2MoveOut
		bra.w	Card_SBZ2MoveOut
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to display the on-screen card if it is in range
; ---------------------------------------------------------------------------

Card_Display:
		move.w	obX(a0),d0
		cmpi.w	#$80+320+64,d0
		blo.w	DisplaySprite					; draw if X is below $200
		rts
; ===========================================================================

Card_StartResultsWait:
		move.b	#$12,obRoutine(a0)				; set card to wait for the results tally (_WaitTally)
		move.w	#180,obCard_Timer(a0)			; set time delay to 3 seconds

Card_TitleNameWait:		; Routine 4
Card_Wait:				; Routine 6
Card_WaitFinish:		; Routine 8
Card_WaitSBZ2:			; Routine $C
Card_WaitTally:			; Routine $12
Card_WaitContinue:		; Routine $16
		subq.w	#1,obCard_Timer(a0)				; decrement timer
		bcc.w	DisplaySprite					; render if the timer was nonzero
		clr.w	obCard_Timer(a0)				; restore 0 after the timer wraps to $FFFF

		tst.b	obSubtype(a0)					; is this a title card?
		beq.s	TCard_MoveOut					; if yes, branch
		addq.b	#2,obRoutine(a0)				; the results wait precedes its next state
		bra.w	DisplaySprite
; ===========================================================================

TCard_MoveOut:
		tst.b	obRender(a0)					; is the on-screen flag set?
		bpl.s	TCard_ChangeArt					; if not, branch
		lea		TCard_ChangeArt(pc),a1			; set the routine to call when the exit finishes
		bra.w	Card_Exit
; ===========================================================================

TCard_ChangeArt:
		cmpi.b	#4,obRoutine(a0)				; is this the title name piece (_TitleNameWait)?
		bne.w	DeleteObject					; if not, branch

		moveq	#plcid_Explode,d0
		jsr		(AddPLC).w						; load explosion patterns
		moveq	#0,d0
		move.b	(v_zone).w,d0
		addi.w	#plcid_GHZAnimals,d0
		jsr		(AddPLC).w						; load animal patterns
		bra.w	DeleteObject					; delete after queuing both PLCs
; ===========================================================================

; To-Do: I think we can make this a single function if we alter Special Stage Entry
Card_FinishResults:	; Routine $A
		cmpi.b	#CardType_SpecialResults,obSubtype(a0)	; is this the Special Results?
		beq.s	.restart								; if yes, branch and exit the Special Stage
	; SS already has the next level set, so we can skip this part

	.next_level:
		move.b	(v_zone).w,d0
		andi.w	#7,d0
		lsl.w	#3,d0
		move.b	(v_act).w,d1
		andi.w	#3,d1
		add.w	d1,d1
		add.w	d1,d0						; combine zone/act numbers into single value
		move.w	LevelOrder(pc,d0.w),d0		; load level from level order array
		move.w	d0,(v_zone).w				; set level number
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
		move.b	#id_Special,(v_gamemode).w	; enter the Special Stage with the next level already set
		bra.w	DisplaySprite
; ===========================================================================

	.restart:
		move.b	#1,(f_restart).w			; set level restart flag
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

Card_SBZ2MoveOut:	; Routine $E
		lea		Card_SBZ2_Trigger(pc),a1
; ---------------------------------------------------------------------------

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

		move.w	obCard_FinalX(a0),d0		; move toward origin X
		bsr.w	Card_MoveStep
		beq.s	.finish						; branch if it was already at its destination

	; .checkOffScreen:
		move.w	obX(a0),d0
		cmpi.w	#$80+320+64,d0				; has item moved beyond	$200 on	x-axis?
	; Title Card offscreen display fix (To-Do: Credit who did this?)
		bgt.s	.offscreen					; if yes, branch
		cmpi.w	#$80-64+16,d0				; is the piece still right of $50?
		bgt.w	DisplaySprite				; if yes, display this piece
	; Title Card offscreen display fix end

	.offscreen:
	if ~~SmoothTitleCards
		rts									; fixed-speed pieces keep moving on later updates
	endif

	.finish:
		jmp	(a1)							; run the exit code
; ===========================================================================

Card_SBZ2_Trigger:
		cmpi.b	#4,obFrame(a0)				; is this the tally piece?
		bne.w	DeleteObject				; delete the other pieces
		move.b	#$10,obRoutine(a0)			; use this piece to open the right boundary (_Boundary)
		clr.b	(f_lockctrl).w				; unlock controls
		
	if AmbienceMode
		rts
	else
		move.w	#bgm_FZ,d0
		move.b	d0,(v_lastbgmplayed).w		; store last played music
		jmp		(QueueSound1).w				; play FZ music
	endif
; ===========================================================================

Card_Boundary:	; Routine $10
		addq.w	#2,(v_limitright).w			; extend the right boundary by 2px
		cmpi.w	#$2100,(v_limitright).w		; have we reached the target boundary?
		beq.w	DeleteObject				; if yes, delete
		rts	
; ===========================================================================

Card_Tally:	; Routine $14
		bsr.w	DisplaySprite
		lea		Card_LevelBonuses(pc),a1
		cmpi.b	#CardType_SpecialResults,obSubtype(a0)	; is this a Special results card?
		bne.s	.tally							; if not, branch
		lea		Card_SpecialBonuses(pc),a1

	.tally:
		bsr.w	Card_TallyBonuses
		bne.s	.done							; if bonus tally is not finished, branch
		move.b	#8,obRoutine(a0)				; (_WaitFinish)
		cmpi.b	#CardType_SpecialResults,obSubtype(a0)
		beq.s	.special_done

	if ~~SMSResults
		cmpi.w	#(id_SBZ<<8)+1,(v_zone).w		; is this the SBZ2 ending?
		bne.s	.wait_finish					; if not, branch
		move.b	#$C,obRoutine(a0)				; _WaitSBZ2
	endif	; ~~SMSResults end

	.wait_finish:
		move.w	#180,obCard_Timer(a0)			; wait before finishing results or moving out for SBZ2

	.done:
		rts

	.special_done:
		tst.l	(v_ssrescontinue+obAddr).w		; did SSR_Main create a Continue piece?
		beq.s	.wait_finish					; if not, use the normal finish wait
		move.w	#60,obCard_Timer(a0)			; wait only 60 frames for the Continue jingle
		move.b	#$16,obRoutine(a0)				; _WaitContinue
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
		move.w	(a1)+,d2					; read the next bonus counter address
		beq.s	.award						; if at the end of the list (00), branch
		movea.w	d2,a2						; sign-extend the RAM address into a2
	if SpeedUpScoreTally==2		; Instant Score Tally
		add.w	(a2),d0						; add value to points transfer
		clr.w	(a2)						; clear bonus now that it's added
	elseif SpeedUpScoreTally==1	; Faster Score Tally
		move.w	(a2),d2						; move remaining bonus value to d2
		beq.s	.next						; if bonus counter is empty, branch and check the next one
		cmp.w	d1,d2						; does this bonus fit within the per-frame limit in d1?
		bls.s	.subtract					; if yes, subtract the remainder
		move.w	d1,d2						; cap this bonus at d1

	.subtract:
		add.w	d2,d0						; add decrement to score
		sub.w	d2,(a2)						; subtract from this bonus counter
	else						; Normal Score Tally
		tst.w	(a2)						; is this bonus empty?
		beq.s	.next						; if yes, branch
		add.w	d1,d0						; add decrement to score
		sub.w	d1,(a2)						; subtract from this bonus counter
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
		bne.s	.counting					; branch if either bit is set
		move.w	#sfx_Switch,d0
		jsr		(QueueSound2).w				; play "blip" sound

	.counting:
		moveq	#1,d0						; note that we are still tallying the bonus
		rts

	.finished:
	endif
		move.w	#sfx_Cash,d0
		jsr		(QueueSound2).w				; play "ker-ching" sound
		moveq	#0,d0						; note that bonus tally is finished
		rts
; ===========================================================================

Card_Continue:	; Routine $18
		move.b	#4,(v_ssrescontinue+obFrame).w		; make mini-Sonic sprite appear
		move.b	#$1A,(v_ssrescontinue+obRoutine).w	; switch the Continue piece to _ContinueAnim
		move.w	#sfx_Continue,d0
		jsr		(QueueSound2).w						; play continues jingle
		move.b	#8,obRoutine(a0)					; _WaitFinish
		move.w	#360,obCard_Timer(a0)				; set time delay to 6 seconds
		bra.w	DisplaySprite
; ===========================================================================

Card_ContAni:	; Routine $1A
		moveq	#$F,d0						; SCE Optimization
		and.b	(v_vbla_byte).w,d0			; get bits 0-3 of byte that increments every frame
		bne.w	DisplaySprite				; branch if any bits are set
		bchg	#0,obFrame(a0)				; Sonic moves his foot every 16th frame
		bra.w	DisplaySprite
; ===========================================================================
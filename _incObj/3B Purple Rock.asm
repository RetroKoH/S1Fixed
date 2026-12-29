; ---------------------------------------------------------------------------
; Object 3B - purple rock (GHZ)
; Added a subtype to allow the rock to be broken (like the one in Sonic 2)
; ---------------------------------------------------------------------------
; OST Constants
obRock_SonicAnim:		equ objoff_30		; 1 byte  | Sonic's current animation number
; ---------------------------------------------------------------------------

PurpleRock:
		_move.l	#Rock_Solid,obAddr(a0)
		tst.b	obSubtype(a0)				; is this rock breakable?
		beq.w	.notbreakable				; if not, branch
		_move.l	#Rock_BreakSolid,obAddr(a0)

	.notbreakable:
		move.l	#Map_PRock,obMap(a0)
		move.w	#make_art_tile(ArtTile_GHZ_Purple_Rock,3,0),obGfx(a0)
		move.b	#4,obRender(a0)
		move.b	#$13,obDispWid(a0)
		move.w	#priority4,obPriority(a0)	; RetroKoH/Devon S3K+ Priority Manager
; ---------------------------------------------------------------------------

Rock_BreakSolid:
		move.b	(v_player+obAnim).w,obRock_SonicAnim(a0)	; load Sonic's animation number

Rock_Solid:
		moveq	#27,d1						; width; save 4 cycles - Filter
		moveq	#16,d2						; height (jumping); save 4 cycles - Filter
		moveq	#16,d3						; height (walking); save 4 cycles - Filter
		move.w	obX(a0),d4					; axis position
		bsr.w	SolidObject

		cmp_addr	#Rock_BreakSolid,obAddr(a0),d0		; is this rock breakable?
		bne.s	Rock_Display				; if not, branch

	; Selbi Breakable Rocks
		btst	#staSonicOnObj,obStatus(a0)	; has Sonic landed on the rock?
		beq.s	Rock_Display				; if not, branch
		cmpi.b	#aniID_Roll,obRock_SonicAnim(a0)	; was Sonic in his rolling animation when he landed on the rock?
		bne.s	Rock_Display				; if not, branch. (otherwise, trigger smash now...)

	; set Sonic to rebound from the rock
		bset	#staAir,obStatus(a1)		; set Sonic airborne
		bset	#staSpin,obStatus(a1)		; set Sonic rolling
		bclr	#staOnObj,obStatus(a1)		; clear Sonic's stand-on-object flag
		move.w	#$E07,obHeight(a1)			; Height and Width
		move.b	#aniID_Roll,obAnim(a1)		; make Sonic roll
		move.w	#-$300,obVelY(a1)			; rebound Sonic
		move.b	#2,obRoutine(a1)			; reset Sonic to default routine
		
	; prepare rock for the smashing effect
		bclr	#staSonicOnObj,obStatus(a0)	; removed obSolid
		move.b	#1,obFrame(a0)				; set rock to the frame that has more sprite pieces (looks better)

	; spawn the actual fragments themselves
		obj_addr	#Rock_Fragment			; change to Rock Fragment here (since we don't use routines)
		lea		Rock_Speeds(pc),a4			; load broken fragment speed data
		moveq	#$38,d2						; set initial Y-velocity for fragments to $38
		bsr.w	SmashObject					; smash the rock now (this will also set the routine to 4 for all fragments)
		bra.s	Rock_Fragment				; continue to routine 4

Rock_Display:	; Breakable Rocks end
		offscreen.w	DeleteObject			; ProjectFM S3K Object Manager
		bra.w	RememberState_DisplayOnly	; Clownacy DisplaySprite Fix
; ===========================================================================

Rock_Fragment:
		bsr.w	ObjectFall					; continue to apply gravity to fragment and update positions
		tst.b	obRender(a0)				; is fragment still on screen?
		bpl.w	DeleteObject				; if not, delete it
		bra.w	RememberState_DisplayOnly	; otherwise, continue displaying
; ===========================================================================

Rock_Speeds:
		;		x-speed, y-speed
		dc.w	-$200,	-$200 ; fragment 1
		dc.w	-$100,	-$180 ; fragment 2
		dc.w	$100,	-$180 ; fragment 3
		dc.w	$200,	-$200 ; fragment 4
; ===========================================================================
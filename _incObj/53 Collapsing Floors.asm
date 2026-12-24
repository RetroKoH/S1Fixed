; ---------------------------------------------------------------------------
; Object 53 - collapsing floors	(MZ, SLZ, SBZ)
; ---------------------------------------------------------------------------
; OST Constants
obCFloor_WaitTime:		equ objoff_30		; 2 bytes | time delay for collapsing floor
obCFloor_TouchFlag:		equ objoff_32		; 2 bytes | 1 = Sonic has touched the floor
; ---------------------------------------------------------------------------

CollapseFloor:
		moveq	#0,d0
		move.b	obRoutine(a0),d0
		move.w	CFlo_Index(pc,d0.w),d1
		jmp		CFlo_Index(pc,d1.w)
; ===========================================================================

CFlo_Index:		offsetTable
		offsetTableEntry.w CFlo_Main
		offsetTableEntry.w CFlo_Touch
		offsetTableEntry.w CFlo_Collapse
		offsetTableEntry.w CFlo_WaitFall
		offsetTableEntry.w CFlo_Delete
		offsetTableEntry.w CFlo_WalkOff
; ===========================================================================

CFlo_Main:	; Routine 0
		addq.b	#2,obRoutine(a0)
		move.l	#Map_CFlo,obMap(a0)
		move.w	#make_art_tile(ArtTile_MZ_Block,2,0),obGfx(a0)

		cmpi.b	#id_SLZ,(v_zone).w ; check if level is SLZ
		bne.s	.notSLZ

		; SLZ specific code
		move.w	#make_art_tile(ArtTile_SLZ_Collapsing_Floor,2,0),obGfx(a0)
		addq.b	#2,obFrame(a0)
		bra.s	.continue
; ===========================================================================

	.notSLZ:
		cmpi.b	#id_SBZ,(v_zone).w ; check if level is SBZ
		bne.s	.continue
		move.w	#make_art_tile(ArtTile_SBZ_Collapsing_Floor,2,0),obGfx(a0) ; SBZ specific code


	.continue:
		ori.b	#4,obRender(a0)
		move.w	#priority4,obPriority(a0)	; RetroKoH/Devon S3K+ Priority Manager
		move.b	#7,obCFloor_WaitTime(a0)
		move.b	#$44,obDispWid(a0)
; ---------------------------------------------------------------------------

CFlo_Touch:	; Routine 2
		tst.b	obCFloor_TouchFlag(a0)		; has Sonic touched the	object?
		beq.s	.solid						; if not, branch
		tst.b	obCFloor_WaitTime(a0)		; has time delay reached zero?
		beq.w	CFlo_Fragment				; if yes, branch
		subq.b	#1,obCFloor_WaitTime(a0)	; subtract 1 from time

	.solid:
		moveq	#32,d1						; width; save 4 cycles -- Filter
		bsr.w	PlatformObject				; detect collision & goto CFlo_Collapse next if stood on
		tst.b	obSubtype(a0)				; is subtype over $80?
		bpl.w	RememberState_DisplayOnly	; if not, branch
		btst	#staOnObj,obStatus(a1)
		beq.w	RememberState_DisplayOnly
		bclr	#renXFlip,obRender(a0)
		move.w	obX(a1),d0
		sub.w	obX(a0),d0
		bcc.w	RememberState_DisplayOnly	; branch if Sonic is left of the platform
		bset	#renXFlip,obRender(a0)
		bra.w	RememberState_DisplayOnly
; ===========================================================================

CFlo_Collapse:	; Routine 4
		tst.b	obCFloor_WaitTime(a0)		; has time delay reached zero?
		beq.w	CFlo_Collapse_NoReset			; if yes, branch
		move.b	#1,obCFloor_TouchFlag(a0)	; set object as	"touched"
		subq.b	#1,obCFloor_WaitTime(a0)	; decrement timer
; ---------------------------------------------------------------------------

CFlo_WalkOff:	; Routine $A
		moveq	#32,d1						; width; save 4 cycles -- Filter
		bsr.w	ExitPlatform				; goto CFlo_Touch next if Sonic leaves platform
		move.w	obX(a0),d2
		bsr.w	MvSonicOnPtfm2
		bra.w	RememberState_DisplayOnly
; End of function CFlo_WalkOff
; ===========================================================================

CFlo_WaitFall:	; Routine 6
		tst.b	obCFloor_WaitTime(a0)		; has time delay reached zero?
		beq.s	CFlo_TimeZero				; if yes, branch
		tst.b	obCFloor_TouchFlag(a0)		; has Sonic touched the	object?
		bne.w	.has_touched				; if yes, branch
		subq.b	#1,obCFloor_WaitTime(a0)	; decrement timer
		bra.w	DisplaySprite
; ===========================================================================

	.has_touched:
		subq.b	#1,obCFloor_WaitTime(a0)	; decrement timer
		bsr.w	CFlo_WalkOff				; check if Sonic leaves platform
		lea		(v_player).w,a1
		btst	#staOnObj,obStatus(a1)		; is Sonic on platform?
		beq.s	.skip_platform				; if not, branch
		tst.b	obCFloor_WaitTime(a0)
		bne.s	.end						; branch if time delay > 0
		andi.b	#~(maskOnObj+maskPush),obStatus(a1)	; Clear OnObj and Push flags ($D7)
		move.b	#aniID_Run,obAnimNext(a1)	; restart Sonic's animation

	.skip_platform:
		clr.b	obCFloor_TouchFlag(a0)
		move.b	#6,obRoutine(a0)			; -> CFlo_WaitFall

	.end:
		rts	
; ===========================================================================

CFlo_TimeZero:
		bsr.w	ObjectFall_YOnly
		tst.b	obRender(a0)				; is object on-screen?
		bpl.w	DeleteObject				; if not, branch
		bra.w	DisplaySprite				; Clownacy DisplaySprite Fix	
; ===========================================================================

CFlo_Delete:	; Routine 8
		bra.w	DeleteObject
; ===========================================================================

; ---------------------------------------------------------------------------
; Disintegration data for collapsing platforms (MZ, SLZ, SBZ).
; Each byte represents a number of frames to wait before the individual
; platform fragment starts falling.
; ---------------------------------------------------------------------------

CFlo_FragTiming_Swipe: ; 8 fragments, going left to right (unused)
		dc.b $1E, $16, $0E, $06
		dc.b $1A, $12, $0A, $02
		even

CFlo_FragTiming_Shuffle: ; 8 fragments, shuffled order
		dc.b $16, $1E, $1A, $12
		dc.b $06, $0E, $0A, $02
		even
; ===========================================================================

CFlo_Fragment:
		clr.b	obCFloor_TouchFlag(a0)		; reset collapsing flag

CFlo_Collapse_NoReset:
		; After looking through all object layouts, it appears that type A (swipe)
		; is never used anywhere in the game. The developers probably preferred
		; the visual flair of type B (shuffled) and ended up using it everywhere.
		lea		CFlo_FragTiming_Swipe(pc),a4	; use left-to-right collapse data by default
		btst	#0,obSubtype(a0)				; is least significant bit in subtype set?
		beq.s	.setupFrag						; if not, branch
		lea		CFlo_FragTiming_Shuffle(pc),a4	; use shuffled collapse data instead

	.setupFrag:
		moveq	#7,d1						; fragmentate floor into 8 pieces
		addq.b	#1,obFrame(a0)				; advance to next frame which consists of 8 sprite pieces
; fallthrough to CollapseObject
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to	make a platform collapse (GHZ ledge [Obj1A] and floors [Obj53])
; ---------------------------------------------------------------------------

CollapseObject:
		moveq	#0,d0
		move.b	obFrame(a0),d0
		add.w	d0,d0
		movea.l	obMap(a0),a3
		adda.w	(a3,d0.w),a3
		; S2 BuildSprites
	; This is actually where we set the number of fragments to be created.
	; The original game set it in the object code itself.
		move.w	(a3)+,d1						; amount of pieces the frame consists of
		subq.w	#2,d1							; set iterator based on piece count, and decrement for the first part created
		; S2 BuildSprites end
		bset	#renRawMap,obRender(a0)			; fragment is a single sprite part
		_move.l	obAddr(a0),d2					; ++DeltaW change
		move.b	obRender(a0),d3					; ++DeltaW change
		move.w	obGfx(a0),d4					; ++DeltaW addition
		move.w	obPriority(a0),d5				; ++DeltaW addition
		move.b	obDispWid(a0),d6				; ++DeltaW addition

	; RetroKoH Mass Object Load Optimization; Built off of Spirituinsanum's Ring Loss Optimization
	; Init the first fragment right away (which is already created)
		move.b	#6,obRoutine(a0)
		move.l	a3,obMap(a0)					; Set appropriate mapping
		move.b	(a4)+,obLedge_WaitTime(a0)

	; Here we begin what's replacing SingleObjLoad.
	; Slight improvement by Malachi
		lea		(v_lvlobjspace-object_size).w,a1
		move.w	#v_lvlobjcount,d0

.loop:
	; REMOVE FindFreeObj. It's the routine that causes such slowdown
		lea		object_size(a1),a1
		tst.l	obAddr(a1)					; is object RAM	slot empty?
		dbeq	d0,.loop					; Branch correction again.
		bne.s	.endloop					; We're moving this line here.

.loadfrag:
	; Create fragment object
		move.b	#6,obRoutine(a1)
		_move.l	d2,obAddr(a1)						; Obj1A or Obj53
		addq.w	#6,a3							; Set to next mapping.
		move.l	a3,obMap(a1)					; Set appropriate mapping
		move.b	d3,obRender(a1)					; Set render flags accordingly
		move.w	obX(a0),obX(a1)					; match position
		move.w	obY(a0),obY(a1)
		move.w	d4,obGfx(a1)
		move.w	d5,obPriority(a1)				; RetroKoH/Devon S3K+ Priority Manager
		move.b	d6,obDispWid(a1)
		move.b	(a4)+,obLedge_WaitTime(a1)
		bsr.w	DisplaySprite1
		subq.w	#1,d0							; account for the slot just used
		bmi.s	.endloop						; stop if there are no slots left to scan
		dbf		d1,.loop						; repeat for number of fragments (space permitting)

.endloop:
	; Mass Object Load Optimization End
		bsr.w	DisplaySprite
		move.w	#sfx_Collapse,d0
		jmp		(QueueSound2).w			; play collapsing sound
; ===========================================================================
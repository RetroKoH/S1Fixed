; ---------------------------------------------------------------------------
; Object 17 - helix of spikes on a pole	(GHZ)
; Adapted an optimized version from S1: Sonic Clean Engine
;
; spawned by:
;	ObjPos_GHZ3
;
; subtypes:
;	%00000NNN
;	NNN - number of spikes (max $7)
;
; Setting with XFlip sets the helix in reverse
; Plans to add future functionality: (Top AND Bottom collision, Frame Offsets, Aligned Frames)
; Aligned frames will come with variable hitboxes
; ---------------------------------------------------------------------------
; OST Constants
obHel_OffsetX:			equ objoff_30		; 2 bytes | x-offset amount to ensure proper rendering
obHel_StartX:			equ objoff_32		; 2 bytes | starting X-axis offset position (obX+OffsetX)
obHel_Frame:			equ objoff_34		; 1 byte  | animation frame; synced to v_ani0_frame
obHel_ChildObj:			equ objoff_3E		; 2 bytes | pointer to the helix subsprite object
; ---------------------------------------------------------------------------

Helix_Sub:		; child sprite objects only need to be drawn
		move.w	#priority3,d0				; RetroKoH/Devon S3K+ Priority Manager
		bra.w	DisplaySprite2				; Display sprites
; ===========================================================================

Helix:
		moveq	#0,d0
		move.b	obRoutine(a0),d0
		move.w	Hel_Index(pc,d0.w),d1
		jmp		Hel_Index(pc,d1.w)
; ===========================================================================

Hel_Index:		offsetTable
		offsetTableEntry.w Hel_Main
		offsetTableEntry.w Hel_Action
		offsetTableEntry.w Hel_Delete
; ===========================================================================
; Number of spikes determines our offset.
; These are byte values, but we use words to avoid repeatedly clearing d0
Hel_XOffsets:
		dc.b	8, $10, $18, $20, $28, $30, $38, $40
; ===========================================================================

Hel_Main:	; Routine 0
		addq.b	#2,obRoutine(a0)
		move.l	#Map_Hel,obMap(a0)
		move.w	#make_art_tile(ArtTile_GHZ_Spike_Pole,2,0),obGfx(a0)
		move.b	#$80,obDispWid(a0)
		move.b	#4,obRender(a0)
		move.w	#priority3,obPriority(a0)	; RetroKoH/Devon S3K+ Priority Manager
		move.w	#$1004,obColHeight(a0)		; Collision Hitbox (16x4)
		move.b	#colHarmful,obColType(a0)	; make object harmful
		move.w	obX(a0),obHel_StartX(a0)	; save xpos
		andi.b	#7,obSubtype(a0)			; cap at 8 spikes
		moveq	#0,d0
		move.b	obSubtype(a0),d0
		move.b	Hel_XOffsets(pc,d0.w),d0	; number of spikes determines the x-offset applied
		move.w	d0,obHel_OffsetX(a0)
		addi.w	d0,obHel_StartX(a0)
; ---------------------------------------------------------------------------

Hel_MakeSubsprite:
		bsr.w	FindFreeObj
		bne.w	State_OffScreen
		_move.l	#Helix_Sub,obAddr(a1)		; load sub-sprite object
		move.w	obX(a0),obX(a1)
		move.w	obY(a0),obY(a1)
		move.l	obMap(a0),obMap(a1)
		move.w	obGfx(a0),obGfx(a1)
		move.b	obRender(a0),obRender(a1)
		bset	#renMultiDraw,obRender(a1)	; multi-draw (sub-sprites) flag
		move.b	#$40,mainspr_width(a1)

		; load log spikes, # based on subtype (up to 8)
		moveq	#0,d1
		moveq	#0,d4
		move.b	obSubtype(a0),d1
		move.b	d1,d4						; loop iterator
		addq.b	#1,d1						; subsprite count
		move.b	d1,mainspr_childsprites(a1)
		lea		subspr_posdata(a1),a2		; starting address for subsprite position data
		move.w	obX(a1),d2
		move.w	obY(a1),d3

	.loop:
		move.w	d2,(a2)+					; sub?_x_pos
		move.w	d3,(a2)+					; sub?_y_pos
		addi.w	#$10,d2						; width of a spike, x_pos for next spike
		dbf		d4,.loop					; repeat for d4 spikes

	.done:
		move.b	#-1,mainspr_mapframe(a1)	; don't render the "main frame"
		move.b	#$FF,obHel_Frame(a0)		; force frame refresh on init
		
		move.w	obHel_OffsetX(a0),d0
		addi.w	d0,obX(a1)					; x-offset from above (still in d0)
		move.w	a1,obHel_ChildObj(a0)		; pointer to subsprite object
	; Spiked Log Helix is finished
; ---------------------------------------------------------------------------

Hel_Action:		; Routine 2
		moveq	#0,d0
		move.b	(v_ani0_frame).w,d0
		btst	#staFlipX,obStatus(a0)		; is this log helix reversed?
		beq.s	.notReversed				; if not, branch
		neg.b	d0							; negate frame value
		andi.b	#7,d0						; wrap value to get reversed frame

	.notReversed:
	; Fixed errors where a1 and d1 weren't set BEFORE the frame change check, leading to erroneous behavior
	; in .collisionCheck on step frames where the sprite frame changed
		movea.w	obHel_ChildObj(a0),a1		; set a1 BEFORE frame change check
		cmp.b	obHel_Frame(a0),d0			; has sync animation changed?
		beq.s	.collisionCheck				; if not, branch
	
		move.b	d0,obHel_Frame(a0)			; update log frame
		move.w	d0,d1						; copy log frame to d1, d0 is used later for collision
		lsl.w	#3,d1						; get frame table offset
		lea		Hel_SpikeFrames(pc,d1.w),a2
		move.l	(a2)+,subspr_frames(a1)		; set spike frames across the log
		move.l	(a2),subspr_frames+4(a1)

	.collisionCheck:
		; collision move
		neg.b	d0							; change direction of movement
		andi.w	#7,d0						; max spikes (set directly instead of via d1)
		cmp.b	obSubtype(a0),d0			; is the spike log to short to display a "high frame" right now?
		bhi.s	.chkdel						; if yes, branch and don't register any collision
		lsl.w	#4,d0						; +16 pixels
		add.w	sub2_x_pos(a1),d0			; get spike pole spikes xpos
		move.w	d0,obX(a0)					; set collision xpos

		; set collision IF spike frame is available
		lea		(v_col_response_list).w,a1
		cmpi.w	#$7E,(a1)					; Is list full?
		bhs.s	.chkdel						; If so, return
		addq.w	#2,(a1)						; Count this new entry
		adda.w	(a1),a1						; Offset into right area of list
		move.w	a0,(a1)						; Store RAM address in list

	.chkdel:
		offscreen.s	Hel_Delete,obHel_StartX(a0)	; ProjectFM S3K Objects Manager
		rts
; ===========================================================================

Hel_SpikeFrames:
		dc.b	0, 1, 2, 3, 4, 5, 6, 7
		dc.b	1, 2, 3, 4, 5, 6, 7, 0
		dc.b	2, 3, 4, 5, 6, 7, 0, 1
		dc.b	3, 4, 5, 6, 7, 0, 1, 2
		dc.b	4, 5, 6, 7, 0, 1, 2, 3
		dc.b	5, 6, 7, 0, 1, 2, 3, 4
		dc.b	6, 7, 0, 1, 2, 3, 4, 5
		dc.b	7, 0, 1, 2, 3, 4, 5, 6
; ===========================================================================

Hel_Delete:	; Routine 4
		movea.w	obHel_ChildObj(a0),a1		; a1=object
		bsr.w	DeleteChild
		bra.w	DeleteObject
; ===========================================================================

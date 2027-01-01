
	if SevenEmeralds
emldCount: = 7
	else
emldCount: = 6
	endif

; ---------------------------------------------------------------------------
; Subroutine to	show the special stage layout
; ---------------------------------------------------------------------------

SS_ShowLayout:
		move.w	d7,-(sp)						; backup remaining sprites from BuildSprites_Objects (which is called before SS_ShowLayout)
		bsr.w	SS_AnimateBlocks				; animate walls, rings, and other blocks
		bsr.w	SS_ExecuteAnimationQueue		; animate queued events for touched blocks
; ---------------------------------------------------------------------------

	; --- Calculate the rotated position of the layout grid ---
		move.b	(v_ssangle).w,d0				; get current angle of the special stage rotation

	if ~~SmoothSpecialStages	; Cinossu Smooth Special Stages
		andi.b	#$FC,d0							; round down angle to nearest 4 (disable this line for smoother rotation)
	endif						; Smooth Special Stages End

		jsr		(CalcSine).w					; convert to sine/cosine
		move.w	d0,d4							; backup sine result
		move.w	d1,d5							; backup cosine result
		muls.w	#ss_blocksize,d4				; d4 = X-rotation delta after each cell
		muls.w	#ss_blocksize,d5				; d5 = Y-rotation delta after each cell
		asl.l	#8,d4					; shift up a byte
		asl.l	#8,d5					; shift up a byte
		movea.l	d5,a2					; backup cosine delta
		movea.l	d4,a3					; backup sine delta

		move.w	d1,d2					; backup cosine result
		muls.w	#-ss_blocksize*ss_matrixsize,d2		; multiply by negative row width
		asl.l	#8,d2					; shift up a byte
		sub.l	d4,d2					; d2 = X-position delta after each row
		move.w	d0,d3					; backup sine result
		muls.w	#-ss_blocksize*ss_matrixsize,d3		; multiply by negative row width
		asl.l	#8,d3					; shift up a byte
		add.l	d5,d3					; d3 = Y-position delta after each row
		move.w	(sp)+,d7				; restore number of remaining sprites
		movem.l	d2-d3,-(sp)				; backup row deltas

		moveq	#0,d2
		move.w	(v_screenposx).w,d2				; get current camera X-position
		divu.w	#ss_blocksize,d2				; divide camera X-position by block size
		swap	d2								; get remainder (modulo part)
		neg.w	d2								; make remainder negative
		addi.w	#-(ss_matrixsize-1)*ss_blocksize/2,d2	; d2 = base X-offset for all cells (-$B4)

		moveq	#0,d3
		move.w	(v_screenposy).w,d3				; get current camera Y-position
		divu.w	#ss_blocksize,d3				; divide camera X-position by block size
		swap	d3								; get remainder (modulo part)
		neg.w	d3								; make remainder negative
		addi.w	#-(ss_matrixsize-1)*ss_blocksize/2,d3	; d3 = base Y-offset for all cells (-$B4)

		movem.w	d0-d1,-(sp)						; backup sine and cosine a second time
		neg.w	d0								; negate sine for X-rotation term
		muls.w	d2,d1							; X * cos
		muls.w	d3,d0							; Y * -sin
		move.l	d0,d6							; copy
		add.l	d1,d6							; d6 = rotated X-position
		movem.w	(sp)+,d0-d1						; restore sine and cosine
		muls.w	d2,d0							; X * sin
		muls.w	d3,d1							; Y * cos
		add.l	d0,d1							; d1 = rotated Y-position
		move.l	d6,d3					; d3 = rotated X-position
		move.l	d1,d6					; d6 = rotated Y-position
		asl.l	#8,d3					; shift up a byte
		asl.l	#8,d6					; shift up a byte
		addi.l	#(128+(screen_width/2))<<16,d3	; convert to sprite X-position
		addi.l	#(128+(screen_height/2))<<16,d6	; convert to sprite Y-position

	; --- Insert block types into rotated grid and render them as sprites ---
		lea		(v_ram_start).l,a0				; v_ss_layout

		moveq	#0,d0
		move.w	(v_screenposy).w,d0				; get current camera Y-position
		divu.w	#ss_blocksize,d0				; divide camera Y-position by block size
		mulu.w	#ss_layout_rowlength,d0			; multiply by length of rows
		adda.l	d0,a0							; a0 = first row to be rendered

		moveq	#0,d0
		move.w	(v_screenposx).w,d0				; get current camera X-position
		divu.w	#ss_blocksize,d0				; divide camera X-position by block size
		adda.w	d0,a0							; a0 = first row and cell to be rendered
	if Widescreen
		lea	-(ss_layout_rowlength+1)*3(a0),a0	; start three rows and cells earlier
	else
		lea	-(ss_layout_rowlength+1)*2(a0),a0	; start two rows and cells earlier
	endif

		lea	-(ss_layout_rowlength+1)*2(a0),a0	; start two rows and cells earlier
		lea	(v_ss_spritesettings).l,a5			; load block definitions array
		move.w	#ss_matrixsize-1,-(sp)			; render 16 rows

	.loopAllRows:
		lea	ss_matrixsize(a0),a4				; render 16 blocks per row

	.loopRow:
		move.b	(a0)+,d2						; get next block ID
		beq.s	.nextblock						; if it's a blank block, branch
		cmpi.b	#SSBlock_GlassAni4,d2			; is block ID greater than the last possible one?
		bhi.s	.nextblock						; if yes, the ID is invalid. Render empty block instead

		move.l	d3,d0							; get rotated X-position for this cell
		swap	d0								; d0 = sprite X-position
		cmpi.w	#128-16,d0						; is sprite offscreen to the left?
		blo.s	.nextblock						; if yes, skip drawing
		cmpi.w	#128+screen_width+16,d0			; is sprite offscreen to the right?
		bhs.s	.nextblock						; if yes, skip drawing

		move.l	d6,d1							; get rotated Y-position for this cell
		swap	d1								; d1 = sprite Y-position
		cmpi.w	#128-16,d1						; is sprite offscreen to the top?
		blo.s	.nextblock						; if yes, skip drawing
		cmpi.w	#128+screen_height+16,d1		; is sprite offscreen to the bottom?
		bhs.s	.nextblock						; if yes, skip drawing

; .drawBlock:
		tst.w	d7								; check sprite limit (Mega Drive can only handle 80 at a time)
		bmi.s	.end							; if all sprite slots are taken up, skip drawing

		ext.w	d2								; extend block ID to word
		lsl.w	#3,d2							; multiply by 8 bytes per entry
		movea.l	(a5,d2.w),a1					; get mappings pointer (the block's equivalent of an object's obMap)
		move.w	4(a5,d2.w),d4					; get frame ID (the block's equivalent of an object's obFrame)
		add.w	d4,d4							; double for word-based indexing
		adda.w	(a1,d4.w),a1					; get mappings for current frame
		move.w	6(a5,d2.w),d5					; get art tile / VRAM settings
		; S2 BuildSprites Change
		move.w	(a1)+,d4						; number of sprite pieces (S3K BuildSprites: loading .w, so no need to clear d4)
		subq.w	#1,d4							; subtract 1 for dbf (S2 BuildSprites Change .b > .w)
		; S2 BuildSprites End
		bmi.s	.nextblock						; if result underflowed, this is was blank frame mapping, branch
		jsr		(BuildSpr_Normal).l				; write data from sprite pieces to buffer (never flipped)

	.nextblock:
		add.l	a2,d3							; increase Y-position by cosine Y-delta for next cell
		add.l	a3,d6							; increase Y-position by sine X-delta for next cell
		cmpa.l	a4,a0							; has the end of the row been reached?
		bne.s	.loopRow						; loop until all blocks in row have been rendered
		add.l	2(sp),d3						; add X-position delta for next row
		add.l	6(sp),d6						; add Y-position delta for next row

		lea		ss_layout_rowlength-ss_matrixsize(a0),a0	; advance to the next row in the layout
		subq.w	#1,(sp)							; decrement row counter
		bpl.s	.loopAllRows					; loop until all rows were rendered

	.end:
		lea		10(sp),sp						; restore stack pointer
		jmp		(BuildSprites_Finish).l
; End of function SS_ShowLayout
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to	animate	walls and rings	in the special stage
; ---------------------------------------------------------------------------

; SS_AniWallsRings:
SS_AnimateBlocks:
	if ~~DynamicSpecialStageWalls
	; --- Rotate square walls ---
		lea		((v_ss_spritesettings+$C)&$FFFFFF).l,a1	; load sprite settings array, skip blank and target frame ID (word, +5-1)
		moveq	#0,d0
		move.b	(v_ssangle).w,d0					; get current rotation angle
		lsr.b	#2,d0								; divide by 4 (walls are snapped to multiples of 4 degrees)
		andi.w	#$F,d0								; limit to 16 rotations
		beq.s	.straight							; is this a straight frame? if yes, branch (frame 0)
		moveq	#1,d0								; force to frame 1 for angled walls

	.straight:	
		moveq	#SSBlock_GreenWall+7,d1				; rotate all wall blocks (id_SS_WallGreen_8 = last one = $24)

	.wall_loop:
		move.w	d0,(a1)								; set new frame ID to rotated one
		addq.w	#8,a1								; advance to next wall sprite setting
		dbf		d1,.wall_loop						; loop until all walls have been rotated
	endif	; DynamicSpecialStageWalls end

	; --- Animate rings (8 frames) ---
		lea		((v_ss_spritesettings+5)&$FFFFFF).l,a1	; frame id of first sprite (it's blank, but that doesn't matter)
		subq.b	#1,(v_ani1_time).w					; decrement delay until ring animation needs to update
		bpl.s	.updateRingFrame					; if time remains, branch
		move.b	#3,(v_ani1_time).w					; reset timer (Smooth Rings: #7 -> #3)
		addq.b	#1,(v_ani1_frame).w					; increment frame ID
		andi.b	#7,(v_ani1_frame).w					; wrap around every 8 frames (Smooth Rings)

	.updateRingFrame:
	; $1D0(a1) no longer gets set. We only use one frame for spinning rings (LoadSSRingFrame).
	
	; --- Animate various other blocks (2 frames) ---
		subq.b	#1,(v_ani2_time).w					; decrement delay until frames need to update
		bpl.s	.updateAlternatingFrames			; if time remains, branch
		move.b	#7,(v_ani2_time).w					; reset delay
		addq.b	#1,(v_ani2_frame).w					; advance frame ID
		andi.b	#1,(v_ani2_frame).w					; alternate between only two frames (0/1)

	.updateAlternatingFrames:
		move.b	(v_ani2_frame).w,d0					; get current alternating frame ID
		move.b	d0,8*SSBlock_GOAL(a1)				; animate goal blocks
		move.b	d0,8*SSBlock_GhostSolid(a1)			; animate red/white blocks
		move.b	d0,8*SSBlock_UP(a1)					; animate UP blocks
		move.b	d0,8*SSBlock_DOWN(a1)				; animate DOWN blocks
		move.b	d0,8*SSBlock_Emld1(a1)				; animate emerald 1 (blue)
		move.b	d0,8*SSBlock_Emld2(a1)				; animate emerald 2 (yellow)
		move.b	d0,8*SSBlock_Emld3(a1)				; animate emerald 3 (pink)
		move.b	d0,8*SSBlock_Emld4(a1)				; animate emerald 4 (green)
		move.b	d0,8*SSBlock_Emld5(a1)				; animate emerald 5 (red)
		move.b	d0,8*SSBlock_Emld6(a1)				; animate emerald 6 (grey)
	if SevenEmeralds
		move.b	d0,8*SSBlock_Emld7(a1)				; animate emerald 7 (cyan)
	endif

	; --- Animate glass blocks (8 frames) ---
		subq.b	#1,(v_ani3_time).w					; decrement delay until glass frames needs to update
		bpl.s	.updateGlassFrames					; if time remains, branch
		move.b	#4,(v_ani3_time).w					; reset delay
		addq.b	#1,(v_ani3_frame).w					; advance frame ID
		andi.b	#3,(v_ani3_frame).w					; wrap around every 4 frames

	.updateGlassFrames:
		move.b	(v_ani3_frame).w,d0					; get current glass frame ID
		move.b	d0,8*SSBlock_Glass1(a1)				; update glass block 1 (blue)
		move.b	d0,8*SSBlock_Glass2(a1)				; update glass block 2 (green)
		move.b	d0,8*SSBlock_Glass3(a1)				; update glass block 3 (yellow)
		move.b	d0,8*SSBlock_Glass4(a1)				; update glass block 4 (pink)

	; ---  Animate wall palette cycle (unlike the other animations above, this affects VRAM settings instead of frame ID) ---
		subq.b	#1,(v_ani0_time).w					; decrement delay until wall palettes need to update
		bpl.s	.updateWallPalettes					; if time remains, branch
		move.b	#7,(v_ani0_time).w					; reset delay
		subq.b	#1,(v_ani0_frame).w					; advance frame ID (backwards)
		andi.b	#7,(v_ani0_frame).w					; wrap around every 8 frames

	.updateWallPalettes:
		lea		((v_ss_spritesettings+$16)&$FFFFFF).l,a1	; start with tile id of 2nd wall sprite
		lea		SS_Wall_Palettes_VRAM(pc),a0		; load wall VRAM settings, containing the palette line bits
		moveq	#0,d0
		move.b	(v_ani0_frame).w,d0					; get current frame
		add.w	d0,d0								; double for word-based indexing
		adda.w	d0,a0								; jump to current start in VRAM settings array (HAME: Replace lea instruction)

	rept 4	; Repeated four times to account for the four sets of walls (blue, yellow, green, pink)
		move.w	$0(a0),8*0(a1)						; update wall 1
		move.w	$2(a0),8*1(a1)						; update wall 2
		move.w	$4(a0),8*2(a1)						; update wall 3
		move.w	$6(a0),8*3(a1)						; update wall 4
		move.w	$8(a0),8*4(a1)						; update wall 5
		move.w	$A(a0),8*5(a1)						; update wall 6
		move.w	$C(a0),8*6(a1)						; update wall 7
		move.w	$E(a0),8*7(a1)						; update wall 8

		adda.w	#2*$10,a0							; advance to next set of VRAM settings for next wall set
		adda.w	#8*9,a1								; advance to next set of walls (0 walls are skipped, thus never changing palette)
	endr

		rts	
; End of function SS_AnimateBlocks
; ===========================================================================

; ---------------------------------------------------------------------------
; Palette cycle data for square blocks in Special Stages.
; - Four sets for the four wall types. Each set has same blinking pattern:
;   nBnnnnnB twice (n = normal palette, B = blinking palette)
; - Blinking palette line is the one before the normal one (i.e. -1)
; - All values are technically complete VRAM settings with the art tile,
;   but the only difference between each value is the palette line
; ---------------------------------------------------------------------------

sswallpal: macro paletteline
	set normal, ArtTile_SS_Wall|(paletteline<<13)
	set blink,  ArtTile_SS_Wall|(((paletteline-1)&3)<<13)
	rept 2
		dc.w normal,  blink, normal, normal
		dc.w normal, normal, normal,  blink
	endr
	endm

; SS_WaRiVramSet: SS_Wall_Vram_Settings:
SS_Wall_Palettes_VRAM:
		sswallpal 0	; blue walls
		sswallpal 1	; yellow walls
		sswallpal 2	; green walls
		sswallpal 3	; pink walls
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to	find a free slot in the Special Stage sprite update list,
; used to animate blocks collected/touched by Sonic.
; ---------------------------------------------------------------------------

; SS_RemoveCollectedItem: <-- old misnomer
SS_FindFreeAnimationSlot:
		lea		(v_ss_animations&$FFFFFF).l,a2		; address of sprite update list
		move.w	#(v_ss_animations_end-v_ss_animations)/8-1,d0	; up to $20 slots

	.loop:
		tst.b	(a2)						; is slot free?
		beq.s	.free						; if yes, exit with it
		addq.w	#8,a2						; try next slot
		dbf		d0,.loop

	.free:
		rts									; return with slot in a2
; End of function SS_FindFreeAnimationSlot
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to animate special stage items when you touch them.
; This system uses a buffer of animation events that are added through the
; above SS_FindFreeAnimationSlot subroutine.
; 
; Each slot is 8 bytes in size, broken down like so:
;	0   - animation ID (1-based; zero implies empty slot)
;	1   - (unused)
;	2   - frame delay between animation advancements
;	3   - current index ID in animation script
;	4-7 - RAM location of target block in stage layout
; ---------------------------------------------------------------------------
ss_ani_id:	equ 0
ss_ani_delay:	equ 2
ss_ani_frame:	equ 3
ss_ani_block:	equ 4
; ---------------------------------------------------------------------------

; SS_AniItems:
SS_ExecuteAnimationQueue:
		lea		(v_ss_animations&$FFFFFF).l,a0		; address of sprite update list
		move.w	#(v_ss_animations_end-v_ss_animations)/8-1,d7	; up to $20 slots

	.loop:
		moveq	#0,d0
		move.b	(a0),d0						; get potential animation event
		beq.s	.nextslot					; if slot has none, branch
		lsl.w	#2,d0						; multiply ID by 4 for long-based indexing
		movea.l	SS_AniIndex-4(pc,d0.w),a1	; get animation entry in jump table (-4 because these IDs are 1-based)
		jsr		(a1)						; execute animation and return

	.nextslot:
		addq.w	#8,a0						; go to next animation event slot
		dbf		d7,.loop					; loop until all event slots were checked

		rts
; End of function SS_ExecuteAnimationQueue
; ===========================================================================

SS_AniIndex:
		dc.l SS_AniRingSparks				; 1
		dc.l SS_AniBumper					; 2
		dc.l SS_Ani1Up						; 3
		dc.l SS_AniReverse					; 4
		dc.l SS_AniEmeraldSparks			; 5
		dc.l SS_AniGlassBlock				; 6
; ===========================================================================

SS_AniRingSparks:
		subq.b	#1,2(a0)					; decrement timer until next animation advancement
		bpl.s	.return						; if time remains, branch
		move.b	#5,2(a0)					; reset delay

		moveq	#0,d0
		move.b	3(a0),d0					; get current frame index in animation script
		addq.b	#1,3(a0)					; advance to next frame index
		movea.l	4(a0),a1					; get location of block in RAM
		move.b	SS_AniRingData(pc,d0.w),d0	; retrieve new block ID from animation script
		move.b	d0,(a1)						; update block in layout
		bne.s	.return						; if animation isn't finished, branch

		clr.l	(a0)						; clear animation event slot
		clr.l	4(a0)

	.return:
		rts	
; ===========================================================================

SS_AniRingData:
		dc.b SSBlock_RingSparkle1, SSBlock_RingSparkle2, SSBlock_RingSparkle3, SSBlock_RingSparkle4, 0
		even
; ===========================================================================

SS_AniBumper:
		subq.b	#1,2(a0)					; decrement timer until next animation advancement
		bpl.s	.return						; if time remains, branch
		move.b	#7,2(a0)					; reset delay

		moveq	#0,d0
		move.b	3(a0),d0					; get current frame index in animation script
		addq.b	#1,3(a0)					; advance to next frame index
		movea.l	4(a0),a1					; get location of block in RAM
		move.b	SS_AniBumpData(pc,d0.w),d0	; retrieve new block ID from animation script
		bne.s	.animating					; if animation isn't finished, branch

		clr.l	(a0)						; clear animation event slot
		clr.l	4(a0)

		move.b	#SSBlock_Bumper,(a1)		; reset bumper block to default idle one
		rts	
; ===========================================================================

	.animating:
		move.b	d0,(a1)						; update block in layout

	.return:
		rts	
; ===========================================================================

SS_AniBumpData:
		dc.b SSBlock_BumperHit1, SSBlock_BumperHit2, SSBlock_BumperHit1, SSBlock_BumperHit2, 0
		even
; ===========================================================================

SS_Ani1Up:
		subq.b	#1,2(a0)					; decrement delay until next animation advancement
		bpl.s	.return						; if time remains, branch
		move.b	#5,2(a0)					; reset delay

		moveq	#0,d0
		move.b	3(a0),d0					; get current frame index in animation script
		addq.b	#1,3(a0)					; advance to next frame index
		movea.l	4(a0),a1					; get location of block in RAM
		move.b	SS_Ani1UpData(pc,d0.w),d0	; retrieve new block ID from animation script
		move.b	d0,(a1)						; update block in layout
		bne.s	.return						; if animation isn't finished, branch

		clr.l	(a0)						; clear animation event slot
		clr.l	4(a0)

	if SpecialStagesWithAllEmeralds	; Mercury Special Stages Still Appear With All Emeralds
		move.b	#4,(v_player+obRoutine).w	; advance player routine to end the special stage
	endc	; Special Stages Still Appear With All Emeralds End

	.return:
		rts	
; ===========================================================================

SS_Ani1UpData:
		dc.b SSBlock_ItemSparkle1, SSBlock_ItemSparkle2, SSBlock_ItemSparkle3, SSBlock_ItemSparkle4, 0
		even
; ===========================================================================

SS_AniReverse:
		subq.b	#1,2(a0)					; decrement delay until next animation advancement
		bpl.s	.return						; if time remains, branch
		move.b	#7,2(a0)					; reset delay

		moveq	#0,d0
		move.b	3(a0),d0					; get current frame index in animation script
		addq.b	#1,3(a0)					; advance to next frame index
		movea.l	4(a0),a1					; get location of block in RAM
		move.b	SS_AniRevData(pc,d0.w),d0	; retrieve new block ID from animation script
		bne.s	.animating					; if animation isn't finished, branch

		clr.l	(a0)						; clear animation event slot
		clr.l	4(a0)

		move.b	#SSBlock_R,(a1)				; reset R block to default idle one
		rts	
; ===========================================================================

	.animating:
		move.b	d0,(a1)						; update block in layout

	.return:
		rts	
; ===========================================================================

SS_AniRevData:
		dc.b SSBlock_R, SSBlock_R2, SSBlock_R, SSBlock_R2, 0
		even
; ===========================================================================

SS_AniEmeraldSparks:
		subq.b	#1,2(a0)					; decrement delay until next animation advancement
		bpl.s	.return						; if time remains, branch
		move.b	#5,2(a0)					; reset delay

		moveq	#0,d0
		move.b	3(a0),d0					; get current frame index in animation script
		addq.b	#1,3(a0)					; advance to next frame index
		movea.l	4(a0),a1					; get location of block in RAM
		move.b	SS_AniEmerData(pc,d0.w),d0	; retrieve new block ID from animation script
		move.b	d0,(a1)						; update block in layout
		bne.s	.return						; if animation isn't finished, branch

		clr.l	(a0)						; clear animation event slot
		clr.l	4(a0)

		move.b	#4,(v_player+obRoutine).w	; advance player routine to end the special stage
		move.w	#sfx_SSGoal,d0
		jsr		(QueueSound2).w				; play special stage GOAL sound

	.return:
		rts	
; ===========================================================================
SS_AniEmerData:
		dc.b SSBlock_ItemSparkle1, SSBlock_ItemSparkle2, SSBlock_ItemSparkle3, SSBlock_ItemSparkle4, 0
		even
; ===========================================================================

SS_AniGlassBlock:
		subq.b	#1,2(a0)					; decrement delay until next animation advancement
		bpl.s	.return						; if time remains, branch
		move.b	#1,2(a0)					; reset delay

		moveq	#0,d0
		move.b	3(a0),d0					; get current frame index in animation script
		addq.b	#1,3(a0)					; advance to next frame index
		movea.l	4(a0),a1					; get location of block in RAM
		move.b	SS_AniGlassData(pc,d0.w),d0	; retrieve new block ID from animation script
		move.b	d0,(a1)						; update block in layout
		bne.s	.return						; if animation isn't finished, branch

		move.b	4(a0),(a1)					; update glass with weaker version (see SonicSS_GlassUpdate)

		clr.l	(a0)						; clear animation event slot
		clr.l	4(a0)

	.return:
		rts	
; ===========================================================================
SS_AniGlassData:
		dc.b SSBlock_GlassAni1, SSBlock_GlassAni2, SSBlock_GlassAni3, SSBlock_GlassAni4
		dc.b SSBlock_GlassAni1, SSBlock_GlassAni2, SSBlock_GlassAni3, SSBlock_GlassAni4, 0
		even
; ===========================================================================

; ---------------------------------------------------------------------------
; Special stage	layout pointers
; ---------------------------------------------------------------------------
SS_LayoutIndex:
		dc.l SS_1
		dc.l SS_2
		dc.l SS_3
		dc.l SS_4
		dc.l SS_5
		dc.l SS_6
	if SevenEmeralds
		dc.l SS_7
	endif
		even
; ===========================================================================

; ---------------------------------------------------------------------------
; Special stage start locations
; ---------------------------------------------------------------------------

SS_StartLoc:
		binclude	"startpos/ss1.bin"
		binclude	"startpos/ss2.bin"
		binclude	"startpos/ss3.bin"
		binclude	"startpos/ss4.bin"
		binclude	"startpos/ss5.bin"
		binclude	"startpos/ss6.bin"
	if SevenEmeralds
		binclude	"startpos/ss7.bin"
	endif

	if ((*-SS_StartLoc)/4<>emldCount)&(MOMPASS=1)
		warning "SS_StartLoc does not match expected emerald count!"
	endif

		even
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to	load special stage layout
; ---------------------------------------------------------------------------

SS_Load:
		moveq	#0,d0

	if PerfectBonusEnabled
		move.w	d0,(v_perfectringsleft).w		; clear perfect rings counter
	endif

		move.b	(v_lastspecial).w,d0			; load number of last special stage entered

	if SpecialStageAdvancementMod	; Mercury Special Stage Index Increases Only If Won
		cmpi.b	#emldCount,d0
		bcs.s	SS_FindNextStage				; We don't increment here (This will instead be done in Obj09)
		moveq	#0,d0
		move.b	d0,(v_lastspecial).w			; reset if higher than 6/7 (emldCount)
	else
		addq.b	#1,(v_lastspecial).w			; increment, as we are entering a special stage
		cmpi.b	#emldCount,(v_lastspecial).w
		blo.s	SS_FindNextStage
		clr.b	(v_lastspecial).w				; reset if higher than 6/7 (emldCount)
	endif

SS_FindNextStage:
		cmpi.b	#emldCount,(v_emeralds).w		; do you already have all emeralds?
		beq.s	SS_LoadData						; if yes, load stage anyway
		tst.b	(v_emeralds).w					; get number of already collected emeralds
		beq.s	SS_LoadData						; if no emeralds, skip emerald check and load stage
		lea		(v_emldlist).w,a3				; a3 = bitfield that tells which emeralds we do/don't have (loading to a3 instead of dx saves 4 cycles)

		btst	d0,(a3)							; did you get the emerald? (Using a bitfield saves 8 cycles here)
		beq.s	SS_LoadData						; if not, branch and load the stage
		bra.s	SS_Load							; repeat SS_Load, increase v_lastspecial, try another stage
; ===========================================================================

	if TimeLimitInSpecialStage
; ---------------------------------------------------------------------------
; Time on the clock to start with when Special Stage is entered. Format: $000MSSCC
; NOTE: Times must always end in 00
; ---------------------------------------------------------------------------

Special_TimeLimits:
		dc.b	0, 1, 15, 0		; Stage 1
		dc.b	0, 1, 30, 0		; Stage 2
		dc.b	0, 1, 45, 0		; Stage 3
		dc.b	0, 2, 00, 0		; Stage 4
		dc.b	0, 2, 15, 0		; Stage 5
		dc.b	0, 2, 30, 0		; Stage 6
		dc.b	0, 2, 45, 0		; Stage 7
; ===========================================================================
	endif

; d0 = index of special stage to load
SS_LoadData:
		lsl.w	#2,d0							; multiply by 4 for long-based indexing

	if HUDInSpecialStage
	; --- Set up Special Stage timer ---
		clr.l	(v_time).w						; reset time
		if TimeLimitInSpecialStage
			lea		Special_TimeLimits(pc,d0.w),a1
			move.l	(a1),(v_time).w				; set starting time
		endif	; TimeLimitInSpecialStage end
	endif	; HUDInSpecialStage end

	; --- Load start positions for Sonic ---
		lea		SS_StartLoc(pc,d0.w),a1
		move.w	(a1)+,(v_player+obX).w			; set Sonic's start position
		move.w	(a1)+,(v_player+obY).w

	; --- Decompress Enigma-compressed special stage layout to a temporary buffer ---
		lea		SS_LayoutIndex(pc),a0			; modified command so everything builds properly
		movea.l	(a0,d0.w),a0					; load compressed special stage layout
		lea		(v_sslayout_decompress).l,a1	; set decompression buffer for layout
		move.w	#make_art_tile(ArtTile_SS_Background_Clouds,0,FALSE),d0	; no added art tile settings
		jsr		(EniDec).l						; decompress special stage layout to buffer

	; --- Fully clear target layout buffer ---
		lea		(v_ram_start).l,a1				; set start address of layout RAM
		move.w	#(v_sslayout_decompress-v_sslayout_base)/4-1,d0 ; clear the entire layout buffer

	.clear_layout:
		clr.l	(a1)+							; clear four bytes
		dbf		d0,.clear_layout				; loop until buffer has been cleared (0-$3FFF)

	; --- Copy decompressed layout to the final buffer, inserting $40 bytes of padding per row ($1000 bytes) ---
		lea		(v_sslayout_actual).l,a1		; set target layout destination after padding
		lea		(v_sslayout_decompress).l,a0	; load decompressed layout data
		moveq	#(v_sslayout_end-v_sslayout_actual)/ss_layout_rowlength-1,d1 ; transfer the full layout ($40)

	.loop_row:
		moveq	#$40-1,d2						; set to transfer one row ($40 bytes of actual data)

	.loop_bytes:
	; Real-time layout altering and handling
	if AlteredSpecialStages
		move.b	(a0)+,d0						; load a layout cell into d0
		
		if PerfectBonusEnabled
			cmpi.b	#SSBlock_Ring,d0			; is this cell a ring?
			bne.s	.notring					; if not, branch
			addq.w	#1,(v_perfectringsleft).w	; increment perfect rings counter
			bra.s	.loaditem					; if the next mod is disabled, this will become a nop instead
	
	.notring:
		endif

		if S4SpecialStages
		; S4 Special Stage Mode removes UP, DOWN, and R blocks
			cmpi.b	#SSBlock_UP,d0				; is the cell an UP Block?
			bcs.s	.dontchange
			cmpi.b	#SSBlock_R,d0				; is the cell an R or DOWN Block?
			bhi.s	.dontchange					; if not any of these items, branch
			move.b	#SSBlock_GhostSolid,d0		; else, make a solid mint block
			bra.s	.loaditem					; if the next mod is disabled, this will become a nop instead
	
	.dontchange:
		endif
		
		if SpecialStagesWithAllEmeralds
		; Emeralds are replaced with 1-Ups if already collected
			cmpi.b	#SSBlock_Emld1,d0			; is the cell an emerald?
			bcs.s	.loaditem
			cmpi.b	#SSBlock_EmldLast,d0
			bhi.s	.loaditem
			cmpi.b	#emldCount,(v_emeralds).w	; do you have all the emeralds?
			bne.s	.loaditem					; if not, branch
			move.b	#SSBlock_1Up,d0				; else, make it a 1up
		endif
		
	.loaditem:
		move.b	d0,(a1)+						; load the cell into final layout buffer
	else
		move.b	(a0)+,(a1)+						; transfer one cell to final layout buffer
	endif

		dbf		d2,.loop_bytes					; loop until row has been transferred

		lea		ss_layout_rowlength/2(a1),a1	; advance to next row (skip $40 bytes of padding)
		dbf		d1,.loop_row					; loop for all rows in the layout

	; --- Load all sprite settings from SS_MapIndex into v_ss_spritesettings ---
		lea		(v_ss_spritesettings+8).l,a1		; skip first entry (for block $00 / blank)
		lea		(SS_MapIndex).l,a0						; load block sprite info definitions
		moveq	#(SS_MapIndex_End-SS_MapIndex)/6-1,d1	; load all entries in definitions list

	.loop_map_ptrs:
		move.l	(a0)+,(a1)+						; copy frame ID and mappings pointer
		clr.w	(a1)+							; prepare two empty bytes (upper one remains unused)
		move.b	-4(a0),-1(a1)					; copy frame ID to lower byte
		move.w	(a0)+,(a1)+						; load VRAM settings (palette and art tile)
		dbf		d1,.loop_map_ptrs				; loop until all sprite settings have been loaded

	; --- Fully clear animations processing queue ---
		lea		(v_ss_animations).l,a1			; set start address of animations queue
		move.w	#(v_ss_animations_end-v_ss_animations)/4-1,d1 ; clear the entire queue

	.loop_update_list:
		clr.l	(a1)+							; clear four bytes
		dbf		d1,.loop_update_list			; loop until queue has been cleared

		rts	
; End of function SS_Load
; ===========================================================================

	if DynamicSpecialStageWalls
; Originally by Mercury (ReadySonic); Optimized by DeltaW
SS_LoadWalls:
		moveq	#0,d0
		move.b	(v_ssangle).w,d0				; get the Special Stage angle
		lsr.b	#2,d0							; modify so it can be used as a frame ID
		andi.w	#$F,d0							; mask to a maximum of 16 frames
		cmp.b	(v_ssangleprev).w,d0			; does the modified angle match the recorded value?
		beq.s	.return							; if so, branch
		move.b	d0,(v_ssangleprev).w			; record the modified angle for comparison

		move.l	#KosPM_SSWalls,d1				; load wall art
		lsl.w	#8,d0							; multiply by $200 because...
		add.w	d0,d0							; ...tile_size ($20) * 16 sprites (extra add because lsl 9 doesn't work)
		add.l	d0,d1							; d1 = offset to current wall sprite for angle
		move.w	#ArtTile_SS_Wall*tile_size,d2	; set target VRAM location for wall graphics
		move.w	#16*tile_size/2,d3				; write $10 8x8 tiles
		jmp		(QueueDMATransfer).l			; write tiles to VRAM
		
	.return:
		rts
; End of function SS_LoadWalls
; ===========================================================================
	endif	; DynamicSpecialStageWalls end

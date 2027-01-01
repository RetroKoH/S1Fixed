; ---------------------------------------------------------------------------
; Subroutine to initialize the sprite table
; ---------------------------------------------------------------------------

Init_SpriteTable:
		lea		(v_spritetablebuffer).w,a1
		moveq	#0,d0
		moveq	#1,d1
		moveq	#sprites_max-1,d2

	.loop:
		move.w	d0,(a1)
		move.b	d1,3(a1)
		addq.w	#1,d1
		addq.w	#8,a1
		dbf		d2,.loop
		move.b	d0,-5(a1)
		rts
; End of function Init_SpriteTable
; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to convert mappings (etc) into proper Mega Drive sprites
; and queue them into a linked sprite buffer table (transferred in VBlank).
;
; Ported from S3K by DeltaW
; ---------------------------------------------------------------------------

; Render_Sprites:
BuildSprites:
		bsr.s	BuildSprites_Objects

BuildSprites_Finish:
		move.w	d7,d6
		bmi.s	.full
		moveq	#0,d0

	.hideSprites:
		move.w	d0,(a6)
		addq.w	#8,a6
		dbf		d7,.hideSprites

	.full:
		subi.w	#$4F,d6
		neg.w	d6
		move.b	d6,(v_spritecount).w
		rts
; End of function BuildSprites
; ===========================================================================

BuildSprites_Objects:
		moveq	#sprites_max-1,d7
		moveq	#0,d6
		lea		(v_spritequeue).w,a5
		lea		(v_screenposx).w,a3
		lea		(v_spritetablebuffer).w,a6
	; RetroKoH S2 HUD Manager
		tst.b	(f_levelstarted).w			; is HUD/Ring rendering on?
		ble.s	.priorityLoop				; value is negative during the credits sequence
		bsr.w	BuildHUD					; build during gameplay and demos, not during the credits
	; S2 HUD Manager End

	.priorityLoop:
	; RetroKoH S3K Rings Manager
		cmpa.l	#priority2,a5				; is sprite priority layer 2 up next for rendering?
		bne.s	.noRings					; if not, branch
		tst.b	(f_levelstarted).w			; are rings even meant to get rendered?
		beq.s	.noRings					; if not, branch
		bsr.w	BuildRings					; render ring sprites

	.noRings:
	; S3K Rings Manager End
		tst.w	(a5)						; are there objects left to draw in current priority layer?
		beq.w	.nextPriority				; if not, go to next priority layer
		lea		2(a5),a4

	.objectLoop:
		movea.w	(a4)+,a0					; load object's address in RAM
		tst.l	obAddr(a0)					; has an object been queued for display but deleted?
		beq.w	.skipObject					; if yes, skip (this appears to be an effort to fix display-and-delete bugs)
		andi.b	#$7F,obRender(a0)			; clear on-screen flag
		move.b	obRender(a0),d6
		move.w	obX(a0),d0
		move.w	obY(a0),d1
		btst	#renMultiDraw,d6			; is the multi-draw/sub-sprites flag set?
		bne.w	.multiDraw					; if it is, branch
		btst	#renRelative,d6				; is this to be positioned by screen coordinates?
		beq.s	.screenCoords				; if it is, branch

	; --- Screen bounds check for X-position ---
		moveq	#0,d2
		move.b	obDispWid(a0),d2			; get display width
		sub.w	(a3),d0						; subtract camera X-position
	if Widescreen
		addi.w	#screen_margin,d0			; add screen margin
	endif
		move.w	d0,d3
		add.w	d2,d3						; is the object right edge to the left of the screen?
		bmi.w	.skipObject					; if it is, branch
		move.w	d0,d3
		sub.w	d2,d3
		cmpi.w	#screen_width,d3			; is the object left edge to the right of the screen?
		bge.s	.skipObject					; if it is, branch
		addi.w	#128-screen_margin,d0		; add VDP sprite start (default: 128px)

	; --- Screen bounds check for Y-position ---
		moveq	#32,d2						; assumed height = 32px ($20)
		btst	#renUseHeight,d6			; is custom height flag set?
		beq.s	.assumeHeight				; if not, assume height instead
		move.b	obHeight(a0),d2				; use custom height

	.assumeHeight:
		sub.w	4(a3),d1					; subtract camera Y-position
		add.w	d2,d1
		andi.w	#LevelYWrapMask,d1			; wrap vertically (should I use wrap_y_distance macro?)
		move.w	d2,d3
		add.w	d2,d2
		addi.w	#224,d2
		cmp.w	d2,d1
		bhs.s	.skipObject					; if the object is below the screen
		addi.w	#128,d1						; add VDP sprite start
		sub.w	d3,d1
		bra.s	.drawObject
; ---------------------------------------------------------------------------

	.screenCoords:
		move.w	obScreenY(a0),d1			; special OST variable for screen Y

	.drawObject:
		ori.b	#$80,obRender(a0)			; set on-screen flag
		tst.w	d7
		bmi.s	.skipObject
		tst.l	obMap(a0)					; I forget why this is here
		beq.w	.skipObject					; I'll revisit this later
		movea.l	obMap(a0),a1
		moveq	#0,d4						; write only one sprite for raw-mappings
		btst	#renRawMap,d6				; is "raw-mappings" flag on?
		bne.s	.drawFrame					; if yes, branch (assume mappings point to a single sprite piece)

		move.b	obFrame(a0),d4
		add.w	d4,d4						; MJ: changed from byte to word (we want more than 7F sprites)
		adda.w	(a1,d4.w),a1				; get mappings frame address
		move.w	(a1)+,d4					; get number of sprite pieces in frame
		subq.w	#1,d4						; subtract 1 for dbf
		bmi.s	.skipObject					; skip rendering if mapping was blank (0 pieces left)

	; --- Do the actual sprite mapping rendering ---
	.drawFrame:
		move.w	obGfx(a0),d5				; get VRAM settings for object (art tile, palette line, priority flag)
	if Widescreen
		bsr.w	BuildSpr_DrawCulled
	else
		bsr.w	BuildSpr_Draw
	endif

	.skipObject:
		subq.w	#2,(a5)						; decrement object count
		bne.w	.objectLoop					; if there are objects remaining, loop

	.nextPriority:
		lea		spritelayer_size(a5),a5		; advance to next priority level (each layer is $80 bytes)
		cmpa.l	#v_spritequeue+(spritelayer_num*spritelayer_size),a5
		blo.w	.priorityLoop
		rts
; ===========================================================================

	.multiDraw:
		btst	#renRelative,d6				; is this to be positioned by screen coordinates?
		beq.s	.multiScreenCoords			; if it is, branch

	; check if object is within X bounds
		moveq	#0,d2
		move.b	mainspr_width(a0),d2		; load pixel width
		sub.w	(a3),d0
	if Widescreen
		addi.w	#screen_margin,d0
	endif
		move.w	d0,d3
		add.w	d2,d3
		bmi.w	.skipObject					; left edge out of bounds
		move.w	d0,d3
		sub.w	d2,d3
		cmpi.w	#screen_width,d3
		bge.w	.skipObject					; right edge out of bounds
		addi.w	#128-screen_margin,d0		; VDP sprites start at 128px

	; check if object is within Y bounds
		moveq	#32,d2						; assumed height = 32px ($20)
		btst	#renUseHeight,d6			; is custom height flag set?
		beq.s	.multiAssumeHeight			; if not, assume height instead
		move.b	mainspr_height(a0),d2		; load pixel height

	.multiAssumeHeight:
		sub.w	4(a3),d1					; subtract camera Y-position
		add.w	d2,d1
		andi.w	#LevelYWrapMask,d1			; wrap vertically (should I use wrap_y_distance macro?)
		move.w	d2,d3
		add.w	d2,d2
		addi.w	#224,d2
		cmp.w	d2,d1
		bhs.s	.skipObject					; if the object is below the screen
		addi.w	#128,d1						; add VDP sprite start
		sub.w	d3,d1
		bra.s	.multiDrawObject
; ---------------------------------------------------------------------------

	.multiScreenCoords:
		moveq	#0,d2
		move.b	mainspr_width(a0),d2		; load pixel width
		subi.w	#128-screen_margin,d0
		move.w	d0,d3
		add.w	d2,d3
		bmi.w	.skipObject					; left edge out of bounds
		move.w	d0,d3
		sub.w	d2,d3
		cmpi.w	#screen_width,d3
		bge.w	.skipObject					; right edge out of bounds
		addi.w	#128-screen_margin,d0
		moveq	#0,d2
		move.b	mainspr_height(a0),d2		; load pixel height
		subi.w	#128,d1
		move.w	d1,d3
		add.w	d2,d3
		bmi.w	.skipObject					; top edge out of bounds
		move.w	d1,d3
		sub.w	d2,d3
		cmpi.w	#224,d3
		bge.w	.skipObject					; bottom edge out of bounds
		addi.w	#128,d1

	.multiDrawObject:
		ori.b	#$80,obRender(a0)
		tst.w	d7
		bmi.w	.skipObject
		move.w	obGfx(a0),d5
		tst.l	obMap(a0)					; just like before, I need to figure out if I still need this check
		beq.w	.skipObject					; my guess is probably not
		movea.l	obMap(a0),a2
		moveq	#0,d4
		move.b	mainspr_mapframe(a0),d4		; get current frame
		bmi.s	.drawSubSprites				; branch if parent object has no sprite
		add.w	d4,d4
		lea		(a2),a1
		adda.w	(a1,d4.w),a1				; get mappings frame address
		move.w	(a1)+,d4					; number of sprite pieces
		subq.w	#1,d4
		bmi.s	.drawSubSprites				; some objects (bridge) use $FF to indicate an invisible parent
		move.w	d6,d3
		bsr.w	BuildSpr_DrawCulled			; write data from sprite pieces to buffer
		move.w	d3,d6
		tst.w	d7
		bmi.w	.skipObject

	.drawSubSprites:
		moveq	#0,d3
		move.b	mainspr_childsprites(a0),d3	; get child sprite count
		subq.w	#1,d3						; if there are 0, go to next object
		bcs.w	.skipObject
		move.l	a4,-(sp)					; preserve a4, since we use it for frame data pointer
		lea		subspr_frames(a0),a4
		lea		subspr_posdata(a0),a0

	.drawSubSpritesLoop:
		move.w	(a0)+,d0					; get X pos
		move.w	(a0)+,d1					; get Y pos
		btst	#renRelative,d6
		beq.s	.subSpriteFrame
		sub.w	(a3),d0
		addi.w	#128,d0
		sub.w	4(a3),d1
		addi.w	#128,d1
		andi.w	#LevelYWrapMask,d1			; wrap vertically

	.subSpriteFrame:
		moveq	#0,d4
		move.b	(a4)+,d4					; get mapping frame
		add.w	d4,d4
		lea		(a2),a1
		adda.w	(a1,d4.w),a1				; get mappings frame address
		move.w	(a1)+,d4					; number of sprite pieces
		subq.w	#1,d4
		bmi.s	.nextSubSprite
		move.w	d6,-(sp)
		bsr.w	BuildSpr_DrawCulled			; write data from sprite pieces to buffer
		move.w	(sp)+,d6

	.nextSubSprite:
		tst.w	d7
		dbmi	d3,.drawSubSpritesLoop
		movea.l	(sp)+,a4					; restore a4
		bra.w	.skipObject
; End of function BuildSprites_Objects
; ===========================================================================
; ---------------------------------------------------------------------------
; Macro for all BuildSpr_Draw functions, to visualize the differences between them.
; All four variants work on the same basic principle, only coming with
; modifications for the flipping.
;
; input:
;	d0 = base X-position
;	d1 = base Y-position
;	d4 = number of sprite pieces in mapping minus 1
;	d5 = art tile / VRAM setting (obGfx)
;	d7 = remaining sprites minus 1
;	a1 = pointer to starting sprite piece in sprite mappings
;	a6 = pointer to sprite buffer (v_spritetablebuffer)
;
; Each sprite piece is exactly 6 bytes.
; ---------------------------------------------------------------------------

buildsprite:	macro xflip,yflip,culled

.loopSpritePieces:
	; --- Y-position ---
		move.b	(a1)+,d2						; get relative Y-offset
		ext.w	d2
		if yflip
			neg.w	d2
			move.b	(a1),d6						; get dimensions of sprite piece
			move.b	.heights(pc,d6.w),d6
			sub.w	d6,d2						; d2 = flipped Y-position
		endif
		add.w	d1,d2							; add base Y-position
		if culled
			cmpi.w	#-32+128,d2
			bls.s	.skipY
			cmpi.w	#224+128,d2
			bhs.s	.skipY
		endif
		move.w	d2,(a6)+						; write Y-position to buffer

	; --- Sprite width/height ---
		if xflip
			move.b	(a1)+,d6					; get dimensions of sprite piece (WWHH) (backup for later)
			move.b	d6,(a6)+					; write sprite width to buffer
		else
			move.b	(a1)+,(a6)+					; write sprite width to buffer
		endif

	; --- Sprite link ---
		addq.w	#1,a6

	; --- VRAM settings / art tile / flipping ---
		move.w	(a1)+,d2
		add.w	d5,d2							; add base art tile offset of object
		if xflip|yflip
			eori.w	#xflip<<11|yflip<<12,d2		; toggle X-flip ($800) and/or Y-flip ($1000) in VDP
		endif
		move.w	d2,(a6)+						; write VRAM settings to buffer

	; --- X-position ---
		move.w	(a1)+,d2						; get relative X-offset
		if xflip
			neg.w	d2
			move.b	.widths(pc,d6.w),d6
			sub.w	d6,d2						; d2 = flipped X-position
		endif
		add.w	d0,d2							; add X-position
		if culled
			cmpi.w	#-32-screen_margin+128,d2
			bls.s	.skipX
			cmpi.w	#320+screen_margin+128,d2
			bhs.s	.skipX
		else
			andi.w	#$1FF,d2					; keep within 512px (screen wrap)
			bne.s	.x							; if non-zero, branch
			addq.w	#1,d2						; force zero X-position to non-zero (avoid unwanted sprite masking)
	.x:
		endif
		move.w	d2,(a6)+						; write X-position to buffer

	; --- Loop for all pieces in mapping ---
		subq.w	#1,d7
		dbmi	d4,.loopSpritePieces
		rts

		if culled
	.skipX:
		subq.w	#6,a6
		dbf		d4,.loopSpritePieces
		rts

	.skipY:
		addq.w	#5,a1
		dbf		d4,.loopSpritePieces
		rts
		endif

		if xflip
	.widths:	dc.b	8, 8, 8, 8, $10, $10, $10, $10, $18, $18, $18, $18, $20, $20, $20, $20
		endif
		if yflip
	.heights:	dc.b	8, $10, $18, $20, 8, $10, $18, $20, 8, $10, $18, $20, 8, $10, $18, $20
		endif

	endm
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to convert a object mapping frame (with multiple sprite pieces)
; into valid, linked Mega Drive sprites and buffer them, with flipping.
; ---------------------------------------------------------------------------

; sub_1AF6C:
BuildSpr_Draw:
		lsr.b	#1,d6							; is renXFlip set?
		blo.s	BuildSpr_FlipX					; if yes, branch
		lsr.b	#1,d6							; is renYFlip set?
		blo.w	BuildSpr_FlipY					; if yes, branch

BuildSpr_Normal:
		buildsprite	0,0,0
; ---------------------------------------------------------------------------

BuildSpr_FlipX:
		lsr.b	#1,d6							; is renYFlip set as well?
		blo.w	BuildSpr_FlipXY

		buildsprite	1,0,0
; ---------------------------------------------------------------------------

BuildSpr_FlipY:
		buildsprite	0,1,0
; ---------------------------------------------------------------------------

BuildSpr_FlipXY:
		buildsprite	1,1,0
; End of function BuildSpr_Draw
; ===========================================================================

; sub_1B070:
BuildSpr_DrawCulled:
		lsr.b	#1,d6							; is renXFlip set?
		blo.s	BuildSpr_FlipXCulled			; if yes, branch
		lsr.b	#1,d6							; is renYFlip set?
		blo.w	BuildSpr_FlipYCulled			; if yes, branch

BuildSpr_NormalCulled:
		buildsprite	0,0,1
; ---------------------------------------------------------------------------

BuildSpr_FlipXCulled:
		lsr.b	#1,d6							; is renYFlip set as well?
		bne.w	BuildSpr_FlipXYCulled			; if yes, branch

		buildsprite	1,0,1
; ---------------------------------------------------------------------------

BuildSpr_FlipYCulled:
		buildsprite	0,1,1
; ---------------------------------------------------------------------------

BuildSpr_FlipXYCulled:
		buildsprite	1,1,1
; End of function BuildSpr_DrawCulled
; ===========================================================================

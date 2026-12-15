; ---------------------------------------------------------------------------
; Subroutine to	find which tile	the object is standing on

; input:
;	d2 = y-position of object's bottom edge
;	d3 = x-position of object

; output:
;	a1 = address within 128x128 mappings where object is standing
;	     (refers to a 16x16 tile number)

; Optimized by RetroKoH, based on Sonic 2's Floor_ChkTile
; Modified for DeltaW's S3K Layout Manager
; ---------------------------------------------------------------------------

FindNearestTile:
		move.w	d2,d0					; MJ: load Y position
		lsr.w	#5,d0					; DW S3K: divide Y by $20
		and.w	(v_layout_rowmask).w,d0	; DW S3K: keep within layout height
		lea		(v_lvllayout_fg).w,a1	; DW S3K
		move.w	(a1,d0.w),d0			; DW S3K: get address of layout row
		move.w	d3,d1					; MJ: load X position
		lsr.w	#7,d1					; MJ: shift to right side
		add.w	d1,d0					; MJ: add calc'd Y to calc'd X

		moveq	#0,d1					; Mercury Chunks In ROM

		movea.w	d0,a1					; DW S3K
		move.b	(a1),d1					; DW S3K: get 128x128 chunk number

; Credit to IsoKilo
	; Mercury Chunks in ROM
		add.w	d1,d1
		move.w	word_1E5D0(pc,d1.w),d1

		move.w	d2,d0				; MJ: load Y position
		andi.w	#$70,d0				; MJ: keep Y within 80 pixels
		add.w	d0,d1				; MJ: add to ror'd chunk ID
		move.w	d3,d0				; MJ: load X position
		lsr.w	#3,d0				; MJ: divide by 8
		andi.w	#$E,d0				; MJ: keep X within 10 pixels
		add.w	d0,d1				; MJ: add to ror'd chunk ID

		add.l	(v_128x128).l,d1	; Mercury Chunks In ROM

		movea.l	d1,a1				; MJ: set address (Chunk to read)
		rts							; MJ: return
; End of function FindNearestTile

; ===========================================================================
; precalculated values for Floor_ChkTile
; (Sonic 1 calculated it every time instead of using a table)
word_1E5D0:
		dc.w	 0,  $80
		dc.w  $100, $180
		dc.w  $200, $280
		dc.w  $300, $380
		dc.w  $400, $480
		dc.w  $500, $580
		dc.w  $600, $680
		dc.w  $700, $780
		dc.w  $800, $880
		dc.w  $900, $980
		dc.w  $A00, $A80
		dc.w  $B00, $B80
		dc.w  $C00, $C80
		dc.w  $D00, $D80
		dc.w  $E00, $E80
		dc.w  $F00, $F80
		dc.w $1000,$1080
		dc.w $1100,$1180
		dc.w $1200,$1280
		dc.w $1300,$1380
		dc.w $1400,$1480
		dc.w $1500,$1580
		dc.w $1600,$1680
		dc.w $1700,$1780
		dc.w $1800,$1880
		dc.w $1900,$1980
		dc.w $1A00,$1A80
		dc.w $1B00,$1B80
		dc.w $1C00,$1C80
		dc.w $1D00,$1D80
		dc.w $1E00,$1E80
		dc.w $1F00,$1F80
		dc.w $2000,$2080
		dc.w $2100,$2180
		dc.w $2200,$2280
		dc.w $2300,$2380
		dc.w $2400,$2480
		dc.w $2500,$2580
		dc.w $2600,$2680
		dc.w $2700,$2780
		dc.w $2800,$2880
		dc.w $2900,$2980
		dc.w $2A00,$2A80
		dc.w $2B00,$2B80
		dc.w $2C00,$2C80
		dc.w $2D00,$2D80
		dc.w $2E00,$2E80
		dc.w $2F00,$2F80
		dc.w $3000,$3080
		dc.w $3100,$3180
		dc.w $3200,$3280
		dc.w $3300,$3380
		dc.w $3400,$3480
		dc.w $3500,$3580
		dc.w $3600,$3680
		dc.w $3700,$3780
		dc.w $3800,$3880
		dc.w $3900,$3980
		dc.w $3A00,$3A80
		dc.w $3B00,$3B80
		dc.w $3C00,$3C80
		dc.w $3D00,$3D80
		dc.w $3E00,$3E80
		dc.w $3F00,$3F80
		dc.w $4000,$4080
		dc.w $4100,$4180
		dc.w $4200,$4280
		dc.w $4300,$4380
		dc.w $4400,$4480
		dc.w $4500,$4580
		dc.w $4600,$4680
		dc.w $4700,$4780
		dc.w $4800,$4880
		dc.w $4900,$4980
		dc.w $4A00,$4A80
		dc.w $4B00,$4B80
		dc.w $4C00,$4C80
		dc.w $4D00,$4D80
		dc.w $4E00,$4E80
		dc.w $4F00,$4F80
		dc.w $5000,$5080
		dc.w $5100,$5180
		dc.w $5200,$5280
		dc.w $5300,$5380
		dc.w $5400,$5480
		dc.w $5500,$5580
		dc.w $5600,$5680
		dc.w $5700,$5780
		dc.w $5800,$5880
		dc.w $5900,$5980
		dc.w $5A00,$5A80
		dc.w $5B00,$5B80
		dc.w $5C00,$5C80
		dc.w $5D00,$5D80
		dc.w $5E00,$5E80
		dc.w $5F00,$5F80
		dc.w $6000,$6080
		dc.w $6100,$6180
		dc.w $6200,$6280
		dc.w $6300,$6380
		dc.w $6400,$6480
		dc.w $6500,$6580
		dc.w $6600,$6680
		dc.w $6700,$6780
		dc.w $6800,$6880
		dc.w $6900,$6980
		dc.w $6A00,$6A80
		dc.w $6B00,$6B80
		dc.w $6C00,$6C80
		dc.w $6D00,$6D80
		dc.w $6E00,$6E80
		dc.w $6F00,$6F80
		dc.w $7000,$7080
		dc.w $7100,$7180
		dc.w $7200,$7280
		dc.w $7300,$7380
		dc.w $7400,$7480
		dc.w $7500,$7580
		dc.w $7600,$7680
		dc.w $7700,$7780
		dc.w $7800,$7880
		dc.w $7900,$7980
		dc.w $7A00,$7A80
		dc.w $7B00,$7B80
		dc.w $7C00,$7C80
		dc.w $7D00,$7D80
		dc.w $7E00,$7E80
		dc.w $7F00,$7F80
		even
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutines for objects to find the floor

; input:
;	d2 = y-position of object's bottom edge
;	d3 = x-position of object
;	d5 = bit to test for solidness

; output:
;	d1 = distance to the floor
;	a1 = address within 128x128 mappings where object is standing
;	     (refers to a 16x16 tile number)
;	(a4) = floor angle
; ---------------------------------------------------------------------------

FindFloor_Player:
		cmpi.b	#id_MZ,(v_zone).w	; is this Marble Zone?
		bne.w	FindFloor		; if not, skip the hazard check

		cmp_addr #SonicPlayer,obAddr(a0),d1
		bne.w	FindFloor		; if not Sonic, stop here

		bsr.w	FindNearestTile
		move.w	(a1),d0			; get value for solidness, orientation and 16x16 tile number (we only need the 16x16 tile)
		move.w	d0,d4			; copy tile value for later
		andi.w	#$3FF,d0		; extract the 16x16 tile number from it

	; Check for lava blocks
		cmpi.w	#$16A,d0
		blo.s	.resume
		cmpi.w	#$16F,d0
		bhi.s	.resume

	; Now, block ID is in d0, probe X is in d3, and foot Y is in d2
	.lava:
		moveq	#0,d1
		movea.l	(v_collindex).w,a2
		move.b	(a2,d0.w),d1		; get collision for the block ID in d0
		lsl.w	#4,d1			; ID * 16
		lea	(CollArray1).l,a2	; a2 = heightmaps (normal)
		move.b	(a2,d1.w),d1		; since lava blocks are flat, just get the first heightmap value
		ble.s	.resume			; if heightmap value is 0 or negative, check next block column
		
		move.w	d2,-(sp)		; store y-position of Sonic's base
		andi.w	#$F,d2			; get the row within the current block (0-F)
		add.b	d2,d1			; pixel row + lava height
		move.w	(sp)+,d2		; restore foot Y for FindFloor
		cmpi.b	#$10,d1
		blo.s	.resume			; if Sonic is above the "surface", check next block column

		move.w	d3,d1
		andi.w	#$FFF0,d1		; left edge of the contacted block
		addq.w	#8,d1			; block center for knockback
		move.w	d1,(v_lava_contact_x).w

	.resume:
		tst.w	d0			; restore the zero flag for FindFloor.base
		bra.s	FindFloor.base
; ===========================================================================

Ring_FindFloor:
		bsr.w	FindNearestTile
		move.w	(a1),d0			; get value for solidness, orientation and 16x16 tile number
		move.w	d0,d4
		andi.w	#$3FF,d0		; MJ: ($800/2)-1
		beq.s	.isblank		; branch if tile is blank
		btst	d5,d4			; is the tile solid?
		bne.s	FindFloor.issolid	; if yes, branch to the main routine

	.isblank:
	; We won't do an extra check below for rings
		moveq	#$10,d1			; return distance to floor
		rts
; ===========================================================================

FindFloor:
		bsr.w	FindNearestTile
		move.w	(a1),d0			; get value for solidness, orientation and 16x16 tile number
		move.w	d0,d4

	; FindFloor_Player continues here
	.base:
		andi.w	#$3FF,d0		; MJ: ($800/2)-1
		beq.s	.isblank		; branch if tile is blank
		btst	d5,d4			; is the tile solid?
		bne.s	.issolid

	.isblank:
		add.w	a3,d2
		bsr.w	FindFloor2		; try tile below the nearest
		sub.w	a3,d2
		addi.w	#$10,d1			; return distance to floor
		rts	
; ===========================================================================

	; FindFloor_Ring continues here
	.issolid:
		movea.l	(v_collindex).w,a2	; MJ: load collision index address
		move.b	(a2,d0.w),d0		; MJ: load correct Collision ID based on the Block ID
		andi.w	#$FF,d0			; MJ: clear the left byte
		beq.s	.isblank		; MJ: if collision ID is 00, branch
		lea	(AngleMap).l,a2		; MJ: load angle map data to a2
		move.b	(a2,d0.w),(a4)		; MJ: collect correct angle based on the collision ID
		lsl.w	#4,d0			; MJ: multiply collision ID by 10
		move.w	d3,d1			; MJ: load X position
		btst	#$A,d4			; MJ: is the block mirrored?
		beq.s	.noflip			; MJ: if not, branch
		not.w	d1			; MJ: reverse bits of the X position
		neg.b	(a4)			; MJ: reverse the angle ID

	.noflip:
		btst	#$B,d4			; MJ: is the block flipped?
		beq.s	.noflip2		; MJ: if not, branch
		addi.b	#$40,(a4)		; MJ: increase angle ID by 40..
		neg.b	(a4)			; MJ: ..reverse the angle ID..
		subi.b	#$40,(a4)		; MJ: ..and subtract 40 again 

	.noflip2:
		andi.w	#$F,d1			; MJ: get only within 10 (d1 is pixel based on the collision block)
		add.w	d0,d1			; MJ: add collision ID (x10) (d0 is the collision block being read)
		lea	(CollArray1).l,a2	; MJ: load collision array
		move.b	(a2,d1.w),d0		; MJ: load solid value
		ext.w	d0			; MJ: clear left byte
		eor.w	d6,d4			; MJ: set ceiling/wall bits
		btst	#$B,d4			; MJ: is sonic walking on the left wall?
		beq.s	.noflip3		; MJ: if not, branch
		neg.w	d0			; MJ: reverse solid value

	.noflip3:
		tst.w	d0			; MJ: is the solid data null?
		beq.s	.isblank		; MJ: if so, branch
		bmi.s	.negfloor		; MJ: if it's negative, branch
		cmpi.b	#$10,d0			; MJ: is it 10?
		beq.s	.maxfloor		; MJ: if so, branch
		move.w	d2,d1			; MJ: load Y position
		andi.w	#$F,d1			; MJ: get only within 10 pixels
		add.w	d1,d0			; MJ: add to solid value
		moveq	#$F,d1			; MJ: set F
		sub.w	d0,d1			; MJ: minus solid value from F
		rts				; MJ: return
; ===========================================================================

	.negfloor:
		move.w	d2,d1
		andi.w	#$F,d1
		add.w	d1,d0
		bpl.w	.isblank

	.maxfloor:
		sub.w	a3,d2
		bsr.s	FindFloor2	; try tile above the nearest
		add.w	a3,d2
		subi.w	#$10,d1		; return distance to floor
		rts	
; End of function FindFloor
; ===========================================================================

FindFloor2:
		bsr.w	FindNearestTile
		move.w	(a1),d0
		move.w	d0,d4
		andi.w	#$3FF,d0	; MJ: ($800/2)-1
		beq.s	.isblank2
		btst	d5,d4
		bne.s	.issolid

	.isblank2:
		moveq	#$F,d1
		move.w	d2,d0
		andi.w	#$F,d0
		sub.w	d0,d1
		rts	
; ===========================================================================

	.issolid:
		movea.l	(v_collindex).w,a2
		move.b	(a2,d0.w),d0
		andi.w	#$FF,d0
		beq.s	.isblank2
		lea	(AngleMap).l,a2
		move.b	(a2,d0.w),(a4)
		lsl.w	#4,d0
		move.w	d3,d1
		btst	#$A,d4		; MJ: B to A (because S2 format has two solids)
		beq.s	.noflip
		not.w	d1
		neg.b	(a4)

	.noflip:
		btst	#$B,d4		; MJ: C to B (because S2 format has two solids)
		beq.s	.noflip2
		addi.b	#$40,(a4)
		neg.b	(a4)
		subi.b	#$40,(a4)

	.noflip2:
		andi.w	#$F,d1
		add.w	d0,d1
		lea	(CollArray1).l,a2
		move.b	(a2,d1.w),d0
		ext.w	d0
		eor.w	d6,d4
		btst	#$B,d4		; MJ: C to B (because S2 format has two solids)
		beq.s	.noflip3
		neg.w	d0

	.noflip3:
		tst.w	d0
		beq.s	.isblank2
		bmi.s	.negfloor
		move.w	d2,d1
		andi.w	#$F,d1
		add.w	d1,d0
		moveq	#$F,d1
		sub.w	d0,d1
		rts	
; ===========================================================================

	.negfloor:
		move.w	d2,d1
		andi.w	#$F,d1
		add.w	d1,d0
		bpl.w	.isblank2
		not.w	d1
		rts	
; End of function FindFloor2
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to	find a wall
; 
; input:
;	d2.w = Y-position of object's bottom edge
;	d3.w = X-position of object
;	d5.l = bit to test for solidness: $D = top solid; $E = left/right/bottom solid
;	d6.w = eor bitmask for 16x16 block
;	a3.w = height of 16x16 blocks: $10 or -$10 if object is inverted
;	a4 = RAM address to write angle byte
; 
; output:
;	d1.w = distance to the wall
;	a1 = address within 256x256 mappings where object is standing
;	(a1).w = 16x16 block number, x/yflip, solidness
;	(a4).b = floor angle
; ---------------------------------------------------------------------------

FindWall:
		bsr.w	FindNearestTile		; MJ: get chunk/block location
		move.w	(a1),d0			; MJ: load block ID from chunk
		move.w	d0,d4			; MJ: copy to d4
		andi.w	#$3FF,d0		; MJ: clear flip/mirror/etc data
		beq.s	loc_14B1E		; MJ: if it was null, branch
		btst	d5,d4			; MJ: check solid set (C top solid | D Left/right solid)
		bne.s	loc_14B2C		; MJ: if the specific solid is set, branch

loc_14B1E:
		add.w	a3,d3			; MJ: add 10 to X position
		bsr.w	FindWall2
		sub.w	a3,d3			; MJ: minus 10 from X position
		addi.w	#$10,d1
		rts	
; ===========================================================================

loc_14B2C:
		movea.l	(v_collindex).w,a2	; MJ: load address of collision for level
		move.b	(a2,d0.w),d0		; MJ: load correct colision ID based on the block ID
		andi.w	#$FF,d0			; MJ: keep within FF
		beq.s	loc_14B1E		; MJ: if it's null, branch
		lea	(AngleMap).l,a2		; MJ: load angle map data to a2
		move.b	(a2,d0.w),(a4)		; MJ: load angle set location based on collision ID
		lsl.w	#4,d0			; MJ: multiply by 10
		move.w	d2,d1			; MJ: load Y position
		btst	#$B,d4			; MJ: is the block ID flipped?
		beq.s	loc_14B5A		; MJ: if not, branch
		not.w	d1
		addi.b	#$40,(a4)		; MJ: increase angle set by 40
		neg.b	(a4)			; MJ: negate to opposite
		subi.b	#$40,(a4)		; MJ: decrease angle set by 40

loc_14B5A:
		btst	#$A,d4			; MJ: is the block ID mirrored?
		beq.s	loc_14B62		; MJ: if not, branch
		neg.b	(a4)			; MJ: negate to opposite

loc_14B62:
		andi.w	#$F,d1
		add.w	d0,d1
		lea	(CollArray2).l,a2
		move.b	(a2,d1.w),d0
		ext.w	d0
		eor.w	d6,d4
		btst	#$A,d4		; MJ: B to A (because S2 format has two solids)
		beq.s	loc_14B7E
		neg.w	d0

loc_14B7E:
		tst.w	d0
		beq.s	loc_14B1E
		bmi.s	loc_14B9A
		cmpi.b	#$10,d0
		beq.s	loc_14BA6
		move.w	d3,d1
		andi.w	#$F,d1
		add.w	d1,d0
		moveq	#$F,d1
		sub.w	d0,d1
		rts	
; ===========================================================================

loc_14B9A:
		move.w	d3,d1
		andi.w	#$F,d1
		add.w	d1,d0
		bpl.w	loc_14B1E

loc_14BA6:
		sub.w	a3,d3
		bsr.w	FindWall2
		add.w	a3,d3
		subi.w	#$10,d1
		rts	
; End of function FindWall
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to	find a wall left/right of the current 16x16 block
; ---------------------------------------------------------------------------

FindWall2:
		bsr.w	FindNearestTile
		move.w	(a1),d0
		move.w	d0,d4
		andi.w	#$3FF,d0	; MJ: ($800/2)-1
		beq.s	loc_14BC6
		btst	d5,d4
		bne.s	loc_14BD4

loc_14BC6:
		moveq	#$F,d1
		move.w	d3,d0
		andi.w	#$F,d0
		sub.w	d0,d1
		rts	
; ===========================================================================

loc_14BD4:
		movea.l	(v_collindex).w,a2
		move.b	(a2,d0.w),d0
		andi.w	#$FF,d0
		beq.s	loc_14BC6
		lea	(AngleMap).l,a2
		move.b	(a2,d0.w),(a4)
		lsl.w	#4,d0
		move.w	d2,d1
		btst	#$B,d4		; MJ: C to B (because S2 format has two solids)
		beq.s	loc_14C02
		not.w	d1
		addi.b	#$40,(a4)
		neg.b	(a4)
		subi.b	#$40,(a4)

loc_14C02:
		btst	#$A,d4		; MJ: B to A (because S2 format has two solids)
		beq.s	loc_14C0A
		neg.b	(a4)

loc_14C0A:
		andi.w	#$F,d1
		add.w	d0,d1
		lea	(CollArray2).l,a2
		move.b	(a2,d1.w),d0
		ext.w	d0
		eor.w	d6,d4
		btst	#$A,d4		; MJ: B to A (because S2 format has two solids)
		beq.s	loc_14C26
		neg.w	d0

loc_14C26:
		tst.w	d0
		beq.s	loc_14BC6
		bmi.s	loc_14C3C
		move.w	d3,d1
		andi.w	#$F,d1
		add.w	d1,d0
		moveq	#$F,d1
		sub.w	d0,d1
		rts	
; ===========================================================================

loc_14C3C:
		move.w	d3,d1
		andi.w	#$F,d1
		add.w	d1,d0
		bpl.w	loc_14BC6
		not.w	d1
		rts	
; End of function FindWall2
; ===========================================================================
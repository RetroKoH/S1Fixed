; ---------------------------------------------------------------------------
; Object - water surface (LZ)
; ---------------------------------------------------------------------------
; OST Constants
obSurf_Freeze:			equ objoff_30				; 1 byte  | flag to freeze animation
; ---------------------------------------------------------------------------

WaterSurface:
		_move.l	#Surf_Action,obAddr(a0)
		move.l	#Map_Surf,obMap(a0)
		move.w	#make_art_tile(ArtTile_LZ_Water_Surface,2,1),obGfx(a0)
		move.b	#4,obRender(a0)
		bset	#renMultiDraw,obRender(a0)			; multi-draw (sub-sprites) flag
		move.b	#$80,mainspr_width(a0)				; width
		move.b	#1,mainspr_childsprites(a0)

	; TomatoWave Subsprite Mod
		lea		subspr_posdata(a0),a2				; starting address for subsprite position data
		move.w	obX(a0),(a2)
		addi.w	#$C0,(a2)+
		move.w	obY(a0),(a2)
	; Subsprite Mod end
; ---------------------------------------------------------------------------

Surf_Action:
		move.w	(v_screenposx).w,d1					; get camera x position
	; LuigiXHero Water Surface Fix
		btst	#bitStart,(v_jpadpressed_actual).w	; is Start button pressed?
		beq.s	.no_start							; if not, branch
		andi.w	#$FFE0,d1							; round down to $20
		bra.s	.even								; skip flicker shift
	; Water Surface Fix End

	.no_start:
		andi.w	#$FFC0,d1							; round down to $40
		btst	#0,(v_framebyte).w
		beq.s	.even								; branch on even frames
		addi.w	#$20,d1								; add $20 every odd frame to create flicker

	.even:
		addi.w	#$60,d1								; add initial position
		move.w	d1,obX(a0)							; match	obj x-position to screen position
		move.w	(v_waterpos_actual).w,d1
		move.w	d1,obY(a0)							; match	obj y-position to water	height

	; S1SC LZ3 Water Surface Fix
		cmpi.w	#LevelYWrapSize,d1					; is water surface above max level height?
		bgt.s	.norender							; if not, branch (Should prevent y-wrap issue)
	; S1SC LZ3 Water Surface Fix end

	; TomatoWave Subsprite Mod
		lea		subspr_posdata(a0),a2				; starting address for subsprite position data
		move.w	obX(a0),(a2)
		addi.w	#$C0,(a2)+
		move.w	obY(a0),(a2)
	; Subsprite Mod end

		moveq	#0,d2
		move.b	mainspr_mapframe(a0),d2				; for quick edits and copying

		tst.b	obSurf_Freeze(a0)
		bne.s	.stopped
		btst	#bitStart,(v_jpadpressed_actual).w	; is Start button pressed?
		beq.s	.animate							; if not, branch
		addq.b	#3,d2								; use solid pause mapping
		move.b	#1,obSurf_Freeze(a0)				; stop animation
		bra.s	.display

	.norender:
		bclr	#renVisible,obRender(a0)			; sprite not visible
		rts
; ===========================================================================

	.stopped:
		tst.b	(f_pause).w							; is the game paused?
		bne.s	.display							; if yes, branch
		clr.b	obSurf_Freeze(a0)					; resume animation
		subq.b	#3,d2								; use normal frames

	.animate:
	if AltWaterSurface
		lea		AnimAlt_WaterSurface(pc),a1
		moveq	#0,d1
		move.b	obAniFrame(a0),d1
		move.b	(a1,d1.w),d2
		addq.b	#1,obAniFrame(a0)
		andi.b	#$3F,obAniFrame(a0)
	else
		subq.b	#1,obTimeFrame(a0)					; decrement animation timer
		bpl.s	.display							; branch if time remains
		move.b	#7,obTimeFrame(a0)					; reset timer
		addq.b	#1,d2								; next frame
		cmpi.b	#3,d2
		blo.s	.display
		clr.b	d2									; reset to frame 0 when animation finishes	
	endif

	.display:
		move.b	d2,mainspr_mapframe(a0)
		move.b	d2,sub2_mapframe(a0)
		move.w	#priority0,d0
		bra.w	DisplaySprite2
; ===========================================================================
	if AltWaterSurface
; water sprite animation 'script' (custom format for this version of the object)
AnimAlt_WaterSurface: ;Anim_obj04:
		dc.b 0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
		dc.b 1,2,1,2,1,2,1,2,1,2,1,2,1,2,1,2
		dc.b 2,1,2,1,2,1,2,1,2,1,2,1,2,1,2,1
		dc.b 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0
		even
; ===========================================================================
	endif
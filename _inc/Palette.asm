; ---------------------------------------------------------------------------
; In-place palette rotation subroutines
;
; a0 = palette base index
; d0 = number of colors to cycle (minus 1)
; ---------------------------------------------------------------------------

PaletteRotation_Forwards:
		move.w	d0,d1							; backup number of colors to cycle
		add.w	d1,d1							; double 0-based color count
		adda.w	d1,a0							; advance palette index to rightmost color
		move.w	(a0),d1							; remember color that's about to be pushed out to the right
		subq.w	#1,d0							; loop for all colors but the last one

	.cycleLoop:
		move.w	-2(a0),(a0)						; move next left-hand color to the right
		subq.w	#2,a0							; advance to previous palette index
		dbf		d0,.cycleLoop					; cycle for number of colors
		move.w	d1,(a0)							; put previously rightmost color at the leftmost end
		rts
; End of function PaletteRotation_Forwards
; ===========================================================================

PaletteRotation_Reverse:
		move.w	(a0),d1							; remember color that's about to be pushed out to the left
		subq.w	#1,d0							; loop for all colors but the last one

	.cycleLoop:
		move.w	2(a0),(a0)+						; move next right-hand color to the left + advance to next palette index
		dbf		d0,.cycleLoop					; cycle for number of colors
		move.w	d1,(a0)							; put previously leftmost color at the rightmost end
		rts
; End of function PaletteRotation_Reverse
; ===========================================================================

; ---------------------------------------------------------------------------
; Palette cycle init
; ---------------------------------------------------------------------------

; ???NOTE???: This can be made dynamic (per act)
PaletteCycle_Init:
		moveq	#0,d0
		move.b	(v_zone).w,d0					; get zone ID
		add.w	d0,d0							; double for word-based indexing
		lea		PalCycle_Index(pc),a0
		adda.w (a0,d0.w),a0
		move.l	a0,(v_palcyc_updateproc).w		; set pal cycling routine
		rts
; ===========================================================================
; ---------------------------------------------------------------------------
; Offset index for Palette cycling routines
; ---------------------------------------------------------------------------

PalCycle_Index:	offsetTable
		offsetTableEntry.w	PalCycle_GHZ
		offsetTableEntry.w	PalCycle_LZ
		offsetTableEntry.w	PalCycle_MZ			; empty
		offsetTableEntry.w	PalCycle_SLZ
		offsetTableEntry.w	PalCycle_SYZ
		offsetTableEntry.w	PalCycle_SBZ
		zonewarning PalCycle_Index,2
		offsetTableEntry.w	PalCycle_GHZ
; ===========================================================================
; ---------------------------------------------------------------------------
; Palette cycling routine loading subroutine
; ---------------------------------------------------------------------------

PaletteCycle:
	; FixBugs: Fix palettes getting corrupted during level transitions between different zones
		tst.b	(f_restart).w					; is level set to restart?
		bne.s	.no_cycling						; if yes, branch

	.doCycle:
	if SuperMod
		bsr.w	PalCycle_SuperSonic
	endif
	; KoH Optimized Palette Cycling Manager
        movea.l	(v_palcyc_updateproc).w,a0
		jmp		(a0)							; run level-specific events
	; KoH Optimized Palette Cycling Manager

	.no_cycling:
		rts
; End of function PaletteCycle
; ===========================================================================
; ---------------------------------------------------------------------------
; Palette cycling routine - Green Hill Zone & Title Screen
; ---------------------------------------------------------------------------

PalCycle_Title:
PalCycle_GHZ:
	; Waterfalls and background water reflections
		subq.w	#1,(v_pcyc_time).w				; decrement timer
		bpl.s	.return							; if time remains, branch
		move.w	#6-1,(v_pcyc_time).w			; reset timer

		lea		(v_palette_line_3+(8*2)).w,a0	; target palette line 3, colors 8-B
		moveq	#4-1,d0							; rotate 4 colors
		bra.w	PaletteRotation_Forwards		; do palette rotation (forwards)

	.return:
		rts										; return
; End of function PalCycle_GHZ
; ===========================================================================
; ---------------------------------------------------------------------------
; Palette cycling routine - Labyrinth Zone
; ---------------------------------------------------------------------------

PalCycle_LZ:
	; Waterfalls
		subq.w	#1,(v_pcyc_time).w				; decrement timer for waterfalls
		bpl.s	.conveyorBelts					; if time remains, branch
		move.w	#3-1,(v_pcyc_time).w			; reset timer

		lea		(v_palette_line_3+($B*2)).w,a0	; target palette line 3, colors B-E
		moveq	#4-1,d0							; rotate 4 colors
		bsr.w	PaletteRotation_Reverse

		lea		(v_palette_water_line_3+($B*2)).w,a0	; line 3, colors B-E
		moveq	#4-1,d0							; rotate 4 colors
		bsr.w	PaletteRotation_Reverse
; ---------------------------------------------------------------------------

	.conveyorBelts:
		; Conveyor belts
		moveq	#7,d0							; limit to 0-7
		and.w	(v_framecount).w,d0				; mask by current level frame counter
		beq.s	.doConveyors					; cycle on 0, 3, 6
		subq.w	#3,d0							; ''
		beq.s	.doConveyors					; ''
		subq.w	#3,d0							; ''
		bne.s	.return							; otherwise, no conveyor cycle this frame

	.doConveyors:
		lea		PaletteRotation_Forwards(pc),a1
		tst.b	(f_conveyrev).w					; have conveyor belts been reversed?
		bne.s	.conveyorDirection				; if yes, branch
		lea		PaletteRotation_Reverse(pc),a1

	.conveyorDirection:
		lea		(v_palette_line_4+($B*2)).w,a0	; target palette line 4, colors B-D
		moveq	#3-1,d0							; rotate 3 colors
		jsr		(a1)							; do palette rotation (forwards or reversed)

		lea		(v_palette_water_line_4+($B*2)).w,a0	; line 4, colors B-D
		moveq	#3-1,d0							; rotate 3 colors
		jmp		(a1)							; do palette rotation (forwards or reversed)

	.return:
		rts										; return
; End of function PalCycle_LZ
; ===========================================================================
; ---------------------------------------------------------------------------
; Palette cycling routine - Marble Zone
; ---------------------------------------------------------------------------

PalCycle_MZ:
		; Marble Zone doesn't have any palette cycles (anymore).
		; There is an unused set of palette cycle data found at
		; "Pal_MZCyc_Unused", which consists of red/orange/yellow
		; colors, suggesting they were once intended for lava.
		; It's pretty likely that those got dropped in favor of
		; the animated level graphics once those got introduced.
		rts										; return
; End of function PalCycle_MZ
; ===========================================================================
; ---------------------------------------------------------------------------
; Palette cycling routine - Star Light Zone
; ---------------------------------------------------------------------------

PalCycle_SLZ:
	; Lanterns, red lights, cyan lights
		subq.w	#1,(v_pcyc_time).w				; decrement timer
		bpl.s	.return							; if time remains, branch

		move.w	#8-1,(v_pcyc_time).w			; reset timer
		move.w	(v_pcyc_num).w,d0				; get lights palette offset
		addq.w	#1,d0							; increment cycle number
		cmpi.w	#6,d0							; has cycle reached 6?
		blo.s	.writeCycle						; if not, branch
		moveq	#0,d0							; if cycle > 5, reset to 0

	.writeCycle:
		move.w	d0,(v_pcyc_num).w				; write new lights palette offset

		move.w	d0,d1							; copy offset
		add.w	d1,d1							; double copy
		add.w	d1,d0							; add copy to original
		add.w	d0,d0							; d0 = multiplied by 3

		lea		(Pal_SLZCyc_Lights).l,a0		; cyan, red, yellow lights
		lea		(v_palette_line_3+($B*2)).w,a1	; target palette line 3, colors B-D
		move.w	(a0,d0.w),(a1)					; write 1 color
		move.l	2(a0,d0.w),4(a1)				; write 2 colors

	.return:
		rts	
; End of function PalCycle_SLZ
; ===========================================================================
; ---------------------------------------------------------------------------
; Palette cycling routine - Spring Yard Zone
; ---------------------------------------------------------------------------

PalCycle_SYZ:
	; Flashy scenery lights
		subq.w	#1,(v_pcyc_time).w				; decrement timer
		bpl.s	.return							; if time remains, branch

		move.w	#6-1,(v_pcyc_time).w			; reset timer
		move.w	(v_pcyc_num).w,d0				; get cycle number
		addq.w	#1,(v_pcyc_num).w				; increment cycle number
		andi.w	#3,d0							; if cycle > 3, reset to 0
		lsl.w	#2,d0							; multiply by 4 (two colors for red/white)

		lea		(Pal_SYZCyc_RedWhite).l,a0		; pulsating red/white
		lea		(v_palette_line_4+($B*2)).w,a1	; target palette line 4, colors B-C
		move.w	(a0,d0.w),(a1)					; write 1 color
		move.w	2(a0,d0.w),4(a1)				; write 1 color

	; Black-Yellow in-place cycling
		lea		(v_palette_line_4+(7*2)).w,a0	; target palette line 4, colors 7-A
		moveq	#4-1,d0							; write 4 colors
		bra.w	PaletteRotation_Reverse

	.return:
		rts	
; End of function PalCycle_SYZ
; ===========================================================================
; ---------------------------------------------------------------------------
; Palette cycling routine - Scrap Brain Zone
; ---------------------------------------------------------------------------

PalCycle_SBZ:
	; Custom palette scripts per act 1 and act 2 / FZ, see notes below
		lea		(Pal_SBZCycList_Act1).l,a2		; script for SBZ act 1
		tst.b	(v_act).w						; are we in the first act?
		beq.s	.executeCycleScripts			; if yes, branch
		lea		(Pal_SBZCycList_Act2FZ).l,a2	; script for SBZ act 2 and Final Zone

	.executeCycleScripts:
		lea		(v_pal_buffer).w,a1				; write to special SBZ palette cycle buffer
		move.w	(a2)+,d1						; get number of entries in palette cycle script list (minus 1 for dbf)

	.sbzLoop:
		subq.b	#1,(a1)							; decrement timer for current script
		bmi.s	.updateColor					; if timer expired, branch to update colors
		addq.l	#2,a1							; advance to next stored palette index
		addq.l	#6,a2							; advance to next palette cycle script
		bra.s	.sbzNext						; execute next palette cycle script
; ===========================================================================

	.updateColor:
		move.b	(a2)+,(a1)+						; reset timer
		move.b	(a1),d0							; get previously stored palette index
		addq.b	#1,d0							; increment palette index
		cmp.b	(a2)+,d0						; did palette index exceed number of colors to affect?
		blo.s	.writeColor						; if not, branch
		moveq	#0,d0							; reset to palette index 0

	.writeColor:
		move.b	d0,(a1)+						; remember current paletteindex

		andi.w	#$F,d0							; limit to 16 colors
		add.w	d0,d0							; double for word-sized colors
		movea.w	(a2)+,a0						; get source palette data
		movea.w	(a2)+,a3						; get target palette index in RAM
		move.w	(a0,d0.w),(a3)					; write 1 color

	.sbzNext:
		dbf		d1,.sbzLoop						; loop for all palette cycle scripts
; ---------------------------------------------------------------------------

	; Pink stuff
		subq.b	#1,(v_pcyc_time).w				; decrement timer
		bpl.s	.conveyors						; if time remains, branch
		move.b	#4-1,(v_pcyc_time).w

		lea	(v_palette_line_4+($C*2)).w,a0
		moveq	#3-1,d0
		bsr.w	PaletteRotation_Reverse

	.conveyors:
	; Conveyor belts (spinning platforms and floor), act 2 gear wheels, electrocutor stems
		subq.b	#1,(v_pcyc_time+1).w			; decrement timer
		bpl.s	.return							; if time remains, branch

		moveq	#2-1,d0							; reset timer
		tst.b	(v_act).w						; are we in SBZ act 1?
		beq.s	.doConveyors					; if yes, branch
		moveq	#1-1,d0							; shorter timer
	
	.doConveyors:
		move.b	d0,(v_pcyc_time+1).w

		lea		(v_palette_line_3+($C*2)).w,a0
		moveq	#3-1,d0
		bra.w	PaletteRotation_Forwards	

	.return:
		rts										; return	
; End of function PalCycle_SBZ
; ===========================================================================

; ---------------------------------------------------------------------------
; Scrap Brain Zone palette cycling script
; ---------------------------------------------------------------------------

mSBZh:	macro {INTLABEL},{GLOBALSYMBOLS}
__LABEL__:
	dc.w ((__LABEL___end-__LABEL__-2)/6)-1
	endm

mSBZp:	macro duration,colours,sourceAddress,destinationPalette
		dc.b (duration-1), colours
		dc.w sourceAddress, destinationPalette
		endm

; duration in frames, number of colours, palette address, RAM address

Pal_SBZCycList_Act1: mSBZh
		mSBZp	 8,  8, Pal_SBZCyc1,   v_palette_line_3+(8*2)	; FG multi-colored small blinking lights
		mSBZp	14,  8, Pal_SBZCyc2,   v_palette_line_3+(9*2)	; FG slow red/yellow pulse
		mSBZp	15,  8, Pal_SBZCyc3,   v_palette_line_4+(7*2)	; BG very slow red pulse
		mSBZp	12,  8, Pal_SBZCyc5,   v_palette_line_4+(8*2)	; BG slow red pulse
		mSBZp	 8,  8, Pal_SBZCyc6,   v_palette_line_4+(9*2)	; BG slow teal pulse
		mSBZp	29, 16, Pal_SBZCyc7,   v_palette_line_4+($F*2)	; BG very slow yellow/cyan pulse
Pal_SBZCycList_Act1_end:
	even

Pal_SBZCycList_Act2FZ: mSBZh
		mSBZp	 8,  8, Pal_SBZCyc1,   v_palette_line_3+(8*2)	; FG multi-colored small blinking lights
		mSBZp	14,  8, Pal_SBZCyc2,   v_palette_line_3+(9*2)	; FG slow red/yellow pulse
		mSBZp	10,  8, Pal_SBZCyc9,   v_palette_line_4+(8*2)	; BG multi-colored small blinking lights
		mSBZp	 8,  8, Pal_SBZCyc6,   v_palette_line_4+(9*2)	; BG slow teal pulse
Pal_SBZCycList_Act2FZ_end:
	even
; ===========================================================================

; Title Screen Cycling Palette Removed. Use GHZ's instead. -- RetroKoH Title Screen Adjustment
; Most palette cycle files removed in favor of in-place cycling (Selbi)
Pal_SLZCyc_Lights:		binclude	"palette/Cycle - SLZ.bin"
Pal_SYZCyc_RedWhite:	binclude	"palette/Cycle - SYZ.bin"

Pal_SBZCyc1:			binclude	"palette/Cycle - SBZ 1.bin"	; FG multi-colored small blinking lights
Pal_SBZCyc2:			binclude	"palette/Cycle - SBZ 2.bin"	; FG slow red/yellow pulse
Pal_SBZCyc3:			binclude	"palette/Cycle - SBZ 3.bin"	; BG very slow red pulse
Pal_SBZCyc5:			binclude	"palette/Cycle - SBZ 5.bin"	; BG slow red pulse
Pal_SBZCyc6:			binclude	"palette/Cycle - SBZ 6.bin"	; BG slow teal pulse
Pal_SBZCyc7:			binclude	"palette/Cycle - SBZ 7.bin"	; BG very slow yellow/cyan pulse
Pal_SBZCyc9:			binclude	"palette/Cycle - SBZ 9.bin"	; BG multi-colored small blinking lights (act 2 only)

	if SuperMod
; ---------------------------------------------------------------------------
; Palette cycling routine loading subroutine for Super Sonic
; ---------------------------------------------------------------------------

PalCycle_SuperSonic:
		move.b	(f_super_palette).w,d0
		beq.s	.return						; return, if Sonic isn't super
		bmi.w	.normal						; branch, if fade-in is done
		subq.b	#1,d0
		bne.s	.revert						; branch for values greater than 1

		; fade from Sonic's to Super Sonic's palette
		; run frame timer
		subq.b	#1,(v_palette_timer).w
		bpl.s	.return
		move.b	#3,(v_palette_timer).w

		; increment palette frame and update Sonic's palette
		lea		(CyclingPal_SSTransformation).l,a0
		move.w	(v_palette_frame).w,d0
		addq.w	#8,(v_palette_frame).w		; 1 palette entry = 1 word, Sonic uses 4 shades of blue (8 bytes)
		cmpi.w	#$30,(v_palette_frame).w	; has palette cycle reached the 6th frame?
		blo.s	+							; if not, branch
		move.b	#-1,(f_super_palette).w		; mark fade-in as done
		clr.b	(v_player+obCtrlLock).w		; restore Sonic's movement

+
		lea		(v_palette+4).w,a1
		move.l	(a0,d0.w),(a1)+
		move.l	4(a0,d0.w),(a1)
 
		; underwater palette
		cmpi.b	#id_LZ,(v_zone).w			; are we in Labyrinth Zone?
		bne.s	.return						; if not, branch
		lea		(CyclingPal_LZUWTransformation).l,a0
		cmpi.b	#3,(v_act).w				; are we in act 4 (SBZ3)?
		bne.s	+							; if not, branch
		lea		(CyclingPal_SBZ3UWTransformation).l,a0

+
		lea		(v_palette_water+4).w,a1
		move.l	(a0,d0.w),(a1)+
		move.l	4(a0,d0.w),(a1)

.return:
		rts
; ===========================================================================

; loc_2188: PalCycle_SuperSonic_revert:
.revert:	; runs the fade in transition backwards
		; run frame timer
		subq.b	#1,(v_palette_timer).w
		bpl.s	.return2
		move.b	#3,(v_palette_timer).w

		; decrement palette frame and update Sonic's palette
		lea		(CyclingPal_SSTransformation).l,a0
		move.w	(v_palette_frame).w,d0
		subq.w	#8,(v_palette_frame).w		; previous frame
		bcc.s	+							; branch, if it isn't the first frame
		clr.w	(v_palette_frame).w
		clr.b	(f_super_palette).w			; stop palette cycle

+
		lea		(v_palette+4).w,a1
		move.l	(a0,d0.w),(a1)+
		move.l	4(a0,d0.w),(a1)

		; underwater palette
		cmpi.b	#id_LZ,(v_zone).w			; are we in Labyrinth Zone?
		bne.s	.return2					; if not, branch
		lea		(CyclingPal_LZUWTransformation).l,a0
		cmpi.b	#3,(v_act).w				; are we in act 4 (SBZ3)?
		bne.s	+							; if not, branch
		lea		(CyclingPal_SBZ3UWTransformation).l,a0
	
+
		lea		(v_palette_water+4).w,a1
		move.l	(a0,d0.w),(a1)+
		move.l	4(a0,d0.w),(a1)

.return2:
	rts
; ===========================================================================
; loc_21E6: PalCycle_SuperSonic_normal:
.normal:
		; run frame timer
		subq.b	#1,(v_palette_timer).w
		bpl.s	.return3
		move.b	#7,(v_palette_timer).w

		; increment palette frame and update Sonic's palette
		lea		(CyclingPal_SSTransformation).l,a0
		move.w	(v_palette_frame).w,d0
		addq.w	#8,(v_palette_frame).w		; next frame
		cmpi.w	#$78,(v_palette_frame).w	; is it the last frame?
		bls.s	+							; if not, branch
		move.w	#$30,(v_palette_frame).w	; reset frame counter (Super Sonic's normal palette cycle starts at $30. Everything before that is for the palette fade)

+
		lea		(v_palette+4).w,a1
		move.l	(a0,d0.w),(a1)+
		move.l	4(a0,d0.w),(a1)

		; underwater palettes
		cmpi.b	#id_LZ,(v_zone).w			; are we in Labyrinth Zone?
		bne.s	.return3					; if not, branch
		lea		(CyclingPal_LZUWTransformation).l,a0
		cmpi.b	#3,(v_act).w				; are we in act 4 (SBZ3)?
		bne.s	+							; if not, branch
		lea		(CyclingPal_SBZ3UWTransformation).l,a0

+
		lea		(v_palette_water+4).w,a1
		move.l	(a0,d0.w),(a1)+
		move.l	4(a0,d0.w),(a1)

.return3:
		rts
; End of function PalCycle_SuperSonic
; ===========================================================================
;----------------------------------------------------------------------------
;Palette for transformation to Super Sonic
;----------------------------------------------------------------------------
CyclingPal_SSTransformation:
	if ProtoSonicPalette=1
	binclude	"palette/Cycle - Super Sonic - Proto.bin"
	else
	binclude	"palette/Cycle - Super Sonic.bin"
	endif
;----------------------------------------------------------------------------
;Palette for transformation to Super Sonic while underwater in LZ
;----------------------------------------------------------------------------
CyclingPal_LZUWTransformation:
	binclude	"palette/Cycle - LZ UW Super Sonic.bin"
;----------------------------------------------------------------------------
;Palette for transformation to Super Sonic while underwater in SBZ3
;----------------------------------------------------------------------------
CyclingPal_SBZ3UWTransformation:
	binclude	"palette/Cycle - SBZ3 UW Super Sonic.bin"
; ===========================================================================
	endif
	
	; These will contain various sets of fading effects.
	; Full fade to/from black by MarkeyJester
	; Full fade to/from white by RetroKoH
	; Other fading color effects by RetroKoH
		include "_inc/PaletteFadeIn.asm"
		include "_inc/PaletteFadeOut.asm"
		include "_inc/PaletteFadeWhiteIn.asm"	; PaletteWhiteIn: (Special Stage Fade Out)
		include "_inc/PaletteFadeWhiteOut.asm"	; PaletteWhiteOut: (Special Stage Fade Out)

; ---------------------------------------------------------------------------
; Palette cycling routine - Sega logo
; ---------------------------------------------------------------------------

PalCycle_Sega:
		tst.b	(v_pcyc_time+1).w				; is light scanning effect done?
		bne.s	PCycSega_FadeIn					; if yes, branch

	; First part of the Sega screen palette cycle (the "light scan effect")
		lea		(v_palette_line_2).w,a1			; set target start palette line (affects line 2-4 overall)
		lea		(Pal_Sega1).l,a0				; get palette cycle colors for the light scanning effect
		moveq	#(Pal_Sega1_end-Pal_Sega1)/2-1,d1	; set size of colors to write (6 in total)
		move.w	(v_pcyc_num).w,d0				; load current palcycle position (initialized to -$A)


	; loc_2020:
	.findScanStart:
		bpl.s	.doLightScan					; has start position been found? if yes, branch (d0 >= 0)
		addq.w	#2,a0							; get next color in Pal_Sega1
		subq.w	#1,d1							; set to load one less color
		addq.w	#2,d0							; go to next starting color for light effect
		bra.s	.findScanStart					; loop until current position has been found
; ===========================================================================

	; loc_202A:
	.doLightScan:
		move.w	d0,d2							; get current target position
		andi.w	#$1E,d2							; limit to one palette line ($20 bytes)
		bne.s	.notTransparent1				; is it the first (transparent) color? if not, branch
		addq.w	#2,d0							; skip over transparent color

	; loc_2034:
	.notTransparent1:
		cmpi.w	#v_palette_line_4-v_palette_line_1,d0	; (=$60) would we write past the last palette entry?
		bhs.s	.writeNoMore					; if yes, do not write new color
		move.w	(a0)+,(a1,d0.w)					; write current light scan color to palette buffer

	; loc_203E:
	.writeNoMore:
		addq.w	#2,d0							; go to next starting color for light effect
		dbf		d1,.doLightScan					; loop until all colors have been written

	; Palette dumping is done, update next offset or set to next part
		move.w	(v_pcyc_num).w,d0				; load current palcycle position
		addq.w	#2,d0							; go to next starting color
		move.w	d0,d2							; get current target position
		andi.w	#$1E,d2							; limit to one palette line ($20 bytes)
		bne.s	.notTransparent2				; is it the first (transparent) color? if not, branch
		addq.w	#2,d0							; skip over transparent color

	; loc_2054:
	.notTransparent2:
		cmpi.w	#v_palette_line_4-v_palette_line_1+4,d0	; (=$64) has light scan effect finished?
		blt.s	.scanNotDone					; if not, branch
		move.w	#(4<<8)+1,(v_pcyc_time).w		; set delay between fade-in increments (high byte) and "light scan done" flag (low byte)
		moveq	#-6*2,d0						; set starting offset for fade-in palette (gets set to 0 for first fade-in step)

	; loc_2062:
	.scanNotDone:
		move.w	d0,(v_pcyc_num).w
		moveq	#1,d0							; clear Z-flag (possibly for a return signal, but now unsued)
		rts										; return
; ===========================================================================
; ---------------------------------------------------------------------------
; Second part of the Sega screen palette cycle (the fade-in)
; ---------------------------------------------------------------------------

; loc_206A:
PCycSega_FadeIn:
		subq.b	#1,(v_pcyc_time).w				; decrement delay until next brightness increase
		bpl.s	.delayFadeIn					; does delay time remain? if yes, branch

		move.b	#4,(v_pcyc_time).w				; reset delay between fade-in increments
		move.w	(v_pcyc_num).w,d0				; get current fade-in position
		addi.w	#6*2,d0							; go to next set of colors
		cmpi.w	#(6*2)*4,d0						; have four color sets been done?
		blo.s	.doFadeIn						; if not, do next fade-in step

		moveq	#0,d0							; set Z-flag (possibly for a return signal, but now unsued)
		rts										; return
; ===========================================================================

; loc_2088:
.doFadeIn:
		move.w	d0,(v_pcyc_num).w				; remember position for next fade-in increment
		lea		(Pal_Sega2).l,a0				; get palette cycle colors for the fade-in effect
		lea		(a0,d0.w),a0					; go to relevant color data
		lea		(v_palette_line_1+$04).w,a1		; set to write past transparent and pure-white color
		move.l	(a0)+,(a1)+						; write colors 1 and 2 to buffer
		move.l	(a0)+,(a1)+						; write colors 3 and 4 to buffer
		move.w	(a0)+,(a1)						; write color 5 to buffer

		; Main palette dumping is done, fill remaining palette buffer with 6th color
		lea		(v_palette_line_2).w,a1			; start from second palette line (up to fourth one)
		moveq	#0,d0							; clear d0
		moveq	#((v_palette_line_4-v_palette_line_1)/2)-3-1,d1 ; (=$2C) write 3 lines, minus skipped transparent colors, minus 1

; loc_20A8:
.fillRest:
		move.w	d0,d2							; get current target position
		andi.w	#$1E,d2							; limit to one palette line ($20 bytes)
		bne.s	.notTransparent3				; is it the first (transparent) color? if not, branch
		addq.w	#2,d0							; skip over transparent color

; loc_20B2:
.notTransparent3:
		move.w	(a0),(a1,d0.w)					; write fill color to current palette slot (and don't advance index)
		addq.w	#2,d0							; go to next palette target
		dbf		d1,.fillRest					; loop until remaining palette has been filled completely

; loc_20BC:
.delayFadeIn:
		moveq	#1,d0							; clear Z-flag (possibly for a return signal, but now unsued)
		rts										; return
; End of function PalCycle_Sega
; ===========================================================================
; >>> Palette cycle data used for Sega screen
Pal_Sega1:	bincludeEndMarker	"palette/Sega1.bin"
Pal_Sega2:	bincludeEndMarker	"palette/Sega2.bin"
; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to load main palettes into the fading buffer.
; These get displayed once PaletteFadeIn/PaletteWhiteIn is called.

; input:
; d0 = index number for palette
; ---------------------------------------------------------------------------

; PalLoad1:
PalLoad_Fade:
		lea		(Pal_Index).l,a1				; get palette pointers
		lsl.w	#3,d0							; multiply input ID by 8 (size of one palette index entry)
		adda.w	d0,a1							; add to palette index pointer to get relevant palette entry
		movea.l	(a1)+,a2						; get palette data address
		movea.w	(a1)+,a3						; get target RAM address
		adda.w	#v_palette_fading-v_palette,a3	; load to palette fade-in buffer instead of active palette buffer (+$80)
		move.w	(a1)+,d7						; get length of palette data

	.loop:
		move.l	(a2)+,(a3)+						; move two colors from palette data to palette buffer RAM
		dbf		d7,.loop						; loop until all colors are loaded
		rts										; return
; End of function PalLoad_Fade
; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to directly load main palettes to the active palette.
; Same as PalLoad_Fade, but without adding $80.
; ---------------------------------------------------------------------------

; PalLoad2:
PalLoad:
		lea		(Pal_Index).l,a1				; get palette pointers
		lsl.w	#3,d0							; multiply input ID by 8 (size of one palette index entry)
		adda.w	d0,a1							; add to palette index pointer to get relevant palette entry
		movea.l	(a1)+,a2						; get palette data address
		movea.w	(a1)+,a3						; get target RAM address
		move.w	(a1)+,d7						; get length of palette data

	.loop:
		move.l	(a2)+,(a3)+						; move two colors from palette data to palette buffer RAM
		dbf		d7,.loop						; loop until all colors are loaded
		rts										; return
; End of function PalLoad
; ===========================================================================

	if SevenEmeralds
; ---------------------------------------------------------------------------
; Subroutine to load in proper flower colors to overwrite the 7th emerald's cyan colors.
; ---------------------------------------------------------------------------

PalLoad_EndFlowers:
		lea		Pal_EndFlowers,a2				; get palette data address
		lea		v_palette_fading+$2C,a3			; get target RAM address
		move.l	(a2)+,(a3)+						; move data to RAM
		move.l	(a2)+,(a3)+						; don't need to loop for two moves
		rts	
; End of function PalLoad_EndFlowers
; ===========================================================================
	endif

; ---------------------------------------------------------------------------
; Subroutine to load underwater palettes into the water fading buffer.
; These get displayed once PaletteFadeIn/PaletteWhiteIn is called.
; ---------------------------------------------------------------------------

; PalLoad3_Water:
PalLoad_Fade_Water:
		lea		(Pal_Index).l,a1				; get palette pointers
		lsl.w	#3,d0							; multiply input ID by 8 (size of one palette index entry)
		adda.w	d0,a1							; add to palette index pointer to get relevant palette entry
		movea.l	(a1)+,a2						; get palette data address
		movea.w	(a1)+,a3						; get target RAM address
		suba.w	#v_palette-v_palette_water,a3	; load to (water) palette fade-in buffer instead of active palette buffer
		move.w	(a1)+,d7						; get length of palette data

	.loop:
		move.l	(a2)+,(a3)+						; move two colors from palette data to palette buffer RAM
		dbf		d7,.loop						; loop until all colors are loaded
		rts										; return
; End of function PalLoad_Fade_Water
; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to directly load underwater palettes to the active palette.
; Same as PalLoad_Fade_Water, but writing $80 before it.
; ---------------------------------------------------------------------------

; PalLoad4_Water:
PalLoad_Water:
		lea		(Pal_Index).l,a1				; get palette pointers
		lsl.w	#3,d0							; multiply input ID by 8 (size of one palette index entry)
		adda.w	d0,a1							; add to palette index pointer to get relevant palette entry
		movea.l	(a1)+,a2						; get palette data address
		movea.w	(a1)+,a3						; get target RAM address
		suba.w	#v_palette-v_palette_water_fading,a3	; load to active (water) palette buffer instead of main active palette buffer
		move.w	(a1)+,d7						; get length of palette data

.loop:
		move.l	(a2)+,(a3)+						; move two colors from palette data to palette buffer RAM
		dbf		d7,.loop						; loop until all colors are loaded
		rts										; return
; End of function PalLoad_Water
; ===========================================================================

	if DynamicPalettes
		include	"_inc/Palette Pointers - Dynamic Palettes.asm"
	else
		include	"_inc/Palette Pointers.asm"
	endif

; ---------------------------------------------------------------------------
; Palette data bincludes
; ---------------------------------------------------------------------------

	if ~~FadeInSEGA
Pal_SegaBG:		bincludeEndMarker	"palette/Sega Background.bin"
	endif

Pal_Title:		bincludeEndMarker	"palette/Title Screen.bin"

	if NewLevelSelect
Pal_LevelSel:	bincludeEndMarker	"palette/Level Select (S2).bin"
Pal_LevSelIcons:	include "palette/S2 Level Select/Icons.asm"
Pal_LevSelIcons_end:
	else
Pal_LevelSel:	bincludeEndMarker	"palette/Level Select.bin"
	endif

; ---------------------------------------------------------------------------
	if ProtoSonicPalette
Pal_Sonic:		bincludeEndMarker	"palette/Sonic - Proto.bin"
	else
Pal_Sonic:		bincludeEndMarker	"palette/Sonic.bin"
	endif

	if GHZForeverPal
Pal_GHZ:		bincludeEndMarker	"palette/Green Hill Zone - Forever.bin"
	else
Pal_GHZ:		bincludeEndMarker	"palette/Green Hill Zone - Original.bin"
	endif

Pal_LZ:			bincludeEndMarker	"palette/Labyrinth Zone.bin"
Pal_LZWater:	bincludeEndMarker	"palette/Labyrinth Zone Underwater.bin"
Pal_MZ:			bincludeEndMarker	"palette/Marble Zone.bin"
Pal_SLZ:		bincludeEndMarker	"palette/Star Light Zone.bin"
Pal_SYZ:		bincludeEndMarker	"palette/Spring Yard Zone.bin"
Pal_SBZ1:		bincludeEndMarker	"palette/SBZ Act 1.bin"
Pal_SBZ2:		bincludeEndMarker	"palette/SBZ Act 2.bin"
Pal_Special:	bincludeEndMarker	"palette/Special Stage.bin"

	if NewSBZ3LevelArt
Pal_SBZ3:		bincludeEndMarker	"palette/SBZ Act 3 - New.bin"
Pal_SBZ3Water:	bincludeEndMarker	"palette/SBZ Act 3 Underwater - New.bin"
	else
Pal_SBZ3:		bincludeEndMarker	"palette/SBZ Act 3.bin"
Pal_SBZ3Water:	bincludeEndMarker	"palette/SBZ Act 3 Underwater.bin"
	endif

Pal_LZSonWater:	bincludeEndMarker	"palette/Sonic - LZ Underwater.bin"
Pal_SBZ3SonWat:	bincludeEndMarker	"palette/Sonic - SBZ3 Underwater.bin"
; ---------------------------------------------------------------------------

Pal_SSResult:	bincludeEndMarker	"palette/Special Stage Results.bin"
Pal_Continue:	bincludeEndMarker	"palette/Special Stage Continue Bonus.bin"


; Ending palettes (Use alt palettes if 7th emerald is present)
	if SevenEmeralds
; ---------------------------------------------------------------------------
	if GHZForeverPal
Pal_Ending:		bincludeEndMarker	"palette/Ending - SuperMod - Forever.bin"
	else
Pal_Ending:		bincludeEndMarker	"palette/Ending - SuperMod - Original.bin"
	endif
Pal_EndFlowers:	bincludeEndMarker	"palette/Ending - SuperMod - Flowers.bin"
; ---------------------------------------------------------------------------
	else
; ---------------------------------------------------------------------------
	if GHZForeverPal
Pal_Ending:		bincludeEndMarker	"palette/Ending - Forever.bin"
	else
Pal_Ending:		bincludeEndMarker	"palette/Ending - Original.bin"
	endif
; ---------------------------------------------------------------------------
	endif

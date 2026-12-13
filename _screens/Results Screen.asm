; ---------------------------------------------------------------------------
; Results screen (Sonic 1: 8-bit styled mod)
; ---------------------------------------------------------------------------

GM_Results:
		bsr.w	PaletteFadeOut
		disable_ints
		move.w	(v_vdp_buffer1).w,d0
		andi.b	#$BF,d0
		move.w	d0,(vdp_control_port).l
		lea		(vdp_control_port).l,a6
		move.w	#$8004,(a6)					; 8 colour mode
		move.w	#$8700,(a6)					; background colour
		clr.b	(f_water).w
		move.w	#$8C81,(a6)					; H res 40 cells, no interlace, S/H disabled
		bsr.w	ClearScreen
	;	enable_ints
		clr.b	(f_levelstarted).w			; RetroKoH S3K Rings Manager
		clr.b	(f_timecount).w				; stop time during this screen

		ResetDMAQueue						; Mercury Use DMA Queue

		clearRAM v_objspace

		moveq	#palid_Sonic,d0
		bsr.w	PalLoad_Fade				; load continue	screen palette
		move.w	#$E64,(v_palette_fading).l	; Set background color dynamically

		jsr		GotThroughAct_SMS

		clr.l	(v_screenposx).w
		move.l	#$1000000,(v_screenposy).w	; Maybe this would help with the water glitch?
		jsr		(ExecuteObjects).l
		jsr		(BuildSprites).l

		clr.l	(v_fg_scroll_flags).w		; FG and BG1
		clr.l	(v_bg2_scroll_flags).w		; BG2 and BG3
		clr.b	(f_water_pal_full).w		; $FFFFF64E in your build
		move.b	#1,(f_scorecount).w			; draw the starting score

		move.b	#$C,(v_vbla_routine).w
		bsr.w	WaitForVBlank
		move.w	(v_vdp_buffer1).w,d0
		ori.b	#$40,d0
		move.w	d0,(vdp_control_port).l
		bsr.w	PaletteFadeIn

; ---------------------------------------------------------------------------
; Results screen main loop
; ---------------------------------------------------------------------------

Results_MainLoop:
		move.b	#$C,(v_vbla_routine).w
		bsr.w	WaitForVBlank
		jsr		(ExecuteObjects).l
		jsr		(BuildSprites).l

		cmpi.b	#id_Results,(v_gamemode).w
		bne.s	.exit

		tst.b	(f_restart).w
		beq.s	Results_MainLoop
		move.b	#id_Level,(v_gamemode).w

	.exit:
		rts
; ===========================================================================
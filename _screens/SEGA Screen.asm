; ---------------------------------------------------------------------------
; Sega screen
; ---------------------------------------------------------------------------

GM_Sega:
		move.b	#bgm_Stop,d0
		bsr.w	QueueSound1 				; stop music
		bsr.w	ClearPLC
		bsr.w	PaletteFadeOut
; ---------------------------------------------------------------------------

		lea		(vdp_control_port).l,a6
		move.w	#$8004,(a6)					; use 8-colour mode
		move.w	#$8200+(vram_fg>>10),(a6)	; set foreground nametable address
		move.w	#$8400+(vram_bg>>13),(a6)	; set background nametable address
		move.w	#$8700,(a6)					; set background colour (palette entry 0)
		move.w	#$8B00,(a6)					; full-screen vertical scrolling
		clr.b	(f_water_pal_full).w
		disable_ints
		move.w	(v_vdp_buffer1).w,d0
		andi.b	#$BF,d0
		move.w	d0,(vdp_control_port).l
		bsr.w	ClearScreen

		moveq	#plcid_Sega,d0			; load patterns through PLC list
		bsr.w	QuickPLC			; decompress PLC list now and return once done

		lea		(v_ram_start).l,a1
		lea		(Eni_SegaLogo).l,a0			; load Sega	logo mappings
		move.w	#make_art_tile(ArtTile_Sega_Tiles,0,FALSE),d0
		bsr.w	EniDec

		copyTilemap	v_ram_start,vram_bg+$510,24,8
		copyTilemap	(v_ram_start+24*8*2),vram_fg,40,28

		tst.b   (v_megadrive).w									; is console Japanese?
		bmi.s   .loadpal
		copyTilemap	(v_ram_start+$A40),vram_fg+$53A,3,2	; hide "TM" with a white rectangle

.loadpal:
	; RetroKoH Fade In SEGA background
	if FadeInSEGA
		lea		(v_palette_fading).l,a3
		moveq	#$3F,d7

.loop:
		move.w	#cWhite,(a3)+	; move data to RAM
		dbf		d7,.loop

		bsr.w	PaletteFadeIn
	else
		moveq	#palid_SegaBG,d0
		bsr.w	PalLoad						; load Sega logo palette
	endif
	; Fade In SEGA Background End

		move.w	#-$A,(v_pcyc_num).w
		moveq	#0,d0
		move.w	d0,(v_pcyc_time).w
		move.w	d0,(v_pal_buffer+$12).w
		move.w	d0,(v_pal_buffer+$10).w
		move.w	(v_vdp_buffer1).w,d0
		ori.b	#$40,d0
		move.w	d0,(vdp_control_port).l

Sega_WaitPal:
		move.b	#2,(v_vbla_routine).w
		bsr.w	WaitForVBlank
		bsr.w	PalCycle_Sega
		bne.s	Sega_WaitPal

		move.b	#bgm_SEGA,d0
		jsr		(Play_Music).w					; play "SEGA" sound
		move.b	#$14,(v_vbla_routine).w
		bsr.w	WaitForVBlank
		move.w	#3*60,(v_countdown).w			; 3 seconds (StockDriver: $1E)

Sega_WaitEnd:
		move.b	#$14,(v_vbla_routine).w			; (other driver branches use #2)
		bsr.w	WaitForVBlank
		tst.w	(v_countdown).w
		beq.s	Sega_GotoTitle
		andi.b	#btnStart,(v_jpadpressed_actual).w		; is Start button pressed?
		beq.s	Sega_WaitEnd					; if not, branch

	if SaveProgressMod
Sega_GotoTitle:
		tst.b	(v_sram_errorcode).w
		bne.s	.nosram
		move.b	#id_Title,(v_gamemode).w		; go to title screen
		rts

.nosram:
		move.b	#id_SRAMError,(v_gamemode).w	; go to error screen
		rts
; ===========================================================================

		include "_inc/SRAM Error Screen.asm"
	else
Sega_GotoTitle:
		move.b	#bgm_StopSEGA,d0
		jsr		(Play_Music).w					; play "SEGA" sound

		; wait stop SEGA sound
		move.b	#2,(v_vbla_routine).w
		bsr.w	WaitForVBla

		move.b	#id_Title,(v_gamemode).w		; go to title screen
		rts
; ===========================================================================
	endif
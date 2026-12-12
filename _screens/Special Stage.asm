; ---------------------------------------------------------------------------
; Special Stage
; ---------------------------------------------------------------------------

GM_Special:
		move.w	#sfx_EnterSS,d0
		bsr.w	QueueSound2							; play special stage entry sound
		bsr.w	PaletteWhiteOut						; fade to white from previous gamemode
; ---------------------------------------------------------------------------

	; load special stage patterns
		disable_ints
		lea		(vdp_control_port).l,a6
		move.w	#$8B03,(a6)							; 1-pixel line scroll mode
		move.w	#$8004,(a6)							; normal (8-color) mode
		move.w	#$8A00+175,(v_hbla_hreg).w
		move.w	#$9011,(a6)							; 64x64 cell plane size
		move.w	(v_vdp_buffer1).w,d0
		andi.b	#$BF,d0
		move.w	d0,(vdp_control_port).l
		bsr.w	ClearScreen
		
		ResetDMAQueue								; Flamewing Ultra DMA Queue

		enable_ints
		fillVRAM	0, ArtTile_SS_Plane_1*tile_size+plane_size_64x32, ArtTile_SS_Plane_5*tile_size
		bsr.w	SS_BGLoad
		moveq	#plcid_SpecialStage,d0
		bsr.w	QuickPLC							; load special stage patterns
		
		bsr.w	LoadSSRingFrame

		clearRAM v_objspace
		clearRAM v_levelvariables
		clearRAM v_timingvariables
		clearRAM v_ngfx_buffer

		moveq	#0,d0
		move.b	d0,(f_water_pal_full).w
		move.b	d0,(f_restart).w
		moveq	#palid_Special,d0
		bsr.w	PalLoad_Fade						; load special stage palette
		jsr		(SS_Load).l							; load SS layout data
		moveq	#0,d0
		move.l	d0,(v_screenposx).w
		move.l	d0,(v_screenposy).w
		_move.l	#SonicSpecial,(v_player+obAddr).w		; load special stage Sonic object
		_move.l	#SpecialCursor,(v_playerdust+obAddr).w	; load new debug cursor object (RetroKoH)

	if DynamicSpecialStageWalls	; Mercury Dynamic Special Stage Walls
		move.b	#$FF,(v_ssangleprev).w				; fill previous angle with obviously false value to force an update

	if HUDInSpecialStage	; Mercury HUD in Special Stage
		move.b	#1,(f_timecount).w					; update time counter
		move.b	#1,(f_scorecount).w					; update score counter
		move.l	d0,(v_time).w						; reset time

	if TimeLimitInSpecialStage	; Mercury Time Limit In Special Stage
		move.b	#1,(v_timemin).w					; start with 1:00 on the clock
	endif	; Time Limit In Special Stage End

		jsr		(Hud_Base_SS).l						; load basic HUD gfx
	endif	; HUD in Special Stage End

	endif	; Dynamic Special Stage Walls End

		bsr.w	PalCycle_SS

	if S4SpecialStages
		move.w	#$100,(v_ssrotate).w				; set stage rotation speed
	else
		move.w	#$40,(v_ssrotate).w					; set stage rotation speed
	endif

	if ~~AmbienceMode
		moveq	#bgm_SpecialStage,d0
		bsr.w	QueueSound1							; play special stage BG	music
	endif

		lea		DemoDataPtr(pc),a1
		moveq	#6,d0								; use demo #6
		add.w	d0,d0								; Filter: *2 instead of *4
		movea.w	(a1,d0.w),a1						; Filter: Changed from .l to .w
		move.b	1(a1),(v_btnpushtime2).w			; load 1st button press duration (v_demo_input_time)
		subq.b	#1,(v_btnpushtime2).w
		moveq	#0,d0
		move.w	d0,(v_ssangle).w					; set stage angle to "upright"
		move.w	d0,(v_btnpushtime1).w
		move.w	d0,(v_rings).w
		move.b	d0,(v_lifecount).w
		move.w	#RingsLivesFactor,(v_ringlife).w
		move.w	d0,(v_debuguse).w
		move.w	#1800,(v_countdown).w				; set timer to 30 seconds (used for demo)
;		tst.b	(f_debugcheat).w					; has debug cheat been entered?
;		beq.s	SS_NoDebug							; if not, branch
;		btst	#bitA,(v_jpadheld_actual).w			; is A button pressed?
;		beq.s	SS_NoDebug							; if not, branch
		move.b	#1,(f_debugmode).w					; enable debug mode

SS_NoDebug:
		move.w	(v_vdp_buffer1).w,d0
		ori.b	#$40,d0
		move.w	d0,(vdp_control_port).l
		bsr.w	PaletteWhiteIn
	if HUDInSpecialStage=1
		move.b	#2,(f_levelstarted).w				; Mercury HUD In Special Stage
	endif

; ---------------------------------------------------------------------------
; Main Special Stage loop
; ---------------------------------------------------------------------------

SS_MainLoop:
		bsr.w	PauseGame
		move.b	#$A,(v_vbla_routine).w
		bsr.w	WaitForVBla

	if HUDInSpecialStage=1	; Mercury HUD in Special Stage
		addq.w	#1,(v_framecount).w					; add 1 to level timer
	endc	; HUD in Special Stage End

		bsr.w	MoveSonicInDemo
		move.w	(v_jpadheld_actual).w,(v_jpadheld_dup).w
		jsr		(SpecialObjects).l					; run SS Sonic and Debug Cursor objects only

		bsr.w	LoadSSRingFrame

	if (HUDInSpecialStage&HUDScrolling)
		tst.b	(f_timecount).w
		beq.s	.remove
		cmpi.b	#$90,(v_hudscrollpos).w
		beq.s	SS_SkipHUDScroll
		addq.b	#4,(v_hudscrollpos).w
		bra.s	SS_SkipHUDScroll

	.remove:
		tst.b	(v_hudscrollpos).w
		beq.s	SS_SkipHUDScroll
		subq.b	#2,(v_hudscrollpos).w

SS_SkipHUDScroll:
	endif

		jsr		(BuildSprites_Objects).l
		jsr		(SS_ShowLayout).l					; display layout
		bsr.w	SS_BGAnimate						; animate background
		tst.w	(f_demo).w							; is demo mode on?
		beq.s	.not_demo							; if not, branch
		tst.w	(v_countdown).w						; is there time left on the demo?
		beq.w	SS_ToSegaScreen						; if not, branch

	.not_demo:
		cmpi.b	#id_Special,(v_gamemode).w			; is game mode $10 (special stage)?
		beq.w	SS_MainLoop							; if yes, branch

		tst.w	(f_demo).w							; is demo mode on?
		bne.w	SS_ToLevel							; if yes, branch
		move.b	#id_Level,(v_gamemode).w			; set screen mode to $0C (level)
		cmpi.w	#(id_SBZ<<8)+3,(v_zone).w			; is level number higher than FZ?
		blo.s	.level_ok							; if not, branch
		clr.w	(v_zone).w							; set to GHZ1

	.level_ok:
		move.w	#60,(v_countdown).w					; set delay time to 1 second
		move.w	#$3F,(v_pfade_start).w
		clr.w	(v_palchgspeed).w

SS_FinishLoop:
		move.b	#$16,(v_vbla_routine).w
		bsr.w	WaitForVBla
		bsr.w	MoveSonicInDemo
		move.w	(v_jpadheld_actual).w,(v_jpadheld_dup).w
		jsr		(SpecialObjects).l
		jsr		(BuildSprites_Objects).l
		jsr		(SS_ShowLayout).l
		bsr.w	SS_BGAnimate
		subq.w	#1,(v_palchgspeed).w
		bpl.s	.leave_palette						; branch if palette timer is 0 or higher
		move.w	#2,(v_palchgspeed).w				; set palette update delay to 2 frames
		bsr.w	WhiteOut_ToWhite					; fade to white in increments

	.leave_palette:
		tst.w	(v_countdown).w						; has timer hit 0?
		bne.s	SS_FinishLoop						; if not, branch

		disable_ints
		lea		(vdp_control_port).l,a6
		move.w	#$8200+(vram_fg>>10),(a6)			; set foreground nametable address
		move.w	#$8400+(vram_bg>>13),(a6)			; set background nametable address
		move.w	#$9001,(a6)							; 64x32 cell plane size
		bsr.w	ClearScreen

	; RetroKoH Optimal Title Cards for VRAM/SpritePiece Reduction
		locVRAM	ArtTile_Title_Card*tile_size,d1

		lea		Art_TitCardSpecStage,a0												; load title card patterns
		move.l	#((Art_TitCardSpecStage_End-Art_TitCardSpecStage)/tile_size)-1,d0	; # of tiles
		
		move.b	(v_emeralds).w,d2	; do you have ANY chaos emeralds?
		beq.s	.load				; if not, branch
		lea		Art_TitCardChaosEmlds,a0											; load title card patterns
		move.l	#((Art_TitCardChaosEmlds_End-Art_TitCardChaosEmlds)/tile_size)-1,d0	; # of tiles
		
		cmpi.b	#emldCount,d2		; do you have all chaos	emeralds?
		bne.s	.load				; if not, branch
		lea		Art_TitCardSonic,a0													; load title card patterns
		move.l	#((Art_TitCardSonic_End-Art_TitCardSonic)/tile_size)-1,d0			; # of tiles
		jsr		(LoadUncArt).w
		
		locVRAM	(ArtTile_Title_Card+$12)*tile_size,d1
		lea		Art_TitCardGotThemAll,a0											; load title card patterns
		move.l	#((Art_TitCardGotThemAll_End-Art_TitCardGotThemAll)/tile_size)-1,d0	; # of tiles
		
	.load:
		jsr		(LoadUncArt).w

	; TheBlad768/AURORA☆FIELDS/RetroKoH Title Card Optimization
        lea    SSResults_UncList(pc),a1
		locVRAM	(ArtTile_Title_Card+$32)*tile_size,d1
        jsr    (LoadUncArt2).w
	; Title Card Optimization End
	
	if PerfectBonusEnabled
		lea		Art_Perfect,a0									; load title card patterns
		move.l	#((Art_Perfect_End-Art_Perfect)/tile_size)-1,d0	; # of tiles
		locVRAM ArtTile_Perfect*tile_size,d1
		jsr		(LoadUncArt).w									; load uncompressed art
	endif
	; Optimal Title Cards End

		bra.s	LoadSSBase							; Added a short branch so I could include the table below
; ===========================================================================

SSResults_UncList:
		dc.w 2-1

		dc.l Art_TitCardBonuses
		dc.w ((Art_TitCardBonuses_End-Art_TitCardBonuses)/tile_size)-1
		dc.l Art_TitCardOval
		dc.w Art_TitCardOvalCt
; ===========================================================================

LoadSSBase:
		jsr		(Hud_Base).l

	; Mercury Use DMA Queue
		ResetDMAQueue
	; Use DMA Queue End

		enable_ints
		moveq	#palid_SSResult,d0
		bsr.w	PalLoad								; load results screen palette
		moveq	#plcid_Main,d0
		bsr.w	NewPLC
		moveq	#plcid_SSResult,d0
		bsr.w	AddPLC								; load results screen patterns
		move.b	#1,(f_scorecount).w					; update score counter
		move.b	#1,(f_endactbonus).w				; update ring bonus counter
		move.w	(v_rings).w,d0
		add.w	d0,d0								; multiply by 10
		move.w	d0,d1								; Optimization from S1 in S.C.E.
		add.w	d0,d0
		add.w	d0,d0
		add.w	d1,d0
		move.w	d0,(v_ringbonus).w					; set rings bonus
		
	if PerfectBonusEnabled
		tst.w	(v_perfectringsleft).w				; did Sonic get all the rings?
		bne.s	.noperfect
		move.w	#PerfectScore,(v_perfectbonus).w	; set perfect bonus
	.noperfect:
	endif

	if ~~AmbienceMode
		move.w	#bgm_GotThrough,d0
		bsr.w	QueueSound2							; play end-of-level music
	endif

		clearRAM v_objspace							; clear object RAM

		_move.l	#SSResult,(v_ssrescard+obAddr).w	; load results screen object

	if HUDInSpecialStage
		clr.b	(f_levelstarted).w					; remove HUD
	endif

SS_NormalExit:
		bsr.w	PauseGame
		move.b	#$C,(v_vbla_routine).w
		bsr.w	WaitForVBla
		addq.w	#1,(v_framecount).w					; add 1 to level timer (now used for emerald flickering)
		jsr		(ExecuteObjects).l
		jsr		(BuildSprites).l
		bsr.w	RunPLC
		tst.b	(f_restart).w
		beq.s	SS_NormalExit
		tst.l	(v_plc_buffer).w
		bne.s	SS_NormalExit
		move.w	#sfx_EnterSS,d0
		bsr.w	QueueSound2							; play special stage exit sound
		bra.w	PaletteWhiteOut
; ===========================================================================

SS_ToSegaScreen:
		move.b	#id_Sega,(v_gamemode).w				; goto Sega screen
		rts

SS_ToLevel:	; Check if branch to this is needed
		cmpi.b	#id_Level,(v_gamemode).w
		beq.s	SS_ToSegaScreen
		rts
; ===========================================================================
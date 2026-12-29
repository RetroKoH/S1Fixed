; ---------------------------------------------------------------------------
; Level
; ---------------------------------------------------------------------------

GM_Level:
		bset	#7,(v_gamemode).w			; add $80 to screen mode (for pre level sequence)

	; Determine visual zone and act before loading title card art
		move.w	(v_zone).w,d0
		cmpi.w	#(id_LZ<<8)+3,d0			; is the current level SBZ3 (LZ4)?
		bne.s	.check_fz					; if not, branch
		move.w	#(id_SBZ<<8)+2,d0			; note as SBZ3 visually
		bra.s	.store_visual

	.check_fz:
		cmpi.w	#(id_SBZ<<8)+2,d0			; is the current level Final Zone (SBZ3)?
		bne.s	.store_visual				; if not, branch
		move.w	#(id_FinalZone<<8)+2,d0		; note as Final Zone, visually

	.store_visual:
		move.w	d0,(v_visualzone).w			; store zone/act to be displayed visually

		tst.w	(f_demo).w
		bmi.s	Level_NoMusicFade

	if AmbienceMode
; ---------------------------------------------------------------------------
		move.w	#bgm_Stop,d0				; stop sound in Ambience mode
; ---------------------------------------------------------------------------
	else
; ---------------------------------------------------------------------------
	if MusicContinues
		tst.b	(f_deathflag).w				; are we restarting from death?
		beq.s	.fade						; if no, fade out.

		move.b	(v_lastbgmplayed).w,d0		; load the last BGM played?
		cmp.b	(v_currentzonebgm).w,d0		; does it match this level's BGM?
		bne.s	.fade						; if no, fade out music

	; if we aren't fading out music, check for tempo increase from speed shoes
	; and reset tempo to avoid erroneously restarting with faster music
		lea		(v_snddriver_ram).w,a1
		btst	#f_1up_playing,SMPS_RAM.variables.bitfield2(a1)		; is 1-Up playing?
		beq.s	.checktempo											; if not, branch to check current tempo
		lea		SMPS_RAM.variables_backup-SMPS_RAM.variables(a1),a1	; if yes, direct a1 to the copy instead

	.checktempo:
		btst	#f_speedup,SMPS_RAM.variables.bitfield2(a1)	; is music sped up?
		beq.s	Level_NoMusicFade							; if not, branch

	.restoretempo:
		move.w	#bgm_Slowdown,d0			; slow down BGM
		bsr.w	QueueSound3
		bra.s	Level_NoMusicFade			; don't do anything else, just continue
	endif

	.fade:
		move.w	#bgm_Fade,d0
; ---------------------------------------------------------------------------
	endif

		bsr.w	QueueSound2					; fade out music

Level_NoMusicFade:
		move.b	#$FF,(v_giantringframe).w	; reset giant ring frame (Added for DPLC frame check)

	if SaveProgressMod
		cmpi.b	#$8C,(v_gamemode).w			; is game mode = $0C (standard level)?
		bne.s	.noSRAM						; if not, branch
		tst.b	(f_levsel_active).w
		bne.s	.noSRAM

		gotoSRAM							; Enable SRAM writing

	if AddressSRAM==3
		; no need to change this by yourself anymore -- Starleaf
		lea 	($200009).l,a1				; Base of usable SRAM
	else
		lea		($200008).l,a1				; Base of usable SRAM
	endif

		move.w	(v_zone).w,d0				; move zone and act number to d0 (we can't do it directly)
		movep.w	d0,sram_zone(a1)			; save zone and act to SRAM	
		move.b	(v_lives).w,d0
		move.b	d0,sram_lives(a1)
		move.l	(v_score).w,d0
		movep.l	d0,sram_score(a1)
		move.l	(v_scorelife).w,d0
		movep.l	d0,sram_scorelife(a1)
		move.b	(v_lastspecial).w,d0
		move.b	d0,sram_lastspecial(a1)
		move.w	(v_emeralds).w,d0
		movep.w	d0,sram_emeralds(a1)
		move.b	(v_continues).w,d0
		move.b	d0,sram_continues(a1)

        gotoROM								; Disable SRAM writing

	.noSRAM:
	endif

		bsr.w	ClearPLC
		bsr.w	PaletteFadeOut
		tst.w	(f_demo).w					; is this an ending sequence demo?
		bmi.w	Level_ClrRam				; if yes, branch
	; we'll skip LoadLevelArt for now. Object PLCs will be loaded in the Credits screen code

	if SkipTitleCard
		tst.b	(f_deathflag).w				; are we restarting from death?
		bne		LoadLevelArt				; if yes, don't load title card art
	endif

	; RetroKoH Optimal Title Cards for VRAM/SpritePiece Reduction
		locVRAM	ArtTile_Title_Card*tile_size,d1	; VRAM location to be set AFTER interrupts disabled

		moveq	#0,d0
		move.b	(v_visualzone).w,d0			; get visual zone ID for title cards
		lsl.w	#3,d0						; zone * 8
		lea		(Art_TitleCardZones).l,a2	; a2 = Art_TitleCardZones address
		adda.w	d0,a2						; a2 = Art_TitleCardZones + zone offset (HAME: Replace lea instruction)
		movea.l	(a2)+,a0					; a0 = zone's art file 
		move.l	(a2),d0						; # of tiles

	.load:
		jsr		(LoadUncArt).w

	; TheBlad768/RetroKoH Title Card Optimization
        lea    TitleCard_UncList(pc),a1
        locVRAM	(ArtTile_Title_Card+$22)*tile_size,d1
        jsr    (LoadUncArt2).w
	; Optimal Title Cards End

		bra.s	LoadLevelArt		; Added a short branch so I could include the table below
; ===========================================================================

TitleCard_UncList:
		dc.w 1
		dc.l Art_TitCardZone
		dc.w ((Art_TitCardZone_End-Art_TitCardZone)/tile_size)-1
		dc.l Art_TitCardItems
		dc.w ((Art_TitCardItems_End-Art_TitCardItems)/tile_size)-1
; ===========================================================================

LoadLevelArt:
	if DynamicArt
; -----------------------------------------------------------------------

			moveq	#0,d0
			move.b	(v_zone).w,d0				; load zone to d0
			move.l	d0,d1						; copy to d1
			add.b	d0,d0
			add.b	d0,d0						; multiply by 4
			sub.b	d1,d0						; the result is zone*3
			add.b	(v_act).w,d0				; add act

			cmpi.w	#(id_LZ<<8)+3,(v_zone).w	; is level SBZ3 (LZ4) ?
			bne.s	.notSBZ3					; if not, branch
			moveq	#SBZ3_Art,d0				; use SBZ3 art

	.notSBZ3:

; -----------------------------------------------------------------------
	else
; -----------------------------------------------------------------------

			moveq	#0,d0
			move.b	(v_zone).w,d0				; load zone to d0

		if NewSBZ3LevelArt
			cmpi.w	#(id_LZ<<8)+3,(v_zone).w	; is level SBZ3 (LZ4) ?
			bne.s	.notSBZ3					; if not, branch
			moveq	#SBZ3_Art,d0				; use SBZ3 art

	.notSBZ3:
		endif

; -----------------------------------------------------------------------
	endif

		lsl.w	#4,d0
		move.w	d0,(v_levelheader_id).w			; store level header ID (reduce calculations w/ Level Loading -- RetroKoH)
		lea		(LevelHeaders).l,a2				; a2 = LevelHeaders address
		adda.w	d0,a2							; a2 = LevelHeaders + zone offset (HAME: Replace lea instruction)
		moveq	#0,d0
		move.b	(a2),d0							; get 2nd level PLC index (Removed conditional branch, as 0 now points to GHZ)
		bsr.w	AddLevelPLC						; load level patterns

loc_37FC:
		moveq	#plcid_Main2,d0
		bsr.w	AddPLC				; load standard	patterns

Level_ClrRam:
		clearRAM v_ringpos,v_ringspace_end				; clear ring RAM -- RetroKoH S3K Rings Manager
		clearRAM v_objspace								; clear object RAM
		clearRAM v_vbla_variables
		clearRAM v_levelvariables						; f_levelstarted should clear here
		clearRAM v_timingandscreenvariables

		disable_ints
		bsr.w	ClearScreen
		lea		(vdp_control_port).l,a6
		move.w	#$8B03,(a6)	; line scroll mode
		move.w	#$8200+(vram_fg>>10),(a6) ; set foreground nametable address
		move.w	#$8400+(vram_bg>>13),(a6) ; set background nametable address
		move.w	#$8500+(vram_sprites>>9),(a6) ; set sprite table address
		move.w	#$9001,(a6)		; 64-cell hscroll size
		move.w	#$8004,(a6)		; 8-colour mode
		move.w	#$8720,(a6)		; set background colour (line 3; colour 0)
		move.w	#$8A00+223,(v_hbla_hreg).w ; set palette change position (for water)
		move.w	(v_hbla_hreg).w,(a6)

		ResetDMAQueue	; Mercury Use DMA Queue

		cmpi.b	#id_LZ,(v_zone).w		; is level LZ?
		bne.s	Level_LoadPal			; if not, branch

	if S3KUnderwaterPalette
		move.l	#LZ_WaterTransition,(v_watertranstable).w	; store transition table
	endif

		move.w	#$8014,(a6)				; enable H-interrupts
		moveq	#0,d0
		move.b	(v_act).w,d0
		add.w	d0,d0
		lea		(WaterHeight).l,a1		; load water height array
		move.w	(a1,d0.w),d0
		move.w	d0,(v_waterpos_actual).w		; set water heights
		move.w	d0,(v_waterpos_base).w
		move.w	d0,(v_waterpos_target).w
		moveq	#0,d0
		move.b	d0,(v_water_routine).w	; clear water routine counter
		move.b	d0,(f_water_pal_full).w		; clear	water state
		move.b	#1,(f_water).w			; enable water

Level_LoadPal:
		move.b	#30,(v_air).w
		enable_ints
		moveq	#palid_Sonic,d0
		bsr.w	PalLoad					; load Sonic's palette
		cmpi.b	#id_LZ,(v_zone).w		; is level LZ?
		bne.s	Level_GetBgm			; if not, branch

		moveq	#palid_LZSonWater,d0	; LZ Water Sonic
	if DynamicPalettes
		add.b	(v_act).w,d0			; Adjust for act
	endif
		cmpi.b	#3,(v_act).w			; is act number 3?
		bne.s	Level_WaterPal			; if not, branch
		moveq	#palid_SBZ3SonWat,d0	; SBZ3 Water Sonic

Level_WaterPal:
		bsr.w	PalLoad_Fade_Water		; load underwater palette
		tst.b	(v_lastlamp).w
		beq.s	Level_GetBgm
		move.b	(v_lamp_wtrstat).w,(f_water_pal_full).w

Level_GetBgm:
		tst.w	(f_demo).w				; is this an ending sequence demo?
		bmi		Level_SkipTtlCard		; if yes, branch and skip title cards

	if ~~AmbienceMode

	if MusicContinues
			tst.b	(f_deathflag).w					; are we restarting from death?
			beq.s	.dontskipmusic					; if not, branch and load music
			move.b	(v_lastbgmplayed).w,d0			; load the last BGM played?
			cmp.b	(v_currentzonebgm).w,d0			; does it match this level's BGM?
			beq.s	Level_LoadTitleCard				; if yes, skip starting BGM

	.dontskipmusic:
	endif

		if DynamicBGMs
	; -----------------------------------------------------------------------
			moveq	#0,d0
			move.b	(v_zone).w,d0
			add.b	d0,d0
			add.b	d0,d0							; multiply by 4
			add.b	(v_act).w,d0					; add the act value
	; -----------------------------------------------------------------------
		else
	; -----------------------------------------------------------------------
			moveq	#0,d0
			move.b	(v_zone).w,d0
			cmpi.w	#(id_LZ<<8)+3,(v_zone).w		; is level SBZ3?
			bne.s	Level_BgmNotLZ4					; if not, branch
			moveq	#5,d0							; use 5th music (SBZ)

	Level_BgmNotLZ4:
			cmpi.w	#(id_SBZ<<8)+2,(v_zone).w		; is level FZ?
			bne.s	Level_PlayBgm					; if not, branch
			moveq	#6,d0							; use 6th music (FZ)
	; ------------------------------------------------------------------------
		endif

	Level_PlayBgm:
			lea		(MusicList).l,a1				; load music playlist
			move.b	(a1,d0.w),d0					; get current level's music
	
		if MusicContinues
			move.b	d0,(v_currentzonebgm).w			; store the current level's music
		endif

			bsr.w	QueueSound1						; play music
			move.b	d0,(v_lastbgmplayed).w			; store last played music
	endif

Level_LoadTitleCard:
		move.b  #3,(v_carddelay).w					; set the delay timer -- Fixes bug w/ HUD elements not appearing (AURORAFIELDS fix; is this still needed?)

	if SkipTitleCard
		tst.b	(f_deathflag).w						; are we restarting from death?
		bne.s	Level_TtlCardLoop					; if yes, don't load title card objects
	endif

		_move.l	#TitleCard,(v_titlecard+obAddr).w	; load title card object

Level_TtlCardLoop:
		move.b	#$C,(v_vbla_routine).w
		bsr.w	WaitForVBlank
		jsr		(ExecuteObjects).l
		jsr		(BuildSprites).l

; Run these checks before proceeding...
	if SkipTitleCard
		tst.b	(v_titlecard).w						; is a title card loaded
		beq.s	.nocard								; if not, branch

		move.w	(v_ttlcardact+obX).w,d0
		cmp.w	(v_ttlcardact+obCard_DisplayX).w,d0	; has title card sequence finished?
		bne.s	Level_TtlCardLoop					; if not, branch

	.nocard:
	else
		move.w	(v_ttlcardact+obX).w,d0
		cmp.w	(v_ttlcardact+obTCard_DisplayX).w,d0	; has title card sequence finished?
		bne.s	Level_TtlCardLoop						; if not, branch
	endif
		tst.l	(v_plc_buffer).w						; are there any items in the pattern load cue?
		bne.s	Level_TtlCardLoop						; if yes, branch
		subq.b  #1,(v_carddelay).w						; substract 1 from timer
		bne.s   Level_TtlCardLoop						; if timer is not 0, branch
; The v_carddelay timer is no longer needed for its original purpose, but it DOES help circumvent a minor bug
; that seems to happen in SLZ, where the Act number pauses for a moment before reaching its final destination.

		jsr		(Hud_Base).l							; load basic HUD gfx

Level_SkipTtlCard:
	if SkipTitleCard
		tst.b	(f_deathflag).w							; are we immediately re-entering after death?
		beq.s	.loadgraphics							; if not, branch
		moveq	#plcid_GHZAnimals,d0
		add.b	(v_zone).w,d0
		bsr.w	AddPLC									; reload zone's animals
	; ^^ This ensures that a Continue doesn't break animal graphics

	.loadgraphics:
	endif

	if RandomMonitors
		lea		Art_Mon_Rand,a0						; load random monitor patterns
		move.l	#3,d0								; # of tiles
		locVRAM	(ArtTile_Monitor+$14)*tile_size,d1	; VRAM location to be set AFTER interrupts disabled
		jsr		(LoadUncArt).w
	endif

		bsr.w	LoadRingFrame					; DeltaW/Malachi Optimized Rings
		moveq	#palid_Sonic,d0
		bsr.w	PalLoad_Fade					; (doesn't actually do anything, the PalFadeIn_Alt call below skips the first palette line)
		jsr		(AnimateLevelGfx_Init).l
		bsr.w	LevelSizeLoad					; load level size and set default level boundaries
		bsr.w	DLE_Init
		bsr.w	DeformLayers					; initialize background deformation
		bsr.w	LevelDataLoad					; load level art -- Clownacy Level Art Loading + load block mappings and palettes
		
		disable_ints
		bsr.w	LoadTilesFromStart				; fully draw the foreground and background once before fade-in
		enable_ints

		bsr.w	ColIndexLoad

	if QuickRestart
		clr.b	(f_deathflag).w					; clear flag noting we are restarting the level from death
	endif

		bsr.w	LZWaterFeatures
		_move.l	#SonicPlayer,(v_player+obAddr).w	; load Sonic object

	if InstashieldEnabled
		_move.l	#ShieldItem,(v_shieldobj+obAddr).w	; load instashield object
		move.b	#shTypeInsta,(v_shieldobj+obSubtype).w
	endif

Level_ChkWater:
		moveq	#0,d0
		move.w	d0,(v_jpadheld_dup).w
		move.w	d0,(v_jpadheld_actual).w
		cmpi.b	#id_LZ,(v_zone).w							; is level LZ?
		bne.s	Level_LoadObj								; if not, branch
		_move.l	#WaterSurface,(v_watersurface1+obAddr).w	; load water surface object
		move.w	#$60,(v_watersurface1+obX).w
		_move.l	#Splash,(v_splash+obAddr).w					; load splash object

Level_LoadObj:
		jsr		(ObjPosLoad).l
		jsr		(RingsManager).l		; RetroKoH S3K Rings Manager
		jsr		(ExecuteObjects).l
		jsr		(BuildSprites).l
		moveq	#0,d0
		tst.b	(v_lastlamp).w			; are you starting from	a lamppost?
		bne.s	Level_SkipClr			; if yes, branch
		move.w	d0,(v_rings).w			; clear rings
		move.l	d0,(v_time).w			; clear time

	if HUDCentiseconds	; Mercury HUD Centiseconds
		move.b	d0,(v_centstep).w
	endif	; HUD Centiseconds end

		move.b	d0,(v_lifecount).w		; clear lives counter
		move.w	#RingsLivesFactor,(v_ringlife).w

Level_SkipClr:
		move.b	d0,(f_timeover).w
		move.w	d0,(v_debuguse).w
		move.b	d0,(f_restart).w
		move.w	d0,(v_framecount).w
		bsr.w	OscillateNumInit
		moveq	#1,d0
		move.b	d0,(f_scorecount).w		; update score counter
		move.b	d0,(f_ringcount).w		; update rings counter

	if ~~HUDCentiseconds	; Mercury HUD Centiseconds
		move.b	d0,(f_timecount).w		; update time counter
	endif	; HUD Centiseconds end

		clr.w	(v_btnpushtime1).w
		lea		DemoDataPtr(pc),a1		; load demo data
		moveq	#0,d0
		move.b	(v_zone).w,d0
		add.w	d0,d0					; Filter: *2 instead of *4
		movea.w	(a1,d0.w),a1			; Filter: Changed from .l to .w
		tst.w	(f_demo).w				; is this an ending sequence demo?
		bpl.s	Level_Demo				; if not, branch
		lea		DemoEndDataPtr(pc),a1	; load ending demo data
		move.w	(v_creditsnum).w,d0
		subq.w	#1,d0
		add.w	d0,d0					; Filter: *2 instead of *4
		movea.w	(a1,d0.w),a1			; Filter: Changed from .l to .w

Level_Demo:
		move.b	1(a1),(v_btnpushtime2).w	; load key press duration
		subq.b	#1,(v_btnpushtime2).w		; subtract 1 from duration
		move.w	#1800,(v_countdown).w
		tst.w	(f_demo).w					; is this an ending sequence demo?
		bpl.s	Level_ChkWaterPal			; if not, branch
		move.w	#540,(v_countdown).w
		cmpi.w	#4,(v_creditsnum).w
		bne.s	Level_ChkWaterPal
		move.w	#510,(v_countdown).w

Level_ChkWaterPal:
		cmpi.b	#id_LZ,(v_zone).w	; is level LZ/SBZ3?
		bne.s	Level_Delay			; if not, branch
		moveq	#palid_LZWater,d0	; palette: LZ underwater
	if DynamicPalettes
		add.b	(v_act).w,d0		; Adjust for act
	endif
		cmpi.b	#3,(v_act).w		; is level SBZ3?
		bne.s	Level_WtrNotSbz		; if not, branch
		moveq	#palid_SBZ3Water,d0	; palette: SBZ3 underwater

Level_WtrNotSbz:
		bsr.w	PalLoad_Water

Level_Delay:
		move.w	#$202F,(v_pfade_start).w		; fade in 2nd, 3rd & 4th palette lines
		bsr.w	PalFadeIn_Alt
		tst.w	(f_demo).w						; is this an ending sequence demo?
		bmi.s	Level_ClrCardArt 				; if yes, branch
		addq.b	#2,(v_ttlcardname+obRoutine).w	; make title card move
		addq.b	#4,(v_ttlcardzone+obRoutine).w
		addq.b	#4,(v_ttlcardact+obRoutine).w
		addq.b	#4,(v_ttlcardoval+obRoutine).w
		bra.s	Level_StartGame
; ===========================================================================

Level_ClrCardArt:
		moveq	#plcid_Explode,d0
		jsr		(AddPLC).w	; load explosion gfx
		moveq	#0,d0
		move.b	(v_zone).w,d0
		addi.w	#plcid_GHZAnimals,d0
		jsr		(AddPLC).w	; load animal gfx (level no. + $15)

Level_StartGame:
		moveq	#1,d0			; set to 1
		tst.w	(f_demo).w		; is this an ending sequence demo?
		bge.s	.notCredits		; if not, branch
		subq.b	#2,d0			; set to negative (load rings, not HUD)

.notCredits:
		move.b	d0,(f_levelstarted).w

	if HUDCentiseconds	;Mercury HUD Centiseconds
		move.b	#1,(f_timecount).w ; update time counter
	endif	;end HUD Centiseconds

		bclr	#7,(v_gamemode).w ; subtract $80 from mode to end pre-level stuff

; ---------------------------------------------------------------------------
; Main level loop (when	all title card and loading sequences are finished)
; ---------------------------------------------------------------------------

Level_MainLoop:
		bsr.w	PauseGame
		move.b	#8,(v_vbla_routine).w
		bsr.w	WaitForVBlank
		addq.w	#1,(v_framecount).w					; add 1 to level timer
		bsr.w	MoveSonicInDemo
		bsr.w	LZWaterFeatures
		jsr		(ExecuteObjects).l
		tst.b	(f_restart).w
		bne.w	GM_Level
		jsr		(RingsManager).l					; RetroKoH S3K Rings Manager

		cmpi.b	#6,(v_player+obRoutine).w			; is Sonic dead?
	if ActiveDeathSequence
		blo.s	.normalDeform						; if not dead, run deformation as normal
		bsr.w	DeformLayers_Death					; if dead, run select deformation for ActiveDeathSequence
		bra.s	Level_SkipDeform					; after partial deformation, proceed

	.normalDeform:
	else
		bhs.s	Level_SkipDeform					; if dead, skip deformation entirely
	endif
		bsr.w	DeformLayers						; otherwise, run deformation as normal
		jsr		(ScreenEvents).l					; draw new level tiles

Level_SkipDeform:

	if HUDScrolling

		if HUDScrollOut
				tst.b	(f_timecount).w				; has the level ended?
				bne.s	.notEnded					; if not, branch

				tst.b	(v_hudscrollpos).w			; has the HUD scrolled out?
				beq.s	.skipHUDScroll				; if yes, branch
				subq.b	#4,(v_hudscrollpos).w		; scroll out
				bra.s	.skipHUDScroll				; skip scrolling in

			.notEnded:
		endif

			cmpi.b	#128+16,(v_hudscrollpos).w	; has the HUD scrolled in?
			beq.s	.skipHUDScroll				; if yes, branch
			addq.b	#4,(v_hudscrollpos).w		; scroll in

		.skipHUDScroll:
	endif

	; KoH Water Surface Fix
	; Applying this fix here, instead of within the object itself.
	; DeformLayers will offset the Water Surface sprite slightly, so proper screen alignment
	; should happen AFTER that, before BuildSprites is run.
		tst.b	(v_watersurface1+obSurf_Freeze).w
		beq.s	.draw_sprites

		move.w	(v_screenposx).w,d0
		addi.w	#$60,d0
		move.w	d0,(v_watersurface1+obX).w
		addi.w	#$C0,d0
		move.w	d0,(v_watersurface1+sub2_x_pos).w

	.draw_sprites:
	; KoH Water Surface Fix End
		jsr		(BuildSprites).l
		jsr		(ObjPosLoad).l
		bsr.w	PaletteCycle
		bsr.w	OscillateNumDo
	;	bsr.w	SixButtonController_Test
		bsr.w	SynchroAnimate
		bsr.w	SignpostArtLoad
		jsr		(AnimateLevelGfx).l
		clr.b	(f_gfxbigring).w

		cmpi.b	#id_Demo,(v_gamemode).w
		beq.s	Level_ChkDemo				; if mode is 8 (demo), branch
		cmpi.b	#id_Level,(v_gamemode).w
		beq.w	Level_MainLoop				; if mode is $C (level), branch
		rts	
; ===========================================================================

Level_ChkDemo:
		tst.b	(f_restart).w	; is level set to restart?
		bne.s	Level_EndDemo	; if yes, branch
		tst.w	(v_countdown).w ; is there time left on the demo?
		beq.s	Level_EndDemo	; if not, branch
		cmpi.b	#id_Demo,(v_gamemode).w
		beq.w	Level_MainLoop	; if mode is 8 (demo), branch
		move.b	#id_Sega,(v_gamemode).w ; go to Sega screen
		rts	
; ===========================================================================

Level_EndDemo:
		cmpi.b	#id_Demo,(v_gamemode).w
		bne.s	Level_FadeDemo	; if mode is 8 (demo), branch
		move.b	#id_Sega,(v_gamemode).w ; go to Sega screen
		tst.w	(f_demo).w	; is demo mode on & not ending sequence?
		bpl.s	Level_FadeDemo	; if yes, branch
		move.b	#id_Credits,(v_gamemode).w ; go to credits

Level_FadeDemo:
		move.w	#$3C,(v_countdown).w
		move.w	#$3F,(v_pfade_start).w
		clr.w	(v_palchgspeed).w

Level_FDLoop:
		move.b	#8,(v_vbla_routine).w
		bsr.w	WaitForVBlank
		bsr.w	MoveSonicInDemo
		jsr		(ExecuteObjects).l
		jsr		(BuildSprites).l
		jsr		(ObjPosLoad).l
		subq.w	#1,(v_palchgspeed).w
		bpl.s	loc_3BC8
		move.w	#2,(v_palchgspeed).w
		bsr.w	FadeOut_ToBlack

loc_3BC8:
		tst.w	(v_countdown).w
		bne.s	Level_FDLoop
		rts	
; ===========================================================================
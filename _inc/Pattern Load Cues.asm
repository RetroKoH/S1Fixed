; ---------------------------------------------------------------------------
; Pattern load cues
; ---------------------------------------------------------------------------

; Macro to define PLC pointer entry
plcptr:		macro plc,{INTLABEL}
__LABEL__:	label	(*-ArtLoadCues)/2
		dc.w	plc-ArtLoadCues
		endm

; Macro for the header of a PLC list
plcheader:	macro {INTLABEL}
__LABEL__:	label	*
		dc.w ((__LABEL___end-__LABEL__-2)/6)-1
		endm

; Macro for single pattern load cue entry
plcm:	macro gfx,vram
	dc.l gfx
	dc.w (vram)*$20
	endm
; ---------------------------------------------------------------------------

; Index and ID definitions
ArtLoadCues:

plcid_Main:				plcptr	PLC_Main
plcid_Main2:			plcptr	PLC_Main2
plcid_Explode:			plcptr	PLC_Explode
plcid_GameOver:			plcptr	PLC_GameOver

plcid_Boss:				plcptr	PLC_Boss
plcid_Boss_GHZ:			plcptr	PLC_Boss_GHZ
plcid_Boss_MZ:			plcptr	PLC_Boss_MZ
plcid_Boss_SYZ:			plcptr	PLC_Boss_SYZ
plcid_Boss_SLZ:			plcptr	PLC_Boss_SLZ
plcid_Signpost:			plcptr	PLC_Signpost
plcid_SpecialStage:		plcptr	PLC_SpecialStage

	PLC_Animals:
plcid_GHZAnimals:		plcptr	PLC_GHZAnimals
plcid_LZAnimals:		plcptr	PLC_LZAnimals
plcid_MZAnimals:		plcptr	PLC_MZAnimals
plcid_SLZAnimals:		plcptr	PLC_SLZAnimals
plcid_SYZAnimals:		plcptr	PLC_SYZAnimals
plcid_SBZAnimals:		plcptr	PLC_SBZAnimals
	zonewarning PLC_Animals,2

plcid_SSResult:			plcptr	PLC_SSResult
plcid_Ending:			plcptr	PLC_Ending
plcid_TryAgain:			plcptr	PLC_TryAgain
plcid_EggmanSBZ2:		plcptr	PLC_EggmanSBZ2
plcid_FZBoss:			plcptr	PLC_FZBoss

plcid_Sega:				plcptr	PLC_Sega
plcid_TitleSonicTeam:	plcptr	PLC_TitleSonicTeam
plcid_TitleForeground:	plcptr	PLC_TitleForeground
plcid_TitleBackground:	plcptr	PLC_TitleBackground
plcid_Continue:			plcptr	PLC_Continue
plcid_Credits:			plcptr	PLC_Credits

	if NewLevelSelect
plcid_LevelSelect:		plcptr	PLC_LevelSelect
	endif

; ---------------------------------------------------------------------------
; Pattern load cues - standard block 1
; ---------------------------------------------------------------------------
PLC_Main:				plcheader
		plcm	KosPM_Hud,			ArtTile_HUD						; HUD
		plcm	KosPM_Lives,		ArtTile_Lives_Counter			; lives counter
PLC_Main_end:

; ---------------------------------------------------------------------------
; Pattern load cues - standard block 2
; ---------------------------------------------------------------------------
PLC_Main2:				plcheader
		plcm	KosPM_Lamp,			ArtTile_Lamppost				; lamppost
		plcm	KosPM_Sparkles,		ArtTile_RingSparkles			; ring sparkles
		plcm	KosPM_Monitors,		ArtTile_Monitor					; monitors
		plcm	KosPM_Points,		ArtTile_Points					; points from enemies
PLC_Main2_end:

; ---------------------------------------------------------------------------
; Pattern load cues - explosion
; ---------------------------------------------------------------------------
PLC_Explode:			plcheader
		plcm	KosPM_Explode,		ArtTile_Explosion				; explosion
PLC_Explode_end:

; ---------------------------------------------------------------------------
; Pattern load cues - game over
; ---------------------------------------------------------------------------
PLC_GameOver:			plcheader
		plcm	KosPM_GameOver,		ArtTile_Game_Over				; game over
PLC_GameOver_end:

; ---------------------------------------------------------------------------
; Pattern load cues - LZ act 3 boss -- RetroKoH VRAM Overhaul
; ---------------------------------------------------------------------------
PLC_Boss:				plcheader
		plcm	KosPM_Eggman,		ArtTile_Eggman					; Eggman main patterns
		plcm	KosPM_Prison,		ArtTile_Prison_Capsule			; prison capsule
PLC_Boss_end:

; ---------------------------------------------------------------------------
; Pattern load cues - GHZ act 3 boss -- RetroKoH VRAM Overhaul
; ---------------------------------------------------------------------------
PLC_Boss_GHZ:			plcheader
		plcm	KosPM_Eggman,		ArtTile_Eggman					; Eggman main patterns
		plcm	KosPM_Weapons_GHZ,	ArtTile_Eggman_Weapons			; Eggman's chain base (6 tiles)
		plcm	KosPM_Prison,		ArtTile_Prison_Capsule			; prison capsule
PLC_Boss_GHZ_end:

; ---------------------------------------------------------------------------
; Pattern load cues - MZ act 3 boss -- RetroKoH VRAM Overhaul
; ---------------------------------------------------------------------------
PLC_Boss_MZ:			plcheader
		plcm	KosPM_Eggman,		ArtTile_Eggman					; Eggman main patterns
		plcm	KosPM_Weapons_MZ,	ArtTile_Eggman_Weapons			; Eggman's lava cannon (4 tiles)
		plcm	KosPM_Prison,		ArtTile_Prison_Capsule			; prison capsule
PLC_Boss_MZ_end:

; ---------------------------------------------------------------------------
; Pattern load cues - SYZ act 3 boss -- RetroKoH VRAM Overhaul
; ---------------------------------------------------------------------------
PLC_Boss_SYZ:			plcheader
		plcm	KosPM_Eggman,		ArtTile_Eggman					; Eggman main patterns
		plcm	KosPM_Weapons_SYZ,	ArtTile_Eggman_Weapons			; Eggman's spiker (5 tiles)
		plcm	KosPM_Prison,		ArtTile_Prison_Capsule			; prison capsule
PLC_Boss_SYZ_end:

; ---------------------------------------------------------------------------
; Pattern load cues - SLZ act 3 boss -- RetroKoH VRAM Overhaul
; ---------------------------------------------------------------------------
PLC_Boss_SLZ:			plcheader
		plcm	KosPM_Eggman,		ArtTile_Eggman					; Eggman main patterns
		plcm	KosPM_Weapons_SLZ,	ArtTile_Eggman_Weapons			; Eggman's weapons (6 tiles)
		plcm	KosPM_Prison,		ArtTile_Prison_Capsule			; prison capsule
PLC_Boss_SLZ_end:

; ---------------------------------------------------------------------------
; Pattern load cues - act 1/2 signpost -- RetroKoH VRAM Overhaul
; ---------------------------------------------------------------------------
PLC_Signpost:			plcheader
		plcm	KosPM_Bonus,		ArtTile_Hidden_Points			; hidden bonus points
PLC_Signpost_end:

; ---------------------------------------------------------------------------
; Pattern load cues - special stage
; ---------------------------------------------------------------------------
PLC_SpecialStage:		plcheader
		plcm	KosPM_SSBgCloud,	ArtTile_SS_Background_Clouds	; bubble and cloud background
		plcm	KosPM_SSBgFish,		ArtTile_SS_Background_Fish		; bird and fish background

	if DynamicSpecialStageWalls	; Mercury Dynamic Special Stage Walls
		plcm	KosPM_Hud,			ArtTile_SS_HUD					; HUD
		plcm	KosPM_Lives,		ArtTile_SS_Lives				; lives
	else
		plcm	KosPM_SSWalls,		ArtTile_SS_Wall					; walls
	endif	; Dynamic Special Stage Walls End

		plcm	KosPM_Bumper,		ArtTile_SS_Bumper				; bumper
		plcm	KosPM_SSGOAL,		ArtTile_SS_Goal					; GOAL block
		plcm	KosPM_SSUpDown,		ArtTile_SS_Up_Down				; UP and DOWN blocks
		plcm	KosPM_SSRBlock,		ArtTile_SS_R_Block				; R block
		plcm	KosPM_SS1UpBlock,	ArtTile_SS_Extra_Life			; 1UP block
		plcm	KosPM_SSEmStars,	ArtTile_SS_Emerald_Sparkle		; emerald collection stars
		plcm	KosPM_SSRedWhite,	ArtTile_SS_Red_White_Block		; red and white block
		plcm	KosPM_SSGhost,		ArtTile_SS_Ghost_Block			; ghost block
		plcm	KosPM_SSWBlock,		ArtTile_SS_W_Block				; W block
		plcm	KosPM_SSGlass,		ArtTile_SS_Glass				; glass block
		plcm	KosPM_SSEmerald,	ArtTile_SS_Emerald				; emeralds
;		plcm	KosPM_SSZone1,		ArtTile_SS_Zone_1				; ZONE X block
		plcm	KosPM_Sparkles,		ArtTile_SS_RingSparkles			; ring sparkles
		plcm	KosPM_SSCursor,		ArtTile_SS_Cursor				; Debug Mode Cursor
		plcm	KosPM_SSDelete,		ArtTile_SS_Delete				; Delete Icon (Debug)
PLC_SpecialStage_end:

; ---------------------------------------------------------------------------
; Pattern load cues - GHZ animals
; ---------------------------------------------------------------------------
PLC_GHZAnimals:			plcheader
		plcm	KosPM_Rabbit,		ArtTile_Animal_1				; rabbit
		plcm	KosPM_Flicky,		ArtTile_Animal_2				; flicky
PLC_GHZAnimals_end:

; ---------------------------------------------------------------------------
; Pattern load cues - LZ animals
; ---------------------------------------------------------------------------
PLC_LZAnimals:			plcheader
		plcm	KosPM_Penguin,			ArtTile_Animal_1				; penguin
		plcm	KosPM_Seal,				ArtTile_Animal_2				; seal
PLC_LZAnimals_end:

; ---------------------------------------------------------------------------
; Pattern load cues - MZ animals
; ---------------------------------------------------------------------------
PLC_MZAnimals:			plcheader
		plcm	KosPM_Squirrel,			ArtTile_Animal_1				; squirrel
		plcm	KosPM_Seal,				ArtTile_Animal_2				; seal
PLC_MZAnimals_end:

; ---------------------------------------------------------------------------
; Pattern load cues - SLZ animals
; ---------------------------------------------------------------------------
PLC_SLZAnimals:			plcheader
		plcm	KosPM_Pig,				ArtTile_Animal_1 ; pig
		plcm	KosPM_Flicky,			ArtTile_Animal_2 ; flicky
PLC_SLZAnimals_end:

; ---------------------------------------------------------------------------
; Pattern load cues - SYZ animals
; ---------------------------------------------------------------------------
PLC_SYZAnimals:			plcheader
		plcm	KosPM_Pig,				ArtTile_Animal_1 ; pig
		plcm	KosPM_Chicken,			ArtTile_Animal_2 ; chicken
PLC_SYZAnimals_end:

; ---------------------------------------------------------------------------
; Pattern load cues - SBZ animals
; ---------------------------------------------------------------------------
PLC_SBZAnimals:			plcheader
		plcm	KosPM_Rabbit,			ArtTile_Animal_1 ; rabbit
		plcm	KosPM_Chicken,			ArtTile_Animal_2 ; chicken
PLC_SBZAnimals_end:

; ---------------------------------------------------------------------------
; Pattern load cues - special stage results screen
; ---------------------------------------------------------------------------
PLC_SSResult:			plcheader
		plcm	KosPM_ResultEm,			ArtTile_SS_Results_Emeralds ; emeralds
		plcm	KosPM_MiniSonic,		ArtTile_Mini_Sonic          ; mini Sonic
PLC_SSResult_end:

; ---------------------------------------------------------------------------
; Pattern load cues - ending sequence
; ---------------------------------------------------------------------------
PLC_Ending:				plcheader
		plcm	KosPM_Stalk,			ArtTile_GHZ_Flower_Stalk ; flower stalk (4)
		plcm	KosPM_EndFlower,		ArtTile_Ending_Flowers   ; flowers (37)
		plcm	KosPM_EndEm,			ArtTile_Ending_Emeralds  ; emeralds (28)
		plcm	KosPM_EndSonic,			ArtTile_Ending_Sonic     ; Sonic (323)
		plcm	KosPM_Rabbit,			ArtTile_Ending_Rabbit    ; rabbit (18)
		plcm	KosPM_Chicken,			ArtTile_Ending_Chicken   ; chicken (14)
		plcm	KosPM_Penguin,			ArtTile_Ending_Penguin   ; penguin (18)
		plcm	KosPM_Seal,				ArtTile_Ending_Seal      ; seal (14)
		plcm	KosPM_Pig,				ArtTile_Ending_Pig       ; pig (18)
		plcm	KosPM_Flicky,			ArtTile_Ending_Flicky    ; flicky (14)
		plcm	KosPM_Squirrel,			ArtTile_Ending_Squirrel  ; squirrel (18)
		plcm	KosPM_EndStH,			ArtTile_Ending_STH       ; "SONIC THE HEDGEHOG" (48)
PLC_Ending_end:

; ---------------------------------------------------------------------------
; Pattern load cues - "TRY AGAIN" and "END" screens
; ---------------------------------------------------------------------------
PLC_TryAgain:			plcheader
		plcm	KosPM_EndEm,			ArtTile_Try_Again_Emeralds ; emeralds
		plcm	KosPM_TryAgain,			ArtTile_Try_Again_Eggman   ; Eggman
		plcm	KosPM_CreditText,		ArtTile_Credits_Font       ; credits alphabet
PLC_TryAgain_end:

; ---------------------------------------------------------------------------
; Pattern load cues - Eggman in SBZ2
; ---------------------------------------------------------------------------
PLC_EggmanSBZ2:			plcheader
		plcm	KosPM_SbzBlock,			ArtTile_Eggman_Trap_Floor	; block
		plcm	KosPM_Sbz2Eggman,		ArtTile_Eggman				; Eggman
		plcm	KosPM_LzSwitch,			ArtTile_Eggman_Button		; switch
PLC_EggmanSBZ2_end:

; ---------------------------------------------------------------------------
; Pattern load cues - final boss
; ---------------------------------------------------------------------------
PLC_FZBoss:				plcheader
		plcm	KosPM_FzEggman,			ArtTile_FZ_Eggman_Fleeing    ; Eggman after boss
		plcm	KosPM_FzBoss,			ArtTile_FZ_Boss              ; FZ boss
		plcm	KosPM_Eggman,			ArtTile_Eggman               ; Eggman main patterns
		plcm	KosPM_Sbz2Eggman,		ArtTile_FZ_Eggman_No_Vehicle ; Eggman without ship
PLC_FZBoss_end:

; ---------------------------------------------------------------------------
; Pattern load cues - Sega screen
; ---------------------------------------------------------------------------
PLC_Sega:				plcheader
		plcm	KosPM_SegaLogo,			ArtTile_Sega_Tiles
PLC_Sega_end

; ---------------------------------------------------------------------------
; Pattern load cues - "SONIC TEAM PRESENTS" before title screen
; ---------------------------------------------------------------------------
PLC_TitleSonicTeam:		plcheader
		plcm	KosPM_JapNames,			ArtTile_Title_Japanese_Text
		plcm	KosPM_CreditText,		ArtTile_Sonic_Team_Font
PLC_TitleSonicTeam_end:

; ---------------------------------------------------------------------------
; Pattern load cues - Title screen FG (while Sonic Team Presents is displayed)
; ---------------------------------------------------------------------------
PLC_TitleForeground:	plcheader
		plcm	KosPM_TitleFg,			ArtTile_Title_Foreground
		plcm	KosPM_TitleTM,			ArtTile_Title_Trademark
PLC_TitleForeground_end:

; ---------------------------------------------------------------------------
; Pattern load cues - Title screen BG (after Sonic Team Presents faded out)
; ---------------------------------------------------------------------------
PLC_TitleBackground:	plcheader
		plcm	KosPM_Title,			ArtTile_Level
PLC_TitleBackground_end:

; ---------------------------------------------------------------------------
; Pattern load cues - Continue screen
; ---------------------------------------------------------------------------
PLC_Continue:			plcheader
		plcm	KosPM_ContSonic,		ArtTile_Continue_Sonic
		plcm	KosPM_MiniSonic,		ArtTile_Mini_Sonic
PLC_Continue_end:

; ---------------------------------------------------------------------------
; Pattern load cues - Credits screen
; ---------------------------------------------------------------------------
PLC_Credits:			plcheader
		plcm	KosPM_CreditText,		ArtTile_Credits_Font
PLC_Credits_end:

	if NewLevelSelect
; ---------------------------------------------------------------------------
; Pattern load cues - Level select
; ---------------------------------------------------------------------------
PLC_LevelSelect:		plcheader
		plcm	KosPM_MenuStuff,		ArtTile_MenuFont
		plcm	KosPM_LevSelIcons,		ArtTile_LevelSelectIcons
PLC_LevelSelect_end:
	endif

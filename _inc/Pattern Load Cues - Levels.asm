; ---------------------------------------------------------------------------
; Level pattern load cues
; ---------------------------------------------------------------------------

; Macro to define Level PLC pointer entry
levelplcptr:	macro plc,{INTLABEL}
__LABEL__:	label	(*-LevelLoadCues)/2
		dc.w	plc-LevelLoadCues
		endm

LevelLoadCues:

plcid_GHZ:			levelplcptr PLC_GHZ
plcid_GHZ2:			levelplcptr PLC_GHZ2
plcid_LZ:			levelplcptr PLC_LZ
plcid_LZ2:			levelplcptr PLC_LZ2
plcid_MZ:			levelplcptr PLC_MZ
plcid_MZ2:			levelplcptr PLC_MZ2
plcid_SLZ:			levelplcptr PLC_SLZ
plcid_SLZ2:			levelplcptr PLC_SLZ2
plcid_SYZ:			levelplcptr PLC_SYZ
plcid_SYZ2:			levelplcptr PLC_SYZ2
plcid_SBZ:			levelplcptr PLC_SBZ
plcid_SBZ2:			levelplcptr PLC_SBZ2
	zonewarning LevelLoadCues,4

	if NewSBZ3LevelArt
plcid_SBZ3:			levelplcptr PLC_SBZ3
plcid_SBZ3_2:		levelplcptr PLC_SBZ3_2
	endif

; ---------------------------------------------------------------------------
; Pattern load cues - Green Hill
; ---------------------------------------------------------------------------
PLC_GHZ:	plcheader
		plcm	KosPM_Stalk,		ArtTile_GHZ_Flower_Stalk		; flower stalk
		plcm	KosPM_PplRock,		ArtTile_GHZ_Purple_Rock			; purple rock
		plcm	KosPM_Crabmeat,		ArtTile_Crabmeat				; crabmeat enemy
		plcm	KosPM_Buzz,			ArtTile_Buzz_Bomber				; buzz bomber enemy
		plcm	KosPM_Chopper,		ArtTile_Chopper					; chopper enemy
		plcm	KosPM_Newtron,		ArtTile_Newtron					; newtron enemy
		plcm	KosPM_Motobug,		ArtTile_Moto_Bug				; motobug enemy
		plcm	KosPM_Spikes,		ArtTile_Spikes					; spikes
		plcm	KosPM_HSpring,		ArtTile_Spring_Horizontal		; horizontal spring
		plcm	KosPM_VSpring,		ArtTile_Spring_Vertical			; vertical spring
PLC_GHZ_end:

PLC_GHZ2:	plcheader
		plcm	KosPM_Swing,		ArtTile_GHZ_MZ_Swing			; swinging platform
		plcm	KosPM_Bridge,		ArtTile_GHZ_Bridge				; bridge
		plcm	KosPM_SpikePole,	ArtTile_GHZ_Spike_Pole			; spiked pole
		plcm	KosPM_Ball,			ArtTile_GHZ_Giant_Ball			; giant ball
		plcm	KosPM_GhzWall1,		ArtTile_GHZ_Smashable_Wall		; breakable wall
		plcm	KosPM_GhzWall2,		ArtTile_GHZ_Edge_Wall			; normal wall
PLC_GHZ2_end:

; ---------------------------------------------------------------------------
; Pattern load cues - Labyrinth
; ---------------------------------------------------------------------------
PLC_LZ:		plcheader
		plcm	KosPM_LzBlock1,		ArtTile_LZ_Block_1				; block
		plcm	KosPM_LzBlock2,		ArtTile_LZ_Block_2				; blocks
		plcm	KosPM_Waterfall,	ArtTile_LZ_Waterfall			; waterfalls
		plcm	KosPM_Splash,		ArtTile_Splash					; water splash -- Temporary location
		plcm	KosPM_Water,		ArtTile_LZ_Water_Surface		; water surface
		plcm	KosPM_LzSpikeBall,	ArtTile_LZ_Spikeball_Chain		; spiked ball
		plcm	KosPM_FlapDoor,		ArtTile_LZ_Flapping_Door		; flapping door
		plcm	KosPM_Bubbles,		ArtTile_LZ_Bubbles				; bubbles, numbers and bubbler
		plcm	KosPM_LzBlock3,		ArtTile_LZ_Moving_Block			; 32x16 block
		plcm	KosPM_LzDoor1,		ArtTile_LZ_Door					; vertical door
		plcm	KosPM_LzSwitch,		ArtTile_Button					; switch
		plcm	KosPM_Burrobot,		ArtTile_Burrobot				; burrobot enemy
PLC_LZ_end:

PLC_LZ2:	plcheader
		plcm	KosPM_LzPole,		ArtTile_LZ_Pole					; pole that breaks
		plcm	KosPM_LzDoor2,		ArtTile_LZ_Blocks				; large horizontal door
		plcm	KosPM_LzConvPtfm,	ArtTile_LZ_Conveyor_Ptfm		; conveyor platform
		plcm	KosPM_Gargoyle,		ArtTile_LZ_Gargoyle				; gargoyle head
		plcm	KosPM_LzPlatfm,		ArtTile_LZ_Rising_Platform		; rising platform
		plcm	KosPM_Orbinaut,		ArtTile_Orbinaut				; orbinaut enemy
		plcm	KosPM_Jaws,			ArtTile_Jaws					; jaws enemy
		plcm	KosPM_Harpoon,		ArtTile_LZ_Harpoon				; harpoon
		plcm	KosPM_Cork,			ArtTile_LZ_Cork					; cork block
		plcm	KosPM_Spikes,		ArtTile_Spikes					; spikes
		plcm	KosPM_HSpring,		ArtTile_Spring_Horizontal		; horizontal spring
		plcm	KosPM_VSpring,		ArtTile_Spring_Vertical			; vertical spring
PLC_LZ2_end:

; ---------------------------------------------------------------------------
; Pattern load cues - Marble
; ---------------------------------------------------------------------------
PLC_MZ:		plcheader
		plcm	KosPM_MzMetal,		ArtTile_MZ_Spike_Stomper		; metal blocks
		plcm	KosPM_Fireball,		ArtTile_Fireball				; fireballs
		plcm	KosPM_Swing,		ArtTile_GHZ_MZ_Swing			; swinging platform
		plcm	KosPM_MzGlass,		ArtTile_MZ_Glass_Pillar			; green glassy block
		plcm	KosPM_Lava,			ArtTile_MZ_Lava					; lava
		plcm	KosPM_Buzz,			ArtTile_Buzz_Bomber				; buzz bomber enemy
		plcm	KosPM_Yadrin,		ArtTile_Yadrin					; yadrin enemy
		plcm	KosPM_Basaran,		ArtTile_Basaran					; basaran enemy
		plcm	KosPM_Cater,		ArtTile_Caterkiller				; caterkiller enemy
PLC_MZ_end:

PLC_MZ2:	plcheader
		plcm	KosPM_MzSwitch,		ArtTile_Button					; switch
		plcm	KosPM_Spikes,		ArtTile_Spikes					; spikes
		plcm	KosPM_HSpring,		ArtTile_Spring_Horizontal		; horizontal spring
		plcm	KosPM_VSpring,		ArtTile_Spring_Vertical			; vertical spring
		plcm	KosPM_MzBlock,		ArtTile_MZ_Block				; green stone block
PLC_MZ2_end:

; ---------------------------------------------------------------------------
; Pattern load cues - Star Light
; ---------------------------------------------------------------------------
PLC_SLZ:	plcheader
		plcm	KosPM_Bomb,			ArtTile_Bomb					; bomb enemy
		plcm	KosPM_Orbinaut_SLZ,	ArtTile_Orbinaut				; orbinaut enemy
		plcm	KosPM_Fireball,		ArtTile_Fireball				; fireballs
		plcm	KosPM_SlzBlock,		ArtTile_SLZ_Collapsing_Floor	; block
		plcm	KosPM_SlzWall,		ArtTile_SLZ_Smashable_Wall		; breakable wall
		plcm	KosPM_Spikes,		ArtTile_Spikes					; spikes
		plcm	KosPM_HSpring,		ArtTile_Spring_Horizontal		; horizontal spring
		plcm	KosPM_VSpring,		ArtTile_Spring_Vertical			; vertical spring
PLC_SLZ_end:

PLC_SLZ2:	plcheader
		plcm	KosPM_Seesaw,		ArtTile_SLZ_Seesaw				; seesaw
		plcm	KosPM_Fan,			ArtTile_SLZ_Fan					; fan
		plcm	KosPM_Pylon,		ArtTile_SLZ_Pylon				; foreground pylon
		plcm	KosPM_SlzSwing,		ArtTile_SLZ_Swing				; swinging platform
		plcm	KosPM_SlzCannon,	ArtTile_SLZ_Fireball_Launcher	; fireball launcher
		plcm	KosPM_SlzSpike,		ArtTile_SLZ_Spikeball			; spikeball
PLC_SLZ2_end:

; ---------------------------------------------------------------------------
; Pattern load cues - Spring Yard
; ---------------------------------------------------------------------------
PLC_SYZ:	plcheader
		plcm	KosPM_Crabmeat,		ArtTile_Crabmeat				; crabmeat enemy
		plcm	KosPM_Buzz,			ArtTile_Buzz_Bomber				; buzz bomber enemy
		plcm	KosPM_Yadrin,		ArtTile_Yadrin					; yadrin enemy
		plcm	KosPM_SyzSpike1,	ArtTile_SYZ_Big_Spikeball		; large spikeball	-- Moved to Queue 1; RetroKoH VRAM Reshuffle
		plcm	KosPM_SyzSpike2,	ArtTile_SYZ_Spikeball_Chain		; small spikeball	-- Moved to Queue 1; RetroKoH VRAM Reshuffle
		plcm	KosPM_Roller,		ArtTile_Roller					; roller enemy
		plcm	KosPM_Splats,		ArtTile_Splats					; splats enemy
PLC_SYZ_end:

PLC_SYZ2:	plcheader
		plcm	KosPM_Bumper,		ArtTile_SYZ_Bumper				; bumper
		plcm	KosPM_Cater,		ArtTile_Caterkiller				; caterkiller enemy
		plcm	KosPM_LzSwitch,		ArtTile_Button					; switch
		plcm	KosPM_Spikes,		ArtTile_Spikes					; spikes
		plcm	KosPM_HSpring,		ArtTile_Spring_Horizontal		; horizontal spring
		plcm	KosPM_VSpring,		ArtTile_Spring_Vertical			; vertical spring
PLC_SYZ2_end:

; ---------------------------------------------------------------------------
; Pattern load cues - Scrap Brain
; ---------------------------------------------------------------------------
PLC_SBZ:	plcheader
		plcm	KosPM_Stomper,		ArtTile_SBZ_Moving_Block_Short	; moving platform and stomper
		plcm	KosPM_SbzDoor1,		ArtTile_SBZ_Door				; door
		plcm	KosPM_Girder,		ArtTile_SBZ_Girder				; girder
		plcm	KosPM_BallHog,		ArtTile_Ball_Hog				; ball hog enemy
		plcm	KosPM_SbzWheel1,	ArtTile_SBZ_Disc				; spot on large wheel
		plcm	KosPM_SbzWheel2,	ArtTile_SBZ_Junction			; wheel that grabs Sonic
		plcm	KosPM_SyzSpike1,	ArtTile_SYZ_Big_Spikeball		; large spikeball
		plcm	KosPM_Cutter,		ArtTile_SBZ_Saw					; pizza cutter
		plcm	KosPM_FlamePipe,	ArtTile_SBZ_Flamethrower		; flaming pipe
		plcm	KosPM_SbzFloor,		ArtTile_SBZ_Collapsing_Floor	; collapsing floor
		plcm	KosPM_SbzBlock,		ArtTile_SBZ_Vanishing_Block		; vanishing block
PLC_SBZ_end:

PLC_SBZ2:	plcheader
		plcm	KosPM_Cater,		ArtTile_Caterkiller				; caterkiller enemy
		plcm	KosPM_Bomb,			ArtTile_Bomb					; bomb enemy
		plcm	KosPM_SlideFloor,	ArtTile_SBZ_Moving_Block_Long	; floor that slides away
		plcm	KosPM_SbzDoor2,		ArtTile_SBZ_Horizontal_Door		; horizontal door
		plcm	KosPM_Electric,		ArtTile_SBZ_Electric_Orb		; electric orb
		plcm	KosPM_TrapDoor,		ArtTile_SBZ_Trap_Door			; trapdoor
		plcm	KosPM_SbzFloor,		ArtTile_SBZ_Collapsing_Floor+4	; collapsing floor
		plcm	KosPM_SpinPform,	ArtTile_SBZ_Spinning_Platform	; small spinning platform
		plcm	KosPM_LzSwitch,		ArtTile_Button					; switch
		plcm	KosPM_Spikes,		ArtTile_Spikes					; spikes
		plcm	KosPM_HSpring,		ArtTile_Spring_Horizontal		; horizontal spring
		plcm	KosPM_VSpring,		ArtTile_Spring_Vertical			; vertical spring
PLC_SBZ2_end:

	if NewSBZ3LevelArt
; ---------------------------------------------------------------------------
; Pattern load cues - Scrap Brain Act 3 (New)
; ---------------------------------------------------------------------------
PLC_SBZ3:	plcheader
		plcm	KosPM_LzBlock1,		ArtTile_LZ_Block_1				; block
		plcm	KosPM_LzBlock2,		ArtTile_LZ_Block_2				; blocks
		plcm	KosPM_Waterfall,	ArtTile_LZ_Waterfall			; waterfalls
		plcm	KosPM_Splash,		ArtTile_Splash					; water splash -- Temporary location
		plcm	KosPM_Water,		ArtTile_LZ_Water_Surface		; water surface
		plcm	KosPM_LzSpikeBall,	ArtTile_LZ_Spikeball_Chain		; spiked ball
		plcm	KosPM_FlapDoor_SBZ3,ArtTile_LZ_Flapping_Door		; flapping door
		plcm	KosPM_Bubbles,		ArtTile_LZ_Bubbles				; bubbles, numbers and bubbler
		plcm	KosPM_LzBlock3,		ArtTile_LZ_Moving_Block			; 32x16 block
		plcm	KosPM_LzDoor1,		ArtTile_LZ_Door					; vertical door
		plcm	KosPM_LzSwitch,		ArtTile_Button					; switch
		plcm	KosPM_Burrobot_SBZ3,ArtTile_Burrobot				; burrobot enemy
PLC_SBZ3_end:

PLC_SBZ3_2:	plcheader
		plcm	KosPM_LzPole,		ArtTile_LZ_Pole					; pole that breaks
		plcm	KosPM_LzDoor2,		ArtTile_LZ_Blocks				; large horizontal door
		plcm	KosPM_LzConvPtfm,	ArtTile_LZ_Conveyor_Ptfm		; conveyor platform
		plcm	KosPM_Gargoyle,		ArtTile_LZ_Gargoyle				; gargoyle head
		plcm	KosPM_LzPlatfm,		ArtTile_LZ_Rising_Platform		; rising platform
		plcm	KosPM_Orbinaut_SBZ3,ArtTile_Orbinaut				; orbinaut enemy
		plcm	KosPM_Jaws_SBZ3,	ArtTile_Jaws					; jaws enemy
		plcm	KosPM_Harpoon,		ArtTile_LZ_Harpoon				; harpoon
		plcm	KosPM_Cork,			ArtTile_LZ_Cork					; cork block
		plcm	KosPM_Spikes,		ArtTile_Spikes					; spikes
		plcm	KosPM_HSpring,		ArtTile_Spring_Horizontal		; horizontal spring
		plcm	KosPM_VSpring,		ArtTile_Spring_Vertical			; vertical spring
PLC_SBZ3_2_end:
	endif

; ================================================================================
; Toggleable Mods (Sorted by Context)
; Press Ctrl+Shift+F (Notepad++) and search a toggle name to find all instances in all files
; ================================================================================

; ----- PLAYER ABILITIES ---------------------------------------------------------

; Name: S2 Skid Dust
; Credit: Mercury
; Function: Enables Sonic 2 Skidding Dust
SkidDustEnabled: = 1						; if set to 1, Skid dust will occur when coming to a stop.

; Name: Spin Dash
; Credit: SCHG, DeltaW, Mercury
; Function: Enables the Sonic 2 Spin Dash
SpinDashEnabled: = 1	; if set to 1, the standard Spindash is enabled. If set to 2, the CD variant is used.
	SpinDashCancel: = SpinDashEnabled*0		; if set to 1, Spin Dash can be cancelled by not pressing ABC (usable with Standard Spindash).
	SpinDashNoRevDown: = SpinDashEnabled*0	; if set to 1, Spin Dash will not rev down so long as ABC is held down (usable with Standard Spindash).

; Name: Peelout
; Credit: DeltaW, Mercury
; Function: Enables the Sonic CD Peelout. Also enables the dashing animation while running.
PeeloutEnabled: = 1
; I do NOT recommend enabling this unless you disable the Ground Speed Cap.

; Name: Air Roll
; Credit: RetroKoH (Inspired by a guide by Inferno Gear)
; Function: Enables the Air Roll from Sonic Triple Trouble
AirRollEnabled: = 1						; if set to 1, Sonic can curl into a ball in mid-air by pressing Jump while not rolling
	AutoAirRoll: = AirRollEnabled*0				; if set to 1, air roll will occur automatically when moving downward

; Name: Drop Dash (Incomplete: Need to reset animation if Drop Dash is cancelled)
; Credit: DeltaW, giovanni.gen, Hitaxas, RetroKoH
; Function: Enables the Drop Dash from Sonic Mania & Origins
DropDashEnabled: = 1
	DropDustEnabled: = DropDashEnabled*SkidDustEnabled*1	; if set to 1, dust will emanate when drop-dashing
	ReusableDropDash: = DropDashEnabled*0					; if set to 1, you can try drop dashing again after cancelling (original behavior doesn't allow this)
	AirRollIntoDropDash: = AirRollEnabled*DropDashEnabled*1	; if set to 1, you can transition from Air Roll into Drop Dash by holding the jump button.
; NOTE: Auto-Air Roll currently does not allow for a Drop Dash transition unless ReusableDropDash is enabled

; Name: Elemental Shields (Incomplete: Minor bugfixes)
; Credit: RetroKoH, DeltaW
; Function: Enables the usage of S3K Shields and abilities.
InstashieldEnabled: = 1					; if set to 1, instashield is now enabled (Now split from Elemental Shields toggle).
ShieldsMode: = 2						; 0 - Blue Shield only, 1 - Blue + Elementals, 2 - Elementals only.
S3KDoubleJump: = (InstashieldEnabled|ShieldsMode)>0
	RingMagnetRange: = $40				; The range of the lightning shield's ring magnetism

; Name: Wall Jump (Incomplete -- Not fully compatible with all double jump mechanics)
; Credit: Mercury, RetroKoH
; Function: Enables the Wall Jump used by Mighty in Chaotix
WallJumpEnabled: = 0					; if set to 1, the wall jump is enabled
	WallDustEnabled: = WallJumpEnabled*SkidDustEnabled*1	; if set to 1, dust will emanate when latched to a wall

; Name: 7th Emerald and Super Sonic (Incomplete: Minor Bugfixes)
; Credit: RetroKoH (Palette Credit: Clownacy)
; Function: Adds Super Sonic Form. Sub-mods add more aspects, and tweak existing ones.
; The sub-mods make things quite convoluted. I'll try to simplify things if possible.
; For this reason, I'm not adding Jump Dash to Super Sonic.
SuperMod: = 1
	SevenEmeralds: = SuperMod*1			; if set to 1, a seventh emerald (and special stage) is available. Otherwise, Super Sonic is unlocked w/ 6 emeralds
	SuperMusic: = SuperMod*1			; if set to 1, Super Sonic will use the Sonic 2 Super music
	MultiButtonTransform: = SuperMod*1	; if set to 1, users must tap separate jump buttons to trigger transformation (but this means you can trigger if shielded)
	SuperReversion: = SuperMod*1		; if set to 1, users can revert to normal by double jumping
; NOTE: Super Sonic breaks some objects and foreground elements, visually, due to the changes to blues in Pal Line 0.
; Adjustments will not be made in S1Fixed, as it's far too cumbersome to make a toggleable mod. I might make a separate branch for this in the future.

; ----- GAMEPLAY TWEAKS ----------------------------------------------------------

; Name: Disable Speed Caps
; Credit: Mercury (Ground/Air), RetroKoH (Applied to Devon's Rolling Speed Cap Fix)
; Function: Toggles the speed caps (The original game has speed caps active by default)
GroundSpeedCapEnabled: = 0				; if set to 1, the ground speed cap is active
AirSpeedCapEnabled: = 0					; if set to 1, the air speed cap is active
RollSpeedCapEnabled: = 0				; if set to 1, the rolling speed cap is active (fixed by Devon)

; Name: Original Roll Jump Toggle
; Credit: Mercury
; Function: When turned on, Sonic retains his original roll jump lock (See _incObj/Sonic Jump.asm)
RollJumpLockActive: = 1					; if set to 1, the original roll jump lock is maintained

; Name: Spike Fix Mod
; Credit: FraGag
; Function: Prevents spikes from harming Sonic while he's flashing.
SpikeBugFix: = 0						; if set to 1, the spike "bug" is fixed

; Name: Rebound Mod
; Credit: Mercury
; Function: Makes rebounding from enemies/monitors after rolling off a cliff onto them function the same as if they were jumped on - the rebound is cut short if the jump button is released. 
ReboundMod: = 0

; Name: Sonic 2 Boss Rebounding
; Credit: RetroKoH
; Function: Makes Sonic rebound from bosses as he does in later games.
S2BossRebound: = 0

; Name: CD Balancing Mod
; Credit: Mercury
; Function: Uses the Sonic CD balancing sprites (forward and back) instead of Sonic 1's.
CDBalancing: = 0

; Name: CD Spring Twirl Mod
; Credit: RetroKoH
; Function: Uses the Sonic CD spring sprites (twirling) instead of Sonic 1's.
CDSpringTwirl: = 0

; Name: CD Camera Panning
; Credit: Naoto
; Function: Applies a panning effect to the screen when moving quickly, a la Sonic CD
CDCamera: = 0							; if set to 1, screen will pan forward, a la Sonic CD

; Name: Centralized Camera
; Credit: TomatoWave_0
; Function: Centralizes the standard camera
CenteredCamera: = 0*(CDCamera==0)		; if set to 1, screen will be tighter, locking Sonic in the center

; Name: Camera Scroll Delay
; Credit: Mercury
; Function: Adds a delay before scrolling the camera up and down
ScrollDelay: = 0						; if set to 1, looking up and down will have a delay before the camera scrolls
	ScrollDelayTime: = 120				; number of frames to wait before the camera scrolls when looking up/down
; NOTE: This mod is forced whenever Spin Dash is enabled. THIS toggle is purely for those who don't want the spindash, but still want a delay.

; Name: Camera Lag
; Credit: DeltaW
; Function: Enables the Sonic 3K Camera Lag w/ Spin Dash, Peelout, Flame Dash, and Drop Dash
CameraDashLag: = (SpinDashEnabled|PeeloutEnabled|DropDashEnabled|ShieldsMode)
; Automatically toggled when any of the above elective mods are enabled.

; Name: S3K AfterImages (Incomplete: Add for Super Sonic)
; Credit: Hitaxas (Wooloo Engine)
; Function: Applies After-Image effects to the Speed Shoes
AfterImagesOn: = 0

; Name: Random Monitors
; Credit: RetroKoH
; Function: All monitors are randomized a la Sonic 2 (2P)
RandomMonitors: = 0

; Name: Green Newtrons reappear
; Credit: RetroKoH
; Function: Green Newtrons reappear if you re-approach them after going away.
GreenNewtronReappears: = 1

; Name: GHZ Boss Battle Delay
; Credit: RetroKoH
; Function: You cannot hit Eggman until he lowers the wrecking ball, per the 2013 remake and Origins
GHZBossDelay: = 0						; if set to 1, the boss can't be hit until he lowers the wrecking ball.
; ???NOTE???: I am NOT happy with the hackish manner in which I implemented this. I'll revisit later.

; Name: Limit LZ Block Rising Speed
; Credit: Mercury
; Function: Limits the rising speed of blocks in LZ so that Sonic can jump off them more comfortably.
LimitLZBlockRisingSpeed: = 0			; if set to 1, LZ Rising platforms are speed-capped

; Name: Motobug Behaviour Mod
; Credit: RetroKoH
; Function: Gives Motobug the charging behavior of the Snail from the Sonic 2 Prototype
MotobugBehaviorMod: = 0

; Name: Chopper Animation Tweak
; Credit: RetroKoH
; Function: Makes Chopper flip over the bridge when jumping in the air, making the leap a little more realistic.
ChopperAnimationTweak: = 1

; Name: Caterkiller Destruction Mod
; Credit: RetroKoH (inspired by Sonic 1 Mania (S1 2013 hack))
; Function: Makes Caterkiller's body break apart and fall away when destroyed (parts don't hurt you in this case).
CaterkillerDeathMod: = 0

; Name: Jaws Bubble Generating
; Credit: RetroKoH
; Function: Makes Jaws produce small bubbles from its back when swimming
JawsBubbleGenerate: = 0

; Name: Jaws Behaviour Mod
; Credit: RetroKoH
; Function: Makes Jaws chase after Sonic, similar to Chop-Chop in Sonic 2
JawsBehaviorMod: = 0

; Name: Orbinaut Death Mod
; Credit: RetroKoH (based on CaterkillerDeathMod)
; Function: Makes Orbinaut's orbs fall away when the body is destroyed (orbs don't hurt you in this case).
OrbinautDeathMod: = 0

; Name: Orbinaut Animation Tweak
; Credit: Mercury
; Function: Makes Orbinaut "notice" Sonic at a closer range so that it's more likely to happen onscreen, and "get angry" quicker.
OrbinautAnimationTweak: = 0
	OrbinautAnimationTweakRange: = $80	; horizontal range in pixels at which Sonic is noticed by the Orbinaut
	OrbinautAnimationTweakSpeed: = $8	; animation speed of the Orbinaut's "getting angry" animation
	
; Name: SLZ Orbinaut Behaviour Mod (Incomplete: Remove grey frame from SLZ Orbinaut)
; Credit: Mercury
; Function: Makes the SLZ Orbinauts beatable by giving them behaviour similar to Sonic 4's.
SLZOrbinautBehaviourMod: = 0

; Name: Signpost Control Lock Bypass Fix
; Credit: Fix by Clownacy, reintroduced as mod by Amy Farbright
; Function: Fixes an edge case where being offscreen and in the air as the score tally starts avoids locking controls to run forward
SignpostControlLockFix: = 0

; Name: Post-Boss Instant Screen Unlock
; Credit: RetroKoH
; Function: Allows the right side screen lock to open immediately (as in the remakes) instead of gradually.
PostBossScreenUnlock: = 0
; This function may be necessary depending on how you wish to alter End-of-Level sequences.

; Name: Speed Up/Instant Score Tally
; Credit: Mercury/RetroKoH
; Function: Allows the player to hold a button to speed up the score tally, or just have it occur immediately
SpeedUpScoreTally: = 0					; if set to 1, score tally can be sped up w/ ABC. If 2, it automatically tallies immediately.

; Name: Floating Signposts
; Credit: RetroKoH
; Function: The Signpost flies into the air when you run past it fast enough.
FloatingSignposts: = 0

; Name: Cool and Perfect Bonuses
; Credit: RetroKoH
; Cool Bonus Function: Sonic gets an additional 10000 points if he doesn't get hit (decrements by 100 for each hit).
; Perfect Bonus Function: Sonic gets an additional 50000 points if he collects every ring in a level or Special Stage.
CoolBonusEnabled: = 0
PerfectBonusEnabled: = 0
ExtraBonuses: = CoolBonusEnabled+PerfectBonusEnabled	; if either bonus is enabled, SCORE is removed from the score tally cards.
	CoolBonusHits: = 10		; Number of hits allowed to attain any bonus in a level.
	PerfectScore: = 5000	; Score awarded for Perfect Bonus / 10.
; If both are enabled, the Got Through Card has a 4th tally mapping

; Name: Enemies Drop Rings
; Credit: RetroKoH, DeltaW (Lost Rings Attract code originally from ReadySonic (Mercury))
; Function: Enemies drop rings instead of animals
EnemiesDropRings: = 0
	EnemyRingsAttract: = 1*ShieldsMode	; if set, the Lightning Shield will attract these rings

; Name: Invincibility Buffer
; Credit: RetroKoH
; Function: Gives Sonic a second of invulnerability frames after Invincibility expires
InvincBuffer: = 0
; I saw this in a Sonic 3 AIR Superstars mod. Not sure if that existed in Superstars, but I implemented it here.

; Name: 50k Points Lives Mod
; Credit: RetroKoH
; Function: Simply enables/disables the REV01 addition of extra lives for 50k points
ScoreLives: = 0
	ScoreLivesFactor: = 5000	; Score multiple at which lives are awarded (By default, 1 life for every 50k points)
; NOTE: The game sometimes erroneously gives lives when this is enabled (likely due to incorrect setting of v_scorelife

; Name: Rings Lives Mod
; Credit: RetroKoH
; Function: Simply enables/disables acquisition of lives via rings.
RingsLives: = 1
	RingsLivesFactor: = 100		; Rings multiple at which lives are awarded. By default: 100; Proto: 50.
	; NOTE: Setting this to 50 MIGHT interfere with Continues in the Special Stage.

; Name: Giant Rings In SBZ (INCOMPLETE)
; Credit: Mercury
; Function: Adds Giant Rings (and therefore extra shots at the Special Stage) to SBZ1 and SBZ2.
GiantRingsInSBZ: = 0
; Minor graphical bugs w/ Eggman, and End-of-SS

; Name: Quick Level Restarts
; Credit: RetroKoH
; Function: If enabled, this allows quick restarts whenever a level is restarted from death (music isn't restarted, level art not reloaded, etc).
QuickRestart: = 1
	MusicContinues: = 1*QuickRestart		; if set, music won't restart after death unless necessary
	SkipTitleCard: = 1*QuickRestart			; if set, Title Cards aren't used when restarting after death
	SkipLevelArtLoad: = 1*QuickRestart		; if set, level art won't be reloaded on death (Not recommended if art changes mid-level)
	; ^^ Slight misnomer as this affects collision and layout loading, along with art
; Was considering a sub-mod for object art. Feels unnecessary at this point, honestly.

; Name: Improved Squash Logic
; Credit: Selbi
; Function: If enabled, adds a small extension to the squash-kill logic to make it more fair to the player.
ImprovedSquash: = 0

; ----- FLAIR MODS ---------------------------------------------------------------

; Name: Fade-In SEGA Screen
; Credit: RetroKoH
; Function: Causes the SEGA Screen to fade in, instead of just popping in.
FadeInSEGA: = 1							; if set to 1, the SEGA screen smoothly fades in

; Name: Screen Fading Options
; Credit: RetroKoH/MarkeyJester
; Function: Screens now fade in/out in one of 7 different ways: (Blue, Green, Red, Cyan, Magenta, Yellow, and Full)
PaletteFadeSetting: = 0					; 0 - Blue (Original), 1 - Green, 2 - Red, 3 - Cyan (B+G), 4 - Pink (B+R), 5 - Yellow (G+R), 6 - Full

; Name: Smooth Title Cards
; Credit: Selbi
; Function: Toggles smoother movement of zone title card elements
SmoothTitleCards: = 0					; if set to 1, title cards will move a lot smoother

; Name: GHZ Water Palette Mod
; Credit: Sonic 1 Forever Team
; Function: Toggles GHZ palette between original and Sonic 1 Forever's altered bg water.
GHZForeverPal: = 0						; if set to 1, GHZ is set to Sonic 1 Forever's palette

; Name: Active Death Sequences
; Credit: RetroKoH
; Function: Active elements will not freeze when the player dies.
ActiveDeathSequence: = 1				; if set to 1, active elements don't freeze on death a la Sonic CD

; Name: End-of-Level Music Fade
; Credit: RetroKoH
; Function: Toggles whether music will fade out after the level ends.
EndLevelFadeMusic: = 0

; Name: HUD Scrolls Into View
; Credit: RetroKoH
; Function: HUD Scrolls into view during gameplay.
HUDScrolling: = 0						; if set to 1, the HUD scrolls into frame at the start of a level
	HUDScrollOut: = HUDScrolling*1			; if set to 1, the HUD scrolls out once you hit a signpost, OR hit a Prison Capsule.

; Name: HUD w/ Leading Zeroes
; Credit: Mercury
; Function: Adds Leading 0's to HUD values (Score, Rings, Lives)
HUDHasLeadingZeroes: = 0				; if set to 1, leading zeroes appear on HUD

; Name: HUD Centiseconds
; Credit: Mercury
; Function: Adds Sonic CD-style centiseconds to the HUD
HUDCentiseconds: = 0

; Name: Blinking HUD
; Credit: Mercury
; Function: Makes "TIME" and "RINGS" will blink on and off instead of flashing red. Useful when changing palettes.
HUDBlinking: = 0

; Name: Updated Signposts
; Credit: RetroKoH
; Function: Gives the Signposts a base, similar to those in Sonic CD.
UpdatedSignposts: = 0				; 0 = default signposts; 1 = CD signposts; 2 = hybrid (shorter CD) signposts

; Name: SBZ3 New Art Mod (INCOMPLETE)
; Credit: Trickster/Rohan, RetroKoH
; Function: Provides new art for SBZ Act 3
NewSBZ3LevelArt: = 0

; Name: Ambience Mode
; Credit: RetroKoH
; Function: Disables playing music tracks, allowing only sfx to play
AmbienceMode: = 0

; Name: Empty Emerald Slots
; Credit: RetroKoH
; Function: Displays slots for the missing emeralds in the SS Results Screen
SSResultsSlots: = 0

; Name: S1 8-bit Results Screen
; Credit: RetroKoH
; Function: Displays a dedicated Results screen at the end of a level (Sonic 1: 8-bit)
SMSResults: = 0

; Name: Sonic CD Drowning Sound
; Credit: Speems
; Function: Replaces the Drowning Music with Sonic CD's less-intense sound effects
CDDrowning: = 0

; ----- SPECIAL STAGES -----------------------------------------------------------

; Name: Dynamic Special Stage Walls
; Credit: Mercury
; Function: Dynamically loads the wall art in the Special Stages to free VRAM (for things like the HUD)
DynamicSpecialStageWalls: = 1

; Name: Smooth Special Stage Rotation and Jumping
; Credit: Cinossu and Devon
; Function: Special Stage scrolls smoothly. Movement/Jump angles are also affected.
SmoothSpecialStages: = 1

; Name: Smaller Object Collision Boxes in Special Stages
; Credit: RetroKoH
; Function: Walls and Solids are detected in a 20x20 radius as opposed to the original 24x24, closer to the 2013 Remake.
SmallerSpecialObjects: = 1
	; To use this mod, set the above to 1 and edit the inset values (by default, they are set to 2)
	; It is recommended to ONLY use 2 as an inset value, though you are welcome to use other values.
	Special_WallInset:		equ 2*SmallerSpecialObjects					; pixels inset from each edge of a solid block
	Special_WallRadius:		equ (ss_blocksize/2)-Special_WallInset	; half-width of the wall collision box (minus the inset)
	Special_PickupInset:	equ 1*SmallerSpecialObjects					; pixels inset from each edge of a pickup cell

; Name: Special Stage Index Increases Only If Won
; Credit: Mercury
; Function: Makes the Special Stage index not increase when you fail the stage, allowing you to retry the previous stage.
SpecialStageAdvancementMod: = 0

; Name: HUD (and Time Limits) In Special Stage
; Credit: Mercury/RetroKoH
; Function: Adds HUD to Special Stage. I also fixed one bug w/ Mercury's implementation and expanded upon the stage time feature.
; Depends On: Dynamic Special Stage Walls
HUDInSpecialStage: = 1*DynamicSpecialStageWalls
	SpecialStageHUDType: = 1								; 0=normal; 1=score not shown; 2=score & time not shown; 3=rings only
	TimeLimitInSpecialStage: = 1*(SpecialStageHUDType<2)	; if set, time counts down in the Special Stage from a specified time limit (See SS_LoadData)
		SSPinchTime: = $00001E00		; "pinch" threshold that time must reach in order to trigger "TIME" to flash. Format: $000MSSCC

; Mods listed below alter the layouts in real-time. See variable: AlteredSpecialStages
; Name: Sonic 4 Controls in Special Stage
; Credit: RetroKoH
; Function: If active, Special Stages control like Sonic 4 Ep 1 (Left/Right rotate the stage).
S4SpecialStages: = 0	; (Removes UP/DOWN, and R Blocks)
	S4SS_NoJump: = 1*S4SpecialStages 	; Sub-toggle for disabling jump in the S4 special stage.
; The sub-toggle is NOT recommended unless you modify the layouts to accommodate.
; Wall bounce not included. I tried. Screw that.

; Name: Special Stages Still Appear With All Emeralds
; Credit: Mercury
; Function: Makes the Special Stages still accessible even once all emeralds are collected.
SpecialStagesWithAllEmeralds: = 0		; (Replaces Emeralds w/ 1-Ups if Emeralds are obtained)

; Perfect Bonuses are included here because it helps keep SS_Load efficient.
AlteredSpecialStages: = (S4SpecialStages+SpecialStagesWithAllEmeralds+PerfectBonusEnabled)

; ----- PROTO ELEMENTS -----------------------------------------------------------

; Name: Original Level Order
; Credit: RetroKoH
; Function: Toggles level order between Original and Final
OriginalLevelOrder: = 0						; if set to 1, Level Order is that seen in the original level select screen

; Name: Proto Sonic Palette Mod
; Credit: Ikey Ilex
; Function: Gives Sonic his prototype palette found in the Tom Payne archives. Also seen in Crackers and Sonic CD.
ProtoSonicPalette: = 0

; Name: Proto Percussion
; Credit: OrionNavattan
; Function: Gives the percussion the sound style as heard in earlier prototype versions of the game.
ProtoPercussion: = 0

; Name: Proto Zone Names
; Credit: RetroKoH
; Function: Changes the names of Spring Yard and Scrap Brain to Sparkling and Clock Work, respectively.
ProtoZoneNames: = 0

; Name: Proto Victory Leap
; Credit: RetroKoH
; Function: Restores the victory leap Sonic performs at the end of a level.
ProtoVictoryLeap: = 0
; Unlike the actual prototype, this triggers as soon as Sonic hits a Signpost.
; To-Do: Need to fix Drop Dash bug

; ----- UNDER-THE-HOOD -----------------------------------------------------------

; Name: Debug Path Swappers
; Credit: Clownacy/MarkeyJester
; Function: Sound alert when running through the path swapper while Debug Mode is enabled
DebugPathSwappers: = 1

; Name: Save Game Functionality
; Credit: RetroKoH, s1Disasm Team
; Function: Allows the player to continue from the previous save point (level start, checkpoint)
EnableSRAM:	  = 1	; change to 1 to enable SRAM
BackupSRAM:	  = 1
AddressSRAM:  = 3	; 0 = odd+even; 2 = even only; 3 = odd only
; Below is the variable for the actual mod. SRAM must be enabled to use this mod.
SaveProgressMod: = EnableSRAM*1

; Name: S2 Level Select
; Credit: RetroKoH
; Function: Replaces the Sonic 1 Level Select with a Sonic 2-inspired Level Select
NewLevelSelect:	= 1

; Name: Water Surface Sprite Mod
; Credit: RetroKoH
; If enabled, LZ uses Water Surface sprites from Sonic 2's Aquatic Ruins Zone (albeit recolored to match LZ)
AltWaterSurface: = 0
; Note that this mod is moot if the mod below is enabled

; Name: S3K Underwater Palette Handling
; Credit: ProjectFM (https://sonicresearch.org/community/index.php?threads/removing-the-water-surface-object-in-sonic-1.5975)
; Uses S3K's method of applying the underwater palette, removing the need for the water surface object (if desired)
S3KUnderwaterPalette: = 0				; if set to 1, the HBlank method is changed to that of S3K's.
; I've made this a toggle because the visuals may or may not be desirable to the user.

; ----- DYNAMIC LEVEL ELEMENTS ---------------------------------------------------
; To include Level Palettes, Palette Cycling, Object PLCs, BGMs, Level Art (8x8, 16x16, 128x128), Collision

; Name: Dynamic Level Headers
; Credit: RetroKoH
; If enabled, 

; Name: Dynamic Level Palettes
; Credit: RetroKoH (Based on my S1C Difficulty Mod)
; Loads a different palette for every act (Scrap Brain is unaffected, as it has dynamic palettes by default)
; (By default, they are identical to the original. It'll be up to you to edit them if you use this mod)
DynamicPalettes: = 0					; if set to 1, there will be a separate palette for each act

; Name: Dynamic BGM Music
; Credit: RetroKoH
; Plays a different BGM track for each act (Scrap Brain is unaffected, as it has dynamic palettes by default)
; (By default, they are identical to the original. It'll be up to you to add music if you use this mod)
DynamicBGMs: = 0						; if set to 1, there will be a separate BGM track for each act

; Name: Dynamic Art
; Credit: RetroKoH
; Plays a different BGM track for each act
; (By default, they are identical to the original. It'll be up to you to add music if you use this mod)
DynamicArt: = 0							; if set to 1, there will be separate art loaded for each act
; LevelHeaders is expanded by this mod. In some respects, this might make DynamicPalettes and NewSBZ3LevelArt seem redundant as solo mods.

; Name: Dynamic Collision
; Credit: RetroKoH
; Plays a different BGM track for each act (Scrap Brain is unaffected, as it has dynamic palettes by default)
; (By default, they are identical to the original. It'll be up to you to add collision data if you use this mod)
DynamicCollision: = DynamicArt*0		; if set to 1, there will be separate collision loaded for each act
; This mod is dependant on the DynamicArt mod, if only because there is little reason to have this one, without the other one.

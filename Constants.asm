; ---------------------------------------------------------------------------
; Constants
; ---------------------------------------------------------------------------

Size_of_SegaPCM:			equ $6978
Size_of_DAC_driver_guess:	equ $1760

; Clocks
Master_Clock:    			equ 53693175
M68000_Clock:    			equ Master_Clock/7
Z80_Clock:       			equ Master_Clock/15
FM_Sample_Rate:  			equ M68000_Clock/(6*6*4)
PSG_Sample_Rate: 			equ Z80_Clock/16

; VDP addressses
vdp_data_port:				equ $C00000
vdp_control_port:			equ $C00004
vdp_counter:				equ $C00008

psg_input:					equ $C00011

; Z80 addresses
z80_ram:					equ $A00000	; start of Z80 RAM

z80_dac_timpani_pitch:		equ z80_ram+zTimpani_Pitch
z80_dac_status:				equ z80_ram+zDAC_Status
z80_dac_sample:				equ z80_ram+zDAC_Sample

z80_ram_end:				equ $A02000	; end of non-reserved Z80 RAM
z80_version:				equ $A10001
port_1_data:				equ $A10002
port_2_data:				equ $A10004
port_1_control:				equ $A10008
port_2_control:				equ $A1000A
expansion_control:			equ $A1000C
z80_bus_request:			equ $A11100
z80_reset:					equ $A11200
ym2612_a0:					equ $A04000
ym2612_d0:					equ $A04001
ym2612_a1:					equ $A04002
ym2612_d1:					equ $A04003

sram_port:					equ $A130F1

security_addr:				equ $A14000

; SRAM data (SaveProgressMod)
sram_init					equ 0
sram_zone					equ 2
sram_act					equ 4
sram_lives					equ 6
sram_score					equ 8
sram_scorelife				equ $10
sram_lastspecial			equ $18
sram_emeralds				equ $1A
sram_continues				equ $1E

; VRAM data
vram_win:					equ $A000	; window namespace
vram_fg:					equ $C000	; foreground namespace
vram_bg:					equ $E000	; background namespace
vram_sprites:				equ $F800	; sprite table
vram_hscroll:				equ $FC00	; horizontal scroll table

; Game modes
id_Sega:		equ ptr_GM_Sega-GameModeArray		; $00
id_Title:		equ ptr_GM_Title-GameModeArray		; $04
id_Demo:		equ ptr_GM_Demo-GameModeArray		; $08
id_Level:		equ ptr_GM_Level-GameModeArray		; $0C
id_Special:		equ ptr_GM_Special-GameModeArray	; $10
id_Continue:	equ ptr_GM_Cont-GameModeArray		; $14
id_Ending:		equ ptr_GM_Ending-GameModeArray		; $18
id_Credits:		equ ptr_GM_Credits-GameModeArray	; $1C
	
	if NewLevelSelect
id_MenuScreen:	equ ptr_GM_MenuScreen-GameModeArray	; $20
	endif
	
	if SMSResults
id_Results:		equ  ptr_GM_Results-GameModeArray	; $20/24
	endif

	if SaveProgressMod
id_SRAMError:	equ ptr_GM_SRAMError-GameModeArray	; $20/24/28
	endif

; Sprite data
sprites_max:			equ 80							; maximum number of sprites the Mega Drive can handle
spritelayer_num:		equ 1<<3						; =8 sprite priority layers (must be a power of 2)
spritelayer_size_bits:	equ 7							; layer size must be a power of 2
spritelayer_size:		equ 1<<spritelayer_size_bits	; =$80 (2 bytes entry counter + $7E bytes to store entries)
spritetable_entrysize:	equ 8							; 8 bytes per linked sprite table entry (2 y-pos + 1 size + 1 link + 2 VRAM + 2 x-pos)

; Sizes
Widescreen:				equ 0
screen_width:			equ 320+Widescreen*80			; horizontal size of screen (with adjustment for widescreen)
screen_margin:			equ (screen_width-320)/2		; extra width on each side of the screen
screen_draw_margin:		equ (screen_margin+$F)&$FFF0	; extra width on each side that's rounded up to a multiple of 16px
screen_height:			equ 224							; vertical size of screen

; Various sizes
tile_size:				equ 8*8/2						; size of a single 8x8 tile (32; $20)
chunk_size:				equ $80							; size of a single 128x128 chunk
plane_size_64x32:		equ 64*32*2						; size of plane in 512x256 mode

layout_row_ptrs:		equ 4							; size of a FG/BG row pointer pair (DeltaW S3K Layout Manager)

; Levels
id_GHZ:		equ 0
id_LZ:		equ 1
id_MZ:		equ 2
id_SLZ:		equ 3
id_SYZ:		equ 4
id_SBZ:		equ 5
id_EndZ:	equ 6
id_SS:		equ 7

id_FinalZone:	equ	id_EndZ	; separate Final Zone ID for v_visualzone

; Levels (zone/act word combos)
; (Note: act4 is only used for SBZ3/LZ4)
act1:			equ 0
act2:			equ 1
act3:			equ 2
act4:			equ 3

; Vertical level wrapping
LevelYWrapSize:	equ $800
LevelYWrapMask:	equ LevelYWrapSize-1
LevelYWrapTop:	equ -$100			; upper camera limit in vertically-wrapping acts

; Colours
cBlack:		equ $000			; colour black
cWhite:		equ $EEE			; colour white
cBlue:		equ $E00			; colour blue
cGreen:		equ $0E0			; colour green
cRed:		equ $00E			; colour red
cYellow:	equ cGreen+cRed		; colour yellow
cAqua:		equ cGreen+cBlue	; colour aqua
cMagenta:	equ cBlue+cRed		; colour magenta

; Joypad input (standard)
bitStart:	equ 7
bitA:		equ 6
bitC:		equ 5
bitB:		equ 4
bitR:		equ 3
bitL:		equ 2
bitDn:		equ 1
bitUp:		equ 0

btnStart:	equ 1<<bitStart				; Start 		($80)
btnA:		equ 1<<bitA					; A				($40)
btnC:		equ 1<<bitC					; C				($20)
btnB:		equ 1<<bitB					; B				($10)
btnR:		equ 1<<bitR					; Right			($08)
btnL:		equ 1<<bitL					; Left			($04)
btnDn:		equ 1<<bitDn				; Down			($02)
btnUp:		equ 1<<bitUp				; Up			($01)
btnDir:		equ btnL+btnR+btnDn+btnUp	; Directionals	($0F)
btnBC:		equ btnB+btnC				; B or C		($30)
btnABC:		equ btnA+btnB+btnC			; A, B or C		($70)
btnABCSt:	equ btnA+btnB+btnC+btnStart	; A/B/C/Start	($F0)

; Joypad input (6-button support)
bitMode:	equ 3
bitX:		equ 2
bitY:		equ 1
bitZ:		equ 0
btnMode:	equ 1<<bitMode				; Mode			($08)
btnX:		equ 1<<bitX					; X				($04)
btnY:		equ 1<<bitY					; Y				($02)
btnZ:		equ 1<<bitZ					; Z				($01)
btnXYZ:		equ btnX+btnY+btnZ			; X, Y, or Z	($07)

; ---------------------------------------------------------------------------
; Object Status Table Constants (Rearranged for S3K Priority and Object Managers -- RetroKoH)
; Nomenclature adopted from s1disasm, Sorting adopted from s2disasm
;
; All object-specific OST constants are defined in object files in ../_incObj/..
; ---------------------------------------------------------------------------
; Universal OSTs
obAddr:					equ 0				; 4 bytes | object ID number
obRender:				equ obAddr			; 1 byte  | bitfield for x/y flip, display mode	(top byte of obAddr)
obGfx:					equ 4				; 2 bytes | palette line & VRAM setting
obMap:					equ 6				; 4 bytes | sprite mappings address
obX:					equ $A				; 2 bytes | x-axis position
obXSub:					equ obX+2			; 2 bytes | x-axis subpixel position
obScreenY:				equ obXSub			; 2 bytes | screen-fixed y-axis position
obY:					equ $E				; 2 bytes | y-axis position
obYSub:					equ obY+2			; 2 bytes | y-axis subpixel position
obPriority:				equ $18				; 2 bytes | sprite stack priority
obFrame:				equ $1C				; 1 byte  | current frame displayed
obDispWid:				equ $23				; 1 byte  | display width/2
; ---------------------------------------------------------------------------
; conventions followed by most objects including Sonic:
obVelX:					equ $12				; 2 bytes | x-axis velocity
obVelY:					equ $14				; 2 bytes | y-axis velocity
obHeight:				equ $1A				; 1 byte  | height/2
obWidth:				equ $1B				; 1 byte  | width/2

obAnim:					equ $1D				; 1 byte  | current animation
obAniFrame:				equ $1E				; 1 byte  | current frame in animation script
obTimeFrame:			equ $1F				; 1 byte  | time to next frame (1 byte) / general timer (2 bytes)
obStatus:				equ $22				; 1 byte  | orientation or mode
obRoutine:				equ $24				; 1 byte  | routine number
obAngle:				equ $26				; 1 byte  | angle
; ---------------------------------------------------------------------------
; conventions followed by many objects but NOT Sonic
obRespawnAddr:			equ $16				; 2 bytes | respawn list address
obColHeight:			equ $20				; 1 byte  | collision hitbox height
obColWidth:				equ $21				; 1 byte  | collision hitbox width
ob2ndRout:				equ $25				; 1 byte  | secondary routine number
obSubtype:				equ $28				; 1 byte  | object subtype
; Thinking of swapping obSubtype and 29 with the two below
obColType:				equ $2A				; 1 byte  | low nybble: ReactToItem type; high nybble: Shield Response {Reflect-Lightning-Bubble-Flame}
obColProp:				equ $2B				; 1 byte  | collision extra property
obParent:				equ $3E				; 2 bytes | parent address
; ---------------------------------------------------------------------------
; Boss variables (Any unique variables are found within the object file itself)
obBoss_BufferX:			equ objoff_2C		; 4 bytes | stored X-axis position
obBoss_BufferY:			equ objoff_30		; 4 bytes | stored Y-axis position
; 7 bytes of scratch RAM
obBoss_AttackFlag:		equ objoff_3B		; 1 byte  |
obBoss_DelayTime:		equ objoff_3C		; 2 bytes | delay timer
obBoss_FlashFrames:		equ objoff_3E		; 1 byte  | # of frames to flash white when hit
obBoss_HoverAngle:		equ objoff_3F		; 1 byte  | Used w/ CalcSine for the ship's hover effect
; ---------------------------------------------------------------------------

; ---------------------------------------------------------------------------
; Miscellaneous object scratch-RAM
; ---------------------------------------------------------------------------

objoff_25:	equ $25
objoff_26:	equ $26
objoff_27:	equ $27	; unused
objoff_28:	equ $28
objoff_29:	equ $29
objoff_2A:	equ $2A
objoff_2B:	equ $2B
objoff_2C:	equ $2C
objoff_2D:	equ $2D
objoff_2E:	equ $2E
objoff_2F:	equ $2F
objoff_30:	equ $30
objoff_31:	equ $31	; unused
objoff_32:	equ $32
objoff_33:	equ $33
objoff_34:	equ $34
objoff_35:	equ $35
objoff_36:	equ $36
objoff_37:	equ $37
objoff_38:	equ $38
objoff_39:	equ $39
objoff_3A:	equ $3A
objoff_3B:	equ $3B
objoff_3C:	equ $3C
objoff_3D:	equ $3D
objoff_3E:	equ $3E
objoff_3F:	equ $3F

object_size_bits:		equ 6
object_size:			equ 1<<object_size_bits
; ---------------------------------------------------------------------------

; Devon/KoH Subsprite OSTs -- Subsprite properties set DO override standard OSTs.
; What is actually overridden depends on the amount of sub sprites you have set to display.
mainspr_routine:		equ $13	; added by RetroKoH
mainspr_mapframe:		equ $14	; last byte of obX (2nd byte of obScreenY)
mainspr_childsprites:	equ $15	; amount of child sprites
mainspr_height:			equ $16 ; TO-DO: swap obRespawnAddr with obHeight/Width so we can use those here
mainspr_width:			equ $17

subspr_posdata:			equ $18
sub2_x_pos:				equ $18
sub2_y_pos:				equ $1A
sub3_x_pos:				equ $1C
sub3_y_pos:				equ $1E
sub4_x_pos:				equ $20
sub4_y_pos:				equ $22
sub5_x_pos:				equ $24
sub5_y_pos:				equ $26
sub6_x_pos:				equ $28
sub6_y_pos:				equ $2A
sub7_x_pos:				equ $2C
sub7_y_pos:				equ $2E
sub8_x_pos:				equ $30
sub8_y_pos:				equ $32
sub9_x_pos:				equ $34
sub9_y_pos:				equ $36
next_subspr:			equ 4		; location of the next subspr position

subspr_frames:			equ $38
sub2_mapframe:			equ $38
sub3_mapframe:			equ $39
sub4_mapframe:			equ $3A
sub5_mapframe:			equ $3B
sub6_mapframe:			equ $3C
sub7_mapframe:			equ $3D
sub8_mapframe:			equ $3E
sub9_mapframe:			equ $3F
; ---------------------------------------------------------------------------

; ---------------------------------------------------------------------------
; obRender constants
;
renXFlip:		equ 0	; horizontal flip flag
renYFlip:		equ 1	; vertical flip flag
renRelative:	equ 2	; if set, screen coordinates are relative to the level. If clear, screen coordinates are absolute.
renBGAlign:		equ 3	; object's sprite is aligned to the background
renUseHeight:	equ 4	; objects use obHeight to decide if object is on-screen, otherwise height is assumed to be $20 (used for large objects)
renRawMap:		equ 5	; sprites use raw mappings - i.e. object consists of a single sprite instead of multipart sprite mappings (e.g. broken block fragments)
renMultiDraw:	equ 6	; object renders subsprites (multiple sprites for one object)
renVisible:		equ 7	; object is visible on-screen
; ---------------------------------------------------------------------------

; ---------------------------------------------------------------------------
; obStatus bitfield constants
;
; Sonic's status bits (status)
staFacing:		equ 0 ; status Facing is cleared when facing right, and set when facing left.
staAir:			equ 1 ; status Air notes whether or not Sonic is in the air.
staSpin:		equ 2 ; status Spin notes whether or not Sonic is spinning.
staOnObj:		equ 3 ; status OnObj notes whether or not Sonic is standing on an object.
staRollJump:	equ 4 ; status RollJump notes whether or not Sonic is jumping from a roll. If so, he cannot control his trajectory.
staPush:		equ 5 ; status Push notes whether or not Sonic is pushing an object.
staWater:		equ 6 ; status Water is set when Sonic is in the water.
staSSJump:		equ 7 ; status SSJump is set when Sonic jumps in a Special Stage.
; Sonic's status masks
maskFacing:		equ 1<<staFacing		; $01
maskAir:		equ 1<<staAir			; $02
maskSpin:		equ 1<<staSpin			; $04
maskOnObj:		equ 1<<staOnObj			; $08
maskRollJump:	equ 1<<staRollJump		; $10
maskPush:		equ 1<<staPush			; $20
maskWater:		equ 1<<staWater			; $40
;
; Other objects' status bits
staFlipX:		equ 0 ; status FlipX is cleared when facing left, and set when facing right.
staFlipY:		equ 1 ; status FlipY is set if the sprite is flipped vertically. Cleared otherwise.
staSonicOnObj:	equ 3 ; status SonicOnObj notes whether or not Sonic is standing on the object. Bit 4 would test for Player 2
staPointyObj:	equ 4 ; status PointyObj is set for hazards that should produce a spike sfx when hit by Sonic
staSonicPush:	equ 5 ; status Push notes whether or not Sonic is pushing the object. Bit 6 would test for Player 2
; Other objects' status masks
maskFlipX:		equ 1<<staFlipX			; $01
maskFlipY:		equ 1<<staFlipY			; $02
	; 4
maskSonicOnObj:	equ 1<<staSonicOnObj	; $08
maskPointyObj:	equ 1<<staPointyObj		; $10
maskSonicPush:	equ 1<<staSonicPush		; $20
	; $40
; ---------------------------------------------------------------------------
; status_secondary bitfield constants

; status_secondary bit numbers
sta2ndShield:		equ	0
sta2ndInvinc:		equ	1
sta2ndShoes:		equ	2
sta2ndGoggles:		equ 3	; Debug item

sta2ndFShield:		equ 4
sta2ndBShield:		equ 5
sta2ndLShield:		equ 6
sta2ndSuper:		equ 7	; SuperMod

; obShieldProp bits
shPropFlame:		equ sta2ndFShield
shPropBubble:		equ sta2ndBShield
shPropLightning:	equ sta2ndLShield
shPropReflect:		equ 7

; status_secondary masks
mask2ndShield:		equ	1<<sta2ndShield		; $01
mask2ndInvinc:		equ	1<<sta2ndInvinc		; $02
mask2ndShoes:		equ	1<<sta2ndShoes		; $04

mask2ndFShield:		equ	1<<sta2ndFShield	; $10
mask2ndBShield:		equ	1<<sta2ndBShield	; $20
mask2ndLShield:		equ	1<<sta2ndLShield	; $40

mask2ndChkElement:	equ $70					; Elemental Shield bits checked
mask2ndChkShield:	equ $71					; Every shield bit checked
mask2ndRmvShield:	equ	~mask2ndChkShield	; ~$71
; ---------------------------------------------------------------------------
; obGfx constants
gfxFlipX:			equ 3					; if set, sprites will be flipped horizontally.
gfxFlipY:			equ 4					; if set, sprites will be flipped vertically.
gfxPalLower:		equ 5					; upper bit; sets base palette line to 1
gfxPalUpper:		equ 6					; upper bit; sets base palette line to 2 or 3
gfxPriority:		equ 7					; used on the upper byte

maskDrawing:		equ $7FFF
maskHighPriority:	equ $8000
; ---------------------------------------------------------------------------
; priority address constants -- RetroKoH/Devon S3K+ Priority Manager
priority0:	equ	v_spritequeue
priority1:	equ	v_spritequeue+$80
priority2:	equ	v_spritequeue+$100
priority3:	equ	v_spritequeue+$180
priority4:	equ	v_spritequeue+$200
priority5:	equ	v_spritequeue+$280
priority6:	equ	v_spritequeue+$300
priority7:	equ	v_spritequeue+$380

; Animation flags
afEnd:			equ $FF	; return to beginning of animation
afBack:			equ $FE	; go back (specified number) bytes
afChange:		equ $FD	; run specified animation
afRoutine:		equ $FC	; increment routine counter
afReset:		equ $FB	; reset animation and 2nd object routine counter
af2ndRoutine:	equ $FA	; increment 2nd routine counter

; Background music
bgm__First:		equ $01	; Expanded Sound Index

	if DynamicBGMs
; -----------------------------------------------------------------------
bgm_GHZ1:		equ ((ptr_mus01-MusicIndex)/4)+bgm__First
bgm_GHZ2:		equ ((ptr_mus01b-MusicIndex)/4)+bgm__First
bgm_GHZ3:		equ ((ptr_mus01c-MusicIndex)/4)+bgm__First
bgm_LZ1:		equ ((ptr_mus02-MusicIndex)/4)+bgm__First
bgm_LZ2:		equ ((ptr_mus02b-MusicIndex)/4)+bgm__First
bgm_LZ3:		equ ((ptr_mus02c-MusicIndex)/4)+bgm__First
bgm_MZ1:		equ ((ptr_mus03-MusicIndex)/4)+bgm__First
bgm_MZ2:		equ ((ptr_mus03b-MusicIndex)/4)+bgm__First
bgm_MZ3:		equ ((ptr_mus03c-MusicIndex)/4)+bgm__First
bgm_SLZ1:		equ ((ptr_mus04-MusicIndex)/4)+bgm__First
bgm_SLZ2:		equ ((ptr_mus04b-MusicIndex)/4)+bgm__First
bgm_SLZ3:		equ ((ptr_mus04c-MusicIndex)/4)+bgm__First
bgm_SYZ1:		equ ((ptr_mus05-MusicIndex)/4)+bgm__First
bgm_SYZ2:		equ ((ptr_mus05b-MusicIndex)/4)+bgm__First
bgm_SYZ3:		equ ((ptr_mus05c-MusicIndex)/4)+bgm__First
bgm_SBZ1:		equ ((ptr_mus06-MusicIndex)/4)+bgm__First
bgm_SBZ2:		equ ((ptr_mus06b-MusicIndex)/4)+bgm__First
bgm_SBZ3:		equ ((ptr_mus06c-MusicIndex)/4)+bgm__First
; -----------------------------------------------------------------------
	else
; -----------------------------------------------------------------------
bgm_GHZ:		equ ((ptr_mus01-MusicIndex)/4)+bgm__First
bgm_LZ:			equ ((ptr_mus02-MusicIndex)/4)+bgm__First
bgm_MZ:			equ ((ptr_mus03-MusicIndex)/4)+bgm__First
bgm_SLZ:		equ ((ptr_mus04-MusicIndex)/4)+bgm__First
bgm_SYZ:		equ ((ptr_mus05-MusicIndex)/4)+bgm__First
bgm_SBZ:		equ ((ptr_mus06-MusicIndex)/4)+bgm__First
; ------------------------------------------------------------------------
	endif

bgm_Invincible:	equ ((ptr_mus07-MusicIndex)/4)+bgm__First
bgm_ExtraLife:	equ ((ptr_mus08-MusicIndex)/4)+bgm__First
bgm_SpecialStage:	equ ((ptr_mus09-MusicIndex)/4)+bgm__First
bgm_Title:		equ ((ptr_mus0A-MusicIndex)/4)+bgm__First
bgm_Ending:		equ ((ptr_mus0B-MusicIndex)/4)+bgm__First
bgm_Boss:		equ ((ptr_mus0C-MusicIndex)/4)+bgm__First
bgm_FZ:			equ ((ptr_mus0D-MusicIndex)/4)+bgm__First
bgm_GotThrough:	equ ((ptr_mus0E-MusicIndex)/4)+bgm__First
bgm_GameOver:	equ ((ptr_mus0F-MusicIndex)/4)+bgm__First
bgm_Continue:	equ ((ptr_mus10-MusicIndex)/4)+bgm__First
bgm_Credits:	equ ((ptr_mus11-MusicIndex)/4)+bgm__First
bgm_Drowning:	equ ((ptr_mus12-MusicIndex)/4)+bgm__First
bgm_Emerald:	equ ((ptr_mus13-MusicIndex)/4)+bgm__First
bgm_Options:	equ ((ptr_mus14-MusicIndex)/4)+bgm__First
bgm_Super:		equ ((ptr_mus15-MusicIndex)/4)+bgm__First
bgm__Last:		equ ((ptr_musend-MusicIndex-4)/4)+bgm__First

; Remaining BGM Slots Unused

; Sound effects
sfx__First:		equ $A0
sfx_Jump:		equ ((ptr_sndA0-SoundIndex)/4)+sfx__First
sfx_Lamppost:	equ ((ptr_sndA1-SoundIndex)/4)+sfx__First
sfx_A2:			equ ((ptr_sndA2-SoundIndex)/4)+sfx__First
sfx_Death:		equ ((ptr_sndA3-SoundIndex)/4)+sfx__First
sfx_Skid:		equ ((ptr_sndA4-SoundIndex)/4)+sfx__First
sfx_A5:			equ ((ptr_sndA5-SoundIndex)/4)+sfx__First
sfx_HitSpikes:	equ ((ptr_sndA6-SoundIndex)/4)+sfx__First
sfx_Push:		equ ((ptr_sndA7-SoundIndex)/4)+sfx__First
sfx_SSGoal:		equ ((ptr_sndA8-SoundIndex)/4)+sfx__First
sfx_SSItem:		equ ((ptr_sndA9-SoundIndex)/4)+sfx__First
sfx_Splash:		equ ((ptr_sndAA-SoundIndex)/4)+sfx__First
sfx_AB:			equ ((ptr_sndAB-SoundIndex)/4)+sfx__First
sfx_HitBoss:	equ ((ptr_sndAC-SoundIndex)/4)+sfx__First
sfx_Bubble:		equ ((ptr_sndAD-SoundIndex)/4)+sfx__First
sfx_Fireball:	equ ((ptr_sndAE-SoundIndex)/4)+sfx__First
sfx_Shield:		equ ((ptr_sndAF-SoundIndex)/4)+sfx__First
sfx_Saw:		equ ((ptr_sndB0-SoundIndex)/4)+sfx__First
sfx_Electric:	equ ((ptr_sndB1-SoundIndex)/4)+sfx__First
sfx_Drown:		equ ((ptr_sndB2-SoundIndex)/4)+sfx__First
sfx_Flamethrower:equ ((ptr_sndB3-SoundIndex)/4)+sfx__First
sfx_Bumper:		equ ((ptr_sndB4-SoundIndex)/4)+sfx__First
sfx_Ring:		equ ((ptr_sndB5-SoundIndex)/4)+sfx__First
sfx_SpikesMove:	equ ((ptr_sndB6-SoundIndex)/4)+sfx__First
sfx_Rumbling:	equ ((ptr_sndB7-SoundIndex)/4)+sfx__First
sfx_B8:			equ ((ptr_sndB8-SoundIndex)/4)+sfx__First
sfx_Collapse:	equ ((ptr_sndB9-SoundIndex)/4)+sfx__First
sfx_SSGlass:	equ ((ptr_sndBA-SoundIndex)/4)+sfx__First
sfx_Door:		equ ((ptr_sndBB-SoundIndex)/4)+sfx__First
sfx_Teleport:	equ ((ptr_sndBC-SoundIndex)/4)+sfx__First
sfx_ChainStomp:	equ ((ptr_sndBD-SoundIndex)/4)+sfx__First
sfx_Roll:		equ ((ptr_sndBE-SoundIndex)/4)+sfx__First
sfx_Continue:	equ ((ptr_sndBF-SoundIndex)/4)+sfx__First
sfx_Basaran:	equ ((ptr_sndC0-SoundIndex)/4)+sfx__First
sfx_BreakItem:	equ ((ptr_sndC1-SoundIndex)/4)+sfx__First
sfx_Warning:	equ ((ptr_sndC2-SoundIndex)/4)+sfx__First
sfx_GiantRing:	equ ((ptr_sndC3-SoundIndex)/4)+sfx__First
sfx_Bomb:		equ ((ptr_sndC4-SoundIndex)/4)+sfx__First
sfx_Cash:		equ ((ptr_sndC5-SoundIndex)/4)+sfx__First
sfx_RingLoss:	equ ((ptr_sndC6-SoundIndex)/4)+sfx__First
sfx_ChainRise:	equ ((ptr_sndC7-SoundIndex)/4)+sfx__First
sfx_Burning:	equ ((ptr_sndC8-SoundIndex)/4)+sfx__First
sfx_Bonus:		equ ((ptr_sndC9-SoundIndex)/4)+sfx__First
sfx_EnterSS:	equ ((ptr_sndCA-SoundIndex)/4)+sfx__First
sfx_WallSmash:	equ ((ptr_sndCB-SoundIndex)/4)+sfx__First
sfx_Spring:		equ ((ptr_sndCC-SoundIndex)/4)+sfx__First
sfx_Switch:		equ ((ptr_sndCD-SoundIndex)/4)+sfx__First
sfx_RingLeft:	equ ((ptr_sndCE-SoundIndex)/4)+sfx__First
sfx_Signpost:	equ ((ptr_sndCF-SoundIndex)/4)+sfx__First
sfx__Last:		equ ((ptr_sndend-SoundIndex-4)/4)+sfx__First

; Special sound effects
spec__First:	equ $D0
sfx_Waterfall:	equ ((ptr_sndD0-SpecSoundIndex)/4)+spec__First

; Additional SFX will not be toggled in/out. They will instead stay in ROM.
sfx_SpinDash:	equ ((ptr_sndD1-SpecSoundIndex)/4)+spec__First
sfx_Charge:		equ ((ptr_sndD2-SoundIndex)/4)+sfx__First
sfx_Release:	equ ((ptr_sndD3-SoundIndex)/4)+sfx__First
sfx_Stop:		equ ((ptr_sndD4-SoundIndex)/4)+sfx__First
sfx_InstaAtk:	equ ((ptr_sndD5-SoundIndex)/4)+sfx__First
sfx_FShield:	equ ((ptr_sndD6-SoundIndex)/4)+sfx__First
sfx_FShieldAtk:	equ ((ptr_sndD7-SoundIndex)/4)+sfx__First
sfx_BShield:	equ ((ptr_sndD8-SoundIndex)/4)+sfx__First
sfx_BShieldAtk:	equ ((ptr_sndD9-SoundIndex)/4)+sfx__First
sfx_LShield:	equ ((ptr_sndDA-SoundIndex)/4)+sfx__First
sfx_LShieldAtk:	equ ((ptr_sndDB-SoundIndex)/4)+sfx__First
sfx_DropDash:	equ ((ptr_sndDC-SoundIndex)/4)+sfx__First
sfx_Perfect:	equ ((ptr_sndDD-SoundIndex)/4)+sfx__First
sfx_CDDrown:	equ ((ptr_sndDE-SoundIndex)/4)+sfx__First
spec__Last:		equ ((ptr_specend-SpecSoundIndex-4)/4)+spec__First

flg__First:		equ $FB	; Expanded Sound Index
bgm_Fade:		equ ((ptr_flgFB-Sound_ExIndex)/4)+flg__First
sfx_Sega:		equ ((ptr_flgFC-Sound_ExIndex)/4)+flg__First
bgm_Speedup:	equ ((ptr_flgFD-Sound_ExIndex)/4)+flg__First
bgm_Slowdown:	equ ((ptr_flgFE-Sound_ExIndex)/4)+flg__First
bgm_Stop:		equ ((ptr_flgFF-Sound_ExIndex)/4)+flg__First
flg__Last:		equ ((ptr_flgend-Sound_ExIndex-4)/4)+flg__First

		include "_maps/Sonic Sprite Constants.asm"

; Boss locations
; The main values are based on where the camera boundaries mainly lie
; The end values are where the camera scrolls towards after defeat
boss_ghz_x:		equ $2960		; Green Hill Zone
boss_ghz_y:		equ $300
boss_ghz_end:	equ boss_ghz_x+$160

boss_lz_x:		equ $1DE0		; Labyrinth Zone
boss_lz_y:		equ $C0
boss_lz_end:	equ boss_lz_x+$250

boss_mz_x:		equ $1800		; Marble Zone
boss_mz_y:		equ $210
boss_mz_end:	equ boss_mz_x+$160

boss_slz_x:		equ $2000		; Star Light Zone
boss_slz_y:		equ $210
boss_slz_end:	equ boss_slz_x+$160

boss_syz_x:		equ $2C00		; Spring Yard Zone
boss_syz_y:		equ $4CC
boss_syz_end:	equ boss_syz_x+$140

boss_sbz2_x:	equ $2050		; Scrap Brain Zone Act 2 Cutscene
boss_sbz2_y:	equ $510

boss_fz_x:		equ $2450		; Final Zone
boss_fz_y:		equ $510
boss_fz_end:	equ boss_fz_x+$2B0

; Tile VRAM Locations
; Shared
ArtTile_GHZ_MZ_Swing:			equ $39C				; ✓ -- GHZ and MZ
ArtTile_Fireball:				equ $3AA				; ✓ -- MZ and SLZ
ArtTile_Crabmeat:				equ $3C2				; ✓ -- GHZ and SYZ
ArtTile_Buzz_Bomber:			equ $406				; ✓ -- GHZ, MZ, SYZ
ArtTile_Orbinaut:				equ $40A				; ✓ -- LZ and SLZ
ArtTile_Button:					equ $43D				; ✓ -- MZ, SYZ, LZ
ArtTile_Caterkiller:			equ $445				; ✓ -- MZ, SYZ and SBZ
ArtTile_Yadrin:					equ $455				; ✓ -- MZ and SYZ
ArtTile_Bomb:					equ $455				; ✓ -- SLZ and SBZ

; Green Hill Zone
ArtTile_GHZ_Flower_4:			equ $340				; ✓ animtiles4
ArtTile_GHZ_Flower_Stalk:		equ $358				; ✓ 4
ArtTile_GHZ_Sunflower:			equ $35C				; ✓ Uncompressed: 16
ArtTile_GHZ_Purple_Flower:		equ $36C				; ✓ Uncompressed: 12
ArtTile_GHZ_Waterfall:			equ $378				; ✓ Uncompressed: 8
ArtTile_GHZ_Flower_3:			equ $380				; ✓ animtiles5
ArtTile_GHZ_Big_Flower_2:		equ $390				; ✓ animtiles6
; ===== IN-GAME LEVEL OBJECTS ====================
ArtTile_GHZ_Purple_Rock:		equ $33E				; ✓
ArtTile_GHZ_Spike_Pole:			equ $380				; ✓
ArtTile_GHZ_Bridge:				equ $392				; ✓
ArtTile_GHZ_Smashable_Wall:		equ $3AA				; ✓
ArtTile_GHZ_Edge_Wall:			equ $3B6				; ✓
ArtTile_Chopper:				equ $43D				; ✓
ArtTile_GHZ_Giant_Ball:			equ $462				; ✓
ArtTile_Newtron:				equ $488				; ✓
ArtTile_Moto_Bug:				equ $4DD				; ✓

; Marble Zone
ArtTile_MZ_Animated_Magma:		equ $297				; ✓ Uncompressed: 16
ArtTile_MZ_Animated_Lava:		equ $2A7				; ✓ Uncompressed: 8
ArtTile_MZ_Torch:				equ $2AF				; ✓ Uncompressed: 6
ArtTile_MZ_Lava:				equ $2B5				; ✓
ArtTile_MZ_Spike_Stomper:		equ $351				; ✓
ArtTile_Basaran:				equ $3D6				; ✓
ArtTile_MZ_Glass_Pillar:		equ $492				; ✓
ArtTile_MZ_Block:				equ $4AC				; ✓
ArtTile_MZ_UFO:					equ $4F2				; Uncompressed: 8

; Spring Yard Zone
ArtTile_SYZ_Big_Spikeball:		equ $372				; ✓ (Actually also used in SBZ)
ArtTile_SYZ_Bumper:				equ $38A				; ✓
ArtTile_Splats:					equ $3A0				; ✓
ArtTile_SYZ_Spikeball_Chain:	equ $492				; ✓
ArtTile_Roller:					equ $496				; ✓

; Labyrinth Zone
ArtTile_LZ_Block_1:				equ $1C6				; ✓
ArtTile_LZ_Block_2:				equ $1D6				; ✓
ArtTile_LZ_Waterfall:			equ $23E				; ✓
ArtTile_LZ_Gargoyle:			equ $2AB				; ✓
ArtTile_LZ_Spikeball_Chain:		equ $2CC				; ✓
ArtTile_LZ_Flapping_Door:		equ $2E4				; ✓
ArtTile_LZ_Bubbles:				equ $304				; ✓
ArtTile_LZ_Moving_Block:		equ $378				; ✓
ArtTile_LZ_Door:				equ $380				; ✓
ArtTile_LZ_Harpoon:				equ $388				; ✓
ArtTile_LZ_Push_Block:			equ $392				; ✓ -- Appears to be correct
ArtTile_LZ_Blocks:				equ $39A				; ✓
ArtTile_LZ_Conveyor_Wheel:		equ $3AA				; ✓ (Now only $10 tiles here)
ArtTile_LZ_Conveyor_Ptfm:		equ $3BA				; ✓ (Only 8 tiles here)
ArtTile_LZ_Water_Surface:		equ $3C2				; ✓ (Moved down; might make dynamic)
ArtTile_LZ_Rising_Platform:		equ $3F2				; ✓
ArtTile_LZ_Cork:				equ $429				; ✓
ArtTile_LZ_Sonic_Drowning:		equ $440				; For now, leave this alone.
ArtTile_LZ_Pole:				equ $445				; ✓
ArtTile_Jaws:					equ $44D				; ✓
ArtTile_Burrobot:				equ $46D				; ✓
ArtTile_Splash:					equ $4C5				; ✓ - Temporary Location

; Star Light Zone
ArtTile_SLZ_Pylon:				equ $36A				; ✓
ArtTile_SLZ_Seesaw:				equ $37A				; ✓
ArtTile_SLZ_Spikeball:			equ $3D6				; ✓ 
ArtTile_SLZ_Swing:				equ $3E8				; ✓
ArtTile_SLZ_Fan:				equ $429				; ✓
ArtTile_SLZ_Shrapnel:			equ $47C				; ✓ -- For boss
ArtTile_SLZ_Fireball_Launcher:	equ $47E				; ✓
ArtTile_SLZ_Smashable_Wall:		equ $486				; ✓
ArtTile_SLZ_Collapsing_Floor:	equ $48E				; ✓

; Scrap Brain Zone
ArtTile_SBZ_Smoke_Puff_1:		equ $2A9				; ✓
ArtTile_SBZ_Smoke_Puff_2:		equ $2B5				; ✓
ArtTile_SBZ_Moving_Block_Short:	equ $2C1				; ✓
ArtTile_SBZ_Door:				equ $2E9				; ✓
ArtTile_SBZ_Girder:				equ $2F1				; ✓
ArtTile_Ball_Hog:				equ $303				; ✓
ArtTile_SBZ_Saw:				equ $332				; ✓ SBZCutter
ArtTile_SBZ_Vanishing_Block:	equ $356				; ✓
ArtTile_SBZ_Trap_Door:			equ $396				; ✓
ArtTile_SBZ_Horizontal_Door:	equ $3C7				; ✓
ArtTile_SBZ_Collapsing_Floor:	equ $3D6				; ✓ Used Twice
ArtTile_SBZ_Moving_Block_Long:	equ $3DE				; ✓
ArtTile_SBZ_Electric_Orb:		equ $3ED				; ✓
ArtTile_SBZ_Spinning_Platform:	equ $401				; ✓
ArtTile_SBZ_Flamethrower:		equ $47E				; ✓
ArtTile_SBZ_Disc:				equ $49A				; ✓ SBZWheel1
ArtTile_SBZ_Junction:			equ $49E				; ✓ SBZWheel2

; Final Zone
ArtTile_FZ_Boss:				equ $300
ArtTile_FZ_Eggman_Fleeing:		equ $3A0
ArtTile_FZ_Eggman_No_Vehicle:	equ $470

; General Level Art
ArtTile_Level:					equ $000
ArtTile_Missile_Disolve:		equ $41C ; Unused
ArtTile_Spring_Horizontal:		equ $4FA				; ✓
ArtTile_Spring_Vertical:		equ $50A				; ✓
ArtTile_Lamppost:				equ $518				; ✓
ArtTile_Points:					equ $522				; ✓
ArtTile_Dust:					equ $52B				; ✓
ArtTile_Shield:					equ $53B				; ✓ A760
ArtTile_LShield_Sparks:			equ ArtTile_Shield+$15	;
ArtTile_Game_Over:				equ ArtTile_Sonic		; ✓
ArtTile_Spikes:					equ $560				; ✓
ArtTile_Title_Card:				equ $568				; ✓ - Make letters uncompressed?
ArtTile_Animal_1:				equ $568				; ✓
ArtTile_Animal_2:				equ $57A				; ✓
ArtTile_Explosion:				equ $58C				; ✓

; Test w/ Optimal and Normal Title cards
ArtTile_Ring:					equ $5F4				; ✓
ArtTile_LostRing:				equ $5F8				; ✓
ArtTile_RingSparkles:			equ $5FC				; ✓

ArtTile_Monitor:				equ $680				; ✓ - Optimized by removing life icon (Use HUD life icon)
ArtTile_HUD:					equ $6CA				; ✓ - Optimized by removing 1 R
ArtTile_Sonic:					equ $780				; ✓ - Player 1
ArtTile_Goggles:				equ $7BC				; Testing
ArtTile_Lives_Counter:			equ $7D4				; ✓

; Eggman
ArtTile_Eggman:					equ $3F0				; ✓
ArtTile_Eggman_Face:			equ $413				;
ArtTile_Eggman_Weapons:			equ $45C				; ✓
ArtTile_Eggman_Spikeball:		equ $504				; Test this
ArtTile_Eggman_Exhaust:			equ $51A				; ?
ArtTile_Eggman_Button:			equ $4A4				; SBZ2 Cutscene. Leave alone for now. < Align this w/ ArtTile_Button?
ArtTile_Eggman_Trap_Floor:		equ $518				; SBZ2 Cutscene. Leave alone for now.

; End of Level
ArtTile_Giant_Ring:				equ $430				; ✓
ArtTile_Giant_Ring_Flash:		equ $462				; ✓
ArtTile_Prison_Capsule:			equ $49D				; ✓
ArtTile_Hidden_Points:			equ $4B6				; ✓
ArtTile_Warp:					equ $541				; Currently unused. Can overwrite Shield art if used.
ArtTile_Mini_Sonic:				equ ArtTile_Monitor		; ✓
ArtTile_Signpost:				equ $680				; ✓
ArtTile_Bonuses:				equ $6B0				; ✓ - Moved to overwrite some monitor art.
ArtTile_Perfect:				equ $7B0				; Zone/Special Stage Results

; Sega Screen
ArtTile_Sega_Tiles:				equ $000

; Title Screen - This is fine as is.
ArtTile_Title_Japanese_Text:	equ $000
ArtTile_Title_Foreground:		equ $200
ArtTile_Title_Trademark:		equ $30E
ArtTile_Title_Sonic:			equ $310
ArtTile_Level_Select_Font:		equ $680

; Continue Screen
ArtTile_Continue_Sonic:			equ $500
ArtTile_Continue_Number:		equ $6FC				; Check this

; Ending
ArtTile_Ending_Flowers:			equ $3A0				; ✓
ArtTile_Ending_Emeralds:		equ $3C5				; ✓
ArtTile_Ending_Sonic:			equ $3E1				; ✓
ArtTile_Ending_Eggman:			equ $524				; Unused
ArtTile_Ending_Rabbit:			equ $524				; ✓
ArtTile_Ending_Chicken:			equ $536				; ✓
ArtTile_Ending_Penguin:			equ $544				; ✓
ArtTile_Ending_Seal:			equ $556				; ✓
ArtTile_Ending_Pig:				equ $564				; ✓
ArtTile_Ending_Flicky:			equ $576				; ✓
ArtTile_Ending_Squirrel:		equ $584				; ✓
ArtTile_Ending_STH:				equ $596				; ✓

; Try Again Screen
ArtTile_Try_Again_Emeralds:		equ $3C5
ArtTile_Try_Again_Eggman:		equ $3E1

; Special Stage
ArtTile_SS_Background_Clouds:	equ $000
ArtTile_SS_Background_Fish:		equ $051
ArtTile_SS_Wall:				equ $142
ArtTile_SS_HUD:					equ $1F9
ArtTile_SS_Plane_1:				equ $200				; Check this
ArtTile_SS_Lives:				equ $22F
ArtTile_SS_Bumper:				equ $23B
ArtTile_SS_Goal:				equ $251
ArtTile_SS_Up_Down:				equ $263
ArtTile_SS_R_Block:				equ $2F0
ArtTile_SS_Plane_2:				equ $300				; Check this
ArtTile_SS_Extra_Life:			equ $370
ArtTile_SS_Emerald_Sparkle:		equ $3F0
ArtTile_SS_Plane_3:				equ $400				; Check this
ArtTile_SS_Red_White_Block:		equ $470
ArtTile_SS_Ghost_Block:			equ $4F0
ArtTile_SS_Plane_4:				equ $500				; Check this
ArtTile_SS_W_Block:				equ $570
ArtTile_SS_Glass:				equ $5F0
ArtTile_SS_Plane_5:				equ $600				; Check this
ArtTile_SS_Plane_6:				equ $700				; Check this
ArtTile_SS_Emerald:				equ $770
ArtTile_SS_Zone_1:				equ $790				; ✓
ArtTile_SS_Ring:				equ $799				; ✓
ArtTile_SS_RingSparkles:		equ $79D				; ✓
ArtTile_SS_Cursor:				equ $790				; ✓
ArtTile_SS_Delete:				equ $7B0				; Check this

; Special Stage Results
ArtTile_SS_Results_Emeralds:	equ $140

; Font
ArtTile_Sonic_Team_Font:		equ $0A6
ArtTile_Credits_Font:			equ $58C				; ✓

; Level Select
ArtTile_MenuFont:				equ $10					; level select font (Nem_MenuStuff)
ArtTile_MenuBackground:			equ $40					; uncompressed background starts here
ArtTile_LevelSelectIcons:		equ $90					; zone icon art

; Special Stage
ss_layout_padding:				equ $20
ss_layout_rowlength:			equ $80
ss_layout_rows:					equ $40
ss_matrixsize:					equ 20					; was 16

ss_rotatespeed:					equ $40					; base special stage rotation speed
ss_timeout:						equ 30					; delay after touching an UP/DOWN or R block
ss_blocksize:					equ 24					; logical size of each block/item in the special stage

; Special Stage Block IDs (Used in _incObj/09 Sonic in Special Stage.asm -- Obj09_ChkItems:)
	phase $01

; Standard Wall Blocks
SSBlock_BlueWall:				ds.b 9	; $01-09
SSBlock_YellowWall:				ds.b 9	; $0A-12
SSBlock_PinkWall:				ds.b 9	; $13-1B
SSBlock_GreenWall:				ds.b 9	; $1C-24

; Solid Non-Wall Blocks
SSBlock_Bumper:					ds.b 1	; $25
SSBlock_W:						ds.b 1	; $26 (Unused)
SSBlock_GOAL:					ds.b 1	; $27
SSBlock_1Up:					ds.b 1	; $28
SSBlock_UP:						ds.b 1	; $29
SSBlock_DOWN:					ds.b 1	; $2A
SSBlock_R:						ds.b 1	; $2B
SSBlock_GhostSolid:				ds.b 1	; $2C
SSBlock_Glass1:					ds.b 1	; $2D
SSBlock_Glass2:					ds.b 1	; $2E
SSBlock_Glass3:					ds.b 1	; $2F
SSBlock_Glass4:					ds.b 1	; $30
SSBlock_R2:						ds.b 1	; $31 (not used in initial layouts; Only used in real-time for animation)
SSBlock_BumperHit1:				ds.b 1	; $32 (not used in initial layouts; Only used in real-time for animation)
SSBlock_BumperHit2:				ds.b 1	; $33 (not used in initial layouts; Only used in real-time for animation)
SSBlock_ZoneBlocks:				ds.b 6	; $34-39 (Unused)

; Non-Solid Blocks (Tokens)
SSBlock_Ring:					ds.b 1	; $3A
SSBlock_Emld1:					ds.b 1	; $3B
SSBlock_Emld2:					ds.b 1	; $3C
SSBlock_Emld3:					ds.b 1	; $3D
SSBlock_Emld4:					ds.b 1	; $3E
SSBlock_Emld5:					ds.b 1	; $3F
SSBlock_Emld6:					ds.b 1	; $40

	if SevenEmeralds
SSBlock_Emld7:					ds.b 1	; $41
SSBlock_EmldLast:				equ SSBlock_Emld7
	else
SSBlock_EmldLast:				equ SSBlock_Emld6	
	endif

SSBlock_Ghost:					ds.b 1
SSBlock_RingSparkle1:			ds.b 1		; not used in initial layouts (Only used in real-time for animation)
SSBlock_RingSparkle2:			ds.b 1		; not used in initial layouts (Only used in real-time for animation)
SSBlock_RingSparkle3:			ds.b 1		; not used in initial layouts (Only used in real-time for animation)
SSBlock_RingSparkle4:			ds.b 1		; not used in initial layouts (Only used in real-time for animation)
SSBlock_ItemSparkle1:			ds.b 1		; not used in initial layouts (Only used in real-time for animation)
SSBlock_ItemSparkle2:			ds.b 1		; not used in initial layouts (Only used in real-time for animation)
SSBlock_ItemSparkle3:			ds.b 1		; not used in initial layouts (Only used in real-time for animation)
SSBlock_ItemSparkle4:			ds.b 1		; not used in initial layouts (Only used in real-time for animation)
SSBlock_GhostSwitch:			ds.b 1		; used in initial layouts, not placeable in Debug Mode
SSBlock_GlassAni1:				ds.b 1		; not used in initial layouts (Only used in real-time for animation)
SSBlock_GlassAni2:				ds.b 1		; not used in initial layouts (Only used in real-time for animation)
SSBlock_GlassAni3:				ds.b 1		; not used in initial layouts (Only used in real-time for animation)
SSBlock_GlassAni4:				ds.b 1		; not used in initial layouts (Only used in real-time for animation)
	dephase

; obColType constants (See _incObj/sub ReactToItem.asm)
colNone:						equ $00
colEnemy:						equ $01
colRing:						equ $02
colHarmful:						equ $03
colRoutine:						equ $04
colBumper:						equ $05
colCaterkiller:					equ $06
colYadrin:						equ $07
colMonitor:						equ $08

; collision sizes (HeightxWidth)
colSz_Boss:						equ $1818	; Bosses (24x24)

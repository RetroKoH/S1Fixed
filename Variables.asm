; sign-extends a 32-bit integer to 64-bit
; all RAM addresses are run through this function to allow them to work in both 16-bit and 32-bit addressing modes
ramaddr function x,(-(x&$80000000)<<1)|x

; RetroKoH/Shobiz S3K Rings Manager
Max_Rings = 511 ; default. maximum number possible is 759
    if Max_Rings > 759
    fatal "Maximum number of rings possible is 759"
    endif

Rings_Space = (Max_Rings+1)*2
RingConsumeSlots = $3F
; S3K Rings Manager End

; Variables (v) and Flags (f)

	phase ramaddr ( $FFFF0000 )
v_ram_start:

v_128x128:				ds.l	1				; address location of 128x128 chunk mappings (ChunksInROM)
v_16x16:				ds.l	1				; address location of 16x16 block mappings (BlocksInROM)
					ds.l	$1FFE	; unused ($8000 - 8) bytes

; DeltaW S3K Layout Manager ($1000 bytes)
v_lvllayout:			ds.b	8				; level layout header (FG/BG widths and heights)
v_lvllayout_main:		ds.b	$FF8			; level layout row pointers and rows
v_lvllayout_end:
v_lvllayout_fg:			equ	v_lvllayout_main	; start address of foreground's row pointers
v_lvllayout_bg:			equ	v_lvllayout_main+2	; start address of background's row pointers
	if v_lvllayout&$FFFF<>$8000
		fatal "v_lvllayout must be at $FFFF8000."
	endif

v_collision1:			ds.b	$300
v_collision2:			ds.b	$300

; RetroKoH/Shobiz S3K Rings Manager RAM Variables
v_ringspace:
v_ringpos:				ds.b	Rings_Space		; $9600 (Ring_status_table) one word per ring = $400 bytes
v_ringpos_end:
v_ringstart_addr_ROM:	ds.l	1				; $9A00 (Ring_start_addr_ROM) address in the ring layout of the first ring whose X position is >= camera X position - 8
v_ringend_addr_ROM:		ds.l	1				; $9A04 (Ring_end_addr_ROM) address in the ring layout of the first ring whose X position is >= camera X position + 328
v_ringstart_addr_RAM:	ds.w	1				; $9A08 (Ring_start_addr_RAM) address in the ring status table of the first ring whose X position is >= camera X position - 8

v_ringconsumedata:								; $9A0A (Ring_consumption_table) ; stores the addresses of all rings currently being consumed
v_ringconsumecount:		ds.w	1				; the number of rings being consumed currently
v_ringconsumelist:		ds.w	RingConsumeSlots	; the remaining part of the ring consumption table (63 / $3F slots)

v_ringsroutine:			ds.b	1				; $9A8A (Rings_manager_routine)
v_ringspace_end:								; using this to clearRAM seemingly doesn't work correctly.
; S3K Rings Manager End

					ds.b	1		; unused (Sole purpose is to put objstate on an even address)

v_objstate:				ds.w	$C0				; object state list (Moved and Expanded -- ProjectFM/MoDule S3K Objects Manager)
v_objstate_end:

v_col_response_list		ds.b	$70				; $9C0C

					ds.b	$ADA			; unused -- $9C7C

Kos_decomp_stored_registers:	ds.l	9			; allows decompression to be spread over multiple frames
Kos_decomp_stored_SR:	ds.w	1
Kos_decomp_bookmark:	ds.l	1				; the address within the Kosinski queue processor at which processing is to be resumed


v_palette_water_fading:	ds.b	$80				; duplicate underwater palette, used for transitions ($80 bytes)

v_bgscroll_buffer:		ds.b	$200			; $A800 - background scroll buffer
v_ngfx_buffer:			ds.b	$200			; Nemesis graphics decompression buffer
v_ngfx_buffer_end:
v_spritequeue:			ds.b	$400			; sprite display queue, in order of priority

Art_Buffer:				ds.b	$1000			; art decompression buffer used for PLCs (KosPMod)
Art_Buffer_End:									; end of decompression buffer
Plane_buffer:			ds.b	$480			; used by level drawing routines
					ds.b	$380			; unused

; Flamewing/MarkeyJester improved DMA Queue
v_vdp_comm_buffer:		ds.b	$FC				; buffer for DMA Queue replacing the old art buffer.
v_vdp_comm_buffer_slot:	ds.b	$04				; stores the address of the next open slot for a queued VDP command

						ds.b	$200			; unused (from $20 to $200)

v_tracksonic:			ds.b	$100			; position tracking data for Sonic (CB00)

v_hscrolltablebuffer:	ds.b	$380			; scrolling table data
v_hscrolltablebuffer_end:
						ds.b	$80				; would be unused, but data from v_hscrolltablebuffer can spill into here
v_hscrolltablebuffer_end_padded:

v_objspace:				ds.b	object_size*$80	; object variable space ($40 bytes per object)

; Title screen objects
v_sonicteam		= v_objspace+object_size*2	; object variable space for the "SONIC TEAM PRESENTS" text ($40 bytes)
v_titlesonic	= v_objspace+object_size*1	; object variable space for Sonic in the title screen ($40 bytes)
v_pressstart	= v_objspace+object_size*2	; object variable space for the "PRESS START BUTTON" text ($40 bytes)
v_titletm		= v_objspace+object_size*3	; object variable space for the trademark symbol ($40 bytes)
v_ttlsonichide	= v_objspace+object_size*4	; object variable space for hiding part of Sonic ($40 bytes)

; Level objects
v_player		= v_objspace+object_size*0	; ($D000) object variable space for Sonic ($40 bytes)
v_playerdust	= v_objspace+object_size*1	; ($D040) object variable space for effect dust (Replaced the HUD) ($40 bytes)

v_titlecard		= v_objspace+object_size*2	; ($D080) object variable space for the title card ($100 bytes)
v_ttlcardname	= v_titlecard+object_size*0		; ($D080) object variable space for the title card zone name text ($40 bytes)
v_ttlcardzone	= v_titlecard+object_size*1		; ($D0C0) object variable space for the title card "ZONE" text ($40 bytes)
v_ttlcardact	= v_titlecard+object_size*2		; ($D100) object variable space for the title card act text ($40 bytes)
v_ttlcardoval	= v_titlecard+object_size*3		; ($D140) object variable space for the title card oval ($40 bytes)

v_gameovertext1	= v_objspace+object_size*2	; ($D080) object variable space for the "GAME"/"TIME" in "GAME OVER"/"TIME OVER" text ($40 bytes)
v_gameovertext2	= v_objspace+object_size*3	; ($D0C0) object variable space for the "OVER" in "GAME OVER"/"TIME OVER" text ($40 bytes)

v_shieldobj		= v_objspace+object_size*6	; ($D180) object variable space for the shield ($40 bytes)

; Use subsprites and free up some v_stars slots
v_starsobj		= v_objspace+object_size*7	; ($D1C0) object variable space for the invincibility stars ($40 bytes)
; ($D200), ($D240), ($D280) $C0 bytes free

v_splash		= v_objspace+object_size*11	; ($D2C0) object variable space for the water splash ($40 bytes)
v_sonicbubbles	= v_objspace+object_size*12	; ($D300) object variable space for the bubbles that come out of Sonic's mouth/drown countdown ($40 bytes)
v_sparksobj		= v_objspace+object_size*13	; ($D340) object variable space for lightning shield sparks ($100 bytes)
;				= v_objspace+object_size*14
;				= v_objspace+object_size*15
;				= v_objspace+object_size*16
v_trails		= v_objspace+object_size*17	; ($D440) object variable space for after-images ($C0 bytes)
v_followobject	= v_objspace+object_size*18
v_trails2		= v_objspace+object_size*19
v_sstarsobj		= v_objspace+object_size*20 ; object variable space for super stars
v_gogglesobj	= v_objspace+object_size*21 ; object variable space for goggles

v_endcard		= v_objspace+object_size*22	; ($D5C0) object variable space for the level results card ($1C0 bytes)
v_endcardsonic	= v_endcard+object_size*0	; ($D5C0) object variable space for the level results card "SONIC HAS" text ($40 bytes)
v_endcardpassed	= v_endcard+object_size*1	; ($D600) object variable space for the level results card "PASSED" text ($40 bytes)
v_endcardact	= v_endcard+object_size*2	; ($D640) object variable space for the level results card act text ($40 bytes)
v_endcardscore	= v_endcard+object_size*3	; ($D680) object variable space for the level results card score tally ($40 bytes)
v_endcardtime	= v_endcard+object_size*4	; ($D6C0) object variable space for the level results card time bonus tally ($40 bytes)
v_endcardring	= v_endcard+object_size*5	; ($D700) object variable space for the level results card ring bonus tally ($40 bytes)
v_endcardoval	= v_endcard+object_size*6	; ($D740) object variable space for the level results card oval ($40 bytes)
; A final slot is reserved in case we use both Cool and Perfect Bonuses.

v_watersurface1	= v_objspace+object_size*30	; ($D780) object variable space for the water surface #1 ($40 bytes)
v_watersurface2	= v_objspace+object_size*31	; ($D7C0) object variable space for the water surface #1 ($40 bytes)

v_lvlobjspace	= v_objspace+object_size*32	; level object variable space ($60 objects, $1800 bytes)
v_lvlobjend		= v_lvlobjspace+object_size*96 ; ($F000) end of obj RAM
v_objspace_end	= v_lvlobjend

v_rsvobjcount	= (v_lvlobjspace-v_objspace)/object_size-1
v_lvlobjcount	= (v_lvlobjend-v_lvlobjspace)/object_size-1	; $5F
v_allobjcount	= (v_objspace_end-v_objspace)/object_size-1

; Special Stage objects
v_ssrescard		= v_objspace+object_size*23	; object variable space for the Special Stage results card ($140 bytes)
v_ssrestext		= v_ssrescard+object_size*0	; object variable space for the Special Stage results card text ($40 bytes)
v_ssresscore	= v_ssrescard+object_size*1	; object variable space for the Special Stage results card score tally ($40 bytes)
v_ssresring		= v_ssrescard+object_size*2	; object variable space for the Special Stage results card ring bonus tally ($40 bytes)
v_ssresoval		= v_ssrescard+object_size*3	; object variable space for the Special Stage results card oval ($40 bytes)
	if PerfectBonusEnabled
v_ssresperfect	= v_ssrescard+object_size*4	; object variable space for the Special Stage results card PERFECT bonus tally ($40 bytes)
v_ssrescontinue	= v_ssrescard+object_size*5	; object variable space for the Special Stage results card continue icon ($40 bytes)
	else
v_ssrescontinue	= v_ssrescard+object_size*4	; object variable space for the Special Stage results card continue icon ($40 bytes)
	endif
v_ssresemeralds	= v_objspace+object_size*32	; object variable space for the emeralds in the Special Stage results ($180 bytes)

; Continue screen objects
v_continuetext	= v_objspace+object_size*1	; object variable space for the continue screen text ($40 bytes)
v_continuelight	= v_objspace+object_size*2	; object variable space for the continue screen light spot ($40 bytes)
v_continueicon	= v_objspace+object_size*3	; object variable space for the continue screen icon ($40 bytes)

; Ending objects
v_endemeralds		= v_objspace+object_size*16	; object variable space for the emeralds in the ending ($180 bytes)
v_endemeralds_end	= v_objspace+object_size*32
v_endlogo			= v_objspace+object_size*16	; object variable space for the logo in the ending ($40 bytes)

; Credits objects
v_credits		= v_objspace+object_size*2	; object variable space for the credits text ($40 bytes)
v_endeggman		= v_objspace+object_size*2	; object variable space for Eggman after the credits ($40 bytes)
v_tryagain		= v_objspace+object_size*3	; object variable space for the "TRY AGAIN" text ($40 bytes)
v_eggmanchaos	= v_objspace+object_size*32	; object variable space for the emeralds juggled by Eggman ($180 bytes)

v_snddriver_ram:	ds.b	$5C0		; sound driver state
				ds.b	$40		; unused

SegaCD_Mode	= v_snddriver_ram+$580

v_gamemode:			ds.b	1		; game mode (00=Sega; 04=Title; 08=Demo; 0C=Level; 10=SS; 14=Cont; 18=End; 1C=Credit; +8C=PreLevel)
v_lastbgmplayed:	ds.b	1		; last bgm played (Used by RestartMusic)

; ----- Joypad RAM ----------------------------------------------------------
v_jpadheld_dup:			ds.b	1	; joypad input - held, duplicate (can be overridden by demos)
v_jpadpressed_dup:		ds.b	1	; joypad input - pressed, duplicate (can be overridden by demos)

v_jpadheld_actual:		ds.b	1	; joypad input - held, actual
v_jpadpressed_actual:	ds.b	1	; joypad input - pressed, actual
v_jpadheld_6btn:		ds.b	1	; joypad input - P1 held (6-button controller extra inputs)
v_jpadpressed_6btn:		ds.b	1	; joypad input - P1 pressed (6-button controller extra inputs)

v_jpadheld_p2:			ds.b	1	; joypad input - held, actual
v_jpadpressed_p2:		ds.b	1	; joypad input - pressed, actual
v_jpadheld_p2_6btn:		ds.b	1	; joypad input - held, actual (Hivebrain 6-button support)
v_jpadpressed_p2_6btn:	ds.b	1	; joypad input - pressed, actual (Hivebrain 6-button support)
; ---------------------------------------------------------------------------

	if S3KUnderwaterPalette
v_watertranstable:	ds.l	1		; address of the water transition table
	else
				ds.l	1		; unused
	endif

v_levelheader_id:	ds.w	1		; ID of the current act's header (2 bytes; LevelHeaders)
v_vdp_buffer1:		ds.w	1		; VDP register $81 buffer - contains $8134 which is sent to vdp_control_port
v_sram_errorcode:	ds.l	1		; SRAM error code
v_countdown:		ds.w	1		; decrements every time VBlank runs, used as a general purpose frame timer (often for demo timer)
v_scrposy_vdp:		ds.w	1		; foreground y position, sent to VSRAM during VBlank
v_bgscrposy_vdp:	ds.w	1		; background y position, sent to VSRAM during VBlank
				
				ds.b	6		; unused

v_hbla_hreg:		ds.w	1		; VDP H.interrupt register buffer (8Axx)
v_hbla_line = v_hbla_hreg+1			; screen line where water starts and palette is changed by HBlank
v_pfade_start:		ds.b	1		; palette fading - start position in bytes
v_pfade_size:		ds.b	1		; palette fading - number of colours

; -------------------------------------------------------------------------------------
; VBlank-related variables; cleared by GM_Level, GM_Ending
; -------------------------------------------------------------------------------------
v_vbla_variables:
				ds.b	2		; unused
v_vbla_routine:		ds.b	1		; VBlank - routine counter
				ds.b	1		; unused
v_spritecount:		ds.b	1		; number of sprites on-screen
				ds.b	5		; unused
v_pcyc_num:			ds.w	1		; palette cycling - current reference number
v_pcyc_time:		ds.w	1		; palette cycling - time until the next change
v_random:			ds.l	1		; pseudo random number buffer
f_pause:			ds.b	1		; flag set to pause the game
				ds.b	1		; unused

v_palette_frame:	ds.w	1
v_palette_timer:	ds.b	1
f_super_palette:	ds.b	1

v_vdp_dma_buffer:	ds.w	1	; VDP DMA command buffer
				ds.b	2		; unused
f_hbla_pal:			ds.w	1		; flag set to change palette during HBlank (0000 = no; 0001 = change)
v_waterpos_actual:	ds.w	1		; water height, actual
v_waterpos_base:	ds.w	1		; water height, ignoring sway
v_waterpos_target:	ds.w	1		; water height, next target
f_water:			ds.b	1		; flag set for water
v_water_routine:	ds.b	1		; water event - routine counter
f_water_pal_full:	ds.b	1		; water palette state when water is above/below the screen (00 = partly/all dry; 01 = all underwater)
f_hblank_run_snd:	ds.b	1		; flag set when sound driver should be run from HBlank
v_pal_buffer:		ds.b	$30		; palette data buffer (used for palette cycling)
v_vbla_variables_end:
; =====================================================================================

; PLC buffer space (124 bytes total)
plc_slot_size:		equ	4+2			; size of a single PLC slot: 6 bytes = 4 bytes (data address) + 2 bytes (VRAM target address)
v_plc_buffer:		ds.b	plc_slot_size*19	; KosPMod PLCs buffer (maximum 19 PLCs)
v_plc_buffer_only_end:

v_plc_bufferptr:	ds.w	1		; pointer to decompression buffer location
v_plc_vramaddr:		ds.w	1		; VRAM destination address
v_plc_artptr:		ds.l	1		; pointer within compressed art (for multi-module art)
v_plc_modules:		ds.b	1		; number of remaining modules (for multi-module art)
v_plc_busyflag:		ds.b	1		; flag set while PLC is being executed

Kos_decomp_queue_count:	ds.w	1	; the number of pieces of data on the queue. Sign bit set indicates a decompression is in progress
Kos_decomp_destination:	ds.w	1	; the decompression location for the first entry in the queue

v_plc_buffer_end:
; =====================================================================================

; -------------------------------------------------------------------------------------
; Level-related variables; cleared by GM_Level, GM_Special, GM_Ending
; -------------------------------------------------------------------------------------
v_levelvariables:
v_screenposx:		ds.l	1		; screen position x
v_screenposy:		ds.l	1		; screen position y
v_bgscreenposx:		ds.l	1		; background screen position x
v_bgscreenposy:		ds.l	1		; background screen position y
v_bg2screenposx:	ds.l	1		; background 2 x position (e.g. GHZ treeline)
v_bg2screenposy:	ds.l	1		; background 2 y position
v_bg3screenposx:	ds.l	1		; background 3 x position (e.g. GHZ mountains)
v_bg3screenposy:	ds.l	1		; background 3 y position
v_limitleft_target:	ds.w	1		; left level boundary (unused)
v_limitright_target:	ds.w	1	; right level boundary (unused)
v_limittop_target:	ds.w	1		; top level boundary (unused)
v_limitbtm_target:	ds.w	1		; bottom level boundary
v_limitleft:		ds.w	1		; left level boundary
v_limitright:		ds.w	1		; right level boundary
v_limittop:			ds.w	1		; top level boundary
v_limitbtm:			ds.w	1		; bottom level boundary
v_screenposx_last:	ds.w	1		; ProjectFM S3K Object Manager
v_screenposy_last:	ds.w	1		; ProjectFM S3K Object Manager

v_layout_rowmask:	ds.w	1		; level layout row mask ($3C or $7C) -- DeltaW S3K Layout Manager

			ds.b	4				; unused

v_scrshiftx:		ds.w	1		; camera x position change since last frame * $100
v_scrshifty:		ds.w	1		; camera y position change since last frame * $100
v_lookshift:		ds.w	1		; screen shift when Sonic looks up/down - $60 = default; $C8 = look up; 8 = look down
v_lava_contact_x:	ds.w	1		; block center x for knockback from hazard tiles
v_dle_routine:		ds.w	1		; dynamic level event - routine counter (2 bytes) -- Filter Optimized DLE Manager
f_nobgscroll:		ds.b	1		; flag set to disable all scrolling and LZ water features

				ds.b	4		; unused

f_victory:			ds.b	1		; flag noting whether Sonic should leap for victory at the end of a level (ProtoVictoryLeap mod).

				ds.b	$12		; unused

f_bgscrollvert:			ds.b	1		; flag for vertical background scrolling
v_giantringframe:		ds.b	1		; global frame for Giant Ring DPLCs
					ds.b	2		; unused
v_sonspeedmax:			ds.w	1		; Sonic's maximum speed
v_sonspeedacc:			ds.w	1		; Sonic's acceleration
v_sonspeeddec:			ds.w	1		; Sonic's deceleration
v_sonframenum:			ds.b	1		; frame to display for Sonic
f_sonframechg:			ds.b	1		; flag set to update Sonic's sprite frame
v_anglebuffer_right:	ds.b	1		; angle of floor on Sonic's right side
v_anglebuffer_left:		ds.b	1		; angle of floor on Sonic's left side
					ds.b	2		; unused
v_opl_routine:			ds.b	1		; ObjPosLoad - routine counter
					ds.b	1		; unused
v_opl_screen:			ds.w	1		; ObjPosLoad - screen variable
v_opl_data:				ds.b	$10		; ObjPosLoad - data buffer
v_ssangle:				ds.w	1		; Special Stage angle
v_ssrotate:				ds.w	1		; Special Stage rotation speed
v_ssangleprev:			ds.b	1		; Previous Special Stage angle -- Mercury Dynamic Special Stage Walls
					ds.b	1		; unused
f_levelstarted:			ds.b	1		; level start flag (for drawing non-objects) -- RetroKoH S/3K Rings Manager
v_hudscrollpos:			ds.b	1		; Scrolling x-position for the HUD. -- RetroKoH Scrolling HUD Display
v_btnpushtime1:			ds.w	1		; button push duration - in level
v_btnpushtime2:			ds.w	1		; button push duration - in demo
v_palchgspeed:			ds.w	1		; palette fade/transition speed (0 is fastest)
v_collindex:			ds.l	1		; ROM address for collision index of current level
v_palss_num:			ds.w	1		; palette cycling in Special Stage - reference number
v_palss_time:			ds.w	1		; palette cycling in Special Stage - time until next change
v_palss_index:			ds.w	1		; palette cycling in Special Stage - index into palette cycle 2 (unused?)
v_ssbganim:				ds.w	1		; Special Stage background animation
v_camera_pan:			ds.w	1		; Extended Camera - how far the camera/view is panned to the left or right of Sonic (2 bytes)
v_obj31ypos:			ds.w	1		; y-position of object 31 (MZ stomper)
f_gfxbigring:			ds.b	1		; flag noting whether or not ring gfx have been loaded
v_bossstatus:			ds.b	1		; status of boss and prison capsule (01 = boss defeated; 02 = prison opened)
v_trackpos:				ds.w	1		; position tracking reference number
v_trackbyte = 			v_trackpos+1	; low byte for position tracking
f_lockscreen:			ds.b	1		; flag set to lock screen during bosses
					ds.b	$C		; unused (12 bytes)
v_squashbuffer:		ds.b	1			; (ImprovedSquash) buffer Sonic's squash distance for one frame to prevent cheap deaths

Anim_Counters:
v_lani0_frame:			ds.b	1		; level graphics animation 0 - current frame
v_lani0_time:			ds.b	1		; level graphics animation 0 - time until next frame
v_lani1_frame:			ds.b	1		; level graphics animation 1 - current frame
v_lani1_time:			ds.b	1		; level graphics animation 1 - time until next frame
v_lani2_frame:			ds.b	1		; level graphics animation 2 - current frame
v_lani2_time:			ds.b	1		; level graphics animation 2 - time until next frame
v_lani3_frame:			ds.b	1		; level graphics animation 3 - current frame
v_lani3_time:			ds.b	1		; level graphics animation 3 - time until next frame
v_lani4_frame:			ds.b	1		; level graphics animation 4 - current frame
v_lani4_time:			ds.b	1		; level graphics animation 4 - time until next frame
v_lani5_frame:			ds.b	1		; level graphics animation 5 - current frame
v_lani5_time:			ds.b	1		; level graphics animation 5 - time until next frame
v_lani_updateproc:		ds.l	1		; Animated art procedure pointer (4 bytes)
v_dle_updateproc:		ds.l	1		; DLE procedure pointer (4 bytes)
v_palcyc_updateproc:	ds.l	1		; Pal cycling procedure pointer (4 bytes)
v_deform_updateproc:	ds.l	1		; Deformation procedure pointer (4 bytes)

f_conveyrev:			ds.b	1		; flag set to reverse conveyor belts in LZ/SBZ
v_conveyactive:			ds.b	6		; obj63 (LZ/SBZ platforms) flags (when a group of platforms is spawned, their respective bit is set.
f_wtunnelmode:			ds.b	1		; LZ water tunnel mode
f_wtunnelallow:			ds.b	1		; LZ water tunnels (00 = enabled; 01 = disabled)
f_slidemode:			ds.b	1		; LZ water slide mode
v_obj6B:				ds.b	1		; object 6B (SBZ stomper) variable
f_lockctrl:				ds.b	1		; flag set to lock controls during ending sequence
f_bigring:				ds.b	1		; flag set when Sonic collects the giant ring
f_obj56:				ds.b	1		; object 56 flag

v_itembonus:			ds.w	1		; item bonus from broken enemies, blocks etc.
v_timebonus:			ds.w	1		; time bonus at the end of an act
v_ringbonus:			ds.w	1		; ring bonus at the end of an act
v_coolbonus:			ds.w	1		; cool bonus at the end of an act (Only used if Cool Bonus toggle is enabled)
v_perfectbonus:			ds.w	1		; perfect bonus at the end of an act (Only used if Perfect Bonus toggle is enabled)
f_endactbonus:			ds.b	1		; time/ring bonus update flag at the end of an act
v_sonicend:				ds.b	1		; routine counter for Sonic in the ending sequence
v_lz_deform:			ds.w	1		; LZ deformation offset, in units of $80
f_switch:				ds.b	$10		; flags set when Sonic stands on a switch
					ds.b	8		; unused
v_levelvariables_end:
; =====================================================================================

v_spritetablebuffer:	ds.b	$280	; sprite table
v_spritetablebuffer_end:

; main underwater palette
v_palette_water:
v_palette_water_line_1:	ds.b $20
v_palette_water_line_2:	ds.b $20
v_palette_water_line_3:	ds.b $20
v_palette_water_line_4:	ds.b $20
v_palette_water_end:

; main palette
v_palette:
v_palette_line_1:		ds.b $20
v_palette_line_2:		ds.b $20
v_palette_line_3:		ds.b $20
v_palette_line_4:		ds.b $20
v_palette_end:

; Palette buffer used for fade-in transitions
v_palette_fading:
v_palette_fading_line_1:ds.b $20
v_palette_fading_line_2:ds.b $20
v_palette_fading_line_3:ds.b $20
v_palette_fading_line_4:ds.b $20
v_palette_fading_end:

			ds.b	$140		; stack
v_systemstack:
v_crossresetram:				; RAM beyond this point is only cleared on a cold-boot
				ds.b	2		; unused
v_hitscount:		ds.b	1		; number of cool bonus hits (Decrements with each hit of damage). (Only used if Cool Bonus toggle is enabled)
f_restart:			ds.b	1		; restart level flag (now 1 byte)
v_framecount:		ds.w	1		; frame counter (adds 1 every frame)
v_framebyte = v_framecount+1		; low byte for frame counter

v_supersonic_frame:	ds.b	1		; frame counter for decrementing rings while Super

v_debugitem:		ds.b	1		; debug item currently selected (NOT the object number of the item)
v_debuguse:			ds.w	1		; debug mode use & routine counter (when Sonic is a ring/item)
v_debugxspeed:		ds.b	1		; debug mode - horizontal speed
v_debugyspeed:		ds.b	1		; debug mode - vertical speed
v_vbla_count:		ds.l	1		; vertical interrupt counter (adds 1 every VBlank)
v_vbla_word = v_vbla_count+2 		; low word for vertical interrupt counter (2 bytes)
v_vbla_byte = v_vbla_word+1			; low byte for vertical interrupt counter
v_zone:				ds.b	1		; current zone number
v_act:				ds.b	1		; current act number
v_visualzone:		ds.b	1		; current zone shown on title cards
v_visualact:		ds.b	1		; current act shown on title cards
v_lives:			ds.b	1		; number of lives
v_air:				ds.b	1		; air remaining while underwater
v_lastspecial:		ds.b	1		; last special stage number
				ds.b	1		; unused
v_continues:		ds.b	1		; number of continues
v_carddelay:		ds.b	1		; timer to delay during card art loading (solves certain bugs, namely in LZ)
f_timeover:			ds.b	1		; time over flag
v_lifecount:		ds.b	1		; lives counter value (for actual number, see "v_lives")
f_lifecount:		ds.b	1		; lives counter update flag
f_ringcount:		ds.b	1		; ring counter update flag
f_timecount:		ds.b	1		; time counter update flag
f_scorecount:		ds.b	1		; score counter update flag
v_rings:			ds.w	1		; rings
v_ringbyte = v_rings+1				; low byte for rings
v_time:				ds.l	1		; time (First byte is unused)
v_timemin = v_time+1				; time - minutes
v_timesec = v_time+2				; time - seconds
v_timecent = v_time+3				; time - centiseconds
v_score:			ds.l	1		; score

	if QuickRestart
v_layoutloaded:		ds.w	1		; loaded zone/act index + 1 (0 means empty)
v_colloaded:		ds.w	1		; loaded ColPointers offset + 1 (0 means empty)
f_layoutchanged:	ds.b	1		; flag noting that the loaded act layout has been modified
v_currentzonebgm:	ds.b	1		; current bgm (used for BGM check to ensure we don't need to restart music)
f_deathflag:		ds.b	1		; flag noting level restart from death, allowing quick restarts
	else
				ds.b	7		; unused
	endif

v_centstep:			ds.b	1		; value used to increment centiseconds
v_lastlamp:			ds.b	2		; number of the last lamppost you hit
v_lamp_xpos:		ds.w	1		; x-axis for Sonic to respawn at lamppost
v_lamp_ypos:		ds.w	1		; y-axis for Sonic to respawn at lamppost
v_lamp_rings:		ds.w	1		; rings stored at lamppost
v_lamp_time:		ds.l	1		; time stored at lamppost
v_lamp_dle:			ds.w	1		; dynamic level event routine counter at lamppost (2 bytes -- Filter DLE Optimization)
v_lamp_limitbtm:	ds.w	1		; level bottom boundary at lamppost
v_lamp_scrx:		ds.w	1		; x-axis screen at lamppost
v_lamp_scry:		ds.w	1		; y-axis screen at lamppost
v_lamp_bgscrx:		ds.w	1		; x-axis BG screen at lamppost
v_lamp_bgscry:		ds.w	1		; y-axis BG screen at lamppost
v_lamp_bg2scrx:		ds.w	1		; x-axis BG2 screen at lamppost
v_lamp_bg2scry:		ds.w	1		; y-axis BG2 screen at lamppost
v_lamp_bg3scrx:		ds.w	1		; x-axis BG3 screen at lamppost
v_lamp_bg3scry:		ds.w	1		; y-axis BG3 screen at lamppost
v_lamp_wtrpos:		ds.w	1		; water position at lamppost
v_lamp_wtrrout:		ds.b	1		; water routine at lamppost
v_lamp_wtrstat:		ds.b	1		; water state at lamppost
v_lamp_lives:		ds.b	1		; lives counter at lamppost
				ds.b	1		; unused (Placed here to set v_emeralds at an even address
v_emeralds:			ds.b	1		; number of chaos emeralds
v_emldlist:			ds.b	1		; emerald bitfield
v_perfectringsleft:	ds.w	1
v_perfectringsflag:	ds.w	1
v_oscillate:		ds.w	1		; oscillation bitfield
v_timingandscreenvariables:
v_timingvariables:	ds.b	$40		; values which oscillate - for swinging platforms, et al

				ds.b	$1A		; unused

	if SpinDashEnabled==1
v_spindashsfx1:		ds.b	1
v_spindashsfx2:		ds.b	1
v_spindashsfx3:		ds.b	1
	else
				ds.b	3		; unused
	endif

	if CameraDashLag
v_cameralag:		ds.b	1		; camera lag after launching Spin Dash, Drop Dash, Flame Dash, or Drop Dash (1 byte)
	else
				ds.b	1		; unused
	endif
v_scrolldelay:		ds.b	1		; scroll delay timer (1 byte)

	if S3KUnderwaterPalette
v_hbla_line_copy:	ds.b	1		; copy of v_hbla_line to fix a flashing bug
	else
				ds.b	1		; unused
	endif

v_ani0_time:		ds.b	1		; synchronised sprite animation 0 - time until next frame (used for synchronised animations)
v_ani0_frame:		ds.b	1		; synchronised sprite animation 0 - current frame
v_ani1_time:		ds.b	1		; synchronised sprite animation 1 - time until next frame
v_ani1_frame:		ds.b	1		; synchronised sprite animation 1 - current frame
v_ani2_time:		ds.b	1		; synchronised sprite animation 2 - time until next frame
v_ani2_frame:		ds.b	1		; synchronised sprite animation 2 - current frame
v_ani3_time:		ds.b	1		; synchronised sprite animation 3 - time until next frame
v_ani3_frame:		ds.b	1		; synchronised sprite animation 3 - current frame
v_ani3_buf:			ds.w	1		; synchronised sprite animation 3 - info buffer

v_DPLCframe1_buf:	ds.b	1		; frame buffer for regular rings
v_DPLCframe2_buf:	ds.b	1		; frame buffer for lost rings

			ds.b	$26		; unused

v_limittopdb:		ds.w	1		; level upper boundary, buffered for debug mode
v_limitbtmdb:		ds.w	1		; level bottom boundary, buffered for debug mode
			ds.b	$C		; unused
v_timingvariables_end:

			ds.b	$10		; unused

v_screenposx_rounded:	ds.w	1			; rounded down to the nearest block boundary ($10th pixel)
v_screenposy_rounded:	ds.w	1			; rounded down to the nearest block boundary ($10th pixel)
v_bgscreenposx_rounded:	ds.w	1			; rounded down to the nearest block boundary ($10th pixel)
v_bgscreenposy_rounded:	ds.w	1			; rounded down to the nearest block boundary ($10th pixel)
f_planedoubleupdate:	ds.w	1			; set when two blocks are to be updated instead of one (i.e. the camera's scrolled by more than $10 pixels)
v_screenposy_mask:		ds.w	1			; level drawing y mask ($7F0 or $FF0)
HScroll_table:			ds.b	$10			; array of background scroll positions for the level. WARNING: some references are before this label

			ds.b	$54		; unused

v_timingandscreenvariables_end:

v_levseldelay:		ds.w	1		; level select - time until change when up/down is held
v_levselitem:		ds.w	1		; level select - item selected
v_levselsound:		ds.w	1		; level select - sound selected

; S2 Level Select variables
v_menuanimtimer:	ds.b	1		; could I reuse the above variables for this?
v_menuanimcounter:	ds.b	1		; and this?
v_levselzone:		ds.w	1		; and this? Selected zone and act in level select (2 bytes)
v_ringlife:			ds.w	1		; rings required for an extra life
			ds.b	$34		; unused
			;$FF00 should not be used
v_scorelife:		ds.l	1		; points required for an extra life
v_top_solid_bit:	ds.b	1
v_lrb_solid_bit:	ds.b	1
			ds.b	$1A		; unused
f_levselcheat:		ds.b	1		; level select cheat flag
f_slomocheat:		ds.b	1		; slow motion & frame advance cheat flag
f_debugcheat:		ds.b	1		; debug mode cheat flag
f_creditscheat:		ds.b	1		; hidden credits & press start cheat flag
v_title_dcount:		ds.w	1		; number of times the d-pad is pressed on title screen
v_title_ccount:		ds.w	1		; number of times C is pressed on title screen
f_levsel_active:	ds.b	1	
			ds.b	7		; unused
f_demo:				ds.w	1		; demo mode flag (0 = no; 1 = yes; $8001 = ending)
v_demonum:			ds.w	1		; demo level number (not the same as the level number)
v_creditsnum:		ds.w	1		; credits index number
			ds.b	2		; unused
v_megadrive:		ds.b	1		; Megadrive machine type
			ds.b	1		; unused
f_debugmode:		ds.w	1		; debug mode flag
v_init:				ds.l	1		; 'init' text string
v_ram_end:
    if * > 0	; Don't declare more space than the RAM can contain!
	fatal "The RAM variable declarations are too large by $\{*} bytes."
    endif
	dephase

; Special stage
	phase	$FF0000
v_sslayout_base:	ds.b	(ss_layout_rowlength*ss_layout_padding)+ss_layout_padding ; SS layout start, with top and left padding ($20 cells each)
v_sslayout_actual:	ds.b	ss_layout_rowlength*ss_layout_rows ; actual SS layout, after padding
v_sslayout_end:							; end of SS layout buffer
			ds.b	$FE0				; unused in SS
v_ss_spritesettings:	ds.b	8*$4F				; sprite mappings/VRAM settings loaded from SS_MapIndex (total $278 bytes)
v_sslayout_decompress:	equ	v_ss_spritesettings		; temporary buffer when decompressing the Enigma-compressed SS layout ($1000 bytes)
			ds.b	$188				; unused in SS
v_ss_animations:	ds.b	8*$20				; animation update queue (8 bytes per entry, $20 entries total)
v_ss_animations_end:						; end of animation update queue
	org	$FFFF8000					; (need 32-bit addressing starting at FFFF8000)
			ds.b	$2A00				; unused in SS
v_ss_scroll_bubbles:	ds.b	$28				; buffer to store scroll positions for SS background bubbles
			ds.b	$D8				; unused in SS
v_ss_scroll_clouds:	ds.b	$1C				; buffer to store scroll positions for SS background clouds
	dephase

; Error handler
	phase v_objstate
v_regbuffer:	ds.b	$40	; stores registers d0-a7 during an error event
v_spbuffer:	ds.l	1	; stores most recent sp address
v_errortype:	ds.b	1	; error type
	dephase

	!org 0

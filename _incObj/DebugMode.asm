; ---------------------------------------------------------------------------
; When debug mode is currently in use
; ---------------------------------------------------------------------------

DebugMode:
	; LavaGaming Object Routine Optimization
		tst.b	(v_debuguse).w
		bne.w	Debug_Action
	; Object Routine Optimization End
; ---------------------------------------------------------------------------

Debug_Main:	; Routine 0
		addq.b	#2,(v_debuguse).w
		clr.b	(v_sonicbubbles+objoff_2C).w
		jsr		(ResumeMusic).l							; cancel countdown music

		move.w	(v_limittop).w,d0						; store top boundary
		move.w	d0,(v_limittopdb).w						; buffer top boundary
		move.w	(v_limitbtm_target).w,(v_limitbtmdb).w	; buffer bottom y-boundary
		cmpi.w	#LevelYWrapTop,d0
		beq.s	.wrapPlayer
		clr.w	(v_limittop).w
		move.w	#$720,(v_limitbtm_target).w
		andi.w	#LevelYWrapMask,(v_screenposy).w
		andi.w	#$3FF,(v_bgscreenposy).w

	.wrapPlayer:
		andi.w	#LevelYWrapMask,(v_player+obY).w

		move.b	#2,obRoutine(a0)			; get Sonic OUT of death routine to stop freezing effect (if active)
		clr.b	obFrame(a0)
		move.b	#aniID_Walk,obAnim(a0)

	; Mercury Debug Improvements
		clr.l	obVelX(a0)					; clear x/y speeds
		clr.w	obInertia(a0)

	if SpinDashEnabled	
		clr.b	obSpinDashFlag(a0)			; clear spindash flag
	endif

		btst	#staOnObj,obStatus(a0)		; is Sonic standing on an object?
		beq.s	.setpos						; if not, branch
		bclr	#staOnObj,obStatus(a0)		; clear Sonic's standing flag
	; RetroKoH obPlatform SST mod
		movea.w	obPlatformAddr(a0),a2		; a2 = object being stood upon 
		clr.w	obPlatformAddr(a0)			; clear address
	; obPlatform SST mod end
		bclr	#staSonicOnObj,obStatus(a2)	; clear object's standing flag -- Removed obSolid

	.setpos:
	; Debug Improvements end
		moveq	#0,d0
		move.b	(v_zone).w,d0
		lea		(DebugList).l,a2
		add.w	d0,d0
		adda.w	(a2,d0.w),a2
		move.w	(a2)+,d6
		cmp.b	(v_debugitem).w,d6			; have you gone past the last item?
		bhi.s	.noreset					; if not, branch
		clr.b	(v_debugitem).w				; back to start of list

	.noreset:
		bsr.w	Debug_ShowItem				; get mappings, VRAM & frame id from debug list
		move.b	#12,(v_debugxspeed).w
		move.b	#1,(v_debugyspeed).w
; ---------------------------------------------------------------------------

Debug_Action:	; Routine 2
		moveq	#0,d0
		move.b	(v_zone).w,d0
		lea		(DebugList).l,a2
		add.w	d0,d0
		adda.w	(a2,d0.w),a2				; get address of debug list
		move.w	(a2)+,d6					; get number of items in list
		bsr.s	Debug_Control
		jmp		(DisplaySprite).l
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine for controls while debug is in use
;
; input:
;	d6.w = number of items in debug list
;	a2 = address of first item in debug list
;
;	uses d0.l, d1.l, d2.l, d3.l, d4.l
; ---------------------------------------------------------------------------

Debug_Control:
		moveq	#0,d4
		move.w	#1,d1
		move.b	(v_jpadpressed_actual).w,d4
		andi.w	#btnDir,d4					; is up/down/left/right	pressed?
		bne.s	.dirpressed					; if yes, branch

		move.b	(v_jpadheld_actual).w,d0
		andi.w	#btnDir,d0					; is up/down/left/right	held?
		bne.s	.dirheld					; if yes, branch

		move.b	#12,(v_debugxspeed).w		; set move delay (misnomered)
		move.b	#15,(v_debugyspeed).w		; set move speed (misnomered)
		bra.w	Debug_ChgItem
; ===========================================================================

	.dirheld:
		subq.b	#1,(v_debugxspeed).w		; decrement timer
		bne.s	.chk_up						; if not 0, branch
		move.b	#1,(v_debugxspeed).w		; set delay timer to 1 frame
		addq.b	#1,(v_debugyspeed).w		; increment speed
		bne.s	.dirpressed					; if not 0, branch
		move.b	#-1,(v_debugyspeed).w

	.dirpressed:
		move.b	(v_jpadheld_actual).w,d4

	.chk_up:
		moveq	#0,d1
		move.b	(v_debugyspeed).w,d1
		addq.w	#1,d1
		swap	d1
		asr.l	#4,d1						; d1 = speed * $1000
		move.l	obY(a0),d2
		move.l	obX(a0),d3

	; Proper y-wrap handling in Debug mode
		move.w	(v_limittop).w,d0
		btst	#bitUp,d4					; is up	being held?
		beq.s	.chk_down					; if not, branch
		sub.l	d1,d2						; move Sonic up
		bpl.s	.chk_down
		cmpi.w	#LevelYWrapTop,d0			; is level vertically wrapped?
		beq.s	.chk_down					; if yes, don't clamp
		moveq	#0,d2						; keep Sonic within top boundary

	.chk_down:
		btst	#bitDn,d4					; is down being	pressed?
		beq.s	.check_y					; if not, branch
		add.l	d1,d2						; move Sonic down

	.check_y:
		cmpi.w	#LevelYWrapTop,d0			; is level vertically wrapped?
		beq.s	.wrap_y						; if yes, don't clamp
		btst	#bitDn,d4
		beq.s	.chk_left
		cmpi.l	#$7FF0000,d2				; is Sonic above $7FF? (bottom boundary)
		blo.s	.chk_left					; if yes, branch
		move.l	#$7FF0000,d2				; keep Sonic within bottom boundary
		bra.s	.chk_left

	.wrap_y:
		andi.l	#(LevelYWrapSize<<16)-1,d2
	; Proper y-wrap handling end

	.chk_left:
		btst	#bitL,d4					; is left being held?
		beq.s	.chk_right					; if not, branch
		sub.l	d1,d3						; move Sonic left
		bcc.s	.chk_right
		moveq	#0,d3						; keep Sonic within left boundary

	.chk_right:
		btst	#bitR,d4					; is right being held?
		beq.s	.update_pos					; if not, branch
		add.l	d1,d3						; move Sonic right (no boundary check for right side)

	.update_pos:
		move.l	d2,obY(a0)
		move.l	d3,obX(a0)
; ---------------------------------------------------------------------------

Debug_ChgItem:
		btst	#bitA,(v_jpadheld_actual).w			; is button A pressed?
		beq.s	.createitem							; if not, branch
		btst	#bitC,(v_jpadpressed_actual).w		; is button C pressed?
		beq.s	.nextitem							; if not, branch
		subq.b	#1,(v_debugitem).w					; go back 1 item
		bcc.s	.display
		add.b	d6,(v_debugitem).w
		bra.s	.display
; ===========================================================================

	.nextitem:
		btst	#bitA,(v_jpadpressed_actual).w		; is button A pressed?
		beq.s	.createitem							; if not, branch
		addq.b	#1,(v_debugitem).w					; go forwards 1 item
		cmp.b	(v_debugitem).w,d6
		bhi.s	.display
		clr.b	(v_debugitem).w						; loop back to first item

	.display:
		bra.w	Debug_ShowItem
; ===========================================================================

	.createitem:
		btst	#bitC,(v_jpadpressed_actual).w		; is button C pressed?
		beq.s	.backtonormal						; if not, branch
		jsr		(FindFreeObj).l
		bne.s	.backtonormal
		; Mercury's fix is not needed with the S3K Objects Manager
		move.w	obX(a0),obX(a1)
		move.w	obY(a0),obY(a1)
		move.b	obRender(a0),obStatus(a1)
		andi.b	#$7F,obStatus(a1)					; clear broken flag (bit 7) from status
		moveq	#0,d0
		move.b	(v_debugitem).w,d0
		lsl.w	#3,d0
		move.b	4(a2,d0.w),obSubtype(a1)			; get subtype from debug list

		moveq	#0,d1
		move.b	(a2,d0.w),d1						; get object ID (we will use the lookup table here)
		add.w	d1,d1
		add.w	d1,d1
		lea		(Obj_Index-4).l,a3
		move.l	(a3,d1.w),d1						; get object's code address
		_move.l	d1,obAddr(a1)						; set object's code address
		move.b	obRender(a0),obRender(a1)

	.stayindebug:
		rts
; ===========================================================================

	.backtonormal:
	; RetroKoH Debug Mode Fix
		btst	#bitB,(v_jpadpressed_actual).w		; is button B pressed?
		beq.s	.stayindebug						; if not, branch
		clr.w	(v_debuguse).w						; deactivate debug mode

	if (ShieldsMode|DropDashEnabled)
		jsr		(Reset_Sonic_Position_Array).l
	endif

		lea		(v_player).w,a1
		move.l	#Map_Sonic,obMap(a1)
		move.w	#make_art_tile(ArtTile_Sonic,0,0),obGfx(a1)	; Also resets high priority bit in case of drowning
		move.b	#aniID_Walk,obAnim(a1)
		clr.w	obX+2(a1)
		clr.w	obY+2(a1)
		clr.b	obCtrlLock(a1)						; unlock player in case of drowning
		clr.w	obVelX(a1)
		clr.w	obVelY(a1)
		clr.w	obInertia(a1)
		move.b	#maskAir,obStatus(a1)				; set Sonic into the air. all other bits clear.
		move.b	#2,obRoutine(a1)
		move.w	#$1309,obHeight(a1)					; Height and Width

	if SuperMod
		btst	#sta2ndSuper,obStatus2nd(a1)		; is player in Super Form?
		beq.s	.notSuper							; if not, branch
		move.l	#Map_SuperSonic,obMap(a1)			; set Super mappings
		bset	#sta2ndInvinc,obStatus2nd(a1)		; set invincibility again (in case we spawn after death)

	.notSuper:
	endif
		bsr.w	Debug_RestartMusic					; fix music bug w/ invincibility

		lea     (v_sonspeedmax).w,a2				; Load Sonic_top_speed into a2
		jsr		(ApplySpeedSettings).l				; Fetch Speed settings
		cmpi.w	#LevelYWrapTop,(v_limittopdb).w		; is the level supposed to y-wrap?
		beq.s	.update_HUD							; if yes, branch
		move.w	(v_limittopdb).w,(v_limittop).w		; restore level boundaries
		move.w	(v_limitbtmdb).w,(v_limitbtm_target).w

	.update_HUD:
	; HUD resets
		jsr		(Hud_Base).l						; reload basic HUD gfx	-- RetroKoH Debug Mode Improvement
		move.b	#1,(f_ringcount).w					; update ring counter
		move.b	#1,(f_scorecount).w					; update score counter
		jmp		(HUD_Update.updatetime).l			; directly update timer
; End of function Debug_Control
; ===========================================================================


; ||||||||||||||| S U B	R O U T	I N E |||||||||||||||||||||||||||||||||||||||


Debug_ShowItem:
		moveq	#0,d0
		move.b	(v_debugitem).w,d0
		lsl.w	#3,d0
		move.l	(a2,d0.w),obMap(a0)		; load mappings for item
		move.w	6(a2,d0.w),obGfx(a0)	; load VRAM setting for item
		move.b	5(a2,d0.w),obFrame(a0)	; load frame number for item
		rts	
; End of function Debug_ShowItem
; ===========================================================================

; ||||||||||||||| S U B	R O U T	I N E |||||||||||||||||||||||||||||||||||||||


Debug_RestartMusic:

	if ~~AmbienceMode
		cmpi.b	#id_Level,(v_gamemode).w
		bne.s	.dontrestart					; don't restart music outside of levels (Ending or Special Stage)

	if DynamicBGMs
; -----------------------------------------------------------------------
		moveq	#0,d0
		move.b	(v_zone).w,d0
		add.b	d0,d0
		add.b	d0,d0							; multiply by 4
		add.b	(v_act).w,d0					; add the act value
		lea		(MusicList).l,a1
		move.b	(a1,d0.w),d0
; -----------------------------------------------------------------------
	else
; -----------------------------------------------------------------------
		moveq	#0,d0
		move.b	(v_zone).w,d0
		cmpi.w	#(id_LZ<<8)+3,(v_zone).w		; check if level is SBZ3
		bne.s	.music
		move.b	#id_SBZ,d0						; play SBZ music instead
	.music:
		lea		(MusicList).l,a1
		move.b	(a1,d0.w),d0
; ------------------------------------------------------------------------
	endif

	if SuperMod
; -----------------------------------------------------------------------
; If SuperMod is enabled, check for SuperMusic
	if SuperMusic
		btst	#sta2ndSuper,(v_player+obStatus2nd).w	; is player in Super Form?
		bne.s	.playsuper								; if yes, branch

		btst	#sta2ndInvinc,(v_player+obStatus2nd).w	; is Sonic invincible?
		bne.s	.playinvinc								; if yes, branch
		bra.s	.notinvinc								; if both are not, skip ahead
		
	.playsuper:
		move.w	#bgm_Super,d0
		bra.s	.notinvinc
	.playinvinc:
		move.w	#bgm_Invincible,d0
; ------------------------
	else
; ------------------------
		btst	#sta2ndSuper,(v_player+obStatus2nd).w	; is player in Super Form?
		bne.s	.playinvinc								; if yes, branch

		btst	#sta2ndInvinc,(v_player+obStatus2nd).w	; is Sonic invincible?
		beq.s	.notinvinc								; if not, branch

		.playinvinc:
			move.w	#bgm_Invincible,d0
	endif
; -----------------------------------------------------------------------
	else
; -----------------------------------------------------------------------
; If SuperMod is disabled, only check for invincibility
		btst	#sta2ndInvinc,(v_player+obStatus2nd).w	; is Sonic invincible?
		beq.s	.notinvinc								; if not, branch
		
	.playinvinc:
		move.w	#bgm_Invincible,d0
; -----------------------------------------------------------------------
	endif

	.notinvinc:
		cmpi.w	#(id_SBZ<<8)+2,(v_zone).w		; check if level is FZ
		bne.s	.notfinalzone
		move.w	#bgm_FZ,d0						; play FZ music instead
		bra.s	.playselected

	.notfinalzone:
		tst.b	(f_lockscreen).w				; is Sonic at a boss?
		beq.s	.finalcheck						; if not, branch
	
		cmpi.w	#(id_SBZ<<8)+1,(v_zone).w		; check if in the SBZ2 cutscene
		beq.s	.dontrestart					; if yes, branch and don't reset music

		tst.b	(v_bossstatus).w				; has the boss been defeated?
		bne.s	.dontrestart

		move.w	#bgm_Boss,d0

	.finalcheck:
		cmpi.b	#bgm_FZ,(v_lastbgmplayed).w		; were we playing Final Zone music in SBZ2?
		beq.s	.dontrestart					; if yes, branch

	.playselected:
		cmp.b	(v_lastbgmplayed).w,d0			; was this music already playing?
		beq.s	.dontrestart
		move.b	d0,(v_lastbgmplayed).w			; store last played music
		jmp		(QueueSound1).w					; restart last played music
	endif

	.dontrestart:
		rts
; End of function Debug_RestartMusic
; ===========================================================================

DebugMode_SS:
	; LavaGaming Object Routine Optimization
		tst.b	(v_debuguse).w
		bne.w	Debug_SS_Action
	; Object Routine Optimization End

Debug_SS_Main:	; Routine 0
		addq.b	#2,(v_debuguse).w
		moveq	#0,d0
		move.w	d0,obVelX(a0)
		move.w	d0,obVelY(a0)
		move.w	d0,obInertia(a0)
		move.w	d0,(v_ssrotate).w			; stop special stage rotating
		move.w	d0,(v_ssangle).w			; make special stage "upright"
		lea		(DebugList_Special).l,a2	; load special list for Special Stage
		move.w	(a2)+,d6
		cmp.b	(v_debugitem).w,d6			; have you gone past the last item?
		bhi.s	.noreset					; if not, branch
		move.b	d0,(v_debugitem).w			; back to start of list

	.noreset:
		bsr.w	Debug_ShowItem
		move.b	#12,(v_debugxspeed).w
		move.b	#1,(v_debugyspeed).w

Debug_SS_Action:	; Routine 2
		lea		(DebugList_Special).l,a2
		move.w	(a2)+,d6
		bsr.w	Debug_SpecialControl		; need slightly different operation for Special Stages
		jmp		(DisplaySprite).l

; ||||||||||||||| S U B	R O U T	I N E |||||||||||||||||||||||||||||||||||||||


Debug_SpecialControl:
		moveq	#0,d4
		move.w	#1,d1
		move.b	(v_jpadpressed_actual).w,d4
		andi.w	#btnDir,d4				; is up/down/left/right	pressed?
		bne.s	.dirpressed				; if yes, branch

		move.b	(v_jpadheld_actual).w,d0
		andi.w	#btnDir,d0				; is up/down/left/right	held?
		bne.s	.dirheld				; if yes, branch

		move.b	#15,(v_debugxspeed).w
		move.b	#15,(v_debugyspeed).w
		bra.w	.chgitem
; ===========================================================================

	.dirheld:
		subq.b	#1,(v_debugxspeed).w
		bne.s	.skipdir
		move.b	#1,(v_debugxspeed).w
		addq.b	#1,(v_debugyspeed).w
		bne.s	.dirpressed
		move.b	#-1,(v_debugyspeed).w

	.dirpressed:
		move.b	(v_jpadheld_actual).w,d4

	.skipdir:
		moveq	#0,d1
		move.b	(v_debugyspeed).w,d1
		addq.w	#1,d1
		swap	d1
		asr.l	#4,d1
		move.l	obY(a0),d2
		move.l	obX(a0),d3
		btst	#bitUp,d4			; is up	being pressed?
		beq.s	.notup				; if not, branch
		sub.l	d1,d2
		bcc.s	.notup
		moveq	#0,d2

	.notup:
		btst	#bitDn,d4			; is down being	pressed?
		beq.s	.notdown			; if not, branch
		add.l	d1,d2
		cmpi.l	#$7FF0000,d2
		blo.s	.notdown
		move.l	#$7FF0000,d2

	.notdown:
		btst	#bitL,d4
		beq.s	.notleft
		sub.l	d1,d3
		bcc.s	.notleft
		moveq	#0,d3

	.notleft:
		btst	#bitR,d4
		beq.s	.notright
		add.l	d1,d3

	.notright:
		move.l	d2,obY(a0)
		move.l	d3,obX(a0)

	.chgitem:
		btst	#bitA,(v_jpadheld_actual).w	; is button A pressed?
		beq.s	.createitem				; if not, branch
		btst	#bitC,(v_jpadpressed_actual).w	; is button C pressed?
		beq.s	.nextitem				; if not, branch
		subq.b	#1,(v_debugitem).w		; go back 1 item
		bcc.s	.display
		add.b	d6,(v_debugitem).w
		bra.s	.display
; ===========================================================================

	.nextitem:
		btst	#bitA,(v_jpadpressed_actual).w	; is button A pressed?
		beq.s	.createitem				; if not, branch
		addq.b	#1,(v_debugitem).w		; go forwards 1 item
		cmp.b	(v_debugitem).w,d6
		bhi.s	.display
		clr.b	(v_debugitem).w			; loop back to first item

	.display:
		bra.w	Debug_ShowItem
; ===========================================================================

	.createitem:
		btst	#bitC,(v_jpadpressed_actual).w		; is button C pressed?
		beq.s	.backtonormal				; if not, branch

; place new block at our current location
		move.b	(v_debugitem).w,d0
		lsl.b	#3,d0						; multiply by 8
		lea		(v_ssbuffer1&$FFFFFF).l,a1
		moveq	#0,d2
		move.w	obY(a0),d2
		addi.w	#$50,d2
		divu.w	#$18,d2
		mulu.w	#$80,d2
		adda.l	d2,a1						; use y-position to get address
		moveq	#0,d2
		move.w	obX(a0),d2
		addi.w	#$20,d2
		divu.w	#$18,d2
		adda.w	d2,a1						; use x-position to get address

	; If last entry, instead set (a1) to 00
		move.b	(a2,d0.w),(a1)				; Place block

	.stayindebug:
		rts

	.backtonormal:
	; RetroKoH Debug Mode Fix
		btst	#bitB,(v_jpadpressed_actual).w				; is button B pressed?
		beq.s	.stayindebug						; if not, branch
		clr.w	(v_debuguse).w						; deactivate debug mode

	if (ShieldsMode|DropDashEnabled)
		jsr		(Reset_Sonic_Position_Array).l
	endif

		clr.w	(v_ssangle).w

	if S4SpecialStages
		move.w	#$100,(v_ssrotate).w				; set new stage rotation speed
	else
		move.w	#$40,(v_ssrotate).w					; set new stage rotation speed
	endif

		lea		(v_player).w,a1
		move.l	#Map_Sonic,obMap(a1)
		move.w	#ArtTile_Sonic,obGfx(a1)
		move.b	#aniID_Roll,obAnim(a1)
		move.b	#maskAir+maskSpin,obStatus(a1)		; Set spin and in air bits. all other bits clear.
		moveq	#0,d0
		move.w	d0,obX+2(a1)
		move.w	d0,obY+2(a1)
		move.w	d0,obVelX(a1)
		move.w	d0,obVelY(a1)
		move.w	d0,obInertia(a1)

	if HUDInSpecialStage
		jsr		(Hud_Base_SS).l						; reload basic HUD gfx	-- RetroKoH Debug Mode Improvement
		move.b	#1,(f_ringcount).w					; update ring counter
		move.b	#1,(f_scorecount).w					; update score counter
		jmp		(HUD_Update_SS.updatetime).l		; directly update timer
	else
		rts
	endif
; End of function Debug_SpecialControl
; ===========================================================================
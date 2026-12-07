; ---------------------------------------------------------------------------
; Double jump subroutine continuation
; This version has S3K Shields included, along with optional Drop Dash
; ---------------------------------------------------------------------------

		tst.b	obDoubleJumpFlag(a0)			; is double jump flag set?

	if DropDashEnabled
		bne.w	Sonic_ChkDropDash				; if yes, check for Drop Dash
	else
		bne.s	Sonic_ShieldDoNothing			; if yes, branch and exit
	endif

		move.b	(v_jpadpressed_dup).w,d0
		andi.b	#btnABC,d0						; are buttons A, B, or C being pressed?
		beq.s	Sonic_ShieldDoNothing			; if not, branch
		bclr	#staRollJump,obStatus(a0)

; Here we check for Shield status to determine which ability to use.
; Unlike w/ S3K, we will only branch IF we meet the conditions.
		moveq	#0,d0
		move.b	(v_player+obStatus2nd).w,d0

	if SuperMod
		btst	#sta2ndSuper,d0					; is Sonic currently in his Super form?
		bne.s	Sonic_SetDoubleJumpFlag			; if yes, branch towards the exit
	
	; I COULD do the Hyper jump here...
	endif

; Check for elemental shields first, as we cannot turn super or insta-shield with these.
	if ShieldsMode
		btst	#sta2ndInvinc,d0				; first, does Sonic have invincibility?
		bne.s	.skip_elemental_shields			; if so, no shield ability is uaable.
		btst	#sta2ndFShield,d0				; does Sonic have a Flame Shield?
		bne		Sonic_FlameShieldAttack			; if yes, branch
		btst	#sta2ndBShield,d0				; does Sonic have a Bubble Shield?
		bne		Sonic_BubbleShieldAttack		; if yes, branch
		btst	#sta2ndLShield,d0				; does Sonic have a Lightning Shield?
		bne		Sonic_LightningShieldAttack		; if yes, branch

	.skip_elemental_shields:
	endif

; if we don't have elementals, start checking for Super, then insta-shield.
	if (SuperMod & (~~MultiButtonTransform))
	;	cmpi.b	#emldCount,(v_emeralds).w		; does Sonic have all Chaos Emeralds?
	;	bcs.s	Sonic_NoSuper					; if not, branch
		cmpi.w	#50,(v_rings).w					; does Sonic have 50 rings or more?
		bcs.s	Sonic_NoSuper					; if not, branch
		tst.b	(f_timecount).w					; is the timer currently running? (Prevent the S2 bug)
		bne.w	Sonic_TurnSuper					; if yes, branch

Sonic_NoSuper:
	endif

	if InstashieldEnabled
		btst	#sta2ndInvinc,d0				; we do need to check twice (because of mods)
		bne.s	Sonic_SetDoubleJumpFlag			; if invincible, don't use the Insta-Shield
		btst	#sta2ndShield,d0				; does Sonic have any Shield?
		beq.s	Sonic_InstaShieldAttack			; if not, branch to the Insta-Shield.
	endif

; at this point, we must have a Blue shield. Fall through to do nothing.

Sonic_SetDoubleJumpFlag:
	if DropDashEnabled
		move.b	#2,obDoubleJumpFlag(a0)			; Set flag. If Drop Dash is enabled, we can check for that.
	else
		move.b	#1,obDoubleJumpFlag(a0)			; Set flag noting ability use.
	endif

Sonic_ShieldDoNothing:
		rts
; ===========================================================================
	if InstashieldEnabled
Sonic_InstaShieldAttack:
		move.b	#aniID_InstaActive,(v_shieldobj+obAnim).w
		bset	#7,obDoubleJumpProp(a0)			; set InstaShield flag

	if DropDashEnabled
		move.b	#2,obDoubleJumpFlag(a0)			; Set flag. If Drop Dash is enabled, we can check for that.
	else
		move.b	#1,obDoubleJumpFlag(a0)			; Set flag noting ability use.
	endif

		move.w	#sfx_InstaAtk,d0
		jmp		(QueueSound2).w

; ===========================================================================
	endif

	if ShieldsMode
Sonic_FlameShieldAttack:
		move.b  #aniID_FlameDash,(v_shieldobj+obAnim).w
		move.b	#1,obDoubleJumpFlag(a0)					; Set double jump flag

	if CameraDashLag	; Camera Lag applied when dashing
		move.b	#$20,(v_cameralag).w					; hard-coded camera lag
		bsr.w	Reset_Sonic_Position_Array
	endif

		move.w	#$800,d0								; Set horizontal speed to 8
		btst	#staFacing,obStatus(a0)					; is Sonic facing left?
		beq.s	.noflip									; if not, branch
		neg.w	d0										; if yes, negate x speed value to move Sonic left

.noflip:
		move.w	d0,obVelX(a0)							; apply speeds
		move.w	d0,obInertia(a0)
		clr.w	obVelY(a0)
		move.w	#sfx_FShieldAtk,d0
		jmp		(QueueSound2).w
; ===========================================================================

Sonic_BubbleShieldAttack:
		move.b  #aniID_BubbleBounce,(v_shieldobj+obAnim).w
		move.b	#$FE,obDoubleJumpFlag(a0)				; set bubble rebound pending
		clr.w	obVelX(a0)
		clr.w	obInertia(a0)
		move.w	#$800,obVelY(a0)						; send Sonic straight down, to bounce himself up
		move.w	#sfx_BShieldAtk,d0
		jmp		(QueueSound2).w
; ===========================================================================

Sonic_LightningShieldAttack:
		move.b  #aniID_LightningSpark,(v_shieldobj+obAnim).w
		move.b	#1,obDoubleJumpFlag(a0)
		move.w	#-$580,obVelY(a0)						; y speed set to -5.5, to spring him further upward
		clr.b	obJumping(a0)
		move.w	#sfx_LShieldAtk,d0
		jmp		(QueueSound2).w
; ===========================================================================
	endif

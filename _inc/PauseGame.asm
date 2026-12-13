; ---------------------------------------------------------------------------
; Subroutine to	pause the game
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B	R O U T	I N E |||||||||||||||||||||||||||||||||||||||


PauseGame:
		nop	
		tst.b	(v_lives).w					; do you have any lives	left?
		beq.w	Unpause						; if not, branch
		tst.b	(f_pause).w					; is game already paused?
		bne.s	Pause_StopGame				; if yes, branch
		btst	#bitStart,(v_jpadpressed_actual).w	; is Start button pressed?
		beq.w	Pause_DoNothing				; if not, branch

Pause_StopGame:
		st.b	(f_pause).w					; freeze time
		SMPS_PauseMusic 					; pause music

Pause_Loop:
		move.b	#$10,(v_vbla_routine).w
		bsr.w	WaitForVBlank
		tst.b	(f_slomocheat).w			; is slow-motion cheat on?
		beq.s	Pause_ChkStart				; if not, branch
		btst	#bitA,(v_jpadpressed_actual).w		; is button A pressed?
		beq.s	Pause_ChkBC					; if not, branch
		move.b	#id_Title,(v_gamemode).w	; set game mode to 4 (title screen)
		nop	
		bra.s	Pause_EndMusic
; ===========================================================================

Pause_ChkBC:
		btst	#bitB,(v_jpadheld_actual).w		; is button B pressed?
		bne.s	Pause_SlowMo				; if yes, branch
		btst	#bitC,(v_jpadpressed_actual).w		; is button C pressed?
		bne.s	Pause_SlowMo				; if yes, branch

Pause_ChkStart:
		btst	#bitStart,(v_jpadpressed_actual).w	; is Start button pressed?
		beq.s	Pause_Loop					; if not, branch

Pause_EndMusic:
		SMPS_UnpauseMusic					; unpause the music

Unpause:
		clr.b	(f_pause).w					; unpause the game

Pause_DoNothing:
		rts	
; ===========================================================================

Pause_SlowMo:
		st.b	(f_pause).w
		SMPS_UnpauseMusic					; Unpause the music
		rts	
; End of function PauseGame

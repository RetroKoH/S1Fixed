; ---------------------------------------------------------------------------
; Subroutine to set music for powerup statuses (Invincibility/Super)
;
; Input:
;	d0 - requested music (bgm_Invincible, bgm_Super)
; ---------------------------------------------------------------------------

ApplySpecialMusic:
		tst.b	(f_lockscreen).w			; is boss mode on (or SBZ2 cutscene active)?
		bne.s	.nomusic					; if yes, don't play music

		cmpi.b	#bgm_FZ,(v_lastbgmplayed).w	; if not, is FZ music playing (SBZ2 cutscene)?
		beq.s	.nomusic					; if yes, don't play music

		cmpi.b	#$C,(v_air).w				; is Drown countdown on?
		bls.s	.nomusic					; if yes, don't play music

		move.b	d0,(v_lastbgmplayed).w		; store last played music
		jmp		(QueueSound1).w				; play requested music

	.nomusic:
		rts
; End of function ApplyMusic
; ===========================================================================
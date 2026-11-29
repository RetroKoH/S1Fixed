; ---------------------------------------------------------------------------
; Subroutine to add points
;
; input:
;	d0.l = points to add (appears as *10 larger on the HUD)
;
; output:
;	d0.l = score
;	(a3).l = score
;
; usage:
;		moveq	#100,d0
;		jsr	(AddPoints).w				; give Sonic 1000 points
; ---------------------------------------------------------------------------

AddPoints:
		move.b	#1,(f_scorecount).w		; set score counter to update

		lea     (v_score).w,a3
		add.l   d0,(a3)
		move.l  #999999,d1
		cmp.l   (a3),d1					; is score below 999999?
		bhi.s   .belowmax				; if yes, branch
		move.l  d1,(a3)					; reset score to 999999

	.belowmax:

; The following mod grants an extra life for 50k points
	if ScoreLives
		move.l  (a3),d0
		cmp.l   (v_scorelife).w,d0		; has Sonic got 50000+ points?
		blo.s   .noextralife			; if not, branch

		addi.l  #ScoreLivesFactor,(v_scorelife).w	; increase requirement by 50000
		
	; Mercury Lives Over/Underflow Fix
		cmpi.b	#99,(v_lives).w			; are lives at max?
		beq.s	.playbgm
		addq.b	#1,(v_lives).w			; add 1 to number of lives
		addq.b	#1,(f_lifecount).w		; update the lives counter

	.playbgm:
	; Lives Over/Underflow Fix end

	if ~~AmbienceMode
		move.w	#bgm_ExtraLife,d0
		jmp		(QueueSound1).w			; play extra life bgm
	endif

	.noextralife:
	endif

		rts	
; End of function AddPoints
; ===========================================================================
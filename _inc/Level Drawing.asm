; LevelSetup:
LoadTilesFromStart:
		clr.w	(f_planedoubleupdate).w
		lea		(Plane_buffer).w,a0
		movea.l	(v_16x16).l,a2
		lea		(v_lvllayout_fg).w,a3
		move.w	#vram_fg,d7
		moveq	#0,d0					; clear d0
		move.b	(v_zone).w,d0				; get current zone ID
		lsl.w	#4,d0					; multiply by $10
		lea		LevelSetupArray(pc),a1
		movea.l	(a1,d0.w),a1
		jsr	(a1)
		addq.w	#2,a3
		move.w	#vram_bg,d7
		bra.s	LoadTilesFromStart_BG
; End of function LoadTilesFromStart
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to draw the level's "background" graphics in strips as the screen moves.
; Background only - used by title screen.
; ---------------------------------------------------------------------------

; sub_6886: DrawLevel_Strips_BG: DrawTilesWhenMoving_BGOnly:
LoadTilesFromStart_BGOnly:
		clr.w	(f_planedoubleupdate).w
		lea		(Plane_buffer).w,a0
		movea.l	(v_16x16).l,a2
		lea		(v_lvllayout_bg).w,a3
		move.w	#vram_bg,d7

LoadTilesFromStart_BG:
		moveq	#0,d0					; clear d0
		move.b	(v_zone).w,d0				; get current zone ID
		lsl.w	#4,d0					; multiply by $10
		lea		LevelSetupArray(pc),a1
		movea.l	4(a1,d0.w),a1
		jmp		(a1)
; End of function LoadTilesFromStart_BGOnly
; ===========================================================================

ScreenEvents:
		lea		(Plane_buffer).w,a0
		movea.l	(v_16x16).l,a2
		lea		(v_lvllayout_fg).w,a3
		move.w	#vram_fg,d7
		moveq	#0,d0					; clear d0
		move.b	(v_zone).w,d0				; get current zone ID
		lsl.w	#4,d0					; multiply by $10
		lea		LevelEventArray(pc),a1
		movea.l	(a1,d0.w),a1
		jsr		(a1)
		addq.w	#2,a3
		move.w	#vram_bg,d7
		bra.s	ScreenEvents_BG
; ---------------------------------------------------------------------------

ScreenEvents_BGOnly:
		lea		(Plane_buffer).w,a0
		movea.l	(v_16x16).l,a2
		lea		(v_lvllayout_bg).w,a3
		move.w	#vram_bg,d7

ScreenEvents_BG:
		moveq	#0,d0					; clear d0
		move.b	(v_zone).w,d0				; get current zone ID
		lsl.w	#4,d0					; multiply by $10
		lea		LevelEventArray(pc),a1
		movea.l	4(a1,d0.w),a1
		jmp		(a1)
; End of function ScreenEvents
; ===========================================================================

; ---------------------------------------------------------------------------
LevelSetupArray:dc.l	Level_ScreenInit,	GHZ_BackgroundInit	; GHZ
LevelEventArray:dc.l	Level_ScreenEvent,	GHZ_BackgroundEvent
		dc.l	Level_ScreenInit,	Plain_BackgroundInit	; LZ
		dc.l	Level_ScreenEvent,	Plain_BackgroundEvent
		dc.l	Level_ScreenInit,	MZ_BackgroundInit	; MZ
		dc.l	Level_ScreenEvent,	MZ_BackgroundEvent
		dc.l	Level_ScreenInit,	Static_BackgroundInit	; SLZ
		dc.l	Level_ScreenEvent,	Static_BackgroundEvent
		dc.l	Level_ScreenInit,	Static_BackgroundInit	; SYZ
		dc.l	Level_ScreenEvent,	Static_BackgroundEvent
		dc.l	Level_ScreenInit,	SBZ_BackgroundInit	; SBZ
		dc.l	Level_ScreenEvent,	SBZ_BackgroundEvent
		zonewarning LevelSetupArray,$10
		dc.l	Level_ScreenInit,	GHZ_BackgroundInit	; Ending Sequence
		dc.l	Level_ScreenEvent,	GHZ_BackgroundEvent
; ---------------------------------------------------------------------------

Level_ScreenInit:
		jsr		Reset_TileOffsetPositionActual(pc)
		jmp		Refresh_PlaneFull(pc)
; ===========================================================================

Level_ScreenEvent:
		jmp		DrawTilesAsYouMove(pc)
; ===========================================================================

Plain_BackgroundInit:
		jsr	Reset_TileOffsetPositionEff(pc)
		jmp	Refresh_PlaneFull(pc)
; ===========================================================================

Plain_BackgroundEvent:
		jmp		DrawBGAsYouMove(pc)
; ===========================================================================

GHZ_BackgroundInit:
		bsr.s	GHZ_BGCameras
		bra.s	BGInit_Bands
; ===========================================================================

GHZ_BackgroundEvent:
		bsr.s	GHZ_BGCameras
		bra.s	BGEvent_Bands
; ===========================================================================

MZ_BackgroundInit:
		bsr.s	MZ_BGCameras
		bra.s	BGInit_Bands
; ===========================================================================

MZ_BackgroundEvent:
		bsr.s	MZ_BGCameras
		bra.s	BGEvent_Bands
; ===========================================================================

Static_BackgroundInit:
		bsr.s	Static_BGCameras
		bra.s	BGInit_Bands
; ===========================================================================

Static_BackgroundEvent:
		bsr.s	Static_BGCameras
		bra.s	BGEvent_Bands
; ===========================================================================

SBZ_BackgroundInit:
		tst.b	(v_act).w				; is this SBZ act 1?
		bne.s	Plain_BackgroundInit	; if not, branch
		bsr.s	SBZ_BGCameras
		bra.s	BGInit_Bands
; ===========================================================================

SBZ_BackgroundEvent:
		tst.b	(v_act).w				; is this SBZ act 1?
		bne.s	Plain_BackgroundEvent	; if not, branch
		bsr.s	SBZ_BGCameras
		bra.s	BGEvent_Bands
; End of function SBZ_BackgroundEvent
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutines to draw backgrounds split into bands
;
; input:
;	d5.w = number of bands
;	a4.l = band heights
; ---------------------------------------------------------------------------

BGInit_Bands:
		lea		(HScroll_table).w,a5			; load band positions
		movea.l	a5,a1
		move.w	d5,d1
		subq.w	#1,d1

	.loop:
		move.w	(a1)+,d0				; get band X-position
		andi.w	#$FFF0,d0				; round down to nearest 16
		move.w	d0,(a1)+				; save rounded X-position
		dbf		d1,.loop				; repeat for all bands
		jsr		Reset_TileOffsetPositionEff(pc)
		jmp		Refresh_PlaneTileDeform(pc)
; ---------------------------------------------------------------------------

BGEvent_Bands:
		lea		(HScroll_table).w,a5			; load band positions
		moveq	#$20,d6
		jmp		Draw_BG(pc)
; End of function BGEvent_Bands
; ===========================================================================

; ---------------------------------------------------------------------------
; Background band X-positions for each zone (0 = band doesn't scroll)
; ---------------------------------------------------------------------------

GHZ_BGCameras:
		clr.w	(HScroll_table+$000).w			; clouds
		move.w	(v_bg3screenposx).w,(HScroll_table+$004).w ; distant mountains
		move.w	(v_bg2screenposx).w,(HScroll_table+$008).w ; hills & waterfalls
		clr.w	(HScroll_table+$00C).w			; water
		lea		GHZ_BGDrawArray(pc),a4
		moveq	#4,d5
		rts
; ===========================================================================

MZ_BGCameras:
		clr.w	(HScroll_table+$000).w			; clouds
		move.w	(v_bg3screenposx).w,(HScroll_table+$004).w ; mountains
		move.w	(v_bg2screenposx).w,(HScroll_table+$008).w ; bushes & antique buildings
		move.w	(v_bgscreenposx).w,(HScroll_table+$00C).w ; dungeon interior
		lea		MZ_BGDrawArray(pc),a4
		moveq	#4,d5
		rts
; ===========================================================================

Static_BGCameras:
		clr.w	(HScroll_table+$000).w
		lea		Static_BGDrawArray(pc),a4
		moveq	#1,d5
		rts
; ===========================================================================

SBZ_BGCameras:
		clr.w	(HScroll_table+$000).w			; clouds
		move.w	(v_bg3screenposx).w,(HScroll_table+$004).w ; distant brown buildings
		move.w	(v_bg2screenposx).w,(HScroll_table+$008).w ; upper black buildings
		move.w	(v_bgscreenposx).w,(HScroll_table+$00C).w ; lower black buildings
		lea		SBZ_BGDrawArray(pc),a4
		moveq	#4,d5
		rts
; ===========================================================================

GHZ_BGDrawArray:
		dc.w	$40, $30, $30, $7FFF
MZ_BGDrawArray:
		dc.w	$250, $20, $90, $7FFF
Static_BGDrawArray:
		dc.w	$7FFF
SBZ_BGDrawArray:
		dc.w	$40, $A0, $70, $7FFF
; ===========================================================================

; VInt_DrawLevel:
LoadTilesAsYouMove:
		lea		(vdp_data_port).l,a6
		lea		(Plane_buffer).w,a0
; End of function LoadTilesAsYouMove
; ===========================================================================

; VInt_DrawLevel_2:
LoadTilesAsYouMove_2:
		move.w	(a0),d0
		beq.s	LoadTilesAsYouMove_Done
		clr.w	(a0)+
		move.w	(a0)+,d1
		bmi.s	LoadTilesAsYouMove_Col
		move.w	#$8F02,d2				; VRAM increment at 2 bytes (horizontal level write)
		move.w	#$80,d3
		bra.s	LoadTilesAsYouMove_Draw
; ===========================================================================

; VInt_DrawLevel_Col:
LoadTilesAsYouMove_Col:
		move.w	#$8F80,d2				; VRAM increment at $80 bytes (vertical level write)
		moveq	#2,d3
		andi.w	#$7FFF,d1

; VInt_DrawLevel_Draw:
LoadTilesAsYouMove_Draw:
		move.w	d2,vdp_control_port-vdp_data_port(a6)
		move.w	d0,d2
		move.w	d1,d4
		bsr.s	VInt_VRAMWrite
		move.w	d2,d0
		add.w	d3,d0
		move.w	d4,d1
		bsr.s	VInt_VRAMWrite
		bra.s	LoadTilesAsYouMove_2
; ===========================================================================

; VInt_DrawLevel_Done:
LoadTilesAsYouMove_Done:
		move.w	#$8F02,vdp_control_port-vdp_data_port(a6)
		rts
; End of function LoadTilesAsYouMove_2
; ===========================================================================

VInt_VRAMWrite:
		swap	d0
		clr.w	d0
		swap	d0
		lsl.l	#2,d0
		lsr.w	#2,d0
		ori.w	#$4000,d0
		swap	d0
		move.l	d0,vdp_control_port-vdp_data_port(a6)

.loop:
		move.l	(a0)+,(a6)
		dbf	d1,.loop
		rts
; End of function VInt_VRAMWrite
; ===========================================================================

Draw_TileColumn:
		move.w	(a6),d0
		andi.w	#$FFF0,d0
		move.w	(a5),d2
		move.w	d0,(a5)
		move.w	d2,d3
		sub.w	d0,d2
		beq.w	locret_4EAB6
		tst.b	d2
		bpl.s	loc_4E948
		neg.w	d2
		move.w	d3,d0
		addi.w	#$150+screen_draw_margin*2,d0

loc_4E948:
	if Widescreen
		subi.w	#screen_draw_margin,d0
	endif
		andi.w	#$30,d2
		cmpi.w	#$10,d2
		sne	(f_planedoubleupdate).w
		movem.w	d1/d6,-(sp)
		bsr.s	Setup_TileColumnDraw
		movem.w	(sp)+,d1/d6
		tst.b	(f_planedoubleupdate).w
		beq.w	locret_4EAB6
		addi.w	#$10,d0
; End of function Draw_TileColumn
; ===========================================================================

Setup_TileColumnDraw:
		move.w	d1,d2
		andi.w	#$70,d2
		move.w	d1,d3
		lsl.w	#4,d3
		andi.w	#$F00,d3
		asr.w	#4,d1
		move.w	d1,d4
		asr.w	#1,d1
		and.w	(v_layout_rowmask).w,d1
		andi.w	#$F,d4
		moveq	#$10,d5
		sub.w	d4,d5
		move.w	d5,d4
		sub.w	d6,d5
		bmi.s	loc_4E9FC
		move.w	d0,d5
		asr.w	#2,d5
		andi.w	#$7C,d5
		add.w	d7,d5
		add.w	d3,d5
		move.w	d5,(a0)+
		move.w	d6,d5
		subq.w	#1,d6
		move.w	d6,(a0)+
		bset	#7,-2(a0)
		lea	(a0),a1
		add.w	d5,d5
		add.w	d5,d5
		adda.w	d5,a0
		jsr	Get_LevelChunkColumn(pc)
		bra.s	sub_4EA4A
; ---------------------------------------------------------------------------

loc_4E9FC:
		neg.w	d5
		move.w	d5,-(sp)
		move.w	d0,d5
		asr.w	#2,d5
		andi.w	#$7C,d5
		add.w	d7,d5
		add.w	d3,d5
		move.w	d5,(a0)+
		move.w	d4,d6
		subq.w	#1,d6
		move.w	d6,(a0)+
		bset	#7,-2(a0)
		lea	(a0),a1
		add.w	d4,d4
		add.w	d4,d4
		adda.w	d4,a0
		jsr	Get_LevelChunkColumn(pc)
		bsr.s	sub_4EA4A
		move.w	(sp)+,d6
		move.w	d0,d5
		asr.w	#2,d5
		andi.w	#$7C,d5
		add.w	d7,d5
		move.w	d5,(a0)+
		move.w	d6,d5
		subq.w	#1,d6
		move.w	d6,(a0)+
		bset	#7,-2(a0)
		lea	(a0),a1
		add.w	d5,d5
		add.w	d5,d5
		adda.w	d5,a0

sub_4EA4A:
		swap	d7

loc_4EA4C:
		move.w	(a5,d2.w),d3
		move.w	d3,d4
		andi.w	#$3FF,d3
		lsl.w	#3,d3
		move.w	(a2,d3.w),d5
		swap	d5
		move.w	4(a2,d3.w),d5
		move.w	6(a2,d3.w),d7
		move.w	2(a2,d3.w),d3
		swap	d3
		move.w	d7,d3
		btst	#$B,d4
		beq.s	loc_4EA84
		eori.l	#$10001000,d5
		eori.l	#$10001000,d3
		swap	d5
		swap	d3

loc_4EA84:
		btst	#$A,d4
		beq.s	loc_4EA98
		eori.l	#$8000800,d5
		eori.l	#$8000800,d3
		exg	d3,d5

loc_4EA98:
		move.l	d5,(a1)+
		move.l	d3,(a0)+
		addi.w	#$10,d2
		andi.w	#$70,d2
		bne.s	loc_4EAAE
		addq.w	#4,d1
		and.w	(v_layout_rowmask).w,d1
		bsr.s	Get_LevelChunkColumn

loc_4EAAE:
		dbf	d6,loc_4EA4C
		swap	d7
		clr.w	(a0)

locret_4EAB6:
		rts
; End of function Setup_TileColumnDraw
; ===========================================================================

Get_LevelChunkColumn:
		movea.w	(a3,d1.w),a4
		move.w	d0,d4
		asr.w	#7,d4					; signed chunk column

	if Widescreen
		bpl.s	.wrap
		addq.w	#512/128,d4

	.wrap:
	endif

		moveq	#0,d3					; chunk zero outside the packed row
		cmp.w	-8(a3),d4				; width of this plane, in chunks
		bhs.s	.haveChunk
		move.b	(a4,d4.w),d3

	.haveChunk:
		lsl.w	#7,d3
		move.w	d0,d4
		asr.w	#3,d4
		andi.w	#$E,d4
		add.w	d4,d3
		add.l	(v_128x128).l,d3		; offset into the current ROM chunk bank (ChunksInROM)
		movea.l	d3,a5
		rts
; End of function Get_LevelChunkColumn
; ===========================================================================

Draw_TileRow:
		move.w	(a6),d0
		and.w	(v_screenposy_mask).w,d0
		move.w	(a5),d2
		move.w	d0,(a5)
		move.w	d2,d3
		sub.w	d0,d2
		beq.w	locret_4EC46
		tst.b	d2
		bpl.s	loc_4EAFA
		neg.w	d2
		move.w	d3,d0
		addi.w	#$F0,d0
		and.w	(v_screenposy_mask).w,d0

loc_4EAFA:
		andi.w	#$30,d2
		cmpi.w	#$10,d2
		sne.b	(f_planedoubleupdate).w
		movem.w	d1/d6,-(sp)
		bsr.s	Setup_TileRowDraw
		movem.w	(sp)+,d1/d6
		tst.b	(f_planedoubleupdate).w
		beq.w	locret_4EC46
		addi.w	#$10,d0
		and.w	(v_screenposy_mask).w,d0
		bra.s	Setup_TileRowDraw
; End of function Draw_TileRow
; ===========================================================================

Draw_TileRow2:
		move.w	(a6),d0
		and.w	(v_screenposy_mask).w,d0
		move.w	(a5),d2
		move.w	d0,(a5)
		move.w	d2,d3
		sub.w	d0,d2
		beq.w	locret_4EC46
		tst.b	d2
		bpl.s	loc_4EB46
		neg.w	d2
		move.w	d3,d0
		addi.w	#$F0,d0
		and.w	(v_screenposy_mask).w,d0
		swap	d1

loc_4EB46:
		andi.w	#$30,d2
		cmpi.w	#$10,d2
		sne	(f_planedoubleupdate).w
		movem.w	d1/d6,-(sp)
		bsr.s	Setup_TileRowDraw
		movem.w	(sp)+,d1/d6
		tst.b	(f_planedoubleupdate).w
		beq.w	locret_4EC46
		addi.w	#$10,d0
		and.w	(v_screenposy_mask).w,d0
; End of function Draw_TileRow2
; ===========================================================================

Setup_TileRowDraw:
	if Widescreen
		subi.w	#screen_draw_margin,d1
	endif
		asr.w	#4,d1
		move.w	d1,d2
		move.w	d1,d4
		asr.w	#3,d1
		add.w	d2,d2
		move.w	d2,d3
		andi.w	#$E,d2
		add.w	d3,d3
		andi.w	#$7C,d3
		andi.w	#$1F,d4
		moveq	#$20,d5
		sub.w	d4,d5
		move.w	d5,d4
		sub.w	d6,d5
		bmi.s	loc_4EBB2
		move.w	d0,d5
		andi.w	#$F0,d5					; If the length of the write can fit without wrapping the nametable
		lsl.w	#4,d5
		add.w	d7,d5
		add.w	d3,d5
		move.w	d5,(a0)+
		move.w	d6,d5
		subq.w	#1,d6
		move.w	d6,(a0)+
		lea	(a0),a1
		add.w	d5,d5
		add.w	d5,d5
		adda.w	d5,a0
		jsr	Get_LevelAddrChunkRow(pc)
		bra.s	loc_4EBF2
; ---------------------------------------------------------------------------

loc_4EBB2:
		neg.w	d5					; If the length of the write wraps over the length of the nametable
		move.w	d5,-(sp)
		move.w	d0,d5
		andi.w	#$F0,d5
		lsl.w	#4,d5
		add.w	d7,d5
		add.w	d3,d5
		move.w	d5,(a0)+
		move.w	d4,d6
		subq.w	#1,d6
		move.w	d6,(a0)+
		lea	(a0),a1
		add.w	d4,d4
		add.w	d4,d4
		adda.w	d4,a0
		bsr.s	Get_LevelAddrChunkRow
		bsr.s	loc_4EBF2
		move.w	(sp)+,d6				; Must place one more write command to account for rollover
		move.w	d0,d5
		andi.w	#$F0,d5
		lsl.w	#4,d5
		add.w	d7,d5
		move.w	d5,(a0)+
		move.w	d6,d5
		subq.w	#1,d6
		move.w	d6,(a0)+
		lea	(a0),a1
		add.w	d5,d5
		add.w	d5,d5
		adda.w	d5,a0

loc_4EBF2:
		move.w	(a5,d2.w),d3
		move.w	d3,d4
		andi.w	#$3FF,d3
		lsl.w	#3,d3
		move.l	(a2,d3.w),d5
		move.l	4(a2,d3.w),d3
		btst	#$B,d4
		beq.s	loc_4EC1A
		eori.l	#$10001000,d5
		eori.l	#$10001000,d3
		exg	d3,d5

loc_4EC1A:
		btst	#$A,d4
		beq.s	loc_4EC30
		eori.l	#$8000800,d5
		eori.l	#$8000800,d3
		swap	d5
		swap	d3

loc_4EC30:
		move.l	d5,(a1)+
		move.l	d3,(a0)+
		addq.w	#2,d2
		andi.w	#$E,d2
		bne.s	loc_4EC40
		addq.w	#1,d1
		bsr.s	Get_ChunkRow

loc_4EC40:
		dbf	d6,loc_4EBF2
		clr.w	(a0)

locret_4EC46:
		rts
; End of function Setup_TileRowDraw
; ===========================================================================

Get_LevelAddrChunkRow:
		move.w	d0,d3
		asr.w	#5,d3
		and.w	(v_layout_rowmask).w,d3
		movea.w	(a3,d3.w),a4

Get_ChunkRow:
		moveq	#0,d3					; chunk zero outside the packed row
		cmp.w	-8(a3),d1				; width of this plane, in chunks
		bhs.s	.haveChunk
	if Widescreen
		move.w	d1,d4
		bpl.s	.wrap
		addq.w	#512/128,d4

	.wrap:
		move.b	(a4,d4.w),d3
	else
		move.b	(a4,d1.w),d3
	endif

	.haveChunk:
		lsl.w	#7,d3
		move.w	d0,d4
		andi.w	#$70,d4
		add.w	d4,d3
		add.l	(v_128x128).l,d3		; offset into the current ROM chunk bank (ChunksInROM)
		movea.l	d3,a5
		rts
; End of function Get_LevelAddrChunkRow
; ===========================================================================

Refresh_PlaneFull:
		moveq	#$10-1,d2

.loop:
		movem.l	d0-d2/a0,-(sp)
		moveq	#$20,d6
		jsr	Setup_TileRowDraw(pc)
		jsr	LoadTilesAsYouMove(pc)
		movem.l	(sp)+,d0-d2/a0
		addi.w	#$10,d0
		dbf	d2,.loop
		rts
; End of function Refresh_PlaneFull
; ===========================================================================

Refresh_PlaneTileDeform:
		move.w	(a4)+,d2
		moveq	#$10-1,d3

loc_4ECF0:
		cmp.w	d2,d0
		bmi.s	loc_4ECFA
		add.w	(a4)+,d2
		addq.w	#4,a5
		bra.s	loc_4ECF0
; ---------------------------------------------------------------------------

loc_4ECFA:
		move.w	(a5),d1
		moveq	#$20,d6
		movem.l	d0/d2-d3/a0/a4-a5,-(sp)
		jsr	Setup_TileRowDraw(pc)
		jsr	LoadTilesAsYouMove(pc)
		movem.l	(sp)+,d0/d2-d3/a0/a4-a5
		addi.w	#$10,d0
		dbf	d3,loc_4ECF0
		rts
; End of function Refresh_PlaneTileDeform
; ===========================================================================

; Refresh_PlaneFullDirect:
DrawChunks:
		moveq	#$20,d6
		bra.s	Refresh_PlaneDirect2
; ---------------------------------------------------------------------------

Refresh_PlaneScreenDirect:
		moveq	#$15+screen_draw_margin/8,d6

Refresh_PlaneDirect2:
		move.w	(v_screenposy).w,d0
		move.w	(v_screenposx).w,d1

Refresh_PlaneDirect:
		move	#$2700,sr
		moveq	#$F-1,d2

loc_4ED72:
		movem.l	d0-d2/d6/a0,-(sp)			; Redraws the entire plane in one go during 68k execution
		jsr	Setup_TileRowDraw(pc)
		jsr	LoadTilesAsYouMove(pc)
		movem.l	(sp)+,d0-d2/d6/a0
		addi.w	#$10,d0
		dbf	d2,loc_4ED72
		move	#$2300,sr
		rts
; ===========================================================================

DrawTilesAsYouMove:
		lea		(v_screenposx).w,a6
		lea		(v_screenposx_rounded).w,a5
		move.w	(v_screenposy).w,d1
		moveq	#$F,d6
		jsr		Draw_TileColumn(pc)
		lea		(v_screenposy).w,a6
		lea		(v_screenposy_rounded).w,a5
		move.w	(v_screenposx).w,d1
		moveq	#$15+screen_draw_margin/8,d6
		jmp		Draw_TileRow(pc)
; End of function DrawTilesAsYouMove
; ===========================================================================

DrawBGAsYouMove:
		lea		(v_bgscreenposx).w,a6
		lea		(v_bgscreenposx_rounded).w,a5
		move.w	(v_bgscreenposy).w,d1
		moveq	#$F,d6
		jsr		Draw_TileColumn(pc)
		lea		(v_bgscreenposy).w,a6
		lea		(v_bgscreenposy_rounded).w,a5
		move.w	(v_bgscreenposx).w,d1
		moveq	#$15+screen_draw_margin/8,d6
		jmp		Draw_TileRow(pc)
; End of function DrawBGAsYouMove
; ===========================================================================

Draw_BG:
		movem.l	d5/a4-a5,-(sp)
		lea	(v_bgscreenposy).w,a6
		jsr	Get_DeformDrawPosVert(pc)
		lea	(v_bgscreenposy_rounded).w,a5
		jsr	Draw_TileRow2(pc)
		movem.l	(sp)+,d5/a4/a6
		move.w	(v_bgscreenposy_rounded).w,d6
		tst.w	(v_bgscreenposy).w
		bpl.s	Draw_BGNoVert
		move.w	(v_bgscreenposy).w,d6
		andi.w	#$FFF0,d6

Draw_BGNoVert:
		move.w	d6,d1

loc_4EE22:
		sub.w	(a4)+,d6
		bmi.s	loc_4EE32
		move.w	(a6)+,d0
		andi.w	#$FFF0,d0
		move.w	d0,(a6)+
		subq.w	#1,d5
		bra.s	loc_4EE22
; ---------------------------------------------------------------------------

loc_4EE32:
		neg.w	d6
		lsr.w	#4,d6
		moveq	#$F,d4
		sub.w	d6,d4
		bcc.s	loc_4EE40
		moveq	#0,d4
		moveq	#$F,d6

loc_4EE40:
		movem.w	d1/d4-d6,-(sp)
		movem.l	a4/a6,-(sp)
		lea	2(a6),a5
		jsr	Draw_TileColumn(pc)
		movem.l	(sp)+,a4/a6
		movem.w	(sp)+,d1/d4-d6
		addq.w	#4,a6
		tst.w	d4
		beq.s	loc_4EE74
		lsl.w	#4,d6
		add.w	d6,d1
		subq.w	#1,d5
		move.w	(a4)+,d6
		lsr.w	#4,d6
		move.w	d4,d0
		sub.w	d6,d4
		bpl.s	loc_4EE40
		move.w	d0,d6
		moveq	#0,d4
		bra.s	loc_4EE40
; ---------------------------------------------------------------------------

loc_4EE74:
		subq.w	#1,d5
		beq.s	locret_4EE82
		move.w	(a6)+,d0
		andi.w	#$FFF0,d0
		move.w	d0,(a6)+
		bra.s	loc_4EE74
; ---------------------------------------------------------------------------

locret_4EE82:
		rts
; End of function Draw_BG
; ===========================================================================

Get_DeformDrawPosVert:
		move.w	(a4)+,d2
		move.w	(a6),d0
		bsr.s	sub_4EE8E
		addi.w	#$E0,d0
; End of function Get_DeformDrawPosVert
; ===========================================================================

sub_4EE8E:
		cmp.w	d2,d0
		bmi.s	loc_4EE98
		add.w	(a4)+,d2
		addq.w	#4,a5
		bra.s	sub_4EE8E
; ---------------------------------------------------------------------------

loc_4EE98:
		move.w	(a5),d1
		swap	d1
		rts
; End of function sub_4EE8E
; ===========================================================================

Reset_TileOffsetPositionActual:
		move.w	(v_screenposx).w,d0
		move.w	d0,d1
		andi.w	#$FFF0,d0
		move.w	d0,(v_screenposx_rounded).w
		move.w	(v_screenposy).w,d0
		and.w	(v_screenposy_mask).w,d0
		move.w	d0,(v_screenposy_rounded).w
		rts
; End of function Reset_TileOffsetPositionActual
; ===========================================================================

Reset_TileOffsetPositionEff:
		move.w	(v_bgscreenposx).w,d0
		move.w	d0,d1
		andi.w	#$FFF0,d0
		move.w	d0,d2
		move.w	d0,(v_bgscreenposx_rounded).w
		move.w	(v_bgscreenposy).w,d0
		and.w	(v_screenposy_mask).w,d0
		move.w	d0,(v_bgscreenposy_rounded).w
		rts
; End of function Reset_TileOffsetPositionEff
; ===========================================================================
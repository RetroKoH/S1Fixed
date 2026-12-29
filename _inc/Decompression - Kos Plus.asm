; ---------------------------------------------------------------------------
; New format based on Kosinski. It changes several design decisions to allow
; a faster decompressor without loss of compression ratio.
; Created originally by Flamewing and vladikcomper (by discussions on IRC),
; further improvements by Clownacy.
; ---------------------------------------------------------------------------
; Permission to use, copy, modify, and/or distribute this software for any
; purpose with or without fee is hereby granted.
;
; THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
; WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
; MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
; ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
; WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
; ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT
; OF OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
; ---------------------------------------------------------------------------
; FUNCTION:
; 	KosPlusDec
;
; DESCRIPTION
; 	Kosinski+ Decompressor
;
; INPUT:
; 	a0	Source address
; 	a1	Destination address
; ---------------------------------------------------------------------------
_KosPlus_LoopUnroll = 3

_KosPlus_ReadBit macro
	dbra	d2,.skip
	moveq	#7,d2						; We have 8 new bits, but will use one up below.
	move.b	(a0)+,d0					; Get desc field low-byte.
.skip:
	add.b	d0,d0						; Get a bit from the bitstream.
	endm
; ===========================================================================

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||
; ---------------------------------------------------------------------------
KosPlusDec:
	if _KosPlus_LoopUnroll>0
		moveq	#(1<<_KosPlus_LoopUnroll)-1,d7
	endif
	moveq	#0,d2						; Flag as having no bits left.
	bra.s	.FetchNewCode
; ---------------------------------------------------------------------------
.FetchCodeLoop:
	; Code 1 (Uncompressed byte).
	move.b	(a0)+,(a1)+

.FetchNewCode:
	_KosPlus_ReadBit
	bcs.s	.FetchCodeLoop				; If code = 1, branch.

	; Codes 00 and 01.
	moveq	#-1,d5
	lea	(a1),a5
	_KosPlus_ReadBit
	bcs.s	.Code_01

	; Code 00 (Dictionary ref. short).
	move.b	(a0)+,d5					; d5 = displacement.
	adda.w	d5,a5
	; Always copy at least two bytes.
	move.b	(a5)+,(a1)+
	move.b	(a5)+,(a1)+
	_KosPlus_ReadBit
	bcc.s	.Copy_01
	move.b	(a5)+,(a1)+
	move.b	(a5)+,(a1)+

.Copy_01:
	_KosPlus_ReadBit
	bcc.s	.FetchNewCode
	move.b	(a5)+,(a1)+
	bra.s	.FetchNewCode
; ---------------------------------------------------------------------------
.Code_01:
	moveq	#0,d4						; d4 will contain copy count.
	; Code 01 (Dictionary ref. long / special).
	move.b	(a0)+,d4					; d4 = %HHHHHCCC.
	move.b	d4,d5						; d5 = %11111111 HHHHHCCC.
	lsl.w	#5,d5						; d5 = %111HHHHH CCC00000.
	move.b	(a0)+,d5					; d5 = %111HHHHH LLLLLLLL.
	if _KosPlus_LoopUnroll==3
		and.w	d7,d4					; d4 = %00000CCC.
	else
		andi.w	#7,d4
	endif
	if _KosPlus_LoopUnroll>0
		bne.s	.StreamCopy				; if CCC=0, branch.

		; special mode (extended counter)
		move.b	(a0)+,d4				; Read cnt
		beq.s	.Quit					; If cnt=0, quit decompression.

		adda.w	d5,a5
		move.w	d4,d6
		not.w	d6
		and.w	d7,d6
		add.w	d6,d6
		lsr.w	#_KosPlus_LoopUnroll,d4
		jmp	.largecopy(pc,d6.w)
	else
		beq.s	.dolargecopy
	endif
; ---------------------------------------------------------------------------
.StreamCopy:
	adda.w	d5,a5
	move.b	(a5)+,(a1)+					; Do 1 extra copy (to compensate +1 to copy counter).
	add.w	d4,d4
	jmp	.mediumcopy-2(pc,d4.w)
; ---------------------------------------------------------------------------
	if _KosPlus_LoopUnroll==0
.dolargecopy:
		; special mode (extended counter)
		move.b	(a0)+,d4				; Read cnt
		beq.s	.Quit					; If cnt=0, quit decompression.
		adda.w	d5,a5
	endif

.largecopy:
	rept (1<<_KosPlus_LoopUnroll)
		move.b	(a5)+,(a1)+
	endm
	dbra	d4,.largecopy

.mediumcopy:
	rept 8
		move.b	(a5)+,(a1)+
	endm
	bra.w	.FetchNewCode
; ---------------------------------------------------------------------------
.Quit:
	rts
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to load PLCs for levels
; I added this due to splitting level PLCs from the rest
; This should make a dynamic PLC toggle easier to manage.
; ---------------------------------------------------------------------------

AddLevelPLC:
		movem.l	a1-a2,-(sp)
		lea		(LevelLoadCues).l,a1
		bra.s	AddPLC_Index
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to add all entries from a PLC list to the PLC queue
;
; Input:
;    d0 = index of PLC list
; ---------------------------------------------------------------------------

AddPLC_Direct:	; a1 = already points to the start of a PLC list (skip PLC ID system)
		movem.l	a1-a2,-(sp)				; store register data
		bra.s	AddPLC_ListSet				; PLC list was already set in a1
; ===========================================================================

NewPLC:		; like AddPLC, but clear the PLC queue first
		bsr.s	ClearPLC				; clear previous PLC list
; ---------------------------------------------------------------------------

; LoadPLC:
AddPLC:		; load a PLC list via the regular PLC ID system
		movem.l	a1-a2,-(sp)				; store register data
		lea	(ArtLoadCues).l,a1			; load PLC list address

; Added for AddLevelPLC
AddPLC_Index:
		add.w	d0,d0					; double for word-based indexing
		move.w	(a1,d0.w),d0				; load correct relative add address
		lea	(a1,d0.w),a1				; add and load actual address of list

AddPLC_ListSet:
		move.w	(a1)+,d0				; load size of list
		bmi.s	.return					; if there is no list, branch

		lea	(v_plc_buffer).w,a2			; load PLC process list
	.findspace:
		tst.l	(a2)					; is this slot taken?
		beq.s	.fillQueue				; if not, branch
		addq.w	#plc_slot_size,a2			; advance to next slot
		bra.s	.findspace				; recheck

	.fillQueue:
		cmpa.l	#v_plc_buffer_only_end,a2		; is PLC queue full?
		bhs.s	.overflow				; if yes, overflow...
		move.l	(a1)+,(a2)+				; copy Nemesis art address
		move.w	(a1)+,(a2)+				; copy VRAM location to dump to
		dbf	d0,.fillQueue				; repeat for all entries

	.return:
		movem.l	(sp)+,a1-a2				; restore register data
		rts						; return
; ---------------------------------------------------------------------------

.overflow:
	ifdef RaiseError
		RaiseError "PLC queue overflow"			; show a proper error message if vladikcomper's debugger is installed
	else
		; WARNING: This will just silently drop the new PLC request and move on like nothing happened!
		bra.s	.return					; otherwise, just silently return...
	endif
; End of function AddPLC
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to	clear the pattern load cues
;
; Clear the pattern load queue ($FFF680 - $FFF700)
; RetroKoH/Devon Optimization: Clears in blocks w/ d2 instead of .clr
; ---------------------------------------------------------------------------

ClearPLC:
		lea		(v_plc_buffer).w,a2	; PLC buffer space in RAM
		moveq	#0,d2
		moveq	#(v_plc_buffer_end-v_plc_buffer)/$10-1,d1

.loop:
		move.l	d2,(a2)+
		move.l	d2,(a2)+
		move.l	d2,(a2)+
		move.l	d2,(a2)+
		dbf		d1,.loop
		rts	
; End of function ClearPLC
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to directly load a full PLC list, blocking until done.
; ---------------------------------------------------------------------------
; Input:
;    d0 = index of PLC list
; ---------------------------------------------------------------------------

QuickPLC:
		bsr.w	NewPLC					; write PLC ID to new queue on the fly...
; ---------------------------------------------------------------------------

	.loop:
		move.b	#id_VBlank_PaletteFade,(v_vbla_routine).w ; set VBlank routine (palette fade is good enough)
		bsr.w	WaitForVBlank				; execute PLC and DMA in VBlank
		tst.l	(v_plc_buffer).w			; is more work to be done?
		bne.s	.loop					; if yes, loop
		tst.b	(v_plc_busyflag).w				; has last entry failed to get DMA'd in time?
		bne.s	.loop					; if yes, VBlank for one extra frame
		rts						; return
; End of function QuickPLC
; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to execute PLC (decompress queued entries and queue for DMA)
; ---------------------------------------------------------------------------

ExecutePLC:
		tst.l	(v_plc_buffer).w			; does PLC queue contain any work for us?
		beq.s	.queueEmpty				; if not, branch

		movem.l	d0-a6,-(sp)				; backup all registers
		bsr.s	.executePLC				; execute the next PLC entry
		movem.l	(sp)+,d0-a6				; restore backed-up registers

	.queueEmpty:
		rts						; nothing to do
; ---------------------------------------------------------------------------

.executePLC:
		tst.w	(Kos_decomp_queue_count).w		; is decompression in progress?
		bne.s	.decompress				; if yes, branch
		move.w	#Art_Buffer,(v_plc_bufferptr).w		; reset decompression buffer pointer to start
		tst.b	(v_plc_modules).w			; is multi-module decompression currently in progress?
		bne.s	.decompressAndQueueDMA			; if yes, continue decompressing next module
		; fresh entry...

; ---------------------------------------------------------------------------
; Process PLC queue (get next entry, prepare variables, get module count...)
; ---------------------------------------------------------------------------

.getNewPLCEntry:
		lea	(v_plc_buffer).w,a0			; get next entry of PLC queue
		move.l	(a0)+,d0				; get art offset
		move.w	(a0)+,(v_plc_vramaddr).w		; remember start VRAM address
		movea.l	d0,a0					; get art pointer

		move.w	(a0)+,d2				; get moduled header
		move.l	a0,(v_plc_artptr).w			; remember start address of compressed data
		move.w	d2,d3					; copy module header
		and.w	#$F000,d2				; high nybble contains number of total modules - 1
		rol.w	#4,d2					; move to low nybble
		and.w	#$0FFF,d3				; get size of the last module
		seq.b	d3					; d3 = 0 if last module size is non-zero, -1 otherwise
		add.b	d3,d2					; reduce number of modules if the last module's size is zero

		addq.b	#1,d2					; make module count 1-based
		move.b	d2,(v_plc_modules).w			; get number of modules to decompress
		; begin decompressing first module...

; ---------------------------------------------------------------------------
; Decompress a single module and queue it for DMA
; ---------------------------------------------------------------------------

.decompressAndQueueDMA:
		move.w	(v_plc_bufferptr).w,(Kos_decomp_destination).w ; set decompression buffer
		move.w	#1,(Kos_decomp_queue_count).w		; add module to decompression queue

.decompress:
		bsr.w	Process_Kos_Queue			; decompress module to buffer
		tst.w	(Kos_decomp_queue_count).w		; has decompression finished?
		bne.s	.return					; if not, branch

		movea.w	(v_plc_bufferptr).w,a0			; a0 = source
		move.w	(Kos_decomp_destination).w,d3		; d3 = end of buffer
		sub.w	a0,d3					; d3 = size of decompressed module
		add.w	d3,(v_plc_bufferptr).w			; adjust decompression buffer pointer
		move.l	a0,d1					; d1 = source address
		andi.l	#$FFFFFF,d1				; mask to 24-bit address
		move.w	(v_plc_vramaddr).w,d2			; d2 = destination VRAM address
		add.w	d3,(v_plc_vramaddr).w			; adjust destination VRAM address
		lsr.w	#1,d3					; d3 = DMA transfer length (transfer size / 2)

		move.w	sr,-(sp)				; remember interrupt state
		disable_ints					; need to disable interrupts while accessing DMA queue
		jsr	(QueueDMATransfer).l			; queue decompressed art to be DMA'd
		move.w	(sp)+,sr				; restore previous interrupt state

		subq.b	#1,(v_plc_modules).w			; decrement number of remaining modules
		bne.s	.return					; if this is a multi-module asset and more modules are left to do, branch
		; all modules for this entry are completed, go to next PLC entry...

; ---------------------------------------------------------------------------
; When a single PLC entry (with all modules) has been fully decompressed
; ---------------------------------------------------------------------------

.entryCompleted:
		; Shift the whole PLC queue 6 bytes to the left
		lea	(v_plc_buffer).w,a0			; load PLC process list
		moveq	#(v_plc_buffer_only_end-v_plc_buffer-plc_slot_size)/4-1,d0 ; set size of list
	.loop:	move.l	plc_slot_size(a0),(a0)+			; shift contents of PLC buffer up 6 bytes
		dbf	d0,.loop				; repeat until done

		; Properly 'POP' last entry
		if (v_plc_buffer_only_end-v_plc_buffer-plc_slot_size)&2
			move.w	plc_slot_size(a0),(a0)		; pop trailing word of last entry
		endif
		clr.l	(v_plc_buffer_only_end-plc_slot_size+0).w ; clear art location of last entry
		clr.w	(v_plc_buffer_only_end-plc_slot_size+4).w ; clear VRAM dump location of last entry

		; Immediately execute the next PLC entry if it's small enough to fit into the buffer
		tst.l	(v_plc_buffer).w			; are more tasks in the PLC queue?
		beq.s	.return					; if not, branch
		tst.b	(v_vbla_routine).w			; has VBlank occurred?
		beq.s	.return					; if yes, branch
		movea.l	(v_plc_buffer).w,a0			; get art location of next entry from PLC queue
		move.w	(a0),d0					; get module header of art data
		move.w	#Art_Buffer_End,d1			; get end location of decompression buffer
		sub.w	(v_plc_bufferptr).w,d1			; d1 = remaining space in buffer
		cmp.w	d1,d0					; is remaining space in buffer big enough for the next entry?
		bge.s	.return					; if not, branch
		movea.w	(v_vdp_comm_buffer_slot).w,a0		; get current DMA queue length
		cmpa.w	#v_vdp_comm_buffer_slot,a0		; is DMA queue already full?
		bne.w	.getNewPLCEntry				; if not, immediately execute next PLC entry

.return:
		rts						; return
; End of function ExecutePLC

; ---------------------------------------------------------------------------
; Checks if V-int occurred in the middle of Kosinski queue processing
; and stores the location from which processing is to resume if it did
; ---------------------------------------------------------------------------

Set_Kos_Bookmark:
		tst.w	(Kos_decomp_queue_count).w
		bpl.s	.return	; branch if decompression wasn't in progress
		move.l	$42(sp),d0	; check address V-int is supposed to rte to
		cmpi.l	#Process_Kos_Queue_Main,d0
		blo.s	.return
		cmpi.l	#Process_Kos_Queue_Done,d0
		bhs.s	.return
		move.l	$42(sp),(Kos_decomp_bookmark).w
		move.l	#Backup_Kos_Registers,$42(sp)	; force V-int to rte here instead if needed

	.return:
		rts

; ---------------------------------------------------------------------------
; Processes the first entry in the Kosinski decompression queue
; ---------------------------------------------------------------------------

Process_Kos_Queue:
		tst.w	(Kos_decomp_queue_count).w
		beq.w	Process_Kos_Queue_Done
		bmi.w	Restore_Kos_Bookmark	; branch if decompression was interrupted by V-int

Process_Kos_Queue_Main:
		ori.w	#$8000,(Kos_decomp_queue_count).w	; set sign bit to signify decompression in progress
		movea.l	(v_plc_artptr).w,a0
		movea.w	(Kos_decomp_destination).w,a1

	if _KosPlus_LoopUnroll>0
		moveq	#(1<<_KosPlus_LoopUnroll)-1,d7
	endif
		moveq	#0,d2						; Flag as having no bits left.
		bra.s	.FetchNewCode
; ---------------------------------------------------------------------------
.FetchCodeLoop:
		; Code 1 (Uncompressed byte).
		move.b	(a0)+,(a1)+

.FetchNewCode:
		_KosPlus_ReadBit
		bcs.s	.FetchCodeLoop				; If code = 1, branch.

		; Codes 00 and 01.
		moveq	#-1,d5
		lea	(a1),a5
		_KosPlus_ReadBit
		bcs.s	.Code_01

		; Code 00 (Dictionary ref. short).
		move.b	(a0)+,d5					; d5 = displacement.
		adda.w	d5,a5
		; Always copy at least two bytes.
		move.b	(a5)+,(a1)+
		move.b	(a5)+,(a1)+
		_KosPlus_ReadBit
		bcc.s	.Copy_01
		move.b	(a5)+,(a1)+
		move.b	(a5)+,(a1)+

.Copy_01:
		_KosPlus_ReadBit
		bcc.s	.FetchNewCode
		move.b	(a5)+,(a1)+
		bra.s	.FetchNewCode
; ---------------------------------------------------------------------------
.Code_01:
		moveq	#0,d4						; d4 will contain copy count.
		; Code 01 (Dictionary ref. long / special).
		move.b	(a0)+,d4					; d4 = %HHHHHCCC.
		move.b	d4,d5						; d5 = %11111111 HHHHHCCC.
		lsl.w	#5,d5						; d5 = %111HHHHH CCC00000.
		move.b	(a0)+,d5					; d5 = %111HHHHH LLLLLLLL.
	if _KosPlus_LoopUnroll==3
		and.w	d7,d4					; d4 = %00000CCC.
	else
		andi.w	#7,d4
	endif
	if _KosPlus_LoopUnroll>0
		bne.s	.StreamCopy				; if CCC=0, branch.

		; special mode (extended counter)
		move.b	(a0)+,d4				; Read cnt
		beq.s	Process_Kos_Queue_EndReached		; If cnt=0, quit decompression.

		adda.w	d5,a5
		move.w	d4,d6
		not.w	d6
		and.w	d7,d6
		add.w	d6,d6
		lsr.w	#_KosPlus_LoopUnroll,d4
		jmp	.largecopy(pc,d6.w)
	else
		beq.s	.dolargecopy
	endif
; ---------------------------------------------------------------------------
.StreamCopy:
		adda.w	d5,a5
		move.b	(a5)+,(a1)+					; Do 1 extra copy (to compensate +1 to copy counter).
		add.w	d4,d4
		jmp	.mediumcopy-2(pc,d4.w)
; ---------------------------------------------------------------------------
	if _KosPlus_LoopUnroll==0
.dolargecopy:
		; special mode (extended counter)
		move.b	(a0)+,d4				; Read cnt
		beq.s	Process_Kos_Queue_EndReached		; If cnt=0, quit decompression.
		adda.w	d5,a5
	endif

.largecopy:
	rept (1<<_KosPlus_LoopUnroll)
		move.b	(a5)+,(a1)+
	endm
		dbra	d4,.largecopy

.mediumcopy:
	rept 8
		move.b	(a5)+,(a1)+
	endm
		bra.w	.FetchNewCode
; ===========================================================================

Process_Kos_Queue_EndReached:
		move.l	a0,(v_plc_artptr).w
		move.w	a1,(Kos_decomp_destination).w
		andi.w	#$7FFF,(Kos_decomp_queue_count).w	; clear decompression in progress bit
		subq.w	#1,(Kos_decomp_queue_count).w

Process_Kos_Queue_Done:
		rts
; ===========================================================================

Restore_Kos_Bookmark:
		movem.l	(Kos_decomp_stored_registers).w,d0/d2/d4-d7/a0-a1/a5
		move.l	(Kos_decomp_bookmark).w,-(sp)
		move.w	(Kos_decomp_stored_SR).w,-(sp)
		rte
; ===========================================================================

Backup_Kos_Registers:
		move	sr,(Kos_decomp_stored_SR).w
		movem.l	d0/d2/d4-d7/a0-a1/a5,(Kos_decomp_stored_registers).w
		rts
; ===========================================================================
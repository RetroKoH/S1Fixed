; ---------------------------------------------------------------------------
; Level Headers
; Now includes level layouts for a cleaner LevelDataLoad function -- KoH
;
; Slots exist for an "Act 4" for every zone for easy implementation (Note that SBZ3 is LZ4 internally)
; ---------------------------------------------------------------------------

; ---------------------------------------------------------------------------
; Level header macro
; pal MUST be in parentheses because of how the pal ID is calculated w/ DynamicPalettes
; ---------------------------------------------------------------------------
lhead:	macro plc1,lvlgfx,plc2,sixteen,chunks,pal,layout
	dc.l (plc1<<24)+lvlgfx
	dc.l (plc2<<24)+sixteen
	dc.l chunks
	dc.l ((pal)<<24)+layout
	endm
	
; ---------------------------------------------------------------------------
; New macro to choose level art and mappings based on DynamicArt mod
;
; Clownacy Level Art Loading
; 1st PLC, level gfx, 2nd PLC, 16x16 data, 128x128 data, palette, layout
; ---------------------------------------------------------------------------
acthead: macro zone,act,pal,layout
	if DynamicArt
		lhead plcid_{"zone"},ArtKosP_{"act"},plcid_{"zone"}2,Blk16_{"act"},Blk128_{"act"},pal,layout		; dynamic per-act header
	else
		lhead plcid_{"zone"},ArtKosP_{"zone"},plcid_{"zone"}2,Blk16_{"zone"},Blk128_{"zone"},pal,layout		; standard per-zone header
	endif
	endm

; Special macro from SBZ3
sbz3head: macro
	if DynamicArt
		lhead plcid_LZ,ArtKosP_SBZ3,plcid_LZ2,Blk16_SBZ3,Blk128_SBZ3,palid_SBZ3,Level_SBZ3		; Dynamic art always calls new SBZ3 art
	else
		if NewSBZ3LevelArt
			lhead plcid_SBZ3,ArtKosP_SBZ3,plcid_SBZ3_2,Blk16_SBZ3,Blk128_SBZ3,palid_SBZ3,Level_SBZ3		; optional new art
		else
			acthead LZ,LZ,palid_SBZ3,Level_SBZ3															; standard LZ art
		endif
	endif
	endm

LevelHeaders:
				; "zone"		; pal
						; "gfx"									; layout
	acthead		GHZ,	GHZ,	palid_GHZ,						Level_GHZ1	; Green Hill 1 (0)
	acthead		GHZ,	GHZ2,	palid_GHZ+DynamicPalettes,		Level_GHZ2	; Green Hill 2 (1)
	acthead		GHZ,	GHZ3,	palid_GHZ+(2*DynamicPalettes),	Level_GHZ3	; Green Hill 3 (2)
	acthead		GHZ,	GHZ,	palid_GHZ,						Level_GHZ1	; Green Hill 4 (3) -- Unused; Uses Act 1

	acthead		LZ,		LZ,		palid_LZ,						Level_LZ1	; Labyrinth 1 (4)
	acthead		LZ,		LZ2,	palid_LZ+DynamicPalettes,		Level_LZ2	; Labyrinth 2 (5)
	acthead		LZ,		LZ3,	palid_LZ+(2*DynamicPalettes),	Level_LZ3	; Labyrinth 3 (6)
	sbz3head																; Scrap Brain 3 (7) -- Technically LZ4

	acthead		MZ,		MZ,		palid_MZ,						Level_MZ1	; Marble 1 (8)
	acthead		MZ,		MZ2,	palid_MZ+DynamicPalettes,		Level_MZ2	; Marble 2 (9)
	acthead		MZ,		MZ3,	palid_MZ+(2*DynamicPalettes),	Level_MZ3	; Marble 3 ($A)
	acthead		MZ,		MZ,		palid_MZ,						Level_MZ1	; Marble 4 ($B) -- Unused; Uses Act 1
	
	acthead		SLZ,	SLZ, 	palid_SLZ,						Level_SLZ1	; Star Light 1 ($C)
	acthead		SLZ,	SLZ2,	palid_SLZ+DynamicPalettes,		Level_SLZ2	; Star Light 2 ($D)
	acthead		SLZ,	SLZ3,	palid_SLZ+(2*DynamicPalettes),	Level_SLZ3	; Star Light 3 ($E)
	acthead		SLZ,	SLZ,	palid_SLZ,						Level_SLZ1	; Star Light 4 ($F) -- Unused; Uses Act 1

	acthead		SYZ,	SYZ,	palid_SYZ,						Level_SYZ1	; Spring Yard 1 ($10)
	acthead		SYZ,	SYZ2,	palid_SYZ+DynamicPalettes,		Level_SYZ2	; Spring Yard 2 ($11)
	acthead		SYZ,	SYZ3,	palid_SYZ+(2*DynamicPalettes),	Level_SYZ3	; Spring Yard 3 ($12)
	acthead		SYZ,	SYZ,	palid_SYZ,						Level_SYZ1	; Spring Yard 4 ($13) -- Unused; Uses Act 1

	acthead		SBZ,	SBZ,	palid_SBZ1,						Level_SBZ1	; Scrap Brain 1 ($14)
	acthead		SBZ,	SBZ2,	palid_SBZ2,						Level_SBZ2	; Scrap Brain 2 ($15)
	acthead		SBZ,	FZ,		palid_SBZ2,						Level_SBZ2	; Final Zone ($16) -- Shares layout with SBZ2
	acthead		SBZ,	SBZ,	palid_SBZ1,						Level_SBZ1	; Scrap Brain 4 ($17) -- Unused; Uses Act 1

	zonewarning LevelHeaders,$40

; This offset is now calculated automatically, instead of manually (Used in GM_Ending)
End_Header:	equ *-LevelHeaders	; $180
	lhead	0,	ArtKosP_GHZ,	0,	Blk16_GHZ,	Blk128_GHZ,	palid_Ending,	Level_End	; Ending ($18)

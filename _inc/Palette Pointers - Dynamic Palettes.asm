; ---------------------------------------------------------------------------
; Palette pointers - Dynamic Level Palettes
; ---------------------------------------------------------------------------

makePalEntry:	macro paletteLabel,paletteRAMaddress,{INTLABEL}
__LABEL__:	label	(*-Pal_Index)/8
		dc.l paletteLabel
		dc.w paletteRAMaddress,(paletteLabel_end-paletteLabel)/4-1
		endm
; ---------------------------------------------------------------------------

Pal_Index:

; Id								Palette label,	RAM location
; NOTE: Palette size is calculated dynamically using an end marker made by bincludeEndMarker
	if ~~FadeInSEGA
palid_SegaBG:		makePalEntry	Pal_SegaBG,		v_palette_line_1
	endif

palid_Title:		makePalEntry	Pal_Title,		v_palette_line_1	; RetroKoH Title Screen Adjustment
palid_LevelSel:		makePalEntry	Pal_LevelSel,	v_palette_line_1
palid_Sonic:		makePalEntry	Pal_Sonic,		v_palette_line_1

Pal_Levels:
	; RetroKoH Dynamic Palette Pointers
palid_GHZ:			makePalEntry	Pal_GHZ, 		v_palette_line_2
palid_GHZ2:			makePalEntry	Pal_GHZ, 		v_palette_line_2
palid_GHZ3:			makePalEntry	Pal_GHZ, 		v_palette_line_2
palid_LZ:			makePalEntry	Pal_LZ, 		v_palette_line_2
palid_LZ2:			makePalEntry	Pal_LZ, 		v_palette_line_2
palid_LZ3:			makePalEntry	Pal_LZ, 		v_palette_line_2
palid_MZ:			makePalEntry	Pal_MZ, 		v_palette_line_2
palid_MZ2:			makePalEntry	Pal_MZ, 		v_palette_line_2
palid_MZ3:			makePalEntry	Pal_MZ, 		v_palette_line_2
palid_SLZ:			makePalEntry	Pal_SLZ,		v_palette_line_2
palid_SLZ2:			makePalEntry	Pal_SLZ,		v_palette_line_2
palid_SLZ3:			makePalEntry	Pal_SLZ,		v_palette_line_2
palid_SYZ:			makePalEntry	Pal_SYZ,		v_palette_line_2
palid_SYZ2:			makePalEntry	Pal_SYZ,		v_palette_line_2
palid_SYZ3:			makePalEntry	Pal_SYZ,		v_palette_line_2
	; Dynamic Palette Pointers End
palid_SBZ1:			makePalEntry	Pal_SBZ1, 		v_palette_line_2

palid_Special:		makePalEntry	Pal_Special, 	v_palette_line_1

	; RetroKoH Dynamic Palette Pointers
palid_LZWater:		makePalEntry	Pal_LZWater, 	v_palette_line_1
palid_LZ2Water:		makePalEntry	Pal_LZWater, 	v_palette_line_1
palid_LZ3Water:		makePalEntry	Pal_LZWater, 	v_palette_line_1
	; Dynamic Palette Pointers End

palid_SBZ3:			makePalEntry	Pal_SBZ3, 		v_palette_line_2
palid_SBZ3Water:	makePalEntry	Pal_SBZ3Water, 	v_palette_line_1
palid_SBZ2:			makePalEntry	Pal_SBZ2, 		v_palette_line_2

	; RetroKoH Dynamic Palette Pointers
palid_LZSonWater:	makePalEntry	Pal_LZSonWater,	v_palette_line_1
palid_LZ2SonWater:	makePalEntry	Pal_LZSonWater,	v_palette_line_1
palid_LZ3SonWater:	makePalEntry	Pal_LZSonWater,	v_palette_line_1
	; Dynamic Palette Pointers End

palid_SBZ3SonWat:	makePalEntry	Pal_SBZ3SonWat,	v_palette_line_1
palid_SSResult:		makePalEntry	Pal_SSResult, 	v_palette_line_1
palid_Continue:		makePalEntry	Pal_Continue, 	v_palette_line_1
palid_Ending:		makePalEntry	Pal_Ending, 	v_palette_line_1

	if NewLevelSelect
palid_LevSelIcon:	makePalEntry	Pal_LevSelIcons,	v_palette_line_3
	endif
	even

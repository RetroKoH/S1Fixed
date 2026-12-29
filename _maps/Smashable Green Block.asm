; ---------------------------------------------------------------------------
; Sprite mappings - smashable green block (MZ)
; ---------------------------------------------------------------------------
Map_Smab:	mappingsTable
	mappingsTableEntry.w	.solid
	mappingsTableEntry.w	.fragmented

.solid:	spriteHeader
	spritePiece	-$10, -$10, 4, 2, 0, 0, 0, 0, 0	; two fragments, arranged vertically
	spritePiece	-$10, 0, 4, 2, 0, 0, 0, 0, 0
.solid_End

.fragmented:	spriteHeader
	spritePiece	-$10, -$10, 2, 2, 0, 0, 0, 0, 1 ; four fragments
	spritePiece	-$10, 0, 2, 2, 0, 0, 0, 0, 1
	spritePiece	0, -$10, 2, 2, 0, 0, 0, 0, 1
	spritePiece	0, 0, 2, 2, 0, 0, 0, 0, 1
.fragmented_End

	even

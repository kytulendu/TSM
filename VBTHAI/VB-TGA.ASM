Page	60,132
;============================================================================
;
;	Module	: VB-TGA.ASM
;	Purpose : Provide Video Graphics Routines
;
;	Written by	: Supoat Satirapiputkun
;
;============================================================================

;============================================================================
;
;	Define Constants for HGC
;
;============================================================================
HGC_MAX_SCAN_LINE	= 350-8		;Scan line = 18 row * 19 height
HGC_SCAN_LINE_SIZE	= (720/8)	;Byte
HGC_GRAPHIC_SEGMENT	= 0B000h

HGC_CHAR_HEIGHT		= 19		;Scan line
HGC_UNDERLINE_LINE	= 16		;Scan line
HGC_DUNDERLINE_LINE	= 18		;Scan line
HGC_SUBSCRIPT_POSITION	= 7		;Scan line

HGC_REVERSE_COLOR	= 0FFh		;make reverse
HGC_CURSOR_COLOR	= 0FFh		;make reverse

HGC_TEXT_BG_ATTR	= 00h
HGC_TEXT_FG_ATTR	= 07h

font_sub_position	db	HGC_SUBSCRIPT_POSITION
font_script_ptr		dw	fcsc_font


font_size_table label	word
		; 0 = 10 cpi (pica)
		db	9		; font dot width
		dw	fc10_font	; font table
		db	0		; dummy

		; 1 = 12 cpi (elite)
		db	8		; font dot width
		dw	fc12_font	; font table
		db	0		; dummy

		; 2 = 17 cpi (condense)
		db	6		; font dot width
		dw	fc17_font	; font table
		db	0		; dummy

		; 3 = 20 cpi (condense+elite)
		db	5		; font dot width
		dw	fc17_font	; font table
		db	0		; dummy

		; 4 = 15 cpi
		db	7		; font dot width
		dw	fc17_font	; font table
		db	0		; dummy

		; 5 = 15 cpi
		db	7		; font dot width
		dw	fc17_font	; font table
		db	0		; dummy

		; 6 = 15 cpi
		db	7		; font dot width
		dw	fc17_font	; font table
		db	0		; dummy

		; 7 = 15 cpi
		db	7		; font dot width
		dw	fc17_font	; font table
		db	0		; dummy

		; 8 = 15 cpi
		db	7		; font dot width
		dw	fc17_font	; font table
		db	0		; dummy

;row_table_tga	label	word
;		dw	offset row_0
;		dw	offset row_0+2*CHAR_HEIGHT*1		;row_1
;		dw	offset row_0+2*CHAR_HEIGHT*2		;row_2
;		dw	offset row_0+2*CHAR_HEIGHT*3		;row_3
;		dw	offset row_0+2*CHAR_HEIGHT*4		;row_4
;		dw	offset row_0+2*CHAR_HEIGHT*5		;row_5
;		dw	offset row_0+2*CHAR_HEIGHT*6		;row_6
;		dw	offset row_0+2*CHAR_HEIGHT*7		;row_7
;		dw	offset row_0+2*CHAR_HEIGHT*8		;row_8
;		dw	offset row_0+2*CHAR_HEIGHT*9		;row_9
;		dw	offset row_0+2*CHAR_HEIGHT*10		;row_10
;		dw	offset row_0+2*CHAR_HEIGHT*11		;row_11
;		dw	offset row_0+2*CHAR_HEIGHT*12		;row_12
;		dw	offset row_0+2*CHAR_HEIGHT*13		;row_13
;		dw	offset row_0+2*CHAR_HEIGHT*14		;row_14
;		dw	offset row_0+2*CHAR_HEIGHT*15		;row_15
;		dw	offset row_0+2*CHAR_HEIGHT*16		;row_16
;		dw	offset row_0+2*CHAR_HEIGHT*17		;row_17
;		dw	offset row_0+2*CHAR_HEIGHT*17		;row_18
;		dw	offset row_0+2*CHAR_HEIGHT*17		;row_19
;		dw	offset row_0+2*CHAR_HEIGHT*17		;row_20
;		dw	offset row_0+2*CHAR_HEIGHT*17		;row_21
;		dw	offset row_0+2*CHAR_HEIGHT*17		;row_22
;		dw	offset row_0+2*CHAR_HEIGHT*17		;row_23
;		dw	offset row_0+2*CHAR_HEIGHT*17		;row_24

scan_line_table_hgc	label	word
row_0	label	word
;ROW_0	LABEL	WORD	; SCAN LINE NO.1

	dw	00000H,02000H,04000H,06000H
	dw	0005AH,0205AH,0405AH,0605AH
	dw	000B4H,020B4H,040B4H,060B4H
	dw	0010EH,0210EH

;ROW_1	LABEL	WORD	; SCAN LINE NO.2

	dw	0410EH,0610EH,00168H,02168H
	dw	04168H,06168H,001C2H,021C2H
	dw	041C2H,061C2H,0021CH,0221CH
	dw	0421CH,0621CH

;ROW_2	LABEL	WORD	; SCAN LINE NO.3

	dw	00276H,02276H,04276H,06276H
	dw	002D0H,022D0H,042D0H,062D0H
	dw	0032AH,0232AH,0432AH,0632AH
	dw	00384H,02384H

;ROW_3	LABEL	WORD	; SCAN LINE NO.4

	dw	04384H,06384H,003DEH,023DEH
	dw	043DEH,063DEH,00438H,02438H
	dw	04438H,06438H,00492H,02492H
	dw	04492H,06492H

;ROW_4	LABEL	WORD	; SCAN LINE NO.5

	dw	004ECH,024ECH,044ECH,064ECH
	dw	00546H,02546H,04546H,06546H
	dw	005A0H,025A0H,045A0H,065A0H
	dw	005FAH,025FAH

;ROW_5	LABEL	WORD	; SCAN LINE NO.6

	dw	045FAH,065FAH,00654H,02654H
	dw	04654H,06654H,006AEH,026AEH
	dw	046AEH,066AEH,00708H,02708H
	dw	04708H,06708H

;ROW_6	LABEL	WORD	; SCAN LINE NO.7

	dw	00762H,02762H,04762H,06762H
	dw	007BCH,027BCH,047BCH,067BCH
	dw	00816H,02816H,04816H,06816H
	dw	00870H,02870H

;ROW_7	LABEL	WORD	; SCAN LINE NO.8

	dw	04870H,06870H,008CAH,028CAH
	dw	048CAH,068CAH,00924H,02924H
	dw	04924H,06924H,0097EH,0297EH
	dw	0497EH,0697EH

;ROW_8	LABEL	WORD	; SCAN LINE NO.9

	dw	009D8H,029D8H,049D8H,069D8H
	dw	00A32H,02A32H,04A32H,06A32H
	dw	00A8CH,02A8CH,04A8CH,06A8CH
	dw	00AE6H,02AE6H

;ROW_9	LABEL	WORD	; SCAN LINE NO.10

	dw	04AE6H,06AE6H,00B40H,02B40H
	dw	04B40H,06B40H,00B9AH,02B9AH
	dw	04B9AH,06B9AH,00BF4H,02BF4H
	dw	04BF4H,06BF4H

;ROW_10 LABEL	WORD	; SCAN LINE NO.11

	dw	00C4EH,02C4EH,04C4EH,06C4EH
	dw	00CA8H,02CA8H,04CA8H,06CA8H
	dw	00D02H,02D02H,04D02H,06D02H
	dw	00D5CH,02D5CH

;ROW_11 LABEL	WORD	; SCAN LINE NO.12

	dw	04D5CH,06D5CH,00DB6H,02DB6H
	dw	04DB6H,06DB6H,00E10H,02E10H
	dw	04E10H,06E10H,00E6AH,02E6AH
	dw	04E6AH,06E6AH

;ROW_12 LABEL	WORD	; SCAN LINE NO.13

	dw	00EC4H,02EC4H,04EC4H,06EC4H
	dw	00F1EH,02F1EH,04F1EH,06F1EH
	dw	00F78H,02F78H,04F78H,06F78H
	dw	00FD2H,02FD2H

;ROW_13 LABEL	WORD	; SCAN LINE NO.14

	dw	04FD2H,06FD2H,0102CH,0302CH
	dw	0502CH,0702CH,01086H,03086H
	dw	05086H,07086H,010E0H,030E0H
	dw	050E0H,070E0H

;ROW_14 LABEL	WORD	; SCAN LINE NO.15

	dw	0113AH,0313AH,0513AH,0713AH
	dw	01194H,03194H,05194H,07194H
	dw	011EEH,031EEH,051EEH,071EEH
	dw	01248H,03248H

;ROW_15 LABEL	WORD	; SCAN LINE NO.16

	dw	05248H,07248H,012A2H,032A2H
	dw	052A2H,072A2H,012FCH,032FCH
	dw	052FCH,072FCH,01356H,03356H
	dw	05356H,07356H

;ROW_16 LABEL	WORD	; SCAN LINE NO.17

	dw	013B0H,033B0H,053B0H,073B0H
	dw	0140AH,0340AH,0540AH,0740AH
	dw	01464H,03464H,05464H,07464H
	dw	014BEH,034BEH

;ROW_17 LABEL	WORD	; SCAN LINE NO.18

	dw	054BEH,074BEH,01518H,03518H
	dw	05518H,07518H,01572H,03572H
	dw	05572H,07572H,015CCH,035CCH
	dw	055CCH,075CCH

;ROW_18 LABEL	WORD	; SCAN LINE NO.19

	dw	01626H,03626H,05626H,07626H
	dw	01680H,03680H,05680H,07680H
	dw	016DAH,036DAH,056DAH,076DAH
	dw	01734H,03734H

;ROW_19 LABEL	WORD	; SCAN LINE NO.20

	dw	05734H,07734H,0178EH,0378EH
	dw	0578EH,0778EH,017E8H,037E8H
	dw	057E8H,077E8H,01842H,03842H
	dw	05842H,07842H

;ROW_20 LABEL	WORD	; SCAN LINE NO.21

	dw	0189CH,0389CH,0589CH,0789CH
	dw	018F6H,038F6H,058F6H,078F6H
	dw	01950H,03950H,05950H,07950H
	dw	019AAH,039AAH

;ROW_21 LABEL	WORD	; SCAN LINE NO.22

	dw	059AAH,079AAH,01A04H,03A04H
	dw	05A04H,07A04H,01A5EH,03A5EH
	dw	05A5EH,07A5EH,01AB8H,03AB8H
	dw	05AB8H,07AB8H

;ROW_22 LABEL	WORD	; SCAN LINE NO.23

	dw	01B12H,03B12H,05B12H,07B12H
	dw	01B6CH,03B6CH,05B6CH,07B6CH
	dw	01BC6H,03BC6H,05BC6H,07BC6H
	dw	01C20H,03C20H

;ROW_23 LABEL	WORD	; SCAN LINE NO.24

	dw	05C20H,07C20H,01C7AH,03C7AH
	dw	05C7AH,07C7AH,01CD4H,03CD4H
	dw	05CD4H,07CD4H,01D2EH,03D2EH
	dw	05D2EH,07D2EH

ROW_24 LABEL	WORD	; SCAN LINE NO.25

	dw	01D88H,03D88H,05D88H,07D88H
	dw	01DE2H,03DE2H,05DE2H,07DE2H
	dw	01E3CH,03E3CH,05E3CH,07E3CH
	dw	01E96H,03E96H,05E96H,07E96H


;============================================================================
;
; font_width_mask_table for get bit mask of dot width
;
font_width_mask_table	label	word
		dw	font_width_x		;width = 0  invalid
		dw	font_width_x		;width = 1  invalid
		dw	font_width_x		;width = 2  invalid
		dw	font_width_x		;width = 3  invalid
		dw	font_width_4
		dw	font_width_5
		dw	font_width_6
		dw	font_width_7
		dw	font_width_8
		dw	font_width_9
		dw	font_width_10
		dw	font_width_x		;width = 11 invalid
		dw	font_width_12
		dw	font_width_x		;width = 13 invalid
		dw	font_width_14
		dw	font_width_x		;width = 15 invalid
		dw	font_width_16
		dw	font_width_x		;width = 17 invalid
		dw	font_width_18

font_width_x	label	word			;for invalid size
font_width_4	label	word
		db	1,11110000b,00000000b,00000000b,00000000b ;0 dot
FONT_WIDTH_SIZE	= $ - offset font_width_4
		db	1,01111000b,00000000b,00000000b,00000000b ;1 dot
		db	1,00111100b,00000000b,00000000b,00000000b ;2 dot
		db	1,00011110b,00000000b,00000000b,00000000b ;3 dot
		db	1,00001111b,00000000b,00000000b,00000000b ;4 dot
		db	2,00000111b,10000000b,00000000b,00000000b ;5 dot
		db	2,00000011b,11000000b,00000000b,00000000b ;6 dot
		db	2,00000001b,11100000b,00000000b,00000000b ;7 dot

font_width_5	label	word
		db	1,11111000b,00000000b,00000000b,00000000b ;0 dot
		db	1,01111100b,00000000b,00000000b,00000000b ;1 dot
		db	1,00111110b,00000000b,00000000b,00000000b ;2 dot
		db	1,00011111b,00000000b,00000000b,00000000b ;3 dot
		db	2,00001111b,10000000b,00000000b,00000000b ;4 dot
		db	2,00000111b,11000000b,00000000b,00000000b ;5 dot
		db	2,00000011b,11100000b,00000000b,00000000b ;6 dot
		db	2,00000001b,11110000b,00000000b,00000000b ;7 dot

font_width_6	label	word
		db	1,11111100b,00000000b,00000000b,00000000b ;0 dot
		db	1,01111110b,00000000b,00000000b,00000000b ;1 dot
		db	1,00111111b,00000000b,00000000b,00000000b ;2 dot
		db	2,00011111b,10000000b,00000000b,00000000b ;3 dot
		db	2,00001111b,11000000b,00000000b,00000000b ;4 dot
		db	2,00000111b,11100000b,00000000b,00000000b ;5 dot
		db	2,00000011b,11110000b,00000000b,00000000b ;6 dot
		db	2,00000001b,11111000b,00000000b,00000000b ;7 dot

font_width_7	label	word
		db	1,11111110b,00000000b,00000000b,00000000b ;0 dot
		db	1,01111111b,00000000b,00000000b,00000000b ;1 dot
		db	2,00111111b,10000000b,00000000b,00000000b ;2 dot
		db	2,00011111b,11000000b,00000000b,00000000b ;3 dot
		db	2,00001111b,11100000b,00000000b,00000000b ;4 dot
		db	2,00000111b,11110000b,00000000b,00000000b ;5 dot
		db	2,00000011b,11111000b,00000000b,00000000b ;6 dot
		db	2,00000001b,11111100b,00000000b,00000000b ;7 dot

font_width_8	label	word
		db	1,11111111b,00000000b,00000000b,00000000b ;0 dot
		db	2,01111111b,10000000b,00000000b,00000000b ;1 dot
		db	2,00111111b,11000000b,00000000b,00000000b ;2 dot
		db	2,00011111b,11100000b,00000000b,00000000b ;3 dot
		db	2,00001111b,11110000b,00000000b,00000000b ;4 dot
		db	2,00000111b,11111000b,00000000b,00000000b ;5 dot
		db	2,00000011b,11111100b,00000000b,00000000b ;6 dot
		db	2,00000001b,11111110b,00000000b,00000000b ;7 dot

font_width_9	label	word
		db	2,11111111b,10000000b,00000000b,00000000b ;0 dot
		db	2,01111111b,11000000b,00000000b,00000000b ;1 dot
		db	2,00111111b,11100000b,00000000b,00000000b ;2 dot
		db	2,00011111b,11110000b,00000000b,00000000b ;3 dot
		db	2,00001111b,11111000b,00000000b,00000000b ;4 dot
		db	2,00000111b,11111100b,00000000b,00000000b ;5 dot
		db	2,00000011b,11111110b,00000000b,00000000b ;6 dot
		db	2,00000001b,11111111b,00000000b,00000000b ;7 dot

font_width_10	label	word
		db	2,11111111b,11000000b,00000000b,00000000b ;0 dot
		db	2,01111111b,11100000b,00000000b,00000000b ;1 dot
		db	2,00111111b,11110000b,00000000b,00000000b ;2 dot
		db	2,00011111b,11111000b,00000000b,00000000b ;3 dot
		db	2,00001111b,11111100b,00000000b,00000000b ;4 dot
		db	2,00000111b,11111110b,00000000b,00000000b ;5 dot
		db	2,00000011b,11111111b,00000000b,00000000b ;6 dot
		db	3,00000001b,11111111b,10000000b,00000000b ;7 dot

font_width_12	label	word
		db	2,11111111b,11110000b,00000000b,00000000b ;0 dot
		db	2,01111111b,11111000b,00000000b,00000000b ;1 dot
		db	2,00111111b,11111100b,00000000b,00000000b ;2 dot
		db	2,00011111b,11111110b,00000000b,00000000b ;3 dot
		db	2,00001111b,11111111b,00000000b,00000000b ;4 dot
		db	3,00000111b,11111111b,10000000b,00000000b ;5 dot
		db	3,00000011b,11111111b,11000000b,00000000b ;6 dot
		db	3,00000001b,11111111b,11100000b,00000000b ;7 dot

font_width_14	label	word
		db	2,11111111b,11111100b,00000000b,00000000b ;0 dot
		db	2,01111111b,11111110b,00000000b,00000000b ;1 dot
		db	2,00111111b,11111111b,00000000b,00000000b ;2 dot
		db	3,00011111b,11111111b,10000000b,00000000b ;3 dot
		db	3,00001111b,11111111b,11000000b,00000000b ;4 dot
		db	3,00000111b,11111111b,11100000b,00000000b ;5 dot
		db	3,00000011b,11111111b,11110000b,00000000b ;6 dot
		db	3,00000001b,11111111b,11111000b,00000000b ;7 dot

font_width_16	label	word
		db	2,11111111b,11111111b,00000000b,00000000b ;0 dot
		db	3,01111111b,11111111b,10000000b,00000000b ;1 dot
		db	3,00111111b,11111111b,11000000b,00000000b ;2 dot
		db	3,00011111b,11111111b,11100000b,00000000b ;3 dot
		db	3,00001111b,11111111b,11110000b,00000000b ;4 dot
		db	3,00000111b,11111111b,11111000b,00000000b ;5 dot
		db	3,00000011b,11111111b,11111100b,00000000b ;6 dot
		db	3,00000001b,11111111b,11111110b,00000000b ;7 dot

font_width_18	label	word
		db	3,11111111b,11111111b,11000000b,00000000b ;0 dot
		db	3,01111111b,11111111b,11100000b,00000000b ;1 dot
		db	3,00111111b,11111111b,11110000b,00000000b ;2 dot
		db	3,00011111b,11111111b,11111000b,00000000b ;3 dot
		db	3,00001111b,11111111b,11111100b,00000000b ;4 dot
		db	3,00000111b,11111111b,11111110b,00000000b ;5 dot
		db	3,00000011b,11111111b,11111111b,00000000b ;6 dot
		db	4,00000001b,11111111b,11111111b,10000000b ;7 dot


;============================================================================
;
; bit_map_table for generate enlarge font from normal font
;
bit_map_table	label	byte
		db	00000000b		;double dot for 0
		db	00000011b		;double dot for 1
		db	00001100b		;double dot for 2
		db	00001111b		;double dot for 3
		db	00110000b		;double dot for 4
		db	00110011b		;double dot for 5
		db	00111100b		;double dot for 6
		db	00111111b		;double dot for 7
		db	11000000b		;double dot for 8
		db	11000011b		;double dot for 9
		db	11001100b		;double dot for A
		db	11001111b		;double dot for B
		db	11110000b		;double dot for C
		db	11110011b		;double dot for D
		db	11111100b		;double dot for E
		db	11111111b		;double dot for F


cursor_table	label	word
		dw	cursor_0
		dw	cursor_1
		dw	cursor_2
		dw	cursor_3
		dw	cursor_4
		dw	cursor_5
		dw	cursor_6
		dw	cursor_7

cursor_0	label	word
	db	1	; byte width
	db	00000000b,00000000b	; **..**..........  0
	db	00000000b,00000000b	; **..**..........  1
	db	00110000b,00000000b	; .****...........  2
	db	00110000b,00000000b	; .****...........  3
	db	00110000b,00000000b	; ..**............  4
	db	00110000b,00000000b	; ..**............  5
	db	00110000b,00000000b	; ..**............  6
	db	00110000b,00000000b	; ..**............  7
	db	00110000b,00000000b	; ..**............  8
	db	00110000b,00000000b	; ..**............  9
	db	00110000b,00000000b	; ..**............  10
	db	00110000b,00000000b	; ..**............  11
	db	00110000b,00000000b	; ..**............  12
	db	00110000b,00000000b	; ..**............  13
	db	00110000b,00000000b	; ..**............  14
	db	00110000b,00000000b	; ..**............  15
	db	00110000b,00000000b	; ..**............  16
	db	00000000b,00000000b	; ..**............  17
	db	00000000b,00000000b	; ..**............  18

cursor_1	label	word
	db	1	; byte width
	db	00000000b,00000000b	; .**..**.........  0
	db	00000000b,00000000b	; .**..**.........  1
	db	00011000b,00000000b	; ..****..........  2
	db	00011000b,00000000b	; ..****..........  3
	db	00011000b,00000000b	; ...**...........  4
	db	00011000b,00000000b	; ...**...........  5
	db	00011000b,00000000b	; ...**...........  6
	db	00011000b,00000000b	; ...**...........  7
	db	00011000b,00000000b	; ...**...........  8
	db	00011000b,00000000b	; ...**...........  9
	db	00011000b,00000000b	; ...**...........  10
	db	00011000b,00000000b	; ...**...........  11
	db	00011000b,00000000b	; ...**...........  12
	db	00011000b,00000000b	; ...**...........  13
	db	00011000b,00000000b	; ...**...........  14
	db	00011000b,00000000b	; ...**...........  15
	db	00011000b,00000000b	; ...**...........  16
	db	00000000b,00000000b	; ...**...........  17
	db	00000000b,00000000b	; ...**...........  18

cursor_2	label	word
	db	1	; byte width
	db	00000000b,00000000b	; ..**..**........  0
	db	00000000b,00000000b	; ..**..**........  1
	db	00001100b,00000000b	; ...****.........  2
	db	00001100b,00000000b	; ...****.........  3
	db	00001100b,00000000b	; ....**..........  4
	db	00001100b,00000000b	; ....**..........  5
	db	00001100b,00000000b	; ....**..........  6
	db	00001100b,00000000b	; ....**..........  7
	db	00001100b,00000000b	; ....**..........  8
	db	00001100b,00000000b	; ....**..........  9
	db	00001100b,00000000b	; ....**..........  10
	db	00001100b,00000000b	; ....**..........  11
	db	00001100b,00000000b	; ....**..........  12
	db	00001100b,00000000b	; ....**..........  13
	db	00001100b,00000000b	; ....**..........  14
	db	00001100b,00000000b	; ....**..........  15
	db	00001100b,00000000b	; ....**..........  16
	db	00000000b,00000000b	; ....**..........  17
	db	00000000b,00000000b	; ....**..........  18

cursor_3	label	word
	db	2	; byte width
	db	00000000b,00000000b	; ...**..**.......  0
	db	00000000b,00000000b	; ...**..**.......  1
	db	00000110b,00000000b	; ....****........  2
	db	00000110b,00000000b	; ....****........  3
	db	00000110b,00000000b	; .....**.........  4
	db	00000110b,00000000b	; .....**.........  5
	db	00000110b,00000000b	; .....**.........  6
	db	00000110b,00000000b	; .....**.........  7
	db	00000110b,00000000b	; .....**.........  8
	db	00000110b,00000000b	; .....**.........  9
	db	00000110b,00000000b	; .....**.........  10
	db	00000110b,00000000b	; .....**.........  11
	db	00000110b,00000000b	; .....**.........  12
	db	00000110b,00000000b	; .....**.........  13
	db	00000110b,00000000b	; .....**.........  14
	db	00000110b,00000000b	; .....**.........  15
	db	00000110b,00000000b	; .....**.........  16
	db	00000000b,00000000b	; .....**.........  17
	db	00000000b,00000000b	; .....**.........  18

cursor_4	label	word
	db	2	; byte width
	db	00000000b,00000000b	; ....**..**......  0
	db	00000000b,00000000b	; ....**..**......  1
	db	00000011b,00000000b	; .....****.......  2
	db	00000011b,00000000b	; .....****.......  3
	db	00000011b,00000000b	; ......**........  4
	db	00000011b,00000000b	; ......**........  5
	db	00000011b,00000000b	; ......**........  6
	db	00000011b,00000000b	; ......**........  7
	db	00000011b,00000000b	; ......**........  8
	db	00000011b,00000000b	; ......**........  9
	db	00000011b,00000000b	; ......**........  10
	db	00000011b,00000000b	; ......**........  11
	db	00000011b,00000000b	; ......**........  12
	db	00000011b,00000000b	; ......**........  13
	db	00000011b,00000000b	; ......**........  14
	db	00000011b,00000000b	; ......**........  15
	db	00000011b,00000000b	; ......**........  16
	db	00000000b,00000000b	; ......**........  17
	db	00000000b,00000000b	; ......**........  18

cursor_5	label	word
	db	2	; byte width
	db	00000000b,00000000b	; .....**..**.....  0
	db	00000000b,00000000b	; .....**..**.....  1
	db	00000001b,10000000b	; ......****......  2
	db	00000001b,10000000b	; ......****......  3
	db	00000001b,10000000b	; .......**.......  4
	db	00000001b,10000000b	; .......**.......  5
	db	00000001b,10000000b	; .......**.......  6
	db	00000001b,10000000b	; .......**.......  7
	db	00000001b,10000000b	; .......**.......  8
	db	00000001b,10000000b	; .......**.......  9
	db	00000001b,10000000b	; .......**.......  10
	db	00000001b,10000000b	; .......**.......  11
	db	00000001b,10000000b	; .......**.......  12
	db	00000001b,10000000b	; .......**.......  13
	db	00000001b,10000000b	; .......**.......  14
	db	00000001b,10000000b	; .......**.......  15
	db	00000001b,10000000b	; .......**.......  16
	db	00000000b,00000000b	; .......**.......  17
	db	00000000b,00000000b	; .......**.......  18

cursor_6	label	word
	db	2	; byte width
	db	00000000b,00000000b	; ......**..**....  0
	db	00000000b,00000000b	; ......**..**....  1
	db	00000000b,11000000b	; .......****.....  2
	db	00000000b,11000000b	; .......****.....  3
	db	00000000b,11000000b	; ........**......  4
	db	00000000b,11000000b	; ........**......  5
	db	00000000b,11000000b	; ........**......  6
	db	00000000b,11000000b	; ........**......  7
	db	00000000b,11000000b	; ........**......  8
	db	00000000b,11000000b	; ........**......  9
	db	00000000b,11000000b	; ........**......  10
	db	00000000b,11000000b	; ........**......  11
	db	00000000b,11000000b	; ........**......  12
	db	00000000b,11000000b	; ........**......  13
	db	00000000b,11000000b	; ........**......  14
	db	00000000b,11000000b	; ........**......  15
	db	00000000b,11000000b	; ........**......  16
	db	00000000b,00000000b	; ........**......  17
	db	00000000b,00000000b	; ........**......  18

cursor_7	label	word
	db	2	; byte width
	db	00000000b,00000000b	; .......**..**...  0
	db	00000000b,00000000b	; .......**..**...  1
	db	00000000b,01100000b	; ........****....  2
	db	00000000b,01100000b	; ........****....  3
	db	00000000b,01100000b	; .........**.....  4
	db	00000000b,01100000b	; .........**.....  5
	db	00000000b,01100000b	; .........**.....  6
	db	00000000b,01100000b	; .........**.....  7
	db	00000000b,01100000b	; .........**.....  8
	db	00000000b,01100000b	; .........**.....  9
	db	00000000b,01100000b	; .........**.....  10
	db	00000000b,01100000b	; .........**.....  11
	db	00000000b,01100000b	; .........**.....  12
	db	00000000b,01100000b	; .........**.....  13
	db	00000000b,01100000b	; .........**.....  14
	db	00000000b,01100000b	; .........**.....  15
	db	00000000b,01100000b	; .........**.....  16
	db	00000000b,00000000b	; .........**.....  17
	db	00000000b,00000000b	; .........**.....  18

;============================================================================
; make_font_size
;	input	[display_font_size]
;		[display_font_style]
;
;	return	[font_pointer]
;		[font_dot_width]
;		[font_top_offset]
;
make_font_size	proc	near
		assume	ds:VB_TEXT
		mov	al,[display_font_size]
		and	ax,07h
		shl	ax,1
		shl	ax,1

		mov	si,ax
		mov	al,byte ptr font_size_table[si]		;get dot size
		mov	si,word ptr font_size_table[si+1]	;get font pointer
		xor	ah,ah			;assume top offset = 0

		;
		;	Check font style
		;
		mov	di,[display_font_style]
		test	di,SUPER_SCRIPT_MASK+SUB_SCRIPT_MASK
		jz	mfs_1
		mov	si,[font_script_ptr]	;use script font

		test	di,SUB_SCRIPT_MASK
		jz	mfs_1
		mov	ah,[font_sub_position]	;bias top offset

mfs_1:
		test	di,ENLARGE_MASK
		jz	mfs_x
		shl	al,1			;double char width

mfs_x:
		mov	[font_top_offset],ah
		mov	[font_dot_width],al
		mov	[font_pointer],si

		ret
make_font_size	endp


;============================================================================
; make_font_mask
;	input	[font_dot_width]
;		[dot_offset]
;
;	return	[mask_image]
;		[font_mask_count]
;
make_font_mask	proc	near
		assume	ds:VB_TEXT
		mov	al,[font_dot_width]
		shl	ax,1
		xor	ah,ah
		mov	si,ax
		mov	si,font_width_mask_table[si]

		mov	al,FONT_WIDTH_SIZE	;entry length
		mul	byte ptr [dot_offset]
		add	si,ax

		mov	al,[si]
		mov	[font_mask_count],al
		mov	ax,[si+1]
		mov	word ptr [mask_image],ax
		mov	ax,[si+3]
		mov	word ptr [mask_image+2],ax
		ret
make_font_mask	endp


;============================================================================
; make_column_limit : prevent row address not to wrap around
;	input	CX = scan line size
;		[font_mask_count]
;		[byte_offset]
;
;	return	[mask_count]
;
make_column_limit	proc	near
		assume	ds:VB_TEXT
		;
		;	Check exceed row
		;
		mov	al,[font_mask_count]
		mov	[mask_count],al

		xor	ah,ah
		add	ax,[byte_offset]
		cmp	ax,cx			;scan line size
		jle	mcl_x

		sub	ax,cx			;scan line size
		sub	[mask_count],al
mcl_x:
		ret
make_column_limit	endp


;============================================================================
; make_font_image
;	input	AL    = font height (scan line)
;		DS:SI = source font pointer
;		[dot_offset]
;		[display_write_mode]
;		[display_font_style]
;		display_font_image = target font image pointer
;
;	return	display_font_image  fill with font image
;
make_font_image proc	near
		assume	ds:VB_TEXT
		push	ax
		push	es

		mov	bl,al			;font height
		mov	di,offset display_font_image

		mov	ax,ds
		mov	es,ax
		assume	es:VB_TEXT

		mov	cl,[dot_offset]
		mov	ch,[display_write_mode]
		and	ch,DOT9_EXTEND		;keep dot 9th

		cld
		test	[display_font_style],ENLARGE_MASK
		jnz	mfi_2			;jump if enlarge

mfi_1:		;
		;	Make font image normal
		;
		lodsb				;get font
		mov	ah,al
		ror	al,1			;mov dot 8th to dot 9th
		and	al,ch			;cut 10th-16th dot

		shr	ax,cl			;adjust font position
		mov	es:[di],ah		;save 1st byte
		inc	di
		stosb				;save 2nd byte
		xor	ax,ax
		stosw				;save 3rd and 4th byte

		dec	bl
		jnz	mfi_1
		jmp	mfi_x

mfi_2:		;
		;	Make dot 9th for enlarge
		;
		mov	dl,bl			;change counter register
		mov	bx,offset bit_map_table

mfi_3:		;
		;	Make font image enlarged
		;
		lodsb				;get font
		mov	dh,al			;save 8 dot in DH
		shr	al,1			;get high 4 dots
		shr	al,1
		shr	al,1
		shr	al,1
		xlat	ds:[bx]
		mov	ah,al

		mov	al,dh			;get low 4 dots
		and	al,0Fh
		xlat	ds:[bx]
		mov	dh,al			;save low byte

		shr	ax,cl			;adjust font position
		mov	es:[di],ah		;save 1st byte
		inc	di
		stosb				;save 2nd byte

		mov	al,dh			;recall
		mov	ah,al			;save low 8 enlarge dots
		ror	al,1			;mov dot 8th to dot 9th
		and	al,ch			;cut 10th-16th dot
		sar	al,1			;copy bit 7th to bit 6th
		mov	dh,al			;save 17th-18th dot
		shr	ax,cl			;adjust font position
		stosb				;save 3rd byte

		mov	ah,dh
		xor	al,al
		shr	ax,cl			;adjust font position
		stosb				;save 4th byte

		dec	dl
		jnz	mfi_3
mfi_x:
		pop	es
		pop	ax
		ret

make_font_image endp


;============================================================================
; make_row_address_tga
;	input	DX = row scan line position
;
;	return	[row_address] = row offset address
;
make_row_address_tga	proc	near
		assume	ds:VB_TEXT
		cmp	dx,HGC_MAX_SCAN_LINE
		jb	mra_1
		mov	bx,0		;wrap up
		jmp	mra_2

mra_1:		mov	bx,dx
		shl	bx,1
mra_2:
		add	bx,offset scan_line_table_hgc
		mov	ax,bx
mra_x:		mov	[row_address],ax
		ret
make_row_address_tga	endp


;============================================================================
; make_column_address_tga
;	input	CX = unit column position
;
;	return	[byte_offset] = byte offset in row
;		[dot_offset]  = dot offset in byte offset
;
make_column_address_tga	proc	near
		assume	ds:VB_TEXT
		;-----------------------------------------------------------
		;  sw screen column resolution unit = 4080*8 dot unit
		; tga screen column resolution unit =	 720 dot unit
		;  and vga memory 1 byte	    =	   8 dot unit
		;so, X column of sw  =	720*X/(4080*8) tga dot
		;		     =	3*X/136	       tga dot
		;
		mov	ax,3
		mul	cx

		or	dx,dx		;more than 10000H?
		jnz	mca_tga_1	;over 10000H

		mov	cx,136
		div	cx		;AX = dots ,DX = remainder

		mov	cl,8
		div	cl		;AL = byte offset, AH = dot offset in byte
		jmp	mca_tga_x

mca_tga_1:
		xor	dx,dx
;;;;;		add	ax,(10000H-(10000H/136)*136)
		add	ax,120
		mov	cx,136
		div	cx		;AX = dots ,DX = remainder
;;;;		add	ax,(10000H/136)
		add	ax,481
		mov	cl,8
		div	cl		;AL = byte offset, AH = dot offset in byte

mca_tga_x:
		mov	[dot_offset],ah
		xor	ah,ah
		mov	[byte_offset],ax
		ret

make_column_address_tga	endp


;============================================================================
; clear_bit_mask_tga : clear char mask with background color
;
;	input	AH = current scan line no.
;		AL = scan line count to clear
;		ES = video graphic segment
;
;		[display_bg_color]
;		[mask_count]
;		[mask_image]
;		[row_address]
;		[byte_offset]
;
clear_bit_mask_tga	proc	near
		assume	ds:VB_TEXT
		push	ax
		push	si

		mov	si,offset mask_image
		mov	dl,[mask_count]
		mov	dh,[display_bg_color]

		xor	ch,ch
		mov	cl,al			;scan line count

		mov	al,ah			;scan line no.
		xor	ah,ah
		shl	ax,1
		add	ax,[row_address]
		mov	bp,ax

cbm_tga_1:
		mov	di,ds:[bp]
		add	di,[byte_offset]
		xor	bx,bx			;char mask index

cbm_tga_2:	;
		;	Clear byte with background color
		;
		mov	al,[bx+si]		;get char mask
		or	dh,dh			;Reserse?
		jz	cbm_tga_3

		;
		;	Clear with reverse
		;
		or	es:[bx+di],al
		jmp	cbm_tga_4

cbm_tga_3:	;
		;	Clear normal
		;
		not	al
		and	es:[bx+di],al

cbm_tga_4:
		inc	bl
		cmp	bl,dl			;[mask_count]
		jb	cbm_tga_2

		add	bp,2			;next scan line
		loop	cbm_tga_1

cbm_tga_x:
		pop	si
		pop	ax
		ret

clear_bit_mask_tga	endp


;============================================================================
; fill_bit_mask_tga : fill char mask with background color
;
;	input	AH = current scan line no.
;		AL = scan line count to clear
;		ES = video graphic segment
;
;		[display_bg_color]
;		[mask_count]
;		[mask_image]
;		[row_address]
;		[byte_offset]
;
fill_bit_mask_tga	proc	near
		assume	ds:VB_TEXT
		push	ax
		push	si

		mov	si,offset mask_image
		mov	dl,[mask_count]
		mov	dh,[display_bg_color]

		xor	ch,ch
		mov	cl,al			;scan line count

		mov	al,ah			;scan line no.
		xor	ah,ah
		shl	ax,1
		add	ax,[row_address]
		mov	bp,ax

fbm_tga_1:
		mov	di,ds:[bp]
		add	di,[byte_offset]
		xor	bx,bx			;char mask index

fbm_tga_2:	;
		;	fill byte with background color
		;
		mov	al,[bx+si]		;get char mask
		or	dh,dh			;Reserse?
		jz	fbm_tga_3

		;
		;	fill with reverse
		;
		not	al
		and	es:[bx+di],al
		jmp	fbm_tga_4

fbm_tga_3:	;
		;	fill normal
		;
		or	es:[bx+di],al

fbm_tga_4:
		inc	bl
		cmp	bl,dl			;[mask_count]
		jb	fbm_tga_2

		add	bp,2			;next scan line
		loop	fbm_tga_1

fbm_tga_x:
		pop	si
		pop	ax
		ret

fill_bit_mask_tga	endp


;============================================================================
; write_bit_mask_tga : write character font
;	input	AH = current scan line no.
;		AL = scan line count to clear
;		ES = video graphic segment
;		SI = pointer to font image
;
;		[display_bg_color]
;		[display_fg_color]
;		[mask_count]
;		[mask_image]
;		[row_address]
;		[byte_offset]
;
write_bit_mask_tga	proc	near
		assume	ds:VB_TEXT
		push	ax

		mov	dl,[mask_count]
		mov	dh,[display_bg_color]

		xor	ch,ch
		mov	cl,al			;scan line count

		mov	al,ah			;scan line no.
		xor	ah,ah
		shl	ax,1
		add	ax,[row_address]
		mov	bp,ax

wbm_tga_1:
		mov	di,ds:[bp]
		add	di,[byte_offset]
		xor	bx,bx			;char mask index

wbm_tga_2:	;
		;	Write background color
		;
		mov	al,[si+bx]		;get font image
		mov	ah,mask_image[bx]	;get char mask

		test	[display_write_mode],OR_MODE
		jz	wbm_tga_3		;Go if NOT OR mode

		and	al,ah			;cut mask
		xor	es:[di],al		;get font image
		jmp	wbm_tga_4

wbm_tga_3:
		xor	al,dh			;handle reverse
		and	al,ah			;cut mask
		not	ah
		and	es:[di],ah		;cut mask
		xor	es:[di],al		;get font image

wbm_tga_4:
		inc	di
		inc	bl
		cmp	bl,dl			;[mask_count]
		jb	wbm_tga_2

		add	si,4			;next font pointer
		add	bp,2			;next scan line
		loop	wbm_tga_1

wbm_tga_x:
		pop	ax
		ret

write_bit_mask_tga	endp


;============================================================================
; write_char_gr_tga
;	input	AL = character ASCII code
;		AH = font size select
;		DI = font style select
;		BX = character unit width
;		CX = unit column position
;		DX = row scan line position
;		BP = base point to save register
;		DS = VB_TEXT segment
;
write_char_gr_tga	proc	near
		assume	ds:VB_TEXT
		;
		;	Compute font parameters
		;
		mov	[display_font_size],ah	;save size
		xor	ah,ah
		mov	[display_char],ax
		and	di,0FFFh		;cut color bit
		mov	[display_font_style],di
		xor	al,al
wcg_tga_a:	;
		;	If background is black make it reverse
		;
		cmp	[fg_color],BLACK_COLOR
		je	wcg_tga_c
wcg_tga_b:
		test	di,REVERSE_MASK
		jz	wcg_tga_0
wcg_tga_c:
		mov	al,0ffh
wcg_tga_0:
	  	mov	[display_bg_color],al
		call	make_char_code
		call	make_row_address_tga
		call	make_column_address_tga
		call	make_font_size
		call	make_font_mask

		mov	cx,HGC_SCAN_LINE_SIZE
		call	make_column_limit

		;
		;	Get font pointer
		;
		mov	ax,[display_char]
		shl	ax,1
		add	ax,[font_pointer]
		mov	si,ax
		mov	si,word ptr [si]

		mov	ax,HGC_GRAPHIC_SEGMENT
		mov	es,ax

wcg_tga_1:	;
		;	Get character image information
		;
		cld
		lodsb				;get font write mode
		mov	[display_write_mode],al

		;
		;	Clear scan line until start scan line
		;
		lodsb				;get start scan line
		add	al,[font_top_offset]
		xor	ah,ah			;current scan line is zero
		or	al,al			;start font at 0 ?
		jz	wcg_tga_2		;yes

		test	[display_write_mode],OR_MODE
		jnz	wcg_tga_1a
		call	clear_bit_mask_tga
wcg_tga_1a:	add	ah,al			;update scan line no.

wcg_tga_2:	;
		;	Write font image
		;
		lodsb				;get font height
		or	al,al			;check scan line size
		jz	wcg_tga_3

		call	make_font_image		;create font image

		mov	si,offset display_font_image
		call	write_bit_mask_tga
		add	ah,al			;update scan line no.

wcg_tga_3:	;
		;	Clear scan line until char height
		;
		mov	al,HGC_CHAR_HEIGHT
		sub	al,ah
		jz	wcg_tga_4

		test	[display_write_mode],OR_MODE
		jnz	wcg_tga_4
		call	clear_bit_mask_tga

wcg_tga_4:	;
		;	Write underline
		;
		test	[display_font_style],UNDERLINE_MASK+DUNDERLINE_MASK
		jz	wcg_tga_x

		mov	ah,HGC_UNDERLINE_LINE
		mov	al,2			;2 line
		call	fill_bit_mask_tga

		test	[display_font_style],DUNDERLINE_MASK
		jz	wcg_tga_x

		mov	ah,HGC_DUNDERLINE_LINE
		mov	al,2			;2 line
		call	fill_bit_mask_tga
wcg_tga_x:	;
		ret

write_char_gr_tga	endp


;============================================================================
; clear_row_gr
;	input	CX = unit column position
;		DX = row position
;		DS = VB_TEXT segment
;
clear_row_gr_tga	proc	near
		assume	ds:VB_TEXT
		call	make_row_address_tga
		call	make_column_address_tga

		mov	ax,HGC_GRAPHIC_SEGMENT
		mov	es,ax

		mov	dh,0FFh			;make dot mask
		mov	cl,[dot_offset]		;dot offset
		shr	dh,cl
		not	dh

		mov	si,[row_address]	;save current scan line
		mov	bp,HGC_SCAN_LINE_SIZE	;byte size
		sub	bp,[byte_offset]	;byte to clear
;;;		xor	al,al			;Clear value
		mov	al,[display_bg_color]	;Clear value , 0ffh = reverse
crbm_tga_0:
		cld


		mov	bl,HGC_CHAR_HEIGHT
;;;;;;;;;	jmp	crbm_tga_1	;******

		cmp	si,row_24
		jne	crbm_tga_1
		add	bl,4			;last 4 scan line

crbm_tga_1:	mov	di,[si]			;get row address
		add	di,[byte_offset]
		mov	cx,bp			;byte size

		or	dh,dh
		jz	crbm_tga_2

		and	es:[di],dh		;clear first bytes
		inc	di
		dec	cx

crbm_tga_2:	jcxz	crbm_tga_3
		rep	stosb			;clear to end of line

crbm_tga_3:	add	si,2

		dec	bl
		jnz	crbm_tga_1

crbm_tga_x:	ret

clear_row_gr_tga	endp


;============================================================================
; clear_lrow_gr
;	input	AX = unit column stop position
;		CX = unit column start position
;		DX = row position
;		DS = VB_TEXT segment
;
clear_lrow_gr_tga	proc	near
		assume	ds:VB_TEXT
		push	cx			;save start position
		push	ax			;save stop position
		call	make_row_address_tga

		pop	cx			;recall stop position
		call	make_column_address_tga
		mov	ax,[byte_offset]
		mov	[clear_offset_stop],ax

		mov	al,0FFh			;make dot mask
		mov	cl,8			; 8 dot
		sub	cl,[dot_offset]
		shl	al,cl
		mov	[clear_offset_stop_mask],al

		pop	cx			;recall start position
		call	make_column_address_tga

		mov	ax,HGC_GRAPHIC_SEGMENT
		mov	es,ax

		mov	dh,0FFh			;make dot mask
		mov	cl,[dot_offset]		;dot offset
		shr	dh,cl
		not	dh

		mov	si,[row_address]	;save current scan line
		mov	bp,[clear_offset_stop]	;byte size
		sub	bp,[byte_offset]	;byte to clear
;;;		xor	al,al			;Clear value
		mov	al,[display_bg_color]	;Clear value , 0ffh = reverse
clrbm_tga_0:
		cld

		mov	bl,HGC_CHAR_HEIGHT
;;;;;;;;;	jmp	clrbm_tga_1	;******

		cmp	si,row_24
		jne	clrbm_tga_1
		add	bl,4			;last 4 scan line

clrbm_tga_1:
		mov	di,[si]			;get row address
		add	di,[byte_offset]
		mov	cx,bp			;byte size
		jcxz	clrbm_tga_3

		or	dh,dh
		jz	clrbm_tga_2

		and	es:[di],dh		;clear first bytes
		inc	di
		dec	cx

clrbm_tga_2:
		jcxz	clrbm_tga_4
		rep	stosb			;clear to end of line

clrbm_tga_3:
		mov	dl,[clear_offset_stop_mask]		;dot offset
		not	dl
		and	es:[di],dl		;clear last bytes

clrbm_tga_4:	add	si,2

		dec	bl
		jnz	clrbm_tga_1

clrbm_tga_x:	ret

clear_lrow_gr_tga	endp

;============================================================================
; set_cursor_gr_tga
;	input	CX = unit column position
;		DX = row position
;		DS = VB_TEXT segment
;
set_cursor_gr_tga	proc	near
		assume	ds:VB_TEXT
		call	make_row_address_tga
		call	make_column_address_tga

		mov	ax,HGC_GRAPHIC_SEGMENT
		mov	es,ax

		xor	ah,ah
		mov	al,[dot_offset]
		shl	ax,1
		mov	si,offset cursor_table
		add	si,ax
		mov	si,[si]			;get cursor image
		mov	dl,[si]			;get cursor byte width
		inc	si			;point to cursor image

		mov	cx,HGC_CHAR_HEIGHT
		mov	bp,[row_address]

scbm_tga_1:
		mov	di,ds:[bp]
		add	di,[byte_offset]
		xor	bx,bx			;char mask index

scbm_tga_2:
		mov	al,[si+bx]		;get font mask
		xor	es:[di+bx],al		;write foreground

		inc	bl
		cmp	bl,dl			;cursor mask count
		jb	scbm_tga_2

		add	si,2
		add	bp,2
		loop	scbm_tga_1

scbm_tga_x:
		ret

set_cursor_gr_tga	endp


;============================================================================
;
;	* Set Color *
;	-------------
;		Set default foreground & background color
;
;	Input	: BH = background color
;		  BL = foreground color
;
;	Output	: None
;
;============================================================================
set_color_gr_tga	proc	near
		assume	ds:VB_TEXT
		;
		;	For monochrome monitor
		;
		cmp	bh,0ffh
		jne	sctm_1
		;
		;	Set reverse color
		;
		mov	[bg_color],0ffh
		mov	[display_bg_color],0ffh
		mov	[fg_color],0h
		mov	[display_fg_color],0h
		jmp	sctm_x

sctm_1:		;
		; 	Normal color
		;
		mov	[bg_color],0			;background = black
		mov	[display_bg_color],0		;background = black
		mov	[fg_color],0ffh			;foreground = white
		mov	[display_fg_color],0ffh		;foreground = white
sctm_x:
		ret
set_color_gr_tga	endp

;============================================================================
;
;	Init HGC mode
;
;	Purpose: for test only (TSM must run before call setmode)
;
;============================================================================
init_gr_tga	proc	near
		mov	ax,0ah
		int	10h
		ret
init_gr_tga	endp

;============================================================================
;
;	Exit HGC mode
;
;	Purpose: for test only
;
;============================================================================
exit_gr_tga	proc	near
		mov	ax,7
		int	10h
		ret
exit_gr_tga	endp


;============================================================================
;
;	Setup HGC
;
;	Purpose: Setup some useful data for HGC adapter
;
;============================================================================
setup_tga	proc	near

		mov	ax,VB_TEXT
		mov	ds,ax
		assume	ds:VB_TEXT

		;
		;	Select graphic mode for HGC adapter
		;
		mov	[write_char_ptr],offset write_char_gr_tga
		mov	[clear_row_ptr],offset clear_row_gr_tga
		mov	[clear_lrow_ptr],offset clear_lrow_gr_tga
		mov	[set_cursor_ptr],offset set_cursor_gr_tga
		mov	[set_color_ptr],offset set_color_gr_tga

		;
		;	For test only
		;
		mov	[init_mode_ptr],offset init_gr_tga
		mov	[exit_mode_ptr],offset exit_gr_tga

		ret

setup_tga	endp

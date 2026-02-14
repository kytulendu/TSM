page	60,132
Title	V-VDATA.ASM --- THAI VIDEO DATA MODULE for VGA.
;============================================================================
;
;
;	Program : V-VDATA.ASM
;	Purpose : This module keep the for VGA
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: July 5, 1989
;	Last update	:
;
;
;	Tools		: MASM Version 5.10
;			: LINK Version 3.65
;
;
;	Compile Method	: MASM V-VDATA;
;
;============================================================================

include tsm.inc 		;common equates include file.
ifdef debug
include	v-vdata.pub
endif

public	thai_color_PEL
public	thai_mono_PEL
public	thai_bw_PEL
public	mono_attr_table_vga
public	bw_attr_table
public	print_screen_table_vga
public	enchance_disp_table_vga
public	font_95

;============================================================================
;
;	Define Constants for VGA
;
;============================================================================
VGA_TEXT_MODE		= 003h
VGA_GRAPHIC_MODE	= 012h
VGA_GRAPHIC_SEGMENT	= 0A000h
VGA_MAX_SCAN_LINE	= 480		;Scan line
VGA_SCAN_LINE_SIZE	= (640/8)	;Byte

VGA_CHAR_HEIGHT		= 19		;Scan line
VGA_UNDERLINE_LINE	= 16		;Scan line
VGA_DUNDERLINE_LINE	= 18		;Scan line
VGA_SUBSCRIPT_POSITION	= 7		;Scan line
VGA_GRAPHIC_REG		= 03CEh		;I/O port
VGA_SEQUENCE_REG	= 03C4h		;I/O port

VGA_REVERSE_COLOR	= PAL_ORANGE_COLOR
VGA_CURSOR_COLOR	= PAL_WHITE_COLOR

VGA_LOGO_MODE		= 011h
VGA_LOGO_SEGMENT	= 0A000h
VGA_LOGO_MAX_SCAN_LINE	= 480		;Scan line
VGA_LOGO_ROW_SIZE	= (640/8)	;Byte

;============================================================================
;
;	Define Constants for MCGA
;
;============================================================================
MCGA_TEXT_MODE		= 003h
MCGA_GRAPHIC_MODE	= 011h
MCGA_GRAPHIC_SEGMENT	= 0A000h
MCGA_MAX_SCAN_LINE	= 480		;Scan line
MCGA_SCAN_LINE_SIZE	= 640/8		;Byte

MCGA_CHAR_HEIGHT	= 19		;Scan line
MCGA_NORMAL_COLOR	= 0		;normal
MCGA_REVERSE_COLOR	= 0FFh		;make reverse
MCGA_CURSOR_COLOR	= 0FFh		;make reverse

MCGA_LOGO_MODE		= 011h
MCGA_LOGO_SEGMENT	= 0A000h
MCGA_LOGO_MAX_SCAN_LINE	= 480		;Scan line
MCGA_LOGO_ROW_SIZE	= 640/8		;Byte

;============================================================================
;
;	Define Constants for EGA
;
;============================================================================
EGA_TEXT_MODE		= 003h
EGA_GRAPHIC_MODE	= 010h
EGA_GRAPHIC_SEGMENT	= 0A000h
EGA_MAX_SCAN_LINE	= 400		;Scan line
EGA_SCAN_LINE_SIZE	= (640/8)	;Byte

EGA_CHAR_HEIGHT		= 16		;Scan line
EGA_UNDERLINE_LINE	= 13		;Scan line
EGA_DUNDERLINE_LINE	= 14		;Scan line
EGA_SUBSCRIPT_POSITION	= 6		;Scan line
EGA_GRAPHIC_REG		= 03CEh		;I/O port
EGA_SEQUENCE_REG	= 03C4h		;I/O port

EGA_REVERSE_COLOR	= PAL_ORANGE_COLOR
EGA_CURSOR_COLOR	= PAL_WHITE_COLOR
EGA_NORMAL_MONO		= 0		;normal
EGA_REVERSE_MONO	= 0FFh		;make reverse
EGA_CURSOR_MONO		= 0FFh		;make reverse


EGA_LOGO_MODE		= 010h
EGA_LOGO_SEGMENT	= 0A000h
EGA_LOGO_MAX_SCAN_LINE	= 400		;Scan line
EGA_LOGO_ROW_SIZE	= (640/8)	;Byte

;============================================================================
;
;	Define Constants for TGA
;
;============================================================================
TGA_TEXT_MODE		= 007h
TGA_GRAPHIC_MODE	= 009h
TGA_GRAPHIC_SEGMENT	= 0B000h
TGA_MAX_SCAN_LINE	= 704		;Scan line
TGA_SCAN_LINE_SIZE	= (720/8)	;Byte

TGA_CHAR_HEIGHT		= 28		;Scan line
TGA_UNDERLINE_LINE	= 21		;Scan line
TGA_DUNDERLINE_LINE	= 25		;Scan line
TGA_SUBSCRIPT_POSITION	= 14		;Scan line

TGA_REVERSE_COLOR	= 0FFh		;make reverse
TGA_CURSOR_COLOR	= 0FFh		;make reverse

TGA_LOGO_MODE		= 009h
TGA_LOGO_SEGMENT	= 0B000h
TGA_LOGO_MAX_SCAN_LINE	= 704		;Scan line
TGA_LOGO_ROW_SIZE	= (720/8)	;Byte

TGA_TEXT_BG_ATTR	= 00h
TGA_TEXT_FG_ATTR	= 07h

;============================================================================
;
; Font Display Write Mode [display_write_mode]
;
NORMAL_FONT	equ	00000000b	;for normal font
OR_MODE		equ	00000001b	;0=overwrite mode,1=or mode
DOT9_EXTEND	equ	10000000b	;0=no dot 9th extended
					;Note: Don't change this bit position

MAX_FONT_WIDTH	equ	4*8		;dot unit
MAX_FONT_HEIGHT	equ	30		;dot unit


IFDEF			TGA

CHAR_HEIGHT		equ	TGA_CHAR_HEIGHT
GRAPHIC_SEGMENT		equ	TGA_GRAPHIC_SEGMENT
TOTAL_SCAN_LINE		equ	TGA_MAX_SCAN_LINE
SCAN_LINE_SIZE		equ	TGA_SCAN_LINE_SIZE
UNDERLINE_LINE		equ	TGA_UNDERLINE_LINE
DUNDERLINE_LINE		equ	TGA_DUNDERLINE_LINE
TEXT_BG_ATTR		equ	TGA_TEXT_BG_ATTR
TEXT_FG_ATTR		equ	TGA_TEXT_FG_ATTR

ELSE
IFDEF			VGA

CHAR_HEIGHT		equ	VGA_CHAR_HEIGHT
GRAPHIC_SEGMENT		equ	VGA_GRAPHIC_SEGMENT
TOTAL_SCAN_LINE		equ	VGA_MAX_SCAN_LINE
SCAN_LINE_SIZE		equ	VGA_SCAN_LINE_SIZE
UNDERLINE_LINE		equ	VGA_UNDERLINE_LINE
DUNDERLINE_LINE		equ	VGA_DUNDERLINE_LINE

ELSE
IFDEF			EGA

CHAR_HEIGHT		equ	EGA_CHAR_HEIGHT
GRAPHIC_SEGMENT		equ	EGA_GRAPHIC_SEGMENT
TOTAL_SCAN_LINE		equ	EGA_MAX_SCAN_LINE
SCAN_LINE_SIZE		equ	EGA_SCAN_LINE_SIZE
UNDERLINE_LINE		equ	EGA_UNDERLINE_LINE
DUNDERLINE_LINE		equ	EGA_DUNDERLINE_LINE


code		segment public para 'code'
		assume	cs:code,ds:code

;============================================================================
;
;	VIDEO BIOS DATA TABLE
;
;============================================================================
thai_color_PEL	label	byte
		db	00h,00h,00h	;00 Black
		db	05h,05h,2Fh	;01 Blue
		db	00h,2Ah,00h	;02 Green
		db	00h,2Ah,2Ah	;03 Cyan
		db	2Ah,00h,00h	;04 Red
		db	2Ah,00h,2Ah	;05 Magenta
		db	2Fh,2Fh,05h	;06 Light yellow
		db	2Fh,2Fh,2Fh	;07 White
		db	15h,15h,15h	;08 Gray
		db	15h,15h,3Fh	;09 Light blue
		db	15h,3Fh,15h	;0A Light green
		db	15h,3Fh,3Fh	;0B Light cyan
		db	3Fh,15h,15h	;0C Light red
		db	3Fh,15h,3Fh	;0D Light Magenta
		db	3Fh,3Fh,15h	;0E Light yellow
		db	3Fh,3Fh,3Fh	;0F Bight white

;==============================================================================
;
;	Video shade attribute on VGA monochrome
;
;==============================================================================
thai_mono_PEL	label	byte
		db	SHADE_LEVEL_0	;00 Black
		db	SHADE_LEVEL_1	;01 Blue
		db	SHADE_LEVEL_2	;02 Green
		db	SHADE_LEVEL_3	;03 Cyan
		db	SHADE_LEVEL_4	;04 Red
		db	SHADE_LEVEL_5	;05 Magenta
		db	SHADE_LEVEL_6	;06 Brown
		db	SHADE_LEVEL_7	;07 White
		db	SHADE_LEVEL_8	;08 Gray
		db	SHADE_LEVEL_9	;09 Light blue
		db	SHADE_LEVEL_10	;0A Light green
		db	SHADE_LEVEL_11	;0B Light cyan
		db	SHADE_LEVEL_12	;0C Light red
		db	SHADE_LEVEL_13	;0D Light Magenta
		db	SHADE_LEVEL_14	;0E Light yellow
		db	SHADE_LEVEL_15	;0F Bight white

mono_attr_table_vga	label	byte

		db	BN_BLACK+FN_BLACK       ;00 NUL
		db	BN_BLACK+FN_BLUE  	;01 SOH
		db	BN_BLACK+FN_GREEN 	;02 STX
		db	BN_BLACK+FN_CYAN  	;03 EXT
		db	BN_BLACK+FN_RED		;04 EOT
		db	BN_BLACK+FN_MAGENTA 	;05 ENQ
		db	BN_BLACK+FN_YELLOW	;06 ACK
		db	BN_BLACK+FN_WHITE 	;07 BEL
		db	BN_BLACK+FI_BLACK	;08 BS
		db	BN_BLACK+FI_BLUE  	;09 HT
		db	BN_BLACK+FI_GREEN 	;0A LF
		db	BN_BLACK+FI_CYAN  	;0B VT
		db	BN_BLACK+FI_RED		;0C FF
		db	BN_BLACK+FI_MAGENTA 	;0D CR
		db	BN_BLACK+FI_YELLOW	;0E SO
		db	BN_BLACK+FI_WHITE 	;0F SI
		db	BN_BLUE+FN_BLACK	;10 DLE
		db	BN_BLUE+FN_BLUE  	;11 DC1
		db	BN_BLUE+FN_GREEN 	;12 DC2 
		db	BN_BLUE+FN_CYAN  	;13 DC3
		db	BN_BLUE+FN_RED		;14 DC4
		db	BN_BLUE+FN_MAGENTA 	;15 NAK
		db	BN_BLUE+FN_YELLOW	;16 SYN
		db	BN_BLUE+FN_WHITE 	;17 ETB
		db	BN_BLUE+FI_BLACK	;18 CAN
		db	BN_BLUE+FI_BLUE  	;19 EM
		db	BN_BLUE+FI_GREEN 	;1A SUB
		db	BN_BLUE+FI_CYAN  	;1B ESC
		db	BN_BLUE+FI_RED		;1C FS
		db	BN_BLUE+FI_MAGENTA 	;1D GS
		db	BN_BLUE+FI_YELLOW	;1E RS
		db	BN_BLUE+FI_WHITE 	;1F US
		db	BN_GREEN+FN_BLACK	;20 SP
		db	BN_GREEN+FN_BLUE  	;21 !
		db	BN_GREEN+FN_GREEN 	;22 "
		db	BN_GREEN+FN_CYAN  	;23 #
		db	BN_GREEN+FN_RED		;24 $
		db	BN_GREEN+FN_MAGENTA 	;25 %
		db	BN_GREEN+FN_YELLOW	;26 &
		db	BN_GREEN+FN_WHITE 	;27 '
		db	BN_GREEN+FI_BLACK	;28 (
		db	BN_GREEN+FI_BLUE  	;29 )
		db	BN_GREEN+FI_GREEN 	;2A *
		db	BN_GREEN+FI_CYAN  	;2B +
		db	BN_GREEN+FI_RED		;2C ,
		db	BN_GREEN+FI_MAGENTA 	;2D -
		db	BN_GREEN+FI_YELLOW	;2E .
		db	BN_GREEN+FI_WHITE 	;2F /
		db	BN_CYAN+FN_BLACK	;30 0
		db	BN_CYAN+FN_BLUE  	;31 1
		db	BN_CYAN+FN_GREEN 	;32 2
		db	BN_CYAN+FN_CYAN  	;33 3
		db	BN_CYAN+FN_RED		;34 4
		db	BN_CYAN+FN_MAGENTA 	;35 5
		db	BN_CYAN+FN_YELLOW	;36 6
		db	BN_CYAN+FN_WHITE 	;37 7
		db	BN_CYAN+FI_BLACK	;38 8
		db	BN_CYAN+FI_BLUE  	;39 9
		db	BN_CYAN+FI_GREEN 	;3A :
		db	BN_CYAN+FI_CYAN  	;3B ;
		db	BN_CYAN+FI_RED		;3C <
		db	BN_CYAN+FI_MAGENTA 	;3D =
		db	BN_CYAN+FI_YELLOW	;3E >
		db	BN_CYAN+FI_WHITE 	;3F ?
		db	BN_RED+FN_BLACK		;40 @
		db	BN_RED+FN_BLUE  	;41 A
		db	BN_RED+FN_GREEN 	;42 B
		db	BN_RED+FN_CYAN  	;43 C
		db	BN_RED+FN_RED		;44 D
		db	BN_RED+FN_MAGENTA 	;45 E
		db	BN_RED+FN_YELLOW	;46 F
		db	BN_RED+FN_WHITE 	;47 G
		db	BN_RED+FI_BLACK		;48 H
		db	BN_RED+FI_BLUE  	;49 I
		db	BN_RED+FI_GREEN 	;4A J
		db	BN_RED+FI_CYAN  	;4B K
		db	BN_RED+FI_RED		;4C L
		db	BN_RED+FI_MAGENTA 	;4D M
		db	BN_RED+FI_YELLOW	;4E N
		db	BN_RED+FI_WHITE 	;4F O
		db	BN_MAGENTA+FN_BLACK	;50 P
		db	BN_MAGENTA+FN_BLUE  	;51 Q
		db	BN_MAGENTA+FN_GREEN 	;52 R
		db	BN_MAGENTA+FN_CYAN  	;53 S
		db	BN_MAGENTA+FN_RED	;54 T
		db	BN_MAGENTA+FN_MAGENTA 	;55 U
		db	BN_MAGENTA+FN_YELLOW	;56 V
		db	BN_MAGENTA+FN_WHITE 	;57 W
		db	BN_MAGENTA+FI_BLACK	;58 X
		db	BN_MAGENTA+FI_BLUE  	;59 Y
		db	BN_MAGENTA+FI_GREEN 	;5A Z
		db	BN_MAGENTA+FI_CYAN  	;5B [
		db	BN_MAGENTA+FI_RED	;5C \
		db	BN_MAGENTA+FI_MAGENTA 	;5D ]
		db	BN_MAGENTA+FI_YELLOW	;5E ^
		db	BN_MAGENTA+FI_WHITE 	;5F _
		db	BN_YELLOW+FN_BLACK	;60 `
		db	BN_YELLOW+FN_BLUE  	;61 a
		db	BN_YELLOW+FN_GREEN 	;62 b
		db	BN_YELLOW+FN_CYAN  	;63 c
		db	BN_YELLOW+FN_RED	;64 d
		db	BN_YELLOW+FN_MAGENTA 	;65 e
		db	BN_YELLOW+FN_YELLOW	;66 f
		db	BN_YELLOW+FN_WHITE 	;67 g
		db	BN_YELLOW+FI_BLACK	;68 h
		db	BN_YELLOW+FI_BLUE  	;69 i
		db	BN_YELLOW+FI_GREEN 	;6A j
		db	BN_YELLOW+FI_CYAN  	;6B k
		db	BN_YELLOW+FI_RED	;6C l
		db	BN_YELLOW+FI_MAGENTA 	;6D m
		db	BN_YELLOW+FI_YELLOW	;6E n
		db	BN_YELLOW+FI_WHITE 	;6F o
		db	BN_WHITE+FN_BLACK	;70 p
		db	BN_WHITE+FN_BLUE  	;71 q
		db	BN_WHITE+FN_GREEN 	;72 r
		db	BN_WHITE+FN_CYAN  	;73 s
		db	BN_WHITE+FN_RED		;74 t
		db	BN_WHITE+FN_MAGENTA 	;75 u
		db	BN_WHITE+FN_YELLOW	;76 v
		db	BN_WHITE+FN_WHITE 	;77 w
		db	BN_WHITE+FI_BLACK	;78 x
		db	BN_WHITE+FI_BLUE  	;79 y
		db	BN_WHITE+FI_GREEN 	;7A z
		db	BN_WHITE+FI_CYAN  	;7B {
		db	BN_WHITE+FI_RED		;7C |
		db	BN_WHITE+FI_MAGENTA 	;7D }
		db	BN_WHITE+FI_YELLOW	;7E ~
		db	BN_WHITE+FI_WHITE 	;7F DEL
		db	BI_BLACK+FN_BLACK	;80 Ä
		db	BI_BLACK+FN_BLUE  	;81 Å
		db	BI_BLACK+FN_GREEN 	;82 Ç
		db	BI_BLACK+FN_CYAN  	;83 É
		db	BI_BLACK+FN_RED		;84 Ñ
		db	BI_BLACK+FN_MAGENTA 	;85 Ö
		db	BI_BLACK+FN_YELLOW	;86 Ü
		db	BI_BLACK+FN_WHITE 	;87 á
		db	BI_BLACK+FI_BLACK	;88 à
		db	BI_BLACK+FI_BLUE  	;89 â
		db	BI_BLACK+FI_GREEN 	;8A ä
		db	BI_BLACK+FI_CYAN  	;8B ã
		db	BI_BLACK+FI_RED		;8C å
		db	BI_BLACK+FI_MAGENTA 	;8D ç
		db	BI_BLACK+FI_YELLOW	;8E é
		db	BI_BLACK+FI_WHITE 	;8F è
		db	BI_BLUE+FN_BLACK	;90 ê
		db	BI_BLUE+FN_BLUE  	;91 ë
		db	BI_BLUE+FN_GREEN 	;92 í
		db	BI_BLUE+FN_CYAN  	;93 ì
		db	BI_BLUE+FN_RED		;94 î
		db	BI_BLUE+FN_MAGENTA 	;95 ï
		db	BI_BLUE+FN_YELLOW	;96 ñ
		db	BI_BLUE+FN_WHITE 	;97 ó
		db	BI_BLUE+FI_BLACK	;98 ò
		db	BI_BLUE+FI_BLUE  	;99 ô
		db	BI_BLUE+FI_GREEN 	;9A ö
		db	BI_BLUE+FI_CYAN  	;9B õ
		db	BI_BLUE+FI_RED		;9C ú
		db	BI_BLUE+FI_MAGENTA 	;9D ù
		db	BI_BLUE+FI_YELLOW	;9E û
		db	BI_BLUE+FI_WHITE 	;9F ü
		db	BI_GREEN+FN_BLACK	;A0 †
		db	BI_GREEN+FN_BLUE  	;A1 °
		db	BI_GREEN+FN_GREEN 	;A2 ¢
		db	BI_GREEN+FN_CYAN  	;A3 £
		db	BI_GREEN+FN_RED		;A4 §
		db	BI_GREEN+FN_MAGENTA 	;A5 •
		db	BI_GREEN+FN_YELLOW	;A6 ¶
		db	BI_GREEN+FN_WHITE 	;A7 ß
		db	BI_GREEN+FI_BLACK	;A8 ®
		db	BI_GREEN+FI_BLUE  	;A9 ©
		db	BI_GREEN+FI_GREEN 	;AA ™
		db	BI_GREEN+FI_CYAN  	;AB ´
		db	BI_GREEN+FI_RED		;AC ¨
		db	BI_GREEN+FI_MAGENTA 	;AD ≠
		db	BI_GREEN+FI_YELLOW	;AE Æ
		db	BI_GREEN+FI_WHITE 	;AF Ø
		db	BI_CYAN+FN_BLACK	;B0 ∞
		db	BI_CYAN+FN_BLUE  	;B1 ±
		db	BI_CYAN+FN_GREEN 	;B2 ≤
		db	BI_CYAN+FN_CYAN  	;B3 ≥
		db	BI_CYAN+FN_RED		;B4 ¥
		db	BI_CYAN+FN_MAGENTA 	;B5 µ
		db	BI_CYAN+FN_YELLOW	;B6 ∂
		db	BI_CYAN+FN_WHITE 	;B7 ∑
		db	BI_CYAN+FI_BLACK	;B8 ∏
		db	BI_CYAN+FI_BLUE  	;B9 π
		db	BI_CYAN+FI_GREEN 	;BA ∫
		db	BI_CYAN+FI_CYAN  	;BB ª
		db	BI_CYAN+FI_RED		;BC º
		db	BI_CYAN+FI_MAGENTA 	;BD Ω
		db	BI_CYAN+FI_YELLOW	;BE æ
		db	BI_CYAN+FI_WHITE 	;BF ø
		db	BI_RED+FN_BLACK		;C0 ¿
		db	BI_RED+FN_BLUE  	;C1 ¡
		db	BI_RED+FN_GREEN 	;C2 ¬
		db	BI_RED+FN_CYAN  	;C3 √
		db	BI_RED+FN_RED		;C4 ƒ
		db	BI_RED+FN_MAGENTA 	;C5 ≈
		db	BI_RED+FN_YELLOW	;C6 ∆
		db	BI_RED+FN_WHITE 	;C7 «
		db	BI_RED+FI_BLACK		;C8 »
		db	BI_RED+FI_BLUE  	;C9 …
		db	BI_RED+FI_GREEN 	;CA  
		db	BI_RED+FI_CYAN  	;CB À
		db	BI_RED+FI_RED		;CC Ã
		db	BI_RED+FI_MAGENTA 	;CD Õ
		db	BI_RED+FI_YELLOW	;CE Œ
		db	BI_RED+FI_WHITE 	;CF œ
		db	BI_MAGENTA+FN_BLACK	;D0 –
		db	BI_MAGENTA+FN_BLUE  	;D1 —
		db	BI_MAGENTA+FN_GREEN 	;D2 “
		db	BI_MAGENTA+FN_CYAN  	;D3 ”
		db	BI_MAGENTA+FN_RED	;D4 ‘
		db	BI_MAGENTA+FN_MAGENTA 	;D5 ’
		db	BI_MAGENTA+FN_YELLOW	;D6 ÷
		db	BI_MAGENTA+FN_WHITE 	;D7 ◊
		db	BI_MAGENTA+FI_BLACK	;D8 ÿ
		db	BI_MAGENTA+FI_BLUE  	;D9 Ÿ
		db	BI_MAGENTA+FI_GREEN 	;DA ⁄
		db	BI_MAGENTA+FI_CYAN  	;DB €
		db	BI_MAGENTA+FI_RED	;DC ‹
		db	BI_MAGENTA+FI_MAGENTA 	;DD ›
		db	BI_MAGENTA+FI_YELLOW	;DE ﬁ
		db	BI_MAGENTA+FI_WHITE 	;DF ﬂ
		db	BI_YELLOW+FN_BLACK	;E0 ‡
		db	BI_YELLOW+FN_BLUE  	;E1 ·
		db	BI_YELLOW+FN_GREEN 	;E2 ‚
		db	BI_YELLOW+FN_CYAN  	;E3 „
		db	BI_YELLOW+FN_RED	;E4 ‰
		db	BI_YELLOW+FN_MAGENTA 	;E5 Â
		db	BI_YELLOW+FN_YELLOW	;E6 Ê
		db	BI_YELLOW+FN_WHITE 	;E7 Á
		db	BI_YELLOW+FI_BLACK	;E8 Ë
		db	BI_YELLOW+FI_BLUE  	;E9 È
		db	BI_YELLOW+FI_GREEN 	;EA Í
		db	BI_YELLOW+FI_CYAN  	;EB Î
		db	BI_YELLOW+FI_RED	;EC Ï
		db	BI_YELLOW+FI_MAGENTA 	;ED Ì
		db	BI_YELLOW+FI_YELLOW	;EE Ó
		db	BI_YELLOW+FI_WHITE 	;EF Ô
		db	BI_WHITE+FN_BLACK	;F0 
		db	BI_WHITE+FN_BLUE  	;F1 Ò
		db	BI_WHITE+FN_GREEN 	;F2 Ú
		db	BI_WHITE+FN_CYAN  	;F3 Û
		db	BI_WHITE+FN_RED		;F4 Ù
		db	BI_WHITE+FN_MAGENTA 	;F5 ı
		db	BI_WHITE+FN_YELLOW	;F6 ˆ
		db	BI_WHITE+FN_WHITE 	;F7 ˜
		db	BI_WHITE+FI_BLACK	;F8 ¯
		db	BI_WHITE+FI_BLUE  	;F9 ˘
		db	BI_WHITE+FI_GREEN 	;FA ˙
		db	BI_WHITE+FI_CYAN  	;FB ˚
		db	BI_WHITE+FI_RED		;FC ¸
		db	BI_WHITE+FI_MAGENTA 	;FD ˝
		db	BI_WHITE+FI_YELLOW	;FE ˛
		db	BI_WHITE+FI_WHITE      	;FF

;==============================================================================
;
;	Video Black&White attribute on VGA monochrome
;
;==============================================================================
thai_bw_PEL	label	byte
		db	00h,00h,00h	;00 Black
		db	2Fh,2Fh,2Fh	;01 Blue  (underline)
		db	2Fh,2Fh,2Fh	;02 Green (white)
		db	2Fh,2Fh,2Fh	;03 Cyan
		db	2Fh,2Fh,2Fh	;04 Red
		db	2Fh,2Fh,2Fh	;05 Magenta
		db	2Fh,2Fh,2Fh	;06 Light yellow
		db	3Fh,3Fh,3Fh	;07 White (intensity white)
		db	00h,00h,00h	;08 Gray
		db	3Fh,3Fh,3Fh	;09 Light blue
		db	3Fh,3Fh,3Fh	;0A Light green
		db	3Fh,3Fh,3Fh	;0B Light cyan
		db	3Fh,3Fh,3Fh	;0C Light red
		db	3Fh,3Fh,3Fh	;0D Light Magenta
		db	3Fh,3Fh,3Fh	;0E Light yellow
		db	3Fh,3Fh,3Fh	;0F Bight white


F_BLACK		=	00h		;forground black
F_UNDLI		=	01h		;forground white underline
F_WHITE		=	02h		;forground white
F_INTEN		=	07h		;forground white inten
B_BLACK		=	00h		;background black
B_WHITE		=	20h		;background white
B_INTEN		=	70h		;background white inten
B_BLINK		=	80h		;background white blink

bw_attr_table	label	byte

		db	B_BLACK+F_BLACK		;00 NUL	 BN_BLACK+FN_BLACK       
		db	B_BLACK+F_UNDLI		;01 SOH	 BN_BLACK+FN_BLUE  	
		db	B_BLACK+F_WHITE		;02 STX	 BN_BLACK+FN_GREEN 	
		db	B_BLACK+F_WHITE		;03 EXT	 BN_BLACK+FN_CYAN  	
		db	B_BLACK+F_WHITE		;04 EOT	 BN_BLACK+FN_RED		
		db	B_BLACK+F_WHITE		;05 ENQ	 BN_BLACK+FN_MAGENTA 	
		db	B_BLACK+F_WHITE		;06 ACK	 BN_BLACK+FN_YELLOW	
		db	B_BLACK+F_WHITE		;07 BEL	 BN_BLACK+FN_WHITE 	
		db	B_BLACK+F_BLACK		;08 BS	 BN_BLACK+FI_BLACK	
		db	B_BLACK+F_INTEN		;09 HT	 BN_BLACK+FI_BLUE  	
		db	B_BLACK+F_INTEN		;0A LF	 BN_BLACK+FI_GREEN 	
		db	B_BLACK+F_INTEN		;0B VT	 BN_BLACK+FI_CYAN  	
		db	B_BLACK+F_INTEN		;0C FF	 BN_BLACK+FI_RED		
		db	B_BLACK+F_INTEN		;0D CR	 BN_BLACK+FI_MAGENTA 	
		db	B_BLACK+F_INTEN		;0E SO	 BN_BLACK+FI_YELLOW	
		db	B_BLACK+F_INTEN		;0F SI	 BN_BLACK+FI_WHITE 	
		db	B_WHITE+F_BLACK		;10 DLE	 BN_BLUE+FN_BLACK	
		db	B_WHITE+F_WHITE		;11 DC1	 BN_BLUE+FN_BLUE  	
		db	B_WHITE+F_BLACK		;12 DC2  BN_BLUE+FN_GREEN 	
		db	B_WHITE+F_BLACK		;13 DC3	 BN_BLUE+FN_CYAN  	
		db	B_WHITE+F_BLACK		;14 DC4	 BN_BLUE+FN_RED		
		db	B_WHITE+F_BLACK		;15 NAK	 BN_BLUE+FN_MAGENTA 	
		db	B_WHITE+F_BLACK		;16 SYN	 BN_BLUE+FN_YELLOW	
		db	B_WHITE+F_BLACK		;17 ETB	 BN_BLUE+FN_WHITE 	
		db	B_WHITE+F_BLACK		;18 CAN	 BN_BLUE+FI_BLACK	
		db	B_WHITE+F_BLACK		;19 EM	 BN_BLUE+FI_BLUE  	
		db	B_WHITE+F_BLACK		;1A SUB	 BN_BLUE+FI_GREEN 	
		db	B_WHITE+F_BLACK		;1B ESC	 BN_BLUE+FI_CYAN  	
		db	B_WHITE+F_BLACK		;1C FS	 BN_BLUE+FI_RED		
		db	B_WHITE+F_BLACK		;1D GS	 BN_BLUE+FI_MAGENTA 	
		db	B_WHITE+F_BLACK		;1E RS	 BN_BLUE+FI_YELLOW	
		db	B_WHITE+F_BLACK		;1F US	 BN_BLUE+FI_WHITE 	
		db	B_WHITE+F_BLACK		;20 SP	 BN_GREEN+FN_BLACK	
		db	B_WHITE+F_BLACK		;21 !	 BN_GREEN+FN_BLUE  	
		db	B_WHITE+F_WHITE		;22 "	 BN_GREEN+FN_GREEN 	
		db	B_WHITE+F_BLACK		;23 #	 BN_GREEN+FN_CYAN  	
		db	B_WHITE+F_BLACK		;24 $	 BN_GREEN+FN_RED		
		db	B_WHITE+F_BLACK		;25 %	 BN_GREEN+FN_MAGENTA 	
		db	B_WHITE+F_BLACK		;26 &	 BN_GREEN+FN_YELLOW	
		db	B_WHITE+F_BLACK		;27 '	 BN_GREEN+FN_WHITE 	
		db	B_WHITE+F_BLACK		;28 (	 BN_GREEN+FI_BLACK	
		db	B_WHITE+F_BLACK		;29 )	 BN_GREEN+FI_BLUE  	
		db	B_WHITE+F_BLACK		;2A *	 BN_GREEN+FI_GREEN 	
		db	B_WHITE+F_BLACK		;2B +	 BN_GREEN+FI_CYAN  	
		db	B_WHITE+F_BLACK		;2C ,	 BN_GREEN+FI_RED		
		db	B_WHITE+F_BLACK		;2D -	 BN_GREEN+FI_MAGENTA 	
		db	B_WHITE+F_BLACK		;2E .	 BN_GREEN+FI_YELLOW	
		db	B_WHITE+F_BLACK		;2F /	 BN_GREEN+FI_WHITE 	
		db	B_WHITE+F_BLACK		;30 0	 BN_CYAN+FN_BLACK	
		db	B_WHITE+F_BLACK		;31 1	 BN_CYAN+FN_BLUE  	
		db	B_WHITE+F_BLACK		;32 2	 BN_CYAN+FN_GREEN 	
		db	B_WHITE+F_WHITE		;33 3	 BN_CYAN+FN_CYAN  	
		db	B_WHITE+F_BLACK		;34 4	 BN_CYAN+FN_RED		
		db	B_WHITE+F_BLACK		;35 5	 BN_CYAN+FN_MAGENTA 	
		db	B_WHITE+F_BLACK		;36 6	 BN_CYAN+FN_YELLOW	
		db	B_WHITE+F_BLACK		;37 7	 BN_CYAN+FN_WHITE 	
		db	B_WHITE+F_BLACK		;38 8	 BN_CYAN+FI_BLACK	
		db	B_WHITE+F_BLACK		;39 9	 BN_CYAN+FI_BLUE  	
		db	B_WHITE+F_BLACK		;3A :	 BN_CYAN+FI_GREEN 	
		db	B_WHITE+F_BLACK		;3B ;	 BN_CYAN+FI_CYAN  	
		db	B_WHITE+F_BLACK		;3C <	 BN_CYAN+FI_RED		
		db	B_WHITE+F_BLACK		;3D =	 BN_CYAN+FI_MAGENTA 	
		db	B_WHITE+F_BLACK		;3E >	 BN_CYAN+FI_YELLOW	
		db	B_WHITE+F_BLACK		;3F ?	 BN_CYAN+FI_WHITE 	
		db	B_WHITE+F_BLACK		;40 @ 	 BN_RED+FN_BLACK		
		db	B_WHITE+F_BLACK		;41 A	 BN_RED+FN_BLUE  	
		db	B_WHITE+F_BLACK		;42 B	 BN_RED+FN_GREEN 	
		db	B_WHITE+F_BLACK		;43 C	 BN_RED+FN_CYAN  	
		db	B_WHITE+F_WHITE		;44 D	 BN_RED+FN_RED		
		db	B_WHITE+F_BLACK		;45 E	 BN_RED+FN_MAGENTA 	
		db	B_WHITE+F_BLACK		;46 F	 BN_RED+FN_YELLOW	
		db	B_WHITE+F_BLACK		;47 G	 BN_RED+FN_WHITE 	
		db	B_WHITE+F_BLACK		;48 H	 BN_RED+FI_BLACK		
		db	B_WHITE+F_BLACK		;49 I	 BN_RED+FI_BLUE  	
		db	B_WHITE+F_BLACK		;4A J	 BN_RED+FI_GREEN 	
		db	B_WHITE+F_BLACK		;4B K	 BN_RED+FI_CYAN  	
		db	B_WHITE+F_BLACK		;4C L	 BN_RED+FI_RED		
		db	B_WHITE+F_BLACK		;4D M	 BN_RED+FI_MAGENTA 	
		db	B_WHITE+F_BLACK		;4E N	 BN_RED+FI_YELLOW	
		db	B_WHITE+F_BLACK		;4F O	 BN_RED+FI_WHITE 	
		db	B_WHITE+F_BLACK		;50 P	 BN_MAGENTA+FN_BLACK	
		db	B_WHITE+F_BLACK		;51 Q	 BN_MAGENTA+FN_BLUE  	
		db	B_WHITE+F_BLACK		;52 R	 BN_MAGENTA+FN_GREEN 	
		db	B_WHITE+F_BLACK		;53 S	 BN_MAGENTA+FN_CYAN  	
		db	B_WHITE+F_BLACK		;54 T	 BN_MAGENTA+FN_RED	
		db	B_WHITE+F_WHITE		;55 U	 BN_MAGENTA+FN_MAGENTA 	
		db	B_WHITE+F_BLACK		;56 V	 BN_MAGENTA+FN_YELLOW	
		db	B_WHITE+F_BLACK		;57 W	 BN_MAGENTA+FN_WHITE 	
		db	B_WHITE+F_BLACK		;58 X	 BN_MAGENTA+FI_BLACK	
		db	B_WHITE+F_BLACK		;59 Y	 BN_MAGENTA+FI_BLUE  	
		db	B_WHITE+F_BLACK		;5A Z	 BN_MAGENTA+FI_GREEN 	
		db	B_WHITE+F_BLACK		;5B [	 BN_MAGENTA+FI_CYAN  	
		db	B_WHITE+F_BLACK		;5C \	 BN_MAGENTA+FI_RED	
		db	B_WHITE+F_BLACK		;5D ]	 BN_MAGENTA+FI_MAGENTA 	
		db	B_WHITE+F_BLACK		;5E ^	 BN_MAGENTA+FI_YELLOW	
		db	B_WHITE+F_BLACK		;5F _	 BN_MAGENTA+FI_WHITE 	
		db	B_WHITE+F_BLACK		;60 `	 BN_YELLOW+FN_BLACK	
		db	B_WHITE+F_BLACK		;61 a	 BN_YELLOW+FN_BLUE  	
		db	B_WHITE+F_BLACK		;62 b	 BN_YELLOW+FN_GREEN 	
		db	B_WHITE+F_BLACK		;63 c	 BN_YELLOW+FN_CYAN  	
		db	B_WHITE+F_BLACK		;64 d	 BN_YELLOW+FN_RED	
		db	B_WHITE+F_BLACK		;65 e	 BN_YELLOW+FN_MAGENTA 	
		db	B_WHITE+F_WHITE		;66 f	 BN_YELLOW+FN_YELLOW	
		db	B_WHITE+F_BLACK		;67 g	 BN_YELLOW+FN_WHITE 	
		db	B_WHITE+F_BLACK		;68 h	 BN_YELLOW+FI_BLACK	
		db	B_WHITE+F_BLACK		;69 i	 BN_YELLOW+FI_BLUE  	
		db	B_WHITE+F_BLACK		;6A j	 BN_YELLOW+FI_GREEN 	
		db	B_WHITE+F_BLACK		;6B k	 BN_YELLOW+FI_CYAN  	
		db	B_WHITE+F_BLACK		;6C l	 BN_YELLOW+FI_RED	
		db	B_WHITE+F_BLACK		;6D m	 BN_YELLOW+FI_MAGENTA 	
		db	B_WHITE+F_BLACK		;6E n	 BN_YELLOW+FI_YELLOW	
		db	B_WHITE+F_BLACK		;6F o	 BN_YELLOW+FI_WHITE 	
		db	B_WHITE+F_BLACK		;70 p	 BN_WHITE+FN_BLACK	
		db	B_WHITE+F_BLACK		;71 q	 BN_WHITE+FN_BLUE  	
		db	B_WHITE+F_BLACK		;72 r	 BN_WHITE+FN_GREEN 	
		db	B_WHITE+F_BLACK		;73 s	 BN_WHITE+FN_CYAN  	
		db	B_WHITE+F_BLACK		;74 t	 BN_WHITE+FN_RED		
		db	B_WHITE+F_BLACK		;75 u	 BN_WHITE+FN_MAGENTA 	
		db	B_WHITE+F_BLACK		;76 v	 BN_WHITE+FN_YELLOW	
		db	B_WHITE+F_WHITE		;77 w	 BN_WHITE+FN_WHITE 	
		db	B_WHITE+F_BLACK		;78 x	 BN_WHITE+FI_BLACK	
		db	B_WHITE+F_BLACK		;79 y	 BN_WHITE+FI_BLUE  	
		db	B_WHITE+F_BLACK		;7A z	 BN_WHITE+FI_GREEN 	
		db	B_WHITE+F_BLACK		;7B {	 BN_WHITE+FI_CYAN  	
		db	B_WHITE+F_BLACK		;7C |	 BN_WHITE+FI_RED		
		db	B_WHITE+F_BLACK		;7D }	 BN_WHITE+FI_MAGENTA 	
		db	B_WHITE+F_BLACK		;7E ~	 BN_WHITE+FI_YELLOW	
		db	B_WHITE+F_BLACK		;7F DEL	 BN_WHITE+FI_WHITE 	
		db	B_BLACK+F_BLACK+B_BLINK	;80 Ä	 BI_BLACK+FN_BLACK	
		db	B_BLACK+F_UNDLI+B_BLINK	;81 Å	 BI_BLACK+FN_BLUE  	
		db	B_BLACK+F_WHITE+B_BLINK	;82 Ç	 BI_BLACK+FN_GREEN 	
		db	B_BLACK+F_WHITE+B_BLINK	;83 É	 BI_BLACK+FN_CYAN  	
		db	B_BLACK+F_WHITE+B_BLINK	;84 Ñ	 BI_BLACK+FN_RED		
		db	B_BLACK+F_WHITE+B_BLINK	;85 Ö	 BI_BLACK+FN_MAGENTA 	
		db	B_BLACK+F_WHITE+B_BLINK	;86 Ü	 BI_BLACK+FN_YELLOW	
		db	B_BLACK+F_WHITE+B_BLINK	;87 á	 BI_BLACK+FN_WHITE 	
		db	B_BLACK+F_BLACK+B_BLINK	;88 à	 BI_BLACK+FI_BLACK	
		db	B_BLACK+F_INTEN+B_BLINK	;89 â	 BI_BLACK+FI_BLUE  	
		db	B_BLACK+F_INTEN+B_BLINK	;8A ä	 BI_BLACK+FI_GREEN 	
		db	B_BLACK+F_INTEN+B_BLINK	;8B ã	 BI_BLACK+FI_CYAN  	
		db	B_BLACK+F_INTEN+B_BLINK	;8C å	 BI_BLACK+FI_RED		
		db	B_BLACK+F_INTEN+B_BLINK	;8D ç	 BI_BLACK+FI_MAGENTA 	
		db	B_BLACK+F_INTEN+B_BLINK	;8E é	 BI_BLACK+FI_YELLOW	
		db	B_BLACK+F_INTEN+B_BLINK	;8F è	 BI_BLACK+FI_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;90 ê	 BI_BLUE+FN_BLACK	
		db	B_WHITE+F_WHITE+B_BLINK	;91 ë	 BI_BLUE+FN_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;92 í	 BI_BLUE+FN_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;93 ì	 BI_BLUE+FN_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;94 î	 BI_BLUE+FN_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;95 ï	 BI_BLUE+FN_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;96 ñ	 BI_BLUE+FN_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;97 ó	 BI_BLUE+FN_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;98 ò	 BI_BLUE+FI_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;99 ô	 BI_BLUE+FI_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;9A ö	 BI_BLUE+FI_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;9B õ	 BI_BLUE+FI_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;9C ú	 BI_BLUE+FI_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;9D ù	 BI_BLUE+FI_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;9E û	 BI_BLUE+FI_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;9F ü	 BI_BLUE+FI_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;A0 †	 BI_GREEN+FN_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;A1 °	 BI_GREEN+FN_BLUE  	
		db	B_WHITE+F_WHITE+B_BLINK	;A2 ¢	 BI_GREEN+FN_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;A3 £	 BI_GREEN+FN_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;A4 §	 BI_GREEN+FN_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;A5 •	 BI_GREEN+FN_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;A6 ¶	 BI_GREEN+FN_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;A7 ß	 BI_GREEN+FN_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;A8 ®	 BI_GREEN+FI_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;A9 ©	 BI_GREEN+FI_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;AA ™	 BI_GREEN+FI_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;AB ´	 BI_GREEN+FI_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;AC ¨	 BI_GREEN+FI_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;AD ≠	 BI_GREEN+FI_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;AE Æ	 BI_GREEN+FI_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;AF Ø	 BI_GREEN+FI_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;B0 ∞	 BI_CYAN+FN_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;B1 ±	 BI_CYAN+FN_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;B2 ≤	 BI_CYAN+FN_GREEN 	
		db	B_WHITE+F_WHITE+B_BLINK	;B3 ≥	 BI_CYAN+FN_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;B4 ¥	 BI_CYAN+FN_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;B5 µ	 BI_CYAN+FN_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;B6 ∂	 BI_CYAN+FN_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;B7 ∑	 BI_CYAN+FN_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;B8 ∏	 BI_CYAN+FI_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;B9 π	 BI_CYAN+FI_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;BA ∫	 BI_CYAN+FI_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;BB ª	 BI_CYAN+FI_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;BC º	 BI_CYAN+FI_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;BD Ω	 BI_CYAN+FI_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;BE æ	 BI_CYAN+FI_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;BF ø	 BI_CYAN+FI_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;C0 ¿	 BI_RED+FN_BLACK		
		db	B_WHITE+F_BLACK+B_BLINK	;C1 ¡	 BI_RED+FN_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;C2 ¬	 BI_RED+FN_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;C3 √	 BI_RED+FN_CYAN  	
		db	B_WHITE+F_WHITE+B_BLINK	;C4 ƒ	 BI_RED+FN_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;C5 ≈	 BI_RED+FN_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;C6 ∆	 BI_RED+FN_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;C7 «	 BI_RED+FN_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;C8 »	 BI_RED+FI_BLACK		
		db	B_WHITE+F_BLACK+B_BLINK	;C9 …	 BI_RED+FI_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;CA  	 BI_RED+FI_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;CB À	 BI_RED+FI_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;CC Ã	 BI_RED+FI_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;CD Õ	 BI_RED+FI_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;CE Œ	 BI_RED+FI_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;CF œ	 BI_RED+FI_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;D0 –	 BI_MAGENTA+FN_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;D1 —	 BI_MAGENTA+FN_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;D2 “	 BI_MAGENTA+FN_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;D3 ”	 BI_MAGENTA+FN_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;D4 ‘	 BI_MAGENTA+FN_RED	
		db	B_WHITE+F_WHITE+B_BLINK	;D5 ’	 BI_MAGENTA+FN_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;D6 ÷	 BI_MAGENTA+FN_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;D7 ◊	 BI_MAGENTA+FN_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;D8 ÿ	 BI_MAGENTA+FI_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;D9 Ÿ	 BI_MAGENTA+FI_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;DA ⁄	 BI_MAGENTA+FI_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;DB €	 BI_MAGENTA+FI_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;DC ‹	 BI_MAGENTA+FI_RED	
		db	B_WHITE+F_BLACK+B_BLINK	;DD ›	 BI_MAGENTA+FI_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;DE ﬁ	 BI_MAGENTA+FI_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;DF ﬂ	 BI_MAGENTA+FI_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;E0 ‡	 BI_YELLOW+FN_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;E1 ·	 BI_YELLOW+FN_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;E2 ‚	 BI_YELLOW+FN_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;E3 „	 BI_YELLOW+FN_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;E4 ‰	 BI_YELLOW+FN_RED	
		db	B_WHITE+F_BLACK+B_BLINK	;E5 Â	 BI_YELLOW+FN_MAGENTA 	
		db	B_WHITE+F_WHITE+B_BLINK	;E6 Ê	 BI_YELLOW+FN_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;E7 Á	 BI_YELLOW+FN_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;E8 Ë	 BI_YELLOW+FI_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;E9 È	 BI_YELLOW+FI_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;EA Í	 BI_YELLOW+FI_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;EB Î	 BI_YELLOW+FI_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;EC Ï	 BI_YELLOW+FI_RED	
		db	B_WHITE+F_BLACK+B_BLINK	;ED Ì	 BI_YELLOW+FI_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;EE Ó	 BI_YELLOW+FI_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;EF Ô	 BI_YELLOW+FI_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;F0 	 BI_WHITE+FN_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;F1 Ò	 BI_WHITE+FN_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;F2 Ú	 BI_WHITE+FN_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;F3 Û	 BI_WHITE+FN_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;F4 Ù	 BI_WHITE+FN_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;F5 ı	 BI_WHITE+FN_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;F6 ˆ	 BI_WHITE+FN_YELLOW	
		db	B_WHITE+F_WHITE+B_BLINK	;F7 ˜	 BI_WHITE+FN_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;F8 ¯	 BI_WHITE+FI_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;F9 ˘	 BI_WHITE+FI_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;FA ˙	 BI_WHITE+FI_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;FB ˚	 BI_WHITE+FI_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;FC ¸	 BI_WHITE+FI_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;FD ˝	 BI_WHITE+FI_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;FE ˛	 BI_WHITE+FI_YELLOW	
		db	B_WHITE+F_WHITE+B_BLINK	;FF	 BI_WHITE+FI_WHITE      	

;==============================================================================
;
;	Thai print screen look up table
;
;==============================================================================
print_screen_table_vga	label	byte

		db	20h		;00 NUL
		db	20h		;01 SOH
		db	20h		;02 STX
		db	20h		;03 EXT
		db	20h		;04 EOT
		db	20h		;05 ENQ
		db	20h		;06 ACK
		db	20h		;07 BEL
		db	20h		;08 BS
		db	20h		;09 HT
		db	20h		;0A LF
		db	20h		;0B VT
		db	20h		;0C FF
		db	20h		;0D CR
		db	20h		;0E SO
		db	20h		;0F SI
		db	20h		;10 DLE
		db	20h		;11 DC1
		db	20h		;12 DC2 
		db	20h		;13 DC3
		db	20h		;14 DC4
		db	20h		;15 NAK
		db	20h		;16 SYN
		db	20h		;17 ETB
		db	0FDh		;18 CAN
		db	0FFh		;19 EM
		db	0FEh		;1A SUB
		db	0FCh		;1B ESC
		db	20h		;1C FS
		db	20h		;1D GS
		db	20h		;1E RS
		db	20h		;1F US
		db	20h		;20 SP
		db	21h		;21 !
		db	22h		;22 "
		db	23h		;23 #
		db	24h		;24 $
		db	25h		;25 %
		db	26h		;26 &
		db	27h		;27 '
		db	28h		;28 (
		db	29h		;29 )
		db	2Ah		;2A *
		db	2Bh		;2B +
		db	2Ch		;2C ,
		db	2Dh		;2D -
		db	2Eh		;2E .
		db	2Fh		;2F /
		db	30h		;30 0
		db	31h		;31 1
		db	32h		;32 2
		db	33h		;33 3
		db	34h		;34 4
		db	35h		;35 5
		db	36h		;36 6
		db	37h		;37 7
		db	38h		;38 8
		db	39h		;39 9
		db	3Ah		;3A :
		db	3Bh		;3B ;
		db	3Ch		;3C <
		db	3Dh		;3D =
		db	3Eh		;3E >
		db	3Fh		;3F ?
		db	40h		;40 @
		db	41h		;41 A
		db	42h		;42 B
		db	43h		;43 C
		db	44h		;44 D
		db	45h		;45 E
		db	46h		;46 F
		db	47h		;47 G
		db	48h		;48 H
		db	49h		;49 I
		db	4Ah		;4A J
		db	4Bh		;4B K
		db	4Ch		;4C L
		db	4Dh		;4D M
		db	4Eh		;4E N
		db	4Fh		;4F O
		db	50h		;50 P
		db	51h		;51 Q
		db	52h		;52 R
		db	53h		;53 S
		db	54h		;54 T
		db	55h		;55 U
		db	56h		;56 V
		db	57h		;57 W
		db	58h		;58 X
		db	59h		;59 Y
		db	5Ah		;5A Z
		db	5Bh		;5B [
		db	5Ch		;5C \
		db	5Dh		;5D ]
		db	5Eh		;5E ^
		db	5Fh		;5F _
		db	60h		;60 `
		db	61h		;61 a
		db	62h		;62 b
		db	63h		;63 c
		db	64h		;64 d
		db	65h		;65 e
		db	66h		;66 f
		db	67h		;67 g
		db	68h		;68 h
		db	69h		;69 i
		db	6Ah		;6A j
		db	6Bh		;6B k
		db	6Ch		;6C l
		db	6Dh		;6D m
		db	6Eh		;6E n
		db	6Fh		;6F o
		db	70h		;70 p
		db	71h		;71 q
		db	72h		;72 r
		db	73h		;73 s
		db	74h		;74 t
		db	75h		;75 u
		db	76h		;76 v
		db	77h		;77 w
		db	78h		;78 x
		db	79h		;79 y
		db	7Ah		;7A z
		db	7Bh		;7B {
		db	7Ch		;7C |
		db	7Dh		;7D }
		db	7Eh		;7E ~
		db	20h		;7F DEL
		db	80h		;80 Ä
		db	81h		;81 Å
		db	82h		;82 Ç
		db	83h		;83 É
		db	84h		;84 Ñ
		db	85h		;85 Ö
		db	86h		;86 Ü
		db	87h		;87 á
		db	88h		;88 à
		db	89h		;89 â
		db	8Ah		;8A ä
		db	8Bh		;8B ã
		db	8Ch		;8C å
		db	8Dh		;8D ç
		db	8Eh		;8E é
		db	8Fh		;8F è
		db	90h		;90 ê
		db	91h		;91 ë
		db	92h		;92 í
		db	93h		;93 ì
		db	94h		;94 î
		db	0EFh		;95 ï
		db	0EFh		;96 ñ
		db	0EFh		;97 ó
		db	0EFh		;98 ò
		db	0EFh		;99 ô
		db	0EFh		;9A ö
		db	0EFh		;9B õ
		db	0EFh		;9C ú
		db	0EFh		;9D ù
		db	0EFh		;9E û
		db	0EFh		;9F ü
		db	20h		;A0 †
		db	0A1h		;A1 °
		db	0A2h		;A2 ¢
		db	0A3h		;A3 £
		db	0A4h		;A4 §
		db	0A5h		;A5 •
		db	0A6h		;A6 ¶
		db	0A7h		;A7 ß
		db	0A8h		;A8 ®
		db	0A9h		;A9 ©
		db	0AAh		;AA ™
		db	0ABh		;AB ´
		db	0ACh		;AC ¨
		db	0ADh		;AD ≠
		db	0AEh		;AE Æ
		db	0AFh		;AF Ø
		db	0B0h		;B0 ∞
		db	0B1h		;B1 ±
		db	0B2h		;B2 ≤
		db	0B3h		;B3 ≥
		db	0B4h		;B4 ¥
		db	0B5h		;B5 µ
		db	0B6h		;B6 ∂
		db	0B7h		;B7 ∑
		db	0B8h		;B8 ∏
		db	0B9h		;B9 π
		db	0BAh		;BA ∫
		db	0BBh		;BB ª
		db	0BCh		;BC º
		db	0BDh		;BD Ω
		db	0BEh		;BE æ
		db	0BFh		;BF ø
		db	0C0h		;C0 ¿
		db	0C1h		;C1 ¡
		db	0C2h		;C2 ¬
		db	0C3h		;C3 √
		db	0C4h		;C4 ƒ
		db	0C5h		;C5 ≈
		db	0C6h		;C6 ∆
		db	0C7h		;C7 «
		db	0C8h		;C8 »
		db	0C9h		;C9 …
		db	0CAh		;CA  
		db	0CBh		;CB À
		db	0CCh		;CC Ã
		db	0CDh		;CD Õ
		db	0CEh		;CE Œ
		db	0CFh		;CF œ
		db	0D0h		;D0 –
		db	0D1h		;D1 —
		db	PSC_CASE_1	;D2 “
		db	0EFh		;D3 ”
		db	0D4h		;D4 ‘
		db	0D5h		;D5 ’
		db	0D6h		;D6 ÷
		db	0D7h		;D7 ◊
		db	0D8h		;D8 ÿ
		db	0D9h		;D9 Ÿ
		db	0DAh		;DA ⁄
		db	0DBh		;DB €
		db	0DCh		;DC ‹
		db	0DDh		;DD ›
		db	PSC_CASE_2	;DE ﬁ
		db	0DFh		;DF ﬂ
		db	0E0h		;E0 ‡
		db	0E1h		;E1 ·
		db	0EFh		;E2 ‚
		db	0EFh		;E3 „
		db	0EFh		;E4 ‰
		db	0EFh		;E5 Â
		db	0E6h		;E6 Ê
		db	0E7h		;E7 Á
		db	0E8h		;E8 Ë
		db	0E9h		;E9 È
		db	0EAh		;EA Í
		db	0EBh		;EB Î
		db	0ECh		;EC Ï
		db	0EDh		;ED Ì
		db	0EEh		;EE Ó
		db	0EFh		;EF Ô
		db	0F0h		;F0 
		db	0F1h		;F1 Ò
		db	0F2h		;F2 Ú
		db	0F3h		;F3 Û
		db	0F4h		;F4 Ù
		db	0F5h		;F5 ı
		db	0F6h		;F6 ˆ
		db	0F7h		;F7 ˜
		db	0F8h		;F8 ¯
		db	0F9h		;F9 ˘
		db	0FAh		;FA ˙
		db	0FBh		;FB ˚
		db	0EFh		;FC ¸
		db	0EFh		;FD ˝
		db	0EFh		;FE ˛
		db	20h		;FF

row_offset_table	label	word
		dw	0 * VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	1 * VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	2 * VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	3 * VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	4 * VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	5 * VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	6 * VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	7 * VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	8 * VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	9 * VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	10* VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	11* VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	12* VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	13* VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	14* VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	15* VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	16* VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	17* VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	18* VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	19* VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	20* VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	21* VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	22* VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	23* VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT
		dw	24* VGA_SCAN_LINE_SIZE * VGA_CHAR_HEIGHT

scan_line_offset_table	label	word
		dw	0 * VGA_SCAN_LINE_SIZE
		dw	1 * VGA_SCAN_LINE_SIZE
		dw	2 * VGA_SCAN_LINE_SIZE
		dw	3 * VGA_SCAN_LINE_SIZE
		dw	4 * VGA_SCAN_LINE_SIZE
		dw	5 * VGA_SCAN_LINE_SIZE
		dw	6 * VGA_SCAN_LINE_SIZE
		dw	7 * VGA_SCAN_LINE_SIZE
		dw	8 * VGA_SCAN_LINE_SIZE
		dw	9 * VGA_SCAN_LINE_SIZE
		dw	10* VGA_SCAN_LINE_SIZE
		dw	11* VGA_SCAN_LINE_SIZE
		dw	12* VGA_SCAN_LINE_SIZE
		dw	13* VGA_SCAN_LINE_SIZE
		dw	14* VGA_SCAN_LINE_SIZE
		dw	15* VGA_SCAN_LINE_SIZE
		dw	16* VGA_SCAN_LINE_SIZE
		dw	17* VGA_SCAN_LINE_SIZE
		dw	18* VGA_SCAN_LINE_SIZE
		dw	19* VGA_SCAN_LINE_SIZE
		dw	20* VGA_SCAN_LINE_SIZE
		dw	21* VGA_SCAN_LINE_SIZE
		dw	22* VGA_SCAN_LINE_SIZE
		dw	23* VGA_SCAN_LINE_SIZE
		dw	24* VGA_SCAN_LINE_SIZE

font_width_mask_table	label	word
		dw	1000000000000000b	;width = 1 dot
		dw	1100000000000000b	;width = 2 dot
		dw	1110000000000000b	;width = 3 dot
		dw	1111000000000000b	;width = 4 dot
		dw	1111100000000000b	;width = 5 dot
		dw	1111110000000000b	;width = 6 dot
		dw	1111111000000000b	;width = 7 dot
		dw	1111111100000000b	;width = 8 dot
		dw	1111111110000000b	;width = 9 dot
		dw	1111111111000000b	;width = 10 dot
		dw	1111111111100000b	;width = 11 dot
		dw	1111111111110000b	;width = 12 dot
		dw	1111111111111000b	;width = 13 dot
		dw	1111111111111100b	;width = 14 dot
		dw	1111111111111110b	;width = 15 dot
		dw	1111111111111111b	;width = 16 dot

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

VGA_CURSOR_HEIGHT	=	VGA_CHAR_HEIGHT
VGA_CURSOR_DOT_WIDTH	=	5
cursor_font_image	label	byte
		db	10001000b	; *...*...  0
		db	01010000b	; .*.*....  1
		db	00100000b	; ..*.....  2
		db	00100000b	; ..*.....  3
		db	00100000b	; ..*.....  4
		db	00100000b	; ..*.....  5
		db	00100000b	; ..*.....  6
		db	00100000b	; ..*.....  7
		db	00100000b	; ..*.....  8
		db	00100000b	; ..*.....  9
		db	00100000b	; ..*.....  10
		db	00100000b	; ..*.....  11
		db	00100000b	; ..*.....  12
		db	00100000b	; ..*.....  13
		db	00100000b	; ..*.....  14
		db	00100000b	; ..*.....  15
		db	00100000b	; ..*.....  16
		db	01010000b	; .*.*....  17
		db	10001000b	; *...*...  18


;==============================================================================
;
;	Enchance Display font table
;
;==============================================================================
enchance_disp_table_vga	label	word
vc10_font	label	word

	dw	vc10_00, vc10_01, vc10_02, vc10_03
	dw	vc10_04, vc10_05, vc10_06, vc10_07
	dw	vc10_08, vc10_09, vc10_0a, vc10_0b
	dw	vc10_0c, vc10_0d, vc10_0e, vc10_0f

	dw	vc10_10, vc10_11, vc10_12, vc10_13
	dw	vc10_14, vc10_15, vc10_16, vc10_17
	dw	vc10_18, vc10_19, vc10_1a, vc10_1b
	dw	vc10_1c, vc10_1d, vc10_1e, vc10_1f

	dw	vc10_20, vc10_21, vc10_22, vc10_23
	dw	vc10_24, vc10_25, vc10_26, vc10_27
	dw	vc10_28, vc10_29, vc10_2a, vc10_2b
	dw	vc10_2c, vc10_2d, vc10_2e, vc10_2f

	dw	vc10_30, vc10_31, vc10_32, vc10_33
	dw	vc10_34, vc10_35, vc10_36, vc10_37
	dw	vc10_38, vc10_39, vc10_3a, vc10_3b
	dw	vc10_3c, vc10_3d, vc10_3e, vc10_3f

	dw	vc10_40, vc10_41, vc10_42, vc10_43
	dw	vc10_44, vc10_45, vc10_46, vc10_47
	dw	vc10_48, vc10_49, vc10_4a, vc10_4b
	dw	vc10_4c, vc10_4d, vc10_4e, vc10_4f

	dw	vc10_50, vc10_51, vc10_52, vc10_53
	dw	vc10_54, vc10_55, vc10_56, vc10_57
	dw	vc10_58, vc10_59, vc10_5a, vc10_5b
	dw	vc10_5c, vc10_5d, vc10_5e, vc10_5f

	dw	vc10_60, vc10_61, vc10_62, vc10_63
	dw	vc10_64, vc10_65, vc10_66, vc10_67
	dw	vc10_68, vc10_69, vc10_6a, vc10_6b
	dw	vc10_6c, vc10_6d, vc10_6e, vc10_6f

	dw	vc10_70, vc10_71, vc10_72, vc10_73
	dw	vc10_74, vc10_75, vc10_76, vc10_77
	dw	vc10_78, vc10_79, vc10_7a, vc10_7b
	dw	vc10_7c, vc10_7d, vc10_7e, vc10_7f

	dw	vc10_00, vc10_00, vc10_00, vc10_00
	dw	vc10_00, vc10_00, vc10_00, vc10_00
	dw	vc10_00, vc10_00, vc10_00, vc10_00
	dw	vc10_00, vc10_00, vc10_00, vc10_00

	dw	vc10_00, vc10_00, vc10_00, vc10_00
	dw	vc10_00, vc10_95, vc10_96, vc10_97
	dw	vc10_98, vc10_99, vc10_9a, vc10_9b
	dw	vc10_9c, vc10_9d, vc10_9e, vc10_9f

	dw	vc10_20, vc10_a1, vc10_a2, vc10_a3
	dw	vc10_a4, vc10_a5, vc10_a6, vc10_a7
	dw	vc10_a8, vc10_a9, vc10_aa, vc10_ab
	dw	vc10_ac, vc10_ad, vc10_ae, vc10_af

	dw	vc10_b0, vc10_b1, vc10_b2, vc10_b3
	dw	vc10_b4, vc10_b5, vc10_b6, vc10_b7
	dw	vc10_b8, vc10_b9, vc10_ba, vc10_bb
	dw	vc10_bc, vc10_bd, vc10_be, vc10_bf

	dw	vc10_c0, vc10_c1, vc10_c2, vc10_c3
	dw	vc10_c4, vc10_c5, vc10_c6, vc10_c7
	dw	vc10_c8, vc10_c9, vc10_ca, vc10_cb
	dw	vc10_cc, vc10_cd, vc10_ce, vc10_cf

	dw	vc10_d0, vc10_d1, vc10_d2, vc10_d3
	dw	vc10_d4, vc10_d5, vc10_d6, vc10_d7
	dw	vc10_d8, vc10_d9, vc10_da, vc10_00
	dw	vc10_00, vc10_00, vc10_00, vc10_df

	dw	vc10_e0, vc10_e1, vc10_e2, vc10_e3
	dw	vc10_e4, vc10_e5, vc10_e6, vc10_e7
	dw	vc10_e8, vc10_e9, vc10_ea, vc10_eb
	dw	vc10_ec, vc10_ed, vc10_ee, vc10_ef

	dw	vc10_f0, vc10_f1, vc10_f2, vc10_f3
	dw	vc10_f4, vc10_f5, vc10_f6, vc10_f7
	dw	vc10_f8, vc10_f9, vc10_fa, vc10_fb
	dw	vc10_fc, vc10_fd, vc10_fe, vc10_ff

	dw	vc10_100, vc10_101, vc10_102, vc10_103
	dw	vc10_104, vc10_105, vc10_106, vc10_107
	dw	vc10_108, vc10_109, vc10_10a, vc10_10b
	dw	vc10_10c, vc10_10d, vc10_10e, vc10_10f

	dw	vc10_110, vc10_111, vc10_112, vc10_113
	dw	vc10_114, vc10_115, vc10_116, vc10_117
	dw	vc10_118

;= $00 0
vc10_00 label	byte
	db	NORMAL_FONT
	db	5,10
	db	11111100b	; ******..  5
	db	10000100b	; *....*..  6
	db	10000100b	; *....*..  7
	db	10000100b	; *....*..  8
	db	10000100b	; *....*..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	11111100b	; ******.. 14
;= $01 1
vc10_01 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01111000b	; .****...  7
	db	10000100b	; *....*..  8
	db	10110100b	; **..**..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10110100b	; *.**.*.. 12
	db	10000100b	; *....*.. 13
	db	01111000b	; .****... 14
;= $02 2
vc10_02 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01111000b	; .****...  7
	db	11111100b	; ******..  8
	db	10110100b	; *.**.*..  9
	db	11111100b	; ******.. 10
	db	11111100b	; ******.. 11
	db	10000100b	; *....*.. 12
	db	11111100b	; ******.. 13
	db	01111000b	; .****... 14
;= $03 3
vc10_03 label	byte
	db	NORMAL_FONT
	db	7,7
	db	01000100b	; .*...*..  7
	db	11101110b	; ***.***.  8
	db	11111110b	; *******.  9
	db	11111110b	; *******. 10
	db	01111100b	; .*****.. 11
	db	00111000b	; ..***... 12
	db	00010000b	; ...*.... 13
;= $04 4
vc10_04 label	byte
	db	NORMAL_FONT
	db	7,7
	db	00010000b	; ...*....  7
	db	00111000b	; ..***...  8
	db	01111100b	; .*****..  9
	db	11111110b	; *******. 10
	db	01111100b	; .*****.. 11
	db	00111000b	; ..***... 12
	db	00010000b	; ...*.... 13
;= $05 5
vc10_05 label	byte
	db	NORMAL_FONT
	db	7,8
	db	00010000b	; ...*....  7
	db	00111000b	; ..***...  8
	db	00010000b	; ...*....  9
	db	01010100b	; .*.*.*.. 10
	db	11111110b	; *******. 11
	db	01010100b	; .*.*.*.. 12
	db	00010000b	; ...*.... 13
	db	00111000b	; ..***... 14
;= $06 6
vc10_06 label	byte
	db	NORMAL_FONT
	db	7,8
	db	00010000b	; ...*....  7
	db	00111000b	; ..***...  8
	db	01111100b	; .*****..  9
	db	11111110b	; *******. 10
	db	11111110b	; *******. 11
	db	01010100b	; .*.*.*.. 12
	db	00010000b	; ...*.... 13
	db	00111000b	; ..***... 14
;= $07 7
vc10_07 label	byte
	db	NORMAL_FONT
	db	8,4
	db	00011000b	; ...**...  8
	db	00111100b	; ..****..  9
	db	00111100b	; ..****.. 10
	db	00011000b	; ...**... 11
;= $08 8
vc10_08 label	byte
	db	NORMAL_FONT
	db	4,14
	db	11111110b	; *******.  4
	db	11111110b	; *******.  5
	db	11111110b	; *******.  6
	db	11111110b	; *******.  7
	db	11101110b	; ***.***.  8
	db	11000110b	; **...**.  9
	db	11000110b	; **...**. 10
	db	11101110b	; ***.***. 11
	db	11111110b	; *******. 12
	db	11111110b	; *******. 13
	db	11111110b	; *******. 14
	db	11111110b	; *******. 15
	db	11111110b	; *******. 16
	db	11111110b	; *******. 17
;= $09 9
vc10_09 label	byte
	db	NORMAL_FONT
	db	8,6
	db	00111100b	; ..****..  8
	db	01100110b	; .**..**.  9
	db	01000010b	; .*....*. 10
	db	01000010b	; .*....*. 11
	db	01100110b	; .**..**. 12
	db	00111100b	; ..****.. 13
;= $0a 10
vc10_0a label	byte
	db	NORMAL_FONT
	db	4,14
	db	11111110b	; *******.  4
	db	11111110b	; *******.  5
	db	11111110b	; *******.  6
	db	11111110b	; *******.  7
	db	11000110b	; **...**.  8
	db	10010010b	; *..*..*.  9
	db	10111010b	; *.***.*. 10
	db	10111010b	; *.***.*. 11
	db	10010010b	; *..*..*. 12
	db	11000110b	; **...**. 13
	db	11111110b	; *******. 14
	db	11111110b	; *******. 15
	db	11111110b	; *******. 16
	db	11111110b	; *******. 17
;= $0b 11
vc10_0b label	byte
	db	NORMAL_FONT
	db	6,9
	db	00011110b	; ...****.  6
	db	00000110b	; .....**.  7
	db	00001010b	; ....*.*.  8
	db	00010000b	; ...*....  9
	db	01111000b	; .****... 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	01111000b	; .****... 14
;= $0c 12
vc10_0c label	byte
	db	NORMAL_FONT
	db	6,9
	db	00111100b	; ..****..  6
	db	01000010b	; .*....*.  7
	db	01000010b	; .*....*.  8
	db	01000010b	; .*....*.  9
	db	00111100b	; ..****.. 10
	db	00011000b	; ...**... 11
	db	01111110b	; .******. 12
	db	00011000b	; ...**... 13
	db	00011000b	; ...**... 14
;= $0d 13
vc10_0d label	byte
	db	NORMAL_FONT
	db	6,9
	db	00011110b	; ...****.  6
	db	00010000b	; ...*....  7
	db	00011110b	; ...****.  8
	db	00010000b	; ...*....  9
	db	00010000b	; ...*.... 10
	db	00010000b	; ...*.... 11
	db	01110000b	; .***.... 12
	db	11110000b	; ****.... 13
	db	11100000b	; ***..... 14
;= $0e 14
vc10_0e label	byte
	db	NORMAL_FONT
	db	6,10
	db	00111110b	; ..*****.  6
	db	00100010b	; ..*...*.  7
	db	00111110b	; ..*****.  8
	db	00100010b	; ..*...*.  9
	db	00100010b	; ..*...*. 10
	db	00100010b	; ..*...*. 11
	db	00101110b	; ..*.***. 12
	db	11101110b	; ***.***. 13
	db	11101100b	; ***.**.. 14
	db	11000000b	; **...... 15
;= $0f 15
vc10_0f label	byte
	db	NORMAL_FONT
	db	6,9
	db	00010000b	; ...*....  6
	db	10010010b	; *..*..*.  7
	db	01010100b	; .*.*.*..  8
	db	00111000b	; ..***...  9
	db	11101110b	; ***.***. 10
	db	00111000b	; ..***... 11
	db	01010100b	; .*.*.*.. 12
	db	10010010b	; *..*..*. 13
	db	00010000b	; ...*.... 14
;= $10 16
vc10_10 label	byte
	db	NORMAL_FONT
	db	6,9
	db	10000000b	; *.......  6
	db	11000000b	; **......  7
	db	11100000b	; ***.....  8
	db	11110000b	; ****....  9
	db	11111000b	; *****... 10
	db	11110000b	; ****.... 11
	db	11100000b	; ***..... 12
	db	11000000b	; **...... 13
	db	10000000b	; *....... 14
;= $11 17
vc10_11 label	byte
	db	NORMAL_FONT
	db	6,9
	db	00001000b	; ....*...  6
	db	00011000b	; ...**...  7
	db	00111000b	; ..***...  8
	db	01111000b	; .****...  9
	db	11111000b	; *****... 10
	db	01111000b	; .****... 11
	db	00111000b	; ..***... 12
	db	00011000b	; ...**... 13
	db	00001000b	; ....*... 14
;= $12 18
vc10_12 label	byte
	db	NORMAL_FONT
	db	6,9
	db	00100000b	; ..*.....  6
	db	01110000b	; .***....  7
	db	10101000b	; *.*.*...  8
	db	00100000b	; ..*.....  9
	db	00100000b	; ..*..... 10
	db	00100000b	; ..*..... 11
	db	10101000b	; *.*.*... 12
	db	01110000b	; .***.... 13
	db	00100000b	; ..*..... 14
;= $13 19
vc10_13 label	byte
	db	NORMAL_FONT
	db	5,10
	db	10001000b	; *...*...  5
	db	10001000b	; *...*...  6
	db	10001000b	; *...*...  7
	db	10001000b	; *...*...  8
	db	10001000b	; *...*...  9
	db	10001000b	; *...*... 10
	db	10001000b	; *...*... 11
	db	00000000b	; ........ 12
	db	10001000b	; *...*... 13
	db	10001000b	; *...*... 14
;= $14 20
vc10_14 label	byte
	db	NORMAL_FONT
	db	6,9
	db	00111100b	; ..****..  6
	db	01010100b	; .*.*.*..  7
	db	01010100b	; .*.*.*..  8
	db	01010100b	; .*.*.*..  9
	db	00110100b	; ..**.*.. 10
	db	00010100b	; ...*.*.. 11
	db	00010100b	; ...*.*.. 12
	db	00010100b	; ...*.*.. 13
	db	00010100b	; ...*.*.. 14
;= $15 21
vc10_15 label	byte
	db	NORMAL_FONT
	db	5,11
	db	01111000b	; .****...  5
	db	10000100b	; *....*..  6
	db	01000000b	; .*......  7
	db	01111000b	; .****...  8
	db	10000100b	; *....*..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	01111000b	; .****... 12
	db	00001000b	; ....*... 13
	db	10000100b	; *....*.. 14
	db	01111000b	; .****... 15
;= $16 22
vc10_16 label	byte
	db	NORMAL_FONT
	db	12,3
	db	11111110b	; *******. 12
	db	11111110b	; *******. 13
	db	11111110b	; *******. 14
;= $17 23
vc10_17 label	byte
	db	NORMAL_FONT
	db	5,10
	db	00100000b	; ..*.....  5
	db	01110000b	; .***....  6
	db	10101000b	; *.*.*...  7
	db	00100000b	; ..*.....  8
	db	00100000b	; ..*.....  9
	db	00100000b	; ..*..... 10
	db	10101000b	; *.*.*... 11
	db	01110000b	; .***.... 12
	db	00100000b	; ..*..... 13
	db	11111000b	; *****... 14
;= $18 24
vc10_18 label	byte
	db	NORMAL_FONT
	db	6,9
	db	00100000b	; ..*.....  6
	db	01110000b	; .***....  7
	db	10101000b	; *.*.*...  8
	db	00100000b	; ..*.....  9
	db	00100000b	; ..*..... 10
	db	00100000b	; ..*..... 11
	db	00100000b	; ..*..... 12
	db	00100000b	; ..*..... 13
	db	00100000b	; ..*..... 14
;= $19 25
vc10_19 label	byte
	db	NORMAL_FONT
	db	6,9
	db	00100000b	; ..*.....  6
	db	00100000b	; ..*.....  7
	db	00100000b	; ..*.....  8
	db	00100000b	; ..*.....  9
	db	00100000b	; ..*..... 10
	db	00100000b	; ..*..... 11
	db	10101000b	; *.*.*... 12
	db	01110000b	; .***.... 13
	db	00100000b	; ..*..... 14
;= $1a 26
vc10_1a label	byte
	db	NORMAL_FONT
	db	8,5
	db	00001000b	; ....*...  8
	db	00000100b	; .....*..  9
	db	11111110b	; *******. 10
	db	00000100b	; .....*.. 11
	db	00001000b	; ....*... 12
;= $1b 27
vc10_1b label	byte
	db	NORMAL_FONT
	db	8,5
	db	00100000b	; ..*.....  8
	db	01000000b	; .*......  9
	db	11111110b	; *******. 10
	db	01000000b	; .*...... 11
	db	00100000b	; ..*..... 12
;= $1c 28
vc10_1c label	byte
	db	NORMAL_FONT
	db	9,4
	db	01000000b	; .*......  9
	db	01000000b	; .*...... 10
	db	01000000b	; .*...... 11
	db	01111110b	; .******. 12
;= $1d 29
vc10_1d label	byte
	db	NORMAL_FONT
	db	8,5
	db	00101000b	; ..*.*...  8
	db	01000100b	; .*...*..  9
	db	11111110b	; *******. 10
	db	01000100b	; .*...*.. 11
	db	00101000b	; ..*.*... 12
;= $1e 30
vc10_1e label	byte
	db	NORMAL_FONT
	db	10,8
	db	00010000b	; ...*.... 10
	db	00010000b	; ...*.... 11
	db	00111000b	; ..***... 12
	db	00111000b	; ..***... 13
	db	01111100b	; .*****.. 14
	db	01111100b	; .*****.. 15
	db	11111110b	; *******. 16
	db	11111110b	; *******. 17
;= $1f 31
vc10_1f label	byte
	db	NORMAL_FONT
	db	4,8
	db	11111110b	; *******.  4
	db	11111110b	; *******.  5
	db	01111100b	; .*****..  6
	db	01111100b	; .*****..  7
	db	00111000b	; ..***...  8
	db	00111000b	; ..***...  9
	db	00010000b	; ...*.... 10
	db	00010000b	; ...*.... 11
;= $20 34
vc10_20 label	byte
	db	NORMAL_FONT
	db	19,0
	db	00000000b	; ........  0
	db	00000000b	; ........  1
	db	00000000b	; ........  2
	db	00000000b	; ........  3
	db	00000000b	; ........  4
	db	00000000b	; ........  5
	db	00000000b	; ........  6
	db	00000000b	; ........  7
	db	00000000b	; ........  8
	db	00000000b	; ........  9
	db	00000000b	; ........  10
	db	00000000b	; ........  11
	db	00000000b	; ........  12
	db	00000000b	; ........  13
	db	00000000b	; ........  14
	db	00000000b	; ........  15
	db	00000000b	; ........  16
	db	00000000b	; ........  17
	db	00000000b	; ........  18
;= $21 33
vc10_21 label	byte
	db	NORMAL_FONT
	db	5,10
	db	00010000b	; ...*....  5
	db	00010000b	; ...*....  6
	db	00010000b	; ...*....  7
	db	00010000b	; ...*....  8
	db	00010000b	; ...*....  9
	db	00010000b	; ...*.... 10
	db	00010000b	; ...*.... 11
	db	00000000b	; ........ 12
	db	00010000b	; ...*.... 13
	db	00010000b	; ...*.... 14
;= $22 34
vc10_22 label	byte
	db	NORMAL_FONT
	db	5,4
	db	01001000b	; .*..*...  5
	db	01001000b	; .*..*...  6
	db	01001000b	; .*..*...  7
	db	01001000b	; .*..*...  8
;= $23 35
vc10_23 label	byte
	db	NORMAL_FONT
	db	6,9
	db	01001000b	; .*..*...  6
	db	01001000b	; .*..*...  7
	db	11111100b	; ******..  8
	db	01001000b	; .*..*...  9
	db	01001000b	; .*..*... 10
	db	01001000b	; .*..*... 11
	db	11111100b	; ******.. 12
	db	01001000b	; .*..*... 13
	db	01001000b	; .*..*... 14
;= $24 36
vc10_24 label	byte
	db	NORMAL_FONT
	db	5,11
	db	00100000b	; ..*.....  5
	db	01110000b	; .***....  6
	db	10101000b	; *.*.*...  7
	db	10100000b	; *.*.....  8
	db	10100000b	; *.*.....  9
	db	01110000b	; .***.... 10
	db	00101000b	; ..*.*... 11
	db	00101000b	; ..*.*... 12
	db	10101000b	; *.*.*... 13
	db	01110000b	; .***.... 14
	db	00100000b	; ..*..... 15
;= $25 37
vc10_25 label	byte
	db	NORMAL_FONT
	db	6,9
	db	01100010b	; .**...*.  6
	db	10010010b	; *..*..*.  7
	db	01100100b	; .**..*..  8
	db	00001000b	; ....*...  9
	db	00010000b	; ...*.... 10
	db	00100000b	; ..*..... 11
	db	01001100b	; .*..**.. 12
	db	10010010b	; *..*..*. 13
	db	10001100b	; *...**.. 14
;= $26 38
vc10_26 label	byte
	db	NORMAL_FONT
	db	6,9
	db	00111000b	; ..***...  6
	db	01000100b	; .*...*..  7
	db	01000100b	; .*...*..  8
	db	00111000b	; ..***...  9
	db	01010010b	; .*.*..*. 10
	db	10001100b	; *...**.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	01111010b	; .****.*. 14
;= $27 39
vc10_27 label	byte
	db	NORMAL_FONT
	db	5,4
	db	00110000b	; ..**....  5
	db	00010000b	; ...*....  6
	db	00010000b	; ...*....  7
	db	00100000b	; ..*.....  8
;= $28 40
vc10_28 label	byte
	db	NORMAL_FONT
	db	5,10
	db	00001000b	; ....*...  5
	db	00010000b	; ...*....  6
	db	00100000b	; ..*.....  7
	db	00100000b	; ..*.....  8
	db	00100000b	; ..*.....  9
	db	00100000b	; ..*..... 10
	db	00100000b	; ..*..... 11
	db	00100000b	; ..*..... 12
	db	00010000b	; ...*.... 13
	db	00001000b	; ....*... 14
;= $29 41
vc10_29 label	byte
	db	NORMAL_FONT
	db	5,10
	db	00100000b	; ..*.....  5
	db	00010000b	; ...*....  6
	db	00001000b	; ....*...  7
	db	00001000b	; ....*...  8
	db	00001000b	; ....*...  9
	db	00001000b	; ....*... 10
	db	00001000b	; ....*... 11
	db	00001000b	; ....*... 12
	db	00010000b	; ...*.... 13
	db	00100000b	; ..*..... 14
;= $2a 42
vc10_2a label	byte
	db	NORMAL_FONT
	db	6,7
	db	00010000b	; ...*....  6
	db	01010100b	; .*.*.*..  7
	db	00111000b	; ..***...  8
	db	11111110b	; *******.  9
	db	00111000b	; ..***... 10
	db	01010100b	; .*.*.*.. 11
	db	00010000b	; ...*.... 12
;= $2b 43
vc10_2b label	byte
	db	NORMAL_FONT
	db	6,7
	db	00010000b	; ...*....  6
	db	00010000b	; ...*....  7
	db	00010000b	; ...*....  8
	db	11111110b	; *******.  9
	db	00010000b	; ...*.... 10
	db	00010000b	; ...*.... 11
	db	00010000b	; ...*.... 12
;= $2c 44
vc10_2c label	byte
	db	NORMAL_FONT
	db	13,4
	db	00110000b	; ..**.... 13
	db	00110000b	; ..**.... 14
	db	00010000b	; ...*.... 15
	db	00100000b	; ..*..... 16
;= $2d 45
vc10_2d label	byte
	db	NORMAL_FONT
	db	9,1
	db	01111110b	; .******.  9
;= $2e 46
vc10_2e label	byte
	db	NORMAL_FONT
	db	13,2
	db	00011000b	; ...**... 13
	db	00011000b	; ...**... 14
;= $2f 47
vc10_2f label	byte
	db	NORMAL_FONT
	db	5,10
	db	00000100b	; .....*..  5
	db	00000100b	; .....*..  6
	db	00001000b	; ....*...  7
	db	00001000b	; ....*...  8
	db	00010000b	; ...*....  9
	db	00010000b	; ...*.... 10
	db	00100000b	; ..*..... 11
	db	00100000b	; ..*..... 12
	db	01000000b	; .*...... 13
	db	01000000b	; .*...... 14
;= $30 48
vc10_30 label	byte
	db	NORMAL_FONT
	db	5,10
	db	01111000b	; .****...  5
	db	10000100b	; *....*..  6
	db	10000100b	; *....*..  7
	db	10001100b	; *...**..  8
	db	10010100b	; *..*.*..  9
	db	10100100b	; *.*..*.. 10
	db	11000100b	; **...*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	01111000b	; .****... 14
;= $31 49
vc10_31 label	byte
	db	NORMAL_FONT
	db	5,10
	db	00010000b	; ...*....  5
	db	00110000b	; ..**....  6
	db	01010000b	; .*.*....  7
	db	10010000b	; *..*....  8
	db	00010000b	; ...*....  9
	db	00010000b	; ...*.... 10
	db	00010000b	; ...*.... 11
	db	00010000b	; ...*.... 12
	db	00010000b	; ...*.... 13
	db	01111100b	; .*****.. 14
;= $32 50
vc10_32 label	byte
	db	NORMAL_FONT
	db	5,10
	db	01111000b	; .****...  5
	db	10000100b	; *....*..  6
	db	00000100b	; .....*..  7
	db	00000100b	; .....*..  8
	db	00001000b	; ....*...  9
	db	00010000b	; ...*.... 10
	db	00100000b	; ..*..... 11
	db	01000000b	; .*...... 12
	db	10000000b	; *....... 13
	db	11111100b	; ******.. 14
;= $33 51
vc10_33 label	byte
	db	NORMAL_FONT
	db	5,10
	db	01111000b	; .****...  5
	db	10000100b	; *....*..  6
	db	00000100b	; .....*..  7
	db	00000100b	; .....*..  8
	db	00111000b	; ..***...  9
	db	00000100b	; .....*.. 10
	db	00000100b	; .....*.. 11
	db	00000100b	; .....*.. 12
	db	10000100b	; *....*.. 13
	db	01111000b	; .****... 14
;= $34 52
vc10_34 label	byte
	db	NORMAL_FONT
	db	5,10
	db	00000100b	; .....*..  5
	db	00001100b	; ....**..  6
	db	00010100b	; ...*.*..  7
	db	00100100b	; ..*..*..  8
	db	01000100b	; .*...*..  9
	db	10000100b	; *....*.. 10
	db	11111110b	; *******. 11
	db	00000100b	; .....*.. 12
	db	00000100b	; .....*.. 13
	db	00011110b	; ...****. 14
;= $35 53
vc10_35 label	byte
	db	NORMAL_FONT
	db	5,10
	db	11111100b	; ******..  5
	db	10000000b	; *.......  6
	db	10000000b	; *.......  7
	db	10000000b	; *.......  8
	db	11111000b	; *****...  9
	db	00000100b	; .....*.. 10
	db	00000100b	; .....*.. 11
	db	00000100b	; .....*.. 12
	db	10000100b	; *....*.. 13
	db	01111000b	; .****... 14
;= $36 54
vc10_36 label	byte
	db	NORMAL_FONT
	db	5,10
	db	01111000b	; .****...  5
	db	10000000b	; *.......  6
	db	10000000b	; *.......  7
	db	10000000b	; *.......  8
	db	11111000b	; *****...  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	01111000b	; .****... 14
;= $37 55
vc10_37 label	byte
	db	NORMAL_FONT
	db	5,10
	db	11111100b	; ******..  5
	db	00000100b	; .....*..  6
	db	00000100b	; .....*..  7
	db	00001000b	; ....*...  8
	db	00010000b	; ...*....  9
	db	00100000b	; ..*..... 10
	db	00100000b	; ..*..... 11
	db	00100000b	; ..*..... 12
	db	00100000b	; ..*..... 13
	db	00100000b	; ..*..... 14
;= $38 56
vc10_38 label	byte
	db	NORMAL_FONT
	db	5,10
	db	00111000b	; ..***...  5
	db	01000100b	; .*...*..  6
	db	10000010b	; *.....*.  7
	db	01000100b	; .*...*..  8
	db	00111000b	; ..***...  9
	db	01000100b	; .*...*.. 10
	db	10000010b	; *.....*. 11
	db	10000010b	; *.....*. 12
	db	01000100b	; .*...*.. 13
	db	00111000b	; ..***... 14
;= $39 57
vc10_39 label	byte
	db	NORMAL_FONT
	db	5,10
	db	01111000b	; .****...  5
	db	10000100b	; *....*..  6
	db	10000100b	; *....*..  7
	db	10000100b	; *....*..  8
	db	10000100b	; *....*..  9
	db	01111100b	; .*****.. 10
	db	00000100b	; .....*.. 11
	db	00000100b	; .....*.. 12
	db	00000100b	; .....*.. 13
	db	01111000b	; .****... 14
;= $3a 58
vc10_3a label	byte
	db	NORMAL_FONT
	db	7,6
	db	00011000b	; ...**...  7
	db	00011000b	; ...**...  8
	db	00000000b	; ........  9
	db	00000000b	; ........ 10
	db	00011000b	; ...**... 11
	db	00011000b	; ...**... 12
;= $3b 59
vc10_3b label	byte
	db	NORMAL_FONT
	db	9,8
	db	00011000b	; ...**...  9
	db	00011000b	; ...**... 10
	db	00000000b	; ........ 11
	db	00000000b	; ........ 12
	db	00011000b	; ...**... 13
	db	00011000b	; ...**... 14
	db	00001000b	; ....*... 15
	db	00010000b	; ...*.... 16
;= $3c 60
vc10_3c label	byte
	db	NORMAL_FONT
	db	6,9
	db	00000100b	; .....*..  6
	db	00001000b	; ....*...  7
	db	00010000b	; ...*....  8
	db	00100000b	; ..*.....  9
	db	01000000b	; .*...... 10
	db	00100000b	; ..*..... 11
	db	00010000b	; ...*.... 12
	db	00001000b	; ....*... 13
	db	00000100b	; .....*.. 14
;= $3d 61
vc10_3d label	byte
	db	NORMAL_FONT
	db	8,4
	db	01111110b	; .******.  8
	db	00000000b	; ........  9
	db	00000000b	; ........ 10
	db	01111110b	; .******. 11
;= $3e 62
vc10_3e label	byte
	db	NORMAL_FONT
	db	6,9
	db	01000000b	; .*......  6
	db	00100000b	; ..*.....  7
	db	00010000b	; ...*....  8
	db	00001000b	; ....*...  9
	db	00000100b	; .....*.. 10
	db	00001000b	; ....*... 11
	db	00010000b	; ...*.... 12
	db	00100000b	; ..*..... 13
	db	01000000b	; .*...... 14
;= $3f 63
vc10_3f label	byte
	db	NORMAL_FONT
	db	5,10
	db	01111000b	; .****...  5
	db	10000100b	; *....*..  6
	db	00000100b	; .....*..  7
	db	00000100b	; .....*..  8
	db	00001000b	; ....*...  9
	db	00010000b	; ...*.... 10
	db	00100000b	; ..*..... 11
	db	00000000b	; ........ 12
	db	00100000b	; ..*..... 13
	db	00100000b	; ..*..... 14
;= $40 64
vc10_40 label	byte
	db	NORMAL_FONT
	db	6,9
	db	01111000b	; .****...  6
	db	10000100b	; *....*..  7
	db	11110100b	; ****.*..  8
	db	11010100b	; **.*.*..  9
	db	11010100b	; **.*.*.. 10
	db	11010100b	; **.*.*.. 11
	db	10111000b	; *.***... 12
	db	10000000b	; *....... 13
	db	01111000b	; .****... 14
;= $41 65
vc10_41 label	byte
	db	NORMAL_FONT
	db	5,10
	db	00110000b	; ..**....  5
	db	01001000b	; .*..*...  6
	db	10000100b	; *....*..  7
	db	10000100b	; *....*..  8
	db	10000100b	; *....*..  9
	db	11111100b	; ******.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	10000100b	; *....*.. 14
;= $42 66
vc10_42 label	byte
	db	NORMAL_FONT
	db	5,10
	db	11111000b	; *****...  5
	db	10000100b	; *....*..  6
	db	10000100b	; *....*..  7
	db	10000100b	; *....*..  8
	db	11111000b	; *****...  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	11111000b	; *****... 14
;= $43 67
vc10_43 label	byte
	db	NORMAL_FONT
	db	5,10
	db	01111000b	; .****...  5
	db	10000100b	; *....*..  6
	db	10000000b	; *.......  7
	db	10000000b	; *.......  8
	db	10000000b	; *.......  9
	db	10000000b	; *....... 10
	db	10000000b	; *....... 11
	db	10000000b	; *....... 12
	db	10000100b	; *....*.. 13
	db	01111000b	; .****... 14
;= $44 68
vc10_44 label	byte
	db	NORMAL_FONT
	db	5,10
	db	11110000b	; ****....  5
	db	10001000b	; *...*...  6
	db	10000100b	; *....*..  7
	db	10000100b	; *....*..  8
	db	10000100b	; *....*..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10001000b	; *...*... 13
	db	11110000b	; ****.... 14
;= $45 69
vc10_45 label	byte
	db	NORMAL_FONT
	db	5,10
	db	11111100b	; ******..  5
	db	10000000b	; *.......  6
	db	10000000b	; *.......  7
	db	10000000b	; *.......  8
	db	11111000b	; *****...  9
	db	10000000b	; *....... 10
	db	10000000b	; *....... 11
	db	10000000b	; *....... 12
	db	10000000b	; *....... 13
	db	11111100b	; ******.. 14
;= $46 70
vc10_46 label	byte
	db	NORMAL_FONT
	db	5,10
	db	11111100b	; ******..  5
	db	10000000b	; *.......  6
	db	10000000b	; *.......  7
	db	10000000b	; *.......  8
	db	11111000b	; *****...  9
	db	10000000b	; *....... 10
	db	10000000b	; *....... 11
	db	10000000b	; *....... 12
	db	10000000b	; *....... 13
	db	10000000b	; *....... 14
;= $47 71
vc10_47 label	byte
	db	NORMAL_FONT
	db	5,10
	db	01111100b	; .*****..  5
	db	10000000b	; *.......  6
	db	10000000b	; *.......  7
	db	10000000b	; *.......  8
	db	10011100b	; *..***..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	01111100b	; .*****.. 14
;= $48 72
vc10_48 label	byte
	db	NORMAL_FONT
	db	5,10
	db	10000100b	; *....*..  5
	db	10000100b	; *....*..  6
	db	10000100b	; *....*..  7
	db	10000100b	; *....*..  8
	db	11111100b	; ******..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	10000100b	; *....*.. 14
;= $49 73
vc10_49 label	byte
	db	NORMAL_FONT
	db	5,10
	db	00111000b	; ..***...  5
	db	00010000b	; ...*....  6
	db	00010000b	; ...*....  7
	db	00010000b	; ...*....  8
	db	00010000b	; ...*....  9
	db	00010000b	; ...*.... 10
	db	00010000b	; ...*.... 11
	db	00010000b	; ...*.... 12
	db	00010000b	; ...*.... 13
	db	00111000b	; ..***... 14
;= $4a 74
vc10_4a label	byte
	db	NORMAL_FONT
	db	5,10
	db	00000100b	; .....*..  5
	db	00000100b	; .....*..  6
	db	00000100b	; .....*..  7
	db	00000100b	; .....*..  8
	db	00000100b	; .....*..  9
	db	00000100b	; .....*.. 10
	db	00000100b	; .....*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	01111000b	; .****... 14
;= $4b 75
vc10_4b label	byte
	db	NORMAL_FONT
	db	5,10
	db	10000100b	; *....*..  5
	db	10001000b	; *...*...  6
	db	10010000b	; *..*....  7
	db	10100000b	; *.*.....  8
	db	11000000b	; **......  9
	db	11000000b	; **...... 10
	db	10100000b	; *.*..... 11
	db	10010000b	; *..*.... 12
	db	10001000b	; *...*... 13
	db	10000100b	; *....*.. 14
;= $4c 76
vc10_4c label	byte
	db	NORMAL_FONT
	db	5,10
	db	10000000b	; *.......  5
	db	10000000b	; *.......  6
	db	10000000b	; *.......  7
	db	10000000b	; *.......  8
	db	10000000b	; *.......  9
	db	10000000b	; *....... 10
	db	10000000b	; *....... 11
	db	10000000b	; *....... 12
	db	10000000b	; *....... 13
	db	11111100b	; ******.. 14
;= $4d 77
vc10_4d label	byte
	db	NORMAL_FONT
	db	5,10
	db	10000010b	; *.....*.  5
	db	11000110b	; **...**.  6
	db	10101010b	; *.*.*.*.  7
	db	10010010b	; *..*..*.  8
	db	10000010b	; *.....*.  9
	db	10000010b	; *.....*. 10
	db	10000010b	; *.....*. 11
	db	10000010b	; *.....*. 12
	db	10000010b	; *.....*. 13
	db	10000010b	; *.....*. 14
;= $4e 78
vc10_4e label	byte
	db	NORMAL_FONT
	db	5,10
	db	10000010b	; *.....*.  5
	db	11000010b	; **....*.  6
	db	10100010b	; *.*...*.  7
	db	10100010b	; *.*...*.  8
	db	10010010b	; *..*..*.  9
	db	10010010b	; *..*..*. 10
	db	10001010b	; *...*.*. 11
	db	10001010b	; *...*.*. 12
	db	10000110b	; *....**. 13
	db	10000010b	; *.....*. 14
;= $4f 79
vc10_4f label	byte
	db	NORMAL_FONT
	db	5,10
	db	01111000b	; .****...  5
	db	10000100b	; *....*..  6
	db	10000100b	; *....*..  7
	db	10000100b	; *....*..  8
	db	10000100b	; *....*..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	01111000b	; .****... 14
;= $50 80
vc10_50 label	byte
	db	NORMAL_FONT
	db	5,10
	db	11111000b	; *****...  5
	db	10000100b	; *....*..  6
	db	10000100b	; *....*..  7
	db	10000100b	; *....*..  8
	db	10000100b	; *....*..  9
	db	11111000b	; *****... 10
	db	10000000b	; *....... 11
	db	10000000b	; *....... 12
	db	10000000b	; *....... 13
	db	10000000b	; *....... 14
;= $51 81
vc10_51 label	byte
	db	NORMAL_FONT
	db	5,12
	db	01111000b	; .****...  5
	db	10000100b	; *....*..  6
	db	10000100b	; *....*..  7
	db	10000100b	; *....*..  8
	db	10000100b	; *....*..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10100100b	; *.*..*.. 12
	db	10010100b	; *..*.*.. 13
	db	01111000b	; .****... 14
	db	00000100b	; .....*.. 15
	db	00000010b	; ......*. 16
;= $52 82
vc10_52 label	byte
	db	NORMAL_FONT
	db	5,10
	db	11111000b	; *****...  5
	db	10000100b	; *....*..  6
	db	10000100b	; *....*..  7
	db	10000100b	; *....*..  8
	db	10000100b	; *....*..  9
	db	11111000b	; *****... 10
	db	10010000b	; *..*.... 11
	db	10001000b	; *...*... 12
	db	10000100b	; *....*.. 13
	db	10000100b	; *....*.. 14
;= $53 83
vc10_53 label	byte
	db	NORMAL_FONT
	db	5,10
	db	01111100b	; .*****..  5
	db	10000000b	; *.......  6
	db	10000000b	; *.......  7
	db	10000000b	; *.......  8
	db	01111000b	; .****...  9
	db	00000100b	; .....*.. 10
	db	00000100b	; .....*.. 11
	db	00000100b	; .....*.. 12
	db	00000100b	; .....*.. 13
	db	11111000b	; *****... 14
;= $54 84
vc10_54 label	byte
	db	NORMAL_FONT
	db	5,10
	db	11111110b	; *******.  5
	db	00010000b	; ...*....  6
	db	00010000b	; ...*....  7
	db	00010000b	; ...*....  8
	db	00010000b	; ...*....  9
	db	00010000b	; ...*.... 10
	db	00010000b	; ...*.... 11
	db	00010000b	; ...*.... 12
	db	00010000b	; ...*.... 13
	db	00010000b	; ...*.... 14
;= $55 85
vc10_55 label	byte
	db	NORMAL_FONT
	db	5,10
	db	10000100b	; *....*..  5
	db	10000100b	; *....*..  6
	db	10000100b	; *....*..  7
	db	10000100b	; *....*..  8
	db	10000100b	; *....*..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	01111000b	; .****... 14
;= $56 86
vc10_56 label	byte
	db	NORMAL_FONT
	db	5,10
	db	10000010b	; *.....*.  5
	db	10000010b	; *.....*.  6
	db	10000010b	; *.....*.  7
	db	10000010b	; *.....*.  8
	db	10000010b	; *.....*.  9
	db	10000010b	; *.....*. 10
	db	10000010b	; *.....*. 11
	db	01000100b	; .*...*.. 12
	db	00101000b	; ..*.*... 13
	db	00010000b	; ...*.... 14
;= $57 87
vc10_57 label	byte
	db	NORMAL_FONT
	db	5,10
	db	10000010b	; *.....*.  5
	db	10000010b	; *.....*.  6
	db	10000010b	; *.....*.  7
	db	10000010b	; *.....*.  8
	db	10000010b	; *.....*.  9
	db	10000010b	; *.....*. 10
	db	10010010b	; *..*..*. 11
	db	10101010b	; *.*.*.*. 12
	db	11000110b	; **...**. 13
	db	10000010b	; *.....*. 14
;= $58 88
vc10_58 label	byte
	db	NORMAL_FONT
	db	5,10
	db	10000010b	; *.....*.  5
	db	10000010b	; *.....*.  6
	db	01000100b	; .*...*..  7
	db	00101000b	; ..*.*...  8
	db	00010000b	; ...*....  9
	db	00010000b	; ...*.... 10
	db	00101000b	; ..*.*... 11
	db	01000100b	; .*...*.. 12
	db	10000010b	; *.....*. 13
	db	10000010b	; *.....*. 14
;= $59 89
vc10_59 label	byte
	db	NORMAL_FONT
	db	5,10
	db	10000010b	; *.....*.  5
	db	10000010b	; *.....*.  6
	db	10000010b	; *.....*.  7
	db	01000100b	; .*...*..  8
	db	00101000b	; ..*.*...  9
	db	00010000b	; ...*.... 10
	db	00010000b	; ...*.... 11
	db	00010000b	; ...*.... 12
	db	00010000b	; ...*.... 13
	db	00010000b	; ...*.... 14
;= $5a 90
vc10_5a label	byte
	db	NORMAL_FONT
	db	5,10
	db	11111110b	; *******.  5
	db	00000010b	; ......*.  6
	db	00000010b	; ......*.  7
	db	00000100b	; .....*..  8
	db	00001000b	; ....*...  9
	db	00010000b	; ...*.... 10
	db	00100000b	; ..*..... 11
	db	01000000b	; .*...... 12
	db	10000000b	; *....... 13
	db	11111110b	; *******. 14
;= $5b 91
vc10_5b label	byte
	db	NORMAL_FONT
	db	5,10
	db	00111100b	; ..****..  5
	db	00100000b	; ..*.....  6
	db	00100000b	; ..*.....  7
	db	00100000b	; ..*.....  8
	db	00100000b	; ..*.....  9
	db	00100000b	; ..*..... 10
	db	00100000b	; ..*..... 11
	db	00100000b	; ..*..... 12
	db	00100000b	; ..*..... 13
	db	00111100b	; ..****.. 14
;= $5c 92
vc10_5c label	byte
	db	NORMAL_FONT
	db	5,10
	db	01000000b	; .*......  5
	db	01000000b	; .*......  6
	db	00100000b	; ..*.....  7
	db	00100000b	; ..*.....  8
	db	00010000b	; ...*....  9
	db	00010000b	; ...*.... 10
	db	00001000b	; ....*... 11
	db	00001000b	; ....*... 12
	db	00000100b	; .....*.. 13
	db	00000100b	; .....*.. 14
;= $5d 93
vc10_5d label	byte
	db	NORMAL_FONT
	db	5,10
	db	00111100b	; ..****..  5
	db	00000100b	; .....*..  6
	db	00000100b	; .....*..  7
	db	00000100b	; .....*..  8
	db	00000100b	; .....*..  9
	db	00000100b	; .....*.. 10
	db	00000100b	; .....*.. 11
	db	00000100b	; .....*.. 12
	db	00000100b	; .....*.. 13
	db	00111100b	; ..****.. 14
;= $5e 94
vc10_5e label	byte
	db	NORMAL_FONT
	db	5,3
	db	00100000b	; ..*.....  5
	db	01010000b	; .*.*....  6
	db	10001000b	; *...*...  7
;= $5f 95
vc10_5f label	byte
	db	NORMAL_FONT
	db	15,1
	db	11111111b	; ******** 15
;= $60 96
vc10_60 label	byte
	db	NORMAL_FONT
	db	5,3
	db	00100000b	; ..*.....  5
	db	00100000b	; ..*.....  6
	db	00010000b	; ...*....  7
;= $61 97
vc10_61 label	byte
	db	NORMAL_FONT
	db	8,7
	db	01111000b	; .****...  8
	db	00000100b	; .....*..  9
	db	00000100b	; .....*.. 10
	db	01111100b	; .*****.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	01111100b	; .*****.. 14
;= $62 98
vc10_62 label	byte
	db	NORMAL_FONT
	db	5,10
	db	10000000b	; *.......  5
	db	10000000b	; *.......  6
	db	10000000b	; *.......  7
	db	11111000b	; *****...  8
	db	10000100b	; *....*..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	11111000b	; *****... 14
;= $63 99
vc10_63 label	byte
	db	NORMAL_FONT
	db	8,7
	db	01111100b	; .*****..  8
	db	10000000b	; *.......  9
	db	10000000b	; *....... 10
	db	10000000b	; *....... 11
	db	10000000b	; *....... 12
	db	10000000b	; *....... 13
	db	01111100b	; .*****.. 14
;= $64 100
vc10_64 label	byte
	db	NORMAL_FONT
	db	5,10
	db	00000100b	; .....*..  5
	db	00000100b	; .....*..  6
	db	00000100b	; .....*..  7
	db	01111100b	; .*****..  8
	db	10000100b	; *....*..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	01111100b	; .*****.. 14
;= $65 101
vc10_65 label	byte
	db	NORMAL_FONT
	db	8,7
	db	01111000b	; .****...  8
	db	10000100b	; *....*..  9
	db	10000100b	; *....*.. 10
	db	11111100b	; ******.. 11
	db	10000000b	; *....... 12
	db	10000000b	; *....... 13
	db	01111100b	; .*****.. 14
;= $66 102
vc10_66 label	byte
	db	NORMAL_FONT
	db	5,10
	db	00011100b	; ...***..  5
	db	00100000b	; ..*.....  6
	db	00100000b	; ..*.....  7
	db	11111100b	; ******..  8
	db	00100000b	; ..*.....  9
	db	00100000b	; ..*..... 10
	db	00100000b	; ..*..... 11
	db	00100000b	; ..*..... 12
	db	00100000b	; ..*..... 13
	db	00100000b	; ..*..... 14
;= $67 103
vc10_67 label	byte
	db	NORMAL_FONT
	db	8,10
	db	01111000b	; .****...  8
	db	10000100b	; *....*..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	01111100b	; .*****.. 14
	db	00000100b	; .....*.. 15
	db	00000100b	; .....*.. 16
	db	01111000b	; .****... 17
;= $68 104
vc10_68 label	byte
	db	NORMAL_FONT
	db	5,10
	db	10000000b	; *.......  5
	db	10000000b	; *.......  6
	db	10000000b	; *.......  7
	db	11111000b	; *****...  8
	db	10000100b	; *....*..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	10000100b	; *....*.. 14
;= $69 105
vc10_69 label	byte
	db	NORMAL_FONT
	db	5,10
	db	00010000b	; ...*....  5
	db	00010000b	; ...*....  6
	db	00000000b	; ........  7
	db	01110000b	; .***....  8
	db	00010000b	; ...*....  9
	db	00010000b	; ...*.... 10
	db	00010000b	; ...*.... 11
	db	00010000b	; ...*.... 12
	db	00010000b	; ...*.... 13
	db	01111100b	; .*****.. 14
;= $6a 106
vc10_6a label	byte
	db	NORMAL_FONT
	db	5,13
	db	00001000b	; ....*...  5
	db	00001000b	; ....*...  6
	db	00000000b	; ........  7
	db	00111000b	; ..***...  8
	db	00001000b	; ....*...  9
	db	00001000b	; ....*... 10
	db	00001000b	; ....*... 11
	db	00001000b	; ....*... 12
	db	00001000b	; ....*... 13
	db	00001000b	; ....*... 14
	db	00001000b	; ....*... 15
	db	00001000b	; ....*... 16
	db	11110000b	; ****.... 17
;= $6b 107
vc10_6b label	byte
	db	NORMAL_FONT
	db	5,10
	db	10000000b	; *.......  5
	db	10000000b	; *.......  6
	db	10000000b	; *.......  7
	db	10000100b	; *....*..  8
	db	10001000b	; *...*...  9
	db	10010000b	; *..*.... 10
	db	11100000b	; ***..... 11
	db	10010000b	; *..*.... 12
	db	10001000b	; *...*... 13
	db	10000100b	; *....*.. 14
;= $6c 108
vc10_6c label	byte
	db	NORMAL_FONT
	db	5,10
	db	01110000b	; .***....  5
	db	00010000b	; ...*....  6
	db	00010000b	; ...*....  7
	db	00010000b	; ...*....  8
	db	00010000b	; ...*....  9
	db	00010000b	; ...*.... 10
	db	00010000b	; ...*.... 11
	db	00010000b	; ...*.... 12
	db	00010000b	; ...*.... 13
	db	01111100b	; .*****.. 14
;= $6d 109
vc10_6d label	byte
	db	NORMAL_FONT
	db	8,7
	db	11101100b	; ***.**..  8
	db	10010010b	; *..*..*.  9
	db	10010010b	; *..*..*. 10
	db	10010010b	; *..*..*. 11
	db	10010010b	; *..*..*. 12
	db	10010010b	; *..*..*. 13
	db	10010010b	; *..*..*. 14
;= $6e 110
vc10_6e label	byte
	db	NORMAL_FONT
	db	8,7
	db	10111000b	; *.***...  8
	db	11000100b	; **...*..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	10000100b	; *....*.. 14
;= $6f 111
vc10_6f label	byte
	db	NORMAL_FONT
	db	8,7
	db	01111000b	; .****...  8
	db	10000100b	; *....*..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	01111000b	; .****... 14
;= $70 112
vc10_70 label	byte
	db	NORMAL_FONT
	db	8,10
	db	11111000b	; *****...  8
	db	10000100b	; *....*..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	11111000b	; *****... 14
	db	10000000b	; *....... 15
	db	10000000b	; *....... 16
	db	10000000b	; *....... 17
;= $71 113
vc10_71 label	byte
	db	NORMAL_FONT
	db	8,10
	db	01111100b	; .*****..  8
	db	10000100b	; *....*..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	01111100b	; .*****.. 14
	db	00000100b	; .....*.. 15
	db	00000100b	; .....*.. 16
	db	00000100b	; .....*.. 17
;= $72 114
vc10_72 label	byte
	db	NORMAL_FONT
	db	8,7
	db	10111100b	; *.****..  8
	db	11000000b	; **......  9
	db	10000000b	; *....... 10
	db	10000000b	; *....... 11
	db	10000000b	; *....... 12
	db	10000000b	; *....... 13
	db	10000000b	; *....... 14
;= $73 115
vc10_73 label	byte
	db	NORMAL_FONT
	db	8,7
	db	01111100b	; .*****..  8
	db	10000000b	; *.......  9
	db	10000000b	; *....... 10
	db	01111000b	; .****... 11
	db	00000100b	; .....*.. 12
	db	00000100b	; .....*.. 13
	db	11111000b	; *****... 14
;= $74 116
vc10_74 label	byte
	db	NORMAL_FONT
	db	5,10
	db	00100000b	; ..*.....  5
	db	00100000b	; ..*.....  6
	db	00100000b	; ..*.....  7
	db	11111100b	; ******..  8
	db	00100000b	; ..*.....  9
	db	00100000b	; ..*..... 10
	db	00100000b	; ..*..... 11
	db	00100000b	; ..*..... 12
	db	00100000b	; ..*..... 13
	db	00011100b	; ...***.. 14
;= $75 117
vc10_75 label	byte
	db	NORMAL_FONT
	db	8,7
	db	10000100b	; *....*..  8
	db	10000100b	; *....*..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10001100b	; *...**.. 13
	db	01110100b	; .***.*.. 14
;= $76 118
vc10_76 label	byte
	db	NORMAL_FONT
	db	8,7
	db	10000100b	; *....*..  8
	db	10000100b	; *....*..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	01001000b	; .*..*... 13
	db	00110000b	; ..**.... 14
;= $77 119
vc10_77 label	byte
	db	NORMAL_FONT
	db	8,7
	db	10010010b	; *..*..*.  8
	db	10010010b	; *..*..*.  9
	db	10010010b	; *..*..*. 10
	db	10010010b	; *..*..*. 11
	db	10010010b	; *..*..*. 12
	db	10010010b	; *..*..*. 13
	db	01101100b	; .**.**.. 14
;= $78 120
vc10_78 label	byte
	db	NORMAL_FONT
	db	8,7
	db	10000100b	; *....*..  8
	db	10000100b	; *....*..  9
	db	01001000b	; .*..*... 10
	db	00110000b	; ..**.... 11
	db	01001000b	; .*..*... 12
	db	10000100b	; *....*.. 13
	db	10000100b	; *....*.. 14
;= $79 121
vc10_79 label	byte
	db	NORMAL_FONT
	db	8,10
	db	10000100b	; *....*..  8
	db	10000100b	; *....*..  9
	db	10000100b	; *....*.. 10
	db	10000100b	; *....*.. 11
	db	10000100b	; *....*.. 12
	db	10000100b	; *....*.. 13
	db	01111100b	; .*****.. 14
	db	00000100b	; .....*.. 15
	db	00000100b	; .....*.. 16
	db	01111000b	; .****... 17
;= $7a 122
vc10_7a label	byte
	db	NORMAL_FONT
	db	8,7
	db	11111100b	; ******..  8
	db	00001000b	; ....*...  9
	db	00010000b	; ...*.... 10
	db	00100000b	; ..*..... 11
	db	01000000b	; .*...... 12
	db	10000000b	; *....... 13
	db	11111100b	; ******.. 14
;= $7b 123
vc10_7b label	byte
	db	NORMAL_FONT
	db	5,10
	db	00011000b	; ...**...  5
	db	00100000b	; ..*.....  6
	db	00100000b	; ..*.....  7
	db	00100000b	; ..*.....  8
	db	01000000b	; .*......  9
	db	01000000b	; .*...... 10
	db	00100000b	; ..*..... 11
	db	00100000b	; ..*..... 12
	db	00100000b	; ..*..... 13
	db	00011000b	; ...**... 14
;= $7c 124
vc10_7c label	byte
	db	NORMAL_FONT
	db	4,12
	db	00010000b	; ...*....  4
	db	00010000b	; ...*....  5
	db	00010000b	; ...*....  6
	db	00010000b	; ...*....  7
	db	00010000b	; ...*....  8
	db	00000000b	; ........  9
	db	00000000b	; ........ 10
	db	00010000b	; ...*.... 11
	db	00010000b	; ...*.... 12
	db	00010000b	; ...*.... 13
	db	00010000b	; ...*.... 14
	db	00010000b	; ...*.... 15
;= $7d 125
vc10_7d label	byte
	db	NORMAL_FONT
	db	5,10
	db	01100000b	; .**.....  5
	db	00010000b	; ...*....  6
	db	00010000b	; ...*....  7
	db	00010000b	; ...*....  8
	db	00001000b	; ....*...  9
	db	00001000b	; ....*... 10
	db	00010000b	; ...*.... 11
	db	00010000b	; ...*.... 12
	db	00010000b	; ...*.... 13
	db	01100000b	; .**..... 14
;= $7e 126
vc10_7e label	byte
	db	NORMAL_FONT
	db	9,3
	db	01100010b	; .**...*.  9
	db	10010010b	; *..*..*. 10
	db	10001100b	; *...**.. 11
;= $7f 127
vc10_7f label	byte
	db	NORMAL_FONT
	db	8,6
	db	00010000b	; ...*....  8
	db	00101000b	; ..*.*...  9
	db	01000100b	; .*...*.. 10
	db	10000010b	; *.....*. 11
	db	10000010b	; *.....*. 12
	db	11111110b	; *******. 13
;= $95 149
vc10_95 label	byte
	db	NORMAL_FONT
	db	0,19
	db	00010000b	; ...*....  0
	db	00010000b	; ...*....  1
	db	00010000b	; ...*....  2
	db	00010000b	; ...*....  3
	db	00010000b	; ...*....  4
	db	00010000b	; ...*....  5
	db	00010000b	; ...*....  6
	db	00010000b	; ...*....  7
	db	00010000b	; ...*....  8
	db	00010000b	; ...*....  9
	db	00010000b	; ...*....  10
	db	00010000b	; ...*....  11
	db	00010000b	; ...*....  12
	db	00010000b	; ...*....  13
	db	00010000b	; ...*....  14
	db	00010000b	; ...*....  15
	db	00010000b	; ...*....  16
	db	00010000b	; ...*....  17
	db	00010000b	; ...*....  18
;= $96 150
vc10_96 label	byte
	db	NORMAL_FONT
	db	10,1
	db	11111111b	; ********  10
;= $97 151
vc10_97 label	byte
	db	NORMAL_FONT
	db	0,19
	db	00010000b	; ...*....  0
	db	00010000b	; ...*....  1
	db	00010000b	; ...*....  2
	db	00010000b	; ...*....  3
	db	00010000b	; ...*....  4
	db	00010000b	; ...*....  5
	db	00010000b	; ...*....  6
	db	00010000b	; ...*....  7
	db	00010000b	; ...*....  8
	db	00010000b	; ...*....  9
	db	11111111b	; ********  10
	db	00010000b	; ...*....  11
	db	00010000b	; ...*....  12
	db	00010000b	; ...*....  13
	db	00010000b	; ...*....  14
	db	00010000b	; ...*....  15
	db	00010000b	; ...*....  16
	db	00010000b	; ...*....  17
	db	00010000b	; ...*....  18
;= $98 152
vc10_98 label	byte
	db	NORMAL_FONT
	db	10,9
	db	00011111b	; ...*****  10
	db	00010000b	; ...*....  11
	db	00010000b	; ...*....  12
	db	00010000b	; ...*....  13
	db	00010000b	; ...*....  14
	db	00010000b	; ...*....  15
	db	00010000b	; ...*....  16
	db	00010000b	; ...*....  17
	db	00010000b	; ...*....  18
;= $99 153
vc10_99 label	byte
	db	NORMAL_FONT
	db	10,9
	db	11110000b	; ****....  10
	db	00010000b	; ...*....  11
	db	00010000b	; ...*....  12
	db	00010000b	; ...*....  13
	db	00010000b	; ...*....  14
	db	00010000b	; ...*....  15
	db	00010000b	; ...*....  16
	db	00010000b	; ...*....  17
	db	00010000b	; ...*....  18
;= $9a 154
vc10_9a label	byte
	db	NORMAL_FONT
	db	0,11
	db	00010000b	; ...*....  0
	db	00010000b	; ...*....  1
	db	00010000b	; ...*....  2
	db	00010000b	; ...*....  3
	db	00010000b	; ...*....  4
	db	00010000b	; ...*....  5
	db	00010000b	; ...*....  6
	db	00010000b	; ...*....  7
	db	00010000b	; ...*....  8
	db	00010000b	; ...*....  9
	db	00011111b	; ...*****  10
;= $9b 155
vc10_9b label	byte
	db	NORMAL_FONT
	db	0,11
	db	00010000b	; ...*....  0
	db	00010000b	; ...*....  1
	db	00010000b	; ...*....  2
	db	00010000b	; ...*....  3
	db	00010000b	; ...*....  4
	db	00010000b	; ...*....  5
	db	00010000b	; ...*....  6
	db	00010000b	; ...*....  7
	db	00010000b	; ...*....  8
	db	00010000b	; ...*....  9
	db	11110000b	; ****....  10
;= $9c 156
vc10_9c label	byte
	db	NORMAL_FONT
	db	0,19
	db	00010000b	; ...*....  0
	db	00010000b	; ...*....  1
	db	00010000b	; ...*....  2
	db	00010000b	; ...*....  3
	db	00010000b	; ...*....  4
	db	00010000b	; ...*....  5
	db	00010000b	; ...*....  6
	db	00010000b	; ...*....  7
	db	00010000b	; ...*....  8
	db	00010000b	; ...*....  9
	db	00011111b	; ...*****  10
	db	00010000b	; ...*....  11
	db	00010000b	; ...*....  12
	db	00010000b	; ...*....  13
	db	00010000b	; ...*....  14
	db	00010000b	; ...*....  15
	db	00010000b	; ...*....  16
	db	00010000b	; ...*....  17
	db	00010000b	; ...*....  18
;= $9d 157
vc10_9d label	byte
	db	NORMAL_FONT
	db	10,9
	db	11111111b	; ********  10
	db	00010000b	; ...*....  11
	db	00010000b	; ...*....  12
	db	00010000b	; ...*....  13
	db	00010000b	; ...*....  14
	db	00010000b	; ...*....  15
	db	00010000b	; ...*....  16
	db	00010000b	; ...*....  17
	db	00010000b	; ...*....  18
;= $9e 158
vc10_9e label	byte
	db	NORMAL_FONT
	db	0,19
	db	00010000b	; ...*....  0
	db	00010000b	; ...*....  1
	db	00010000b	; ...*....  2
	db	00010000b	; ...*....  3
	db	00010000b	; ...*....  4
	db	00010000b	; ...*....  5
	db	00010000b	; ...*....  6
	db	00010000b	; ...*....  7
	db	00010000b	; ...*....  8
	db	00010000b	; ...*....  9
	db	11110000b	; ****....  10
	db	00010000b	; ...*....  11
	db	00010000b	; ...*....  12
	db	00010000b	; ...*....  13
	db	00010000b	; ...*....  14
	db	00010000b	; ...*....  15
	db	00010000b	; ...*....  16
	db	00010000b	; ...*....  17
	db	00010000b	; ...*....  18
;= $9f 159
vc10_9f label	byte
	db	NORMAL_FONT
	db	0,11
	db	00010000b	; ...*....  0
	db	00010000b	; ...*....  1
	db	00010000b	; ...*....  2
	db	00010000b	; ...*....  3
	db	00010000b	; ...*....  4
	db	00010000b	; ...*....  5
	db	00010000b	; ...*....  6
	db	00010000b	; ...*....  7
	db	00010000b	; ...*....  8
	db	00010000b	; ...*....  9
	db	11111111b	; ********  10
;= $a1 161
vc10_a1 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01111000b	; .****...  7
	db	10000100b	; *....*..  8
	db	01000100b	; .*...*..  9
	db	10000100b	; *....*..  10
	db	10000100b	; *....*..  11
	db	10000100b	; *....*..  12
	db	10000100b	; *....*..  13
	db	10000100b	; *....*..  14
;= $a2 162
vc10_a2 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01000100b	; .*...*..  7
	db	10100100b	; *.*..*..  8
	db	01100100b	; .**..*..  9
	db	00100100b	; ..*..*..  10
	db	00100100b	; ..*..*..  11
	db	00100100b	; ..*..*..  12
	db	00100100b	; ..*..*..  13
	db	01111000b	; .****...  14
;= $a3 163
vc10_a3 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01010100b	; .*.*.*..  7
	db	10110100b	; *.**.*..  8
	db	01010100b	; .*.*.*..  9
	db	00100100b	; ..*..*..  10
	db	00100100b	; ..*..*..  11
	db	00100100b	; ..*..*..  12
	db	00100100b	; ..*..*..  13
	db	01111000b	; .****...  14
;= $a4 164
vc10_a4 label	byte
	db	NORMAL_FONT
	db	7,8
	db	00110000b	; ..**....  7
	db	01001000b	; .*..*...  8
	db	10000100b	; *....*..  9
	db	10010100b	; *..*.*..  10
	db	11101100b	; ***.**..  11
	db	11010100b	; **.*.*..  12
	db	01000100b	; .*...*..  13
	db	01000100b	; .*...*..  14
;= $a5 165
vc10_a5 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01001000b	; .*..*...  7
	db	10110100b	; *.**.*..  8
	db	10000100b	; *....*..  9
	db	10010100b	; *..*.*..  10
	db	11101100b	; ***.**..  11
	db	11010100b	; **.*.*..  12
	db	01000100b	; .*...*..  13
	db	01000100b	; .*...*..  14
;= $a6 166
vc10_a6 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01010100b	; .*.*.*..  7
	db	10101100b	; *.*.**..  8
	db	01010100b	; .*.*.*..  9
	db	00100100b	; ..*..*..  10
	db	00100100b	; ..*..*..  11
	db	01110100b	; .***.*..  12
	db	10101100b	; *.*.**..  13
	db	01000100b	; .*...*..  14
;= $a7 167
vc10_a7 label	byte
	db	NORMAL_FONT
	db	7,8
	db	00010000b	; ...*....  7
	db	00101000b	; ..*.*...  8
	db	00011000b	; ...**...  9
	db	00001000b	; ....*...  10
	db	10001000b	; *...*...  11
	db	01001000b	; .*..*...  12
	db	00101000b	; ..*.*...  13
	db	00010000b	; ...*....  14
;= $a8 168
vc10_a8 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01111000b	; .****...  7
	db	10000100b	; *....*..  8
	db	00100100b	; ..*..*..  9
	db	01010100b	; .*.*.*..  10
	db	00110100b	; ..**.*..  11
	db	00010100b	; ...*.*..  12
	db	00010100b	; ...*.*..  13
	db	00001000b	; ....*...  14
;= $a9 169
vc10_a9 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01110000b	; .***....  7
	db	10001000b	; *...*...  8
	db	01001000b	; .*..*...  9
	db	10101000b	; *.*.*...  10
	db	01101000b	; .**.*...  11
	db	00101100b	; ..*.**..  12
	db	00111010b	; ..***.*.  13
	db	00100100b	; ..*..*..  14
;= $aa 170
vc10_aa label	byte
	db	NORMAL_FONT
	db	5,10
	db	00000100b	; .....*..  5
	db	00000100b	; .....*..  6
	db	01000100b	; .*...*..  7
	db	10101000b	; *.*.*...  8
	db	01100100b	; .**..*..  9
	db	00100100b	; ..*..*..  10
	db	00100100b	; ..*..*..  11
	db	00100100b	; ..*..*..  12
	db	00100100b	; ..*..*..  13
	db	01111000b	; .****...  14
;= $ab 171
vc10_ab label	byte
	db	NORMAL_FONT
	db	5,10
	db	00000100b	; .....*..  5
	db	00000100b	; .....*..  6
	db	01010100b	; .*.*.*..  7
	db	10111000b	; *.***...  8
	db	01010100b	; .*.*.*..  9
	db	00100100b	; ..*..*..  10
	db	00100100b	; ..*..*..  11
	db	00100100b	; ..*..*..  12
	db	00100100b	; ..*..*..  13
	db	01111000b	; .****...  14
;= $ac 172
vc10_ac label	byte
	db	NORMAL_FONT
	db	7,8
	db	01110010b	; .***..*.  7
	db	10001010b	; *...*.*.  8
	db	01001010b	; .*..*.*.  9
	db	10001010b	; *...*.*.  10
	db	10001010b	; *...*.*.  11
	db	11011010b	; **.**.*.  12
	db	10101110b	; *.*.***.  13
	db	01011010b	; .*.**.*.  14
;= $ad 173
vc10_ad label	byte
	db	NORMAL_FONT
	db	7,12
	db	01110010b	; .***..*.  7
	db	10001010b	; *...*.*.  8
	db	01001010b	; .*..*.*.  9
	db	10001010b	; *...*.*.  10
	db	10001010b	; *...*.*.  11
	db	11001010b	; **..*.*.  12
	db	10101010b	; *.*.*.*.  13
	db	01001110b	; .*..***.  14
	db	00000000b	; ........  15
	db	00001000b	; ....*...  16
	db	00010101b	; ...*.*.*  17
	db	00001110b	; ....***.  18
;= $ae 174
vc10_ae label	byte
	db	NORMAL_FONT
	db	7,12
	db	00011100b	; ...***..  7
	db	00100010b	; ..*...*.  8
	db	00010010b	; ...*..*.  9
	db	00100010b	; ..*...*.  10
	db	00100010b	; ..*...*.  11
	db	01100010b	; .**...*.  12
	db	10100010b	; *.*...*.  13
	db	01000010b	; .*....*.  14
	db	00001010b	; ....*.*.  15
	db	01101010b	; .**.*.*.  16
	db	10010100b	; *..*.*..  17
	db	01101000b	; .**.*...  18
;= $af 175
vc10_af label	byte
	db	NORMAL_FONT
	db	7,12
	db	00011100b	; ...***..  7
	db	00100010b	; ..*...*.  8
	db	00010010b	; ...*..*.  9
	db	00100010b	; ..*...*.  10
	db	00100010b	; ..*...*.  11
	db	01100010b	; .**...*.  12
	db	10100010b	; *.*...*.  13
	db	01000010b	; .*....*.  14
	db	00001010b	; ....*.*.  15
	db	01010010b	; .*.*..*.  16
	db	10101010b	; *.*.*.*.  17
	db	01010100b	; .*.*.*..  18
;= $b0 176
vc10_b0 label	byte
	db	NORMAL_FONT
	db	5,14
	db	00000010b	; ......*.  5
	db	00000010b	; ......*.  6
	db	01111010b	; .****.*.  7
	db	10000100b	; *....*..  8
	db	01111100b	; .*****..  9
	db	00010010b	; ...*..*.  10
	db	00101010b	; ..*.*.*.  11
	db	00011010b	; ...**.*.  12
	db	00001010b	; ....*.*.  13
	db	00000100b	; .....*..  14
	db	00000000b	; ........  15
	db	00110110b	; ..**.**.  16
	db	01011010b	; .*.**.*.  17
	db	00100100b	; ..*..*..  18
;= $b1 177
vc10_b1 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01010100b	; .*.*.*..  7
	db	10101010b	; *.*.*.*.  8
	db	01010010b	; .*.*..*.  9
	db	00100010b	; ..*...*.  10
	db	00100010b	; ..*...*.  11
	db	00100010b	; ..*...*.  12
	db	00100010b	; ..*...*.  13
	db	00100010b	; ..*...*.  14
;= $b2 178
vc10_b2 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01010010b	; .*.*..*.  7
	db	10101010b	; *.*.*.*.  8
	db	10001010b	; *...*.*.  9
	db	10101010b	; *.*.*.*.  10
	db	11101010b	; ***.*.*.  11
	db	10011010b	; *..**.*.  12
	db	10101110b	; *.*.***.  13
	db	10010010b	; *..*..*.  14
;= $b3 179
vc10_b3 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01100100b	; .**..*..  7
	db	10010100b	; *..*.*..  8
	db	01010100b	; .*.*.*..  9
	db	10010100b	; *..*.*..  10
	db	10010100b	; *..*.*..  11
	db	11010100b	; **.*.*..  12
	db	10111010b	; *.***.*.  13
	db	01010100b	; .*.*.*..  14
;= $b4 180
vc10_b4 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01111000b	; .****...  7
	db	10000100b	; *....*..  8
	db	10010100b	; *..*.*..  9
	db	10101100b	; *.*.**..  10
	db	10011100b	; *..***..  11
	db	10001100b	; *...**..  12
	db	10010100b	; *..*.*..  13
	db	01100100b	; .**..*..  14
;= $b5 181
vc10_b5 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01001000b	; .*..*...  7
	db	10110100b	; *.**.*..  8
	db	10010100b	; *..*.*..  9
	db	10101100b	; *.*.**..  10
	db	10011100b	; *..***..  11
	db	10001100b	; *...**..  12
	db	10010100b	; *..*.*..  13
	db	01100100b	; .**..*..  14
;= $b6 182
vc10_b6 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01111000b	; .****...  7
	db	10000100b	; *....*..  8
	db	01000100b	; .*...*..  9
	db	10000100b	; *....*..  10
	db	10000100b	; *....*..  11
	db	11000100b	; **...*..  12
	db	10100100b	; *.*..*..  13
	db	01000100b	; .*...*..  14
;= $b7 183
vc10_b7 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01000100b	; .*...*..  7
	db	10101010b	; *.*.*.*.  8
	db	01110010b	; .***..*.  9
	db	00100010b	; ..*...*.  10
	db	00100010b	; ..*...*.  11
	db	00100010b	; ..*...*.  12
	db	00100010b	; ..*...*.  13
	db	00100010b	; ..*...*.  14
;= $b8 184
vc10_b8 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01111100b	; .*****..  7
	db	11111000b	; *****...  8
	db	00100100b	; ..*..*..  9
	db	00100100b	; ..*..*..  10
	db	00100100b	; ..*..*..  11
	db	00100100b	; ..*..*..  12
	db	00100100b	; ..*..*..  13
	db	01111000b	; .****...  14
;= $b9 185
vc10_b9 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01001000b	; .*..*...  7
	db	10101000b	; *.*.*...  8
	db	01101000b	; .**.*...  9
	db	00101000b	; ..*.*...  10
	db	00101000b	; ..*.*...  11
	db	00101100b	; ..*.**..  12
	db	00111010b	; ..***.*.  13
	db	00100100b	; ..*..*..  14
;= $ba 186
vc10_ba label	byte
	db	NORMAL_FONT
	db	7,8
	db	01000010b	; .*....*.  7
	db	10100010b	; *.*...*.  8
	db	01100010b	; .**...*.  9
	db	00100010b	; ..*...*.  10
	db	00100010b	; ..*...*.  11
	db	00100010b	; ..*...*.  12
	db	00100010b	; ..*...*.  13
	db	01111100b	; .*****..  14
;= $bb 187
vc10_bb label	byte
	db	NORMAL_FONT
	db	5,10
	db	00000010b	; ......*.  5
	db	00000010b	; ......*.  6
	db	01000010b	; .*....*.  7
	db	10100010b	; *.*...*.  8
	db	01100010b	; .**...*.  9
	db	00100010b	; ..*...*.  10
	db	00100010b	; ..*...*.  11
	db	00100010b	; ..*...*.  12
	db	00100010b	; ..*...*.  13
	db	01111100b	; .*****..  14
;= $bc 188
vc10_bc label	byte
	db	NORMAL_FONT
	db	7,8
	db	01000100b	; .*...*..  7
	db	10100100b	; *.*..*..  8
	db	11000100b	; **...*..  9
	db	10000100b	; *....*..  10
	db	10000100b	; *....*..  11
	db	10110100b	; *.**.*..  12
	db	10110100b	; *.**.*..  13
	db	01001000b	; .*..*...  14
;= $bd 189
vc10_bd label	byte
	db	NORMAL_FONT
	db	5,10
	db	00000100b	; .....*..  5
	db	00000100b	; .....*..  6
	db	01000100b	; .*...*..  7
	db	10100100b	; *.*..*..  8
	db	11000100b	; **...*..  9
	db	10000100b	; *....*..  10
	db	10000100b	; *....*..  11
	db	10110100b	; *.**.*..  12
	db	10110100b	; *.**.*..  13
	db	01001000b	; .*..*...  14
;= $be 190
vc10_be label	byte
	db	NORMAL_FONT
	db	7,8
	db	01000010b	; .*....*.  7
	db	10100010b	; *.*...*.  8
	db	01100010b	; .**...*.  9
	db	00101010b	; ..*.*.*.  10
	db	00101010b	; ..*.*.*.  11
	db	00101010b	; ..*.*.*.  12
	db	00101010b	; ..*.*.*.  13
	db	00010100b	; ...*.*..  14
;= $bf 191
vc10_bf label	byte
	db	NORMAL_FONT
	db	5,10
	db	00000010b	; ......*.  5
	db	00000010b	; ......*.  6
	db	01000010b	; .*....*.  7
	db	10100010b	; *.*...*.  8
	db	01100010b	; .**...*.  9
	db	00101010b	; ..*.*.*.  10
	db	00101010b	; ..*.*.*.  11
	db	00101010b	; ..*.*.*.  12
	db	00101010b	; ..*.*.*.  13
	db	00010100b	; ...*.*..  14
;= $c0 192
vc10_c0 label	byte
	db	NORMAL_FONT
	db	7,8
	db	00011100b	; ...***..  7
	db	00100010b	; ..*...*.  8
	db	00010010b	; ...*..*.  9
	db	00100010b	; ..*...*.  10
	db	00100010b	; ..*...*.  11
	db	01100010b	; .**...*.  12
	db	10100010b	; *.*...*.  13
	db	01000010b	; .*....*.  14
;= $c1 193
vc10_c1 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01000100b	; .*...*..  7
	db	10100100b	; *.*..*..  8
	db	01100100b	; .**..*..  9
	db	00100100b	; ..*..*..  10
	db	00100100b	; ..*..*..  11
	db	01110100b	; .***.*..  12
	db	10101100b	; *.*.**..  13
	db	01000100b	; .*...*..  14
;= $c2 194
vc10_c2 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01000100b	; .*...*..  7
	db	10100100b	; *.*..*..  8
	db	11000100b	; **...*..  9
	db	10000100b	; *....*..  10
	db	01100100b	; .**..*..  11
	db	10000100b	; *....*..  12
	db	10000100b	; *....*..  13
	db	11111000b	; *****...  14
;= $c3 195
vc10_c3 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01110100b	; .***.*..  7
	db	10001000b	; *...*...  8
	db	01110000b	; .***....  9
	db	00001000b	; ....*...  10
	db	00001000b	; ....*...  11
	db	00011000b	; ...**...  12
	db	00101000b	; ..*.*...  13
	db	00010000b	; ...*....  14
;= $c4 196
vc10_c4 label	byte
	db	NORMAL_FONT
	db	7,11
	db	01111000b	; .****...  7
	db	10000100b	; *....*..  8
	db	01000100b	; .*...*..  9
	db	10000100b	; *....*..  10
	db	10000100b	; *....*..  11
	db	11000100b	; **...*..  12
	db	10100100b	; *.*..*..  13
	db	01000100b	; .*...*..  14
	db	00000100b	; .....*..  15
	db	00000100b	; .....*..  16
	db	00000100b	; .....*..  17
;= $c5 197
vc10_c5 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01111000b	; .****...  7
	db	10000100b	; *....*..  8
	db	00000100b	; .....*..  9
	db	01110100b	; .***.*..  10
	db	10001100b	; *...**..  11
	db	11000100b	; **...*..  12
	db	10100100b	; *.*..*..  13
	db	01000100b	; .*...*..  14
;= $c6 198
vc10_c6 label	byte
	db	NORMAL_FONT
	db	7,11
	db	00011100b	; ...***..  7
	db	00100010b	; ..*...*.  8
	db	00010010b	; ...*..*.  9
	db	00100010b	; ..*...*.  10
	db	00100010b	; ..*...*.  11
	db	01100010b	; .**...*.  12
	db	10100010b	; *.*...*.  13
	db	01000010b	; .*....*.  14
	db	00000010b	; ......*.  15
	db	00000010b	; ......*.  16
	db	00000010b	; ......*.  17
;= $c7 199
vc10_c7 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01111000b	; .****...  7
	db	10000100b	; *....*..  8
	db	00000100b	; .....*..  9
	db	00000100b	; .....*..  10
	db	00000100b	; .....*..  11
	db	00001100b	; ....**..  12
	db	00010100b	; ...*.*..  13
	db	00001000b	; ....*...  14
;= $c8 200
vc10_c8 label	byte
	db	NORMAL_FONT
	db	5,10
	db	00000100b	; .....*..  5
	db	00000100b	; .....*..  6
	db	00111000b	; ..***...  7
	db	01001000b	; .*..*...  8
	db	10000100b	; *....*..  9
	db	10010100b	; *..*.*..  10
	db	11101100b	; ***.**..  11
	db	11010100b	; **.*.*..  12
	db	01000100b	; .*...*..  13
	db	01000100b	; .*...*..  14
;= $c9 201
vc10_c9 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01000010b	; .*....*.  7
	db	10100010b	; *.*...*.  8
	db	01101010b	; .**.*.*.  9
	db	00101111b	; ..*.****  10
	db	00100010b	; ..*...*.  11
	db	00100010b	; ..*...*.  12
	db	00100010b	; ..*...*.  13
	db	01111100b	; .*****..  14
;= $ca 202
vc10_ca label	byte
	db	NORMAL_FONT
	db	5,10
	db	00000100b	; .....*..  5
	db	00000100b	; .....*..  6
	db	01111000b	; .****...  7
	db	10000100b	; *....*..  8
	db	00000100b	; .....*..  9
	db	01110100b	; .***.*..  10
	db	10001100b	; *...**..  11
	db	11000100b	; **...*..  12
	db	10100100b	; *.*..*..  13
	db	01000100b	; .*...*..  14
;= $cb 203
vc10_cb label	byte
	db	NORMAL_FONT
	db	7,8
	db	01000100b	; .*...*..  7
	db	10101010b	; *.*.*.*.  8
	db	01100100b	; .**..*..  9
	db	00101010b	; ..*.*.*.  10
	db	00110010b	; ..**..*.  11
	db	00100010b	; ..*...*.  12
	db	00100010b	; ..*...*.  13
	db	00100010b	; ..*...*.  14
;= $cc 204
vc10_cc label	byte
	db	NORMAL_FONT
	db	5,10
	db	00000010b	; ......*.  5
	db	00000010b	; ......*.  6
	db	01001010b	; .*..*.*.  7
	db	10110100b	; *.**.*..  8
	db	01101010b	; .**.*.*.  9
	db	00100010b	; ..*...*.  10
	db	00101010b	; ..*.*.*.  11
	db	00101010b	; ..*.*.*.  12
	db	00101010b	; ..*.*.*.  13
	db	00010100b	; ...*.*..  14
;= $cd 205
vc10_cd label	byte
	db	NORMAL_FONT
	db	7,8
	db	01111000b	; .****...  7
	db	10000100b	; *....*..  8
	db	00000100b	; .....*..  9
	db	01000100b	; .*...*..  10
	db	10100100b	; *.*..*..  11
	db	11000100b	; **...*..  12
	db	10000100b	; *....*..  13
	db	11111000b	; *****...  14
;= $ce 206
vc10_ce label	byte
	db	NORMAL_FONT
	db	5,10
	db	00000100b	; .....*..  5
	db	00000100b	; .....*..  6
	db	01110100b	; .***.*..  7
	db	10001000b	; *...*...  8
	db	01110100b	; .***.*..  9
	db	01000100b	; .*...*..  10
	db	10100100b	; *.*..*..  11
	db	11000100b	; **...*..  12
	db	10000100b	; *....*..  13
	db	11111000b	; *****...  14
;= $cf 207
vc10_cf label	byte
	db	NORMAL_FONT
	db	8,7
	db	01000110b	; .*...**.  8
	db	10101010b	; *.*.*.*.  9
	db	01110010b	; .***..*.  10
	db	00000010b	; ......*.  11
	db	00000010b	; ......*.  12
	db	00000010b	; ......*.  13
	db	00000010b	; ......*.  14
;= $d0 208
vc10_d0 label	byte
	db	NORMAL_FONT
	db	8,7
	db	01000100b	; .*...*..  8
	db	10101000b	; *.*.*...  9
	db	01110000b	; .***....  10
	db	00000000b	; ........  11
	db	01000100b	; .*...*..  12
	db	10101000b	; *.*.*...  13
	db	01110000b	; .***....  14
;= $d1 209
vc10_d1 label	byte
	db	NORMAL_FONT+OR_MODE
	db	3,3
	db	01000100b	; .*...*..  3
	db	10101000b	; *.*.*...  4
	db	01110000b	; .***....  5
;= $d2 210
vc10_d2 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01111000b	; .****...  7
	db	10000100b	; *....*..  8
	db	00000100b	; .....*..  9
	db	00000100b	; .....*..  10
	db	00000100b	; .....*..  11
	db	00000100b	; .....*..  12
	db	00000100b	; .....*..  13
	db	00000100b	; .....*..  14
;= $d3 211
vc10_d3 label	byte
	db	NORMAL_FONT
	db	5,10
	db	01000000b	; .*......  5
	db	10100000b	; *.*.....  6
	db	01001100b	; .*..**..  7
	db	00010010b	; ...*..*.  8
	db	00010010b	; ......*.  9
	db	00000010b	; ......*.  10
	db	00000010b	; ......*.  11
	db	00000010b	; ......*.  12
	db	00000010b	; ......*.  13
	db	00000010b	; ......*.  14
;= $d4 212
vc10_d4 label	byte
	db	NORMAL_FONT+OR_MODE
	db	3,3
	db	00000000b	; ........  3
	db	01111000b	; .****...  4
	db	11111100b	; ******..  5
;= $d5 213
vc10_d5 label	byte
	db	NORMAL_FONT+OR_MODE
	db	3,3
	db	00000100b	; .....*..  3
	db	01110100b	; .***.*..  4
	db	11111100b	; ******..  5
;= $d6 214
vc10_d6 label	byte
	db	NORMAL_FONT+OR_MODE
	db	3,3
	db	00000110b	; .....**.  3
	db	01111010b	; .****.*.  4
	db	11111100b	; ******..  5
;= $d7 215
vc10_d7 label	byte
	db	NORMAL_FONT+OR_MODE
	db	3,3
	db	00010100b	; ...*.*..  3
	db	01110100b	; .***.*..  4
	db	11111100b	; ******..  5
;= $d8 216
vc10_d8 label	byte
	db	NORMAL_FONT+OR_MODE
	db	16,3
	db	00011000b	; ...**...  16
	db	00001000b	; ....*...  17
	db	00001000b	; ....*...  18
;= $d9 217
vc10_d9 label	byte
	db	NORMAL_FONT+OR_MODE
	db	16,3
	db	00110100b	; ..**.*..  16
	db	00010100b	; ...*.*..  17
	db	00011100b	; ...***..  18
;= $da 218
vc10_da label	byte
	db	NORMAL_FONT+OR_MODE
	db	16,2
	db	00001100b	; ....**..  16
	db	00001100b	; ....**..  17
;= $df 223
vc10_df label	byte
	db	NORMAL_FONT
	db	6,10
	db	00010000b	; ...*....  6
	db	11111100b	; ******..  7
	db	01010010b	; .*.*..*.  8
	db	01010010b	; .*.*..*.  9
	db	01111100b	; .*****..  10
	db	01010010b	; .*.*..*.  11
	db	01010010b	; .*.*..*.  12
	db	01010010b	; .*.*..*.  13
	db	11111100b	; ******..  14
	db	00010000b	; ...*....  15
;= $e0 224
vc10_e0 label	byte
	db	NORMAL_FONT
	db	7,8
	db	00100000b	; ..*.....  7
	db	00100000b	; ..*.....  8
	db	00100000b	; ..*.....  9
	db	00100000b	; ..*.....  10
	db	00100000b	; ..*.....  11
	db	00110000b	; ..**....  12
	db	00101000b	; ..*.*...  13
	db	00010000b	; ...*....  14
;= $e1 225
vc10_e1 label	byte
	db	NORMAL_FONT
	db	7,8
	db	01001000b	; .*..*...  7
	db	01001000b	; .*..*...  8
	db	01001000b	; .*..*...  9
	db	01001000b	; .*..*...  10
	db	01001000b	; .*..*...  11
	db	01101100b	; .**.**..  12
	db	01011010b	; .*.**.*.  13
	db	00100100b	; ..*..*..  14
;= $e2 226
vc10_e2 label	byte
	db	NORMAL_FONT
	db	3,12
	db	01110010b	; .***..*.  3
	db	10001100b	; *...**..  4
	db	11110000b	; ****....  5
	db	00001000b	; ....*...  6
	db	00001000b	; ....*...  7
	db	00001000b	; ....*...  8
	db	00001000b	; ....*...  9
	db	00001000b	; ....*...  10
	db	00001000b	; ....*...  11
	db	00001100b	; ....**..  12
	db	00001010b	; ....*.*.  13
	db	00000100b	; .....*..  14
;= $e3 227
vc10_e3 label	byte
	db	NORMAL_FONT
	db	3,12
	db	01110000b	; .***....  3
	db	11001000b	; **..*...  4
	db	10101000b	; *.*.*...  5
	db	01001000b	; .*..*...  6
	db	00001000b	; ....*...  7
	db	00001000b	; ....*...  8
	db	00001000b	; ....*...  9
	db	00001000b	; ....*...  10
	db	00001000b	; ....*...  11
	db	00001100b	; ....**..  12
	db	00001010b	; ....*.*.  13
	db	00000100b	; .....*..  14
;= $e4 228
vc10_e4 label	byte
	db	NORMAL_FONT
	db	3,12
	db	10001000b	; *...*...  3
	db	01011000b	; .*.**...  4
	db	00101000b	; ..*.*...  5
	db	00001000b	; ....*...  6
	db	00001000b	; ....*...  7
	db	00001000b	; ....*...  8
	db	00001000b	; ....*...  9
	db	00001000b	; ....*...  10
	db	00001000b	; ....*...  11
	db	00001100b	; ....**..  12
	db	00001010b	; ....*.*.  13
	db	00000100b	; .....*..  14
;= $e5 229
vc10_e5 label	byte
	db	NORMAL_FONT
	db	7,11
	db	00111000b	; ..***...  7
	db	01000100b	; .*...*..  8
	db	00000100b	; .....*..  9
	db	00000100b	; .....*..  10
	db	00000100b	; .....*..  11
	db	00000100b	; .....*..  12
	db	00000100b	; .....*..  13
	db	00000100b	; .....*..  14
	db	00000100b	; .....*..  15
	db	00000100b	; .....*..  16
	db	00000100b	; .....*..  17
;= $e6 230
vc10_e6 label	byte
	db	NORMAL_FONT
	db	7,11
	db	01101000b	; .**.*...  7
	db	11010100b	; **.*.*..  8
	db	10100100b	; *.*..*..  9
	db	01000100b	; .*...*..  10
	db	00000100b	; .....*..  11
	db	00000100b	; .....*..  12
	db	00000100b	; .....*..  13
	db	00000100b	; .....*..  14
	db	00000100b	; .....*..  15
	db	00000100b	; .....*..  16
	db	00000100b	; .....*..  17
;= $e7 231
vc10_e7 label	byte
	db	NORMAL_FONT+OR_MODE
	db	1,5
	db	00000100b	; .....*..  1
	db	01111000b	; .****...  2
	db	10000000b	; *.......  3
	db	10101000b	; *.*.*...  4
	db	01010000b	; .*.*....  5
;= $e8 232
vc10_e8 label	byte
	db	NORMAL_FONT+OR_MODE
	db	3,3
	db	00010000b	; ...*....  3
	db	00010000b	; ...*....  4
	db	00010000b	; ...*....  5
;= $e9 233
vc10_e9 label	byte
	db	NORMAL_FONT+OR_MODE
	db	3,3
	db	01100100b	; .**..*..  3
	db	00101000b	; ..*.*...  4
	db	01110000b	; .***....  5
;= $ea 234
vc10_ea label	byte
	db	NORMAL_FONT+OR_MODE
	db	3,3
	db	01010010b	; .*.*..*.  3
	db	10101100b	; *.*.**..  4
	db	10001000b	; *...*...  5
;= $eb 235
vc10_eb label	byte
	db	NORMAL_FONT+OR_MODE
	db	3,3
	db	00010000b	; ...*....  3
	db	00111000b	; ..***...  4
	db	00010000b	; ...*....  5
;= $ec 236
vc10_ec label	byte
	db	NORMAL_FONT+OR_MODE
	db	1,5
	db	00000100b	; .....*..  1
	db	00001000b	; ....*...  2
	db	00010000b	; ...*....  3
	db	00101000b	; ..*.*...  4
	db	00010000b	; ...*....  5
;= $ed 237
vc10_ed label	byte
	db	NORMAL_FONT+OR_MODE
	db	3,3
	db	00010000b	; ...*....  3
	db	00101000b	; ..*.*...  4
	db	00010000b	; ...*....  5
;= $ee 238
vc10_ee label	byte
	db	NORMAL_FONT
	db	7,8
	db	00000100b	; .....*..  7
	db	01101010b	; .**.*.*.  8
	db	10011000b	; *..**...  9
	db	10001000b	; *...*...  10
	db	10000100b	; *....*..  11
	db	10000000b	; *.......  12
	db	01000100b	; .*...*..  13
	db	00111000b	; ..***...  14
;= $ef 239
vc10_ef label	byte
	db	NORMAL_FONT
	db	7,8
	db	00111000b	; ..***...  7
	db	01000100b	; .*...*..  8
	db	10010010b	; *..*..*.  9
	db	10101010b	; *.*.*.*.  10
	db	10101010b	; *.*.*.*.  11
	db	10010010b	; *..*..*.  12
	db	01000100b	; .*...*..  13
	db	00111000b	; ..***...  14
;= $f0 240
vc10_f0 label	byte
	db	NORMAL_FONT
	db	8,7
	db	00111000b	; ..***...  8
	db	01000100b	; .*...*..  9
	db	10000010b	; *.....*.  10
	db	10000010b	; *.....*.  11
	db	10000010b	; *.....*.  12
	db	01000100b	; .*...*..  13
	db	00111000b	; ..***...  14
;= $f1 241
vc10_f1 label	byte
	db	NORMAL_FONT
	db	8,7
	db	00111000b	; ..***...  8
	db	01000100b	; .*...*..  9
	db	10000010b	; *.....*.  10
	db	10100010b	; *.*...*.  11
	db	11010010b	; **.*..*.  12
	db	01100100b	; .**..*..  13
	db	00001000b	; ....*...  14
;= $f2 242
vc10_f2 label	byte
	db	NORMAL_FONT
	db	5,10
	db	10000000b	; *.......  5
	db	01000000b	; .*......  6
	db	01000000b	; .*......  7
	db	01010100b	; .*.*.*..  8
	db	01101010b	; .**.*.*.  9
	db	01101010b	; .**.*.*.  10
	db	01010010b	; .*.*..*.  11
	db	01000010b	; .*....*.  12
	db	01000010b	; .*....*.  13
	db	00111100b	; ..****..  14
;= $f3 243
vc10_f3 label	byte
	db	NORMAL_FONT
	db	8,7
	db	01101100b	; .**.**..  8
	db	10010010b	; *..*..*.  9
	db	10010010b	; *..*..*.  10
	db	10000010b	; *.....*.  11
	db	11000010b	; **....*.  12
	db	10100010b	; *.*...*.  13
	db	01000010b	; .*....*.  14
;= $f4 244
vc10_f4 label	byte
	db	NORMAL_FONT
	db	5,10
	db	00000010b	; ......*.  5
	db	00000100b	; .....*..  6
	db	00000100b	; .....*..  7
	db	00111000b	; ..***...  8
	db	01000000b	; .*......  9
	db	10001000b	; *...*...  10
	db	10010100b	; *..*.*..  11
	db	10011000b	; *..**...  12
	db	01001000b	; .*..*...  13
	db	00111100b	; ..****..  14
;= $f5 245
vc10_f5 label	byte
	db	NORMAL_FONT
	db	5,10
	db	00000010b	; ......*.  5
	db	00010010b	; ...*..*.  6
	db	00101100b	; ..*.**..  7
	db	00111000b	; ..***...  8
	db	01000000b	; .*......  9
	db	10001000b	; *...*...  10
	db	10010100b	; *..*.*..  11
	db	10011000b	; *..**...  12
	db	01001000b	; .*..*...  13
	db	00111100b	; ..****..  14
;= $f6 246
vc10_f6 label	byte
	db	NORMAL_FONT
	db	5,10
	db	10000000b	; *.......  5
	db	01000000b	; .*......  6
	db	01000000b	; .*......  7
	db	01111000b	; .****...  8
	db	01000100b	; .*...*..  9
	db	00000010b	; ......*.  10
	db	00000010b	; ......*.  11
	db	00100010b	; ..*...*.  12
	db	01010100b	; .*.*.*..  13
	db	00111000b	; ..***...  14
;= $f7 247
vc10_f7 label	byte
	db	NORMAL_FONT
	db	5,10
	db	00000010b	; ......*.  5
	db	00000010b	; ......*.  6
	db	00000010b	; ......*.  7
	db	01010010b	; .*.*..*.  8
	db	10101010b	; *.*.*.*.  9
	db	10001010b	; *...*.*.  10
	db	10001010b	; *...*.*.  11
	db	11001010b	; **..*.*.  12
	db	10101010b	; *.*.*.*.  13
	db	01001100b	; .*..**..  14
;= $f8 248
vc10_f8 label	byte
	db	NORMAL_FONT
	db	5,10
	db	00000010b	; ......*.  5
	db	00000100b	; .....*..  6
	db	00000100b	; .....*..  7
	db	00111000b	; ..***...  8
	db	01000000b	; .*......  9
	db	10000000b	; *.......  10
	db	10000000b	; *.......  11
	db	10100100b	; *.*..*..  12
	db	10101010b	; *.*.*.*.  13
	db	01011100b	; .*.***..  14
;= $f9 249
vc10_f9 label	byte
	db	NORMAL_FONT
	db	5,10
	db	00000010b	; ......*.  5
	db	00000010b	; ......*.  6
	db	00001100b	; ....**..  7
	db	01010000b	; .*.*....  8
	db	10100000b	; *.*.....  9
	db	10010000b	; *..*....  10
	db	10010000b	; *..*....  11
	db	11001000b	; **..*...  12
	db	10101000b	; *.*.*...  13
	db	01000100b	; .*...*..  14
;= $fa 250
vc10_fa label	byte
	db	NORMAL_FONT
	db	7,8
	db	01000100b	; .*...*..  7
	db	10001010b	; *...*.*.  8
	db	10011010b	; *..**.*.  9
	db	01101010b	; .**.*.*.  10
	db	00001010b	; ....*.*.  11
	db	00001010b	; ....*.*.  12
	db	00001010b	; ....*.*.  13
	db	00110100b	; ..**.*..  14
;= $fb 251
vc10_fb label	byte
	db	NORMAL_FONT
	db	7,8
	db	01000000b	; .*......  7
	db	10100000b	; *.*.....  8
	db	10101000b	; *.*.*...  9
	db	10001010b	; *...*.*.  10
	db	10010100b	; *..*.*..  11
	db	10010100b	; *..*.*..  12
	db	10010000b	; *..*....  13
	db	01100000b	; .**.....  14
;= $fc 252
vc10_fc label	byte
	db	NORMAL_FONT
	db	8,5
	db	00100000b	; ..*.....  8
	db	01100000b	; .**.....  9
	db	11111110b	; *******.  10
	db	01100000b	; .**.....  11
	db	00100000b	; ..*.....  12
;= $fd 253
vc10_fd label	byte
	db	NORMAL_FONT
	db	8,7
	db	00010000b	; ...*....  8
	db	00111000b	; ..***...  9
	db	01111100b	; .*****..  10
	db	00010000b	; ...*....  11
	db	00010000b	; ...*....  12
	db	00010000b	; ...*....  13
	db	00010000b	; ...*....  14
;= $fe 254
vc10_fe label	byte
	db	NORMAL_FONT
	db	8,5
	db	00001000b	; ....*...  8
	db	00001100b	; ....**..  9
	db	11111110b	; *******.  10
	db	00001100b	; ....**..  11
	db	00001000b	; ....*...  12
;= $ff 255
vc10_ff label	byte
	db	NORMAL_FONT
	db	8,7
	db	00010000b	; ...*....  8
	db	00010000b	; ...*....  9
	db	00010000b	; ...*....  10
	db	00010000b	; ...*....  11
	db	01111100b	; .*****..  12
	db	00111000b	; ..***...  13
	db	00010000b	; ...*....  14

;= $100
vc10_100	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	00010000b	; ...*....  0
	db	00010000b	; ...*....  1
	db	00010000b	; ...*....  2
;	db	01000100b	; .*...*..  3
;	db	10101000b	; *.*.*...  4
;	db	01110000b	; .***....  5
;= $101
vc10_101	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	01100100b	; .**..*..  0
	db	00101000b	; ..*.*...  1
	db	01110000b	; .***....  2
;	db	01000100b	; .*...*..  3
;	db	10101000b	; *.*.*...  4
;	db	01110000b	; .***....  5
;= $102 130
vc10_102	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	01010010b	; .*.*..*.  0
	db	10101100b	; *.*.**..  1
	db	10001000b	; *...*...  2
;	db	01000100b	; .*...*..  3
;	db	10101000b	; *.*.*...  4
;	db	01110000b	; .***....  5
;= $103 131
vc10_103	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	00010000b	; ...*....  0
	db	00111000b	; ..***...  1
	db	00010000b	; ...*....  2
;	db	01000100b	; .*...*..  3
;	db	10101000b	; *.*.*...  4
;	db	01110000b	; .***....  5
;= $104 132
vc10_104	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	00000100b	; .....*..  0
	db	00000100b	; .....*..  1
	db	00000000b	; ........  2
;	db	00000100b	; .....*..  3
;	db	01110100b	; .***.*..  4
;	db	11111100b	; ******..  5
;= $105 133
vc10_105	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	01100100b	; .**..*..  0
	db	00101000b	; ..*.*...  1
	db	01110000b	; .***....  2
;	db	00000100b	; .....*..  3
;	db	01110100b	; .***.*..  4
;	db	11111100b	; ******..  5
;= $106 134
vc10_106	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	01010010b	; .*.*..*.  0
	db	10101100b	; *.*.**..  1
	db	10001000b	; *...*...  2
;	db	00000100b	; .....*..  3
;	db	01110100b	; .***.*..  4
;	db	11111100b	; ******..  5
;= $107 135
vc10_107	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	00001000b	; ....*...  0
	db	00011100b	; ...***..  1
	db	00001000b	; ....*...  2
;	db	00000100b	; .....*..  3
;	db	01110100b	; .***.*..  4
;	db	11111100b	; ******..  5
;= $108 136
vc10_108	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	00000100b	; .....*..  0
	db	00000100b	; .....*..  1
	db	00000000b	; ........  2
;	db	00000110b	; .....**.  3
;	db	01111010b	; .****.*.  4
;	db	11111100b	; ******..  5
;= $109 137
vc10_109	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	01100100b	; .**..*..  0
	db	00101000b	; ..*.*...  1
	db	01110000b	; .***....  2
;	db	00000110b	; .....**.  3
;	db	01111010b	; .****.*.  4
;	db	11111100b	; ******..  5
;= $10a 138
vc10_10a	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	01010010b	; .*.*..*.  0
	db	10101100b	; *.*.**..  1
	db	10001000b	; *...*...  2
;	db	00000110b	; .....**.  3
;	db	01111010b	; .****.*.  4
;	db	11111100b	; ******..  5
;= $10b 139
vc10_10b	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	00001000b	; ....*...  0
	db	00011100b	; ...***..  1
	db	00001000b	; ....*...  2
;	db	00000110b	; .....**.  3
;	db	01111010b	; .****.*.  4
;	db	11111100b	; ******..  5
;= $10c 140
vc10_10c	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	00000100b	; .....*..  0
	db	00000100b	; .....*..  1
	db	00000000b	; ........  2
;	db	00010100b	; ...*.*..  3
;	db	01110100b	; .***.*..  4
;	db	11111100b	; ******..  5
;= $10d 141
vc10_10d	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	01100100b	; .**..*..  0
	db	00101000b	; ..*.*...  1
	db	01110000b	; .***....  2
;	db	00010100b	; ...*.*..  3
;	db	01110100b	; .***.*..  4
;	db	11111100b	; ******..  5
;= $10e 142
vc10_10e	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	01010010b	; .*.*..*.  0
	db	10101100b	; *.*.**..  1
	db	10001000b	; *...*...  2
;	db	00010100b	; ...*.*..  3
;	db	01110100b	; .***.*..  4
;	db	11111100b	; ******..  5
;= $10f 143
vc10_10f	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	00001000b	; ....*...  0
	db	00011100b	; ...***..  1
	db	00001000b	; ....*...  2
;	db	00010100b	; ...*.*..  3
;	db	01110100b	; .***.*..  4
;	db	11111100b	; ******..  5
;= $110 144
vc10_110	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	00000100b	; .....*..  0
	db	00000100b	; .....*..  1
	db	00000100b	; .....*..  2
;	db	00000000b	; ........  3
;	db	01111000b	; .****...  4
;	db	11111100b	; ******..  5
;= $111 145
vc10_111	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	01100100b	; .**..*..  0
	db	00101000b	; ..*.*...  1
	db	01110000b	; .***....  2
;	db	00000000b	; ........  3
;	db	01111000b	; .****...  4
;	db	11111100b	; ******..  5
;= $112 146
vc10_112	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	01010010b	; .*.*..*.  0
	db	10101100b	; *.*.**..  1
	db	10001000b	; *...*...  2
;	db	00000000b	; ........  3
;	db	01111000b	; .****...  4
;	db	11111100b	; ******..  5
;= $113 147
vc10_113	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	00001000b	; ....*...  0
	db	00011100b	; ...***..  1
	db	00001000b	; ....*...  2
;	db	00000000b	; ........  3
;	db	01111000b	; .****...  4
;	db	11111100b	; ******..  5
;= $114 148
vc10_114	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	00011100b	; ...***..  0
	db	00100000b	; ..*.....  1
	db	00110000b	; ..**....  2
;	db	00000000b	; ........  3
;	db	01111000b	; .****...  4
;	db	11111100b	; ******..  5
;= $115 148
vc10_115	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	00010000b	; ...*....  0
	db	00010000b	; ...*....  1
	db	00000000b	; ........  2
;	db	00010000b	; ...*....  3
;	db	00101000b	; ..*.*...  4
;	db	00010000b	; ...*....  5
;= $116 148
vc10_116	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	00110010b	; ..**..*.  0
	db	00010100b	; ...*.*..  1
	db	00111000b	; ..***...  2
;	db	00010000b	; ...*....  3
;	db	00101000b	; ..*.*...  4
;	db	00010000b	; ...*....  5
;= $117 148
vc10_117	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	00101010b	; ..*.*.*.  0
	db	01010110b	; .*.*.**.  1
	db	01000100b	; .*...*..  2
;	db	00010000b	; ...*....  3
;	db	00101000b	; ..*.*...  4
;	db	00010000b	; ...*....  5
;= $118 148
vc10_118	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,3
	db	00001000b	; ....*...  0
	db	00011100b	; ...***..  1
	db	00001000b	; ....*...  2
;	db	00010000b	; ...*....  3
;	db	00101000b	; ..*.*...  4
;	db	00010000b	; ...*....  5


code		ends
;
end	



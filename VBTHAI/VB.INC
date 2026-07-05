Page	60,132
;============================================================================
;
;	Module	: VB.INC
;	Purpose : Define necessary constants
;
;	Written by	: Supoat Satirapiputkun
;
;============================================================================
.xlist

;============================================================================
;
;	Deine Logical constant
;
FALSE			equ	0	;logical false for sw
TRUE			equ	1	;logical true  (don't use 0ffffh)

OFF			equ	0	; switch off constant
ON			equ	1	; switch on constant (*must not use 0FFh)

YES			equ	1
NO			equ	2

;============================================================================
;
;	ASCII Character Set Equates.
;
NUL			equ	000h	; Null
SOH			equ	001h	;
STX			equ	002h	;
ETX			equ	003h	;
EOT			equ	004h	;
ENQ			equ	005h	;
ACK			equ	006h	;
BEL			equ	007h	; Bell
BS			equ	008h	; Back space
HT			equ	009h	; Horizontal tab
LF			equ	00Ah	; Line feed
VT			equ	00Bh	;
FF			equ	00Ch	; Form feed
CR			equ	00Dh	; Carriage return
SO			equ	00Eh	;
SHIFT_IN		equ	00Fh	;
DLE			equ	010h	;
DC1			equ	011h	;
DC2			equ	012h	;
DC3			equ	013h	;
DC4			equ	014h	;
NAK			equ	015h	;
SYN			equ	016h	;
ETB			equ	017h	;
CAN			equ	018h	;
EM			equ	019h	;
EOF			equ	01Ah	; End of file
_ESC			equ	01Bh	; Escape
SPACE			equ	020h	; Space
DEL			equ	07Fh	; Delete
TAB			equ	009h	; Horizontal tab
BLANK			equ	SPACE	; Blank

;============================================================================
;
;	Video Adapter Constats
;
TGA_DEVICE	=	0
EGA_DEVICE	=	1
MCGA_DEVICE	=	2
VGA_DEVICE	=	3

MONO_MONITOR			= 0	;Monochrame monitor
COLOR_MONITOR			= 1	;Color monitor

VIDEO_NOT_SUPPORT		= 0
VIDEO_SUPPORT			= 1

;============================================================================
;
;	Defines Color and PAL constant
;
BLACK_COLOR			= 0
BLUE_COLOR			= 1
GREEN_COLOR			= 2
CYAN_COLOR			= 3
RED_COLOR			= 4
MAGENTA_COLOR			= 5
BROWN_COLOR			= 6
WHITE_COLOR			= 7
GRAY_COLOR			= 8
LIGHT_BLUE_COLOR		= 9
LIGHT_GREEN_COLOR		= 10
LIGHT_CYAN_COLOR		= 11
LIGHT_RED_COLOR			= 12
LIGHT_MAGENTA_COLOR		= 13
YELLOW_COLOR			= 14
INTENSITY_WHITE_COLOR		= 15

; Field definition for line_font_size
CPI_10			equ	0
CPI_12			equ	1
CPI_17			equ	2
CPI_20			equ	3
CPI_15			equ	4
NORMAL_FONT_SIZE	equ	CPI_10

CPI_10_MASK		equ	00000000b
CPI_12_MASK		equ	00000001b
CPI_17_MASK		equ	00000010b
;CPI_20_MASK		equ	00000010b ;unused;use CPI_17_MASK
CPI_15_MASK		equ	00000100b

;=======================;
; Line style		;
;			;
line_style_def	record	reserved:4, f_rev:1,f_dul:1,f_sup:1,f_sub:1,f_udl:1,f_ita:1,f_enl:1,f_emp:1,f_bold:1,f_cond:1,f_qul:1,f_elt:1

NORMAL_FONT_STYLE	equ	0
REVERSE_MASK		equ	MASK f_rev
DUNDERLINE_MASK		equ	MASK f_dul
SUPER_SCRIPT_MASK	equ	MASK f_sup
SUB_SCRIPT_MASK		equ	MASK f_sub
UNDERLINE_MASK		equ	MASK f_udl
ITALIC_MASK		equ	MASK f_ita
ENLARGE_MASK		equ	MASK f_enl
EMPHASIZE_MASK		equ	MASK f_emp
BOLD_MASK		equ	MASK f_bold
CONDENSE_MASK		equ	MASK f_cond
QUALITY_MASK		equ	MASK f_qul
ELITE_MASK		equ	MASK f_elt

SHADOW_MASK		equ	CONDENSE_MASK
OUTLINE_MASK		equ	ELITE_MASK
SUP_SUB_MASK		equ	SUPER_SCRIPT_MASK+SUB_SCRIPT_MASK

UNDERLINE_LMASK		equ	LOW UNDERLINE_MASK
ITALIC_LMASK		equ	LOW ITALIC_MASK
ENLARGE_LMASK		equ	LOW ENLARGE_MASK
EMPHASIZE_LMASK		equ	LOW EMPHASIZE_MASK
BOLD_LMASK		equ	LOW BOLD_MASK
CONDENSE_LMASK		equ	LOW CONDENSE_MASK
QUALITY_LMASK		equ	LOW QUALITY_MASK
ELITE_LMASK		equ	LOW ELITE_MASK

SHADOW_LMASK		equ	LOW SHADOW_MASK
OUTLINE_LMASK		equ	LOW OUTLINE_MASK

REVERSE_HMASK		equ	HIGH REVERSE_MASK
DUNDERLINE_HMASK	equ	HIGH DUNDERLINE_MASK
SUPER_SCRIPT_HMASK	equ	HIGH SUPER_SCRIPT_MASK
SUB_SCRIPT_HMASK	equ	HIGH SUB_SCRIPT_MASK
SUP_SUB_HMASK		equ	HIGH (SUP_SUB_MASK)

;============================================================================
;
;	Screen display Constant
;
END_VC_CHAR		equ	0FFh

PUT_CHAR		equ	0D1h
UA_CHAR			equ	0D2h	;UA character code
UM_CHAR			equ	0D3h	;UM character code
EI_CHAR			equ	0D4h
EE_CHAR			equ	0D5h
EU_CHAR			equ	0D6h
EA_CHAR			equ	0D7h

UU_CHAR			equ	0D8h	;UU character code
UO_CHAR			equ	0D9h	;UO character code
MI_1			equ	0E8h	;MI 1 character
MI_2			equ	0E9h	;MI 2 character
MI_3			equ	0EAh	;MI 3 character
MI_4			equ	0EBh	;MI 4 character
MI_0			equ	0ECh	;MI 0 character
UPPER_DOT_CHAR		equ	0EDh
BEGIN_MIDDLE_THAI_CHAR	equ	0A1h
END_MIDDLE_THAI_CHAR	equ	0CEh

;
;	Max screen row, column
;
MAX_DISPLAY_ROW		equ	25
MAX_DISPLAY_COLUMN	equ	80
LAST_DISPLAY_ROW	equ	MAX_DISPLAY_ROW - 1
LAST_DISPLAY_COLUMN	equ	MAX_DISPLAY_COLUMN - 1
NORMAL_UNIT_WIDTH	equ	CPI_10_UNIT_SIZE
MAX_SCREEN_UNIT		equ	(NORMAL_UNIT_WIDTH * MAX_DISPLAY_COLUMN)

;============================================================================
;
;	Menu Constant
;

; for graphics_write
NORMAL_MENU_MASK	equ	00000000b
UNDERLINE_MENU_MASK	equ	10000000b
REVERSE_MENU_MASK	equ	01000000b
ENLARGE_MENU_MASK	equ	00100000b
SUPER_SCRIPT_MENU_MASK	equ	00010000b
SUB_SCRIPT_MENU_MASK	equ	00001000b

NORMAL_MENU_CODE	equ	005h
REVERSE_MENU_CODE	equ	012h
UNDERLINE_MENU_CODE	equ	013h
ENLARGE_MENU_CODE	equ	014h
COLOR_ON_MENU_CODE	equ	0F4h
COLOR_OFF_MENU_CODE	equ	0F7h
COLOR			equ	0F4H	;too many to changed
OFF_COR			equ	0F7H

SW_MONO_MONITOR			equ	1	;Monochrame monitor
SW_COLOR_MONITOR		equ	2	;Color monitor

;============================================================================
;
;	SWORD UNIT SIZE
;
CPI_10_UNIT_SIZE	equ	408
CPI_12_UNIT_SIZE	equ	340
CPI_17_UNIT_SIZE	equ	240
CPI_20_UNIT_SIZE	equ	204
CPI_15_UNIT_SIZE	equ	272
INCH_UNIT_SIZE		equ	4080

;============================================================================
;
;	Define Control Constants
;
;============================================================================
VIDEO_ERROR		= -1			;function eror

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


save_reg	MACRO
		push	bp
		mov	bp,sp

		push	ds
		push	es
		push	si
		push	di
;;;		push	ax
		push	bx
		push	cx
		push	dx
		ENDM

recall_reg	MACRO
		pop	dx
		pop	cx
		pop	bx
;;;		pop	ax
		pop	di
		pop	si
		pop	es
		pop	ds
		pop	bp
		ENDM

.list

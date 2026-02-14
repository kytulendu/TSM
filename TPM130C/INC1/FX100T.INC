;*****************************************************************************
;	FILE:	FX100T.INC
;
;	CONSTANT DECLARATIONS FOR	EX800TB.ASM
;					EX800TC.ASM
;					EX800TJ.ASM (FOR FX100T.COM)
;	28/3/31 modify from fx1050.inc but no cutsheet
;		for use with Honeywell 73 I (Pass-Book) not for retail version
;
;*****************************************************************************

PRINTER_ID		equ	305h	;change !
ID_STRING		equ	'FX100T'
DRV_TYPE		equ	2		;9-pin, long carriage

HONEYWELL		equ	1		;flag check for honeywell

LINE_BUFF_SZ		equ	280
CTRL_CODE_BUFF_SZ	equ	768
MAIN_BUFFER_LEN		equ	1024
XMIT_BUFF_SZ		equ	1024

;-------- equates for ????b.asm -------

MODE_MASK		equ	00111111b

DOUBLE_UNDERSCORE_FEED	equ	4

SUP_SUB_OFF		equ	2
SUPERSCRIPT_ON		equ	0
SUBSCRIPT_ON		equ	1

UNI_DIRECTION		equ	1
BI_DIRECTION		equ	0
FULL_SPEED		equ	0
HALF_SPEED		equ	1

LEFT_JUSTIFICATION	equ	0
CENTER_JUSTIFICATION	equ	1
RIGHT_JUSTIFICATION	equ	2
FULL_JUSTIFICATION	equ	3

CUT_SHEET_ON		equ	'4'
CUT_SHEET_ON2		equ	4
CUT_SHEET_OFF		equ	'0'
CUT_SHEET_OFF2		equ	0
CUT_SHEET_FEED		equ	'R'
CUT_SHEET_LOAD		EQU	'1'
CUT_SHEET_LOAD2		EQU	1
CUT_SHEET_TOP_MARGIN	EQU	386		;1 inch top margin
						;and 2 cm bottom margin
						; = 1.79 = 386/216

MAX_BOTTOM_MARGIN	equ	127
MAX_PAGE_LENGTH_LINES	equ	127
MAX_PAGE_LENGTH_INCHES	equ	22
MAX_LEFT_MARGIN		equ	134

MAX_VT			equ	16
MAX_HT			equ	32

;------------ default operating values --------------

_DEF_PG_ORIENTATION		equ	0		;Portrait
_DEF_PAPER_SZ			equ	1		;A4
_DEF_BOT_MARGIN			equ	0
_DEF_LEFT_MARGIN		equ	0
_DEF_RIGHT_MARGIN		equ	136		;max for 10-pitch
_DEF_LINE_SPACING		equ	36		;36/216 inch
_DEF_INTRA_LINE_SPACING		equ	18		;18/216 inch
_DEF_CHR_FONT			equ	0		;Roman
_DEF_CHR_TBL			equ	0
_DEF_INTL_CHR_SET		equ	0		;USA
_DEF_COLOR			equ	0		;Black
_DEF_INTER_LINE_SPACING		equ	0		;0/180 inch
_DEF_LINE_SPACING_FOR_THAI	equ	54		;FITS 44 LINES/11" PAGE
_OPT_INTRA_LINE_SPACING		equ	24		;optimal = 24/216 inch

_DEF_JUSTIFICATION		equ	LEFT_JUSTIFICATION
_DEF_PAGE_SPACE			equ	11*216		;3960/360 = 11 INCH
_DEF_BOTTOM_MARGIN_SPACE	equ	0		;no perforation skip.
_DEF_INTL_CHR_SET		equ	0		;USA3
MAX_LINE_DOT_SPACE		equ	136*60		;136 * 6 dots/char
DOTS_PER_PICA_CHAR		equ	60		;6 dots.

;-------------------- LQ1050TJ.ASM CONSTANTS -----------------

ZERO		equ	00H

CAPABILITY_1	equ	0000000001111100b	;cut sheet feeder cmmd NOT avail
						;paper size cmmd NOT avail
						;font selection cmmd avail
						;char table selection cmmd avail
						;intl char set cmmd avail
						;bottom bargin cmmd avail
						;justification cmmd avail
						;page orientation cmmd NOT avail
						;color NOT avail
						;character style NOT avail

CAPABILITY_2	equ	0000011111111101b	;elite pitch avail
						;proportional pitch NOT avail
						;condensed pitch avail
						;emphasized mode avail
						;double-strike mode avail
						;enlarged mode avail
						;italic mode avail
						;underline mode avail
						;double-underscore avail
						;superscript avail
						;subscript avail
						;15 pitch NOT avail
						;double-height mode NOT avail
						;nlq mode NOT avail

;--------------------- line mode array bit map ------------------------

E_BIT		equ	01h			;Elite
C_BIT		equ	04h			;Condensed
DH_BIT		equ	10h			;Double-height
DW_BIT		equ	20h			;Enlarged (double-width)
P15_BIT		equ	40h			;15 pitch
DU_BIT		equ	80h			;Double-underscore


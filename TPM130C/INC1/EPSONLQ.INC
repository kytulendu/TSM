;*****************************************************************************
;	FILE:	EPSONLQ.INC
;
;	EPSON LQ2550 Compatible printer
;	difference:-
;	1. Not select Thai Char table by ESC t command when start
;
;	02/01/91	Finish Test
;			NEC P5300 (FW REV.11, CG REV.04)
;			- Not found ESC C NUL problem
;			- Found mixed mode (10,12 CPI) problem
;
;			NEC P6300 (FW REV.23, CG REV.02, FONT CARD REV.03)
;			- Not found ESC C NUL problem
;			- Found mixed mode (10,12 CPI) problem
;
;	31/01/91	Test with OKI 390/391 no problem
;	31/02/91	Test with OKI 393C no problem
;
;	28/03/91	Correct mix mode problem by optimize command
;
;*****************************************************************************

;BETA		=	1	;comment it if retail version
COMPATIBLE	=	0	;(=not 100%) **use with IFDEF compatible

PRINTER_ID		equ	240h
ID_STRING		equ	'EPSONLQT'
DRV_TYPE		equ	3		;24-pin, long carriage

LINE_BUFF_SZ		equ	280
CTRL_CODE_BUFF_SZ	equ	768
MAIN_BUFFER_LEN		equ	1024
XMIT_BUFF_SZ		equ	1024

;-------- equates for ????b.asm -------

MODE_MASK		equ	00111111b

DOUBLE_UNDERSCORE_FEED	equ	3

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
CUT_SHEET_TOP_MARGIN	equ	0	;as continuous paper is beging used.

MAX_BOTTOM_MARGIN	equ	127
MAX_PAGE_LENGTH_LINES	equ	127
MAX_PAGE_LENGTH_INCHES	equ	22
MAX_LEFT_MARGIN		equ	107	;107 COL = 8.01 INCH
					;	= 107 CHAR * .19 CM/CHAR
					;		* .394 INCH/CM
					;MAX = 8 INCH

MAX_VT		equ	16
MAX_HT		equ	32

;------------ default operating values --------------

_DEF_PG_ORIENTATION		equ	0		;Portrait
_DEF_PAPER_SZ			equ	1		;A4
_DEF_BOT_MARGIN			equ	0
_DEF_LEFT_MARGIN		equ	0
_DEF_RIGHT_MARGIN		equ	136		;max for 10-pitch
_DEF_LINE_SPACING		equ	30		;30/180 inch
_DEF_INTRA_LINE_SPACING		equ	15		;15/180 inch
_DEF_CHR_FONT			equ	0		;Roman
_DEF_CHR_TBL			equ	0
_DEF_INTL_CHR_SET		equ	0		;USA
_DEF_COLOR			equ	0		;Black
_DEF_INTER_LINE_SPACING		equ	0		;0/180 inch
_DEF_LINE_SPACING_FOR_THAI	equ	45		;FITS 44 LINES/11" PAGE
_OPT_INTRA_LINE_SPACING		equ	22		;optimal = 22/180 inch

_DEF_JUSTIFICATION		equ	LEFT_JUSTIFICATION
_DEF_PAGE_SPACE			equ	3960		;3960/360 = 11 INCH
_DEF_BOTTOM_MARGIN_SPACE	equ	0		;no perforation skip.
_DEF_INTL_CHR_SET		equ	0		;USA3
MAX_LINE_DOT_SPACE		equ	8160		;136 * 6 dots/char
DOTS_PER_PICA_CHAR		equ	60		;6 dots.

;-------------------- LQ1050TJ.ASM CONSTANTS -----------------

ZERO		equ	00H

;* disable Thai char table selection
CAPABILITY_1	equ	0000001101110101b	;cut sheet feeder cmmd avail
						;paper size cmmd NOT avail
						;font selection cmmd avail
						;char table selection cmmd avail
						;intl char set cmmd avail
						;bottom bargin cmmd avail
						;justification cmmd avail
						;page orientation cmmd NOT avail
						;color avail
						;character style avail

CAPABILITY_2	equ	0011111111111101b	;elite pitch avail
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
						;15 pitch avail
						;double-height mode avail
						;nlq mode avail

;--------------------- line mode array bit map ------------------------

E_BIT		equ	01h			;Elite
C_BIT		equ	04h			;Condensed
DH_BIT		equ	10h			;Double-height
DW_BIT		equ	20h			;Enlarged (double-width)
P15_BIT		equ	40h			;15 pitch
DU_BIT		equ	80h			;Double-underscore

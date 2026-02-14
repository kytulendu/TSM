;*****************************************************************************
;	FILE:	SEIKO_T.INC
;
;	CONSTANT DECLARATIONS FOR	SEIKO_TB.ASM
;					SEIKO_TC.ASM
;					SEIKO_TJ.ASM
;*****************************************************************************

PRINTER_ID		equ	205h
ID_STRING		equ	'SEIKO_T'
DRV_TYPE		equ	3		;24-pin, long carriage

LINE_BUFF_SZ		equ	280
CTRL_CODE_BUFF_SZ	equ	768
MAIN_BUFFER_LEN		equ	1024
XMIT_BUFF_SZ		equ	1024

;-------- equates for ????b.asm -------

DECE_BITS		EQU	00011101b	;double-strike, emphasized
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
CUT_SHEET_TOP_MARGIN	EQU	1026		;2.85 = 1026/360 inch

;------- CUT-SHEET PAPER TYPES ------------

A4_PORTRAIT		EQU	1
LETTER_PORTRAIT		EQU	3
LEGAL_PORTRAIT		EQU	4

MAX_BOTTOM_MARGIN	equ	127
MAX_PAGE_LENGTH_LINES	equ	127
MAX_PAGE_LENGTH_INCHES	equ	22
MAX_LEFT_MARGIN		EQU	134		;2 less than right margin.

MAX_VT		EQU	64
MAX_HT		EQU	28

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
_OPT_INTRA_LINE_SPACING		equ	24		;optimal = 24/180 inch

_DEF_JUSTIFICATION		equ	LEFT_JUSTIFICATION
_DEF_PAGE_SPACE			equ	11*360		;3960/360 = 11 INCH
_DEF_BOTTOM_MARGIN_SPACE	equ	0		;no perforation skip.
_DEF_INTL_CHR_SET		equ	0		;USA3
A4_PORTRAIT_PAGE_SPACE		EQU	12*360		;11.7 INCH
A4_PAGE_SPACE_ADJ		EQU	130		;approx .3 * 360
MAX_LINE_DOT_SPACE		equ	136*240		;136 * 6 dots/char
DOTS_PER_PICA_CHAR		equ	240		;6 dots.

;-------------------- SEIKO_TJ.ASM CONSTANTS -----------------

ZERO		equ	00H

CAPABILITY_1	equ	0000000001110001b	;cut sheet feeder cmmd avail
						;paper size cmmd NOT avail
						;font selection cmmd NOT avail
						;char table selection cmmd NOT avail
						;intl char set cmmd avail
						;bottom bargin cmmd avail
						;justification cmmd avail
						;page orientation cmmd NOT avail
						;color NOT avail
						;character style NOT avail

CAPABILITY_2	equ	0010011110111101b	;elite pitch avail
						;proportional pitch NOT avail
						;condensed pitch avail
						;emphasized mode avail
						;double-strike mode avail
						;enlarged mode avail
						;italic mode NOT avail
						;underline mode avail
						;double-underscore avail
						;superscript avail
						;subscript avail
						;15 pitch NOT avail
						;double-height mode NOT avail
						;nlq mode avail
						;color NOT avail

;--------------------- line mode array bit map ------------------------

E_BIT		equ	01h			;Elite
C_BIT		equ	04h			;Condensed
DW_BIT		equ	20h			;Enlarged (double-width)
SS_BIT		equ	40h			;Super/Subscript
DU_BIT		equ	80h			;Double-underscore

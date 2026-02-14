;*****************************************************************************
; Common constant declarations for TSM thai printer drivers
;
;*****************************************************************************
include tsm.inc

FALSE	equ	0
TRUE	equ	not FALSE

TURN_ON		equ	1
TURN_OFF	equ	0
ON_OFF_MASK	equ	00000001b

YES		equ	1
NO		equ	0

ASCII_TBL_NUM	equ	1		;input data is SIC TISI (new)
VERSION_STR	equ	'V1.30C'
TPD_VERSION	equ	133h

;-----------ASCII CONSTANTS---------------------

NUL	equ	0
BEL	equ	07h
BS	equ	08h
HT	equ	09h
VT	equ	0bh
SO	equ	0eh
SI_MODE	equ	0fh
DC1	equ	11h
DC2	equ	12h
DC3	equ	13h
DC4	equ	14h
CAN	equ	18h
EM	equ	19h
_ESC	equ	1bh
EOF	equ	1ah
US	equ	1fh
DEL	equ	7fh

CR	equ	0dh
LF	equ	0ah
FF	equ	0ch

BLANK	equ	020H

;------------------ character grouping ----------------------

UP	equ	0			;upper vowel group
UNDER	equ	2			;lower vowel group
GND	equ	4			;normal level char
SPC	equ	6			;sala-o, mai-muan & mai-malai
GRPH	equ	8			;special graphic characters group 1
GRPH1	equ	10			;special graphic chars group 2
GRPH2	equ	12			;special graphic chars group 3
CC_GR	equ	100			;control code group

TRAILING_SPACE	equ	0
EXPANSION_CHAR	equ	0A0H
V_AO	equ	0D0H	
V_UI	equ	0D1H
V_E	equ	0D4H
V_EE	equ	0D5H
V_EEU	equ	0D6H
V_EER	equ	0D7H
V_U	equ	0D8H
V_UU	equ	0D9H
V_PINTU	equ	0DAH

V_O	equ	0E2H
V_MON	equ	0E3H
V_MLI	equ	0E4H
V_TKU	equ	0E7H
T_EAK	equ	0E8H
T_TUO	equ	0E9H
T_TRE	equ	0EAH
T_CTVA	equ	0EBH
V_GARAN	equ	0ECH
V_NKHIT	equ	0EDH

IF ASCII_TBL_NUM

;------------- EQUATES FOR COMPOUND VOWELS AND SPECIAL VOWELS ----

LOW_PART	equ	0DEH		; LEG OF MAI-MUAN, MAI-MALAI
UI_COMPOUND	equ	080H		; START OF SALA-UI COMPOUND SEQ
E_COMPOUND	equ	090H		; START OF SALA-E COMPOUND SEQ
EE_COMPOUND	equ	084H		; START OF SALA-EE COMPOUND SEQ
EEU_COMPOUND	equ	088H		; START OF SALA-EEU COMPOUND SEQ
EER_COMPOUND	equ	08CH		; START OF SALA-EER COMPOUND SEQ
SPC_BIAS	equ	-7		; BIAS FOR CONVERSION OF
					; MAI-MUAN, MAI-MALAI & SALA-OH
GRPH_TAIL	equ	095h		; GRAPHIC CHAR FOR EXTENDING THE
					; OTHER GRAPHIC CHARS USE IN
					; PRINTING TABLE
CLOSE		equ	003h

ELSE

;------------ EQUATES FOR OLD SIC ASCII TABLE -----------------
;
LOW_PART	equ	09FH		; LEG OF MAI-MUAN, MAI-MALAI
UI_COMPOUND	equ	092H		; START OF SALA-UI COMPOUND SEQ
E_COMPOUND	equ	096H		; START OF SALA-E COMPOUND SEQ
EE_COMPOUND	equ	09BH		; START OF SALA-EE COMPOUND SEQ
EEU_COMPOUND	equ	0DBH		; START OF SALA-EEU COMPOUND SEQ
EER_COMPOUND	equ	0FBH		; START OF SALA-EER COMPOUND SEQ
SPC_BIAS	equ	000H		; BIAS FOR CONVERSION OF
					; MAI-MUAN, MAI-MALAI & SALA-OH
GRPH_TAIL	equ	084h		; GRAPHIC CHAR FOR EXTENDING THE
					; OTHER GRAPHIC CHARS USE IN
					; PRINTING TABLE
CLOSE		equ	0ffh

ENDIF

;------------------ A0-expansion mode -------------

THAI_MODE_CODE		equ	0B7H		;'·'
_ENG_MODE		equ	0
_A0_EXP_MODE_0		equ	0
_A0_EXP_MODE_1		equ	1
_A0_EXP_MODE_2		equ	2

;--------------- page orientation -----------------

_PORTRAIT	equ	0
_LANDSCAPE	equ	1

;--------------- paper size -----------------------

_A4	equ	1
_A5	equ	2
_B5	equ	4
_LT	equ	5
_HL	equ	6
_LG	equ	7

;---------------- printer capability bit map -------------------------

CUT_SHEET_FEEDER_BIT	equ	0001h		;avail 1
PAPER_SZ_BIT		equ	0002h
FONT_BIT		equ	0004h
CHR_TBL_BIT		equ	0008h
INTL_CHR_SET_BIT	equ	0010h
BOT_MARG_BIT		equ	0020h
JUST_BIT		equ	0040h
ORIENTATION_BIT		equ	0080h
COLOR_BIT		equ	0100h
CHR_STYLE_BIT		equ	0200h

ELITE_BIT		equ	0001h		;avail 2
PROPORTIONAL_BIT	equ	0002h
CONDENSED_BIT		equ	0004h
EMPHASIZED_BIT		equ	0008h
DOUBLE_STRIKE_BIT	equ	0010h
ENLARGED_BIT		equ	0020h
ITALIC_BIT		equ	0040h
UNDERLINE_BIT		equ	0080h
DOUBLE_UNDERSCORE_BIT	equ	0100h
SUPERSCRIPT_BIT		equ	0200h
SUBSCRIPT_BIT		equ	0400h
PITCH_15_BIT		equ	0800h
DOUBLE_HEIGHT_BIT	equ	1000h
NLQ_BIT			equ	2000h

;--------------------- in_cmmd_set bit map ----------------------------

ESC_6_CMMD_BIT		equ	0001h		;ESC '6'     command available
ESC_7_CMMD_BIT		equ	0002h		;ESC '7'     command available
ESC_e_CMMD_BIT		equ	0004h		;ESC 'e' m n command available
ESC_f_CMMD_BIT		equ	0008h		;ESC 'f' m n command available
ESC_i_CMMD_BIT		equ	0010h		;ESC 'i' n   command available
ESC_j_CMMD_BIT		equ	0020h		;ESC 'j' n   command available

;---------------------	printer retry count -----------------------------
STATUS_RETRY_VALUE	equ	2000    ;40000
RESET_WAIT_VALUE	equ	1000    ;1000
WAIT_STATUS_VALUE	equ	60      ;30
RESET_SECOND_DELAY	equ	4	;4 second

;---------------------	code id           -------------------------------
USE_DEFAULT		equ	0	;for pcb only
TIS_SIC_CODE		equ	1
TIS_988_CODE		equ	2
TIS_IBM_CODE		equ	3	;(nec=TIS-PS/2)
TIS_IRC_CODE		equ	4	;(nec=TIS-08)
OSIC_CODE		equ	5
KU1_CODE		equ	6	;(nec=KU-STD PW5300)
KU2_CODE		equ	7	;(nec=KU-15)
DTM_CODE		equ	8
SANYO_CODE		equ	9
MAX_CODE		equ	9	;Last code 
DEFAULT_CODE		=	TIS_SIC_CODE;overwrite by each driver

;---------------------	code option       -------------------------------
PO_NO_SPC_EXTENDED	equ	0001h	;Don't extend SPC top
DEFAULT_OPTION		=	0	;overwrite by each driver

;
; Use macro from TSM.INC to generate include file
;
geninc	%TPM,<.inc>

IFDEF BETA
geninc	BETA,<msg.inc>
ELSE
geninc	%PD,<msg.inc>
ENDIF

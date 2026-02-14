PAGE    62,132
TITLE   TSM THAI PRINTER DRIVER TEST PROGRAM
;===========================================================================
;
;	Program:	TPDTEST.ASM
;	Purpose:	To test TSM's printer drivers
;	written:	12/9/87
;	by     :	Chuchart Chaiboonruang
;	For    :	Sahaviriya Infortech Company
;	Update :
;
;===========================================================================

code	segment
	assume	cs:code, ds:code
	org	100h
start:
	jmp	begin

include	lq1050t.inc

;===========================================================================
;
;	PRINTER CONTROL BLOCKS
;===========================================================================
pcb		label	byte
			dw	PRINTER_ID		;Printer driver id #
			dw	3			;Printer driver type
printer_number		dw	0			;Printer number : 0
org_int17		dd	?			;vector of int17 before being replaced
							;by any of the thai drivers.
old_int17		dd	?			;Old int 17h vector
			dd	?			;Thai printer driver entry point
			dd	?			;Thai printer driver call table ptr.
cut_sheet_selected	db	NO			;Cut sheet : Not using
pcb_orientation		db	_DEF_PG_ORIENTATION	;Page Orientation
pcb_paper_len		dw	0b00h			;Paper length : 11 inch
pcb_paper_sz		db	_DEF_PAPER_SZ		;Paper size
pcb_bot_marg		db	_DEF_BOT_MARGIN		;Bottom margin
pcb_left_marg		db	_DEF_LEFT_MARGIN	;Left margin
pcb_right_marg		db	_DEF_RIGHT_MARGIN	;Right margin
total_line_spacing	db	_DEF_LINE_SPACING	;Line spacing
opt_intra_line_spacing	db	_OPT_INTRA_LINE_SPACING	;Intra-line spacing
pcb_font		db	_DEF_CHR_FONT		;Font
pcb_chr_tbl		db	_DEF_CHR_TBL		;Character table 
pcb_intl_chr_set	db	_DEF_INTL_CHR_SET	;International character set
effective_master_style	label	byte
effective_print_style	dw	0			;Print style : Normal
pcb_color		db	_DEF_COLOR		;Color
pcb_chr_style		db	0			;Character style : normal
pcb_just		db	_DEF_JUSTIFICATION	;Justification
pcb_tbl_prn		db	OFF			;Table printing mode : normal
pcb_bypass		db	OFF			;Bypass mode : normal
pos_adj			db	ON			;Position adjustment status : active
sec_pos_adj		db	ON			;Secondary postional adjustment : OFF
A0_exp_mode		db	_A0_EXP_MODE_2		;A0-expansion mode : 2
check_blank		db	OFF			;Check blank mode status : Not on
check_blank_cnt		db	2			;Check blank count
spc_chr_chk_tbl		dd	0			;Ptr to special char check table
spc_chr_chk_mask	db	0			;Special char check mask byte : Not checking
status_check		db	ON			;Status pre-checking flag byte : ON
			dw	8 dup(0)		;Reserved
avail1			dw	CAPABILITY_1		;Available 1
avail2			dw	CAPABILITY_2		;Available 2
			db	4 dup(0)		;Reserved

PCB_LEN		=	offset $ - offset pcb

;===========================================================================
;
;	DEFAULT PRINTER CONTROL BLOCK
;===========================================================================
dpcb		label	byte
			dw	PRINTER_ID		;Printer driver id #
			dw	3			;Printer driver type
			dw	0			;Printer number : 0
			dd	?			;vector of int17 before being replaced
							;by any of the thai drivers.
			dd	?			;Old int 17h vector
			dd	?			;Thai printer driver entry point
			dd	?			;Thai printer driver call table ptr.
			db	OFF			;Cut sheet : Not using
			db	_DEF_PG_ORIENTATION	;Page Orientation
			dw	0b00h			;Paper length : 11 inch
			db	_DEF_PAPER_SZ		;Paper size
			db	_DEF_BOT_MARGIN		;Bottom margin
			db	_DEF_LEFT_MARGIN	;Left margin
			db	_DEF_RIGHT_MARGIN	;Right margin
def_total_line_spacing	db	_DEF_LINE_SPACING	;Line spacing
def_intra_line_spacing	db	_OPT_INTRA_LINE_SPACING	;Intra-line spacing
			db	_DEF_CHR_FONT		;Font
			db	_DEF_CHR_TBL		;Character table 
			db	_DEF_INTL_CHR_SET	;International character set
			dw	0			;Print style : Normal
			db	_DEF_COLOR		;Color
			db	0			;Character style : normal
			db	_DEF_JUSTIFICATION	;Justification
			db	OFF			;Table printing mode : normal
			db	OFF			;Bypass mode : normal
			db	ON			;Position adjustment status : active
			db	ON			;Secondary postional adjustment : OFF
			db	_A0_EXP_MODE_2		;A0-expansion mode : 2
			db	OFF			;Check blank mode status : Not on
			db	2			;Check blank count
			dd	0			;Ptr to special char check table
			db	0			;Special char check mask byte : Not checking
			db	ON			;Status pre-checking flag byte : ON
			dw	8 dup(0)		;Reserved
			dw	CAPABILITY_1		;Available 1
			dw	CAPABILITY_2		;Available 2
			db	4 dup(0)		;Reserved

;===========================================================================
;
;	DATA STRINGS
;===========================================================================

MAX_INIT_STR_LEN	equ	128
init_str		label	byte
init_str_body		db	CR,LF,'THIS IS INIT STRING',CR,LF
INIT_STR_LEN		=	offset $ - offset init_str

set_HT_seq		label	byte
			db	SET_HT_SEQ_LEN
set_HT_seq_data		db	_ESC,'D',10,20,30,40,50,60,70,80,90,100
			db	110,120,130,0
SET_HT_SEQ_LEN	=	offset $ - offset set_HT_seq_data

set_line_spc_seq	db	3,_ESC,'3'
line_spc		db	?
reset_seq		db	2,_ESC,'@'
set_left_margin_seq	db	3,_ESC,'l'
left_margin		db	0
set_right_margin_seq	db	3,_ESC,'Q'
right_margin		db	80
select_nlq_seq		db	3,_ESC,'x'
nlq			db	?
select_font_seq		db	3,_ESC,'k'
font			db	?
select_master_style_seq	db	3,_ESC,'!'
master_style		db	?
select_justification_seq	db	3,_ESC,'a'
justify				db	?

check_tbl	db	149 dup(0)
		db	11 dup(0ffh)
		db	96 dup(0)

num_str		db	'01234567890123456789012345678901234567890123456789'
		db	'012345678901234567890123456789012345678901234567890'
NUM_STR_LEN	=	offset $ - offset num_str

tbl_1	db	'––––––––––––––––––––––––––––––––––––––––––––––'
TBL_1_LEN	=	offset $ - offset tbl_1
tbl_2	db	'•            ดุ่คุ่ abcd                       •'
TBL_2_LEN	=	offset $ - offset tbl_2
tbl_3	db	'––––––––––––––––––––––––––––––––––––––––––––––'
TBL_3_LEN	=	offset $ - offset tbl_3

draft_str	db	'DRAFT '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16   <3 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
DRAFT_STR_LEN	=	offset $ - offset draft_str

nlq_str		db	'NLQ '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16   <3 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
NLQ_STR_LEN	=	offset $ - offset nlq_str

script_str	db	'SCRIPT '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16   <3 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
SCRIPT_STR_LEN	=	offset $ - offset script_str

elite_str	db	'ELITE '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16   <3 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
ELITE_STR_LEN	=	offset $ - offset elite_str

condensed_str	db	'CONDENSED '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16   <3 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
CONDENSED_STR_LEN	=	offset $ - offset condensed_str

emphasized_str	db	'EMPHASIZED '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16   <3 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
EMPHASIZED_STR_LEN	=	offset $ - offset emphasized_str

double_strike_str	db	'DOUBLE-STRIKE '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16   <3 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
DOUBLE_STRIKE_STR_LEN	=	offset $ - offset double_strike_str

enlarged_str	db	'ENLARGED '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16   <3 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
ENLARGED_STR_LEN	=	offset $ - offset enlarged_str

italic_str	db	'ITALIC '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16   <3 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
ITALIC_STR_LEN	=	offset $ - offset italic_str

underline_str	db	'UNDERLINE '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16   <3 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
UNDERLINE_STR_LEN	=	offset $ - offset underline_str

double_underscore_str	db	'DOUBLE-UNDERSCORE '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16   <3 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
DOUBLE_UNDERSCORE_STR_LEN	=	offset $ - offset double_underscore_str

superscript_str	db	'SUPERSCRIPT '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16   <3 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
SUPERSCRIPT_STR_LEN	=	offset $ - offset superscript_str

subscript_str	db	'SUBSCRIPT '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16   <3 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
SUBSCRIPT_STR_LEN	=	offset $ - offset subscript_str

pitch_15_str	db	'PITCH 15 '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16   <3 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
PITCH_15_STR_LEN	=	offset $ - offset pitch_15_str

double_height_str	db	'DOUBLE-HEIGHT '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16   <3 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
DOUBLE_HEIGHT_STR_LEN	=	offset $ - offset double_height_str

color_str	db	'COLOR '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16   <3 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
COLOR_STR_LEN	=	offset $ - offset color_str

chr_style_str	db	'CHARACTER STYLE '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16   <3 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
CHR_STYLE_STR_LEN	=	offset $ - offset chr_style_str

justify_str	db	'JUSTIFY '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16   <3 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
JUSTIFY_STR_LEN	=	offset $ - offset justify_str

string1		db	 '12345678901234567890123456789012345678901234567890'
		db	 '12345678901234567890123456789012345678901234567890'
		db	 '12345678901234567890123456789012345678901234567890',CR,LF
		db       'ขี้ตู่ไปกลางนา '
                db       'ขี้ใต้ตาตุ๊กแก '
                db       'ภูเขาต่ำใต้ในไห12', 0a0h, '<A0>'
                db       'มิสู้อยู่อย่างคน '
                db       'ดูดูมันมิมีทื่อยู่ได้16   <3 blanks'
                db       'ดี๊ดี๋ คุ่คี่ในไหม'
                db       'สูดูน้ำภูเขาใส'
                db       '๑๒๓๔๕๖๗๘๙๐12'
                db       'ยุคนี้ต้องมุใหญ่6'
                db       'ตุ๊ดตู่รีบเร่งไปภูปั่น9 '
                db       'หนูน้อยดูให้ดีดี6 '
                db       'ดูน้ำใสและปลาปู3— '
                db       'สิ่งใดอยู่ในตู้6'
                db       'ภูเขาต่ำต้อย3'
                db       'เจ้าจะไป1'
		db	CR, LF
STRING1_LEN	=	offset $ - offset string1

def_str		db	'DEFAULT TEST '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16  <2 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
DEF_STR_LEN	=	offset $ - offset def_str

bypass_str	db	'BYPASS TEST '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16  <2 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
BYPASS_STR_LEN	=	offset $ - offset bypass_str

A0_str	db	'A0 EXPANSION TEST '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16  <2 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
A0_STR_LEN	=	offset $ - offset A0_str

tab_str	db	'RESET TAB TEST ',CR,LF
		db	'ขี้ตู่ไปนา', HT,'ขี้ตาตุ๊กแก', HT
                db	'มิสู้คน', HT,'ดูดูมันมิมีทื่อยู่ได้', HT
                db	'ดี๊ดี๋ คู่คี่ในไหม'
TAB_STR_LEN	=	offset $ - offset tab_str

check_blank_str	db	'CHECK BLANK TEST '
		db	'ขี้ตู่ไปกลางนา ขี้ใต้ตาตุ๊กแก9', 0a0h, '<A0>'
                db	'มิสู้อยู่อย่างคน ดูดูมันมิมีทื่อยู่ได้16  <2 blanks>'
                db	'ดี๊ดี๋ คู่คี่ในไหม8•',0a0h,'<A0>สูดูน้ำภูเขาใส4'
                db	'๑๒๓๔๕๖๗๘๙๐ยุคนี้ต้องมุใหญ่'
CHECK_BLANK_STR_LEN	=	offset $ - offset check_blank_str

pause_mssg_str	db	'Press any key to continue','$'

tsm_installed	db	?

;===========================================================================
;
;	display_mssg
;
; Purpose: Display a $-terminated message string.
; Input: DS:DX <-- ptr to message string.
; Return: None.
;===========================================================================
display_mssg	proc	near
	push	ax
	mov	ah, PRINT_STRING
	int	DOS
	pop	ax
	ret
display_mssg	endp

;===========================================================================
;
;	Printer
;
;	Input:	AL <-- char to print
;===========================================================================
printer	proc	near
	push	ax
	push	dx
p_1:
	mov	ah, 0
	mov	dx, [printer_number]
	int	17h
	test	ah, 29h
	jnz	p_1
	pop	dx
	pop	ax
	ret
printer	endp

;===========================================================================
;
;	Form_feed
;===========================================================================
form_feed	proc	near
	push	ax
	mov	al, FF
	call	printer
	pop	ax
	ret
form_feed	endp

;===========================================================================
;
;	Line_feed
;===========================================================================
line_feed	proc	near
	push	ax
	mov	al, CR
	call	printer
	mov	al, LF
	call	printer
	pop	ax
	ret
line_feed	endp

;===========================================================================
;	send_ctrl_seq_to_printer
;
;	Purpose: Send a control code sequence to printer
;	Input: DS:SI <-- ptr to control code string, in which the
;			first byte of the string gives the number
;			of bytes of data to follow.
;===========================================================================
send_ctrl_seq_to_printer	proc	near
	push	ax
	push	cx
	push	si
	lodsb
	xor	ch, ch
	mov	cl, al
	jcxz	sc_ret
	cld
sc_1:
	lodsb
	call	printer
	loop	sc_1
sc_ret:
	pop	si
	pop	cx
	pop	ax
	ret
send_ctrl_seq_to_printer	endp

;===========================================================================
;
;	Print_data_string
;
;	Input:	DS:SI <-- ptr to string
;		CX <-- string length
;===========================================================================
print_data_string	proc	near
	push	ax
	push	cx
	push	si
	jcxz	pd_ret
	cld
pd_1:
	lodsb
	call	printer
	loop	pd_1
pd_ret:
	pop	si
	pop	cx
	pop	ax
	ret
print_data_string	endp

;===========================================================================
;
;	Print_line
;
;	Input:	DS:SI <-- ptr to string
;		CX <-- string length
;===========================================================================
print_line	proc	near
	push	ax
	push	cx
	push	si
	jcxz	pl_2
	cld
pl_1:
	lodsb
	call	printer
	loop	pl_1
pl_2:
	call	line_feed
	pop	si
	pop	cx
	pop	ax
	ret
print_line	endp

;===========================================================================
;
;	Dump_string
;
;	Input:	DS:SI <-- src string
;		CX <-- str len
;===========================================================================
dump_string	proc	near
	push	ax
	push	cx
	push	si
	jcxz	ds_ret
	cld
ds_1:
	lodsb
ds_2:
	mov	ah, 0
	mov	dx, [printer_number]
	pushf
	call	[org_int17]
	test	ah, 29h
	jnz	ds_2
	loop	ds_1
ds_ret:
	pop	si
	pop	cx
	pop	ax
dump_string	endp

;===========================================================================
;
;	Init_printer
;===========================================================================
init_printer	proc	near
	push	ax
	push	si
	lea	si, reset_seq
	call	send_ctrl_seq_to_printer
	mov	[master_style], 0
	lea	si, select_master_style_seq
	call	send_ctrl_seq_to_printer
	mov	[nlq], OFF
	lea	si, select_nlq_seq
	call	send_ctrl_seq_to_printer
	mov	[font], 0
	lea	si, select_font_seq
	call	send_ctrl_seq_to_printer
	mov	[left_margin], 5
	lea	si, set_left_margin_seq
	call	send_ctrl_seq_to_printer
	mov	[right_margin], 75
	lea	si, set_right_margin_seq
	call	send_ctrl_seq_to_printer
	mov	al, CR
	call	printer
	pop	si
	pop	ax
	ret
init_printer	endp

;===========================================================================
;
;	Print_table
;===========================================================================
print_table	proc	near
	push	cx
	push	si
	mov	[line_spc], 50
	lea	si, set_line_spc_seq
	call	send_ctrl_seq_to_printer
	lea	si, tbl_1
	mov	cx, TBL_1_LEN
	call	print_data_string
	call	line_feed
	mov	cx, 3
pt_1:
	lea	si, tbl_2
	push	cx
	mov	cx, TBL_2_LEN
	call	print_data_string
	call	line_feed
	pop	cx
	loop	pt_1
	lea	si, tbl_3
	mov	cx, TBL_3_LEN
	call	print_data_string
	call	line_feed
	
	pop	si
	pop	cx
	ret
print_table	endp

;===========================================================================
;
;	Print_num_str
;===========================================================================
print_num_str	proc	near
	push	cx
	push	si
	lea	si, num_str
	mov	cx, NUM_STR_LEN
	call	print_line
	pop	si
	pop	cx
	ret
print_num_str	endp

;===========================================================================
;
;	Print_string1
;===========================================================================
print_string1	proc	near
	push	cx
	push	si
	lea	si, string1
	mov	cx, STRING1_LEN
	call	print_data_string
	pop	si
	pop	cx
	ret
print_string1	endp

;===========================================================================
;
;	init_prn_to_PCB
;===========================================================================
init_prn_to_PCB	proc	near
	push	ax
	push	bx
	push	dx
	push	si

	cmp	[tsm_installed], TRUE
	je	i_1
	lea	si, pcb
	cmp	[si].p_drv_id, MIN_TSM_PRN_ID
	jb	i_ret
	mov	ah, P_INIT_FROM_PCB_FUNC
	call	[si].p_priv_entry
	jmp	i_ret

i_1:
	mov	ah, _TSM_MUX_NUM
	mov	al, _P_PCB
	mov	bh, _TPM_CHANNEL_NUM
	mov	bl, 1
	mov	dx, [printer_number]
	lea	si, pcb
	int	MULTIPLEXER_INT

i_ret:
	pop	si
	pop	dx
	pop	bx
	pop	ax
	ret
init_prn_to_PCB	endp

;===========================================================================
;
;	Style_test
;===========================================================================
style_test	proc	near
	push	ax
	push	bx
	push	cx
	push	si

	lea	bx, pcb
	mov	[bx].p_orientation, 0
	mov	[bx].p_paper_sz, 1
	mov	[bx].p_left_marg, 5
	mov	[bx].p_right_marg, 75
	mov	[bx].p_paper_len, 0b00h
	mov	[bx].p_bot_marg, 0
	mov	[bx].p_line_spc, 45
	mov	al, [def_intra_line_spacing]
	mov	[bx].p_int_line_spc, al
	mov	[bx].p_font, 0
	mov	[bx].p_chr_tbl, 0
	mov	[bx].p_intl_chr_set, 0
	mov	[bx].p_style, 0
	mov	[bx].p_color, 1
	mov	[bx].p_just, 1
	mov	[bx].p_tbl_prn, 2
	mov	[bx].p_bypass, 0
	mov	[bx].p_pos_adj, 1
	mov	[bx].p_sec_pos_adj, 1
	mov	[bx].p_a0_exp, 2
	mov	[bx].p_check_blank, 1
	mov	[bx].p_chk_blk_cnt, 2
	mov	[bx].p_status_check, 1
	mov	[bx].p_mask_spc_tbl, 1
	mov	ax, ds
	mov	word ptr [bx].p_chk_spe_ptr + 2, ax
	lea	ax, check_tbl
	mov	word ptr [bx].p_chk_spe_ptr, ax
	call	init_prn_to_PCB
	mov	cx, DRAFT_STR_LEN
	lea	si, draft_str
	call	print_line

	mov	[bx].p_font, 0
	mov	[bx].p_style, 2000h
	call	init_prn_to_PCB
	mov	cx, NLQ_STR_LEN
	lea	si, nlq_str
	call	print_line

	mov	[bx].p_font, 1
	mov	[bx].p_style, 2000h
	call	init_prn_to_PCB
	mov	cx, SCRIPT_STR_LEN
	lea	si, script_str
	call	print_line

	mov	[bx].p_style, 2001h
	call	init_prn_to_PCB
	mov	cx, ELITE_STR_LEN
	lea	si, elite_str
	call	print_line

	mov	[bx].p_style, 2004h
	call	init_prn_to_PCB
	mov	cx, CONDENSED_STR_LEN
	lea	si, condensed_str
	call	print_line

	mov	[bx].p_style, 2008h
	call	init_prn_to_PCB
	mov	cx, EMPHASIZED_STR_LEN
	lea	si, emphasized_str
	call	print_line

	mov	[bx].p_style, 2010h
	call	init_prn_to_PCB
	mov	cx, DOUBLE_STRIKE_STR_LEN
	lea	si, double_strike_str
	call	print_line

	mov	[bx].p_style, 2020h
	call	init_prn_to_PCB
	mov	cx, ENLARGED_STR_LEN
	lea	si, enlarged_str
	call	print_line

	int	3
	mov	[bx].p_style, 2040h
	call	init_prn_to_PCB
	mov	cx, ITALIC_STR_LEN
	lea	si, italic_str
	call	print_line

	mov	[bx].p_style, 2080h
	call	init_prn_to_PCB
	mov	cx, UNDERLINE_STR_LEN
	lea	si, underline_str
	call	print_line

	mov	[bx].p_style, 2100h
	call	init_prn_to_PCB
	mov	cx, DOUBLE_UNDERSCORE_STR_LEN
	lea	si, double_underscore_str
	call	print_line

	mov	[bx].p_style, 2200h
	call	init_prn_to_PCB
	mov	cx, SUPERSCRIPT_STR_LEN
	lea	si, superscript_str
	call	print_line

	mov	[bx].p_style, 2400h
	call	init_prn_to_PCB
	mov	cx, SUBSCRIPT_STR_LEN
	lea	si, subscript_str
	call	print_line

	mov	[bx].p_style, 2800h
	call	init_prn_to_PCB
	mov	cx, PITCH_15_STR_LEN
	lea	si, pitch_15_str
	call	print_line

	mov	[bx].p_style, 3000h
	call	init_prn_to_PCB
	mov	cx, DOUBLE_HEIGHT_STR_LEN
	lea	si, double_height_str
	call	print_line

	pop	si
	pop	cx
	pop	bx
	pop	ax
	ret
style_test	endp

;===========================================================================
;
;	Test_color
;===========================================================================
test_color	proc	near
	push	bx
	push	cx
	push	si

	lea	bx, pcb
	test	[bx].p_avail1, COLOR_BIT
	jz	tc_ret
	mov	cx, 8
tc_1:
	mov	[bx].p_color, cl
	dec	[bx].p_color
	call	init_prn_to_PCB
	push	cx
	mov	cx, COLOR_STR_LEN
	lea	si, color_str
	call	print_line
	pop	cx
	loop	tc_1

tc_ret:
	pop	si
	pop	cx
	pop	bx
	ret
test_color	endp

;===========================================================================
;
;	Test_character_style
;===========================================================================
test_character_style	proc	near
	push	bx
	push	cx
	push	si

	lea	bx, pcb
	test	[bx].p_avail1, CHR_STYLE_BIT
	jz	tcs_ret
	mov	[bx].p_just, 3
	mov	cx, 4
tcs_1:
	mov	[bx].p_chr_style, cl
	dec	[bx].p_chr_style
	call	init_prn_to_PCB
	push	cx
	mov	cx, CHR_STYLE_STR_LEN
	lea	si, chr_style_str
	call	print_line
	pop	cx
	loop	tcs_1

tcs_ret:
	pop	si
	pop	cx
	pop	bx
	ret
test_character_style	endp

;===========================================================================
;
;	Test_justify
;===========================================================================
test_justify	proc	near
	push	bx
	push	cx
	push	si
	mov	cx, 4
	lea	bx, pcb
tj_1:
	mov	[bx].p_just, cl
	dec	[bx].p_just
	call	init_prn_to_PCB
	push	cx
	mov	cx, JUSTIFY_STR_LEN
	lea	si, justify_str
	call	print_line
	pop	cx
	loop	tj_1

	pop	si
	pop	cx
	pop	bx
	ret
test_justify	endp

;===========================================================================
;
;	Copy_PCB
;
;	Input:	DS:SI <-- dst PCB
;		ES:DI <-- src PCB
;===========================================================================
copy_PCB	proc	near
	push	ax
	push	cx
	push	di
	push	si
	push	ds
	push	es

	mov	cx, ds
	mov	ax, es
	mov	ds, ax
	mov	es, cx
	xchg	si, di
	cld
	mov	cx, PCB_LEN
	rep	movsb

	pop	es
	pop	ds
	pop	si
	pop	di
	pop	cx
	pop	ax
	ret
copy_PCB	endp

;===========================================================================
;
;	Test_org_int
;===========================================================================
test_org_int	proc	near
	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	push	si
	push	es

	mov	ah, _TSM_MUX_NUM
	mov	al, _P_GET_ORG_VECTOR
	mov	bh, _TPM_CHANNEL_NUM
	mov	dx, [printer_number]
	int	MULTIPLEXER_INT
	mov	word ptr [org_int17], di
	mov	ax, es
	mov	word ptr org_int17[2], ax
	lea	si, string1
	mov	cx, STRING1_LEN
	call	dump_string

	lea	si, string1
	mov	cx, STRING1_LEN
	call	print_data_string

	pop	es
	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
test_org_int	endp

;===========================================================================
;
;	Test_tbl_prn
;===========================================================================
test_tbl_prn	proc	near
	push	ax
	push	bx
	push	dx

	mov	ah, _TSM_MUX_NUM
	mov	al, _P_TBL_PRINTING_MODE
	mov	bh, _TPM_CHANNEL_NUM
	mov	bl, 2
	mov	dx, [printer_number]
	int	MULTIPLEXER_INT
	call	print_table

	mov	ah, _TSM_MUX_NUM
	mov	al, _P_TBL_PRINTING_MODE
	mov	bh, _TPM_CHANNEL_NUM
	mov	bl, 1
	mov	dx, [printer_number]
	int	MULTIPLEXER_INT
	call	print_table

	mov	ah, _TSM_MUX_NUM
	mov	al, _P_TBL_PRINTING_MODE
	mov	bh, _TPM_CHANNEL_NUM
	mov	bl, 0
	mov	dx, [printer_number]
	int	MULTIPLEXER_INT
	call	print_table

	pop	dx
	pop	bx
	pop	ax
	ret
test_tbl_prn	endp

;===========================================================================
;
;	Test_PCB
;===========================================================================
test_PCB	proc	near
	push	ax
	push	si

	lea	si, pcb
	mov	[si].p_orientation, 1
	mov	[si].p_paper_sz, 4
	mov	[si].p_left_marg, 0
	mov	[si].p_right_marg, 80
	mov	[si].p_paper_len, 500h
	mov	[si].p_bot_marg, 1
	mov	[si].p_line_spc, 60
	mov	[si].p_int_line_spc, 30
	mov	[si].p_font, 1
	mov	[si].p_chr_tbl, 1
	mov	[si].p_intl_chr_set, 1
	mov	[si].p_style, 3131h
	mov	[si].p_color, 1
	mov	[si].p_just, 0
	mov	[si].p_tbl_prn, 2
	mov	[si].p_bypass, 1
	mov	[si].p_pos_adj, 0
	mov	[si].p_a0_exp, 0
	mov	[si].p_check_blank, 1
	mov	[si].p_chk_blk_cnt, 3
	mov	[si].p_status_check, 0
	mov	[si].p_mask_spc_tbl, 1
	mov	ax, ds
	mov	word ptr [si].p_chk_spe_ptr + 2, ax
	lea	ax, check_tbl
	mov	word ptr [si].p_chk_spe_ptr, ax

	call	init_prn_to_PCB
	call	print_string1

	lea	si, pcb
	mov	[si].p_orientation, 1
	mov	[si].p_paper_sz, 4
	mov	[si].p_left_marg, 10
	mov	[si].p_right_marg, 70
	mov	[si].p_paper_len, 500h
	mov	[si].p_bot_marg, 1
	mov	[si].p_line_spc, 60
	mov	[si].p_int_line_spc, 30
	mov	[si].p_font, 1
	mov	[si].p_chr_tbl, 0
	mov	[si].p_intl_chr_set, 0
	mov	[si].p_style, 2840h
	mov	[si].p_color, 1
	mov	[si].p_just, 0
	mov	[si].p_tbl_prn, 2
	mov	[si].p_bypass, 0
	mov	[si].p_pos_adj, 0
	mov	[si].p_a0_exp, 2
	mov	[si].p_check_blank, 1
	mov	[si].p_chk_blk_cnt, 3
	mov	[si].p_status_check, 0
	mov	[si].p_mask_spc_tbl, 1
	mov	ax, ds
	mov	word ptr [si].p_chk_spe_ptr + 2, ax
	lea	ax, check_tbl
	mov	word ptr [si].p_chk_spe_ptr, ax

	int	3
	call	init_prn_to_PCB
	call	print_string1
	call	print_table
	call	print_string1

	call	print_string1
	call	print_string1
	call	form_feed

	lea	si, pcb
	mov	[si].p_orientation, 0
	mov	[si].p_paper_sz, 1
	mov	[si].p_left_marg, 5
	mov	[si].p_right_marg, 75
	mov	[si].p_paper_len, 0b00h
	mov	[si].p_bot_marg, 0
	mov	[si].p_line_spc, 45
	mov	al, [def_intra_line_spacing]
	mov	[si].p_int_line_spc, al
	mov	[si].p_font, 0
	mov	[si].p_chr_tbl, 0
	mov	[si].p_intl_chr_set, 0
	mov	[si].p_style, 2005h
	mov	[si].p_color, 1
	mov	[si].p_just, 0
	mov	[si].p_tbl_prn, 0
	mov	[si].p_bypass, 0
	mov	[si].p_pos_adj, 1
	mov	[bx].p_sec_pos_adj, 1
	mov	[si].p_a0_exp, 0
	mov	[si].p_check_blank, 1
	mov	[si].p_chk_blk_cnt, 3
	mov	[si].p_status_check, 1
	mov	[si].p_mask_spc_tbl, 1
	mov	ax, ds
	mov	word ptr [si].p_chk_spe_ptr + 2, ax
	lea	ax, check_tbl
	mov	word ptr [si].p_chk_spe_ptr, ax

	call	init_prn_to_PCB
	call	print_string1

	lea	si, pcb
	mov	[si].p_orientation, 0
	mov	[si].p_paper_sz, 1
	mov	[si].p_left_marg, 5
	mov	[si].p_right_marg, 75
	mov	[si].p_paper_len, 0b00h
	mov	[si].p_bot_marg, 0
	mov	[si].p_line_spc, 45
	mov	al, [def_intra_line_spacing]
	mov	[si].p_int_line_spc, al
	mov	[si].p_font, 0
	mov	[si].p_chr_tbl, 0
	mov	[si].p_intl_chr_set, 0
	mov	[si].p_style, 2005h
	mov	[si].p_color, 1
	mov	[si].p_just, 0
	mov	[si].p_tbl_prn, 1
	mov	[si].p_bypass, 0
	mov	[bx].p_pos_adj, 1
	mov	[si].p_sec_pos_adj, 1
	mov	[si].p_a0_exp, 1
	mov	[si].p_check_blank, 1
	mov	[si].p_chk_blk_cnt, 3
	mov	[si].p_status_check, 1
	mov	[si].p_mask_spc_tbl, 1
	mov	ax, ds
	mov	word ptr [si].p_chk_spe_ptr + 2, ax
	lea	ax, check_tbl
	mov	word ptr [si].p_chk_spe_ptr, ax

	call	init_prn_to_PCB
	call	print_string1

	call	init_printer
	call	style_test

	call	init_printer
	call	test_color

	call	init_printer
	call	test_justify

	call	init_printer
	call	test_character_style

	pop	si
	pop	ax
	ret
test_PCB	endp

;===========================================================================
;
;	Test_DPCB
;===========================================================================
test_DPCB	proc	near
	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	push	si
	push	es

	call	init_printer
	mov	cx, DEF_STR_LEN
	lea	si, def_str
	call	print_line
	mov	ah, _TSM_MUX_NUM
	mov	al, _P_DPCB
	mov	bh, _TPM_CHANNEL_NUM
	mov	bl, 0
	mov	dx, [printer_number]
	int	MULTIPLEXER_INT
	lea	si, dpcb
	call	copy_PCB

	lea	si, dpcb
	mov	[si].p_orientation, 1
	mov	[si].p_paper_sz, 4
	mov	[si].p_left_marg, 5
	mov	[si].p_right_marg, 75
	mov	[si].p_paper_len, 0b00h
	mov	[si].p_bot_marg, 0
	mov	[si].p_line_spc, 45
	mov	[si].p_int_line_spc, 22
	mov	[si].p_font, 1
	mov	[si].p_chr_tbl, 0
	mov	[si].p_intl_chr_set, 0
	mov	[si].p_style, 2001h
	mov	[si].p_color, 1
	mov	[si].p_just, 3
	mov	[si].p_tbl_prn, 2
	mov	[si].p_bypass, 0
	mov	[si].p_pos_adj, 1
	mov	[bx].p_sec_pos_adj, 1
	mov	[si].p_a0_exp, 2
	mov	[si].p_check_blank, 1
	mov	[si].p_chk_blk_cnt, 2
	mov	[si].p_status_check, 0
	mov	[si].p_mask_spc_tbl, 1
	mov	ax, ds
	mov	word ptr [si].p_chk_spe_ptr + 2, ax
	lea	ax, check_tbl
	mov	word ptr [si].p_chk_spe_ptr, ax

	mov	ah, _TSM_MUX_NUM
	mov	al, _P_DPCB
	mov	bh, _TPM_CHANNEL_NUM
	mov	bl, 1
	mov	dx, [printer_number]
	lea	si, dpcb
	int	MULTIPLEXER_INT

	lea	si, reset_seq
	call	send_ctrl_seq_to_printer
	mov	cx, DEF_STR_LEN
	lea	si, def_str
	call	print_line

	pop	es
	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
test_DPCB	endp

;===========================================================================
;
;	restore_PCB_DPCB
;===========================================================================
restore_PCB_DPCB	proc	near
	push	ax
	push	bx
	push	dx
	push	si
	push	es

	lea	si, pcb
	mov	[si].p_orientation, 0
	mov	[si].p_paper_sz, 1
	mov	[si].p_left_marg, 0
	mov	[si].p_right_marg, 80
	mov	[si].p_paper_len, 0b00h
	mov	[si].p_bot_marg, 0
	mov	[si].p_line_spc, 45
	mov	[si].p_int_line_spc, 22
	mov	[si].p_font, 0
	mov	[si].p_chr_tbl, 0
	mov	[si].p_intl_chr_set, 0
	mov	[si].p_style, 0
	mov	[si].p_color, 0
	mov	[si].p_chr_style, 0
	mov	[si].p_just, 0
	mov	[si].p_tbl_prn, 0
	mov	[si].p_bypass, 0
	mov	[si].p_pos_adj, 1
	mov	[si].p_sec_pos_adj,0
	mov	[bx].p_sec_pos_adj, 1
	mov	[si].p_a0_exp, 2
	mov	[si].p_check_blank, 1
	mov	[si].p_chk_blk_cnt, 2
	mov	[si].p_status_check, 0
	mov	[si].p_mask_spc_tbl, 0
	mov	word ptr [si].p_chk_spe_ptr + 2, 0
	mov	word ptr [si].p_chk_spe_ptr, 0


	mov	ah, _TSM_MUX_NUM
	mov	al, _P_DPCB
	mov	bh, _TPM_CHANNEL_NUM
	mov	bl, 0
	mov	dx, [printer_number]
	int	MULTIPLEXER_INT
	lea	si, pcb
	call	copy_PCB

	call	init_prn_to_PCB

	pop	es
	pop	si
	pop	dx
	pop	bx
	pop	ax
	ret
restore_PCB_DPCB	endp

;===========================================================================
;
;	Test_bypass
;===========================================================================
test_bypass	proc	near
	push	ax
	push	bx
	push	cx
	push	dx
	push	si

	mov	ah, _TSM_MUX_NUM
	mov	al, _P_BYPASS_MODE
	mov	bh, _TPM_CHANNEL_NUM
	mov	dx, [printer_number]
	mov	bl, 1
	int	MULTIPLEXER_INT
	mov	cx, BYPASS_STR_LEN
	lea	si, bypass_str
	call	print_line

	mov	ah, _TSM_MUX_NUM
	mov	al, _P_BYPASS_MODE
	mov	bh, _TPM_CHANNEL_NUM
	mov	dx, [printer_number]
	mov	bl, 0
	int	MULTIPLEXER_INT
	mov	cx, BYPASS_STR_LEN
	lea	si, bypass_str
	call	print_line

	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
test_bypass	endp

;===========================================================================
;
;	Test_A0_exp
;===========================================================================
test_A0_exp	proc	near
	push	ax
	push	bx
	push	cx
	push	dx
	push	si

	lea	si, select_justification_seq
	mov	[justify], 0
	call	send_ctrl_seq_to_printer
	call	print_num_str
	mov	ah, _TSM_MUX_NUM
	mov	al, _P_A0_EXPANSION_MODE
	mov	bh, _TPM_CHANNEL_NUM
	mov	dx, [printer_number]
	mov	bl, 0
	int	MULTIPLEXER_INT
	mov	cx, A0_STR_LEN
	lea	si, A0_str
	call	print_line

	mov	ah, _TSM_MUX_NUM
	mov	al, _P_A0_EXPANSION_MODE
	mov	bh, _TPM_CHANNEL_NUM
	mov	dx, [printer_number]
	mov	bl, 1
	int	MULTIPLEXER_INT
	mov	cx, A0_STR_LEN
	lea	si, A0_str
	call	print_line

	mov	ah, _TSM_MUX_NUM
	mov	al, _P_A0_EXPANSION_MODE
	mov	bh, _TPM_CHANNEL_NUM
	mov	dx, [printer_number]
	mov	bl, 2
	int	MULTIPLEXER_INT
	mov	cx, A0_STR_LEN
	lea	si, A0_str
	call	print_line

	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
test_A0_exp	endp

;===========================================================================
;
;	Test_tab_reset
;===========================================================================
test_tab_reset	proc	near
	push	ax
	push	bx
	push	cx
	push	dx
	push	si

	call	init_printer
	lea	si, set_HT_seq
	call	send_ctrl_seq_to_printer
	lea	si, select_justification_seq
	mov	[justify], 0
	call	send_ctrl_seq_to_printer
	mov	[nlq], ON
	lea	si, select_nlq_seq
	call	send_ctrl_seq_to_printer
	call	print_num_str
	mov	[master_style], 5
	lea	si, select_master_style_seq
	call	send_ctrl_seq_to_printer
	mov	cx, TAB_STR_LEN
	lea	si, tab_str
	call	print_line
	mov	ah, _TSM_MUX_NUM
	mov	al, _P_DEF_TAB_SETTINGS
	mov	bh, _TPM_CHANNEL_NUM
	mov	dx, [printer_number]
	int	MULTIPLEXER_INT
	call	print_num_str
	mov	cx, TAB_STR_LEN
	lea	si, tab_str
	call	print_line

	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
test_tab_reset	endp

;===========================================================================
;
;	Test_init_str
;===========================================================================
test_init_str	proc	near
	push	ax
	push	bx
	push	cx
	push	dx
	push	si

	mov	ah, _TSM_MUX_NUM
	mov	al, _P_SET_INIT_STR
	mov	bh, _TPM_CHANNEL_NUM
	mov	dx, [printer_number]
	lea	si, init_str
	mov	cx, INIT_STR_LEN
	int	MULTIPLEXER_INT
	call	init_printer

	mov	ah, _TSM_MUX_NUM
	mov	al, _P_SET_INIT_STR
	mov	bh, _TPM_CHANNEL_NUM
	mov	dx, [printer_number]
	lea	si, init_str
	mov	byte ptr [si], NUL
	mov	cx, 0
	int	MULTIPLEXER_INT
	call	init_printer

	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
test_init_str	endp

;===========================================================================
;
;	P_Test_org_int
;===========================================================================
p_test_org_int	proc	near
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	es

	mov	ah, GET_VECTOR_FUNC
	mov	dx, [printer_number]
	int	17h
	mov	word ptr [org_int17], bx
	mov	ax, es
	mov	word ptr org_int17[2], ax
	lea	si, string1
	mov	cx, STRING1_LEN
	call	dump_string

	lea	si, string1
	mov	cx, STRING1_LEN
	call	print_data_string

	pop	es
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
p_test_org_int	endp

;===========================================================================
;
;	p_Test_bypass
;===========================================================================
p_test_bypass	proc	near
	push	ax
	push	bx
	push	cx
	push	dx
	push	si

	mov	ah, BYPASS_FUNC
	mov	dx, [printer_number]
	mov	al, 1
	int	17h
	mov	cx, BYPASS_STR_LEN
	lea	si, bypass_str
	call	print_line

	mov	ah, BYPASS_FUNC
	mov	dx, [printer_number]
	mov	al, 0
	int	17h
	mov	cx, BYPASS_STR_LEN
	lea	si, bypass_str
	call	print_line

	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
p_test_bypass	endp

;===========================================================================
;
;	P_Test_check_blank
;===========================================================================
p_test_check_blank	proc	near
	push	ax
	push	bx
	push	cx
	push	dx
	push	si

	lea	si, select_justification_seq
	mov	[justify], 0
	call	send_ctrl_seq_to_printer
	call	print_num_str
	mov	ah, CHK_BLANK_FUNC
	mov	dx, [printer_number]
	mov	al, 0
	int	17h
	mov	cx, CHECK_BLANK_STR_LEN
	lea	si, check_blank_str
	call	print_line

	mov	ah, CHK_BLANK_FUNC
	mov	dx, [printer_number]
	mov	al, 1
	int	17h
	mov	cx, CHECK_BLANK_STR_LEN
	lea	si, check_blank_str
	call	print_line

	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
p_test_check_blank	endp

;===========================================================================
;
;	Pause
;===========================================================================
pause	proc	near
	push	ax
	push	dx
	lea	dx, pause_mssg_str
	call	display_mssg
	mov	ah, 0
	int	16h
	pop	dx
	pop	ax
	ret
pause	endp


;===========================================================================
;
;	M A I N   P R O G R A M
;===========================================================================
begin:
	call	init_printer

	;----------------------------------------------
	;
	;	Test functions of TPM
	;
	;----------------------------------------------

	;-----------	AL = 0

	mov	[tsm_installed], FALSE
	mov	ah, _TSM_MUX_NUM
	mov	al, _P_GET_INSTALLED_STATE
	mov	bh, _TPM_CHANNEL_NUM
	mov	dx, [printer_number]
	int	MULTIPLEXER_INT
	cmp	al, INSTALLED
	je	b_3
b_2:
	jmp	b_10

b_3:
	mov	[tsm_installed], TRUE
	cmp	cx, MIN_TSM_PRN_ID
	jb	b_2

	;-----------	AL = 3

	call	test_org_int

	;-----------	AL = 4

	call	test_tbl_prn
	

	;-----------	AL = 5

	push	es
	mov	ah, _TSM_MUX_NUM
	mov	al, _P_PCB
	mov	bh, _TPM_CHANNEL_NUM
	mov	bl, 0
	mov	dx, [printer_number]
	int	MULTIPLEXER_INT
	lea	si, pcb
	call	copy_PCB
	pop	es
	call	test_PCB

	;---------------- AL = 6
	
	call	test_DPCB

	;------------------ AL = 7

	call	test_bypass

	;------------------ AL = 8

	call	test_A0_exp

	;------------------- AL = 9

	call	test_tab_reset

	;------------------- AL = 10

	call	test_init_str

b_10:

	;----------------------------------------------
	;
	;	Test public functions of printer drivers
	;
	;----------------------------------------------

	mov	[tsm_installed], FALSE
	mov	ah, ID_FUNC
	mov	dx, [printer_number]
	int	17h
	cmp	ax, MIN_TSM_PRN_ID
	jb	b_end
	int	3
	call	p_test_org_int
	call	p_test_bypass
	call	p_test_check_blank

	mov	ah, EXT_ID_FUNC
	mov	dx, [printer_number]
	int	17h
	cmp	ax, MIN_TSM_PRN_ID
	jb	b_end
	lea	si, dpcb
	call	copy_PCB
	mov	di, bx
	lea	si, pcb
	call	copy_PCB
	push	cs
	pop	es
	call	test_PCB
	call	restore_PCB_DPCB

	call	pause
	mov	cx, NUM_STR_LEN
	lea	si, num_str
	call	print_data_string
	mov	ah, 1
	mov	dx, [printer_number]
	int	17h

	mov	ah, CHK_STATUS_FUNC
	mov	dx, [printer_number]
	int	17h


b_end:
	mov	ax, 4c00h
	int	21h

code	ends
	end	start


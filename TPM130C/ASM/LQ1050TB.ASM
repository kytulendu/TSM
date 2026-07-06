PAGE    62,132
TITLE   TSM THAI PRINTER DRIVER : BUFFER PROCESS MODULE

;**************************************************************************
;
;	Program:	Printer interrupt (int 17h)
;			(to support 3-level thai characters)
;
;			--------------------------------
;			For Epson's LQ1050 printers.
;			--------------------------------
;
;	Module :	Buffer Process			LQ1050TB.ASM
;			(other modules are	Control code process
;							LQ1050TC.ASM
;						Printer process
;							PRINT17T.ASM
;						Justify Process
;							LQ1050TJ.ASM)
;	written:	11/17/87
;	by     :	Chuchart Chaiboonruang
;	For    :	Sahaviriya Infortech Company
;
;	Update :
;
;	Features:
;
;	    1)	ESC '∑' n --- select thai mode where
;			n = 0 : Select temporary bypass mode. All data are sent to
;				printer directly  until reswitch to thai mode
;				(by resetting (ESC '@') or selecting thai mode
;				(ESC '∑' 1, 2 or 3).
;			n = 1 : switch to thai mode 1
;				In this mode, the driver processes data to printed
;				and rearranges for proper printing of thai characters.
;				the character A0 is treated just like a blank.
;			n = 2 : switch to thai mode 2. (A0-expansion mode 1)
;		 		In this mode, driver keeps a running count of
;				all lower vowels and upper Vowels seen since
;				the beginning of the current line or the last A0
;		 		seen. When the next A0 is received, if n is
;				the number of lower and upper vowels seen since
;				the beginning of the line or the last A0 seen,
;				then the driver will expand A0 to n spaces.
;		 	n = 3 : A0-expansion mode 2
;				Same as n = 2 except that the # of spaces is
;				n + 1 instead.
;		 		This is the default operating mode, when
;				resetting (with ESC '@') or at the start of
;				operation.
;		 		The addition of this extra command Is done for
;				the benefits of thai dbase and thai basic
;				programs.
;				This is the default mode.
;		Note: This is a slightly different command from what is available
;		      with earlier versions of printer drivers.
;
;	    2)	ESC '_' n	(Simulated) double-underscore mode.
;			where
;			n = 0	cancel double-underscore mode
;			    1	select double-underscore mode
;				It is cancelled also by ESC '!' n command.
;
;	    3)	ESC 'ø' n	Select table printing mode
;				Select a special operating mode in which
;				graphic chars use in drawing table borders
;				are extended so gap between them in the
;				vertical direction is reduced.
;			where
;			n = 0	Return to normal mode
;				(cancel table printing mode)
;				This is the default mode.
;		    	    1	Enter table printing mode in which special
;				graphic characters are extended downward so that
;				gap between the graphic chars are reduced.
;			    2	Enter table printing mode 2, special graphic
;				chars are extended upward and downward.
;	Limitations:
;		1) 1k byte main buffer (so line switching command must be
;			received before buffer is overrun.
;		2) 1 byte counters in ctrl flag arrays (meaning only upto
;			255 bytes of command sequences can be stored at each
;			print position.)
;**************************************************************************

;***************************** CONSTANTS SECTION **************************
;
;**************************************************************************

include	tpm.inc

;****************************** VARS SECTION ********************************
;
;****************************************************************************

IFDEF TESTBP
	extrn head_extend_seq:byte , add_to_xmit_buff:near
ENDIF

code    segment	para	public	'code'
	assume  cs:code,ds:code
	org	100h
begin:	jmp	initialize

;-------------- PUBLIC & EXTERNAL VARS ----------------

public	data_end_marker
public	main_char_ptr
public	line_0_buff
public	line_1_buff
public	line_2_buff
public	line_0_num
public	line_1_num
public	line_2_num
public	no_char_on_line
public	line_0_flag_array
public	line_1_flag_array
public	line_2_flag_array
public	line_0_cc_buff_ptr
public	line_1_cc_buff_ptr
public	line_2_cc_buff_ptr
public	remaining_line_dot_space
public	vowels_count
public	char_dot_table
public	group_table
public	process_table1
public	process_table2
public	process_table3
public	last_print_char
public	no_consec_blank
public	end_cc_buff_ptr
public	end_cc_cnt

extrn	code_option:word
extrn	main_buffer:byte
extrn	line_0_ctrl_code_buff:word
extrn	line_1_ctrl_code_buff:word
extrn	line_2_ctrl_code_buff:word
extrn	last_print_char_group:word
extrn	curr_print_col:word
extrn	inter_line_spacing:byte
extrn	intra_line_spacing:byte
extrn	total_line_spacing:byte
extrn	opt_intra_line_spacing:byte
extrn	total_page_space:word
extrn	remaining_page_space:word
extrn	bottom_margin_space:word
extrn	cut_sheet_selected:byte
extrn	effective_print_style:word
extrn	start_print_style:word
extrn	start_nlq:byte
extrn	effective_nlq:byte
extrn	start_sup_sub:byte
extrn	effective_sup_sub:byte
extrn	start_color:byte
extrn	effective_color:byte
extrn	start_font:byte
extrn	effective_font:byte
extrn	start_chr_style:byte
extrn	effective_chr_style:byte
extrn	paper_feed_data:byte
extrn	set_n_180_line_spacing_seq:byte
extrn	line_mode_array:byte
extrn	justify_mode_data:byte
extrn	turn_on_underline_seq:byte
extrn	turn_off_underline_seq:byte
extrn	check_blank:byte
extrn	A0_exp_mode:byte
extrn	pcb_intl_chr_set:byte
extrn	pcb_chr_tbl:byte
extrn	in_cmmd_set:word
extrn	line_init_str:byte
extrn	avail1:word
extrn	avail2:word
extrn	check_blank_cnt:byte
extrn	spc_chr_chk_tbl:dword
extrn	spc_chr_chk_mask:byte
extrn	pos_adj:byte
extrn	sec_pos_adj:byte
extrn   one_pass:byte

;--------------------- VARS -------------------------

;;code_head	db	CR,LF, ID_STRING
;;		db	' : TSM THAI PRINTER DRIVER '
;;		db	VERSION_STR, BLANK
;;		db	DATE_STR,CR,LF
;;		db	'BY CHUCHART CHAIBOONRUANG',CR,LF
;;		db	'SAHAVIRIYA OA GROUP',CR,LF

graphic_data_count	dw	?
main_char_ptr	dw      0
data_end_marker	dw	0
line_0_buff	db	LINE_BUFF_SZ dup(BLANK), BLANK
line_1_buff	db	LINE_BUFF_SZ dup(BLANK), BLANK
line_2_buff	db	LINE_BUFF_SZ dup(BLANK), BLANK

line_0_num	dw	0
line_1_num	dw	0
line_2_num	dw	0
no_char_on_line	dw	0
vowels_count	dw	0
last_print_char	db	NUL
no_consec_blank	db	0			;# of consecutive blanks seen.
mode_interval	dw	?

line_0_flag_array	db	LINE_BUFF_SZ dup (0),0
line_1_flag_array	db	LINE_BUFF_SZ dup (0),0
line_2_flag_array	db	LINE_BUFF_SZ dup (0),0

line_0_cc_buff_ptr	dw	?
line_1_cc_buff_ptr	dw	?
line_2_cc_buff_ptr	dw	?
end_cc_buff_ptr		dw	?
end_cc_cnt		db	?

ESC_detected		db	FALSE
in_graphic_mode		db	FALSE
graphic_state		dw	?

end_data_ptr		dw	0
partial_line_printed	db	FALSE
remaining_line_dot_space	dw	?

char_dot_table		db	60	;pica
			db	50	;elite
			db	35	;condensed
			db	30	;e & c
			db	120	;enlarged
			db	100	;l & e
			db	70	;l & c
			db	60	;l & c & e

			db	40	;15-pitch
			db	40	;15 & e
			db	40	;15 & c
			db	40	;15 & e & c
			db	80	;15 & l
			db	80	;15 & l & e
			db	80	;15 & l & c
			db	80	;15 7 l & e & c

IF ASCII_TBL_NUM

;----------------- ASCII CODE CLASSIFICATION -------------

group_table	label	byte
	db	CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR	;00
	db	CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR
	db	CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR
	db	CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR

	db	GND,GND,GND,GND,GND,GND,GND,GND		;20
	db	GND,GND,GND,GND,GND,GND,GND,GND
	db	GND,GND,GND,GND,GND,GND,GND,GND
	db	GND,GND,GND,GND,GND,GND,GND,GND

	db	GND,GND,GND,GND,GND,GND,GND,GND		;40
	db	GND,GND,GND,GND,GND,GND,GND,GND
	db	GND,GND,GND,GND,GND,GND,GND,GND
	db	GND,GND,GND,GND,GND,GND,GND,GND

	db	GND,GND,GND,GND,GND,GND,GND,GND		;60
	db	GND,GND,GND,GND,GND,GND,GND,GND
	db	GND,GND,GND,GND,GND,GND,GND,GND
	db	GND,GND,GND,GND,GND,GND,GND,CC_GR

	db	UP,UP,UP,UP,UP,UP,UP,UP			;80
	db	UP,UP,UP,UP,UP,UP,UP,UP
	db	UP,UP,UP,UP,UP,GRPH,GND,GRPH
	DB	GRPH1,GRPH1,GRPH2,GRPH2,GRPH,GRPH1,GRPH,GRPH2

	DB	48 DUP(GND)					;A0
	DB	GND ,UP  ,GND ,GND ,UP  ,UP  ,UP  ,UP  		;d0
	DB	UNDER,UNDER,UNDER,GND,GND,GND,GND ,GND
	DB	GND ,GND ,SPC ,SPC ,SPC ,GND ,GND , UP
	DB	UP  ,UP  ,UP  ,UP  ,UP  ,UP  ,GND ,GND
	DB	GND ,GND ,GND ,GND ,GND ,GND ,GND ,GND
	DB	GND ,GND ,GND ,GND,GND,GND,GND,GND

ELSE

;--------------- old SIC ASCII table classification -----------

group_table	label	byte
	db	CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR	;00
	db	CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR
	db	CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR
	db	CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR,CC_GR

	db	GND,GND,GND,GND,GND,GND,GND,GND		;20
	db	GND,GND,GND,GND,GND,GND,GND,GND
	db	GND,GND,GND,GND,GND,GND,GND,GND
	db	GND,GND,GND,GND,GND,GND,GND,GND

	db	GND,GND,GND,GND,GND,GND,GND,GND		;40
	db	GND,GND,GND,GND,GND,GND,GND,GND
	db	GND,GND,GND,GND,GND,GND,GND,GND
	db	GND,GND,GND,GND,GND,GND,GND,GND

	db	GND,GND,GND,GND,GND,GND,GND,GND		;60
	db	GND,GND,GND,GND,GND,GND,GND,GND
	db	GND,GND,GND,GND,GND,GND,GND,GND
	db	GND,GND,GND,GND,GND,GND,GND,CC_GR

	db	GRPH1,GRPH1,GRPH2,GRPH2,GRPH,GND,GRPH,GRPH	;80
	db	GRPH2,GRPH1,GRPH,GND,GND,GND,GND,GND
	db	GND,GND,UP,UP,UP,UP,UP,UP
	DB	UP,UP,UP,UP,UP,UP,UP,GND

	DB	48 DUP(GND)					;A0
	DB	GND ,UP  ,GND ,GND ,UP  ,UP  ,UP  ,UP  		;d0
	DB	UNDER,UNDER,UNDER,UP  ,UP  ,UP  ,UP  ,GND
	DB	GND ,GND ,SPC ,SPC ,SPC ,GND ,GND , UP
	DB	UP  ,UP  ,UP  ,UP  ,UP  ,UP  ,GND ,GND
	DB	GND ,GND ,GND ,GND ,GND ,GND ,GND ,GND
	DB	GND ,GND ,GND ,UP  ,UP  ,UP  ,UP  ,GND

ENDIF

;----- MAP VOWEL AND TONAL TO COMPOUND CHAR -----

VOWEL_TABLE	DB	V_UI,V_E,V_EE,V_EEU,V_EER,CLOSE
COMPOUND_VOWEL	DB	UI_COMPOUND	; 092H
		DB	E_COMPOUND	; 096H
		DB	EE_COMPOUND	; 09BH
		DB	EEU_COMPOUND	; 0DBH
		DB	EER_COMPOUND	; 0FBH
TONAL_TABLE	DB	T_EAK,T_TUO,T_TRE,T_CTVA,V_GARAN,CLOSE

;--- TABLE FOR CALL ROUTINE PROCESS LINE 1 2 3 ---

PROCESS_TABLE	DW	offset line0 ,offset line2 ,offset line1
		DW	offset line1_spc
PROCESS_TABLE1	DW	offset line1
PROCESS_TABLE2	DW	offset line1
PROCESS_TABLE3	DW	offset line1

;--------------- SAVE OLD CONTROL CODE ; CR LF FF ----------------

control_buff		db	LF

;------------------- TABLE FOR PROCESS CR LF FF -------------------

change_pos_char		db	CR,LF,FF,CLOSE
change_pos_table	dw	offset cr_proc,offset lf_proc,offset ff_proc

;------------------- TABLE FOR PROCESS GRAPHIC COMMANDS ------------
;
; Commands:
;	ESC '@'				init printer
;	ESC '*' m n1 n2 d1 ...		select bit image mode
;	ESC 'K' n1 n2 d1 ...		normal density graphics mode
;	ESC 'L' n1 n2 d1 ...		double density graphics mode
;	ESC 'Y' n1 n2 d1 ...		high speed double density graphic mode
;	ESC 'Z' n1 n2 d1 ...		quadruple density graphics.
;	ESC '?' s n			reassign graphics mode.
;	ESC '∑' n			select thai mode where
;	ESC 'R' n			select int char set
;	ESc '&' s n m d0 d1 d2 ...	define download chars
;	ESC ':' NUL n m			copy ROM CG
;	ESC '%' n			select download char set
;	ESC '6'	(n)			cancel upper ctrl codes
;					*** ignore third byte ***
;	ESC '7'				enable upper ctrl codes
;	ESC 't' n			select char table

IFDEF   TESTBP
;       ESC 7CH 60H N M CODE            EXTENDED CODE FOR BP-7800
;                        11                 BEGIN CODE
;                        12                  END CODE
ENDIF

graphic_cmmd_code_tbl	  db	'@*KLYZ?∑R&:%67t'
IFDEF   TESTBP
			  db    7Ch
IN_EXTEND		  db	FALSE
ENDIF
GRAPHIC_COMMAND_TABLE_SZ  =     offset $ - offset graphic_cmmd_code_tbl
graphic_command_length	  dw	0,?,?,?,?,?,2,0,1,?,3,1,1,0,1
IFDEF   TESTBP
			  dw    ?
ENDIF
GRAPHIC_STATE_TABLE_BIAS  =     offset $ - offset graphic_cmmd_code_tbl
graphic_state_table	  dw	state_ESC_@, state_0, state_1, state_1, state_1
			  dw	state_1, state_01, state_5,state_ESC_R
			  dw	state_9, state_01, state_01
			  dw	state_ESC_6, state_ESC_7,state_ESC_t
IFDEF   TESTBP
			  dw    state_extend
ENDIF
esc_seq_table1		db	'45EFGHMPSTWx-!krgw<\$q'
ESC_SEQ_TABLE1_COUNT	=	offset $ - offset esc_seq_table1
esc_seq_length_table	db	2,2,2,2,2,2,2,2,3,2,3,3,3,3,3,3,2,3,2,4,4,3

;==============================================================================
;
;	Thai display sequence check table
;
;==============================================================================
;						    1	  2	3     4
;                                                òñññññùñññññùñññññùñññññô
;                                                ï —   ï  Ë  ï  Ì  ï  Ï  ï
;                                                ï ‘ ÿ ï  È  ï     ï     ï
;                                                ï ’ Ÿ ï  Í  ï     ï     ï
;                                                ï ÷ ⁄ ï  Î  ï     ï     ï
;                                                ï ◊ Á ï     ï     ï     ï
;                                                ï     ï     ï     ï     ï
; òññññññññññññññññññññññùñññññùñññññùñññññùñññññóñññññóñññññóñññññóñññññû
; ï 1. °..Œ              ï  0  ï  0  ï  0  ï  0  ï  1  ï  1  ï  1  ï  1  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï 2. Æ Ø ∞             ï  0  ï  0  ï  0  ï  0  ï  1? ï  1  ï  1  ï  1  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï 3. ‡ · „ ‚ ‰ ”       ï  0  ï  0  ï  0  ï  0  ï  0  ï  0  ï  0  ï  0  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï 4. ENGLISH ƒ ∆       ï  0  ï  0  ï  0  ï  0  ï  0  ï  0  ï  0  ï  0  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï 5. ÿ                 ï  1  ï  0  ï  0  ï  0  ï  0  ï  1  ï  1  ï  1  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï 6. Ÿ                 ï  1  ï  0  ï  0  ï  0  ï  0  ï  1  ï  0  ï  0  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï 7. ⁄ Á               ï  1  ï  0  ï  0  ï  0  ï  0  ï  0  ï  0  ï  0  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï 8. ‘                 ï  1  ï  0  ï  0  ï  0  ï  0  ï  1  ï  0  ï  1  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï 9. — ’ ÷ ◊           ï  1  ï  0  ï  0  ï  0  ï  0  ï  1  ï  0  ï  0  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï10. Ë È Í Î           ï  0  ï  1  ï  0  ï  0  ï  0  ï  0  ï  0  ï  0  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï11. Ì                 ï  0  ï  0  ï  1  ï  0  ï  0  ï  0  ï  0  ï  0  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï12. Ï                 ï  0  ï  0  ï  0  ï  1  ï  0  ï  0  ï  0  ï  0  ï
; öññññññññññññññññññññññüñññññüñññññüñññññüñññññüñññññüñññññüñññññüñññññõ
;
;==============================================================================

SEQ_G01		=	00001111b
SEQ_G02		=	00001111b
SEQ_G03		=	00000000b
SEQ_G04		=	00000000b
SEQ_G05		=	10000111b
SEQ_G06		=	10000100b
SEQ_G07		=	10000000b
SEQ_G08		=	10000101b
SEQ_G09		=	10000100b
SEQ_G10		=	01000000b
SEQ_G11		=	00100000b
SEQ_G12		=	00010000b

IF ASCII_TBL_NUM

;============================================================================
;
;	NEW ASCII TABLE
;============================================================================
thai_disp_seq_table	label	byte

		db	SEQ_G04		;00 NUL
		db	SEQ_G04		;01 SOH
		db	SEQ_G04		;02 STX
		db	SEQ_G04		;03 EXT
		db	SEQ_G04		;04 EOT
		db	SEQ_G04		;05 ENQ
		db	SEQ_G04		;06 ACK
		db	SEQ_G04		;07 BEL
		db	SEQ_G04		;08 BS
		db	SEQ_G04		;09 HT
		db	SEQ_G04		;0A LF
		db	SEQ_G04		;0B VT
		db	SEQ_G04		;0C FF
		db	SEQ_G04		;0D CR
		db	SEQ_G04		;0E SO
		db	SEQ_G04		;0F SI
		db	SEQ_G04		;10 DLE
		db	SEQ_G04		;11 DC1
		db	SEQ_G04		;12 DC2
		db	SEQ_G04		;13 DC3
		db	SEQ_G04		;14 DC4
		db	SEQ_G04		;15 NAK
		db	SEQ_G04		;16 SYN
		db	SEQ_G04		;17 ETB
		db	SEQ_G04		;18 CAN
		db	SEQ_G04		;19 EM
		db	SEQ_G04		;1A SUB
		db	SEQ_G04		;1B ESC
		db	SEQ_G04		;1C FS
		db	SEQ_G04		;1D GS
		db	SEQ_G04		;1E RS
		db	SEQ_G04		;1F US
		db	SEQ_G04		;20 SP
		db	SEQ_G04		;21 !
		db	SEQ_G04		;22 "
		db	SEQ_G04		;23 #
		db	SEQ_G04		;24 $
		db	SEQ_G04		;25 %
		db	SEQ_G04		;26 &
		db	SEQ_G04		;27 '
		db	SEQ_G04		;28 (
		db	SEQ_G04		;29 )
		db	SEQ_G04		;2A *
		db	SEQ_G04		;2B +
		db	SEQ_G04		;2C ,
		db	SEQ_G04		;2D -
		db	SEQ_G04		;2E .
		db	SEQ_G04		;2F /
		db	SEQ_G04		;30 0
		db	SEQ_G04		;31 1
		db	SEQ_G04		;32 2
		db	SEQ_G04		;33 3
		db	SEQ_G04		;34 4
		db	SEQ_G04		;35 5
		db	SEQ_G04		;36 6
		db	SEQ_G04		;37 7
		db	SEQ_G04		;38 8
		db	SEQ_G04		;39 9
		db	SEQ_G04		;3A :
		db	SEQ_G04		;3B ;
		db	SEQ_G04		;3C <
		db	SEQ_G04		;3D =
		db	SEQ_G04		;3E >
		db	SEQ_G04		;3F ?
		db	SEQ_G04		;40 @
		db	SEQ_G04		;41 A
		db	SEQ_G04		;42 B
		db	SEQ_G04		;43 C
		db	SEQ_G04		;44 D
		db	SEQ_G04		;45 E
		db	SEQ_G04		;46 F
		db	SEQ_G04		;47 G
		db	SEQ_G04		;48 H
		db	SEQ_G04		;49 I
		db	SEQ_G04		;4A J
		db	SEQ_G04		;4B K
		db	SEQ_G04		;4C L
		db	SEQ_G04		;4D M
		db	SEQ_G04		;4E N
		db	SEQ_G04		;4F O
		db	SEQ_G04		;50 P
		db	SEQ_G04		;51 Q
		db	SEQ_G04		;52 R
		db	SEQ_G04		;53 S
		db	SEQ_G04		;54 T
		db	SEQ_G04		;55 U
		db	SEQ_G04		;56 V
		db	SEQ_G04		;57 W
		db	SEQ_G04		;58 X
		db	SEQ_G04		;59 Y
		db	SEQ_G04		;5A Z
		db	SEQ_G04		;5B [
		db	SEQ_G04		;5C \
		db	SEQ_G04		;5D ]
		db	SEQ_G04		;5E ^
		db	SEQ_G04		;5F _
		db	SEQ_G04		;60 `
		db	SEQ_G04		;61 a
		db	SEQ_G04		;62 b
		db	SEQ_G04		;63 c
		db	SEQ_G04		;64 d
		db	SEQ_G04		;65 e
		db	SEQ_G04		;66 f
		db	SEQ_G04		;67 g
		db	SEQ_G04		;68 h
		db	SEQ_G04		;69 i
		db	SEQ_G04		;6A j
		db	SEQ_G04		;6B k
		db	SEQ_G04		;6C l
		db	SEQ_G04		;6D m
		db	SEQ_G04		;6E n
		db	SEQ_G04		;6F o
		db	SEQ_G04		;70 p
		db	SEQ_G04		;71 q
		db	SEQ_G04		;72 r
		db	SEQ_G04		;73 s
		db	SEQ_G04		;74 t
		db	SEQ_G04		;75 u
		db	SEQ_G04		;76 v
		db	SEQ_G04		;77 w
		db	SEQ_G04		;78 x
		db	SEQ_G04		;79 y
		db	SEQ_G04		;7A z
		db	SEQ_G04		;7B {
		db	SEQ_G04		;7C |
		db	SEQ_G04		;7D }
		db	SEQ_G04		;7E ~
		db	SEQ_G04		;7F DEL
		db	SEQ_G04		;80 Ä
		db	SEQ_G04		;81 Å
		db	SEQ_G04		;82 Ç
		db	SEQ_G04		;83 É
		db	SEQ_G04		;84 Ñ
		db	SEQ_G04		;85 Ö
		db	SEQ_G04		;86 Ü
		db	SEQ_G04		;87 á
		db	SEQ_G04		;88 à
		db	SEQ_G04		;89 â
		db	SEQ_G04		;8A ä
		db	SEQ_G04		;8B ã
		db	SEQ_G04		;8C å
		db	SEQ_G04		;8D ç
		db	SEQ_G04		;8E é
		db	SEQ_G04		;8F è
		db	SEQ_G04		;90 ê
		db	SEQ_G04		;91 ë
		db	SEQ_G04		;92 í
		db	SEQ_G04		;93 ì
		db	SEQ_G04		;94 î
		db	SEQ_G04		;95 ï
		db	SEQ_G04		;96 ñ
		db	SEQ_G04		;97 ó
		db	SEQ_G04		;98 ò
		db	SEQ_G04		;99 ô
		db	SEQ_G04		;9A ö
		db	SEQ_G04		;9B õ
		db	SEQ_G04		;9C ú
		db	SEQ_G04		;9D ù
		db	SEQ_G04		;9E û
		db	SEQ_G04		;9F ü
		db	SEQ_G04		;A0 †
		db	SEQ_G01		;A1 °
		db	SEQ_G01		;A2 ¢
		db	SEQ_G01		;A3 £
		db	SEQ_G01		;A4 §
		db	SEQ_G01		;A5 •
		db	SEQ_G01		;A6 ¶
		db	SEQ_G01		;A7 ß
		db	SEQ_G01		;A8 ®
		db	SEQ_G01		;A9 ©
		db	SEQ_G01		;AA ™
		db	SEQ_G01		;AB ´
		db	SEQ_G01		;AC ¨
		db	SEQ_G01		;AD ≠
		db	SEQ_G02		;AE Æ
		db	SEQ_G02		;AF Ø
		db	SEQ_G02		;B0 ∞
		db	SEQ_G01		;B1 ±
		db	SEQ_G01		;B2 ≤
		db	SEQ_G01		;B3 ≥
		db	SEQ_G01		;B4 ¥
		db	SEQ_G01		;B5 µ
		db	SEQ_G01		;B6 ∂
		db	SEQ_G01		;B7 ∑
		db	SEQ_G01		;B8 ∏
		db	SEQ_G01		;B9 π
		db	SEQ_G01		;BA ∫
		db	SEQ_G01		;BB ª
		db	SEQ_G01		;BC º
		db	SEQ_G01		;BD Ω
		db	SEQ_G01		;BE æ
		db	SEQ_G01		;BF ø
		db	SEQ_G01		;C0 ¿
		db	SEQ_G01		;C1 ¡
		db	SEQ_G01		;C2 ¬
		db	SEQ_G01		;C3 √
		db	SEQ_G04		;C4 ƒ
		db	SEQ_G01		;C5 ≈
		db	SEQ_G04		;C6 ∆
		db	SEQ_G01		;C7 «
		db	SEQ_G01		;C8 »
		db	SEQ_G01		;C9 …
		db	SEQ_G01		;CA  
		db	SEQ_G01		;CB À
		db	SEQ_G01		;CC Ã
		db	SEQ_G01		;CD Õ
		db	SEQ_G01		;CE Œ
		db	SEQ_G03		;CF œ
		db	SEQ_G03		;D0 –
		db	SEQ_G09		;D1 —
		db	SEQ_G03		;D2 “
		db	SEQ_G03		;D3 ”
		db	SEQ_G08		;D4 ‘
		db	SEQ_G09		;D5 ’
		db	SEQ_G09		;D6 ÷
		db	SEQ_G09		;D7 ◊
		db	SEQ_G05		;D8 ÿ
		db	SEQ_G06		;D9 Ÿ
		db	SEQ_G07		;DA ⁄
		db	SEQ_G03		;DB €
		db	SEQ_G03		;DC ‹
		db	SEQ_G03		;DD ›
		db	SEQ_G03		;DE ﬁ
		db	SEQ_G03		;DF ﬂ
		db	SEQ_G03		;E0 ‡
		db	SEQ_G03		;E1 ·
		db	SEQ_G03		;E2 ‚
		db	SEQ_G03		;E3 „
		db	SEQ_G03		;E4 ‰
		db	SEQ_G03		;E5 Â
		db	SEQ_G03		;E6 Ê
		db	SEQ_G07		;E7 Á
		db	SEQ_G10		;E8 Ë
		db	SEQ_G10		;E9 È
		db	SEQ_G10		;EA Í
		db	SEQ_G10		;EB Î
		db	SEQ_G12		;EC Ï
		db	SEQ_G11		;ED Ì
		db	SEQ_G03		;EE Ó
		db	SEQ_G03		;EF Ô
		db	SEQ_G03		;F0 
		db	SEQ_G03		;F1 Ò
		db	SEQ_G03		;F2 Ú
		db	SEQ_G03		;F3 Û
		db	SEQ_G03		;F4 Ù
		db	SEQ_G03		;F5 ı
		db	SEQ_G03		;F6 ˆ
		db	SEQ_G03		;F7 ˜
		db	SEQ_G03		;F8 ¯
		db	SEQ_G03		;F9 ˘
		db	SEQ_G03		;FA ˙
		db	SEQ_G03		;FB ˚
		db	SEQ_G04		;FC ¸
		db	SEQ_G04		;FD ˝
		db	SEQ_G04		;FE ˛
		db	SEQ_G04		;FF ˇ

ELSE

;======================= old ASCII table ====================================

thai_disp_seq_table	label	byte

		db	SEQ_G04		;00 NUL
		db	SEQ_G04		;01 SOH
		db	SEQ_G04		;02 STX
		db	SEQ_G04		;03 EXT
		db	SEQ_G04		;04 EOT
		db	SEQ_G04		;05 ENQ
		db	SEQ_G04		;06 ACK
		db	SEQ_G04		;07 BEL
		db	SEQ_G04		;08 BS
		db	SEQ_G04		;09 HT
		db	SEQ_G04		;0A LF
		db	SEQ_G04		;0B VT
		db	SEQ_G04		;0C FF
		db	SEQ_G04		;0D CR
		db	SEQ_G04		;0E SO
		db	SEQ_G04		;0F SI
		db	SEQ_G04		;10 DLE
		db	SEQ_G04		;11 DC1
		db	SEQ_G04		;12 DC2
		db	SEQ_G04		;13 DC3
		db	SEQ_G04		;14 DC4
		db	SEQ_G04		;15 NAK
		db	SEQ_G04		;16 SYN
		db	SEQ_G04		;17 ETB
		db	SEQ_G04		;18 CAN
		db	SEQ_G04		;19 EM
		db	SEQ_G04		;1A SUB
		db	SEQ_G04		;1B ESC
		db	SEQ_G04		;1C FS
		db	SEQ_G04		;1D GS
		db	SEQ_G04		;1E RS
		db	SEQ_G04		;1F US
		db	SEQ_G04		;20 SP
		db	SEQ_G04		;21 !
		db	SEQ_G04		;22 "
		db	SEQ_G04		;23 #
		db	SEQ_G04		;24 $
		db	SEQ_G04		;25 %
		db	SEQ_G04		;26 &
		db	SEQ_G04		;27 '
		db	SEQ_G04		;28 (
		db	SEQ_G04		;29 )
		db	SEQ_G04		;2A *
		db	SEQ_G04		;2B +
		db	SEQ_G04		;2C ,
		db	SEQ_G04		;2D -
		db	SEQ_G04		;2E .
		db	SEQ_G04		;2F /
		db	SEQ_G04		;30 0
		db	SEQ_G04		;31 1
		db	SEQ_G04		;32 2
		db	SEQ_G04		;33 3
		db	SEQ_G04		;34 4
		db	SEQ_G04		;35 5
		db	SEQ_G04		;36 6
		db	SEQ_G04		;37 7
		db	SEQ_G04		;38 8
		db	SEQ_G04		;39 9
		db	SEQ_G04		;3A :
		db	SEQ_G04		;3B ;
		db	SEQ_G04		;3C <
		db	SEQ_G04		;3D =
		db	SEQ_G04		;3E >
		db	SEQ_G04		;3F ?
		db	SEQ_G04		;40 @
		db	SEQ_G04		;41 A
		db	SEQ_G04		;42 B
		db	SEQ_G04		;43 C
		db	SEQ_G04		;44 D
		db	SEQ_G04		;45 E
		db	SEQ_G04		;46 F
		db	SEQ_G04		;47 G
		db	SEQ_G04		;48 H
		db	SEQ_G04		;49 I
		db	SEQ_G04		;4A J
		db	SEQ_G04		;4B K
		db	SEQ_G04		;4C L
		db	SEQ_G04		;4D M
		db	SEQ_G04		;4E N
		db	SEQ_G04		;4F O
		db	SEQ_G04		;50 P
		db	SEQ_G04		;51 Q
		db	SEQ_G04		;52 R
		db	SEQ_G04		;53 S
		db	SEQ_G04		;54 T
		db	SEQ_G04		;55 U
		db	SEQ_G04		;56 V
		db	SEQ_G04		;57 W
		db	SEQ_G04		;58 X
		db	SEQ_G04		;59 Y
		db	SEQ_G04		;5A Z
		db	SEQ_G04		;5B [
		db	SEQ_G04		;5C \
		db	SEQ_G04		;5D ]
		db	SEQ_G04		;5E ^
		db	SEQ_G04		;5F _
		db	SEQ_G04		;60 `
		db	SEQ_G04		;61 a
		db	SEQ_G04		;62 b
		db	SEQ_G04		;63 c
		db	SEQ_G04		;64 d
		db	SEQ_G04		;65 e
		db	SEQ_G04		;66 f
		db	SEQ_G04		;67 g
		db	SEQ_G04		;68 h
		db	SEQ_G04		;69 i
		db	SEQ_G04		;6A j
		db	SEQ_G04		;6B k
		db	SEQ_G04		;6C l
		db	SEQ_G04		;6D m
		db	SEQ_G04		;6E n
		db	SEQ_G04		;6F o
		db	SEQ_G04		;70 p
		db	SEQ_G04		;71 q
		db	SEQ_G04		;72 r
		db	SEQ_G04		;73 s
		db	SEQ_G04		;74 t
		db	SEQ_G04		;75 u
		db	SEQ_G04		;76 v
		db	SEQ_G04		;77 w
		db	SEQ_G04		;78 x
		db	SEQ_G04		;79 y
		db	SEQ_G04		;7A z
		db	SEQ_G04		;7B {
		db	SEQ_G04		;7C |
		db	SEQ_G04		;7D }
		db	SEQ_G04		;7E ~
		db	SEQ_G04		;7F DEL
		db	SEQ_G04		;80 ò
		db	SEQ_G04		;81 ô
		db	SEQ_G04		;82 ö
		db	SEQ_G04		;83 õ
		db	SEQ_G04		;84 ï
		db	SEQ_G04		;85 ñ
		db	SEQ_G04		;86 ú
		db	SEQ_G04		;87 û
		db	SEQ_G04		;88 ü
		db	SEQ_G04		;89 ù
		db	SEQ_G04		;8A ó
		db	SEQ_G04		;8B
		db	SEQ_G04		;8C ¸
		db	SEQ_G04		;8D ˝
		db	SEQ_G04		;8E ˛
		db	SEQ_G04		;8F ˇ
		db	SEQ_G03		;90 ‚
		db	SEQ_G03		;91 „
		db	SEQ_G04		;92 Ä
		db	SEQ_G04		;93 Å
		db	SEQ_G04		;94 Ç
		db	SEQ_G04		;95 É
		db	SEQ_G04		;96 ê
		db	SEQ_G04		;97 ë
		db	SEQ_G04		;98 í
		db	SEQ_G04		;99 ì
		db	SEQ_G04		;9A î
		db	SEQ_G04		;9B Ñ
		db	SEQ_G04		;9C Ö
		db	SEQ_G04		;9D Ü
		db	SEQ_G04		;9E á
		db	SEQ_G03		;9F ﬁ
		db	SEQ_G04		;A0 †
		db	SEQ_G01		;A1 °
		db	SEQ_G01		;A2 ¢
		db	SEQ_G01		;A3 £
		db	SEQ_G01		;A4 §
		db	SEQ_G01		;A5 •
		db	SEQ_G01		;A6 ¶
		db	SEQ_G01		;A7 ß
		db	SEQ_G01		;A8 ®
		db	SEQ_G01		;A9 ©
		db	SEQ_G01		;AA ™
		db	SEQ_G01		;AB ´
		db	SEQ_G01		;AC ¨
		db	SEQ_G01		;AD ≠
		db	SEQ_G02		;AE Æ
		db	SEQ_G02		;AF Ø
		db	SEQ_G02		;B0 ∞
		db	SEQ_G01		;B1 ±
		db	SEQ_G01		;B2 ≤
		db	SEQ_G01		;B3 ≥
		db	SEQ_G01		;B4 ¥
		db	SEQ_G01		;B5 µ
		db	SEQ_G01		;B6 ∂
		db	SEQ_G01		;B7 ∑
		db	SEQ_G01		;B8 ∏
		db	SEQ_G01		;B9 π
		db	SEQ_G01		;BA ∫
		db	SEQ_G01		;BB ª
		db	SEQ_G01		;BC º
		db	SEQ_G01		;BD Ω
		db	SEQ_G01		;BE æ
		db	SEQ_G01		;BF ø
		db	SEQ_G01		;C0 ¿
		db	SEQ_G01		;C1 ¡
		db	SEQ_G01		;C2 ¬
		db	SEQ_G01		;C3 √
		db	SEQ_G04		;C4 ƒ
		db	SEQ_G01		;C5 ≈
		db	SEQ_G04		;C6 ∆
		db	SEQ_G01		;C7 «
		db	SEQ_G01		;C8 »
		db	SEQ_G01		;C9 …
		db	SEQ_G01		;CA  
		db	SEQ_G01		;CB À
		db	SEQ_G01		;CC Ã
		db	SEQ_G01		;CD Õ
		db	SEQ_G01		;CE Œ
		db	SEQ_G03		;CF œ
		db	SEQ_G03		;D0 –
		db	SEQ_G09		;D1 —
		db	SEQ_G03		;D2 “
		db	SEQ_G03		;D3 ”
		db	SEQ_G08		;D4 ‘
		db	SEQ_G09		;D5 ’
		db	SEQ_G09		;D6 ÷
		db	SEQ_G09		;D7 ◊
		db	SEQ_G05		;D8 ÿ
		db	SEQ_G06		;D9 Ÿ
		db	SEQ_G07		;DA ⁄
		db	SEQ_G04		;DB à
		db	SEQ_G04		;DC â
		db	SEQ_G04		;DD ä
		db	SEQ_G04		;DE ã
		db	SEQ_G03		;DF ﬂ
		db	SEQ_G03		;E0 ‡
		db	SEQ_G03		;E1 ·
		db	SEQ_G03		;E2 ‚
		db	SEQ_G03		;E3 „
		db	SEQ_G03		;E4 ‰
		db	SEQ_G03		;E5 Â
		db	SEQ_G03		;E6 Ê
		db	SEQ_G07		;E7 Á
		db	SEQ_G10		;E8 Ë
		db	SEQ_G10		;E9 È
		db	SEQ_G10		;EA Í
		db	SEQ_G10		;EB Î
		db	SEQ_G12		;EC Ï
		db	SEQ_G11		;ED Ì
		db	SEQ_G03		;EE Ó
		db	SEQ_G03		;EF Ô
		db	SEQ_G03		;F0 
		db	SEQ_G03		;F1 Ò
		db	SEQ_G03		;F2 Ú
		db	SEQ_G03		;F3 Û
		db	SEQ_G03		;F4 Ù
		db	SEQ_G03		;F5 ı
		db	SEQ_G03		;F6 ˆ
		db	SEQ_G03		;F7 ˜
		db	SEQ_G03		;F8 ¯
		db	SEQ_G03		;F9 ˘
		db	SEQ_G03		;FA ˙
		db	SEQ_G04		;FB å
		db	SEQ_G04		;FC ç
		db	SEQ_G04		;FD é
		db	SEQ_G04		;FE è
		db	SEQ_G04		;FF

ENDIF

;******************************** code section *****************************

;------------ PUBLIC  & EXTERNAL ROUTINES -----------------

extrn	justify_texts:near
extrn	codetrans:near
extrn	printer:near
extrn	initialize:near
extrn	adjust_line_0_for_italic:near
extrn	fix_line_1_UL:near
extrn	control_code_process:near
extrn	send_ctrl_seq_to_printer:near
extrn	adjust_line_2_for_italic:near
extrn	cc_process_init:near
extrn	group_determine:near
extrn	adjust_print_direction:near
extrn	insert_mode_array:near
extrn	make_final_print_mode_prep:near
extrn	init_printer_prep:near
extrn	scanner:near
extrn	compute_int_line_spacings:near

public	write_buff
public	init_char_buffer
public	get_char_dot_table_index
public	line1
public	line1_grph
public	line1_grph1
public	line1_grph2

;**************************** BUFFER PROCESS MODULE ***********************
;
;**************************************************************************

;===========================================================================
;
;	Make_spc_char_check
;
;	Purpose: Check if a character is one of the special character which
;		is supposed to trigger columnal adjustment.
;	Input:	AL <-- char
;	Return:	ZR <-- No
;		NZ <-- yes
;===========================================================================
make_spc_char_check	proc	near
	push	ax
	push	bx
	push	ds
	lds	bx, [spc_chr_chk_tbl]
	xlat
	pop	ds
	and	al, [spc_chr_chk_mask]
ms_ret:
	pop	bx
	pop	ax
	ret
make_spc_char_check	endp

;===========================================================================
;
;	Check_char_seq
;
;	Purpose: See if current character can be combined with previous char.
;
;	Input:	AL <-- current character
;		[last_print_char] <-- previous character
;		DI <-- line buffer index
;		BX <-- current character's group #.
;	Return:	ZR <-- not possible to combine
;		NZ <-- possible to combine
;===========================================================================
check_char_seq	proc	near
	push	ax
	push	bx
	push	cx
	cmp	bx, UNDER
	ja	cc_1
	cmp	line_1_buff[di], BLANK
	je	cc_ret
cc_1:
	lea	bx, thai_disp_seq_table
	xlat
	mov	ah, al
	mov	al, [last_print_char]
	xlat
	mov	cl, 4
	shr	ah, cl
	and	ah, al
cc_ret:
	pop	cx
	pop	bx
	pop	ax
	ret
check_char_seq	endp

;------------- get_char_dot_table_index -------------
; INPUT:	AL <-- EFFECTIVE MODE (concerning 15-pitch & l & e & c)
; OUTPUT:	BX <-- INDEX TO GET DATA IN CHAR_DOT_TABLE

get_char_dot_table_index	proc	near
	xor	bx, bx
	test	al, P15_BIT			;Pitch 15
	jz	gc_try_elite
	mov	bl, 8
gc_try_elite:
	test	al, E_BIT			;Elite
	jz	gc_try_condensed
	or	bl, 01
gc_try_condensed:
	test	al, C_BIT			;Condensed
	jz	gc_try_enlarged
	or	bl, 02h
gc_try_enlarged:
	test	al, DW_BIT			;Enlarged (double-width)
	jz	gc_return
	or	bl, 04h
gc_return:
	ret
get_char_dot_table_index	endp

;-------------- update_line_dot_space ---------------
;
; PURPOSE: a char is about to be added to line 1, update mode
;	array's entry for this char, then check if enough space
;	are available on line for the char if not then initiate
;	current line print out then prepare to process rest of data
;	for this line as another line.

update_line_dot_space	proc	near
	push	ax
	push	bx

	inc	di
	call	insert_mode_array		;record effective print mode
	dec	di				;for char.

	call	get_char_dot_table_index	;get char's width
	mov	al, char_dot_table[bx]

	xor	ah, ah				;check space.
	sub	[remaining_line_dot_space], ax
	cmp	[remaining_line_dot_space], 0
	jl	ul_line_too_long
	clc
	pop	bx
	pop	ax
	ret

ul_line_too_long:
	stc
	pop	bx
	pop	ax
	ret
update_line_dot_space	endp

;----------------- partial_line_print_init ---------
;
; Purpose: Current input line is too long, init to print out
;	as much data as will fit on 1 line. Set ptr so that
;	remaining data will be processed as the next line.)

partial_line_print_init	proc	near
	push	ax
	push	di
	mov	[partial_line_printed], TRUE
	mov	ax, [main_char_ptr]
	mov	[end_data_ptr], ax
	inc	di
	mov	[curr_print_col], di
	mov	ax, si
	dec	ax
	sub	ax, offset main_buffer
	mov	[main_char_ptr], ax
	call	make_final_print_mode_prep
	pop	di
	pop	ax
	ret
partial_line_print_init	endp

;===========================================================================
;
;	Make_columnal_adjustment
;
;	Purpose: A special condition which triggers columnal adjustment has
;		been detected. Insert a # of blanks in main buffer so that
;		texts are aligned when printed.
;		The blanks are inserted after the current character in main
;		buffer that is being processed
;		Additionally, ESC A0 is inserted before current character
;		to prevent duplicate adjustments when processing restart becomes
;		necessary.
;		After the insertion is completed, ptrs are updated so that
;		that the adjustment is transparent to concerned processes
;		and so that data processing can resume at the same point.
;	Input:	AL <-- current char
;		[VOWELS_COUNT] <-- the # of spaces to be inserted.
;		DS:SI <-- Ptr to byte in main buffer after the current character
;		[MAIN_CHAR_PTR] <-- total number of chars in main buffer.
;	Return:	SI <-- updated to reflect changes
;		AL <-- new current char
;===========================================================================
make_columnal_adjustment	proc	near
	push	bx
	push	cx
	push	di

	mov	cx, [vowels_count]
	jcxz	mc_ret

	;	check main buffer spaces.

	mov	bx, [main_char_ptr]
	add	bx, cx			;# blanks to be inserted.
	add	bx, 2			; + 2 bytes for ESC A0
	cmp	bx, MAIN_BUFFER_LEN
	ja	mc_ret

	dec	si			;backtrack to current char
	push	si			;save ptr

	;	shift tail portion of main buffer back.
	;
	push	cx			;save insertion count
	mov	ax, cx
	add	ax, 2			;# bytes to be inserted.
	mov	di, [data_end_marker]
	mov	cx, di
	sub	cx, si			;# bytes to shift.
	dec	di
	mov	si, di
	add	di, ax
	push	ds
	pop	es
	std
	rep	movsb
	cld
	pop	cx
	pop	si

	;	update main buffer counters
	;
	add	[main_char_ptr], ax
	add	[data_end_marker], ax

	;	Insert ESC A0.
	;
	mov	byte ptr [si], _ESC
	mov	byte ptr [si + 1], EXPANSION_CHAR
	mov	[vowels_count], 0

	;	insert spaces.
	;
	add	si, 2
	mov	di, si
	mov	al, ' '
	rep	stosb
	inc	si			;update main buffer ptr so that expansion
					;is transparent.
	call	group_determine
	mov	[last_print_char_group], bx
mc_ret:
	pop	di
	pop	cx
	pop	bx
	ret
make_columnal_adjustment	endp

;===========================================================================
;
;	Line1
;
;	Purpose: routine for processing line 0
;	Input:	AL <-- char
;		DI <-- index to line buffers
;		SI <-- ptr to next character
;===========================================================================
line0	proc	near
	push	ax
	push	bx
	push	cx
	push	di
	inc	[line_0_num]		;count number of character in a line
	mov	line_0_buff[di], al	;put the character into buffer
	cmp	line_1_buff[di], BLANK
	je	exit_line0
	inc	[vowels_count]		;count # lower or upper vowels seen.
	mov	bx, di			;save line index
	mov	ah, [si]		;check if next character
		  			;is the compound

;SCAN FOR LEVEL0 CHARACTER THAT MAY HAVE THE SUCCEEDING

	lea	di, vowel_table
	mov	cx, offset compound_vowel - offset vowel_table
	repnz	scasb
	jcxz	exit_line0

	sub	di, offset vowel_table	;current character may have
	dec	di			;succeeding character
	mov	al, compound_vowel[di]
	xchg	al, ah

;CHECK THE SUCCEEDING CHARACTER

	lea	di, tonal_table
	mov	cx, offset process_table - offset tonal_table
	repnz	scasb
	jcxz	exit_line0
	cmp	al, V_GARAN
	jne	l0_compound
	cmp	ah, E_COMPOUND
	jne	exit_line0

l0_compound:				;get compound character
	sub	al, T_EAK		;calculate compound character
	add	al, ah
	mov	LINE_0_BUFF[bx],al
	inc	si
	inc	[vowels_count]

exit_line0:
	pop	di
	pop	cx
	pop	bx
	pop	ax
	ret
line0	endp

;===========================================================================
;
;	Line1
;
;	Purpose: routine for processing line 1
;	Input:	AL <-- char
;		DI <-- index to line buffers
;===========================================================================
line1	proc	near
	mov	line_1_buff[di], al	;put the character into buffer
	ret
line1	endp

;===========================================================================
;
;	Line2
;
;	Purpose: routine for processing line 2
;	Input:	AL <-- char
;		DI <-- index to line buffers
;===========================================================================
line2	proc	near
	inc	[line_2_num]		;count number of character in line2
	mov	line_2_buff[di], al	;put the character into buffer
	cmp	line_1_buff[di], BLANK
	je	l2_ret
	inc	[vowels_count]		;count # lower or upper vowels seen.
l2_ret:
	ret
line2	endp

;===========================================================================
;
;	Line1_spc
;
;	Purpose: routine for processing special vowels (mai-o, mai-muan
;		and mai-malai.
;	Input:	AL <-- char
;		DI <-- index to line buffers
;===========================================================================
line1_spc	proc	near
	test	cs:code_option,PO_NO_SPC_EXTENDED
	jnz	line1
	push	ax
	inc	[line_0_num]		;count number of character in line0
	add	al, SPC_BIAS		;convert code
	mov	line_0_buff[di], al	;put upper part of char into line0
	mov	line_1_buff[di],LOW_PART;put lower part of char into line1
	pop	ax
	ret
line1_spc	endp

;===========================================================================
;
;	Line1_grph
;
;	Purpose: Routine for processing graphic chars
;		to be active in table printing mode 1 or 2.
;		graphic chars are extended downward only.
;	Input:	AL <-- char
;		DI <-- index to line buffers
;===========================================================================
line1_grph	proc	near
	inc	[line_2_num]		   ;count number of character in line2
	mov	line_1_buff[di], al	   ;put the character into buffer
	mov	line_2_buff[di], GRPH_TAIL ;EXTEND GRAPHIC CHAR DOWNWARD
	ret
line1_grph	endp

;===========================================================================
;
;	Line1_grph1
;
;	Purpose: Routine for processing graphic chars
;		To be active in table printing mode 2.
;		Graphic chars in this group are extended upward and downward.
;	Input:	AL <-- char
;		DI <-- index to line buffers
;===========================================================================
line1_grph1	proc	near
	inc	[line_0_num]		  ;count number of character in line0
	inc	[line_2_num]		  ;count number of character in line2
	mov	line_1_buff[di], al	  ;put the character into buffer
	mov	line_2_buff[di],GRPH_TAIL ;EXTEND GRAPHIC CHAR DOWNWARD
	mov	line_0_buff[di],GRPH_TAIL ;EXTEND GRAPHIC CHAR UPWARD
	ret
line1_grph1	endp

;===========================================================================
;
;	Line1_grph2
;
;	Purpose: Routine for processing graphic chars
;		To be active in table printing mode2.
;		Graphic chars in this group are extended upward.
;	Input:	AL <-- char
;		DI <-- index to line buffers
;===========================================================================
line1_grph2	proc	near
	inc	[line_0_num]		  ;count number of character in line0
	mov	line_1_buff[di],al	  ;put the character into buffer
	mov	line_0_buff[di],GRPH_TAIL ;EXTEND GRAPHIC CHAR UPWARD
	ret
line1_grph2	endp

;===========================================================================
;
;	Csfy
;
;	Purpose: classify character and put into buffer.
;
;	Input:	AL <-- char
;	Output:	CY <-- eol condition detected.
;===========================================================================
csfy	proc	near
	push	ax
	push	bx
	call	group_determine		;determine if it is control code
	cmp	bx, CC_GR		;or normal character
	jne	c_0
	call	control_code_process	;process escape sequence
	jmp	c_ret

c_0:
	mov	[last_print_char_group], bx
	cmp	di, 0ffffh
	jne	c_char
	call	adjust_line_0_for_italic
	call	fix_line_1_UL

c_char:
	test	[pos_adj], ON
	jnz	c_0_1
	jmp	c_4
c_0_1:	test	[sec_pos_adj], ON
	jz	c_1
	cmp	[spc_chr_chk_mask], 0
	je	c_1
	call	make_spc_char_check		;if char is special char then
	jz	c_1				;make columnal adjustment.
	call	make_columnal_adjustment
	jmp	c_4

c_1:
	;	Make columnal adjustment if current char is a blank
	;	and we are in check blank mode and the # of consecutive blanks
	;	seen (incl this one) is equal to the # specified for
	;	the check blank mode.
	;
	cmp	al, BLANK
	jne	c_2
	test	[sec_pos_adj], ON
	jz	c_4
	cmp	[check_blank], OFF
	je	c_4
	cmp	[check_blank_cnt], 0
	je	c_4
	inc	[no_consec_blank]
	mov	ah, [no_consec_blank]
	cmp	ah, [check_blank_cnt]
	jb	c_4
	call	make_columnal_adjustment
	mov	[no_consec_blank], 0
	jmp	c_4

c_2:
	mov	[no_consec_blank], 0

	;	if char is expansion code then expand the char into
	;	spaces in main buffer then continue processing.
	;
	cmp	al, EXPANSION_CHAR
	jne	c_4
	cmp	[A0_exp_mode], _A0_EXP_MODE_0
	je	c_4
	cmp	[A0_exp_mode], _A0_EXP_MODE_2
	jne	c_3
	inc	[vowels_count]
c_3:
	cmp	[vowels_count], 1
	jb	c_ok_ret
	mov	byte ptr [si - 1], BLANK	;replace A0 with blank
	ja	c_3_1
	mov	al, BLANK
	mov	[vowels_count], 0
	jmp	c_4
c_3_1:
	dec	[vowels_count]
	call	make_columnal_adjustment
c_4:
	call	check_char_seq			;can this char be combined with
	jnz	c_6				;with previous one?
	call	update_line_dot_space		;No.
	jnc	c_5
	call	partial_line_print_init
	stc
	jmp	c_ret

c_5:
	inc	di
	inc	[line_1_num]
c_6:
	mov	bx, [last_print_char_group]
	add	bx, offset PROCESS_TABLE
	call	[bx]		;process for each class of character
	mov	[last_print_char], al
c_ok_ret:
	clc
c_ret:
	pop	bx
	pop	ax
	ret
csfy	endp

;===========================================================================
;
;	init_char_buffer2
;===========================================================================
init_char_buffer2	proc	near
	mov	[line_2_num],0
	mov	[line_1_num],0
	mov	[line_0_num],0
	mov	[last_print_char], NUL
	mov	[no_consec_blank], 0
	ret
init_char_buffer2	endp

;--------------- init_char_buffer ----------------

init_char_buffer	proc	near
	push	ax
	push	cx
	push	di
	push	es

	push	ds			;clear line buffers
	pop	es
	cld
	mov	cx,[curr_print_col]
	inc	cx
	push	cx
	mov	al, BLANK

	lea	di, line_0_buff
	rep	stosb

	pop	cx
	push	cx
	lea	di, line_1_buff
	rep	stosb

	pop	cx
	lea	di, line_2_buff
	rep	stosb
	call	init_char_buffer2

	pop	es
	pop	di
	pop	cx
	pop	ax
	ret
init_char_buffer	endp

;--------------- init_for_restart ----------------

init_for_restart	proc	near
	mov	ax, [start_print_style]
	mov	[effective_print_style], ax
	mov	al, [start_nlq]
	mov	[effective_nlq], al
	mov	al, [start_sup_sub]
	mov	[effective_sup_sub], al
	mov	al, [start_color]
	mov	[effective_color], al
	mov	al, [start_font]
	mov	[effective_font], al
	mov	al, [start_chr_style]
	mov	[effective_chr_style], al
	call	init_char_buffer2
	ret
init_for_restart	endp

;---------- LOOP FOR csfy MAIN BUFFER ------------
;
;	OUTPUT: CY <-- CR, LF OR FF WHICH TRIGGERED MAIN BUFFER
;			PROCESSING IS REALLY DATA FOR AN ESC
;			SEQUENCE.

buffer_process	proc	near
	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	push	si

	call	cc_process_init

	lea	si, main_buffer
	mov	ax, si
	add	ax, [main_char_ptr]
	mov	[data_end_marker], ax
	lodsb

;BEGIN PROCESSING AT THE FIRST LEVEL1 CHARACTER

	mov	di,0FFFFH
loop_csfy:
	call	csfy
	jc	exit_loop	;CR,LF or FF found.

	cmp	di,LINE_BUFF_SZ - 2	;EXIT IF LINE BUFFER IS FULL
	jge	exit_loop

	cmp	si, [data_end_marker]		;if csfy processed data pass
	jl	bp_check_col			;last char then the last char
	call	init_for_restart		;which is either CR,LF or FF
	stc					;is data for ESC seq.
	jmp	short exit_loop2		;restart process to wait for
						;next byte to come in.

bp_check_col:					;adjust line 2 for italic
	cmp	di, 0				;printing if needed (can not
	jne	bp_process_next_byte		;do at begin of line, can't
	mov	[curr_print_col], 1		;go left of margin.)
	call	adjust_line_2_for_italic

bp_process_next_byte:
	lodsb
	jmp	loop_csfy

exit_loop:
	inc	di
	mov	LINE_0_BUFF[di],CLOSE
	mov	LINE_1_BUFF[di],CLOSE
	mov	LINE_2_BUFF[di],CLOSE
	mov	line_mode_array[di],CLOSE
	clc

exit_loop2:
	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
buffer_process	endp

;----------- check_page_space -------------------
;
; Purpose: Check amount of space remaining on current
;		page, if not enough left to print line
;		(all 3-level on same page then form feed
;		first if cut-sheet feeder was selected or if
;		perforation skip was selected.
;
; Update: Wipin Oung    for one pass checking

check_page_space	proc	near
		cmp	[cut_sheet_selected], YES
		je	cp_check_space
		cmp	[bottom_margin_space], 0
		je	cp_return

cp_check_space:
		mov	ax, [remaining_page_space]
		cmp	ax, 0
		jle	cp_form_feed

IFDEF	ONE_PASS_PRINT
		mov	bx, 28			; for one pass, this value
		cmp	[one_pass],ON		; is measured from the 1-pass
		je	all_in_one		; printing (3 levels is around
						; 4 millimeters)
ENDIF
		mov	bl, [intra_line_spacing]
		xor	bh, bh
		shl	bx, 1			;make sure there is enough
		add	bx, 23			;space left to print
all_in_one:
		mov	cl, [total_line_spacing]	;lower vowels.
		xor	ch, ch
		cmp	bx, cx
		jle	cp_check_space2
		mov	bx, cx
cp_check_space2:
		shl	bx, 1
		sub	ax, bx
		cmp	ax, 0
		jg	cp_return

cp_form_feed:
		mov	al, FF
		call	printer
		mov	ax, [total_page_space]
		mov	[remaining_page_space], ax

cp_return:	ret
check_page_space	endp

;----------- mark_1_line_trailing_spaces ---------
;
; INPUT: SI <-- PTR TO LINE'S BEGINNING.
;	 [LINE_1_NUM] <-- LENGTH OF LINE.

mark_1_line_trailing_spaces	proc	near
	mov	cx, [line_1_num]
	add	si, cx

ml_mark_loop:
	dec	si
	cmp	byte ptr [si], BLANK
	jne	ml_return
	mov	byte ptr [si], TRAILING_SPACE
	loop	ml_mark_loop

ml_return:
	ret
mark_1_line_trailing_spaces	endp

;---------- mark_trailing_spaces -----------------
;
; Mark line 0 & 2 trailing spaces so they can be
;	skipped when printing.
;	(this will save print time (?) and partly solve the
;	problem deriving from italic printint, i.e., shifting
;	leads to printing past right margin.

mark_trailing_spaces	proc	near
	cmp	[line_1_num], 0
	jle	mt_return
	cmp	[justify_mode_data], RIGHT_JUSTIFICATION
	je	mt_return
	cmp	[justify_mode_data], CENTER_JUSTIFICATION
	je	mt_return

	mov	si, offset line_0_buff
	call	mark_1_line_trailing_spaces
	mov	si, offset line_2_buff
	call	mark_1_line_trailing_spaces

mt_return:
	ret
mark_trailing_spaces	endp

;===========================================================================
;
;	Send_line_init_str
;
;	Purpose: Send initialize string to enable thai character set
;		at the beginning of each print line
;		This is to make sure that thai character is always printed
;		correctly.
;	Input: [line_1_num] <-- # printable characters on line.
;===========================================================================
send_line_init_str	proc	near
	cmp	[line_1_num], 0
	jle	sl_ret
	push	bx
	lea	bx, line_init_str
	call	send_ctrl_seq_to_printer
	pop	bx
sl_ret:
	ret
send_line_init_str	endp

;===========================================================================
;
;	Print_esc
;
;	Purpose: Print out ctrl codes
;	Input:	DS:CX <-- ptr to start of ctrl code string
;		DS:DI <-- ptr to byte containing string length
;	Return:	DS:CX <-- ptr to byte after ctrl string
;===========================================================================
print_esc	proc	near
	push	ax
	push	si
	mov	si, cx		;get number of escape sequence
	mov	cl, [di]
	xor	ch, ch
	cld
loop_esc:
	lodsb
	call	printer
	loop	loop_esc
	mov	cx, si
	pop	si
	pop	ax
	ret
print_esc	endp

;===========================================================================
;
;	Print_data_string
;
;	Purpose: Print out a string
;	Input:	DS:SI <-- ptr to start of string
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

;------------------- FEED -------------------

feed_with_ret	proc	near
	push	ax			;print ESC-J <al>, <CR>
	cmp	[line_1_num], 0		;if data printed is ctrl codes only
	jg	fw_feed			;then paper feed must not be done
	cmp	[control_buff], CR	;if ctrl codes data end with CR
	je	fw_ret

fw_feed:
IFDEF	ONE_PASS_PRINT
        cmp	[one_pass],ON
        jne	fw_feed_1
	cmp	[control_buff], CR	;if ctrl codes data end with CR
	je	fw_ret
fw_feed_1:
ENDIF
	call	feed
	or	al, al
	jnz	fw_ret
fw_cr:
	mov	al, CR
	call	printer
fw_ret:
	pop	ax
	ret
feed_with_ret	endp

;===========================================================================
;
;	Feed_or_ret
;
;	Purpose: Perform a paper feed.
;		If the feed amount is 0 then output CR to printer so
;		that any data previously sent is printed.
;	Input:	AL <-- feed amount.
;===========================================================================
feed_or_ret	proc	near
  	or	al,al
	jz	fo_cr
	call	feed
	ret
fo_cr:
	push	ax
	mov	al, CR
	call	printer
	pop	ax
	ret
feed_or_ret	endp

;===========================================================================
;
;	Print_DH_vowels
;
;	Purpose: Print out upper vowels in double-height intervals
;	Input:	DS:BX <-- ptr to line's buffer
;		DS:DI <-- ptr to line's flag array
;		DS:CX <-- ptr to line's control code buffer
;===========================================================================
print_DH_vowels	proc	near
	push	ax
	push	cx
	push	di
	push	si
	xor	si,si		;SI POINT TO PRINT BUFFER , [BX]
p_DH_char:
	mov	al, [bx][si]	;test for last character
	cmp	al, CLOSE
	je	p_DH_look_next_esc
	cmp	byte ptr [di],0	;if escape seq , send it
	je	p_DH_buff
	call	print_esc
p_DH_buff:
	cmp	al, TRAILING_SPACE
	je	p_DH_skip
	test	line_mode_array[si], DH_BIT
	jnz	p_DH_1
	mov	al, BLANK
p_DH_1:
	call	codetrans	;convert code
	call	printer		;print 1 character
p_DH_skip:
	inc	si
	inc	di
	jmp	p_DH_char	;loop until CLOSE marker is found
p_DH_look_next_esc:
	cmp	byte ptr [di],0	;look for escape sequence
	je	p_DH_ret 	;after last character
	call	print_esc
p_DH_ret:
	pop	si
	pop	di
	pop	cx
	pop	ax
	ret
print_DH_vowels	endp

;===========================================================================
;
;	Print_non_DH_vowels
;
;	Purpose: Print out upper vowels in non double-height intervals
;	Input:	DS:BX <-- ptr to line's buffer
;		DS:DI <-- ptr to line's flag array
;		DS:CX <-- ptr to line's control code buffer
;===========================================================================
print_non_DH_vowels	proc	near
	push	ax
	push	cx
	push	di
	push	si
	xor	si,si		;SI POINT TO PRINT BUFFER , [BX]
p_nDH_char:
	mov	al, [bx][si]	;test for last character
	cmp	al, CLOSE
	je	p_nDH_look_next_esc
	cmp	byte ptr [di],0	;if escape seq , send it
	je	p_nDH_buff
	call	print_esc
p_nDH_buff:
	cmp	al, TRAILING_SPACE
	je	p_nDH_skip
	test	line_mode_array[si], DH_BIT
	jz	p_nDH_1
	mov	al, BLANK
p_nDH_1:
	call	codetrans	;convert code
	call	printer		;print 1 character
p_nDH_skip:
	inc	si
	inc	di
	jmp	p_nDH_char	;loop until CLOSE marker is found
p_nDH_look_next_esc:
	cmp	byte ptr [di],0	;look for escape sequence
	je	p_nDH_ret 	;after last character
	call	print_esc
p_nDH_ret:
	pop	si
	pop	di
	pop	cx
	pop	ax
	ret
print_non_DH_vowels	endp

;===========================================================================
;
;	PRINT 1 LINE
;
;	Input:	DS:BX <-- ptr to line's buffer
;		DS:DI <-- ptr to line's flag array
;		DS:CX <-- ptr to line's control code buffer
;		NO_CHAR_ON_LINE <-- # chars on line to be printed.
;===========================================================================
print_1_line	proc	near
	push	ax
	push	cx
	push	di
	push	si
	xor	si,si		;SI POINT TO PRINT BUFFER , [BX]
print_char:
	mov	al, [bx][si]	;test for last character
	cmp	al, CLOSE
	je	look_next_esc
	cmp	byte ptr [di],0	;if escape seq , send it
	je	print_buff
	call	print_esc
print_buff:
	cmp	[no_char_on_line], 0
	jle	pb_skip
	cmp	al, TRAILING_SPACE
	je	pb_skip
	call	codetrans	;convert code
	call	printer		;print 1 character
pb_skip:
	inc	si
	inc	di
	jmp	print_char	;loop until CLOSE marker is found
look_next_esc:
	cmp	byte ptr [di],0	;look for escape sequence
	je	print_ret	;after last character
	call	print_esc
print_ret:
	pop	si
	pop	di
	pop	cx
	pop	ax
	ret
print_1_line	endp

;===========================================================================
;
;	PRINT 2ND UNDERLINE
;
; Purpose: To print 2nd underline for double-underscore mode.
;		care must be taken not to over print lower vowels.
; INPUT: NO_CHAR_ON_LINE <-- # CHARS ON LINE TO BE PRINTED.
;	 DS:BX <-- OFFSET LINE 1 BUFFER
;	 DS:DI <-- OFFSET LINE 1 FLAG ARRAY
;	 DS:CX <-- OFFSET LINE 1 CTRL CODE BUFFER
;
; Update: Wipin Oung (one pass)
;===========================================================================
print_2nd_underline	proc	near
	push	ax
	push	cx
	push	dx
	push	di
	push	si

	xor	si, si		;SI POINT TO PRINT BUFFER , [BX]
	xor	dx, dx		;real status of 2nd underline (ON/OFF)
	test	line_mode_array[si], DU_BIT
	jz	p2_print_char
	inc	dx

p2_print_char:
	mov	al,[bx][si]	;test for last character
	cmp	al,CLOSE
	je	p2_look_next_esc
	cmp	byte ptr [di],0	;if escape seq , send it
	je	p2_print_buff
	call	print_esc
p2_print_buff:
	test	line_mode_array[si], DU_BIT
	jz	p2_print_buff4
	test	line_mode_array[si - 1], DU_BIT
	jnz	p2_print_buff1
	mov	dx, 1			;at a pt of switch from OFF to ON
					;for DU mode esq seq for turning on
					;underline would've been sent already.
p2_print_buff1:
IFDEF	ONE_PASS_PRINT
        cmp	[one_pass],ON
        je	p2_print_buff2          ;one pass mode
ENDIF
	cmp	line_2_buff[si], ' '	;check lower vowel.
	je	p2_print_buff2
	cmp	line_2_buff[si], TRAILING_SPACE
	je	p2_print_buff2
	cmp	dx, 0			;lower vowel under this column.
	je	p2_print_buff4
	dec	dx
	push	bx
	mov	bx, offset turn_off_underline_seq
	jmp	p2_print_buff3
p2_print_buff2:				;no lower vowel at this column.
	cmp	dx, 1
	je	p2_print_buff4
	inc	dx
	push	bx
	mov	bx, offset turn_on_underline_seq
p2_print_buff3:
	call	send_ctrl_seq_to_printer
	pop	bx
p2_print_buff4:
	mov	al, ' '
	call	printer		;print 1 character
	inc	si
	inc	di
	jmp	p2_print_char	;loop until CLOSE marker is found
p2_look_next_esc:
	cmp	byte ptr [di],0	;look for escape sequence
	je	p2_print_ret	;after last character
	call	print_esc
p2_print_ret:
	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	ax
	ret
print_2nd_underline	endp

;===========================================================================
;
;	Print_lower_non_DH_vowels
;
;	Purpose: Print out lower vowels in non double-height intervals
;	Input:	DS:BX <-- ptr to line's buffer
;		DS:DI <-- ptr to line's flag array
;		DS:CX <-- ptr to line's control code buffer
;		[end_cc_buff_ptr] <-- index to line 1's control code buffer
;				where ending ctrl codes start.
;===========================================================================
print_lower_non_DH_vowels	proc	near
	push	ax
	push	cx
	push	di
	push	si
	xor	si,si		;SI POINT TO PRINT BUFFER , [BX]
p_lnDH_char:
	mov	al, [bx][si]	;test for last character
	cmp	al, CLOSE
	je	p_lnDH_look_next_esc
	cmp	byte ptr [di],0	;if escape seq , send it
	je	p_lnDH_buff
	call	print_esc
p_lnDH_buff:
	cmp	al, TRAILING_SPACE
	je	p_lnDH_skip
	test	line_mode_array[si], DH_BIT
	jz	p_lnDH_1
	mov	al, BLANK
p_lnDH_1:
	call	codetrans	;convert code
	call	printer		;print 1 character
p_lnDH_skip:
	inc	si
	inc	di
	jmp	p_lnDH_char	;loop until CLOSE marker is found
p_lnDH_look_next_esc:
	cmp	[end_cc_cnt], 0
	je	p_lnDH_ret
	mov	si, [end_cc_buff_ptr]
	mov	cl, [end_cc_cnt]
	xor	ch, ch
	call	print_data_string
p_lnDH_ret:
	pop	si
	pop	di
	pop	cx
	pop	ax
	ret
print_lower_non_DH_vowels	endp

;===========================================================================
;!!supoat fixed bug when print double-height line that no upper vowels
;will cause incorrct calulate inter_linespacing for lower vowels
;
;	check_for_middle_DH
;
;	Purpose: See if there are any double-height middle character
;		on the current line.
;	Effected: [mode_interval]
;===========================================================================
check_for_middle_DH	proc	near
	push	cx
	push	si

	and	[mode_interval], not DOUBLE_HEIGHT_BIT
	test	[avail2], DOUBLE_HEIGHT_BIT
	jz	c_mDH_ret

	mov	cx, [line_1_num]
	jcxz	c_mDH_ret

	xor	si, si				;index to line buffer & mode array
c_mDH_check:
	test	line_mode_array[si], DH_BIT
	jz	c_mDH_1
	cmp	line_1_buff[si], BLANK
	je	c_mDH_1
	cmp	line_1_buff[si], TRAILING_SPACE
	jne	c_mDH_found
	jmp	c_mDH_ret
c_mDH_1:
	inc	si
	loop	c_mDH_check
	jmp	c_mDH_ret
c_mDH_found:
	or	[mode_interval], DOUBLE_HEIGHT_BIT
c_mDH_ret:
	pop	si
	pop	cx
	ret
check_for_middle_DH	endp

;===========================================================================
;
;	check_for_upper_DH
;
;	Purpose: See if there are any double-height upper vowels
;		on the current line.
;	Effected: [mode_interval]
;===========================================================================
check_for_upper_DH	proc	near
	push	cx
	push	si

	and	[mode_interval], not DOUBLE_HEIGHT_BIT
	test	[avail2], DOUBLE_HEIGHT_BIT
	jz	c_DH_ret

	mov	cx, [line_0_num]
	jcxz	c_DH_ret

	mov	cx, [line_1_num]
	jcxz	c_DH_ret

	xor	si, si				;index to line buffer & mode array
c_DH_check:
	test	line_mode_array[si], DH_BIT
	jz	c_DH_1
	cmp	line_0_buff[si], BLANK
	je	c_DH_1
	cmp	line_0_buff[si], TRAILING_SPACE
	jne	c_DH_found
	jmp	c_DH_ret
c_DH_1:
	inc	si
	loop	c_DH_check
	jmp	c_DH_ret
c_DH_found:
	or	[mode_interval], DOUBLE_HEIGHT_BIT
c_DH_ret:
	pop	si
	pop	cx
	ret
check_for_upper_DH	endp

;===========================================================================
;
;	check_for_upper_non_DH
;
;	Purpose: See if there are any non double-height upper vowels
;		on the current line.
;	Effected: [mode_interval]
;===========================================================================
check_for_upper_non_DH	proc	near
	push	cx
	push	si

	and	[mode_interval], not ELITE_BIT	;use to indicate non-DH interval
	mov	cx, [line_0_num]		;# bytes in mode array.
	jcxz	c_nDH_ret
	mov	cx, [line_1_num]
	xor	si, si				;index to line buffer & mode array
c_nDH_check:
	test	line_mode_array[si], DH_BIT
	jnz	c_nDH_1
	cmp	line_0_buff[si], BLANK
	je	c_nDH_1
	cmp	line_0_buff[si], TRAILING_SPACE
	jne	c_nDH_found
	jmp	c_nDH_ret
c_nDH_1:
	inc	si
	loop	c_nDH_check
	jmp	c_nDH_ret
c_nDH_found:
	or	[mode_interval], ELITE_BIT
c_nDH_ret:
	pop	si
	pop	cx
	ret
check_for_upper_non_DH	endp

;===========================================================================
;
;	check_for_lower_DH
;
;	Purpose: See if there are any double-height lower vowels
;		on the current line.
;	Effected: [mode_interval]
;===========================================================================
check_for_lower_DH	proc	near
	push	cx
	push	si

	and	[mode_interval], not DOUBLE_HEIGHT_BIT
	test	[avail2], DOUBLE_HEIGHT_BIT
	jz	c_lDH_ret
	mov	cx, [line_2_num]		;# bytes in mode array.
	jcxz	c_lDH_ret
	mov	cx, [line_1_num]
	xor	si, si				;index to line buffer & mode array
c_lDH_check:
	test	line_mode_array[si], DH_BIT
	jz	c_lDH_1
	cmp	line_2_buff[si], BLANK
	je	c_lDH_1
	cmp	line_2_buff[si], TRAILING_SPACE
	jne	c_lDH_found
	jmp	c_lDH_ret
c_lDH_1:
	inc	si
	loop	c_lDH_check
	jmp	c_lDH_ret
c_lDH_found:
	or	[mode_interval], DOUBLE_HEIGHT_BIT
c_lDH_ret:
	pop	si
	pop	cx
	ret
check_for_lower_DH	endp

;===========================================================================
;
;	check_for_lower_non_DH
;
;	Purpose: See if there are any non double-height lower vowels
;		on the current line.
;	Effected: [mode_interval]
;===========================================================================
check_for_lower_non_DH	proc	near
	push	cx
	push	si

	and	[mode_interval], not ELITE_BIT	;use to indicate non-DH interval
	mov	cx, [line_2_num]		;# bytes in mode array.
	jcxz	c_lnDH_ret
	mov	cx, [line_1_num]
	xor	si, si				;index to line buffer & mode array
c_lnDH_check:
	test	line_mode_array[si], DH_BIT
	jnz	c_lnDH_1
	cmp	line_2_buff[si], BLANK
	je	c_lnDH_1
	cmp	line_2_buff[si], TRAILING_SPACE
	jne	c_lnDH_found
	jmp	c_lnDH_ret
c_lnDH_1:
	inc	si
	loop	c_lnDH_check
	jmp	c_lnDH_ret
c_lnDH_found:
	or	[mode_interval], ELITE_BIT
c_lnDH_ret:
	pop	si
	pop	cx
	ret
check_for_lower_non_DH	endp

;===========================================================================
;
;	check_for_DU_intervals
;
;	Purpose: See if there are any double-underscore intervals
;		on the current line.
;	Effected: [mode_interval]
;===========================================================================
check_for_DU_intervals	proc	near
	push	cx
	push	si

	and	[mode_interval], not DOUBLE_UNDERSCORE_BIT
	mov	cx, [line_1_num]		;# bytes in mode array.
	jcxz	cf_ret
	lea	si, line_mode_array		;modes of each print column.
cf_check:
	test	byte ptr [si], DU_BIT
	jnz	cf_DU_found
	inc	si
	loop	cf_check
	jmp	cf_ret
cf_DU_found:
	or	[mode_interval], DOUBLE_UNDERSCORE_BIT
cf_ret:
	pop	si
	pop	cx
	ret
check_for_DU_intervals	endp

;------------ modify_line_1_ctrl_code_buff -----------
; Purpose: Modify ctrl codes in line 1's contol code buffer in order to
;	print 2nd underline required in double-underscore mode simulation.
;	Tasks:	1) turn off underline mode outside double-underscore
;			intervals
;	Note: some cmmd seq, for example ESC 'C' and ESC 'B', are never
;		stored in line_1_ctrl_code_buff and so are not taken into
;		consideration.

modify_line_1_ctrl_code_buff	proc	near
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	es

	xor	bx, bx			;index to line_mode_array
					;& line_1_flag_array.
	mov	cx, [line_1_num]	;loop count
	jcxz	ml_ret
	mov	si, [line_1_ctrl_code_buff]

ml_check_entry:
	xor	dx, dx			;flag indicate if inside DU interval.
	test	byte ptr line_mode_array[bx], DU_BIT
	jz	ml_1
	inc	dx			;indicate inside DU interval.
ml_1:
	cmp	line_1_flag_array[bx], 0
	je	ml_next_entry
	push	cx			;ctrl sequences exist for this col.
	mov	cl, line_1_flag_array[bx]
	xor	ch, ch
ml_2:					;modify seq by seq.
	cmp	byte ptr [si], _ESC
	jne	ml_skip
	mov	al, [si + 1]		;2nd byte of esc seq.
	cmp	al, '!'			;select master style.
	je	ml_check_master_style
	cmp	al, '-'			;select underline.
	je	ml_check_UL
	jmp	ml_update_ptr		;skip seq

ml_check_master_style:
	cmp	dx, 0			;in DU interval?
	je	ml_check_master_style1
	or	byte ptr [si + 2], UNDERLINE_BIT
	jmp	ml_update_ptr
ml_check_master_style1:
	and	byte ptr [si + 2], not UNDERLINE_BIT
	jmp	ml_update_ptr

ml_check_UL:
	mov	byte ptr [si + 2], TURN_OFF
	cmp	dx, 0
	je	ml_update_ptr
	mov	byte ptr [si + 2], TURN_ON

ml_update_ptr:				;find length of esc seq then
					;update si to start of next seq.
	lea	di, esc_seq_table1
	push	cx
	push	bx
	mov	cx, ESC_SEQ_TABLE1_COUNT
	call	scanner
	mov	al, esc_seq_length_table[bx]
	pop	bx
	pop	cx
	xor	ah, ah
	dec	ax
	add	si, ax
	sub	cx, ax
ml_skip:
	inc	si
	loop	ml_2
	pop	cx

ml_next_entry:
	inc	bx
	loop	ml_check_entry

ml_ret:
	pop	es
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
modify_line_1_ctrl_code_buff	endp

IFDEF	ONE_PASS_PRINT
;===========================================================================
;
;	PRINT 1 PASS
;
;	Input:	None
;	Output:	None
;
;===========================================================================
print_1_pass	proc	near
	push	ax
	push	cx
	push	di
	lea	di,line_1_flag_array
	mov	cx,[line_1_ctrl_code_buff]
	xor	si,si			;SI POINT TO PRINT BUFFER , [BX]

p1p_loop:
	mov	al, line_1_buff[si]	;test for last character
	cmp	al, CLOSE
	je	p1p_last_esc

	cmp	byte ptr [di],0		;if escape seq , send it
	je	p1p_base		;else print char
	call	print_esc

p1p_base:
	cmp	[line_1_num], 0
	jle	p1p_next

	call	codetrans
	call	printer			;print base

	cmp	[line_2_num], 0
	jle	p1p_up

	mov	al, line_2_buff[si]
	cmp	al, BLANK
	je	p1p_up
	cmp	al, TRAILING_SPACE
	je	p1p_up
	cmp	al, HT			;Tab
	je	p1p_up
	cmp	al, BS
	je	p1p_up
	call	codetrans		;convert code
	call	printer			;print lower

p1p_up:
	cmp	[line_0_num], 0
	jle	p1p_next

	mov	al, line_0_buff[si]
	cmp	al, BLANK
	je	p1p_next
	cmp	al, TRAILING_SPACE
	je	p1p_next
	cmp	al, HT			;Tab
	je	p1p_next
	cmp	al, BS
	je	p1p_next
	call	codetrans		;convert code
	call	printer			;print upper

p1p_next:
	inc	si
	inc	di
	jmp	p1p_loop	;loop until CLOSE marker is found

p1p_last_esc:
	cmp	byte ptr [di],0	;look for escape sequence
	je	p1p_ret		;after last character
	call	print_esc
p1p_ret:
	pop	di
	pop	cx
	pop	ax
	ret

print_1_pass	endp

;===========================================================================
;
;	Print_3in1
;	Update: Wipin Oung
;
;	Purpose: Print 3 lines
;===========================================================================
print_3in1	proc	near
	push	ax
	push	bx
	push	cx
	push	di
	push	es
	cld

	mov	ah, [opt_intra_line_spacing]	;normal height
	mov	al, [total_line_spacing]
	call	compute_int_line_spacings
	call	check_page_space		;printing prep.

	cmp	[line_1_num], 0
	je	p_3in1_o_6
	call	mark_trailing_spaces
	call	send_line_init_str		;enable thai char output.
p_3in1_o_6:
	mov	ax,line_1_num
	mov	[no_char_on_line], ax		;for other check
	call	print_1_pass

p_3in1_o_13:
	cmp	[line_1_num], 0		;if data printed is ctrl codes only
	jg	p_3in1_o_clear_buff		;then setup flag so line feed
	cmp	[control_buff], CR	;is done correctly when
	jne	p_3in1_o_clear_buff		;next CR,LF or FF comes in.
	mov	[control_buff], LF

p_3in1_o_clear_buff:

	call	init_char_buffer

	pop	es
	pop	di
	pop	cx
	pop	bx
	pop	ax
	ret
print_3in1	endp
ENDIF

;===========================================================================
;
;	Print_out
;
;	Purpose: Print 3 lines
;===========================================================================
print_out	proc	near
IFDEF	ONE_PASS_PRINT
        cmp	[one_pass],ON
        jne	three_pass
        call    print_3in1
        ret
three_pass:
ENDIF
	push	ax
	push	bx
	push	cx
	push	di
	push	es
	cld

;
;!!supoat fixed bug when print double-height line that no upper vowels
;will cause incorrct calulate inter_linespacing for lower vowels
;
	mov	[mode_interval], 0
	call	check_for_upper_DH
	test	[mode_interval], DOUBLE_HEIGHT_BIT
	jnz	po_0				;found double height

	call	check_for_middle_DH
	test	[mode_interval], DOUBLE_HEIGHT_BIT
	jnz	po_0				;found double height

	mov	ah, [opt_intra_line_spacing]	;normal height
	jmp	po_1

po_0:	;
	;	For double height only
	;
	mov	ah, [opt_intra_line_spacing]
	shl	ah, 1
po_1:
	mov	al, [total_line_spacing]
	call	compute_int_line_spacings
	call	check_page_space		;printing prep.

	cmp	[line_1_num], 0
	je	po_6
	call	adjust_print_direction
	call	mark_trailing_spaces
	call	send_line_init_str		;enable thai char output.
	test	[mode_interval], DOUBLE_HEIGHT_BIT
	jz	po_6
	call	check_for_upper_non_DH
	test	[mode_interval], ELITE_BIT	;if double-height mode is on for the
	jz	po_6				;the whole line then print normally.
	mov	al, [intra_line_spacing]
	cmp	al, [opt_intra_line_spacing]	;if line spacing is small then
	jbe	po_6				;print normally.
	mov	ah, [opt_intra_line_spacing]
	sub	al, ah
	lea	bx, line_0_buff		;print line 0 (Double-height vowles)
	lea	di, line_0_flag_array
	mov	cx, [line_0_ctrl_code_buff]
	call	print_DH_vowels
	call	feed_with_ret
	xchg	ah, al

	lea	bx, line_0_buff		;print line 0 (non-double-height vowels)
	lea	di, line_0_flag_array
	mov	cx, [line_0_ctrl_code_buff]
	call	print_non_DH_vowels
	call	feed_with_ret
	jmp	po_7
po_6:
	mov	bx, [line_0_num]
	mov	[no_char_on_line], bx
	lea	bx,line_0_buff		;print line 0 normally
	lea	di,line_0_flag_array
	mov	cx,[line_0_ctrl_code_buff]
	call	print_1_line
	mov	al, [intra_line_spacing]
	call	feed_with_ret

po_7:	mov	ax,line_1_num
	mov	[no_char_on_line], ax
	lea	bx,line_1_buff		;print line 1
	lea	di,line_1_flag_array
	mov	cx,[line_1_ctrl_code_buff]
	call	print_1_line

	;	if double-underscore mode is on in some intervals of this line
	;	then must feed slightly first then print 2nd underline.

	mov	al, [intra_line_spacing]
	cmp	[line_1_num], 0
	je	po_12
	call	check_for_DU_intervals
	test	[mode_interval], DOUBLE_UNDERSCORE_BIT
	jz	po_10
	mov	ah, al				;intervals of DS found.
	mov	al, DOUBLE_UNDERSCORE_FEED	;feed before 2nd underline
	cmp	ah, al
	jae	po_9
	mov	al, [intra_line_spacing]
po_9:
	call	feed_with_ret
	sub	ah, al
	xchg	al, ah

	call	modify_line_1_ctrl_code_buff	;turn off intervals of real
						;underline mode.
	lea	bx, line_1_buff
	lea	di, line_1_flag_array
	mov	cx, [line_1_ctrl_code_buff]
	call	print_2nd_underline
po_10:
	call	check_for_lower_DH
	test	[mode_interval], DOUBLE_HEIGHT_BIT
	jz	po_12
	call	check_for_lower_non_DH
	test	[mode_interval], ELITE_BIT
	jz	po_12
	cmp	al, [opt_intra_line_spacing]
	jbe	po_12
	mov	ah, al
	mov	al, [opt_intra_line_spacing]
	sub	ah, al
	call	feed_with_ret
	xchg	ah, al
	lea	bx,line_2_buff		;print line 2 (non double-height vowels)
	lea	di,line_2_flag_array
	mov	cx,[line_2_ctrl_code_buff]
	call	print_lower_non_DH_vowels
	call	feed_with_ret
	lea	bx,line_2_buff		;print line 2 (double-height vowels)
	lea	di,line_2_flag_array
	mov	cx,[line_2_ctrl_code_buff]
	call	print_DH_vowels
	jmp	po_13

po_12:
	call	feed_with_ret
	mov	bx,line_2_num
	mov	[no_char_on_line], bx
	lea	bx,line_2_buff		;print line 2
	lea	di,line_2_flag_array
	mov	cx,[line_2_ctrl_code_buff]
	call	print_1_line

po_13:
	cmp	[line_1_num], 0		;if data printed is ctrl codes only
	jg	po_clear_buff		;then setup flag so line feed
	cmp	[control_buff], CR	;is done correctly when
	jne	po_clear_buff		;next CR,LF or FF comes in.
	mov	[control_buff], LF

po_clear_buff:

	call	init_char_buffer

	pop	es
	pop	di
	pop	cx
	pop	bx
	pop	ax
	ret
print_out	endp

;----------- justify process -------------------
;
; justify texts and setup counter for buffer init.

justify_process	proc	near
	push	[curr_print_col]
	call	justify_texts
	pop	ax
	cmp	ax, [curr_print_col]
	jle	jp_return
	mov	[curr_print_col],  ax
jp_return:
	ret
justify_process	endp

;---------------- init_for_rest_of_line_process --------
;
; Purpose: Current input line is too long too fit on 1 line.
;	Part of it (as much as will fit on a line) has been
;	processed and printed out, now init to begin process the
;	rest of data as a line.

init_for_rest_of_line_process	proc	near
	push	si
	push	di
	push	cx

			; CR & inter line feed for just printed line.
	mov	al, [inter_line_spacing]
IFDEF	ONE_PASS_PRINT
        cmp	[one_pass],ON
        jne	init_for_rest_0
	mov	al, [total_line_spacing]
init_for_rest_0:
ENDIF
	call	feed_or_ret

	mov	cx, [end_data_ptr]	;shifted rest of input line to
	sub	cx, [main_char_ptr]	;begin of main buffer.
	mov	si, offset main_buffer
	mov	di, si
	add	si, [main_char_ptr]
	push	ds
	pop	es
	cld
	mov	[main_char_ptr], cx
	rep	movsb

	mov	[partial_line_printed], FALSE
	pop	cx
	pop	di
	pop	si
	ret
init_for_rest_of_line_process	endp

;-------------------------------------------------

cr_proc		proc	near

	push	ax
	xchg	al,control_buff

	cmp	al,'A'			;any character with <CR>
	je	prt_and_cr
	xchg	al, [control_buff]	;<CR> <CR>, <LF> <CR> or <FF> <CR>
	jmp	prt_cr
prt_and_cr:
	call	buffer_process
	jc	cr_ret2
	call	justify_process
	call	print_out

	cmp	[partial_line_printed], TRUE	;if input line is too long
	jne	prt_cr				;loop back to process
	call	init_for_rest_of_line_process	;rest of data.
	jmp	short prt_and_cr

prt_cr:	mov	al, CR
	call	printer
cr_ret1:
	clc
cr_ret2:
	pop	ax
	ret
cr_proc		endp

;--------------------------------------------------

lf_proc		proc	near
	push	ax
	xchg	al,control_buff
	cmp	al,'A'			;any character with <LF>
	je	prt_inter_space
	cmp	al, CR			;<CR> , <LF>
	je	inter_spacing
	call	skip_1_line		;<LF> , <LF> or <FF> , <LF>
	jmp	lf_ret1
prt_inter_space:
	call	buffer_process
	jc	lf_ret2
	call	justify_process
	call	print_out

	cmp	[partial_line_printed], TRUE	;if input line is too long
	jne	inter_spacing			;must loop back to process
	call	init_for_rest_of_line_process	;rest of data on line.
	jmp	short prt_inter_space

inter_spacing:
	mov	al, [inter_line_spacing]
IFDEF	ONE_PASS_PRINT
        cmp	[one_pass],ON
        jne	inter_space_0
	mov	al, [total_line_spacing]
inter_space_0:
ENDIF
	call	feed
lf_ret1:
	clc
lf_ret2:
	pop	ax
	ret
lf_proc		endp

;-------------------------------------------------

skip_1_line	proc	near
	push	ax
	mov	al, [total_line_spacing]
	call	feed
	pop	ax
	ret
skip_1_line	endp

;--------------------------------------------------

ff_proc		proc	near
	push	ax
	xchg	al,control_buff
	cmp	al,'A'			;any alphabet with <FF>
	jne	form_feed
ff_process_line:
	call	buffer_process
	jc	ff_ret
	call	justify_process
	call	print_out

	cmp	[partial_line_printed], TRUE	;if input line is too long
	jne	form_feed			;must loop back to process
	call	init_for_rest_of_line_process	;rest of line data.
	jmp	short ff_process_line

form_feed:
	mov	al,control_buff		;<CR> , <FF> or <LF> , <FF>
	call	printer			;or <FF> , <FF>
	mov	ax, [total_page_space]
	mov	[remaining_page_space], ax
	clc
ff_ret:
	pop	ax
	ret
ff_proc		endp

;--------------------------------------------------
;
; Purpose: Send data stored in main buffer directly to
;	printer

send_main_buf_data_to_printer	proc	near
		push	ax
		mov	cx, [main_char_ptr]
		cmp	cx, 0
		jle	sm_return
		mov	si, offset main_buffer
		cld

sm_send_1_char:
		lodsb
		call	printer
		loop	sm_send_1_char

sm_return:
		pop	ax
		ret
send_main_buf_data_to_printer	endp

;--------------------------------------------------
;
; Purpose: Dump data in main_buffer and init index

dump_main_buf_and_reinit	proc	near
		call	send_main_buf_data_to_printer
		mov	[main_char_ptr], 0
		ret
dump_main_buf_and_reinit	endp

;-----------------------------------------------------
;
; Purpose: Detect if start of graphic mode data stream is being
;		received, then set flag appropiately to indicate
;		current condition.
;	INPUT: AL <-- data

graphic_mode_detect_process	proc	near
		cmp	[ESC_detected], TRUE	;was ESC received prior
		je	gm_ESC_detected		;to this data byte?
		jmp	gm_ESC_not_detected

gm_ESC_detected:
		push	bx
		push	cx
		push	di
		push	es

		push	cs
		pop	es
		cld

gm_decode:
		mov	di, offset graphic_cmmd_code_tbl
		mov	cx, GRAPHIC_COMMAND_TABLE_SZ
		mov	bx, cx
		repnz	scasb
		jnz	gm_return1
		sub	bx, cx
		dec	bx
		shl	bx, 1
		mov	di, word ptr graphic_command_length[bx]
		mov	[graphic_data_count], di
		mov	di, word ptr graphic_state_table[bx]
		mov	[graphic_state], di
		mov	[in_graphic_mode], TRUE
gm_return1:
		mov	[ESC_detected], FALSE
		pop	es
		pop	di
		pop	cx
		pop	bx
		ret

gm_ESC_not_detected:
		cmp	al, _ESC
		jne	gm_return2
		mov	[ESC_detected], TRUE
gm_return2:
		ret
graphic_mode_detect_process	endp

;===========================================================================
;
;	Graphic_process
;
;	Purpose: Intercept data which would normally be stored in
;		main buffer and send directly to printer.
;		(for graphic printing)
;	INPUT: AL <-- DATA TO BE INTERCEPTED.
;	RETURN: CY <-- AL should be stored in main buffer instead.
;===========================================================================
graphic_process	proc	near
;IFDEF	 TESTBP
;	 push  bx
;	 call	 [graphic_state]
;	 pop	 bx
;	 ret
;ENDIF
	jmp     [graphic_state]       ;disable for TESTBP

state_0:
	call	dump_main_buf_and_reinit	;in this state after ESC '*'.
	call	printer				;al has mode #.
	mov	[graphic_state], offset state_2
	clc
	ret

state_ESC_7:
	test	[in_cmmd_set], ESC_7_CMMD_BIT
	jnz	state_ESC_7_1
	sub	[main_char_ptr], 2
	jmp	state_ESC_7_2
state_ESC_7_1:
	call	dump_main_buf_and_reinit	;in this state after
state_ESC_7_2:
	mov	[in_graphic_mode], FALSE	;ESC '7'
	stc
	ret

state_01:
	call	dump_main_buf_and_reinit	;in this state after
	mov	[graphic_state], offset state_4	;ESC '?'
	jmp	state_4				;ESC ':', ESC '%'

state_ESC_R:
	call	dump_main_buf_and_reinit	;in this state after
	mov	[graphic_state], offset state_4	;ESC 'R'
	mov	[pcb_intl_chr_set], al
	jmp	state_4

state_ESC_t:
	test	[avail1], CHR_TBL_BIT
	jnz	state_ESC_t_1
	sub	[main_char_ptr], 2
	mov	[in_graphic_mode], FALSE
	clc
	ret
state_ESC_t_1:
	call	dump_main_buf_and_reinit	;in this state after
	mov	[graphic_state], offset state_4	;ESC 't'
	mov	[pcb_chr_tbl], al
	jmp	state_4

state_ESC_@:
	call	init_printer_prep		;in this state after
	mov	[in_graphic_mode], FALSE	;ESC '@'
	stc
	ret
IFDEF	TESTBP
state_extend:
	call    dump_main_buf_and_reinit        ;in this state after
	call	printer
	mov	[graphic_state],offset state_extend_n
	clc                     ;have not complete
	ret
state_extend_n:
	xor     ah,ah
	mov     [graphic_data_count],ax
	mov     [graphic_state],offset state_extend_256_n
	clc
	ret
state_extend_256_n:
	mov	ah,al
	xor	al,ah
	add	[graphic_data_count],ax
	cmp	[graphic_data_count],1
	je	extend_head_tail

	mov     [graphic_state],offset state_extend_command
	clc
	ret
state_extend_command:
	cmp     al,0fh   ;zoom
	je	extend_choose_zoom	     ;add other extend command
	call	bypass_extend		     ;	       h e r e
	dec	[graphic_data_count]
	jz	extend_over
	mov	[graphic_state],offset state_extend_kidnap
	clc
	ret
state_extend_kidnap:
	dec    [graphic_data_count]
	jz     extend_over
	clc
	ret

extend_choose_zoom:
	call    extend_send_size
	call	printer
	;mov     [graphic_state],offset state_extend_last_ok
	mov     [graphic_data_count],1
     extend_over:
	mov     byte ptr [in_graphic_mode],false
	clc
	ret

bypass_extend   proc    near
	call    extend_send_size
	mov     al,12h
	call	printer
	push    si
	lea	si,head_extend_seq
	call	add_to_xmit_buff
	pop     si
	ret
bypass_extend	endp

extend_send_size        proc    near
	push    ax
	mov     ax,[graphic_data_count]
	call	printer
	mov	al,ah
	call	printer
	pop     ax
	ret
extend_send_size        endp

extend_head_tail:
	call	printer
	mov     word ptr [graphic_state],offset state_head_tail
	clc
	ret
state_head_tail:
	cmp	al,11h
	je      state_head
	cmp	al,12h
	je      state_tail
	call	bypass_extend		;if not both is command
	jmp  short extend_over		;	should get rid of

state_head:
	mov     [in_extend],true
	jmp     short   extend_fence_to_print
state_tail:
	mov     [in_extend],false
extend_fence_to_print:
	call    extend_send_size
	call	printer
	jmp	short	 extend_over

ENDIF
state_1:
	call	dump_main_buf_and_reinit	;in this state after
						;ESC 'K' or 'Y'
						;ESC 'L', ESC 'Z'.
state_2:
	xor	ah, ah				;al has lo byte of
	mov	[graphic_data_count], ax	;data count
	call	printer				;send al
	mov	[graphic_state], offset state_3
	clc
	ret

state_3:
	call	printer				;send al
	xor	ah, ah				;al has high byte of data count
	xchg	ah, al
	add	[graphic_data_count], ax
	cmp	[graphic_data_count], 0
	jg	gp_data_count_ok
	mov	[in_graphic_mode], FALSE
	clc
	ret

gp_data_count_ok:
	mov	[graphic_state], offset state_4
	clc
	ret

state_4:
	call	printer
	dec	[graphic_data_count]
	cmp	[graphic_data_count], 0
	jg	state_4_return
	mov	[in_graphic_mode], FALSE

state_4_return:
	clc
	ret

state_5:
	cmp	al, _ENG_MODE		;in this state after ESC '∑'
	je	state_5_2
	dec	al
	cmp	al, _A0_EXP_MODE_2
	ja	state_5_1
state_5_0:
	mov	[A0_exp_mode], al
state_5_1:
	mov	[in_graphic_mode], FALSE
	mov	[main_char_ptr], 0
	clc
	ret
state_5_2:
	mov	[graphic_state], offset state_6	;english mode selected.
	mov	[main_char_ptr], 0
	clc
	ret

state_6:
	;	currently in english mode, all data is to be
	;	sent directly to printer. until mode is switched.

	cmp	al, _ESC
	jne	state_6_3
	mov	[graphic_state], offset state_7
	clc
	ret

state_6_3:
	call	printer
	clc
	ret

state_7:
	;	in english mode and ESC was the last char seen.
	;
	cmp	al, '@'
	je	state_7_2
	cmp	al, THAI_MODE_CODE
	jne	state_7_1
	mov	[graphic_state], offset state_8
	clc
	ret

state_7_1:
	mov	[graphic_state], offset state_6
	push	ax
	mov	al, _ESC
	call	printer
	pop	ax
	call	printer
	clc
	ret

state_7_2:
	call	init_printer_prep		;in this state after
	mov	[in_graphic_mode], FALSE	;ESC '@'
	clc
	ret

state_8:
	cmp	al, _ENG_MODE
	je	state_5_2
	dec	al
	cmp	al, _A0_EXP_MODE_2
	jbe	state_5_0
	jmp	state_5_2

state_9:
	;	in this state after ESC '&' s
	;
	call	dump_main_buf_and_reinit
	mov	[graphic_state], offset state_9_2
	jmp	state_6_3

state_9_2:
	;	in this state after ESC '&' s n
	mov	[graphic_state], offset state_9_3
	jmp	state_6_3

state_9_3:
	;	in this state after ESC '&' s n m
	mov	[graphic_state], offset  state_9_4
	jmp	state_6_3

state_9_4:
	;	in this state after ESC '&' s n m d0
	mov	[graphic_state], offset state_9_5
	jmp	state_6_3

state_9_5:
	;	in this state after ESC '&' s n m d0 d1
	mov	[graphic_state], offset state_4
	push	ax
	xor	ah, ah
	mov	[graphic_data_count], ax
	shl	ax, 1
	add	ax, 2
	add	[graphic_data_count], ax
	pop	ax
	jmp	state_4

state_ESC_6:
	; in this state after ESC '6' is received.
	; Make driver ignore next byte to solve
	; a special problem which occurs when the
	; mainframe host at Bank of Ayudhaya sends
	; ESC '6' ' ' CR to a local printer.
	; The command could be the IBM command to
	; select IBM char set and is a 3-byte long
	; command, in contrary to what an LQ2500
	; printer would expect (2-byte command).

	test	[in_cmmd_set], ESC_6_CMMD_BIT
	jnz	state_ESC_6_1
	sub	[main_char_ptr], 2
	mov	[in_graphic_mode], FALSE
	stc
	ret

state_ESC_6_1:
	call	dump_main_buf_and_reinit	; send ESC '6'
	mov	[in_graphic_mode], FALSE	; ignore current byte
;
; 5 April 1991 - Supoat
; There is a problem in National Bank. the escape 6 command sended from host
; is a 2 bytes long comman. so when use with TSM 1.20P or before, the follow
; character will miss.
;
IFDEF	NOT_BAY
	stc			;put this byte to buffer (beyond 1.20P april)
ELSE
	clc			;discard this byte
ENDIF
	ret
graphic_process	endp

;--------------------------------------------------

write_buff	proc	near
	cmp	[in_graphic_mode], TRUE		;if in graphic mode send
	jne	wb_not_in_graphic_mode		;data to printer directly.
	call	graphic_process
	jnc	write_buff_ret

wb_not_in_graphic_mode:
	call	graphic_mode_detect_process	;see if data indicate switch
						;to graphic mode.
	mov	bx,[main_char_ptr]
	mov	byte ptr main_buffer[bx],al	;put char to buffer
	inc	[main_char_ptr]			;increment main buffer pointer
	push	ds
	pop	es
	cld
	mov	cx,offset change_pos_table - offset change_pos_char
	mov	di,offset change_pos_char	;test if the character is
	repnz	scasb				;FF ,LF or CR
	jcxz	normal_char
	sub	di,offset change_pos_char	;get address to call
	dec	di
	shl	di,1
	mov	bx,offset change_pos_table[di]
	call	bx				;call proc for FF ,LF or CR
	jc	normal_char
	mov	word ptr [main_char_ptr], 0
	mov	[vowels_count], 0		;reinit vars for char
	mov	[last_print_char], NUL		;expansion.
	ret

normal_char:
	cmp	[main_char_ptr], MAIN_BUFFER_LEN - LINE_BUFF_SZ
	jb	wb_1
	mov	al, 'A'
	call	cr_proc
wb_1:
	mov	[control_buff],'A'
write_buff_ret:
	ret
write_buff	endp

;===========================================================================
;
;	Feed
;
;	Purpose: Perform paper feed and set line spacing back to value set
;		by user.
;	Input:	AL <-- line feed value
;===========================================================================
feed_seq	db	4,_ESC,'3'
feed_seq_data	db	?
		db	LF

feed	proc	near
	push	ax
	push	bx
	or	al, al
	jz	f_ret

	mov	[feed_seq_data], al		;print ESC A <al> LF
	cmp	[cut_sheet_selected], YES
	je	f_update_page_space
	cmp	[bottom_margin_space], 0
	je	f_feed

f_update_page_space:
	;*? fix bug from version 1.20p
	push	ax				;save value
	xor	ah, ah
	shl	ax, 1
	sub	[remaining_page_space], ax
	cmp	[remaining_page_space], 0
	pop	ax				;recall value
	jge	f_feed
	mov	ax, [total_page_space]		;auto FF done by printer.
	mov	[remaining_page_space], ax	;  (?)
	mov	al, FF				;make sure!
	call	printer
	jmp	f_ret

f_feed:
	cmp	al, [total_line_spacing]
	jne	f_feed1
	mov	al, LF
	call	printer
	jmp	f_ret

f_feed1:
	lea	bx, feed_seq
	call	send_ctrl_seq_to_printer

	;	set line spacing to true value.

	lea	bx, set_n_180_line_spacing_seq
	call	send_ctrl_seq_to_printer
f_ret:
	pop	bx
	pop	ax
	ret
feed	endp

code		ends
		end	begin

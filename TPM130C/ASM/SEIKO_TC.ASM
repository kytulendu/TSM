PAGE    62,132
TITLE   TSM THAI PRINTER DRIVER : CONTROL CODE PROCESS MODULE

;**************************************************************************
;
;	Program:	Printer interrupt (int 17h)
;			(to support 3-level thai characters)
;
;			--------------------------------
;			For Epson's SEIKOSHA BP-5420AI printers.
;			--------------------------------
;
;	Module :	Control code process		SEIKO_TC.ASM
;			(other modules are	Buffer process
;							SEIKO_TB.ASM
;						Printer process
;							PRINT17T.ASM
;						Justify Process
;							SEIKO_TJ.ASM)
;	written:	5/26/88
;	by     :	Chuchart Chaiboonruang
;	For    :	Sahaviriya Infortech Company
;
;	Update :
;
;	For seikosha BP-5420AI:
;	   If	NLQ or Sup/sub on	then	set condensed cmmd ignored.
;		condensed or sup/sub on	then	set elite or pica cmmd ignored
;		condensed on		then	set sup/sub cmmd ignored
;		condensed or sup/sub on	then	set NLQ cmmd ignored.
;		sup/sup on		then	set emp or double-strike cmmd
;							ignored.
;		nlq on			then	set double-dtrike cmmd ignored
;
;	   Elite is preempted by condensed.
;	   The folowwing modes are incompatible: (can't be on at the same
;		time)
;		1) NLQ
;		2) Condensed
;		3) Superscript
;		4) Subscript.
;	   The Following modes are also incompatible
;		1) Emphasized
;		2) Double-strike
;	
;**************************************************************************

;***************************** CONSTANTS SECTION **************************
;
;**************************************************************************

include	tpm.inc

;************************* VARS SECTION **********************************
;
;*************************************************************************

code    segment	para	public	'code'
	assume  cs:code,ds:code

;-------------- PUBLIC  & EXTERNAL VARS ----------------

extrn	set_code_option:near
extrn	cg_code:byte
extrn	main_buffer:byte
extrn	data_end_marker:word
extrn	main_char_ptr:word
extrn	line_0_buff:byte
extrn	line_1_buff:byte
extrn	line_2_buff:byte
extrn	line_0_num:word
extrn	line_1_num:word
extrn	line_2_num:word
extrn	no_char_on_line:word
extrn	line_0_flag_array:byte
extrn	line_1_flag_array:byte
extrn	line_2_flag_array:byte
extrn	line_0_ctrl_code_buff:word
extrn	line_1_ctrl_code_buff:word
extrn	line_2_ctrl_code_buff:word
extrn	line_0_cc_buff_ptr:word
extrn	line_1_cc_buff_ptr:word
extrn	line_2_cc_buff_ptr:word
extrn	remaining_line_dot_space:word
extrn	A0_exp_mode:byte
extrn	vowels_count:word
extrn	char_dot_table:word
extrn	group_table:byte
extrn	process_table1:word
extrn	process_table2:word
extrn	process_table3:word
extrn	init_str:byte
extrn	cut_sheet_selected:byte
extrn	total_line_spacing:byte
extrn	opt_intra_line_spacing:byte
extrn	def_total_line_spacing:byte
extrn	xmit_buffer:word
extrn	xmit_buff_cnt:word
extrn	xmit_buff_head:word
extrn	printer_number:word
extrn	avail1:word
extrn	avail2:word
extrn	pcb:byte
extrn	dpcb:byte
extrn	pcb_paper_len:word
extrn	pcb_bot_marg:byte
extrn	pcb_left_marg:byte
extrn	pcb_right_marg:byte
extrn	pcb_intl_chr_set:byte
extrn	effective_master_style:byte
extrn	effective_print_style:word
extrn	pcb_just:byte
extrn	in_cmmd_set:word
extrn	last_print_char:byte
extrn	reset_HT_seq:byte

public	curr_print_col
public	right_margin
public	left_margin
public	justify_mode_data
public	last_print_char_group
public	intra_line_spacing
public	inter_line_spacing
public	total_page_space
public	remaining_page_space
public	bottom_margin_space
public	start_master_style
public	start_print_style
public	start_request_print_style
public	effective_request_print_style
public	start_nlq
public	effective_nlq
public	start_sup_sub
public	effective_sup_sub
public	paper_feed_data
public	set_n_180_line_spacing_seq
public	turn_off_underline_seq
public	turn_on_underline_seq

;---------------------- CONTROL CODE PROCESS VARS -------------------

last_print_char_group	dw	GND
curr_print_col		dw	0
intra_line_spacing	db	_DEF_INTRA_LINE_SPACING
inter_line_spacing	db	_DEF_INTER_LINE_SPACING
total_page_space	dw	_DEF_PAGE_SPACE
remaining_page_space	dw	_DEF_PAGE_SPACE
bottom_margin_space	dw	_DEF_BOTTOM_MARGIN_SPACE
total_line_dot_space	dw	MAX_LINE_DOT_SPACE

enlarged_mode_for_1_line	db	FALSE

ctrl_code_table		db	BEL,BS,HT,VT,SO,SI_MODE,DC1,DC2,DC3,DC4,CAN
CTRL_CODE_TABLE_COUNT	=	offset $ - offset ctrl_code_table
ctrl_code_routine_table	dw	BEL_prep, BS_prep, HT_prep, VT_prep
			dw	SO_prep, SI_prep, DC1_prep, DC2_prep
			dw	DC3_prep, DC4_prep, CAN_prep, pc_ret


esc_seq_table		db	'45EFGHMPSTWx-!0123#=>O'
			db	EM, ' /<ACJNQUVajklprs'
			db	'BD\$efb', EXPANSION_CHAR,'g_¿wq',SO,SI_MODE,'89'
ESC_SEQ_TABLE_COUNT	=	offset $ - offset esc_seq_table
esc_seq_routine_table	dw	set_italic_mode_prep
			dw	cancel_italic_mode_prep
			dw	set_emphasized_mode_prep
			dw	cancel_emphasized_mode_prep
			dw	set_double_strike_mode_prep
			dw	cancel_double_strike_mode_prep
			dw	set_elite_prep
			dw	set_pica_prep
			dw	select_sup_sub_prep
			dw	cancel_sup_sub_prep
			dw	select_enlarged_mode_prep
			dw	select_nlq_prep
			dw	select_underline_prep
			dw	select_print_mode_prep
			dw	set_1_8_line_spacing_prep
			dw	set_7_72_line_spacing_prep
			dw	set_1_6_line_spacing_prep
			dw	set_n_180_line_spacing_prep
			dw	cancel_MSB_ctrl_prep
			dw	set_MSB_0_prep
			dw	set_MSB_1_prep
			dw	cancel_perf_skip_prep
			dw	set_cut_sheet_feeder_prep
			dw	set_H_dot_space_prep
			dw	set_VFU_channels_prep
			dw	set_return_home_prep
			dw	set_n_60_line_spacing_prep
			dw	set_page_length_prep
			dw	forward_paper_feed_prep
			dw	set_perf_skip_prep
			dw	set_right_margin_prep
			dw	select_print_direction_prep
			dw	set_rep_print_data_prep
			dw	justify_texts_prep
			dw	reverse_paper_feed_prep
			dw	select_type_style_prep
			dw	select_left_margin_prep
			dw	select_proportion_prep
			dw	select_color_prep
			dw	select_printing_speed_prep
			dw	set_VT_position_prep
			dw	set_HT_position_prep
			dw	set_rel_print_pos_prep
			dw	set_abs_print_pos_prep
			dw	set_rel_tab_pos_prep
			dw	set_print_pos_prep
			dw	set_VFU_tab_pos_prep
			dw	reset_expansion_count
			dw	select_15_pitch
			dw	select_double_underscore
			dw	select_table_printing_mode
			dw	select_double_height_mode
			dw	select_character_style
			dw	SO_prep
			dw	SI_prep
			dw	disable_paper_end_detect_prep
			dw	enable_paper_end_detect_prep
			dw	pe_ret

mode_code_table		db	SI_MODE, SO, DC2, DC4
			db	'!MPpWEFGH54'
MODE_CODE_TABLE_COUNT	=	offset $ - offset mode_code_table

;--------------------- print master style bit map --------------
;
;	bit 0	:	elite (12 pitch)
;	bit 1	:	proportional
;	bit 2	:	condensed
;	bit 3	:	emphasized
;	bit 4	:	double-strike
;	bit 5	:	enlarged
;	bit 6	:	italic
;	bit 8	:	underline
;
;-------------------------------------------------------

;--------------- LQ2500 escape sequences ----------------

turn_on_underline_seq	db	3,_ESC,'-',1
turn_off_underline_seq	db	3,_ESC,'-',0

turn_on_superscript_seq	db	3,_ESC,'S',0
turn_on_subscript_seq	db	3,_ESC,'S',1
turn_off_sup_sub_seq	db	2,_ESC,'T'

sup_sub_seq_table	dw	offset turn_on_superscript_seq
			dw	offset turn_on_subscript_seq
			dw	offset turn_off_sup_sub_seq

start_sup_sub		db	SUP_SUB_OFF
effective_sup_sub	db	SUP_SUB_OFF

select_old_nlq_seq	db	3,_ESC,'x'
start_nlq		db	TURN_OFF
select_new_nlq_seq	db	3,_ESC,'x'
effective_nlq		db	TURN_OFF

start_master_style		label	byte
start_print_style		dw	0
start_request_master_style	label	byte
start_request_print_style	dw	0
effective_request_master_style	label	byte
effective_request_print_style	dw	0
				
select_master_style_seq		db	3,_ESC,'!'
master_style			db	0

select_double_strike_seq	db	2,_ESC,'G'
cancel_double_strike_seq	db	2,_ESC,'H'

select_emphasized_seq		db	2,_ESC,'E'
cancel_emphasized_seq		db	2,_ESC,'F'

;select_italic_seq		db	2,_ESC,'4'
;cancel_italic_seq		db	2,_ESC,'5'

set_right_margin_seq		db	3,_ESC,'Q'
right_margin			db	_DEF_RIGHT_MARGIN

init_printer_seq		db	2,_ESC,'@'

select_elite_seq		db	2,_ESC,'M'
select_pica_seq			db	2,_ESC,'P'

select_enlarged_mode_seq	db	3,_ESC,'W'
enlarged_mode_data		db	TURN_OFF

cancel_bottom_margin_seq	db	2,_ESC,'O'
set_bottom_margin_seq		db	3,_ESC,'N'
bottom_margin			db	?

set_page_length_lines_seq	db	3,_ESC,'C'
page_length1			db	?
set_page_length_inches_seq	db	4,_ESC,'C',NUL
page_length2			db	?

select_print_direction_seq	db	3,_ESC,'U'
print_direction			db	BI_DIRECTION

set_left_margin_seq		db	3,_ESC,'l'
left_margin			db	_DEF_LEFT_MARGIN

select_VT_channel_seq		db	3,_ESC,'/'
VT_channel_data			db	?

home_printer_head_seq		db	2,_ESC,'<'

select_justify_mode_seq		db	3,_ESC,'a'
justify_mode_data		db	_DEF_JUSTIFICATION

select_proportional_seq		db	3,_ESC,'p'
proportional_data		db	?

set_VT_seq			db	?,_ESC,'B'
VT_data				db	MAX_VT dup(?), NUL

set_HT_seq			db	?,_ESC,'D'
HT_data				db	MAX_HT dup(?), NUL

set_VT_in_channel_seq		db	?,_ESC,'b'
set_VT_in_channel_data		db	MAX_VT + 1 dup(?), NUL

cancel_MSB_ctrl_seq		db	2,_ESC,'#'
set_MSB_0_seq			db	2,_ESC,'='
set_MSB_1_seq			db	2,_ESC,'>'

set_1_8_line_spacing_seq	db	2,_ESC,'0'
set_1_6_line_spacing_seq	db	2,_ESC,'2'

set_n_180_line_spacing_seq	db	3,_ESC,'3'
line_spacing_data		db	_DEF_LINE_SPACING

perform_n_180_paper_feed_seq	db	3,_ESC,'J'
paper_feed_data			db	_DEF_LINE_SPACING

set_cut_sheet_feeder_seq	db	3,_ESC,EM
cut_sheet_feeder_data		db	CUT_SHEET_OFF

disable_paper_end_detect_seq	db	2,_ESC,'8'
enable_paper_end_detect_seq	db	2,_ESC,'9'
paper_end_detect_disabled	db	FALSE

select_cut_sheet_sz_seq		db	3,_ESC,1dh
cut_sheet_sz_data		db	LETTER_PORTRAIT

cut_sheet_ejection_seq		db	2,_ESC,')'

select_intl_chr_set_seq		db	3,_ESC,'R'
intl_chr_set			db	_DEF_INTL_CHR_SET

;******************************** code section *****************************
;
;***************************************************************************

;------------ PUBLIC ROUTINES -----------------

public	group_determine
public	fix_line_1_UL
public	control_code_process
public	send_ctrl_seq_to_printer
public	cc_process_init
public	make_final_print_mode_prep
public	init_printer_prep
public	init_line_spacing
public	scanner
public	reset_HT
public	check_PCB
public	copy_PCB
public	init_from_PCB
public	dump_xmit_buffer
public	compute_int_line_spacings

extrn	printer:near
extrn	print:near
extrn	init_char_buffer:near
extrn	get_effective_char_size:near
extrn	get_char_dot_table_index:near
extrn	line1:near
extrn	setup_tbl_prn_mode:near
extrn	check_printer_status:near
extrn	set_bypass_mode:near

;********************* CONTROL CODE PROCESS MODULE **********************

;===========================================================================
;
;	send_ctrl_seq_to_printer
;
;	Purpose: Send a control code sequence tp printer
;	Input: DS:BX <-- ptr to control code string, in which the
;			first byte of the string gives the number
;			of bytes of data to follow.
;===========================================================================
send_ctrl_seq_to_printer	proc	near
	push	ax
	push	bx
	push	cx
	mov	cl, [bx]
	xor	ch, ch
	jcxz	sc_ret

sc_send_loop:
	inc	bx
	mov	al, [bx]
	call	printer
	loop	sc_send_loop
sc_ret:
	pop	cx
	pop	bx
	pop	ax
	ret
send_ctrl_seq_to_printer	endp

;===========================================================================
;
;	store_line_0_ctrl_code
;
;	Purpose: Store a byte of control code for top line.
;	input: AL <-- control code to store.
;===========================================================================
store_line_0_ctrl_code	proc	near
	push	bx
	mov	bx, [curr_print_col]
	cmp	[line_0_cc_buff_ptr], CTRL_CODE_BUFF_SZ
	jge	sl0_return
	inc	byte ptr line_0_flag_array[bx]
	mov	bx, [line_0_ctrl_code_buff]
	add	bx, [line_0_cc_buff_ptr]
	mov	byte ptr [bx], al
	inc	[line_0_cc_buff_ptr]

sl0_return:
	pop	bx
	ret
store_line_0_ctrl_code	endp

;===========================================================================
;
;	store_line_1_ctrl_code
;
;	Purpose: Store a byte of control code for middle line.
;	Input:	AL <-- control code to store.
;===========================================================================
store_line_1_ctrl_code	proc	near
	push	bx
	mov	bx, [curr_print_col]
	cmp	[line_1_cc_buff_ptr], CTRL_CODE_BUFF_SZ
	jge	sl1_return
	inc	byte ptr line_1_flag_array[bx]
	mov	bx, [line_1_ctrl_code_buff]
	add	bx, [line_1_cc_buff_ptr]
	mov	byte ptr [bx], al
	inc	[line_1_cc_buff_ptr]

sl1_return:
	pop	bx
	ret
store_line_1_ctrl_code	endp

;===========================================================================
;
;	store_line_2_ctrl_code
;
;	Purpose: Store a byte of control code for bottom line.
;	Input: AL <-- control code to store.
;===========================================================================
store_line_2_ctrl_code	proc	near
	push	bx
	mov	bx, [curr_print_col]
	cmp	[line_2_cc_buff_ptr], CTRL_CODE_BUFF_SZ
	jge	sl2_return
	inc	byte ptr line_2_flag_array[bx]
	mov	bx, [line_2_ctrl_code_buff]
	add	bx, [line_2_cc_buff_ptr]
	mov	byte ptr [bx], al
	inc	[line_2_cc_buff_ptr]

sl2_return:
	pop	bx
	ret
store_line_2_ctrl_code	endp

;===========================================================================
;
;	store_3_lines_ctrl_code
;
;	PURPOSE: Store a byte of control code in all 3
;		control code buffers
;	Input:	AL <-- control code to store.
;===========================================================================
store_3_lines_ctrl_code	proc	near
	call	store_line_0_ctrl_code
	call	store_line_1_ctrl_code
	call	store_line_2_ctrl_code
	ret
store_3_lines_ctrl_code	endp

;===========================================================================
;
;	store_ctrl_code_seq_for_line_0
;
;	Purpose: Store a control code sequence in line 0's
;		control code buffer, so that the change
;		takes effect starting with the next
;		print column.
;	Input: DS:BX <-- ptr to control code string, in which the
;			first byte of the string gives the number
;			of bytes of data to follow.
;===========================================================================
store_ctrl_code_seq_for_line_0	proc	near
	push	bx
	push	cx
	push	di
	push	si

	mov	cl, [bx]		;get data count.
	xor	ch, ch
	inc	bx			;transfer data to buff
	mov	si, bx			;and update counts.
	mov	di, [line_0_ctrl_code_buff]
	add	di, [line_0_cc_buff_ptr]
	add	[line_0_cc_buff_ptr], cx
	cmp	[line_0_cc_buff_ptr], CTRL_CODE_BUFF_SZ
	jge	sc0_return		;skip if not enough room.

	mov	bx, [curr_print_col]	;update flag array.
	add	byte ptr line_0_flag_array[bx], cl
	rep	movsb

sc0_return:
	pop	si
	pop	di
	pop	cx
	pop	bx
	ret
store_ctrl_code_seq_for_line_0	endp

;===========================================================================
;
;	store_ctrl_code_seq_for_line_1
;
;	Purpose: Store a control code sequence in line 1's
;		control code buffer, so that the change
;		takes effect starting with the next
;		print column.
;	Input: DS:BX <-- ptr to control code string, in which the
;			first byte of the string gives the number
;			of bytes of data to follow.
;===========================================================================
store_ctrl_code_seq_for_line_1	proc	near
	push	bx
	push	cx
	push	di
	push	si

	mov	cl, [bx]		;get data count.
	xor	ch, ch
	inc	bx			;transfer data to buff
	mov	si, bx			;and update counts.
	mov	di, [line_1_ctrl_code_buff]
	add	di, [line_1_cc_buff_ptr]
	add	[line_1_cc_buff_ptr], cx
	cmp	[line_1_cc_buff_ptr], CTRL_CODE_BUFF_SZ
	jge	sc1_return		;skip if not enough room.

	mov	bx, [curr_print_col]	;update flag array.
	add	byte ptr line_1_flag_array[bx], cl
	rep	movsb

sc1_return:
	pop	si
	pop	di
	pop	cx
	pop	bx
	ret
store_ctrl_code_seq_for_line_1	endp

;===========================================================================
;
;	store_ctrl_code_seq_for_line_2
;
;	Purpose: Store a control code sequence in line 2's
;		control code buffer, so that the change
;		takes effect starting with the next
;		print column.
;	input: ds:bx <-- ptr to control code string, in which the
;			first byte of the string gives the number
;			of bytes of data to follow.
;===========================================================================
store_ctrl_code_seq_for_line_2	proc	near
	push	bx
	push	cx
	push	di
	push	si

	mov	cl, [bx]		;get data count.
	xor	ch, ch
	inc	bx			;transfer data to buff
	mov	si, bx			;and update counts.
	mov	di, [line_2_ctrl_code_buff]
	add	di, [line_2_cc_buff_ptr]
	add	[line_2_cc_buff_ptr], cx
	cmp	[line_2_cc_buff_ptr], CTRL_CODE_BUFF_SZ
	jge	sc2_return		;skip if not enough room.

	mov	bx, [curr_print_col]	;update flag array.
	add	byte ptr line_2_flag_array[bx], cl
	rep	movsb

sc2_return:
	pop	si
	pop	di
	pop	cx
	pop	bx
	ret
store_ctrl_code_seq_for_line_2	endp

;===========================================================================
;
;	store_ctrl_seq_for_all_3_lines
;
;	Purpose: Store a control code sequence in all 3
;		control code buffers, so that the change
;		takes effect starting with the next
;		print column for each all lines.
;	Input: BX <-- ptr to control code string.
;===========================================================================
store_ctrl_seq_for_all_3_lines	proc	near
	call	store_ctrl_code_seq_for_line_0
	call	store_ctrl_code_seq_for_line_1
	call	store_ctrl_code_seq_for_line_2
	ret
store_ctrl_seq_for_all_3_lines	endp

;============================================================================
;
;	revoke_sup_sub_then_set_mode
;
;	Purpose: A cmmd seq is to be sent to printer. But if superscript
;		or subscript mode is on then it must be revoked temporarily
;		first.
;	Input: BX <-- offset of cmmd string which will set desired mode.
;=============================================================================
revoke_sup_sub_then_set_mode	proc	near
	push	bx
	cmp	[effective_sup_sub], SUP_SUB_OFF
	je	rss_store_code
	push	bx
	mov	bx, offset turn_off_sup_sub_seq
	call	store_ctrl_seq_for_all_3_lines
	pop	bx
	call	store_ctrl_seq_for_all_3_lines
	mov	bx, offset turn_on_superscript_seq
	cmp	[effective_sup_sub], SUPERSCRIPT_ON
	je	rss_store_code
	mov	bx, offset turn_on_subscript_seq
rss_store_code:
	call	store_ctrl_seq_for_all_3_lines
	pop	bx
	ret
revoke_sup_sub_then_set_mode	endp

;============================================================================
;
;	revoke_nlq_then_set_mode
;
;	Purpose: A cmmd seq is to be sent to printer. But if NLQ
;		mode is on then it must be revoked temporarily first.
;	Input: BX <-- offset of cmmd string which will set desired mode.
;============================================================================
revoke_nlq_then_set_mode	proc	near
	push	bx
	cmp	[effective_nlq], TURN_ON
	jne	rnt_store_code

	;	nlq is on, must revoke temporary.

	mov	[effective_nlq], TURN_OFF
	push	bx
	mov	bx, offset select_new_nlq_seq
	call	store_ctrl_seq_for_all_3_lines
	pop	bx
	call	store_ctrl_seq_for_all_3_lines
	mov	[effective_nlq], TURN_ON
	mov	bx, offset select_new_nlq_seq

rnt_store_code:
	call	store_ctrl_seq_for_all_3_lines
	pop	bx
	ret
revoke_nlq_then_set_mode	endp

;============================================================================
;
;	get_set_sup_sub_seq
;	Purpose: Return in BX the offset of the command string
;		to set sup/sub mode according to current state
;		given in BL
;	Input : BL <-- 0 get string to turn on superscript
;			 1 get string to turn on subscript
;	        	 2 get string to turn off sup/sub
;	Return: BX <-- offset of desired cmmd string.
;============================================================================
get_set_sup_sub_seq	proc	near
	xor	bh, bh
	shl	bx, 1
	mov	bx, word ptr sup_sub_seq_table[bx]
	ret
get_set_sup_sub_seq	endp

		;================ BEL_prep ====================
		;
		; Purpose: Setup to ring printer's bell.

BEL_prep	proc	near
;		mov	al, BEL
		call	store_line_0_ctrl_code
		ret
BEL_prep	endp

		;=============== BS_prep =====================
		;
		; Purpose: Setup so printer backspace from next print
		;	column

BS_prep	proc	near
;		mov	al, BS
		mov	[last_print_char], NUL
		call	store_3_lines_ctrl_code

		;	update line dot space.

		call	get_effective_char_size		;al <-- char size's code
		call	get_char_dot_table_index	;bx <-- index
		mov	ax, char_dot_table[bx]
		mov	bx, [remaining_line_dot_space]	;save in bx
		add	[remaining_line_dot_space], ax
		mov	ax, [total_line_dot_space]
		cmp	ax, [remaining_line_dot_space]
		jge	BS_prep_ret

		;	if backspacing will causes print head to move
		;	left of the left margin then it will be ignored.

		mov	[remaining_line_dot_space], bx
BS_prep_ret:
		ret
BS_prep	endp

		;================ HT_prep =======================
		;
		; Purpose: Setup so printer tab to next tab stop
		;	from next print column.

HT_prep	proc	near
;		mov	al, HT
		call	store_3_lines_ctrl_code
		mov	[last_print_char], NUL
		ret
HT_prep	endp

		;================ VT_prep ======================
		;
		; Purpose: Setup so printer tab vertically from
		;	next print column.

VT_prep	proc	near
;		mov	al, VT
		call	store_line_1_ctrl_code
		mov	[enlarged_mode_for_1_line], FALSE
		mov	[last_print_char], NUL
		ret
VT_prep	endp

		;=============== SO_prep =======================
		;
		; Purpose: Setup so enlarged mode is on for the rest
		;	of current print line.

SO_prep	proc	near
;		mov	al, SO
		call	store_3_lines_ctrl_code
		mov	[enlarged_mode_for_1_line], TRUE
		
SO_return:
		ret
SO_prep	endp

		;=============== SI_prep =======================
		;
		; Purpose: Setup so condensed mode is on, starting with
		;	next print column.

SI_prep	proc	near
	test	[effective_master_style], CONDENSED_BIT
	jnz	si_store_mode
	or	[effective_request_master_style], CONDENSED_BIT

	;	if nlq or sup/subscript is on this command is ignored.

	cmp	[effective_sup_sub], SUP_SUB_OFF
	jne	SI_store_mode
	or	[effective_master_style], CONDENSED_BIT

	;	elite is also cancelled by this command.

	and	[effective_master_style], not ELITE_BIT
	mov	bx, offset select_pica_seq
	call	store_ctrl_seq_for_all_3_lines

	cmp	[effective_nlq], TURN_ON
	jne	SI_store_mode

	;	nlq on, give priorty to condensed. turn off nlq.

	mov	[effective_nlq], TURN_OFF
	and	[effective_print_style], not NLQ_BIT
	mov	bx, offset select_new_nlq_seq
	call	store_ctrl_seq_for_all_3_lines
si_store_mode:
	mov	al, SI_MODE
	call	store_3_lines_ctrl_code
	ret
SI_prep	endp

		;================ DC1_prep ==========================
		;
		; Purpose: Select printer, ie., get printer on-line.

DC1_prep	proc	near
;		mov	al, DC1
		call	store_line_0_ctrl_code
		ret
DC1_prep	endp

		;================ DC2_prep ==========================
		;
		; Purpose: Setup so condensed mode is cancelled, effective
		;	starting from next print column.

DC2_prep	proc	near
;	mov	al, DC2
	call	store_3_lines_ctrl_code
	and	[effective_request_master_style], not CONDENSED_BIT
	test	[effective_master_style], CONDENSED_BIT
	jz	DC2_ret
	and	[effective_master_style], not CONDENSED_BIT

	;	restore elite if was preempted by condensed.

	test	[effective_request_master_style], ELITE_BIT
	jz	DC2_check_nlq
	call	set_elite_prep
	
DC2_check_nlq:
	;	condensed is on so neither NLQ nor sup/sub is on.

	test	[effective_request_print_style], NLQ_BIT
	jz	DC2_ret
	or	[effective_print_style], NLQ_BIT
	mov	[effective_nlq], TURN_ON	;nlq was preempted by
	mov	bx, offset select_new_nlq_seq	;condensed. Now restore.
	call	store_ctrl_seq_for_all_3_lines

DC2_ret:
	ret
DC2_prep	endp

		;============= DC3_prep ============================
		;
		; Purpose: Setup so printer is deselected next (off-line).

DC3_prep	proc	near
;		mov	al, DC3
		call	store_line_2_ctrl_code
		ret
DC3_prep	endp

		;================= DC4_prep =========================
		;
		; Purpose: Setup so auto (one line) enlarged mode is
		;	cancelled starting with the next print column.

DC4_prep	proc	near
;		mov	al, DC4
		call	store_3_lines_ctrl_code
		mov	[enlarged_mode_for_1_line], FALSE
DC4_return:	
		ret
DC4_prep	endp

		;================= CAN_prep ===========================
		;
		; Purpose: Setup so all data preceding the CAN code is
		;	deleted

CAN_prep	proc	near
		call	init_char_buffer
		call	cc_process_init
		ret
CAN_prep	endp

		;============== set_italic_mode ============ ESC '4'
		;
		; Purpose: Setup so that italic mode is turned on starting
		;	with the next print_column. Then setup so that
		;	top and bottom lines' printing are shifted forward
		;	and backward, respectively, one column for better
		;	output appearance.
		;	**** Not able to supported, no font avail.

set_italic_mode_prep	proc	near
sit_return:	ret
set_italic_mode_prep	endp

		;================== cancel_italic_prep ========= ESC '5'
		;
		; Purpose: Setup so that italic mode is turned off starting
		;	with the next print_column. Then setup so that
		;	top and bottom lines' printing are reshifted backward
		;	and forward, respectively, if they were adjusted
		;	previously.
		;	**** Not able to supported, no font avail.

cancel_italic_mode_prep	proc	near
cit_return:	ret
cancel_italic_mode_prep	endp

		;============ set_emphasized_mode_prep ====== ESC 'E'
		;
		; Purpose: Setup so that emphasized mode is on starting
		;	with next print column.
		;	This command cancel double-strike mode if on.

set_emphasized_mode_prep	proc	near
	or	[effective_request_master_style], EMPHASIZED_BIT
	lea	bx, select_emphasized_seq
	test	[effective_master_style], EMPHASIZED_BIT
	jnz	sem_store_code
	or	[effective_master_style], EMPHASIZED_BIT
	and	[effective_master_style], not DOUBLE_STRIKE_BIT
	call	revoke_sup_sub_then_set_mode
	ret

sem_store_code:
	call	store_ctrl_seq_for_all_3_lines
	ret	
set_emphasized_mode_prep	endp

		;============ cancel_emphasized_mode_prep ====== ESC 'F'
		;
		; Purpose: Setup so that emphasized mode is off starting
		;	with next print column.

cancel_emphasized_mode_prep	proc	near
	and	[effective_request_master_style], not EMPHASIZED_BIT
	lea	bx, cancel_emphasized_seq
	test	[effective_master_style], EMPHASIZED_BIT
	jz	cem_store_code
	and	[effective_master_style], not EMPHASIZED_BIT

	;	if double-strike was cancelled by emphasized then
	;	restore it at this time. This will cancel emphasized also.

	test	[effective_request_master_style], DOUBLE_STRIKE_BIT
	jz	cem_cancel
	call	set_double_strike_mode_prep
	ret

cem_cancel:
	call	revoke_sup_sub_then_set_mode
	ret

cem_store_code:
	call	store_ctrl_seq_for_all_3_lines
	ret
cancel_emphasized_mode_prep	endp

		;=========== set_double_strike_mode_prep ======= ESC 'G'
		;
		; Purpose: Setup so that double-strike mode is on
		;	starting with the next print column.
		;	This command will cancel emphasized mode if on.

set_double_strike_mode_prep	proc	near
	or	[effective_request_master_style], DOUBLE_STRIKE_BIT
	lea	bx, select_double_strike_seq
	test	[effective_master_style], DOUBLE_STRIKE_BIT
	jnz	sds_store_code
	or	[effective_master_style], DOUBLE_STRIKE_BIT
	and	[effective_master_style], not EMPHASIZED_BIT
	cmp	[effective_sup_sub], SUP_SUB_OFF
	je	sds_check_nlq
	call	revoke_sup_sub_then_set_mode
	ret

sds_check_nlq:
	call	revoke_nlq_then_set_mode
	ret

sds_store_code:
	call	store_ctrl_seq_for_all_3_lines
	ret	
set_double_strike_mode_prep	endp

		;========= cancel_double_strike_mode_prep ====== ESC 'H'
		;
		; Purpose: Setup so that double-strike mode is off
		;	starting with the next print column.

cancel_double_strike_mode_prep	proc	near
	and	[effective_request_master_style], not DOUBLE_STRIKE_BIT
	lea	bx, cancel_double_strike_seq
	test	[effective_master_style], DOUBLE_STRIKE_BIT
	jz	cds_store_code
	and	[effective_master_style], not DOUBLE_STRIKE_BIT

	;	if emphasized mode was cancalled by this mode then restore
	;	it at this time. This will cancel double-strike also.

	test	[effective_request_master_style], EMPHASIZED_BIT
	jz	cds_cancel
	call	set_emphasized_mode_prep
	ret

cds_cancel:
	cmp	[effective_sup_sub], SUP_SUB_OFF
	je	cds_check_nlq
	call	revoke_sup_sub_then_set_mode
	ret

cds_check_nlq:
	call	revoke_nlq_then_set_mode
	ret

cds_store_code:
	call	store_ctrl_seq_for_all_3_lines
	ret
cancel_double_strike_mode_prep	endp

		;============== set_elite_prep =========== ESC 'M'
		;
		; Purpose: Setup so printer switches to 12-pitch printing
		;	mode starting with the next print column.

set_elite_prep	proc	near
	;	this command is ignored when condensed or
	;	sup/subscript is on. So either must be
	;	temporary turn off first. Condensed also preempt elite.

	or	[effective_request_master_style], ELITE_BIT
	lea	bx, select_elite_seq
	test	[effective_master_style], ELITE_BIT
	jnz	sel_store_code
	test	[effective_master_style], CONDENSED_BIT
	jnz	sel_store_code
	or	[effective_master_style], ELITE_BIT
	call	revoke_sup_sub_then_set_mode
	ret

sel_store_code:
	call	store_ctrl_seq_for_all_3_lines
	ret
set_elite_prep	endp

		;============ set_pica_prep ============= ESC 'P'
		;
		; Purpose: Setup so printer switches to 10-pitch print
		;	mode starting with the next print column.

set_pica_prep	proc	near
	;	this command is ignored when condensed or
	;	sup/subscript in on.

	and	[effective_request_master_style], not ELITE_BIT
	lea	bx, select_pica_seq
	test	[effective_master_style], ELITE_BIT
	jz	spi_store_code
	and	[effective_master_style], not ELITE_BIT
	call	revoke_sup_sub_then_set_mode
	ret

spi_store_code:
	call	store_ctrl_seq_for_all_3_lines
	ret
set_pica_prep	endp

		;============= select_15_pitch =============== ESC 'g'
		;
		; Purpose: Setup so printer switches to 15-pitch printing
		;	mode starting with the next print column.
		;	Note: 15-pitch cancels 10-pitch and 12-pitch
		;		and preempts condensed.
		;	***** Not avail for BP-5420AI *****

select_15_pitch	proc	near
		ret
select_15_pitch	endp

		;============== select_sup_sub_prep ========= ESC 'S' n
		;
		; Purpose: Setup so either superscript or subscript
		;	mode is on starting with the next print column.
		; INPUT: DS:SI <-- 0 select superscript
		;		   1 select subscript.
		; OUTPUT:   SI <-- incremented.

select_sup_sub_prep	proc	near
	;	this command is ignored when condensed is on.

	lodsb
	and	al, ON_OFF_MASK
	mov	bl, al
	call	get_set_sup_sub_seq
sss_check_curr_status:
	and	[effective_print_style], not SUBSCRIPT_BIT
	or	[effective_print_style], SUPERSCRIPT_BIT
	cmp	al, SUPERSCRIPT_ON
	je	sss_1
	and	[effective_print_style], not SUPERSCRIPT_BIT
	or	[effective_print_style], SUBSCRIPT_BIT
sss_1:
	cmp	[effective_sup_sub], SUP_SUB_OFF
	mov	[effective_sup_sub], al
	jne	sss_store_code
	test	[effective_master_style], CONDENSED_BIT
	jz	sss_check_nlq

	;	condensed in on, priority is given to sup/sub.
	;	condensed is turn off.

	and	[effective_master_style], not CONDENSED_BIT
	mov	al, DC2
	call	store_3_lines_ctrl_code

	;	restore elite also if was preempted by condensed.

	test	[effective_request_master_style], ELITE_BIT
	jz	sss_store_code
	push	bx
	call	set_elite_prep
	pop	bx
	jmp	sss_store_code

sss_check_nlq:
	cmp	[effective_nlq], TURN_OFF
	je	sss_store_code

	;	nlq is on, give priority to sup/sub.

	mov	[effective_nlq], TURN_OFF
	and	[effective_print_style], not NLQ_BIT
	push	bx
	mov	bx, offset select_new_nlq_seq
	call	store_ctrl_seq_for_all_3_lines
	pop	bx

sss_store_code:
	call	store_ctrl_seq_for_all_3_lines
	ret
select_sup_sub_prep	endp

		;============= cancel_sup_sub_prep ========= ESC 'T'
		;
		; Purpose: Setup so that superscript and subscript modes
		;	are off starting with the next print column.

cancel_sup_sub_prep	proc	near
	mov	bx, offset turn_off_sup_sub_seq
	call	store_ctrl_seq_for_all_3_lines
	cmp	[effective_sup_sub], SUP_SUB_OFF
	je	css_ret
	mov	[effective_sup_sub], SUP_SUB_OFF
	and	[effective_print_style], not (SUBSCRIPT_BIT + SUPERSCRIPT_BIT)

	;	while sup/sub is on, request for nlq or condensed
	;	mode cannot become effective so is only noted.
	;	Now make it effective.

	test	[effective_request_master_style], CONDENSED_BIT
	jz	css_check_nlq
	call	SI_prep
	ret

css_check_nlq:
	test	[effective_request_print_style], NLQ_BIT
	jz	css_ret
	mov	[effective_nlq], TURN_ON
	or	[effective_print_style], NLQ_BIT
	mov	bx, offset select_new_nlq_seq
	call	store_ctrl_seq_for_all_3_lines
css_ret:
	ret
cancel_sup_sub_prep	endp

		;=========== select_enlarged_mode_prep ====== ESC 'W' n
		;
		; Purpose: Setup so enlarged mode is turned on or off
		;	starting with the next print column.
		; INPUT: DS:SI <-- PTR TO DATA BYTE WHICH INDICATES
		;	ON/OFF SETTING.
		; OUTPUT: SI <-- INCREMENTED.

select_enlarged_mode_prep	proc	near
		lodsb
		and	al, ON_OFF_MASK
		mov	[enlarged_mode_data], al
		lea	bx, select_enlarged_mode_seq
		call	store_ctrl_seq_for_all_3_lines
		cmp	al, TURN_ON
		jne	se_off
		or	[effective_master_style], ENLARGED_BIT
		ret

se_off:
		and	[effective_master_style], not ENLARGED_BIT
		mov	[enlarged_mode_for_1_line], FALSE
se_return:
		ret
select_enlarged_mode_prep	endp

		;========== select_nlq_prep =========== ESC 'x' n
		;
		; Purpose: Setup so printer switches to NLQ or DRAFT mode
		;	starting with next print column.
		; INPUT: DS:SI <-- PTR TO DATA BYTE WHICH INDICATE THE
		;			DESIRED MODE.
		; OUTPUT: SI <-- INCREMENTED.

select_nlq_prep	proc	near
	;	this command is ignored when condensed or
	;	sup/subscript is on.

	lodsb
	and	al, ON_OFF_MASK
	mov	ah, [effective_nlq]	;save old status
	mov	[effective_nlq], al
	mov	bx, offset select_new_nlq_seq
	call	store_ctrl_seq_for_all_3_lines

	;	update request master style.

	cmp	al, TURN_ON
	je	sn_on
	and	[effective_request_print_style], not NLQ_BIT
	and	[effective_print_style], not NLQ_BIT
	ret
sn_on:
	or	[effective_request_print_style], NLQ_BIT
	test	[effective_master_style], CONDENSED_BIT
	jnz	sn_command_ignore
	cmp	[effective_sup_sub], SUP_SUB_OFF
	jne	sn_command_ignore
	or	[effective_print_style], NLQ_BIT
	ret

sn_command_ignore:
	mov	[effective_nlq], ah
	ret
select_nlq_prep	endp

		;=========== select_underline_prep ======== ESC '-' n
		;
		; Purpose: Setup so that underline mode is turned on or off
		;	starting with the next print column. (for middle
		;	line only.)
		; INPUT: DS:SI <-- PTR TO DATA BYTE WHICH INDICATE ON/OFF
		;		SETTING.
		; OUTPUT: SI <-- INCREMENTED.

select_underline_prep	proc	near
		lodsb
		and	al, ON_OFF_MASK
		cmp	al, TURN_OFF
		je	su_turn_off_UL
		or	[effective_master_style], UNDERLINE_BIT
		mov	bx, offset turn_on_underline_seq

		;	if DU mode is on then no need to turn on underline
		;	again.

		test	[effective_print_style], DOUBLE_UNDERSCORE_BIT
		jz	su_store_code
		ret

su_turn_off_UL:
		and	[effective_master_style], not UNDERLINE_BIT
		mov	bx, offset turn_off_underline_seq

		;	can not turn off underline yet if DU mode is on.

		test	[effective_print_style], DOUBLE_UNDERSCORE_BIT
		jnz	su_ret

su_store_code:	call	store_ctrl_code_seq_for_line_1
su_ret:		ret
select_underline_prep	endp

		;============= select_double_underscore ====== ESC '_' n
		;
		; Purpose: Setup so that double underscore is turned on or off
		;	starting with the next print column. (for middle
		;	line only.)
		;	if n is even then turn on, otherwise off.
		; INPUT: DS:SI <-- PTR TO DATA BYTE WHICH INDICATE ON/OFF
		;		SETTING.
		; OUTPUT: SI <-- INCREMENTED.
		; Note: Double-underscore mode will be simulate by
		;	1) turning on underline mode for the intervals that
		;	double-underscore is on for line 1.
		;	2) print line 0
		;	3) print line 1
		;	4) replace all texts in line 1 with blank then after
		;	feeding paper slightly print line 1 again (care must
		;	be taken so that underline mode for the interval not
		;	inside double-underscore intervals are turned off and
		;	all other modes remain the same.)
		;	5)print line 2 after feeding intra-line spacing amount
		;	minus the amount fed in 4).

select_double_underscore	proc	near
		lodsb
		and	al, ON_OFF_MASK
		cmp	al, TURN_OFF
		je	sd_turn_off
		or	[effective_print_style], DOUBLE_UNDERSCORE_BIT
		mov	bx, offset turn_on_underline_seq
		call	store_ctrl_code_seq_for_line_1
		ret

sd_turn_off:	and	[effective_print_style], not DOUBLE_UNDERSCORE_BIT
		mov	bx, offset turn_off_underline_seq
		call	store_ctrl_code_seq_for_line_1
		test	[effective_print_style], UNDERLINE_BIT
		jz	sd_ret
		mov	bx, offset turn_on_underline_seq
		call	store_ctrl_code_seq_for_line_1
sd_ret:
		ret
select_double_underscore	endp

;============================================================================
;
;	Select_character_style					ESC 'q' n
;
;	**** Not avail for BP-5420AI ****
;============================================================================
select_character_style	proc	near
	lodsb
	ret
select_character_style	endp

		;============= cancel_MSB_ctrl_prep ========= ESC '#'
		;
		; Purpose: Setup so the setting of the eight data bit, as
		;	set by ESC '>' or ESC '=' is cancelled.

cancel_MSB_ctrl_prep	proc	near
		mov	bx, offset cancel_MSB_ctrl_seq
		call	store_ctrl_code_seq_for_line_0
		ret
cancel_MSB_ctrl_prep	endp

		;============ set_MSB_0_prep ============= ESC '='
		;
		; Purpose: Setup so the eight bit of all incoming data
		;	is set to 0.

set_MSB_0_prep	proc	near
		mov	bx, offset set_MSB_0_seq
		call	store_ctrl_code_seq_for_line_0
		ret
set_MSB_0_prep	endp

		;============ set_MSB_1_prep ============ ESC '>'
		;
		; Purpose: Setup so the eight bit of all incoming data
		;	is set to 1.

set_MSB_1_prep	proc	near
		mov	bx, offset set_MSB_1_seq
		call	store_ctrl_code_seq_for_line_0
		ret
set_MSB_1_prep	endp

		;========= set_1_8_line_spacing_prep ========= ESC '0'
		;
		; Purpose: Set line spacing to 1/8 of an inch for future
		;	line feed commands.

set_1_8_line_spacing_prep	proc	near
		mov	al, 22			;1/8 = 22.5/180 inch
		call	compute_and_store_line_spacing
		mov	bx, offset set_1_8_line_spacing_seq
		call	store_ctrl_code_seq_for_line_0
		ret
set_1_8_line_spacing_prep	endp

		;========= set_7_72_line_spacing_prep ========= ESC '1'
		;
		; Purpose: Set line spacing to 7/72 of an inch for future
		;	line feed commands.
		;
		;	********** not avail for BP-5420AI *********

set_7_72_line_spacing_prep	proc	near
		mov	al, 17
		mov	[line_spacing_data], al
		call	compute_and_store_line_spacing
		mov	bx, offset set_n_180_line_spacing_seq
		call	store_ctrl_code_seq_for_line_0		
		ret
set_7_72_line_spacing_prep	endp

		;=========== set_1_6_line_spacing_prep ======== ESC '2'
		;
		; Purpose: Set line spacing to 1/6 of an inch for future
		;	line feed commands.

set_1_6_line_spacing_prep	proc	near
		mov	al, 30
		call	compute_and_store_line_spacing
		mov	bx, offset set_1_6_line_spacing_seq
		call	store_ctrl_code_seq_for_line_0
		ret
set_1_6_line_spacing_prep	endp

;===========================================================================
;
;	Compute_int_line_spacings
;
;	Purpose: Compute intra-line and inter-line spacing values.
;	Input:	AL <-- total line spacing value
;		AH <-- optimal intra-line spacing value
;===========================================================================
compute_int_line_spacings	proc	near
	push	ax
	push	bx
	mov	bl, ah
	xor	ah, ah
	xor	bh, bh
	shl	bx, 1
	cmp	ax, bx
	jle	ci_line_space_too_close

	sub	ax, bx
	shr	bx, 1
	mov	[intra_line_spacing], bl
	mov	[inter_line_spacing], al
	jmp	ci_ret

ci_line_space_too_close:	;assign 1/2 to intra-line spacing
	mov	ah, al		;and remainder to inter-line.
	shr	ah, 1
	mov	[intra_line_spacing], ah
	shl	ah, 1
	sub	al, ah
	mov	[inter_line_spacing], al
ci_ret:
	pop	bx
	pop	ax
	ret
compute_int_line_spacings	endp

;===========================================================================
;
;	compute_and_store_line_spacing
;
;	Purpose: Given a value of line spacing, compute suitable
;		inter and intra-line spacing, then store the results
;		for future usages.
;	INPUT: AL <-- LINE SPACING DESIRED (N/180 OF AN INCH)
;===========================================================================
compute_and_store_line_spacing	proc	near
	push	ax
	mov	[total_line_spacing], al
	mov	ah, [opt_intra_line_spacing]
	call	compute_int_line_spacings
	pop	ax
	ret
compute_and_store_line_spacing	endp

		;========== set_n_180_line_spacing_prep ======= ESC '3' n
		;
		; Purpose: Set line spacing to n/180 of an inch for future
		;	line feed commands.
		; INPUT: DS:SI <-- PTR TO BYTE CONTAINING N

set_n_180_line_spacing_prep	proc	near
		lodsb
		mov	[line_spacing_data], al
		mov	bx, offset set_n_180_line_spacing_seq
		call	store_ctrl_code_seq_for_line_0
		call	compute_and_store_line_spacing
		ret
set_n_180_line_spacing_prep	endp

		;========== set_n_60_line_spacing_prep ======== ESC 'A' n
		;
		; Purpose: Set line spacing to n/60 of an inch for future
		;	line feed commands.
		; INPUT: DS:SI <-- PTR TO BYTE CONTAINING N.

set_n_60_line_spacing_prep	proc	near
		lodsb
		mov	cl, 3
		mul	cl
		mov	[line_spacing_data], al
		mov	bx, offset set_n_180_line_spacing_seq
		call	store_ctrl_code_seq_for_line_0
		call	compute_and_store_line_spacing
		ret
set_n_60_line_spacing_prep	endp

		;============= disable_paper_end_detect_prep ===== ESC '8'
		;
		; Purpose: Setup so paper end detection is off.
		;

disable_paper_end_detect_prep	proc	near
		mov	bx, offset disable_paper_end_detect_seq
		call	store_ctrl_code_seq_for_line_0
		mov	[paper_end_detect_disabled], TRUE
		ret
disable_paper_end_detect_prep	endp

		;============ enable_paper_end_detection_prep ===== ESC '9'
		;
		; Purpose: Setup so paper end detection is on.
		;

enable_paper_end_detect_prep	proc	near
		mov	bx, offset enable_paper_end_detect_seq
		call	store_ctrl_code_seq_for_line_0
		mov	[paper_end_detect_disabled], FALSE
		ret
enable_paper_end_detect_prep	endp

;===========================================================================
;
;	Add_to_xmit_buff
;
;	Purpose: Append a ctrl code string to transmit buffer
;	Input:	DS:SI <-- ptr to src string.
;			  The first byte of the string contains its length.
;		Note: If there is not enough room in transmit buffer for string
;		      then no action will be performed.
;	Return:	None.
;===========================================================================
add_to_xmit_buff	proc	near
	push	ax
	push	cx
	push	di
	push	si
	push	es

	mov	cl, [si]
	xor	ch, ch
	jcxz	ax_ret
	mov	di, [xmit_buffer]
	mov	ax, [xmit_buff_cnt]
	add	di, [xmit_buff_cnt]
	add	ax, cx
	cmp	ax, XMIT_BUFF_SZ
	ja	ax_ret
	mov	[xmit_buff_cnt], ax
	push	cs
	pop	es
	cld
	inc	si
	rep	movsb
ax_ret:
	pop	es
	pop	si
	pop	di
	pop	cx
	pop	ax
	ret
add_to_xmit_buff	endp

;===========================================================================
;
;	Add_to_byte_xmit_buff
;
;	Purpose: Append a byte to transmit buffer
;	Input:	AL <-- data byte
;		Note: If there is not enough room in transmit buffer for string
;		      then no action will be performed.
;	Return:	None.
;===========================================================================
add_byte_to_xmit_buff	proc	near
	push	di
	cmp	[xmit_buff_cnt], XMIT_BUFF_SZ
	jae	abx_ret
	mov	di, [xmit_buffer]
	add	di, [xmit_buff_cnt]
	inc	[xmit_buff_cnt]
	mov	[di], al
abx_ret:
	pop	di
	ret
add_byte_to_xmit_buff	endp

;===========================================================================
;
;	Dump_xmit_buffer
;
;	Purpose: Send contents in transmit buffer to printer.
;		 If printer is not on-line and ready then skip transmission.
;	Return:	CN <-- all ok
;		CY <-- printer not ready.
;===========================================================================
dump_xmit_buffer	proc	near
	push	ax
	push	cx
	push	dx
	push	si
	push	ds

	push	cs
	pop	ds
	mov	cx, [xmit_buff_cnt]
	jcxz	dx_ret0
	mov	dx, [printer_number]
	call	check_printer_status
	jc	dx_ret
	mov	si, [xmit_buff_head]
	cld
dx_1:
	lodsb
	call	print
	jc	dx_ret
	dec	[xmit_buff_cnt]
	inc	[xmit_buff_head]
	loop	dx_1
	mov	[xmit_buff_cnt], 0
	mov	cx, [xmit_buffer]
	mov	[xmit_buff_head], cx
dx_ret0:
	clc
dx_ret:
	pop	ds
	pop	si
	pop	dx
	pop	cx
	pop	ax
	ret
dump_xmit_buffer	endp

;===========================================================================
;
;	Reset_HT
;
;	Purpose: Set horizontal tabs at interval of 8 PICA characters.
;===========================================================================
reset_HT	proc	near
	push	ax
	push	si
	mov	[master_style], 0		;reset print mode to 10 CPI
	lea	si, select_master_style_seq
	call	add_to_xmit_buff
	push	si
	lea	si, reset_HT_seq
	call	add_to_xmit_buff
	pop	si				;restore mode
	mov	ax, [effective_print_style]
	and	al, not UNDERLINE_BIT
	mov	[master_style], al
	call	add_to_xmit_buff
	cmp	[enlarged_mode_for_1_line], TRUE
	jne	rh_2
	mov	al, SO
	call	add_byte_to_xmit_buff
rh_2:
	call	dump_xmit_buffer
	pop	si
	pop	ax
	ret
reset_HT	endp

;===========================================================================
;
;	check_PCB
;
;	Purpose: Check values in a source PCB for validity.
;	Input:	DS:SI <-- ptr to src PCB
;	Return:	CN <-- all ok
;		CY <-- invalid value(s) found in src PCB
;===========================================================================
check_PCB	proc	near
	push	ax
	cmp	[si].p_cut_sheet, YES
	ja	cp_err_jmp
	cmp	[si].p_orientation, _LANDSCAPE
	ja	cp_err
	cmp	byte ptr [si].p_paper_len, 0
	je	cp_1
	cmp	byte ptr [si].p_paper_len, MAX_PAGE_LENGTH_LINES
	jbe	cp_2
cp_err_jmp:
	jmp	cp_err
cp_1:
	cmp	byte ptr [si].p_paper_len + 2, MAX_PAGE_LENGTH_INCHES
	ja	cp_err
	cmp	byte ptr [si].p_paper_len + 2, 0
	je	cp_err
cp_2:
	cmp	[si].p_paper_sz, _LG
	ja	cp_err
	cmp	[si].p_bot_marg, MAX_BOTTOM_MARGIN
	ja	cp_err
	cmp	[si].p_left_marg, MAX_LEFT_MARGIN
	ja	cp_err
	cmp	[si].p_right_marg, _DEF_RIGHT_MARGIN
	ja	cp_err
	mov	al, [si].p_left_marg
	add	al, 2
	cmp	al, [si].p_right_marg
	ja	cp_err
	cmp	[si].p_line_spc, 0
	je	cp_err
	cmp	[si].p_int_line_spc, 0
	je	cp_err
	cmp	[si].p_just, FULL_JUSTIFICATION
	ja	cp_err
	cmp	[si].p_tbl_prn, 2
	ja	cp_err
	cmp	[si].p_bypass, ON
	ja	cp_err
	cmp	[si].p_pos_adj, ON
	ja	cp_err
	cmp	[si].p_sec_pos_adj, ON
	ja	cp_err
	cmp	[si].p_a0_exp, _A0_EXP_MODE_2
	ja	cp_err
	cmp	[si].p_check_blank, ON
	ja	cp_err
	cmp	[si].p_status_check, ON
	ja	cp_err
	clc
	pop	ax
	ret
cp_err:
	stc
	pop	ax
	ret
check_PCB	endp

;===========================================================================
;
;	copy_PCB
;
;	Purpose: Copy values in a source PCB into destination PCB.
;		Only selected values are copied.
;	Input:	DS:SI <-- ptr to src PCB
;		ES:DI <-- ptr to dst PCB
;	Return: None
;===========================================================================
copy_PCB	proc	near
	push	ax
	mov	al, [si].p_cut_sheet
	mov	es:[di].p_cut_sheet, al
	mov	al, [si].p_orientation
	mov	es:[di].p_orientation, al
	mov	ax, [si].p_paper_len
	mov	es:[di].p_paper_len, ax
	mov	al, [si].p_paper_sz
	mov	es:[di].p_paper_sz, al
	mov	al, [si].p_bot_marg
	mov	es:[di].p_bot_marg, al
	mov	al, [si].p_left_marg
	mov	es:[di].p_left_marg, al
	mov	al, [si].p_right_marg
	mov	es:[di].p_right_marg, al
	mov	al, [si].p_line_spc
	mov	es:[di].p_line_spc, al
	mov	al, [si].p_int_line_spc
	mov	es:[di].p_int_line_spc, al
	mov	al, [si].p_font
	mov	es:[di].p_font, al
	mov	al, [si].p_chr_tbl
	mov	es:[di].p_chr_tbl, al
	mov	al, [si].p_intl_chr_set
	mov	es:[di].p_intl_chr_set, al
	mov	ax, [si].p_style
	mov	es:[di].p_style, ax
	mov	al, [si].p_color
	mov	es:[di].p_color, al
	mov	al, [si].p_chr_style
	mov	es:[di].p_chr_style, al
	mov	al, [si].p_just
	mov	es:[di].p_just, al
	mov	al, [si].p_tbl_prn
	mov	es:[di].p_tbl_prn, al
	mov	al, [si].p_bypass
	mov	es:[di].p_bypass, al
	mov	al, [si].p_pos_adj
	mov	es:[di].p_pos_adj, al
	mov	al, [si].p_sec_pos_adj
	mov	es:[di].p_sec_pos_adj, al
	mov	al, [si].p_a0_exp
	mov	es:[di].p_a0_exp, al

;	mov	al, [si].p_check_blank
;	mov	es:[di].p_check_blank, al
;	mov	al, [si].p_chk_blk_cnt
;	mov	es:[di].p_chk_blk_cnt, al
;	mov	ax, word ptr [si].p_chk_spe_ptr
;	mov	word ptr es:[di].p_chk_spe_ptr, ax
;	mov	ax, word ptr [si].p_chk_spe_ptr + 2
;	mov	word ptr es:[di].p_chk_spe_ptr + 2, ax
;	mov	al, [si].p_mask_spc_tbl
;	mov	es:[di].p_mask_spc_tbl, al

	mov	al, [si].p_status_check
	mov	es:[di].p_status_check, al

	mov	al, [si].p_dlfont
	mov	es:[di].p_dlfont,al
	mov	al, [si].p_cg_code
	mov	es:[di].p_cg_code,al

	pop	ax
	ret
copy_PCB	endp

;===========================================================================
;
;	Init_from_PCB
;
;	Purpose: Initialize printer to match values set in driver's PCB.
;		Any previous data remaining in buffers will be discarded.
;	Input:	DS:SI <-- ptr to driver's PCB.
;===========================================================================
init_from_PCB	proc	near
	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	push	si

	mov	di, si			;save ptr to PCB

	;	Clear buffers.

	call	init_char_buffer	;Clear line buffers
	mov	[main_char_ptr], 0
	mov	[vowels_count], 0
	call	cc_process_init2	;Clear flag arrays and ctrl code buffers
	mov	[xmit_buff_cnt], 0	;Clear transmit buffer.
	mov	ax, [xmit_buffer]
	mov	[xmit_buff_head], ax

	lea	si, init_printer_seq
	call	add_to_xmit_buff
	lea	si, init_str
	call	add_to_xmit_buff

	mov	[cut_sheet_feeder_data], CUT_SHEET_ON
	cmp	[di].p_cut_sheet, YES
	je	if_1
	mov	[cut_sheet_feeder_data], CUT_SHEET_OFF
if_1:
	lea	si, set_cut_sheet_feeder_seq
	call	add_to_xmit_buff

	mov	al, [di].p_line_spc
	mov	[line_spacing_data], al
	call	compute_and_store_line_spacing
	lea	si, set_n_180_line_spacing_seq
	call	add_to_xmit_buff
	
	lea	si, [di].p_paper_len
	call	set_page_length_prep
	lea	si, set_page_length_inches_seq
	cmp	byte ptr [di].p_paper_len, NUL
	je	if_2
	lea	si, set_page_length_lines_seq
if_2:
	call	add_to_xmit_buff

	cmp	[di].p_bot_marg, 0
	ja	if_3
	call	cancel_perf_skip_prep
	lea	si, cancel_bottom_margin_seq
	call	add_to_xmit_buff
	jmp	if_4
if_3:
	lea	si, [di].p_bot_marg
	call	set_perf_skip_prep
	lea	si, set_bottom_margin_seq
	call	add_to_xmit_buff

if_4:
	mov	[master_style], 0
	lea	si, select_master_style_seq
	call	add_to_xmit_buff
	mov	al, [di].p_left_marg
	mov	[left_margin], al
	lea	si, set_left_margin_seq
	call	add_to_xmit_buff

	mov	al, [di].p_right_marg
	mov	ah, al
	cmp	al, _DEF_RIGHT_MARGIN
	jae	if_5
	inc	al
if_5:	mov	[right_margin], al
	lea	si, set_right_margin_seq
	call	add_to_xmit_buff
	mov	[right_margin], ah
	call	calc_line_dot_space

if_7:	mov	al, [di].p_intl_chr_set
	mov	[intl_chr_set], al
	cmp	al, 0
	je	if_8
	lea	si, select_intl_chr_set_seq
	call	add_to_xmit_buff

if_8:	mov	al, [di].p_just
	mov	[justify_mode_data], al

	mov	al, [di].p_tbl_prn
	call	setup_tbl_prn_mode

	mov	ax, [di].p_style
	and	ax, [avail2]
	mov	bx, ax
	and	bx, ELITE_BIT + CONDENSED_BIT + EMPHASIZED_BIT + DOUBLE_STRIKE_BIT + NLQ_BIT
	mov	[effective_request_print_style], bx

	;	if sup/sub requested then condensed + nlq is preempted.

	test	ax, SUPERSCRIPT_BIT + SUBSCRIPT_BIT
	jz	if_9
	and	ax, not (NLQ_BIT + CONDENSED_BIT)
if_9:
	;	if condensed is requested then nlq and elite is preempted.

	test	ax, CONDENSED_BIT
	jz	if_9_1
	and	ax, not (NLQ_BIT + ELITE_BIT)

if_9_1:
	;	if both emphasized and double-strike are requested
	;	give priority to emphasized.

	test	ax, EMPHASIZED_BIT
	jz	if_10
	and	ax, not DOUBLE_STRIKE_BIT
if_10:
	mov	[effective_print_style], ax
	mov	[master_style], al
	and	[master_style], not UNDERLINE_BIT
	lea	si, turn_off_sup_sub_seq	;Make sure print mode can be set.
	call	add_to_xmit_buff
	mov	[effective_nlq], TURN_OFF
	lea	si, select_new_nlq_seq
	call	add_to_xmit_buff
	lea	si, select_master_style_seq
	call	add_to_xmit_buff

if_11:	mov	[effective_sup_sub], SUP_SUB_OFF
	test	ax, SUPERSCRIPT_BIT
	jz	if_12
	mov	[effective_sup_sub], SUPERSCRIPT_ON
	lea	si, turn_on_superscript_seq
	call	add_to_xmit_buff

if_12:	test	ax, SUBSCRIPT_BIT
	jz	if_13
	and	[effective_print_style], not SUPERSCRIPT_BIT
	mov	[effective_sup_sub], SUBSCRIPT_ON
	lea	si, turn_on_subscript_seq
	call	add_to_xmit_buff

if_13:	mov	[effective_nlq], TURN_OFF
	test	ax, NLQ_BIT
	jz	if_17
	mov	[effective_nlq], TURN_ON
	lea	si, select_new_nlq_seq
	call	add_to_xmit_buff

if_17:	call	cc_process_init

	call	dump_xmit_buffer
	mov	al, [di].p_bypass
	call	set_bypass_mode

	mov	al,[di].p_cg_code
	cmp	al,USE_DEFAULT
	je	if_20
	mov	cs:cg_code,al
	call	set_code_option

if_20:
	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
init_from_PCB	endp

		;============ init_line_spacing ===================
		;
		; Purpose: Use value in _DEF_TOTAL_LINE_SPACING to init
		;	related line spacing variables.
		;	Effected are:	TOTAL_LINE_SPACING
		;			INTER_LINE_SPACING
		;			INTRA_LINE_SPACING
		;			LINE_SPACING_DATA

init_line_spacing	proc	near
		push	ax
		mov	al, [def_total_line_spacing]
		mov	[line_spacing_data], al
		call	compute_and_store_line_spacing
		pop	ax
		ret
init_line_spacing	endp

;===========================================================================
;
;	init_printer_prep 					ESC '@'
;
;	Purpose: Setup to initialize printer to default operating
;		mode.
;===========================================================================
init_printer_prep	proc	near
	push	di
	push	si
	push	ds
	push	es

	push	cs
	pop	ds
	push	cs
	pop	es

	lea	si, dpcb
	lea	di, pcb
	call	copy_PCB
	lea	si, pcb
	call	init_from_PCB

	pop	es
	pop	ds
	pop	si
	pop	di
	ret
init_printer_prep	endp

		;============= cancel_perf_skip_prep ============ ESC 'O'
		;
		; Purpose: Setup so bottom margin is reset to 0.
		;	(for continuous printing).

cancel_perf_skip_prep	proc	near
		mov	bx, [bottom_margin_space]
		add	[remaining_page_space], bx
		add	[total_page_space], bx
		mov	[bottom_margin_space], 0
		mov	[pcb_bot_marg], 0
		mov	bx, offset cancel_bottom_margin_seq
		call	store_ctrl_code_seq_for_line_0
		ret
cancel_perf_skip_prep	endp

		;=========== set_perf_skip_prep ============== ESC 'N' n
		;
		; Purpose: Setup so bottom margin is set to n
		;		where 0 < n < 128
		; INPUT: DS:SI <-- PTR TO BYTE CONTAINING N
		; OUTPUT: SI <-- INCREMENTED
		; REGISTER USED: AX, BX, DX, DI, CX

set_perf_skip_prep	proc	near
		lodsb
		cmp	al, MAX_BOTTOM_MARGIN
		ja	sps_return
		cmp	al, 0
		je	sps_return

		mov	[bottom_margin], al
		mov	[pcb_bot_marg], al
		mov	bx, offset set_bottom_margin_seq
		call	store_ctrl_code_seq_for_line_0

		mov	bx, [bottom_margin_space]	;update space left
		add	[remaining_page_space], bx	;on current page.
		add	[total_page_space], bx
		mov	bl, [total_line_spacing]
		xor	bh, bh
		shl	bx, 1				;change to n/360 inch
		xor	ah, ah
		mul	bx
		mov	[bottom_margin_space], ax
		sub	[remaining_page_space], ax
		sub	[total_page_space], ax
		
sps_return:	ret
set_perf_skip_prep	endp

;===========================================================================
;
;	set_cut_sheet_feeder_prep				ESC EM n
;
;	Purpose: Setup to select/deselect cut-sheet feeder mode.
;	INPUT: DS:SI <-- SELECT/DESELECT DATA BYTE.
;===========================================================================
set_cut_sheet_feeder_prep	proc	near
	lodsb
	cmp	al, [cut_sheet_feeder_data]
	jne	scs_start	
	jmp	scs_return

scs_start:
	cmp	al, CUT_SHEET_ON
	je	scs_ON
	cmp	al, CUT_SHEET_ON2
	jne	scs_try_OFF
scs_ON:
	cmp	[cut_sheet_selected], YES
	jne	scs_store_ON_code
	jmp	scs_return

scs_store_ON_code:
	lea	bx, select_cut_sheet_sz_seq
	call	store_ctrl_code_seq_for_line_0
	cmp	[cut_sheet_sz_data], A4_PORTRAIT
	jne	scs_setup_margins
	sub	[total_page_space], A4_PAGE_SPACE_ADJ
	sub	[remaining_page_space], A4_PAGE_SPACE_ADJ

scs_setup_margins:
	mov	[left_margin], 28		;in case form switch
	mov	bx, offset set_left_margin_seq	;was set to 1
	call	store_ctrl_code_seq_for_line_0	;(A4 portrait 11.7")
	dec	[left_margin]			;now try default
	call	store_ctrl_code_seq_for_line_0	;left margin for
						;letter portrait 11"

	mov	[right_margin], 108		;init max cut-sheet
	mov	bx, offset set_right_margin_seq	;margin for xword.
	call	store_ctrl_code_seq_for_line_0	;(for page num
	inc	[right_margin]			;printing).
	call	store_ctrl_code_seq_for_line_0

	mov	[cut_sheet_selected], YES
	mov	al, CUT_SHEET_ON2
	sub	[total_page_space], CUT_SHEET_TOP_MARGIN
	sub	[remaining_page_space], CUT_SHEET_TOP_MARGIN
	call	calc_line_dot_space
	jmp	scs_return

scs_try_OFF:
	cmp	al, CUT_SHEET_OFF
	je	scs_OFF
	cmp	al, CUT_SHEET_OFF2
	jne	scs_try_FEED
scs_OFF:
	cmp	[cut_sheet_selected], NO
	je	scs_return
	mov	[cut_sheet_selected], NO
	mov	al, CUT_SHEET_OFF2
	add	[total_page_space], CUT_SHEET_TOP_MARGIN
	add	[remaining_page_space], CUT_SHEET_TOP_MARGIN
	cmp	[cut_sheet_sz_data], A4_PORTRAIT
	jne	scs_return
	add	[total_page_space], A4_PAGE_SPACE_ADJ
	add	[remaining_page_space], A4_PAGE_SPACE_ADJ
	jmp	short scs_return

scs_try_FEED:
   	cmp	al, CUT_SHEET_FEED
	jne	scs_return
scs_store_code:
	mov	bx, offset cut_sheet_ejection_seq
	call	store_ctrl_code_seq_for_line_0

scs_return:
	ret
set_cut_sheet_feeder_prep	endp

		;========== set_H_dot_space_prep =========== ESC ' ' n
		;
		; Purpose: Increase the size of space print between
		;	characters by n units
		; INPUT: DS:SI <-- PTR TO BYTE CONTAINING N.
		;	**** Not avail for SEIKOSHA *****

set_H_dot_space_prep	proc	near
		lodsb
		ret
set_H_dot_space_prep	endp

		;========== select_printer_mode_prep ========= ESC '!' n
		;
		; Purpose: Setup to select new master style (effective
		;	starting with the next print column).
		; INPUT: DS:SI <-- PTR TO DATA BYTE CONTAINING DESIRED
		;			MASTER STYLE.
		; OUTPUT: SI <-- INCREMENTED.

select_print_mode_prep	proc	near
	mov	ah, [effective_master_style]	;save old mode
	mov	[enlarged_mode_for_1_line], FALSE
	and	[effective_print_style], not DOUBLE_UNDERSCORE_BIT
	lodsb
	and	al, byte ptr [avail2]

	push	ax			;update mode request status.
	and	al, DECE_BITS		;double-strike, emphasized, condensed
					;and elite bits.
	and	[effective_request_master_style], not DECE_BITS
	or	[effective_request_master_style], al
	pop	ax


	;	if double-strike and emphasized are both selected
	;	then only emphasized is effective.

	test	al, EMPHASIZED_BIT
	jz	sp_1
	and	al, not DOUBLE_STRIKE_BIT

sp_1:
	;	If sup/subscript is on then condensed is preempted

	cmp	[effective_sup_sub], SUP_SUB_OFF
	je	sp_3
	and	al, not CONDENSED_BIT
sp_3:
	;	If condensed & elite are selected then elite is preempted.

	test	al, CONDENSED_BIT
	jz	sp_4
	and	al, not ELITE_BIT
sp_4:
	mov	[effective_master_style], al
	mov	[master_style], al

	;	clear underline bit temporary so line 0 & 2 won't be
	;	underlined when mode is set. (al has real mode)

	and	[master_style], not UNDERLINE_BIT
	xor	ah, al				;set changed bits
	jz	sp_set_mode


	cmp	[effective_sup_sub], SUP_SUB_OFF
	je	sp_try_nlq

	;	Superscript or subscript is on.
	;	if either elite, emphasized or double-strike mode is to be
	;	changed then must temporary turn off sup/sub

	test	ah, ELITE_BIT + EMPHASIZED_BIT + DOUBLE_STRIKE_BIT
	jnz	sp_set_mode2

sp_set_mode:
	mov	bx, offset select_master_style_seq
	call	store_ctrl_code_seq_for_line_0		
	call	store_ctrl_code_seq_for_line_2
	mov	[master_style], al
	call	store_ctrl_code_seq_for_line_1
	ret

sp_set_mode2:
	mov	bx, offset select_master_style_seq
	call	revoke_sup_sub_then_set_mode
sp_set_UL:
	test	al, UNDERLINE_BIT		;set underline for line 1.
	jz	sp_ret
	mov	bx, offset turn_on_underline_seq
	call	store_ctrl_code_seq_for_line_1
sp_ret:
	ret

sp_try_nlq:
	;	if nlq is on and condensed is selected
	;	then nlq will be suspended for condensed.

	cmp	[effective_nlq], TURN_ON
	jne	sp_set_mode3
	test	al, CONDENSED_BIT
	jz	sp_check_DS
	mov	[effective_nlq], TURN_OFF
	mov	bx, offset select_new_nlq_seq
	call	store_ctrl_seq_for_all_3_lines
	jmp	sp_set_mode

sp_check_DS:
	;	nlq is on, if double-strike is to be changed then
	;	nlq must be turned off temporary first.

	test	ah, DOUBLE_STRIKE_BIT
	jz	sp_set_mode
	mov	bx, offset select_master_style_seq
	call	revoke_nlq_then_set_mode
	jmp	sp_set_UL

sp_set_mode3:			;nlq off, sup/sup off

	mov	bx, offset select_master_style_seq
	call	store_ctrl_code_seq_for_line_0		
	call	store_ctrl_code_seq_for_line_2
	mov	[master_style], al
	call	store_ctrl_code_seq_for_line_1

	;	if condensed is cancelled, then check if nlq should be
	;	turned on.

	test	al, CONDENSED_BIT
	jnz	sp_ret
	test	[effective_request_print_style], NLQ_BIT
	jz	sp_ret
	mov	[effective_nlq], TURN_ON
	mov	bx, offset select_new_nlq_seq
	call	store_ctrl_seq_for_all_3_lines
	ret
select_print_mode_prep	endp

		;========== set_VFU_channels_prep ============ ESC '/' n
		;
		; Purpose: Select vertical tab channel.
		; INPUT: DS:SI <-- PTR TO BYTE CONTAINING CHANNEL #.

set_VFU_channels_prep	proc	near
		lodsb
		mov	[VT_channel_data], al
		mov	bx, offset select_VT_channel_seq
		call	store_ctrl_code_seq_for_line_0
		ret
set_VFU_channels_prep	endp

		;========== set_return_home_prep ============= ESC '<'
		;
		; Purpose: Return printer head to left-hand side of
		;	printer (overriding any left margin set).

set_return_home_prep	proc	near
		mov	bx, offset home_printer_head_seq
		call	store_ctrl_seq_for_all_3_lines
		ret
set_return_home_prep	endp

		;=========== set_page_length_prep ============ ESC 'C' n
		;
		; Purpose: Setup so page length is set to n lines
		;		0 <n < 128
		; INPUT: DS:SI <-- PTR TO BYTE CONTAINING N.
		; OUTPUT: SI <-- INCREMENTED.

set_page_length_prep	proc	near
		lodsb
		xor	ah, ah
		cmp	al, NUL
		je	spl_in_inches
		cmp	al, MAX_PAGE_LENGTH_LINES
		jbe	spl_0
		jmp	spl_return
spl_0:						;update remaining space on
						;current page.
						;bottom margin set to default.
						;top of form is current line.

		mov	[bottom_margin_space], _DEF_BOTTOM_MARGIN_SPACE
		mov	[page_length1], al
		mov	byte ptr [pcb_paper_len], al
		mov	bl, [total_line_spacing]
		xor	bh, bh
		shl	bx, 1
		mul	bx
		mov	[cut_sheet_sz_data], LETTER_PORTRAIT
		cmp	ax, _DEF_PAGE_SPACE		;11 inches long.
		jle	spl_update_page_space
		mov	[cut_sheet_sz_data], LEGAL_PORTRAIT
		cmp	ax, A4_PORTRAIT_PAGE_SPACE
		jg	spl_update_page_space
		mov	[cut_sheet_sz_data], A4_PORTRAIT
spl_update_page_space:
		sub	ax, _DEF_BOTTOM_MARGIN_SPACE
		mov	bx, offset set_page_length_lines_seq
		cmp	[cut_sheet_selected], YES
		jne	spl_record_page_space1
		mov	bx, offset select_cut_sheet_sz_seq
		sub	ax, CUT_SHEET_TOP_MARGIN
		cmp	[cut_sheet_sz_data], A4_PORTRAIT
		jne	spl_record_page_space1
		sub	ax, A4_PAGE_SPACE_ADJ
spl_record_page_space1:
		jmp	spl_record_page_space2

spl_in_inches:
		lodsb
		cmp	al, MAX_PAGE_LENGTH_INCHES
		ja	spl_return
		cmp	al, 0
		je	spl_return

		mov	[page_length2], al
		xchg	ah, al
		mov	[pcb_paper_len], ax
		xchg	ah, al
		mov	[bottom_margin_space], _DEF_BOTTOM_MARGIN_SPACE

		mov	[cut_sheet_sz_data], LETTER_PORTRAIT
		cmp	ax, 11
		jle	spl_update_page_space2
		mov	[cut_sheet_sz_data], LEGAL_PORTRAIT
		cmp	ax, 12
		jg	spl_update_page_space2
		mov	[cut_sheet_sz_data], A4_PORTRAIT
spl_update_page_space2:
		mov	bx, 360			;360/360 = 1 inch
		mul	bx
		sub	ax, _DEF_BOTTOM_MARGIN_SPACE
		mov	bx, offset set_page_length_inches_seq
		cmp	[cut_sheet_selected], YES
		jne	spl_record_page_space2
		mov	bx, offset select_cut_sheet_sz_seq
		sub	ax, CUT_SHEET_TOP_MARGIN
		cmp	[cut_sheet_sz_data], A4_PORTRAIT
		jne	spl_record_page_space2
		sub	ax, A4_PAGE_SPACE_ADJ

spl_record_page_space2:
		mov	[remaining_page_space], ax
		mov	[total_page_space], ax

		call	store_ctrl_code_seq_for_line_0
		
spl_return:
		ret
set_page_length_prep	endp

		;========== forward_paper_feed_prep ========== ESC 'J' n
		;
		; Purpose: feed paper n/180 inch.
		; INPUT: DS:SI <-- PTR TO BYTE CONTAINING N.

forward_paper_feed_prep	proc	near
		lodsb
		mov	[paper_feed_data], al
		cmp	[cut_sheet_selected], YES
		je	fp_update_page_space
		cmp	[bottom_margin_space], 0
		je	fp_feed

fp_update_page_space:
		xor	ah, ah
		shl	ax, 1
		sub	[remaining_page_space], ax
		cmp	[remaining_page_space], 0
		jge	fp_feed
		mov	ax, [total_page_space]
		mov	[remaining_page_space], ax

fp_feed:	mov	bx, offset perform_n_180_paper_feed_seq
		call	send_ctrl_seq_to_printer
		ret
forward_paper_feed_prep	endp

		;============ calc_line_dot_space ===================
		;
		; Purpose: Calculate # dots on a line, taking into
		;	consideration current setting of left and right
		;	margin.

calc_line_dot_space	proc	near
		push	ax
		push	cx
		push	dx
		push	bx

		xor	ah, ah			;line dot space =
		mov	al, [right_margin]	;(right margin - left margin)
		mov	cx, DOTS_PER_PICA_CHAR	; * # dots/char
		mul	cx
		push	ax
		pop	bx
		xor	ah, ah
		mov	al, [left_margin]
		mul	cx
		sub	bx, ax
		mov	[total_line_dot_space], bx
		mov	[remaining_line_dot_space], bx

		pop	bx
		pop	dx
		pop	cx
		pop	ax
		ret
calc_line_dot_space	endp
		
;===========================================================================
;
;	set_right_margin_prep					ESC 'Q' n
;
;	Purpose: Setup to set printer's right margin to
;		n columns of normal character width.
;	Input: DS:SI <-- ptr to data byte containing right margin
;			value.
;	Output: SI <-- incremented.
;===========================================================================
set_right_margin_prep	proc	near
	lodsb
	cmp	[curr_print_col], 0
	je	srm_0
srm_return_jmp:
	jmp	srm_return
srm_0:
	cmp	al, 2
	jbe	srm_return_jmp
	cmp	al, _DEF_RIGHT_MARGIN
	jbe	srm_1
	mov	al, _DEF_RIGHT_MARGIN
srm_1:
	mov	bl, [left_margin]	;right margin must be
	inc	bl			;> left margin + 1
	cmp	bl, al
	jae	srm_return_jmp

	mov	[right_margin], al
	mov	[pcb_right_marg], al

	;temporary reset print mode to normal

	cmp	[effective_sup_sub], SUP_SUB_OFF
	je	srm_set_normal
	mov	bx, offset turn_off_sup_sub_seq		;turn off sup/sub
	call	store_ctrl_code_seq_for_line_0
srm_set_normal:
	mov	[master_style], 0
	lea	bx, select_master_style_seq
	call	store_ctrl_code_seq_for_line_0

	cmp	al, _DEF_RIGHT_MARGIN		;set margin 1 more
	je	srm_set_right_margin		;than requested to
	cmp	[cut_sheet_selected], TRUE	;compensate for
	jne	srm_inc_right_margin		;italic shifting.

	cmp	ax, 82				;max for cut-sheet.
	jge	srm_set_right_margin
srm_inc_right_margin:
	inc	[right_margin]
srm_set_right_margin:
	cmp	[cut_sheet_selected], TRUE
	jne	srm_store_srm_code
	add	[right_margin], 27		;margin offset for
	cmp	[cut_sheet_sz_data],A4_PORTRAIT	;cut-sheet.
	jne	srm_store_srm_code
	inc	[right_margin]
srm_store_srm_code:
	lea	bx, set_right_margin_seq
	call	store_ctrl_code_seq_for_line_0
	mov	[right_margin], al

	mov	al, [effective_master_style]
	and	al, not UNDERLINE_BIT
	mov	[master_style], al
	lea	bx, select_master_style_seq
	call	store_ctrl_code_seq_for_line_0
	call	calc_line_dot_space

	;	restore sup/subscript

	cmp	[effective_sup_sub], SUP_SUB_OFF
	je	srm_restore_enlarged
	mov	bl, [effective_sup_sub]
	call	get_set_sup_sub_seq
	call	store_ctrl_code_seq_for_line_0

srm_restore_enlarged:
	cmp	[enlarged_mode_for_1_line], TRUE
	jne	srm_return
	mov	al, SO
	call	store_line_0_ctrl_code

srm_return:
	ret
set_right_margin_prep	endp

;===========================================================================
;
;	select_left_margin_prep					ESC 'l' n
;
;	Purpose: Setup so left margin is set to n columns of
;		normal character width.
;	Input: DS:SI <-- ptr to byte containing n
;	Output: SI <-- incremented.
;===========================================================================
select_left_margin_prep	proc	near
	lodsb
	cmp	[curr_print_col], 0
	ja	slm_return
	cmp	al, MAX_LEFT_MARGIN
	ja	slm_return

					;right margin must be
	mov	bl, [right_margin]	;> left margin + 1.
	dec	bl
	cmp	bl, al
	jbe	slm_return

	mov	[left_margin], al
	mov	[pcb_left_marg], al

	;	temporary reset print mode to normal (10 CPI)

	cmp	[effective_sup_sub], SUP_SUB_OFF
	je	slm_set_normal
	mov	bx, offset turn_off_sup_sub_seq		;turn off sup/sub
	call	store_ctrl_code_seq_for_line_0
slm_set_normal:
	mov	[master_style], 0
	lea	bx, select_master_style_seq
	call	store_ctrl_code_seq_for_line_0

	cmp	[cut_sheet_selected], TRUE
	jne	slm_store_slm_code
	add	[left_margin], 27		;margin offset
	cmp	[cut_sheet_sz_data],A4_PORTRAIT	;for cut-sheet.
	jne	slm_store_slm_code
	inc	[left_margin]
slm_store_slm_code:
	push	bx
	lea	bx, set_left_margin_seq
	call	store_ctrl_code_seq_for_line_0
	pop	bx
	mov	[left_margin], al

	;	restore print mode

	mov	al, [effective_master_style]
	and	al, not UNDERLINE_BIT
	mov	[master_style], al
	call	store_ctrl_code_seq_for_line_0
	call	calc_line_dot_space

	cmp	[effective_sup_sub], SUP_SUB_OFF
	je	slm_restore_enlarged
	mov	bl, [effective_sup_sub]
	call	get_set_sup_sub_seq
	call	store_ctrl_code_seq_for_line_0

slm_restore_enlarged:
	cmp	[enlarged_mode_for_1_line], TRUE
	jne	slm_return
	mov	al, SO
	call	store_line_0_ctrl_code

slm_return:
	ret
select_left_margin_prep	endp

		;=========== select_print_direction_prep ====== ESC 'U' n
		;
		; Purpose: Setup so printing direction is uni or 
		;	bi-directional.
		; INPUT: DS:SI <-- PTR TO BYTE CONTAINING DIRECTION DATA.
		; OUTPUT: SI <-- INCREMENTED.

select_print_direction_prep	proc	near
		lodsb
		and	al, ON_OFF_MASK
		mov	[print_direction], al
		mov	bx, offset select_print_direction_seq
		call	store_ctrl_code_seq_for_line_0
		ret
select_print_direction_prep	endp

		;======== set_rep_print_data_prep ===== ESC 'V' n [dl..dm]
		;					ESC 'V' 0
		;
		; Purpose: Setup so data columns dl to dm are processed as
		;	being repeated n times.
		;
		;	***** Not avail for SEIKOSHA *****

set_rep_print_data_prep	proc	near
		lodsb			;skip n when call first time
		ret			;skip 0 second time.
set_rep_print_data_prep	endp

		;======== justify_texts_prep ================ ESC 'a' n
		;
		; Purpose: Select left, right or both left and right texts
		;	justification.
		; INPUT: DS:SI <-- PTR TO BYTE INDICATING DESIRED JUST.
		;	***** Not avail for SEIKOSHA BP-5420 *****

justify_texts_prep	proc	near
	lodsb
	mov	[justify_mode_data], al
	mov	[pcb_just], al
	ret
justify_texts_prep	endp

		;========== reverse_paper_feed_prep ========== ESC 'j' n
		;
		; Purpose: Feed paper backward n/180 inch.
		; INPUT: DS:SI <-- PTR TO BYTE CONTAINING N.
		;
		;	***** Not avail for SEIKOSHA BP-5420 *****

reverse_paper_feed_prep	proc	near
		lodsb
		ret
reverse_paper_feed_prep	endp

		;=========== select_type_style_prep ========== ESC 'k' n
		;
		; Purpose: Select a font family in the font module.
		; INPUT: DS:SI <-- PTR TO BYTE CONTAINING FONT #.
		;	***** Not avail for SEIKOSHA BP-5420 *****

select_type_style_prep	proc	near
		lodsb
		ret
select_type_style_prep	endp

		;=========== select_proportion_prep ========== ESC 'p' n
		;
		; Purpose: Select/cancel proportional spacing.
		; INPUT: DS:SI <-- PTR TO BYTE CONTAINING SELECT/CANCEL
		;		INDICATION.
		;	***** Not supported at the present ******

select_proportion_prep	proc	near
		lodsb
		ret
select_proportion_prep	endp

		;=========== select_color_prep ============== ESC 'r' n
		;
		; Purpose: Setup so a desired color is selected. (for
		;	color printer only).
		;
		; INPUT: DS:SI <-- PTR TO BYTE CONTAINING COLOR DATA
		;			(0 <= N <= 6)
		; OUTPUT: SI <-- INCREMENTED.
		;	***** Not avail for SEIKOSHA BP-5420 *****

select_color_prep	proc	near
		lodsb
		ret
select_color_prep	endp

		;=========== select_printing_speed ========== ESC 's' n
		;
		; Purpose: Setup so full or half-speed printing is selected.
		; INPUT: DS:SI <-- PTR TO BYTE CONTAINING SPEED DATA
		; OUTPUT: SI <-- INCREMENTED.
		;	***** Not avail for SEIKOSHA BP-5420 *****

select_printing_speed_prep	proc	near
		lodsb
		ret
select_printing_speed_prep	endp

		;========== set_VT_position_prep ======= ESC 'B' n1 n2 ... NUL
		;
		; Purpose: Set upto 16 vertical tab positions in channel 0.
		; INPUT: SI <-- PTR TO DATA STRING CONTAINING TAB POSITIONS
		;		TO BE SET.

set_VT_position_prep	proc	near
		mov	cx, MAX_VT
		mov	bx, offset VT_data
		mov	dx, 3

sVT_loop:	lodsb
		mov	[bx], al
		cmp	al, NUL
		je	sVT_store_code
		inc	bx
		inc	dx
		loop	sVT_loop
		mov	byte ptr [bx], NUL
		mov	cx, [main_char_ptr]
sVT_skiP_to_NUL:
		lodsb
		cmp	al, NUL
		je	sVT_store_code
		loop	sVT_skip_to_NUL

sVT_store_code:	mov	byte ptr set_VT_seq, dl
		mov	bx, offset set_VT_seq
		call	store_ctrl_code_seq_for_line_0
		ret
set_VT_position_prep	endp

		;========== set_HT_position_prep ======= ESC 'D' n1 n2 ... NUL
		;
		; Purpose: Set upto 32 horizontal tab positions.
		; INPUT: SI <-- PTR TO STRING CONTAINING HT POSITIONS TO BE
		;		SET.

set_HT_position_prep	proc	near
		mov	cx, MAX_HT
		mov	bx, offset HT_data
		mov	dx, 3

sHT_loop:	lodsb
		mov	[bx], al
		cmp	al, NUL
		je	sHT_store_code
		inc	bx
		inc	dx
		loop	sHT_loop
		mov	byte ptr [bx], NUL
		mov	cx, [main_char_ptr]
sHT_skiP_to_NUL:
		lodsb
		cmp	al, NUL
		je	sHT_store_code
		loop	sHT_skip_to_NUL

sHT_store_code:	mov	byte ptr set_HT_seq, dl
		mov	bx, offset set_HT_seq
		call	store_ctrl_seq_for_all_3_lines
;		call	store_ctrl_code_seq_for_line_0
		ret
set_HT_position_prep	endp

		;========== set_rel_print_pos_prep ========= ESC '\' n1 n2
		;
		; Purpose: Move the print head to a dot position specified
		;	relative to its current position.
		; INPUT: DS:SI <-- PTR TO WORD CONTAINING POSITION DATA.
		;	***** Not avail for SEIKOSHA ******

set_rel_print_pos_prep	proc	near
		lodsw
		ret
set_rel_print_pos_prep	endp

		;========= set_abs_print_pos_prep ========= ESC '$' n1 n2
		;
		; Purpose: Move the print head to an absolute dot position.
		; INPUT: DS:SI <-- PTR TO WORD CONTAINING POSITIONAL DATA.
		;	***** Not avail for SEIKOSHA ******

set_abs_print_pos_prep	proc	near
		lodsw
		ret
set_abs_print_pos_prep	endp

;===========================================================================
;
;	set_rel_tab_pos_prep				ESC 'e' n1 n2
;
;	Purpose: Set tab positions (HT or VT) at a regular interval.
;	Input: DS:SI <-- Ptr to word containing data indicating
;			whether HT or VT should be set and the desired
;			interval value.
;	***** Not avail for SEIKOSHA *****
;===========================================================================
set_rel_tab_pos_prep	proc	near
	lodsw
	ret
set_rel_tab_pos_prep	endp

;===========================================================================
;
;	set_print_pos_prep				ESC 'f' n1 n2
;
;	Purpose: Move print head n2 lines or n2 columns.
;	Input: DS:SI <-- ptr to word containing n1 & n2
;			where n1 indicates whether movement is
;			to be by lines or columns
;			and n2 is the # of lines or columns to move.
;	****** Not avail for SEIKOSHA ******
;===========================================================================
set_print_pos_prep	proc	near
	lodsw
	ret
set_print_pos_prep	endp

		;======== set_VFU_tab_pos_prep ======= ESC 'b' c n1 n2 ... NUL
		;
		; Purpose: Set VT in channel c.

set_VFU_tab_pos_prep	proc	near
		lodsb
		mov	bx, offset set_VT_in_channel_data
		mov	[bx], al
		mov	cx, MAX_VT
		mov	dx, 4
		inc	bx

sVFU_loop:	lodsb
		mov	[bx], al
		cmp	al, NUL
		je	sVFU_store_code
		inc	bx
		inc	dx
		loop	sVFU_loop
		mov	byte ptr [bx], NUL
		mov	cx, [main_char_ptr]
sVFU_skip_to_NUL:
		lodsb
		cmp	al, NUL
		je	SVFU_store_code
		loop	sVFU_skip_to_NUL
sVFU_store_code:
		mov	byte ptr set_VT_in_channel_seq, dl
		mov	bx, offset set_VT_in_channel_seq
		call	store_ctrl_code_seq_for_line_0
		ret
set_VFU_tab_pos_prep	endp

		;======== reset_expasion_count ========== ESC A0
		;
		; Purpose: Reset lower/upper vowels count done for
		;	the purpose of expanding char A0 into spaces
		;	to 0. (ESC A0 is actually inserted after an expansion
		;	of A0 to prevent possible incorrect expansion of
		;	subsequence A0 if restart  becomes necessary.

reset_expansion_count	proc	near
		mov	[vowels_count], 0
		ret
reset_expansion_count	endp

;------------- select_table_printing_mode --------------- ESC '¿' n
; Purpose: Select a special operating mode so that graphic chars
;	use in drawing table borders are extended so gap between
;	them in the vertical direction is reduced.
;

select_table_printing_mode	proc	near
	lodsb
	and	al, 7fh
	call	setup_tbl_prn_mode
	ret
select_table_printing_mode	endp

;===========================================================================
;
;	Select_double_height_mode				ESC 'w' n
;
;===========================================================================
select_double_height_mode	proc	near
	lodsb
	ret
select_double_height_mode	endp

EOL_prep	proc	near
		call	make_final_print_mode_prep
		ret
EOL_prep	endp

FF_prep	proc	near
		call	make_final_print_mode_prep
		ret
FF_prep	endp

		;============= delete_last_char_prep ============== DEL
		;
		; Purpose: Setup so that the last char in printer buffer
		;	is deleted. (by updating line buffers' contents).

delete_last_char_prep	proc	near
		mov	[last_print_char], NUL
		mov	di, [curr_print_col]
		cmp	di, 0
		jne	dl_make_deletion
		ret
dl_make_deletion:
		dec	di
		cmp	[last_print_char_group], UP
		jne	dl_try_UNDER
		mov	line_0_buff[di], ' '	;replace its location in
						;line 0 with space.
		mov	[last_print_char_group], GND
		cmp	line_2_buff[di], ' '
		jne	dl_not_space
		ret
dl_not_space:
		mov	[last_print_char_group], UNDER
		ret

dl_try_UNDER:	cmp	[last_print_char_group], UNDER
		jne	dl_SPC_or_GND
		mov	line_2_buff[di], ' '		;replace its loc. in
		mov	[last_print_char_group], GND	;line 2 with space.
		ret

dl_SPC_or_GND:	dec	[curr_print_col]	;discard last stored byte
						
		mov	al, line_0_flag_array[di + 1]	;fix flag buffers.
		mov	line_0_flag_array[di], al
		mov	al, line_1_flag_array[di + 1]
		mov	line_1_flag_array[di], al
		mov	al, line_2_flag_array[di+ 1]
		mov	line_2_flag_array[di], al
		mov	line_0_buff[di], ' '
		cmp	di, 0
		je	dl_return
		dec	di
		mov	[last_print_char_group], UP
		mov	al, line_0_buff[di]
		call	group_determine
		cmp	bx, SPC
		je	dl_was_GND
		cmp	al, ' '
		jne	dl_return
		mov	[last_print_char_group], UNDER
		cmp	line_2_buff[di], ' '
		jne	dl_return
dl_was_GND:	mov	[last_print_char_group], GND
		
dl_return:	ret
delete_last_char_prep	endp

group_determine	proc	near
		xor	bh, bh
		mov	bl, al
		mov	bl, cs:byte ptr group_table[bx]
		ret
group_determine	endp

		;=========== scanner ============================
		;
		; INPUT:	DI <-- PTR TO STRING TO SCAN.
		;		CX <-- LENGTH OF STRING.
		;		AL <-- CHAR TO SCAN FOR.
		; OUTPUT:	BX <-- PTR TO MATCHED BYTE OF STRING.

scanner	proc	near
		push	cs
		pop	es
		mov	bx, cx
		cld
		repnz	scasb
		jnz	s_not_found
		dec	bx
s_not_found:
		sub	bx, cx
		ret
scanner	endp

		;============= fix_line_1_UL =============
		;
		; Purpose: Setup so that if underline mode is on at
		;	the beginning of print line then the mode will
		;	be turned on for line 1 . (same for double underscore)

fix_line_1_UL	proc	near
		push	ax
		push	bx
		mov	ax, [start_print_style]		;if master style has
		cmp	al, [effective_master_style]	;been reset at start
		jne	fl_check_DU			;of line then no need
		test	al, UNDERLINE_BIT		;to do anything.
		jz	fl_check_DU
fl_store_code:
		mov	bx, offset turn_on_underline_seq
		call	store_ctrl_code_seq_for_line_1
		pop	bx
		pop	ax
		ret

fl_check_DU:
		xor	ax, [effective_print_style]
		test	ax, DOUBLE_UNDERSCORE_BIT
		jnz	fl_return
		test	[start_print_style], DOUBLE_UNDERSCORE_BIT
		jnz	fl_store_code
fl_return:	pop	bx
		pop	ax
		ret
fix_line_1_UL	endp

;===========================================================================
;
;	make_final_print_mode_prep
;
;	Purpose: 1) Setup (by adding more ctrl codes) so that
;			the starting modes for middle and bottom
;			lines will be their actual modes.
;		 2) Setup (by adding more ctrl codes) so that
;		 	the print mode after printing of the
;			bottom line will be its actual modes.
;		 3) Restore print direction if it was altered
;			for italic printing.
;===========================================================================
make_final_print_mode_prep	proc	near
		push	ax
		push	bx
		push	dx

		mov	al, [start_master_style]
		mov	dl, [effective_sup_sub]
		mov	dh, [effective_nlq]
		mov	ah, [effective_master_style]
		xor	ah, al				;set changed bits.
		jz	mf_restore_sup_sub

		;	master style need to be restored but need to check if sup/sub
		;	or nlq mode need to be turned off first.

		cmp	dl, SUP_SUB_OFF
		je	mf_check_nlq

		;	sup or subscript is on so nlq must be off currently.

		test	ah, CONDENSED_BIT + ELITE_BIT + EMPHASIZED_BIT + DOUBLE_STRIKE_BIT
		jz	mf_restore_style

		;	sup or sub is on, need to turn off first to restore master
		;	style

		mov	dl, SUP_SUB_OFF
		mov	bx, offset turn_off_sup_sub_seq
		call	store_ctrl_code_seq_for_line_0
		call	store_ctrl_code_seq_for_line_1

mf_restore_style:
		mov	[master_style], al
		lea	bx, select_master_style_seq
		call	store_ctrl_code_seq_for_line_0
		and	[master_style], not UNDERLINE_BIT
		call	store_ctrl_code_seq_for_line_1
		jmp	mf_restore_sup_sub

mf_check_nlq:			;sup/sub is off currently.
		cmp	dh, TURN_OFF
		je	mf_restore_style
		test	ah, CONDENSED_BIT + DOUBLE_STRIKE_BIT
		jz	mf_restore_style
		mov	[effective_nlq], TURN_OFF	;need to turn off nlq first
		mov	bx, offset select_new_nlq_seq	;before restore master style.
		call	store_ctrl_code_seq_for_line_0
		call	store_ctrl_code_seq_for_line_1
		mov	[effective_nlq], dh
		mov	dh, TURN_OFF
		jmp	mf_restore_style
	
mf_restore_sup_sub:
	 	cmp	dl, [start_sup_sub]	;dl has current sup/sub state.
		je	mf_restore_nlq
		cmp	dl, SUP_SUB_OFF
		jne	mf_restore_sup_sub2
		cmp	dh, TURN_OFF		;sup/sub is to be turned on
		je	mf_restore_sup_sub2	;if nlq is on must turn off first.
		mov	dh, TURN_OFF
		push	dx
		mov	dl, [effective_nlq]
		mov	[effective_nlq], dh
		mov	bx, offset select_new_nlq_seq
		call	store_ctrl_code_seq_for_line_0
		call	store_ctrl_code_seq_for_line_1
		mov	[effective_nlq], dl
		pop	dx

mf_restore_sup_sub2:
		mov	bl, [start_sup_sub]
		call	get_set_sup_sub_seq
		call	store_ctrl_code_seq_for_line_0
		call	store_ctrl_code_seq_for_line_1

mf_restore_nlq:
		cmp	dh, [start_nlq]
		je	mf_restore_end_mode
		mov	bx, offset select_old_nlq_seq
		call	store_ctrl_code_seq_for_line_0
		call	store_ctrl_code_seq_for_line_1

mf_restore_end_mode:
		test	[effective_master_style], UNDERLINE_BIT
		jnz	mf_restore_UL
		test	[effective_print_style], DOUBLE_UNDERSCORE_BIT
		jz	mf_ret
		
mf_restore_UL:
		lea	bx, turn_off_underline_seq
		call	store_ctrl_code_seq_for_line_1

mf_ret:		
		pop	dx
		pop	bx
		pop	ax
		ret
make_final_print_mode_prep	endp

		;============== process_ctrl_code_routine =========
		;
		; Purpose: Decode a byte of control code and call
		;	the routine to setup printer operation as
		;	indicate by the control code. (Do nothing
		;	if code is not one of the expected)
		; INPUT:	AL <-- CONTROL CODE DATA
		
process_ctrl_code_routine	proc	near
		mov	cx, CTRL_CODE_TABLE_COUNT
		mov	di, offset ctrl_code_table
		call	scanner
		shl	bx, 1
		jmp	cs:ctrl_code_routine_table[bx]
pc_ret:		ret
process_ctrl_code_routine	endp

		;============== process_esc_seq_routine ===========
		;
		; Purpose: The start of an escape sequence was found
		;	and now the data byte which follow ESC must be
		;	decode so that appropriate routine can be called
		;	to process the rest of the esc sequence.
		; INPUT: AL <-- THE DATA BYTE WHICH COMES AFTER ESC.

process_esc_seq_routine	proc	near
		mov	di, offset esc_seq_table
		mov	cx, ESC_SEQ_TABLE_COUNT
		call	scanner
		shl	bx, 1
		jmp	cs:esc_seq_routine_table[bx]

pe_ret:		ret
process_esc_seq_routine	endp

;===========================================================================
;
;	cc_process_init2
;===========================================================================
cc_process_init2	proc	near
	push	ax
	push	bx
	push	cx

	mov	ax, [total_line_dot_space]
	mov	[remaining_line_dot_space], ax
	xor	ax, ax
	mov	cx, [curr_print_col]
	inc	cx
	xor	bx, bx

cci_init_flag_array:
	mov	line_0_flag_array[bx], al
	mov	line_1_flag_array[bx], al
	mov	line_2_flag_array[bx], al
	inc	bx
	loop	cci_init_flag_array

	mov	[curr_print_col],  ax
	mov	[enlarged_mode_for_1_line], al
	mov	[line_0_cc_buff_ptr], ax
	mov	[line_1_cc_buff_ptr], ax
	mov	[line_2_cc_buff_ptr], ax

	pop	cx
	pop	bx
	pop	ax
	ret
cc_process_init2	endp

		;============ cc_process_init ===================
		;
		; Purpose: 1) Initialize flag and control code buffers.
		;	   2) Update printer's modes at line's beginning
		;		with values effective at end of last
		;		printed line.
		;	   3) Setup so that top and bottom line will not
		;		print with underline if the mode is on
		;		at the line's beginning.
		;	   4) If italic mode is on then setup so that texts
		;		of top line are printed one print column
		;		right of their normal position. This will
		;		improve italic printing.
		;	   5) If italic mode is on then reset print direction
		;		to uni-direction.

cc_process_init	proc	near
	push	ax
	mov	al, [effective_nlq]
	mov	[start_nlq], al
	mov	al, [effective_sup_sub]
	mov	[start_sup_sub], al
	mov	ax, [effective_print_style]
	mov	[start_print_style], ax
	mov	ax, [effective_request_print_style]
	mov	[start_request_print_style], ax
     	call	cc_process_init2
	pop	ax
	ret
cc_process_init		endp

;***************************** control_code_process *************************
;
; Purpose: Process ctrl code data in al and use it to load the 3 control code
;	and the 3 flag buffers so that the print routine can use the data in
;	the buffers to print texts correctly (3-level thai texts included).
;	After decoded data in al, if more data is needed (esc sequence) then
;	the rest of data can be taken from main buffer starting with the
;	byte pointed to by SI.
;	The control sequences are assumed to be EPSON's ESC/P
;	standard control codes.
;
;	Note: Each byte of the flag array correspond to each print column
;	and after this routine finishes each byte of the flag arrays will
;	indicate the number control code bytes the printer will need to
;	send to the printer before text data which will be printed at the
;	corresponding column can be printed. (the control codes needed are
;	to be taken from one of the 3 buffers).
;
; INPUT: AL <-- PRINTER CTRL CODE DATA
;	 SI <-- PTR TO NEXT BYTE OF MAIN BUFFER TO GET DATA FROM IF MODE IS
;		NEEDED.
;	 DI <-- LAST PRINT COLUMN
;
; OUTPUT: SI <-- PTR TO NEXT BYTE OF MAIN BUFFER TO RESUME PROCESSING.
;	  CY <-- DATA IN AL IS EITHER CR, LF OR FF.
;
;****************************************************************************

control_code_process	proc	near
		inc	di
		mov	[curr_print_col], di

		cmp	al, US
		ja	cc_not_control_code

		cmp	al, _ESC
		jne	cc_try_cr
		lodsb
		call	process_esc_seq_routine
		jmp	cc_return1

cc_try_cr:
		cmp	al, CR
		je	cc_EOL_found
		cmp	al, LF
		je	cc_EOL_found
		cmp	al, FF
		je	cc_ff_found


		call	process_ctrl_code_routine
		jmp	cc_return1

cc_EOL_found:	call	EOL_prep
		stc
		jmp	cc_return2

cc_ff_found:	call	FF_prep
		stc
		jmp	cc_return2

cc_not_control_code:

cc_try_DEL:	cmp	al, DEL
		jne	cc_return1
		call	delete_last_char_prep

cc_return1:	clc
cc_return2:	mov	di, [curr_print_col]
		dec	di
		ret
control_code_process	endp
code		ends
		end	



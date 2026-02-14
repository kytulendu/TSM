page	60,132
Title	V-TRFTM.ASM --- Video Thai refresh timer interrupt
;============================================================================
;
;
;	Program : V-TRFTM.ASM
;	Purpose : This module support Thai refresh timer interrupt
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: Oct 16, 1987
;	Last update	: Feb 22, 1989
;
;				
;	Tools		: MASM Version 5.1
;			: LINK Version 3.65
;
;
;	Compile Method	: MASM V-TRFTM;
;
;============================================================================

include	tsm.inc			;common equates include file.
ifdef debug
include	v-trftm.pub
endif

public	int_timer
public	init_refresh
public	hide_cursor_rf
public	show_cursor_rf
public	clean_screen_rf
public	request_update_screen
public	request_update_status
public	request_update_cursor
public	request_delay_update
public	request_swap_screen
public	mark_cursor_clear

extrn	ignore_KB_port		:BYTE
extrn	program_busy		:BYTE
extrn	int9_busy		:BYTE
extrn	video_type		:BYTE
extrn	video_handle		:BYTE

extrn	save_int08		:DWORD
extrn	check_text_mode		:NEAR
extrn	turnoff_cursor		:NEAR
extrn	turnoff_screen		:NEAR
extrn	turnon_screen		:NEAR
extrn	set_cursor_posn		:NEAR
extrn	set_cursor_type		:NEAR
extrn	get_real_cursor_posn	:NEAR
extrn	change_video		:NEAR
extrn	change_page		:NEAR
extrn	get_vc_offset		:NEAR
extrn	check_window		:NEAR
extrn	move_row		:NEAR
extrn	clear_row		:NEAR
extrn	correct_crt_start	:NEAR

extrn	get_video_offset	:NEAR
extrn	get_position_offset	:NEAR
extrn	recall_cursor_rf	:NEAR
extrn	write_cursor_rf		:NEAR
extrn	write_blank		:NEAR
extrn	write_vowel		:NEAR
extrn	write_middle		:NEAR
extrn	write_bottom		:NEAR

extrn	thai25_support		:NEAR

extrn	IBM_model_byte		:BYTE
extrn	thai_mode		:BYTE
extrn	video_mode		:BYTE
extrn	video_handle		:BYTE
extrn	video_lock		:BYTE
extrn	video_seg		:WORD
extrn	thai_text_crt_mode	:BYTE
extrn	enable_real_cursor	:BYTE
extrn	enable_correct_crt_start:BYTE
extrn	enable_use_bw		:BYTE
extrn	timer_delay		:BYTE
extrn	current_cursor_type	:WORD
extrn	cursor_dash_set		:WORD
extrn	cursor_block_set	:WORD
extrn	cursor_bias		:WORD
extrn	cursor_last_set		:WORD
extrn	um_char			:BYTE
extrn	vc3_seg			:WORD
extrn	vc3_buffer_seg		:WORD
extrn	vc_3rd			:WORD

extrn	video_disp_table	:BYTE
extrn	thai_disp_seq_table	:BYTE
extrn	video_offset_table	:WORD
extrn	combine_t25_tbl_1	:BYTE
extrn	combine_t25_tbl_2	:BYTE
extrn	pad_blank_table		:BYTE
extrn	mask_spe_byte		:BYTE
extrn	mask_atb_byte		:BYTE
extrn	mask_dbc_byte		:BYTE
extrn	check_blank		:BYTE
extrn	chk_blk_cnt		:BYTE
extrn	mode_option_1		:BYTE
extrn	mode_option_2		:BYTE

extrn	disp_status		:BYTE
extrn	thai_posn		:WORD
extrn	numl_posn		:WORD
extrn	scrl_posn		:WORD
extrn	capl_posn		:WORD
extrn	inst_posn		:WORD
extrn	time_posn		:WORD
extrn	thai_attr		:BYTE
extrn	numl_attr		:BYTE
extrn	scrl_attr		:BYTE
extrn	capl_attr		:BYTE
extrn	inst_attr		:BYTE
extrn	time_attr		:BYTE

extrn	act_thai_posn		:WORD
extrn	act_numl_posn		:WORD
extrn	act_scrl_posn		:WORD
extrn	act_capl_posn		:WORD
extrn	act_inst_posn		:WORD
extrn	act_time_posn		:WORD

extrn	thai_msg		:BYTE
extrn	numl_msg		:BYTE
extrn	scrl_msg		:BYTE
extrn	caps_msg		:BYTE
extrn	inst_msg		:BYTE
extrn	time_msg		:BYTE

extrn	tos_gate		:BYTE
extrn	video_gate		:BYTE
extrn	tsm_gate		:BYTE
extrn	save_port21		:BYTE
extrn	video_seg		:WORD
extrn	vc3_buffer_seg		:WORD
extrn	old_cursor_position	:WORD
extrn	old_cursor_column	:BYTE
extrn	old_cursor_row		:BYTE
extrn	old_cursor_offset	:WORD
extrn	old_cursor_attr		:BYTE
extrn	old_cursor_block	:WORD
extrn	select_cursor_attr	:BYTE
extrn	cursor_dash_position	:WORD
extrn	cursor_dash_attr	:BYTE
extrn	cursor_block_attr	:BYTE
extrn	seq_blank_count		:BYTE
extrn	previous_thai_mode	:BYTE
extrn	previous_kb_flag	:BYTE
extrn	current_kb_flag		:BYTE
extrn	cursor_flag		:BYTE
extrn	refresh_flag		:BYTE
extrn	refresh_flag2		:BYTE
extrn	pad_blank_flag		:BYTE
extrn	delay_update_count	:BYTE
extrn	message_status		:BYTE
extrn	character_top		:WORD
extrn	char_top		:BYTE
extrn	attr_top		:BYTE
extrn	disp_attr_top		:BYTE
extrn	character_up		:WORD
extrn	char_up			:BYTE
extrn	attr_up			:BYTE
extrn	disp_attr_up		:BYTE
extrn	character_mid		:WORD
extrn	char_mid		:BYTE
extrn	attr_mid		:BYTE
extrn	disp_attr_mid		:BYTE
extrn	character_bot		:WORD
extrn	char_bot		:BYTE
extrn	attr_bot		:BYTE
extrn	disp_attr_bot		:BYTE
extrn	character_next		:WORD
extrn	char_next		:BYTE
extrn	attr_next		:BYTE
extrn	disp_attr_next		:BYTE
extrn	row_update_table	:BYTE
extrn	select_row_update_table	:BYTE
extrn	working_row		:BYTE

code		segment	para public 'code'
		assume	cs:code,ds:code

;==============================================================================
;
;	INITIALIZE THAI REFRESH MODE VARIABLE
;
;	This procedure initialize variable Thai refresh mode
;	allawys called after set video mode (BIOS)
;
;==============================================================================
init_refresh	proc	near
		push	ds
		push	es
		push	si
		push	di
		push	dx
		push	cx
		push	bx
		push	ax

		mov	ax,cs
		mov	ds,ax
		mov	es,ax
		assume	ds:code

		;
		;	Clear all row information
		;
		cld
		mov	di,offset row_update_table
		mov	al,0
		mov	cx,MAX_ROW
		rep	stosb

		mov	[refresh_flag2],0
		or	[refresh_flag2],PREIOD_SCREEN
		mov	[working_row],0
		mov	di,offset select_row_update_table
		mov	al,0
		mov	cx,MAX_ROW
		rep	stosb

		test	[mode_option_1],EMU_COLOR_PAL
		jz	init_refresh_1

		;
		;	Use Monochrome
		;		
		mov	[select_cursor_attr],CURSOR_MONO
		mov	[cursor_dash_attr],CURSOR_MONO
		mov	[cursor_block_attr],CURSOR_MONO
		mov	[thai_attr],TKMSG_MONO

init_refresh_1:
		mov	dx,0000h
		mov	[old_cursor_attr],07h		
		mov	[old_cursor_position],dx
		call	get_position_offset
		mov	[old_cursor_offset],di
		mov	[cursor_last_set],di
		
		mov	[cursor_flag],CURSOR_VISIBLE+CURSOR_INPAGE
		mov	[delay_update_count],0
		mov	[message_status],0
		mov	[previous_thai_mode],FALSE
		mov	[previous_kb_flag],0

		call	mark_cursor_clear

		pop	ax
		pop	bx
		pop	cx
		pop	dx
		pop	di
		pop	si
		pop	es
		pop	ds
		ret

init_refresh	endp

;==============================================================================
;
;	REQUEST UPDATE REFRESH SCREEN
;
;	Set update flag to refresh screen
;
;==============================================================================
request_update_screen	proc	near
		or	cs:[refresh_flag],UPDATE_SCREEN
		ret
request_update_screen	endp

;==============================================================================
;
;	REQUEST UPDATE REFRESH STATUS
;
;	Set update flag to refresh status
;
;==============================================================================
request_update_status	proc	near
		or	cs:[refresh_flag],UPDATE_STATUS
		ret
request_update_status	endp

;==============================================================================
;
;	REQUEST UPDATE CUSROR
;
;	Set update flag to refresh cursor
;
;==============================================================================
request_update_cursor	proc	near
		or	cs:[refresh_flag],UPDATE_CURSOR
		ret
request_update_cursor	endp

;==============================================================================
;
;	REQUEST SWAP SCREEN
;
;	Set swap screen flag to refresh status
;
;==============================================================================
request_swap_screen	proc	near
		or	cs:[refresh_flag],SWAP_SCREEN
		ret
request_swap_screen	endp

;==============================================================================
;
;	REQUEST DELAY UPDATE SCREEN
;
;	Set delay counter for update screen
;
;==============================================================================
request_delay_update	proc	near
		mov	cs:[delay_update_count],DEFAULT_DELAY
		ret
request_delay_update	endp


;==============================================================================
;
;	MARK CURSOR CLEAR
;
;	Mark flag that cursor has been clear
;
;==============================================================================
mark_cursor_clear	proc	 near
		push	bx
		and	cs:[cursor_flag],CURSOR_CLEAR
		xor	bx,bx
		mov	bl,cs:[old_cursor_row]
		and	byte ptr cs:row_update_table[bx],NOT HAS_CURSOR		
		or	cs:[refresh_flag],UPDATE_CURSOR
		pop	bx
		ret
mark_cursor_clear	endp


;==============================================================================
;
;	SHOW CURSOR 
;
;	Recall cursor after cursor has been hide
;
;==============================================================================
show_cursor_rf	proc	near
		ret
show_cursor_rf	endp

;==============================================================================
;
;	HIDE CURSOR 
;
;	Temperary hide cursor on screen for rapid update screen
;
;==============================================================================
hide_cursor_rf	proc	near
		;
		;	If no cursor then do nothing
		;
		assume	ds:code
		test	cs:[cursor_flag],CURSOR_SET
		jz	hide_cursor_rf_x

		call	recall_cursor_rf
		call	mark_cursor_clear
		or	cs:[refresh_flag],UPDATE_CURSOR

hide_cursor_rf_x:
		ret
hide_cursor_rf	endp


;==============================================================================
;
;	HIDE STATUS 
;
;	Temperary hide status on screen for rapid update screen
;
;==============================================================================
hide_status_rf	proc	near
		push	es
		push	di
		push	si
		push	ds
		push	ax
		push	bx
		push	cx
		push	dx
		push	bp

		call	refresh_screen		;Update screen

		mov	ax,cs
		mov	ds,ax
		assume	ds:code
		xor	bx,bx

hide_status_rf_1:
		cmp	byte ptr row_update_table[bx],0
		jz	hide_status_rf_2
		call	refresh_row
		
hide_status_rf_2:
		inc	bx
		cmp	bx,MAX_ROW
		jb	hide_status_rf_1

hide_status_rf_x:

		pop	bp
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		pop	ds
		pop	si
		pop	di
		pop	es
		ret

hide_status_rf	endp

subttl		clean_screen_rf
page
;==============================================================================
;
;	CLEAN SCREEN
;
;	This procedure will make screen temperary no cursor & status 
;
;==============================================================================
clean_screen_rf	proc	near
		push	ds
		push	ax

		assume	ds:code
;		test	cs:refresh_flag2,UPDATE_SELECT_ROW
;		jz	clean_screen_rf_1
;		call	valid_screen_rf
;		jmp	clean_screen_rf_2
;		
clean_screen_rf_1:
		call	hide_cursor_rf
		call	hide_status_rf

clean_screen_rf_2:
		call	request_update_status
		call	request_delay_update

		pop	ax
		pop	ds
		ret

clean_screen_rf	endp


;==============================================================================
;
;	PAD BLANK
;
;	Write blank character on screen counted by pad_blank_count
;	DH = previous attribute
;
;==============================================================================
pad_blank	proc	near

		assume	ds:code
		mov	cx,di			;Save current write address
		mov	di,si			;Find true address
		sub	di,offset vc_3rd

		cmp	si,bp			;Is it end of row ?
		jne	pad_blank_1
		
		;
		;	End of row condition
		;
		sub	di,2			;Skip back to end row
		call	get_video_offset	;Return address in DI
		add	di,2			;Make address = end row+2
		jmp	pad_blank_2

pad_blank_1:	;
		;	Normal condition
		;
		call	get_video_offset	;Return true address in DI

pad_blank_2:	xchg	cx,di			;Recall current write address
		sub	cx,di			;Get offset different
		jne	pad_blank_3
		ret				;No more to write

pad_blank_3:	;
		;	Start write blank char 
		;		
		test	[cursor_flag],CURSOR_UPDATE
		jnz	pad_blank_5
		
		push	ax
		shr	cx,1			;/2 correct count

pad_blank_4:	;
		;	Write blank char loop
		;		
		mov	ah,dh
		call	write_blank
		add	di,2			;next column
		loop	pad_blank_4

		pop	ax
		ret	

pad_blank_5:	;
		;	Check for end of cursor
		;
		test	pad_blank_flag,BLANK_COUNT_PAD
		jnz	pad_blank_6
		add	di,cx
		ret

pad_blank_6:	;
		;	Check pad blank with blank count
		;
		push	bp
		sub	bp,2
		cmp	si,bp			;Is it end of row ?
		pop	bp
		je	pad_blank_7

		add	di,cx
pad_blank_7:	ret

pad_blank	endp	


;==============================================================================
;
;	COMBINE THAI CHARACTER
;
;	This procedure is called by Write_Thai to check sequence of character
;	thai at Level 1 ,between old char and new char
;
;	On entry  :-
;		char_mid ,attr_mid
;		char_up ,attr_up
;		char_top ,attr_top
;
;	On return :-
;		AL = Character ( NUL Ñ Ô Õ Ö × ç è é ê ë ì í COMBINE_CHAR)
;		CH = attribute top block 1
;		DH = attribute top block 2
;
;
;==============================================================================
combine_rf	proc	near
		
		assume	ds:code
		xor	bx,bx
		mov	bl,[char_up]
		sub	bl,0d1h			;'Ñ'
		mov	al,[char_top]
		sub	al,0e8h		     	;'è'
		add	al,combine_t25_tbl_2[bx]
		mov	ch,[attr_top]
		mov	dh,[attr_up]
		ret

combine_rf	endp

;==============================================================================
;
;	COMBINE THAI UM
;
;	This procedure is called by Write_Thai to check sequence of character
;	thai at Level 1 ,between old char and new char
;
;	On entry  :-
;		char_mid ,attr_mid
;		char_up ,attr_up
;		char_top ,attr_top
;
;	On return :-
;		AL = Character ( NUL Ñ Ô Õ Ö × ç è é ê ë ì í COMBINE_CHAR)
;		CH = attribute top block 1
;		DH = attribute top block 2
;
;
;==============================================================================
combine_um	proc	near
		
		assume	ds:code
		xor	bx,bx
		mov	bl,(0d3h - 0d1h)	;UM - 'Ñ'
		test	cl,HAS_TOP
		jz	combine_um_1		

		mov	al,[char_top]
		sub	al,0e8h		     	;'è'
		add	al,combine_t25_tbl_2[bx]
		mov	ch,[attr_top]
		mov	dh,ch
		ret

combine_um_1:
		mov	al,combine_t25_tbl_1[bx]
		mov	ch,[attr_mid]
		mov	dh,ch
		ret

combine_um	endp

;==============================================================================
;
;	WRITE CHARACTER IN REFRESH MODE
;
;	On entry:- 	SI = current read offset
;		     	Di = current write address
;
;	On exit	:- 	SI unchanged
;			DI update to next position
;
;==============================================================================
write_charf	proc	near
		assume	ds:code
		push	si		;save current offset

		mov	ax,[character_mid]
		mov	dl,[disp_attr_mid]
		call	write_middle

		test	cl,HAS_UP+HAS_TOP+HAS_BOTTOM+HAS_UM
		jz	write_charf_x
		
		;
		;	Write char combine
		;
		test	cl,HAS_COMBINE
		jz	write_charf_1

		call	combine_rf		;Make combine
		mov	ah,[attr_mid]
		call	write_vowel		;No more check,exit
		jmp	write_charf_x

write_charf_1:	;
		;	Write up block
		;
		test	cl,HAS_UP
		jz	write_charf_2

		mov	al,[char_up]		;Write character up
		mov	ch,[attr_up]		;No more check,exit
		mov	dh,ch
		call	write_vowel
		jmp	write_charf_x
		
write_charf_2:	;
		;	Write Char bottom
		;
		test	cl,HAS_BOTTOM
		jz	write_charf_3

		mov	ax,[character_bot]
		call	write_bottom

		;
		;	Write Char top after bottom
		;
		test	cl,HAS_TOP
		jz	write_charf_x
		mov	al,[char_top]
		mov	ch,[attr_top]
		mov	dh,ch
		call	write_vowel
		jmp	write_charf_x

write_charf_3:	;
		;	Write char UM
		;
		test	cl,HAS_UM
		jz	write_charf_4

		call	combine_um		;Write UM
		call	write_vowel
		add	di,2

		mov	ah,[attr_next]		;Write UA
		mov	al,[um_char]
		mov	dl,0			;display attribute
		call	write_middle		
		jmp	write_charf_x

write_charf_4:	;
		;	Write char top
		;
		test	cl,HAS_TOP
		jz	write_charf_x
		mov	al,[char_top]
		mov	ch,[attr_top]
		mov	dh,ch
		call	write_vowel

write_charf_x:
		add	di,2
		pop	si
		ret

write_charf	endp

;==============================================================================
;
;	GET CHARACTER ONE COLUMN
;
;	Get characters and attributes from input string. Amount of characters
;	is depend on thai display sequence check.
;
;	On entry  :-
;		AH = current attribute
;		AL = current character
;	     ES:SI = pointer to input string
;		BP = pointer to end of string
;
;	On return :-
;		SI = pointer to next character in string
;		CL = column information
;
;==============================================================================
get_char	proc	near
		;
		;	Set up get_char
		;
		assume	ds:code
		xor	cx,cx		      	;Clear CL = column info.
		xor	bx,bx			;Clear BX to make base
		add	si,2			;Next char

		mov	bl,al			;Make char base offset
		mov	al,video_disp_table[bx]	;Get display attribute
		mov	[disp_attr_mid],al	;Save to char in middle

		;
		;	Only sequence group 1 that can combine to other char
		;	So, Check group 1 before next tests
		;
		mov	al,thai_disp_seq_table[bx]
		cmp	al,SEQ_G01		
		je	get_char_1		;Go to next check
		ret	;jmp	get_char_x	;   else exit

get_char_1:	;------------------------------------------------------------
		;	Check end of string before get character no.2
		;------------------------------------------------------------
		cmp	si,bp			;Check end of row
		jb	get_char_1a		;Go to next check
		ret	;jmp	get_char_x	;   else exit

get_char_1a:	;
		test	[mode_option_2],ATTR_ADJUST
		jz	get_char_1b

		cmp	[check_blank],ACTIVE_MODE
		jne	get_char_1b

		cmp	ah,[si+1]
		je	get_char_1b
		ret	;jmp	get_char_x	;   else exit
		
get_char_1b:	;
		;	Sequence checking between char_mid and char no.2
		;
		mov	dh,al			;Keep char_mid sequence
		mov	bl,[si]			;Read char no.2
		mov	al,thai_disp_seq_table[bx]
		shl	dh,1			;Check by AND
		shl	dh,1			;  high nibble of char_mid
		shl	dh,1			;  low  nibble of char no.2
		shl	dh,1			;Zero set = invalid seq.
		and	dh,al
		jnz	get_char_2		;Combine OK, save it
		jmp	get_char_4		;Go to check SALA UM
		
get_char_2:	;------------------------------------------------------------
		;	Put character no.2 to correct position
		;------------------------------------------------------------
		mov	dh,al			;Keep char no.2 sequence
		mov	ax,[si]			;Get char no.2
		add	si,2			;Next char
		mov	bl,video_disp_table[bx]

		;
		;	Put character no.2 to top position if it ok
		;
		test	bl,ATTR_2+ATTR_3+ATTR_4	;attribute í è é ê ë ì
		jz	get_char_2a		;Check char up		
		mov	[character_top],ax
		mov	[disp_attr_top],bl
		or	cl,HAS_TOP
		jmp	get_char_4		;Go to check SALA UM

get_char_2a:	;
		;	Put character no.2 to up position if it ok
		;	
		test	bl,ATTR_1+ATTR_0	;check Ñ Ô Õ Ö × ç
		jz	get_char_2b		;check char bottom
		mov	[character_up],ax
		mov	[disp_attr_up],bl
		or	cl,HAS_UP
		jmp	get_char_3		;Go to get char no.3

get_char_2b:	;
		;	Put character no.2 to bottom position
		;
		mov	[character_bot],ax
		mov	[disp_attr_bot],bl
		or	cl,HAS_BOTTOM

get_char_3:	;------------------------------------------------------------
		;	Check end of string before get character no.3
		;------------------------------------------------------------
		cmp	si,bp			;Check end of row
		jb	get_char_3a		;Go to next check
		ret	;jmp	get_char_x	;   else exit

get_char_3a:	;
		test	[mode_option_2],ATTR_ADJUST
		jz	get_char_3b

		cmp	[check_blank],ACTIVE_MODE
		jne	get_char_3b

		cmp	ah,[si+1]
		je	get_char_3b
		ret	;jmp	get_char_x	;   else exit

get_char_3b:	;
		;	Sequence checking between char no.2 and char no.3
		;
		mov	bl,[si]			;Read char no.3
		mov	al,thai_disp_seq_table[bx]
		shl	dh,1			;Check by AND
		shl	dh,1			;  high nibble of char_1
		shl	dh,1			;  low  nibble of char_2
		shl	dh,1			;Zero set = invalid seq.
		and	dh,al
		jnz	get_char_3c		;Combine OK, save it
		jmp	get_char_4		;Go to check SALA UM
		
get_char_3c:	;
		;	Put character no.3 to top position only
		;
		mov	ax,[si]			;Get char no.3
		add	si,2			;Next char
		mov	bl,video_disp_table[bx]

		mov	[character_top],ax
		mov	[disp_attr_top],bl
		or	cl,HAS_TOP
		test	cl,HAS_BOTTOM
		jnz	get_char_x
		or	cl,HAS_COMBINE
		ret	;jmp	get_char_x	;   else exit

get_char_4:	;------------------------------------------------------------
		;	Check end of string before get SALA UM
		;------------------------------------------------------------
		cmp	si,bp			;Check end of row
		jb	get_char_4a		;Go to next check
		ret	;jmp	get_char_x	;   else exit

get_char_4a:	;
		test	[mode_option_2],ATTR_ADJUST
		jz	get_char_4b

		cmp	[check_blank],ACTIVE_MODE
		jne	get_char_4b

		cmp	ah,[si+1]
		je	get_char_4b
		ret	;jmp	get_char_x	;   else exit

get_char_4b:	;
		;	Check SALA UM	
		;
		cmp	byte ptr [si],0d3h
		je	get_char_4c
		ret	;jmp	get_char_x	;   else exit

get_char_4c:	;
		;	Allow SALA UM if no up ,top or bottom char
		;
		cmp	[um_char],0d3h
		je	get_char_x		

		test	cl,HAS_COMBINE+HAS_TOP+HAS_UP+HAS_BOTTOM
		jz	get_char_4d		;Go to get SALA UM
		
		;
		;	Allow SALA UM if no up or bottom char
		;	and has top char with attr_3
		;
		test	cl,HAS_UP+HAS_BOTTOM
		jnz	get_char_x		;Exit
		test	cl,HAS_TOP
		jz	get_char_x		;Exit
		test	bl,ATTR_3
		jz	get_char_x

get_char_4d:	;
		;	SALA UM OK
		;
		mov	ax,[si]	 		;Keep character and attribute
		mov	[character_next],ax
		add	si,2			;Next char
		or	cl,HAS_UM

get_char_x:	;
		ret

get_char	endp

;==============================================================================
;
;	CHECK CHANGE ATTRIBUTE
;
;	Check attribute in AH and BH. if they are different and option ok
;	then write blank character if necessary.
;	On entry  :-
;		AL = next character
;		AH = next attribute
;		DH = previous attribute
;
;==============================================================================
check_chg_attr	proc	near
		;
		;	Check attribute	change
		;
		assume	ds:code
		cmp	ah,dh			;Check next=previous attr.
		jne	check_chg_attr_1	;Go to check option
		ret				;Return if equal

check_chg_attr_1:
		test	[mode_option_2],ATTR_ADJUST
		jnz	check_chg_attr_2	
		ret				;Return option not allow

check_chg_attr_2:
		cmp	[check_blank],ACTIVE_MODE
		je	check_chg_attr_3
		ret

check_chg_attr_3:
		; supoat* after v.1.10 support /c option
		; don't treat 09 attribute make pad blank occured
		;
		cmp	[video_handle],HANDLE_1
		jne	check_chg_attr_4
		cmp	ah,09h		;underline(cursor)
		je	check_chg_attr_x
		cmp	dh,09h		;underline(cursor)
		je	check_chg_attr_x
check_chg_attr_4:
		jmp	pad_blank		;Write with attribute in DH

check_chg_attr_x:
		ret

check_chg_attr	endp
		   
;==============================================================================
;
;	CHECK DEFINE BLANK
;
;	Check character in AL with display attribute in table and convert it
;	to blank character if necessary.
;	On entry  :-
;		AL = input character
;
;	On exit   :-
;		AL = converted character
;
;==============================================================================
check_def_blank	proc	near
		;
		;	Check define blank character
		;
		assume	ds:code
		;
		;	there is one bug in TSM 1.10 when use /C option
		;	the letter 'b' wll convert to blank charcater
		;	when conect to online in emulation program v3.
		;	I think that pad_blank_table is corrupted
		;
		xor	bx,bx			;Clear base index
		mov	bl,al
		mov	bl,pad_blank_table[bx]	;Get display attribute
		test	bl,[mask_dbc_byte]
		jnz	check_def_blank_1			
		ret

check_def_blank_1:
		cmp	al,'a'
		jb	check_def_blank_2
		cmp	al,'z'
		ja	check_def_blank_2
		ret

;		cmp	al,'b'
;		jne	check_def_blank_2
;		call	beep
;		call	beep
;		mov	al,'#'
;
check_def_blank_2:
		;
		;	Change the character to blank
		;
		mov	al,SPACE 		
check_def_blank_x:
		ret

check_def_blank	endp

;==============================================================================
;
;	CHECK PAD BLANK
;
;	Check character and attribute in AX with display attribute in table
;	Write blanks if pad blank conditons occur.
;	On entry  :-
;		AL = next character
;		AH = next attribute
;		DH = previous attribute
;
;==============================================================================
check_pad_blank	proc	near
		;
		;	Check special character
		;
		assume	ds:code
		xor	bx,bx			;Clear base offset
		mov	bl,al			;Use character index
		mov	bl,pad_blank_table[bx]	;Look up table
		test	bl,[mask_spe_byte]
 		jz	check_pad_blank_1	;Check next condition
 		jmp	check_pad_blank_2	;Go to write blank

check_pad_blank_1:
		;
		;	Check special attribute
		;
		mov	bl,ah		      	;Use attribute index
		mov	bl,pad_blank_table[bx]	;Look up
		test	bl,[mask_atb_byte]
 		jnz	check_pad_blank_2	;Go to write blank
		ret

check_pad_blank_2:
		test	[mode_option_2],SPECHAR_ADJUST
		jnz	check_pad_blank_3	
		ret				;Return option not allow

check_pad_blank_3:
		cmp	[check_blank],ACTIVE_MODE
		je	check_pad_blank_4
		ret	

check_pad_blank_4:
		jmp	pad_blank		;Write with attribute in DH

check_pad_blank	endp

;==============================================================================
;
;	CHECK COUNT BLANK
;
;	Count consequence blank on screen if count reachs goal then pad blank
;
;==============================================================================
check_count_blank	proc	near
		;
		;	Check next character is blank
		;
		assume	ds:code
		cmp	al,SPACE
		je	check_count_blank_1	;Go to count blank
		mov	[seq_blank_count],0	;Clear count
		ret

check_count_blank_1:	
		;
		;	Count blank 
		;
		inc	[seq_blank_count]
		mov	cl,[chk_blk_cnt]		;Get blank count
		cmp	cl,[seq_blank_count]
		je	check_count_blank_2
		ret	

check_count_blank_2:	
		;
		;	Mark blank
		;
		cmp	[check_blank],ACTIVE_MODE
		je	check_count_blank_3
		ret	

check_count_blank_3:
		mov	[seq_blank_count],1
		mov	dh,ah
		or	[pad_blank_flag],BLANK_COUNT_PAD
		call	pad_blank
		and	[pad_blank_flag],NOT BLANK_COUNT_PAD
		ret

check_count_blank	endp

;==============================================================================
;
;	REFRESH COLUMN
;
;	Rewrite one column row on screen
;	On entry  :-
;		DS:SI = pointer to source string
;		   BP = end of source string
;		   DI = address to write screen
;
;==============================================================================
refresh_col	proc	near
		;
		;	Check pad blank conditions with next character.
		;	If the conditions occurs,write blanks before the
		;	next character.
		;
		assume	ds:code
		mov	ax,[si]			;Get character & attribute
		mov	dh,[si-1]		;Get previous attribute

		call	check_chg_attr		;Check attribute change
		call	check_def_blank		;Convert char to blank
		mov	character_mid,ax	;Save result of convertion

		call	check_pad_blank		;Check pad blank conditions
		call	check_count_blank	;check count blank condition
		
		call	get_char		;Get combine
						;Return CL = column info
		call	write_charf

		cmp	si,bp
		jb	refresh_col

		mov	dh,[si-1]		;Get previous attribute
		jmp	pad_blank

refresh_col	endp


;==============================================================================
;
;	REFRESH ROW
;
;	Rewrite the specify row on screen
;	On entry  :-
;		BX = row number
;
;==============================================================================
refresh_row	proc	near
		push	ds
		push	es
		push	bx
		push	di
		push	si

		mov	ax,cs			;Set up segments
		mov	ds,ax
		assume	ds:code

		;
		;	Find offset for row number
		;
		mov	al,ROW_SIZE	
		mul	bl
		mov	di,ax			;Get write address

		add	ax,offset vc_3rd	
		mov	si,ax			;start row offset
		mov	bp,ax
		add	bp,ROW_SIZE		;end row offset

		;
		;	Set up write address
		;
		mov	es,[video_seg]
		call	get_video_offset	;Return on DI
		
		mov	seq_blank_count,0
		mov	byte ptr row_update_table[bx],0		;mark clear
		call	refresh_col

		pop	si
		pop	di
		pop	bx
		pop	es
		pop	ds
		ret

refresh_row	endp

;==============================================================================
;
;	REFRESH SCREEN
;
;	Rewrite row which has changed its content on screen
;
;==============================================================================
refresh_screen	proc	near
		;
		;	Compare Video buffer & Save buffer
		;
		push	ds
		assume	ds:code
		mov	ax,cs
		mov	es,ax
		
		mov	ds,cs:[vc3_seg]
		xor	bx,bx			;Start at top row
		xor	si,si			;Start at begining segment
		mov	di,offset vc_3rd

		
		;
		;	Test refesh mode
		;
	 	mov	al,cs:[refresh_flag2]
	 	test	al,UPDATE_REQUEST_ROW
		jz	refresh_screen_0
		jmp	refresh_screen_5

refresh_screen_0:
	 	test	al,UPDATE_SELECT_ROW
		jz	refresh_screen_0a
		jmp	refresh_screen_4

refresh_screen_0a:
	 	test	al,REDRAW_SCREEN
		jz	refresh_screen_0b
		jmp	refresh_screen_3

refresh_screen_0b:
	 	test	cs:[refresh_flag],UPDATE_SCREEN
		jnz	refresh_screen_2

refresh_screen_1:;******************************
		;
		;	Normal Refresh Row
		;	(compare rows, update rows, rewrite rows)
		;
		mov	cx,MAX_COL		;Row size
		repe	cmpsw		
		je	refresh_screen_1a		

		inc	cx		     	;Adjust count by 1
		sub	si,2			;Adjust source by 1 word
		sub	di,2			;Adjust target by 1 word
		rep	movsw			;Update row buffer

		call	refresh_row		;Rewrite this row

refresh_screen_1a:
		inc	bx			;Next row	
		cmp	bx,MAX_ROW
		jb	refresh_screen_1
		jmp	refresh_screen_x	;exit
				
refresh_screen_2:;*******************************
		;
		;	UPDATE SCREEN
		;	(not compare rows, not update rows, rewrite all rows)
		;
		call	refresh_row		;Rewrite this row

		inc	bx			;Next row	
		cmp	bx,MAX_ROW
		jb	refresh_screen_2

	 	and	cs:[refresh_flag],NOT UPDATE_SCREEN
		jmp	refresh_screen_x	;exit

refresh_screen_3:;*******************************
		;
		;	REDRAW SCREEN
		;	(not compare rows, update all rows, rewrite all rows)
		;
		mov	cx,MAX_COL		;Row size
		rep	movsw			;Update row buffer

		call	refresh_row		;Rewrite this row

		inc	bx			;Next row	
		cmp	bx,MAX_ROW
		jb	refresh_screen_3

	 	and	cs:[refresh_flag2],NOT REDRAW_SCREEN
		jmp	refresh_screen_x	;exit

refresh_screen_4:;*******************************
		;
		;	UPDATE SELECT ROW
		;	(compare a row, update a row, rewrite a row)
		;
		test	cs:select_row_update_table[bx],NEED_UPDATE
		jnz	refresh_screen_4a

		add	si,ROW_SIZE
		add	di,ROW_SIZE
		jmp	refresh_screen_4b

refresh_screen_4a:
		mov	cx,MAX_COL		;Row size
		repe	cmpsw		
		je	refresh_screen_4b		

		inc	cx		     	;Adjust count by 1
		sub	si,2			;Adjust source by 1 word
		sub	di,2			;Adjust target by 1 word
		rep	movsw			;Update row buffer
		call	refresh_row		;Rewrite this row

refresh_screen_4b:
		inc	bx			;Next row	
		cmp	bx,MAX_ROW
		jb	refresh_screen_4
		jmp	refresh_screen_x	;exit
				
refresh_screen_5:;*******************************
		;
		;	UPDATE REQUEST ROW
		;	(compare rows, update rows, rewrite rows
		;	 ,only rows marked NEED_UPDATE and clear this bit
		;	  after finish update )
		;
		test	cs:select_row_update_table[bx],NEED_UPDATE
		jnz	refresh_screen_5a

		add	si,ROW_SIZE
		add	di,ROW_SIZE
		jmp	refresh_screen_5b

refresh_screen_5a:
		mov	cx,MAX_COL		;Row size
		repe	cmpsw		
		je	refresh_screen_5b		

		inc	cx		     	;Adjust count by 1
		sub	si,2			;Adjust source by 1 word
		sub	di,2			;Adjust target by 1 word
		rep	movsw			;Update row buffer
		call	refresh_row		;Rewrite this row

refresh_screen_5b:
		and	cs:select_row_update_table[bx],NOT NEED_UPDATE
		inc	bx			;Next row	
		cmp	bx,MAX_ROW
		jb	refresh_screen_5
		jmp	refresh_screen_x	;exit
				
refresh_screen_x:;*******************************
		;
		;	Exit
		;
		pop	ds
		ret
refresh_screen	endp


;==============================================================================
;
;	Get Real Cursor Refresh
;	Return DX = cursor position row,column
;
;==============================================================================
get_real_cursor_rf	proc	near
		assume	ds:code
		call	get_real_cursor_posn	;Return DX = cursor position
						;	AX = real offset
		cmp	[video_type],TGAP_DEVICE
		je	get_real_cursor_rf_1

		cmp	[video_type],IRC_DEVICE
		je	get_real_cursor_rf_1

		mov	bx,ax
		shl	bx,1			;make video offset
		cmp	bx,word ptr [video_offset_table]
		jae	get_real_cursor_rf_1
		jmp	get_real_cursor_rf_x

get_real_cursor_rf_1:
		cmp	ax,[cursor_bias]	;Is it bios set ?
		je	get_real_cursor_rf_2	;yes

		cmp	ax,[cursor_last_set]
		je	get_real_cursor_rf_3
		jmp	get_real_cursor_rf_x

get_real_cursor_rf_2:
		push	ds
		mov	dx,bios_data
		mov	ds,dx
		assume	ds:bios_data
		mov	dx,[cursor_posn]
		pop	ds
		jmp	get_real_cursor_rf_x

get_real_cursor_rf_3:
		mov	dx,[old_cursor_position]

get_real_cursor_rf_x:
		cmp	dh,MAX_ROW
		jae	get_real_cursor_rf_x1
		or	[cursor_flag],CURSOR_INPAGE
		ret
get_real_cursor_rf_x1:
		and	[cursor_flag],NOT CURSOR_INPAGE
		ret

get_real_cursor_rf	endp


;==============================================================================
;
;	FIND CURSOR
;
;	Find cursor address on current row
;
;==============================================================================
find_cursor	proc	near

		assume	ds:code
		mov	ax,[si]			;Get character & attribute
		mov	dh,[si-1]		;Get previous attribute

		call	check_chg_attr		;Check attribute change
		call	check_def_blank		;Convert char to blank
		mov	character_mid,ax	;Save result of convertion

		call	check_pad_blank		;Check pad blank conditions
		call	check_count_blank	;check count blank condition

		call	get_char		;Get combine
						;Return CL = column info

		cmp	si,bp			;if position found 
		jae	find_cursor_1		;then write cursor

		add	di,2			;skip write address
		test	cl,HAS_UM		;check UM
		jz	find_cursor

		add	di,2			;skip next for UM
		jmp	find_cursor

find_cursor_1:	;
		;    	Write cursor on screen
		;
		test	cl,HAS_UM		;check UM
		jz	find_cursor_2

		add	di,2			;skip next for UM

find_cursor_2:	;
		call	write_cursor_rf
		ret

find_cursor	endp

;==============================================================================
;
;	REFRESH CURSOR
;
;	Update cursor position on screen
;
;==============================================================================
refresh_cursor_rf	proc	near

		push	ds
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		call	get_real_cursor_rf	;Return DX

		test	[cursor_flag],CURSOR_INPAGE
		jz	refresh_cursor_rf_x	;no cursor

		test	[cursor_flag],CURSOR_VISIBLE
		jz	refresh_cursor_rf_x	;no cursor

		xor	bx,bx
		mov	bl,[old_cursor_row]
		test	byte ptr row_update_table[bx],HAS_CURSOR
		jz	refresh_cursor_rf_2	;Must write cursor

		cmp	dx,[old_cursor_position]
		jne	refresh_cursor_rf_1
		
		test	[refresh_flag],UPDATE_CURSOR		
		jz	refresh_cursor_rf_x

		test	[cursor_flag],CURSOR_SET
		jz	refresh_cursor_rf_2

refresh_cursor_rf_1:
		call	recall_cursor_rf
		call	mark_cursor_clear

refresh_cursor_rf_2:
		mov	[old_cursor_position],dx	;update position
		xor	bx,bx
		mov	bl,dh
		or	byte ptr row_update_table[bx],HAS_CURSOR

		call	get_vc_offset		;Convert DX to DI
		mov	bp,di			;Set end of string

		mov	dl,0			;Start from first column
		call	get_vc_offset		;Return vc offset in DI

		mov	si,di			;Set SI = start address
		call	get_video_offset	;Return DI = write address
		add	si,offset vc_3rd	;BIAS
		add	bp,offset vc_3rd+2	;BIAS+2

		or	[cursor_flag],CURSOR_UPDATE
		call	find_cursor
		and	[cursor_flag],NOT CURSOR_UPDATE
		or	[cursor_flag],CURSOR_SET
		and	[refresh_flag],NOT UPDATE_CURSOR
refresh_cursor_rf_x:
		pop	ds
		ret

refresh_cursor_rf	endp

;==============================================================================
;
;	SHOW MESSAGE
;
;	Write a messsage on screen
;	Input
;		DS:SI = message pointer
;		DI = offset vc ram address
;		AH = attribute
;
;==============================================================================
show_msg_rf	proc	near
		assume	ds:code
		lodsb
		xor	cx,cx
		mov	cl,al
		mov	dl,0			;display attr
		mov	es,[video_seg]

show_msg_rf_1:
		lodsb
		push	ax
		push	cx
		push	dx
		push	si
		call	write_middle
		add	di,2
		pop	si
		pop	dx
		pop	cx
		pop	ax
		loop	show_msg_rf_1		

		ret
show_msg_rf	endp

;==============================================================================
;
;	SHOW THAI KEY
;
;	Control write Thai key status screen
;
;==============================================================================
show_thaik_rf	proc	near

		assume	ds:code
		mov	dx,[thai_posn]		;get row of thai key
		xor	bx,bx
		mov	bl,dh

		;
		;	Check rewrite status
		;
		test	[refresh_flag],UPDATE_STATUS
		jnz	show_thaik_rf_1		;Rewrite ok

		test	byte ptr row_update_table[bx],HAS_THAI
		jz	show_thaik_rf_1		;NO

		mov	al,[thai_mode]		;has mode changed?
		cmp	al,[previous_thai_mode]	;yes,go to rewrite
		je	show_thaik_rf_x		;exit

		;
		;	Check for necessary to clear status
		;
		cmp	[previous_thai_mode],FALSE	;Thai off ?
		je	show_thaik_rf_1		
		
		;
		;	Now has been status on screen
		;
		cmp	[thai_mode],FALSE		;Thai off ?
		jne	show_thaik_rf_1
		call	refresh_row		;So,clear status
		
show_thaik_rf_1:;
		;	Old status has been clear ,so write it if necessary
		;
		mov	al,[thai_mode]		;get current status
		mov	[previous_thai_mode],al	;save it
		cmp	al,TRUE			;Thai on ?
		jne	show_thaik_rf_x		;exit

		;
		;	Write message
		;
		or	byte ptr row_update_table[bx],HAS_THAI
		mov	si,offset thai_msg
		mov	di,[act_thai_posn]
		mov	ah,[thai_attr]
		call	show_msg_rf

show_thaik_rf_x:
		ret
show_thaik_rf	endp

;==============================================================================
;
;	REFRESH STATUS
;
;	Control write keyboard status on screen
;
;==============================================================================
refresh_status_rf	proc	near

		assume	ds:code

		mov	ax,bios_data
		mov	es,ax
		assume	es:bios_data
		mov	al,es:[kb_flag]
		mov	[current_kb_flag],al
		
		test	[disp_status],THAI_STATUS
		jz	refresh_status_rf_1
		call	show_thaik_rf

refresh_status_rf_1:
refresh_status_rf_x:
		and	[refresh_flag],NOT UPDATE_STATUS
		ret

refresh_status_rf	endp


;; *********************************
;; This portion of code don't active
;;**********************************
;;
;;refresh_status_rf_1:
;;		test	[disp_status],NUM_STATUS
;;		jz	refresh_status_rf_2
;;		call	show_numlk_rf
;;
;;refresh_status_rf_2:
;;		test	[disp_status],SCROLL_STATUS
;;		jz	refresh_status_rf_3
;;		call	show_scrlk_rf
;;
;;refresh_status_rf_3:
;;		test	[disp_status],CAPS_STATUS
;;		jz	refresh_status_rf_4
;;		call	show_caplk_rf
;;
;;refresh_status_rf_4:
;;		test	[disp_status],INSERT_STATUS
;;		jz	refresh_status_rf_5
;;		call	show_instk_rf
;;
;;refresh_status_rf_5:
;;		test	[disp_status],TIMER_STATUS
;;		jz	refresh_status_rf_x
;;		call	show_time_rf
;;
;;
;;refresh_status_rf_x:
;;		and	[refresh_flag],NOT UPDATE_STATUS
;;		ret
;;
;;refresh_status_rf	endp
;;

subttl		thai_refresh
page
;==============================================================================
;
;	THAI REFRESH MODE 
;
;	This procedure control write screen in Thai refresh mode
;
;==============================================================================
thai_refresh	proc	near
		cld
		push	es
		push	di
		push	si
		push	ds
		push	ax
		push	bx
		push	cx
		push	dx
		push	bp

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

thai_refresh_1:	;********************************
		;
		;	Screen refresh preiod
		;
		test	[refresh_flag],DISABLE_SCREEN
		jz	thai_refresh_1a
		jmp	thai_refresh_x		;Disable screen = Disable all

thai_refresh_1a:
		test	[refresh_flag],SWAP_SCREEN
		jz	thai_refresh_1b
		call	turnoff_screen

thai_refresh_1b:
		call	refresh_screen		;Update screen

		test	[refresh_flag],SWAP_SCREEN
		jz	thai_refresh_2

		call	turnon_screen
		and	[refresh_flag],NOT SWAP_SCREEN

thai_refresh_2:	;*******************************
		;
		;	Status refresh preiod
		;
		test	[refresh_flag],DISABLE_STATUS
		jnz	thai_refresh_3

		call	refresh_status_rf	;Rewrite status line

thai_refresh_3:	;*******************************
		;
		;	Cursor refresh preiod
		;
		test	[refresh_flag],DISABLE_CURSOR
		jnz	thai_refresh_x

		call	refresh_cursor_rf	;Rewrite cursor position

thai_refresh_x:	;*******************************
		;
		;	Exit
		;
		pop	bp
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		pop	ds
		pop	si
		pop	di
		pop	es
		ret

thai_refresh	endp

;============================================================================
; check_kbusy : check if keyboard is fulled
; 	return ZF set if keyboard is not fulled
;
check_kbusy	proc	near
		;
		;	Port 064h does not work on PS/2 Model 30
		;
		cmp	cs:IBM_model_byte,PS2_MODEL_30
		jz	check_kbusy_x

		push	ax
		in	al,064h
		test	al,2
		pop	ax
check_kbusy_x:
		ret
check_kbusy	endp

;============================================================================
; check_kdisable : check if current process disable keyboard interrupt
; 	return ZF set if keyboard is not disable
;
check_kdisable	proc	near
		push	ax		;save
		in	al,21h
		test	al,2
		pop	ax
		ret
check_kdisable	endp


subttl		int_timer
page
;==============================================================================
;
;	INTERRUPT 8 HANDLE TIMER
;
;==============================================================================
int_timer	proc	far

		push	ax
		push	ds

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		pushf
		call	[save_int08]		;Call old interrupt timer
		cli

		test	[refresh_flag],REFRESH_WORKING
		jnz	int_timer_exit 		;exit

		cmp	[ignore_KB_port],TRUE	;true only /c option
		je	int_timer_0

		call	check_kdisable
		jnz	int_timer_exit 		;exit if disable
		
		call	check_kbusy
		jz	int_timer_0 		;not busy


int_timer_exit:	;
		;	Exit
		;
		jmp	int_timer_x 		;exit


int_timer_0:	;
		;	Check gate data 
		;
		cmp	[program_busy],0
		jne	int_timer_exit 		;exit

		cmp	[int9_busy],0
		jne	int_timer_exit 		;exit

		cmp	[tsm_gate],0		;Is TSM channel busy ?
		jnz	int_timer_exit 		;exit

		cmp	[tos_gate],0		;Is TOS busy ?
		jnz	int_timer_exit 		;exit

		cmp	[video_gate],0		;Is int 10h busy ?
		jnz	int_timer_exit 		;exit

		call	check_text_mode		;Are we in text mode ?
		jnz	int_timer_exit		;exit

		cmp	[video_handle],HANDLE_3
		je	int_timer_1

		cmp	[video_handle],HANDLE_1
		ja	int_timer_exit		;exit

		cmp	[video_mode],THAI_VIDEO
		jne	int_timer_exit		;exit

int_timer_1:	;
		;	Check wait time
		;
		cmp	[delay_update_count],0
		je	int_timer_1a

		dec	[delay_update_count]	;count down
		jmp	int_timer_x

int_timer_1a:	;
		;	Check predefine timer delay
		;
		cmp	[timer_delay],0
		je	int_timer_2

		;
		;	Set interval for next times
		;		
		push	ax
		mov	al,[timer_delay]
		mov	[delay_update_count],al
		pop	ax

int_timer_2:	;
		;	Prevent from reentrance 
		;
		cli
		or	[refresh_flag],REFRESH_WORKING
		sti

		cmp	[enable_real_cursor],ON
		je	int_timer_2a
		call	turnoff_cursor		;hide real cursor

int_timer_2a:	;
		cmp	[enable_correct_crt_start],ON
		jne	int_timer_2b
		call	correct_crt_start
		
int_timer_2b:	;
		cmp	[video_handle],HANDLE_3
		jne	int_timer_3

		;
		;	Thai 25 line mode
		;
		call	thai25_support		;for thai 25 mode
		jmp	int_timer_4

int_timer_3:	;
		;	Thai refresh mode
		;
		call	thai_refresh
int_timer_4: 
		cli
		and	[refresh_flag],NOT REFRESH_WORKING
		sti

int_timer_x:
		pop	ds
		pop	ax
		iret

int_timer	endp



;
; Show Hex
; input DI = 4 hex number
;       AX = offset on B000 segment
;
;hex_table	db	'0123456789ABCDEF'
;show_1		proc	near
;		and	al,0fh
;		xlat	cs:[bx]
;		mov	ah,70h		;rev attr
;		mov	es:[di],ax
;		add	di,2
;		ret		
;show_1		endp
;
;show_2		proc	near
;		push	ax
;		mov	ax,0720h
;		mov	es:[di],ax
;		mov	es:[di+2],ax
;		mov	es:[di+4],ax
;		mov	es:[di+6],ax
;		pop	ax
;		ret
;show_2		endp
;
;public	show_hex
;show_hex	proc	near
;		push	ax
;		push	bx
;		push	cx
;		push	dx
;		push	di
;		push	es
;
;		mov	dx,di	;hex
;		mov	di,ax	;addr
;		
;		mov	ax,cs:[vc3_seg]
;		mov	es,ax
;		call	show_2	;clear
;
;		mov	bx,offset hex_table
;		mov	cl,4		;shift
;		; 1 nibble
;		mov	al,dh
;		shr	al,cl
;		call	show_1
;				
;		; 2 nibble
;		mov	al,dh
;		call	show_1
;		
;		; 3 nibble
;		mov	al,dl
;		shr	al,cl
;		call	show_1
;				
;		; 4 nibble
;		mov	al,dl
;		call	show_1
;
;		pop	es
;		pop	di
;		pop	dx
;		pop	cx
;		pop	bx
;		pop	ax
;		ret
;show_hex	endp
;

code		ends
end




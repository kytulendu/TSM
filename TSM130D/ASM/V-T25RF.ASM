page	60,132
Title	V-T25RF.ASM --- Video Thai 25 line refresh support routine
;============================================================================
;
;
;	Program : V-T25RF.ASM
;	Purpose : This module support Thai 25 line in  refresh mode
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: Jan 15, 1988
;	Last update	:
;
;				
;	Tools		: MASM Version 4.0
;			: LINK Version 3.51
;
;
;	Compile Method	: MASM V-T25IRF;
;
;============================================================================

include	tsm.inc			;common equates include file.
ifdef debug
include	v-t25rf.pub
endif

public	thai25_support
public	hide_cursor_t25
public	hide_status_t25
public	show_cursor_t25
public	set_cursor_type_t25
public	set_cursor_posn_t25
public	prepare_scroll_t25

extrn	check_hide_cursor_ega	:NEAR
extrn	get_vc_offset		:NEAR
extrn	get_video_offset	:NEAR
extrn	get_position_offset	:NEAR
extrn	recall_cursor_t25	:NEAR
extrn	write_cursor_t25	:NEAR
extrn	write_middle		:NEAR
extrn	write_thai		:NEAR
extrn	set_cursor_type		:NEAR
extrn	set_cursor_posn		:NEAR

extrn	request_update_screen	:NEAR
extrn	request_update_status	:NEAR
extrn	request_update_cursor	:NEAR
extrn	request_delay_update	:NEAR
extrn	mark_cursor_clear	:NEAR

extrn	thai_mode		:BYTE
extrn	video_mode		:BYTE
extrn	video_handle		:BYTE
extrn	video_seg		:WORD
extrn	vc3_seg			:WORD
extrn	font_block		:BYTE
extrn	video_type		:BYTE
extrn	monitor_type		:BYTE
extrn	thai_text_crt_mode	:BYTE
extrn	enable_real_cursor	:BYTE
extrn	current_cursor_type	:WORD
extrn	cursor_dash_set		:WORD
extrn	cursor_block_set	:WORD
extrn	cursor_bias		:WORD
extrn	vc3_buffer_seg		:WORD
extrn	vc_3rd			:WORD

extrn	row_update_table	:BYTE	
extrn	message_status		:BYTE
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

extrn	previous_thai_mode	:BYTE
extrn	previous_kb_flag	:BYTE
extrn	current_kb_flag		:BYTE
extrn	cursor_dash_position	:WORD
extrn	old_cursor_position	:WORD
extrn	old_cursor_column	:BYTE
extrn	old_cursor_row		:BYTE
extrn	cursor_flag		:BYTE
extrn	refresh_flag		:BYTE
extrn	delay_update_count	:BYTE
extrn	message_status		:BYTE


code		segment	para public 'code'
		assume	cs:code,ds:code

subttl		thai25_support
page
;==============================================================================
;
;	THAI 25 LINE SUPPORT
;
;	This procedure control write cursor in Thai 25 line mode
;
;==============================================================================
thai25_support	proc	near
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

		call	refresh_status_t25
		call	refresh_cursor_t25

thai25_support_x:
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

thai25_support	endp

;==============================================================================
;
;	REFRESH CURSOR
;
;	Update cursor position on screen
;
;==============================================================================
refresh_cursor_t25	proc	near
		push	ds
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		test	refresh_flag,UPDATE_CURSOR
		jz	refresh_cursor_t25_x

		test	cursor_flag,CURSOR_INPAGE
		jz	refresh_cursor_t25_x

		test	cursor_flag,CURSOR_VISIBLE
		jz	refresh_cursor_t25_x

		test	cursor_flag,CURSOR_SET
		jz	refresh_cursor_t25_1

		call	recall_cursor_t25
		call	mark_cursor_clear

refresh_cursor_t25_1:
		call	write_cursor_t25		

		xor	bx,bx
		mov	bl,old_cursor_row
		or	byte ptr row_update_table[bx],HAS_CURSOR
		or	cursor_flag,CURSOR_SET
		cli
		and	refresh_flag,NOT UPDATE_CURSOR
		sti
refresh_cursor_t25_x:
		pop	ds
		ret

refresh_cursor_t25	endp


subttl		clean_screen_t25
page
;==============================================================================
;
;	CLEAN SCREEN
;
;	This procedure will make screen temperary no cursor & status 
;
;==============================================================================
clean_screen_t25	proc	near
		push	ds
		push	ax

		call	hide_cursor_t25
		call	hide_status_t25
		call	request_update_status
 		call	request_delay_update

		pop	ax
		pop	ds
		ret

clean_screen_t25	endp

;==============================================================================
;
;	SHOW CURSOR 
;
;	Recall cursor after cursor has been hide
;
;==============================================================================
show_cursor_t25	proc	near
		ret
show_cursor_t25	endp

;==============================================================================
;
;	HIDE CURSOR 
;
;	Temperary hide cursor on screen for rapid update screen
;
;==============================================================================
hide_cursor_t25	proc	near
		;
		;	If no cursor then do nothing
		;
		assume	ds:code
		test	cs:cursor_flag,CURSOR_SET
		jz	hide_cursor_t25_x

		call	recall_cursor_t25
		call	mark_cursor_clear
		call	request_update_cursor

hide_cursor_t25_x:
		ret
hide_cursor_t25	endp


;==============================================================================
;
;	HIDE STATUS 
;
;	Temperary hide status on screen for rapid update screen
;
;==============================================================================
hide_status_t25	proc	near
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

		test	mode_option_2,DISABLE_MSTATUS
		jnz	hide_status_t25_x

		test	disp_status,THAI_STATUS
		jz	hide_status_t25_1

		test	message_status,THAI_STATUS
		jz	hide_status_t25_1

		mov	si,offset thai_msg
		mov	dx,thai_posn
		call	recall_vc_t25
		and	message_status,NOT THAI_STATUS

hide_status_t25_1:
		test	disp_status,NUM_STATUS
		jz	hide_status_t25_2
;		call	show_numlk_t25

hide_status_t25_2:
		test	disp_status,SCROLL_STATUS
		jz	hide_status_t25_3
;		call	show_scrlk_t25

hide_status_t25_3:
		test	disp_status,CAPS_STATUS
		jz	hide_status_t25_4
;		call	show_caplk_t25

hide_status_t25_4:
		test	disp_status,INSERT_STATUS
		jz	hide_status_t25_5
;		call	show_instk_t25

hide_status_t25_5:
		test	disp_status,TIMER_STATUS
		jz	hide_status_t25_x
;		call	show_time_t25

hide_status_t25_x:
		cli
		and	refresh_flag,NOT UPDATE_STATUS
		sti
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

hide_status_t25	endp

;==============================================================================
;
;	EXAM MESSAGE
;
;	Check Write a messsage on screen
;	Input
;		DS:SI = message pointer
;		DI = offset vc ram address
;		AH = attribute
;
;==============================================================================
exam_msg_t25	proc	near
		
		push	bx
		lodsb
		xor	cx,cx
		mov	cl,al
		mov	es,video_seg

		mov	bx,PAGE_SIZE		;Point to middle 
		cmp	cs:video_type,TGAP_DEVICE
		je	exam_msg_t25_1
		cmp	cs:video_type,IRC_DEVICE
		je	exam_msg_t25_1

		push	ax
		mov	al,cs:font_block
		sub	al,3			;MIDDLE BLOCK 1
		mov	bl,ROW_SIZE
		mul	bl
		mov	bx,ax
		pop	ax

exam_msg_t25_1:
		lodsb	;check only character
		cmp	al,es:[di+bx]
		jne	exam_msg_t25_x
		add	di,2
		loop	exam_msg_t25_1		

		clc
		pop	bx
		ret
exam_msg_t25_x:
		stc
		pop	bx
		ret
exam_msg_t25	endp

;==============================================================================
;
;	RECALL VC
;
;	Rewrite VC character on screen
;	Input
;		DS:SI = message pointer
;		DX    = message position
;
;==============================================================================
recall_vc_t25	proc	near
		
		call	get_vc_offset
		lodsb
		xor	cx,cx
		mov	cl,al

recall_vc_t25_1:
		push	di			;SAVE CURRENT POSITION
		push	cx			;SAVE COUNTER OF THIS LOOP
		call	write_thai		;REDRAW CHAR
		pop	cx
		pop	di
		add	di,2			;SKIP TO NEXT CHAR
		loop	recall_vc_t25_1		;UNTIL END ROW

		ret
recall_vc_t25	endp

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
show_msg_t25	proc	near
		lodsb
		xor	cx,cx
		mov	cl,al
		mov	dl,0			;display attr
		mov	es,video_seg

show_msg_t25_1:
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
		loop	show_msg_t25_1		

		ret
show_msg_t25	endp

;==============================================================================
;
;	SHOW THAI KEY
;
;	Control write Thai key status screen
;
;==============================================================================
show_thaik_t25	proc	near

		assume	ds:code
		;
		;	Check rewrite status
		;
		test	refresh_flag,UPDATE_STATUS
		jnz	show_thaik_t25_1       	;Rewrite ok

		mov	si,offset thai_msg
		mov	di,act_thai_posn
		mov	ah,thai_attr
		call	exam_msg_t25
		jc	show_thaik_t25_1       	;NO

		mov	al,thai_mode		;has mode changed?
		cmp	al,previous_thai_mode	;yes,go to rewrite
		je	show_thaik_t25_x	;exit

		;
		;	Check for necessary to clear status
		;
		cmp	previous_thai_mode,FALSE	;Thai off ?
		je	show_thaik_t25_1		
		
		;
		;	Now has been status on screen
		;
		cmp	thai_mode,FALSE		;Thai off ?
		jne	show_thaik_t25_1

		call	hide_cursor_t25
		mov	si,offset thai_msg
		mov	dx,thai_posn
		call	recall_vc_t25
		and	message_status,NOT THAI_STATUS

show_thaik_t25_1:;
		;	Old status has been clear ,so write it if necessary
		;
		mov	al,thai_mode		;get current status
		mov	previous_thai_mode,al	;save it
		cmp	al,TRUE			;Thai on ?
		jne	show_thaik_t25_x	;exit

		;
		;	Write message
		;
		call	hide_cursor_t25
		mov	si,offset thai_msg
		mov	di,act_thai_posn
		mov	ah,thai_attr
		call	show_msg_t25
		or	message_status,THAI_STATUS

show_thaik_t25_x:
		ret
show_thaik_t25	endp

;==============================================================================
;
;	REFRESH STATUS
;
;	Control write keyboard status on screen
;
;==============================================================================
refresh_status_t25	proc	near

		push	ds

		mov	ax,bios_data
		mov	ds,ax
		assume	ds:bios_data
		mov	al,kb_flag
		mov	cs:current_kb_flag,al
		
		mov	ax,cs
		mov	ds,ax
		assume	ds:code
		test	mode_option_2,DISABLE_MSTATUS
		jnz	refresh_status_t25_x


		test	disp_status,THAI_STATUS
		jz	refresh_status_t25_1
		call	show_thaik_t25

refresh_status_t25_1:
		test	disp_status,NUM_STATUS
		jz	refresh_status_t25_2
;		call	show_numlk_t25

refresh_status_t25_2:
		test	disp_status,SCROLL_STATUS
		jz	refresh_status_t25_3
;		call	show_scrlk_t25

refresh_status_t25_3:
		test	disp_status,CAPS_STATUS
		jz	refresh_status_t25_4
;		call	show_caplk_t25

refresh_status_t25_4:
		test	disp_status,INSERT_STATUS
		jz	refresh_status_t25_5
;		call	show_instk_t25

refresh_status_t25_5:
		test	disp_status,TIMER_STATUS
		jz	refresh_status_t25_x
;		call	show_time_t25

refresh_status_t25_x:
		cli
		and	refresh_flag,NOT UPDATE_STATUS
		sti
		pop	ds
		ret

refresh_status_t25	endp


subttl		set_cursor_type_t25
page
;==============================================================================
;
;	SET CURSOR TYPE 
;
;	This procedure send cursor set value to TGA card ,which make cursor type
;	on screen change.
;
;	input	: (CH) =  Cursor value start line
;		  (CL) =  Cursor value stop  line
;
;	output	: None
;
;
;==============================================================================
set_cursor_type_t25	proc	 near
		push	ds
		mov	ax,cs
		mov	ds,ax
		assume	ds:code
		;
		;	CHECK FOR HIDE CURSOR
		;
		test	ch,20h
		jnz	set_cursor_type_t25_off	;SKIP TO HIDE CURSOR

		cmp	cl,ch			;IF START LINE > END LINE
		jb	set_cursor_type_t25_off	;SKIP TO HIDE CURSOR

		;
		;	CHECK FOR NORMAL DASH CURSOR
		;
		cmp	cx,0b0ch		;IF NORMAL CURSOR OF MONOCHROME
		jz	set_cursor_type_t25_dash;SKIP IF OK

		cmp	cx,0b0dh		;IF NORMAL CURSOR OF MONOCHROME
		jz	set_cursor_type_t25_dash;SKIP IF OK

		cmp	cx,0d0eh		;IF NORMAL CURSOR OF MONOCHROME
		jz	set_cursor_type_t25_dash;SKIP IF OK

		cmp	cx,0607h		;IF NORMAL CURSOR OF COLOR
		jz	set_cursor_type_t25_dash;SKIP IF OK

		;
		;	CHECK FOR INVALID RANGE
		;
		cmp	ch,0fh			;IF EXCESS LINE
		ja	set_cursor_type_t25_off	;SKIP TO HIDE CURSOR

		mov	al,cl
		sub	al,ch
		cmp	al,3
		jae	set_cursor_type_t25_block
						;ELSE SHOW CURSOR
set_cursor_type_t25_dash:
		;
		;	SHOW CURSOR
		;
		or	cursor_flag,CURSOR_VISIBLE
		mov	cx,cursor_dash_set
		cmp	enable_real_cursor,ON
		je	set_cursor_type_t25_1

		or	ch,20h
		call	check_hide_cursor_ega
		jmp	set_cursor_type_t25_1

set_cursor_type_t25_block:
		;
		;	SHOW CURSOR
		;
		or	cursor_flag,CURSOR_VISIBLE
		mov	cx,cursor_block_set
		cmp	enable_real_cursor,ON
		je	set_cursor_type_t25_1

		or	ch,20h
		call	check_hide_cursor_ega
		jmp	set_cursor_type_t25_1

set_cursor_type_t25_off:
		;
		;	HIDE CURSOR
		;
		and	cursor_flag,NOT CURSOR_VISIBLE
		mov	cx,cursor_dash_set

		or	ch,20h
		call	check_hide_cursor_ega
		jmp	set_cursor_type_t25_1

set_cursor_type_t25_1:
		;	SET CURSOR REGISTER
		;
		mov	current_cursor_type,cx
		call	hide_cursor_t25
		call	set_cursor_type
		call	show_cursor_t25
set_cursor_type_t25_2:
		test	[cursor_flag],CURSOR_VISIBLE
		jnz	set_cursor_type_t25_x
		cmp	[enable_real_cursor],ON
		jne	set_cursor_type_t25_x
		cmp	video_type,IRC_DEVICE
		jne	set_cursor_type_t25_x
		mov	cx,[cursor_bias]
		call	set_cursor_posn		;OUT VALUE TO REGISTER
set_cursor_type_t25_x:
		pop	ds
		ret

set_cursor_type_t25	endp


subttl		set_cursor_posn_t25
page
;==============================================================================
;
;	SET CURSOR POSITION
;
;	This procedure set position display of cursor on screen and save cursor
;	value in bios data area
;
;	input	: (DH) =  Cursor Row <0-24>
;		: (DL) =  Cursor Column <0-79>
;
;	output	: none
;
;==============================================================================
set_cursor_posn_t25	proc	near
		push	ds
		push	ax

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		call	hide_cursor_t25

		or	cursor_flag,CURSOR_INPAGE
		cmp	dh,MAX_ROW
		jb	set_cursor_posn_t25_1
		and	cursor_flag,NOT CURSOR_INPAGE

set_cursor_posn_t25_1:
		cmp	video_type,TGAP_DEVICE
		je	set_cursor_posn_t25_3
		cmp	video_type,IRC_DEVICE
		je	set_cursor_posn_t25_2

		call	get_position_offset	;GET Thai OFFSET INTO DI
		jmp	set_cursor_posn_t25_4

set_cursor_posn_t25_2:
		test	[cursor_flag],CURSOR_VISIBLE
		jnz	set_cursor_posn_t25_3
		cmp	[enable_real_cursor],ON
		jne	set_cursor_posn_t25_3
		jmp	set_cursor_posn_t25_x	;don't set

set_cursor_posn_t25_3:
		call	get_vc_offset

set_cursor_posn_t25_4:
		add	di,cursor_dash_position
		shr	di,1			;DIVIDE BY 2

		;
		;	SEND VALUE TO 6845 REGISTER
		;
		mov	cx,di			;VALUE IN DI
		call	set_cursor_posn		;OUT VALUE TO REGISTER

		;
		;	EXIT
		;
set_cursor_posn_t25_x:
		pop	ax
		pop	ds
		ret

set_cursor_posn_t25	endp

subttl		prepare_scroll_t25
page
;==============================================================================
;
;	PREPARE SCROLL
;
;	This procedure check input of scrolling in refresh mode and current 
;	status of refresh mode
;
;==============================================================================
prepare_scroll_t25	proc	near

		assume	ds:bios_data
		;
		;	Condition OK then set up screen
		;	
		call	clean_screen_t25
		ret

prepare_scroll_t25	endp

code		ends
end

page	60,132
Title	V-CWRITE.ASM --- Video Common Write thai driver
;============================================================================
;
;
;	Program : V-CWRITE.ASM
;	Purpose : This module support Write Thai 25 lines driver
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: Nov 16, 1987
;	Last update	:
;
;				
;	Tools		: MASM Version 4.0
;			: LINK Version 3.51
;
;
;	Compile Method	: MASM V-CWRITE;
;
;============================================================================

include	tsm.inc			;common equates include file.
ifdef debug
include v-cwrite.pub
endif

public	get_video_offset
public	get_position_offset
public	move_row
public	move_col
public	clear_row
public	combine_t25
public	combine_t25_tbl_1
public	combine_t25_tbl_2
public	update_char

extrn	convert_attr		:NEAR
extrn	update_attr		:NEAR
extrn	write_thai		:NEAR
extrn	write_blank		:NEAR
extrn	write_vowel		:NEAR
extrn	write_middle		:NEAR
extrn	write_bottom		:NEAR
extrn	read_screen		:NEAR

extrn	set_cursor_posn		:NEAR
extrn	hide_cursor_t25		:NEAR

extrn	vc1_seg			:WORD
extrn	vc2_seg			:WORD

extrn	video_disp_table	:BYTE
extrn	thai_disp_seq_table	:BYTE
extrn	video_offset_table	:WORD
extrn	row_update_table	:BYTE	
extrn	pad_blank_table		:BYTE
extrn	mask_spe_byte		:BYTE
extrn	mask_atb_byte		:BYTE
extrn	mask_dbc_byte		:BYTE
extrn	check_blank		:BYTE
extrn	chk_blk_cnt		:BYTE
extrn	mode_option_1		:BYTE
extrn	mode_option_2		:BYTE

extrn	video_gate		:BYTE
extrn	tsm_gate		:BYTE
extrn	save_port21		:BYTE
extrn	video_seg		:WORD
extrn	font_block		:BYTE
extrn	font_page		:BYTE
extrn	video_type		:BYTE
extrn	monitor_type		:BYTE
extrn	thai_text_crt_mode	:BYTE
extrn	enable_real_cursor	:BYTE
extrn	cursor_dash_set		:WORD
extrn	cursor_block_set	:WORD
extrn	vc3_buffer_seg		:WORD
extrn	old_cursor_position	:WORD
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
extrn	cursor_flag		:BYTE
extrn	refresh_flag		:BYTE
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
extrn	conv_attr_flag		:BYTE


code		segment	para public 'code'
		assume	cs:code,ds:code

subttl		get_video_offset
page
;==============================================================================
;
;	GET VIDEO OFFSET 
;
;	This procedure compute screen offset from given OFFSET vc ram
;	On entry  :-
;
;		DI = VC offset
;
;	On return :-
;
;		DI = Video Screen offset
;
;==============================================================================
get_video_offset	proc    near
		
		push	bx			;save BX
		xchg	ax,di			;save AX

		mov	bl,ROW_SIZE		;Find row number
		div	bl			;get AL = row
						;get AH = column * 2 
								
		xor	bx,bx			;Clear base offset * 2 
		xchg	al,ah			;make AL = column
		xchg	ah,bl			;make AH = 0
						;make BL = row
		shl	bx,1			;make table offset
		add	ax,cs:video_offset_table[bx]
		
		xchg	ax,di			;return offset in DI
						;recall AX
		pop	bx			;recall BX
		ret

get_video_offset	endp

subttl		get_position_offset
page
;==============================================================================
;
;	GET POSITION OFFSET 
;
;	This procedure compute screen offset from given cursor position
;	On entry  :-
;
;		DX = cursor position
;
;	On return :-
;		DI = video offset
;
;==============================================================================
get_position_offset	proc    near

		push	bx			;save BX
		mov	di,ax			;save AX
		mov	ax,dx			;get position
								
		xor	bx,bx			;Clear base offset * 2 
		xchg	ah,bl			;make AL = column
						;make AH = 0
						;make BL = row
		shl	bx,1			;make table offset
		shl	ax,1			;column * 2	
		add	ax,cs:video_offset_table[bx]

		xchg	ax,di			;return value in DI
						;recall AX		
		pop	bx			;recall BX
		ret

get_position_offset	endp


subttl		update_char
page
;==============================================================================
;
;	UPDATE CHARACTER ON SCREEN
;
;	This procedure rewrite character on virtual screen
;	On entry  :-
;		CX = counter
;		DI = virtual screen offset
;
;==============================================================================
update_char	proc	near
		push	ds
		push	es

update_char_1:
		push	di			;SAVE CURRENT POSITION
		push	cx			;SAVE COUNTER OF THIS LOOP
		call	write_thai		;REDRAW CHAR
		pop	cx
		pop	di
		add	di,2			;SKIP TO NEXT CHAR
		loop	update_char_1		;UNTIL END ROW

		pop	es
		pop	ds
		ret

update_char	endp


subttl		mov_row
page
;==============================================================================
;
;	MOVE ROW
;
;	This procedure called by MOVE ROW to move row of physical screen
;
;	input	: (SI) = Offset of source
;		: (DI) = Offset of destination
;		; (BX) = Length of 1 line (should be 80*2)
;		: (DL) = # of column to move
;		:  DF  = Forward Direction
;
;	output	: none
;
;==============================================================================
move_row	proc	near
		;
		;	SAVE ALL CHANGE REGISTER
		;
		push	es
		push	ds
		push	di
		push	si
		push	cx
		push	ax

		;
		;	LOAD SEGMENT OF SCREEN MEMORY
		;
		mov	ax,cs:video_seg
		mov	ds,ax
		mov	es,ax

		;
		;	MOVE ROW IN SCREEN
		;
		call	get_video_offset	;Convert offset in DI
						;and return in DI

		xchg	di,si			;save DI

		call	get_video_offset	;Convert offset in DI
						;and return in DI

		xchg	di,si			;recall DI & set SI
		mov	cl,cs:font_block	;BLOCK PER ROW
		xor	ch,ch

move_row_1:	;
		;	NOW PROCESS MOVE ROW
		;
		push	cx			;SAVE COUNTER
		push	si			;SAVE BEGIN OF LINE
		push	di

		;
		;	Move page 1
		;
		xor	ch,ch
		mov	cl,dl			;BYTE TO MOVE
		rep	movsw

		cmp	cs:font_page,1
		je	move_row_2

		;
		;	Move page 2
		;
		pop	di			;RESTORE BEGIN OF LINE
		pop	si			;
		push	si
		push	di

		add	si,PAGE_SIZE
		add	di,PAGE_SIZE
		xor	ch,ch
		mov	cl,dl			;BYTE TO MOVE
		rep	movsw

		cmp	cs:font_page,2
		jbe	move_row_2

		;
		;	Move page 3
		;
		pop	di			;RESTORE BEGIN OF LINE
		pop	si			;
		push	si
		push	di

		add	si,PAGE_SIZE*2
		add	di,PAGE_SIZE*2
		xor	ch,ch
		mov	cl,dl			;BYTE TO MOVE
		rep	movsw

move_row_2:	;
		pop	di			;RESTORE BEGIN OF LINE
		pop	si			;
		pop	cx			;RESTORE COUNTER
		add	si,bx			;SKIP TO NEXT LINE OF ROW
		add	di,bx
		loop	move_row_1		;UNTIL END

		;
		;	RESTORE REGISTER BEFORE EXIT
		;
		pop	ax
		pop	cx
		pop	si
		pop	di
		pop	ds
		pop	es
		ret

move_row	endp


subttl		clear_row
page
;==============================================================================
;
;	CLEAR ROW 
;
;	This procedure called by CLEAR ROW to clear blank line on screen
;
;	input	: (DI) = Offset of destination
;		: (AX) = Char + Attribute to clear
;		; (BX) = Length of 1 line (should be 80*2)
;		: (DL) = # of column to clear
;		:  DF  = Forward Direction
;
;	output	: none
;
;==============================================================================
clear_row	proc	near
		;
		;	SAVE ALL CHANGE REGISTER
		;
		push	es
		push	di
		push	cx
		push	ax

		;
		;	CLEAR ROW IN SCREEN
		;
		call	get_video_offset	;Convert offset in DI
						;and return in DI
		mov	es,cs:video_seg		;LOAD VIDEO RAM

		call	convert_attr
		mov	cl,cs:font_block	;BLOCK PER ROW
		xor	ch,ch

clear_row_1:	;
		;	NOW PROCESS CLEAR ROW
		;
		push	cx			;SAVE COUNTER
		push	di			;SAVE BEGIN OF LINE

		;
		;	Clear page 1
		;
		xor	ch,ch			;CLEAR HIGH BYTE
		mov	cl,dl			;BYTE TO MOVE
		rep	stosw			;CLEAR 1 LINE OF ROW

		cmp	cs:font_page,1
		je	clear_row_2

		;
		;	Clear page 2
		;
		pop	di			;RESTORE BEGIN OF LINE
		push	di

		add	di,PAGE_SIZE
		xor	ch,ch
		mov	cl,dl			;BYTE TO MOVE
		rep	stosw			;CLEAR 1 LINE OF ROW

		cmp	cs:font_page,2
		jbe	clear_row_2

		;
		;	Clear page 3
		;
		pop	di			;RESTORE BEGIN OF LINE
		push	di

		add	di,PAGE_SIZE*2
		xor	ch,ch
		mov	cl,dl			;BYTE TO MOVE
		rep	stosw			;CLEAR 1 LINE OF ROW

clear_row_2:	;
		pop	di			;RESTORE BEGIN OF LINE
		pop	cx			;RESTORE COUNTER

		add	di,bx			;SKIP TO NEXT LINE OF ROW
		loop	clear_row_1		;UNTIL END

		;
		;	RESTORE REGISTER BEFORE EXIT
		;
		pop	ax
		pop	cx
		pop	di
		pop	es
		ret

clear_row	endp


subttl		mov_col
page
;==============================================================================
;
;	MOVE COLUMN
;
;	This procedure called by MOVE COL to move row of physical screen
;
;	input	: (SI) = Offset of source
;		: (DI) = Offset of destination
;		: (BX) = Length of filled bytes (word counter)
;		: (CX) = Length of moved bytes	(word counter)
;		: (AX) = Filled value
;		:  DF  = Direction
;
;	output	: none
;
;==============================================================================
move_col	proc	near
		;
		;	SAVE ALL CHANGE REGISTER
		;
		push	es
		push	ds
		push	di
		push	si
		push	dx
		push	ax

		;
		;	LOAD SEGMENT OF SCREEN MEMORY
		;
		mov	ds,cs:video_seg
		mov	es,cs:video_seg

		;
		;	MOVE COLUMN IN SCREEN
		;
		call	get_video_offset	;Convert offset in DI
						;and return in DI

		xchg	di,si			;save DI

		call	get_video_offset	;Convert offset in DI
						;and return in DI

		xchg	di,si			;recall DI & set SI
		mov	dl,cs:font_block	;BLOCK PER ROW
		call	convert_attr

page
move_col_1:	;
		;	NOW PROCESS MOVE ROW
		;
		push	di			;SAVE DESTINATION ADDRESS
		push	si			;SAVE SOURCE ADDRESS
		push	cx

		rep	movsw
		mov	cx,bx
		rep	stosw
		
		pop	cx
		pop	si
		pop	di

		cmp	cs:font_page,1
		je	move_col_2

		;
		;	Move page 2
		;
		push	di			;SAVE DESTINATION ADDRESS
		push	si			;SAVE SOURCE ADDRESS
		push	cx

		add	si,PAGE_SIZE
		add	di,PAGE_SIZE
		rep	movsw
		mov	cx,bx
		rep	stosw
		
		pop	cx
		pop	si
		pop	di

		cmp	cs:font_page,2
		jbe	move_col_2

		;
		;	Move page 3
		;
		push	di			;SAVE DESTINATION ADDRESS
		push	si			;SAVE SOURCE ADDRESS
		push	cx

		add	si,PAGE_SIZE*2
		add	di,PAGE_SIZE*2
		rep	movsw
		mov	cx,bx
		rep	stosw
		
		pop	cx
		pop	si
		pop	di

move_col_2:	;
		add	si,ROW_SIZE		;SKIP TO NEXT LINE OF ROW
		add	di,ROW_SIZE
		dec	dl
		jnz	move_col_1		;UNTIL END

		;
		;	RESTORE REGISTER BEFORE EXIT
		;
		pop	ax
		pop	dx
		pop	si
		pop	di
		pop	ds
		pop	es
		ret

move_col	endp


subttl		combine_t25
page
;==============================================================================
;
;	COMBINE THAI CHARACTER
;
;	This procedure is called by Write_Thai to check sequence of character
;	thai at Level 1 ,between old char and new char
;
;	On entry  :-
;		AL = Character ( NUL Ñ Ô Õ Ö × Ø Ù Ú ç )
;		AH = Character ( NUL è é ê ë ì í )
;
;
;	On return :-
;		AL = Character ( NUL Ø Ù Ú )
;		AH = Character ( NUL Ñ Ô Õ Ö × ç è é ê ë ì í COMBINE_CHAR)
;
;==============================================================================
combine_t25_tbl_1	label	byte
		;	Ñ         Ó    Ô    Õ    ×    Ö    Ø    Ù    Ú    
		db	0d1h,000h,07bh,0d4h,0d5h,0d6h,0d7h,000h,000h,000h
		;
		db	000h,000h,000h,000h,000h,000h,000h,000h,000h,000h
		;		  ç
		db	000h,000h,0e7h

combine_t25_tbl_2	label	byte
		;	Ñ         Ó    Ô    Õ    ×    Ö    Ø    Ù    Ú    
		db	080h,000h,07ch,090h,084h,088h,08ch,000h,000h,000h
		;
		db	000h,000h,000h,000h,000h,000h,000h,000h,000h,000h
		;		  ç
		db	000h,000h,000h

combine_t25	proc	near

		or	al,al
		jnz	combine_t25_1
		ret
		
combine_t25_1:	;
		;	Check if AL = (Ø Ù Ú ) then return without check AH   
		;
		xor	bh,bh	
		mov	bl,al			;check bottom write	
		test	byte ptr cs:video_disp_table[bx],ATTR_5
		jz	combine_t25_2
		ret

combine_t25_2:	;
		;	Now AL must be in ( Ñ Ó Ô Õ × Ö ç ) 
		;
		xor	al,al			;No bottom char
		sub	bl,0d1h			;'Ñ'
		or	ah,ah
		jnz	combine_t25_3
		mov	ah,cs:combine_t25_tbl_1[bx]
		ret

combine_t25_3:
		sub	ah,0e8h		     	;'è'
		add	ah,cs:combine_t25_tbl_2[bx]
		ret

combine_t25	endp

;
code		ends
;
end


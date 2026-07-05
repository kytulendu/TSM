page	60,132
Title	V-VWRITE.ASM --- Video Write thai driver for VGA
;============================================================================
;
;
;	Program : V-VWRITE.ASM
;	Purpose : This module support Write Thai 25 lines driver for VGA
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: Nov 16, 1987
;	Last update	:
;
;
;	Tools		: MASM Version 5.1
;			: LINK Version 3.65
;
;
;	Compile Method	: MASM V-VWRITE;
;
;============================================================================

include	tsm.inc			;common equates include file.
ifdef debug
include v-vwrite.pub
endif

public	video_write_table_vga

extrn	vc1_seg			:WORD
extrn	vc2_seg			:WORD

extrn	enchance_disp_table_vga	:WORD
extrn	mono_attr_table_vga	:BYTE
extrn	bw_attr_table		:BYTE
extrn	print_screen_table_vga	:BYTE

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
extrn	video_type		:BYTE
extrn	monitor_type		:BYTE
extrn	thai_text_crt_mode	:BYTE
extrn	enable_real_cursor	:BYTE
extrn	enable_use_bw		:BYTE
extrn	cursor_dash_set		:WORD
extrn	cursor_block_set	:WORD
extrn	vc3_buffer_seg		:WORD
extrn	current_cursor_type	:WORD
extrn	old_cursor_position	:WORD
extrn	old_cursor_offset	:WORD
extrn	old_cursor_attr		:BYTE
extrn	old_cursor_block	:WORD
extrn	cursor_last_set		:WORD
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
extrn	font_95			:BYTE
extrn	conv_attr_flag		:BYTE

extrn	get_video_offset	:NEAR
extrn	get_position_offset	:NEAR
extrn	combine_t25		:NEAR
extrn	hide_cursor_t25		:NEAR
extrn	set_cursor_posn		:NEAR
extrn	set_cursor_type		:NEAR


code		segment	para public 'code'
		assume	cs:code,ds:code

video_write_table_vga	label	word
		dw	convert_attr_vga
		dw	update_attr_vga
		dw	recall_cursor_rf_vga
		dw	recall_cursor_t25_vga
		dw	write_cursor_rf_vga
		dw	write_cursor_t25_vga
		dw	write_thai_vga
		dw	write_blank_vga
		dw	write_vowel_vga
		dw	write_middle_vga
		dw	write_bottom_vga
		dw	read_screen_vga

TOP_BLOCK_VGA_1		=	0*ROW_SIZE
TOP_BLOCK_VGA_2		=	1*ROW_SIZE
MIDDLE_BLOCK_VGA_1	=	2*ROW_SIZE
MIDDLE_BLOCK_VGA_2	=	3*ROW_SIZE
BOTTOM_BLOCK_VGA 	=	4*ROW_SIZE

subttl		convert_attr_vga
page
;==============================================================================
;
;	CONVERT DISPLAY ATTRIBUTE
;
;	This procedure change display attribute
;	On entry  :-
;
;		AH = Input attribute
;
;	On return :-
;
;		AH = Converted attribute
;
;==============================================================================
convert_attr_vga	proc	near
		cmp	cs:conv_attr_flag,ON
		je	convert_attr_vga_1
		ret

convert_attr_vga_1:
		push	bx
		xor	bx,bx
		mov	bl,ah
		cmp	cs:enable_use_bw,ON
		jne	convert_attr_vga_2
		mov	ah,cs:bw_attr_table[bx]
		jmp	convert_attr_vga_x

convert_attr_vga_2:
		mov	ah,cs:mono_attr_table_vga[bx]
convert_attr_vga_x:
		pop	bx
		ret

convert_attr_vga	endp


subttl		make_cursor_attr_vga
page
;==============================================================================
;
;	MAKE CURSOR ATTRIBUTE
;	input	: AL = current attribute
;		  DL = select attribute
;	Return    AH = output attribute
;
;==============================================================================
make_cursor_attr_vga	proc	near

		mov	ah,al
		mov	dh,dl
		and	ah,77h			;Check back ground color
		and	dh,77h			;
		cmp	ah,dh			;with select background
		je	make_cursor_attr_vga_1
		;
		;	Use select background attribute
		;
		mov	ah,dh
		ret

make_cursor_attr_vga_1:
		;
		;	Make reverse background attribute
		;
		not	ah
		and	ah,77h
		ret

make_cursor_attr_vga	endp


subttl		map_cursor_vga
page
;==============================================================================
;
;	MAP CURSOR POSITION
;
;	This procedure map cursor position
;	On entry  :-
;
;		CL = Attribute
;
;==============================================================================
map_cursor_vga	proc	near
		mov	bx,MIDDLE_BLOCK_VGA_2
		test	cl,HAS_UM
		jnz	map_cursor_vga_x

		mov	bx,TOP_BLOCK_VGA_1
		test	cl,HAS_TOP
		jnz	map_cursor_vga_x

		mov	bx,TOP_BLOCK_VGA_2
		test	cl,HAS_UP
		jnz	map_cursor_vga_x

		mov	bx,BOTTOM_BLOCK_VGA
		test	cl,HAS_BOTTOM
		jnz	map_cursor_vga_x

		mov	bx,MIDDLE_BLOCK_VGA_2

map_cursor_vga_x:
		ret

map_cursor_vga	endp


subttl		write_cursor_rf_vga
page
;==============================================================================
;
;	WRITE CURESOR REFRESH
;
;==============================================================================
write_cursor_rf_vga	proc	near
		push	ds
		push	es
		push	si
		push	di
		push	dx
		push	cx
		push	bx

		mov	ax,cs
		mov	ds,ax
		assume	ds:code
		mov	es,video_seg

		call	map_cursor_vga

write_cursor_rf_vga_1:
		mov	old_cursor_offset,di
		mov	old_cursor_block,bx

		test	cursor_flag,CURSOR_INPAGE
		jz	write_cursor_rf_vga_1x

		test	cursor_flag,CURSOR_VISIBLE
		jz	write_cursor_rf_vga_1x

		cmp	enable_real_cursor,ON
		jne	write_cursor_rf_vga_2

		add	di,bx
		shr	di,1			;DIVIDE BY 2
		mov	cx,di
		mov	cursor_last_set,cx	;save

		call	set_cursor_posn

		mov	cx,current_cursor_type
		call	set_cursor_type

write_cursor_rf_vga_1x:
		jmp	write_cursor_rf_vga_x

write_cursor_rf_vga_2:
		;
		;	Save cursor attribute
		;
		mov	si,offset old_cursor_attr
		mov	al,es:[di+TOP_BLOCK_VGA_1+1]
		mov	[si],al
		mov	al,es:[di+TOP_BLOCK_VGA_2+1]
		mov	[si+1],al
		mov	al,es:[di+MIDDLE_BLOCK_VGA_1+1]
		mov	[si+2],al
		mov	al,es:[di+MIDDLE_BLOCK_VGA_2+1]
		mov	[si+3],al
		mov	al,es:[di+BOTTOM_BLOCK_VGA+1]
		mov	[si+4],al
		mov	dl,select_cursor_attr
		cmp	bx,MIDDLE_BLOCK_VGA_2
		je	write_cursor_rf_vga_3

		;
		;	Use Dash cursor for vowel
		;
		mov	al,es:[di+bx+1]
		call	make_cursor_attr_vga
		and	al,088h			;Keep font select bit
						;and blink bit
		or	al,ah			;put attribute
		mov	es:[di+bx+1],al
		jmp	write_cursor_rf_vga_x

write_cursor_rf_vga_3:
		;
		;	Use Block cursor for vowel with attribute middle
		;
		mov	cl,font_block
		xor	ch,ch
		inc	di			;Point to attribute
		mov	al,es:[di+bx]		;BX = middle
		call	make_cursor_attr_vga

write_cursor_rf_vga_4:
		mov	al,es:[di]
		and	al,088h			;Keep font select bit
						;and blink bit
		or	al,ah			;put attribute
		mov	es:[di],al
		add	di,ROW_SIZE
		loop	write_cursor_rf_vga_4

write_cursor_rf_vga_x:
		pop	bx
		pop	cx
		pop	dx
		pop	di
		pop	si
		pop	es
		pop	ds
		ret

write_cursor_rf_vga	endp


subttl		recall_cursor_rf_vga
page
;==============================================================================
;
;	RECALL CURSOR THAI
;
;	This procedure clear emulated cursor
;
;==============================================================================
recall_cursor_rf_vga	proc	near

		push	ds
		push	es
		push	si
		push	di
		push	ax

		mov	ax,cs
		mov	ds,ax
		assume	ds:code
		cmp	enable_real_cursor,ON
		je	recall_cursor_rf_vga_x

		mov	es,video_seg
		mov	di,old_cursor_offset
		mov	si,offset old_cursor_attr
		mov	al,[si]
		mov	es:[di+TOP_BLOCK_VGA_1+1],al
		mov	al,[si+1]
		mov	es:[di+TOP_BLOCK_VGA_2+1],al
		mov	al,[si+2]
		mov	es:[di+MIDDLE_BLOCK_VGA_1+1],al
		mov	al,[si+3]
		mov	es:[di+MIDDLE_BLOCK_VGA_2+1],al
		mov	al,[si+4]
		mov	es:[di+BOTTOM_BLOCK_VGA+1],al

recall_cursor_rf_vga_x:
		pop	ax
		pop	di
		pop	si
		pop	es
		pop	ds
		ret

recall_cursor_rf_vga	endp



subttl		write_cursor_t25
page
;==============================================================================
;
;	WRITE CURSOR THAI 25 Mode
;
;	This procedure write emulated cursor in Thai 25 mode
;
;==============================================================================
write_cursor_t25_vga	proc	near

		push	ds
		push	es
		push	di
		push	dx			;DX use in keep cursor posit.
		push	cx
		push	bx

		mov	ax,cs
		mov	ds,ax
		assume	ds:code
		cmp	enable_real_cursor,ON
		jne	write_cursor_t25_vga_0
		jmp	write_cursor_t25_vga_x

write_cursor_t25_vga_0:
		mov	dx,bios_data
		mov	es,dx
		assume	es:bios_data
		mov	dx,es:cursor_posn

		mov	es,video_seg
		assume	es:nothing
		call	get_position_offset	;Return in DX
		mov	old_cursor_offset,di	;Save current write address

		test	mode_option_1,BLOCK_CURSOR
		jnz	write_cursor_t25_vga_1	;Use cursor block

		;
		;	Use cursor dash
		;
		add	di,cursor_dash_position
		mov	al,es:[di+1]		;Get attribute
		mov	old_cursor_attr,al	;Save old attribute

		mov	dl,cursor_dash_attr
		call	make_cursor_attr_vga
		and	al,088h			;Keep font select bit
						;and blink bit

		or	al,ah			;put attribute
		mov	es:[di+1],al
		jmp	write_cursor_t25_vga_x

write_cursor_t25_vga_1:
		;
		;	Write Block cursor
		;
		mov	al,es:[di+1]		;Get attribute
		mov	old_cursor_attr,al	;Save old attribute

		mov	dl,cursor_block_attr
		call	make_cursor_attr_vga
		mov	cl,cs:font_block
		xor	ch,ch

		inc	di			;Point to attribute

write_cursor_t25_vga_2:
		mov	al,es:[di]		;Get attribute
		and	al,088h			;Keep font select bit
						;and blink bit

		or	al,ah			;put attribute

		mov	es:[di],al
		add	di,ROW_SIZE
		loop	write_cursor_t25_vga_2

write_cursor_t25_vga_x:
		pop	bx
		pop	cx
		pop	dx
		pop	di
		pop	es
		pop	ds
		ret

write_cursor_t25_vga	endp


subttl		recall_cursor_t25
page
;==============================================================================
;
;	RECALL CURSOR THAI
;
;	This procedure clear emulated cursor
;
;==============================================================================
recall_cursor_t25_vga	proc	near

		push	ds
		push	es
		push	di
		push	cx
		push	bx
		push	ax

		mov	ax,cs
		mov	ds,ax
		assume	ds:code
		cmp	enable_real_cursor,ON
		jne	recall_cursor_t25_vga_0
		jmp	recall_cursor_t25_vga_x

recall_cursor_t25_vga_0:
		mov	es,video_seg
		mov	al,old_cursor_attr
		mov	di,old_cursor_offset

		test	mode_option_1,BLOCK_CURSOR
		jnz	recall_cursor_t25_vga_1

		add	di,cursor_dash_position
		mov	es:[di+1],al
		jmp	recall_cursor_t25_vga_x

recall_cursor_t25_vga_1:
		;
		;	BLOCK CURSOR
		;
		mov	cl,cs:font_block
		xor	ch,ch
		inc	di			;Point to attribute
		mov	ah,al
		and	ah,0f7h

recall_cursor_t25_vga_2:
		mov	al,es:[di]		;Get attribute
		and	al,FONT2_ATTR		;Keep font select bit
		or	al,ah
		mov	es:[di],al
		add	di,ROW_SIZE
		loop	recall_cursor_t25_vga_2

recall_cursor_t25_vga_x:
		pop	ax
		pop	bx
		pop	cx
		pop	di
		pop	es
		pop	ds
		ret

recall_cursor_t25_vga	endp


subttl		update_attr_vga
page
;==============================================================================
;
;	UPDATE ATTRIBUTE ON SCREEN
;
;	This procedure rewrite attribute of character
;	On entry  :-
;		CX = counter
;		DI = virtual screen offset
;
;==============================================================================
update_attr_vga	proc	near
		push	ds
		push	es

		mov	ds,cs:vc1_seg
		mov	es,cs:video_seg
		mov	si,di

update_attr_vga_1:
		mov	ah,[si+1]
		call	convert_attr_vga
		and	ah,FONT1_ATTR		;Select font 1
		mov	di,si
		call	get_video_offset

		push	cx
		mov	cl,cs:font_block
		xor	ch,ch
		inc	di

update_attr_vga_2:
		mov	al,es:[di]
		and	al,FONT2_ATTR
		or	al,ah
		mov	es:[di],al
		add	di,ROW_SIZE
		loop	update_attr_vga_2

		pop	cx
		add	si,2
		loop	update_attr_vga_1

		pop	es
		pop	ds
		ret
update_attr_vga	endp


subttl		write_video_vga
page
;==============================================================================
;
;	WRITE THAI VIDEO
;
;	This procedure write ASCII character and its attribute on screen
;	On entry :-
;		AH = Attribute
;		AL = Character in virtual screen 1
;		DH = Character in virtual screen 2
;		DL = Character in virtual screen 2
;		DI = Offset to VC RAM
;
;		ES = Video segment
;		DS = Data segment
;
;	output	: none
;
;==============================================================================
write_video_vga	proc	near

		assume	ds:code
		push	ds
		push	es
		push	di

		mov	es,video_seg
		push	dx			;Save vc2 char
		call	get_video_offset	;Convert offset in DI
						;and return in DI

		xor	bh,bh			;Get char control attribute
		mov	bl,al
		mov	dl,video_disp_table[bx]	;Get display attribute
		push	ax			;keep attribute
		call	write_middle_vga    	;Write vc 1 char
		pop	ax
		mov	ch,ah			;Keep char middle attr.

		pop	ax			;Recall vc2 char
		or	ax,ax
		jz	write_video_vga_x   	;Exit if no char

		call	combine_t25		;Make combine
		or	al,al			;Check bottom char
		jz	write_video_vga_1   	;Write top char

		push	ax
		mov	ah,ch			;AH =attribute,AL=bottom char
		call	write_bottom_vga
		pop	ax

write_video_vga_1:
		or	ah,ah			;Check top char
		jz	write_video_vga_x   	;Exit

		mov	al,ah			;AL = character
		mov	dh,ch			;DH=CH=attribute
		call	write_vowel_vga		;DL=display attribute

write_video_vga_x:
		pop	di
		pop	es
		pop	ds
		ret

write_video_vga	endp


;==============================================================================
;
;	CHECK UM OK
;
;	This procedure check current column char can has um combine
;	On entry :-
;		AX = vc 1 char
;		DX = vc 2 char
;
;	On return Carry set = This column can not lead UM
;
;==============================================================================
check_um	proc	near
		;
		xor	bx,bx
		mov	bl,al			;Char 1
		mov	bl,thai_disp_seq_table[bx]
		cmp	bl,SEQ_G01
		jne	check_um_x		;Can't combine

		or	dl,dl
		jnz	check_um_x		;Can't combine

		or	dh,dh
		jz	check_um_1		;UM OK

		cmp	dh,0e8h			;'Ë '
		jb	check_um_x		;Can't combine

		cmp	dh,0ebh			;'Î '
		ja	check_um_x		;Can't combine

check_um_1:	clc				;OK
		ret

check_um_x:	stc
		ret

check_um	endp


subttl		write_thai_vga
page
;==============================================================================
;
;	WRITE THAI CHARACTER
;
;	This procedure write ASCII character and its attribute on screen
;	On entry :-
;		BX = Previous VC character
;		DI = Offset to VC RAM
;
;	output	: none
;
;==============================================================================
write_thai_vga	proc	near
		mov	ax,cs
		mov	ds,ax
		assume	ds:code
		mov	es,vc1_seg		;Get vc 1 character

		cmp	byte ptr es:[di],0d3h	;Is it a UM character?
		je	write_um_vga		;Yes,Go write UM

		cmp	bl,0d3h			;Is previous char a UM char?
		je	write_um_vga		;Yes,Go write UM

		cmp	byte ptr es:[di+2],0d3h	;Has it a UM after?
		je	write_um_vga_3		;Yes,Go write UM

write_nor_vga:	;
		;	Write as normal char and exit
		;
		mov	es,vc2_seg		;Get vc 2 character
		mov	dx,es:[di]
		mov	es,vc1_seg		;Get vc 1 character
		mov	ax,es:[di]
		jmp	write_video_vga		;Write it normal

write_um_vga:	;
		;	Handle 3 consequtive UM char
		;	----------------------------
		;	Handle Previous UM
		;
		call	hide_cursor_t25
		cmp	byte ptr es:[di-2],0d3h	;Has it a UM before ?
		je	write_um_vga_3		;Yes,Skip rewriteing

		push	di
		sub	di,2
		call	write_sub_um_vga	;Rewrite it normal
		pop	di
		cmp	byte ptr es:[di],0d3h	;Has it a UM char ?
		jne	write_um_vga_1
		ret
write_um_vga_1:
		jmp	write_sub_um_vga	;Rewrite it normal

write_um_vga_3:
		call	write_sub_um_vga	;Rewrite it normal
		cmp	byte ptr es:[di],0d3h	;Has it a UM char ?
		je	write_um_vga_4
		ret
write_um_vga_4:
		add	di,2
		cmp	byte ptr es:[di],0d3h	;Has it a UM char ?
		je	write_um_vga_5
		ret
write_um_vga_5:
	      	jmp	write_nor_vga

;	Write Sub UM char:- write current at [DI] and [DI+2]
;	Assume [DI] is not UM char
;	   but [DI+2] may be UM char
;
write_sub_um_vga	proc	near
		cmp	byte ptr es:[di+2],0d3h	;Has it a UM after ?
		je	write_sub_um_vga_1	;Yes,write with UM
		jmp	write_nor_vga

write_sub_um_vga_1:
		;	Has UM after
		;
		mov	es,vc2_seg		;Get current vc 2 char
		mov	dx,es:[di]
		mov	es,vc1_seg		;Get current vc 1 char
		mov	ax,es:[di]
		call	check_um
		jnc	write_sub_um_vga_2  	;Can combine UM
;*
;* Supoat correct bug for TSM 1.3 1 July 1991
;*		jmp	write_video_vga		;Can't combine UM
;*
		call	write_video_vga		;Write it normal
		push	di
		add	di,2			;Write next column with UA
		mov	es,vc2_seg		;Get next UM vc 2 char
		mov	dx,es:[di]
		mov	es,vc1_seg		;Get next UM vc 1 char
		mov	ax,es:[di]
		mov	al,0d3h			;write with UM
		call	write_video_vga
		pop	di
		ret

write_sub_um_vga_2:
		;
		;	Write previous with UM
		;
		mov	dl,0d3h			;Make combine UM
		call	write_video_vga		;Write it normal

		push	di
		add	di,2			;Write next column with UA
		mov	es,vc2_seg		;Get next UM vc 2 char
		mov	dx,es:[di]
		mov	es,vc1_seg		;Get next UM vc 1 char
		mov	ax,es:[di]
		mov	al,0d2h			;write with UA
		call	write_video_vga
		pop	di
		ret
write_sub_um_vga	endp


write_thai_vga	endp



;==============================================================================
;
;	WRITE BLANK
;
;==============================================================================
write_blank_vga	proc	near
		assume	ds:code
		call	convert_attr_vga
		and	ah,FONT1_ATTR		;Select font 1
		mov	al,SPACE
		mov	es:[di+TOP_BLOCK_VGA_1],ax
		mov	es:[di+TOP_BLOCK_VGA_2],ax
		mov	es:[di+MIDDLE_BLOCK_VGA_1],ax
		mov	es:[di+MIDDLE_BLOCK_VGA_2],ax
		mov	es:[di+BOTTOM_BLOCK_VGA],ax
		ret
write_blank_vga	endp

;==============================================================================
;
;	WRITE VOWEL
;	Input
;		AL = character
;		AH = attribute middle (ignore on VGA)
;		CH = attribute block 0
;		DH = attribute block 1
;		DL = display attribute
;
;==============================================================================
write_vowel_vga	proc	near
		assume	ds:code
		mov	ah,ch
		call	convert_attr_vga
		mov	ch,ah

		mov	ah,dh
		call	convert_attr_vga
		mov	dh,ah

		and	ch,FONT1_ATTR		;Select font 1
		and	dh,FONT1_ATTR		;Select font 1

		xor	bh,bh
		mov	bl,al			;get top character
		mov	si,bx			;make base
		shl	si,1			;word
		mov	si,enchance_disp_table_vga[si]
		mov	ax,[si+FONT_BLOCK_3]
		or	ah,ch			;Make attribute
		mov	es:[di+TOP_BLOCK_VGA_1],ax	;Write to screen

		add	si,FONT_BLOCK_4
		test	dl,ATTR_6
		jz	write_vowel_vga_1
		add	si,FONT_BLOCK_6-FONT_BLOCK_4

write_vowel_vga_1:
		mov	ax,[si]
		or	ah,dh			;Make attribute
		mov	es:[di+TOP_BLOCK_VGA_2],ax	;Write to screen
		ret

write_vowel_vga	endp

;==============================================================================
;
;	WRITE MIDDLE
;	Input
;		AH = attribute
;		AL = character middle
;		DL = display attribute
;		ES:DI = write address
;	Output
;		AH = attribute middle
;
;==============================================================================
write_middle_vga	proc	near

		assume	ds:code
		call	convert_attr_vga
		test	dl,ATTR_7		;Test enchance write
		jz	write_middle_vga_1	;Go to write normal

		;
		;	Enchance write
		;
		xor	bh,bh
		mov	bl,al
		mov	si,bx
		shl	si,1			;word
		mov	si,enchance_disp_table_vga[si]
		mov	ch,ah			;Get char attribute
		and	ch,FONT1_ATTR		;Select font 1
		lodsw
		or	ah,ch			;Make attribute
		mov	es:[di+TOP_BLOCK_VGA_1],ax	;write to video screen
		lodsw
		or	ah,ch
		mov	es:[di+TOP_BLOCK_VGA_2],ax
		lodsw
		or	ah,ch
		mov	es:[di+MIDDLE_BLOCK_VGA_1],ax
		lodsw
		or	ah,ch
		mov	es:[di+MIDDLE_BLOCK_VGA_2],ax
		lodsw
		or	ah,ch
		mov	es:[di+BOTTOM_BLOCK_VGA],ax
		ret

write_middle_vga_1:
		;	Normal write char
		;
		and	ah,FONT1_ATTR		;Select font 1
		mov	es:[di+MIDDLE_BLOCK_VGA_1],ax
		or	ah,FONT2_ATTR		;Select font 2
		mov	es:[di+MIDDLE_BLOCK_VGA_2],ax

		and	ah,FONT1_ATTR		;Select font 1
		mov	al,SPACE
		mov	es:[di+TOP_BLOCK_VGA_1],ax
		mov	es:[di+TOP_BLOCK_VGA_2],ax
		mov	es:[di+BOTTOM_BLOCK_VGA],ax
		ret

write_middle_vga	endp

;==============================================================================
;
;	WRITE BOTTOM
;
;==============================================================================
write_bottom_vga	proc	near
		call	convert_attr_vga
		and	ah,FONT1_ATTR		;Select font 1
		mov	es:[di+BOTTOM_BLOCK_VGA],ax	;Write to screen
		ret
write_bottom_vga	endp


subttl		<----  Subroutine - Read One Column    ---->
page
;==============================================================================
;
;	READ ONE COLUMN
;
;	This procedure read one column of character at screen mode 8
;
;	input	:  (DX) - Current Cursor Position
;
;	output	:  (AL) - Character at VC 1st
;		   (BL) - Character at VC 2nd	( — ‘ ’ ÷ ◊ ÿ Ÿ ⁄ Á )
;		   (BH) - Character at VC 2nd+1	( Ë È Í Î Ï Ì )
;
;==============================================================================

thai_down_char_vga	label	byte
		;	ÿ    Ÿ	  ⁄
		db	0d8h,0d9h,0dah
thai_down_char_vga_end	= $-thai_down_char_vga

thai_up_char_vga	label	byte
		;	—    ‘	  ’    ◊    ÷	 Á    Ì
		db	0d1h,0d4h,0d5h,0d6h,0d7h,0e7h,0edh
thai_up_char_vga_end	= $-thai_up_char_vga

thai_top_char_vga	label	byte
		;	Ë    È	  Í    Î    Ï
		db	0e8h,0e9h,0eah,0ebh,0ech
thai_top_char_vga_end	= $-thai_top_char_vga

thai_com_char_vga_1	label	byte
		;
		db	0d1h,0d1h,0d1h,0d1h		; — base of Ä Å Ç	É
		db	0d5h,0d5h,0d5h,0d5h		; ’ base of Ñ Ö Ü á
		db	0d6h,0d6h,0d6h,0d6h		; ÷ base of à â ä ã
		db	0d7h,0d7h,0d7h,0d7h		; ◊ base of å ç é è
		db	0d4h,0d4h,0d4h,0d4h,0d4h	; ‘ base of ê ë í ì î

thai_com_char_vga_2	label	byte
		;
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh,0ech	; Ë È Í Î Ï

read_screen_vga	proc	near

		push	es
		push	si
		push	di
		push	dx
		push	cx

		cld
		mov	es,video_seg
		call	get_position_offset	;CONVERT DX TO OFFSET IN DI
		xor	dx,dx			;Clear vc 2 char

		;
		;	SCAN TOP LINE - Combine char
		;
		mov	ax,es:[di+TOP_BLOCK_VGA_1]	;top char
		and	ah,FONT2_ATTR		;keep font bit
		mov	ah,byte ptr es:[di+TOP_BLOCK_VGA_2]
		jnz	read_screen_vga_um_2

read_screen_vga_um_1:
		;for font attr 1
		mov	dh,0e8h
		cmp	ax,0d3e5h
		je	read_screen_vga_2mid
		cmp	ax,087e5h
		je	read_screen_vga_2mid

		mov	dh,0e9h
		cmp	ax,0d391h
		je	read_screen_vga_2mid
		cmp	ax,08791h
		je	read_screen_vga_2mid

		mov	dh,0eah
		cmp	ax,0d392h
		je	read_screen_vga_2mid
		cmp	ax,08792h
		je	read_screen_vga_2mid

read_screen_vga_um_2:
		;for font attr 2
		mov	dh,0ebh
		cmp	ax,0d3e5h
		je	read_screen_vga_2mid
		cmp	ax,087e5h
		je	read_screen_vga_2mid

		xor	dx,dx

		cmp	al,080h			;start of combine
		jb	read_screen_vga_1  	;not combine
		cmp	al,094h			;end of combine
		ja	read_screen_vga_1  	;not combine
		xor	bx,bx
		sub	al,080h
		mov	bl,al
		mov	dl,cs:thai_com_char_vga_1[bx]
		mov	dh,cs:thai_com_char_vga_2[bx]

read_screen_vga_2mid:;
		jmp	read_screen_vga_mid

read_screen_vga_1:
		;	SCAN TOP LINE - Top char
		;
		push	es
		push	di
		mov	bx,cs
		mov	es,bx
		mov	di,offset thai_top_char_vga
		mov	cx,thai_top_char_vga_end
		or	cx,cx
		repnz	scasb
		pop	di
		pop	es
		jnz	read_screen_vga_2
		mov	dh,al
		jmp	read_screen_vga_bot

read_screen_vga_2:
		;	SCAN TOP LINE - Up char
		;
		push	es
		push	di
		mov	bx,cs
		mov	es,bx
		mov	di,offset thai_up_char_vga
		mov	cx,thai_up_char_vga_end
		or	cx,cx
		repnz	scasb
		pop	di
		pop	es
		jnz	read_screen_vga_bot
		mov	dl,al
		jmp	read_screen_vga_mid

read_screen_vga_bot:
		;	SCAN BOTTOM LINE - bottom char
		;
		mov	ax,es:[di+BOTTOM_BLOCK_VGA]	;bottom char
		cmp	al,0d8h			;start of bottom
		jb	read_screen_vga_mid 	;not bottom
		cmp	al,0dah			;end of bottom
		ja	read_screen_vga_mid 	;not bottom
		mov	dl,al
		jmp	read_screen_vga_mid

read_screen_vga_mid:;
		;	SCAN MIDDLE LINE - middle char
		;
		mov	ax,es:[di+MIDDLE_BLOCK_VGA_1];middle char
		and	ah,FONT2_ATTR		;keep font bot
		jz	read_screen_vga_mid_1
		jmp	read_screen_vga_spc

read_screen_vga_mid_1:
		xor	bx,bx
		mov	bl,al
		mov	al,cs:print_screen_table_vga[bx]
		cmp	al,PSC_CASE_1		;Case “	(0D2h)
		jne	read_screen_vga_mid_2
		jmp	read_screen_vga_mid_case_1

read_screen_vga_mid_2:
		cmp	al,PSC_CASE_2		;Case ﬁ	(0DEh)
		jne	read_screen_vga_mid_3
		jmp	read_screen_vga_mid_case_2

read_screen_vga_mid_3:
		jmp	read_screen_vga_x

read_screen_vga_mid_case_1:
		;
		;	CASE “ ” Â
		;
		cmp	byte ptr es:[di+BOTTOM_BLOCK_VGA],94h	;tail
		jne	read_screen_vga_mid_case_1_1
		mov	al,0e5h
		jmp	read_screen_vga_x

read_screen_vga_mid_case_1_1:
		cmp	byte ptr es:[di+TOP_BLOCK_VGA_2],0d3h
		jne	read_screen_vga_mid_case_1_2
		mov	al,0d3h
		jmp	read_screen_vga_x

read_screen_vga_mid_case_1_2:
		cmp	byte ptr es:[di+TOP_BLOCK_VGA_2]-2,0d3h
		jne	read_screen_vga_mid_case_1_3
		mov	al,0d3h
		jmp	read_screen_vga_x

read_screen_vga_mid_case_1_3:
		cmp	byte ptr es:[di+TOP_BLOCK_VGA_2]-2,087h
		jne	read_screen_vga_mid_case_1_4
		mov	al,0d3h
		jmp	read_screen_vga_x

read_screen_vga_mid_case_1_4:
		mov	al,0d2h
		jmp	read_screen_vga_x

read_screen_vga_mid_case_2:
		;
		;	CASE ﬁ ‚ „ ‰
		;
		mov	al,es:[di+TOP_BLOCK_VGA_2]
		cmp	al,0dbh
		jne	read_screen_vga_mid_case_2_1
		mov	al,0e2h
		jmp	read_screen_vga_x

read_screen_vga_mid_case_2_1:
		cmp	al,0dch
		jne	read_screen_vga_mid_case_2_2
		mov	al,0e3h
		jmp	read_screen_vga_x

read_screen_vga_mid_case_2_2:
		cmp	al,0ddh
		jne	read_screen_vga_mid_case_2_3
		mov	al,0e4h
		jmp	read_screen_vga_x

read_screen_vga_mid_case_2_3:
		mov	al,0deh
		jmp	read_screen_vga_x

read_screen_vga_spc:
		;
		;	CASE GRAPHIC CHAR
		;
		mov	ah,es:[di+MIDDLE_BLOCK_VGA_2]
		mov	cx,11			;11 graphic
		mov	bl,095h
		mov	si,offset font_95

read_screen_vga_spc_1:
		cmp	cs:[si+4],al
		jne	read_screen_vga_spc_2
		cmp	cs:[si+6],ah
		jne	read_screen_vga_spc_2
		mov	al,bl
		jmp	read_screen_vga_x

read_screen_vga_spc_2:
		add	si,10
		inc	bl
		loop	read_screen_vga_spc_1

		mov	al,020h			;* fix 0efh
		jmp	read_screen_vga_x

read_screen_vga_x:
		;	EXIT
		;
		mov	bx,dx
		pop	cx
		pop	dx
		pop	di
		pop	si
		pop	es
		ret

read_screen_vga	endp

;
code		ends
;
end

page	60,132
Title	V-EWRITE.ASM --- Video Write thai driver for EGA
;============================================================================
;
;
;	Program : V-EWRITE.ASM
;	Purpose : This module support Write Thai 25 lines driver for EGA
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: Nov 16, 1987
;	Last update	: July 14,1988
;
;				
;	Tools		: MASM Version 5.1
;			: LINK Version 3.65
;
;
;	Compile Method	: MASM V-EWRITE;
;
;============================================================================

include	tsm.inc			;common equates include file.
ifdef debug
include v-ewrite.pub
endif

public	video_write_table_ega

extrn	vc1_seg			:WORD
extrn	vc2_seg			:WORD

extrn	video_disp_table	:BYTE
extrn	enchance_disp_table_ega	:WORD
extrn	bw_attr_table		:BYTE
extrn	print_screen_table_ega	:BYTE
extrn	efnt_95			:BYTE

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
extrn	conv_attr_flag		:BYTE

extrn	get_video_offset	:NEAR
extrn	get_position_offset	:NEAR
extrn	combine_t25		:NEAR
extrn	hide_cursor_t25		:NEAR
extrn	set_cursor_posn		:NEAR


code		segment	para public 'code'
		assume	cs:code,ds:code

video_write_table_ega	label	word
		dw	convert_attr_ega
		dw	update_attr_ega	
		dw	recall_cursor_rf_ega
		dw	recall_cursor_t25_ega
		dw	write_cursor_rf_ega
		dw	write_cursor_t25_ega
		dw	write_thai_ega	
		dw	write_blank_ega	
		dw	write_vowel_ega	
		dw	write_middle_ega		
		dw	write_bottom_ega
		dw	read_screen_ega	

TOP_BLOCK_EGA_1		=	0*ROW_SIZE
MIDDLE_BLOCK_EGA_1	=	1*ROW_SIZE
MIDDLE_BLOCK_EGA_2	=	2*ROW_SIZE
BOTTOM_BLOCK_EGA 	=	3*ROW_SIZE

subttl		convert_attr_ega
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
convert_attr_ega	proc	near
		test	cs:mode_option_1,CONVERT_ATB
		jnz	convert_attr_ega_1

		cmp	cs:conv_attr_flag,ON
		je	convert_attr_ega_2
		ret

convert_attr_ega_1:
		test	ah,08h			;check high light bit
		jnz	convert_attr_ega_1a
		ret

convert_attr_ega_1a:
		;
		;	make high light to reverse
		;
		push	bx
		mov	bl,ah
		and	ah,80h			;keep background bit
		and	bl,77h
		ror	bl,1
		ror	bl,1
		ror	bl,1
		ror	bl,1
		or	ah,bl
		pop	bx
		ret

convert_attr_ega_2:	
		;
		;	For VGA LCD
		;
		cmp	cs:enable_use_bw,ON
		jne	convert_attr_ega_2x
		cmp	cs:video_type,LCD_DEVICE
		jne	convert_attr_ega_2x

		push	bx
		xor	bx,bx
		mov	bl,ah
		mov	ah,cs:bw_attr_table[bx]
		pop	bx

convert_attr_ega_2x:	
		;
		;	No monochrome attach to EGA
		;
		ret

convert_attr_ega	endp


subttl		make_cursor_attr_ega
page
;==============================================================================
;
;	MAKE CURSOR ATTRIBUTE
;	input	: AL = current attribute
;		  DL = select attribute
;	Return    AH = output attribute 	
;
;==============================================================================
make_cursor_attr_ega	proc	near

		mov	ah,al
		mov	dh,dl
		and	ah,77h			;Check back ground color
		and	dh,77h			;
		cmp	ah,dh			;with select background 
		je	make_cursor_attr_ega_1
		;
		;	Use select background attribute
		;
		mov	ah,dh
		ret

make_cursor_attr_ega_1:
		;
		;	Make reverse background attribute
		;
		not	ah
		and	ah,77h
		ret
		
make_cursor_attr_ega	endp


subttl		map_cursor_ega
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
map_cursor_ega	proc	near
		mov	bx,MIDDLE_BLOCK_EGA_2
		test	cl,HAS_UM
		jnz	map_cursor_ega_x

		mov	bx,TOP_BLOCK_EGA_1
		test	cl,HAS_TOP
		jnz	map_cursor_ega_x

		mov	bx,TOP_BLOCK_EGA_1
		test	cl,HAS_UP
		jnz	map_cursor_ega_x

		mov	bx,BOTTOM_BLOCK_EGA
		test	cl,HAS_BOTTOM
		jnz	map_cursor_ega_x

		mov	bx,MIDDLE_BLOCK_EGA_2

map_cursor_ega_x:		
		ret

map_cursor_ega	endp	


subttl		write_cursor_rf_ega
page
;==============================================================================
;
;	WRITE CURESOR REFRESH
;
;==============================================================================
write_cursor_rf_ega	proc	near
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
	
		call	map_cursor_ega

write_cursor_rf_ega_1:
		mov	old_cursor_offset,di
		mov	old_cursor_block,bx

		test	cursor_flag,CURSOR_INPAGE
		jz	write_cursor_rf_ega_x

		test	cursor_flag,CURSOR_VISIBLE
		jz	write_cursor_rf_ega_x
		
		cmp	enable_real_cursor,ON
		jne	write_cursor_rf_ega_2
		add	di,bx
		shr	di,1			;DIVIDE BY 2
		mov	cx,di
		mov	cursor_last_set,cx	;save

		call	set_cursor_posn
		jmp	write_cursor_rf_ega_x

write_cursor_rf_ega_2:
		;
		;	Save cursor attribute
		;
		mov	si,offset old_cursor_attr
		mov	al,es:[di+TOP_BLOCK_EGA_1+1]
		mov	[si],al
		mov	al,es:[di+MIDDLE_BLOCK_EGA_1+1]
		mov	[si+1],al
		mov	al,es:[di+MIDDLE_BLOCK_EGA_2+1]
		mov	[si+2],al
		mov	al,es:[di+BOTTOM_BLOCK_EGA+1]
		mov	[si+3],al
		mov	dl,select_cursor_attr
		cmp	bx,MIDDLE_BLOCK_EGA_2
		je	write_cursor_rf_ega_3

		;
		;	Use Dash cursor for vowel
		;
		mov	al,es:[di+bx+1]
		call	make_cursor_attr_ega
		and	al,088h			;Keep font select bit
						;and blink bit
		or	al,ah			;put attribute
		mov	es:[di+bx+1],al
		jmp	write_cursor_rf_ega_x

write_cursor_rf_ega_3:
		;
		;	Use Block cursor for vowel with attribute middle 
		;
		mov	cl,font_block
		xor	ch,ch
		inc	di			;Point to attribute
		mov	al,es:[di+bx]		;BX = middle
		call	make_cursor_attr_ega

write_cursor_rf_ega_4:
		mov	al,es:[di]
		and	al,088h			;Keep font select bit
						;and blink bit
		or	al,ah			;put attribute
		mov	es:[di],al
		add	di,ROW_SIZE
		loop	write_cursor_rf_ega_4

write_cursor_rf_ega_x:
		pop	bx
		pop	cx
		pop	dx
		pop	di
		pop	si
		pop	es
		pop	ds
		ret

write_cursor_rf_ega	endp


subttl		recall_cursor_rf_ega
page
;==============================================================================
;
;	RECALL CURSOR THAI 
;
;	This procedure clear emulated cursor
;
;==============================================================================
recall_cursor_rf_ega	proc	near
		
		push	ds
		push	es
		push	si
		push	di
		push	ax

		mov	ax,cs
		mov	ds,ax
		assume	ds:code
		cmp	enable_real_cursor,ON
		je	recall_cursor_rf_ega_x

		mov	es,video_seg
		mov	di,old_cursor_offset
		mov	si,offset old_cursor_attr
		mov	al,[si]
		mov	es:[di+TOP_BLOCK_EGA_1+1],al
		mov	al,[si+1]
		mov	es:[di+MIDDLE_BLOCK_EGA_1+1],al
		mov	al,[si+2]
		mov	es:[di+MIDDLE_BLOCK_EGA_2+1],al
		mov	al,[si+3]
		mov	es:[di+BOTTOM_BLOCK_EGA+1],al

recall_cursor_rf_ega_x:
		pop	ax
		pop	di
		pop	si
		pop	es
		pop	ds
		ret

recall_cursor_rf_ega	endp



subttl		write_cursor_t25
page
;==============================================================================
;
;	WRITE CURSOR THAI 25 Mode
;
;	This procedure write emulated cursor in Thai 25 mode
;
;==============================================================================
write_cursor_t25_ega	proc	near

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
		jne	write_cursor_t25_ega_0
		jmp	write_cursor_t25_ega_x

write_cursor_t25_ega_0:
		mov	dx,bios_data
		mov	es,dx
		assume	es:bios_data
		mov	dx,es:cursor_posn

		mov	es,video_seg
		assume	es:nothing
		call	get_position_offset	;Return in DX
		mov	old_cursor_offset,di	;Save current write address

		test	mode_option_1,BLOCK_CURSOR
		jnz	write_cursor_t25_ega_1	;Use cursor block

		;
		;	Use cursor dash
		;
		add	di,cursor_dash_position
		mov	al,es:[di+1]		;Get attribute
		mov	old_cursor_attr,al	;Save old attribute

		mov	dl,cursor_dash_attr
		call	make_cursor_attr_ega
		and	al,088h			;Keep font select bit
						;and blink bit

		or	al,ah			;put attribute
		mov	es:[di+1],al
		jmp	write_cursor_t25_ega_x
		
write_cursor_t25_ega_1:
		;
		;	Write Block cursor
		;		
		mov	al,es:[di+1]		;Get attribute
		mov	old_cursor_attr,al	;Save old attribute

		mov	dl,cursor_block_attr
		call	make_cursor_attr_ega
		mov	cl,cs:font_block
		xor	ch,ch

		inc	di			;Point to attribute

write_cursor_t25_ega_2:
		mov	al,es:[di]		;Get attribute
		and	al,088h			;Keep font select bit
						;and blink bit

		or	al,ah			;put attribute

		mov	es:[di],al	
		add	di,ROW_SIZE
		loop	write_cursor_t25_ega_2

write_cursor_t25_ega_x:
		pop	bx
		pop	cx
		pop	dx
		pop	di
		pop	es
		pop	ds
		ret

write_cursor_t25_ega	endp


subttl		recall_cursor_t25
page
;==============================================================================
;
;	RECALL CURSOR THAI 
;
;	This procedure clear emulated cursor
;
;==============================================================================
recall_cursor_t25_ega	proc	near
		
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
		jne	recall_cursor_t25_ega_0
		jmp	recall_cursor_t25_ega_x

recall_cursor_t25_ega_0:
		mov	es,video_seg
		mov	al,old_cursor_attr
		mov	di,old_cursor_offset

		test	mode_option_1,BLOCK_CURSOR
		jnz	recall_cursor_t25_ega_1

		add	di,cursor_dash_position
		mov	es:[di+1],al	
		jmp	recall_cursor_t25_ega_x		
		
recall_cursor_t25_ega_1:
		;
		;	BLOCK CURSOR
		;
		mov	cl,cs:font_block
		xor	ch,ch
		inc	di			;Point to attribute
		mov	ah,al
		and	ah,0f7h

recall_cursor_t25_ega_2:
		mov	al,es:[di]		;Get attribute
		and	al,FONT2_ATTR		;Keep font select bit
		or	al,ah
		mov	es:[di],al	
		add	di,ROW_SIZE
		loop	recall_cursor_t25_ega_2

recall_cursor_t25_ega_x:
		pop	ax
		pop	bx
		pop	cx
		pop	di
		pop	es
		pop	ds
		ret

recall_cursor_t25_ega	endp


subttl		update_attr_ega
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
update_attr_ega	proc	near
		push	ds
		push	es

		mov	ds,cs:vc1_seg
		mov	es,cs:video_seg
		mov	si,di

update_attr_ega_1:
		mov	ah,[si+1]
		call	convert_attr_ega
		and	ah,FONT1_ATTR		;Select font 1
		mov	di,si
		call	get_video_offset

		push	cx
		mov	cl,cs:font_block
		xor	ch,ch
		inc	di

update_attr_ega_2:
		mov	al,es:[di]
		and	al,FONT2_ATTR
		or	al,ah
		mov	es:[di],al
		add	di,ROW_SIZE
		loop	update_attr_ega_2

		pop	cx
		add	si,2
		loop	update_attr_ega_1

		pop	es
		pop	ds
		ret
update_attr_ega	endp


subttl		write_video_ega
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
write_video_ega	proc	near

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
		call	write_middle_ega    	;Write vc 1 char
		pop	ax
		mov	ch,ah			;Keep char middle attr.

		pop	ax			;Recall vc2 char
		or	ax,ax
		jz	write_video_ega_x   	;Exit if no char

		call	combine_t25		;Make combine
		or	al,al			;Check bottom char
		jz	write_video_ega_1   	;Write top char

		push	ax
		mov	ah,ch			;AH =attribute,AL=bottom char
		call	write_bottom_ega
		pop	ax
		
write_video_ega_1:
		or	ah,ah			;Check top char
		jz	write_video_ega_x   	;Exit

		mov	al,ah			;AL = character
		mov	dh,ch			;DH=CH=attribute
		call	write_vowel_ega		;DL=display attribute

write_video_ega_x:
		pop	di
		pop	es
		pop	ds
		ret

write_video_ega	endp


subttl		write_thai_ega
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
write_thai_ega	proc	near
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		mov	es,vc2_seg		;Get vc 2 character
		mov	dx,es:[di]
		mov	es,vc1_seg		;Get vc 1 character
		mov	ax,es:[di]
		jmp	write_video_ega		;Write it normal

write_thai_ega	endp


;==============================================================================
;
;	WRITE BLANK
;
;==============================================================================
write_blank_ega	proc	near
		assume	ds:code
		call	convert_attr_ega
		and	ah,FONT1_ATTR		;Select font 1
		mov	al,SPACE
		mov	es:[di+TOP_BLOCK_EGA_1],ax
		mov	es:[di+MIDDLE_BLOCK_EGA_1],ax
		mov	es:[di+MIDDLE_BLOCK_EGA_2],ax
		mov	es:[di+BOTTOM_BLOCK_EGA],ax
		ret
write_blank_ega	endp

;==============================================================================
;
;	WRITE VOWEL
;	Input
;		AL = character
;		AH = attribute middle (ignore on EGA)
;		CH = attribute block 0
;		DH = attribute block 1
;		DL = display attribute
;
;==============================================================================
write_vowel_ega	proc	near
		assume	ds:code
		mov	ah,ch
		call	convert_attr_ega
		mov	ch,ah

		mov	ah,dh
		call	convert_attr_ega
		mov	dh,ah

		and	ch,FONT1_ATTR		;Select font 1
		and	dh,FONT1_ATTR		;Select font 1

		xor	bh,bh	
		mov	bl,al			;get top character
		mov	si,bx			;make base
		shl	si,1			;word
		mov	si,enchance_disp_table_ega[si]
		mov	ax,[si+FONT_BLOCK_5]
		or	ah,ch			;Make attribute

		test	dl,ATTR_6
		jz	write_vowel_ega_1
		mov	ax,[si+FONT_BLOCK_6]
		or	ah,dh			;Make attribute

write_vowel_ega_1:
		mov	es:[di+TOP_BLOCK_EGA_1],ax	;Write to screen
		ret

write_vowel_ega	endp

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
write_middle_ega	proc	near

		assume	ds:code
		call	convert_attr_ega
		test	dl,ATTR_7		;Test enchance write
		jz	write_middle_ega_1	;Go to write normal

		;
		;	Enchance write
		;
		xor	bh,bh
		mov	bl,al
		mov	si,bx
		shl	si,1			;word
		mov	si,enchance_disp_table_ega[si]
		mov	ch,ah			;Get char attribute
		and	ch,FONT1_ATTR		;Select font 1
		lodsw
		or	ah,ch			;Make attribute
		mov	es:[di+TOP_BLOCK_EGA_1],ax	;write to video screen
		lodsw
		or	ah,ch			
		mov	es:[di+MIDDLE_BLOCK_EGA_1],ax
		lodsw
		or	ah,ch			
		mov	es:[di+MIDDLE_BLOCK_EGA_2],ax
		lodsw
		or	ah,ch			
		mov	es:[di+BOTTOM_BLOCK_EGA],ax
		ret

write_middle_ega_1:
		;	Normal write char
		;
		and	ah,FONT1_ATTR		;Select font 1
		mov	es:[di+MIDDLE_BLOCK_EGA_1],ax
		or	ah,FONT2_ATTR		;Select font 2
		mov	es:[di+MIDDLE_BLOCK_EGA_2],ax

		and	ah,FONT1_ATTR		;Select font 1
		mov	al,SPACE
		mov	es:[di+TOP_BLOCK_EGA_1],ax
		mov	es:[di+BOTTOM_BLOCK_EGA],ax
		ret

write_middle_ega	endp

;==============================================================================
;
;	WRITE BOTTOM
;
;==============================================================================
write_bottom_ega	proc	near
		call	convert_attr_ega
		and	ah,FONT1_ATTR		;Select font 1
		mov	es:[di+BOTTOM_BLOCK_EGA],ax	;Write to screen
		ret
write_bottom_ega	endp

TOP_BLOCK_EGA_2	=	TOP_BLOCK_EGA_1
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
thai_down_char_ega	label	byte
		;	ÿ    Ÿ	  ⁄   
		db	0d8h,0d9h,0dah
thai_down_char_ega_end	= $-thai_down_char_ega

thai_up_char_ega	label	byte
		;	—    ‘	  ’    ◊    ÷	 Á    Ì	   
		db	0d1h,0d4h,0d5h,0d6h,0d7h,0e7h,0edh
thai_up_char_ega_end	= $-thai_up_char_ega
thai_up_char_ega_ext	label	byte
		;	—    ‘	  ’    ◊    ÷	 Á    Ì	   
		db	081h,082h,083h,084h,085h,086h,08dh

thai_top_char_ega	label	byte
		;	Ë    È	  Í    Î    Ï	 
		db	0e8h,0e9h,0eah,0ebh,0ech
thai_top_char_ega_end	= $-thai_top_char_ega
thai_top_char_ega_ext	label	byte
		;	Ë    È	  Í    Î    Ï	 
		db	088h,089h,08ah,08bh,08ch

thai_com_char_ega_1	label	byte
		;
		db	0d1h,0d1h,0d1h,0d1h		; — base of Ä Å Ç	É
		db	0d5h,0d5h,0d5h,0d5h		; ’ base of Ñ Ö Ü á
		db	0d6h,0d6h,0d6h,0d6h		; ÷ base of à â ä ã
		db	0d7h,0d7h,0d7h,0d7h		; ◊ base of å ç é è
		db	0d4h,0d4h,0d4h,0d4h,0d4h	; ‘ base of ê ë í ì î

thai_com_char_ega_2	label	byte
		;
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh,0ech	; Ë È Í Î Ï

read_screen_ega	proc	near

		push	es
		push	si
		push	di
		push	dx
		push	cx

		cld 
		mov	es,video_seg
		call	get_position_offset	;CONVERT DX TO OFFSET IN DI
		xor	dx,dx			;Clear vc 2 char

read_screen_ega_1:
		;
		;	SCAN TOP LINE - Combine char
		;
		mov	ax,es:[di+TOP_BLOCK_EGA_1]	;top or bottom char
		test	ah,FONT2_ATTR
		jz	read_screen_ega_comb

read_screen_ega_top_ext:
		;
		;	Scan up char with Extend top char
		;
		push	es
		push	di
		mov	bx,cs
		mov	es,bx
		mov	di,offset thai_top_char_ega_ext
		mov	cx,thai_top_char_ega_end
		or	cx,cx
		repnz	scasb
		pop	di
		pop	es
		jnz	read_screen_ega_up_ext


		mov	si,thai_top_char_ega_end
		inc	cx
		sub	si,cx
		mov	dh,cs:thai_top_char_ega[si]
		jmp	read_screen_ega_bot

read_screen_ega_up_ext:
		;	SCAN TOP LINE - Extend Up char
		;
		push	es
		push	di
		mov	bx,cs
		mov	es,bx
		mov	di,offset thai_up_char_ega_ext
		mov	cx,thai_up_char_ega_end
		or	cx,cx
		repnz	scasb
		pop	di
		pop	es
		jnz	read_screen_ega_bot

		mov	si,thai_up_char_ega_end
		inc	cx
		sub	si,cx
		mov	dl,cs:thai_up_char_ega[si]
		jmp	read_screen_ega_mid

read_screen_ega_comb:
		cmp	al,080h			;start of combine
		jb	read_screen_ega_top  	;not combine
		cmp	al,094h			;end of combine
		ja	read_screen_ega_top  	;not combine
		xor	bx,bx
		sub	al,080h
		mov	bl,al
		mov	dl,cs:thai_com_char_ega_1[bx]
		mov	dh,cs:thai_com_char_ega_2[bx]
		jmp	read_screen_ega_mid
		
read_screen_ega_top:
		;	SCAN TOP LINE - Top char
		;
		push	es
		push	di
		mov	bx,cs
		mov	es,bx
		mov	di,offset thai_top_char_ega
		mov	cx,thai_top_char_ega_end
		or	cx,cx
		repnz	scasb
		pop	di
		pop	es
		jnz	read_screen_ega_up
		mov	dh,al
		jmp	read_screen_ega_bot

read_screen_ega_up:
		;	SCAN TOP LINE - Up char
		;
		push	es
		push	di
		mov	bx,cs
		mov	es,bx
		mov	di,offset thai_up_char_ega
		mov	cx,thai_up_char_ega_end
		or	cx,cx
		repnz	scasb
		pop	di
		pop	es
		jnz	read_screen_ega_bot
		mov	dl,al
		jmp	read_screen_ega_mid

read_screen_ega_bot:
		;	SCAN BOTTOM LINE - bottom char
		;
		mov	ax,es:[di+BOTTOM_BLOCK_EGA]	;bottom char
		cmp	al,0d8h			;start of bottom
		jb	read_screen_ega_mid 	;not bottom 
		cmp	al,0dah			;end of bottom
		ja	read_screen_ega_mid 	;not bottom
		mov	dl,al
		jmp	read_screen_ega_mid

read_screen_ega_mid:;
		;	SCAN MIDDLE LINE - middle char
		;
		mov	ax,es:[di+MIDDLE_BLOCK_EGA_1];middle char
		test	ah,FONT2_ATTR		;keep font bot
		jz	read_screen_ega_mid_1			
		jmp	read_screen_ega_spc

read_screen_ega_mid_1:
		xor	bx,bx
		mov	bl,al
		mov	al,cs:print_screen_table_ega[bx]
		cmp	al,PSC_CASE_1		;Case “	(0D2h)
		jne	read_screen_ega_mid_2		
		jmp	read_screen_ega_mid_case_1		

read_screen_ega_mid_2:
		cmp	al,PSC_CASE_2		;Case ﬁ	(0DEh)
		jne	read_screen_ega_mid_3		
		jmp	read_screen_ega_mid_case_2		

read_screen_ega_mid_3:
		jmp	read_screen_ega_x	;al OK.
		
read_screen_ega_mid_case_1:
		;
		;	CASE “ ” Â	
		;
		cmp	byte ptr es:[di+BOTTOM_BLOCK_EGA],94h	;tail
		jne	read_screen_ega_mid_case_1_1
		mov	al,0e5h
		jmp	read_screen_ega_x

read_screen_ega_mid_case_1_1:
		cmp	byte ptr es:[di+TOP_BLOCK_EGA_1],0d3h
		jne	read_screen_ega_mid_case_1_2
		mov	al,0d3h
		jmp	read_screen_ega_x

read_screen_ega_mid_case_1_2:	;check um char at previous not necessary
read_screen_ega_mid_case_1_3:	;check um char with extended
		
read_screen_ega_mid_case_1_4:	;assume ua char
		mov	al,0d2h
		jmp	read_screen_ega_x

read_screen_ega_mid_case_2:
		;
		;	CASE ﬁ ‚ „ ‰	
		;
		mov	ax,es:[di+TOP_BLOCK_EGA_1]
		test	ah,FONT2_ATTR
		jnz	read_screen_ega_mid_case_2_3

		cmp	al,0dbh
		jne	read_screen_ega_mid_case_2_1
		mov	al,0e2h
		jmp	read_screen_ega_x

read_screen_ega_mid_case_2_1:
		cmp	al,0dch
		jne	read_screen_ega_mid_case_2_2
		mov	al,0e3h
		jmp	read_screen_ega_x

read_screen_ega_mid_case_2_2:
		cmp	al,0ddh
		jne	read_screen_ega_mid_case_2_3
		mov	al,0e4h
		jmp	read_screen_ega_x

read_screen_ega_mid_case_2_3:
		mov	al,0deh
		jmp	read_screen_ega_x

read_screen_ega_spc:
		;
		;	CASE GRAPHIC CHAR
		;
		mov	ah,es:[di+TOP_BLOCK_EGA_1]
		mov	bh,es:[di+MIDDLE_BLOCK_EGA_2]
		mov	cx,11			;11 graphic
		mov	bl,095h
		mov	si,offset efnt_95

read_screen_ega_spc_1:
		cmp	byte ptr cs:[si+FONT_BLOCK_1],ah
		jne	read_screen_ega_spc_2
		cmp	byte ptr cs:[si+FONT_BLOCK_2],al
		jne	read_screen_ega_spc_2
		cmp	byte ptr cs:[si+FONT_BLOCK_3],bh
		jne	read_screen_ega_spc_2
		mov	al,bl
		jmp	read_screen_ega_x		

read_screen_ega_spc_2:
		add	si,FONT_BLOCK_5		;skip next
		inc	bl
		loop	read_screen_ega_spc_1

		mov	al,020h			;* fix 0efh
		jmp	read_screen_ega_x		

read_screen_ega_x:
		;	EXIT
		;
		mov	bx,dx
		pop	cx
		pop	dx
		pop	di
		pop	si
		pop	es
		ret

read_screen_ega	endp

;
code		ends
;
end


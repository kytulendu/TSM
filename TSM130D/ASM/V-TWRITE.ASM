page	60,132
Title	V-TWRITE.ASM --- Video Write TGA thai driver for TGA
;============================================================================
;
;
;	Program : V-TWRITE.ASM
;	Purpose : This module support Write Thai 25 lines driver for TGA
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: Nov 16, 1987
;	Last update	: June 18,1989
;
;				
;	Tools		: MASM Version 5.1
;			: LINK Version 3.65
;
;
;	Compile Method	: MASM V-TWRITE;
;
;============================================================================

include	tsm.inc			;common equates include file.
ifdef debug
include v-twrite.pub
endif

public	video_write_table_tga

extrn	print_screen_table_tga	:BYTE

extrn	vc1_seg			:WORD
extrn	vc2_seg			:WORD
extrn	video_seg		:WORD
extrn	font_block		:BYTE
extrn	mode_option_1		:BYTE
extrn	cursor_flag		:BYTE
extrn	current_cursor_type	:WORD
extrn	old_cursor_position	:WORD
extrn	old_cursor_offset	:WORD
extrn	old_cursor_attr		:BYTE
extrn	old_cursor_block	:WORD
extrn	cursor_last_set		:WORD

extrn	get_video_offset	:NEAR
extrn	get_position_offset	:NEAR
extrn	combine_t25		:NEAR
extrn	set_cursor_posn		:NEAR
extrn	set_cursor_type		:NEAR


code		segment	para public 'code'
		assume	cs:code,ds:code

video_write_table_tga	label	word
		dw	convert_attr_tga
		dw	update_attr_tga	
		dw	recall_cursor_rf_tga
		dw	recall_cursor_t25_tga
		dw	write_cursor_rf_tga
		dw	write_cursor_t25_tga
		dw	write_thai_tga	
		dw	write_blank_tga	
		dw	write_vowel_tga	
		dw	write_middle_tga		
		dw	write_bottom_tga
		dw	read_screen_tga	

TOP_BLOCK_TGA_1		=	0*ROW_SIZE
MIDDLE_BLOCK_TGA_1	=	1*ROW_SIZE
MIDDLE_BLOCK_TGA_2	=	2*ROW_SIZE
BOTTOM_BLOCK_TGA 	=	3*ROW_SIZE

subttl		convert_attr_tga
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
save_attr		db	0	;save input convert attribute
convert_attr_tga	proc	near
			test	cs:mode_option_1,CONVERT_ATB
			jz	convert_attr_tga_1
			cmp	ah,09h	;Is underline
			jnz	convert_attr_tga_1
			mov	ah,0f0h	;change to reverse			
			mov	cs:save_attr,ah	;use for middle block 2 only
			ret

convert_attr_tga_1:	;
			;	change underline attribute to normal
			;
			mov	cs:save_attr,ah	;use for middle block 2 only
			and	ah,07h
			cmp	ah,1		;underline attr?
			mov	ah,cs:save_attr	;recall attr
			je	convert_attr_tga_2	;yes
			ret

convert_attr_tga_2:
			or	ah,00000110b	;change 01h to 07h
			ret			
			
convert_attr_tga	endp

subttl		update_attr_tga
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
update_attr_tga	proc	near
		push	ds
		push	es

		mov	ds,cs:vc1_seg
		mov	es,cs:video_seg
		mov	si,di

update_attr_tga_1:
		mov	ah,[si+1]
		call	convert_attr_tga

		mov	di,si
		call	get_video_offset

		inc	di			;point to attribute
		mov	es:[di+TOP_BLOCK_TGA_1],ah
		mov	es:[di+MIDDLE_BLOCK_TGA_1],ah
		mov	es:[di+MIDDLE_BLOCK_TGA_2],ah

		mov	ah,cs:save_attr
		mov	es:[di+BOTTOM_BLOCK_TGA],ah

		add	si,2
		loop	update_attr_tga_1

		pop	es
		pop	ds
		ret
update_attr_tga	endp


subttl		map_cursor_tga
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
map_cursor_tga	proc	near
		mov	bx,MIDDLE_BLOCK_TGA_2
		test	cl,HAS_UM
		jnz	map_cursor_tga_x

		mov	bx,TOP_BLOCK_TGA_1
		test	cl,HAS_TOP
		jnz	map_cursor_tga_x

		mov	bx,TOP_BLOCK_TGA_1
		test	cl,HAS_UP
		jnz	map_cursor_tga_x

		mov	bx,BOTTOM_BLOCK_TGA
		test	cl,HAS_BOTTOM
		jnz	map_cursor_tga_x

		mov	bx,MIDDLE_BLOCK_TGA_2

map_cursor_tga_x:		
		ret

map_cursor_tga	endp	

;==============================================================================
;
;	WRITE CURSOR REFRESH
;
;==============================================================================
write_cursor_rf_tga	proc	near

		push	ds
		push	es
		push	di
		push	dx
		push	cx
		push	bx
		
		mov	ax,cs
		mov	ds,ax
		assume	ds:code
		mov	es,video_seg
	
		call	map_cursor_tga

write_cursor_tga_rf_1:
		mov	old_cursor_offset,di
		mov	old_cursor_block,bx

		test	cursor_flag,CURSOR_INPAGE
		jz	write_cursor_rf_tga_x
		
		test	cursor_flag,CURSOR_VISIBLE
		jz	write_cursor_rf_tga_x
		
		add	di,bx
		shr	di,1			;DIVIDE BY 2
		mov	cx,di
		mov	cursor_last_set,cx	;save
		call	set_cursor_posn

		mov	cx,current_cursor_type
		call	set_cursor_type

write_cursor_rf_tga_x:
		pop	bx
		pop	cx
		pop	dx
		pop	di
		pop	es
		pop	ds
		ret

write_cursor_rf_tga	endp


subttl		recall_cursor_rf_tga
page
;==============================================================================
;
;	RECALL CURSOR THAI 
;
;	This procedure clear emulated cursor
;
;==============================================================================
recall_cursor_rf_tga	proc	near
			ret
recall_cursor_rf_tga	endp


subttl		write_cursor_t25
page
;==============================================================================
;
;	WRITE CURSOR THAI 25 Mode
;
;	This procedure write emulated cursor in Thai 25 mode
;
;==============================================================================
write_cursor_t25_tga	proc	near
			ret
write_cursor_t25_tga	endp


subttl		recall_cursor_t25
page
;==============================================================================
;
;	RECALL CURSOR THAI 
;
;	This procedure clear emulated cursor
;
;==============================================================================
recall_cursor_t25_tga	proc	near
			ret
recall_cursor_t25_tga	endp



subttl		write_video_tga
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
write_video_tga	proc	near

		assume	ds:code
		push	ds
		push	es
		push	di

		mov	es,video_seg
		push	dx			;Save vc2 char
		call	get_video_offset	;Convert offset in DI
						;and return in DI
		
		push	ax			;keep attribute
		call	write_middle_tga	;Write vc 1 char
		pop	ax
		mov	ch,ah			;Keep char middle attr.

		pop	ax			;Recall vc2 char
		or	ax,ax
		jz	write_video_tga_x	;Exit if no char

		call	combine_t25		;Make combine
		or	al,al			;Check bottom char
		jz	write_video_tga_1	;Write top char

		push	ax
		mov	ah,ch			;AH =attribute,AL=bottom char
		call	write_bottom_tga
		pop	ax
		
write_video_tga_1:
		or	ah,ah			;Check top char
		jz	write_video_tga_x	;Exit

		mov	al,ah			;AL = character
		mov	dh,ch			;DH=CH=attribute
		call	write_vowel_tga		;DL=display attribute

write_video_tga_x:
		pop	di
		pop	es
		pop	ds
		ret

write_video_tga	endp


subttl		write_thai_tga
page
;==============================================================================
;
;	WRITE THAI CHARACTER 
;
;	This procedure write ASCII character and its attribute on screen
;	On entry :-
;		DI = Offset to VC RAM
;
;	output	: none
;
;==============================================================================
write_thai_tga	proc	near
		mov	bx,cs
		mov	ds,bx
		assume	ds:code

		mov	es,vc2_seg		;Get vc 2 character
		mov	dx,es:[di]
		mov	es,vc1_seg		;Get vc 1 character
		mov	ax,es:[di]
		jmp	write_video_tga		;Write it normal

write_thai_tga	endp	


;==============================================================================
;
;	WRITE BLANK
;	Input : AH = attribute
;
;==============================================================================
write_blank_tga	proc	near
		assume	ds:code
		call	convert_attr_tga
		mov	al,SPACE
		mov	es:[di+TOP_BLOCK_TGA_1],ax
		mov	es:[di+MIDDLE_BLOCK_TGA_1],ax
		mov	es:[di+MIDDLE_BLOCK_TGA_2],ax

		xchg	ah,cs:save_attr
		mov	es:[di+BOTTOM_BLOCK_TGA],ax
		xchg	ah,cs:save_attr		;recall attribute

		ret
write_blank_tga	endp


;==============================================================================
;
;	WRITE VOWEL
;	Input
;		AL = character
;		AH = attribute middle
;		CH = attribute block 0
;		DH = attribute block 1
;		DL = display attribute
;
;==============================================================================
write_vowel_tga	proc	near
		assume	ds:code
		cmp	ch,dh			;Are they alike?
		je	write_vowel_tga_1	;Yes.

		;
		;	Try using attribute that differ from middle
		;
		cmp	ch,ah			;Is block 0 like middel ?
		jne	write_vowel_tga_1	;OK.
		mov	ch,dh

write_vowel_tga_1:
		mov	ah,ch
		call	convert_attr_tga
		mov	cx,ax
		mov	es:[di+TOP_BLOCK_TGA_1],cx	;Write to screen
		ret

write_vowel_tga	endp

;==============================================================================
;
;	WRITE MIDDLE
;	Input 
;		AH = attribute middle
;		AL = character middle
;		DL = display attribute
;		ES:DI = write address
;	Output
;		AH = attribute middle
;
;==============================================================================
write_middle_tga	proc	near

		assume	ds:code
		;
		;	Normal write char
		;
		call	convert_attr_tga
		mov	es:[di+TOP_BLOCK_TGA_1],ax
		mov	es:[di+MIDDLE_BLOCK_TGA_1],ax
		mov	es:[di+MIDDLE_BLOCK_TGA_2],ax

		xchg	ah,cs:save_attr
		mov	es:[di+BOTTOM_BLOCK_TGA],ax
		xchg	ah,cs:save_attr		;recall attribute

		ret

write_middle_tga	endp


;==============================================================================
;
;	WRITE BOTTOM
;
;==============================================================================
write_bottom_tga	proc	near
		call	convert_attr_tga
		xchg	ah,cs:save_attr
		mov	es:[di+BOTTOM_BLOCK_TGA],ax	;Write to screen
		xchg	ah,cs:save_attr		;recall attribute
		ret
write_bottom_tga	endp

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
thai_down_char_tga	label	byte
		;	ÿ    Ÿ	  ⁄   
		db	0d8h,0d9h,0dah
thai_down_char_tga_end	= $-thai_down_char_tga

thai_up_char_tga	label	byte
		;	—    ‘	  ’    ◊    ÷	 Á    Ì	   
		db	0d1h,0d4h,0d5h,0d6h,0d7h,0e7h,0edh
thai_up_char_tga_end	= $-thai_up_char_tga

thai_top_char_tga	label	byte
		;	Ë    È	  Í    Î    Ï	 
		db	0e8h,0e9h,0eah,0ebh,0ech
thai_top_char_tga_end	= $-thai_top_char_tga

thai_com_char_tga_1	label	byte
		;
		db	0d1h,0d1h,0d1h,0d1h		; — base of Ä Å Ç	É
		db	0d5h,0d5h,0d5h,0d5h		; ’ base of Ñ Ö Ü á
		db	0d6h,0d6h,0d6h,0d6h		; ÷ base of à â ä ã
		db	0d7h,0d7h,0d7h,0d7h		; ◊ base of å ç é è
		db	0d4h,0d4h,0d4h,0d4h,0d4h	; ‘ base of ê ë í ì î

thai_com_char_tga_2	label	byte
		;
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh,0ech	; Ë È Í Î Ï

read_screen_tga	proc	near

		push	es
		push	si
		push	di
		push	dx
		push	cx

		cld 
		mov	es,cs:video_seg
		call	get_position_offset	;CONVERT DX TO OFFSET IN DI
		xor	dx,dx			;Clear vc 2 char

		;
		;	SCAN TOP LINE - Combine char
		;
		mov	ax,es:[di+TOP_BLOCK_TGA_1]	;top char
		cmp	al,080h			;start of combine
		jb	read_screen_tga_1  	;not combine
		cmp	al,094h			;end of combine
		ja	read_screen_tga_1  	;not combine
		xor	bx,bx
		sub	al,080h
		mov	bl,al
		mov	dl,cs:thai_com_char_tga_1[bx]
		mov	dh,cs:thai_com_char_tga_2[bx]
		jmp	read_screen_tga_mid
		
read_screen_tga_1:
		;	SCAN TOP LINE - Top char
		;
		push	es
		push	di
		mov	bx,cs
		mov	es,bx
		mov	di,offset thai_top_char_tga
		mov	cx,thai_top_char_tga_end
		or	cx,cx
		repnz	scasb
		pop	di
		pop	es
		jnz	read_screen_tga_2
		mov	dh,al
		jmp	read_screen_tga_bot

read_screen_tga_2:
		;	SCAN TOP LINE - Up char
		;
		push	es
		push	di
		mov	bx,cs
		mov	es,bx
		mov	di,offset thai_up_char_tga
		mov	cx,thai_up_char_tga_end
		or	cx,cx
		repnz	scasb
		pop	di
		pop	es
		jnz	read_screen_tga_bot
		mov	dl,al
		jmp	read_screen_tga_mid

read_screen_tga_bot:
		;	SCAN BOTTOM LINE - bottom char
		;
		mov	ax,es:[di+BOTTOM_BLOCK_TGA]	;bottom char
		cmp	al,0d8h			;start of bottom
		jb	read_screen_tga_mid 	;not bottom 
		cmp	al,0dah			;end of bottom
		ja	read_screen_tga_mid 	;not bottom
		mov	dl,al
		jmp	read_screen_tga_mid

read_screen_tga_mid:;
		;	SCAN MIDDLE LINE - middle char
		;
		mov	ax,es:[di+MIDDLE_BLOCK_TGA_1];middle char

read_screen_tga_mid_1:
		xor	bx,bx
		mov	bl,al
		mov	al,cs:print_screen_table_tga[bx]
		cmp	al,0h
		jne	read_screen_tga_mid_x		
		mov	al,bl			;Recall al
		jmp	read_screen_tga_mid_3
read_screen_tga_mid_3:
		xor	dx,dx			;clear 

read_screen_tga_mid_x:
read_screen_tga_x:
		;	EXIT
		;
		mov	bx,dx
		pop	cx
		pop	dx
		pop	di
		pop	si
		pop	es
		ret

read_screen_tga	endp

;
code		ends
;
end


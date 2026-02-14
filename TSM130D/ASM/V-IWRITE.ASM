page	60,132
Title	V-IWRITE.ASM --- Video Write IRC thai driver for IRC
;============================================================================
;
;
;	Program : V-IWRITE.ASM
;	Purpose : This module support Write Thai 25 lines driver for IRC
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: ThaiSoft Co., Ltd.
;	Start date	: December 23, 1991
;	Last update	: 
;
;============================================================================

include	tsm.inc			;common equates include file.
ifdef debug
include v-iwrite.pub
endif

public	video_write_table_irc

extrn	enchance_disp_table_irc	:WORD
extrn	print_screen_table_irc	:BYTE
extrn	thai_disp_seq_table	:BYTE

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
extrn	hide_cursor_t25		:NEAR
extrn	set_cursor_posn		:NEAR
extrn	set_cursor_type		:NEAR


code		segment	para public 'code'
		assume	cs:code,ds:code

video_write_table_irc	label	word
		dw	convert_attr_irc
		dw	update_attr_irc	
		dw	recall_cursor_rf_irc
		dw	recall_cursor_t25_irc
		dw	write_cursor_rf_irc
		dw	write_cursor_t25_irc
		dw	write_thai_irc	
		dw	write_blank_irc	
		dw	write_vowel_irc	
		dw	write_middle_irc		
		dw	write_bottom_irc
		dw	read_screen_irc	

TOP_BLOCK_IRC		=	0*PAGE_SIZE
MIDDLE_BLOCK_IRC	=	1*PAGE_SIZE
BOTTOM_BLOCK_IRC 	=	0*PAGE_SIZE

subttl		convert_attr_irc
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
convert_attr_irc	proc	near
			test	cs:mode_option_1,CONVERT_ATB
			jz	convert_attr_irc_1
			cmp	ah,09h	;Is underline
			jnz	convert_attr_irc_1
			mov	ah,0f0h	;change to reverse			
			mov	cs:save_attr,ah	;use for middle block 2 only
			ret

convert_attr_irc_1:	;
			;	change underline attribute to normal
			;
			mov	cs:save_attr,ah	;use for middle block 2 only
			and	ah,07h
			cmp	ah,1		;underline attr?
			mov	ah,cs:save_attr	;recall attr
			je	convert_attr_irc_2	;yes
			ret

convert_attr_irc_2:
			or	ah,00000110b	;change 01h to 07h
			ret			
			
convert_attr_irc	endp

subttl		update_attr_irc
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
update_attr_irc	proc	near
		push	ds
		push	es

		mov	ds,cs:vc1_seg
		mov	es,cs:video_seg
		mov	si,di

update_attr_irc_1:
		mov	ah,[si+1]
		call	convert_attr_irc

		mov	di,si
		call	get_video_offset

		inc	di			;point to attribute
		mov	es:[di+TOP_BLOCK_IRC],ah
		mov	es:[di+MIDDLE_BLOCK_IRC],ah

		add	si,2
		loop	update_attr_irc_1

		pop	es
		pop	ds
		ret
update_attr_irc	endp


subttl		map_cursor_irc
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
map_cursor_irc	proc	near
		mov	bx,TOP_BLOCK_IRC
		ret
map_cursor_irc	endp	

;==============================================================================
;
;	WRITE CURSOR REFRESH
;
;==============================================================================
write_cursor_rf_irc	proc	near

		push	ds
		push	es
		push	di
		push	dx
		push	cx
		push	bx
		
		;
		;	Because DI is write-address which normally more 
		;	than 1000h in TGA PLUS
		;
		sub	di,CRT1_START_IRC

		mov	ax,cs
		mov	ds,ax
		assume	ds:code
		mov	es,video_seg
	
		call	map_cursor_irc

write_cursor_irc_rf_1:
		mov	old_cursor_offset,di
		mov	old_cursor_block,bx

		test	cursor_flag,CURSOR_INPAGE
		jz	write_cursor_rf_irc_x
		
		test	cursor_flag,CURSOR_VISIBLE
		jz	write_cursor_rf_irc_x
		
;		add	di,bx

		shr	di,1			;DIVIDE BY 2
		mov	cx,di
		mov	cursor_last_set,cx	;save
		call	set_cursor_posn

		mov	cx,current_cursor_type
		call	set_cursor_type

write_cursor_rf_irc_x:
		pop	bx
		pop	cx
		pop	dx
		pop	di
		pop	es
		pop	ds
		ret

write_cursor_rf_irc	endp


subttl		recall_cursor_rf_irc
page
;==============================================================================
;
;	RECALL CURSOR THAI 
;
;	This procedure clear emulated cursor
;
;==============================================================================
recall_cursor_rf_irc	proc	near
			ret
recall_cursor_rf_irc	endp


subttl		write_cursor_t25
page
;==============================================================================
;
;	WRITE CURSOR THAI 25 Mode
;
;	This procedure write emulated cursor in Thai 25 mode
;
;==============================================================================
write_cursor_t25_irc	proc	near
			ret
write_cursor_t25_irc	endp


subttl		recall_cursor_t25
page
;==============================================================================
;
;	RECALL CURSOR THAI 
;
;	This procedure clear emulated cursor
;
;==============================================================================
recall_cursor_t25_irc	proc	near
			ret
recall_cursor_t25_irc	endp



subttl		write_video_irc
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
write_video_irc	proc	near

		assume	ds:code
		push	ds
		push	es
		push	di

		mov	es,video_seg
		push	dx			;Save vc2 char
		call	get_video_offset	;Convert offset in DI
						;and return in DI
		
		push	ax			;keep attribute
		call	write_middle_irc	;Write vc 1 char
		pop	ax
		mov	ch,ah			;Keep char middle attr.

		pop	ax			;Recall vc2 char
		or	ax,ax
		jz	write_video_irc_x	;Exit if no char

		call	combine_t25		;Make combine
		or	al,al			;Check bottom char
		jz	write_video_irc_1	;Write top char

		push	ax
		mov	ah,ch			;AH =attribute,AL=bottom char
		call	write_bottom_irc
		pop	ax
		
write_video_irc_1:
		or	ah,ah			;Check top char
		jz	write_video_irc_x	;Exit

		mov	al,ah			;AL = character
		mov	dh,ch			;DH=CH=attribute
		call	write_vowel_irc		;DL=display attribute

write_video_irc_x:
		pop	di
		pop	es
		pop	ds
		ret

write_video_irc	endp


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


subttl		write_thai_irc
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
write_thai_irc	proc	near
		mov	ax,cs
		mov	ds,ax
		assume	ds:code
		mov	es,vc1_seg		;Get vc 1 character

		cmp	byte ptr es:[di],0d3h	;Is it a UM character?
		je	write_um_irc		;Yes,Go write UM

		cmp	bl,0d3h			;Is previous char a UM char?
		je	write_um_irc		;Yes,Go write UM

		cmp	byte ptr es:[di+2],0d3h	;Has it a UM after?
		je	write_um_irc_3		;Yes,Go write UM 

write_nor_irc:	;
		;	Write as normal char and exit
		;
		mov	es,vc2_seg		;Get vc 2 character
		mov	dx,es:[di]
		mov	es,vc1_seg		;Get vc 1 character
		mov	ax,es:[di]
		jmp	write_video_irc		;Write it normal

write_um_irc:	;
		;	Handle 3 consequtive UM char
		;	----------------------------
		;	Handle Previous UM
		;
		call	hide_cursor_t25
		cmp	byte ptr es:[di-2],0d3h	;Has it a UM before ?
		je	write_um_irc_3		;Yes,Skip rewriteing

		push	di
		sub	di,2
		call	write_sub_um_irc	;Rewrite it normal
		pop	di
		cmp	byte ptr es:[di],0d3h	;Has it a UM char ?
		jne	write_um_irc_1
		ret
write_um_irc_1:
		jmp	write_sub_um_irc	;Rewrite it normal

write_um_irc_3:
		call	write_sub_um_irc	;Rewrite it normal
		cmp	byte ptr es:[di],0d3h	;Has it a UM char ?
		je	write_um_irc_4
		ret
write_um_irc_4:
		add	di,2
		cmp	byte ptr es:[di],0d3h	;Has it a UM char ?
		je	write_um_irc_5
		ret
write_um_irc_5:
	      	jmp	write_nor_irc	

;	Write Sub UM char:- write current at [DI] and [DI+2]
;	Assume [DI] is not UM char
;	   but [DI+2] may be UM char
;
write_sub_um_irc	proc	near
		cmp	byte ptr es:[di+2],0d3h	;Has it a UM after ?
		je	write_sub_um_irc_1	;Yes,write with UM
		jmp	write_nor_irc

write_sub_um_irc_1:
		;	Has UM after
		;
		mov	es,vc2_seg		;Get current vc 2 char
		mov	dx,es:[di]
		mov	es,vc1_seg		;Get current vc 1 char
		mov	ax,es:[di]
		call	check_um       		
		jnc	write_sub_um_irc_2  	;Can combine UM
;*
;* Supoat correct bug for TSM 1.3 1 July 1991
;*		jmp	write_video_irc		;Can't combine UM
;* 
		call	write_video_irc		;Write it normal
		push	di
		add	di,2			;Write next column with UA
		mov	es,vc2_seg		;Get next UM vc 2 char
		mov	dx,es:[di]
		mov	es,vc1_seg		;Get next UM vc 1 char
		mov	ax,es:[di]
		mov	al,0d3h			;write with UM
		call	write_video_irc
		pop	di
		ret

write_sub_um_irc_2:
		;
		;	Write previous with UM
		;
		mov	dl,0d3h			;Make combine UM
		call	write_video_irc		;Write it normal

		push	di
		add	di,2			;Write next column with UA
		mov	es,vc2_seg		;Get next UM vc 2 char
		mov	dx,es:[di]
		mov	es,vc1_seg		;Get next UM vc 1 char
		mov	ax,es:[di]
		mov	al,0d2h			;write with UA
		call	write_video_irc
		pop	di
		ret
write_sub_um_irc	endp


write_thai_irc	endp	


;==============================================================================
;
;	WRITE BLANK
;	Input : AH = attribute
;
;==============================================================================
write_blank_irc	proc	near
		assume	ds:code
		call	convert_attr_irc
		mov	al,SPACE
		mov	es:[di+TOP_BLOCK_IRC],ax
		mov	es:[di+MIDDLE_BLOCK_IRC],ax
		ret
write_blank_irc	endp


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
write_vowel_irc	proc	near
		assume	ds:code
		cmp	ch,dh			;Are they alike?
		je	write_vowel_irc_1	;Yes.

		;
		;	Try using attribute that differ from middle
		;
		cmp	ch,ah			;Is block 0 like middel ?
		jne	write_vowel_irc_1	;OK.
		mov	ch,dh

write_vowel_irc_1:
		mov	ah,ch
		call	convert_attr_irc
	
		;
		;	Check UM
		;	
		cmp	al,7Bh			;is TSM UM char ?
		jb	write_vowel_irc_3
		ja	write_vowel_irc_2
		mov	al,0DEh			;set to IRC UM char
		jmp	write_vowel_irc_spc

write_vowel_irc_2:
		cmp	al,7Fh			;is TSM UM and (+) char ?
		ja	write_vowel_irc_3
		sub	al,07Ch			;TSM UM char
		add	al,0E6h			;set to IRC UM char
		jmp	write_vowel_irc_spc
write_vowel_irc_3:
		cmp	al,0E8h			;MI 1
		jb	write_vowel_irc_5
		cmp	al,0ECh			;MI Karun
		ja	write_vowel_irc_5
		mov	bh,es:[di+TOP_BLOCK_IRC]
		mov	bl,080h			;IRC UU base
		cmp	bh,0D7h 		;IRC UU
		je	write_vowel_irc_4
		mov	bl,085h			;IRC UOU base
		cmp	bh,0D8h 		;IRC UOU
		je	write_vowel_irc_4
		jmp	write_vowel_irc_5
write_vowel_irc_4:
		sub	al,0E8h			;MI 1
		add	al,bl
		jmp	write_vowel_irc_x
		
write_vowel_irc_5:
write_vowel_irc_norm:
		xor	bh,bh	
		mov	bl,al			;get top character
		shl	bx,1			;word
		mov	al,byte ptr enchance_disp_table_irc[bx+1]

write_vowel_irc_spc:
write_vowel_irc_x:
		mov	es:[di+TOP_BLOCK_IRC],ax	;Write to screen
		ret

write_vowel_irc	endp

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
write_middle_irc	proc	near

		assume	ds:code
		;
		;	Normal write char
		;
		call	convert_attr_irc
		xor	bh,bh	
		mov	bl,al			;get top character
		shl	bx,1			;word
		mov	al,byte ptr enchance_disp_table_irc[bx]
		mov	es:[di+TOP_BLOCK_IRC],ax
		mov	al,byte ptr enchance_disp_table_irc[bx+1]
		mov	es:[di+MIDDLE_BLOCK_IRC],ax
		ret

write_middle_irc	endp


;==============================================================================
;
;	WRITE BOTTOM
;
;==============================================================================
write_bottom_irc	proc	near
		call	convert_attr_irc
		xor	bh,bh	
		mov	bl,al			;get top character
		shl	bx,1			;word
		mov	al,byte ptr enchance_disp_table_irc[bx+1]
		mov	es:[di+BOTTOM_BLOCK_IRC],ax	;Write to screen
		ret
write_bottom_irc	endp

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

thai_up_char_irc_1	label	byte
		;
		;	IRC char
		;	—    ‘	  ’    ◊    ÷	 Á    Ì	   
		db	0ddh,0d9h,0dah,0dbh,0dch,0dfh,0deh
thai_up_char_irc_end	= $-thai_up_char_irc_1
thai_up_char_irc_2	label	byte
		;
		;	TSM char
		;	—    ‘	  ’    ◊    ÷	 Á    Ì	   
		db	0d1h,0d4h,0d5h,0d6h,0d7h,0e7h,0edh

thai_top_char_irc	label	byte
		;
		;	IRC char
		;	Ë    È	  Í    Î    Ï	 
		db	0e0h,0e1h,0e2h,0e3h,0e4h
thai_top_char_irc_end	= $-thai_top_char_irc

thai_com_char_irc_1	label	byte
		;
		;	TSM char
		;
		db	000h,000h,000h,000h		; Ì base of 1 2 3 4 
		db	0d1h,0d1h,0d1h,0d1h		; — base of Ä Å Ç É
		db	0d4h,0d4h,0d4h,0d4h,0d4h	; ‘ base of ê ë í ì î
		db	0d5h,0d5h,0d5h,0d5h		; ’ base of Ñ Ö Ü á
		db	0d6h,0d6h,0d6h,0d6h		; ÷ base of à â ä ã
		db	0d7h,0d7h,0d7h,0d7h		; ◊ base of å ç é è

thai_com_char_irc_2	label	byte
		;
		;	TSM char
		;
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh,0ech	; Ë È Í Î Ï
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î

thai_botup_char_irc_1	label	byte
		;
		;	TSM char
		;
		db	0d8h,0d8h,0d8h,0d8h,0d8h	; ÿ base of 1 2 3 4 5
		db	0d9h,0d9h,0d9h,0d9h		; Ÿ base of 1 2 3 4

thai_botup_char_irc_2	label	byte
		;
		;	TSM char
		;
		db	0e8h,0e9h,0eah,0ebh,0ech	; Ë È Í Î Ï
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î

read_screen_irc	proc	near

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
		;	SCAN TOP LINE - Combine up char
		;
		mov	ax,es:[di+TOP_BLOCK_IRC];top char
		cmp	al,0E6h			;start of combine
		jb	read_screen_irc_1  	;not combine
		cmp	al,0FEh			;end of combine
		ja	read_screen_irc_1  	;not combine
		xor	bx,bx
		sub	al,0E6h
		mov	bl,al
		mov	dl,cs:thai_com_char_irc_1[bx]
		mov	dh,cs:thai_com_char_irc_2[bx]
		jmp	read_screen_irc_mid
		
read_screen_irc_1:
		;	SCAN TOP LINE - Top char
		;
		push	es
		push	di
		mov	bx,cs
		mov	es,bx
		mov	di,offset thai_top_char_irc
		mov	cx,thai_top_char_irc_end
		or	cx,cx
		repnz	scasb
		pop	di
		pop	es
		jnz	read_screen_irc_2
		sub	al,0E0h			;IRC top char
		add	al,0E8h			;TSM top char
		mov	dh,al
		jmp	read_screen_irc_bot

read_screen_irc_2:
		;	SCAN TOP LINE - Up char
		;
		push	es
		push	di
		mov	bx,cs
		mov	es,bx
		mov	di,offset thai_up_char_irc_1
		mov	cx,thai_up_char_irc_end
		or	cx,cx
		repnz	scasb
		mov	bx,di			;save found address
		pop	di
		pop	es
		jnz	read_screen_irc_bot
		sub	bx,offset thai_up_char_irc_1+1
		mov	al,cs:thai_up_char_irc_2[bx]
		cmp	al,0edh			;upper dot
		jne	read_screen_irc_3
		cmp	byte ptr es:[di+MIDDLE_BLOCK_IRC]+2,0ceh;IRC UA
		je	read_screen_irc_mid	;else skip upper dot
		
read_screen_irc_3:
		mov	dl,al
		jmp	read_screen_irc_mid

read_screen_irc_bot:
		;	SCAN BOTTOM LINE - bottom char
		;
		mov	ax,es:[di+BOTTOM_BLOCK_IRC]	;bottom char
		cmp	al,0d7h			;start of bottom
		jb	read_screen_irc_botup 	;not bottom 
		cmp	al,0d8h			;end of bottom
		ja	read_screen_irc_botup 	;not bottom
		sub	al,0d7h			;IRC bottom char
		add	al,0d8h			;TSM bottom char
		mov	dl,al
		jmp	read_screen_irc_mid

read_screen_irc_botup:
		;	SCAN BOTTOM LINE - bottom & up char
		;
		cmp	al,080h			;start of bottom & up
		jb	read_screen_irc_mid  	;not combine
		cmp	al,088h			;end of bottom & up
		ja	read_screen_irc_mid  	;not combine
		xor	bx,bx
		sub	al,080h
		mov	bl,al
		mov	dl,cs:thai_botup_char_irc_1[bx]
		mov	dh,cs:thai_botup_char_irc_2[bx]
		jmp	read_screen_irc_mid

read_screen_irc_mid:;
		;	SCAN MIDDLE LINE - middle char
		;
		mov	ax,es:[di+MIDDLE_BLOCK_IRC];middle char

read_screen_irc_mid_1:
		xor	bx,bx
		mov	bl,al
		mov	al,cs:print_screen_table_irc[bx]
		cmp	al,PSC_CASE_1		;Case “	(0D2h)
		jne	read_screen_irc_mid_2		
		jmp	read_screen_irc_mid_case_1		

read_screen_irc_mid_2:
		cmp	al,PSC_CASE_2		;Case ﬁ	(0DEh)
		jne	read_screen_irc_mid_3		
		jmp	read_screen_irc_mid_case_2		

read_screen_irc_mid_3:
		jmp	read_screen_irc_x
		
read_screen_irc_mid_case_1:
		;
		;	CASE “ ” (no Â )
		;
read_screen_irc_mid_case_1_2:
		cmp	byte ptr es:[di+TOP_BLOCK_IRC]-2,0deh	;IRC UM
		jne	read_screen_irc_mid_case_1_3
		mov	al,0d3h
		jmp	read_screen_irc_x
		
read_screen_irc_mid_case_1_3:
		cmp	byte ptr es:[di+TOP_BLOCK_IRC],0e6h
		jb	read_screen_irc_mid_case_1_4
		cmp	byte ptr es:[di+TOP_BLOCK_IRC],0e9h
		ja	read_screen_irc_mid_case_1_4
		mov	al,0d3h
		jmp	read_screen_irc_x
		
read_screen_irc_mid_case_1_4:
		mov	al,0d2h
		jmp	read_screen_irc_x

read_screen_irc_mid_case_2:
		;
		;	CASE ﬁ ‚ „ ‰	
		;
		mov	al,es:[di+TOP_BLOCK_IRC]
		cmp	al,012h
		jne	read_screen_irc_mid_case_2_1
		mov	al,0e2h
		jmp	read_screen_irc_x

read_screen_irc_mid_case_2_1:
		cmp	al,013h
		jne	read_screen_irc_mid_case_2_2
		mov	al,0e3h
		jmp	read_screen_irc_x

read_screen_irc_mid_case_2_2:
		cmp	al,014h
		jne	read_screen_irc_mid_case_2_3
		mov	al,0e4h
		jmp	read_screen_irc_x

read_screen_irc_mid_case_2_3:
		mov	al,0deh
		jmp	read_screen_irc_x

read_screen_irc_x:
		;	EXIT
		;
		mov	bx,dx
		pop	cx
		pop	dx
		pop	di
		pop	si
		pop	es
		ret

read_screen_irc	endp


;
code		ends
;
end


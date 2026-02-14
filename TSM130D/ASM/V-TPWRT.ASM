page	60,132
Title	V-TPWRT.ASM --- Video Write TGA+ thai driver for TGA+
;============================================================================
;
;
;	Program : V-TPWRT.ASM
;	Purpose : This module support Write Thai 25 lines driver for TGA+
;
;	Written by	: Supoat Satirapiputkun
;	Updated by	: Taweesak Kijkanjanarat
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: Nov 16, 1987
;	Last update	: Nov  1, 1989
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

public	video_write_table_tgap

extrn	set_cursor_type		:NEAR
extrn  	current_cursor_type	:WORD
extrn	vc1_seg			:WORD
extrn	vc2_seg			:WORD

extrn	enchance_disp_table_tgap	:WORD
extrn	mono_attr_table_tgap	:BYTE
extrn	print_screen_table_tgap	:BYTE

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
;extrn	font_95			:BYTE
extrn	conv_attr_flag		:BYTE

extrn	get_video_offset	:NEAR
extrn	get_position_offset	:NEAR
extrn	combine_t25		:NEAR
extrn	hide_cursor_t25		:NEAR
extrn	set_cursor_posn		:NEAR

code		segment	para public 'code'
		assume	cs:code,ds:code

video_write_table_tgap	label	word
		dw	convert_attr_tgap
		dw	update_attr_tgap	
		dw	recall_cursor_rf_tgap
		dw	recall_cursor_t25_tgap
		dw	write_cursor_rf_tgap
		dw	write_cursor_t25_tgap
		dw	write_thai_tgap	
		dw	write_blank_tgap	
		dw	write_vowel_tgap	
		dw	write_middle_tgap		
		dw	write_bottom_tgap
		dw	read_screen_tgap	


TOP_BLOCK_TGAP		=	0*PAGE_SIZE
MIDDLE_BLOCK_TGAP	=	1*PAGE_SIZE
BOTTOM_BLOCK_TGAP 	=	2*PAGE_SIZE

subttl		convert_attr_tgap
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
;	if AH is hidden attribute then return AL = BLANK character
;
;==============================================================================
save_attr		db	0	;save input convert attribute
convert_attr_tgap	proc	near
			test	ah,77h	;check hidden attribute bit
			jnz	convert_attr_tgap_1	;no
			mov	al,SPACE
			mov	ah,07h	;normal attribute
			
convert_attr_tgap_1:	;
			test	cs:mode_option_1,CONVERT_ATB
			jz	convert_attr_tgap_2
			cmp	ah,09h	;Is underline
			jnz	convert_attr_tgap_2
			mov	ah,0f0h	;change to reverse			

convert_attr_tgap_2:	;
			;	Monochrome attribute to RAM Font attribute
			;
			push	bx
			xor	bx,bx
			mov	bl,ah
			mov	ah,cs:mono_attr_table_tgap[bx]
			pop	bx

			or	ah,RMF_4
			mov	cs:save_attr,ah	;use for middle block only
			
			; Cut out overstrike and underline
			and	ah,NOT (OVRS_ATB+UNDL_ATB)
			ret			
			
convert_attr_tgap	endp

subttl		update_attr_tgap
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
update_attr_tgap	proc	near
		push	ds
		push	es

		push	ax		; **** Attribute and Font bug

		mov	ds,cs:vc1_seg
		mov	es,cs:video_seg
		mov	si,di

update_attr_tgap_1:
		mov	ah,[si+1]
		call	convert_attr_tgap

		mov	di,si
		call	get_video_offset

		inc	di			;point to attribute

		and	ah,11110000b	; **** Mask out the font.
		mov	al,es:[di+TOP_BLOCK_TGAP] ; Get original attr.
		and	al,00001111b	; **** Mask out the attribute.
		or	ah,al		; **** Change only the attrbute.
		mov	es:[di+TOP_BLOCK_TGAP],ah

		and	ah,11110000b	; **** Mask out the font.
		mov	al,es:[di+BOTTOM_BLOCK_TGAP] ; Get original attr.
		and	al,00001111b	; **** Mask out the attribute.
		or	ah,al		; **** Change only the attrbute.
		mov	es:[di+BOTTOM_BLOCK_TGAP],ah

		mov	ah,cs:save_attr
		and	ah,11110000b	; **** Mask out the font.
		mov	al,es:[di+MIDDLE_BLOCK_TGAP] ; Get original attr.
		and	al,00001111b	; **** Mask out the attribute.
		or	ah,al		; **** Change only the attrbute.
		mov	es:[di+MIDDLE_BLOCK_TGAP],ah

		add	si,2
		loop	update_attr_tgap_1

		pop	ax
		pop	es
		pop	ds
		ret
update_attr_tgap	endp

subttl		map_cursor_tgap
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
map_cursor_tgap	proc	near
		mov	bx,TOP_BLOCK_TGAP
		ret
map_cursor_tgap	endp

;==============================================================================
;
;	WRITE CURSOR REFRESH
;
;==============================================================================
write_cursor_rf_tgap	proc	near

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
		sub	di,CRT1_START_TGAP

		mov	ax,cs
		mov	ds,ax
		assume	ds:code
		mov	es,video_seg
	
		call	map_cursor_tgap

write_cursor_tgap_rf_1:
		mov	old_cursor_offset,di
		mov	old_cursor_block,bx

		test	cursor_flag,CURSOR_INPAGE
		jz	write_cursor_rf_tgap_x
		
		test	cursor_flag,CURSOR_VISIBLE
		jz	write_cursor_rf_tgap_x
		
;		add	di,bx
		shr	di,1			;DIVIDE BY 2
		mov	cx,di
		mov	cursor_last_set,cx	;save
		call	set_cursor_posn

		mov	cx,current_cursor_type
		call	set_cursor_type

write_cursor_rf_tgap_x:
		pop	bx
		pop	cx
		pop	dx
		pop	di
		pop	es
		pop	ds
		ret

write_cursor_rf_tgap	endp


subttl		recall_cursor_rf_tgap
page
;==============================================================================
;
;	RECALL CURSOR THAI 
;
;	This procedure clear emulated cursor
;
;==============================================================================
recall_cursor_rf_tgap	proc	near
			ret
recall_cursor_rf_tgap	endp


subttl		write_cursor_t25
page
;==============================================================================
;
;	WRITE CURSOR THAI 25 Mode
;
;	This procedure write emulated cursor in Thai 25 mode
;
;==============================================================================
write_cursor_t25_tgap	proc	near
			ret
write_cursor_t25_tgap	endp


subttl		recall_cursor_t25
page
;==============================================================================
;
;	RECALL CURSOR THAI 
;
;	This procedure clear emulated cursor
;
;==============================================================================
recall_cursor_t25_tgap	proc	near
			ret
recall_cursor_t25_tgap	endp

subttl		write_video_tgap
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
write_video_tgap	proc	near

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
		call	write_middle_tgap    	;Write vc 1 char
		pop	ax
		mov	ch,ah			;Keep char middle attr.

		pop	ax			;Recall vc2 char
		or	ax,ax
		jz	write_video_tgap_x   	;Exit if no char

		call	combine_t25		;Make combine
		or	al,al			;Check bottom char
		jz	write_video_tgap_1   	;Write top char

		push	ax
		mov	ah,ch			;AH =attribute,AL=bottom char
		call	write_bottom_tgap
		pop	ax
		
write_video_tgap_1:
		or	ah,ah			;Check top char
		jz	write_video_tgap_x   	;Exit

		mov	al,ah			;AL = character
		mov	dh,ch			;DH=CH=attribute
		call	write_vowel_tgap		;DL=display attribute

write_video_tgap_x:
		pop	di
		pop	es
		pop	ds
		ret

write_video_tgap	endp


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


subttl		write_thai_tgap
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
write_thai_tgap	proc	near
		mov	ax,cs
		mov	ds,ax
		assume	ds:code
		mov	es,vc1_seg		;Get vc 1 character

		cmp	byte ptr es:[di],0d3h	;Is it a UM character?
		je	write_um_tgap		;Yes,Go write UM

		cmp	bl,0d3h			;Is previous char a UM char?
		je	write_um_tgap		;Yes,Go write UM

		cmp	byte ptr es:[di+2],0d3h	;Has it a UM after?
		je	write_um_tgap_3		;Yes,Go write UM 

write_nor_tgap:	;
		;	Write as normal char and exit
		;
		mov	es,vc2_seg		;Get vc 2 character
		mov	dx,es:[di]
		mov	es,vc1_seg		;Get vc 1 character
		mov	ax,es:[di]
		jmp	write_video_tgap		;Write it normal

write_um_tgap:	;
		;	Handle 3 consequtive UM char
		;	----------------------------
		;	Handle Previous UM
		;
		call	hide_cursor_t25
		cmp	byte ptr es:[di-2],0d3h	;Has it a UM before ?
		je	write_um_tgap_3		;Yes,Skip rewriteing

		push	di
		sub	di,2
		call	write_sub_um_tgap	;Rewrite it normal
		pop	di
		cmp	byte ptr es:[di],0d3h	;Has it a UM char ?
		jne	write_um_tgap_1
		ret
write_um_tgap_1:
		jmp	write_sub_um_tgap	;Rewrite it normal

write_um_tgap_3:
		call	write_sub_um_tgap	;Rewrite it normal
		cmp	byte ptr es:[di],0d3h	;Has it a UM char ?
		je	write_um_tgap_4
		ret
write_um_tgap_4:
		add	di,2
		cmp	byte ptr es:[di],0d3h	;Has it a UM char ?
		je	write_um_tgap_5
		ret
write_um_tgap_5:
	      	jmp	write_nor_tgap	

;	Write Sub UM char:- write current at [DI] and [DI+2]
;	Assume [DI] is not UM char
;	   but [DI+2] may be UM char
;
write_sub_um_tgap	proc	near
		cmp	byte ptr es:[di+2],0d3h	;Has it a UM after ?
		je	write_sub_um_tgap_1	;Yes,write with UM
		jmp	write_nor_tgap

write_sub_um_tgap_1:
		;	Has UM after
		;
		mov	es,vc2_seg		;Get current vc 2 char
		mov	dx,es:[di]
		mov	es,vc1_seg		;Get current vc 1 char
		mov	ax,es:[di]
		call	check_um       		
		jnc	write_sub_um_tgap_2  	;Can combine UM
		jmp	write_video_tgap		;Can't combine UM

write_sub_um_tgap_2:
		;
		;	Write previous with UM
		;
		mov	dl,0d3h			;Make combine UM
		call	write_video_tgap		;Write it normal

		push	di
		add	di,2			;Write next column with UA
		mov	es,vc2_seg		;Get next UM vc 2 char
		mov	dx,es:[di]
		mov	es,vc1_seg		;Get next UM vc 1 char
		mov	ax,es:[di]
		mov	al,0d2h			;write with UA
		call	write_video_tgap
		pop	di
		ret
write_sub_um_tgap	endp


write_thai_tgap	endp



;==============================================================================
;
;	WRITE BLANK
;
;==============================================================================
write_blank_tgap	proc	near
		assume	ds:code
		call	convert_attr_tgap
		mov	al,SPACE
		mov	es:[di+TOP_BLOCK_TGAP],ax
		mov	es:[di+BOTTOM_BLOCK_TGAP],ax

		xchg	ah,cs:save_attr
		mov	es:[di+MIDDLE_BLOCK_TGAP],ax
		xchg	ah,cs:save_attr
		ret
write_blank_tgap	endp

;==============================================================================
;
;	WRITE VOWEL
;	Input
;		AL = character
;		AH = attribute middle (ignore on TGAP)
;		CH = attribute block 0
;		DH = attribute block 1(ignore on TGAP)
;		DL = display attribute
;
;==============================================================================
write_vowel_tgap	proc	near
		assume	ds:code
		cmp	ch,dh			;Are they alike?
		je	write_vowel_tgap_1	;Yes.

		;
		;	Try using attribute that differ from middle
		;
		cmp	ch,ah			;Is block 0 like middel ?
		jne	write_vowel_tgap_1	;OK.
		mov	ch,dh

write_vowel_tgap_1:
		mov	ah,ch
		call	convert_attr_tgap
		mov	cx,ax
		mov	es:[di+TOP_BLOCK_TGAP],cx	;Write to screen
		ret

write_vowel_tgap	endp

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
write_middle_tgap	proc	near

		assume	ds:code
		call	convert_attr_tgap
		test	dl,ATTR_7		;Test enchance write
		jz	write_middle_tgap_1	;Go to write normal

		;
		;	Enchance write
		;
		xor	bh,bh
		mov	bl,al
		mov	si,bx
		shl	si,1			;word
		mov	si,enchance_disp_table_tgap[si]
		mov	ch,ah			;Get char attribute
		and	ch,0f0h			;Cut font number
		lodsw
		or	ah,ch			;Make attribute
		mov	es:[di+TOP_BLOCK_TGAP],ax	;write to video screen
		lodsw
		xchg	ch,cs:save_attr
		and	ch,0f0h			;Cut font number
		or	ah,ch			
		mov	es:[di+MIDDLE_BLOCK_TGAP],ax
		xchg	ch,cs:save_attr
		lodsw
		or	ah,ch			
		mov	es:[di+BOTTOM_BLOCK_TGAP],ax
		ret

write_middle_tgap_1:
		;	Normal write char
		;
		xchg	ah,cs:save_attr
		mov	es:[di+MIDDLE_BLOCK_TGAP],ax
		xchg	ah,cs:save_attr

		mov	al,SPACE
		mov	es:[di+TOP_BLOCK_TGAP],ax
		mov	es:[di+BOTTOM_BLOCK_TGAP],ax
		ret

write_middle_tgap	endp

;==============================================================================
;
;	WRITE BOTTOM
;
;==============================================================================
write_bottom_tgap	proc	near
		call	convert_attr_tgap
		mov	es:[di+BOTTOM_BLOCK_TGAP],ax	;Write to screen
		ret
write_bottom_tgap	endp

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
	NOT_CHG_MIDD		equ	00h
	YO_YING			equ	0adh		;≠
	DOR_CHA_DA		equ	0aeh		;Æ
	TO_PA_TAK		equ	0afh		;Ø
	TO_SAN_TAN	 	equ	0b0h		;∞
	PO_PLA			equ	0bbh		;ª
	FO_FA			equ	0bdh		;Ω
	FO_FUN			equ	0bfh		;ø
	RO_RU			equ	0c4h		;ƒ
	LO_LU			equ	0c6h		;∆

	FNT			equ	4		;font = 4
	LO_TH_GR		equ	95h		;lower bound thai
							;graphic character
	UP_TH_GR		equ	9fh		;upper bound thai
	  						;graphic character
	HOR_LNE			equ	0c4h
	CRSS_LNE		equ	0c5h
	UP_LFT_CORN		equ	0dah
	UP_RHT_CORN		equ	0bfh
	LO_LFT_CORN		equ	0c0h
	LO_RHT_CORN		equ	0d9h
	LFT_3_BR_LNE		equ	0c3h
	UP_3_BR_LNE		equ	0c2h
	RHT_3_BR_LNE		equ	0b4h
	DWN_3_BR_LNE		equ	0c1h
	LEFT_ARROW		equ	01bh
	RIGHT_ARROW		equ	01ah
	UP_ARROW		equ	018h
	DOWN_ARROW		equ	019h
	ARROW_GROUP		equ	0fch

	NA_RU_KA_HIT		equ	0edh
	SARA_R			equ	0d2h
	HEAD_SARA_O		equ	0dbh
	HEAD_SARA_I_MAI_MALAI   equ	0ddh
	TAIL_YO_YING		equ	090h
	TAIL_TO_SAN_TAN		equ	093h
	UM_AEK			equ	095h
	UM_JATTAWA		equ	098h
	SARA_UM			equ	0d3h

thai_down_char_tgap	label	byte
		;	ÿ    Ÿ	  ⁄   
		db	0d8h,0d9h,0dah
thai_down_char_tgap_end	= $-thai_down_char_tgap

thai_up_char_tgap	label	byte
		;	—    ‘	  ’    ◊    ÷	 Á    Ì	   
		db	0d1h,0d4h,0d5h,0d6h,0d7h,0e7h,0edh
thai_up_char_tgap_end	= $-thai_up_char_tgap

thai_top_char_tgap	label	byte
		;	Ë    È	  Í    Î    Ï	 
		db	0e8h,0e9h,0eah,0ebh,0ech
thai_top_char_tgap_end	= $-thai_top_char_tgap

thai_com_char_tgap_1	label	byte
		;
		db	0d1h,0d1h,0d1h,0d1h		; — base of Ä Å Ç	É
		db	0d5h,0d5h,0d5h,0d5h		; ’ base of Ñ Ö Ü á
		db	0d6h,0d6h,0d6h,0d6h		; ÷ base of à â ä ã
		db	0d7h,0d7h,0d7h,0d7h		; ◊ base of å ç é è
		db	0d4h,0d4h,0d4h,0d4h,0d4h	; ‘ base of ê ë í ì î
		db	00h,00h,00h,00h			; used by um_combine

thai_com_char_tgap_2	label	byte
		;
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î
		db	0e8h,0e9h,0eah,0ebh,0ech	; Ë È Í Î Ï
		db	0e8h,0e9h,0eah,0ebh		; Ë È Í Î

thai_o_i_char_tgap	label	byte
		;	€     ‹	   ›
		db	0e2h,0e3h,0e4h

thai_tail_con_char_tgap	label	byte
		;	ê     ë	   í	ì
		db	0adh,0aeh,0afh,0b0h

thai_grap_char_tgap	label	byte
		;
		db	20h,20h,20h,95h
		db	9eh,20h,20h,20h
		db	20h,20h,20h,20h
		db	20h,20h,20h,99h

		db	9ah,9fh,9dh,9ch
		db	96h,97h,20h,20h
		db	20h,20h,20h,20h
		db	20h,20h,20h,20h

		db	20h,20h,20h,20h
		db	20h,20h,20h,20h
		db	20h,9bh,98h,20h
		db	20h,20h,20h,20h

read_screen_tgap	proc	near
		push	es
		push	si
		push	di
		push	dx
		push	cx

		cld 
		mov	es,cs:video_seg
		call	get_position_offset	;CONVERT DX TO OFFSET IN DI

;check font
		mov	ax,es:[di+MIDDLE_BLOCK_TGAP]
		and	ah,0fh
		cmp	ah,0
		jne	not_font_0

;font 0
		mov	ax,es:[di+MIDDLE_BLOCK_TGAP]
		cmp	al,0b0h			
		jb	not_grap
		cmp	al,0dfh			
		ja	not_grap
		xor	bx,bx
		sub	al,0b0h
		mov	bl,al
		mov	al,cs:thai_grap_char_tgap[bx]
		mov	dx,0
		jmp	read_screen_tgap_x	

   not_grap:	mov	al,20h
   		mov	dx,0
		jmp	read_screen_tgap_x


   not_font_0:	xor	dx,dx			;Clear vc 2 char
		;
		;	SCAN TOP LINE - Combine char
		;
		mov	ax,es:[di+TOP_BLOCK_TGAP];top char
		cmp	al,080h			;start of combine
		jb	read_screen_tgap_top  	;not combine
		cmp	al,098h			;end of combine
		ja	read_screen_tgap_top  	;not combine
		xor	bx,bx
		sub	al,080h
		mov	bl,al
		mov	dl,cs:thai_com_char_tgap_1[bx]
		mov	dh,cs:thai_com_char_tgap_2[bx]
		jmp	read_screen_tgap_bot
		
read_screen_tgap_top:
		;	SCAN TOP LINE - Top char
		;
		push	es
		push	di
		mov	bx,cs
		mov	es,bx
		mov	di,offset thai_top_char_tgap
		mov	cx,thai_top_char_tgap_end
		or	cx,cx
		repnz	scasb
		pop	di
		pop	es
		jnz	read_screen_tgap_up
		mov	dh,al
		jmp	read_screen_tgap_bot

read_screen_tgap_up:
		;	SCAN TOP LINE - Up char
		;
		push	es
		push	di
		mov	bx,cs
		mov	es,bx
		mov	di,offset thai_up_char_tgap
		mov	cx,thai_up_char_tgap_end
		or	cx,cx
		repnz	scasb
		pop	di
		pop	es
		jnz	read_screen_tgap_o_i

;check Ì or ”
		cmp	al,NA_RU_KA_HIT
		jne	read_screen_tgap_up_1
		push	dx
		mov	dx,es:[di+2+MIDDLE_BLOCK_TGAP]
		cmp	dl,SARA_R
		jne	not_sr_um

;NA_RU_KA_HIT is a component of SARA_UM
		mov	al,00h	       

;NA_RU_KA_HIT is not a component of SARA_UM
    not_sr_um:  pop	dx		

read_screen_tgap_up_1:
		;
		mov	dl,al
		jmp	read_screen_tgap_bot

read_screen_tgap_o_i:
		;	SCAN SARA_O,SARA_I_MAI_MALAI,SARA_I_MAI_MUAN
		;
		cmp	al,HEAD_SARA_O
		jb	read_screen_tgap_bot
		cmp	al,HEAD_SARA_I_MAI_MALAI
		ja	read_screen_tgap_bot
		xor	bx,bx
		sub	al,HEAD_SARA_O
		mov	bl,al
		mov	al,cs:thai_o_i_char_tgap[bx]
		mov	dx,0
		jmp	read_screen_tgap_x

read_screen_tgap_bot:
		;	SCAN BOTTOM LINE - bottom char
		;
		mov	ax,es:[di+BOTTOM_BLOCK_TGAP]	;bottom char
		cmp	al,0d8h			;start of bottom
		jb	read_screen_tgap_tail_con
		cmp	al,0dah			;end of bottom
		ja	read_screen_tgap_tail_con
		mov	dl,al
		jmp	read_screen_tgap_mid

read_screen_tgap_tail_con:
		;
		;	SCAN TAIL CON LINE
		;
		cmp	al,TAIL_YO_YING
		jb	read_screen_tgap_mid
		cmp	al,TAIL_TO_SAN_TAN
		ja	read_screen_tgap_mid
		xor	bx,bx
		sub	al,TAIL_YO_YING
		mov	bl,al
		mov	al,cs:thai_tail_con_char_tgap[bx]
		jmp	read_screen_tgap_x

read_screen_tgap_mid:
		;	SCAN MIDDLE LINE - middle char
		;
		mov	ax,es:[di+MIDDLE_BLOCK_TGAP];middle char

;check “ or ”
		cmp	al,SARA_R
		jne	read_screen_tgap_mid_1
		push	dx
		mov	dx,es:[di-2+TOP_BLOCK_TGAP]
		cmp	dl,UM_AEK
		jb	sr_r
		cmp	dl,UM_JATTAWA
		ja	xx
		jmp	um_char
	  xx:   cmp	dl,NA_RU_KA_HIT
	        jne	sr_r
     um_char:	mov	al,SARA_UM
        sr_r:	pop	dx

read_screen_tgap_mid_1:
		xor	bx,bx
		mov	bl,al
		mov	al,cs:print_screen_table_tgap[bx]
		cmp	al,0h
		jne	read_screen_tgap_x		
		mov	al,bl			;Recall al
		xor	dx,dx			;clear 

read_screen_tgap_x:
		;	EXIT
		;
		mov	bx,dx
		pop	cx
		pop	dx
		pop	di
		pop	si
		pop	es
		ret

read_screen_tgap	endp

comment ~
; debuging routine
hextable	label	byte
		db	"0123456789ABCEDF"
hexword		proc	near
		push	ax
		push	bx

		mov	bx,offset hextable
		push	ax
		mov	al,ah			;high byte : high nibble
		shr	al,1
		shr	al,1
		shr	al,1
		shr	al,1
		and	al,0fh
		xlat	cs:[bx]
		mov	ch,al
		mov	al,ah			;high byte : low nibble
		and	al,0fh
		xlat	cs:[bx]
		mov	cl,al
		pop	ax

		mov	ah,al			;low byte : high nibble
		shr	al,1
		shr	al,1
		shr	al,1
		shr	al,1
		and	al,0fh
		xlat	cs:[bx]
		mov	dh,al
		mov	al,ah			;low byte : low nibble
		and	al,0fh
		xlat	cs:[bx]
		mov	dl,al

		pop	bx
		pop	ax
		ret

hexword		endp

;
; Input	AX = word hex value
;	DI = offset to write on B800 segment
;
xdump		proc	near
		push	es
		push	si
		push	cx
		push	dx

		mov	si,CGA_SEG
		mov	es,si
		call	hexword
		mov	ah,07h
		mov	al,ch
		mov	es:[di],ax
		mov	al,cl
		mov	es:[di+2],ax
		mov	al,dh
		mov	es:[di+4],ax
		mov	al,dl
		mov	es:[di+6],ax
		
		pop	dx
		pop	cx
		pop	si
		pop	es
		ret
xdump		endp
	~
code		ends
		end   


  







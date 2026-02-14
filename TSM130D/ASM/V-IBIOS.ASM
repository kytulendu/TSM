page	60,132
Title	V-IBIOS.ASM --- Video IRC BIOS
;============================================================================
;
;
;	Program : V-IBIOS.ASM
;	Purpose : This module contains some modules of IRC BIOS
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: ThaiSoft Co., Ltd.
;	Start date	: December 23, 1991
;	Last update	: 
;
;============================================================================

include tsm.inc
ifdef debug
include v-ibios.pub
endif

public	video_parms_irc
public	video_entry_table_irc

extrn	video_parms_ptr			:DWORD
extrn	alpha_font_tbl_ptr		:DWORD
extrn	alpha_font_size			:BYTE
extrn	alpha_font_ptr			:DWORD
extrn	alpha_font_tbl			:DWORD
extrn	save_alt_tbl_ptr		:DWORD

extrn	font_load_table 		:BYTE
extrn	active_font8x14 		:DWORD
extrn	active_font8x8			:DWORD
extrn	active_font8x8_ext		:DWORD
extrn	active_font9x14 		:DWORD
extrn	active_font8x16 		:DWORD
extrn	active_font9x16 		:DWORD
extrn	active_font25_1 		:DWORD
extrn	active_font25_2 		:DWORD
extrn	active_video_parms_ptr		:DWORD

extrn	ccrt_mode			:BYTE
extrn	video_handle			:BYTE
extrn	video_mode			:BYTE
extrn	font_mode			:BYTE
extrn	video_lock			:BYTE
extrn	mode_option_1			:BYTE
extrn	mode_option_2			:BYTE
extrn	vc1_seg 			:WORD
extrn	vc2_seg 			:WORD
extrn	vc3_seg 			:WORD
extrn	vc3_buffer_seg			:WORD
extrn	video_seg			:WORD
extrn	refresh_flag			:BYTE
extrn	activate_flag			:BYTE
extrn	init_thai_flag			:BYTE
extrn	conv_attr_flag			:BYTE
extrn	font_block			:BYTE
extrn	current_crt_parm		:WORD

extrn	clear_screen_thai		:NEAR
extrn	move_dword			:NEAR
extrn	out_cx@ah			:NEAR
extrn	position			:NEAR

extrn	dds_bios			:NEAR
extrn	dds_abs0			:NEAR
extrn	video_io			:NEAR
extrn	init_refresh			:NEAR
extrn	set_cursor_type_rf		:NEAR
extrn	set_cursor_posn_rf		:NEAR
extrn	get_vc_offset			:NEAR

code		segment public para 'code'
		assume	cs:code,ds:code

video_entry_table_irc	label	word
		dw	set_mode_irc		
		dw	char_load_irc		
		dw	alt_select_irc		
		dw	turnoff_cursor_irc	
		dw	turnoff_screen_irc	
		dw	turnon_screen_irc	
		dw	get_real_cursor_posn_irc	
		dw	set_real_cursor_posn_irc	
		dw	set_cursor_posn_irc	
		dw	set_cursor_type_irc	
		dw	set_crt_start_irc	
		dw	select_video_parms_irc
		dw	select_font_irc
		dw	change_font_irc
		dw	change_video_irc
		dw	change_page_irc
		dw	check_text_mode_irc	
		dw	init_norm_screen_irc	
		dw	init_thai_screen_irc	
		dw	correct_crt_start_irc
		dw	change_screen_irc

page
;============================================================================
;
;	Define IRC CRT Controller Register Structure
;
irc_crt_ctrl_def	struc
			db	10 dup (?)
irc_cur_start		db	?	;Cursor Start
irc_cur_end		db	?	;Cursor End
irc_crt_start_high	db	?	;Start of Screen High
irc_crt_start_low	db	?	;Start of Screen Low
irc_cur_pos_high	db	?	;Cursor Position High
irc_cur_pos_low 	db	?	;Cussor Position Low
irc_crt_ctrl_def	ends
IRC_CRT_CTRL_TOTAL	=	TYPE irc_crt_ctrl_def

;============================================================================
;
;	Define IRC Video Parameter Structure
;
irc_crtp_def		struc
irc_crtp_col		db	?	; Column
irc_crtp_row		db	?	; Row
irc_crtp_len		dw	?	; Page length
					; IRC Sequencer Controller
irc_crtp_crt_set	db	?	;6845 MODE PORT ENABLE	(CRT MODE SET)
irc_crtp_config_1	db	?	;CONFIG. REG 1 INIT VALUE
irc_crtp_config_2	db	?	;CONFIG. REG 2 INIT VALUE 
irc_crtp_mode_cfg	db	?	;6845 CONFIG PORT DISABLE VALUE
irc_crtp_crt_ctrl	db	IRC_CRT_CTRL_TOTAL dup (?)
irc_crtp_econfig_1	db	?	;CONFIG. REG 1 Exit VALUE
irc_crtp_econfig_2	db	?	;CONFIG. REG 2 Exit VALUE 
irc_crtp_vdo_seg	dw	?	;Video segment
irc_crtp_vdo_len	dw	?	;Video display length (Byte)
irc_crtp_clear_value	dw	?	;Video clear screen value
irc_crtp_def		ends


;============================================================================
;
;	Define IRC Video Parameter Date Area
;	This table contains valid crt parameter mode,value -1 mean invalid set
;
video_parms_irc	label	byte
crt_parm	label	word
		dw	-1			;MODE 0
		dw	-1			;MODE 1
		dw	-1			;MODE 2
		dw	-1			;MODE 3
		dw	-1			;MODE 4
		dw	-1			;MODE 5
		dw	-1			;MODE 6
		dw	mono_parm		;MODE 7
		dw	thai_text_mono_parm_irc	;MODE 8
		dw	thai9_parm		;MODE 9
		dw	hgc0_parm		;MODE A
		dw	hgc1_parm		;MODE B

;
;	This table contains configuration for setting MONOCHROME mode
;
mono_parm	label	byte
		db	MAX_COL 	;COLUMN LENGTH
		db	MAX_ROW-1 	;ROW
		dw	1000h		;CRT LENGTH
		db	29h		;6845 MODE PORT ENABLE	(CRT MODE SET)
		db	00h		;CONFIG. REG 1 INIT VALUE
		db	00h		;CONFIG. REG 2 INIT VALUE (font thai)
		db	01h		;6845 CONFIG PORT DISABLE VALUE
		db	61h,50h,52h,0fh,19h,06h,19h,19h,02h,0dh
		db	0bh,0ch		;Cursor type
		db	00h,00h		;CRT start
		db	00h,00h		;Cursor position		
		db	00h		;CONFIG. REG 1 Exit VALUE
		db	03h		;CONFIG. REG 2 Exit VALUE (0=IBM,2,KU8,3=TIS8)
		dw	MDA_SEG		;VIDEO SEGMENT
		dw	1000h		;CLEAR SCREEN LENGTH (WORD)
		dw	0720h		;CLEAR SCREEN VALUE

;
;	This table contains configuration for setting THAI MODE 8
;
thai_text_mono_parm_irc	label	byte
		db	MAX_COL 	;COLUMN LENGTH
		db	MAX_ROW-1 	;ROW
		dw	1000h		;CRT LENGTH
		db	29h		;6845 MODE PORT ENABLE	(CRT MODE SET)
		db	00h		;CONFIG. REG 1 INIT VALUE
		db	00h		;CONFIG. REG 2 INIT VALUE
		db	01h		;6845 CONFIG PORT DISABLE VALUE
		db	61h,50h,52h,0fh,19h,06h,19h,19h,03h,1bh
		db	18h,1ah		;Cursor type
		db	00h,00h		;CRT start
		db	00h,00h		;Cursor position		
		db	00h		;CONFIG. REG 1 Exit VALUE
		db	01h		;CONFIG. REG 2 Exit VALUE (1=one font,41h=multi font)
		dw	MDA_SEG		;VIDEO SEGMENT
		dw	4000h		;CLEAR SCREEN LENGTH (WORD)
		dw	0720h		;CLEAR SCREEN VALUE

;
;	This table contains configuration for setting THAI MODE 9
;
thai9_parm	label	byte
		db	MAX_COL 	;COLUMN LENGTH
		db	MAX_ROW-1 	;ROW
		dw	1000h		;CRT LENGTH
		db	0ah		;6845 MODE PORT ENABLE	(CRT MODE SET)
		db	00h		;CONFIG. REG 1 INIT VALUE
		db	00h		;CONFIG. REG 2 INIT VALUE
		db	03h		;6845 CONFIG PORT DISABLE VALUE
		db	35h,2dh,2eh,07h,5bh,02h,58h,58h,03h,06h
		db	11h,13h		;Cursor type
		db	00h,00h		;CRT start
		db	00h,00h		;Cursor position		
		db	00h		;CONFIG. REG 1 Exit VALUE
		db	03h		;CONFIG. REG 2 Exit VALUE (0=IBM,2,KU8,3=TIS8)
		dw	MDA_SEG		;VIDEO SEGMENT
		dw	08000h		;CLEAR SCREEN LENGTH (WORD)
		dw	0000h		;CLEAR SCREEN VALUE

;
;	This table contains configuration for setting HGC PAGE 0
;
hgc0_parm	label	byte
		db	MAX_COL 	;COLUMN LENGTH
		db	MAX_ROW-1 	;ROW
		dw	1000h		;CRT LENGTH
		db	0eh		;6845 MODE PORT ENABLE	(CRT MODE SET)
		db	00h		;CONFIG. REG 1 INIT VALUE
		db	00h		;CONFIG. REG 2 INIT VALUE
		db	03h		;6845 CONFIG PORT DISABLE VALUE
		db	35h,2dh,2eh,07h,5bh,02h,57h,57h,02h,03h
		db	00h,00h		;Cursor type
		db	00h,00h		;CRT start
		db	00h,00h		;Cursor position		
		db	00h		;CONFIG. REG 1 Exit VALUE
		db	03h		;CONFIG. REG 2 Exit VALUE (0=IBM,2,KU8,3=TIS8)
		dw	MDA_SEG		;VIDEO SEGMENT
		dw	8000h		;CLEAR SCREEN LENGTH (WORD)
		dw	0000h		;CLEAR SCREEN VALUE

;
;	This table contains configuration for setting HGC PAGE 1
;
hgc1_parm	label	byte
		db	MAX_COL 	;COLUMN LENGTH
		db	MAX_ROW-1 	;ROW
		dw	1000h		;CRT LENGTH
		db	8eh		;6845 MODE PORT ENABLE	(CRT MODE SET)
		db	00h		;CONFIG. REG 1 INIT VALUE
		db	00h		;CONFIG. REG 2 INIT VALUE
		db	03h		;6845 CONFIG PORT DISABLE VALUE
		db	35h,2dh,2eh,07h,5bh,02h,57h,57h,02h,03h
		db	00h,00h		;Cursor type
		db	00h,00h		;CRT start
		db	00h,00h		;Cursor position		
		db	00h		;CONFIG. REG 1 Exit VALUE
		db	03h		;CONFIG. REG 2 Exit VALUE (0=IBM,2,KU8,3=TIS8)
		dw	0b800h		;VIDEO SEGMENT
		dw	4000h		;CLEAR SCREEN LENGTH (WORD)
		dw	0000h		;CLEAR SCREEN VALUE

;============================================================================
;
;	INIT_IRC :- Initialize IRC register
;	Input  : ES:BX = irc video parameter
;
init_irc	proc	near
		mov	dx,CONFIG_IRC_1 	;SET CONFIG REG.1
		mov	al,es:[bx].irc_crtp_config_1
		out	dx,al
		jmp	short $+2

		mov	dx,CONFIG_IRC_2 	;SET CONFIG REG.2
		mov	al,es:[bx].irc_crtp_config_2
		out	dx,al
		jmp	short $+2

		mov	dx,MDA_CONFIG 	 	;SET CONFIG SWITCH FOR HGC
		mov	al,es:[bx].irc_crtp_mode_cfg
		out	dx,al
		jmp	short $+2

		push	bx 
		add	bx,irc_crtp_crt_ctrl
		mov	cx,IRC_CRT_CTRL_TOTAL
		mov	dx,MDA_INDEX
		xor	ah,ah

init_irc_1:
		mov	al,ah			;SELECT REGISTER
		out	dx,al
		inc	dx
		mov	al,es:[bx]
		inc	bx
		out	dx,al			;SET IT
		jmp	short $+2
		inc	ah
		dec	dx
		loop	init_irc_1
		pop	bx

		mov	dx,CONFIG_IRC_1 	;SET CONFIG REG.1
		mov	al,es:[bx].irc_crtp_econfig_1
		out	dx,al
		jmp	short $+2

		mov	dx,CONFIG_IRC_2 	;SET CONFIG REG.2
		mov	al,es:[bx].irc_crtp_econfig_2
		out	dx,al
		jmp	short $+2

		ret

init_irc	endp

;============================================================================
;
;	INIT_NORM_IRC :- Initialize IRC register to normal text mode
;
init_norm_irc	proc	near

		push	bp
		push	ds
		push	es
		push	bx

		call	dds_bios
		assume	ds:bios_data

		mov	ax,cs
		mov	es,ax

		mov	bx,offset mono_parm
		call	init_irc

		pop	bx
		pop	es
		pop	ds
		pop	bp
		ret
init_norm_irc	endp


;============================================================================
;
;	INIT_THAI_IRC :- Initialize IRC register to Thai text mode
;
init_thai_irc	proc	near

		push	bp
		push	ds
		push	es
		push	bx

		call	dds_bios
		assume	ds:bios_data
		
		mov	ax,cs
		mov	es,ax
		mov	bx,offset thai_text_mono_parm_irc
		call	init_irc

		pop	bx			;Return crt parms
		pop	es
		pop	ds
		pop	bp
		ret
init_thai_irc	endp


;============================================================================
;
;	INIT_THAI_TEXT_IRC :- Initialize IRC register to Thai text mode
;
init_thai_text_irc	proc	near
		assume	ds:bios_data
		call	init_thai_irc	;set mode & font
;		
; * correct bug when program read cursor size and save it
; so we use emulate cursor size
;		
		mov	ax,0B0Ch	;standard monochrome cursor size	
		mov	cursor_mode,ax

		call	init_refresh

		test	info,NOT_CLEAR_CRT
		jnz	init_thai_text_irc_x

		;
		;	Clear video screen
		;
		call	clear_screen_thai

init_thai_text_irc_x:
		ret

init_thai_text_irc	endp


;============================================================================
;
;	SET_MODE
;	Input  : AL = CRT mode
;
set_mode_irc	proc	near
		push	bp			;Save BP reference
		push	ds

		call	dds_bios
		assume	ds:bios_data
		push	ax
		and	al,7Fh			;Cut high bit
		cmp	al,HGC_MODE_B
		pop	ax
		jbe	set_mode_irc_1		;Next
		jmp	set_mode_irc_x		;Exit

set_mode_irc_1:	;
		;	Check Clear bit
		;
		push	ax
		and	al,NOT_CLEAR_CRT	;Keep clear screen bit
		and	info,7Fh
		or	info,al
		pop	ax
		and	al,7Fh

		;
		;	Select parameter to crt mode set
		;
		cmp	al,HGC_MODE_B		;CHECK FOR VALID MODE
		ja	set_mode_irc_2 		;VALID ONLY BELOW HGC MODE B
		cmp	al,MONOCHROME		;AND ABOVE MONOCHROME
		jae	set_mode_irc_3 		;CRT VALID

set_mode_irc_2:	;
		;	SET TO DEFAULT MODE
		;
		mov	al,MONOCHROME		;SET TO DEFAULT MODE

set_mode_irc_3:	;
		;	FIND PARAMETER OF CRT MODE
		;
		xor	ah,ah			;CLEAR AH
		mov	si,ax			;USE INDEX SI
		shl	si,1			;MAKE WORD OFFSET
		mov	bx,word ptr cs:crt_parm[si] ;GET OFFSET PARAMETER
		mov	cs:current_crt_parm,bx
		;
		;	Check for valid mode set
		;
		cmp	bx,-1			;VALUE -1 MEAN INVALID
		jne	set_mode_irc_4 		;SKIP IF VALID
		jmp	set_mode_irc_x 		;EXIT

set_mode_irc_4:	;
		;	SET CRT START OFFSET
		;
		mov	crt_mode,al
		xor	ax,ax			;START AT TOP
		mov	crt_start,ax 		;SET CRT START OFFSET
		mov	active_page,al		;SET ACTIVE PAGE
		mov	cursor_mode,0b0ch	;SET CURSOR MODE
		mov	crt_palette,30h
		mov	addr_6845,MDA_INDEX	;SET ADDRESS BASE OF 6845

		mov	di,offset cursor_posn	;CLEAR ALL CURSOR POSITION
		mov	cx,8			;ALL 8 PAGE
		push	ds
		pop	es
		rep	stosw

		mov	ax,cs
		mov	es,ax
		assume	es:code
		mov	al,es:[bx].irc_crtp_col
		xor	ah,ah
		mov	crt_cols,ax		;SET CRT COLUMN

		mov	al,es:[bx].irc_crtp_row
		mov	rows,al			;SET CRT ROW

		mov	ax,es:[bx].irc_crtp_len
		mov	crt_len,ax		;SET CRT LENGTH

		mov	al,es:[bx].irc_crtp_crt_set
		mov	crt_mode_set,al		;SAVE 6845 ENABLE VALUE

		call	turnoff_screen_irc

		cmp	crt_mode,MONOCHROME
		jne	set_mode_irc_5

		cmp	cs:init_thai_flag,THAI_VIDEO
		jne	set_mode_irc_5

		mov	bx,offset thai_text_mono_parm_irc
		call	init_thai_text_irc
		jmp	set_mode_irc_6

set_mode_irc_5:	;
		call	init_irc
		call	init_refresh		;also init

		cmp	cs:video_handle,HANDLE_1
		ja	set_mode_irc_5a

		;
		;	Don't select font in THAI9 or THAI TEXT MODE
		;	because CONFIG_REG_2 do different task
		;
		cmp	crt_mode,MONOCHROME
		jne	set_mode_irc_5a

		mov	dh,cs:font_mode
		call	select_font_irc

set_mode_irc_5a:
		test	info,NOT_CLEAR_CRT
		jnz	set_mode_irc_6

		;	CLEAR CRT DISPLAY
		;
		mov	cx,es:[bx].irc_crtp_vdo_len
		mov	ax,es:[bx].irc_crtp_clear_value
		mov	bx,es:[bx].irc_crtp_vdo_seg
		mov	es,bx
		shr	cx,1
		xor	di,di	;start clear
		rep	stosw

set_mode_irc_6:	;
		call	turnon_screen_irc

set_mode_irc_x:
		mov	cs:init_thai_flag,NORMAL_VIDEO

		;
		;	Check Emulate ircxface mode 8
		;
		test	cs:mode_option_2,EMTGA_MODE
		jz	set_mode_irc_x1
		cmp	cs:video_handle,HANDLE_3
		jne	set_mode_irc_x1
		mov	crt_mode,THAI_MODE_8

set_mode_irc_x1:
		pop	ds
		pop	bp
		ret

set_mode_irc	endp

char_load_irc		proc	near
			ret
char_load_irc		endp

alt_select_irc		proc	near
			ret
alt_select_irc		endp

;============================================================================
;
;	Turn off cursor :- Turn off real cursor
;
;
turnoff_cursor_irc	proc	near

		push	ax
		push	dx
		push	ds

		call	dds_bios
		assume	ds:bios_data

		mov	dx,addr_6845
		mov	al,irc_cur_start
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		mov	al,20h			;Set hide cursor bit
		out	dx,al

		pop	ds
		pop	dx
		pop	ax
		ret

turnoff_cursor_irc	endp


;============================================================================
;
;	Turn off screen :- Turn off screen display
;
turnoff_screen_irc	proc	near

		push	ax
		push	dx
		push	ds

		call	dds_bios
		assume	ds:bios_data

		mov	al,0
		mov	dx,MDA_MODE
		out	dx,al
		jmp	short $+2

		mov	dx,MDA_STATUS

turnoff_screen_irc_1:
		;
		;	Wait until screen is blank
		;
		in	al,dx
		and	al,80h
		jnz	turnoff_screen_irc_1

		pop	ds
		pop	dx
		pop	ax
		ret

turnoff_screen_irc	endp


;============================================================================
;
;	Turn on screen :- Turn on screen display
;
turnon_screen_irc	proc	near

		push	ax
		push	dx
		push	ds

		call	dds_bios
		assume	ds:bios_data

		mov	dx,MDA_STATUS

turnon_screen_irc_1:
		;
		;	Wait until screen is active
		;
		in	al,dx
		and	al,80h
		jnz	turnon_screen_irc_1

		mov	al,crt_mode_set
		or	al,8h

		mov	dx,MDA_MODE
		out	dx,al

		pop	ds
		pop	dx
		pop	ax
		ret

turnon_screen_irc	endp


;============================================================================
;
;	Get real cursor position
;
;	input  : none
;	output : DX = cursor position
;		 AX = real offset
get_real_cursor_posn_irc	proc	near

		push	ds
		call	dds_bios
		assume	ds:bios_data

		mov	dx,addr_6845
		mov	al,irc_cur_pos_high
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		in	al,dx
		jmp	short $+2		;DELAY
		mov	ah,al

		dec	dx
		mov	al,irc_cur_pos_low
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		in	al,dx

		push	ax
		mov	dl,MAX_COL
		div	dl
		mov	dh,al			;ROW
		mov	dl,ah			;COLUMN
		pop	ax

;		shl	ax,1	;* note this point is differ from vga,ega,mcga

		pop	ds
		ret

;		push	ds
;		call	dds_bios
;		assume	ds:bios_data
;
;		mov	dx,cursor_posn
;		push	di
;		call	get_vc_offset
;		mov	ax,di
;		pop	di
;
;		pop	ds
;		ret
;
get_real_cursor_posn_irc	endp


;============================================================================
;
;	SET CURSOR POSITION :- Set cursor position in AX on screen
;
set_real_cursor_posn_irc	proc	near

		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data
		call	position
		mov	cx,ax
		add	cx,crt_start
		sar	cx,1
		mov	ah,irc_cur_pos_high
		call	out_cx@ah
		pop	ds
		pop	bp
		ret

set_real_cursor_posn_irc	endp


;==============================================================================
;
;	SET CURSOR POSITION
;
;	This procedure out value(word) to cursor position register
;	On entry  :-
;		CH = cursor high byte set value
;		CL = cursor low byte set value
;
;==============================================================================
set_cursor_posn_irc	proc	near

		push	ax
		mov	ah,irc_cur_pos_high
		call	out_cx@ah
		pop	ax
		ret

set_cursor_posn_irc	endp


;==============================================================================
;
;	SET CURSOR TYPE
;
;	This procedure out value(word) to cursor type register
;	On entry  :-
;		CH = cursor high byte set value
;		CL = cursor low byte set value
;
;==============================================================================
set_cursor_type_irc	proc	near

		push	ax
		mov	ah,irc_cur_start
		call	out_cx@ah
		pop	ax
		ret

set_cursor_type_irc	endp

;==============================================================================
;
;	SET CRT START
;
;	This procedure out value(word) to crt start register
;	On entry  :-
;		CH = cursor high byte set value
;		CL = cursor low byte set value
;
;==============================================================================
set_crt_start_irc	proc	near

		push	ax
		mov	ah,irc_crt_start_high
		call	out_cx@ah
		pop	ax
		ret

set_crt_start_irc	endp

select_video_parms_irc	proc	near
			ret
select_video_parms_irc	endp


;============================================================================
;
;	Select text display font
;
;	If DH = 1 then select Thai font else select English font
;
;============================================================================
select_font_irc	proc	near

		push	ds
		push	dx
		push	ax

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		cmp	dh,1			;select Thai font ?
		je	select_font_irc_1 	;yes

		;
		;	Select English font
		;
		mov	dx,CONFIG_IRC_1 	;SET CONFIG REG.1
		mov	al,00h			
		out	dx,al
		jmp	short $+2

		mov	dx,CONFIG_IRC_2 	;SET CONFIG REG.2
		mov	al,00h			;0=IBM
		out	dx,al
		jmp	select_font_irc_x

select_font_irc_1:
		;	Select Thai font
		;
		mov	dx,CONFIG_IRC_1 	;SET CONFIG REG.1
		mov	al,00h			
		out	dx,al
		jmp	short $+2

		mov	dx,CONFIG_IRC_2 	;SET CONFIG REG.2
		mov	al,03h			;0=TIS8
		out	dx,al
;		jmp	select_font_irc_x

select_font_irc_x:

		pop	ax
		pop	dx
		pop	ds
		ret

select_font_irc	endp


;============================================================================
;
;	Change text display font
;
;	If DH = 1 then load Thai font else load english font
;
;============================================================================
change_font_irc	proc	near

		push	bp
		push	ds

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		call	select_font_irc

		pop	ds
		pop	bp
		ret

change_font_irc	endp


;============================================================================
;
;	Change video mode
;
;	If DH = 1 then set Thai mode else set english mode
;
;============================================================================
change_video_irc	proc	near
		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data

		cmp	dh,THAI_VIDEO
		je	change_video_irc_1

		call	init_norm_screen_irc
		jmp	change_video_irc_x

change_video_irc_1:
		call	init_thai_screen_irc
change_video_irc_x:

		pop	ds
		pop	bp
		ret

change_video_irc	endp


;============================================================================
;
;	Change video page
;
;	If DH = 1 then set Thai mode else set english mode
;	AL = page number
;
;============================================================================
change_page_irc	proc	near
		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data
		
		push	ax		;save page
		cmp	dh,THAI_VIDEO
		je	change_page_irc_1

		;
		;	Set Normal mode
		;
		call	init_norm_screen_irc
		pop	ax
		mov	active_page,al			
		mov	cx,crt_len			

		cbw					
		mov	bx,ax			;save page				
		mul	cx				
		mov	crt_start,ax			
		mov	cx,ax				
		sar	cx,1				
		call	set_crt_start_irc

		shl	bx,1			;get cursor from page				
		mov	ax,cursor_posn[bx]		
		call	set_real_cursor_posn_irc
		jmp	change_page_irc_x

change_page_irc_1:
		call	init_thai_screen_irc
		pop	ax
		mov	active_page,al			
		mov	cx,crt_len			
		cbw					
		mov	bx,ax			;save page				
		mul	cx				
		mov	crt_start,ax			

		shl	bx,1			;get cursor from page				
		mov	ax,cursor_posn[bx]		
		call	set_real_cursor_posn_irc

change_page_irc_x:
		pop	ds
		pop	bp
		ret

change_page_irc	endp

;============================================================================
;
;	Check text mode :- Check video mode weather or not text mode
;
;	input  : none
;	output : Zero flag set if it is text mode 80*25
;
check_text_mode_irc	proc	near
		;
		;	Check only current CRT Parms.
		;
		push	ds
		call	dds_bios
		assume	ds:bios_data
		cmp	crt_mode,MONOCHROME
		jz	check_text_mode_irc_x

		cmp	cs:current_crt_parm,offset mono_parm
		jz	check_text_mode_irc_x

		cmp	cs:current_crt_parm,offset thai_text_mono_parm_irc

check_text_mode_irc_x:
		pop	ds
		ret

check_text_mode_irc	endp


;============================================================================
;
;	Init Normal Screen :- Set current video display to normal text mode
;	input  : none
;
init_norm_screen_irc	proc	near

		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data

		call	turnoff_screen_irc
		call	init_norm_irc

		mov	cx,crt_start
		sar	cx,1				
		call	set_crt_start_irc

		xor	bh,bh
		mov	bl,active_page
		shl	bx,1
		mov	ax,cursor_posn[bx]
		call	set_real_cursor_posn_irc	;set real position in page

		mov	cx,cursor_mode
		call	set_cursor_type_irc

		mov	dh,cs:font_mode
		call	select_font_irc
		call	turnon_screen_irc

		pop	ds
		pop	bp
		ret

init_norm_screen_irc	endp


;============================================================================
;
;	Init Thai Screen :- Set current video display to Thai text mode
;	input  : none
;
init_thai_screen_irc	proc	near

		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data

		call	turnoff_screen_irc
		call	init_thai_irc

		;	must be page 0
		mov	cx,cursor_mode
		call	set_cursor_type_rf

		mov	dx,cursor_posn
		call	set_cursor_posn_rf

		test	cs:refresh_flag,SWAP_SCREEN
		jnz	init_thai_screen_irc_x

		call	turnon_screen_irc

init_thai_screen_irc_x:
		pop	ds
		pop	bp
		ret

init_thai_screen_irc	endp


;============================================================================
;
;	Correct CRT start :- Set CRT start offset to thai 25 page
;	input  : none
;	All register saved
;
correct_crt_start_irc	proc	near
		push	ax
		push	dx
		push	ds

		call	dds_bios
		assume	ds:bios_data

		mov	dx,MDA_CONFIG
		mov	al,03h		;enable graphic page
		out	dx,al
		jmp	short $+2

		mov	al,crt_mode_set
		or	al,80h		;enable active page = page 1

		mov	dx,MDA_MODE
		out	dx,al

		pop	ds
		pop	dx
		pop	ax
		ret

correct_crt_start_irc	endp

;============================================================================
;
;	VERTICAL_RETRACE:- Wait for start of vertical retrace
;
vertical_retrace_irc	proc	near

		push	ax
		push	dx
		mov	dx,MDA_STATUS
		
in_v_retrace_irc:
		;	See if already in retrace
		;
		in	al,dx
		shl	al,1			;test high bit (0)
		jnc	in_v_retrace_irc	;in vert retrace

not_in_v_retrace_irc:
		in	al,dx
		shl	al,1			;test high bit (1)
		jnc	not_in_v_retrace_irc	;not in vert retrace

		pop	dx
		pop	ax
		ret

vertical_retrace_irc	endp


;============================================================================
;
;	Init Normal Screen :- Set current video display to normal text mode
;	input  : none
;
init_norm_mode_irc	proc	near

		push	bp
		push	ds

		mov	al,00h			;turn off text screen 
		mov	dx,MDA_MODE
		out	dx,al

		mov	ax,cs
		mov	es,ax
		assume	ds:code,es:code

		mov	bx,offset mono_parm
		call	init_irc

		call	dds_bios
		assume	ds:bios_data

		;
		;	Select page 0
		;
		mov	cx,0
		sar	cx,1				
		call	set_crt_start_irc

		mov	ax,cursor_posn
		call	set_real_cursor_posn_irc	;set real position in page

		mov	cx,cursor_mode
		call	set_cursor_type_irc
		
		call	vertical_retrace_irc

		mov	al,29h				;turn on text screen
		mov	dx,MDA_MODE
		out	dx,al

		pop	ds
		pop	bp
		ret

init_norm_mode_irc	endp


;============================================================================
;
;	INIT_THAI_GR_IRC :- Initialize IRC register to Thai Graphic mode
;
init_thai_gr_irc	proc	near

		push	bp
		push	ds
		push	es
		push	bx

		mov	al,00h			;turn off text screen 
		mov	dx,MDA_MODE
		out	dx,al

		mov	ax,cs
		mov	es,ax
		mov	bx,offset thai9_parm
		call	init_irc

		call	vertical_retrace_irc

		mov	al,0Ah			;turn on graphic screen
		mov	dx,MDA_MODE
		out	dx,al

		pop	bx			;Return crt parms
		pop	es
		pop	ds
		pop	bp
		ret
init_thai_gr_irc	endp


;============================================================================
;
;	Change screen mode
;
;	If DH = 1 then set Thai mode else set normal mode
;
;============================================================================
change_screen_irc	proc	near
		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data

		cmp	dh,THAI_VIDEO
		je	change_screen_irc_1

		call	init_norm_mode_irc
		jmp	change_screen_irc_x

change_screen_irc_1:
		call	init_thai_gr_irc
change_screen_irc_x:

		pop	ds
		pop	bp
		ret

change_screen_irc	endp



code	ends
end

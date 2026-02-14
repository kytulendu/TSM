page	60,132
Title	V-TBIOS.ASM --- Video TGA BIOS
;============================================================================
;
;
;	Program : V-TBIOS.ASM
;	Purpose : This module contains some modules of TGA BIOS
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: APRIL 15, 1988
;	Last update	: August 23, 1988
;
;
;	Tools		: MASM Version 5.0
;			: LINK Version 3.61
;
;
;	Compile Method	: MASM V-TBIOS;
;
;	24/08/88	update to version 1.04
;			- correct bug when hard copy in mode 8 of TGA
;============================================================================

include tsm.inc
ifdef debug
include v-tbios.pub
endif

public	video_parms_tga
public	video_entry_table_tga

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

video_entry_table_tga	label	word
		dw	set_mode_tga		
		dw	char_load_tga		
		dw	alt_select_tga		
		dw	turnoff_cursor_tga	
		dw	turnoff_screen_tga	
		dw	turnon_screen_tga	
		dw	get_real_cursor_posn_tga	
		dw	set_real_cursor_posn_tga	
		dw	set_cursor_posn_tga	
		dw	set_cursor_type_tga	
		dw	set_crt_start_tga	
		dw	select_video_parms_tga
		dw	select_font_tga
		dw	change_font_tga
		dw	change_video_tga
		dw	change_page_tga
		dw	check_text_mode_tga	
		dw	init_norm_screen_tga	
		dw	init_thai_screen_tga	
		dw	correct_crt_start_tga
		dw	change_screen_tga

page
;============================================================================
;
;	Define TGA CRT Controller Register Structure
;
tga_crt_ctrl_def	struc
			db	10 dup (?)
tga_cur_start		db	?	;Cursor Start
tga_cur_end		db	?	;Cursor End
tga_crt_start_high	db	?	;Start of Screen High
tga_crt_start_low	db	?	;Start of Screen Low
tga_cur_pos_high	db	?	;Cursor Position High
tga_cur_pos_low 	db	?	;Cussor Position Low
tga_crt_ctrl_def	ends
TGA_CRT_CTRL_TOTAL	=	TYPE tga_crt_ctrl_def

;============================================================================
;
;	Define TGA Video Parameter Structure
;
tga_crtp_def		struc
tga_crtp_col		db	?	; Column
tga_crtp_row		db	?	; Row
tga_crtp_len		dw	?	; Page length
					; TGA Sequencer Controller
tga_crtp_crt_set	db	?	;6845 MODE PORT ENABLE	(CRT MODE SET)
tga_crtp_config_1	db	?	;CONFIG. REG 1 INIT VALUE
tga_crtp_config_2	db	?	;CONFIG. REG 2 INIT VALUE 
tga_crtp_mode_cfg	db	?	;6845 CONFIG PORT DISABLE VALUE
tga_crtp_config_4	db	?	;CONFIG. TGA4 1&2
tga_crtp_crt_ctrl	db	TGA_CRT_CTRL_TOTAL dup (?)
tga_crtp_vdo_seg	dw	?	;Video segment
tga_crtp_vdo_len	dw	?	;Video display length (Byte)
tga_crtp_clear_value	dw	?	;Video clear screen value
tga_crtp_def		ends


;============================================================================
;
;	Define TGA Video Parameter Date Area
;	This table contains valid crt parameter mode,value -1 mean invalid set
;
video_parms_tga	label	byte
crt_parm	label	word
		dw	-1			;MODE 0
		dw	-1			;MODE 1
		dw	-1			;MODE 2
		dw	-1			;MODE 3
		dw	-1			;MODE 4
		dw	-1			;MODE 5
		dw	-1			;MODE 6
		dw	mono_parm		;MODE 7
		dw	thai_text_mono_parm_tga	;MODE 8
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
		db	40h		;CONFIG. REG 1 INIT VALUE
		db	20h		;CONFIG. REG 2 INIT VALUE (font thai)
		db	03h		;6845 CONFIG PORT DISABLE VALUE
		db	02h		;CONFIG. TGA4 1&2 (font thai)
		db	61h,50h,52h,0fh,19h,06h,19h,19h,02h,0dh
		db	0bh,0ch		;Cursor type
		db	00h,00h		;CRT start
		db	00h,00h		;Cursor position		
		dw	MDA_SEG		;VIDEO SEGMENT
		dw	1000h		;CLEAR SCREEN LENGTH (WORD)
		dw	0720h		;CLEAR SCREEN VALUE

;
;	This table contains configuration for setting THAI MODE 8
;
thai_text_mono_parm_tga	label	byte
		db	MAX_COL 	;COLUMN LENGTH
		db	MAX_ROW-1 	;ROW
		dw	1000h		;CRT LENGTH
		db	29h		;6845 MODE PORT ENABLE	(CRT MODE SET)
		db	40h+8h		;CONFIG. REG 1 INIT VALUE
		db	12h		;CONFIG. REG 2 INIT VALUE
		db	03h		;6845 CONFIG PORT DISABLE VALUE
		db	04h		;CONFIG. TGA4 1&2 (thai 25)
		db	61h,50h,52h,0fh,65h,09h,64h,64h,03h,04h
		db	03h,05h		;Cursor type
		db	00h,00h		;CRT start
		db	00h,00h		;Cursor position		
		dw	CGA_SEG		;VIDEO SEGMENT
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
		db	40h		;CONFIG. REG 1 INIT VALUE
		db	01h		;CONFIG. REG 2 INIT VALUE
		db	03h		;6845 CONFIG PORT DISABLE VALUE
		db	06h		;CONFIG. TGA4 1&2 (thai graphic)
		db	35h,2dh,2eh,07h,5bh,02h,58h,58h,03h,06h
		db	11h,13h		;Cursor type
		db	00h,00h		;CRT start
		db	00h,00h		;Cursor position		
		dw	MDA_SEG		;VIDEO SEGMENT
		dw	0ffffh		;CLEAR SCREEN LENGTH (WORD)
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
		db	00h		;CONFIG. TGA4 1&2 (font english)
		db	35h,2dh,2eh,07h,5bh,02h,57h,57h,02h,03h
		db	00h,00h		;Cursor type
		db	00h,00h		;CRT start
		db	00h,00h		;Cursor position		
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
		db	00h		;CONFIG. TGA4 1&2 (font english)
		db	35h,2dh,2eh,07h,5bh,02h,57h,57h,02h,03h
		db	00h,00h		;Cursor type
		db	00h,00h		;CRT start
		db	00h,00h		;Cursor position		
		dw	0b800h		;VIDEO SEGMENT
		dw	8000h		;CLEAR SCREEN LENGTH (WORD)
		dw	0000h		;CLEAR SCREEN VALUE

;============================================================================
;
;	INIT_TGA :- Initialize TGA register
;	Input  : ES:BX = tga video parameter
;
init_tga	proc	near
		mov	dx,CONFIG_REG_1 	;SET CONFIG REG.1
		mov	al,es:[bx].tga_crtp_config_1
		out	dx,al
		jmp	short $+2

		mov	dx,CONFIG_REG_2 	;SET CONFIG REG.2
		mov	al,es:[bx].tga_crtp_config_2
		out	dx,al
		jmp	short $+2

		mov	dx,MDA_CONFIG 	 	;SET CONFIG SWITCH FOR HGC
		mov	al,es:[bx].tga_crtp_mode_cfg
		out	dx,al
		jmp	short $+2

		mov	dx,CONFIG_TGA4_1
		mov	al,es:[bx].tga_crtp_config_4
		out	dx,al
		jmp	short $+2

		mov	dx,CONFIG_TGA4_2
		out	dx,al
		jmp	short $+2

		push	bx 
		add	bx,tga_crtp_crt_ctrl
		mov	cx,TGA_CRT_CTRL_TOTAL
		mov	dx,MDA_INDEX
		xor	ah,ah

init_tga_1:
		mov	al,ah			;SELECT REGISTER
		out	dx,al
		inc	dx
		mov	al,es:[bx]
		inc	bx
		out	dx,al			;SET IT
		jmp	short $+2
		inc	ah
		dec	dx
		loop	init_tga_1
		pop	bx
		ret

init_tga	endp

;============================================================================
;
;	INIT_NORM_TGA :- Initialize TGA register to normal text mode
;
init_norm_tga	proc	near

		push	bp
		push	ds
		push	es
		push	bx

		call	dds_bios
		assume	ds:bios_data
		and	crt_mode_set,7fh		;select page 0

		mov	ax,cs
		mov	es,ax

		mov	bx,offset mono_parm
		call	init_tga

		pop	bx
		pop	es
		pop	ds
		pop	bp
		ret
init_norm_tga	endp


;============================================================================
;
;	INIT_THAI_TGA :- Initialize TGA register to Thai text mode
;
init_thai_tga	proc	near

		push	bp
		push	ds
		push	es
		push	bx

		call	dds_bios
		assume	ds:bios_data
		or	crt_mode_set,80h	;select page 1
		
		mov	ax,cs
		mov	es,ax
		mov	bx,offset thai_text_mono_parm_tga
		call	init_tga

		pop	bx			;Return crt parms
		pop	es
		pop	ds
		pop	bp
		ret
init_thai_tga	endp


;============================================================================
;
;	INIT_THAI_TEXT_TGA :- Initialize TGA register to Thai text mode
;
init_thai_text_tga	proc	near
		assume	ds:bios_data
		call	init_thai_tga	;set mode & font
;		
; * correct bug when program read cursor size and save it
; so we use emulate cursor size
;		
		mov	ax,0B0Ch	;standard monochrome cursor size	
		mov	cursor_mode,ax

		call	init_refresh

		or	crt_mode_set,80h	;select page 1

		test	info,NOT_CLEAR_CRT
		jnz	init_thai_text_tga_x

		;
		;	Clear video screen
		;
		call	clear_screen_thai

init_thai_text_tga_x:
		ret

init_thai_text_tga	endp


;============================================================================
;
;	SET_MODE
;	Input  : AL = CRT mode
;
set_mode_tga	proc	near
		push	bp			;Save BP reference
		push	ds

		call	dds_bios
		assume	ds:bios_data
		push	ax
		and	al,7Fh			;Cut high bit
		cmp	al,HGC_MODE_B
		pop	ax
		jbe	set_mode_tga_1		;Next
		jmp	set_mode_tga_x		;Exit

set_mode_tga_1:	;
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
		ja	set_mode_tga_2 		;VALID ONLY BELOW HGC MODE B
		cmp	al,MONOCHROME		;AND ABOVE MONOCHROME
		jae	set_mode_tga_3 		;CRT VALID

set_mode_tga_2:	;
		;	SET TO DEFAULT MODE
		;
		mov	al,MONOCHROME		;SET TO DEFAULT MODE

set_mode_tga_3:	;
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
		jne	set_mode_tga_4 		;SKIP IF VALID
		jmp	set_mode_tga_x 		;EXIT

set_mode_tga_4:	;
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
		mov	al,es:[bx].tga_crtp_col
		xor	ah,ah
		mov	crt_cols,ax		;SET CRT COLUMN

		mov	al,es:[bx].tga_crtp_row
		mov	rows,al			;SET CRT ROW

		mov	ax,es:[bx].tga_crtp_len
		mov	crt_len,ax		;SET CRT LENGTH

		mov	al,es:[bx].tga_crtp_crt_set
		mov	crt_mode_set,al		;SAVE 6845 ENABLE VALUE

		call	turnoff_screen_tga

		cmp	crt_mode,MONOCHROME
		jne	set_mode_tga_5

		cmp	cs:init_thai_flag,THAI_VIDEO
		jne	set_mode_tga_5

		mov	bx,offset thai_text_mono_parm_tga
		call	init_thai_text_tga
		jmp	set_mode_tga_6

set_mode_tga_5:	;
		call	init_tga
		call	init_refresh		;also init

		cmp	cs:video_handle,HANDLE_1
		ja	set_mode_tga_5a

		;
		;	Don't select font in THAI9 or THAI TEXT MODE
		;	because CONFIG_REG_2 do different task
		;
		cmp	crt_mode,MONOCHROME
		jne	set_mode_tga_5a

		mov	dh,cs:font_mode
		call	select_font_tga

set_mode_tga_5a:
		test	info,NOT_CLEAR_CRT
		jnz	set_mode_tga_6

		;	CLEAR CRT DISPLAY
		;
		mov	cx,es:[bx].tga_crtp_vdo_len
		mov	ax,es:[bx].tga_crtp_clear_value
		mov	bx,es:[bx].tga_crtp_vdo_seg
		mov	es,bx
		shr	cx,1
		xor	di,di	;start clear
		rep	stosw

set_mode_tga_6:	;
		call	turnon_screen_tga

set_mode_tga_x:
		mov	cs:init_thai_flag,NORMAL_VIDEO

		;
		;	Check Emulate tgaxface mode 8
		;
		test	cs:mode_option_2,EMTGA_MODE
		jz	set_mode_tga_x1
		cmp	cs:video_handle,HANDLE_3
		jne	set_mode_tga_x1
		mov	crt_mode,THAI_MODE_8

set_mode_tga_x1:
		pop	ds
		pop	bp
		ret

set_mode_tga	endp

char_load_tga		proc	near
			ret
char_load_tga		endp

alt_select_tga		proc	near
			ret
alt_select_tga		endp

;============================================================================
;
;	Turn off cursor :- Turn off real cursor
;
;
turnoff_cursor_tga	proc	near

		push	ax
		push	dx
		push	ds

		call	dds_bios
		assume	ds:bios_data

		mov	dx,addr_6845
		mov	al,tga_cur_start
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		mov	al,20h			;Set hide cursor bit
		out	dx,al

		pop	ds
		pop	dx
		pop	ax
		ret

turnoff_cursor_tga	endp


;============================================================================
;
;	Turn off screen :- Turn off screen display
;
turnoff_screen_tga	proc	near

		push	ax
		push	dx
		push	ds

		call	dds_bios
		assume	ds:bios_data

		mov	al,crt_mode_set
		and	al,0F7h			;Disable CRT
		mov	crt_mode_set,al
		mov	al,0
		mov	dx,MDA_MODE
		out	dx,al
		jmp	short $+2

		mov	dx,MDA_STATUS

turnoff_screen_tga_1:
		;
		;	Wait until screen is blank
		;
		in	al,dx
		and	al,80h
		jnz	turnoff_screen_tga_1

		pop	ds
		pop	dx
		pop	ax
		ret

turnoff_screen_tga	endp


;============================================================================
;
;	Turn on screen :- Turn on screen display
;
turnon_screen_tga	proc	near

		push	ax
		push	dx
		push	ds

		call	dds_bios
		assume	ds:bios_data

		mov	dx,MDA_STATUS

turnon_screen_tga_1:
		;
		;	Wait until screen is active
		;
		in	al,dx
		and	al,80h
		jnz	turnon_screen_tga_1

		mov	al,crt_mode_set
		or	al,8h
		mov	crt_mode_set,al

		mov	dx,MDA_MODE
		out	dx,al

		pop	ds
		pop	dx
		pop	ax
		ret

turnon_screen_tga	endp


;============================================================================
;
;	Get real cursor position
;
;	input  : none
;	output : DX = cursor position
;		 AX = real offset
get_real_cursor_posn_tga	proc	near

		push	ds
		call	dds_bios
		assume	ds:bios_data

		mov	dx,addr_6845
		mov	al,tga_cur_pos_high
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		in	al,dx
		jmp	short $+2		;DELAY
		mov	ah,al

		dec	dx
		mov	al,tga_cur_pos_low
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
get_real_cursor_posn_tga	endp


;============================================================================
;
;	SET CURSOR POSITION :- Set cursor position in AX on screen
;
set_real_cursor_posn_tga	proc	near

		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data
		call	position
		mov	cx,ax
		add	cx,crt_start
		sar	cx,1
		mov	ah,tga_cur_pos_high
		call	out_cx@ah
		pop	ds
		pop	bp
		ret

set_real_cursor_posn_tga	endp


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
set_cursor_posn_tga	proc	near

		push	ax
		mov	ah,tga_cur_pos_high
		call	out_cx@ah
		pop	ax
		ret

set_cursor_posn_tga	endp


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
set_cursor_type_tga	proc	near

		push	ax
		mov	ah,tga_cur_start
		call	out_cx@ah
		pop	ax
		ret

set_cursor_type_tga	endp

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
set_crt_start_tga	proc	near

		push	ax
		mov	ah,tga_crt_start_high
		call	out_cx@ah
		pop	ax
		ret

set_crt_start_tga	endp

select_video_parms_tga	proc	near
			ret
select_video_parms_tga	endp


;============================================================================
;
;	Select text display font
;
;	If DH = 1 then select Thai font else select English font
;
;============================================================================
select_font_tga	proc	near

		push	ds
		push	dx
		push	ax

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		cmp	dh,1			;select Thai font ?
		je	select_font_tga_1 	;yes

		;
		;	Select English font
		;
		mov	dx,CONFIG_REG_2 	;SET CONFIG REG.2
		mov	al,00h			
		out	dx,al
		jmp	short $+2

		mov	dx,CONFIG_TGA4_1
		mov	al,00h
		out	dx,al
		jmp	short $+2

		mov	dx,CONFIG_TGA4_2
		out	dx,al
		jmp	select_font_tga_x

select_font_tga_1:
		;	Select Thai font
		;
		mov	dx,CONFIG_REG_2 	;SET CONFIG REG.2
		mov	al,20h			
		out	dx,al
		jmp	short $+2

		mov	dx,CONFIG_TGA4_1
		mov	al,2h
		out	dx,al
		jmp	short $+2

		mov	dx,CONFIG_TGA4_2
		out	dx,al

select_font_tga_x:

		pop	ax
		pop	dx
		pop	ds
		ret

select_font_tga	endp


;============================================================================
;
;	Change text display font
;
;	If DH = 1 then load Thai font else load english font
;
;============================================================================
change_font_tga	proc	near

		push	bp
		push	ds

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		call	select_font_tga

		pop	ds
		pop	bp
		ret

change_font_tga	endp


;============================================================================
;
;	Change video mode
;
;	If DH = 1 then set Thai mode else set english mode
;
;============================================================================
change_video_tga	proc	near
		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data

		cmp	dh,THAI_VIDEO
		je	change_video_tga_1

		call	init_norm_screen_tga
		jmp	change_video_tga_x

change_video_tga_1:
		call	init_thai_screen_tga
change_video_tga_x:

		pop	ds
		pop	bp
		ret

change_video_tga	endp


;============================================================================
;
;	Change video page
;
;	If DH = 1 then set Thai mode else set english mode
;	AL = page number
;
;============================================================================
change_page_tga	proc	near
		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data
		
		push	ax		;save page
		cmp	dh,THAI_VIDEO
		je	change_page_tga_1

		;
		;	Set Normal mode
		;
		call	init_norm_screen_tga
		pop	ax
		mov	active_page,al			
		mov	cx,crt_len			

		cbw					
		mov	bx,ax			;save page				
		mul	cx				
		mov	crt_start,ax			
		mov	cx,ax				
		sar	cx,1				
		call	set_crt_start_tga

		shl	bx,1			;get cursor from page				
		mov	ax,cursor_posn[bx]		
		call	set_real_cursor_posn_tga
		jmp	change_page_tga_x

change_page_tga_1:
		call	init_thai_screen_tga
		pop	ax
		mov	active_page,al			
		mov	cx,crt_len			
		cbw					
		mov	bx,ax			;save page				
		mul	cx				
		mov	crt_start,ax			

		shl	bx,1			;get cursor from page				
		mov	ax,cursor_posn[bx]		
		call	set_real_cursor_posn_tga

change_page_tga_x:
		pop	ds
		pop	bp
		ret

change_page_tga	endp

;============================================================================
;
;	Check text mode :- Check video mode weather or not text mode
;
;	input  : none
;	output : Zero flag set if it is text mode 80*25
;
check_text_mode_tga	proc	near
		;
		;	Check only current CRT Parms.
		;
		push	ds
		call	dds_bios
		assume	ds:bios_data
		cmp	crt_mode,MONOCHROME
		jz	check_text_mode_tga_x

		cmp	cs:current_crt_parm,offset mono_parm
		jz	check_text_mode_tga_x

		cmp	cs:current_crt_parm,offset thai_text_mono_parm_tga

check_text_mode_tga_x:
		pop	ds
		ret

check_text_mode_tga	endp


;============================================================================
;
;	Init Normal Screen :- Set current video display to normal text mode
;	input  : none
;
init_norm_screen_tga	proc	near

		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data

		call	turnoff_screen_tga
		call	init_norm_tga

		mov	cx,crt_start
		sar	cx,1				
		call	set_crt_start_tga

		xor	bh,bh
		mov	bl,active_page
		shl	bx,1
		mov	ax,cursor_posn[bx]
		call	set_real_cursor_posn_tga	;set real position in page

		mov	cx,cursor_mode
		call	set_cursor_type_tga

		mov	dh,cs:font_mode
		call	select_font_tga
		call	turnon_screen_tga

		pop	ds
		pop	bp
		ret

init_norm_screen_tga	endp


;============================================================================
;
;	Init Thai Screen :- Set current video display to Thai text mode
;	input  : none
;
init_thai_screen_tga	proc	near

		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data

		call	turnoff_screen_tga
		call	init_thai_tga

		;	must be page 0
		mov	cx,cursor_mode
		call	set_cursor_type_rf

		mov	dx,cursor_posn
		call	set_cursor_posn_rf

		test	cs:refresh_flag,SWAP_SCREEN
		jnz	init_thai_screen_tga_x

		call	turnon_screen_tga

init_thai_screen_tga_x:
		pop	ds
		pop	bp
		ret

init_thai_screen_tga	endp


;============================================================================
;
;	Correct CRT start :- Set CRT start offset to thai 25 page
;	input  : none
;	All register saved
;
correct_crt_start_tga	proc	near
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

correct_crt_start_tga	endp

;============================================================================
;
;	VERTICAL_RETRACE:- Wait for start of vertical retrace
;
vertical_retrace_tga	proc	near

		push	ax
		push	dx
		mov	dx,MDA_STATUS
		
in_v_retrace_tga:
		;	See if already in retrace
		;
		in	al,dx
		shl	al,1			;test high bit (0)
		jnc	in_v_retrace_tga	;in vert retrace

not_in_v_retrace_tga:
		in	al,dx
		shl	al,1			;test high bit (1)
		jnc	not_in_v_retrace_tga	;not in vert retrace

		pop	dx
		pop	ax
		ret

vertical_retrace_tga	endp


;============================================================================
;
;	Init Normal Screen :- Set current video display to normal text mode
;	input  : none
;
init_norm_mode_tga	proc	near

		push	bp
		push	ds

		mov	al,00h			;turn off text screen 
		mov	dx,MDA_MODE
		out	dx,al

		mov	ax,cs
		mov	es,ax
		assume	ds:code,es:code

		mov	bx,offset mono_parm
		call	init_tga

		call	dds_bios
		assume	ds:bios_data

		;
		;	Select page 0
		;
		mov	cx,0
		sar	cx,1				
		call	set_crt_start_tga

		mov	ax,cursor_posn
		call	set_real_cursor_posn_tga	;set real position in page

		mov	cx,cursor_mode
		call	set_cursor_type_tga
		
		call	vertical_retrace_tga

		mov	al,29h				;turn on text screen
		mov	dx,MDA_MODE
		out	dx,al

		pop	ds
		pop	bp
		ret

init_norm_mode_tga	endp


;============================================================================
;
;	INIT_THAI_GR_TGA :- Initialize TGA register to Thai Graphic mode
;
init_thai_gr_tga	proc	near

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
		call	init_tga

		call	vertical_retrace_tga

		mov	al,0Ah			;turn on graphic screen
		mov	dx,MDA_MODE
		out	dx,al

		pop	bx			;Return crt parms
		pop	es
		pop	ds
		pop	bp
		ret
init_thai_gr_tga	endp


;============================================================================
;
;	Change screen mode
;
;	If DH = 1 then set Thai mode else set normal mode
;
;============================================================================
change_screen_tga	proc	near
		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data

		cmp	dh,THAI_VIDEO
		je	change_screen_tga_1

		call	init_norm_mode_tga
		jmp	change_screen_tga_x

change_screen_tga_1:
		call	init_thai_gr_tga
change_screen_tga_x:

		pop	ds
		pop	bp
		ret

change_screen_tga	endp



code	ends
end

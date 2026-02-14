page	60,132
Title	V-TPBIOS.ASM --- Video TGA PLUS BIOS
;============================================================================
;
;
;	Program : V-TPBIOS.ASM
;	Purpose : This module contains some modules of TGA PLUS BIOS
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: OCTOBER 30, 1989
;	Last update	:
;
;
;	Tools		: MASM Version 5.1
;			: LINK Version 3.61
;
;
;	Compile Method	: MASM V-TPBIOS;
;
;============================================================================

include tsm.inc
ifdef debug
include v-tpbios.pub
endif

public	video_parms_tgap
public	video_entry_table_tgap

extrn	video_parms_ptr			:DWORD
extrn	alpha_font_tbl_ptr		:DWORD
extrn	alpha_font_size			:BYTE
extrn	alpha_font_ptr			:DWORD
extrn	alpha_font_tbl			:DWORD
extrn	save_alt_tbl_ptr		:DWORD

extrn	font8x14_thai			:BYTE
extrn	font_tfa			:BYTE
extrn	font_tf0			:BYTE
extrn	font_tf4			:BYTE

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

video_entry_table_tgap	label	word
		dw	set_mode_tgap		
		dw	char_load_tgap		
		dw	alt_select_tgap		
		dw	turnoff_cursor_tgap	
		dw	turnoff_screen_tgap	
		dw	turnon_screen_tgap	
		dw	get_real_cursor_posn_tgap	
		dw	set_real_cursor_posn_tgap	
		dw	set_cursor_posn_tgap	
		dw	set_cursor_type_tgap	
		dw	set_crt_start_tgap	
		dw	select_video_parms_tgap
		dw	select_font_tgap
		dw	change_font_tgap
		dw	change_video_tgap
		dw	change_page_tgap
		dw	check_text_mode_tgap	
		dw	init_norm_screen_tgap	
		dw	init_thai_screen_tgap	
		dw	correct_crt_start_tgap
		dw	change_screen_tgap

page
;============================================================================
;
;	Define TGA CRT Controller Register Structure
;
tgap_crt_ctrl_def	struc
			db	10 dup (?)
tgap_cur_start		db	?	;Cursor Start
tgap_cur_end		db	?	;Cursor End
tgap_crt_start_high	db	?	;Start of Screen High
tgap_crt_start_low	db	?	;Start of Screen Low
tgap_cur_pos_high	db	?	;Cursor Position High
tgap_cur_pos_low 	db	?	;Cussor Position Low
;TGAP_CRT_CTRL_TOTAL	=	16
			db	4 dup (?)
tgap_xmode		db	?	;xMode register (14h)
tgap_underscore		db	?	;Underscore (15h)
tgap_overstrike		db	?	;Overstrike (16h)
			db	40 dup(?)
tgap_Tmode		db	?	;Thai Mode register (3Fh)
tgap_crt_ctrl_def	ends
TGAP_CRT_CTRL_TOTAL	=	16

;============================================================================
;
;	Define TGA Video Parameter Structure
;
tgap_crtp_def		struc
tgap_crtp_col		db	?	; Column
tgap_crtp_row		db	?	; Row
tgap_crtp_len		dw	?	; Page length
					; TGA PLUS Sequencer Controller
tgap_crtp_crt_set	db	?	;6845 MODE PORT ENABLE	(CRT MODE SET)
tgap_crtp_mode_cfg	db	?	;6845 CONFIG PORT DISABLE VALUE
tgap_crtp_crt_ctrl	db	TGAP_CRT_CTRL_TOTAL dup (?)
tgap_crtp_rmf_ctrl	db	4 dup(?)
tgap_crtp_vdo_seg	dw	?	;Video segment
tgap_crtp_vdo_len	dw	?	;Video display length (Byte)
tgap_crtp_clear_value	dw	?	;Video clear screen value
tgap_crtp_def		ends


;============================================================================
;
;	Define TGA Video Parameter Date Area
;	This table contains valid crt parameter mode,value -1 mean invalid set
;
video_parms_tgap	label	byte
crt_parm	label	word
		dw	-1			;MODE 0
		dw	-1			;MODE 1
		dw	-1			;MODE 2
		dw	-1			;MODE 3
		dw	-1			;MODE 4
		dw	-1			;MODE 5
		dw	-1			;MODE 6
		dw	mono_parm		;MODE 7
		dw	thai_text_mono_parm_tgap	;MODE 8
		dw	thai9_parm		;MODE 9
		dw	hgc0_parm		;MODE A
		dw	hgc1_parm		;MODE B

;*****************************
;* fix snow bug on EPSON PC/e
; On EPSON PC/e when we enable 64k of video RAM memory in 4k RAM Font mode,
; The snow occered on screen. We solve this problem by enable only 32k of
; video ram. So we must change MDA_CONFIG value from 03h to 01h
;
PAGE_ENABLE	=	01h	;01 = 32k (1 page), 03 = 64k (2 pages)

;
;
;	This table contains configuration for setting MONOCHROME mode
;
mono_parm	label	byte
		db	MAX_COL 	;COLUMN LENGTH
		db	MAX_ROW-1 	;ROW
		dw	1000h		;CRT LENGTH
		db	29h		;6845 MODE PORT ENABLE	(CRT MODE SET)
		db	PAGE_ENABLE	;6845 CONFIG PORT DISABLE VALUE
		db	61h,50h,52h,0fh,19h,06h,19h,19h,02h,0dh
		db	0Bh,0Ch		;Cursor type
		db	00h,00h		;CRT start
		db	00h,00h		;Cursor position
		db	00h		;xMode
		db	0Ch		;Underscore
		db	07h		;Overstrite
		db	00h		;TMode
		dw	MDA_SEG		;VIDEO SEGMENT
		dw	1000h		;CLEAR SCREEN LENGTH (BYTE)
		dw	0720h		;CLEAR SCREEN VALUE

;
;	This table contains configuration for setting THAI MODE 8
;
thai_text_mono_parm_tgap	label	byte
		db	MAX_COL 	;COLUMN LENGTH
		db	MAX_ROW-1 	;ROW
		dw	1000h		;CRT LENGTH
		db	09h		;6845 MODE PORT ENABLE	(CRT MODE SET)
		db	PAGE_ENABLE	;6845 CONFIG PORT DISABLE VALUE
		db	61h,50h,52h,0fh,19h,06h,19h,19h,03h,(24-1)	;(28-1)
		db	16h,17h		;Cursor type
		db	00h,00h		;CRT start
		db	00h,00h		;Cursor position		
		db	05h		;xMode
		db	0Ch		;Underscore
		db	07h		;Overstrite
		db	03h		;TMode
		dw	MDA_SEG		;VIDEO SEGMENT
		dw	4000h		;CLEAR SCREEN LENGTH (BYTE)
		dw	0720h		;CLEAR SCREEN VALUE

;
;	This table contains configuration for setting THAI MODE 9
;
thai9_parm	label	byte
		db	MAX_COL 	;COLUMN LENGTH
		db	MAX_ROW-1 	;ROW
		dw	1000h		;CRT LENGTH
		db	0ah		;6845 MODE PORT ENABLE	(CRT MODE SET)
		db	03h		;6845 CONFIG PORT DISABLE VALUE
		db	35h,2dh,2eh,07h,5bh,02h,58h,58h,03h,07h
		db	11h,13h		;Cursor type
		db	00h,00h		;CRT start
		db	00h,00h		;Cursor position		
		db	00h		;xMode
		db	00h		;Underscore
		db	00h		;Overstrite
		db	03h		;TMode
		dw	MDA_SEG		;VIDEO SEGMENT
		dw	0ffffh		;CLEAR SCREEN LENGTH (BYTE)
		dw	0000h		;CLEAR SCREEN VALUE

;
;	This table contains configuration for setting HGC PAGE 0
;
hgc0_parm	label	byte
		db	MAX_COL 	;COLUMN LENGTH
		db	MAX_ROW-1 	;ROW
		dw	1000h		;CRT LENGTH
		db	0eh		;6845 MODE PORT ENABLE	(CRT MODE SET)
		db	03h		;6845 CONFIG PORT DISABLE VALUE
		db	35h,2dh,2eh,07h,5bh,02h,57h,57h,02h,03h
		db	00h,00h		;Cursor type
		db	00h,00h		;CRT start
		db	00h,00h		;Cursor position		
		db	00h		;xMode
		db	00h		;Underscore
		db	00h		;Overstrite
		db	00h		;TMode
		dw	MDA_SEG		;VIDEO SEGMENT
		dw	8000h		;CLEAR SCREEN LENGTH (BYTE)
		dw	0000h		;CLEAR SCREEN VALUE

;
;	This table contains configuration for setting HGC PAGE 1
;
hgc1_parm	label	byte
		db	MAX_COL 	;COLUMN LENGTH
		db	MAX_ROW-1 	;ROW
		dw	1000h		;CRT LENGTH
		db	8eh		;6845 MODE PORT ENABLE	(CRT MODE SET)
		db	03h		;6845 CONFIG PORT DISABLE VALUE
		db	35h,2dh,2eh,07h,5bh,02h,57h,57h,02h,03h
		db	00h,00h		;Cursor type
		db	00h,00h		;CRT start
		db	00h,00h		;Cursor position		
		db	00h		;xMode
		db	00h		;Underscore
		db	00h		;Overstrite
		db	00h		;TMode
		dw	0b800h		;VIDEO SEGMENT
		dw	8000h		;CLEAR SCREEN LENGTH (BYTE)
		dw	0000h		;CLEAR SCREEN VALUE

;
; Local data area
;
font_load	db	FALSE

;============================================================================
;
;	INIT_TGAP :- Initialize TGA register
;	Input  : ES:BX = tgap video parameter
;
init_tgap	proc	near
		mov	dx,MDA_CONFIG 	 	;SET CONFIG SWITCH FOR HGC
		mov	al,es:[bx].tgap_crtp_mode_cfg
		out	dx,al
		jmp	short $+2

		push	bx 
		add	bx,tgap_crtp_crt_ctrl
		mov	cx,TGAP_CRT_CTRL_TOTAL
		mov	dx,MDA_INDEX
		xor	ah,ah

init_tgap_1:	;
		;	Set normal CRT register
		;
		mov	al,ah			;SELECT REGISTER
		out	dx,al
		inc	dx
		mov	al,es:[bx]
		inc	bx
		out	dx,al			;SET IT
		jmp	short $+2
		inc	ah
		dec	dx
		loop	init_tgap_1
		pop	bx

		push	bx 
		add	bx,tgap_crtp_rmf_ctrl
		mov	cx,3
		mov	dx,MDA_INDEX
		mov	ah,tgap_xmode		;Start at xMode register

init_tgap_2:	;
		;	Set Extended CRT register
		;
		mov	al,ah			;SELECT REGISTER
		out	dx,al
		inc	dx
		mov	al,es:[bx]
		inc	bx
		out	dx,al			;SET IT
		jmp	short $+2
		inc	ah
		dec	dx
		loop	init_tgap_2

		;
		;	Set TMode register
		;
		mov	al,tgap_Tmode		;SELECT REGISTER
		out	dx,al
		inc	dx
		mov	al,es:[bx]
		out	dx,al			;SET IT
		
		pop	bx
		ret

init_tgap	endp

;============================================================================
;
;	INIT_NORM_TGAP :- Initialize TGA register to normal text mode
;
init_norm_tgap	proc	near

		push	bp
		push	ds
		push	es
		push	bx

		call	dds_bios
		assume	ds:bios_data
;		and	crt_mode_set,7fh		;select page 0

		mov	ax,cs
		mov	es,ax

		mov	bx,offset mono_parm
		call	init_tgap
		call	load_font_4k

		pop	bx
		pop	es
		pop	ds
		pop	bp
		ret
init_norm_tgap	endp


;============================================================================
;
;	INIT_THAI_TGAP :- Initialize TGA register to Thai text mode
;
init_thai_tgap	proc	near

		push	bp
		push	ds
		push	es
		push	bx

		call	dds_bios
		assume	ds:bios_data
;		or	crt_mode_set,80h	;select page 1
		
		mov	ax,cs
		mov	es,ax
		mov	bx,offset thai_text_mono_parm_tgap
		call	init_tgap
		call	load_font_48k

		pop	bx			;Return crt parms
		pop	es
		pop	ds
		pop	bp
		ret
init_thai_tgap	endp


;============================================================================
;
;	INIT_THAI_TEXT_TGAP :- Initialize TGA register to Thai text mode
;
init_thai_text_tgap	proc	near
		assume	ds:bios_data
		call	init_thai_tgap	;set mode & font
		call	init_refresh

;		
; * correct bug when program read cursor size and save it
; so we use emulate cursor size
;		
		mov	ax,0B0Ch	;standard monochrome cursor size	
		mov	cursor_mode,ax

;		or	crt_mode_set,80h	;select page 1

		test	info,NOT_CLEAR_CRT
		jnz	init_thai_text_tgap_x

		;
		;	Clear video screen
		;
		call	clear_screen_thai

init_thai_text_tgap_x:
		ret

init_thai_text_tgap	endp


;============================================================================
;
;	LOAD_RAMFONT
;	load single ram font
;	input:
;		AL	= start char to load
;		DX	= number of char to load
;		BH	= font height (1-16)
;		BL	= TypeFace number to load
;		DS:SI	= font pointer
;
load_ramfont	proc	near

		mov	cl,16			;1 char size
		mul	cl
		mov	di,ax			;find start char

		xor	ax,ax
		mov	al,bl			;TypeFace number
		mov	cx,1000h		;TypeFace size
		push	dx			;save number of char
		mul	cx
		pop	dx
		add	di,ax

		mov	ax,RMF_SEG		;RAM Font Segment
		mov	es,ax

		xor	ax,ax			;clear value
		cld
		xor	cx,cx
load_ramfont_1:
		mov	cl,bh
		rep	movsb			;write font

		mov	cl,16
		sub	cl,bh
		rep	stosb			;pad zreo byte
				
		dec	dx
		jnz	load_ramfont_1
		
		ret
load_ramfont	endp


;============================================================================
;
;	LOAD_FONT_4K
;	load font in normal video mode
;
load_font_4k	proc	near
		push	ax
		push	bx
		push	cx
		push	dx
		push	si
		push	di
		push	es
		push	ds
		
		mov	cs:font_load,TRUE

		mov	ax,SEG font8x14_thai
		mov	ds,ax
		lea	si,font8x14_thai

		mov	al,0			;start char
		mov	dx,256			;number of char
		mov	bh,14			;font height
		mov	bl,0			;Type Face no. 0

		call	load_ramfont

		; fix snow problem on EPSON PC/e
		mov	dx,MDA_CONFIG		; fix
		mov	al,PAGE_ENABLE		; fix
		out	dx,al			; fix
		; ------------------------------;

		pop	ds
		pop	es
		pop	di
		pop	si
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		ret
load_font_4k	endp

;============================================================================
;
;	LOAD_FONT_48K
;	load font in thai video mode
;
load_font_48k	proc	near
		push	ax
		push	bx
		push	cx
		push	dx
		push	si
		push	di
		push	es
		push	ds
		
		; fix snow problem on EPSON PC/e
		; enable 64k video ram before write font
		;
		mov	dx,MDA_CONFIG	; fix
		mov	al,3		; fix enable 2 pages
		out	dx,al		; fix
		; ----------------------;

		mov	cs:font_load,TRUE

		;
		;	Load English Normal font in all TypeFace
		;
		mov	ax,SEG font_tfa
		mov	ds,ax
		lea	si,font_tfa
		mov	al,0			;start char
		mov	dx,128			;number of char
		mov	bh,16			;font height
		mov	bl,0			;Type Face no. 0
load_font_48k_1:
		push	ds
		push	si
		push	dx
		push	bx
		push	ax
		call	load_ramfont
		pop	ax
		pop	bx
		pop	dx
		pop	si
		pop	ds
		inc	bl
		cmp	bl,12
		jb	load_font_48k_1

		;
		;	Load IBM Graphic font in all TypeFace
		;
		mov	ax,SEG font_tf0
		mov	ds,ax
		lea	si,font_tf0
		mov	al,128			;start char
		mov	dx,128			;number of char
		mov	bh,16			;font height
		mov	bl,0			;Type Face no. 0
load_font_48k_2:
		push	ds
		push	si
		push	dx
		push	bx
		push	ax
		call	load_ramfont
		pop	ax
		pop	bx
		pop	dx
		pop	si
		pop	ds
		inc	bl
		cmp	bl,12
		jb	load_font_48k_2

		;
		;	Load Thai Normal font in TypeFace 4
		;
		mov	ax,SEG font_tf4
		mov	ds,ax
		lea	si,font_tf4
		mov	al,128			;start char
		mov	dx,128			;number of char
		mov	bh,16			;font height
		mov	bl,4			;Type Face no. 4
		call	load_ramfont

		; fix snow problem on EPSON PC/e
		mov	dx,MDA_CONFIG		; fix
		mov	al,PAGE_ENABLE		; fix
		out	dx,al			; fix
		; ------------------------------;

		pop	ds
		pop	es
		pop	di
		pop	si
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		ret
load_font_48k	endp

;============================================================================
;
;	SET_MODE
;	Input  : AL = CRT mode
;
set_mode_tgap	proc	near
		push	bp			;Save BP reference
		push	ds

		call	dds_bios
		assume	ds:bios_data
		push	ax
		and	al,7Fh			;Cut high bit
		cmp	al,HGC_MODE_B
		pop	ax
		jbe	set_mode_tgap_1		;Next
		jmp	set_mode_tgap_x		;Exit

set_mode_tgap_1:;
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
		ja	set_mode_tgap_2		;VALID ONLY BELOW HGC MODE B
		cmp	al,MONOCHROME		;AND ABOVE MONOCHROME
		jae	set_mode_tgap_3		;CRT VALID

set_mode_tgap_2:;
		;	SET TO DEFAULT MODE
		;
		mov	al,MONOCHROME		;SET TO DEFAULT MODE

set_mode_tgap_3:;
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
		jne	set_mode_tgap_4		;SKIP IF VALID
		jmp	set_mode_tgap_x		;EXIT

set_mode_tgap_4:;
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
		mov	al,es:[bx].tgap_crtp_col
		xor	ah,ah
		mov	crt_cols,ax		;SET CRT COLUMN

		mov	al,es:[bx].tgap_crtp_row
		mov	rows,al			;SET CRT ROW

		mov	ax,es:[bx].tgap_crtp_len
		mov	crt_len,ax		;SET CRT LENGTH

		mov	al,es:[bx].tgap_crtp_crt_set
		mov	crt_mode_set,al		;SAVE 6845 ENABLE VALUE

		call	turnoff_screen_tgap

		cmp	crt_mode,MONOCHROME
		jne	set_mode_tgap_5

		cmp	cs:init_thai_flag,THAI_VIDEO
		jne	set_mode_tgap_5

		mov	bx,offset thai_text_mono_parm_tgap
		call	init_thai_text_tgap
		jmp	set_mode_tgap_6

set_mode_tgap_5:;
		call	init_tgap
		call	init_refresh		;also init

		cmp	crt_mode,THAI_MODE_9
		jae	set_mode_tgap_5a	;for graphic mode

		cmp	cs:video_handle,HANDLE_3
		ja	set_mode_tgap_5a	;for graphic mode

		call	load_font_4k

		cmp	cs:video_handle,HANDLE_1
		ja	set_mode_tgap_5a

		;
		;	Don't select font in THAI9 or THAI TEXT MODE
		;	because CONFIG_REG_2 do different task
		;
		cmp	crt_mode,MONOCHROME
		jne	set_mode_tgap_5a

		mov	dh,cs:font_mode
		call	select_font_tgap

set_mode_tgap_5a:
		test	info,NOT_CLEAR_CRT
		jnz	set_mode_tgap_6

		;	CLEAR CRT DISPLAY
		;
		mov	cx,es:[bx].tgap_crtp_vdo_len
		mov	ax,es:[bx].tgap_crtp_clear_value
		mov	bx,es:[bx].tgap_crtp_vdo_seg
		mov	es,bx
		shr	cx,1
		xor	di,di	;start clear
		rep	stosw

set_mode_tgap_6:;
		call	turnon_screen_tgap

set_mode_tgap_x:
		mov	cs:init_thai_flag,NORMAL_VIDEO

		;
		;	Check Emulate tgapxface mode 8
		;
		test	cs:mode_option_2,EMTGA_MODE
		jz	set_mode_tgap_x1
		cmp	cs:video_handle,HANDLE_3
		jne	set_mode_tgap_x1
		mov	crt_mode,THAI_MODE_8

set_mode_tgap_x1:
		pop	ds
		pop	bp
		ret

set_mode_tgap	endp

char_load_tgap		proc	near
			ret
char_load_tgap		endp

alt_select_tgap		proc	near
			ret
alt_select_tgap		endp

;============================================================================
;
;	Turn off cursor :- Turn off real cursor
;
;
turnoff_cursor_tgap	proc	near

		push	ax
		push	dx
		push	ds

		call	dds_bios
		assume	ds:bios_data

		mov	dx,addr_6845
		mov	al,tgap_cur_start
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		mov	al,20h			;Set hide cursor bit
		out	dx,al

		pop	ds
		pop	dx
		pop	ax
		ret

turnoff_cursor_tgap	endp


;============================================================================
;
;	Turn off screen :- Turn off screen display
;
turnoff_screen_tgap	proc	near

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

turnoff_screen_tgap_1:
		;
		;	Wait until screen is blank
		;
		in	al,dx
		and	al,80h
		jnz	turnoff_screen_tgap_1

		pop	ds
		pop	dx
		pop	ax
		ret

turnoff_screen_tgap	endp


;============================================================================
;
;	Turn on screen :- Turn on screen display
;
turnon_screen_tgap	proc	near

		push	ax
		push	dx
		push	ds

		call	dds_bios
		assume	ds:bios_data

		mov	dx,MDA_STATUS

turnon_screen_tgap_1:
		;
		;	Wait until screen is active
		;
		in	al,dx
		and	al,80h
		jnz	turnon_screen_tgap_1

		mov	al,crt_mode_set
		and	al,NOT 20h
		or	al,8h
		mov	crt_mode_set,al

		mov	dx,MDA_MODE
		out	dx,al

		pop	ds
		pop	dx
		pop	ax
		ret

turnon_screen_tgap	endp


;============================================================================
;
;	Get real cursor position
;
;	input  : none
;	output : DX = cursor position
;		 AX = real offset
get_real_cursor_posn_tgap	proc	near

		push	ds
		call	dds_bios
		assume	ds:bios_data

		mov	dx,addr_6845
		mov	al,tgap_cur_pos_high
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		in	al,dx
		jmp	short $+2		;DELAY
		mov	ah,al

		dec	dx
		mov	al,tgap_cur_pos_low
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
get_real_cursor_posn_tgap	endp


;============================================================================
;
;	SET CURSOR POSITION :- Set cursor position in AX on screen
;
set_real_cursor_posn_tgap	proc	near

		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data
		call	position
		mov	cx,ax
		add	cx,crt_start
		sar	cx,1
		mov	ah,tgap_cur_pos_high
		call	out_cx@ah
		pop	ds
		pop	bp
		ret

set_real_cursor_posn_tgap	endp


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
set_cursor_posn_tgap	proc	near

		push	ax
		mov	ah,tgap_cur_pos_high
		call	out_cx@ah
		pop	ax
		ret

set_cursor_posn_tgap	endp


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
set_cursor_type_tgap	proc	near

		push	ax
		mov	ah,tgap_cur_start
		call	out_cx@ah
		pop	ax
		ret

set_cursor_type_tgap	endp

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
set_crt_start_tgap	proc	near

		push	ax
		mov	ah,tgap_crt_start_high
		call	out_cx@ah
		pop	ax
		ret

set_crt_start_tgap	endp

select_video_parms_tgap	proc	near
			ret
select_video_parms_tgap	endp


;============================================================================
;
;	Select text display font
;
;	If DH = 1 then select Thai font else select English font
;
;============================================================================
select_font_tgap	proc	near

		push	ds
		push	dx
		push	ax

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		cmp	dh,1			;select Thai font ?
		je	select_font_tgap_1 	;yes

		;
		;	Select English font
		;
		mov	ah,0			;select ROM font,
						;9 bit,4k mode
		jmp	select_font_tgap_2

select_font_tgap_1:
		;	Select Thai font
		;
		mov	ah,1			;select RAM font,
						;9 bit,4k mode
		cmp	cs:font_load,TRUE
		je	select_font_tgap_2

		;
		;	If font not load use ROM font
		;
		mov	ah,0

select_font_tgap_2:
		mov	dx,MDA_INDEX
		mov	al,tgap_xmode
		out	dx,al
		jmp	short $+2

		inc	dx
		mov	al,ah
		out	dx,al
		
select_font_tgap_x:

		pop	ax
		pop	dx
		pop	ds
		ret

select_font_tgap	endp


;============================================================================
;
;	Change text display font
;
;	If DH = 1 then load Thai font else load english font
;
;============================================================================
change_font_tgap	proc	near

		push	bp
		push	ds

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		call	select_font_tgap

		pop	ds
		pop	bp
		ret

change_font_tgap	endp


;============================================================================
;
;	Change video mode
;
;	If DH = 1 then set Thai mode else set english mode
;
;============================================================================
change_video_tgap	proc	near
		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data

		cmp	dh,THAI_VIDEO
		je	change_video_tgap_1

		call	init_norm_screen_tgap
		jmp	change_video_tgap_x

change_video_tgap_1:
		call	init_thai_screen_tgap
change_video_tgap_x:

		pop	ds
		pop	bp
		ret

change_video_tgap	endp


;============================================================================
;
;	Change video page
;
;	If DH = 1 then set Thai mode else set english mode
;	AL = page number
;
;============================================================================
change_page_tgap	proc	near
		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data
		
		push	ax		;save page
		cmp	dh,THAI_VIDEO
		je	change_page_tgap_1

		;
		;	Set Normal mode
		;
		call	init_norm_screen_tgap
		pop	ax
		mov	active_page,al			
		mov	cx,crt_len			

		cbw					
		mov	bx,ax			;save page				
		mul	cx				
		mov	crt_start,ax			
		mov	cx,ax				
		sar	cx,1				
		call	set_crt_start_tgap

		shl	bx,1			;get cursor from page				
		mov	ax,cursor_posn[bx]		
		call	set_real_cursor_posn_tgap
		jmp	change_page_tgap_x

change_page_tgap_1:
		call	init_thai_screen_tgap
		pop	ax
		mov	active_page,al			
		mov	cx,crt_len			
		cbw					
		mov	bx,ax			;save page				
		mul	cx				
		mov	crt_start,ax			

		shl	bx,1			;get cursor from page				
		mov	ax,cursor_posn[bx]		
		call	set_real_cursor_posn_tgap

change_page_tgap_x:
		pop	ds
		pop	bp
		ret

change_page_tgap	endp

;============================================================================
;
;	Check text mode :- Check video mode weather or not text mode
;
;	input  : none
;	output : Zero flag set if it is text mode 80*25
;
check_text_mode_tgap	proc	near
		;
		;	Check only current CRT Parms.
		;
		push	ds
		call	dds_bios
		assume	ds:bios_data
		cmp	crt_mode,MONOCHROME
		jz	check_text_mode_tgap_x

		cmp	cs:current_crt_parm,offset mono_parm
		jz	check_text_mode_tgap_x

		cmp	cs:current_crt_parm,offset thai_text_mono_parm_tgap

check_text_mode_tgap_x:
		pop	ds
		ret

check_text_mode_tgap	endp


;============================================================================
;
;	Init Normal Screen :- Set current video display to normal text mode
;	input  : none
;
init_norm_screen_tgap	proc	near

		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data

		call	turnoff_screen_tgap
		call	init_norm_tgap

		mov	cx,crt_start
		sar	cx,1				
		call	set_crt_start_tgap

		xor	bh,bh
		mov	bl,active_page
		shl	bx,1
		mov	ax,cursor_posn[bx]
		call	set_real_cursor_posn_tgap	;set real position in page

		mov	cx,cursor_mode
		call	set_cursor_type_tgap

		mov	dh,cs:font_mode
		call	select_font_tgap
		call	turnon_screen_tgap

		pop	ds
		pop	bp
		ret

init_norm_screen_tgap	endp


;============================================================================
;
;	Init Thai Screen :- Set current video display to Thai text mode
;	input  : none
;
init_thai_screen_tgap	proc	near

		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data

		call	turnoff_screen_tgap
		call	init_thai_tgap

		;	must be page 0
		mov	cx,cursor_mode
		call	set_cursor_type_rf

		mov	dx,cursor_posn
		call	set_cursor_posn_rf

		test	cs:refresh_flag,SWAP_SCREEN
		jnz	init_thai_screen_tgap_x

		call	turnon_screen_tgap

init_thai_screen_tgap_x:
		pop	ds
		pop	bp
		ret

init_thai_screen_tgap	endp


;============================================================================
;
;	Correct CRT start :- Set CRT start offset to thai 25 page
;	input  : none
;	All register saved
;
correct_crt_start_tgap	proc	near
		push	ax
		push	dx
		push	ds

		call	dds_bios
		assume	ds:bios_data

		mov	al,crt_mode_set
		or	al,80h		;enable active page = page 1

		mov	dx,MDA_MODE
		out	dx,al

		pop	ds
		pop	dx
		pop	ax
		ret

correct_crt_start_tgap	endp

;============================================================================
;
;	VERTICAL_RETRACE:- Wait for start of vertical retrace
;
vertical_retrace_tgap	proc	near

		push	ax
		push	dx
		mov	dx,MDA_STATUS
		
in_v_retrace_tgap:
		;	See if already in retrace
		;
		in	al,dx
		shl	al,1			;test high bit (0)
		jnc	in_v_retrace_tgap	;in vert retrace

not_in_v_retrace_tgap:
		in	al,dx
		shl	al,1			;test high bit (1)
		jnc	not_in_v_retrace_tgap	;not in vert retrace

		pop	dx
		pop	ax
		ret

vertical_retrace_tgap	endp


;============================================================================
;
;	Init Normal Screen :- Set current video display to normal text mode
;	input  : none
;
init_norm_mode_tgap	proc	near

		push	bp
		push	ds

		mov	al,00h			;turn off text screen 
		mov	dx,MDA_MODE
		out	dx,al

		mov	ax,cs
		mov	es,ax
		assume	ds:code,es:code

		mov	bx,offset mono_parm
		call	init_tgap

		call	dds_bios
		assume	ds:bios_data

		;
		;	Select page 0
		;
		mov	cx,0
		sar	cx,1				
		call	set_crt_start_tgap

		mov	ax,cursor_posn
		call	set_real_cursor_posn_tgap	;set real position in page

		mov	cx,cursor_mode
		call	set_cursor_type_tgap
		
		call	vertical_retrace_tgap

		mov	al,09h				;turn on text screen
		mov	dx,MDA_MODE
		out	dx,al

		pop	ds
		pop	bp
		ret

init_norm_mode_tgap	endp


;============================================================================
;
;	INIT_THAI_GR_TGAP :- Initialize TGA register to Thai Graphic mode
;
init_thai_gr_tgap	proc	near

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
		call	init_tgap

		call	vertical_retrace_tgap

		mov	al,0Ah			;turn on graphic screen
		mov	dx,MDA_MODE
		out	dx,al

		pop	bx			;Return crt parms
		pop	es
		pop	ds
		pop	bp
		ret
init_thai_gr_tgap	endp


;============================================================================
;
;	Change screen mode
;
;	If DH = 1 then set Thai mode else set normal mode
;
;============================================================================
change_screen_tgap	proc	near
		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data

		cmp	dh,THAI_VIDEO
		je	change_screen_tgap_1

		call	init_norm_mode_tgap
		jmp	change_screen_tgap_x

change_screen_tgap_1:
		call	init_thai_gr_tgap
change_screen_tgap_x:

		pop	ds
		pop	bp
		ret

change_screen_tgap	endp



code	ends
end




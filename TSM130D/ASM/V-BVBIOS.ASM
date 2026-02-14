page	60,132
Title	V-BVBIOS.ASM --- Video Bitmap VGA BIOS
;============================================================================
;
;
;	Program : V-BVBIOS.ASM
;	Purpose : This module contains some modules of VGA BIOS
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: Nov 7, 1991
;	Last update	:
;
;
;============================================================================

include tsm.inc
ifdef debug
include v-bvbios.pub
endif

public	video_entry_table_vga

extrn	enable_use_bw			:BYTE
extrn	video_parms_ptr			:DWORD
extrn	alpha_font_tbl_ptr		:DWORD
extrn	alpha_font_ptr			:DWORD
extrn	alpha_font_size			:BYTE
extrn	alpha_font_tbl			:DWORD
extrn	save_alt_tbl_ptr		:DWORD
extrn	save_font8x16			:DWORD
extrn	save_int10			:DWORD
extrn	font25_thai_buf1 		:BYTE
extrn	font25_thai_buf2		:BYTE
extrn	font8x16_thai			:BYTE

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

extrn	thai_color_PEL			:BYTE
extrn	thai_mono_PEL			:BYTE
extrn	thai_bw_PEL			:BYTE
extrn	clear_screen			:NEAR
extrn	clear_screen_thai		:NEAR
extrn	clear_disp_page			:NEAR
extrn	move_dword			:NEAR
extrn	out_cx@ah			:NEAR
extrn	position			:NEAR

extrn	dds_bios			:NEAR
extrn	dds_abs0			:NEAR
extrn	video_io			:NEAR
extrn	init_refresh			:NEAR
extrn	set_cursor_type_rf		:NEAR
extrn	set_cursor_posn_rf		:NEAR

code		segment public para 'code'
		assume	cs:code,ds:code

video_entry_table_vga	label	word
		dw	set_mode_vga		
		dw	char_load_vga		
		dw	alt_select_vga		
		dw	turnoff_cursor_vga	
		dw	turnoff_screen_vga	
		dw	turnon_screen_vga	
		dw	get_real_cursor_posn_vga	
		dw	set_real_cursor_posn_vga	
		dw	set_cursor_posn_vga	
		dw	set_cursor_type_vga	
		dw	set_crt_start_vga	
		dw	select_video_parms_vga
		dw	select_font_vga
		dw	change_font_vga
		dw	change_video_vga
		dw	change_page_vga
		dw	check_text_mode_vga	
		dw	init_norm_screen_vga	
		dw	init_thai_screen_vga	
		dw	correct_crt_start_vga
		dw	change_screen_vga

page
;============================================================================
;
;	Define VGA CRT Controller Register Structure
;
vga_crt_ctrl_def	struc
vga_horz_total		db	?	;Horizontal Total
vga_horz_disp		db	?	;Horizontal Character Displayed
vga_horz_start_blank	db	?	;Start Horizontal Blinking
vga_horz_end_blank	db	?	;End Horizontal Blinking
vga_horz_start_retrace	db	?	;Start Horizontal Retrace Pulse
vga_horz_end_retrace	db	?	;End Horizontal Retrace Pulse
vga_vert_total		db	?	;Vertical Total
vga_overflow		db	?	;Overflow Bit
vga_preset_row_scan	db	?	;Preset Row Scan
vga_max_scan_line	db	?	;Maximum Scan Lines per character
vga_cur_start		db	?	;Cursor Start
vga_cur_end		db	?	;Cursor End
vga_crt_start_high	db	?	;Start of Screen High
vga_crt_start_low	db	?	;Start of Screen Low
vga_cur_pos_high	db	?	;Cursor Position High
vga_cur_pos_low 	db	?	;Cussor Position Low
vga_vert_start_retrace	db	?	;Start Vertical Retrace Pulse
vga_vert_end_retrace	db	?	;End Vertical Retrace Pulse
vga_vert_disp		db	?	;Vertical Character Displayed
vga_offset		db	?	;Offset
vga_underline_loc	db	?	;Underline location
vga_vert_start_blank	db	?	;Start Vertical Blinking
vga_vert_end_blank	db	?	;End Vertical Blinking
vga_mode_ctrl		db	?	;Mode Control
vga_line_compare	db	?	;Line compare
vga_crt_ctrl_def	ends
VGA_CRT_CTRL_TOTAL	=	TYPE vga_crt_ctrl_def

;============================================================================
;
;	Define VGA Sequencer Register Structure
;
vga_seq_ctrl_def	struc
vga_reset		db	?	;Reset
vga_clock_mode		db	?	;Clocking mode
vga_map_mask		db	?	;Map mask
vga_char_map_select	db	?	;Character map select
vga_memory_mode 	db	?	;Memory mode
vga_seq_ctrl_def	ends
VGA_SEQ_CTRL_TOTAL	=	TYPE vga_seq_ctrl_def

;============================================================================
;
;	Define VGA Attribute Controller Register Structure
;
vga_attr_ctrl_def	struc
vga_palette		db 10h dup(?)	;Palette Register
vga_attr_mode_ctrl	db	?	;Attribute mode control
vga_overscan_color	db	?	;Overscan color
vga_color_plan_enable	db	?	;Color Plan enable
vga_horz_pel_panning	db	?	;Horizontal PEL panning
vga_color_select	db	?	;Color select
vga_attr_ctrl_def	ends
VGA_ATTR_CTRL_TOTAL	=	TYPE vga_attr_ctrl_def

;============================================================================
;
;	Define VGA Graphics Controller Register Structure
;
vga_graph_ctrl_def	struc
vga_set_reset		db	?	;Set & Reset
vga_enable_set_reset	db	?	;Enable Set & Reset
vga_color_compare	db	?	;Color Comapre
vga_data_rotate 	db	?	;Data Rotate
vga_read_map_select	db	?	;Read Map Select
vga_graph_mode		db	?	;Graphics Mode
vga_miscellaneous	db	?	;Miscellaneous
vga_color_do_not_care	db	?	;Color Don't Care
vga_bit_mask		db	?	;Bit Mask
vga_graph_ctrl_def	ends
VGA_GRAPH_CTRL_TOTAL	=	TYPE vga_graph_ctrl_def

;============================================================================
;
;	Define VGA Video Parameter Structure
;
vga_crtp_seq_ctrl_def		struc
vga_crtp_seq_clock_mode 	db	?	;Clocking mode
vga_crtp_seq_map_mask		db	?	;Map mask
vga_crtp_seq_char_map_select	db	?	;Character map select
vga_crtp_seq_memory_mode	db	?	;Memory mode
vga_crtp_seq_ctrl_def		ends
VGA_CRTP_SEQ_CTRL_TOTAL 	=	TYPE vga_crtp_seq_ctrl_def

vga_crtp_attr_ctrl_def		struc
vga_crtp_attr_palette		db 10h dup(?)	;Palette Register
vga_crtp_attr_attr_mode_ctrl	db	?	;Attribute mode control
vga_crtp_attr_overscan_color	db	?	;Overscan color
vga_crtp_attr_color_plan_enable db	?	;Color Plan enable
vga_crtp_attr_horz_pel_panning	db	?	;Horizontal PEL panning
vga_crtp_attr_ctrl_def		ends
VGA_CRTP_ATTR_CTRL_TOTAL	=	TYPE vga_crtp_attr_ctrl_def

vga_crtp_def		struc
vga_crtp_col		db	?	; 0 Column
vga_crtp_row		db	?	; 1 Row
vga_crtp_pels		db	?	; 2 Byte per char
vga_crtp_len		dw	?	; 3 Page length
					; 5 Sequencer Controller
vga_crtp_seq_ctrl	db	VGA_CRTP_SEQ_CTRL_TOTAL dup (?)
vga_crtp_misc_write	db	?	; 9 Miscellaneous Output write
					;0A CRT Controller
vga_crtp_crt_ctrl	db	VGA_CRT_CTRL_TOTAL dup (?)
					;23 Attribute Controller
vga_crtp_attr_ctrl	db	VGA_CRTP_ATTR_CTRL_TOTAL dup (?)
					;37 Graphics Controller
vga_crtp_graph_ctrl	db	VGA_GRAPH_CTRL_TOTAL dup (?)
vga_crtp_def		ends


;============================================================================
;
;	Define Video Save Pointer Data Area
;
;---------------------------------------------------------------------
video_alpha_ptr_1_def	struc
alpha_byte_per_char_1	db	?	;Byte per character
alpha_block_to_load_1	db	?	;Block to load, 0 = normal operation
alpha_count_to_store_1	dw	?	;Count to store, 256 = normal
alpha_char_offset_1	dw	?	;Chracter offset, 0 = normal
alpha_font_ptr_1	dd	?	;Pointer to font overrided
alpha_display_row_1	db	?	;Displayable rows
alpha_byte_of_mode_1	db	?	;Byte of mode
video_alpha_ptr_1_def	ends

;---------------------------------------------------------------------
video_alpha_ptr_2_def	struc
alpha_byte_per_char_2	db	?	;Byte per character
alpha_block_to_load_2	db	?	;Block to load, 0 = normal operation
			db	?	;Reserved
alpha_font_ptr_2	dd	?	;Pointer to font overrided
alpha_byte_of_mode_2	db	?	;Byte of mode
video_alpha_ptr_2_def	ends

;---------------------------------------------------------------------
video_graph_ptr_1_def	struc
graph_display_row_1	db	?	;Displayable rows
graph_byte_per_char_1	dw	?	;Byte per character
graph_font_ptr_1	dd	?	;Pointer to font overrided
graph_byte_of_mode_1	db	?	;Byte of mode
video_graph_ptr_1_def	ends

;---------------------------------------------------------------------
video_palette_ptr_def	struc
under_line_flag 	db	?	;Under line flag
			db	?	;Reserved
			dw	?	;Reserved
internal_palette_count	dw	?	;Internal Palette Count
internal_palette_index	dw	?	;Internal Palette Index
internal_palette_ptr	dd	?	;Internal Palette Pointer
external_palette_count	dw	?	;External Palette Count
external_palette_index	dw	?	;External Palette Index
external_palette_ptr	dd	?	;External Palette Pointer
palette_byte_of_mode	db	?	;Byte of mode
video_palette_ptr_def	ends

;---------------------------------------------------------------------
video_data_ptr_2_def	struc
video_data_ptr_2_len	dw	?	;Table Length
video_dcc_table_ptr	dd	?	;Display Combination Code table
video_alpha_ptr_2	dd	?	;Video Alpha Mode Auxiliary 2
video_palette_ptr	dd	?	;Video Palette Profile Pointer
			dd	?	;Reserved
			dd	?	;Reserved
			dd	?	;Reserved
video_data_ptr_2_def	ends

;---------------------------------------------------------------------
video_data_ptr_1_def	struc
video_parm_tbl_ptr_1	dd	?	;Video Parameter Table Pointer 1
video_dynamic_tbl_ptr	dd	?	;Video Dynamic Save Area Pointer
video_alpha_ptr_1	dd	?	;Video Alpha Mode Auxiliary 1
video_graph_ptr_1	dd	?	;Video Graphic Mode Auxiliary
video_data_ptr_2	dd	?	;Video Data Table Pointer 2
			dd	?	;Reserved
			dd	?	;Reserved
video_data_ptr_1_def	ends

;----------------------------------------------------------------
;	Thai Text Video Parameter for VGA color mode
;
		;	Attribute Controller
		db	00h,01h,02h,03h,04h,05h,06h,07h
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh

;============================================================================
;
;	ROM BIOS DATA AREA
;
abs0_segment	dw	abs0
vga_segment	dw	VGA_SEG
cga_segment	dw	CGA_SEG


;============================================================================
;
;	VAG PALETTE TABLE
;
vga_norm_PEL_color	label	byte
		db	00h,00h,00h	;00 Black
		db	00h,00h,2Ah	;01 Blue
		db	00h,2Ah,00h	;02 Green
		db	00h,2Ah,2Ah	;03 Cyan
		db	2Ah,00h,00h	;04 Red
		db	2Ah,00h,2Ah	;05 Magenta
		db	2Ah,2Ah,00h	;06 Brown
		db	2Ah,2Ah,2Ah	;07 White
		db	00h,00h,15h	;08 Gray
		db	00h,00h,3Fh	;09 Light blue
		db	00h,2Ah,15h	;0A Light green
		db	00h,2Ah,3Fh	;0B Light cyan
		db	2Ah,00h,15h	;0C Light red
		db	2Ah,00h,3Fh	;0D Light Magenta
		db	2Ah,2Ah,15h	;0E Light yellow
		db	2Ah,2Ah,3Fh	;0F Bight white

;============================================================================
;
;	CHECK_VSYNC :- Check vertical sync.
;	Input : DX    = Status port
;
check_vsync_vga proc	near
		push	cx
		xor	cx,cx
		mov	ah,5			;Count time

check_vsync_vga_1:
		in	al,dx
		test	al,8			;Check Vertial Retrace bit
		jnz	check_vsync_vga_2
		loop	check_vsync_vga_1
		dec	ah
		jnz	check_vsync_vga_1
		stc

check_vsync_vga_2:
		pop	cx
		ret

check_vsync_vga endp

;============================================================================
;
;	READ STATUS PORT
;
read_status_port	proc	near
		call	get_status_port
		in	al,dx
		ret
read_status_port	endp


;============================================================================
;
;	Get status port :- Get Video status port return in DX
;
get_status_port proc	near
		push	ds
		call	dds_abs0
		assume	ds:abs0
		mov	dx,_addr_6845
		add	dl,6
		pop	ds
		ret
get_status_port endp


;============================================================================
;
;	OUT String :- Send value to video port
;	Input  :AL = Start index reg.
;		DX = video port
;		CX = count
;		ES:BX  = Video parms . pointer
;
out_string	proc	near
		mov	ah,es:[bx]
		out	dx,ax
		inc	al
		inc	bx
		dec	cx
		jnz	out_string
		ret
out_string	endp

;============================================================================
;
;	BLANK SCREEN
;	Input  : AH = 20h turn off screen
;		      00h turn on  screen
;
;	Return : AH = current clocking mode status
;
blank_screen	proc	near
		mov	dx,VGA_SEQUENCE_ADDR
		mov	al,vga_clock_mode
		out	dx,al
		inc	dx
		in	al,dx
		push	ax			;Save current value
		and	ax,20dfh		;Keep screen off bit
		or	ah,al
		dec	dx
		mov	al,vga_clock_mode
		out	dx,ax
		pop	ax
		xchg	al,ah
		ret
blank_screen	endp

;============================================================================
;
;	INIT_NORM_VGA :- Initialize VGA register to normal text mode
;
init_norm_vga	proc	near
		mov	ah,0			;set mode
		pushf
		call	cs:[save_int10]
		call	init_refresh		;also init
		ret
init_norm_vga	endp


;============================================================================
;
;	INIT_THAI_TEXT_VGA :- Initialize VGA register to Thai text mode
;
init_thai_text_vga	proc	near

		assume	ds:abs0
		call	init_refresh
		mov	ah,0			;set mode
		mov	al,12h
		pushf
		call	cs:[save_int10]

;		
; * correct bug when program read cursor size and save it
; so we use emulate cursor size
;		
		mov	ax,0607h	;standard color cursor size	
		mov	_cursor_mode,ax

		mov	_crt_mode,COLOR_MODE_3
		;
		;	Clear video screen
		;
		call	clear_screen_thai

init_thai_text_vga_x:
		ret

init_thai_text_vga	endp


;============================================================================
;
;	SET_MODE
;	Input  : AL = CRT mode
;
set_mode_vga	proc	near
		push	bp			;Save BP reference
		push	ds

		call	dds_abs0
		assume	ds:abs0
		;
		;	Determine set thai or normal
		;
		and	al,7fh
		cmp	al,COLOR_MODE_3		;Check text mode
		jne	set_mode_vga_2

set_mode_vga_1:
		cmp	cs:init_thai_flag,THAI_VIDEO
		jne	set_mode_vga_2

		call	init_thai_text_vga
		jmp	set_mode_vga_3 		;go to enable crt

set_mode_vga_2:
		call	init_norm_vga
set_mode_vga_3:
set_mode_vga_x: ;
		;	Exit
		;
		mov	cs:init_thai_flag,NORMAL_VIDEO

		;
		;	Check Emulate tgaxface mode 8
		;
		test	cs:mode_option_2,EMTGA_MODE
		jz	set_mode_vga_x1
		cmp	cs:video_handle,HANDLE_3
		jne	set_mode_vga_x1

		call	dds_abs0
		assume	ds:abs0
		mov	_crt_mode,THAI_MODE_8

set_mode_vga_x1:
		pop	ds
		pop	bp
		ret

set_mode_vga	endp

char_load_vga	proc	near
		ret
char_load_vga	endp

alt_select_vga	proc	near
		ret
alt_select_vga	endp

;============================================================================
;
;	Turn off cursor :- Turn off real cursor
;
;
turnoff_cursor_vga	proc	near

		push	ax
		push	dx
		push	ds
		call	dds_abs0
		assume	ds:abs0

		mov	dx,_addr_6845
		mov	al,vga_cur_start
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		in	al,dx
		jmp	short $+2		;DELAY

		or	al,20h			;Set hide cursor bit
		out	dx,al

		pop	ds
		pop	dx
		pop	ax
		ret

turnoff_cursor_vga	endp

;============================================================================
;
;	Turn off screen :- Turn off screen display
;
turnoff_screen_vga	proc	near

		push	ax
		push	dx

		mov	ah,20h
		call	blank_screen

		pop	dx
		pop	ax
		ret

turnoff_screen_vga	endp


;============================================================================
;
;	Turn on screen :- Turn on screen display
;
turnon_screen_vga	proc	near

		push	ax
		push	dx

		mov	ah,00h
		call	blank_screen

		pop	dx
		pop	ax
		ret

turnon_screen_vga	endp


;============================================================================
;
;	Get real cursor position
;
;	input  : none
;	output : DX = cursor position
;		 AX = real offset (row*80 + col)
;
get_real_cursor_posn_vga	proc	near

		push	ds
		call	dds_abs0
		assume	ds:abs0

		mov	dx,_addr_6845
		mov	al,vga_cur_pos_high
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		in	al,dx
		jmp	short $+2		;DELAY
		mov	ah,al

		dec	dx
		mov	al,vga_cur_pos_low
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

;;
;; correct problem of real cursor after version 1.20
;; return actual read value
;;
;;		shl	ax,1
;;
		pop	ds
		ret

get_real_cursor_posn_vga	endp


;============================================================================
;
;	SET CURSOR POSITION :- Set cursor position in AX on screen
;
set_real_cursor_posn_vga	proc	near

		push	bp
		push	ds

		call	dds_abs0
		assume	ds:abs0
		call	position
		mov	cx,ax
		add	cx,_crt_start
		sar	cx,1
		call	set_cursor_posn_vga
		pop	ds
		pop	bp
		ret

set_real_cursor_posn_vga	endp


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
set_cursor_posn_vga	proc	near

		push	ax
		mov	ah,vga_cur_pos_high
		call	out_cx@ah
		pop	ax
		ret

set_cursor_posn_vga	endp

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
set_cursor_type_vga	proc	near

		push	ax
		mov	ah,vga_cur_start
		call	out_cx@ah
		pop	ax
		ret

set_cursor_type_vga	endp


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
set_crt_start_vga	proc	near

		push	ax
		mov	ah,vga_crt_start_high
		call	out_cx@ah
		pop	ax
		ret

set_crt_start_vga	endp

;============================================================================
;
;	Select video parameter
;
;	If DH = 1 then select Thai video parameter else select
;	normal(English) video parameter.
;
;============================================================================
select_video_parms_vga	proc	near
		ret
select_video_parms_vga	endp


;============================================================================
;
;	Select text display font
;
;	If DH = 1 then select Thai font else select English font
;
;============================================================================
select_font_vga	proc	near
		ret
select_font_vga	endp


;============================================================================
;
;	Change text display font
;
;	If DH = 1 then load Thai font else load english font
;
;============================================================================
change_font_vga	proc	near
		ret
change_font_vga	endp


;============================================================================
;
;	Change video mode
;
;	If DH = 1 then set Thai mode else set english mode
;
;============================================================================
change_video_vga	proc	near
		ret
change_video_vga	endp


;============================================================================
;
;	Change video page
;
;	If DH = 1 then set Thai mode else set english mode
;	AL = page number
;
;============================================================================
change_page_vga	proc	near
		ret
change_page_vga	endp

;============================================================================
;
;	Check text mode :- Check video mode weather or not text mode
;
;	input  : none
;	output : Zero flag set if it is text mode 80*25
;
check_text_mode_vga	proc	near
		cmp	al,al
		ret
check_text_mode_vga	endp


;============================================================================
;
;	Init Normal Screen :- Set current video display to normal text mode
;	retain BIOS cursor type,cursor position,crt start
;	input  : none
;
init_norm_screen_vga	proc	near
		ret
init_norm_screen_vga	endp

;============================================================================
;
;	Init Thai Screen :- Set current video display to Thai text mode
;	retain BIOS cursor type,cursor position,crt start
;	input  : none
;
init_thai_screen_vga	proc	near
		ret
init_thai_screen_vga	endp


;============================================================================
;
;	Correct CRT start :- Set CRT start offset to thai 25 page
;	input  : none
;	All register saved
;
correct_crt_start_vga	proc	near
		push	ax
		push	dx

		;
		;	Read before Set
		;
		mov	dx,VGA_CRT_CO_INDEX
		mov	al,vga_crt_start_high
		out	dx,al
		jmp	short $+2

		inc	dx
		in	al,dx
		jmp	short $+2
		dec	dx
		mov	ah,al

		mov	al,vga_crt_start_low
		out	dx,al
		jmp	short $+2

		inc	dx
		in	al,dx
		dec	dx
		cmp	ax,(CRT1_START_VGA/2)
		je	ccr_vga_x

		mov	al,vga_crt_start_high
		out	dx,al
		jmp	short $+2

		inc	dx
		mov	al,HIGH (CRT1_START_VGA/2)
		out	dx,al
		jmp	short $+2
		dec	dx

		mov	al,vga_crt_start_low
		out	dx,al
		jmp	short $+2

		inc	dx
		mov	al,LOW (CRT1_START_VGA/2)
		out	dx,al

ccr_vga_x:
		pop	dx
		pop	ax
		ret		

correct_crt_start_vga	endp


;============================================================================
;
;	INIT_THAI_GR_VGA :- Initialize VGA register to Thai Graphic mode
;
init_thai_gr_vga	proc	near
		ret
init_thai_gr_vga	endp

;============================================================================
;
;	Change screen mode
;
;	If DH = 1 then set Thai mode else set normal mode
;
;============================================================================
change_screen_vga	proc	near
		ret
change_screen_vga	endp

code	ends
end

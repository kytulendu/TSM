page	60,132
Title	V-EBIOS.ASM --- Video EGA BIOS 
;============================================================================
;
;
;	Program : V-EBIOS.ASM
;	Purpose : This module contains some modules of EGA BIOS
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: MAY 6, 1988
;	Last update	: July 14,1988
;
;
;	Tools		: MASM Version 5.1
;			: LINK Version 3.65
;
;
;	Compile Method	: MASM V-EBIOS;
;
;============================================================================

include tsm.inc
ifdef debug
include v-ebios.pub
endif

public	video_parms_ega
public	video_entry_table_ega
public	set_ctype_ega

extrn	save_int10			:DWORD
extrn	video_parms_ptr 		:DWORD
extrn	alpha_font_tbl_ptr		:DWORD
extrn	alpha_font_ptr			:DWORD
extrn	alpha_font_size 		:BYTE
extrn	alpha_font_tbl			:DWORD
extrn	save_alt_tbl_ptr		:DWORD
extrn	save_font8x14			:DWORD
extrn	font25_thai_buf1		:BYTE
extrn	font25_thai_buf2		:BYTE
extrn	font8x14_thai			:BYTE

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

extrn	clear_screen			:NEAR
extrn	clear_screen_thai		:NEAR
extrn	clear_disp_page			:NEAR
extrn	move_dword			:NEAR
extrn	out_cx@ah			:NEAR
extrn	position			:NEAR

extrn	dds_bios			:NEAR
extrn	dds_abs0			:NEAR
extrn	video_io			:NEAR
extrn	video_ret			:NEAR
extrn	init_refresh			:NEAR
extrn	set_cursor_type_rf		:NEAR
extrn	set_cursor_posn_rf		:NEAR

code		segment public para 'code'
		assume	cs:code,ds:code

video_entry_table_ega	label	word
		dw	set_mode_ega		
		dw	char_load_ega		
		dw	alt_select_ega		
		dw	turnoff_cursor_ega	
		dw	turnoff_screen_ega	
		dw	turnon_screen_ega	
		dw	get_real_cursor_posn_ega	
		dw	set_real_cursor_posn_ega	
		dw	set_cursor_posn_ega	
		dw	set_cursor_type_ega	
		dw	set_crt_start_ega	
		dw	select_video_parms_ega
		dw	select_font_ega
		dw	change_font_ega
		dw	change_video_ega
		dw	change_page_ega
		dw	check_text_mode_ega	
		dw	init_norm_screen_ega	
		dw	init_thai_screen_ega	
		dw	correct_crt_start_ega
		dw	change_screen_ega

page
;============================================================================
;
;	Define EGA CRT Controller Register Structure
;
ega_crt_ctrl_def	struc
ega_horz_total		db	?	;Horizontal Total
ega_horz_disp		db	?	;Horizontal Character Displayed
ega_horz_start_blank	db	?	;Start Horizontal Blinking
ega_horz_end_blank	db	?	;End Horizontal Blinking
ega_horz_start_retrace	db	?	;Start Horizontal Retrace Pulse
ega_horz_end_retrace	db	?	;End Horizontal Retrace Pulse
ega_vert_total		db	?	;Vertical Total
ega_overflow		db	?	;Overflow Bit
ega_preset_row_scan	db	?	;Preset Row Scan
ega_max_scan_line	db	?	;Maximum Scan Lines per character
ega_cur_start		db	?	;Cursor Start
ega_cur_end		db	?	;Cursor End
ega_crt_start_high	db	?	;Start of Screen High
ega_crt_start_low	db	?	;Start of Screen Low
ega_cur_pos_high	db	?	;Cursor Position High
ega_cur_pos_low 	db	?	;Cussor Position Low
ega_vert_start_retrace	db	?	;Start Vertical Retrace Pulse
ega_lpen_high		db	?	;Light Pen High
ega_vert_end_retrace	db	?	;End Vertical Retrace
ega_lpen_low		db	?	;Light Pen Low
ega_vert_disp		db	?	;Vertical Character Displayed
ega_offset		db	?	;Offset
ega_underline_loc	db	?	;Underline location
ega_vert_start_blank	db	?	;Start Vertical Blinking
ega_vert_end_blank	db	?	;End Vertical Blinking
ega_mode_ctrl		db	?	;Mode Control
ega_line_compare	db	?	;Line compare
ega_crt_ctrl_def	ends
EGA_CRT_CTRL_TOTAL	=	TYPE ega_crt_ctrl_def

;============================================================================
;
;	Define EGA Sequencer Register Structure
;
ega_seq_ctrl_def	struc
ega_reset		db	?	;Reset
ega_clock_mode		db	?	;Clocking mode
ega_map_mask		db	?	;Map mask
ega_char_map_select	db	?	;Character map select
ega_memory_mode 	db	?	;Memory mode
ega_seq_ctrl_def	ends
EGA_SEQ_CTRL_TOTAL	=	TYPE ega_seq_ctrl_def

;============================================================================
;
;	Define EGA Attribute Controller Register Structure
;
ega_attr_ctrl_def	struc
ega_palette		db 10h dup(?)	;Palette Register
ega_attr_mode_ctrl	db	?	;Attribute mode control
ega_overscan_color	db	?	;Overscan color
ega_color_plan_enable	db	?	;Color Plan enable
ega_horz_pel_panning	db	?	;Horizontal PEL panning
ega_color_select	db	?	;Color select
ega_attr_ctrl_def	ends
EGA_ATTR_CTRL_TOTAL	=	TYPE ega_attr_ctrl_def

;============================================================================
;
;	Define EGA Graphics Controller Register Structure
;
ega_graph_ctrl_def	struc
ega_set_reset		db	?	;Set & Reset
ega_enable_set_reset	db	?	;Enable Set & Reset
ega_color_compare	db	?	;Color Comapre
ega_data_rotate 	db	?	;Data Rotate
ega_read_map_select	db	?	;Read Map Select
ega_graph_mode		db	?	;Graphics Mode
ega_miscellaneous	db	?	;Miscellaneous
ega_color_do_not_care	db	?	;Color Don't Care
ega_bit_mask		db	?	;Bit Mask
ega_graph_ctrl_def	ends
EGA_GRAPH_CTRL_TOTAL	=	TYPE ega_graph_ctrl_def

;============================================================================
;
;	Define EGA Video Parameter Structure
;
ega_crtp_seq_ctrl_def		struc
ega_crtp_seq_clock_mode 	db	?	;Clocking mode
ega_crtp_seq_map_mask		db	?	;Map mask
ega_crtp_seq_char_map_select	db	?	;Character map select
ega_crtp_seq_memory_mode	db	?	;Memory mode
ega_crtp_seq_ctrl_def		ends
EGA_CRTP_SEQ_CTRL_TOTAL 	=	TYPE ega_crtp_seq_ctrl_def

ega_crtp_attr_ctrl_def		struc
ega_crtp_attr_palette		db 10h dup(?)	;Palette Register
ega_crtp_attr_attr_mode_ctrl	db	?	;Attribute mode control
ega_crtp_attr_overscan_color	db	?	;Overscan color
ega_crtp_attr_color_plan_enable db	?	;Color Plan enable
ega_crtp_attr_horz_pel_panning	db	?	;Horizontal PEL panning
ega_crtp_attr_ctrl_def		ends
EGA_CRTP_ATTR_CTRL_TOTAL	=	TYPE ega_crtp_attr_ctrl_def

ega_crtp_def		struc
ega_crtp_col		db	?	; 0 Column
ega_crtp_row		db	?	; 1 Row
ega_crtp_pels		db	?	; 2 Byte per char
ega_crtp_len		dw	?	; 3 Page length
					; 5 Sequencer Controller
ega_crtp_seq_ctrl	db	EGA_CRTP_SEQ_CTRL_TOTAL dup (?)
ega_crtp_misc_write	db	?	; 9 Miscellaneous Output write
					;0A CRT Controller
ega_crtp_crt_ctrl	db	EGA_CRT_CTRL_TOTAL dup (?)
					;23 Attribute Controller
ega_crtp_attr_ctrl	db	EGA_CRTP_ATTR_CTRL_TOTAL dup (?)
					;37 Graphics Controller
ega_crtp_graph_ctrl	db	EGA_GRAPH_CTRL_TOTAL dup (?)
ega_crtp_def		ends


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

page
;============================================================================
;
;	Define EGA Video Parameter Date Area
;
video_parms_ega label	byte
ega_video_parm_200_m0	label	byte
	db	28h,18h,8
	dw	0800h
	db	0bh,3,0,3
	db	23h
	db	37h,27h,2dh,37h,31h,15h,4,11h
	db	0,7,6,7,0,0,0,0
	db	0e1h,24h,0c7h,14h,8,0e0h,0f0h,0a3h,0ffh

	db	0,1,2,3,4,5,6,7
	db	10h,11h,12h,13h,14h,15h,16h,17h
	db	8,0,0fh,0
	db	0,0,0,0,0,10h,0eh,0,0ffh

ega_video_parm_200_m1	label	byte
	db	28h,18h,8
	dw	0800h
	db	0bh,3,0,3
	db	23h
	db	37h,27h,2dh,37h,31h,15h,4,11h
	db	0,7,6,7,0,0,0,0
	db	0e1h,24h,0c7h,14h,8,0e0h,0f0h,0a3h,0ffh

	db	0,1,2,3,4,5,6,7
	db	10h,11h,12h,13h,14h,15h,16h,17h
	db	8,0,0fh,0
	db	0,0,0,0,0,10h,0eh,0,0ffh

ega_video_parm_200_m2	label	byte
	db	50h,18h,8
	dw	1000h
	db	1,3,0,3
	db	23h
	db	70h,4fh,5ch,2fh,5fh,7,4,11h
	db	0,7,6,7,0,0,0,0
	db	0e1h,24h,0c7h,28h,8,0e0h,0f0h,0a3h,0ffh

	db	0,1,2,3,4,5,6,7
	db	10h,11h,12h,13h,14h,15h,16h,17h
	db	8,0,0fh,0
	db	0,0,0,0,0,10h,0eh,0,0ffh

ega_video_parm_200_m3	label	byte
	db	50h,18h,8
	dw	1000h
	db	1,3,0,3
	db	23h
	db	70h,4fh,5ch,2fh,5fh,7,4,11h
	db	0,7,6,7,0,0,0,0
	db	0e1h,24h,0c7h,28h,8,0e0h,0f0h,0a3h,0ffh

	db	0,1,2,3,4,5,6,7
	db	10h,11h,12h,13h,14h,15h,16h,17h
	db	8,0,0fh,0
	db	0,0,0,0,0,10h,0eh,0,0ffh

ega_video_parm_200_m4	label	byte
	db	28h,18h,8
	dw	4000h
	db	0bh,3,0,2
	db	23h
	db	37h,27h,2dh,37h,30h,14h,4,11h
	db	0,1,0,0,0,0,0,0
	db	0e1h,24h,0c7h,14h,0,0e0h,0f0h,0a2h,0ffh

	db	0,13h,15h,17h,2,4,6,7
	db	10h,11h,12h,13h,14h,15h,16h,17h
	db	1,0,3,0
	db	0,0,0,0,0,30h,0fh,0,0ffh

ega_video_parm_200_m5	label	byte
	db	28h,18h,8
	dw	4000h
	db	0bh,3,0,2
	db	23h
	db	37h,27h,2dh,37h,30h,14h,4,11h
	db	0,1,0,0,0,0,0,0
	db	0e1h,24h,0c7h,14h,0,0e0h,0f0h,0a2h,0ffh

	db	0,13h,15h,17h,2,4,6,7
	db	10h,11h,12h,13h,14h,15h,16h,17h
	db	1,0,3,0
	db	0,0,0,0,0,30h,0fh,0,0ffh

ega_video_parm_200_m6	label	byte
	db	50h,18h,8
	dw	4000h
	db	1,1,0,6
	db	23h
	db	70h,4fh,59h,2dh,5eh,6,4,11h
	db	0,1,0,0,0,0,0,0
	db	0e0h,23h,0c7h,28h,0,0dfh,0efh,0c2h,0ffh

	db	0,17h,17h,17h,17h,17h,17h,17h
	db	17h,17h,17h,17h,17h,17h,17h,17h
	db	1,0,1,0
	db	0,0,0,0,0,0,0dh,0,0ffh

ega_video_parm_350_m7	label	byte
	db	50h,18h,0eh
	dw	1000h
	db	0,3,0,3
	db	0a6h
	db	60h,4fh,56h,3ah,51h,60h,70h,1fh
	db	0,0dh,0bh,0ch,0,0,0,0
	db	5eh,2eh,5dh,28h,0dh,5eh,6eh,0a3h,0ffh

	db	0,8,8,8,8,8,8,8
	db	10h,18h,18h,18h,18h,18h,18h,18h
	db	0eh,0,0fh,8
	db	0,0,0,0,0,10h,0ah,0,0ffh

ega_video_parm_200_m8	label	byte
	db	28h,18h,8
	dw	4000h
	db	0,0,0,3
	db	23h
	db	37h,27h,2dh,37h,31h,15h,4,11h
	db	0,7,6,7,0,0,0,0
	db	0e1h,24h,0c7h,14h,8,0e0h,0f0h,0a3h,0ffh

	db	0,1,2,3,4,5,6,7
	db	10h,11h,12h,13h,14h,15h,16h,17h
	db	8,0,0fh,0
	db	0,0,0,0,0,10h,0eh,0,0ffh

ega_video_parm_200_m9	label	byte
	db	28h,18h,8
	dw	4000h
	db	0,0,0,3
	db	23h
	db	37h,27h,2dh,37h,31h,15h,4,11h
	db	0,7,6,7,0,0,0,0
	db	0e1h,24h,0c7h,14h,8,0e0h,0f0h,0a3h,0ffh

	db	0,1,2,3,4,5,6,7
	db	10h,11h,12h,13h,14h,15h,16h,17h
	db	8,0,0fh,0
	db	0,0,0,0,0,10h,0eh,0,0ffh

ega_video_parm_200_m0a	label	byte
	db	28h,18h,8
	dw	4000h
	db	0,0,0,3
	db	23h
	db	37h,27h,2dh,37h,31h,15h,4,11h
	db	0,7,6,7,0,0,0,0
	db	0e1h,24h,0c7h,14h,8,0e0h,0f0h,0a3h,0ffh

	db	0,1,2,3,4,5,6,7
	db	10h,11h,12h,13h,14h,15h,16h,17h
	db	8,0,0fh,0
	db	0,0,0,0,0,10h,0eh,0,0ffh

ega_video_parm_200_m0b	label	byte
	db	50h,18h,8
	dw	1000h
	db	1,4,0,7
	db	23h
	db	70h,4fh,5ch,2fh,5fh,7,4,11h
	db	0,7,6,7,0,0,0,0
	db	0e1h,24h,0c7h,28h,8,0e0h,0f0h,0a3h,0ffh

	db	0,0,0,0,0,0,0,0
	db	0,0,0,0,0,0,0,0
	db	0,0,0fh,0
	db	0,0,0,0,0,0,4,0,0ffh

ega_video_parm_350_m0c	label	byte
	db	50h,18h,0eh
	dw	1000h
	db	0,4,0,7
	db	0a6h
	db	60h,4fh,56h,3ah,51h,60h,70h,1fh
	db	0,0dh,0bh,0ch,0,0,0,0
	db	5eh,2eh,5dh,28h,0dh,5eh,6eh,0a3h,0ffh

	db	0,0,0,0,0,0,0,0
	db	0,0,0,0,0,0,0,0
	db	0eh,0,0fh,8
	db	0,0,0,0,0,0,4,0,0ffh

ega_video_parm_200_m0d	label	byte
	db	28h,18h,8
	dw	2000h
	db	0bh,0fh,0,6
	db	23h
	db	37h,27h,2dh,37h,30h,14h,4,11h
	db	0,0,0,0,0,0,0,0
	db	0e1h,24h,0c7h,14h,0,0e0h,0f0h,0e3h,0ffh

	db	0,1,2,3,4,5,6,7
	db	10h,11h,12h,13h,14h,15h,16h,17h
	db	1,0,0fh,0
	db	0,0,0,0,0,0,5,0fh,0ffh

ega_video_parm_200_m0e	label	byte
	db	50h,18h,8
	dw	4000h
	db	1,0fh,0,6
	db	23h
	db	70h,4fh,59h,2dh,5eh,6,4,11h
	db	0,0,0,0,0,0,0,0
	db	0e0h,23h,0c7h,28h,0,0dfh,0efh,0e3h,0ffh

	db	0,1,2,3,4,5,6,7
	db	10h,11h,12h,13h,14h,15h,16h,17h
	db	1,0,0fh,0
	db	0,0,0,0,0,0,5,0fh,0ffh

ega_video_parm_350_m0f	label	byte
	db	50h,18h,0eh
	dw	8000h
	db	5,0fh,0,0
	db	0a2h
	db	60h,4fh,56h,1ah,50h,0e0h,70h,1fh

	db	0,0,0,0,0,0,0,0
	db	5eh,2eh,5dh,14h,0dh,5eh,6eh,8bh,0ffh

	db	0,8,0,0,18h,18h,0,0
	db	0,8,0,0,0,18h,0,0
	db	0bh,0,5,0
	db	0,0,0,0,0,10h,7,0fh,0ffh

ega_video_parm_350_m10	label	byte
	db	50h,18h,0eh
	dw	8000h
	db	5,0fh,0,0
	db	0a7h
	db	5bh,4fh,53h,17h,50h,0bah,6ch,1fh

	db	0,0,0,0,0,0,0,0
	db	5eh,2bh,5dh,14h,0fh,5fh,0ah,8bh,0ffh

	db	0,1,0,0,4,7,0,0
	db	0,1,0,0,4,7,0,0
	db	1,0,5,0
	db	0,0,0,0,0,10h,7,0fh,0ffh

ega_video_parm_350_m0f_16	label	byte
	db	50h,18h,0eh
	dw	8000h
	db	1,0fh,0,6
	db	0a2h
	db	60h,4fh,56h,3ah,50h,60h,70h,1fh
	db	0,0,0,0,0,0,0,0
	db	5eh,2eh,5dh,28h,0dh,5eh,6eh,0e3h,0ffh

	db	0,8,0,0,18h,18h,0,0
	db	0,8,0,0,0,18h,0,0
	db	0bh,0,5,0
	db	0,0,0,0,0,0,5,0fh,0ffh

THAI_GRAPHIC_BASE_EGA	= $-offset video_parms_ega
ega_video_parm_350_m10_16	label	byte
	db	50h,18h,0eh
	dw	8000h
	db	1,0fh,0,6
	db	0a7h
	db	5bh,4fh,53h,37h,52h,0,6ch,1fh
	db	0,0,0,0,0,0,0,0
	db	5eh,2bh,5dh,28h,0fh,5fh,0ah,0e3h,0ffh

	db	0,1,2,3,4,5,14h,7
	db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
	db	1,0,0fh,0
	db	0,0,0,0,0,0,5,0fh,0ffh

ega_video_parm_350_m0	label	byte
	db	28h,18h,0eh
	dw	0800h
	db	0bh,3,0,3
	db	0a7h
	db	2dh,27h,2bh,2dh,28h,6dh,6ch,1fh
	db	0,0dh,6,7,0,0,0,0
	db	5eh,2bh,5dh,14h,0fh,5eh,0ah,0a3h,0ffh

	db	0,1,2,3,4,5,14h,7
	db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
	db	8,0,0fh,0
	db	0,0,0,0,0,10h,0eh,0,0ffh

ega_video_parm_350_m1	label	byte
	db	28h,18h,0eh
	dw	0800h
	db	0bh,3,0,3
	db	0a7h
	db	2dh,27h,2bh,2dh,28h,6dh,6ch,1fh
	db	0,0dh,6,7,0,0,0,0
	db	5eh,2bh,5dh,14h,0fh,5eh,0ah,0a3h,0ffh

	db	0,1,2,3,4,5,14h,7
	db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
	db	8,0,0fh,0
	db	0,0,0,0,0,10h,0eh,0,0ffh

ega_video_parm_350_m2	label	byte
	db	50h,18h,0eh
	dw	1000h
	db	1,3,0,3
	db	0a7h
	db	5bh,4fh,53h,37h,51h,5bh,6ch,1fh
	db	0,0dh,6,7,0,0,0,0
	db	5eh,2bh,5dh,28h,0fh,5eh,0ah,0a3h,0ffh

	db	0,1,2,3,4,5,14h,7
	db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
	db	8,0,0fh,0
	db	0,0,0,0,0,10h,0eh,0,0ffh

DIRQ2		=	20h		;Disable IRQ 2 for Other VGA Compatible
THAI_COLOR_BASE_EGA	= $-offset video_parms_ega
thai_ega_video_color_parm	label	byte
	db	50h,18h,0eh
	dw	1000h
		     
	db	1h	;clocking mode- 9 dot clock	
	db	3h	;map mask- enable map 0 & 1	
	db	0h	;character map select- block 0	
	db	3h	;memory mode-even addr=map0&2	
	
	db 	0a7h	;miscellaneous			

	db	05bh	; horizontal total	  
	db	04fh  	; horiznontal display end 
	db	053h  	; start horizontal blank  
	db	037h  	; end horizontal blank	  
	db	051h  	; start hor. retrace	  
	db	05bh  	; end hor. retrace	  
	db  	vtd_e+20; vertical total	  
	db	01fh  	; overflow		  
	db	0h    	; preset row scan	  
	db	3h  	; max scan line		  
	db	6h   	; cursor start		  
	db	7h   	; cursor end		  
	db	HIGH (CRT1_START_EGA/2)	; start address high	  
	db	LOW  (CRT1_START_EGA/2)	; start address low	  
	db	0h    	; cursor location high	  
	db	0h    	; cursor location low	  
vtd_e	=	low(400-257)
vtr_s	=	vtd_e+2
vtb_s	=	vtd_e+1
	db	vtr_s	; vertical retrace start  
	db 20h or ((vtr_s+6)and 0fh)	; vertical retrace end
	db	vtd_e	; vertical display end	       
	db	028h  	; offset		       
	db	010h  	; underline location	       
	db	vtb_s	; start vertical blank	       
	db 	(vtb_s+1)and 1fh	; end vertical blank
	db	0a3h 	; mode control		       
	db	0ffh 	; line compare		       
		     
	db	0,1h,2h,3h,4h,5h,3eh,7h
	db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh

	db	8h,0,0fh,0
	db	0,0,0,0,0,10h,0eh,0,0ffh	       

LENGTH_THAI_COLOR_BASE_EGA	= $-offset thai_ega_video_color_parm

ega_gr_80x30_lc800_h16	label	byte
	db	50h,1dh,10h
	dw	0c800h
	db	1,0fh,0,6
	db	0abh
	db	66h,4fh,53h,3dh,55h,1fh,0fah,1fh

	db	0,0,0,0,0,0,0,0
	db	0e1h,29h,0dfh,28h,0fh,0e0h,1ah,0e3h,0ffh

	db	0,1,2,3,4,5,14h,7
	db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
	db	1,0,0fh,0
	db	0,0,0,0,0,0,5,0fh,0ffh

ega_al_80x30_l1400_h16	label	byte
	db	50h,1dh,10h
	dw	1400h
	db	1,3,0,3
	db	0abh
	db	66h,4fh,53h,3dh,55h,3fh,0fah,1fh

	db	0,0fh,6,7,0,0,0,0
	db	0e1h,29h,0dfh,28h,10h,0e0h,1ah,0a3h,0ffh

	db	0,1,2,3,4,5,14h,7
	db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
	db	8,0,0fh,0
	db	0,0,0,0,0,10h,0eh,0,0ffh

ega_gr_80x25_lc800_h16	label	byte
	db	50h,18h,10h
	dw	0c800h
	db	1,0fh,0,6
	db	0afh
	db	6ah,4fh,58h,3ch,56h,21h,0fah,1fh

	db	0,0,0,0,0,0,0,0
	db	0c2h,29h,8fh,28h,0fh,90h,1ah,0e3h,0ffh

	db	0,1,2,3,4,5,14h,7
	db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
	db	1,0,0fh,0
	db	0,0,0,0,0,0,5,0fh,0ffh

ega_al_80x25_l1400_h16	label	byte
	db	50h,18h,10h
	dw	1400h
	db	1,3,0,3
	db	0afh
	db	6ah,4fh,58h,3ch,56h,5eh,0fah,1fh

	db	0,0fh,6,7,0,0,0,0
	db	0c2h,29h,8fh,28h,10h,90h,1ah,0a3h,0ffh

	db	0,1,2,3,4,5,14h,7
	db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
	db	8,0,0fh,0
	db	0,0,0,0,0,10h,0eh,0,0ffh

ega_al_132x43_l2000_h8	label	byte
	db	84h,2ah,8
	dw	2000h
	db	1,3,0,3
	db	0afh
	db	9ah,83h,88h,2ch,86h,74h,69h,1fh
	db	0,7,6,7,0,0,0,0
	db	5ch,6,57h,42h,8,5ch,7,0a3h,0ffh
	db	0,1,2,3,4,5,6,7
	db	10h,11h,12h,13h,14h,15h,16h,17h
	db	8,0,0fh,0
	db	0,0,0,0,0,10h,0eh,0,0ffh

ega_al_132x25_l2000_h14 label	byte
	db	84h,18h,0eh
	dw	2000h
	db	1,3,0,3
	db	0afh
	db	9ah,83h,88h,2ch,86h,74h,69h,1fh
	db	0,0dh,6,7,0,0,0,0
	db	5eh,6,5dh,42h,0dh,5eh,9,0a3h,0ffh

	db	0,1,2,3,4,5,6,7
	db	10h,11h,12h,13h,14h,15h,16h,17h
	db	8,0,0fh,0
	db	0,0,0,0,0,10h,0eh,0,0ffh

ega_xx_132x43_l2000_h8	label	byte
	db	84h,2ah,8
	dw	2000h
	db	0,3,0,3
	db	0aeh
	db	0a0h,83h,88h,2ch,86h,5eh,6eh,1fh

	db	0,7,6,7,0,0,0,0
	db	58h,8,57h,42h,7,58h,4,0a3h,0ffh
	db	0,8,8,8,8,8,8,8
	db	10h,18h,18h,18h,18h,18h,18h,18h
	db	0eh,0,0fh,8
	db	0,0,0,0,0,10h,0ah,0,0ffh

ega_xx_132x43_l2000_h14 label	byte
	db	84h,18h,0eh
	dw	2000h
	db	0,3,0,3
	db	0aeh
	db	0a0h,83h,88h,2ch,86h,5eh,6eh,1fh

	db	0,0dh,6,7,0,0,0,0
	db	5dh,1ch,5dh,42h,0dh,5dh,9,0a3h,0ffh

	db	0,8,8,8,8,8,8,8
	db	10h,18h,18h,18h,18h,18h,18h,18h
	db	0eh,0,0fh,8
	db	0,0,0,0,0,10h,0ah,0,0ffh

ega_video_parm_350_m3	label	byte
	db	50h,18h,0eh
	dw	1000h
	db	1,3,0,3
	db	0a7h
	db	5bh,4fh,53h,37h,51h,5bh,6ch,1fh
	db	0,0dh,6,7,0,0,0,0
	db	5eh,2bh,5dh,28h,0fh,5eh,0ah,0a3h,0ffh

	db	0,1,2,3,4,5,14h,7
	db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
	db	8,0,0fh,0
	db	0,0,0,0,0,10h,0eh,0,0ffh

;=========================================================
;	CRT PARMS. for Thai Graphic EGA (640 x 400)
;
thai_ega_video_parm_400_m10	label	byte
	db	50h,18h,0eh
	dw	8000h
	db	1,0fh,0,6
	db	0a7h
	db	5bh,4fh,53h,37h,52h,0,155,1fh
	db	0,0,0,0,0,0,0,0
	db	144,28h,143,28h,0fh,144,03h,0e3h,0ffh

	db	0,1,2,3,4,5,14h,7
	db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
	db	1,0,0fh,0
	db	0,0,0,0,0,0,5,0fh,0ffh

;=========================================================
crt_mode_set_tbl_ega	label	byte
		db	2ch
		db	28h
		db	2dh
		db	29h
		db	2ah
		db	2eh
		db	1eh
		db	29h


;=========================================================
; * After TSM 1.20 August no longer support EGA PLUS
;	CRT PARMS. for Thai EGA PLUS (640 x 480)
;
;thai_egap_video_color_parm	label	byte
;	db	50h,18h,0eh
;	dw	1000h
;		     
;	db	1h	;clocking mode- 9 dot clock	
;	db	3h	;map mask- enable map 0 & 1	
;	db	0h	;character map select- block 0	
;	db	3h	;memory mode-even addr=map0&2	
;	
;	db 	0abh	;miscellaneous			
;
;p_vtd_e	=	low(500-257)
;p_vtr_s	=	p_vtd_e+1
;p_vtb_s	=	p_vtd_e+1
;	db	066h	; horizontal total	  
;	db	04fh  	; horiznontal display end 
;	db	053h  	; start horizontal blank  
;	db	03dh  	; end horizontal blank	  
;	db	055h  	; start hor. retrace	  
;	db	03fh  	; end hor. retrace	  
;	db  	0fdh ;LOW(508-257); vertical total	  
;	db	01fh  	; overflow		  
;	db	0h    	; preset row scan	  
;	db	3h  	; max scan line		  
;	db	6h   	; cursor start		  
;	db	7h   	; cursor end		  
;	db	010h   	; start address high	  
;	db	0h    	; start address low	  
;	db	0h    	; cursor location high	  
;	db	0h    	; cursor location low	  
;	db	p_vtr_s	; vertical retrace start  
;	db 20h or ((p_vtr_s+6)and 0fh)	; vertical retrace end
;	db	p_vtd_e	; vertical display end	       
;	db	028h  	; offset		       
;	db	010h  	; underline location	       
;	db	p_vtb_s	; start vertical blank	       
;	db (p_vtb_s+1)and 1fh	; end vertical blank
;	db	0a3h 	; mode control		       
;	db	0ffh 	; line compare		       
;		     
;	db	0,1h,2h,3h,4h,5h,3eh,7h
;	db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
;
;	db	8h,0,0fh,0
;	db	0,0,0,0,0,10h,0eh,0,0ffh	       
;
;============================================================================
; * After TSM 1.20 August no longer support EGA PLUS
;	INIT_EGA_PLUS
;	Input  : None
;
;init_ega_plus	proc	near
;		push	ds
;		push	es
;
;		mov	ax,cs
;		mov	ds,ax
;		mov	es,ax
;		assume	ds:code,es:code
;		mov	si,offset thai_egap_video_color_parm
;		mov	di,offset thai_ega_video_color_parm
;		mov	cx,LENGTH_THAI_COLOR_BASE_EGA
;		cld
;		rep	movsb
;
;		pop	es
;		pop	ds
;		ret
;
;init_ega_plus	endp
;

;============================================================================
;
;	SET_MODE
;	Input  : AL = CRT mode
;
set_mode_ega	proc	near
		push	bp			;Save BP reference
		push	ds

		call	dds_abs0
		assume	ds:abs0

		push	ax
		and	al,7fh
		cmp	al,COLOR_MODE_10	;Is it extended mode
		pop	ax
		jbe	set_mode_ega_0		;mode OK.

		;
		;	Recall video parameter before call old EGA BIOS
		;		
		push	ax
		mov	dh,ENGLISH_FONT
		call	select_font_ega
		mov	dh,NORMAL_VIDEO
		call	select_video_parms_ega
		pop	ax

		pushf
		call	cs:[save_int10] 	;Use BIOS set mode
		jmp	set_mode_ega_xx		;exit

set_mode_ega_0:	;
		;	Set up font 8x8
		;
		les	bx,dword ptr cs:[active_font8x8]
		cli
		mov	word ptr [int43_ptr],bx
		mov	word ptr [int43_ptr]+2,es
		sti

		and	_info,NOT (WAIT_WRITE+EGA_NOT_ACTIVE) 

		push	ax			;save crt mode select
		test	_info,MONO_ATTACHED 
		jz	set_mode_ega_2		;jump to test color mode

		;
		;	Monochrome monitor attach to EGA
		;
		mov	ax,word ptr _equip_flag
		and	al,30h
		cmp	al,MONO_CRT 
		jz	set_mode_ega_3		;jump to set mono mode

		;
		;	Use old int. if user wants to set color mode
		;
		mov	_rows,18h
		mov	_points,8
		pop	ax
		or	_info,EGA_NOT_ACTIVE

		cmp	al,COLOR_MODE_1
		jbe	set_mode_ega_1
		cmp	al,COLOR_MODE_4
		jnb	set_mode_ega_1
		or	_info,WAIT_WRITE

set_mode_ega_1:
		int	42h
		jmp	set_mode_ega_xx		;exit

set_mode_ega_2:	;
		;	Color monitor attatch to EGA
		;
		mov	ax,word ptr _equip_flag
		and	al,30h
		cmp	al,MONO_CRT
		jnz	set_mode_ega_5		;jump to set color mode

		;
		;	Use old int. if user wants to set mono mode
		;
		mov	_rows,18h
		mov	_points,14
		pop	ax
		int	42h
		mov	_cursor_mode,0B0CH

		or	_info,EGA_NOT_ACTIVE
		jmp	set_mode_ega_xx		;exit

set_mode_ega_3:	;
		;	Now EGA BIOS can support
		;	request set mono mode
		;
		pop	ax			;recall crt mode
		push	ax
		mov	dh,HIGH EGA_CRT_MONO_INDEX
		and	al,NOT_CLEAR_CRT
		and	_info,7fh
		or	_info,al
		pop	ax
		and	al,7fh
		cmp	al,COLOR_MODE_F
		jz	set_mode_ega_4
		mov	al,MONOCHROME

set_mode_ega_4:
		mov	_crt_mode,al
		mov	dl,LOW EGA_CRT_MONO_INDEX
		mov	_addr_6845,dx
		jmp	set_mode_ega_6

set_mode_ega_5:	;
		;	Now EGA BIOS can support
		;	request set color mode
		;
		pop	ax
		push	ax
		mov	dh,HIGH EGA_CRT_CO_INDEX
		and	al,NOT_CLEAR_CRT
		and	_info,7fh
		or	_info,al
		pop	ax
		and	al,7fh
		mov	_crt_mode,al
		mov	dl,LOW EGA_CRT_CO_INDEX
		mov	_addr_6845,dx

set_mode_ega_6:	;
		;	Set up BIOS data for mono & color mode
		;
		mov	_crt_start,0
		mov	_active_page,0
		mov	cx,8
		mov	di,offset _cursor_posn
		push	ds
		pop	es
		sub	ax,ax
		repz	stosw

		call	make_base_ega
		mov	cs:current_crt_parm,cx

		mov	al,es:[bx].ega_crtp_col 
		sub	ah,ah
		mov	_crt_cols,ax
		mov	al,es:[bx].ega_crtp_row 
		mov	_rows,al
		mov	al,es:[bx].ega_crtp_pels 
		sub	ah,ah
		mov	_points,ax
		mov	ax,es:[bx].ega_crtp_len 
		mov	_crt_len,ax

		sub	bx,bx			;block 0
		mov	al,1			;load font 8x14
		mov	ah,_crt_mode
		cmp	ah,MONOCHROME
		jz	set_mode_ega_7

		cmp	ah,COLOR_MODE_3
		ja	set_mode_ega_10

		call	check_mode_ega
		jb	set_mode_ega_6a
		mov	al,2			;load font 8x8
		jmp	set_mode_ega_7

set_mode_ega_6a:;
		;	Test set Thai color mode
		;
		cmp	cs:current_crt_parm,THAI_COLOR_BASE_EGA
		jne	set_mode_ega_7		;set normal

		
		cmp	cs:init_thai_flag,THAI_VIDEO
		jne	set_mode_ega_7		;set normal

		call	init_thai_text_ega
		jmp	set_mode_ega_19 	;go to set cursor

set_mode_ega_7:
		call	init_refresh		;also init
		call	font_load_ega		;bl = block to load
		call	dds_abs0
		assume	ds:abs0
		
		mov	ah,_crt_mode
		cmp	ah,MONOCHROME
		jz	set_mode_ega_8		;Load mono font
		jmp	set_mode_ega_10

set_mode_ega_8:	;
		;	Load mono font
		;
		les	bp,dword ptr cs:[active_font9x14]
		mov	bh,14
		mov	bl,00

set_mode_ega_9:
		mov	dx,es:[bp]
		or	dx,dx
		jz	set_mode_ega_10
		mov	cx,1
		inc	bp
		push	es
		call	load_ram_font_ega
		pop	es
		add	bp,14
		jmp	set_mode_ega_9

set_mode_ega_10:;
		;	Test set Thai graphic mode
		;
		cmp	cs:current_crt_parm,THAI_GRAPHIC_BASE_EGA
		jne	set_mode_ega_10a	;set normal

		cmp	cs:video_handle,HANDLE_4
		jne	set_mode_ega_10a	;set normal

		cmp	cs:init_thai_flag,THAI_VIDEO
		jne	set_mode_ega_10a	;set normal

		mov	bx,cs
		mov	es,bx
		mov	bx,offset thai_ega_video_parm_400_m10
		call	init_ega
		jmp	set_mode_ega_10b

set_mode_ega_10a:;
		;	Set mode again
		;
		call	set_regs_ega		;ah = crt_mode
set_mode_ega_10b:;
		call	clear_screen
		call	sub_pal_on

		call	dds_abs0
		assume	ds:abs0

		cmp	_crt_mode,COLOR_MODE_F
		jb	set_mode_ega_11

		push	es
		push	bx
		les	bx,dword ptr cs:[active_font8x14]
		cli
		mov	word ptr [int43_ptr],bx
		mov	word ptr [int43_ptr]+2,es
		sti
		pop	bx
		pop	es

set_mode_ega_11:
		cmp	_crt_mode,MONOCHROME
		ja	set_mode_ega_12
		jz	set_mode_ega_16
		cmp	_crt_mode,COLOR_MODE_3
		jbe	set_mode_ega_16

set_mode_ega_12:
		les	bx,dword ptr _alt_tbl_ptr 
		les	bx,dword ptr es:[bx].video_graph_ptr_1 
		mov	ax,es
		or	ax,bx
		jz	set_mode_ega_15
		mov	si,graph_byte_of_mode_1 

set_mode_ega_13:
		mov	al,es:[bx+si]
		cmp	al,0ffh
		jz	set_mode_ega_19
		cmp	al,_crt_mode
		jz	set_mode_ega_14
		inc	si
		jmp	set_mode_ega_13

set_mode_ega_14:
		cli
		mov	al,es:[bx].graph_display_row_1 
		dec	al
		mov	_rows,al
		mov	ax,es:[bx].graph_byte_per_char_1
		mov	_points,ax
		mov	ax,word ptr es:[bx].graph_font_ptr_1 
		mov	word ptr [int43_ptr],ax 
		mov	ax,word ptr es:[bx].graph_font_ptr_1+2 
		mov	word ptr [int43_ptr]+2,ax 
		sti

set_mode_ega_15:
		jmp	set_mode_ega_19

set_mode_ega_16:
		les	bx,dword ptr _alt_tbl_ptr 
		les	bx,dword ptr es:[bx].video_alpha_ptr_1 
		mov	ax,es
		or	ax,bx
		jz	set_mode_ega_19
		mov	si,alpha_byte_of_mode_1 

set_mode_ega_17:
		mov	al,es:[bx+si]
		cmp	al,0ffh
		jz	set_mode_ega_19
		cmp	al,_crt_mode
		jz	set_mode_ega_18
		inc	si
		jmp	set_mode_ega_17

set_mode_ega_18:
		push	bp
		push	es 
		push	bx 
		mov	ah,es:[bx].alpha_byte_per_char_1 
		mov	al,es:[bx].alpha_block_to_load_1 
		mov	cx,es:[bx].alpha_count_to_store_1 
		mov	dx,es:[bx].alpha_char_offset_1 
		les	bp,dword ptr es:[bx].alpha_font_ptr_1 
		mov	bx,ax 
		mov	ax,1110h
		int	10h
		pop	bx
		pop	es
		pop	bp

		mov	al,es:[bx].alpha_display_row_1 
		cmp	al,0ffh
		jz	set_mode_ega_19
		dec	al
		mov	_rows,al

set_mode_ega_19:
		call	dds_abs0
		assume	ds:abs0
		cmp	_crt_mode,MONOCHROME
		ja	set_mode_ega_21

		mov	bx,offset crt_mode_set_tbl_ega
		mov	al,_crt_mode
		sub	ah,ah
		add	bx,ax
		mov	al,cs:[bx]
		mov	_crt_mode_set,al
		mov	al,30h
		cmp	_crt_mode,COLOR_MODE_6
		jnz	set_mode_ega_20
		mov	al,3fh

set_mode_ega_20:
		mov	_crt_palette,al

set_mode_ega_21:
		mov	cx,_cursor_mode
		call	set_ctype_ega

set_mode_ega_x: ;
		;	Exit from EGA set mode
		;
		;	Check Emulate tgaxface mode 8
		;
		test	cs:mode_option_2,EMTGA_MODE
		jz	set_mode_ega_x1			;No
		cmp	cs:video_handle,HANDLE_3
		jne	set_mode_ega_x1		     	;No

		call	dds_abs0
		assume	ds:abs0
		mov	_crt_mode,THAI_MODE_8
		jmp	set_mode_ega_x1

set_mode_ega_xx:;
		;	Exit from EGA set mode with EGA BIOA not active
		;
		mov	cs:current_crt_parm,0
set_mode_ega_x1:
		mov	cs:init_thai_flag,NORMAL_VIDEO
		pop	ds
		pop	bp
		ret

set_mode_ega	endp

;
;	This routine is used to currect bug of EGA BIOS
;	by trap & replace int 10h function 1
;
set_ctype_ega	proc	near
		push	bp
		push	ds

		call	dds_abs0
		assume	ds:abs0

		test	ch,20h			;call to blank cursor ?
		jz	set_ctype_ega_1		
		jmp	set_ctype_ega_pass	;yes, then pass to BIOS

set_ctype_ega_1:
		test	[_info],8		;make sure EGA active		
		jz	set_ctype_ega_2		
		jmp	set_ctype_ega_pass	;exit if it's not

set_ctype_ega_2:
		test	[_info],1		;emulation bit set ?
		jz	set_ctype_ega_3		
		jmp	set_ctype_ega_pass  	;yes, then exit

set_ctype_ega_3:;
		;	Determine whether or not this call was intened
		;	for a EGA
		;
		cmp	cl,7			;CGA-type cursor ?
		ja	set_ctype_ega_set	;No, then don't alter value
		or	cl,cl			;EGA ending line?
		je	set_ctype_ega_set	;No, then don't alter value

		;
		;	Scale the starting and ending scan lines
		;
		mov	bx,cx			;save cursor in BX
		mov	cx,[_points]
				
		mov	al,cl			;return points in CX
		dec	al			;determine the last scan line
		sub	al,bl			;calculate adjustment value
		
		or	bh,bh			;adjust starting scan line?
		je	end_line		;not if it's zero
		add	bh,al			;adjust starting scan line
end_line:	add	bl,al			;adjust ending scan line

		cmp	bx,0C0Dh		;Normal EGA underline cursor?
		jne	skip			
		mov	bx,0B0Ch		;yes, then raise it a line

skip:		inc	bl			;adjust ending for EGA
		cmp	bl,cl			;wrap around if necessary
		jne	nowrap
		xor	bl,bl

nowrap:		or	bx,bx			;full height cursor ?
		jne	notfull
		mov	bl,1Eh			;adjust for full height

notfull:	mov	cx,bx			;copy cursor to CX
		
set_ctype_ega_set:
		;	Set cursor and exit
		;	
		mov	[_cursor_mode],cx
		call	set_cursor_type_ega

		pop	ds
		pop	bp
		ret		

set_ctype_ega_pass:
		jmp	set_ctype_ega_set

set_ctype_ega	endp


out_dx_delay	proc	near
		out	dx,al
		ret
out_dx_delay	endp

out_dx_ega	proc	near
	 	xchg	al,ah
		call	out_dx_delay
		inc	dx
		xchg	al,ah
		call	out_dx_delay
		dec	dx
		ret
out_dx_ega	endp

;============================================================================
;
;	What Base EGA :- Get video status port address
;	Input  : None
;
;	Return : DX = status port address
;
what_base_ega	proc	near
		push	ds
		call	dds_abs0
		assume	ds:abs0

		mov	dx,_addr_6845
		and	dl,0f0h
		or	dl,0ah
		pop	ds
		ret
what_base_ega	endp

set_base_ega	proc	near
		call	dds_abs0
		assume	ds:abs0
		les	bx,dword ptr _alt_tbl_ptr
		les	bx,dword ptr es:[bx]
		ret
set_base_ega	endp

;============================================================================
;
;	Check mode EGA:- Check can we support 640x350 on 640x200 mode
;	Input  : None
;
;	Return : Carry flag set if EGA Hires. OK
;
check_mode_ega	proc	near
		push	ax
		push	ds
		call	dds_abs0
		assume	ds:abs0
		mov	al,_info_3
		pop	ds
		and	al,0fh
		cmp	al,3			;EGA Hires. as secondary
		jz	check_mode_ega_1
		cmp	al,9		  	;EGA Hires. as primary
		jz	check_mode_ega_1
		pop	ax
		clc
		ret

check_mode_ega_1:
		pop	ax
		stc
		ret

check_mode_ega	endp

;============================================================================
;
;	Make Base :- Find proper video parameter
;	Input  : None
;
;	Return : BX = True offset to Video parms. pointer
;		 CX = Bios offset (extend from original)
;
make_base_ega	proc	near
		push	dx
		call	set_base_ega
		push	bx		;save old offset

		assume	ds:abs0
		mov	ah,_crt_mode
		test	_info,60h
		jz	make_base_ega_2

		cmp	ah,COLOR_MODE_F
		jnz	make_base_ega_1
		add	bx,0440h
		jmp	make_base_ega_6

make_base_ega_1:
		cmp	ah,COLOR_MODE_10
		jnz	make_base_ega_2

		add	bx,0480h
		jmp	make_base_ega_6

make_base_ega_2:
		cmp	ah,COLOR_MODE_3
		ja	make_base_ega_4
		mov	al,_info_3
		and	al,0fh
		cmp	al,3
		jz	make_base_ega_3
		cmp	al,9
		jz	make_base_ega_3
		jmp	make_base_ega_4

make_base_ega_3:
		add	bx,04c0h

make_base_ega_4:
		mov	cl,ah		;crt mode
		sub	ch,ch
		jcxz	make_base_ega_6

make_base_ega_5:
		add	bx,40h
		loop	make_base_ega_5

make_base_ega_6:
		mov	cx,bx
		pop	dx		;Old offset
		sub	cx,dx		;Keep bias
		pop	dx
		ret

make_base_ega	endp

;============================================================================
;
;	SET_REGS_EGA:- reset mode of EGA 
;	Input  : AH = crt mode
;
set_regs_ega	proc	near
		push	cx
		call	make_base_ega
		call	init_ega
		pop	cx
		ret
set_regs_ega	endp

;============================================================================
;
;	INIT_EGA :- Initialize EGA register
;	Input  : ES:BX = ega video parameter
;
init_ega	proc	near
		push	ds
		push	es
		push	bx

		call	dds_abs0
		assume	ds:abs0

		add	bx,ega_crtp_seq_ctrl
		mov	dh,HIGH EGA_SEQUENCE_ADDR
		mov	dl,LOW EGA_SEQUENCE_ADDR

		mov	ax,1		;ah = 0 :asynchronous reset
		cli
		call	out_dx_ega
		mov	al,es:[bx]	;ah = 1 :clocking mode
		inc	ah
		call	out_dx_ega

init_ega_1:
		inc	ah		;ah = 2 :map mask
		inc	bx		;ah = 3 :character map select
		mov	al,es:[bx]	;ah = 4 :memory mode
		call	out_dx_ega	;ah = 5 :??? maybe delay time
		cmp	ah,5
		jb	init_ega_1

		mov	dl,LOW EGA_SEQUENCE_ADDR
		mov	ax,3		;ah = 0 ;async + sync reset
		call	out_dx_ega

		mov	al,es:[bx]	;miscellaneous reg.
		inc	bx
		mov	dl,LOW EGA_MISC_OUTPUT_WRITE
		call	out_dx_delay

		sti
		mov	dx,_addr_6845	;get crt controller address
		sub	ah,ah		;start at index 0
		or	es:[bx].ega_vert_end_retrace,DIRQ2

init_ega_2:	;
		;	Loop set crt parameter resgister
		;
		mov	al,es:[bx]
		call	out_dx_ega
		inc	bx
		inc	ah
		cmp	ah,19h
		jb	init_ega_2

		;
		;	Set BIOS cursor mode
		;
		mov	ax,es:[bx-0fh]
		xchg	ah,al
		mov	_cursor_mode,ax

		;
		;	Start set attribute register
		;
		mov	si,bx
		call	what_base_ega
		in	al,dx
		mov	dl,LOW EGA_ATTRIBUTE_ADDR
		sub	ah,ah		;start at index 0

init_ega_3:	;
		;	Loop set pallete attribute register
		;
		mov	al,es:[bx]		;00 - 0f = palette reg.
		xchg	ah,al			;10h = mode control
		call	out_dx_delay		;11h = overcan color
		xchg	ah,al			;12h = color plan enable
		call	out_dx_delay		;13h = hornz pel punning
		inc	bx
		inc	ah
		cmp	ah,14h
		jb	init_ega_3

		mov	al,0			;select palette 0
		call	out_dx_delay
		push	ds
		push	es		      	;get dynamic save pallete tbl
		les	di,dword ptr _alt_tbl_ptr
		les	di,dword ptr es:[di+4]
		mov	ax,es
		or	ax,di
		jz	init_ega_4

		;
		;	Save pallete value
		;
		pop	ds			;copy es to ds
		push	ds
		mov	cx,10h
		repz	movsb
		inc	si
		movsb

init_ega_4:	;
		;	Set garphics register
		;
		pop	es
		pop	ds
		mov	dl,LOW EGA_GRAPHIC_1_POS
		mov	al,0			;must be 0 for EGA
		call	out_dx_delay

		mov	dl,LOW EGA_GRAPHIC_2_POS
		mov	al,1			;must be 1 for EGA
		call	out_dx_delay

		mov	dl,LOW EGA_GRAPHICS_ADDR
		sub	ah,ah			;start at index 0

init_ega_5:	;
		;	Loop set graphics register
		;
		mov	al,es:[bx]
		call	out_dx_ega
		inc	bx
		inc	ah
		cmp	ah,9
		jb	init_ega_5

		pop	bx
		pop	es
		pop	ds
		ret

init_ega	endp

;============================================================================
;
;	INIT_THAI_EGA :- Initialize EGA register to Thai text mode
;
init_thai_ega	proc	near

		push	bp
		push	ds

		call	dds_abs0
		assume	ds:abs0

		mov	bx,offset thai_ega_video_color_parm

init_thai_ega_1:
		mov	ax,cs
		mov	es,ax
		push	es
		push	bx

		call	turnoff_screen_ega

		;
		;	Load thai font 25
		;
		mov	bh,FONT_SIZE	;Byte per character
		mov	bl,SELECT_FONT1 ;Select font 1 block (2)
		mov	cx,256		;Character count (full set)
		mov	dx,0000h	;Start offset at character
		les	bp,dword ptr cs:[active_font25_1]
		mov	ax,1100h
		call	font_load_ega

		mov	bh,FONT_SIZE	;Byte per character
		mov	bl,SELECT_FONT2 ;Select font 2 block (3)
		mov	cx,256		;Character count (full set)
		mov	dx,0000h	;Start offset at character
		les	bp,dword ptr cs:[active_font25_2]
		mov	ax,1100h
		call	font_load_ega

		pop	bx
		pop	es
		push	es
		push	bx

		call	dds_abs0
		assume	ds:abs0

		call	init_ega
		call	sub_pal_on

		;D1-D0 = 10,use block 2 when bit 3 = 0
		;D3-D2 = 11,use block 3 when bit 3 = 1
		mov	bl,(SELECT_FONT2 SHL 2)+SELECT_FONT1
		call	set_block_ega

		mov	ax,1000h
		mov	bx,0712h		;Enable 512 charset
		call	set_pal_ega

		test	cs:refresh_flag,SWAP_SCREEN
		jnz	init_thai_ega_x
		call	turnon_screen_ega

init_thai_ega_x:;
		pop	bx
		pop	es
		
	       	pop	ds
		pop	bp
		ret

init_thai_ega	endp


;============================================================================
;
;	INIT_THAI_TEXT_EGA :- Initialize EGA register to Thai text mode
;
init_thai_text_ega	proc	near
		assume	ds:abs0
		call	init_thai_ega	;set mode & font
		call	init_refresh

		;
		;	Get cursor mode
		;
		mov	ax,word ptr es:[bx].ega_crtp_crt_ctrl.ega_cur_start
		xchg	al,ah
		and	ah,NOT (20h)	;cut hide cursor bit
;		
; * correct bug when program read cursor size and save it
; so we use emulate cursor size
;		
		mov	ax,0607h	;standard color cursor size	
		mov	_cursor_mode,ax

		test	_info,NOT_CLEAR_CRT
		jnz	init_thai_text_ega_x

		;
		;	Clear video screen
		;
		call	clear_screen_thai

init_thai_text_ega_x:
		ret

init_thai_text_ega	endp


;============================================================================
;
;	INIT_NORM_EGA :- Initialize EGA register to normal text mode
;
init_norm_ega	proc	near

		push	bp
		push	ds

		call	dds_abs0
		assume	ds:abs0

		mov	bx,offset ega_video_parm_350_m7
		cmp	_crt_mode,MONOCHROME
		je	init_norm_ega_1

		mov	bx,offset ega_video_parm_350_m3

init_norm_ega_1:
		mov	ax,cs
		mov	es,ax

		push	es
		push	bx

		call	turnoff_screen_ega

		;
		;	* Note * This is a Bug
		;
		mov	ax,1101h	;load font 8x14
		mov	bl,0		;load at block 0
		call	font_load_ega

		mov	bl,0		;set block ega
		call	set_block_ega

		pop	bx
		pop	es
		push	es
		push	bx

		call	dds_abs0
		assume	ds:abs0

		call	init_ega
		call	sub_pal_on
		call	turnon_screen_ega

init_norm_ega_x:;
		pop	bx
		pop	es
		
	       	pop	ds
		pop	bp
		ret

init_norm_ega	endp

sub_pal_on	proc	near
		call	pal_on
		ret
sub_pal_on	endp

pal_on		proc	near
		call	pal_init
		mov	dl,LOW EGA_ATTRIBUTE_ADDR
		mov	al,20h
		call	out_dx_delay
		ret

pal_on		endp

pal_init	proc	near
		call	what_base_ega
		in	al,dx
		ret
pal_init	endp


pal_set		proc	near
		push	ax
		call	what_base_ega
		cli

pal_set_1:
		in	al,dx
		test	al,8
		jz	pal_set_1
		pop	ax
		mov	dl,LOW EGA_ATTRIBUTE_ADDR
		xchg	al,ah
		call	out_dx_delay
		xchg	al,ah
		call	out_dx_delay
		mov	al,20h
		call	out_dx_delay
		sti
		ret
pal_set		endp


;============================================================================
;
;	SET PALETTE function 10h
;	
;	input:	AL = 00h Set individual palette regs.
;		     BL = Palette register to set
;		     BH = Value to set
;
;		AL = 01h Set overscan register
;		     BH = Value to set
;
;		AL = 02h Set all palette register and overscan
;		     ES:DX = Pointer to 17 byte table
;		     Byte 0 to 15 = Palette values
;		     Byte 16      = Overscan values
;
;		AL = 03h Toggle intensify/blinking bit
;		     BL = 00h = Enable intensify
;			= 01h = Enable blinking
;
set_pal_ega	proc	near
		push	bp
		push	ds

		call	dds_abs0
		assume	ds:abs0
		test	_info,MONO_ATTACHED
		jnz	set_pal_ega_1

		cmp	byte ptr _addr_6845,LOW EGA_CRT_MONO_INDEX
		jz	set_pal_ega_3	;exit

set_pal_ega_1:
		mov	ah,al
		or	ah,ah
		jnz	set_pal_ega_4

		;-------------------------------------------
		;	AL = 00h Set individual palette regs.
		;	BL = Palette register to set
		;	BH = Value to set
		sub	bp,bp
		les	di,dword ptr _alt_tbl_ptr
		add	di,4
		les	di,dword ptr es:[di]
		mov	ax,es
		or	ax,di
		jz	set_pal_ega_2
		inc	bp

set_pal_ega_2:
		call	pal_init
		mov	ah,bl
		mov	al,bh
		call	pal_set
		call	pal_on
		or	bp,bp
		jz	set_pal_ega_3
		mov	al,bh
		sub	bh,bh
		add	di,bx
		mov	es:[di],al		;save current set value

set_pal_ega_3:
		jmp	set_pal_ega_x

set_pal_ega_4:
		dec	ah
		jnz	set_pal_ega_6

		;-------------------------------------------
		;	AL = 01h Set overscan register
		;	     BH = Value to set
		sub	bp,bp
		les	di,dword ptr _alt_tbl_ptr
		add	di,4
		les	di,dword ptr es:[di]
		mov	ax,es
		or	ax,di
		jz	set_pal_ega_5
		inc	bp

set_pal_ega_5:
		call	pal_init
		mov	ah,11h
		mov	al,bh
		call	pal_set
		call	pal_on
		or	bp,bp
		jz	set_pal_ega_3
		add	di,11h
		mov	es:[di],bh
		jmp	set_pal_ega_x

set_pal_ega_6:
		dec	ah
		jnz	set_pal_ega_9

		;-------------------------------------------------------
		;	AL = 02h Set all palette register and overscan
		;	ES:DX = Pointer to 17 byte table
		;	Byte 0 to 15 = Palette values
		;	Byte 16      = Overscan values
		;
		push	ds
		push	es
		les	di,dword ptr _alt_tbl_ptr
		add	di,4
		les	di,dword ptr es:[di]
		mov	ax,es
		or	ax,di
		jz	set_pal_ega_7
		pop	ds
		push	ds
		mov	si,dx
		mov	cx,11h
		repz	movsb

set_pal_ega_7:
		pop	es
		pop	ds
		mov	bx,dx
		call	pal_init
		sub	ah,ah

set_pal_ega_8:
		mov	al,es:[bx]
		call	pal_set
		inc	ah
		inc	bx
		cmp	ah,10h
		jb	set_pal_ega_8
		inc	ah
		mov	al,es:[bx]
		call	pal_set
		call	pal_on
		jmp	set_pal_ega_x

set_pal_ega_9:
		dec	ah
		jnz	set_pal_ega_x

		;-------------------------------------------------
		;	AL = 03h Toggle intensify/blinking bit
		;	BL = 00h = Enable intensify
		;	   = 01h = Enable blinking
		;
		push	bx
		push	cx
		call	make_base_ega
		pop	cx
		add	bx,33h
		mov	al,es:[bx]
		pop	bx
		or	bl,bl
		jnz	set_pal_ega_10
		and	_crt_mode_set,0dfh
		and	al,0f7h
		jmp	set_pal_ega_11

set_pal_ega_10:
		dec	bl
		jnz	set_pal_ega_11
		or	_crt_mode_set,20h
		or	al,8

set_pal_ega_11:
		mov	ah,10h
		call	pal_set

set_pal_ega_x:
		pop	ds
		pop	bp
		ret
set_pal_ega	endp


;============================================================================
;
;	FONT GEN LOAD :- Load text font to video ram
;	
;	input:	AL = 0 User load
;		     1 load 8x14 font
;		     2 load 8x8  font
;
;		BL = Block to load
;		BH = Font size (byte)
;		CX = Count of char
;		DX = Start char offset
;		ES:BP = Font pointer
;
font_load_ega	proc	near
		push	ax
		push	bp
		push	bx
		push	cx
		push	dx
		push	es

		call	dds_abs0
		assume	ds:abs0

		mov	al,_crt_mode
		push	ax
		cmp	al,MONOCHROME
		jz	font_load_ega_1

		mov	_crt_mode,0bh
		jmp	font_load_ega_2

font_load_ega_1:
		mov	_crt_mode,0ch

font_load_ega_2:
		call	set_regs_ega		;ah = crt mode
		call	dds_abs0
		assume	ds:abs0

		pop	ax
		mov	_crt_mode,al
		pop	es
		pop	dx
		pop	cx
		pop	bx
		pop	bp
		pop	ax
		or	al,al
		jz	load_ram_font_ega

		push	cs
		pop	es
		sub	dx,dx
		mov	cx,0100h
		dec	al
		jnz	font_load_ega_3

		mov	bh,14
		les	bp,dword ptr cs:[active_font8x14]
		jmp	load_ram_font_ega

font_load_ega_3:
		mov	bh,8
		les	bp,dword ptr cs:[active_font8x8]
		jmp	load_ram_font_ega

font_load_ega	endp

load_ram_font_ega	proc	near
		push	es
		pop	ds
		push	dx
		mov	dx,VGA_SEG
		mov	es,dx
		pop	dx
		push	cx
		mov	cl,5
		shl	dx,cl
		pop	cx
		or	bl,bl
		jz	load_ram_font_ega_2

load_ram_font_ega_1:
		add	dx,4000h
		dec	bl
		jnz	load_ram_font_ega_1

load_ram_font_ega_2:
		mov	al,bh
		sub	ah,ah
		mov	di,dx
		mov	si,bp
		jcxz	load_ram_font_ega_x

load_ram_font_ega_3:
		push	cx
		mov	cx,ax
		repz	movsb
		sub	di,ax
		add	di,20h
		pop	cx
		loop	load_ram_font_ega_3

load_ram_font_ega_x:
		ret

load_ram_font_ega	endp


reset_data_ega	proc	near
		call	dds_abs0
		assume	ds:abs0
		mov	_points,ax
		mov	dx,_addr_6845
		cmp	_crt_mode,MONOCHROME
		jnz	reset_data_ega_1

		mov	ah,14h
		call	out_dx_ega

reset_data_ega_1:
		dec	al
		mov	ah,9
		call	out_dx_ega
		dec	al
		mov	ch,al
		mov	cl,al
		inc	cl

		mov	ah,1
		int	10h
		mov	bl,_crt_mode
		mov	ax,350
		cmp	bl,COLOR_MODE_3
		ja	reset_data_ega_2

		call	check_mode_ega
		jb	reset_data_ega_2
		mov	ax,200

reset_data_ega_2:
		cwd
		div	word ptr _points
		dec	ax
		mov	_rows,al
		inc	al
		sub	ah,ah
		mul	word ptr _points
		dec	ax
		mov	dx,_addr_6845
		mov	ah,12h
		call	out_dx_ega
		mov	al,_rows
		inc	al
		mul	byte ptr _crt_cols
		shl	ax,1
		add	ax,0100h		;byte per page
		mov	_crt_len,ax
		call	sub_pal_on
		ret

reset_data_ega	endp

set_block_ega	proc	near
		mov	dh,HIGH EGA_SEQUENCE_ADDR
		mov	dl,LOW EGA_SEQUENCE_ADDR
		mov	ax,1
		call	out_dx_ega
		mov	ah,3
		mov	al,bl
		call	out_dx_ega
		mov	ax,3
		call	out_dx_ega
		ret
set_block_ega	endp

row_table	label	byte
		db	00h
		db	0Eh
		db	19h
		db	2Bh

char_load_ega	proc	near
		jmp	video_ret
		push	bp
		push	ds

		call	dds_abs0
		assume	ds:abs0

		cmp	al,10h
		jnb	char_load_alpha_ega
		cmp	al,3
		jnb	char_load_ega_2

		push	bp
		mov	bp,[bp].p_bp		;recall bp
		call	font_load_ega		;bl = block to load
		call	set_regs_ega
		call	sub_pal_on
		pop	bp
		
		call	dds_abs0
		assume	ds:abs0
		mov	cx,_cursor_mode

char_load_ega_1:
		mov	ah,1
		int	10h
		jmp	char_load_ega_x

char_load_ega_2:;
		;	Set block 
		;
		jnz	char_load_ega_3
		call	set_block_ega
char_load_ega_3:
		jmp	char_load_ega_x

char_load_alpha_ega:
		cmp	al,20h
		jnb	char_load_gr_ega
		sub	al,10h
		cmp	al,2
		ja	char_load_ega_3
		push	ax
		push	bx

		push	bp
		mov	bp,[bp].p_bp		;recall bp
		call	font_load_ega		;bl = block to load
		call	set_regs_ega
		pop	bp

		pop	bx
		pop	ax
		mov	ah,al
		or	ah,ah
		mov	al,bh
		jz	char_load_alpha_ega_1
		mov	al,8
		cmp	ah,1
		jnz	char_load_alpha_ega_1
		mov	al,14

char_load_alpha_ega_1:
		sub	ah,ah
		call	reset_data_ega
		jmp	char_load_ega_x

char_load_gr_ega:
		cmp	al,30h
		jnb	font_info
		sub	al,20h
		jnz	char_load_gr_ega_2

		call	dds_abs0
		assume	ds:abs0
		mov	di,[bp].p_bp		;recall bp
		cli
		mov	word ptr [int1f_ptr],di
		mov	word ptr [int1f_ptr+2],es
		sti

char_load_gr_ega_1:
		jmp	char_load_ega_x


char_load_gr_ega_2:
		push	dx
		sub	dx,dx
		mov	ds,dx
		pop	dx
		cmp	al,3
		ja	char_load_gr_ega_1
		dec	al
		jz	char_load_gr_ega_4
		push	cs
		pop	es
		dec	al
		jnz	char_load_gr_ega_3
		mov	cx,14
		les	bp,dword ptr cs:[active_font8x14]
		jmp	char_load_gr_ega_4

char_load_gr_ega_3:
		mov	cx,8
		les	bp,dword ptr cs:[active_font8x8]

char_load_gr_ega_4:
		cli
		mov	word ptr [int43_ptr],bp
		mov	word ptr [int43_ptr+2],es
		sti
		call	dds_abs0
		assume	ds:abs0
		mov	_points,cx
		mov	al,bl
		mov	bx,offset row_table
		or	al,al
		jnz	char_load_gr_ega_5
		mov	al,dl
		jmp	char_load_gr_ega_7

char_load_gr_ega_5:
		cmp	al,3
		jbe	char_load_gr_ega_6
		mov	al,2

char_load_gr_ega_6:
		xlat	cs:[bx]

char_load_gr_ega_7:
		dec	al
		mov	_rows,al
		jmp	char_load_ega_x

char_load_ega_x:
		pop	ds
		pop	bp
		ret

font_info:
		cmp	al,30h
		jz	font_info_2

font_info_1:
		jmp	char_load_ega_x

font_info_2:
		mov	cx,_points
		mov	dl,_rows
		mov	[bp].p_cx,cx
		mov	[bp].p_dl,dl

		cmp	bh,7
		ja	font_info_1
		cmp	bh,1
		ja	font_info_4
		push	dx
		sub	dx,dx
		mov	ds,dx
		pop	dx
		or	bh,bh
		jnz	font_info_3
		les	bp,dword ptr [int1f_ptr]
		jmp	font_info_x

font_info_3:
		les	bp,dword ptr [int43_ptr]
		jmp	font_info_x

font_info_4:
		sub	bh,2
		mov	bl,bh
		sub	bh,bh
		shl	bx,1
		shl	bx,1
		add	bx,offset font_load_table
		les	bp,dword ptr cs:[bx]

font_info_x:
		mov	[bp].p_es,es
		mov	[bp].p_bp,bp
		jmp	char_load_ega_x

char_load_ega	endp


alt_select_ega	proc	near
		jmp	video_ret
alt_select_ega	endp


;============================================================================
;
;	CHECK_VSYNC :- Check vertical sync.
;
check_vsync_ega proc	near
		push	ax
		push	cx
		push	dx
		mov	dx,EGA_INPUT_CO_STATUS1

		xor	cx,cx
		mov	ah,200			;Count time

check_vsync_ega_1:
		in	al,dx
		test	al,8			;Check Vertial Retrace bit
		jnz	check_vsync_ega_2
		loop	check_vsync_ega_1
		dec	ah
		jnz	check_vsync_ega_1
		stc

check_vsync_ega_2:
		pop	dx
		pop	cx
		pop	ax
		ret

check_vsync_ega endp


;============================================================================
;
;	Turn off cursor :- Turn off real cursor
;
;
turnoff_cursor_ega	proc	near

		push	ax
		push	dx
		push	ds

		call	dds_abs0
		assume	ds:abs0

		mov	dx,_addr_6845
		mov	al,ega_cur_start
		out	dx,al
		jmp	short $+2		;DELAY

		mov	al,1Eh			;EGA hide cursor value
		inc	dx
		out	dx,al
		jmp	short $+2		;DELAY

		mov	al,ega_cur_end
		out	dx,al
		jmp	short $+2		;DELAY

		mov	al,00h			;EGA hide cursor value
		inc	dx
		out	dx,al
		jmp	short $+2		;DELAY

		pop	ds
		pop	dx
		pop	ax
		ret

turnoff_cursor_ega	endp


;============================================================================
;
;	Turn off screen :- Turn off screen display
;
turnoff_screen_ega	proc	near

		push	ax
		push	dx
		push	ds

		call	check_vsync_ega

		pop	ds
		pop	dx
		pop	ax
		ret

turnoff_screen_ega	endp


;============================================================================
;
;	Turn on screen :- Turn on screen display
;
turnon_screen_ega	proc	near

		push	ax
		push	dx
		push	ds

		call	check_vsync_ega

		pop	ds
		pop	dx
		pop	ax
		ret

turnon_screen_ega	endp

;============================================================================
;
;	Get real cursor position
;
;	input  : none
;	output : DX = cursor position
;		 AX = real offset
;
get_real_cursor_posn_ega	proc	near

		push	ds
		call	dds_abs0
		assume	ds:abs0

		mov	dx,_addr_6845
		mov	al,ega_cur_pos_high
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		in	al,dx
		jmp	short $+2		;DELAY
		mov	ah,al

		dec	dx
		mov	al,ega_cur_pos_low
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

get_real_cursor_posn_ega	endp


;============================================================================
;
;	SET CURSOR POSITION :- Set cursor position in AX on screen
;
set_real_cursor_posn_ega	proc	near

		push	bp
		push	ds

		call	dds_abs0
		assume	ds:abs0
		call	position
		mov	cx,ax
		add	cx,_crt_start
		sar	cx,1
		mov	ah,ega_cur_pos_high
		call	out_cx@ah
		pop	ds
		pop	bp
		ret

set_real_cursor_posn_ega	endp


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
set_cursor_posn_ega	proc	near

		push	ax
		mov	ah,ega_cur_pos_high
		call	out_cx@ah
		pop	ax
		ret

set_cursor_posn_ega	endp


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
set_cursor_type_ega	proc	near

		push	ax
		mov	ah,ega_cur_start
		call	out_cx@ah
		pop	ax
		ret

set_cursor_type_ega	endp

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
set_crt_start_ega	proc	near

		push	ax
		mov	ah,ega_crt_start_high
		call	out_cx@ah
		pop	ax
		ret

set_crt_start_ega	endp

;============================================================================
;
;	Select video parameter
;
;	If DH = 1 then select Thai video parameter else select
;	normal(English) video parameter.
;
;============================================================================
select_video_parms_ega	proc	near

		push	ds
		push	es
		push	ax
		push	bx

		mov	ax,cs
		mov	ds,ax
		mov	es,ax
		assume	ds:code

		;
		;	select Thai parms.
		;
		les	bx,[active_video_parms_ptr]
		cmp	dh,1			;select Thai parms. ?
		je	select_video_parms_ega_1	;yes

		;
		;	select English parms.
		;
		les	bx,dword ptr [save_alt_tbl_ptr]
		les	bx,dword ptr es:[bx]

select_video_parms_ega_1:
		mov	word ptr [video_parms_ptr],bx
		mov	word ptr [video_parms_ptr]+2,es

		pop	bx
		pop	ax
		pop	es
		pop	ds
		ret

select_video_parms_ega	endp


;============================================================================
;
;	Select text display font
;
;	If DH = 1 then select Thai font else select English font
;
;============================================================================
select_font_ega proc	near

		push	ds
		push	ax

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		mov	alpha_font_size,14	;font high
		cmp	dh,1			;select Thai font ?
		je	select_font_ega_1	;yes

		;
		;	Select English font
		;
		mov	word ptr [alpha_font_tbl_ptr],0
		mov	word ptr [alpha_font_tbl_ptr]+2,0

		mov	ax,word ptr [save_font8x14]
		mov	word ptr [active_font8x14],ax
		mov	ax,word ptr [save_font8x14]+2
		mov	word ptr [active_font8x14]+2,ax

		jmp	select_font_ega_x

select_font_ega_1:
		;	Select Thai font
		;
		mov	word ptr [alpha_font_tbl_ptr],offset alpha_font_tbl
		mov	word ptr [alpha_font_tbl_ptr]+2,cs

		mov	word ptr [active_font8x14],offset font8x14_thai
		mov	word ptr [active_font8x14]+2,SEG font8x14_thai

		mov	word ptr [alpha_font_ptr],offset font8x14_thai
		mov	word ptr [alpha_font_ptr]+2,SEG font8x14_thai

select_font_ega_x:
		;	Exit
		;
		mov	word ptr [active_font25_1],offset font25_thai_buf1
		mov	word ptr [active_font25_1]+2,SEG font25_thai_buf1

		mov	word ptr [active_font25_2],offset font25_thai_buf2
		mov	word ptr [active_font25_2]+2,SEG font25_thai_buf2

		pop	ax
		pop	ds
		ret

select_font_ega endp


;============================================================================
;
;	Change text display font
;
;	If DH = 1 then load Thai font else load english font
;
;============================================================================
change_font_ega proc	near

		push	bp
		push	ds

		;
		;	Select font by value in DH
		;
		call	select_font_ega

		call	dds_abs0
		assume	ds:abs0
		mov	ax,1101h	;load rom 8 x 14
		mov	bl,0		;load font to ram block 0
		call	font_load_ega
		mov	bl,0		;transfer font block 0 to adapter
		call	set_block_ega

		call	set_regs_ega
		call	sub_pal_on

		call	dds_abs0
		assume	ds:abs0
		mov	cx,_crt_start
		sar	cx,1				
		call	set_crt_start_ega

		xor	bh,bh
		mov	bl,_active_page
		shl	bx,1
		mov	ax,_cursor_posn[bx]
		call	set_real_cursor_posn_ega	;set real position in page

		mov	cx,_cursor_mode
		call	set_ctype_ega

		pop	ds
		pop	bp
		ret

change_font_ega endp


;============================================================================
;
;	Change video mode
;
;	If DH = 1 then set Thai mode else set english mode
;
;============================================================================
change_video_ega	proc	near
		push	bp
		push	ds

		call	dds_abs0
		assume	ds:abs0
		cmp	dh,THAI_VIDEO
		je	change_video_ega_1
		call	init_norm_screen_ega
		jmp	change_video_ega_x

change_video_ega_1:
		call	init_thai_screen_ega
change_video_ega_x:

		pop	ds
		pop	bp
		ret

change_video_ega	endp


;============================================================================
;
;	Change video page
;
;	If DH = 1 then set Thai mode else set english mode
;	AL = page number
;
;============================================================================
change_page_ega proc	near
		push	bp
		push	ds

		call	dds_abs0
		assume	ds:abs0

		push	ax		;save page
		cmp	dh,THAI_VIDEO
		je	change_page_ega_1

		;
		;	Set Normal mode
		;
		call	init_norm_screen_ega
		pop	ax
		mov	_active_page,al
		mov	cx,_crt_len

		cbw
		mov	bx,ax			;save page
		mul	cx
		mov	_crt_start,ax
		mov	cx,ax
		sar	cx,1
		call	set_crt_start_ega

		shl	bx,1			;get cursor from page
		mov	ax,_cursor_posn[bx]
		call	set_real_cursor_posn_ega
		jmp	change_page_ega_x

change_page_ega_1:
		call	init_thai_screen_ega
		pop	ax
		mov	_active_page,al
		mov	cx,_crt_len
		cbw
		mov	bx,ax			;save page
		mul	cx
		mov	_crt_start,ax

		shl	bx,1			;get cursor from page
		mov	ax,_cursor_posn[bx]
		call	set_real_cursor_posn_ega

change_page_ega_x:
		pop	ds
		pop	bp
		ret

change_page_ega endp

;============================================================================
;
;	Check text mode :- Check video mode weather or not text mode
;
;	input  : none
;	output : Zero flag set if it is text mode 80*25
;
check_text_mode_ega	proc	near
		;
		;	Check only current CRT Parms.
		;
		cmp	cs:current_crt_parm,THAI_COLOR_BASE_EGA

check_text_mode_ega_x:
		ret

check_text_mode_ega	endp


;============================================================================
;
;	Init Normal Screen :- Set current video display to normal text mode
;	input  : none
;
init_norm_screen_ega	proc	near

		push	bp
		push	ds

		call	dds_abs0
		assume	ds:abs0

		call	init_norm_ega

		mov	cx,_crt_start
		sar	cx,1				
		call	set_crt_start_ega

		xor	bh,bh
		mov	bl,_active_page
		shl	bx,1
		mov	ax,_cursor_posn[bx]
		call	set_real_cursor_posn_ega	;set real position in page

		mov	cx,_cursor_mode
		call	set_ctype_ega

		pop	ds
		pop	bp
		ret

init_norm_screen_ega	endp


;============================================================================
;
;	Init Thai Screen :- Set current video display to Thai text mode
;	input  : none
;
init_thai_screen_ega	proc	near

		push	bp
		push	ds

		call	dds_abs0
		assume	ds:abs0

		call	init_thai_ega

		;	must be page 0
		mov	cx,_cursor_mode
		call	set_cursor_type_rf

		mov	dx,_cursor_posn
		call	set_cursor_posn_rf

		pop	ds
		pop	bp
		ret

init_thai_screen_ega	endp

;============================================================================
;
;	Correct CRT start :- Set CRT start offset to thai 25 page
;	input  : none
;	All register saved
;
correct_crt_start_ega	proc	near
		push	ax
		push	dx

		;
		;	Read before Set
		;
		mov	dx,EGA_CRT_CO_INDEX
		mov	al,ega_crt_start_high
		out	dx,al
		jmp	short $+2

		inc	dx
		in	al,dx
		jmp	short $+2
		dec	dx
		mov	ah,al

		mov	al,ega_crt_start_low
		out	dx,al
		jmp	short $+2

		inc	dx
		in	al,dx
		dec	dx
		cmp	ax,(CRT1_START_EGA/2)
		je	ccr_x

		mov	al,ega_crt_start_high
		out	dx,al
		jmp	short $+2

		inc	dx
		mov	al,HIGH (CRT1_START_EGA/2)
		out	dx,al
		jmp	short $+2
		dec	dx

		mov	al,ega_crt_start_low
		out	dx,al
		jmp	short $+2

		inc	dx
		mov	al,LOW (CRT1_START_EGA/2)
		out	dx,al

ccr_x:
		pop	dx
		pop	ax
		ret		

correct_crt_start_ega	endp

;============================================================================
;
;	INIT_THAI_GR_EGA :- Initialize EGA register to Thai Graphic mode
;
init_thai_gr_ega	proc	near
		ret
init_thai_gr_ega	endp

;============================================================================
;
;	Change screen mode
;
;	If DH = 1 then set Thai mode else set normal mode
;
;============================================================================
change_screen_ega	proc	near
		ret
change_screen_ega	endp

code	ends
end

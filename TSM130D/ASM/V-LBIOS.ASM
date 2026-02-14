page	60,132
Title	V-LBIOS.ASM --- Video VGA LCD BIOS
;============================================================================
;
;
;	Program : V-LBIOS.ASM
;	Purpose : This module contains some modules of VGA LCD BIOS
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: March 25, 1988
;	Last update	: August 15, 1990
;
;============================================================================

include tsm.inc
ifdef debug
include v-lbios.pub
endif

public	video_parms_lcd
public	video_entry_table_lcd

extrn	enable_use_bw			:BYTE
extrn	video_parms_ptr			:DWORD
extrn	alpha_font_tbl_ptr		:DWORD
extrn	alpha_font_ptr			:DWORD
extrn	alpha_font_size			:BYTE
extrn	alpha_font_tbl			:DWORD
extrn	save_alt_tbl_ptr		:DWORD
extrn	save_font8x16			:DWORD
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
extrn	disable_adp_check		:BYTE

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

video_entry_table_lcd	label	word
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
;	Cirrus Logic Extened Video Port
;
EXTEND_VGA_PORT	equ	03C4h

; index data port
PNLCTL2		equ	0D5h		;Panel Control Register 2
PN_REVERSE	=	01000000b	; make reverse in text mode
PN_AUTOMAP	=	00100000b	; make automap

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

page
;============================================================================
;
;	Define VGA Video Parameter Date Area
;
vga_video_parm_tbl	label	word
		dw	vga_video_parm_200_tbl
		dw	vga_video_parm_350_tbl
		dw	vga_video_parm_400_tbl
		dw	vga_video_parm_480_tbl

vga_video_parm_200_tbl	label	word
		dw	vga_video_parm_200_m0
		dw	vga_video_parm_200_m1
		dw	vga_video_parm_200_m2
		dw	vga_video_parm_200_m3
		dw	vga_video_parm_200_m4
		dw	vga_video_parm_200_m5
		dw	vga_video_parm_200_m6
		dw	0
		dw	0
		dw	vga_video_parm_200_m9
		dw	vga_video_parm_200_m0a
		dw	vga_video_parm_200_m0b
		dw	vga_video_parm_200_m0c
		dw	vga_video_parm_200_m0d
		dw	vga_video_parm_200_m0e
		dw	0
		dw	0
		dw	0
		dw	0
		dw	vga_video_parm_200_m13

vga_video_parm_350_tbl	label	word
		dw	vga_video_parm_350_m0
		dw	vga_video_parm_350_m1
		dw	vga_video_parm_350_m2
		dw	vga_video_parm_350_m3
		dw	0
		dw	0
		dw	0
		dw	vga_video_parm_350_m7
		dw	0
		dw	0
		dw	0
		dw	0
		dw	0
		dw	0
		dw	0
		dw	vga_video_parm_350_m0f
		dw	vga_video_parm_350_m10

vga_video_parm_400_tbl	label	word
		dw	vga_video_parm_400_m0_1
		dw	vga_video_parm_400_m0_1
		dw	thai_vga_video_color_parm	;vga_video_parm_400_m2_3
		dw	thai_vga_video_color_parm	;vga_video_parm_400_m2_3
		dw	0
		dw	0
		dw	0
		dw	vga_video_parm_400_m7
		dw	vga_video_parm_400_m8

vga_video_parm_480_tbl	label	word
		dw	0
		dw	0
		dw	0
		dw	0
		dw	0
		dw	0
		dw	0
		dw	0
		dw	0
		dw	0
		dw	0
		dw	0
		dw	0
		dw	0
		dw	0
		dw	0
		dw	0
		dw	vga_video_parm_480_m11
		dw	vga_video_parm_480_m12

video_parms_lcd	label	byte
vga_video_parm_200_m0	label	byte
		db	28h,18h,8
		dw	800h
		db	9,3,0,2
		db	63h
		db	2dh,27h,28h,90h,2bh,0a0h,0bfh,1fh

		db	0,0c7h,6,7,0,0,0,0
		db	9ch,8eh,8fh,14h,1fh,96h,0b9h,0a3h,0ffh

		db	0,1,2,3,4,5,6,7
		db	10h,11h,12h,13h,14h,15h,16h,17h
		db	8,0,0fh,0
		db	0,0,0,0,0,10h,0eh,0,0ffh

vga_video_parm_200_m1	label	byte
		db	28h,18h,8
		dw	800h
		db	9,3,0,2
		db	63h
		db	2dh,27h,28h,90h,2bh,0a0h,0bfh,1fh

		db	0,0c7h,6,7,0,0,0,0
		db	9ch,8eh,8fh,14h,1fh,96h,0b9h,0a3h,0ffh

		db	0,1,2,3,4,5,6,7
		db	10h,11h,12h,13h,14h,15h,16h,17h
		db	8,0,0fh,0
		db	0,0,0,0,0,10h,0eh,0,0ffh

vga_video_parm_200_m2	label	byte
		db	50h,18h,8
		dw	1000h
		db	1,3,0,2
		db	63h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,0c7h,6,7,0,0,0,0
		db	9ch,8eh,8fh,28h,1fh,96h,0b9h,0a3h,0ffh

		db	0,1,2,3,4,5,6,7
		db	10h,11h,12h,13h,14h,15h,16h,17h
		db	8,0,0fh,0
		db	0,0,0,0,0,10h,0eh,0,0ffh

vga_video_parm_200_m3	label	byte
		db	50h,18h,8
		dw	1000h
		db	1,3,0,2
		db	63h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,0c7h,6,7,0,0,0,0
		db	9ch,8eh,8fh,28h,1fh,96h,0b9h,0a3h,0ffh

		db	0,1,2,3,4,5,6,7
		db	10h,11h,12h,13h,14h,15h,16h,17h
		db	8,0,0fh,0
		db	0,0,0,0,0,10h,0eh,0,0ffh

vga_video_parm_200_m4	label	byte
		db	28h,18h,8
		dw	4000h
		db	9,3,0,2
		db	63h
		db	2dh,27h,28h,90h,2bh,80h,0bfh,1fh

		db	0,0c1h,0,0,0,0,0,0
		db	9ch,8eh,8fh,14h,0,96h,0b9h,0a2h,0ffh

		db	0,13h,15h,17h,2,4,6,7
		db	10h,11h,12h,13h,14h,15h,16h,17h
		db	1,0,3,0
		db	0,0,0,0,0,30h,0fh,0,0ffh

vga_video_parm_200_m5	label	byte
		db	28h,18h,8
		dw	4000h
		db	9,3,0,2
		db	63h
		db	2dh,27h,28h,90h,2bh,80h,0bfh,1fh

		db	0,0c1h,0,0,0,0,0,0
		db	9ch,8eh,8fh,14h,0,96h,0b9h,0a2h,0ffh

		db	0,13h,15h,17h,2,4,6,7
		db	10h,11h,12h,13h,14h,15h,16h,17h
		db	1,0,3,0
		db	0,0,0,0,0,30h,0fh,0,0ffh

vga_video_parm_200_m6	label	byte
		db	50h,18h,8
		dw	4000h
		db	1,1,0,6
		db	63h
		db	5fh,4fh,50h,82h,54h,80h,0bfh,1fh

		db	0,0c1h,0,0,0,0,0,0
		db	9ch,8eh,8fh,28h,0,96h,0b9h,0c2h,0ffh

		db	0,17h,17h,17h,17h,17h,17h,17h
		db	17h,17h,17h,17h,17h,17h,17h,17h
		db	1,0,1,0
		db	0,0,0,0,0,0,0dh,0,0ffh

vga_video_parm_350_m7	label	byte
		db	50h,18h,0eh
		dw	1000h
		db	0,3,0,3
		db	0a6h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,4dh,0bh,0ch,0,0,0,0
		db	83h,85h,5dh,28h,0dh,63h,0bah,0a3h,0ffh

		db	0,8,8,8,8,8,8,8
		db	10h,18h,18h,18h,18h,18h,18h,18h
		db	0eh,0,0fh,8
		db	0,0,0,0,0,10h,0ah,0,0ffh

vga_video_parm_400_m8	label	byte
		db	50h,18h,10h
		dw	7d00h
		db	21h,0fh,0,6
		db	63h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,40h,0,0,0,0,0,0
		db	9ch,8eh,8fh,28h,1fh,96h,0b9h,0e3h,0ffh

		db	0,1,2,3,4,5,14h,7
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	1,0,0fh,0
		db	0,0,0,0,0,0,5,0fh,0ffh

vga_video_parm_200_m9	label	byte
		db	0,0,0
		dw	0000h
		db	0,0,0,0
		db	0
		db	0,0,0,0,0,0,0,0

		db	0,0,0,0,0,0,0,0
		db	0,0,0,0,0,0,0,0,0

		db	0,0,0,0,0,0,0,0
		db	0,0,0,0,0,0,0,0
		db	0,0,0,0
		db	0,0,0,0,0,0,0,0,0

vga_video_parm_200_m0a	label	byte
		db	28h,18h,8
		dw	4000h
		db	0,0,0,3
		db	23h
		db	37h,27h,2dh,37h,31h,15h,4,11h

		db	0,47h,6,7,0,0,0,0
		db	0e1h,24h,0c7h,14h,8,0e0h,0f0h,0a3h,0ffh

		db	0,1,2,3,4,5,6,7
		db	10h,11h,12h,13h,14h,15h,16h,17h
		db	8,0,0fh,0
		db	0,0,0,0,0,10h,0eh,0,0ffh

vga_video_parm_200_m0b	label	byte
		db	50h,0,0
		dw	0000h
		db	29h,0fh,0,6
		db	62h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,40h,0,0,0,0,0,0
		db	9ch,8eh,8fh,28h,1fh,96h,0b9h,0e3h,0ffh

		db	0,0,0,0,0,0,0,0
		db	0,0,0,0,0,0,0,3fh
		db	1,0,0fh,0
		db	0,0,0fh,0,0,8,5,0fh,0ffh

vga_video_parm_200_m0c	label	byte
		db	50h,0,0
		dw	0000h
		db	29h,0fh,0,6
		db	63h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,40h,0,0,0,0,0,0
		db	9ch,8eh,8fh,28h,1fh,96h,0b9h,0e3h,0ffh

		db	0,0,0,0,0,0,0,0
		db	0,0,0,0,0,0,0,3fh
		db	1,0,0fh,0
		db	0,0,0fh,0,0,8,5,0fh,0ffh

vga_video_parm_200_m0d	label	byte
		db	28h,18h,8
		dw	2000h
		db	9,0fh,0,6
		db	63h
		db	2dh,27h,28h,90h,2bh,80h,0bfh,1fh

		db	0,0c0h,0,0,0,0,0,0
		db	9ch,8eh,8fh,14h,0,96h,0b9h,0e3h,0ffh

		db	0,1,2,3,4,5,6,7
		db	10h,11h,12h,13h,14h,15h,16h,17h
		db	1,0,0fh,0
		db	0,0,0,0,0,0,5,0fh,0ffh

vga_video_parm_200_m0e	label	byte
		db	50h,18h,8
		dw	4000h
		db	1,0fh,0,6
		db	63h
		db	5fh,4fh,50h,82h,54h,80h,0bfh,1fh

		db	0,0c0h,0,0,0,0,0,0
		db	9ch,8eh,8fh,28h,0,96h,0b9h,0e3h,0ffh

		db	0,1,2,3,4,5,6,7
		db	10h,11h,12h,13h,14h,15h,16h,17h
		db	1,0,0fh,0
		db	0,0,0,0,0,0,5,0fh,0ffh

vga_video_parm_350_m0d	label	byte
		db	50h,18h,0eh
		dw	8000h
		db	5,0fh,0,0
		db	0a2h
		db	60h,4fh,56h,1ah,50h,0e0h,70h,1fh

		db	0,0,0,0,0,0,0,0
		db	5eh,2eh,5dh,14h,0,5eh,6eh,8bh,0ffh

		db	0,8,0,0,18h,18h,0,0
		db	0,8,0,0,0,18h,0,0
		db	0bh,0,5,0
		db	0,0,0,0,0,10h,7,0fh,0ffh

vga_video_parm_350_m0e	label	byte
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

vga_video_parm_350_m0f	label	byte
		db	50h,18h,0eh
		dw	8000h
		db	1,0fh,0,6
		db	0a2h
		db	5fh,4fh,50h,82h,54h,80h,0bfh,1fh

		db	0,40h,0,0,0,0,0,0
		db	83h,85h,5dh,28h,0fh,63h,0bah,0e3h,0ffh

		db	0,8,0,0,18h,18h,0,0
		db	0,8,0,0,0,18h,0,0
		db	0bh,0,5,0
		db	0,0,0,0,0,0,5,5,0ffh

vga_video_parm_350_m10	label	byte
		db	50h,18h,0eh
		dw	8000h
		db	1,0fh,0,6
		db	0a3h
		db	5fh,4fh,50h,82h,54h,80h,0bfh,1fh

		db	0,40h,0,0,0,0,0,0
		db	83h,85h,5dh,28h,0fh,63h,0bah,0e3h,0ffh

		db	0,1,2,3,4,5,14h,7
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	1,0,0fh,0
		db	0,0,0,0,0,0,5,0fh,0ffh

vga_video_parm_350_m0	label	byte
		db	28h,18h,0eh
		dw	800h
		db	9,3,0,2
		db	0a3h
		db	2dh,27h,28h,90h,2bh,0a0h,0bfh,1fh

		db	0,4dh,0bh,0ch,0,0,0,0
		db	83h,85h,5dh,14h,1fh,63h,0bah,0a3h,0ffh

		db	0,1,2,3,4,5,14h,7
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	8,0,0fh,0
		db	0,0,0,0,0,10h,0eh,0,0ffh

vga_video_parm_350_m1	label	byte
		db	28h,18h,0eh
		dw	800h
		db	9,3,0,2
		db	0a3h
		db	2dh,27h,28h,90h,2bh,0a0h,0bfh,1fh

		db	0,4dh,0bh,0ch,0,0,0,0
		db	83h,85h,5dh,14h,1fh,63h,0bah,0a3h,0ffh

		db	0,1,2,3,4,5,14h,7
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	8,0,0fh,0
		db	0,0,0,0,0,10h,0eh,0,0ffh

vga_video_parm_350_m2	label	byte
		db	50h,18h,0eh
		dw	1000h
		db	1,3,0,2
		db	0a3h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,4dh,0bh,0ch,0,0,0,0
		db	83h,85h,5dh,28h,1fh,63h,0bah,0a3h,0ffh

		db	0,1,2,3,4,5,14h,7
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	8,0,0fh,0
		db	0,0,0,0,0,10h,0eh,0,0ffh

vga_video_parm_350_m3	label	byte
		db	50h,18h,0eh
		dw	1000h
		db	1,3,0,2
		db	0a3h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,4dh,0bh,0ch,0,0,0,0
		db	83h,85h,5dh,28h,1fh,63h,0bah,0a3h,0ffh

		db	0,1,2,3,4,5,14h,7
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	8,0,0fh,0
		db	0,0,0,0,0,10h,0eh,0,0ffh

vga_video_parm_400_m0_1 label	byte
		db	28h,18h,10h
		dw	800h
		db	8,3,0,2
		db	67h
		db	2dh,27h,28h,90h,2bh,0a0h,0bfh,1fh

		db	0,4fh,0dh,0eh,0,0,0,0
		db	9ch,8eh,8fh,14h,1fh,96h,0b9h,0a3h,0ffh

		db	0,1,2,3,4,5,14h,7
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	0ch,0,0fh,8
		db	0,0,0,0,0,10h,0eh,0,0ffh

page
;----------------------------------------------------------------
;	Thai Text Video Parameter for VGA LCD color mode
;	use 640 * 400 mode
;
DIRQ2		=	20h		;Disable IRQ 2 for Other VGA Compatible
THAI_COLOR_BASE_VGA	=	$-offset vga_video_parm_200_m0
thai_vga_video_color_parm	label	byte
		db	50h,18h,10h	;Column,Row,Byte per char
		dw	1000h		;Page length

		;	Sequencer Controller
		db	0		;Clocking mode- 9 dot clock
		db	3		;Map mask- enable map 0 & 1
		db	0		;Character map select- block 0
		db	2		;Memory mode-Even addr=map0&2 +ext mem

		;	Miscellaneous Output write-negative vert+hezt,28.3hz
		db	67h

		;	CRT Controller
		db	5fh		;Horizontal Total
		db	4fh		;Horizontal Character Displayed
		db	50h		;Start Horizontal Blinking
		db	82h		;End Horizontal Blinking
		db	55h		;Start Horizontal Retrace Pulse
		db	81h		;End Horizontal Retrace Pulse
		db	0bfh		;Vertical Total
		db	01fh		;Overflow Bit
		db	0		;Preset Row Scan
		db	043h		;Maximum Scan Lines per character(4fh)
		db	02;0Dh or 20h 	;Cursor Start (0dh)
		db	03;0Eh		;Cursor End   (0eh)
		db	HIGH (CRT1_START_LCD/2);Start of Screen High (0)
		db	LOW  (CRT1_START_LCD/2);Start of Screen Low
		db	0		;Cursor Position High
		db	0		;Cussor Position Low
		db	09ch	 	;Start Vertical Retrace Pulse
		db	08eh+DIRQ2	;End Vertical Retrace Pulse (8eh)
		db	08fh		;Vertical Character Displayed (8fh)
		db	28h		;Offset
		db	1fh		;Underline location
		db	096h	 	;Start Vertical Blinking (96h)
		db	0b9h		;End Vertical Blinking (0b9h)
		db	0a3h		;Mode Control
		db	0ffh		;Line compare

		;	Attribute Controller
		db	00h,01h,02h,03h,04h,05h,14h,07h
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	0ch		;Attribute mode control
		db	0		;Overscan color
		db	0fh		;Color Plan enable
		db	8		;Horizontal PEL panning

		;	Graphics Controller
		db	0		;Set & Reset
		db	0		;Enable Set & Reset
		db	0		;Color Comapre
		db	0		;Data Rotate
		db	0		;Read Map Select
		db	10h		;Graphics Mode
		db	0eh		;Miscellaneous
		db	0		;Color Don't Care
		db	0ffh		;Bit Mask

vga_video_parm_400_m7	label	byte
		db	50h,18h,10h
		dw	1000h
		db	0,3,0,2
		db	66h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,4fh,0dh,0eh,0,0,0,0
		db	9ch,8eh,8fh,28h,0fh,96h,0b9h,0a3h,0ffh

		db	0,8,8,8,8,8,8,8
		db	10h,18h,18h,18h,18h,18h,18h,18h
		db	0eh,0,0fh,8
		db	0,0,0,0,0,10h,0ah,0,0ffh

vga_video_parm_480_m11	label	byte
		db	50h,1dh,10h
		dw	0a000h
		db	1,0fh,0,6
		db	0e3h
		db	5fh,4fh,50h,82h,54h,80h,0bh,3eh

		db	0,40h,0,0,0,0,0,0
		db	0eah,8ch,0dfh,28h,0,0e7h,4,0c3h,0ffh

		db	0,3fh,3fh,3fh,3fh,3fh,3fh,3fh
		db	3fh,3fh,3fh,3fh,3fh,3fh,3fh,3fh
		db	1,0,0fh,0
		db	0,0,0,0,0,0,5,1,0ffh

vga_video_parm_480_m12	label	byte
		db	50h,1dh,10h
		dw	0a000h
		db	1,0fh,0,6
		db	0e3h
		db	5fh,4fh,50h,82h,54h,80h,0bh,3eh

		db	0,40h,0,0,0,0,0,0
		db	0eah,8ch,0dfh,28h,0,0e7h,4,0e3h,0ffh

		db	0,1,2,3,4,5,14h,7
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	1,0,0fh,0
		db	0,0,0,0,0,0,5,0fh,0ffh

vga_video_parm_200_m13	label	byte
		db	28h,18h,8
		dw	2000h
		db	1,0fh,0,0eh
		db	63h
		db	5fh,4fh,50h,82h,54h,80h,0bfh,1fh

		db	0,41h,0,0,0,0,0,0
		db	9ch,8eh,8fh,28h,40h,96h,0b9h,0a3h,0ffh

		db	0,1,2,3,4,5,6,7
		db	8,9,0ah,0bh,0ch,0dh,0eh,0fh
		db	41h,0,0fh,0
		db	0,0,0,0,0,40h,5,0fh,0ffh


;============================================================================
;
;	AFTER THIS AREA IS NOT VIDEO_PARMS
;
;============================================================================
vga_video_parm_400_m2_3 label	byte
		db	50h,18h,10h
		dw	1000h
		db	0,3,0,2
		db	67h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,4fh,0dh,0eh,0,0,0,0
		db	9ch,8eh+DIRQ2,8fh,28h,1fh,96h,0b9h,0a3h,0ffh

		db	0,1,2,3,4,5,14h,7
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	0ch,0,0fh,8
		db	0,0,0,0,0,10h,0eh,0,0ffh


;============================================================================
;
;	ROM BIOS DATA AREA
;
abs0_segment	dw	abs0
vga_segment	dw	VGA_SEG
cga_segment	dw	CGA_SEG

crt_mode_set_tbl	label	byte
		db	2ch
		db	28h
		db	2dh
		db	29h
		db	2ah
		db	2eh
		db	1eh
		db	29h

dip_switch	label	byte
		db	0FFh	;0000 - Mono Pri. ,EGA Co 40 x 25
		db	0FFh	;0001 - Mono Pri. ,EGA Co 80 x 25
		db	0FFh	;0010 - Mono Pri. ,EGA Hi Res. (Same as 0001)
		db	0FFh	;0011 - Mono Pri. ,EGA Hi Res. Enchanced
		db	0FFh	;0100 - Co 40 x 25 Pri. ,EGA Mono
		db	0FFh	;0101 - Co 80 x 25 Pri. ,EGA Mono
		db	08Bh	;0110 - Mono Sec. ,EGA Co 40 x 25
		db	08Bh	;0111 - Mono Sec. ,EGA Co 80 x 25
		db	08Bh	;1000 - Mono Sec. ,EGA Hi Res. (Same as 0111)
		db	00Bh	;1001 - Mono Sec. ,EGA Hi Res. Enchanced
		db	048h	;1010 - Co 40 x 25 Sec. ,EGA Mono
		db	048h	;1011 - Co 80 x 25 Sec. ,EGA Mono
		db	0FFh	;Reserved
		db	0FFh	;Reserved
		db	0FFh	;Reserved
		db	0FFh	;Reserved


;============================================================================
;
;	SUMMING_COLOR :- Summing color value to gray cheade
;
;	input :	DH = red value
;		CH = green value
;		CL = blue value
;
;	output	cx:bx+8000h -> dh=ch=cl
;
blue_weight	dw	2666h		;= 11% (9380)
green_weight	dw	4B85h		;= 59% (19333)
red_weight	dw	0E14h		;= 30% (3604)

summing_color	proc	near

		push	bx
		mov	al,dh
		push	ax
		mov	al,ch
		push	ax
		mov	al,cl
		and	ax,003Fh		;6 bit
		xor	bx,bx
		xor	cx,cx
		mul	word ptr cs:red_weight	;blue = 11% (3604)
		add	bx,ax
		adc	cx,dx
		pop	ax
		and	ax,003fh
		mul	word ptr cs:green_weight;green = 59% (19333)
		add	bx,ax
		adc	cx,dx
		pop	ax
		and	ax,003fh
		mul	word ptr cs:blue_weight	;red = 30% (9380)
		add	bx,ax
		adc	cx,dx
		add	bx,bx		;double cx:bx
		adc	cx,cx		;
		add	bx,08000h	;bias
		adc	cx,00000h
		mov	dh,cl
		mov	ch,cl
		pop	bx
		ret

summing_color	endp


;============================================================================
;
;	RESET BIOS DATA
;	Input : BH = Font hight
;
reset_bios_data proc	near
		call	dds_abs0
		assume	ds:abs0
		mov	al,bh
		xor	ah,ah
		mov	_points,ax

		;
		;	Set Underline 
		;		
		dec	al
		mov	dx,_addr_6845
		mov	ah,al
		mov	al,vga_underline_loc
		cmp	_crt_mode,MONOCHROME
		jnz	reset_bios_data_1
		out	dx,ax

reset_bios_data_1:
		;
		;	Set Scan line
		;
		push	ax
		mov	al,vga_max_scan_line
		out	dx,al
		inc	dx
		in	al,dx
		and	al,0e0h
		or	ah,al
		dec	dx
		mov	al,vga_max_scan_line
		out	dx,ax
		pop	ax

		;
		;	Set cursor type
		;
		mov	cl,ah
		dec	ah
		mov	ch,ah
		cmp	cl,0dh
		jl	reset_bios_data_2
		sub	cx,0101h

reset_bios_data_2:
		mov	_cursor_mode,cx
		mov	ah,vga_cur_start
		call	out_cx@ah
		mov	ah,_crt_mode
		call	get_scan_line
		mov	bl,al
		mov	ax,200
		cmp	bl,SCAN_LINE_200
		jz	reset_bios_data_3

		mov	ax,350
		cmp	bl,SCAN_LINE_350
		jz	reset_bios_data_3
		mov	ax,400

reset_bios_data_3:
		cwd
		div	_points
		dec	ax
		mov	_rows,al
		inc	al
		sub	ah,ah
		mul	_points

		cmp	bl,SCAN_LINE_200
		jnz	reset_bios_data_4
		shl	ax,1

reset_bios_data_4:
		dec	ax
		mov	dx,_addr_6845
		mov	ah,al
		mov	al,vga_vert_disp
		out	dx,ax
		mov	al,_rows
		inc	al
		mul	byte ptr _crt_cols
		shl	ax,1
		add	ax,0100h
		mov	_crt_len,ax
		ret
reset_bios_data endp


;============================================================================
;
;	Save BIOS State :-
;	Input : ES:DX = pointer to save state buffer
;
save_bios_state_vga proc	near
		assume	ds:abs0
		push	es
		mov	di,bx
		mov	al,_equip_flag
		and	al,30h
		mov	es:[di],al
		inc	di
		lea	si,_crt_mode
		mov	cx,1eh
		repz	movsb
		lea	si,_rows
		mov	cx,7
		repz	movsb
		lea	si,dword ptr [_alt_tbl_ptr]
		cli
		call	move_dword
		lea	si,dword ptr [int05_ptr]
		call	move_dword
		lea	si,dword ptr [int1d_ptr]
		call	move_dword
		lea	si,dword ptr [int1f_ptr]
		call	move_dword
		lea	si,dword ptr [int43_ptr]
		call	move_dword
		sti
		pop	es
		ret

save_bios_state_vga endp


;============================================================================
;
;	Restord BIOS State :-
;	Input : ES:DX = pointer to save state buffer
;
restore_bios_state_vga	proc	near
		assume	ds:abs0
		mov	al,es:[bx]
		and	_equip_flag,0cfh
		or	_equip_flag,al
		push	es
		mov	ax,ds
		push	es
		pop	ds
		mov	si,bx
		mov	es,ax
		inc	si
		lea	di,_crt_mode
		mov	cx,1eh
		repz	movsb
		lea	di,_rows
		mov	cx,7
		repz	movsb
		lea	di,dword ptr [_alt_tbl_ptr]
		cli
		call	move_dword
		lea	di,dword ptr [int05_ptr]
		call	move_dword
		lea	di,dword ptr [int1d_ptr]
		call	move_dword
		lea	di,dword ptr [int1f_ptr]
		call	move_dword
		lea	di,dword ptr [int43_ptr]
		call	move_dword
		sti
		pop	es
		ret

restore_bios_state_vga	endp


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

vga_palette_color	label	byte	;length = 64
		db	00h,01h,02h,03h,04h,05h,06h,07h
		db	08h,09h,0ah,0bh,0ch,0dh,0eh,0fh
		db	10h,11h,12h,13h,14h,15h,16h,17h
		db	18h,19h,1ah,1bh,1ch,1dh,1eh,1fh
		db	20h,21h,22h,23h,24h,25h,26h,27h
		db	28h,29h,2ah,2bh,2ch,2dh,2eh,2fh
		db	30h,31h,32h,33h,34h,35h,36h,37h
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh

		;	vga palette color on monochrome monitor
		db	00h,05h,11h,1ch,08h,0bh,25h,28h
		db	02h,07h,1bh,20h,0fh,14h,28h,2ch
		db	0ch,11h,25h,2ah,14h,1eh,32h,36h
		db	0fh,13h,27h,2ch,1bh,20h,34h,39h
		db	06h,0bh,1fh,24h,13h,18h,2ch,30h
		db	09h,0dh,21h,26h,15h,1ah,2eh,33h
		db	13h,17h,2bh,30h,1fh,24h,38h,3dh
		db	0eh,18h,2dh,32h,20h,24h,38h,3fh

vga_palette_graph_color 	label	byte	;length = 64
		db	00h,01h,02h,03h,04h,05h,14h,07h
		db	00h,01h,02h,03h,04h,05h,14h,07h
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	00h,01h,02h,03h,04h,05h,14h,07h
		db	00h,01h,02h,03h,04h,05h,14h,07h
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh

vga_palette_graph_mono		label	byte	;length = 64
		db	00h,05h,11h,1ch,08h,0bh,14h,28h
		db	00h,05h,11h,1ch,08h,0bh,14h,28h
		db	0eh,18h,2dh,32h,20h,24h,38h,3fh
		db	0eh,18h,2dh,32h,20h,24h,38h,3fh
		db	00h,05h,11h,1ch,08h,0bh,14h,28h
		db	00h,05h,11h,1ch,08h,0bh,14h,28h
		db	0eh,18h,2dh,32h,20h,24h,38h,3fh
		db	0eh,18h,2dh,32h,20h,24h,38h,3fh

vga_palette_mono	label	byte	;length = 64
		db	00h,00h,00h,00h,00h,00h,00h,00h
		db	07h,07h,07h,07h,07h,07h,07h,07h
		db	07h,07h,07h,07h,07h,07h,07h,07h
		db	3fh,3fh,3fh,3fh,3fh,3fh,3fh,3fh
		db	00h,00h,00h,00h,00h,00h,00h,00h
		db	07h,07h,07h,07h,07h,07h,07h,07h
		db	07h,07h,07h,07h,07h,07h,07h,07h
		db	3fh,3fh,3fh,3fh,3fh,3fh,3fh,3fh

vga_palette_m13_color	label	byte	;length = 16
		db	00h,01h,02h,03h,04h,05h,14h,07h
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh

vga_palette_m13_mono	label	byte	;length = 16
		db	00h,05h,11h,1ch,08h,0bh,14h,28h
		db	0eh,18h,2dh,32h,20h,24h,38h,3fh

vga_palette_m13_gray	label	byte
		db	00h,05h,08h,0bh,0eh,11h,14h,18h
		db	1ch,20h,24h,28h,2dh,32h,38h,3fh

vga_palette_m13_216	label	byte		;length = 216
		db	00h,10h,1fh,2fh,3fh,3fh,3fh,3fh
		db	3fh,3fh,3fh,3fh,3fh,2fh,1fh,10h
		db	00h,00h,00h,00h,00h,00h,00h,00h
		db	1fh,27h,2fh,37h,3fh,3fh,3fh,3fh
		db	3fh,3fh,3fh,3fh,3fh,37h,2fh,27h
		db	1fh,1fh,1fh,1fh,1fh,1fh,1fh,1fh
		db	2dh,31h,36h,3ah,3fh,3fh,3fh,3fh
		db	3fh,3fh,3fh,3fh,3fh,3ah,36h,31h
		db	2dh,2dh,2dh,2dh,2dh,2dh,2dh,2dh
		db	00h,07h,0eh,15h,1ch,1ch,1ch,1ch
		db	1ch,1ch,1ch,1ch,1ch,15h,0eh,07h
		db	00h,00h,00h,00h,00h,00h,00h,00h
		db	0eh,11h,15h,18h,1ch,1ch,1ch,1ch
		db	1ch,1ch,1ch,1ch,1ch,18h,15h,11h
		db	0eh,0eh,0eh,0eh,0eh,0eh,0eh,0eh
		db	14h,16h,18h,1ah,1ch,1ch,1ch,1ch
		db	1ch,1ch,1ch,1ch,1ch,1ah,18h,16h
		db	14h,14h,14h,14h,14h,14h,14h,14h
		db	00h,04h,08h,0ch,10h,10h,10h,10h
		db	10h,10h,10h,10h,10h,0ch,08h,04h
		db	00h,00h,00h,00h,00h,00h,00h,00h
		db	08h,0ah,0ch,0eh,10h,10h,10h,10h
		db	10h,10h,10h,10h,10h,0eh,0ch,0ah
		db	08h,08h,08h,08h,08h,08h,08h,08h
		db	0bh,0ch,0dh,0fh,10h,10h,10h,10h
		db	10h,10h,10h,10h,10h,0fh,0dh,0ch
		db	0bh,0bh,0bh,0bh,0bh,0bh,0bh,0bh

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
;	END LOAD PALETTE
;
end_load_palette	proc	near
		call	read_status_port
		mov	dl,LOW VGA_ATTRIBUTE_ADDR
		mov	al,20h
		out	dx,al
		ret
end_load_palette	endp

;============================================================================
;
;	WRITE SINGLE PEL :- Write one palette to DDC
;	Input : DH = Red
;		CH = Green
;		CL = Blue
;
write_1_PEL_vga proc	near
		push	dx
		mov	al,bl
		mov	dx,VGA_PEL_ADDR_WRITE
		out	dx,al
		mov	dx,VGA_PEL_DATA
		pop	ax

		mov	al,ah
		pushf
		cli
		out	dx,al		;Red
		jmp	write_1_PEL_vga_1

write_1_PEL_vga_1:
		mov	al,ch		;Green
		out	dx,al
		jmp	write_1_PEL_vga_2

write_1_PEL_vga_2:
		mov	al,cl		;Blue
		out	dx,al
		popf
		mov	dx,ax		;DH = red,DL = Blue
		ret

write_1_PEL_vga endp


;============================================================================
;
;	WRITE PEL :- Write set of palette to DDC
;
write_PEL_vga	proc	near
		mov	ax,dx

write_PEL_vga_1:
		push	cx
		mov	dh,es:[bx]
		inc	bx
		mov	ch,es:[bx]
		inc	bx
		mov	cl,es:[bx]
		inc	bx
		push	bx
		mov	bx,di
		push	ax
		test	ax,3
		jz	write_PEL_vga_2
		call	summing_color

write_PEL_vga_2:
		call	write_1_PEL_vga
		pop	ax
		pop	bx
		pop	cx
		inc	di
		loop	write_PEL_vga_1
		ret

write_PEL_vga	endp


;============================================================================
;
;	WRITE SINGLE PALETTE :- Write one palette
;	Input : DX    = Status port
;		AH    = Palette index number
;		AL    = Palette value
;
write_1_pal_vga proc	near
		push	dx
		push	bx
		mov	bx,ax		;Save AX
		call	check_vsync_vga
		pushf
		cli
		in	al,dx		;Send IOR to select address
		mov	dl,LOW VGA_ATTRIBUTE_ADDR
		mov	ax,bx		;Recall AX

		xchg	al,ah
		out	dx,al		;Select palette index

		xchg	al,ah
		out	dx,al		;Write paletet vaule

		mov	al,20h		;Send IOW to load data palette
		out	dx,al
		popf
		pop	bx
		pop	dx
		ret

write_1_pal_vga endp


;============================================================================
;
;	WRITE PALETTE :- Write set of palettes
;	Input : DX    = Status port
;		ES:BX = Palette table
;		BP    = ??
;		DI    = start palette
;
write_pal_vga	proc	near
		push	dx			;Save status port
		in	al,dx			;Send IOR select address
		mov	ax,di
		xchg	ah,al

write_pal_vga_1:
		cmp	ah,10h			;AH = palette number
		jz	write_pal_vga_2
		jg	write_pal_vga_4
		mov	al,es:[bx]		;AL = paletet vaule
		pop	dx			;Status port
		push	dx
		call	write_1_pal_vga
		inc	ah
		inc	bx
		loop	write_pal_vga_1

write_pal_vga_2:
		or	bp,bp
		jz	write_pal_vga_3
		inc	bx

write_pal_vga_3:
		inc	ah
		mov	al,es:[bx]
		pop	dx
		call	write_1_pal_vga
		ret

write_pal_vga_4:
		pop	dx
		ret

write_pal_vga	endp

;============================================================================
;
;	WRITE PALETTE COLOR :- Write palettes to color mode
;	Input : CX    = Count
;		CS:SI = PEL DAC value tabel
;
write_pal_vga_color	proc	near
		mov	cs:conv_attr_flag,OFF	;turn off convert attr flag
		mov	bl,0		;Set start PEL index

write_pal_vga_color_1:
		push	cx		;Save PEL count
		mov	bh,3		;Set local count for 18 bit PEL
		mov	ah,cs:[si]	;Read red value
		inc	si

write_pal_vga_color_2:
		mov	al,0
		test	ah,00000100b	;4
		jz	write_pal_vga_color_3
		add	al,00101010b	;2ah

write_pal_vga_color_3:
		test	ah,00100000b	;20h
		jz	write_pal_vga_color_4
		add	al,00010101b	;15h

write_pal_vga_color_4:
		push	ax
		shl	ah,1		;* 2
		dec	bh
		jnz	write_pal_vga_color_2
		pop	ax
		mov	cl,al		;Blue
		pop	ax
		mov	ch,al		;Green
		pop	ax
		mov	dh,al		;Red
		push	si
		push	bx		;Save BL
		xor	bh,bh
		call	write_1_PEL_vga
		pop	bx
		pop	si
		inc	bl
		pop	cx
		cmp	bl,cl
		jl	write_pal_vga_color_1
		ret

write_pal_vga_color	endp


;============================================================================
;
;	WRITE PALETTE MONO :- Write palettes to mono mode
;	Input : CX    = Count
;
write_pal_vga_mono	proc	near
		mov	cs:conv_attr_flag,OFF	;turn off convert attr flag
		add	cx,bx

write_pal_vga_mono_1:
		push	cx
		mov	cl,cs:[si]
		mov	ch,cl
		mov	dh,cl
		push	si
		push	bx
		call	write_1_PEL_vga
		pop	bx
		pop	si
		inc	si
		inc	bx
		pop	cx
		cmp	bx,cx
		jl	write_pal_vga_mono_1
		ret
write_pal_vga_mono	endp


;============================================================================
;
;	WRITE PALETTE MODE 13 :- Write palettes in mode 13
;	Input : CX    = Count
;		BX    = Start palette
;
write_pal_vga_m13	proc	near
		mov	bp,bx
		mov	cx,9
		mov	si,offset vga_palette_m13_216

write_pal_vga_m13_1:
		push	cx
		mov	bx,0

write_pal_vga_m13_2:
		push	bx
		mov	dh,cs:[bx+si]
		add	bl,8
		cmp	bl,18h
		jl	write_pal_vga_m13_3
		sub	bl,18h

write_pal_vga_m13_3:
		mov	cl,cs:[bx+si]
		add	bl,8
		cmp	bl,18h
		jl	write_pal_vga_m13_4
		sub	bl,18h

write_pal_vga_m13_4:
		mov	ch,cs:[bx+si]
		push	si
		push	ax
		mov	bx,bp
		test	al,3
		jz	write_pal_vga_m13_5
		call	summing_color

write_pal_vga_m13_5:
		call	write_1_PEL_vga
		pop	ax
		pop	si
		inc	bp
		pop	bx
		inc	bl
		cmp	bl,18h
		jl	write_pal_vga_m13_2
		add	si,18h
		pop	cx
		loop	write_pal_vga_m13_1
		ret

write_pal_vga_m13	endp


;============================================================================
;
;	INIT PALETTE :- Initialize palette value
;	Input : BL    = Scan line type
;		AL    = bit 0 = SUMMING_ENABLE
;			    1 = MONO ANALOG ATTACHED
;			note AL = 0 normal color load
;		AH    = CRT mode
;
init_pal_vga	proc	near
		push	ax
		mov	dx,VGA_PEL_MASK 	;PEL MASK must be 0FFh
		in	al,dx
		cmp	al,0ffh
		jz	init_pal_vga_1
		mov	al,0ffh
		out	dx,al

init_pal_vga_1:
		cmp	bl,SCAN_LINE_200		;200 scan line ?
		mov	cx,64
		jz	init_pal_vga_4
		pop	ax
		push	ax
		cmp	ah,COLOR_MODE_F
		jz	init_pal_vga_2
		cmp	ah,MONOCHROME
		jnz	init_pal_vga_3

init_pal_vga_2:
		mov	si,offset vga_palette_mono
		jmp	init_pal_vga_7

init_pal_vga_3:
		mov	si,offset vga_palette_color
		jmp	init_pal_vga_6

init_pal_vga_4:
		pop	ax
		push	ax
		cmp	ah,COLOR_MODE_13
		jz	init_pal_vga_5
		mov	si,offset vga_palette_graph_color
		jmp	init_pal_vga_6

init_pal_vga_5:
		;
		;	Set palette for mode 13
		;
		pop	ax
		push	ax
		mov	bx,32		;start write at offset 32
		call	write_pal_vga_m13

		mov	si,offset vga_palette_m13_gray
		mov	cx,16
		mov	bx,16		;start write at offset 16
		call	write_pal_vga_mono

		mov	si,offset vga_palette_m13_color
		mov	cx,16
		mov	bx,0		;start write at offset 0
		pop	ax
		push	ax
		test	al,3		; 3 = mono + summing
		jz	init_pal_vga_7

		add	si,16		;skip to vga_palette_m13_mono
		call	write_pal_vga_mono
		pop	ax
		jmp	init_pal_vga_x

init_pal_vga_6:
		;
		;	Set palette for other graphic mode
		;
		pop	ax
		push	ax
		test	al,3		; 3 = mono + summing
		jz	init_pal_vga_7

		add	si,64
		mov	cx,64
		mov	bx,0
		call	write_pal_vga_mono
		pop	ax
		jmp	init_pal_vga_x

init_pal_vga_7:
		pop	ax
		call	write_pal_vga_color

init_pal_vga_x:
		ret

init_pal_vga	endp


;============================================================================
;
;	Set One palette
;
set_palette_vga proc	near
		push	bp
		push	ds
		push	es
		call	dds_abs0
		assume	ds:abs0

		xor	bp,bp
		les	di,dword ptr _alt_tbl_ptr
		add	di,video_dynamic_tbl_ptr
		les	di,dword ptr es:[di]
		mov	ax,es
		or	ax,di
		jz	set_pal_00_1
		inc	bp

set_pal_00_1:
		call	read_status_port
		mov	ah,bl
		mov	al,bh
		call	get_status_port
		call	write_1_pal_vga
		call	end_load_palette
		or	bp,bp
		jz	set_pal_00_2
		mov	al,bh
		sub	bh,bh
		add	di,bx
		mov	es:[di],al

set_pal_00_2:
		pop	es
		pop	ds
		pop	bp
		ret
set_palette_vga endp


;============================================================================
;
;	GET DDC POINTER :- Return in ES:SI
;
get_ddc_ptr	proc	near
		assume	ds:abs0
		les	si,dword ptr _alt_tbl_ptr
		les	si,dword ptr es:[si].video_data_ptr_2
		les	si,dword ptr es:[si].video_dcc_table_ptr
		ret
get_ddc_ptr	endp


;============================================================================
;
;	Get video parms :- Get Video parameter from BIOS Dato
;	Return in ES:BX
;	* Note DS is changed to abs0 segment
;
get_vga_video_parms proc	near
		call	dds_abs0
		assume	ds:abs0
		les	bx,dword ptr _alt_tbl_ptr
		les	bx,dword ptr es:[bx]
		ret
get_vga_video_parms endp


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
;	FIND MATCH MODE
;	Input  : ES:BX = vga video parameter
;		 SI    = Byte of mode offset
;
find_match_mode proc	near
		mov	al,es:[bx+si]
		cmp	al,0ffh
		jz	find_match_mode_1
		cmp	al,ah
		jz	find_match_mode_2
		inc	si
		jmp	find_match_mode

find_match_mode_1:
		stc
		ret

find_match_mode_2:
		clc
		ret
find_match_mode endp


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
;	CHECK GRAPHIC MODE
;	Input  : AH = CRT mode
;	Return : Zero flag set if it is a text mode
;
NO_GRAPH_FONT		=	0
SELECT_GRAPH_FONT8X8	=	1
SELECT_GRAPH_FONT8X14	=	2
SELECT_GRAPH_FONT8X16	=	3

graph_font_tbl	label	byte
		db	NO_GRAPH_FONT			; 0
		db	NO_GRAPH_FONT			; 1
		db	NO_GRAPH_FONT			; 2
		db	NO_GRAPH_FONT			; 3
		db	SELECT_GRAPH_FONT8X8		; 4
		db	SELECT_GRAPH_FONT8X8		; 5
		db	SELECT_GRAPH_FONT8X8		; 6
		db	NO_GRAPH_FONT			; 7
		db	SELECT_GRAPH_FONT8X16		; 8
		db	SELECT_GRAPH_FONT8X8		; 9
		db	SELECT_GRAPH_FONT8X8		;0A
		db	SELECT_GRAPH_FONT8X8		;0B
		db	SELECT_GRAPH_FONT8X8		;0C
		db	SELECT_GRAPH_FONT8X8		;0D
		db	SELECT_GRAPH_FONT8X8		;0E
		db	SELECT_GRAPH_FONT8X14		;0F
		db	SELECT_GRAPH_FONT8X14		;10
		db	SELECT_GRAPH_FONT8X16		;11
		db	SELECT_GRAPH_FONT8X16		;12
		db	SELECT_GRAPH_FONT8X8		;13

check_graph_mode	proc	near
		push	ax
		push	si
		xchg	al,ah
		xor	ah,ah
		mov	si,ax
		cmp	byte ptr cs:[si+graph_font_tbl],NO_GRAPH_FONT
		pop	si
		pop	ax
		ret
check_graph_mode	endp

;============================================================================
;
;	GET GRAPHIC FONT POINTER
;	Input  : AH = CRT mode
;	Return : ES:BX = Color Graphic font pointer
;
get_graph_font_ptr	proc	near
		push	si
		xchg	al,ah
		xor	ah,ah
		mov	si,ax
		mov	al,cs:[si+graph_font_tbl]

		lea	si,cs:[active_font8x8]
		cmp	al,SELECT_GRAPH_FONT8X8
		je	get_graph_font_ptr_x

		lea	si,cs:[active_font8x14]
		cmp	al,SELECT_GRAPH_FONT8X14
		je	get_graph_font_ptr_x

		lea	si,cs:[active_font8x16]
		cmp	al,SELECT_GRAPH_FONT8X16
		je	get_graph_font_ptr_x
		mov	si,0ffffh

get_graph_font_ptr_x:
		les	bx,dword ptr cs:[si]
		pop	si
		ret
get_graph_font_ptr	endp


;============================================================================
;
;	Copy Palette Table :- Copy palette table
;	Input  : ES:BX = CRT parms pointer
;
copy_palette_set	proc	near
		assume	ds:abs0
		mov	si,bx
		add	si,vga_crtp_attr_ctrl
		push	ds
		push	es
		les	di,dword ptr _alt_tbl_ptr
		les	di,dword ptr es:[di].video_dynamic_tbl_ptr
		mov	ax,es
		or	ax,di
		jz	copy_palette_set_x
		pop	ds
		push	ds
		mov	cx,16			;Copy EGA palette
		repz	movsb
		inc	si
		movsb

copy_palette_set_x:
		pop	es
		pop	ds
		ret

copy_palette_set	endp


;============================================================================
;
;	SET TEXT FONT PARAMETER :-
;	Input : AH = CRT mode
;		AL = Scan line type
;		BL = Select block
;
;	Return: ES:BP = Font pointer
;		BH = Font hight
;		CX = Number of font to load = 256
;		DX = Font offset to load    = 0
;		BL bit 7 = 1 font high is more then 8
;
set_text_font_parm	proc	near
		cmp	al,SCAN_LINE_200
		jz	set_text_font_parm_1
		cmp	al,SCAN_LINE_400
		jz	set_text_font_parm_2

		les	bp,dword ptr cs:[active_font8x14]
		mov	bh,14
		cmp	ah,MONOCHROME
		jnz	set_text_font_parm_3
		or	bl,80h
		jmp	set_text_font_parm_3

set_text_font_parm_1:
		les	bp,dword ptr cs:[active_font8x8]
		mov	bh,8
		jmp	set_text_font_parm_3

set_text_font_parm_2:
		les	bp,dword ptr cs:[active_font8x16]
		mov	bh,16
		or	bl,80h

set_text_font_parm_3:
		mov	cx,0100h
		mov	dx,0
		ret

set_text_font_parm	endp

page
;============================================================================
;
;	Get scan line :- Get scan line from current setting
;	Input  : AH = CRT mode
;	Return : AL = scan line type
;
SCAN_LINE_200	=	0
SCAN_LINE_350	=	1
SCAN_LINE_400	=	2
SCAN_LINE_480	=	3

get_scan_line	proc	near

		assume	ds:abs0
		push	si
		mov	si,ax			;AH = CRT mode
		shr	si,1			;Make index by SI
		shr	si,1
		shr	si,1
		shr	si,1
		shr	si,1
		shr	si,1
		shr	si,1
		shr	si,1
		shl	si,1
		cmp	si,get_scan_line_end		;=28h
		jnb	get_scan_line_1
		jmp	word ptr cs:[si+get_scan_line_tbl]

get_scan_line_tbl	label	word
		dw	get_scan_line_1 		; 0
		dw	get_scan_line_1 		; 1
		dw	get_scan_line_1 		; 2
		dw	get_scan_line_1 		; 3
		dw	get_scan_line_200		; 4
		dw	get_scan_line_200		; 5
		dw	get_scan_line_200		; 6
		dw	get_scan_line_1 		; 7
		dw	get_scan_line_400		; 8
		dw	get_scan_line_200		; 9
		dw	get_scan_line_200		;0A
		dw	get_scan_line_200		;0B
		dw	get_scan_line_200		;0C
		dw	get_scan_line_200		;0D
		dw	get_scan_line_200		;0E
		dw	get_scan_line_350		;0F
		dw	get_scan_line_350		;10
		dw	get_scan_line_480		;11
		dw	get_scan_line_480		;12
		dw	get_scan_line_200		;13
get_scan_line_end	=	$-offset get_scan_line_tbl

get_scan_line_1:
		assume	ds:abs0
		test	_ext_info,USE_FONT_8X16
		jnz	get_scan_line_400
		mov	al,_info_3
		and	al,0Fh
		cmp	al,3			;IS it EGA Hi Res. mode ?
		jz	get_scan_line_350	;Yes.
		cmp	al,9			;IS it EGA Hi Res. mode ?
		jz	get_scan_line_350	;Yes.
		cmp	ah,MONOCHROME
		jz	get_scan_line_350
		jmp	get_scan_line_200

get_scan_line_480:
		mov	al,SCAN_LINE_480
		jmp	get_scan_line_x

get_scan_line_400:
		mov	al,SCAN_LINE_400
		jmp	get_scan_line_x

get_scan_line_350:
		mov	al,SCAN_LINE_350
		jmp	get_scan_line_x

get_scan_line_200:
		mov	al,SCAN_LINE_200

get_scan_line_x:
		pop	si
		ret

get_scan_line	endp


page
;============================================================================
;
;	Make Base :- Find proper video parameter
;	Input  : AH = CRT mode
;		 AL = Scan line type
;
;	Return : BX = True offset to Video parms. pointer
;		 CX = Bios offset (extend from original)
;
make_base_vga	proc	near
		assume	ds:abs0
		push	bp
		push	ax
		push	ax
		mov	bp,offset vga_video_parm_tbl
		and	ax,0Fh			;Keep only scan line type
		shl	ax,1			;Get scan line table
		add	bp,ax
		mov	bp,cs:[bp]
		pop	ax
		xchg	al,ah
		xor	ah,ah
		shl	ax,1
		add	bp,ax			;Bias with CRT mode
		mov	bp,cs:[bp]
		sub	bp,offset vga_video_parm_200_m0
		add	bx,bp
		mov	cx,bp
		pop	ax
		pop	bp
		ret
make_base_vga	endp

;============================================================================
;
;	WAIT_VSYNC:- Wait for vsync
;	Input  : none
;	Return : none
;
wait_vsync	proc	near
		push	ax
		push	bx
		push	cx
		push	dx

		call	get_status_port		;Return DX = port
		call	check_vsync_vga

		pop	dx
		pop	cx
		pop	bx
		pop	ax
		ret
wait_vsync	endp

;============================================================================
;
;	INIT_VGA :- Initialize VGA register
;	Input  : ES:BX = vga video parameter
;		 DI    = addr_6845
;	Return : DX    = addr_6845+6 = status_port
;
init_vga	proc	near

		call	wait_vsync

		;	Asynchronous Reset
		mov	dx,VGA_SEQUENCE_ADDR
		mov	ax,0100h+vga_reset
		pushf
		cli				;Disable interrupt
		out	dx,ax

		push	bx
		add	bx,vga_crtp_seq_ctrl	;Pointer to sequencer set
		mov	cx,VGA_CRTP_SEQ_CTRL_TOTAL
		mov	al,vga_clock_mode
		call	out_string
		pop	bx

		mov	dl,LOW VGA_MISC_OUTPUT_WRITE
		mov	al,es:[bx].vga_crtp_misc_write
		out	dx,al

		;	Synchronous Reset
		mov	dl,LOW VGA_SEQUENCE_ADDR
		mov	ax,0300h+vga_reset
		out	dx,ax
		popf			;Enable interrupt again

		mov	dx,di		;DI = addr_6845 CRT Controller
		mov	al,vga_vert_end_retrace
		xor	ah,ah		;Set Bit 7 = 0 allow set R0-7
		or	ah,DIRQ2	;Disable IRQ 2 for Other VGA Compatible
		out	dx,ax
		push	bx
		add	bx,vga_crtp_crt_ctrl
		or	es:[bx].vga_vert_end_retrace,DIRQ2
		mov	cx,VGA_CRT_CTRL_TOTAL
		xor	al,al
		call	out_string
		pop	bx

		mov	dx,di		;DI = addr_6845
		add	dl,6		;Point to status reg.
		push	dx
		pushf
		cli			;Must disable interrupt
		in	al,dx		;Send IOR to select ATTRIBUTE ADDR.
		mov	dl,LOW VGA_ATTRIBUTE_ADDR
		mov	al,vga_attr_mode_ctrl
		out	dx,al
		mov	al,es:[bx].vga_crtp_attr_ctrl.vga_attr_mode_ctrl
		out	dx,al

		mov	al,vga_color_plan_enable
		out	dx,al
		mov	al,es:[bx].vga_crtp_attr_ctrl.vga_color_plan_enable
		out	dx,al

		mov	al,vga_horz_pel_panning
		out	dx,al
		mov	al,es:[bx].vga_crtp_attr_ctrl.vga_horz_pel_panning
		out	dx,al
		popf			;Enable interrupt again

		push	bx
		mov	dl,LOW VGA_GRAPHICS_ADDR
		add	bx,vga_crtp_graph_ctrl
		mov	cx,VGA_GRAPH_CTRL_TOTAL
		xor	al,al
		call	out_string
		pop	bx
		pop	dx
		ret

init_vga	endp

;============================================================================
;
;	INIT_NORM_VGA :- Initialize VGA register to normal text mode
;
init_norm_vga	proc	near

		push	bp
		push	ds

		call	dds_abs0
		assume	ds:abs0

		mov	bx,offset vga_video_parm_400_m7
		cmp	_crt_mode,MONOCHROME
		je	init_norm_vga_1
		mov	bx,offset vga_video_parm_400_m2_3

init_norm_vga_1:
		mov	ax,cs
		mov	es,ax
		mov	di,_addr_6845
		call	init_vga

		xor	al,al			;DX = addr_6845+6=status port
		out	dx,al			;disable screen
		cli
		in	al,dx
		mov	dx,VGA_ATTRIBUTE_ADDR
		mov	al,vga_color_select
		out	dx,al
		xor	al,al
		out	dx,al
		sti

		mov	ah,20h			;Turn off screen
		call	blank_screen
		push	ax

		test	_ext_info,DISABLE_LOAD_PAL
		jnz	init_norm_vga_2 	;jump to enable screen

		;
		;	Set paletette color
		;
		mov	cx,16h			;16h ????
		xor	di,di
		mov	bp,1
		push	bx
		add	bx,vga_crtp_attr_ctrl
		call	get_status_port 	;Get DX = status port
		call	write_pal_vga
		pop	bx

		;
		;	Copy palette color form video parms to dynamic save
		;
		call	copy_palette_set
		mov	ah,_crt_mode
		call	get_scan_line
		mov	bl,al
		mov	al,_ext_info
		and	al,(MONO_ANALOG_ATTACHED+SUMMING_ENABLE)
		shr	al,1
		call	init_pal_vga

init_norm_vga_2:;
		;
		;	Load font in text mode
		;
		pop	ax
		call	blank_screen

		mov	cx,_addr_6845
		call	enable_font_ram 	;Enable load font

		mov	ah,_crt_mode
		call	get_scan_line		;Return Scan line in AL
		mov	bl,0			;Select block 0
		call	set_text_font_parm	;Return ES:BP = font pointer
		mov	ax,VGA_SEG
		call	load_ram_font_vga

		;
		;	End load text font
		;
		call	dds_abs0
		assume	ds:abs0
		mov	cx,_addr_6845
		call	disable_font_ram

init_norm_vga_3:;
		;
		;	Load overwrite external palette
		;
		call	dds_abs0
		assume	ds:abs0

		push	es
		push	bx
		mov	ax,cs
		mov	es,ax
		mov	bx,offset vga_norm_PEL_color
		mov	cx,10h
		mov	di,0
		mov	dl,_ext_info
		and	dl,(MONO_ANALOG_ATTACHED+SUMMING_ENABLE)
		shr	dl,1
		call	write_PEL_vga
		pop	bx
		pop	es

		call	end_load_palette

		pop	ds
		pop	bp
		ret
init_norm_vga	endp


;============================================================================
;
;	INIT_THAI_VGA :- Initialize VGA register to Thai text mode
;
init_thai_vga	proc	near

		push	bp
		push	ds

		call	dds_abs0
		assume	ds:abs0

		mov	bx,offset thai_vga_video_color_parm
init_thai_vga_1:
		mov	ax,cs
		mov	es,ax
		push	es
		push	bx

		mov	di,_addr_6845
		call	init_vga

		xor	al,al			;DX = addr_6845+6=status port
		out	dx,al			;disable screen
		cli
		in	al,dx
		mov	dx,VGA_ATTRIBUTE_ADDR
		mov	al,vga_color_select
		out	dx,al
		xor	al,al
		out	dx,al
		sti

		mov	ah,20h			;Turn off screen
		call	blank_screen
		push	ax			;Save CRT enable value

		;
		;	Clear garbage on screen
		;
		call	clear_disp_page

		test	_ext_info,DISABLE_LOAD_PAL
		jnz	init_thai_vga_2 	;jump to enable screen

		;
		;	Set paletette color
		;
		mov	cx,16h			;16h ????
		xor	di,di
		mov	bp,1
		push	bx
		add	bx,vga_crtp_attr_ctrl
		call	get_status_port 	;Get DX = status port
		call	write_pal_vga
		pop	bx

		;
		;	Copy palette color form video parms to dynamic save
		;
		call	copy_palette_set
		mov	ah,_crt_mode
		call	get_scan_line
		mov	bl,al
		mov	al,_ext_info
		and	al,(MONO_ANALOG_ATTACHED+SUMMING_ENABLE)
		shr	al,1
		call	init_pal_vga

init_thai_vga_2:;
		;
		;	Load font in text mode
		;
		pop	ax
		test	cs:refresh_flag,SWAP_SCREEN
		jnz	init_thai_vga_2a
		call	blank_screen

init_thai_vga_2a:;
		mov	cx,_addr_6845
		call	enable_font_ram 	;Enable load font

		;
		;	Load thai font 25
		;
		mov	bh,FONT_SIZE	;Byte per character
		mov	bl,SELECT_FONT1 ;Select font 1 block (2)
		mov	cx,256		;Character count (full set)
		mov	dx,0000h	;Start offset at character
		les	bp,dword ptr cs:[active_font25_1]
		mov	ax,VGA_SEG
		call	load_ram_font_vga

		mov	bh,FONT_SIZE	;Byte per character
		mov	bl,SELECT_FONT2 ;Select font 2 block (3)
		mov	cx,256		;Character count (full set)
		mov	dx,0000h	;Start offset at character
		les	bp,dword ptr cs:[active_font25_2]
		mov	ax,VGA_SEG
		call	load_ram_font_vga

		;D1-D0 = 10,use block 2 when bit 3 = 0
		;D3-D2 = 11,use block 3 when bit 3 = 1
		mov	bl,(SELECT_FONT2 SHL 2)+SELECT_FONT1
		call	set_block_vga

		;
		;	If user use command for disable video check
		;	we must set mode the same as VGA
		;
		cmp	cs:[disable_adp_check],ON
		jne	init_thai_vga_2b

		mov	bx,0712h		;Enable 512 charset
		call	set_palette_vga

init_thai_vga_2b:;
		;
		;	Because set_palette_vga will change Cirrus Logic
		;	VGA to emuate attribute mode (that hard to read)
		;	So we must skup set_palette_vga (font map seem OK)
		;	and we must make sure that current state is in
		;	Automap mode by set it
		;
		push	dx
		push	ax

		mov	dx,EXTEND_VGA_PORT
		mov	al,PNLCTL2	;Panel Control Register 2
		out	dx,al
		jmp	short $+2
		
		inc	dx
		in	al,dx		;Also read current state

		or	al,PN_AUTOMAP	;Turn on Automap
		mov	ah,al		;save in ah

		dec	dx		;Back to index port
		mov	al,PNLCTL2	;Panel Control Register 2
		out	dx,al
		jmp	short $+2
		
		inc	dx
		mov	al,ah
		out	dx,al		;Set it

		pop	dx
		pop	ax

		;
		;	End load text font
		;
		call	dds_abs0
		assume	ds:abs0
		mov	cx,_addr_6845
		call	disable_font_ram

;
; ext_ino at 40:89
;USE_BLANK_BG		=	00100000b	;Select blink background
;USE_FONT_8X16		=	00010000b	;Select 8 x 16 font text mode
;DISABLE_LOAD_PAL	=	00001000b	;Default Palette Loading
;MONO_ANALOG_ATTACHED	=	00000100b	;Monochrome attached
;SUMMING_ENABLE		=	00000010b	;Video Summing Enable	
;ALL_MODE_ACTIVE	=	00000001b	;ALL video mode active	
; 
;if IBM VGA + COLOR MONITOR		ext_info = 11h 
;if IBM VGA + MONO  MONITOR		ext_info = 17h 
;if IBM VGA + PC Viewer 480GS		ext_info = 11h = color
;if ACER 1100LX + LCD MONITOR		ext_info = 11h = color
;if ACER 1100LX + COLOR MONITOR		ext_info = 11h 
;if ACER 1100LX + MONO MONITOR		ext_info = 17h 
;if ACER VGA 915V + COLOR MONITOR	ext_info = 10h 
;if ACER VGA 915V + MONO MONITOR	ext_info = 16h 
;if ACER VGA 8211 + COLOR MONITOR	ext_info = 10h 
;if ACER VGA 8211 + MONO MONITOR	ext_info = 11h = can't detect mono monitor
;
		;
		;	Load overwrite external palette
		;
		cmp	cs:enable_use_bw,ON
		jne	init_thai_vga_3

		;
		;	Fource Black & White
		;
		mov	ax,cs
		mov	es,ax
		mov	bx,offset thai_bw_PEL	;bw pal
		mov	cx,10h
		mov	di,0
		mov	dl,_ext_info
		and	dl,(MONO_ANALOG_ATTACHED+SUMMING_ENABLE)
		and	dl,NOT (MONO_ANALOG_ATTACHED+SUMMING_ENABLE)
		shr	dl,1
		call	write_PEL_vga

		mov	cs:conv_attr_flag,ON	;turn on convert attr flag
		jmp	init_thai_vga_4

init_thai_vga_3:
		test	_ext_info,MONO_ANALOG_ATTACHED+SUMMING_ENABLE
		jz	init_thai_vga_3b	;color pal

init_thai_vga_3a:
		mov	si,offset thai_mono_PEL
		mov	cx,16
		mov	bx,0
		call	write_pal_vga_mono
		mov	cs:conv_attr_flag,ON	;turn on convert attr flag
		jmp	init_thai_vga_4
		
init_thai_vga_3b:
		mov	ax,cs
		mov	es,ax
		mov	bx,offset thai_color_PEL
		mov	cx,10h
		mov	di,0
		mov	dl,_ext_info
		and	dl,(MONO_ANALOG_ATTACHED+SUMMING_ENABLE)
		shr	dl,1
		call	write_PEL_vga

init_thai_vga_4:
		call	end_load_palette

init_thai_vga_x:
		pop	bx			;Return crt parms
		pop	es
		pop	ds
		pop	bp
		ret
init_thai_vga	endp


;============================================================================
;
;	INIT_THAI_TEXT_VGA :- Initialize VGA register to Thai text mode
;
init_thai_text_vga	proc	near

		assume	ds:abs0
		call	init_thai_vga	;set mode & font
		call	init_refresh

		;
		;	Get cursor mode
		;
		mov	ax,word ptr es:[bx].vga_crtp_crt_ctrl.vga_cur_start
		xchg	al,ah
		and	ah,NOT (20h)	;cut hide cursor bit
;		
; * correct bug when program read cursor size and save it
; so we use emulate cursor size
;		
		mov	ax,0607h	;standard color cursor size	
		mov	_cursor_mode,ax

		test	_info,NOT_CLEAR_CRT
		jnz	init_thai_text_vga_x

		;
		;	Clear video screen
		;
		call	clear_screen_thai

init_thai_text_vga_x:
		ret

init_thai_text_vga	endp


page
;============================================================================
;
;	CHAR_LOAD :- Character Generator load
;	
row_table	label	byte
		db	00h
		db	0Eh
		db	19h
		db	2Bh

char_load_vga	proc	near

		push	bp
		push	ds
		call	dds_abs0
		assume	ds:abs0
		
		;
		;	AL = 0 User Alpha load
		;
		cmp	al,0
		jnz	char_load_vga_1
		jmp	char_load_vga_16

char_load_vga_1:;
		;	AL = 1 Load ROM 8x14
		;
		cmp	al,1
		jnz	char_load_vga_2
		jmp	char_load_vga_16

char_load_vga_2:;
		;	AL = 2 Load ROM 8x8
		;
		cmp	al,2
		jnz	char_load_vga_3
		jmp	char_load_vga_16

char_load_vga_3:;
		;	AL = 3 Set Block
		;
		cmp	al,3
		jnz	char_load_vga_4
		jmp	char_load_vga_17

char_load_vga_4:;
		;	AL = 4 Load ROM 8x16
		;
		cmp	al,4
		jnz	char_load_vga_5
		dec	al
		jmp	char_load_vga_16

char_load_vga_5:;
		;	AL = 10h User Alpha Load without reset video
		;
		cmp	al,10h
		jnz	char_load_vga_6
		jmp	char_load_vga_18

char_load_vga_6:;
		;	AL = 11h Load ROM 8x14 without reset video
		;
		cmp	al,11h
		jnz	char_load_vga_7
		jmp	char_load_vga_18

char_load_vga_7:;
		;	AL = 12h Load ROM 8x8 without reset video
		;
		cmp	al,12h
		jnz	char_load_vga_8
		jmp	char_load_vga_18

char_load_vga_8:;
		;	AL = 14h Load ROM 8x16 without reset video
		;
		cmp	al,14h
		jnz	char_load_vga_9
		dec	al
		jmp	char_load_vga_18

char_load_vga_9:;
		;	AL = 20h Set INT 1F
		;
		cmp	al,20h
		jnz	char_load_vga_10
		jmp	char_load_vga_23

char_load_vga_10:
		;	AL = 21h Set INT 43
		;
		cmp	al,21h
		jnz	char_load_vga_11
		jmp	char_load_vga_24

char_load_vga_11:
		;	AL = 22h Set ROM 8x14 font
		;
		cmp	al,22h
		jnz	char_load_vga_12
		jmp	char_load_vga_24

char_load_vga_12:
		;	AL = 23h Set ROM 8x8 font
		;
		cmp	al,23h
		jnz	char_load_vga_13
		jmp	char_load_vga_24

char_load_vga_13:
		;	AL = 24h Set ROM 8x16 font
		;
		cmp	al,24h
		jnz	char_load_vga_14
		jmp	char_load_vga_24

char_load_vga_14:
		;	AL = 30h Return Video Information
		;
		cmp	al,30h
		jnz	char_load_vga_15
		jmp	char_load_vga_32

char_load_vga_15:
		jmp	char_load_vga_x

char_load_vga_16:
		mov	ah,al
		push	bp
		mov	bp,[bp].p_bp		;recall bp
		call	font_load_vga
		pop	bp
		jmp	char_load_vga_x

char_load_vga_17:
		push	bp
		call	set_block_vga
		pop	bp
		jmp	char_load_vga_x

char_load_vga_18:
		mov	ah,al
		sub	ah,10h
		push	bp
		mov	bp,[bp].p_bp		;recall bp
		call	font_load_vga
		pop	bp
		jmp	char_load_vga_x

char_load_vga_23:
		;	Set INT 1F font pointer
		;
		sub	al,20h
		call	dds_abs0
		assume	ds:abs0
		mov	di,[bp].p_bp
		cli
		mov	word ptr [int1f_ptr],di
		mov	word ptr [int1f_ptr]+2,es
		sti
		jmp	char_load_vga_x

char_load_vga_24:
		;	Set INT 43 font pointer
		;
		sub	al,20h
		mov	di,[bp].p_bp
		call	dds_abs0
		assume	ds:abs0
		dec	al
		jz	char_load_vga_27

		push	cs
		pop	es
		dec	al
		jnz	char_load_vga_25

		;
		;	AL = 22h Set Graphic ROM font 8x14
		;
		mov	cx,14
		les	di,dword ptr cs:[active_font8x14]
		jmp	char_load_vga_27

char_load_vga_25:
		;
		;	AL = 23h Set Graphic ROM font 8x8
		;
		dec	al
		jnz	char_load_vga_26
		mov	cx,8
		les	di,dword ptr cs:[active_font8x8]
		jmp	char_load_vga_27

char_load_vga_26:
		;
		;	AL = 24h Set Graphic ROM font 8x16
		;
		mov	cx,16
		les	di,dword ptr cs:[active_font8x16]

char_load_vga_27:
		;	AL = 20h Set User Graphics font
		;
		cli
		mov	word ptr [int43_ptr],di
		mov	word ptr [int43_ptr]+2,es
		sti
		mov	_points,cx
		mov	al,bl
		mov	bx,offset row_table
		or	al,al
		jnz	char_load_vga_28
		mov	al,dl
		jmp	char_load_vga_30

char_load_vga_28:
		cmp	al,3
		jbe	char_load_vga_29
		mov	al,2

char_load_vga_29:
		xlat	cs:[bx]

char_load_vga_30:
		dec	al
		mov	_rows,al

char_load_vga_31:
		jmp	char_load_vga_x

char_load_vga_32:
		;	AL = 30h Return Video Information
		;
		mov	cx,_points
		mov	[bp].p_cx,cx
		mov	dl,_rows
		mov	[bp].p_dl,dl
		cmp	bh,7
		ja	char_load_vga_31
		cmp	bh,1
		ja	char_load_vga_34

		call	dds_abs0
		assume	ds:abs0
		or	bh,bh
		jnz	char_load_vga_33
		les	di,dword ptr [int1f_ptr]
		mov	[bp].p_bp,di
		mov	[bp].p_es,es
		jmp	char_load_vga_x

char_load_vga_33:
		les	di,dword ptr [int43_ptr]
		mov	[bp].p_bp,di
		mov	[bp].p_es,es
		jmp	char_load_vga_x

char_load_vga_34:
		sub	bh,2
		mov	bl,bh
		sub	bh,bh
		shl	bx,1
		shl	bx,1
		add	bx,offset font_load_table
		les	di,dword ptr cs:[bx]
		mov	[bp].p_bp,di
		mov	[bp].p_es,es

char_load_vga_x:
		pop	ds
		pop	bp
		ret

char_load_vga	endp

;============================================================================
;
;	FONT_LOAD :- Load text font to video ram
;	
;	input:	AH = 0 - 4
;		AL = 0 - 14  (01x = reset bios data)
;		BL = Block to load
;		BH = Font size (byte)
;		CX = Count of char
;		DX = Start char offset
;		ES:BP = Font pointer
;
font_load_vga	proc	near
		;
		;	Load Alpha font
		;
		push	ds
		push	cx
		call	dds_abs0
		assume	ds:abs0
		mov	cx,_addr_6845
		call	enable_font_ram
		pop	cx
		pop	ds
		cmp	ah,0
		jz	font_load_vga_2

		mov	bh,14
		les	bp,dword ptr cs:[active_font8x14]
		cmp	ah,1
		jz	font_load_vga_1

		mov	bh,8
		les	bp,dword ptr cs:[active_font8x8]
		cmp	ah,2
		jz	font_load_vga_1

		mov	bh,16
		les	bp,dword ptr cs:[active_font8x16]

font_load_vga_1:
		mov	dx,0
		mov	cx,0100h

font_load_vga_2:
		push	ax
		and	bl,7fh
		mov	ax,VGA_SEG
		call	load_ram_font_vga
		pop	ax
		test	al,10h
		jz	font_load_vga_3
		call	reset_bios_data

font_load_vga_3:
		mov	ds,cs:abs0_segment
		assume	ds:abs0
		mov	cx,_addr_6845
		call	disable_font_ram
		call	end_load_palette
		ret

font_load_vga	endp


;============================================================================
;
;	LOAD RAM FONT VGA
;	Input : ES:BP = Font pointer
;		BH = Font hight
;		CX = Number of font to load = 256
;		DX = Font offset to load    = 0
;		BL = adjust block to load
;		BL bit 7 = 1 font high is more then 8
;		AX = Loaded segment
;
font_block_addr_tbl	label	byte
		db	000h
		db	040h
		db	080h
		db	0C0h
		db	020h
		db	060h
		db	0A0h
		db	0E0h

load_ram_font_vga	proc	near
		push	ds		;Save data segment

		push	es		;Set source segment = font segment
		pop	ds

		push	cx
		mov	cl,5		;Make DX =start char offset in a block
		shl	dx,cl
		pop	cx

		mov	es,ax		;Set target segmet = loaded segment
		mov	di,dx		;Set target offset = char offset

		mov	si,bx		;Use BL to find loaded address
		and	si,7		;Cut other bit
		mov	dh,cs:[si+font_block_addr_tbl]
		xor	dl,dl
		add	di,dx		;char offset * 2

		mov	si,bp		;Set source offset = font offset
		mov	bp,dx		;Save BP = char offset

		mov	al,bh		;Font hight
		sub	ah,ah
		jcxz	load_ram_font_vga_2

load_ram_font_vga_1:
		push	cx		;Save number of font load count
		mov	cx,ax		;Load 1 font
		repz	movsb
		sub	di,ax		;= Skip forward to next font
		add	di,20h		;
		pop	cx
		loop	load_ram_font_vga_1 ;Until end

load_ram_font_vga_2:
		test	bl,80h		;check fore more than 8
		jz	load_ram_font_vga_x

load_ram_font_vga_3:
		mov	dl,[si] 	;Verify for more font
		or	dl,dl
		jz	load_ram_font_vga_x

		xor	dh,dh		;???
		push	cx
		mov	cl,5
		shl	dx,cl
		pop	cx

		add	dx,bp		;BP = save char offset
		mov	di,dx
		inc	si
		mov	cx,ax		;Font hight
		repz	movsb
		sub	di,ax		;=Skip forward to next font
		add	di,20h
		jmp	load_ram_font_vga_3

load_ram_font_vga_x:
		pop	ds		;Recall data segment
		ret

load_ram_font_vga	endp


;============================================================================
;
;	ENABLE FONT RAM
;	Input : CX = addr_6845
;
enable_font_ram proc	near
		push	ax
		push	dx
		mov	dx,VGA_SEQUENCE_ADDR

		;	Enable VGA memory map 2
		mov	ax,0400h+vga_map_mask
		out	dx,ax

		;	Enable ODD address=map 0 & 2
		mov	ax,0700h+vga_memory_mode
		out	dx,ax

		;	Disable all graphic operation
		mov	dl,LOW VGA_GRAPHICS_ADDR
		mov	ax,vga_graph_mode
		out	dx,ax

		;	Enable memory A000h as 64K
		mov	ax,0400h+vga_miscellaneous
		out	dx,ax

		;	Select memory map 1
		mov	ax,0200h+vga_read_map_select
		out	dx,ax

		;	Point status register
		mov	dx,cx
		and	dl,0f0h
		or	dl,0ah
		in	al,dx

		;	Enable Load palette reg.
		mov	dl,LOW VGA_ATTRIBUTE_ADDR
		mov	al,0000h+vga_palette
		out	dx,al
		pop	dx
		pop	ax
		ret

enable_font_ram endp


;============================================================================
;
;	DISABLE FONT RAM
;	Input : CX = addr_6845
;
disable_font_ram	proc	near
		push	ax
		push	dx

		;	Enable VGA memory map 1 & 2
		mov	dx,VGA_SEQUENCE_ADDR
		mov	ax,0300h+vga_map_mask
		out	dx,ax

		;	Enable EVEN address=map 0 & 2
		mov	ax,0300h+vga_memory_mode
		out	dx,ax

		;	Select ODD/EVEN Address
		mov	dl,LOW VGA_GRAPHICS_ADDR
		mov	ax,1000h+vga_graph_mode
		out	dx,ax

		mov	al,vga_miscellaneous	;Miscellaneous
		mov	ah,0ah			;Enable memory B000h as 32K
		cmp	cx,VGA_CRT_MONO_INDEX
		jz	disable_font_ram_1
		mov	ah,0eh			;Enable memory B800h as 32K

disable_font_ram_1:
		out	dx,ax

		;	???
		mov	ax,0000h+vga_read_map_select
		out	dx,ax
		pop	dx
		pop	ax
		ret

disable_font_ram	endp


;============================================================================
;
;	SET BLOCK
;	Input : BL = Char map select
set_block_vga	proc	near
		mov	dx,VGA_SEQUENCE_ADDR
		mov	al,vga_char_map_select
		mov	ah,bl
		out	dx,ax
		ret
set_block_vga	endp


page
;============================================================================
;
;	Alternate Select :-
;
alt_select_vga	proc	near
		push	bp
		push	ds
		call	dds_abs0
		assume	ds:abs0
		cmp	bl,10h
		jz	alt_select_vga_7
		cmp	bl,20h
		jz	alt_select_vga_9
		cmp	bl,30h
		jnz	alt_select_vga_1
		jmp	alt_select_vga_10

alt_select_vga_1:
		cmp	bl,31h
		jnz	alt_select_vga_2
		jmp	alt_select_vga_19

alt_select_vga_2:
		cmp	bl,32h
		jnz	alt_select_vga_3
		jmp	alt_select_vga_21

alt_select_vga_3:
		cmp	bl,33h
		jnz	alt_select_vga_4
		jmp	alt_select_vga_23

alt_select_vga_4:
		cmp	bl,34h
		jnz	alt_select_vga_5
		jmp	alt_select_vga_25

alt_select_vga_5:
		cmp	bl,35h
		jnz	alt_select_vga_6
		jmp	alt_select_vga_28

alt_select_vga_6:
		cmp	bl,36h
		jnz	alt_select_vga_8
		jmp	alt_select_vga_32

alt_select_vga_7:
		;	BL = 10h Return EGA Information
		;
		mov	bh,_info
		and	bh,MONO_ATTACHED
		shr	bh,1		;Return BH = Mono or Color active

		mov	al,_info
		and	al,MEMORY_SIZE
		shr	al,1
		shr	al,1
		shr	al,1
		shr	al,1
		shr	al,1
		mov	bl,al		;Return BL = memory size

		mov	cl,_info_3
		mov	ch,cl
		and	cl,0Fh		;Return CL = switch setting

		shr	ch,1		;Return CH = adapter bit
		shr	ch,1
		shr	ch,1
		shr	ch,1

		mov	[bp].p_bx,bx
		mov	[bp].p_cx,cx
		jmp	alt_select_vga_x

alt_select_vga_8:
		xor	al,al
		mov	[bp].p_al,al
		jmp	alt_select_vga_x

alt_select_vga_9:
		;
		;	BL = 20h Select alternate print screen
		;
		cli
;		mov	word ptr [int05_ptr],offset int_05
;		mov	word ptr [int05_ptr]+2,cs
		sti
		jmp	alt_select_vga_x

alt_select_vga_10:
		;
		;	BL = 30h Select Scan line
		;
		test	_info,EGA_NOT_ACTIVE
		jnz	alt_select_vga_8

		test	_ext_info,ALL_MODE_ACTIVE
		jnz	alt_select_vga_15

		cmp	al,SCAN_LINE_200
		jnz	alt_select_vga_12
		test	_info,MONO_ATTACHED

alt_select_vga_11:
		jnz	alt_select_vga_8
		mov	al,8		;1000 - Mono Sec. ,EGA Hi Res. (Same as 0111)
		mov	bx,0ef00h	;Use font 8x8
		jmp	alt_select_vga_14

alt_select_vga_12:
		dec	al
		jnz	alt_select_vga_13
		;
		;	Set Scan line = 350
		;
		mov	al,9		;1001 - Mono Sec. ,EGA Hi Res. Enchanced
		mov	bx,0ef00h	;Use font 8x8
		test	_info,MONO_ATTACHED
		jz	alt_select_vga_14

		mov	al,0bh		;1011 - Co 80 x 25 Sec. ,EGA Mono
		jmp	alt_select_vga_14

alt_select_vga_13:
		dec	al
		jnz	alt_select_vga_8

		;
		;	Set Scan line = 400
		;
		mov	al,9		;1001 - Mono Sec. ,EGA Hi Res. Enchanced
		mov	bx,0ef10h	;Use font 8x16
		test	_info,MONO_ATTACHED

		jz	alt_select_vga_14
		mov	al,0bh		;1011 - Co 80 x 25 Sec. ,EGA Mono

alt_select_vga_14:
		and	_ext_info,bh
		or	_ext_info,bl
		and	_info_3,0f0h
		or	_info_3,al	;Set dip switch
		jmp	alt_select_vga_18

alt_select_vga_15:
		cmp	al,SCAN_LINE_200
		jnz	alt_select_vga_16
		mov	al,8		;1000 - Mono Sec. ,EGA Hi Res. (Same as 0111)
		mov	bx,0ef80h	;Use font 8x8
		test	_info,MONO_ATTACHED
		jz	alt_select_vga_14
		mov	al,0bh		;1011 - Co 80 x 25 Sec. ,EGA Mono
		jmp	alt_select_vga_14

alt_select_vga_16:
		dec	al
		jnz	alt_select_vga_17
		;
		;	Set Scan line = 350
		;
		mov	al,9		;1001 - Mono Sec. ,EGA Hi Res. Enchanced
		mov	bx,06f00h	;Use font 8x8
		test	_info,MONO_ATTACHED
		jz	alt_select_vga_14
		mov	al,0bh		;1011 - Co 80 x 25 Sec. ,EGA Mono
		jmp	alt_select_vga_14


alt_select_vga_17:
		dec	al
		jnz	alt_select_vga_11
		;
		;	Set Scan line = 400
		;
		mov	al,9		;1001 - Mono Sec. ,EGA Hi Res. Enchanced
		mov	bx,06f10h	;Use font 8x16
		test	_info,MONO_ATTACHED
		jz	alt_select_vga_14
		mov	al,0bh		;1011 - Co 80 x 25 Sec. ,EGA Mono
		jmp	alt_select_vga_14

alt_select_vga_18:
		mov	al,12h
		mov	[bp].p_al,al
		jmp	alt_select_vga_x

alt_select_vga_19:
		;	BL = 31h Set Default palette loading
		;
		cmp	al,1
		jnz	alt_select_vga_20
		or	_ext_info,DISABLE_LOAD_PAL
		jmp	alt_select_vga_18

alt_select_vga_20:
		cmp	al,0
		jnz	alt_select_vga_27
		and	_ext_info,NOT DISABLE_LOAD_PAL
		jmp	alt_select_vga_18

alt_select_vga_21:
		;	BL = 32h Enable or Disable video
		;
		mov	dx,VGA_CONFIG_PORT
		cmp	al,0
		jnz	alt_select_vga_22
		;
		;	AL = 0 Enable video
		;
		mov	al,0eh
		out	dx,al
		jmp	alt_select_vga_18

alt_select_vga_22:
		cmp	al,1
		jnz	alt_select_vga_27
		;
		;	AL = 1 Enable video
		;
		xor	al,al
		out	dx,al
		jmp	alt_select_vga_18

alt_select_vga_23:
		;
		;	BL = 33h Enable & Disable Summing
		;
		cmp	al,1
		jnz	alt_select_vga_24

		;
		;	AL = 1 Disable Summing
		;
		and	_ext_info,NOT SUMMING_ENABLE
		jmp	alt_select_vga_18

alt_select_vga_24:
		;
		;	AL = 0 Enable Summing
		;
		cmp	al,0
		jnz	alt_select_vga_27
		or	_ext_info,SUMMING_ENABLE
		jmp	alt_select_vga_18

alt_select_vga_25:
		;	BL = 34h Cursor Emulation
		;
		cmp	al,1
		jnz	alt_select_vga_26

		;
		;	AL = 1 Disable cursor emulation
		;
		or	_info,DISABLE_CUR_EML
		jmp	alt_select_vga_18

alt_select_vga_26:
		cmp	al,0
		jnz	alt_select_vga_27
		;
		;	AL = 0 Enable cursor emulation
		;
		and	_info,NOT DISABLE_CUR_EML
		jmp	alt_select_vga_18

alt_select_vga_27:
		xor	al,al
		mov	[bp].p_al,al
		jmp	alt_select_vga_x

alt_select_vga_28:
		;
		;	BL = 35h Display switch
		;
		or	al,al
		jnz	alt_select_vga_29

		;
		;	AL = 0 Initial adapter video off
		;	ES:DX - Pointer to wsitch state save area of 128 byte
		;
		test	_ext_info,40h
		jnz	alt_select_vga_27
		or	al,80h
		int	42h
		test	_ext_info,40h
		jz	alt_select_vga_27
		call	alt_select_vga_31
		jmp	alt_select_vga_18

alt_select_vga_29:
		;
		;	AL = 1 Initial adapter video on
		;
		cmp	al,1
		jz	alt_select_vga_27
		test	_info,40h
		jz	alt_select_vga_27
		cmp	al,2
		jnz	alt_select_vga_30

		;
		;	AL = 2 Switch off active video
		;	ES:DX - Pointer to wsitch state save area of 128 byte
		;
		call	alt_select_vga_31
		jmp	alt_select_vga_18


alt_select_vga_30:
		cmp	al,3
		jnz	alt_select_vga_27
		;
		;	AL = 3 Switch on inactive video
		;	ES:DX - Pointer to wsitch state save area of 128 byte
		;
		cli
		mov	bx,dx
		call	restore_bios_state_vga
		mov	dx,VGA_CONFIG_PORT
		mov	al,0eh
		out	dx,al
		sti
		jmp	alt_select_vga_18

alt_select_vga_31:
		cli
		mov	bx,dx
		call	save_bios_state_vga
		cli
		les	bx,dword ptr [int42_ptr]
		mov	word ptr [int6d_ptr],bx
		mov	word ptr [int6d_ptr]+2,es
		mov	word ptr [int42_ptr],offset video_io
		mov	word ptr [int42_ptr]+2,cs
		sti
		mov	dx,VGA_CONFIG_PORT
		mov	al,6
		out	dx,al
		sti
		jmp	alt_select_vga_x


alt_select_vga_32:
		;
		;	BL = 36h Video screen off/on
		mov	ah,20h
		cmp	al,1
		jz	alt_select_vga_33
		mov	ah,0
		cmp	al,0
		jnz	alt_select_vga_34

alt_select_vga_33:
		call	blank_screen

alt_select_vga_34:
		jmp	alt_select_vga_18

alt_select_vga_x:
		pop	ds
		pop	bp
		ret
alt_select_vga	endp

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
		push	ax
		and	al,7Fh			;Cut high bit
		cmp	al,COLOR_MODE_13
		pop	ax
		ja	set_mode_vga_1		;Exit
		push	ax
		and	al,NOT_CLEAR_CRT	;Keep clear screen bit
		and	_info,7Fh
		or	_info,al
		pop	ax
		and	al,7Fh
		cmp	al,_crt_mode
		jnz	set_mode_vga_2
		jmp	set_mode_vga_8		;jump to start set mode
set_mode_vga_1:
		jmp	set_mode_vga_x		;Exit

set_mode_vga_2:
		test	_ext_info,ALL_MODE_ACTIVE
		jnz	set_mode_vga_3
		jmp	set_mode_vga_8		;jump to start set mode

set_mode_vga_3: ;
		;	Not all mode can be active
		;
		mov	bl,_info_3
		and	bx,0Fh
		mov	bl,cs:[bx+dip_switch]
		mov	bh,bl

		mov	dx,_addr_6845
		cmp	al,MONOCHROME
		jz	set_mode_vga_5		;Want to set mono mode
		cmp	al,COLOR_MODE_F
		jz	set_mode_vga_5		;Want to set mono mode

		;
		;	Want to set color mode
		;
		cmp	dx,VGA_CRT_CO_INDEX	;if current mode is already
		jz	set_mode_vga_8		;color then go normal oper.

		mov	ah,_equip_flag		;if _equipment flag has been
		and	ah,30h			;changed to mono then
		cmp	ah,MONO_CRT		;force to monochrome mode
		jz	set_mode_vga_4

		;
		;	Force change from mono to color mode
		;
		and	_info,NOT MONO_ATTACHED
		mov	dx,VGA_CRT_CO_INDEX
		cmp	bl,0FFh
		jz	set_mode_vga_8		;0ff = OK

		mov	bh,_ext_info
		shl	bh,1			;Keep high bit
		cmc				;Complement it

		adc	bl,0			;???
		and	_info,7Fh
		jmp	set_mode_vga_6

set_mode_vga_4: ;
		;	Force to monochrome
		;
		mov	al,MONOCHROME
		jmp	set_mode_vga_8		;go to normal oper.

set_mode_vga_5: ;
		;	Want to set monochrome mode
		;
		cmp	dx,VGA_CRT_MONO_INDEX
		jz	set_mode_vga_8		;OK . go to normal oper.

		mov	ah,_equip_flag		;if _equipment flag has been
		and	ah,30h			;changed to mono then
		cmp	ah,MONO_CRT		;force to color B/W mode
		jnz	set_mode_vga_7

		;
		;	Force change from color to mono mode
		;
		or	_info,MONO_ATTACHED
		mov	dx,VGA_CRT_MONO_INDEX
		cmp	bl,0FFh
		jz	set_mode_vga_8		;jump to start set mode

		and	bh,80h
		and	_ext_info,7Fh
		or	_ext_info,bh

set_mode_vga_6: ;
		;	Change dip switch
		;
		and	_info_3,0F0h
		or	_info_3,bl
		jmp	set_mode_vga_8		;jump to start set mode

set_mode_vga_7: ;
		;	Force to color mode
		mov	al,COLOR_MODE_0

set_mode_vga_8: ;==========================================
		;
		;	Set mode start at here
		push	es
		push	bx
		les	bx,dword ptr cs:[active_font8x8]
		cli
		mov	word ptr [int43_ptr],bx
		mov	word ptr [int43_ptr]+2,es
		sti
		pop	bx
		pop	es

		;
		;	Set operation = EGA active + Write any time
		;
		and	_info,NOT (WAIT_WRITE+EGA_NOT_ACTIVE)
		mov	_crt_mode,al
		mov	ah,_equip_flag
		and	ah,30h
		cmp	ah,MONO_CRT
		jnz	set_mode_vga_12 	;Set color mode

		;
		;	Set mono mode
		;
		test	_info,MONO_ATTACHED
		jz	set_mode_vga_9
		mov	dx,VGA_CRT_MONO_INDEX
		cmp	al,COLOR_MODE_F
		jz	set_mode_vga_14 	;OK. GO set BIOS Data
		cmp	al,MONOCHROME
		jz	set_mode_vga_14 	;OK. GO set BIOS Data

		mov	_crt_mode,MONOCHROME
		and	_info,7Fh
		jmp	set_mode_vga_14 	;OK. GO set BIOS Data

set_mode_vga_9: ;
		;	Set Enchanced mode
		;
		mov	_rows,MAX_ROW-1
		mov	_points,14
		mov	al,_crt_mode
		mov	ah,0			;Set mode by old int 10h
		int	42h
		mov	_cursor_mode,0B0Ch
		or	_info,EGA_NOT_ACTIVE
		jmp	set_mode_vga_x

set_mode_vga_10:;
		;	Set CGA color mode
		;
		mov	_rows,MAX_ROW-1
		mov	_points,8
		mov	al,_crt_mode
		mov	ah,0			;Set mode function 0
		or	_info,EGA_NOT_ACTIVE
		cmp	al,COLOR_MODE_1
		jbe	set_mode_vga_11
		cmp	al,COLOR_MODE_4
		jnb	set_mode_vga_11
		or	_info,WAIT_WRITE

set_mode_vga_11:
		int	42h
		jmp	set_mode_vga_x

set_mode_vga_12:;
		;	Set color mode
		;
		test	_info,MONO_ATTACHED
		jnz	set_mode_vga_10 	;jump back to set CGA mode
		mov	dx,VGA_CRT_CO_INDEX
		cmp	al,COLOR_MODE_F
		jz	set_mode_vga_13
		cmp	al,MONOCHROME
		jnz	set_mode_vga_14 	;OK. GO set BIOS Data

set_mode_vga_13:
		mov	_crt_mode,COLOR_MODE_0
		and	_info,7Fh

set_mode_vga_14:;
		;	Set BIOS Data
		;
		mov	_addr_6845,dx
		mov	_crt_start,0
		mov	_active_page,0
		mov	cx,8
		mov	di,offset _cursor_posn
		push	ds
		pop	es
		sub	ax,ax
		repz	stosw
		mov	ah,_crt_mode
		call	get_scan_line		;return scan line type in AL
		call	get_vga_video_parms	;Send AH=crt mode+AL scan type
		call	make_base_vga		;Return ES:BX
						;CX = Bios offset
		mov	cs:current_crt_parm,cx
		mov	al,es:[bx].vga_crtp_col
		sub	ah,ah
		mov	_crt_cols,ax
		mov	al,es:[bx].vga_crtp_row
		mov	_rows,al
		mov	al,es:[bx].vga_crtp_pels
		mov	_points,ax
		mov	ax,es:[bx].vga_crtp_len
		mov	_crt_len,ax
		mov	ax,word ptr es:[bx].vga_crtp_crt_ctrl.vga_cur_start
		xchg	al,ah
		mov	_cursor_mode,ax
		mov	di,_addr_6845

		;
		;	Determine set thai or normal
		;
		cmp	_crt_mode,COLOR_MODE_3	;Check text mode
		je	set_mode_vga_14a
		jmp	set_mode_vga_14c

set_mode_vga_14a:
		cmp	cs:init_thai_flag,THAI_VIDEO
		jne	set_mode_vga_14c

		cmp	cx,THAI_COLOR_BASE_VGA
		je	set_mode_vga_14b
		jmp	set_mode_vga_14c

set_mode_vga_14b:
		call	init_thai_text_vga
		jmp	set_mode_vga_30 	;go to enable crt

set_mode_vga_14c:
		call	init_vga		;Return DX
		call	init_refresh		;also init

		xor	al,al			;DX = addr_6845+6=status port
		out	dx,al			;Disable screen
		cli				;Disable intrrrupt
		in	al,dx			;Send IOR to select address
		mov	dx,VGA_ATTRIBUTE_ADDR
		mov	al,vga_color_select
		out	dx,al
		xor	al,al			;Select color set
		out	dx,al
		sti
		mov	ah,20h			;Turn off screen
		call	blank_screen
		push	ax			;Save current clocking status

		test	_ext_info,DISABLE_LOAD_PAL
		jnz	set_mode_vga_15 	;jump to enable screen

		;
		;	Set paletette color
		;
		mov	cx,16h			;16h ????
		xor	di,di			;Now AH = clocking mode status
		mov	bp,1
		push	bx
		add	bx,vga_crtp_attr_ctrl
		call	get_status_port 	;Get DX = status port
		call	write_pal_vga
		pop	bx

		;
		;	Copy palette color form video parms to dynamic save
		;
		call	copy_palette_set
		mov	ah,_crt_mode
		call	get_scan_line
		mov	bl,al
		mov	al,_ext_info
		and	al,(MONO_ANALOG_ATTACHED+SUMMING_ENABLE)
		shr	al,1
		call	init_pal_vga

set_mode_vga_15:;
		;	Enable screen
		;
		call	clear_screen
		pop	ax			;recall screen
		call	blank_screen

		;
		;	Check font of this mode
		;
		mov	ah,_crt_mode
		call	check_graph_mode
		jz	set_mode_vga_17 	;jump if it's a text mode

		;
		;	Set grahic font pointer
		;
		mov	_cursor_mode,0
		call	get_graph_font_ptr
		cli
		mov	word ptr [int43_ptr],bx
		mov	word ptr [int43_ptr]+2,es
		sti

		les	bx,dword ptr _alt_tbl_ptr
		les	bx,dword ptr es:[bx].video_graph_ptr_1
		mov	ax,es
		or	ax,bx
		jz	set_mode_vga_16 	;jump to check video
						; data area 2
		;
		;	Set grahic overwrite font pointer
		;
		mov	si,graph_byte_of_mode_1
		mov	ah,_crt_mode
		call	find_match_mode
		jb	set_mode_vga_16 	;jump to check video
						; data area 2
		mov	al,es:[bx].graph_display_row_1
		dec	al
		mov	_rows,al
		mov	ax,es:[bx].graph_byte_per_char_1
		mov	_points,ax
		cli
		mov	ax,word ptr es:[bx].graph_font_ptr_1
		mov	word ptr [int43_ptr],ax
		mov	ax,word ptr es:[bx].graph_font_ptr_1+2
		mov	word ptr [int43_ptr]+2,ax
		sti

set_mode_vga_16:
		jmp	set_mode_vga_20 	;jump to check video
						; data area 2
set_mode_vga_17:;
		;	Load font in text mode
		;
		mov	cx,_addr_6845
		call	enable_font_ram 	;Enable load font
		mov	ah,_crt_mode
		call	get_scan_line		;Return Scan line in AL

		mov	bl,0			;Select block 0
		call	set_text_font_parm	;Return ES:BP = font pointer
		mov	ax,VGA_SEG
		call	load_ram_font_vga

		call	dds_abs0
		assume	ds:abs0
		les	bx,dword ptr _alt_tbl_ptr
		les	bx,dword ptr es:[bx].video_alpha_ptr_1
		mov	ax,es
		or	ax,bx
		jz	set_mode_vga_18 	;jump to check second
						; video parameter
		;
		;	Load overwrite font in text mode
		;
		mov	si,alpha_byte_of_mode_1
		mov	ah,_crt_mode
		call	find_match_mode
		jb	set_mode_vga_18 	;jump to check second
						; video parameter
		push	es
		push	bx
		mov	ah,es:[bx].alpha_byte_per_char_1
		mov	al,es:[bx].alpha_block_to_load_1
		mov	cx,es:[bx].alpha_count_to_store_1
		mov	dx,es:[bx].alpha_char_offset_1
		les	bp,dword ptr es:[bx].alpha_font_ptr_1
		mov	bx,ax
		mov	ax,VGA_SEG
		push	bx
		call	load_ram_font_vga
		pop	bx
		;
		;	This patch code area is not in BIOS
		;	we didn't reset bios data becase this routine
		;	compute new crt_len which its value is in question		
		;

		cmp	bx,1000h	;font hight 16 and block 0
		je 	set_mode_vga_17a
		call	reset_bios_data

set_mode_vga_17a:;
		pop	bx
		pop	es

		mov	al,es:[bx].alpha_display_row_1
		cmp	al,0ffh 		;Use max row ?
		jz	set_mode_vga_18 	;jump to check second
						; video parameter

		dec	al
		call	dds_abs0
		assume	ds:abs0
		mov	_rows,al

set_mode_vga_18:;
		;	Check Second Video Parameter
		;
		les	bx,dword ptr _alt_tbl_ptr
		les	bx,dword ptr es:[bx].video_data_ptr_2
		mov	ax,es
		or	ax,bx
		jz	set_mode_vga_19 	;jump to end load text font

		les	bx,dword ptr es:[bx].video_alpha_ptr_2
		mov	ax,es
		or	ax,bx
		jz	set_mode_vga_19 	;jump to end load text font

		mov	si,alpha_byte_of_mode_2
		mov	ah,_crt_mode
		call	find_match_mode
		jb	set_mode_vga_19 	;jump to end load text font

		mov	ah,byte ptr _points
		cmp	ah,es:[bx].alpha_byte_per_char_2
		jnz	set_mode_vga_19 	;jump to end load text font

		push	es
		push	bx
		mov	ah,es:[bx].alpha_byte_per_char_2
		mov	al,es:[bx].alpha_block_to_load_2
		mov	cx,0100h		;Count
		mov	dx,0			;Char offset
		les	bp,dword ptr es:[bx].alpha_font_ptr_2
		mov	bx,ax
		and	bl,7fh
		mov	ax,VGA_SEG
		call	load_ram_font_vga
		pop	bx
		pop	es

		mov	al,vga_char_map_select
		mov	dx,VGA_SEQUENCE_ADDR
		out	dx,al

		inc	dx
		in	al,dx		;Read previous map value
		dec	dx
		and	al,13h		;Keep  char map-B unchanged
		mov	cl,al
		mov	al,es:[bx].alpha_block_to_load_2
		shl	al,1		;Make to map-A format
		shl	al,1
		mov	ah,al
		shl	ah,1
		and	al,0ch
		and	ah,20h
		or	ah,al
		or	ah,cl

		mov	al,vga_char_map_select
		out	dx,ax

set_mode_vga_19:;
		;	End load text font
		;
		call	dds_abs0
		assume	ds:abs0
		mov	cx,_addr_6845
		call	disable_font_ram

set_mode_vga_20:;
		;	Check video data area 2
		;
		call	dds_abs0
		assume	ds:abs0
		les	bx,dword ptr _alt_tbl_ptr
		les	bx,dword ptr es:[bx].video_data_ptr_2
		mov	ax,es
		or	ax,bx
		jnz	set_mode_vga_21
		jmp	set_mode_vga_29 	;jump to set crt_mode_set
						;  & crt_palette value

set_mode_vga_21:;
		;	Check load overwrite internal palette
		;
		les	bx,dword ptr es:[bx].video_palette_ptr
		mov	ax,es
		or	ax,bx
		jz	set_mode_vga_29 	;jump top set crt_mode_set
						;  & crt_palette value

		mov	si,palette_byte_of_mode
		mov	ah,_crt_mode
		call	find_match_mode
		jb	set_mode_vga_29 	;jump to set crt_mode_set
						;  & crt_palette value
		;
		;	Load overwrite internal palette
		;
		mov	cx,es:[bx].internal_palette_count
		jcxz	set_mode_vga_24 ;Check load overwrite
					; external palette
		push	es
		push	bx
		mov	di,es:[bx].internal_palette_index
		les	bx,dword ptr es:[bx].internal_palette_ptr
		xor	bp,bp
		call	get_status_port
		test	_ext_info,DISABLE_LOAD_PAL
		jnz	set_mode_vga_23
		call	write_pal_vga
set_mode_vga_23:
		pop	bx
		pop	es

set_mode_vga_24:;
		;	Check load overwrite external palette
		;
		mov	cx,es:[bx].external_palette_count
		jcxz	set_mode_vga_26 	;jump to set underline loc.

		;
		;	Load overwrite external palette
		;
		push	es
		push	bx
		mov	di,es:[bx].external_palette_index
		les	bx,dword ptr es:[bx].external_palette_ptr
		mov	dl,_ext_info
		and	dl,(MONO_ANALOG_ATTACHED+SUMMING_ENABLE)
		shr	dl,1
		test	_info,DISABLE_LOAD_PAL
		jnz	set_mode_vga_25
		call	write_PEL_vga
set_mode_vga_25:
		pop	bx
		pop	es

set_mode_vga_26:;
		;	Set under line location
		;
		mov	al,es:[bx].under_line_flag
		or	al,al
		jz	set_mode_vga_29 	;jump to set crt_mode_set
						;  & crt_palette value
		js	set_mode_vga_27

		mov	ah,byte ptr _points
		dec	ah
		jmp	set_mode_vga_28

set_mode_vga_27:
		mov	ah,1fh
set_mode_vga_28:
		mov	al,vga_underline_loc
		mov	dx,_addr_6845
		out	dx,ax

set_mode_vga_29:;
		;	Set crt_mode_set & crt_palette value
		;
		call	dds_abs0
		assume	ds:abs0
		call	end_load_palette

set_mode_vga_30:
		cmp	_crt_mode,MONOCHROME
		ja	set_mode_vga_x

		mov	bx,offset crt_mode_set_tbl
		mov	al,_crt_mode
		sub	ah,ah
		add	bx,ax
		mov	al,cs:[bx]
		mov	_crt_mode_set,al
		mov	al,30h
		cmp	_crt_mode,COLOR_MODE_6
		jnz	set_mode_vga_31
		mov	al,3fh
set_mode_vga_31:
		mov	_crt_palette,al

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

;============================================================================
;
;	Set cursor type 
;	Input : CX = cursor type
;
set_ctype_vga	proc	near
		push	ds
		call	dds_abs0
		assume	ds:abs0
		call	set_ctype_vga_1
		pop	ds
		ret

set_ctype_vga_1:
		mov	_cursor_mode,cx
		test	_info,EGA_NOT_ACTIVE
		jnz	set_ctype_vga_3 	;out resgister & exit
		mov	al,ch
		and	al,60h
		cmp	al,20h
		jnz	set_ctype_vga_2

		mov	cx,1e00h
		jmp	set_ctype_vga_3	   	;out resgister & exit

set_ctype_vga_2:
		test	_info,DISABLE_CUR_EML
		jnz	set_ctype_vga_3		;out resgister & exit

		mov	ah,_crt_mode
		call	check_graph_mode
		jnz	set_ctype_vga_3		;out resgister & exit

		;
		;	Now it is in text mode
		;
		mov	al,byte ptr _points
		call	set_ctype_vga_4

set_ctype_vga_3:;
		;	out resgister & exit
		;
		mov	ah,vga_cur_start
		call	out_cx@ah
		ret

set_ctype_vga_4:
		test	cx,0e0e0h
		jnz	set_ctype_vga_x

		mov	dl,al			;make dl = point - 1
		dec	dl			;
		mov	dh,dl			;     dh = point - 2
		dec	dh

		cmp	cl,ch			;must hide cursor
		jb	set_ctype_vga_5		;

		mov	ah,ch
		or	ah,cl
		cmp	ah,al			;al = point
		jnb	set_ctype_vga_6
		cmp	cl,dl
		jz	set_ctype_vga_x
		cmp	ch,dh
		jz	set_ctype_vga_x
		jmp	set_ctype_vga_6

set_ctype_vga_5:
		cmp	cl,0
		jz	set_ctype_vga_x
		mov	ch,dl
		xchg	cl,ch
		jmp	set_ctype_vga_x

set_ctype_vga_6:
		cmp	cl,3
		jbe	set_ctype_vga_x
		mov	ah,ch
		add	ah,2
		cmp	ah,cl
		jb	set_ctype_vga_7
		sub	ch,cl
		add	ch,dl
		mov	cl,dl
		cmp	al,0eh
		jl	set_ctype_vga_x
		sub	cx,0101h
		jmp	set_ctype_vga_x

set_ctype_vga_7:
		cmp	ch,2
		ja	set_ctype_vga_8
		mov	cl,dl
		jmp	set_ctype_vga_x

set_ctype_vga_8:
		mov	ch,al
		shr	ch,1
		mov	cl,dl

set_ctype_vga_x:
		ret

set_ctype_vga	endp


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

		push	ds
		push	es

		mov	ax,cs
		mov	ds,ax
		mov	es,ax
		assume	ds:code

		;	
		;	select Thai parms.
		;
		les	bx,[active_video_parms_ptr]
		cmp	dh,1			;select Thai parms. ?
		je	select_video_parms_vga_1	;yes

		;	
		;	select English parms.
		;
;		les	bx,dword ptr [save_alt_tbl_ptr]
;		les	bx,dword ptr es:[bx]	

		;
		;	Some VGA Compatible Adapter may not has the same 
		;	CRT paramters as IBM's
		;
		mov	bx,offset original_video_parms_vga
		mov	ax,cs
		mov	es,ax

select_video_parms_vga_1:
		mov	word ptr [video_parms_ptr],bx
		mov	word ptr [video_parms_ptr]+2,es

		pop	es
		pop	ds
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

		push	ds
		push	ax

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		mov	alpha_font_size,16	;font high
		cmp	dh,1			;select Thai font ?
		je	select_font_vga_1 	;yes

		;
		;	Select English font
		;
		mov	word ptr [alpha_font_tbl_ptr],0
		mov	word ptr [alpha_font_tbl_ptr]+2,0
	
		mov	ax,word ptr [save_font8x16]
		mov	word ptr [active_font8x16],ax
		mov	ax,word ptr [save_font8x16]+2
		mov	word ptr [active_font8x16]+2,ax

		jmp	select_font_vga_x

select_font_vga_1:
		;	Select Thai font
		;
		mov	word ptr [alpha_font_tbl_ptr],offset alpha_font_tbl
		mov	word ptr [alpha_font_tbl_ptr]+2,cs
	
		mov	word ptr [active_font8x16],offset font8x16_thai
		mov	word ptr [active_font8x16]+2,SEG font8x16_thai

		mov	word ptr [alpha_font_ptr],offset font8x16_thai
		mov	word ptr [alpha_font_ptr]+2,SEG font8x16_thai

select_font_vga_x:
		;	Exit
		;
		mov	word ptr [active_font25_1],offset font25_thai_buf1
		mov	word ptr [active_font25_1]+2,SEG font25_thai_buf1

		mov	word ptr [active_font25_2],offset font25_thai_buf2
		mov	word ptr [active_font25_2]+2,SEG font25_thai_buf2

		pop	ax
		pop	ds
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

		push	bp
		push	ds

		;
		;	Select font by value in DH
		;
		call	select_font_vga

		call	dds_abs0
		assume	ds:abs0
		mov	ax,1104h	;load rom 8 x 16
		mov	bl,0		;load font to ram block 0
		call	font_load_vga
		mov	bl,0		;transfer font block 0 to adapter
		call	set_block_vga

		pop	ds
		pop	bp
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
		push	bp
		push	ds

		call	dds_abs0
		assume	ds:abs0
		cmp	dh,THAI_VIDEO
		je	change_video_vga_1
		call	init_norm_screen_vga
		jmp	change_video_vga_x

change_video_vga_1:
		call	init_thai_screen_vga
change_video_vga_x:

		pop	ds
		pop	bp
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
		push	bp
		push	ds

		call	dds_abs0
		assume	ds:abs0
		
		push	ax		;save page
		cmp	dh,THAI_VIDEO
		je	change_page_vga_1

		;
		;	Set Normal mode
		;
		call	init_norm_screen_vga
		pop	ax
		mov	_active_page,al			
		mov	cx,_crt_len			

		cbw					
		mov	bx,ax			;save page				
		mul	cx				
		mov	_crt_start,ax			
		mov	cx,ax				
		sar	cx,1				
		call	set_crt_start_vga

		shl	bx,1			;get cursor from page				
		mov	ax,_cursor_posn[bx]		
		call	set_real_cursor_posn_vga
		jmp	change_page_vga_x

change_page_vga_1:
		call	init_thai_screen_vga
		pop	ax
		mov	_active_page,al			
		mov	cx,_crt_len			
		cbw					
		mov	bx,ax			;save page				
		mul	cx				
		mov	_crt_start,ax			

		shl	bx,1			;get cursor from page				
		mov	ax,_cursor_posn[bx]		
		call	set_real_cursor_posn_vga

change_page_vga_x:
		pop	ds
		pop	bp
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
		;
		;	Check only current CRT Parms.
		;
		cmp	cs:current_crt_parm,THAI_COLOR_BASE_VGA

check_text_mode_vga_x:
		ret

check_text_mode_vga	endp


;============================================================================
;
;	Init Normal Screen :- Set current video display to normal text mode
;	retain BIOS cursor type,cursor position,crt start
;	input  : none
;
init_norm_screen_vga	proc	near

		push	bp
		push	ds

		call	dds_abs0
		assume	ds:abs0

		call	init_norm_vga

		mov	cx,_crt_start
		sar	cx,1				
		call	set_crt_start_vga

		xor	bh,bh
		mov	bl,_active_page
		shl	bx,1
		mov	ax,_cursor_posn[bx]
		call	set_real_cursor_posn_vga	;set real position in page

		mov	cx,_cursor_mode
		call	set_ctype_vga

		pop	ds
		pop	bp
		ret

init_norm_screen_vga	endp

;============================================================================
;
;	Init Thai Screen :- Set current video display to Thai text mode
;	retain BIOS cursor type,cursor position,crt start
;	input  : none
;
init_thai_screen_vga	proc	near

		push	bp
		push	ds

		call	dds_abs0
		assume	ds:abs0

		call	init_thai_vga

		;	must be page 0
		mov	cx,_cursor_mode
		call	set_cursor_type_rf

		mov	dx,_cursor_posn
		call	set_cursor_posn_rf

		pop	ds
		pop	bp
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


;============================================================================
;
;	Original CRT Paramter of IBM VGA Adapter
;
original_video_parms_vga	label	byte
;vga_video_parm_200_m0	label	byte
		db	28h,18h,8
		dw	800h
		db	9,3,0,2
		db	63h
		db	2dh,27h,28h,90h,2bh,0a0h,0bfh,1fh

		db	0,0c7h,6,7,0,0,0,0
		db	9ch,8eh,8fh,14h,1fh,96h,0b9h,0a3h,0ffh

		db	0,1,2,3,4,5,6,7
		db	10h,11h,12h,13h,14h,15h,16h,17h
		db	8,0,0fh,0
		db	0,0,0,0,0,10h,0eh,0,0ffh

;vga_video_parm_200_m1	label	byte
		db	28h,18h,8
		dw	800h
		db	9,3,0,2
		db	63h
		db	2dh,27h,28h,90h,2bh,0a0h,0bfh,1fh

		db	0,0c7h,6,7,0,0,0,0
		db	9ch,8eh,8fh,14h,1fh,96h,0b9h,0a3h,0ffh

		db	0,1,2,3,4,5,6,7
		db	10h,11h,12h,13h,14h,15h,16h,17h
		db	8,0,0fh,0
		db	0,0,0,0,0,10h,0eh,0,0ffh

;vga_video_parm_200_m2	label	byte
		db	50h,18h,8
		dw	1000h
		db	1,3,0,2
		db	63h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,0c7h,6,7,0,0,0,0
		db	9ch,8eh,8fh,28h,1fh,96h,0b9h,0a3h,0ffh

		db	0,1,2,3,4,5,6,7
		db	10h,11h,12h,13h,14h,15h,16h,17h
		db	8,0,0fh,0
		db	0,0,0,0,0,10h,0eh,0,0ffh

;vga_video_parm_200_m3	label	byte
		db	50h,18h,8
		dw	1000h
		db	1,3,0,2
		db	63h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,0c7h,6,7,0,0,0,0
		db	9ch,8eh,8fh,28h,1fh,96h,0b9h,0a3h,0ffh

		db	0,1,2,3,4,5,6,7
		db	10h,11h,12h,13h,14h,15h,16h,17h
		db	8,0,0fh,0
		db	0,0,0,0,0,10h,0eh,0,0ffh

;vga_video_parm_200_m4	label	byte
		db	28h,18h,8
		dw	4000h
		db	9,3,0,2
		db	63h
		db	2dh,27h,28h,90h,2bh,80h,0bfh,1fh

		db	0,0c1h,0,0,0,0,0,0
		db	9ch,8eh,8fh,14h,0,96h,0b9h,0a2h,0ffh

		db	0,13h,15h,17h,2,4,6,7
		db	10h,11h,12h,13h,14h,15h,16h,17h
		db	1,0,3,0
		db	0,0,0,0,0,30h,0fh,0,0ffh

;vga_video_parm_200_m5	label	byte
		db	28h,18h,8
		dw	4000h
		db	9,3,0,2
		db	63h
		db	2dh,27h,28h,90h,2bh,80h,0bfh,1fh

		db	0,0c1h,0,0,0,0,0,0
		db	9ch,8eh,8fh,14h,0,96h,0b9h,0a2h,0ffh

		db	0,13h,15h,17h,2,4,6,7
		db	10h,11h,12h,13h,14h,15h,16h,17h
		db	1,0,3,0
		db	0,0,0,0,0,30h,0fh,0,0ffh

;vga_video_parm_200_m6	label	byte
		db	50h,18h,8
		dw	4000h
		db	1,1,0,6
		db	63h
		db	5fh,4fh,50h,82h,54h,80h,0bfh,1fh

		db	0,0c1h,0,0,0,0,0,0
		db	9ch,8eh,8fh,28h,0,96h,0b9h,0c2h,0ffh

		db	0,17h,17h,17h,17h,17h,17h,17h
		db	17h,17h,17h,17h,17h,17h,17h,17h
		db	1,0,1,0
		db	0,0,0,0,0,0,0dh,0,0ffh

;vga_video_parm_350_m7	label	byte
		db	50h,18h,0eh
		dw	1000h
		db	0,3,0,3
		db	0a6h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,4dh,0bh,0ch,0,0,0,0
		db	83h,85h,5dh,28h,0dh,63h,0bah,0a3h,0ffh

		db	0,8,8,8,8,8,8,8
		db	10h,18h,18h,18h,18h,18h,18h,18h
		db	0eh,0,0fh,8
		db	0,0,0,0,0,10h,0ah,0,0ffh

;vga_video_parm_400_m8	label	byte
		db	50h,18h,10h
		dw	7d00h
		db	21h,0fh,0,6
		db	63h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,40h,0,0,0,0,0,0
		db	9ch,8eh,8fh,28h,1fh,96h,0b9h,0e3h,0ffh

		db	0,1,2,3,4,5,14h,7
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	1,0,0fh,0
		db	0,0,0,0,0,0,5,0fh,0ffh

;vga_video_parm_200_m9	label	byte
		db	0,0,0
		dw	0000h
		db	0,0,0,0
		db	0
		db	0,0,0,0,0,0,0,0

		db	0,0,0,0,0,0,0,0
		db	0,0,0,0,0,0,0,0,0

		db	0,0,0,0,0,0,0,0
		db	0,0,0,0,0,0,0,0
		db	0,0,0,0
		db	0,0,0,0,0,0,0,0,0

;vga_video_parm_200_m0a	label	byte
		db	28h,18h,8
		dw	4000h
		db	0,0,0,3
		db	23h
		db	37h,27h,2dh,37h,31h,15h,4,11h

		db	0,47h,6,7,0,0,0,0
		db	0e1h,24h,0c7h,14h,8,0e0h,0f0h,0a3h,0ffh

		db	0,1,2,3,4,5,6,7
		db	10h,11h,12h,13h,14h,15h,16h,17h
		db	8,0,0fh,0
		db	0,0,0,0,0,10h,0eh,0,0ffh

;vga_video_parm_200_m0b	label	byte
		db	50h,0,0
		dw	0000h
		db	29h,0fh,0,6
		db	62h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,40h,0,0,0,0,0,0
		db	9ch,8eh,8fh,28h,1fh,96h,0b9h,0e3h,0ffh

		db	0,0,0,0,0,0,0,0
		db	0,0,0,0,0,0,0,3fh
		db	1,0,0fh,0
		db	0,0,0fh,0,0,8,5,0fh,0ffh

;vga_video_parm_200_m0c	label	byte
		db	50h,0,0
		dw	0000h
		db	29h,0fh,0,6
		db	63h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,40h,0,0,0,0,0,0
		db	9ch,8eh,8fh,28h,1fh,96h,0b9h,0e3h,0ffh

		db	0,0,0,0,0,0,0,0
		db	0,0,0,0,0,0,0,3fh
		db	1,0,0fh,0
		db	0,0,0fh,0,0,8,5,0fh,0ffh

;vga_video_parm_200_m0d	label	byte
		db	28h,18h,8
		dw	2000h
		db	9,0fh,0,6
		db	63h
		db	2dh,27h,28h,90h,2bh,80h,0bfh,1fh

		db	0,0c0h,0,0,0,0,0,0
		db	9ch,8eh,8fh,14h,0,96h,0b9h,0e3h,0ffh

		db	0,1,2,3,4,5,6,7
		db	10h,11h,12h,13h,14h,15h,16h,17h
		db	1,0,0fh,0
		db	0,0,0,0,0,0,5,0fh,0ffh

;vga_video_parm_200_m0e	label	byte
		db	50h,18h,8
		dw	4000h
		db	1,0fh,0,6
		db	63h
		db	5fh,4fh,50h,82h,54h,80h,0bfh,1fh

		db	0,0c0h,0,0,0,0,0,0
		db	9ch,8eh,8fh,28h,0,96h,0b9h,0e3h,0ffh

		db	0,1,2,3,4,5,6,7
		db	10h,11h,12h,13h,14h,15h,16h,17h
		db	1,0,0fh,0
		db	0,0,0,0,0,0,5,0fh,0ffh

;vga_video_parm_350_m0d	label	byte
		db	50h,18h,0eh
		dw	8000h
		db	5,0fh,0,0
		db	0a2h
		db	60h,4fh,56h,1ah,50h,0e0h,70h,1fh

		db	0,0,0,0,0,0,0,0
		db	5eh,2eh,5dh,14h,0,5eh,6eh,8bh,0ffh

		db	0,8,0,0,18h,18h,0,0
		db	0,8,0,0,0,18h,0,0
		db	0bh,0,5,0
		db	0,0,0,0,0,10h,7,0fh,0ffh

;vga_video_parm_350_m0e	label	byte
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

;vga_video_parm_350_m0f	label	byte
		db	50h,18h,0eh
		dw	8000h
		db	1,0fh,0,6
		db	0a2h
		db	5fh,4fh,50h,82h,54h,80h,0bfh,1fh

		db	0,40h,0,0,0,0,0,0
		db	83h,85h,5dh,28h,0fh,63h,0bah,0e3h,0ffh

		db	0,8,0,0,18h,18h,0,0
		db	0,8,0,0,0,18h,0,0
		db	0bh,0,5,0
		db	0,0,0,0,0,0,5,5,0ffh

;vga_video_parm_350_m10	label	byte
		db	50h,18h,0eh
		dw	8000h
		db	1,0fh,0,6
		db	0a3h
		db	5fh,4fh,50h,82h,54h,80h,0bfh,1fh

		db	0,40h,0,0,0,0,0,0
		db	83h,85h,5dh,28h,0fh,63h,0bah,0e3h,0ffh

		db	0,1,2,3,4,5,14h,7
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	1,0,0fh,0
		db	0,0,0,0,0,0,5,0fh,0ffh

;vga_video_parm_350_m0	label	byte
		db	28h,18h,0eh
		dw	800h
		db	9,3,0,2
		db	0a3h
		db	2dh,27h,28h,90h,2bh,0a0h,0bfh,1fh

		db	0,4dh,0bh,0ch,0,0,0,0
		db	83h,85h,5dh,14h,1fh,63h,0bah,0a3h,0ffh

		db	0,1,2,3,4,5,14h,7
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	8,0,0fh,0
		db	0,0,0,0,0,10h,0eh,0,0ffh

;vga_video_parm_350_m1	label	byte
		db	28h,18h,0eh
		dw	800h
		db	9,3,0,2
		db	0a3h
		db	2dh,27h,28h,90h,2bh,0a0h,0bfh,1fh

		db	0,4dh,0bh,0ch,0,0,0,0
		db	83h,85h,5dh,14h,1fh,63h,0bah,0a3h,0ffh

		db	0,1,2,3,4,5,14h,7
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	8,0,0fh,0
		db	0,0,0,0,0,10h,0eh,0,0ffh

;vga_video_parm_350_m2	label	byte
		db	50h,18h,0eh
		dw	1000h
		db	1,3,0,2
		db	0a3h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,4dh,0bh,0ch,0,0,0,0
		db	83h,85h,5dh,28h,1fh,63h,0bah,0a3h,0ffh

		db	0,1,2,3,4,5,14h,7
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	8,0,0fh,0
		db	0,0,0,0,0,10h,0eh,0,0ffh

;vga_video_parm_350_m3	label	byte
		db	50h,18h,0eh
		dw	1000h
		db	1,3,0,2
		db	0a3h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,4dh,0bh,0ch,0,0,0,0
		db	83h,85h,5dh,28h,1fh,63h,0bah,0a3h,0ffh

		db	0,1,2,3,4,5,14h,7
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	8,0,0fh,0
		db	0,0,0,0,0,10h,0eh,0,0ffh

;vga_video_parm_400_m0_1 label	byte
		db	28h,18h,10h
		dw	800h
		db	8,3,0,2
		db	67h
		db	2dh,27h,28h,90h,2bh,0a0h,0bfh,1fh

		db	0,4fh,0dh,0eh,0,0,0,0
		db	9ch,8eh,8fh,14h,1fh,96h,0b9h,0a3h,0ffh

		db	0,1,2,3,4,5,14h,7
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	0ch,0,0fh,8
		db	0,0,0,0,0,10h,0eh,0,0ffh

page
;----------------------------------------------------------------
;	Thai Text Video Parameter for VGA color mode
;
;THAI_COLOR_BASE_VGA	=	$-offset vga_video_parm_200_m0
;vga_video_parm_400_m2_3 label	byte
		db	50h,18h,10h
		dw	1000h
		db	0,3,0,2
		db	67h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,4fh,0dh,0eh,0,0,0,0
		db	9ch,8eh+DIRQ2,8fh,28h,1fh,96h,0b9h,0a3h,0ffh

		db	0,1,2,3,4,5,14h,7
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	0ch,0,0fh,8
		db	0,0,0,0,0,10h,0eh,0,0ffh

;vga_video_parm_400_m7	label	byte
		db	50h,18h,10h
		dw	1000h
		db	0,3,0,2
		db	66h
		db	5fh,4fh,50h,82h,55h,81h,0bfh,1fh

		db	0,4fh,0dh,0eh,0,0,0,0
		db	9ch,8eh,8fh,28h,0fh,96h,0b9h,0a3h,0ffh

		db	0,8,8,8,8,8,8,8
		db	10h,18h,18h,18h,18h,18h,18h,18h
		db	0eh,0,0fh,8
		db	0,0,0,0,0,10h,0ah,0,0ffh

;vga_video_parm_480_m11	label	byte
		db	50h,1dh,10h
		dw	0a000h
		db	1,0fh,0,6
		db	0e3h
		db	5fh,4fh,50h,82h,54h,80h,0bh,3eh

		db	0,40h,0,0,0,0,0,0
		db	0eah,8ch,0dfh,28h,0,0e7h,4,0c3h,0ffh

		db	0,3fh,3fh,3fh,3fh,3fh,3fh,3fh
		db	3fh,3fh,3fh,3fh,3fh,3fh,3fh,3fh
		db	1,0,0fh,0
		db	0,0,0,0,0,0,5,1,0ffh

;vga_video_parm_480_m12	label	byte
		db	50h,1dh,10h
		dw	0a000h
		db	1,0fh,0,6
		db	0e3h
		db	5fh,4fh,50h,82h,54h,80h,0bh,3eh

		db	0,40h,0,0,0,0,0,0
		db	0eah,8ch,0dfh,28h,0,0e7h,4,0e3h,0ffh

		db	0,1,2,3,4,5,14h,7
		db	38h,39h,3ah,3bh,3ch,3dh,3eh,3fh
		db	1,0,0fh,0
		db	0,0,0,0,0,0,5,0fh,0ffh

;vga_video_parm_200_m13	label	byte
		db	28h,18h,8
		dw	2000h
		db	1,0fh,0,0eh
		db	63h
		db	5fh,4fh,50h,82h,54h,80h,0bfh,1fh

		db	0,41h,0,0,0,0,0,0
		db	9ch,8eh,8fh,28h,40h,96h,0b9h,0a3h,0ffh

		db	0,1,2,3,4,5,6,7
		db	8,9,0ah,0bh,0ch,0dh,0eh,0fh
		db	41h,0,0fh,0
		db	0,0,0,0,0,40h,5,0fh,0ffh

code	ends
end

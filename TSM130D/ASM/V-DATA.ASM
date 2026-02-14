page	60,132
Title	V-DATA.ASM --- THAI VIDEO DATA MODULE.
;============================================================================
;
;
;	Program : V-DATA.ASM
;	Purpose : This module keep the global data for TVM
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: Sept 28, 1987
;	Last update	: July 14, 1988
;
;
;	Tools		: MASM Version 5.10
;			: LINK Version 3.65
;
;
;	Compile Method	: MASM V-DATA;
;
;============================================================================

include tsm.inc 		;common equates include file.
ifdef debug
include	v-data.pub
endif

public	Check_TSM2_protection_number
public	debug_mode

;============================================================================
;
; Public for Video Control Block refresh variable
;
public	vcb_table
public	vcb0
public	vcb1
public	vcb2
public	vcb3
public	vcb4
public	vcb5
public	vcb6
public	vcb7
public	vcb_max
public	handle_map_table

public	system_vcb
public	ccrt_mode	
public	ecrt_mode	
public	mode_option	
public	mode_option_1	
public	mode_option_2	
public	video_mode	
public	font_mode	
public	video_lock	
public	font_lock	
public	check_blank	
public	chk_blk_cnt	
public	chk_spe_cnt	
public	chk_spe_ptr	
public	chk_atb_cnt	
public	chk_atb_ptr	
public	chk_dbc_cnt	
public	chk_dbc_ptr	
public	vc1_seg		
public	vc2_seg		
public	vc3_seg		
public	disp_status	
public	thai_posn	
public	numl_posn	
public	scrl_posn	
public	capl_posn	
public	inst_posn	
public	time_posn	
public	thai_attr	
public	numl_attr	
public	scrl_attr	
public	capl_attr	
public	inst_attr	
public	time_attr	
public	act_thai_posn
public	act_numl_posn
public	act_scrl_posn
public	act_capl_posn
public	act_inst_posn
public	act_time_posn

;============================================================================
;
; Public for Thai refresh variable
;
public	thai_msg
public	numl_msg
public	scrl_msg
public	caps_msg
public	inst_msg
public	time_msg
public	video_gate		
public	tsm_gate		
public	save_port21		
public	video_seg		
public	font_block
public	font_page
public	video_type
public	video_band
public	machine_band
public	IBM_model_byte
public	monitor_type
public	mode8_option
public	video_description_byte1
public	video_description_byte2
public	video_description_byte3
public	thai_text_crt_mode
public	enable_real_cursor
public	enable_correct_crt_start
public	enable_video_debuging
public	enable_use_bw
public	disable_adp_check
public	timer_delay
public	current_cursor_type
public	cursor_dash_set
public	cursor_block_set
public	cursor_bias	
public	cursor_last_set	
public	um_char
public	vc3_buffer_seg		
public	old_cursor_position	
public	old_cursor_column
public	old_cursor_row
public	old_cursor_offset	
public	old_cursor_attr		
public	old_cursor_block	
public	select_cursor_attr
public	cursor_dash_position
public	cursor_dash_attr	
public	cursor_block_attr
public	seq_blank_count		
public	previous_thai_mode	
public	previous_kb_flag	
public	current_kb_flag	
public	cursor_flag		
public	refresh_flag		
public	refresh_flag2
public	pad_blank_flag		
public	delay_update_count
public	message_status
public	character_top		
public	char_top		
public	attr_top		
public	disp_attr_top		
public	character_up		
public	char_up			
public	attr_up			
public	disp_attr_up		
public	character_mid		
public	char_mid		
public	attr_mid		
public	disp_attr_mid		
public	character_bot		
public	char_bot		
public	attr_bot		
public	disp_attr_bot		
public	character_next		
public	char_next		
public	attr_next		
public	disp_attr_next		
public	row_update_table	
public	select_row_update_table	
public	working_row

;============================================================================
;
; Public for Thai write routine
;
public	pad_blank_table
public	vc_1st
public	vc_2nd
public	vc_3rd
public	video_disp_table
public	video_offset_table
public	thai_disp_seq_table
public	conv_attr_flag

;============================================================================
;
; Public for Thai Video Manager
;
public	install_ok_flag
public	video_handle	
public	current_vcb
public	mask_spe_byte
public	mask_atb_byte
public	mask_dbc_byte
public	select_handle	
public	select_mode
public	select_vcb	
public	select_option	
public	activate_flag
public	init_thai_flag
public	current_crt_parm
public	pad_blank_table
public	temp_stack

code		segment public para 'code'
		assume	cs:code,ds:code

Subttl		Video Handle Data Area
Page
;============================================================================
;
;  VCB0 for handle 0 :Normal & Refresh mode 0
;
;============================================================================
vcb0		label	byte
		db	NUL		;Current BIOS CRT mode
		db	?		;Enable CRT mode
		db	0		;Mode option 1
		db	5		;Mode option 2
		db	NORMAL_VIDEO	;Current video mode (Normal & Thai)
		db	THAI_FONT	;Current font mode  (English& Thai)
		db	UNLOCK_MODE	;Video locking status (Lock & Unlock)
		db 	UNLOCK_MODE	;Font locking status  (Lock & Unlock)
		db	ACTIVE_MODE	;Check blank mode status (On & Off)
		db	DEFAULT_BLANK	;Check blank character count  
		db	NUL		;Check special character count
		dd	NUL		;Check special character pointer
		db	NUL		;Check attribute count
		dd	NUL		;Check attribute pointer
		db	NUL		;Check define blank character count
		dd	NUL		;Check define blank character pointer
		dw	?		;Virtual screen 1 segment
		dw	?		;Virtual screen 2 segment
		dw	?		;Virtual screen 3 segment
		db	00000001b	;Display status enable
		dw	0076		;Thai key display position
		dw	NUL		;Num lock key display position
		dw	NUL		;Scroll lock key display position
		dw	NUL		;Caps lock key display position
		dw	NUL		;Insert key display position
		dw	NUL		;Timer key display position
		db	TKMSG_COLOR_0	;Thai key display attribute
		db	NUL		;Num lock key display attribute
		db	NUL		;Scroll lock key display attribute
		db	NUL		;Caps lock key display attribute
		db	NUL		;Insert key display attribute
		db	NUL		;Timer key display attribute
		db	22 dup(0)	;Reserve byte

Page
;============================================================================
;
;  VCB1 for handle 1 :Normal & Refresh mode 1
;
;============================================================================
vcb1		label	byte
		db	NUL		;Current BIOS CRT mode
		db	?		;Enable CRT mode
		db	40h		;Mode option 1
		db	4		;Mode option 2
		db	THAI_VIDEO	;Current video mode (Normal & Thai)
		db	THAI_FONT	;Current font mode  (English& Thai)
		db	UNLOCK_MODE	;Video locking status (Lock & Unlock)
		db 	UNLOCK_MODE	;Font locking status  (Lock & Unlock)
		db	ACTIVE_MODE	;Check blank mode status (On & Off)
		db	DEFAULT_BLANK	;Check blank character count  
		db	NUL		;Check special character count
		dd	NUL		;Check special character pointer
		db	NUL		;Check attribute count
		dd	NUL		;Check attribute pointer
		db	NUL		;Check define blank character count
		dd	NUL		;Check define blank character pointer
		dw	?		;Virtual screen 1 segment
		dw	?		;Virtual screen 2 segment
		dw	?		;Virtual screen 3 segment
		db	00000001b	;Display status enable
		dw	0076		;Thai key display position
		dw	NUL		;Num lock key display position
		dw	NUL		;Scroll lock key display position
		dw	NUL		;Caps lock key display position
		dw	NUL		;Insert key display position
		dw	NUL		;Timer key display position
		db	TKMSG_COLOR_1	;Thai key display attribute
		db	NUL		;Num lock key display attribute
		db	NUL		;Scroll lock key display attribute
		db	NUL		;Caps lock key display attribute
		db	NUL		;Insert key display attribute
		db	NUL		;Timer key display attribute
		db	22 dup(0)	;Reserve byte

Page
;============================================================================
;
;  VCB2 for handle 2 :Thai 8 line mode
;
;============================================================================
vcb2		label	byte
		db	NUL		;Current BIOS CRT mode
		db	?		;Enable CRT mode
		db	0		;Mode option 1
		db	0		;Mode option 2
		db	NORMAL_VIDEO	;Current video mode (Normal & Thai)
		db	THAI_FONT	;Current font mode  (English& Thai)
		db	LOCK_MODE	;Video locking status (Lock & Unlock)
		db 	LOCK_MODE	;Font locking status  (Lock & Unlock)
		db	IDLE_MODE	;Check blank mode status (On & Off)
		db	NUL		;Check blank character count  
		db	NUL		;Check special character count
		dd	NUL		;Check special character pointer
		db	NUL		;Check attribute count
		dd	NUL		;Check attribute pointer
		db	NUL		;Check define blank character count
		dd	NUL		;Check define blank character pointer
		dw	?		;Virtual screen 1 segment
		dw	?		;Virtual screen 2 segment
		dw	?		;Virtual screen 3 segment
		db	00000000b	;Display status enable
		dw	NUL		;Thai key display position
		dw	NUL		;Num lock key display position
		dw	NUL		;Scroll lock key display position
		dw	NUL		;Caps lock key display position
		dw	NUL		;Insert key display position
		dw	NUL		;Timer key display position
		db	NUL		;Thai key display attribute
		db	NUL		;Num lock key display attribute
		db	NUL		;Scroll lock key display attribute
		db	NUL		;Caps lock key display attribute
		db	NUL		;Insert key display attribute
		db	NUL		;Timer key display attribute
		db	22 dup(0)	;Reserve byte

Page
;============================================================================
;
;  VCB3 for handle 3 :Thai 25 line mode
;
;============================================================================
vcb3		label	byte
		db	NUL		;Current BIOS CRT mode
		db	?		;Enable CRT mode
		db	10h		;Mode option 1
		db	0		;Mode option 2
		db	THAI_VIDEO	;Current video mode (Normal & Thai)
		db	THAI_FONT	;Current font mode  (English& Thai)
		db	LOCK_MODE	;Video locking status (Lock & Unlock)
		db 	LOCK_MODE	;Font locking status  (Lock & Unlock)
		db	IDLE_MODE	;Check blank mode status (On & Off)
		db	NUL		;Check blank character count  
		db	NUL		;Check special character count
		dd	NUL		;Check special character pointer
		db	NUL		;Check attribute count
		dd	NUL		;Check attribute pointer
		db	NUL		;Check define blank character count
		dd	NUL		;Check define blank character pointer
		dw	?		;Virtual screen 1 segment
		dw	?		;Virtual screen 2 segment
		dw	?		;Virtual screen 3 segment
		db	00000001b	;Display status enable
		dw	0076		;Thai key display position
		dw	NUL		;Num lock key display position
		dw	NUL		;Scroll lock key display position
		dw	NUL		;Caps lock key display position
		dw	NUL		;Insert key display position
		dw	NUL		;Timer key display position
		db	TKMSG_COLOR_3	;Thai key display attribute
		db	NUL		;Num lock key display attribute
		db	NUL		;Scroll lock key display attribute
		db	NUL		;Caps lock key display attribute
		db	NUL		;Insert key display attribute
		db	NUL		;Timer key display attribute
		db	22 dup(0)	;Reserve byte
Page
;============================================================================
;
;  VCB4 for handle 4 :Thai graphic mode 
;
;============================================================================
vcb4		label	byte
		db	NUL		;Current BIOS CRT mode
		db	NUL		;Enable CRT mode
		db	0		;Mode option 1
		db	0		;Mode option 2
		db	NORMAL_VIDEO	;Current video mode (Normal & Thai)
		db	ENGLISH_FONT	;Current font mode  (English& Thai)
		db	LOCK_MODE	;Video locking status (Lock & Unlock)
		db 	LOCK_MODE	;Font locking status  (Lock & Unlock)
		db	IDLE_MODE	;Check blank mode status (On & Off)
		db	NUL		;Check blank character count  
		db	NUL		;Check special character count
		dd	NUL		;Check special character pointer
		db	NUL		;Check attribute count
		dd	NUL		;Check attribute pointer
		db	NUL		;Check define blank character count
		dd	NUL		;Check define blank character pointer
		dw	?		;Virtual screen 1 segment
		dw	?		;Virtual screen 2 segment
		dw	?		;Virtual screen 3 segment
		db	00000000b	;Display status enable
		dw	NUL		;Thai key display position
		dw	NUL		;Num lock key display position
		dw	NUL		;Scroll lock key display position
		dw	NUL		;Caps lock key display position
		dw	NUL		;Insert key display position
		dw	NUL		;Timer key display position
		db	NUL		;Thai key display attribute
		db	NUL		;Num lock key display attribute
		db	NUL		;Scroll lock key display attribute
		db	NUL		;Caps lock key display attribute
		db	NUL		;Insert key display attribute
		db	NUL		;Timer key display attribute
		db	22 dup(0)	;Reserve byte
Page
;============================================================================
;
;  VCB5 for handle 5 :Hercules graphic mode 0
;
;============================================================================
vcb5		label	byte
		db	NUL		;Current BIOS CRT mode
		db	HGC_MODE_A	;Enable CRT mode
		db	0		;Mode option 1
		db	0		;Mode option 2
		db	NORMAL_VIDEO	;Current video mode (Normal & Thai)
		db	ENGLISH_FONT	;Current font mode  (English& Thai)
		db	LOCK_MODE	;Video locking status (Lock & Unlock)
		db 	LOCK_MODE	;Font locking status  (Lock & Unlock)
		db	IDLE_MODE	;Check blank mode status (On & Off)
		db	NUL		;Check blank character count  
		db	NUL		;Check special character count
		dd	NUL		;Check special character pointer
		db	NUL		;Check attribute count
		dd	NUL		;Check attribute pointer
		db	NUL		;Check define blank character count
		dd	NUL		;Check define blank character pointer
		dw	?		;Virtual screen 1 segment
		dw	?		;Virtual screen 2 segment
		dw	?		;Virtual screen 3 segment
		db	00000000b	;Display status enable
		dw	NUL		;Thai key display position
		dw	NUL		;Num lock key display position
		dw	NUL		;Scroll lock key display position
		dw	NUL		;Caps lock key display position
		dw	NUL		;Insert key display position
		dw	NUL		;Timer key display position
		db	NUL		;Thai key display attribute
		db	NUL		;Num lock key display attribute
		db	NUL		;Scroll lock key display attribute
		db	NUL		;Caps lock key display attribute
		db	NUL		;Insert key display attribute
		db	NUL		;Timer key display attribute
		db	22 dup(0)	;Reserve byte

Page
;============================================================================
;
;  VCB6 for handle 6 :Hercules graphic mode 1
;
;============================================================================
vcb6		label	byte
		db	NUL		;Current BIOS CRT mode
		db	HGC_MODE_B	;Enable CRT mode
		db	0		;Mode option 1
		db	0		;Mode option 2
		db	NORMAL_VIDEO	;Current video mode (Normal & Thai)
		db	ENGLISH_FONT	;Current font mode  (English& Thai)
		db	LOCK_MODE	;Video locking status (Lock & Unlock)
		db 	LOCK_MODE	;Font locking status  (Lock & Unlock)
		db	IDLE_MODE	;Check blank mode status (On & Off)
		db	NUL		;Check blank character count  
		db	NUL		;Check special character count
		dd	NUL		;Check special character pointer
		db	NUL		;Check attribute count
		dd	NUL		;Check attribute pointer
		db	NUL		;Check define blank character count
		dd	NUL		;Check define blank character pointer
		dw	?		;Virtual screen 1 segment
		dw	?		;Virtual screen 2 segment
		dw	?		;Virtual screen 3 segment
		db	00000000b	;Display status enable
		dw	NUL		;Thai key display position
		dw	NUL		;Num lock key display position
		dw	NUL		;Scroll lock key display position
		dw	NUL		;Caps lock key display position
		dw	NUL		;Insert key display position
		dw	NUL		;Timer key display position
		db	NUL		;Thai key display attribute
		db	NUL		;Num lock key display attribute
		db	NUL		;Scroll lock key display attribute
		db	NUL		;Caps lock key display attribute
		db	NUL		;Insert key display attribute
		db	NUL		;Timer key display attribute
		db	22 dup(0)	;Reserve byte

Page
;============================================================================
;
;  VCB7 for handle 7 :Standard graphic mode
;
;============================================================================
vcb7		label	byte
		db	NUL		;Current BIOS CRT mode
		db	NUL		;Enable CRT mode
		db	0		;Mode option 1
		db	0		;Mode option 2
		db	NORMAL_VIDEO	;Current video mode (Normal & Thai)
		db	ENGLISH_FONT	;Current font mode  (English& Thai)
		db	LOCK_MODE	;Video locking status (Lock & Unlock)
		db 	LOCK_MODE	;Font locking status  (Lock & Unlock)
		db	IDLE_MODE	;Check blank mode status (On & Off)
		db	NUL		;Check blank character count  
		db	NUL		;Check special character count
		dd	NUL		;Check special character pointer
		db	NUL		;Check attribute count
		dd	NUL		;Check attribute pointer
		db	NUL		;Check define blank character count
		dd	NUL		;Check define blank character pointer
		dw	?		;Virtual screen 1 segment
		dw	?		;Virtual screen 2 segment
		dw	?		;Virtual screen 3 segment
		db	00000000b	;Display status enable
		dw	NUL		;Thai key display position
		dw	NUL		;Num lock key display position
		dw	NUL		;Scroll lock key display position
		dw	NUL		;Caps lock key display position
		dw	NUL		;Insert key display position
		dw	NUL		;Timer key display position
		db	NUL		;Thai key display attribute
		db	NUL		;Num lock key display attribute
		db	NUL		;Scroll lock key display attribute
		db	NUL		;Caps lock key display attribute
		db	NUL		;Insert key display attribute
		db	NUL		;Timer key display attribute
		db	22 dup(0)	;Reserve byte

page
;============================================================================
;
;	System VCB data area
;
;============================================================================
system_vcb 	label	byte
ccrt_mode	db	0		;Current BIOS CRT mode
ecrt_mode	db	0		;Enable CRT mode
mode_option	label	word
mode_option_1	db	0		;Mode option 1
mode_option_2	db	0		;Mode option 2
video_mode	db	0		;Current video mode (Normal & Thai)
font_mode	db	0		;Current font mode  (English& Thai)
video_lock	db	0		;Video locking status (Lock & Unlock)
font_lock	db 	0		;Font locking status  (Lock & Unlock)
check_blank	db	0		;Check blank mode status (On & Off)
chk_blk_cnt	db	0		;Check blank character count  
chk_spe_cnt	db	0		;Check special character count
chk_spe_ptr	dd	0		;Check special character pointer
chk_atb_cnt	db	0		;Check attribute count
chk_atb_ptr	dd	0		;Check attribute pointer
chk_dbc_cnt	db	0		;Check define blank character count
chk_dbc_ptr	dd	0		;Check define blank character pointer
vc1_seg		dw	0		;Virtual screen 1 segment
vc2_seg		dw	0		;Virtual screen 2 segment
vc3_seg		dw	0		;Virtual screen 3 segment
disp_status	db	0		;Display status enable
thai_posn	dw	0		;Thai key display position
numl_posn	dw	0		;Num lock key display position
scrl_posn	dw	0		;Scroll lock key display position
capl_posn	dw	0		;Caps lock key display position
inst_posn	dw	0		;Insert key display position
time_posn	dw	0		;Timer key display position
thai_attr	db	0		;Thai key display attribute
numl_attr	db	0		;Num lock key display attribute
scrl_attr	db	0		;Scroll lock key display attribute
capl_attr	db	0		;Caps lock key display attribute
inst_attr	db	0		;Insert key display attribute
time_attr	db	0		;Timer key display attribute
		db	22 dup(0)	;Reserve byte

page
;============================================================================
;
;	Thai Video Manager data area
;
;============================================================================

install_ok_flag	db	FALSE		;Install flag
video_handle	db	0ffh		;Current video handle
					;(must invalid on start)

current_vcb	dw	vcb0		;Current video vcb
mask_spe_byte	db	0		;Mask byte for special char
mask_atb_byte	db	0		;Mask byte for attribute
mask_dbc_byte	db	0		;Mask byte for define blank char
select_handle	db	HANDLE_0	;temporary keep selected handle
select_mode	db	0		;temporary keep selected crt mode
select_vcb	dw	vcb0		;temporary keep selected vcb
select_option	dw	0		;temporary keep selected mode option
activate_flag	db	OFF		;keep request change handle
init_thai_flag	db	NORMAL_VIDEO
current_crt_parm	dw	?

act_thai_posn	dw	0		;Thai key display position
act_numl_posn	dw	0		;Num lock key display position
act_scrl_posn	dw	0		;Scroll lock key display position
act_capl_posn	dw	0		;Caps lock key display position
act_inst_posn	dw	0		;Insert key display position
act_time_posn	dw	0		;Timer key display position

vcb_table	label	word
		dw	vcb0		;0 - Normal & Refresh mode 0
		dw	vcb1		;1 - Normal & Refresh mode 1
		dw	vcb2		;2 - Thai  8 lines mode
		dw	vcb3		;3 - Thai 25 lines mode
		dw	vcb4		;4 - Thai graphic mode
		dw	vcb5		;5 - Hercules graphic mode 0
		dw	vcb6		;6 - Hercules graphic mode 1
		dw	vcb7		;7 - English graphic  mode
vcb_max		db	($-offset vcb_table)/2 -1

handle_map_table	label	byte
		db	-1		;0 - Normal & Refresh mode 0
		db	-1		;1 - Normal & Refresh mode 1
		db	-1		;2 - Thai  8 lines mode
		db	-1		;3 - Thai 25 lines mode
		db	-1		;4 - Thai graphic mode
		db	-1		;5 - Hercules graphic mode 0
		db	-1		;6 - Hercules graphic mode 1
		db	-1		;7 - English graphic  mode

;============================================================================
;
;	Thai Refresh mode data area
;
;============================================================================
thai_msg		db	4,'THAI'
numl_msg		db	3,'NUM'
scrl_msg		db	4,'SCRL'
caps_msg		db	4,'CAPS'
inst_msg		db	3,'INS'
time_msg		db	5,'00:00'

subttl		Check_TSM2_protection_number
;============================================================================
;
;	Check_TSM2_protection_number
;
;	Purpose: TSM2 proctection number used for check wheather TSM has
;		 installed in memory. After a application got this number,
;		 it must decript this number and call back to TSM function
;		 Check_TSM2_proction_number. these two functions are undocumented
;		 in TSM functions call reference.
;
;	Input  : AX = KEY VERSION
;
;	Return : AX = KEY VERSION XOR VERSION_ID
;
;============================================================================
Check_TSM2_protection_number	proc	far
		assume	ds:code
		xor	ax,VERSION_ID
		ret
Check_TSM2_protection_number	endp

video_gate		db	0
tsm_gate		db	0
save_port21		db	0
video_seg		dw	0		;video screen segment
font_block		db	0
video_type		db	0
video_band		db	IBM_ADAPTER
machine_band		db	UNKNOWN_BAND
IBM_model_byte		db	0
monitor_type		db	0
mode8_option		dw	0
video_description_byte1	db	0
video_description_byte2	db	0
video_description_byte3	db	0
thai_text_crt_mode	db	0
enable_real_cursor	db	ON
enable_correct_crt_start	db	OFF
enable_video_debuging	db	0
current_cursor_type	dw	0
cursor_dash_set		dw	0
cursor_block_set	dw	0
cursor_bias		dw	0
cursor_last_set		dw	0
um_char			db	0
conv_attr_flag		db	OFF
vc3_buffer_seg		dw	0	     

old_cursor_position	label	word
old_cursor_column	db	0
old_cursor_row		db	0
old_cursor_offset	dw	CRT1_START_MCGA
old_cursor_block	dw	00h			;For Thai refresh
old_cursor_attr		db	5 dup(7h)

select_cursor_attr	db	CURSOR_BLOCK_COLOR

cursor_dash_position	dw	00h			;For Thai 25 mode
cursor_dash_attr	db	CURSOR_DASH_COLOR
cursor_block_attr	db	CURSOR_BLOCK_COLOR

seq_blank_count		db	0
previous_thai_mode	db	0
previous_kb_flag	db	0
current_kb_flag		db	0
cursor_flag		db	CURSOR_UPDATE+CURSOR_VISIBLE+CURSOR_INPAGE
refresh_flag		db	0
refresh_flag2		db	0
pad_blank_flag		db	0
delay_update_count	db	7	
message_status		db	0
enable_use_bw		db	OFF
timer_delay		db	0	;0=normal ,use 2 for tape backup system
disable_adp_check	db	OFF	;tell bios how adapter is compatible

;---------------------------------------;
;	Character in one column	area	;
;---------------------------------------;
character_top		label	word
char_top		db	0	;Top line character
attr_top		db	0	;Top line attribute
disp_attr_top		db	0	;Top line display attribute

character_up		label	word
char_up			db	0	;Upper line character
attr_up			db	0	;Upper line attribute
disp_attr_up		db	0	;Upper line display attribute

character_mid		label	word		
char_mid		db	0	;Middle line character
attr_mid		db	0	;Middle line attribute
disp_attr_mid		db	0	;Middle line display attribute

character_bot		label	word
char_bot		db	0	;Bottom line character
attr_bot		db	0	;Bottom line attribute
disp_attr_bot		db	0	;Bottom line display attribute

character_next		label	word
char_next		db	0	;Next character
attr_next		db	0	;Next attribute
disp_attr_next		db	0	;Next display attribute

row_update_table	db	MAX_ROW dup(0)
select_row_update_table	db	MAX_ROW dup(0)
working_row		db	0	;current refresh row
debug_mode		db	NO_DEBUG_SCREEN
font_page		db	1	;thai hare ware page

;==============================================================================
;
;	Pad Blank display check table
;
;==============================================================================
pad_blank_table	label	byte

		db	PAD_DBC		;00 NUL 
		db	PAD_NORM	;01 SOH
		db	PAD_NORM	;02 STX
		db	PAD_NORM	;03 EXT
		db	PAD_NORM	;04 EOT
		db	PAD_NORM	;05 ENQ
		db	PAD_NORM	;06 ACK
		db	PAD_NORM	;07 BEL
		db	PAD_NORM	;08 BS
		db	PAD_NORM	;09 HT
		db	PAD_NORM	;0A LF
		db	PAD_NORM	;0B VT
		db	PAD_NORM	;0C FF
		db	PAD_NORM	;0D CR
		db	PAD_NORM	;0E SO
		db	PAD_NORM	;0F SI
		db	PAD_NORM	;10 DLE
		db	PAD_NORM	;11 DC1
		db	PAD_NORM	;12 DC2 
		db	PAD_NORM	;13 DC3
		db	PAD_NORM	;14 DC4
		db	PAD_NORM	;15 NAK
		db	PAD_NORM	;16 SYN
		db	PAD_NORM	;17 ETB
		db	PAD_NORM	;18 CAN
		db	PAD_NORM	;19 EM
		db	PAD_NORM	;1A SUB
		db	PAD_NORM	;1B ESC
		db	PAD_NORM	;1C FS
		db	PAD_NORM	;1D GS
		db	PAD_NORM	;1E RS
		db	PAD_NORM	;1F US
		db	PAD_NORM	;20 SP
		db	PAD_NORM	;21 !
		db	PAD_NORM	;22 "
		db	PAD_NORM	;23 #
		db	PAD_NORM	;24 $
		db	PAD_NORM	;25 %
		db	PAD_NORM	;26 &
		db	PAD_NORM	;27 '
		db	PAD_NORM	;28 (
		db	PAD_NORM	;29 )
		db	PAD_NORM	;2A *
		db	PAD_NORM	;2B +
		db	PAD_NORM	;2C ,
		db	PAD_NORM	;2D -
		db	PAD_NORM	;2E .
		db	PAD_NORM	;2F /
		db	PAD_NORM	;30 0
		db	PAD_NORM	;31 1
		db	PAD_NORM	;32 2
		db	PAD_NORM	;33 3
		db	PAD_NORM	;34 4
		db	PAD_NORM	;35 5
		db	PAD_NORM	;36 6
		db	PAD_NORM	;37 7
		db	PAD_NORM	;38 8
		db	PAD_NORM	;39 9
		db	PAD_NORM	;3A :
		db	PAD_NORM	;3B ;
		db	PAD_NORM	;3C <
		db	PAD_NORM	;3D =
		db	PAD_NORM	;3E >
		db	PAD_NORM	;3F ?
		db	PAD_NORM	;40 @
		db	PAD_NORM	;41 A
		db	PAD_NORM	;42 B
		db	PAD_NORM	;43 C
		db	PAD_NORM	;44 D
		db	PAD_NORM	;45 E
		db	PAD_NORM	;46 F
		db	PAD_NORM	;47 G
		db	PAD_NORM	;48 H
		db	PAD_NORM	;49 I
		db	PAD_NORM	;4A J
		db	PAD_NORM	;4B K
		db	PAD_NORM	;4C L
		db	PAD_NORM	;4D M
		db	PAD_NORM	;4E N
		db	PAD_NORM	;4F O
		db	PAD_NORM	;50 P
		db	PAD_NORM	;51 Q
		db	PAD_NORM	;52 R
		db	PAD_NORM	;53 S
		db	PAD_NORM	;54 T
		db	PAD_NORM	;55 U
		db	PAD_NORM	;56 V
		db	PAD_NORM	;57 W
		db	PAD_NORM	;58 X
		db	PAD_NORM	;59 Y
		db	PAD_NORM	;5A Z
		db	PAD_NORM	;5B [
		db	PAD_NORM	;5C \
		db	PAD_NORM	;5D ]
		db	PAD_NORM	;5E ^
		db	PAD_NORM	;5F _
		db	PAD_NORM	;60 `
		db	PAD_NORM	;61 a
		db	PAD_NORM	;62 b
		db	PAD_NORM	;63 c
		db	PAD_NORM	;64 d
		db	PAD_NORM	;65 e
		db	PAD_NORM	;66 f
		db	PAD_NORM	;67 g
		db	PAD_NORM	;68 h
		db	PAD_NORM	;69 i
		db	PAD_NORM	;6A j
		db	PAD_NORM	;6B k
		db	PAD_NORM	;6C l
		db	PAD_NORM	;6D m
		db	PAD_NORM	;6E n
		db	PAD_NORM	;6F o
		db	PAD_NORM	;70 p
		db	PAD_NORM	;71 q
		db	PAD_NORM	;72 r
		db	PAD_NORM	;73 s
		db	PAD_NORM	;74 t
		db	PAD_NORM	;75 u
		db	PAD_NORM	;76 v
		db	PAD_NORM	;77 w
		db	PAD_NORM	;78 x
		db	PAD_NORM	;79 y
		db	PAD_NORM	;7A z
		db	PAD_NORM	;7B {
		db	PAD_NORM	;7C |
		db	PAD_NORM	;7D }
		db	PAD_NORM	;7E ~
		db	PAD_NORM	;7F DEL
		db	PAD_NORM	;80 Ä
		db	PAD_NORM	;81 Å
		db	PAD_NORM	;82 Ç
		db	PAD_NORM	;83 É
		db	PAD_NORM	;84 Ñ
		db	PAD_NORM	;85 Ö
		db	PAD_NORM	;86 Ü
		db	PAD_NORM	;87 á
		db	PAD_NORM	;88 à
		db	PAD_NORM	;89 â
		db	PAD_NORM	;8A ä
		db	PAD_NORM	;8B ã
		db	PAD_NORM	;8C å
		db	PAD_NORM	;8D ç
		db	PAD_NORM	;8E é
		db	PAD_NORM	;8F è
		db	PAD_NORM	;90 ê
		db	PAD_NORM	;91 ë
		db	PAD_NORM	;92 í
		db	PAD_NORM	;93 ì
		db	PAD_NORM	;94 î
		db	PAD_SPE		;95 ï
		db	PAD_SPE		;96 ñ
		db	PAD_SPE		;97 ó
		db	PAD_SPE		;98 ò
		db	PAD_SPE		;99 ô
		db	PAD_SPE		;9A ö
		db	PAD_SPE		;9B õ
		db	PAD_SPE		;9C ú
		db	PAD_SPE		;9D ù
		db	PAD_SPE		;9E û
		db	PAD_SPE		;9F ü
;;;		db	PAD_XBS		;A0 † ;bug don't work now
;;; *supoat: correct after tsm 1.20
		db	PAD_SPE		;A0
		db	PAD_NORM	;A1 °
		db	PAD_NORM	;A2 ¢
		db	PAD_NORM	;A3 £
		db	PAD_NORM	;A4 §
		db	PAD_NORM	;A5 •
		db	PAD_NORM	;A6 ¶
		db	PAD_NORM	;A7 ß
		db	PAD_NORM	;A8 ®
		db	PAD_NORM	;A9 ©
		db	PAD_NORM	;AA ™
		db	PAD_NORM	;AB ´
		db	PAD_NORM	;AC ¨
		db	PAD_NORM	;AD ≠
		db	PAD_NORM	;AE Æ
		db	PAD_NORM	;AF Ø
		db	PAD_NORM	;B0 ∞
		db	PAD_NORM	;B1 ±
		db	PAD_NORM	;B2 ≤
		db	PAD_NORM	;B3 ≥
		db	PAD_NORM	;B4 ¥
		db	PAD_NORM	;B5 µ
		db	PAD_NORM	;B6 ∂
		db	PAD_NORM	;B7 ∑
		db	PAD_NORM	;B8 ∏
		db	PAD_NORM	;B9 π
		db	PAD_NORM	;BA ∫
		db	PAD_NORM	;BB ª
		db	PAD_NORM	;BC º
		db	PAD_NORM	;BD Ω
		db	PAD_NORM	;BE æ
		db	PAD_NORM	;BF ø
		db	PAD_NORM	;C0 ¿
		db	PAD_NORM	;C1 ¡
		db	PAD_NORM	;C2 ¬
		db	PAD_NORM	;C3 √
		db	PAD_NORM	;C4 ƒ
		db	PAD_NORM	;C5 ≈
		db	PAD_NORM	;C6 ∆
		db	PAD_NORM	;C7 «
		db	PAD_NORM	;C8 »
		db	PAD_NORM	;C9 …
		db	PAD_NORM	;CA  
		db	PAD_NORM	;CB À
		db	PAD_NORM	;CC Ã
		db	PAD_NORM	;CD Õ
		db	PAD_NORM	;CE Œ
		db	PAD_NORM	;CF œ
		db	PAD_NORM	;D0 –
		db	PAD_NORM	;D1 —
		db	PAD_NORM	;D2 “
		db	PAD_NORM	;D3 ”
		db	PAD_NORM	;D4 ‘
		db	PAD_NORM	;D5 ’
		db	PAD_NORM	;D6 ÷
		db	PAD_NORM	;D7 ◊
		db	PAD_NORM	;D8 ÿ
		db	PAD_NORM	;D9 Ÿ
		db	PAD_NORM	;DA ⁄
		db	PAD_NORM	;DB €
		db	PAD_NORM	;DC ‹
		db	PAD_NORM	;DD ›
		db	PAD_NORM	;DE ﬁ
		db	PAD_NORM	;DF ﬂ
		db	PAD_NORM	;E0 ‡
		db	PAD_NORM	;E1 ·
		db	PAD_NORM	;E2 ‚
		db	PAD_NORM	;E3 „
		db	PAD_NORM	;E4 ‰
		db	PAD_NORM	;E5 Â
		db	PAD_NORM	;E6 Ê
		db	PAD_NORM	;E7 Á
		db	PAD_NORM	;E8 Ë
		db	PAD_NORM	;E9 È
		db	PAD_NORM	;EA Í
		db	PAD_NORM	;EB Î
		db	PAD_NORM	;EC Ï
		db	PAD_NORM	;ED Ì
		db	PAD_NORM	;EE Ó
		db	PAD_NORM	;EF Ô
		db	PAD_NORM	;F0 
		db	PAD_NORM	;F1 Ò
		db	PAD_NORM	;F2 Ú
		db	PAD_NORM	;F3 Û
		db	PAD_NORM	;F4 Ù
		db	PAD_NORM	;F5 ı
		db	PAD_NORM	;F6 ˆ
		db	PAD_NORM	;F7 ˜
		db	PAD_NORM	;F8 ¯
		db	PAD_NORM	;F9 ˘
		db	PAD_NORM	;FA ˙
		db	PAD_NORM	;FB ˚
		db	PAD_NORM	;FC ¸
		db	PAD_NORM	;FD ˝
		db	PAD_NORM	;FE ˛
		db	PAD_DBC		;FF

;==============================================================================
;
;	Thai display sequence check table
;
;==============================================================================
thai_disp_seq_table	label	byte

		db	SEQ_G04		;00 NUL
		db	SEQ_G04		;01 SOH
		db	SEQ_G04		;02 STX
		db	SEQ_G04		;03 EXT
		db	SEQ_G04		;04 EOT
		db	SEQ_G04		;05 ENQ
		db	SEQ_G04		;06 ACK
		db	SEQ_G04		;07 BEL
		db	SEQ_G04		;08 BS
		db	SEQ_G04		;09 HT
		db	SEQ_G04		;0A LF
		db	SEQ_G04		;0B VT
		db	SEQ_G04		;0C FF
		db	SEQ_G04		;0D CR
		db	SEQ_G04		;0E SO
		db	SEQ_G04		;0F SI
		db	SEQ_G04		;10 DLE
		db	SEQ_G04		;11 DC1
		db	SEQ_G04		;12 DC2 
		db	SEQ_G04		;13 DC3
		db	SEQ_G04		;14 DC4
		db	SEQ_G04		;15 NAK
		db	SEQ_G04		;16 SYN
		db	SEQ_G04		;17 ETB
		db	SEQ_G04		;18 CAN
		db	SEQ_G04		;19 EM
		db	SEQ_G04		;1A SUB
		db	SEQ_G04		;1B ESC
		db	SEQ_G04		;1C FS
		db	SEQ_G04		;1D GS
		db	SEQ_G04		;1E RS
		db	SEQ_G04		;1F US
		db	SEQ_G04		;20 SP
		db	SEQ_G04		;21 !
		db	SEQ_G04		;22 "
		db	SEQ_G04		;23 #
		db	SEQ_G04		;24 $
		db	SEQ_G04		;25 %
		db	SEQ_G04		;26 &
		db	SEQ_G04		;27 '
		db	SEQ_G04		;28 (
		db	SEQ_G04		;29 )
		db	SEQ_G04		;2A *
		db	SEQ_G04		;2B +
		db	SEQ_G04		;2C ,
		db	SEQ_G04		;2D -
		db	SEQ_G04		;2E .
		db	SEQ_G04		;2F /
		db	SEQ_G04		;30 0
		db	SEQ_G04		;31 1
		db	SEQ_G04		;32 2
		db	SEQ_G04		;33 3
		db	SEQ_G04		;34 4
		db	SEQ_G04		;35 5
		db	SEQ_G04		;36 6
		db	SEQ_G04		;37 7
		db	SEQ_G04		;38 8
		db	SEQ_G04		;39 9
		db	SEQ_G04		;3A :
		db	SEQ_G04		;3B ;
		db	SEQ_G04		;3C <
		db	SEQ_G04		;3D =
		db	SEQ_G04		;3E >
		db	SEQ_G04		;3F ?
		db	SEQ_G04		;40 @
		db	SEQ_G04		;41 A
		db	SEQ_G04		;42 B
		db	SEQ_G04		;43 C
		db	SEQ_G04		;44 D
		db	SEQ_G04		;45 E
		db	SEQ_G04		;46 F
		db	SEQ_G04		;47 G
		db	SEQ_G04		;48 H
		db	SEQ_G04		;49 I
		db	SEQ_G04		;4A J
		db	SEQ_G04		;4B K
		db	SEQ_G04		;4C L
		db	SEQ_G04		;4D M
		db	SEQ_G04		;4E N
		db	SEQ_G04		;4F O
		db	SEQ_G04		;50 P
		db	SEQ_G04		;51 Q
		db	SEQ_G04		;52 R
		db	SEQ_G04		;53 S
		db	SEQ_G04		;54 T
		db	SEQ_G04		;55 U
		db	SEQ_G04		;56 V
		db	SEQ_G04		;57 W
		db	SEQ_G04		;58 X
		db	SEQ_G04		;59 Y
		db	SEQ_G04		;5A Z
		db	SEQ_G04		;5B [
		db	SEQ_G04		;5C \
		db	SEQ_G04		;5D ]
		db	SEQ_G04		;5E ^
		db	SEQ_G04		;5F _
		db	SEQ_G04		;60 `
		db	SEQ_G04		;61 a
		db	SEQ_G04		;62 b
		db	SEQ_G04		;63 c
		db	SEQ_G04		;64 d
		db	SEQ_G04		;65 e
		db	SEQ_G04		;66 f
		db	SEQ_G04		;67 g
		db	SEQ_G04		;68 h
		db	SEQ_G04		;69 i
		db	SEQ_G04		;6A j
		db	SEQ_G04		;6B k
		db	SEQ_G04		;6C l
		db	SEQ_G04		;6D m
		db	SEQ_G04		;6E n
		db	SEQ_G04		;6F o
		db	SEQ_G04		;70 p
		db	SEQ_G04		;71 q
		db	SEQ_G04		;72 r
		db	SEQ_G04		;73 s
		db	SEQ_G04		;74 t
		db	SEQ_G04		;75 u
		db	SEQ_G04		;76 v
		db	SEQ_G04		;77 w
		db	SEQ_G04		;78 x
		db	SEQ_G04		;79 y
		db	SEQ_G04		;7A z
		db	SEQ_G04		;7B {
		db	SEQ_G04		;7C |
		db	SEQ_G04		;7D }
		db	SEQ_G04		;7E ~
		db	SEQ_G04		;7F DEL
		db	SEQ_G04		;80 Ä
		db	SEQ_G04		;81 Å
		db	SEQ_G04		;82 Ç
		db	SEQ_G04		;83 É
		db	SEQ_G04		;84 Ñ
		db	SEQ_G04		;85 Ö
		db	SEQ_G04		;86 Ü
		db	SEQ_G04		;87 á
		db	SEQ_G04		;88 à
		db	SEQ_G04		;89 â
		db	SEQ_G04		;8A ä
		db	SEQ_G04		;8B ã
		db	SEQ_G04		;8C å
		db	SEQ_G04		;8D ç
		db	SEQ_G04		;8E é
		db	SEQ_G04		;8F è
		db	SEQ_G04		;90 ê
		db	SEQ_G04		;91 ë
		db	SEQ_G04		;92 í
		db	SEQ_G04		;93 ì
		db	SEQ_G04		;94 î
		db	SEQ_G04		;95 ï
		db	SEQ_G04		;96 ñ
		db	SEQ_G04		;97 ó
		db	SEQ_G04		;98 ò
		db	SEQ_G04		;99 ô
		db	SEQ_G04		;9A ö
		db	SEQ_G04		;9B õ
		db	SEQ_G04		;9C ú
		db	SEQ_G04		;9D ù
		db	SEQ_G04		;9E û
		db	SEQ_G04		;9F ü
		db	SEQ_G04		;A0 †
		db	SEQ_G01		;A1 °
		db	SEQ_G01		;A2 ¢
		db	SEQ_G01		;A3 £
		db	SEQ_G01		;A4 §
		db	SEQ_G01		;A5 •
		db	SEQ_G01		;A6 ¶
		db	SEQ_G01		;A7 ß
		db	SEQ_G01		;A8 ®
		db	SEQ_G01		;A9 ©
		db	SEQ_G01		;AA ™
		db	SEQ_G01		;AB ´
		db	SEQ_G01		;AC ¨
		db	SEQ_G01		;AD ≠
		db	SEQ_G02		;AE Æ
		db	SEQ_G02		;AF Ø
		db	SEQ_G02		;B0 ∞
		db	SEQ_G01		;B1 ±
		db	SEQ_G01		;B2 ≤
		db	SEQ_G01		;B3 ≥
		db	SEQ_G01		;B4 ¥
		db	SEQ_G01		;B5 µ
		db	SEQ_G01		;B6 ∂
		db	SEQ_G01		;B7 ∑
		db	SEQ_G01		;B8 ∏
		db	SEQ_G01		;B9 π
		db	SEQ_G01		;BA ∫
		db	SEQ_G01		;BB ª
		db	SEQ_G01		;BC º
		db	SEQ_G01		;BD Ω
		db	SEQ_G01		;BE æ
		db	SEQ_G01		;BF ø
		db	SEQ_G01		;C0 ¿
		db	SEQ_G01		;C1 ¡
		db	SEQ_G01		;C2 ¬
		db	SEQ_G01		;C3 √
		db	SEQ_G04		;C4 ƒ
		db	SEQ_G01		;C5 ≈
		db	SEQ_G04		;C6 ∆
		db	SEQ_G01		;C7 «
		db	SEQ_G01		;C8 »
		db	SEQ_G01		;C9 …
		db	SEQ_G01		;CA  
		db	SEQ_G01		;CB À
		db	SEQ_G01		;CC Ã
		db	SEQ_G01		;CD Õ
		db	SEQ_G01		;CE Œ
		db	SEQ_G03		;CF œ
		db	SEQ_G03		;D0 –
		db	SEQ_G09		;D1 —
		db	SEQ_G03		;D2 “
		db	SEQ_G03		;D3 ”
		db	SEQ_G08		;D4 ‘
		db	SEQ_G09		;D5 ’
		db	SEQ_G09		;D6 ÷
		db	SEQ_G09		;D7 ◊
		db	SEQ_G05		;D8 ÿ
		db	SEQ_G06		;D9 Ÿ
		db	SEQ_G07		;DA ⁄
		db	SEQ_G03		;DB €
		db	SEQ_G03		;DC ‹
		db	SEQ_G03		;DD ›
		db	SEQ_G03		;DE ﬁ
		db	SEQ_G03		;DF ﬂ
		db	SEQ_G03		;E0 ‡
		db	SEQ_G03		;E1 ·
		db	SEQ_G03		;E2 ‚
		db	SEQ_G03		;E3 „
		db	SEQ_G03		;E4 ‰
		db	SEQ_G03		;E5 Â
		db	SEQ_G03		;E6 Ê
		db	SEQ_G07		;E7 Á
		db	SEQ_G10		;E8 Ë
		db	SEQ_G10		;E9 È
		db	SEQ_G10		;EA Í
		db	SEQ_G10		;EB Î
		db	SEQ_G12		;EC Ï
		db	SEQ_G11		;ED Ì
		db	SEQ_G03		;EE Ó
		db	SEQ_G03		;EF Ô
		db	SEQ_G03		;F0 
		db	SEQ_G03		;F1 Ò
		db	SEQ_G03		;F2 Ú
		db	SEQ_G03		;F3 Û
		db	SEQ_G03		;F4 Ù
		db	SEQ_G03		;F5 ı
		db	SEQ_G03		;F6 ˆ
		db	SEQ_G03		;F7 ˜
		db	SEQ_G03		;F8 ¯
		db	SEQ_G03		;F9 ˘
		db	SEQ_G03		;FA ˙
		db	SEQ_G03		;FB ˚
		db	SEQ_G04		;FC ¸
		db	SEQ_G04		;FD ˝
		db	SEQ_G04		;FE ˛
		db	SEQ_G04		;FF

;==============================================================================
;
;	Thai display attribute table
;
;==============================================================================
video_disp_table	label	byte

		db	DISP_NORM	;00 NUL
		db	DISP_NORM	;01 SOH
		db	DISP_NORM	;02 STX
		db	DISP_NORM	;03 EXT
		db	DISP_NORM	;04 EOT
		db	DISP_NORM	;05 ENQ
		db	DISP_NORM	;06 ACK
		db	DISP_NORM	;07 BEL
		db	DISP_NORM	;08 BS
		db	DISP_NORM	;09 HT
		db	DISP_NORM	;0A LF
		db	DISP_NORM	;0B VT
		db	DISP_NORM	;0C FF
		db	DISP_NORM	;0D CR
		db	DISP_NORM	;0E SO
		db	DISP_NORM	;0F SI
		db	DISP_NORM	;10 DLE
		db	DISP_NORM	;11 DC1
		db	DISP_NORM	;12 DC2 
		db	DISP_NORM	;13 DC3
		db	DISP_NORM	;14 DC4
		db	DISP_NORM	;15 NAK
		db	DISP_NORM	;16 SYN
		db	DISP_NORM	;17 ETB
		db	DISP_NORM	;18 CAN
		db	DISP_NORM	;19 EM
		db	DISP_NORM	;1A SUB
		db	DISP_NORM	;1B ESC
		db	DISP_NORM	;1C FS
		db	DISP_NORM	;1D GS
		db	DISP_NORM	;1E RS
		db	DISP_NORM	;1F US
		db	DISP_NORM	;20 SP
		db	DISP_NORM	;21 !
		db	DISP_NORM	;22 "
		db	DISP_NORM	;23 #
		db	DISP_ENH	;24 $
		db	DISP_NORM	;25 %
		db	DISP_NORM	;26 &
		db	DISP_NORM	;27 '
		db	DISP_NORM	;28 (
		db	DISP_NORM	;29 )
		db	DISP_NORM	;2A *
		db	DISP_NORM	;2B +
		db	DISP_NORM	;2C ,
		db	DISP_NORM	;2D -
		db	DISP_NORM	;2E .
		db	DISP_NORM	;2F /
		db	DISP_NORM	;30 0
		db	DISP_NORM	;31 1
		db	DISP_NORM	;32 2
		db	DISP_NORM	;33 3
		db	DISP_NORM	;34 4
		db	DISP_NORM	;35 5
		db	DISP_NORM	;36 6
		db	DISP_NORM	;37 7
		db	DISP_NORM	;38 8
		db	DISP_NORM	;39 9
		db	DISP_NORM	;3A :
		db	DISP_NORM	;3B ;
		db	DISP_NORM	;3C <
		db	DISP_NORM	;3D =
		db	DISP_NORM	;3E >
		db	DISP_NORM	;3F ?
		db	DISP_NORM	;40 @
		db	DISP_NORM	;41 A
		db	DISP_NORM	;42 B
		db	DISP_NORM	;43 C
		db	DISP_NORM	;44 D
		db	DISP_NORM	;45 E
		db	DISP_NORM	;46 F
		db	DISP_NORM	;47 G
		db	DISP_NORM	;48 H
		db	DISP_NORM	;49 I
		db	DISP_NORM	;4A J
		db	DISP_NORM	;4B K
		db	DISP_NORM	;4C L
		db	DISP_NORM	;4D M
		db	DISP_NORM	;4E N
		db	DISP_NORM	;4F O
		db	DISP_NORM	;50 P
		db	DISP_ENH	;51 Q
		db	DISP_NORM	;52 R
		db	DISP_NORM	;53 S
		db	DISP_NORM	;54 T
		db	DISP_NORM	;55 U
		db	DISP_NORM	;56 V
		db	DISP_NORM	;57 W
		db	DISP_NORM	;58 X
		db	DISP_NORM	;59 Y
		db	DISP_NORM	;5A Z
		db	DISP_NORM	;5B [
		db	DISP_NORM	;5C \
		db	DISP_NORM	;5D ]
		db	DISP_NORM	;5E ^
		db	DISP_NORM	;5F _
		db	DISP_NORM	;60 `
		db	DISP_NORM	;61 a
		db	DISP_NORM	;62 b
		db	DISP_NORM	;63 c
		db	DISP_NORM	;64 d
		db	DISP_NORM	;65 e
		db	DISP_NORM	;66 f
		db	DISP_ENH	;67 g
		db	DISP_NORM	;68 h
		db	DISP_NORM	;69 i
		db	DISP_ENH	;6A j
		db	DISP_NORM	;6B k
		db	DISP_NORM	;6C l
		db	DISP_NORM	;6D m
		db	DISP_NORM	;6E n
		db	DISP_NORM	;6F o
		db	DISP_ENH	;70 p
		db	DISP_ENH	;71 q
		db	DISP_NORM	;72 r
		db	DISP_NORM	;73 s
		db	DISP_NORM	;74 t
		db	DISP_NORM	;75 u
		db	DISP_NORM	;76 v
		db	DISP_NORM	;77 w
		db	DISP_NORM	;78 x
		db	DISP_ENH	;79 y
		db	DISP_NORM	;7A z
		db	DISP_NORM	;7B {
		db	DISP_NORM	;7C |
		db	DISP_NORM	;7D }
		db	DISP_NORM	;7E ~
		db	DISP_NORM	;7F DEL
		db	DISP_ENH	;80 Ä
		db	DISP_ENH	;81 Å
		db	DISP_ENH	;82 Ç
		db	DISP_ENH	;83 É
		db	DISP_ENH	;84 Ñ
		db	DISP_ENH	;85 Ö
		db	DISP_ENH	;86 Ü
		db	DISP_ENH	;87 á
		db	DISP_ENH	;88 à
		db	DISP_ENH	;89 â
		db	DISP_ENH	;8A ä
		db	DISP_ENH	;8B ã
		db	DISP_ENH	;8C å
		db	DISP_ENH	;8D ç
		db	DISP_ENH	;8E é
		db	DISP_ENH	;8F è
		db	DISP_ENH	;90 ê
		db	DISP_ENH	;91 ë
		db	DISP_ENH	;92 í
		db	DISP_ENH	;93 ì
		db	DISP_ENH	;94 î
		db	DISP_ENH	;95 ï
		db	DISP_ENH	;96 ñ
		db	DISP_ENH	;97 ó
		db	DISP_ENH	;98 ò
		db	DISP_ENH	;99 ô
		db	DISP_ENH	;9A ö
		db	DISP_ENH	;9B õ
		db	DISP_ENH	;9C ú
		db	DISP_ENH	;9D ù
		db	DISP_ENH	;9E û
		db	DISP_ENH	;9F ü
		db	DISP_NORM	;A0 †
		db	DISP_NORM	;A1 °
		db	DISP_NORM	;A2 ¢
		db	DISP_NORM	;A3 £
		db	DISP_NORM	;A4 §
		db	DISP_NORM	;A5 •
		db	DISP_NORM	;A6 ¶
		db	DISP_NORM	;A7 ß
		db	DISP_NORM	;A8 ®
		db	DISP_NORM	;A9 ©
		db	DISP_EXT	;AA ™
		db	DISP_EXT	;AB ´
		db	DISP_NORM	;AC ¨
		db	DISP_ENH	;AD ≠
		db	DISP_ENH	;AE Æ
		db	DISP_ENH	;AF Ø
		db	DISP_ENH	;B0 ∞
		db	DISP_NORM	;B1 ±
		db	DISP_NORM	;B2 ≤
		db	DISP_NORM	;B3 ≥
		db	DISP_NORM	;B4 ¥
		db	DISP_NORM	;B5 µ
		db	DISP_NORM	;B6 ∂
		db	DISP_NORM	;B7 ∑
		db	DISP_NORM	;B8 ∏
		db	DISP_NORM	;B9 π
		db	DISP_NORM	;BA ∫
		db	DISP_EXT	;BB ª
		db	DISP_NORM	;BC º
		db	DISP_EXT	;BD Ω
		db	DISP_NORM	;BE æ
		db	DISP_EXT	;BF ø
		db	DISP_NORM	;C0 ¿
		db	DISP_NORM	;C1 ¡
		db	DISP_NORM	;C2 ¬
		db	DISP_NORM	;C3 √
		db	DISP_ENH	;C4 ƒ
		db	DISP_NORM	;C5 ≈
		db	DISP_ENH	;C6 ∆
		db	DISP_NORM	;C7 «
		db	DISP_EXT	;C8 »
		db	DISP_NORM	;C9 …
		db	DISP_EXT	;CA  
		db	DISP_NORM	;CB À
		db	DISP_EXT	;CC Ã
		db	DISP_NORM	;CD Õ
		db	DISP_EXT	;CE Œ
		db	DISP_ENH	;CF œ
		db	DISP_NORM	;D0 –
		db	DISP_G0		;D1 —
		db	DISP_NORM	;D2 “
		db	DISP_ENH	;D3 ”
		db	DISP_G0		;D4 ‘
		db	DISP_G0		;D5 ’
		db	DISP_G0		;D6 ÷
		db	DISP_G0		;D7 ◊
		db	DISP_G5		;D8 ÿ
		db	DISP_G5		;D9 Ÿ
		db	DISP_G5		;DA ⁄
		db	DISP_ENH	;DB €
		db	DISP_ENH	;DC ‹
		db	DISP_ENH	;DD ›
		db	DISP_NORM	;DE ﬁ
		db	DISP_ENH	;DF ﬂ
		db	DISP_NORM	;E0 ‡
		db	DISP_NORM	;E1 ·
		db	DISP_ENH	;E2 ‚
		db	DISP_ENH	;E3 „
		db	DISP_ENH	;E4 ‰
		db	DISP_ENH	;E5 Â
		db	DISP_ENH	;E6 Ê
		db	DISP_G1		;E7 Á
		db	DISP_G3		;E8 Ë
		db	DISP_G3		;E9 È
		db	DISP_G3		;EA Í
		db	DISP_G3		;EB Î
		db	DISP_G4		;EC Ï
		db	DISP_G2		;ED Ì
		db	DISP_NORM	;EE Ó
		db	DISP_NORM	;EF Ô
		db	DISP_NORM	;F0 
		db	DISP_NORM	;F1 Ò
		db	DISP_ENH	;F2 Ú
		db	DISP_NORM	;F3 Û
		db	DISP_ENH	;F4 Ù
		db	DISP_ENH	;F5 ı
		db	DISP_ENH	;F6 ˆ
		db	DISP_ENH	;F7 ˜
		db	DISP_ENH	;F8 ¯
		db	DISP_ENH	;F9 ˘
		db	DISP_NORM	;FA ˙
		db	DISP_NORM	;FB ˚
		db	DISP_ENH	;FC ¸
		db	DISP_ENH	;FD ˝
		db	DISP_ENH	;FE ˛
		db	DISP_ENH	;FF

;==============================================================================
;
;	Video offset table
;
;==============================================================================
video_offset_table	label	word
		dw	MAX_ROW	 dup(0)

;==============================================================================
;
;	Virtual Screen Ram segment location
;
;==============================================================================
ALIGN	16	;make paragraph
;; after TSM 1.20 August move vc_3rd to vc_1st
;; after TSM 1.30C move vc_3rd to vc_1st
vc_3rd		label	word
vc_1st		dw	CRT_BUF_SIZE/2 dup(?)
end_vc_1st	dw	ROW_SIZE/2     dup(?)		; protect from scroll

ALIGN	16	;make paragraph
vc_2nd		dw	CRT_BUF_SIZE/2 dup(?)
end_vc_2nd	dw	ROW_SIZE/2     dup(?)		; protect from scroll

;;
;; after TSM 1.20 August move vc_3rd to vc_1st
;; 
;;ALIGN	16	;make paragraph
;;vc_3rd		dw	CRT_BUF_SIZE/2 dup(?)
;;end_vc_3rd	dw	ROW_SIZE/2     dup(?)		; protect from scroll
;;

;==============================================================================
;
;	Temperary stack (use in load + exec printer in tsm-l.asm)
;
;==============================================================================
ALIGN	16	;make paragraph
		dw	80h dup(?)		;stack areas
ALIGN	16	;make paragraph
temp_stack	label	word			;and also end of resident
		db	'END OF TSM AREA.'
						;area
code		ends
;
end	

















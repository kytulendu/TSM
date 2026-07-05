page	60,132
Title	V-VIDEO.ASM --- Video Control BIOS
;============================================================================
;
;
;	Program : V-VIDEO.ASM
;	Purpose : This module contains comtrol video bios modules
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: Oct 29, 1987
;	Last update	: Jan 8, 1990
;
;
;	Tools		: MASM Version 4.0
;			: LINK Version 3.51
;
;
;	Compile Method	: MASM V-VIDEO;
;
;============================================================================

include	tsm.inc
ifdef debug
include	v-video.pub
endif

public	video_entry_table_ptr
public	video_entry_table
public	video_entry_len

public	set_mode
public	char_load
public	alt_select
public	turnoff_cursor
public	turnoff_screen
public	turnon_screen
public	get_real_cursor_posn
public	set_real_cursor_posn
public	set_cursor_posn
public	set_cursor_type
public	set_crt_start
public	select_video_parms
public	select_font
public	change_font
public	change_video
public	change_page
public	check_text_mode
public	init_norm_screen
public	init_thai_screen
public	correct_crt_start
public	change_screen

public	video_write_table_ptr
public	video_write_table
public	video_write_len

public	convert_attr
public	update_attr
public	recall_cursor_rf
public	recall_cursor_t25
public	write_cursor_rf
public	write_cursor_t25
public	write_thai
public	write_blank
public	write_vowel
public	write_middle
public	write_bottom
public	read_screen

public	set_crt_mode
public	deactivate_video
public	video_io
public	video_done
public	video_ret
public	load_font8
public	load_font25
public	control_pos_adj
public	control_pos_adj_parm
public	control_sec_pos_adj
public	compute_status_addr

public	save_tbl
public	save_tbl_end
public	save_crt_mode
public	save_int05
public	save_int08
public	save_int10
public	save_int1f
public	save_int43
public	save_alt_tbl_ptr
public	save_font8x14
public	save_font8x8
public	save_font8x8_ext
public	save_font9x14
public	save_font8x16
public	save_font9x16
public	font_load_table
public	download_font25_table
public	download_font8_table
public	active_font8x14
public	active_font8x8
public	active_font8x8_ext
public	active_font9x14
public	active_font8x16
public	active_font9x16
public	active_font25_1
public	active_font25_2
public	active_video_parms_ptr
public	alpha_font_tbl_ptr
public	alpha_font_ptr
public	alpha_font_size
public	alpha_font_tbl
public	video_parms_ptr

extrn	dds_abs0		:NEAR
extrn	dds_bios		:NEAR
extrn	check_group		:NEAR
extrn	move_screen		:NEAR
extrn	read_sequence		:NEAR
extrn	check_group2		:NEAR
extrn	scroll_left_t25		:NEAR
extrn	scroll_right_t25	:NEAR
extrn	lotus_set		:NEAR

extrn	move_screen_rf		:NEAR
extrn	set_busy_status		:NEAR
extrn	get_busy_flag_addr	:NEAR
extrn	select_update_mode	:NEAR

extrn	get_position_offset	:NEAR
extrn	hide_cursor_rf		:NEAR
extrn	hide_cursor_t25		:NEAR
extrn	thairf_vector		:WORD
extrn	thai25_vector		:WORD
extrn	font25_thai_buf1 	:BYTE
extrn	font25_thai_buf2	:BYTE
extrn	font8x16_thai		:BYTE
extrn	font8x14_thai		:BYTE
extrn	init_thai_flag		:BYTE
extrn	video_gate		:BYTE
extrn	font_block		:BYTE
extrn	video_type		:BYTE
extrn	monitor_type		:BYTE
extrn	mode8_option		:WORD
extrn	video_description_byte1	:BYTE
extrn	video_description_byte2	:BYTE
extrn	video_description_byte3	:BYTE
extrn	thai_text_crt_mode	:BYTE
extrn	enable_real_cursor	:BYTE
extrn	enable_use_bw		:BYTE
extrn	vdo_prt_sync		:BYTE
extrn	debug_mode		:BYTE

extrn	system_vcb		:BYTE
extrn	ccrt_mode		:BYTE
extrn	ecrt_mode		:BYTE
extrn	mode_option		:WORD
extrn	mode_option_1		:BYTE
extrn	video_mode		:BYTE
extrn	font_mode		:BYTE
extrn	video_lock		:BYTE
extrn	font_lock		:BYTE
extrn	check_blank		:BYTE
extrn	chk_blk_cnt		:BYTE
extrn	chk_spe_cnt		:BYTE
extrn	chk_spe_ptr		:DWORD
extrn	chk_atb_cnt		:BYTE
extrn	chk_atb_ptr		:DWORD
extrn	chk_dbc_cnt		:BYTE
extrn	chk_dbc_ptr		:DWORD
extrn	vc1_seg			:WORD
extrn	vc2_seg			:WORD
extrn	vc3_seg			:WORD
extrn	disp_status		:BYTE
extrn	thai_posn		:WORD
extrn	numl_posn		:WORD
extrn	scrl_posn		:WORD
extrn	capl_posn		:WORD
extrn	inst_posn		:WORD
extrn	time_posn		:WORD
extrn	thai_attr		:BYTE
extrn	numl_attr		:BYTE
extrn	scrl_attr		:BYTE
extrn	capl_attr		:BYTE
extrn	inst_attr		:BYTE
extrn	time_attr		:BYTE

extrn	act_thai_posn		:WORD
extrn	act_numl_posn		:WORD
extrn	act_scrl_posn		:WORD
extrn	act_capl_posn		:WORD
extrn	act_inst_posn		:WORD
extrn	act_time_posn		:WORD

extrn	install_ok_flag		:BYTE
extrn	video_handle		:BYTE
extrn	mask_spe_byte		:BYTE
extrn	mask_atb_byte		:BYTE
extrn	mask_dbc_byte		:BYTE
extrn	current_vcb		:WORD
extrn	select_handle		:BYTE
extrn	select_mode		:BYTE
extrn	select_vcb		:WORD
extrn	select_option		:WORD
extrn	activate_flag		:BYTE
extrn	vcb0		   	:WORD
extrn	vcb1		   	:WORD
extrn	vcb2		   	:WORD
extrn	vcb3		   	:WORD
extrn	vcb4		   	:WORD
extrn	vcb5		   	:WORD
extrn	vcb6		   	:WORD
extrn	vcb7		   	:WORD
extrn	vcb_table		:WORD
extrn	vcb_max			:BYTE
extrn	handle_map_table	:BYTE
extrn	pad_blank_table		:BYTE
extrn	pcb_tbl			:DWORD
extrn	mode_flag		:BYTE


code		segment public para 'code'
		assume	cs:code,ds:code

set_mode:		jmp	cs:[set_mode_ptr]
char_load:		jmp	cs:[char_load_ptr]
alt_select:		jmp	cs:[alt_select_ptr]
turnoff_cursor:		jmp	cs:[turnoff_cursor_ptr]
turnoff_screen:		jmp	cs:[turnoff_screen_ptr]
turnon_screen:		jmp	cs:[turnon_screen_ptr]
get_real_cursor_posn:	jmp	cs:[get_real_cursor_posn_ptr]
set_real_cursor_Posn:	jmp	cs:[set_real_cursor_posn_ptr]
set_cursor_posn:	jmp	cs:[set_cursor_posn_ptr]
set_cursor_type:	jmp	cs:[set_cursor_type_ptr]
set_crt_start:		jmp	cs:[set_crt_start_ptr]
select_video_parms:	jmp	cs:[select_video_parms_ptr]
select_font:		jmp	cs:[select_font_ptr]
change_font:		jmp	cs:[change_font_ptr]
change_video:		jmp	cs:[change_video_ptr]
change_page:		jmp	cs:[change_page_ptr]
check_text_mode:	jmp	cs:[check_text_mode_ptr]
init_norm_screen:	jmp	cs:[init_norm_screen_ptr]
init_thai_screen:	jmp	cs:[init_thai_screen_ptr]
correct_crt_start:	jmp	cs:[correct_crt_start_ptr]
change_screen:		jmp	cs:[change_screen_ptr]

convert_attr:		jmp	cs:[convert_attr_ptr]
update_attr:		jmp	cs:[update_attr_ptr]
recall_cursor_rf:	jmp	cs:[recall_cursor_rf_ptr]
recall_cursor_t25:	jmp	cs:[recall_cursor_t25_ptr]
write_cursor_rf:	jmp	cs:[write_cursor_rf_ptr]
write_cursor_t25:	jmp	cs:[write_cursor_t25_ptr]
write_thai:		jmp	cs:[write_thai_ptr]
write_blank:		jmp	cs:[write_blank_ptr]
write_vowel:		jmp	cs:[write_vowel_ptr]
write_middle:		jmp	cs:[write_middle_ptr]
write_bottom:		jmp	cs:[write_bottom_ptr]
read_screen:		jmp	cs:[read_screen_ptr]

video_entry_table_ptr	dw	video_entry_table
video_entry_table	label	word
set_mode_ptr		dw	00h
char_load_ptr		dw	00h
alt_select_ptr		dw	00h
turnoff_cursor_ptr  	dw	00h
turnoff_screen_ptr  	dw	00h
turnon_screen_ptr   	dw	00h
get_real_cursor_posn_ptr 	dw	00h
set_real_cursor_posn_ptr 	dw	00h
set_cursor_posn_ptr 	dw	00h
set_cursor_type_ptr 	dw	00h
set_crt_start_ptr   	dw	00h
select_video_parms_ptr	dw	00h
select_font_ptr		dw	00h
change_font_ptr		dw	00h
change_video_ptr	dw	00h
change_page_ptr		dw	00h
check_text_mode_ptr 	dw	00h
init_norm_screen_ptr	dw	00h
init_thai_screen_ptr	dw	00h
correct_crt_start_ptr	dw	00h
change_screen_ptr	dw	00h
video_entry_len		dw	($-offset video_entry_table)/2

video_write_table_ptr	dw	video_write_table
video_write_table	label	word
convert_attr_ptr	dw	00h
update_attr_ptr		dw	00h
recall_cursor_rf_ptr	dw	00h
recall_cursor_t25_ptr	dw	00h
write_cursor_rf_ptr	dw	00h
write_cursor_t25_ptr	dw	00h
write_thai_ptr		dw	00h
write_blank_ptr		dw	00h
write_vowel_ptr		dw	00h
write_middle_ptr	dw	00h
write_bottom_ptr	dw	00h
read_screen_ptr		dw	00h
video_write_len		dw	($-offset video_write_table)/2


subttl		Thai Video Interrupt Entry Point
page
;==============================================================================
;
;	THAI VIDEO INTERRUPT
;
;	This interrupt service routine handles interrupt video (10h)
;	requests from application programs. Types of interrupt functions
;	serviced are listed below :-
;
;		function (00)  - SET DISPLAY MODE
;		function (01)  - SET CURSOR TYPE
;		function (02)  - SET CURSOR POSITION
;		function (03)  - READ CURSOR POSITION
;		function (05)  - SELECT ACTIVE PAGE
;		function (06)  - SCROLL UP
;		function (07)  - SCROLL DOWN
;		function (08)  - READ AC CURRENT
;		function (09)  - WRITE AC CURRENT
;		function (0A)  - WRITE C CURRENT
;		function (0B)  - SET COLOR PALETTE
;		function (0E)  - WRITE TELETYPE
;		function (0F)  - READ VIDEO STATE
;		function (10)  - RESERVED
;		function (11)  - RESERVED
;		function (12)  - RESERVED
;		function (13)  - WRITE STRING
;
;	Some functions are not supported by Thai Display Interface
;	because they are graphic functions are listed below :-
;
;		function (04)  - READ LIGHT PEN
;		function (0C)  - WRITE DOT
;		function (0D)  - READ DOT
;
;	Special functions that enhance by Thai Display Interface are :-
;
;		function (80)  - CHECK GROUP THAI CHARACTER
;		function (81)  - MOVE SCREEN
;		function (82)  - READ CHARACTER SEQUENCE
;		function (83)  - CHECK GROUP THAI CHARACTER 2
;		function (86)  - SCROLL LEFT
;		function (87)  - SCROLL RIGHT
;		function (89)  - LOTUS SUPPORT ROUTINE
;
;	The parameters pass Thur each function are similar to that list in
;	bios Listing of IBM Technical Reference Manual, Remember Thai Display
;	interface routine will active only when application programs has
;	set display mode to the appropriate mode.
;
;==============================================================================

page
;
;	This table defines the routines which the various types of interrupts
;	which can occur on the interrupt video interface.
;
normal_vector		label	word
			dw	set_mode	;00 Set display mode
			dw	video_ret	;01 Set cursor type
			dw	video_ret	;02 Set cursor position
			dw	video_ret	;03 Read cursor position
			dw	video_ret	;04 Read light pen
			dw	video_ret	;05 Select active page
			dw	video_ret	;06 Scroll up
			dw	video_ret	;07 Scroll down
			dw	video_ret	;08 Read ac current
			dw	video_ret	;09 Write ac current
			dw	video_ret	;0A Write c current
			dw	video_ret	;0B Set color palette
			dw	video_ret	;0C Write dot
			dw	video_ret	;0D Read dot
			dw	video_ret	;0E Write teletype
			dw	video_ret	;0F Read video state
			dw	video_ret	;10 Set palatte
			dw	char_load	;11 Char load
			dw	alt_select	;12 Alternate select
			dw	video_ret	;13 Write string
			dw	video_ret	;14 Reserve
			dw	video_ret	;15 Reserve
			dw	video_ret	;16 Reserve
			dw	video_ret	;17 Reserve
			dw	video_ret	;18 Reserve
			dw	video_ret	;19 Reserve
			dw	video_ret	;1A Read/Write display code
			dw	video_ret	;1B Return func. & info.
			dw	video_ret	;1C Save video state
VIDEO_END	=	($ - offset normal_vector)/2 -1

;
;	This table defines the routines which is the function of
;	Thai Video interrupt.  These functions are begin from 80h

extended_vector		label	word
			dw	check_group	;80 CHECK GROUP THAI CHAR.
			dw	move_screen	;81 MOVE DATA IN/OUT SCREEN
			dw	read_sequence	;82 READ SEQUENCE
			dw	check_group2	;83 CHECK GROUP THAI CHAR 2.
			dw	video_ret	;84 Reserve
			dw	video_ret	;85 Reserve
			dw	scroll_left_t25	;86 Scroll left
			dw	scroll_right_t25;87 Scroll right
			dw	video_ret	;88 Reserve
			dw	lotus_set	;89 Lotus set routine
VIDEO_EXT_END	=	($-extended_vector)/2 -1

extended_vector_rf	label	word
			dw	video_ret	;80 CHECK GROUP THAI CHAR.
			dw	move_screen_rf	;81 MOVE DATA IN/OUT SCREEN
			dw	video_ret	;82 READ SEQUENCE
			dw	video_ret	;83 CHECK GROUP THAI CHAR 2.
			dw	video_ret	;84 Reserve
			dw	video_ret	;85 Reserve
			dw	video_ret	;86 Scroll left
			dw	video_ret	;87 Scroll right
			dw	video_ret	;88 Reserve
			dw	video_ret	;89 Lotus set routine

;
;	This table defines the routines which is the support function of
;	Emulation program.  These functions are begin from A0h

extended_vector_emv	label	word
			dw	set_busy_status		;A0 Set program busy status
			dw	get_busy_flag_addr	;A1 Get busy flag addr
			dw	select_update_mode	;A2 Select refresh update mode
VIDEO_EMV_END	=	($-extended_vector_emv)/2 -1

video_vector		dw	normal_vector
video_vector_ext	dw	extended_vector_rf
video_vector_emv	dw	extended_vector_emv

video_table		label	word
			dw	thairf_vector	;0 - Normal & Refresh mode 0
			dw	thairf_vector	;1 - Normal & Refresh mode 1
			dw	normal_vector	;2 - Thai  8 lines mode
			dw	thai25_vector	;3 - Thai 25 lines mode
			dw	normal_vector	;4 - Thai graphic mode
			dw	normal_vector	;5 - Hercules graphic mode 0
			dw	normal_vector	;6 - Hercules graphic mode 1
			dw	normal_vector	;7 - English graphic  mode

save_tbl		label	dword
video_parms_ptr 	dd      00h		;dword 1 = video parameter
			dd	00h		;dword 2 = dymanic save area
alpha_font_tbl_ptr	dd	00h		;dword 3 = alpha mode aux
			dd	00h		;dword 4
			dd	00h		;dword 5
			dd	00h		;dword 6
			dd	00h		;dword 7
save_tbl_end		dw	$-offset save_tbl

alpha_font_tbl		label	byte
alpha_font_size		db	10h		;byte per char
			db	00h		;block to load
			dw	100h		;count to store
			dw	00h		;char offset
alpha_font_ptr		dd	00h		;font address
			db	19h		;row
			db	03h,07h,0ffh	;crt mode

save_crt_mode		db	00h
save_int05		dd	00h
save_int08		dd	00h
save_int10		dd	00h
save_int1d		dd	00h
save_int1f		dd	00h
save_int42		dd	00h
save_int43		dd	00h
save_int6d		dd	00h
save_alt_tbl_ptr	dd	00h
save_font8x14		dd	00h
save_font8x8		dd	00h
save_font8x8_ext	dd	00h
save_font9x14		dd	00h
save_font8x16		dd	00h
save_font9x16		dd	00h

font_load_table		label	dword
active_font8x14		dd	00h	 	;BH = 2,6
active_font8x8		dd	00h		;BH = 3
active_font8x8_ext	dd	00h		;BH = 4
active_font9x14		dd	00h		;BH = 5
active_font8x16		dd	00h	 	;BH = 6
active_font9x16		dd	00h		;BH = 7 ?

active_font25_1		dd	00h
active_font25_2		dd	00h
active_video_parms_ptr	dd	00h

download_font25_table	label	byte
			dd	00h		;Font 25 pointer
			dw	00h		;Font 25 count
			dd	00h		;Font 25 extend pointer
			dw	00h		;Font 25 extend count

download_font8_table	label	byte
			db	00h		;Font hight
			dd	00h		;Font 8 pointer
			dw	00h		;Font 8 count

subttl		video_io
page
;==============================================================================
;
;	VIDEO IO (INTERRUPT 10h)
;
;	This procedure is the entry point for calls to THAI VIDEO INTERRUPT
;	All calls are serviced by function number in ah
;
;==============================================================================
video_io	proc	far
;;;;;;;;;;;;;;;;call	turnoff_keyboard
		cli
		inc	cs:video_gate		;Count visitor
		sti

		cld
		push	es
		push	di
		push	si
		push	ds
		push	ax
		push	bx
		push	cx
		push	dx
		push	bp
		mov	bp,sp

		call	net50_call

		cmp	ah,0			;check for set mode call
		jne	video_io_1
		call	activate_handle		;change handle
		mov	[bp].p_ax,ax	       	;overwrite ax

video_io_1:	;
		;	Check for enhance function which begin at 80h
		;
		test	ah,80h			;check for bit 7 on
		jnz	video_io_ext		;skip if normal function

		cmp	ah,VIDEO_END
		ja	video_ret		;goto old int 10h
		mov	si,cs:[video_vector]	;get base vector

video_io_2:	;
		;	Decode the function call and dispatch it.
		;
		mov	al,ah
		xor	ah,ah
		shl	ax,1
		add	si,ax			;bias with video vector

		call	dds_bios
		assume	ds:bios_data
		mov	ax,[bp].p_ax	       	;recall ax
		call	word ptr cs:[si]	;go.

video_done:	;
		;	exit to caller
		;
		mov	sp,bp
		pop	bp
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		pop	ds
		pop	si
		pop	di
		pop	es
		jmp	video_x

video_io_ext:	;
		;	Check for extened function
		;
		cmp	ah,0a0h			;check emualtion function
		jae	video_io_ext_2

		sub	ah,80h
		cmp	ah,VIDEO_EXT_END	;Check for excess function no.
		ja	video_ret		;goto old int 10h
		mov	si,cs:[video_vector_ext]
		jmp	video_io_2		;do to dispatch call

video_io_ext_2:	;
		;	Check for emulation extened function
		;
		sub	ah,0a0h
		cmp	ah,VIDEO_EMV_END	;Check for excess function no.
		ja	video_ret		;goto old int 10h
		mov	si,cs:[video_vector_emv]
		jmp	video_io_2		;do to dispatch call

video_ret:	;
		;	Go to Old interrupt 10h
		;
		mov	sp,bp
		pop	bp
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		pop	ds
		pop	si
		pop	di
		pop	es

		;
		;	Recall VGA CRT Paramater before call Old int 10h
		;
		push	word ptr cs:[video_parms_ptr]
		push	word ptr cs:[video_parms_ptr]+2
		push	es
		push	bx
		les	bx,dword ptr cs:[save_alt_tbl_ptr]
		les	bx,dword ptr es:[bx]
		mov	word ptr cs:[video_parms_ptr],bx
		mov	word ptr cs:[video_parms_ptr]+2,es
		pop	bx
		pop	es

		push	bp			;save bp for old BIOS XT
		pushf
		call	dword ptr cs:[save_int10]
		pop	bp

		pop	word ptr cs:[video_parms_ptr]+2
		pop	word ptr cs:[video_parms_ptr]
video_x:
;;;;;;;;;;;;;;;;call	turnon_keyboard
		cli
		dec	cs:video_gate		;Shout the door
		sti
		iret

video_io	endp


net50_call	proc	near
		cmp	ah,0	;set mode
		je	net50_call_1
		cmp	ah,2	;set cursor pos
		je	net50_call_1
		cmp	ah,6	;scroll up
		je	net50_call_1
		cmp	ah,7	;scroll down
		je	net50_call_1
		cmp	ah,9	;write ac
		je	net50_call_1
		cmp	ah,0ah	;write c
		je	net50_call_1
		cmp	ah,0eh	;write tele.
		jne	net50_call_x
net50_call_1:
		push	es
		push	di
		push	si
		push	ds
		push	ax
		push	bx
		push	cx
		push	dx
		push	bp

		int	50h

		pop	bp
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		pop	ds
		pop	si
		pop	di
		pop	es

net50_call_x:	ret
net50_call	endp
;==============================================================================
;
;	Set CRT Mode
;	Input : AL = CRT mode
;
;==============================================================================
set_crt_mode	proc	near
		push	ds
		push	bx

		push	ax
		mov	ah,12h			;Alternate select
		mov	bl,30h			;select text scan line
		mov	al,2			;select 400 scan line
		int	VIDEO_INT
		pop	ax

		call	dds_bios
		assume	ds:bios_data
		mov	bx,equip_flag
		and	bx,NOT 30h

		cmp	al,MONOCHROME
		jne	set_crt_mode_1

		;
		;	Set Monochrome mode
		;
		or	bx,MONO_CRT
		jmp	set_crt_mode_2

set_crt_mode_1:
		or	bx,COLOR_CRT

set_crt_mode_2:
		mov	equip_flag,bx
		mov	ah,0h		;set mode function
		int	VIDEO_INT

		pop	bx
		pop	ds
		ret
set_crt_mode	endp


subttl		deactivate_video
page
;============================================================================
;
;	Deactivate Video variable
;
;	this procedure recall essencial video parameters to original values
;
;============================================================================
deactivate_video	proc	near

		mov	cs:[mode_flag],1	;indicate mode changed
						;for TOS
		call	init_norm_screen

		mov	dh,0			;select english font
		call	select_font

		;
		;	Recall alternate video parameter
		;
		call	dds_bios
		assume	ds:bios_data
		les	bx,dword ptr cs:[save_alt_tbl_ptr]
		mov	word ptr [alt_tbl_ptr],bx
		mov	word ptr [alt_tbl_ptr]+2,es

		;
		;	Recall interrupt 5h
		;
		call	dds_abs0
		assume	ds:abs0
		les	bx,dword ptr cs:[save_int05]
		mov	word ptr [int05_ptr],bx
		mov	word ptr [int05_ptr]+2,es

		;
		;	Recall interrupt 8h
		;
		call	dds_abs0
		assume	ds:abs0
		les	bx,dword ptr cs:[save_int08]
		cli
		mov	word ptr [int08_ptr],bx
		mov	word ptr [int08_ptr]+2,es
		sti

		;
		;	Recall interrupt 10h
		;
		call	dds_abs0
		assume	ds:abs0
		les	bx,dword ptr cs:[save_int10]
		mov	word ptr [int10_ptr],bx
		mov	word ptr [int10_ptr]+2,es

		;
		;	Recall current CRT mode
		;
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		mov	ah,00h			;set video mode
		mov	al,[save_crt_mode]
		call	set_crt_mode
		ret

deactivate_video	endp


subttl		no_cursor
page
;============================================================================
;
;	NO CURSOR
;
;	hide cursor in Thai 25 mode & Thai refresh mode
;
;============================================================================
no_cursor	proc	near

		push	ax
		mov	al,cs:video_handle
		cmp	al,HANDLE_1
		jbe	no_cursor_1

		cmp	al,HANDLE_3
		je	no_cursor_2
		jmp	no_cursor_x

no_cursor_1:	call	hide_cursor_rf
		jmp	no_cursor_x

no_cursor_2:	call	hide_cursor_t25

no_cursor_x:	pop	ax
		ret

no_cursor	endp


subttl		activate_handle
page
;============================================================================
;
;	Activate Handle
;	This procedure can oly be called from int 10h ,set mode function
;
;============================================================================
activate_handle	proc	near
		push	ds
		push	bp
		push	ax

		;
		;	Turn off cursor
		;
		call	no_cursor

		mov	ax,cs
		mov	es,ax
		mov	ds,ax
		assume	ds:code,es:code
		cld

		;
		;	Check debug screen mode
		;
		cmp	cs:[debug_mode],THAI_DEBUG_SCREEN
		jne	activate_handle_0a

		pop	ax
		mov	al,THAI_MODE_8+80h	;set not clear bit
		push	ax
		jmp	activate_handle_0b

activate_handle_0a:
		;
		;	Patch code for tgaxface mode
		;
		pop	ax			;get CRT mode
		push	ax
		and	al,7fh			;cut high bit
		cmp	al,THAI_MODE_8		;check tgaxface mode
		jne	activate_handle_0x

activate_handle_0b:
		;
		;	Emulate tgaxface mode
		;
		mov	select_handle,HANDLE_3
		mov	si,offset vcb3
		mov	select_vcb,si
		mov	ax,mode8_option
		mov	select_option,ax
		mov	activate_flag,ON
		mov	al,[si].vcb_ecrt_mode
		mov	select_mode,al
		mov	bl,al
		pop	ax
		and	al,80h			;keep high bit
		or	al,bl			;move mode
		push	ax			;save

activate_handle_0x:
		mov	init_thai_flag,NORMAL_VIDEO	;clear flag
		cmp	activate_flag,ON	;Change handle request ?
		jne	activate_handle_1	;no

		pop	ax			;get CRT mode
		push	ax
		and	al,7fh			;cut high bit
		cmp	al,select_mode		;mode is correct ?
		jne	activate_handle_1	;no
		mov	init_thai_flag,THAI_VIDEO;set flag
		jmp	activate_handle_2

activate_handle_1:
		;
		;	Automatic set handle 0
		;
		cmp	video_handle,HANDLE_1
		jbe	activate_handle_4a

		;
		;	Check graphic handle
		;	Retain in same handle if mode set is the same
		;
		cmp	video_handle,HANDLE_3
		jbe	activate_handle_1x
		pop	ax			;get CRT mode
		push	ax
		and	al,7fh			;cut high bit
		cmp	al,select_mode		;mode is same as prevoius ?
		jne	activate_handle_1x	;no
		mov	init_thai_flag,THAI_VIDEO;set flag
		jmp	activate_handle_2

activate_handle_1x:
		mov	select_handle,HANDLE_0
		mov	si,offset vcb0
		mov	select_vcb,si
		mov	al,[si].vcb_ecrt_mode
		mov	select_mode,al
		mov	ax,[si].vcb_mode_option
		mov	select_option,ax

activate_handle_2:
		;
		;	Save current VCB
		;
		cmp	install_ok_flag,TRUE
		mov	install_ok_flag,TRUE
		jne	activate_handle_3

		mov	ax,select_option
		test	al,UNSAVE_VCB
		jnz	activate_handle_3

		;
		;	Save old VCB
		;
		mov	si,offset system_vcb
		mov	di,current_vcb
		mov	cx,VCB_LEN
		rep	movsb

activate_handle_3:
		;
		;	Load selected VCB
		;
		mov	si,select_vcb
		mov	di,offset system_vcb
		mov	cx,VCB_LEN
		rep	movsb

activate_handle_4:
		;
		;	Set handle
		;
		mov	al,select_handle
		mov	video_handle,al
		mov	al,select_mode
		mov	ecrt_mode,al
		mov	ax,select_vcb
		mov	current_vcb,ax
		mov	ax,select_option
		mov	mode_option,ax

activate_handle_4a:
		;
		;	Set video vector
		;
		xor	bh,bh
		mov	bl,video_handle
		shl	bx,1
		mov	bx,video_table[bx]
		mov	[video_vector],bx

		mov	[video_vector_ext],offset extended_vector_rf
		cmp	video_handle,HANDLE_1	;is it refresh mode ?
		jbe	activate_handle_4b
		mov	[video_vector_ext],offset extended_vector

activate_handle_4b:
		;
		;	Select video font
		;
		mov	dh,font_mode
		call	select_font

		;
		;	Select video parms
		;
		mov	dh,video_mode
		call	select_video_parms

		;
		;	Cut UNSAVE VCB bit
		;
		and	mode_option,NOT UNSAVE_VCB

		cmp	video_handle,HANDLE_1	;is it refresh mode ?
		jbe	activate_handle_5

		;
		;	Make mask byte for non-refresh mode
		;
		mov	al,0			;disable position adjust
		mov	mask_spe_byte,al
		mov	mask_atb_byte,al
		mov	mask_dbc_byte,al

		mov	al,0			;disable sec. position adjust
		call	control_sec_pos_adj	;but still allow A0 expand

		mov	bl,0			;Mask special char
		mov	dh,0			;Set check blank mode
		mov	dl,0			;Set check blank count
		call	control_pos_adj_parm	;Set to printer
		jmp	activate_handle_6

activate_handle_5:
		;
		;	Setup control constant of refresh mode
		;
		mov	video_lock,UNLOCK_MODE

		mov	al,video_handle		;Handle 0 or 1
		mov	cl,4			;make shift count
		mul	cl
		mov	cl,al

		mov	al,MASK_SPE		;set mask value
		shl	al,cl
		mov	mask_spe_byte,al
		mov	al,MASK_ATB		;set mask value
		shl	al,cl
		mov	mask_atb_byte,al
		mov	al,MASK_DBC		;set mask value
		shl	al,cl
		mov	mask_dbc_byte,al

		mov	al,video_mode		;Thai or english
		mov	init_thai_flag,al

		mov	al,1			;enable position adjust
		call	control_pos_adj		;allow A0 expand mode

		cmp	vdo_prt_sync,ON		;Must sync with printer ?
		jne	activate_handle_6	;no

		mov	al,1			;enable sec_pos_adj of prt
		call	control_sec_pos_adj	;enable check blank & char

		mov	bl,mask_spe		;Mask special char
		mov	dh,check_blank		;Set check blank mode
		mov	dl,chk_blk_cnt		;Set check blank count
		call	control_pos_adj_parm	;Set to printer

activate_handle_6:
		call	compute_status_addr
		mov	activate_flag,OFF	;clear status
		mov	debug_mode,NO_DEBUG_SCREEN
		mov	al,select_mode		;mode is correct ?
		mov	ecrt_mode,al

;		cmp	enable_use_bw,ON
;		jne	activate_handle_7
;		or	mode_option_1,EMU_COLOR_PAL

activate_handle_7:
		xor	bx,bx
		mov	bl,select_handle	;not change crt_mode if it
		cmp	bl,HANDLE_1		;is in handle 0 or 1
		jbe	activate_handle_x

		;
		;	Check for convert CRT mode
		;
		mov	bl,handle_map_table[bx]
		cmp	bl,-1			;not change mode
		je	activate_handle_x

		pop	ax
		pop	bp
		pop	ds
		and	al,80h			;keep high bit
		or	al,bl			;move mode
		ret

activate_handle_x:
		pop	ax
		pop	bp
		pop	ds
		ret

activate_handle	endp


subttl		load_font25
page
;============================================================================
;
;	Load Font 25
;
;	Down load external to system font25 buffer
;	( for EGA, MACA or VGA only, not TGA or TGA PLUS)
;	On entey  :-
;		DS:SI = pointer to download font table
;			structure of download font table is
;			offset 	size	item
;			0000   	DWORD	Font 25 pointer
;			0004   	WORD	Font 25 count
;			0006   	DWORD	Extend font 25 pointer
;			000A   	WORD	Extend font 25 count
;
;============================================================================
load_font25	proc	near
		push	ds
		push	es

		test	cs:video_description_byte1,SUPPORT_DL_FONT
		jnz	load_font25_ok
		jmp	load_font25_x

load_font25_ok:
		cld
		les	bx,dword ptr ds:[si]	;font pointer
		mov	cx,word  ptr ds:[si+4]	;font count
		jcxz	load_font25_2

		push	ds
		push	si

		mov	ax,es
		mov	ds,ax
		mov	si,bx

		mov	ax,SEG font25_thai_buf1
		mov	es,ax
		mov	bx,0

load_font25_1:	;
		;	Load font 1
		;
		mov	di,offset font25_thai_buf1
		add	di,bx
		call	move_font

		;
		;	Load font 2
		;
		mov	di,offset font25_thai_buf2
		add	di,bx
		call	move_font

		add	bx,FONT_SIZE
		loop	load_font25_1

		pop	si
		pop	ds

load_font25_2:	;
		;	Load extend font
		;
		les	bx,dword ptr ds:[si+6]
		mov	cx,word  ptr ds:[si+10]
		jcxz	load_font25_x

		mov	ax,es
		mov	ds,ax
		mov	si,bx

		mov	ax,SEG font25_thai_buf1
		mov	es,ax

load_font25_3:
		lodsb				;select font byte
		mov	di,offset font25_thai_buf2
		cmp	al,2
		je	load_font25_4
		mov	di,offset font25_thai_buf1

load_font25_4:
		lodsb				;select ascii byte
		xor	ah,ah
		shl	ax,1
		shl	ax,1
		add	di,ax
		call	move_font
		loop	load_font25_3

load_font25_x:
		pop	es
		pop	ds
		ret

move_font	proc	near
		push	cx
		mov	cx,FONT_SIZE
		rep	movsb
		pop	cx
		ret
move_font	endp

load_font25	endp


subttl		load_font8
page
;============================================================================
;
;	Load Font 8
;
;	Down load external to system font 8 buffer
;	On entey  :-
;		DS:SI = pointer to download font table
;
;============================================================================
load_font8	proc	near

		push	ds
		push	es

		test	cs:video_description_byte1,SUPPORT_DL_FONT
		jnz	load_font8_ok
		jmp	load_font8_x

load_font8_ok:
		xor	ah,ah
		mov	al,byte ptr ds:[si]		;font hight
		mov	bh,al
		mov	cx,word ptr ds:[si+5]		;font count
		mul	cx				;make size move
		mov	cx,ax
		lds	si,dword ptr ds:[si+1]		;font pointer


		cmp	bh,14				;font hight
		jne	load_font8_1

		mov	ax,SEG font8x14_thai
		mov	es,ax
		mov	di,offset font8x14_thai
		cld
		rep	movsb
		jmp	load_font8_x

load_font8_1:
		mov	ax,SEG font8x16_thai
		mov	es,ax
		mov	di,offset font8x16_thai
		cld
		rep	movsb

load_font8_x:
		pop	es
		pop	ds
		ret

load_font8	endp


subttl		control_pos_adj_parm
page
;============================================================================
;
;	Set position adjustment parameter to printer
;	input
;
;		BL = special char check mask byte
;		DL = check blank count
;		DH = check blank status
;
;============================================================================
control_pos_adj_parm	proc	near
		push	ds
		push	es
		push	si
		push	di
		push	cx

		mov	cx,cs
		mov	ds,cx
		assume	ds:code

		mov	si,offset pcb_tbl
		mov	cx,6			;3 pcb table + 3 dpcb table

control_pos_adj_parm_1:
		les	di,dword ptr [si]
		mov	es:[di].p_mask_spc_tbl,bl
		mov	es:[di].p_chk_blk_cnt,dl
		mov	es:[di].p_check_blank,dh
		add	si,4			;skip next dword far pointer
		loop	control_pos_adj_parm_1

		pop	cx
		pop	di
		pop	si
		pop	es
		pop	ds
		ret

control_pos_adj_parm	endp


subttl		control_pos_adj
page
;============================================================================
;
;	Read and Set printer position adjustment status
;	Input  : AL = set value
;
;	Output : AL = read value
;
;============================================================================
control_pos_adj	proc	near
		push	ds
		push	es
		push	si
		push	di
		push	cx

		mov	cx,cs
		mov	ds,cx
		assume	ds:code

		mov	si,offset pcb_tbl
		les	di,dword ptr [si]
		mov	ah,es:[di].p_pos_adj	;keep pos_adj of first pcb

		mov	cx,6			;3 pcb table + 3 dpcb table

control_pos_adj_1:
		les	di,dword ptr [si]
		mov	es:[di].p_pos_adj,al
		add	si,4			;skip next dword far pointer
		loop	control_pos_adj_1

		mov	al,ah			;Return read value
		pop	cx
		pop	di
		pop	si
		pop	es
		pop	ds
		ret

control_pos_adj	endp


subttl		control_sec_pos_adj
page
;============================================================================
;
;	Read and Set printer second position adjustment status
;	Input  : AL = set value
;
;	Output : AL = read value
;
;============================================================================
control_sec_pos_adj	proc	near
		push	ds
		push	es
		push	si
		push	di
		push	cx

		mov	cx,cs
		mov	ds,cx
		assume	ds:code

		mov	si,offset pcb_tbl
		les	di,dword ptr [si]
		mov	ah,es:[di].p_sec_pos_adj;keep sec_pos_adj of first pcb

		mov	cx,6			;3 pcb table + 3 dpcb table

control_sec_pos_adj_1:
		les	di,dword ptr [si]
		mov	es:[di].p_sec_pos_adj,al
		add	si,4			;skip next dword far pointer
		loop	control_sec_pos_adj_1

		mov	al,ah			;Return read value
		pop	cx
		pop	di
		pop	si
		pop	es
		pop	ds
		ret

control_sec_pos_adj	endp


subttl		compute_status_addr
page
;============================================================================
;
;	Recalculate the status address of status key of current handle
;
;============================================================================
compute_status_addr	proc	near

		push	ds
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		mov	dx,thai_posn
		call	get_position_offset
		mov	act_thai_posn,di

		mov	dx,numl_posn
		call	get_position_offset
		mov	act_numl_posn,di

		mov	dx,scrl_posn
		call	get_position_offset
		mov	act_scrl_posn,di

		mov	dx,capl_posn
		call	get_position_offset
		mov	act_capl_posn,di

		mov	dx,inst_posn
		call	get_position_offset
		mov	act_inst_posn,di

		mov	dx,time_posn
		call	get_position_offset
		mov	act_time_posn,di


		cmp	cs:monitor_type,MONO_MONITOR
		jne	compute_status_addr_x

		mov	cs:thai_attr,70h	;Reverse

compute_status_addr_x:
		pop	ds
		ret

compute_status_addr	endp

;==============================================================================
;
;	SCROLL SCREEN UP
;
;	This procedure scroll rows of screen up by specific row ,column
;	and fill blank line with given attribute
;
;	input	: (CX) = Upper left
;		: (DX) = Lower right
;		: (BH) = Fill value for blank line
;		: (AL) = # of row to scroll (al = 0 means blank window)
;
;	output	: none
;
;* 28 Aug 1991 correct bug in clear screen for 1-2-3 2.2/Thai bitmap drivers
;* 19 Sep 1991 remove code; not neccessary to used it
;scroll_up	proc	near
;		assume	ds:bios_data
;		cmp	al,0		;blank ?
;		jne	sc_ok
;		cmp	bh,7		;normal attr ?
;		jne	sc_ok
;		cmp	cx,0		;from top ?
;		jne	sc_ok
;		cmp	dx,184fh	;to bottom ?
;		jne	sc_ok
;		cmp	crt_mode,10h	;EGA mode ?
;		je	sc_clear
;		cmp	crt_mode,11h	;MCGA mode ?
;		je	sc_clear
;		cmp	crt_mode,12h	;VGA mode ?
;		jne	sc_ok
;
;sc_clear:	mov	[bp].p_bh,0	;correct attribute
;
;sc_ok:		jmp	video_ret	;go to old interrupt
;scroll_up	endp

code		ends
;
end


page	60,132
TITLE	TSM-I.ASM --- INITIALIZE MODULE OF THAI SYSTEM MANAGER.
;============================================================================
;
;
;	Program : TSM-I.ASM
;	Purpose : This module is the initialize module of TSM.
;
;	Written by	: Chuchart Chaiboonruang
;			: Supoat Satirapiputkun
;
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: Sept 14, 1987
;	Last update	: August 15,1990
;
;
;============================================================================

include	tsm.inc	
ifdef debug
include tsm-i.pub
endif

extrn	disable_adp_check		:BYTE
extrn	Check_TSM2_protection_number	:FAR
extrn	last_code_addr			:BYTE
extrn	temp_stack			:WORD
extrn	check_ret_BX			:WORD
extrn	check_ret_CX			:WORD
extrn	check_ret_DX			:WORD

extrn	combine_t25_tbl_1	:BYTE
extrn	combine_t25_tbl_2	:BYTE

extrn	old_kb_int_vector  	:WORD
extrn	old_kb_io_vector   	:WORD
extrn	old_mux_int_vector 	:WORD
extrn	tsm2_mux_int_vector 	:WORD
extrn	kcb		   	:BYTE
extrn	pcb		   	:BYTE
extrn	dpcb		   	:BYTE
extrn	system_vcb	   	:BYTE
extrn	pcb_tbl		   	:WORD
extrn	auto_load_prt		:BYTE
extrn	prt_cmd_switch		:WORD
extrn	vdo_disable_cursor	:BYTE
extrn	vcb0		   	:WORD
extrn	vcb1		   	:WORD
extrn	vcb2		   	:WORD
extrn	vcb3		   	:WORD
extrn	vcb4		   	:WORD
extrn	vcb5		   	:WORD
extrn	vcb6		   	:WORD
extrn	vcb7		   	:WORD
extrn	vc_1st		   	:WORD
extrn	vc_2nd		   	:WORD
extrn	vc_3rd		   	:WORD
extrn	vc3_seg		   	:WORD
extrn	video_seg	   	:WORD
extrn	font_block		:BYTE
extrn	font_page		:BYTE
extrn	video_type		:BYTE
extrn	video_band		:BYTE
extrn	machine_band		:BYTE
extrn	IBM_model_byte		:BYTE
extrn	monitor_type		:BYTE
extrn	mode8_option		:WORD
extrn	video_description_byte1	:BYTE
extrn	video_description_byte2	:BYTE
extrn	video_description_byte3	:BYTE
extrn	video_enable		:BYTE
extrn	thai_text_crt_mode	:BYTE
extrn	enable_real_cursor	:BYTE
extrn	cursor_dash_set		:WORD
extrn	cursor_block_set	:WORD
extrn	cursor_bias		:WORD
extrn	um_char			:BYTE
extrn	vc3_buffer_seg	   	:WORD

extrn	dds_bios		:NEAR
extrn	dds_abs0		:NEAR
extrn	keyboard_io	   	:NEAR
extrn	keyboard_interrupt 	:NEAR
extrn	hard_copy	   	:NEAR
extrn	int_timer	   	:NEAR
extrn	tsm_entry	   	:NEAR
extrn	tsm2_entry	   	:NEAR
extrn	video_io	   	:NEAR
extrn	init_PCB_adj_modes 	:NEAR
extrn	copy_PCB_para		:NEAR
extrn	set_crt_mode		:NEAR
extrn	deactivate_video   	:NEAR
extrn	load_font25		:NEAR

extrn	save_tbl	    	:BYTE
extrn	save_tbl_end	    	:WORD
extrn	save_crt_mode	    	:BYTE
extrn	save_int05	    	:DWORD
extrn	save_int08	    	:DWORD
extrn	save_int10	    	:DWORD
extrn	save_int1f	    	:DWORD
extrn	save_int43	    	:DWORD
extrn	save_alt_tbl_ptr    	:DWORD
extrn	save_font8x14	    	:DWORD
extrn	save_font8x8	    	:DWORD
extrn	save_font8x8_ext    	:DWORD
extrn	save_font9x14	    	:DWORD
extrn	save_font8x16	    	:DWORD
extrn	save_font9x16	    	:DWORD
extrn	font_load_table	    	:DWORD
extrn	active_font8x14	    	:DWORD
extrn	active_font8x8	    	:DWORD
extrn	active_font8x8_ext  	:DWORD
extrn	active_font9x14	    	:DWORD
extrn	active_font8x16	    	:DWORD
extrn	active_font9x16	    	:DWORD
extrn	active_font25_1	    	:DWORD
extrn	active_font25_2	    	:DWORD
extrn	font25_thai_vga	    	:BYTE
extrn	font25_thai_vga_ext	:BYTE
extrn	total_ext_vga_cnt	:BYTE
extrn	font25_thai_ega	    	:BYTE
extrn	font25_thai_ega_ext	:BYTE
extrn	total_ext_ega_cnt  	:BYTE
extrn	download_font25_table	:BYTE
extrn	download_font8_table	:BYTE
extrn	video_offset_table	:WORD
extrn	active_video_parms_ptr 	:DWORD
extrn	old_cursor_offset	:WORD
extrn	old_cursor_attr		:BYTE
extrn	old_cursor_block	:WORD
extrn	cursor_dash_position	:WORD
extrn	cursor_dash_attr	:BYTE
extrn	cursor_block_attr	:BYTE
extrn	select_cursor_attr	:BYTE
extrn	handle_map_table	:BYTE

extrn	video_parms_vga		:BYTE
extrn	video_parms_ega		:BYTE
extrn	video_parms_mcga 	:BYTE
extrn	video_parms_tga 	:BYTE
extrn	video_parms_tgap 	:BYTE
extrn	video_parms_lcd 	:BYTE
extrn	video_parms_irc 	:BYTE
extrn	video_entry_table_vga	:WORD
extrn	video_entry_table_ega	:WORD
extrn	video_entry_table_mcga	:WORD
extrn	video_entry_table_tga	:WORD
extrn	video_entry_table_tgap	:WORD
extrn	video_entry_table_lcd	:WORD
extrn	video_entry_table_irc	:WORD
extrn	video_entry_table_ptr	:WORD
extrn	video_entry_table	:WORD
extrn	video_entry_len		:WORD

extrn	video_write_table_vga	:WORD
extrn	video_write_table_ega	:WORD
extrn	video_write_table_tga	:WORD
extrn	video_write_table_tgap	:WORD
extrn	video_write_table_irc	:WORD
extrn	video_write_table_ptr	:WORD
extrn	video_write_table	:WORD
extrn	video_write_len		:WORD

public	check_TSM_install
public	check_IBM_machine
public	check_video_type
public	set_video_type
public	deactivate_TSM
public	install_TKB
public	install_TPM
public	install_TVM
public	install_TSM
public	process_set_scb
public	process_set_vcb
public	process_set_kcb
public	process_set_pcb
public	process_set_handle

tmp_seg		segment para public 'code'
tmp_seg		ends

code		segment para public 'code'
		assume	cs:code, ds:code

;==============================================================================
;
;	Set Interrupts Vector :- Hook interrupt to DOS
;	Input : DS:DX	= new interrupt vector
;		AL	= interrupt number
;
;==============================================================================
set_vector_int	proc	near
		push	ax
		mov	ah, SET_VECTOR
		int	DOS
		pop	ax
		ret
set_vector_int	endp

;==============================================================================
;
;	Get Interrupts Vector :- Read interrupt vector from DOS
;	Input  : AL	= interrupt number to get
;	Output : ES:BX	= interrupt vector
;
;==============================================================================
get_vector_int	proc	near
		push	ax
		mov	ah, GET_VECTOR
		int	DOS
		pop	ax
		ret
get_vector_int	endp

;==============================================================================
;
;	Make Video table 1 : for VGA,EGA,TGA or MCGA Compatible 
;	input : DI = CRT1_START
;		AL = font block
;		AH = font page
;
;==============================================================================
make_video_table1	proc	near
		push	ds
		mov	bx,cs
		mov	ds,bx
		assume	ds:code

		;
		;	Init video offset table
		;
		xor	cx,cx
		lea	si,video_offset_table
		
		mov	font_block,al		;Save block size
		mov	font_page,ah		;Save page size
		mov	bl,ROW_SIZE
		mul	bl

		mov	bx,ax
		sub	bx,ROW_SIZE
		mov	cursor_dash_position,bx	;BOTTOM BLOCK
		sub	bx,ROW_SIZE
		mov	old_cursor_block,bx	;MIDDLE BLOCK 2

make_video_table1_1:
		mov	word ptr [si],di
		add	si,2
		add	di,ax
		inc	cl
		cmp	cl,MAX_ROW
		jb	make_video_table1_1

		pop	ds
		ret
make_video_table1	endp

;==============================================================================
;
;	Make Video table 2 : for IBM MCGA 
;	input : DI = CRT1_START
;		AL = font block
;		AH = font page
;
;==============================================================================
make_video_table2	proc	near
		push	ds
		mov	bx,cs
		mov	ds,bx
		assume	ds:code
		;
		;	Init video offset table
		;
		xor	cx,cx
		lea	si,video_offset_table
		mov	di,CRT1_START_MCGA		
		mov	al,FONT_BLOCK_MCGA
		mov	font_block,al		;Save block size
		mov	font_page,ah		;Save page size
		mov	bl,ROW_SIZE
		mul	bl
		
		mov	bx,ax
		sub	bx,ROW_SIZE
		mov	cursor_dash_position,bx	;BOTTOM BLOCK
		sub	bx,ROW_SIZE
		mov	old_cursor_block,bx	;MIDDLE BLOCK 2

make_video_table2_1:
		mov	word ptr [si],di
		cmp	di,CRT1_END_MCGA
		jb	make_video_table2_2
		add	word ptr [si],(CRT2_START_MCGA - CRT1_END_MCGA)

make_video_table2_2:
		add	si,2
		add	di,ax
		inc	cl
		cmp	cl,MAX_ROW
		jb	make_video_table2_1

		pop	ds
		ret
make_video_table2	endp


;==============================================================================
;
;	Scan ROM string :- Find a string on ROM
;	Input : DS:SI	= Pointer to scaned string with string length
;			  at the first byte
;		ES:DI	= Pointer to target string
;		CX      = scan length
;
;	Output: If scaned string found
;		   Carry Flag clear
;		else
;		   Carry Flag set
;
;==============================================================================
scan_rom_string	proc	near

		jcxz	scan_rom_string_err

		cld
		lodsb				;Get string length
		mov	dl,al			;Save for compare count

scan_rom_string_1:
		lodsb				;Get scan character
		mov	ah,al

scan_rom_string_2:
		mov	al,es:[di]		;Get cmd line character
		cmp	al,ah
		je	scan_rom_string_4	;if it's equal then compare
						;next character					
scan_rom_string_3:
		inc	di
		loop	scan_rom_string_2
		jmp	scan_rom_string_err

scan_rom_string_4:				;Compre whole string
		push	si
		push	di
		push	dx
		push	cx
		push	ax

		inc	di
		dec	dl			;check count
		jz	scan_rom_string_6

scan_rom_string_5:
		lodsb
		mov	ah,al
		mov	al,es:[di]		;Get cmd line character
		cmp	al,ah
		jne	scan_rom_string_7	;String is not equal
		inc	di
		dec	dl
		jz	scan_rom_string_6
		loop	scan_rom_string_5
		jmp	scan_rom_string_7	;End of string occured

scan_rom_string_6:
		;
		;	String OK
		;
		pop	dx			;discard old ax
		pop	dx			;discard old cx
		pop	dx			;discard old dx
		pop	dx			;discard old di
		pop	dx			;discard old si
		jmp	scan_rom_string_ok
		
scan_rom_string_7:
		pop	ax
		pop	cx
		pop	dx
		pop	di
		pop	si
		jmp	scan_rom_string_3	

scan_rom_string_err:
		stc
		ret

scan_rom_string_ok:
		clc
		ret

scan_rom_string	endp

;==============================================================================
;
;	Check current machine is IBM or Acer
;	Return AL = machine type
;
;==============================================================================
IBM_signature_1		db	3,'IBM'
IBM_signature_2		db	6,'IIBBMM'
Acer_signature_1	db	4,'Acer'

check_IBM_machine	proc	near
		push	ds
		push	es
		push	ax
		push	bx
		push	cx
		push	dx
		push	si
		push	di

		mov	ax,cs
		mov	ds,ax
		assume	ds:code
		;
		;	Read IBM model byte
		;
		mov	ax,0f000h
		mov	es,ax
		mov	bx,0fffeh		;model byte
		mov	al,es:[bx]
		mov	IBM_model_byte,al

check_IBM_machine_1:
		;
		;	Search for 'Acer' signature at 0F000h
		;
		mov	ax,0F000h
		mov	es,ax
		xor	di,di
		mov	cx,0ffffh
		mov	si,offset Acer_signature_1
		call	scan_rom_string
		jc	check_IBM_machine_1a
		jmp	check_IBM_machine_is_Acer
		
check_IBM_machine_1a:
		;
		;	Search for 'Acer' signature at 0E000h
		;
		mov	ax,0E000h
		mov	es,ax
		xor	di,di
		mov	cx,0ffffh
		mov	si,offset Acer_signature_1
		call	scan_rom_string
		jc	check_IBM_machine_2
		jmp	check_IBM_machine_is_Acer

check_IBM_machine_2:
		;
		;	Search for 'IBM' signature at 0F000h
		;
		mov	ax,0F000h
		mov	es,ax
		xor	di,di
		mov	cx,100h
		mov	si,offset IBM_signature_1
		call	scan_rom_string
		jc	check_IBM_machine_2a
		jmp	check_IBM_machine_is_IBM
		
check_IBM_machine_2a:
		xor	di,di
		mov	cx,100h
		mov	si,offset IBM_signature_2
		call	scan_rom_string
		jc	check_IBM_machine_2b
		jmp	check_IBM_machine_is_IBM
		
check_IBM_machine_2b:
		;
		;	Search for 'IBM' signature at 0E000h
		;
		mov	ax,0E000h
		mov	es,ax
		xor	di,di
		mov	cx,100h
		mov	si,offset IBM_signature_1
		call	scan_rom_string
		jc	check_IBM_machine_2c
		jmp	check_IBM_machine_is_IBM
		
check_IBM_machine_2c:
		xor	di,di
		mov	cx,100h
		mov	si,offset IBM_signature_2
		call	scan_rom_string
		jc	check_IBM_machine_2d
		jmp	check_IBM_machine_is_IBM
		
check_IBM_machine_2d:
		;
		;	Search for 'IBM' signature at 0C000h
		;
		mov	ax,0C000h
		mov	es,ax
		xor	di,di
		mov	cx,100h
		mov	si,offset IBM_signature_1
		call	scan_rom_string
		jc	check_IBM_machine_2e
		jmp	check_IBM_machine_is_IBM
		
check_IBM_machine_2e:
		xor	di,di
		mov	cx,100h
		mov	si,offset IBM_signature_2
		call	scan_rom_string
		jc	check_IBM_machine_3
		jmp	check_IBM_machine_is_IBM
		
check_IBM_machine_3:
check_IBM_machine_err:
		mov	al,UNKNOWN_BAND			;unknown
		jmp	check_IBM_machine_x

check_IBM_machine_is_IBM:
		mov	al,IBM_BAND			;True IBM
		jmp	check_IBM_machine_x

check_IBM_machine_is_Acer:
		mov	al,ACER_BAND			;Acer
;		jmp	check_IBM_machine_x
		
check_IBM_machine_x:
		mov	machine_band,al
		pop	di
		pop	si
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		pop	es
		pop	ds
		ret

check_IBM_machine	endp


;==============================================================================
;
;	Check real cursor
;
;==============================================================================
check_real_cursor	proc	near
		assume	ds:code
		cmp	[vdo_disable_cursor],ON
		jne	chrc_x
		mov	[enable_real_cursor],OFF

chrc_x:		ret
check_real_cursor	endp


;==============================================================================
;
;	Set Up VGA
;
;==============================================================================
setup_vga	proc	near
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		mov	di,CRT1_START_VGA		
		mov	al,FONT_BLOCK_VGA
		mov	ah,FONT_PAGE_VGA
		call	make_video_table1

		lea	si,[active_video_parms_ptr]
		mov	word ptr [si],offset video_parms_vga
		mov	word ptr [si]+2,cs

		or	video_description_byte1,SUPPORT_DL_FONT
		mov	video_entry_table_ptr,offset video_entry_table_vga
		mov	video_write_table_ptr,offset video_write_table_vga
		mov	thai_text_crt_mode,COLOR_MODE_3
		
		mov	enable_real_cursor,ON
		mov	cursor_dash_set,0203h
		mov	cursor_block_set,0003h
		mov	cursor_bias,0000h
		mov	um_char,0d2h
		mov	vc3_seg,CGA_SEG
		mov	video_seg,CGA_SEG
		mov	old_cursor_offset,CRT1_START_VGA
		mov	old_cursor_attr,07h
		mov	cursor_dash_attr,CURSOR_DASH_COLOR
		mov	cursor_block_attr,CURSOR_BLOCK_COLOR
		mov	select_cursor_attr,CURSOR_BLOCK_COLOR
		mov	mode8_option,0810h
		cmp	monitor_type,MONO_MONITOR
		jne	setup_vga_x

		mov	al,CURSOR_MONO		;Reserse
		mov	cursor_dash_attr,al
		mov	cursor_block_attr,al
		mov	select_cursor_attr,al
setup_vga_x:
		call	check_real_cursor
		ret

setup_vga	endp


;==============================================================================
;
;	Set Up MCGA
;
;==============================================================================
setup_mcga	proc	near
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		mov	di,CRT1_START_MCGA		
		mov	al,FONT_BLOCK_MCGA
		mov	ah,FONT_PAGE_MCGA
		cmp	machine_band,IBM_BAND
		jnz	setup_mcga_1
		call	make_video_table2	;for IBM MCGA
		jmp	setup_mcga_2

setup_mcga_1:
		call	make_video_table1	;for MCGA compatible
		mov	cs:video_band,ACER_ADAPTER
setup_mcga_2:
		lea	si,[active_video_parms_ptr]
		mov	word ptr [si],offset video_parms_mcga
		mov	word ptr [si]+2,cs

		or	video_description_byte1,SUPPORT_DL_FONT
		mov	video_entry_table_ptr,offset video_entry_table_mcga
		mov	video_write_table_ptr,offset video_write_table_vga
		mov	thai_text_crt_mode,COLOR_MODE_3
		mov	enable_real_cursor,OFF
		mov	cursor_dash_set,2000h
		mov	cursor_block_set,2000h
		mov	cursor_bias,0000h
		mov	um_char,0d2h
		mov	vc3_seg,CGA_SEG
		mov	video_seg,CGA_SEG
		mov	old_cursor_offset,CRT1_START_MCGA
		mov	old_cursor_attr,07h
		mov	cursor_dash_attr,CURSOR_DASH_COLOR
		mov	cursor_block_attr,CURSOR_BLOCK_COLOR
		mov	select_cursor_attr,CURSOR_BLOCK_COLOR
		mov	mode8_option,0810h
		cmp	monitor_type,MONO_MONITOR
		jne	setup_mcga_x

		mov	al,CURSOR_MONO		;Reserse
		mov	cursor_dash_attr,al
		mov	cursor_block_attr,al
		mov	select_cursor_attr,al
setup_mcga_x:
; * mcga always use emulate cursor
;		call	check_real_cursor
;
		ret

setup_mcga	endp

;==============================================================================
;
;	Set Up TGA
;
;==============================================================================
setup_tga	proc	near
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		mov	di,CRT1_START_TGA		
		mov	al,FONT_BLOCK_TGA
		mov	ah,FONT_PAGE_TGA
		call	make_video_table1

		lea	si,[active_video_parms_ptr]
		mov	word ptr [si],offset video_parms_tga
		mov	word ptr [si]+2,cs

		mov	video_entry_table_ptr,offset video_entry_table_tga
		mov	video_write_table_ptr,offset video_write_table_tga
		mov	thai_text_crt_mode,MONOCHROME
		mov	enable_real_cursor,ON
		mov	cursor_dash_set,0305h
		mov	cursor_block_set,0005h
		mov	cursor_bias,03fffh
		mov	um_char,0d3h
		mov	vc3_seg,MDA_SEG
		mov	video_seg,CGA_SEG
		mov	old_cursor_offset,CRT1_START_TGA
		mov	old_cursor_attr,07h
		mov	cursor_dash_attr,CURSOR_DASH_COLOR
		mov	cursor_block_attr,CURSOR_BLOCK_COLOR
		mov	select_cursor_attr,CURSOR_BLOCK_COLOR
		mov	mode8_option,0818h
		cmp	monitor_type,MONO_MONITOR
		jne	setup_tga_x

		mov	al,CURSOR_MONO		;Reserse
		mov	cursor_dash_attr,al
		mov	cursor_block_attr,al
		mov	select_cursor_attr,al

setup_tga_x:
; * tga always use real cursor		
;		call	check_real_cursor
;
		ret

setup_tga	endp


;==============================================================================
;
;	Set Up EGA
;
;==============================================================================
setup_ega	proc	near
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		mov	di,CRT1_START_EGA		
		mov	al,FONT_BLOCK_EGA
		mov	ah,FONT_PAGE_EGA
		call	make_video_table1

		lea	si,[active_video_parms_ptr]
		mov	word ptr [si],offset video_parms_ega
		mov	word ptr [si]+2,cs

		or	video_description_byte1,SUPPORT_DL_FONT
		mov	video_entry_table_ptr,offset video_entry_table_ega
		mov	video_write_table_ptr,offset video_write_table_ega
		mov	thai_text_crt_mode,COLOR_MODE_3
		mov	enable_real_cursor,ON
		mov	cursor_dash_set,0203h
		mov	cursor_block_set,0003h
		mov	cursor_bias,0000h
		mov	um_char,0d3h
		mov	vc3_seg,CGA_SEG
		mov	video_seg,CGA_SEG
		mov	old_cursor_offset,CRT1_START_EGA
		mov	old_cursor_attr,07h
		mov	cursor_dash_attr,CURSOR_DASH_COLOR
		mov	cursor_block_attr,CURSOR_BLOCK_COLOR
		mov	select_cursor_attr,CURSOR_BLOCK_COLOR
		mov	mode8_option,0810h
		cmp	monitor_type,MONO_MONITOR
		jne	setup_ega_x

		mov	al,CURSOR_MONO	;Reserse
		mov	cursor_dash_attr,al
		mov	cursor_block_attr,al
		mov	select_cursor_attr,al
setup_ega_x:
		call	check_real_cursor
		ret

setup_ega	endp


;==============================================================================
;
;	Set Up TGA PLUS
;
;==============================================================================
setup_tgap	proc	near
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		;
		;	Make base of um char
		;
		mov	byte ptr cs:combine_t25_tbl_1[2],0edh
		mov	byte ptr cs:combine_t25_tbl_2[2],095h

		mov	di,CRT1_START_TGAP
		mov	al,FONT_BLOCK_TGAP
		mov	ah,FONT_PAGE_TGAP
		call	make_video_table1

		lea	si,[active_video_parms_ptr]
		mov	word ptr [si],offset video_parms_tgap
		mov	word ptr [si]+2,cs

		mov	video_entry_table_ptr,offset video_entry_table_tgap
		mov	video_write_table_ptr,offset video_write_table_tgap
		mov	thai_text_crt_mode,MONOCHROME
		mov	enable_real_cursor,ON
		mov	cursor_dash_set,1617h
		mov	cursor_block_set,0817h
		mov	cursor_bias,03fffh
		mov	um_char,0d2h
		mov	vc3_seg,MDA_SEG
		mov	video_seg,MDA_SEG
		mov	old_cursor_offset,CRT1_START_TGAP
		mov	old_cursor_attr,07h
		mov	cursor_dash_attr,CURSOR_DASH_COLOR
		mov	cursor_block_attr,CURSOR_BLOCK_COLOR
		mov	select_cursor_attr,CURSOR_BLOCK_COLOR
		mov	mode8_option,0818h
		cmp	monitor_type,MONO_MONITOR
		jne	setup_tgap_x

		mov	al,CURSOR_MONO	;Reserse
		mov	cursor_dash_attr,al
		mov	cursor_block_attr,al
		mov	select_cursor_attr,al

setup_tgap_x:
; * tga plus always use real cursor		
;		call	check_real_cursor
;
		ret

setup_tgap	endp


;==============================================================================
;
;	Set Up LCD (VGA)
;
;==============================================================================
setup_lcd	proc	near
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		mov	di,CRT1_START_LCD		
		mov	al,FONT_BLOCK_LCD
		mov	ah,FONT_PAGE_LCD
		call	make_video_table1

		lea	si,[active_video_parms_ptr]
		mov	word ptr [si],offset video_parms_lcd
		mov	word ptr [si]+2,cs

		or	video_description_byte1,SUPPORT_DL_FONT
		mov	video_entry_table_ptr,offset video_entry_table_lcd
		mov	video_write_table_ptr,offset video_write_table_ega
		mov	thai_text_crt_mode,COLOR_MODE_3
		
		mov	enable_real_cursor,ON
		mov	cursor_dash_set,0203h
		mov	cursor_block_set,0003h
		mov	cursor_bias,0000h
		mov	um_char,0d3h
		mov	vc3_seg,CGA_SEG
		mov	video_seg,CGA_SEG
		mov	old_cursor_offset,CRT1_START_LCD
		mov	old_cursor_attr,07h
		mov	cursor_dash_attr,CURSOR_DASH_COLOR
		mov	cursor_block_attr,CURSOR_BLOCK_COLOR
		mov	select_cursor_attr,CURSOR_BLOCK_COLOR
		mov	mode8_option,0810h
		cmp	monitor_type,MONO_MONITOR
		jne	setup_lcd_x

		mov	al,CURSOR_MONO		;Reserse
		mov	cursor_dash_attr,al
		mov	cursor_block_attr,al
		mov	select_cursor_attr,al
setup_lcd_x:
		call	check_real_cursor
		ret

setup_lcd	endp


;==============================================================================
;
;	Set Up IRC
;
;==============================================================================
setup_irc	proc	near
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		mov	di,CRT1_START_IRC		
		mov	al,FONT_BLOCK_IRC
		mov	ah,FONT_PAGE_IRC
		call	make_video_table1

		lea	si,[active_video_parms_ptr]
		mov	word ptr [si],offset video_parms_irc
		mov	word ptr [si]+2,cs

		mov	video_entry_table_ptr,offset video_entry_table_irc
		mov	video_write_table_ptr,offset video_write_table_irc
		mov	thai_text_crt_mode,MONOCHROME
		mov	enable_real_cursor,ON
		mov	cursor_dash_set,181Ah
		mov	cursor_block_set,001Ah
		mov	cursor_bias,03fffh
		mov	um_char,0d2h
		mov	vc3_seg,MDA_SEG
		mov	video_seg,MDA_SEG
		mov	old_cursor_offset,CRT1_START_IRC
		mov	old_cursor_attr,07h
		mov	cursor_dash_attr,CURSOR_DASH_COLOR
		mov	cursor_block_attr,CURSOR_BLOCK_COLOR
		mov	select_cursor_attr,CURSOR_BLOCK_COLOR
		mov	mode8_option,0818h
		cmp	monitor_type,MONO_MONITOR
		jne	setup_irc_x

		mov	al,CURSOR_MONO		;Reserse
		mov	cursor_dash_attr,al
		mov	cursor_block_attr,al
		mov	select_cursor_attr,al

setup_irc_x:
; * irc always use real cursor		
;		call	check_real_cursor
;
		ret

setup_irc	endp


;==============================================================================
;
;	Find Video Type :- Check Video Adapter in system
;	Input : AH = display code
;
;==============================================================================
find_video_type	proc	near
		cmp	ah,7		;VGA + MONOCHROME
		jne	find_video_type_1
		mov	ch,VGA_DEVICE
		mov	cl,MONO_MONITOR
		jmp	find_video_type_ok
				
find_video_type_1:
		cmp	ah,8		;VGA + COLOR
		jne	find_video_type_2
		mov	ch,VGA_DEVICE
		mov	cl,COLOR_MONITOR
		jmp	find_video_type_ok

find_video_type_2:
		cmp	ah,0bh		;MCGA + MONOCHROME
		jne	find_video_type_3
		mov	ch,MCGA_DEVICE
		mov	cl,MONO_MONITOR
		jmp	find_video_type_ok
				
find_video_type_3:
		cmp	ah,0ch		;MCGA + COLOR
		jne	find_video_type_4
		mov	ch,MCGA_DEVICE
		mov	cl,COLOR_MONITOR
		jmp	find_video_type_ok

find_video_type_4:
		cmp	ah,05h		;EGA + MONOCHROME
		jne	find_video_type_5
		mov	ch,EGA_DEVICE
		mov	cl,MONO_MONITOR
		jmp	find_video_type_err
				
find_video_type_5:
		cmp	ah,04h		;EGA + COLOR
		jne	find_video_type_6
		mov	ch,EGA_DEVICE
		mov	cl,COLOR_MONITOR
		jmp	find_video_type_ok

find_video_type_6:
find_video_type_err:
		mov	al,VIDEO_NOT_SUPPORT
		ret

find_video_type_ok:
		mov	al,VIDEO_SUPPORT
		ret

find_video_type	endp


;==============================================================================
;
;	Set Video Type :- 
;	Input : CH = video display code
;		CL = monitor code
;
;==============================================================================
set_video_type	proc	near
		push	ax
		push	ds
		mov	ax,cs
		mov	ds,ax
		assume	ds:code
		
		mov	video_type,ch
		mov	monitor_type,cl
		mov	al,video_enable

		cmp	ch,VGA_DEVICE
		jne	set_video_type_1

		test	al,VGA_ENABLE
		jz	set_video_type_err
		call	setup_vga	
		jmp	set_video_type_x

set_video_type_1:
		cmp	ch,MCGA_DEVICE
		jne	set_video_type_2

		test	al,MCGA_ENABLE
		jz	set_video_type_err
		call	setup_mcga	
		jmp	set_video_type_x

set_video_type_2:
		cmp	ch,TGA_DEVICE
		jne	set_video_type_3

		test	al,TGA_ENABLE
		jz	set_video_type_err
		call	setup_tga	
		jmp	set_video_type_x

set_video_type_3:
		cmp	ch,EGA_DEVICE
		jne	set_video_type_4

		test	al,EGA_ENABLE
		jz	set_video_type_err
		call	setup_ega
		jmp	set_video_type_x

set_video_type_4:
		cmp	ch,TGAP_DEVICE
		jne	set_video_type_5

		test	al,TGAP_ENABLE
		jz	set_video_type_err
		call	setup_tgap
		jmp	set_video_type_x

set_video_type_5:
		cmp	ch,LCD_DEVICE
		jne	set_video_type_6

		test	al,LCD_ENABLE
		jz	set_video_type_err
		call	setup_lcd
		jmp	set_video_type_x
set_video_type_6:
		cmp	ch,IRC_DEVICE
		jne	set_video_type_6

		test	al,IRC_ENABLE
		jz	set_video_type_err
		call	setup_irc
		jmp	set_video_type_x
set_video_type_err:
		stc			;error
		pop	ds
		pop	ax
		ret

set_video_type_x:
		clc			;no error
		pop	ds
		pop	ax
		ret

set_video_type	endp


;==============================================================================
;
;	Check TGA PLUS :- Check TGA PLUS adapter in system
;	return zero flag if TGA PLUS presents
;
;==============================================================================
ID_MASK		=	30h
ID_CODE		=	10h
P3F_PORT	=	3fh

in_p3f		proc	near
		push	dx
		mov	dx,MDA_INDEX
		mov	al,P3F_PORT
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		in	al,dx
		pop	dx
		ret
in_p3f		endp

out_p3f		proc	near
		push	dx
		push	ax
		mov	dx,MDA_INDEX
		mov	al,P3F_PORT
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		pop	ax
		out	dx,al
		pop	dx
		ret
out_p3f		endp

; return carry flag clear if TGA PLUS CARD
check_p3f	proc	near
		call	in_p3f
		push	ax			;Save current port value

		mov	ah,al
		and	ax,7f7fh		;clear protect page bit
		and	ax,9f9fh		;cut reserved bit
		cli
		call	out_p3f
		call	in_p3f
		sti
		and	ax,9f9fh		;cut reserved bit
		cmp	ah,al
		jne	check_p3f_err

		push	es
		mov	di,MDA_SEG
		mov	es,di
		mov	di,(80*25*2 + 1)	;not visible area
		and	al,7fh			;clear protect bit

		cli
		call	out_p3f
		xchg	al,es:[di]		;Test Write
		xchg	al,es:[di]		;And recall value
		call	in_p3f
		sti

		pop	es
		test	al,80h			;Is protect bit set?		
		jz	check_p3f_err
		
		pop	ax
		call	out_p3f
		clc
		ret
check_p3f_err:
		pop	ax
		call	out_p3f
		stc
		ret

check_p3f	endp

check_tgap	proc	near
		push	dx
		push	ax

		mov	dx,MDA_STATUS
		in	al,dx
		and	al,80h			;Save bit 7 for next test
		mov	ah,al

		mov	cx,8000h		;set counter
check_tgap_1:
		in	al,dx			;take another reading		
		and	al,80h			;again save bit 7
		cmp	al,ah
		jne	check_tgap_2
		loop	check_tgap_1
		jmp	check_tgap_3		;Not TGA PLUS

check_tgap_2:	;
		;	If bit 7 changes,then 
		;	It must be Normal Hercules Card
		;
		in	al,dx			;test for GB112
		and	al,ID_MASK		;clear all but bit 4 and 5

		cmp	al,ID_CODE		;test ID bit
		jne	check_tgap_3		;Not TGA PLUS
		
		;
		;	If found Hercules Plus, continue chekc for TGA PLUS
		;	Set zero flag if TGA PLUS
		;
		call	check_p3f		;check THAI Port
		jc	check_tgap_3
		xor	ax,ax
		jmp	check_tgap_x
		
check_tgap_3:	;
		;	Clear zero flag if not TGA PLUS
		or	ax,-1
check_tgap_x:	;
		pop	ax
		pop	dx
		ret
check_tgap	endp

check_hgc_type	proc	near
		push	bx
		push	cx
		push	dx

		mov	dx,MDA_STATUS
		in	al,dx
		and	al,80h			;Save bit 7 for next test
		mov	ah,al

		mov	cx,8000h		;set counter
check_hgc_1:
		in	al,dx			;take another reading
		and	al,80h			;again save bit 7
		cmp	al,ah
		jne	check_hgc_2
		loop	check_hgc_1
		mov	al,0		;not found
		jmp	check_hgc_x

check_hgc_2:	;
		;	If bit 7 changes,then 
		;	It must be Normal Hercules Card
		;
		in	al,dx			;test for GB112
		and	al,ID_MASK		;clear all but bit 4 and 5

		cmp	al,ID_CODE		;test ID bit
		je	check_hgc_3		;must be HGC PLUS
		
		mov	al,1			;HGC normal
		jmp	check_hgc_x

check_hgc_3:
		mov	al,2			;HGC plus
		jmp	check_hgc_x

check_hgc_x:
		pop	dx
		pop	cx
		pop	bx
		ret
check_hgc_type	endp


;==============================================================================
;
;	Check VGA LCD :- Check Circlus Logic VGA LCD adapter in system
;	return zero flag if LCD presents
;
;==============================================================================
check_lcd	proc	near
		push	ax
		push	bx
		push	cx
		push	dx

		;
		;	If current adapter is VGA, continue check for
		;	Eagle VGA 610/620 ship by condition
		;	(index port 0Ch) xor (index port 1Fh) == 0ECh
		;
		mov	dx,VGA_CRT_CO_INDEX	;index port 03D4
		mov	al,01Fh			;Eagle VGA Identification reg
		out	dx,al
		jmp	short $+2		;DELAY
		
		inc	dx			;data port
		in	al,dx			;read port
		mov	cl,al			;save

		dec	dx			;back to index port
		mov	al,0Ch			;Screen start high byte
		out	dx,al
		jmp	short $+2		;DELAY
		
		inc	dx			;data port
		in	al,dx			;read port
		xor	al,cl
		cmp	al,0ECh			;check signature
		jnz	check_lcd_x		;no exit

		;
		;	Next check LCD display attached
		;	by read (index port 0C2) bit 3-2 == 01
		;
		mov	dx,03C4h		;Eagle Extened port
		mov	al,0C2h			;LCD control register 2
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx			;data port
		in	al,dx			;read port
		and	al,00001100b
		cmp	al,00000100b		;Is LCD ?
		jne	check_lcd_x		;no exit

		;
		;	Because some Acer VGA with Analog monitor
		;	can pass this test and we couldn't get the
		;	actual Acer LX (VGA LCD). so we continue to
		;	check BIOS return value by call INT 10h with
		;	AX = 1200h and BX = 0080h (we have seen from LCD.COM)
		;	and BIOS will AX = 8003h. we hope that we can get 
		;	more technical manuals.
		;
		mov	ax,1200h
		mov	bx,0080h
		int	VIDEO_INT
		cmp	ax,8003h
		je	check_lcd_x
		cmp	ax,9C03h	;for AST Premium Excel 386SX/20 notebook

		;
		;	Return zero flag if found
		;
check_lcd_x:
		pop	dx
		pop	cx
		pop	bx
		pop	ax		
		ret
check_lcd	endp

;==============================================================================
;
;	Check Video Type :- Check Video Adapter in system
;	return ch = video type
;	       cl = monitor type
;
;==============================================================================
check_video_type	proc	near
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		;
		;	CHECK VGA
		;
		mov	ah,1ah		;Read Display Code
		mov	al,00h
		int	VIDEO_INT
		xor	cx,cx
		cmp	al,1ah		
		je	check_video_type_1
		jmp	check_video_type_3

check_video_type_1:
		call	check_lcd
		jz	check_video_type_2a

		cmp	video_enable,LCD_ENABLE
		jnz	check_video_type_1a

		mov	cs:[disable_adp_check],ON
		jmp	check_video_type_2a

check_video_type_1a:
		mov	ah,bl		;Check Active Display code
		call	find_video_type
		cmp	al,VIDEO_SUPPORT
		jne	check_video_type_2
		cmp	bh,0			;any alternate video? 
		jz	check_video_type_x	;no
		jmp	check_video_type_20

check_video_type_2:
		mov	ah,bh		;Check Alternate Display code
		call	find_video_type
		jmp	check_video_type_20

check_video_type_2a:
		;
		;	VGA LCD DEVICE
		;
		mov	ch,LCD_DEVICE
		mov	cl,COLOR_MONITOR
		mov	al,VIDEO_SUPPORT
		jmp	check_video_type_20

check_video_type_3:
		;
		;	CHECK EGA
		;
		mov	ah,12h			;Get EGA info.
		mov	bl,10h
		int	VIDEO_INT
		cmp	bl,10h
		jne	check_video_type_4
		jmp	check_video_type_6

check_video_type_4:
		cmp	bh,00h
		jne	check_video_type_5
		mov	ch,EGA_DEVICE
		mov	cl,COLOR_MONITOR
		mov	al,VIDEO_SUPPORT
		jmp	check_video_type_20
				
check_video_type_5:
		mov	ch,EGA_DEVICE
		mov	cl,MONO_MONITOR
		mov	al,VIDEO_NOT_SUPPORT
		jmp	check_video_type_20
		
check_video_type_6:
		;
		;	Check TGA PLUS
		;
		call	check_tgap
		jnz	check_video_type_7
		mov	ch,TGAP_DEVICE
		mov	cl,MONO_MONITOR
		mov	al,VIDEO_SUPPORT
		jmp	check_video_type_20
		
check_video_type_7:
		cmp	video_enable,IRC_ENABLE
		je	check_video_type_8
		;
		;	ASSUME TGA DEVICE
		;
		;	TGA CARD
		;
		mov	ch,TGA_DEVICE
		mov	cl,MONO_MONITOR
		mov	al,VIDEO_SUPPORT
		jmp	check_video_type_20

check_video_type_8:
		;
		;	ASSUME TGA DEVICE
		;
		;	TGA CARD
		;
		mov	ch,IRC_DEVICE
		mov	cl,MONO_MONITOR
		mov	al,VIDEO_SUPPORT
		jmp	check_video_type_20

check_video_type_20:
		cmp	al,VIDEO_SUPPORT
		je	check_video_type_x

		stc				;Video error.
		ret

check_video_type_x:
		clc				;Video OK.
		ret

check_video_type	endp


;==============================================================================
;
;	Make Proction number
;	Purpose: TSM2 proctection number used for check wheather TSM has
;		 installed in memory. After a application got this number,
;		 it must decript this number and call back to TSM function
;		 Check_TSM2_proction_number. these two functions are undocumented
;		 in TSM functions call reference.
;
;==============================================================================
make_protection_number	proc	near
		;
		;	Make protection number	
		;
		push	ds
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		;
		;	Make Key-Version value
		;
		mov	di,offset temp_stack+VERSION_ID
		add	di,offset last_code_addr

		;
		;	Use CS in AX too!.
		;
		xor	ax,di		;XOR segment with Key-version
		add	ax,0AA55h
		mov	bh,al
		mov	dl,ah

		mov	cx,offset Check_TSM2_protection_number
		not	di
		xor	cx,di		;NOR offset with Key-version
		add	cx,055AAh
		ror	cl,1

		not	di		;recall Key-version
		mov	ax,di
		mov	dh,ah
		mov	bl,al
		mov	check_ret_BX,bx
		mov	check_ret_CX,cx
		mov	check_ret_DX,dx

		pop	ds
		ret
make_protection_number	endp


;==============================================================================
;
;	Check TSM install :- Check TSM has been installed or not
;	Output : Carry Flag set if TSM has installed
;
;==============================================================================
check_TSM_install	proc	near
		push	ax
		mov	ah,_TSM_MUX_NUM			;Call get install 
		mov	al,_S_GET_INSTALLED_STATE	;state of TSM.
		mov	bh,_SYS_CHANNEL_NUM
		int	MULTIPLEXER_INT

		;
		;	Return AL = Install state
		;	       BX = TSM VERSION #
		cmp	al, 0ffh			;set return flag.
		je	check_TSM_install_x
		clc
		pop	ax
		ret

check_TSM_install_x:	;TSM has been installed
		stc
		pop	ax
		ret
check_TSM_install	endp


;==============================================================================
;
;	Deactivate TSM install :- Force TSM deactivate
;	Output : Carry Flag set if TSM has installed
;
;==============================================================================
deactivate_TSM	proc	near
		push	ax
		push	bx

		mov	ah,_TSM_MUX_NUM		;Call TSM
		mov	al,_S_DEACTIVATE	;request deactivate
		mov	bh,_SYS_CHANNEL_NUM
		int	MULTIPLEXER_INT

		;
		;	Return AH = Error code
		;
		cmp	ah,ERR_NONE
		je	deactivate_TSM_x
		stc		      		;return error

deactivate_TSM_x:
		pop	bx
		pop	ax
		ret
deactivate_TSM	endp

;==============================================================================
;
;	Install TKB (Thai Keboard Manager)
;
;==============================================================================
install_TKB	proc	near
		push	ax
		push	bx
		push	cx
		push	dx
		push	di
		push	si
		push	ds
		push	es

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		;
		;	Save current int 9 vector
		;
		mov	al,KB_INT
		call	get_vector_int
		mov	word ptr [old_kb_int_vector],bx
		mov	word ptr [old_kb_int_vector]+2,es
		
		;
		;	Save current int 16h vector
		;
		mov	al,KB_IO
		call	get_vector_int
		mov	word ptr [old_kb_io_vector],bx
		mov	word ptr [old_kb_io_vector]+2,es

		;
		;	Install interrupt 16h vector
		;
		mov	al,KB_IO
		lea	dx,keyboard_io
		call	set_vector_int

		;
		;	Install interrupt 9 vector
		;
		mov	al,KB_INT
		lea	dx,keyboard_interrupt
		call	set_vector_int

		;
		;	init keyboard buffer ptrs for non-compatable
		;	BIOS (such as old multitech's).

		mov	ax,bios_data
		mov	es,ax
		assume	es:bios_data

		cmp	es:[buffer_end], 0
		jne	install_TKB_x
		lea	ax, dos_buffer
		mov	es:[buffer_start], ax
		add	ax, DOS_BUF_SZ * 2
		mov	es:[buffer_end], ax
		assume	es:nothing

install_TKB_x:
		pop	es
		pop	ds
		pop	si
		pop	di
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		ret
install_TKB	endp


;==============================================================================
;
;	Install TPM (Thai Printer Manager)
;
;==============================================================================
install_TPM	proc	near
		push	ax
		push	bx
		push	cx
		push	dx
		push	di
		push	si
		push	ds
		push	es

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		;
		;	Get original int 17h vector from DOS
		;	return in ES:BX
		;
		mov	al, PRINTER_INT
		call	get_vector_int

		;
		;	Check vector in ROM or not
		;	Some machine will hang if we call unknown function
		;	(eg. Twin head 590)
		mov	dx,es
		cmp	dx,0f000h		;in ROM ?
		je	install_TPM_0		;Skip call

		;
		;	Get original int 17h vector from printer driver
		;	return in ES:BX
		;
		xor	dx, dx
		mov	ah, GET_VECTOR_FUNC
		int	PRINTER_INT

install_TPM_0:
		mov	si, p_org_int17
		mov	word ptr pcb[si], bx
		mov	word ptr pcb[si + 2], es
		mov	word ptr dpcb[si], bx
		mov	word ptr dpcb[si + 2], es

		;
		;	Init TPM's PCB table.
		;
		mov	cx, MAX_PRN_NUM + 1
		xor	dx, dx		;Init to LPT 1
		xor	si, si

install_TPM_1:
		mov	ax, cs
		mov	es, ax
		lea	bx, pcb
		lea	di, dpcb

		;
		;	Check vector in ROM or not
		;	Some machine will hang if we call unknown function
		;	(eg. Twin head 590)
		cmp	word ptr pcb[p_org_int17 + 2], 0f000h
		je	install_TPM_2		;Skip call

		mov	ah, EXT_ID_FUNC
		int	PRINTER_INT

install_TPM_2:
		;	ES:BX --> driver's PCB
		;	ES:DI --> driver's DPCB

		mov	pcb_tbl[si], bx
		mov	pcb_tbl[si + 2], es
		mov	pcb_tbl[si + 4], di
		mov	pcb_tbl[si + 6], es
		add	si, 8
		inc	dx
		loop	install_TPM_1

		;
		;	Init active printer driver's blank check & special
		;	character check modes
		;
		mov	cx, MAX_PRN_NUM + 1
		shl	cx, 1			;*2 for DPCB
		lea	si, pcb_tbl
		lea	bx, system_vcb		;System VCB
		cld

install_TPM_3:
		les	di, [si]		;PCB or DPCB address
		call	init_PCB_adj_modes
		add	si, 4
		loop	install_TPM_3

		pop	es
		pop	ds
		pop	si
		pop	di
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		ret
install_TPM	endp

subttl		install_TVM
page
;============================================================================
;
;	Install TVM (Thai Video Manager)
;
;	Purpose: Save video state & initialize TVM variable
;
;============================================================================
install_TVM	proc	near

		push	ax
		push	bx
		push	cx
		push	dx
		push	di
		push	si
		push	ds
		push	es

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		;
		;	Save current CRT mode
		;
		mov	ah,0fh			;read video state
		int	VIDEO_INT
		mov	[save_crt_mode],al
		
		;
		;	Read & Save INT 1F
		;		
		mov	ax,1130h
		mov	bh,00h			
		int	VIDEO_INT
		mov	word ptr [save_int1f],bp
		mov	word ptr [save_int1f]+2,es

		;
		;	Read & Save INT 43
		;		
		mov	ax,1130h
		mov	bh,01h			
		int	VIDEO_INT
		mov	word ptr [save_int43],bp
		mov	word ptr [save_int43]+2,es

		;
		;	Read & Save ROM 8x14 Font Pointer
		;		
		mov	ax,1130h
		mov	bh,02h			
		int	VIDEO_INT
		mov	word ptr [save_font8x14],bp
		mov	word ptr [save_font8x14]+2,es
		mov	word ptr [active_font8x14],bp
		mov	word ptr [active_font8x14]+2,es

		;
		;	Read & Save ROM 8x8 Font Pointer
		;		
		mov	ax,1130h
		mov	bh,03h			
		int	VIDEO_INT
		mov	word ptr [save_font8x8],bp
		mov	word ptr [save_font8x8]+2,es
		mov	word ptr [active_font8x8],bp
		mov	word ptr [active_font8x8]+2,es

		;
		;	Read & Save ROM 8x8 extened Font Pointer
		;		
		mov	ax,1130h
		mov	bh,04h			
		int	VIDEO_INT
		mov	word ptr [save_font8x8_ext],bp
		mov	word ptr [save_font8x8_ext]+2,es
		mov	word ptr [active_font8x8_ext],bp
		mov	word ptr [active_font8x8_ext]+2,es

		;
		;	Read & Save ROM 9x14 Font Pointer
		;		
		cmp	video_type,MCGA_DEVICE
		je	install_TVM_1

		mov	ax,1130h
		mov	bh,05h			
		int	VIDEO_INT
		mov	word ptr [save_font9x14],bp
		mov	word ptr [save_font9x14]+2,es
		mov	word ptr [active_font9x14],bp
		mov	word ptr [active_font9x14]+2,es

install_TVM_1:	;
		;	Read & Save ROM 8x16 Font Pointer
		;		
		mov	ax,1130h
		mov	bh,06h			
		int	VIDEO_INT
		mov	word ptr [save_font8x16],bp
		mov	word ptr [save_font8x16]+2,es
		mov	word ptr [active_font8x16],bp
		mov	word ptr [active_font8x16]+2,es

		;
		;	Read & Save ROM 9x16 Font Pointer
		;		
		cmp	video_type,MCGA_DEVICE
		je	install_TVM_2

		mov	ax,1130h
		mov	bh,07h			
		int	VIDEO_INT
		mov	word ptr [save_font9x16],bp
		mov	word ptr [save_font9x16]+2,es
		mov	word ptr [active_font9x16],bp
		mov	word ptr [active_font9x16]+2,es

install_TVM_2:	;
		;	Save alternate video parameter
		;
		mov	ax,bios_data
		mov	es,ax
		assume	es:bios_data
		les	bx,dword ptr es:[alt_tbl_ptr]
		mov	word ptr [save_alt_tbl_ptr],bx
		mov	word ptr [save_alt_tbl_ptr]+2,es

		;
		;	Save interrupt 5h
		;
		mov	ax,abs0
		mov	es,ax
		assume	es:abs0
		les	bx,dword ptr es:[int05_ptr]
		mov	word ptr [save_int05],bx
		mov	word ptr [save_int05]+2,es

		;
		;	Save interrupt 8h
		;
		mov	ax,abs0
		mov	es,ax
		assume	es:abs0
		les	bx,dword ptr es:[int08_ptr]
		mov	word ptr [save_int08],bx
		mov	word ptr [save_int08]+2,es
				
		;
		;	Save interrupt 10h
		;
		mov	ax,abs0
		mov	es,ax
		assume	es:abs0
		les	bx,dword ptr es:[int10_ptr]
		mov	word ptr [save_int10],bx
		mov	word ptr [save_int10]+2,es
				
		;
		;	Copy video parm
		;
		mov	cx,save_tbl_end		;Danger ! Data Segment change.
		push	ds
		lds	si,dword ptr [save_alt_tbl_ptr]
		mov	ax,cs
		mov	es,ax
		assume	es:code
		mov	di,offset save_tbl
		cld
		rep	movsb
		pop	ds

		;
		;	Set Thai mode 
		;
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		mov	al,thai_text_crt_mode
		mov	bx,offset handle_map_table
		mov	[bx],al
		mov	[bx+1],al
		mov	[bx+1],al
		mov	[bx+1],al

		mov	vcb0.vcb_ecrt_mode,al
		mov	vcb1.vcb_ecrt_mode,al
		mov	vcb2.vcb_ecrt_mode,al
		mov	vcb3.vcb_ecrt_mode,al

		;
		;	Set Video Entry 
		;
		mov	ax,cs
		mov	ds,ax
		mov	es,ax
		assume	ds:code
		mov	si,video_entry_table_ptr
		mov	di,offset video_entry_table		
		mov	cx,video_entry_len
		cld
		rep	movsw

		mov	si,video_write_table_ptr
		mov	di,offset video_write_table		
		mov	cx,video_write_len
		rep	movsw

		;	
		;	Set Virtual screen segment
		;
		mov	ax,cs
		mov	ds,ax
		mov	bx,ax
		assume	ds:code

		mov	cl,4
		mov	ax,offset vc_1st
		shr	ax,cl
		add	ax,bx		
		mov	vcb0.vcb_vc1_seg,ax
		mov	vcb1.vcb_vc1_seg,ax
		mov	vcb2.vcb_vc1_seg,ax
		mov	vcb3.vcb_vc1_seg,ax
		mov	vcb4.vcb_vc1_seg,ax
		mov	vcb5.vcb_vc1_seg,ax
		mov	vcb6.vcb_vc1_seg,ax
		mov	vcb7.vcb_vc1_seg,ax

		mov	ax,offset vc_2nd
		shr	ax,cl
		add	ax,bx		
		mov	vcb0.vcb_vc2_seg,ax
		mov	vcb1.vcb_vc2_seg,ax
		mov	vcb2.vcb_vc2_seg,ax
		mov	vcb3.vcb_vc2_seg,ax
		mov	vcb4.vcb_vc2_seg,ax
		mov	vcb5.vcb_vc2_seg,ax
		mov	vcb6.vcb_vc2_seg,ax
		mov	vcb7.vcb_vc2_seg,ax

		mov	ax,vc3_seg
		mov	vcb0.vcb_vc3_seg,ax
		mov	vcb1.vcb_vc3_seg,ax
		mov	vcb2.vcb_vc3_seg,ax
		mov	vcb3.vcb_vc3_seg,ax
		mov	vcb4.vcb_vc3_seg,ax
		mov	vcb5.vcb_vc3_seg,ax
		mov	vcb6.vcb_vc3_seg,ax
		mov	vcb7.vcb_vc3_seg,ax

		mov	ax,offset vc_3rd
		shr	ax,cl
		add	ax,bx		
		mov	vc3_buffer_seg,ax

		;
		;	Down load font 25
		;
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		mov	ax,tmp_seg
		mov	es,ax
		assume	es:tmp_seg

		mov	si,offset download_font25_table
		mov	word ptr [si+2],ax
		mov	word ptr [si+8],ax
		mov	word ptr [si+4],256

		cmp	video_type,EGA_DEVICE
		je	install_TVM_3
		   
		cmp	video_type,LCD_DEVICE
		je	install_TVM_3
		   
		cmp	video_type,VGA_DEVICE
		je	install_TVM_4

		cmp	video_type,MCGA_DEVICE
		je	install_TVM_4

		jmp	install_TVM_6
		   
install_TVM_3:	;
		;	Load EGA and LCD font
		;
		mov	word ptr [si],offset font25_thai_ega
		mov	word ptr [si+6],offset font25_thai_ega_ext
		xor	ax,ax
		mov	al,es:total_ext_ega_cnt
		mov	word ptr [si+10],ax
		jmp	install_TVM_5

install_TVM_4:	;
		;	Load VGA font
		;
		mov	word ptr [si],offset font25_thai_vga
		mov	word ptr [si+6],offset font25_thai_vga_ext
		xor	ax,ax
		mov	al,es:total_ext_vga_cnt
		mov	word ptr [si+10],ax
		jmp	install_TVM_5

install_TVM_5:
		call	load_font25

install_TVM_6:	;
		;	Change alternate video parameter
		;
		mov	ax,bios_data
		mov	es,ax
		assume	es:bios_data
		mov	word ptr es:[alt_tbl_ptr],offset save_tbl
		mov	word ptr es:[alt_tbl_ptr+2],cs

		;
		;	Set interrupt 10h
		;
		mov	ax,abs0
		mov	es,ax
		assume	es:abs0
		mov	word ptr es:[int10_ptr],offset video_io
		mov	word ptr es:[int10_ptr]+2,cs

		;
		;	Set interrupt 08h
		;
		mov	ax,abs0
		mov	es,ax
		assume	es:abs0
		cli
		mov	word ptr es:[int08_ptr],offset int_timer
		mov	word ptr es:[int08_ptr]+2,cs
		sti

		;
		;	Set interrupt 05h
		;
		mov	ax,abs0
		mov	es,ax
		assume	es:abs0
		mov	word ptr es:[int05_ptr],offset hard_copy
		mov	word ptr es:[int05_ptr]+2,cs

		;
		;	Initialize Handle 0
		;
		mov	ax,cs
		mov	ds,ax
		mov	es,ax
		assume	ds:code,es:code
		   
	       	mov	ah,_TSM_MUX_NUM  
		mov	al,_V_VIDEO_HANDLE 
		mov	bh,_TVM_CHANNEL_NUM 
		mov	bl,_SET_VIDEO_HANDLE 
		mov	dh,START_VIDEO_HANDLE  	;select handle 
		mov	dl,cs:thai_text_crt_mode;select mode
		mov	cx,0500h 	     	;Unsave vcb+adjust attr
		int	MULTIPLEXER_INT 

		mov	al,dl
		call	set_crt_mode

		pop	es
		pop	ds
		pop	si
		pop	di
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		ret

install_TVM	endp

;==============================================================================
;
;	Install TSM (Thai System Manager)
;
;==============================================================================

install_TSM	proc	near
		push	ax
		push	bx
		push	cx
		push	dx
		push	di
		push	si
		push	ds
		push	es

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		;
		;	Save current int 2f vector
		;
		mov	al,MULTIPLEXER_INT
		call	get_vector_int
		mov	word ptr [old_mux_int_vector],bx
		mov	word ptr [old_mux_int_vector]+2,es
		
		;
		;	Install TSM vector
		;
		mov	al,MULTIPLEXER_INT
		lea	dx,tsm_entry
		call	set_vector_int
		
		;
		;	Install TSM2 vector
		;
		mov	ax,cs
		mov	ds,ax
		mov	es,ax
		assume	ds:code
		mov	word ptr [tsm2_mux_int_vector],offset tsm2_entry
		mov	word ptr [tsm2_mux_int_vector]+2,es
		
		;	Install other driver
		;
		call	install_TKB		;must do TKM first
		call	install_TVM		; TVM 2nd
		call	install_TPM		; TPM 3rd.
		call	make_protection_number

		pop	es
		pop	ds
		pop	si
		pop	di
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		ret

install_TSM	endp


;==============================================================================
;
;	Process Set SCB :- Load system scb
;	input : DS:SI = pointer to scb
;
;==============================================================================
process_set_scb	proc	near
		push	ax
		push	bx

		mov	ah,_TSM_MUX_NUM		;Call TSM
		mov	al,_S_SYSTEM_SCB	;set scb
		mov	bl,_SET_SYSTEM_SCB
		mov	bh,_SYS_CHANNEL_NUM
		int	MULTIPLEXER_INT

		;
		;	Return AH = Error code
		;
		cmp	ah,ERR_NONE
		je	process_set_scb_x
		stc		      		;return error

process_set_scb_x:
		pop	bx
		pop	ax
		ret

process_set_scb	endp

;==============================================================================
;
;	Process Set VCB :- Load Video vcb
;	input : DS:SI = pointer to vcb
;		DH    = video handle
;
;==============================================================================
process_set_vcb	proc	near
		push	ax
		push	bx

		mov	ah,_TSM_MUX_NUM		;Call TSM
		mov	al,_V_VIDEO_VCB		;set vcb
		mov	bl,_SET_VIDEO_VCB
		mov	bh,_TVM_CHANNEL_NUM
		int	MULTIPLEXER_INT

		;
		;	Return AH = Error code
		;
		cmp	ah,ERR_NONE
		je	process_set_vcb_x
		stc		      		;return error

process_set_vcb_x:
		pop	bx
		pop	ax
		ret

process_set_vcb	endp

;==============================================================================
;
;	Process Set PCB :- Load Printer Control Block
;	input : DS:SI = pointer to pcb
;
;==============================================================================
process_set_pcb	proc	near
		push	ax
		push	bx
		push	dx
		push	di
		push	es

		;		
		;	process
		
process_set_pcb_1:
		
		;	copy parameters from config area to system PCB
		;	so that when prn drv is loaded para will be
		;	passed on to the drv as the drv identifies itself
		;	to TSM.

		push	ds
		pop	es
		lea	di, pcb
		call	copy_PCB_para
		
		mov	ax, cs	       	;init active PRN driver
		mov	es, ax
		lea	bx, pcb
		lea	di, dpcb
		xor	dx, dx		;PRN 0 only.

		;
		;	Check vector in ROM or not
		;	Some machine will hang if we call unknown function
		;	(eg. Twin head 590)
		cmp	word ptr pcb[p_org_int17 + 2], 0f000h
		je	process_set_pcb_2	;Skip call

		mov	ah, EXT_ID_FUNC
		int	PRINTER_INT
process_set_pcb_2:
		cmp	es:[di].p_drv_id, 0	;see if driver is installed?
		je	process_set_pcb_x

		lea	si, pcb			;values from tsm.cfg file are now in system PCB.
		mov	ah, P_INIT_DPCB_FUNC
		call	es:[di].p_priv_entry

		mov	si, di
		mov	ah, P_INIT_FROM_PCB_FUNC
		push	ds
		push	es
		pop	ds
		call	es:[di].p_priv_entry
		pop	ds

process_set_pcb_x:
		clc
		pop	es
		pop	di
		pop	dx
		pop	bx
		pop	ax
		ret

process_set_pcb	endp

;==============================================================================
;
;	Process Set KCB :- Load Keyboard Control Block
;	input : DS:SI = pointer to kcb
;
;==============================================================================
process_set_kcb	proc	near
		push	ax
		push	bx

		;		
		;	process
		
		mov	ah,_TSM_MUX_NUM		;Call thai keyboard mappings
		mov	al,_K_GET_SET_KCB	;function of installed TSM to
		mov	bh,_TKM_CHANNEL_NUM	;reset operation of installed TKM 
		mov	bl,_SET_KCB
		int	MULTIPLEXER_INT
		;
		;	Return AH = Error code
		;
		cmp	ah,ERR_NONE
		je	process_set_kcb_x
		stc		      		;return error

process_set_kcb_x:
		pop	bx
		pop	ax
		ret

process_set_kcb	endp

;==============================================================================
;
;	Process Set Video handle :- Set start video handle
;
;==============================================================================
process_set_handle	proc	near
		push	ds
		push	ax
		push	bx

		mov	ah,_TSM_MUX_NUM		;Call TSM
		mov	al,_S_SYSTEM_SCB	;get start handle
		mov	bl,_GET_SYSTEM_SCB	
		mov	bh,_SYS_CHANNEL_NUM
		int	MULTIPLEXER_INT

		mov	dh,es:[di].s_start_handle

		mov	ah,_TSM_MUX_NUM		;Call TSM
		mov	al,_V_VIDEO_VCB		;get real VCB
		mov	bl,_GET_VIDEO_RVCB	
		mov	bh,_TVM_CHANNEL_NUM
		int	MULTIPLEXER_INT

		mov	dl,es:[di].vcb_ecrt_mode
		mov	cx,es:[di].vcb_mode_option
		or	cx,UNSAVE_VCB		;overwrite old vcb

		mov	ah,_TSM_MUX_NUM		;Call TSM
		mov	al,_V_VIDEO_HANDLE	;set handle
		mov	bl,_SET_VIDEO_HANDLE
		mov	bh,_TVM_CHANNEL_NUM
		int	MULTIPLEXER_INT

		mov	al,dl
		call	set_crt_mode

		mov	cx,0b0ch
		cmp	cs:video_type,MCGA_DEVICE
		jne	process_set_handle_2
		mov	cx,0607h

process_set_handle_2:
		mov	ah,1	 		;set cursor type
		int	VIDEO_INT
		
process_set_handle_x:
		pop	bx
		pop	ax
		pop	ds
		ret

process_set_handle	endp


code		ends
		end




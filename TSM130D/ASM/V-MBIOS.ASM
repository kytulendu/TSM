page	60,132
Title	V-MBIOS.ASM --- Video MCGA BIOS 
;============================================================================
;
;
;	Program : V-MBIOS.ASM
;	Purpose : This module contains some modules of MCGA BIOS
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: Oct 18, 1987
;	Last update	: July 1, 1988
;
;
;	Tools		: MASM Version 4.0
;			: LINK Version 3.51
;
;
;	Compile Method	: MASM V-MBIOS;
;
;	7/07/88		: remove video_parm 2 for 1030 BIOS V0.90
;			  because we have already received BIOS V1.00
;
;============================================================================

include	tsm.inc	
ifdef debug
include	v-mbios.pub
endif

public	video_parms_mcga
public	video_entry_table_mcga

extrn	enable_use_bw			:BYTE
extrn	save_tbl			:BYTE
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

extrn	thai_color_PEL			:BYTE
extrn	thai_mono_PEL			:BYTE
extrn	thai_bw_PEL			:BYTE
extrn	clear_screen			:NEAR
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
extrn	video_band			:BYTE

code		segment public para 'code'
		assume	cs:code,ds:code

video_entry_table_mcga	label	word
		dw	set_mode_mcga		
		dw	char_load_mcga		
		dw	alt_select_mcga		
		dw	turnoff_cursor_mcga	
		dw	turnoff_screen_mcga	
		dw	turnon_screen_mcga	
		dw	get_real_cursor_posn_mcga	
		dw	set_real_cursor_posn_mcga	
		dw	set_cursor_posn_mcga	
		dw	set_cursor_type_mcga	
		dw	set_crt_start_mcga	
		dw	select_video_parms_mcga
		dw	select_font_mcga
		dw	change_font_mcga
		dw	change_video_mcga
		dw	change_page_mcga
		dw	check_text_mode_mcga	
		dw	init_norm_screen_mcga	
		dw	init_thai_screen_mcga	
		dw	correct_crt_start_mcga
		dw	change_screen_mcga

mcga_crt_ctrl_def	struc
mcga_horz_total		db	?	;Horizontal Total
mcga_horz_disp		db	?	;Horizontal Character Displayed
mcga_horz_start		db	?	;Start Horizontal Sync
mcga_sync_width		db	?	;Sync Pulse Width
mcga_vert_total		db	?	;Vertical Total
mcga_vert_adjust	db	?	;Vertical Total Adjust
mcga_vert_disp		db	?	;Vertical Characters Displayed
mcga_vert_start		db	?	;Start Vertical Sync
			db	?	;Reserve
mcga_scan_line		db	?	;Scan Lines per character
mcga_cur_start		db	?	;Cursor Start
mcga_cur_end		db	?	;Cursor End
mcga_crt_start_high	db	?	;Start of Screen High
mcga_crt_start_low	db	?	;Start of Screen Low
mcga_cur_pos_high	db	?	;Cursor Position High
mcga_cur_pos_low	db	?	;Cursor Position Low
mcga_mode_ctrl		db	?	;Mode Control
mcga_int_ctrl		db	?	;Interrupt Control
mcga_cg_xface		db	?	;Character Generater Interface
mcga_font_ptr		db	?	;Character Font Pointer
mcga_font_count		db	?	;Number of Character to Load
mcga_crt_ctrl_def	ends

MCGA_REG_TOTAL		=	TYPE mcga_crt_ctrl_def

mcga_crt_parms_def 	struc
mcga_crtp_col		db	?	;Column
mcga_crtp_row		db	?	;Row
mcga_crtp_pels		db	?	;Byte per char
mcga_crtp_len		dw	?	;Page length
			db	?	;Reserve
			db	?	;Reserve

mcga_crtp_ctrl		db 	(TYPE mcga_crt_ctrl_def) dup (?)

mcga_crtp_pel_mask	db	?	;Pel Mask register
mcga_crtp_mode_ctrl	db	?	;Mode Control register
mcga_crtp_border_ctrl	db	?	;Border Control register
mcga_crtp_ext_mode_ctrl	db	?	;Extended Mode Control register

mcga_crt_parms_def	ends

V_BIAS		=	0030h		;crt_parms-video_parms
C_BIAS		=	0007h		;M1-crt_parms
L_BIAS		=	0020h		;M2-crt_parms
M_BIAS		=	0040h		;M3-crt_parms
C11_BIAS	=	0100h		;C11-crt_parms
C13_BIAS	=	0120h		;C13-crt_parms

;============================================================================
;
;	COLOR PALETTE TABLE
;
;============================================================================
mcga_palette_mono	label	byte
		db	00000000b	;00h	;00 Black
		db	00000101b	;05h	;01 Blue
		db	00010001b	;11h	;02 Green
		db	00011100b	;1Ch	;03 Cyan
		db	00001000b	;08h	;04 Red
		db	00001011b	;0Bh	;05 Magenta
		db	00010100b	;14h	;06 Brown
		db	00101000b	;28h	;07 White
		db	00001110b	;0Eh	;08 Gray
		db	00011000b	;18h	;09 Light blue
		db	00101101b	;2Dh	;0A Light green
		db	00110010b	;32h	;0B Light cyan
		db	00100000b	;20h	;0C Light red
		db	00100100b	;24h	;0D Light Magenta
		db	00111000b	;38h	;0E Light yellow
		db	00111111b	;3Fh	;0F Bight white

mcga_palette_gray_shade	label	byte
		db	00h		;00 Black
		db	05h		;01 Blue
		db	08h		;02 Green
		db	0Bh		;03 Cyan
		db	0Eh		;04 Red
		db	11h		;05 Magenta
		db	14h		;06 Brown
		db	18h		;07 White
		db	1Ch		;08 Gray
		db	20h		;09 Light blue
		db	24h		;0A Light green
		db	28h		;0B Light cyan
		db	2Dh		;0C Light red
		db	32h		;0D Light Magenta
		db	38h		;0E Light yellow
		db	3Fh		;0F Bight white

mcga_palette_mode13 	label	byte
		; 00
		db	00h,10h,1Fh,2Fh,3Fh,3Fh,3Fh,3Fh
		db	3Fh,3Fh,3Fh,3Fh,3Fh,2Fh,1Fh,10h
		db	00h,00h,00h,00h,00h,00h,00h,00h

		; 01
		db	1Fh,27h,2Fh,37h,3Fh,3Fh,3Fh,3Fh
		db	3Fh,3Fh,3Fh,3Fh,3Fh,37h,2Fh,27h
		db	1Fh,1Fh,1Fh,1Fh,1Fh,1Fh,1Fh,1Fh

		; 02
		db	2Dh,31h,36h,3Ah,3Fh,3Fh,3Fh,3Fh
		db	3Fh,3Fh,3Fh,3Fh,3Fh,3Ah,36h,31h
		db	2Dh,2Dh,2Dh,2Dh,2Dh,2Dh,2Dh,2Dh

		; 03
		db	00h,07h,0Eh,15h,1Ch,1Ch,1Ch,1Ch
		db	1Ch,1Ch,1Ch,1Ch,1Ch,15h,0Eh,07h
		db	00h,00h,00h,00h,00h,00h,00h,00h

		; 04
		db	0Eh,11h,15h,18h,1Ch,1Ch,1Ch,1Ch
		db	1Ch,1Ch,1Ch,1Ch,1Ch,18h,15h,11h
		db	0Eh,0Eh,0Eh,0Eh,0Eh,0Eh,0Eh,0Eh

		; 05
		db	14h,16h,18h,1Ah,1Ch,1Ch,1Ch,1Ch
		db	1Ch,1Ch,1Ch,1Ch,1Ch,1Ah,18h,16h
		db	14h,14h,14h,14h,14h,14h,14h,14h

		; 06
		db	00h,04h,08h,0Ch,10h,10h,10h,10h
		db	10h,10h,10h,10h,10h,0Ch,08h,04h
		db	00h,00h,00h,00h,00h,00h,00h,00h

		; 07
		db	08h,0Ah,0Ch,0Eh,10h,10h,10h,10h
		db	10h,10h,10h,10h,10h,0Eh,0Ch,0Ah
		db	08h,08h,08h,08h,08h,08h,08h,08h

		; 08
		db	0Bh,0Ch,0Dh,0Fh,10h,10h,10h,10h
		db	10h,10h,10h,10h,10h,0Fh,0Dh,0Ch
		db	0Bh,0Bh,0Bh,0Bh,0Bh,0Bh,0Bh,0Bh

		; 09
		db	00h,08h,06h,01h,01h,08h,03h,00h

;============================================================================
;
;	ALTERNATE VIDEO PARAMATER
;
;============================================================================
video_parms_mcga	label	byte
mcga_palette_color	label	byte
		db	00h,00h,00h	;00 Black
		db	00h,00h,2Ah	;01 Blue
		db	00h,2Ah,00h	;02 Green
		db	00h,2Ah,2Ah	;03 Cyan
		db	2Ah,00h,00h	;04 Red
		db	2Ah,00h,2Ah	;05 Magenta
		db	2Ah,15h,00h	;06 Brown
		db	2Ah,2Ah,2Ah	;07 White
		db	15h,15h,15h	;08 Gray
		db	15h,15h,3Fh	;09 Light blue
		db	15h,3Fh,15h	;0A Light green
		db	15h,3Fh,3Fh	;0B Light cyan
		db	3Fh,15h,15h	;0C Light red
		db	3Fh,15h,3Fh	;0D Light Magenta
		db	3Fh,3Fh,15h	;0E Light yellow
		db	3Fh,3Fh,3Fh	;0F Bight white

mcga_crt_parms	label	byte
		;-----------------------
		; Color 0,1
		;-----------------------	
		db	28h,18h,08h	;Column,Row,Pels per Character
		dw	0800h		;Page Length
		db	00h,00h
M1		=	$
		; CRT Controller Parameter
		db	37h, 27h, 2Fh, 34h,0FFh, 04h,0C7h,0E0h
		db	00h, 07h, 06h, 07h, 00h, 00h, 00h, 00h
		db	48h, 30h, 47h, 00h,0FFh
		db	0FFh		;Pel Mask register
		db	20h		;Mode Control register
		db	30h		;Border Control register
		db	01h		;Extended Mode Control register
M2		=	$

		;-----------------------
		; Color 0,1 Emulated
		;-----------------------
		db	28h,18h,10h	;Column,Row,Pels per Character
		dw	0800h		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	30h, 27h, 2Ah, 26h,0B0h, 0Dh, 8Fh, 9Bh
		db	00h, 07h, 06h, 07h, 00h, 00h, 00h, 00h
		db	18h, 30h, 46h, 00h,0FFh
		db	0FFh		;Pel Mask register
		db	20h		;Mode Control register
		db	30h		;Border Control register
		db	00h		;Extended Mode Control register
M3		=	$

		;-----------------------
		; Color 2,3
		;-----------------------
		db	50h,18h,08h	;Column,Row,Pels per Character
		dw	1000h		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	37h, 27h, 2Fh, 34h,0FFh, 04h,0C7h,0E0h
		db	00h, 07h, 06h, 07h, 00h, 00h, 00h, 00h
		db	48h, 30h, 47h, 00h,0FFh
		db	0FFh		;Pel Mask register
		db	21h		;Mode Control register
		db	30h		;Border Control register
		db	01h		;Extended Mode Control register

DIRQ2		=	20h		;Disable IRQ 2
THAI_COLOR_BASE_MCGA	=	$ - offset video_parms_mcga
mcga_thai_text_parms	label	byte
VERT_TOTAL	=	510
VERT_DISP	=	500
		;-----------------------
		; Color 2,3 Emulated (thai)  
		;-----------------------
		db	MAX_COL			;Column
		db	MAX_ROW - 1		;Row
		db	10h			;Byte per char
		dw	1000h			;Page length
		db	00h			;Reserve
		db	00h			;Reserve
		; CRT Controller Parameter
		db	30h			;Horizontal Total
		db	27h			;Horizontal Char Displayed
		db	2Ah			;Start Horizontal Sync
		db	26h			;Sync Pulse Width
		db	LOW (VERT_TOTAL)	;Vertical Total
		db	0dh			;Vertical Total Adjust
		db	LOW (VERT_DISP-1)	;Vertical Char Displayed
		db	LOW (VERT_DISP-1)+1	;Start Vertical Sync
		db	00h			;Reserve
		db	(FONT_SIZE/2)-1		;Scan Lines per character
		db	06h OR 20h		;Cursor Start
		db	07h			;Cursor End
		db	HIGH (CRT1_START_MCGA/2);Start of Screen High
		db	LOW  (CRT1_START_MCGA/2);Start of Screen Low
		db	00h			;Cursor Position High
		db	00h			;Cursor Position Low
		db	18h			;Mode Control (Over flow)
		db	30h			;Interrupt Control
		db	54h			;Character Generater Interface
		db	00h			;Character Font Pointer
		db	0FFh			;Number of Character to Load
		; Extend CRT Controller Parameter
		db	0F7h			;Pel Mask register
		db	21h			;Mode Control register
		db	30h			;Border Control register
		db	00h			;Extended Mode Control reg.

		;-----------------------
		; Color 4,5 
		;-----------------------
		db	28h,18h,08h	;Column,Row,Pels per Character
		dw	4000h		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	37h, 27h, 2Fh, 34h,0FFh, 04h,0C7h,0E0h
		db	00h, 01h, 00h, 00h, 00h, 00h, 00h, 00h
		db	48h, 30h, 47h, 00h, 00h
		db	0FFh		;Pel Mask register
		db	02h		;Mode Control register
		db	30h		;Border Control register
		db	01h		;Extended Mode Control register

		;-----------------------
		; Color 4,5 Emulated
		;-----------------------
		db	28h,18h,10h	;Column,Row,Pels per Character
		dw	4000h		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	30h, 27h, 2Ah, 26h,0B0h, 0Dh, 8Fh, 9Bh
		db	00h, 01h, 00h, 00h, 00h, 00h, 00h, 00h
		db	18h, 30h, 46h, 00h, 00h
		db	0FFh		;Pel Mask register
		db	02h		;Mode Control register
		db	30h		;Border Control register
		db	00h		;Extended Mode Control register

		;-----------------------
		; Color 6 	 
		;-----------------------
		db	50h,18h,08h	;Column,Row,Pels per Character
		dw	4000h		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	37h, 27h, 2Fh, 34h,0FFh, 04h,0C7h,0E0h
		db	00h, 01h, 00h, 00h, 00h, 00h, 00h, 00h
		db	48h, 30h, 47h, 00h, 00h
		db	0FFh		;Pel Mask register
		db	10h		;Mode Control register
		db	3Fh		;Border Control register
		db	01h		;Extended Mode Control register

		;-----------------------
		; Color 6 Emulated
		;-----------------------
		db	50h,18h,10h	;Column,Row,Pels per Character
		dw	4000h		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	30h, 27h, 2Ah, 26h,0B0h, 0Dh, 8Fh, 9Bh
		db	00h, 01h, 00h, 00h, 00h, 00h, 00h, 00h
		db	18h, 30h, 46h, 00h, 00h
		db	0FFh		;Pel Mask register
		db	10h		;Mode Control register
		db	3Fh		;Border Control register
		db	00h		;Extended Mode Control register

C11		=	$
		;-----------------------
		; Color  11
		;-----------------------
		db	50h,1Dh,10h	;Column,Row,Pels per Character
		dw	9800h		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	30h, 27h, 2Ah, 26h,0FFh, 0Ah,0DFh,0E9h
		db	00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
		db	12h, 30h, 04h, 00h, 00h
		db	0FFh		;Pel Mask register
		db	10h		;Mode Control register
		db	3Fh		;Border Control register
		db	00h		;Extended Mode Control register

C13		=	$
		;-----------------------
		; Color  13
		;-----------------------
		db	28h,18h,08h	;Column,Row,Pels per Character
		dw	0FFFFh		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	37h, 27h, 2Fh, 34h,0FFh, 04h,0C7h,0E0h
		db	00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
		db	49h, 30h, 47h, 00h, 00h
		db	0FFh		;Pel Mask register
		db	00h		;Mode Control register
		db	30h		;Border Control register
		db	05h		;Extended Mode Control register

		;-----------------------
		; Color 13 Emulated 
		;-----------------------
		db	28h,18h,08h	;Column,Row,Pels per Character
		dw	0FFFFh		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	30h, 27h, 2Ah, 26h,0B0h, 0Dh, 8Fh, 9Bh
		db	00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
		db	19h, 30h, 46h, 00h, 00h
		db	0FFh		;Pel Mask register
		db	00h		;Mode Control register
		db	30h		;Border Control register
		db	04h		;Extended Mode Control register


;============================================================================
;
;	AFTER THIS AREA IS NOT VIDEO_PARMS
;
;============================================================================
mcga_normal_parms	label	byte
		;-----------------------
		; Color 2,3 Emulated (old value)  
		;-----------------------
		db	50h,18h,10h	;Column,Row,Pels per Character
		dw	1000h		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	30h, 27h, 2Ah, 26h,0B0h, 0Dh, 8Fh, 9Bh
		db	00h, 07h, 06h, 07h, 00h, 00h, 00h, 00h
		db	18h, 30h, 46h, 00h,0FFh
		db	0FFh		;Pel Mask register
		db	21h		;Mode Control register
		db	30h		;Border Control register
		db	00h		;Extended Mode Control register
		;-----------------------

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
;	OUT_DX :- Send value in AL to I/O port in DX, index by AH
;
out_dx		proc	near
		xchg	al,ah
		out	dx,al
		jmp	short  $+2
		inc	dx
		xchg	al,ah
		out	dx,al
		dec	dx
		ret
out_dx		endp

;============================================================================
;
;	OUT_CX :- Send value in CL to I/O port MCGA_INDEX, index by CH
;
out_cx	proc	near
		assume	ds:bios_data
		mov	dx,addr_6845
		mov	al,ch
		call	out_dx
		inc	ah
		mov	al,cl
		call	out_dx
		ret

out_cx	endp

;============================================================================
;
;	IN_DX :- Read I/O port in DX, index by AH  into AL
;
in_dx	proc	near
		xchg	al,ah
		out	dx,al
		jmp	short  $+2
		inc	dx
		in	al,dx
		dec	dx
		ret
in_dx		endp

;============================================================================
;
;	ENABLE_WRITE :- Enable write to horz. and vert. register
;
enable_write	proc	near
		mov	dx,MCGA_INDEX
		mov	ah,mcga_mode_ctrl	;Point to mode control
		call	in_dx
		and	al,7fh			;Enable write
		mov	ah,mcga_mode_ctrl
		call	out_dx
		ret

enable_write	endp

;============================================================================
;
;	DISABLE_WRITE :- Disable write to horz. and vert. register
;
disable_write	proc	near
		mov	dx,MCGA_INDEX
		mov	ah,mcga_mode_ctrl     	;mode control reg.
		call	in_dx			;
		or	al,80h			;make inhibit write 
		mov	ah,mcga_mode_ctrl
		call	out_dx
		ret

disable_write	endp

;============================================================================
;
;	OUT_MCGA :- Out MCGA parameter
;
;	input : ES:BX = CRT parameter
;		   CX = count
;
out_mcga	proc	near

		mov	dx,MCGA_INDEX
		xor	ah,ah	
out_mcga_1:	;
		;	Loop set MCGA register
		;
		mov	al,es:[bx]
		call	out_dx
		inc	bx
		inc	ah
		loop	out_mcga_1
		
		ret

out_mcga	endp	

;============================================================================
;
;	CHECK_VSYNC :- Wait until vertical sync. on
;
check_vsync_mcga	proc	near

		assume	ds:bios_data
		push	cx
		push	ax
		push	dx
		xor	cx,cx
		mov	dx,MCGA_STATUS
		in	al,dx
		and	al,8h
		mov	ah,al

check_vsync_mcga_1:
		in	al,dx
		and	al,8h
		cmp	ah,al
		jnz	check_vsync_mcga_2
		loop	check_vsync_mcga_1

check_vsync_mcga_2:
		pop	dx
		pop	ax
		pop	cx
		ret

check_vsync_mcga	endp


;============================================================================
;
;	MAKE_BASE :- Get CRT parameter
;	
;	input : None
;	return: BX = CRT parameter
;		CX = Bias offset
;
;	color mode 0,1	= video_parm + 0030h
;	color mode 2,3	= video_parm + 0070h
;	color mode 4,5	= video_parm + 00B0h
;	color mode 6	= video_parm + 00F0h
;	color mode 11h	= video_parm + 0130h
;	color mode 13h	= video_parm + 0150h
;	other		= video_parm + 0030h
;
make_base_mcga	proc	near

		push	di
		push	dx
		call	dds_bios
		assume	ds:bios_data

		les	bx,alt_tbl_ptr	;Load alterante video parameter
		les	bx,es:[bx]	;Load video parameter pointer
		mov	di,bx		;Save 

		add	bx,V_BIAS	;Skip to CRT parameter (+0030h)

		mov	ah,crt_mode	;Jump if crt mode (0-6)
		cmp	ah,COLOR_MODE_6
		jbe	make_base_mcga_2
		;
		;	If CRT mode = 11h,add with start offset
		;	of CRT mode 11h
		;
		cmp	ah,COLOR_MODE_11
		jnz	make_base_mcga_1
		add	bx,C11_BIAS	;Skip to CRT mode 11h parameter
					;(+0100h)
		jmp	make_base_mcga_x

make_base_mcga_1:
		;	If CRT mode = 13h,add with start offset
		;	of CRT mode 13h
		;
		cmp	ah,COLOR_MODE_13
		jnz	make_base_mcga_x	;Skip to CRT mode 11h parameter
		add	bx,C13_BIAS	;(+0120h)
		jmp	make_base_mcga_x

make_base_mcga_2:
		;	Find CRT parameter for mode 0-6
		;
		mov	cl,crt_mode
		sub	ch,ch
		jcxz	make_base_mcga_x

make_base_mcga_3:
		;	mode 0,1 = + 00000h
		;	mode 2,3 = + 00040h
		;	mode 4,5 = + 00080h
		;	mode 6	 = + 000C0h

		test	cl,1h
		jnz	make_base_mcga_4
		add	bx,M_BIAS	;Size of each mode (+0040h)
make_base_mcga_4:
		loop	make_base_mcga_3

make_base_mcga_x:
		mov	cx,bx
		sub	cx,di
		pop	dx
		pop	di
		ret

make_base_mcga	endp

;============================================================================
;
;	MAKE_EXT_INFO :- Make extended information byte
;
make_ext_info	proc	near

		push	bx
		push	cx
		push	dx
		push	ds
		call	dds_bios
		assume	ds:bios_data
		mov	dx,MCGA_INDEX
		mov	ah,mcga_int_ctrl	;Point interrupt control	
		call	in_dx
		mov	bl,al
		or	al,80h			;Force to register 12h
		mov	ah,mcga_int_ctrl
		call	out_dx

		mov	ah,mcga_cg_xface	;Point to display sense
		call	in_dx			;
		and	al,3h			;Keep display attached

		push	ax			;Recall old status
		mov	ah,mcga_int_ctrl
		mov	al,bl
		and	al,7fh
		call	out_dx
		pop	ax

		mov	ext_info,0
		cmp	al,1h			;Is it a Analog Monochrome ?
		jz	make_ext_info_1
		cmp	al,2h
		jnz	make_ext_info_2		;Is it a Analog Color ?

		;
		;	Set config. for color attached 
		;	= use font 8x16
		;	= color attached
		;	= enable defult palette load
		;
		mov	ext_info,10h		
		jmp	make_ext_info_2

make_ext_info_1:
		;
		;	Set config. for color attached 
		;	= use font 8x16
		;	= monochrome attached
		;	= disable defult palette load
		;
		mov	ext_info,16h

make_ext_info_2:
		pop	ds
		pop	dx
		pop	cx
		pop	bx
		ret

make_ext_info	endp

;============================================================================
;
;	WRITE_PAL_REG :- Write color to palette register
;
;	input:	BL = palette no.
;		DH = read value
;		CH = green vaule
;		CL = blue value
;
write_pal_reg	proc	near

		xor	ax,ax
		push	dx		;Save DH = read
		mov	dx,MCGA_PEL_INDEX
		mov	al,bl		;BL = Pallete register no.
		out	dx,al
		mov	dx,MCGA_PEL_DATA
		pop	ax
		mov	al,ah		;DH = red
		out	dx,al
		mov	al,ch		;CH = green
		out	dx,al
		mov	al,cl		;CL = blue
		out	dx,al
		ret

write_pal_reg	endp

;============================================================================
;
;	WRITE_SINGLE_PAL :- Write single palette register
;	
;	input:	BL = palette no.
;		DH = read value
;		CH = green vaule
;		CL = blue value
;
;		BP = 1 Summing color before set color
;
write_single_pal	proc	near

		or	bp,bp
		jz	write_single_pal_1
		call	summing_color

write_single_pal_1:
		xor	ax,ax
		push	dx
		mov	al,bl  		;BL = palette no.				
		mov	dx,MCGA_PEL_INDEX
		out	dx,al
		mov	dx,MCGA_PEL_DATA
		pop	ax
		mov	al,ah		;DH = red
		out	dx,al
		mov	al,ch		;CH = green
		out	dx,al
		mov	al,cl		;CL = blue
		out	dx,al
		ret

write_single_pal	endp


;============================================================================
;
;	READ_SINGLE_PAL :- Read single palette register
;	
;	input:	BL = palette no.
;	output:
;		DH = read value
;		CH = green vaule
;		CL = blue value
;
read_single_pal	proc	near

		push	ax
		xor	ax,ax
		mov	dx,MCGA_PEL_READ
		mov	al,bl
		out	dx,al
		mov	dx,MCGA_PEL_DATA
		cli
		in	al,dx
		and	al,3Fh
		mov	ah,al
		in	al,dx
		and	al,3Fh
		mov	ch,al
		in	al,dx
		sti
		and	al,3Fh
		mov	cl,al
		mov	dh,ah
		xor	dl,dl
		pop	ax
		ret

read_single_pal	endp


;============================================================================
;
;	LOAD PALLETE MONO :- Load palette color for Monochrome Display
;
;	input :	BX = Start palette register no. to load
;		CX = Count of register
;		CS:SI = pointer to palette table
;

load_pal_mono	proc	near
		mov	cs:conv_attr_flag,OFF	;turn off convert attr flag
		add	cx,bx

load_pal_mono_1:
		push	cx
		mov	cl,cs:[si]	;CL=CH=DH
		mov	ch,cl
		mov	dh,cl
		push	si
		push	bx
		call	write_pal_reg
		pop	bx
		pop	si
		inc	si
		inc	bx
		pop	cx
		cmp	bx,cx
		jl	load_pal_mono_1
		ret

load_pal_mono	endp

;============================================================================
;
;	LOAD PALLETE COLOR :- Load palette color for Color Display
;
;	input :	BX    = Start palette register no. to load
;		ES:SI = pointer to palette table
;

load_pal_color	proc	near
		mov	cs:conv_attr_flag,OFF	;turn off convert attr flag
		mov	cx,0010h

load_pal_color_1:
		push	cx
		mov	dh,es:[si]
		inc	si
		mov	ch,es:[si]
		inc	si
		mov	cl,es:[si]
		inc	si
		call	write_pal_reg  
		inc	bx
		pop	cx
		loop	load_pal_color_1
		ret

load_pal_color	endp

;============================================================================
;
;	LOAD PALLETE 256 COLOR :- Load palette color for Color Mode 13h
;
;	input :	BX = Start palette register no. to load
;		SI = pointer to palette table
;

load_pal_256	proc	near

		mov	bp,bx		;Save start reg.
		mov	cx,0009h
		mov	si,offset mcga_palette_mode13

load_pal_256_1:
		call	check_vsync_mcga
		push	cx
		mov	bx,0000h

load_pal_256_2:
		push	bx
		mov	dh,cs:[bx+si]
		add	bl,8h
		cmp	bl,18h
		jl	load_pal_256_3
		sub	bl,18h

load_pal_256_3:
		mov	cl,cs:[bx+si]
		add	bl,8h
		cmp	bl,18h
		jl	load_pal_256_4
		sub	bl,18h

load_pal_256_4:
		mov	ch,cs:[bx+si]
		push	si
		mov	bx,bp
		test	ext_info,MONO_ANALOG_ATTACHED+SUMMING_ENABLE
		jz	load_pal_256_5
		call	summing_color

load_pal_256_5:
		call	write_pal_reg
		pop	si
		inc	bp
		pop	bx
		inc	bl
		cmp	bl,18h
		jl	load_pal_256_2
		add	si,0018h
		pop	cx
		loop	load_pal_256_1
		ret

load_pal_256	endp


;============================================================================
;
;	INIT_MCGA :- Initialize MCGA register
;
init_mcga 	proc	near

		assume	ds:bios_data
		call	make_base_mcga	;Get CRT parameter in BX
		mov	cs:current_crt_parm,cx

		add	bx,C_BIAS	;Skip over screen info. (+0007h)
		mov	dx,addr_6845
		sub	ah,ah		;Start at index 0 of MCGA

		test	ext_info,USE_FONT_8X16
		jz	init_mcga_1
		cmp	crt_mode,COLOR_MODE_11
		jz	init_mcga_1
		add	bx,L_BIAS	;Skip to emulate mode (+0020h)

init_mcga_1:	;
		;	Disable IRQ 2 
		;
		or	es:[bx].mcga_int_ctrl,DIRQ2
	
		;
		;	Loop set MCGA register
		;
		mov	cx,MCGA_REG_TOTAL	;count
		call	out_mcga

		;
		;	Get cursor mode
		;
		mov	ax,es:[bx-0Bh]
		xchg	ah,al
		mov	cursor_mode,ax

		;
		;	MCGA not support mask operation
		;	so it must be 0FFh
		;
		mov	al,es:[bx]
		mov	dx,MCGA_PEL_MASK
		out	dx,al

		;
		;	Set Mode Control register 
		;
		inc	bx
		mov	al,es:[bx]
		mov	dx,MCGA_MODE
		out	dx,al
		mov	crt_mode_set,al

		;
		;	Set MCGA_BORDER
		;
		inc	dx
		inc	bx
		mov	al,es:[bx]
		out	dx,al
		mov	crt_palette,al

		;
		;	Set Extened mode control
		;
		mov	dx,MCGA_EXTM
		inc	bx
		mov	al,es:[bx]
		out	dx,al

		;
		;	Check load palette
		;
		call	dds_bios
		assume	ds:bios_data
		test	ext_info,DISABLE_LOAD_PAL
		jnz	init_mcga_x

		test	ext_info,MONO_ANALOG_ATTACHED+SUMMING_ENABLE
		jz	init_mcga_2

		;
		;	Load palette color for Monochrome Display
		;
		mov	si,offset mcga_palette_mono
		mov	cx,0010h	;16 register
		mov	bx,0000h	;start at reg 0
		call	check_vsync_mcga
		call	load_pal_mono
		cmp	crt_mode,COLOR_MODE_13
		jnz	init_mcga_x

		mov	si,offset mcga_palette_gray_shade
		mov	cx,0010h	;16 register
		mov	bx,0010h	;start at reg 16
		call	check_vsync_mcga
		call	load_pal_mono
		jmp	init_mcga_3

init_mcga_2:	;
		;
		;	Load palette color for Color Display
		;
		mov	si,offset mcga_palette_color
		push	cs
		pop	es
		xor	bx,bx
		push	ds
		call	check_vsync_mcga
		call	load_pal_color	
		pop	ds
		cmp	crt_mode,COLOR_MODE_13
		jnz	init_mcga_x
		mov	si,offset mcga_palette_gray_shade
		mov	cx,0010h	;16 register
		mov	bx,0010h	;start at reg 16
		call	check_vsync_mcga
		call	load_pal_mono	

init_mcga_3:
		mov	bx,0020h		;start load at reg. 20 th
		call	load_pal_256	

init_mcga_x:
		ret

init_mcga 	endp


;============================================================================
;
;	INIT_THAI_MCGA :- Initialize MCGA register to Thai text mode
;
init_thai_mcga 	proc	near

		push	bp
		push	ds

		;
		;	Init screen to normal before load thai font
		;
		mov	ax,cs
		mov	es,ax
		assume	es:code
					;Skip over screen info. (+0007h)
		mov	bx,offset mcga_normal_parms.mcga_crtp_ctrl
		mov	cx,MCGA_REG_TOTAL	;count
		call	out_mcga

		;
		;	Load thai font 25
		;
		mov	ax,1100h	;User defien character function
		mov	bh,FONT_SIZE	;Byte per character
		mov	bl,SELECT_FONT1	;Select font 1 block (2)
		mov	cx,256		;Character count (full set)
		mov	dx,0000h	;Start offset at character
		les	bp,dword ptr cs:[active_font25_1]
		call	font_load_mcga

		mov	ax,1100h	;User defien character function
		mov	bh,FONT_SIZE	;Byte per character
		mov	bl,SELECT_FONT2	;Select font 2 block (3)
		mov	cx,256		;Character count (full set)
		mov	dx,0000h	;Start offset at character
		les	bp,dword ptr cs:[active_font25_2]
		call	font_load_mcga

		;D1-D0 = 10,use block 2 when bit 3 = 0
		;D3-D2 = 11,use block 3 when bit 3 = 1
		mov	ax,1103h	;Select 512 char operation
		mov	bl,(SELECT_FONT2 SHL 2)+SELECT_FONT1
		call	set_block_mcga	

		;
		;	Init screen to thai mode
		;
		mov	ax,cs
		mov	es,ax
		assume	es:code
					;Skip over screen info. (+0007h)
		mov	bx,offset mcga_thai_text_parms.mcga_crtp_ctrl
		mov	cx,MCGA_REG_TOTAL-2	;count
		call	out_mcga

		;
		;	MCGA not support mask operation
		;	so it must be 0FFh
		;
		mov	bx,offset mcga_thai_text_parms.mcga_crtp_pel_mask
		mov	al,es:[bx]
		mov	dx,MCGA_PEL_MASK
		out	dx,al

		;
		;	Set Mode Control register 
		;
		inc	bx
		mov	al,es:[bx]
		mov	dx,MCGA_MODE
		out	dx,al

		;
		;	Set MCGA_BORDER
		;
		inc	bx
		mov	al,es:[bx]
		mov	dx,MCGA_BORDER
		out	dx,al

		;
		;	Set Extened mode control
		;
		mov	dx,MCGA_EXTM
		inc	bx
		mov	al,es:[bx]
		out	dx,al

		;
		;	Check load palette
		;
		mov	ax,cs
		mov	es,ax
		assume	es:code

		call	dds_bios
		assume	ds:bios_data

		cmp	cs:enable_use_bw,ON
		jne	init_thai_mcga_2

		;
		;	Fource Black & White
		;
		xor	bx,bx
		call	check_vsync_mcga
		mov	si,offset thai_bw_PEL
		call	load_pal_color	
		mov	cs:conv_attr_flag,ON	;turn on convert attr flag
		jmp	init_thai_mcga_x

init_thai_mcga_2:
		test	ext_info,MONO_ANALOG_ATTACHED+SUMMING_ENABLE
		jz	init_thai_mcga_2b	;color pal

init_thai_mcga_2a:
		;
		;	Load palette color for Monochrome Display
		;
		mov	si,offset thai_mono_PEL
		mov	cx,0010h	;16 register
		mov	bx,0000h	;start at reg 0
		call	check_vsync_mcga
		call	load_pal_mono
		mov	cs:conv_attr_flag,ON
		jmp	init_thai_mcga_x

init_thai_mcga_2b:
		;
		;	Load palette color for Thai Color Display
		;
		xor	bx,bx
		call	check_vsync_mcga
		mov	si,offset thai_color_PEL
		call	load_pal_color	

init_thai_mcga_x:
		pop	ds
		pop	bp
		ret

init_thai_mcga 	endp

;============================================================================
;
;	INIT_THAI_TEXT :- Initialize MCGA register to Thai text mode
;
init_thai_text_mcga 	proc	near

		assume	ds:bios_data
		call	init_thai_mcga	;set mode & font
		call	init_refresh

		;
		;	Get cursor mode
		;
		mov	bx,offset mcga_thai_text_parms.mcga_crtp_ctrl
		mov	ax,word ptr es:[bx].mcga_cur_start
		xchg	ah,al
		and	ah,NOT (20h)	;cut hide cursor bit

;		
; * correct bug when program read cursor size and save it
; so we use emulate cursor size
;		
		mov	ax,0607h	;standard color cursor size	
		mov	cursor_mode,ax

		;
		;	Set Mode Control register 
		;
		mov	bx,offset mcga_thai_text_parms
		mov	al,es:[bx].mcga_crtp_mode_ctrl
		mov	crt_mode_set,al

		;
		;	Set MCGA_BORDER
		;
		mov	al,es:[bx].mcga_crtp_border_ctrl
		mov	crt_palette,al

		call	dds_bios
		assume	ds:bios_data
		test	info,NOT_CLEAR_CRT	;check clear bit
		jnz	init_thai_text_mcga_x

		;
		;	Clear video screen
		;	
		call	clear_screen_thai
	
init_thai_text_mcga_x:
		ret

init_thai_text_mcga 	endp

;============================================================================
;
;	INIT_NORM_MCGA :- Initialize MCGA register to normal text mode
;
init_norm_mcga 	proc	near

		push	bp
		push	ds

		;
		;	Init screen to normal before load norm font
		;
		mov	ax,cs
		mov	es,ax
		assume	es:code
					;Skip over screen info. (+0007h)
		mov	bx,offset mcga_normal_parms.mcga_crtp_ctrl
		mov	cx,MCGA_REG_TOTAL	;count
		call	out_mcga

		mov	ax,1104h	;User defien character function
		mov	bl,0		;Select font 2 block (3)
		call	font_load_mcga

		mov	ax,1103h	;Select 512 char operation
		mov	bl,0
		call	set_block_mcga	
		;
		;	MCGA not support mask operation
		;	so it must be 0FFh
		;
		mov	ax,cs
		mov	es,ax
		assume	es:code
		mov	bx,offset mcga_normal_parms.mcga_crtp_pel_mask
		mov	al,es:[bx]
		mov	dx,MCGA_PEL_MASK
		out	dx,al

		;
		;	Set Mode Control register 
		;
		inc	bx
		mov	al,es:[bx]
		mov	dx,MCGA_MODE
		out	dx,al

		;
		;	Set MCGA_BORDER
		;
		inc	bx
		mov	al,es:[bx]
		mov	dx,MCGA_BORDER
		out	dx,al

		;
		;	Set Extened mode control
		;
		mov	dx,MCGA_EXTM
		inc	bx
		mov	al,es:[bx]
		out	dx,al

		;
		;	Check load palette
		;
		mov	ax,cs
		mov	es,ax
		assume	es:code

		call	dds_bios
		assume	ds:bios_data

		test	cs:mode_option_1,EMU_COLOR_PAL
		jnz	init_norm_mcga_2	;mono pal
		test	ext_info,MONO_ANALOG_ATTACHED+SUMMING_ENABLE
		jz	init_norm_mcga_2a	;color pal

init_norm_mcga_2:
		;
		;	Load palette color for Monochrome Display
		;
		mov	si,offset mcga_palette_mono
		mov	cx,0010h	;16 register
		mov	bx,0000h	;start at reg 0
		call	check_vsync_mcga
		call	load_pal_mono
		jmp	init_norm_mcga_x

init_norm_mcga_2a:
		;
		;	Load palette color for Color Display
		;
		mov	si,offset mcga_palette_color
		xor	bx,bx
		call	check_vsync_mcga
		call	load_pal_color	
		jmp	init_norm_mcga_x

init_norm_mcga_x:
		pop	ds
		pop	bp
		ret

init_norm_mcga 	endp


;============================================================================
;
;	ENABLE_CRT :- Enable normal crt mode
;
enable_crt	proc	near
		push	ds
		call	dds_bios
		assume	ds:bios_data

		push	ax
		mov	al,crt_mode_set
		or	al,8h
		mov	crt_mode_set,al
		mov	dx,MCGA_MODE
		out	dx,al
		pop	ax

		pop	ds
		ret

enable_crt	endp

;============================================================================
;
;	DISABLE_CRT :- Disable crt mode	(make screen blank)
;
disable_crt	proc	near
		push	ds
		call	dds_bios
		assume	ds:bios_data

		push	ax
		mov	al,crt_mode_set
		and	al,0F7h			;Disable CRT
		mov	crt_mode_set,al
		mov	dx,MCGA_MODE
		out	dx,al
		pop	ax

		pop	ds
		ret

disable_crt	endp

;============================================================================
;
;	DOWN_LOAD :- Down Load video font
;
;	input:	BL = Block to load
;		SI = Page select 
;		     00 = selcet video page 0
;		     01 = selcet video page 1
;
down_load 	proc	near

		push	ax
		push	dx
		call	dds_bios
		assume	ds:bios_data
		mov	dx,addr_6845
		mov	ah,mcga_cg_xface	;Character generator reg.
		call	in_dx			;read
		and	al,7Fh			;Turn off loading bit
		mov	ah,mcga_cg_xface
		call	out_dx
		pop	dx
		pop	ax

		;
		;	Make character font pointer
		;
		mov	dx,addr_6845
		mov	ah,mcga_font_ptr      	;Character font pointer reg.
		or	bl,bl
		jnz	down_load_1
 
		;
		;	Block 0 use pointer 00
		;
		sub	al,al
		call	out_dx
		jmp	down_load_4

down_load_1:
		dec	bl
		jnz	down_load_2
		;
		;	Block 1 use pointer 10
		;
		mov	al,10h
		call	out_dx
		jmp	down_load_4

down_load_2:
		dec	bl
		jnz	down_load_3
		;
		;	Block 2 use pointer 20
		;
		mov	al,20h
		call	out_dx
		jmp	down_load_4

down_load_3:
		dec	bl
		jnz	down_load_x
		;
		;	Block 3 use pointer 30
		;
		mov	al,30h
		call	out_dx

down_load_4:	;
		;	Load 256 character
		;
		mov	al,255
		mov	ah,mcga_font_count 	;Number of char to load reg.
		call	out_dx

		mov	ah,mcga_cg_xface	;Character generator reg.		
		call	in_dx
		mov	ah,al			;Select load page 0,
		and	al,0CFh			;disable 512 font

		or	al,0C0h			;Start loading+Use full set

		;
		;	Select video font page
		;
		mov	bx,si
		mov	cl,5h
		shl	bl,cl
		or	al,bl
		mov	ah,12h
		call	out_dx

		;
		;	Wait until down load complete
		;
		xor	cx,cx
down_load_5:
		call	in_dx
		test	al,80h
		jz	down_load_6
		mov	ah,12h
		loop	down_load_5

down_load_6:
		jmp	down_load_x

down_load_ret:
		pop	cx
		pop	dx

down_load_x:
		ret

down_load	endp


;============================================================================
;
;	FONT_LOAD :- Load text font to video ram
;	
;	input:	AH = 0 - 4
;		AL = 0 - 14 
;		BL = Block to load
;		BH = Font size (byte)
;		CX = Count of char
;		DX = Start char offset
;		ES:BP = Font pointer
;
font_load_mcga	proc	near

		assume	ds:bios_data
		or	al,al		;AL = 0	user define
		jz	font_load_mcga_2	

		push	cs
		pop	es
		sub	dx,dx		;Start char offset = 0
		mov	cx,0100h	;Count of char     = 256 char
		cmp	al,2h		;AL = 2 select font 8x8
		jz	font_load_mcga_1	

		;
		;	AL = 4 select font 8x16
		;
		mov	bh,10h		;Other select font 8x16
		les	bp,dword ptr cs:[active_font8x16]
		jmp	font_load_mcga_2

font_load_mcga_1:
		;	AL = 2 select font 8x8
		;
		mov	bh,8h		
		les	bp,dword ptr cs:[active_font8x8]

font_load_mcga_2:
		;	Start font load
		;
		push	es 
		pop	ds
		push	dx		;keep offset
		mov	dx,VGA_SEG
		mov	es,dx
		pop	dx		;recall offset

		push	cx
		push	bx
		or	bl,bl		;Select block 0 ?
		jz	font_load_mcga_4

		;
		;	Make segment for each block
		;
		push	dx
		mov	dx,es		;make segment

font_load_mcga_3:
		add	dx,200h 	;para size
		dec	bl
		jnz	font_load_mcga_3
		mov	es,dx
		pop	dx	

font_load_mcga_4:
		;	Set up loop
		;
		mov	al,bh		;Keep font size	in AL
		sub	ah,ah

		push	dx
		shl	dx,1		;Start offset * 2
		mov	di,dx		;in make up segment
		mov	si,bx		;Save BH(size)

		mov	bx,bp		;pointer to font
		pop	dx		;recall offset
		cmp	cx,0000h	;count of char
		jnz	font_load_mcga_5
		jmp	down_load_ret	;exit

font_load_mcga_5:
		push	cx		;save count
		mov	cx,ax		;font size
		push	bx		;pointer to font
		push	di		;offset *2

font_load_mcga_6:
		mov	es:[di],dl	;DL = ASCII
		inc	di
		mov	dh,[bx]		;Font byte read
		mov	es:[di],dh
		inc	bx
		add	di,(200h-1)
		loop	font_load_mcga_6

		;
		;	If font size = 14, fill with 2 zero byte
		;
		cmp	al,14		;font size
		jnz	font_load_mcga_8
		mov	cx,0002h	;16-14

font_load_mcga_7:
		mov	es:[di],dl
		inc	di
		mov	es:[di],dh
		add	di,(200h-1)
		loop	font_load_mcga_7

font_load_mcga_8:
		pop	di		;offset *2
		add	di,0002h
		pop	bx		;pointer to font
		add	bx,ax		;add by size
		inc	dl		;next ASCII
		pop	cx		;count of char
		loop	font_load_mcga_5
		pop	bx		;bh=font size,bl=block
		pop	cx		;count of char
		ret

font_load_mcga	endp

;============================================================================
;
;	SET_BLOCK :- Load text font to video ram
;	
;	input:	BL = Block specify
;	
set_block_mcga	proc	near
		push	ds
		push	es

		xor	si,si
		and	bl,0Fh		;cut high bit
		mov	bh,bl
		shr	bh,1		;bh=for bit 3 one
		shr	bh,1
		and	bl,3h		;bl=for bit 3 zero
		push	bx
		cmp	bh,bl
		jnz	set_block_mcga_1
		pop	bx
		call	down_load
		jmp	set_block_mcga_x

set_block_mcga_1:
		call	down_load
		pop	bx
		mov	bl,bh
		mov	si,0001h
		call	down_load
		call	dds_bios
		assume	ds:bios_data
		mov	ah,12h		;Character generator reg.
		call	in_dx
		or	al,10h		;Enable 512 char set
		mov	ah,12h
		call	out_dx

set_block_mcga_x:
		pop	es
		pop	ds
		ret

set_block_mcga	endp

;============================================================================
;
;	SET_MODE :- Set CRT mode by value in AL
;
set_mode_mcga	proc	near

		push	bp		;Save BP for stack reference
		push	ds

		call	dds_bios
		assume	ds:bios_data
		push	ax
		and	al,80h		;Save clear bit
		and	info,7Fh
		or	info,al
		pop	ax		

		and	al,7Fh		;Cut clear bit
		push	ax
		mov	ax,equip_flag
		and	ax,0030h
		cmp	al,MONO_CRT
		pop	ax

		jz	set_mode_mcga_1	;Jump if it is monochrome display
		jmp	set_mode_mcga_4	;Jump if it is color display

set_mode_mcga_1:;
		;	Now set up Monochrome Display
		;
		mov	cs:ccrt_mode,MONOCHROME
		mov	crt_mode,MONOCHROME
		mov	dx,MDA_INDEX
		mov	addr_6845,dx
		mov	byte ptr rows,MAX_ROW-1
		mov	crt_mode_set,29h     
		mov	al,31h

		push	dx
		add	dx,4h		;point to mode register	
		out	dx,al
		pop	dx

		mov	bx,offset mcga_mono_parm
		mov	ax,cs:[bx+0Ah]	;Get cursor set
		xchg	ah,al
		mov	cursor_mode,ax
		xor	ah,ah
		mov	cx,10h		;16 register

set_mode_mcga_2:;
		;	Loop set CRT parameter for Monochrome display
		;
		mov	al,ah
		out	dx,al
		inc	dx
		inc	ah
		mov	al,cs:[bx]
		out	dx,al
		inc	bx
		dec	dx
		loop	set_mode_mcga_2

		;
		;	Clear screen if necessary
		;
		test	info,80h	;Check clear bit
		jnz	set_mode_mcga_3	; 0 = clear
		xor	di,di
		mov	crt_start,di
		mov	active_page,0
		mov	cx,0800h
		mov	ax,MDA_SEG	;Monochrome segment
		mov	es,ax
		mov	ax,0720h	;blank filled
		repz	stosw

set_mode_mcga_3:
		mov	dx,addr_6845
		add	dx,4h		;Enable display
		mov	al,crt_mode_set
		out	dx,al
		mov	crt_cols,MAX_COL
		mov	crt_len,1000h
		mov	cx,0008h
		mov	di,offset cursor_posn
		push	ds
		pop	es
		xor	ax,ax
		repz	stosw
		jmp	set_mode_mcga_x

mcga_mono_parm	label	byte
		db	61h,50h,52h,0Fh
		db	19h,06h,19h,19h
		db	02h,0Dh,0Bh,0Bh
		db	00h,00h,00h,00h

set_mode_mcga_4:;
		;	Now set up Color Display
		;
		;	Check valid CRT mod
		;
		cmp	al,COLOR_MODE_6
		jbe	set_mode_mcga_5
		cmp	al,COLOR_MODE_13
		jz	set_mode_mcga_5
		test	ext_info,USE_FONT_8X16
		jz	set_mode_mcga_4x
		cmp	al,COLOR_MODE_11
		jz	set_mode_mcga_5
set_mode_mcga_4x:
		jmp	set_mode_mcga_x		;exit

set_mode_mcga_5:;
		;	Select Graphic font pointer
		;
		call	dds_abs0
		assume	ds:abs0
		les	bx,dword ptr cs:[active_font8x8]
		cmp	al,COLOR_MODE_11
		jnz	set_mode_mcga_6
		les	bx,dword ptr cs:[active_font8x16]

set_mode_mcga_6:
		cli
		mov	word ptr [int43_ptr],bx
		mov	word ptr [int43_ptr+2],es
		sti

		call	dds_bios
		assume	ds:bios_data
		mov	cs:ccrt_mode,al
		mov	crt_mode,al
		call	disable_crt		;blank screen

		mov	dx,MCGA_INDEX
		mov	addr_6845,dx
		mov	crt_start,0000h
		mov	active_page,0
		mov	cx,0008h		;Clear cursor position
		mov	di,offset cursor_posn
		push	ds
		pop	es
		sub	ax,ax
		repz	stosw

		;
		;	Enable write to horz. and vert. register
		;
		call	enable_write

		;
		;	Get Alternate Video parameter
		;
		call	make_base_mcga		;Return ES:BX
						;CX = Bios offset
		mov	cs:current_crt_parm,cx
		mov	dx,addr_6845

		;
		;	Select emulate mode
		;
		test	ext_info,USE_FONT_8X16
		jz	set_mode_mcga_7
		cmp	crt_mode,COLOR_MODE_11
		jz	set_mode_mcga_7
		add	bx,L_BIAS		;(+0020h)

set_mode_mcga_7:;
		;	Read CRT parameter
		;
		mov	al,es:[bx]
		sub	ah,ah
		mov	crt_cols,ax
		mov	al,es:[bx+1h]
		mov	rows,al
		mov	al,es:[bx+2h]
		mov	points,ax
		mov	ax,es:[bx+3h]
		mov	crt_len,ax

		;
		;	Determine set thai or normal
		;
		cmp	crt_mode,COLOR_MODE_3	;Check text mode
		jne	set_mode_mcga_7a
		
		cmp	cs:init_thai_flag,THAI_VIDEO
		jne	set_mode_mcga_7a
		call	init_thai_text_mcga
		jmp	set_mode_mcga_20		;go to enable crt

set_mode_mcga_7a:
		call	init_mcga 	
		call	init_refresh		;also init

		;
		;	Load internal font
		;
		sub	bx,bx			;Select block 0	
		mov	ah,crt_mode		;
		cmp	ah,COLOR_MODE_3		;Load font for text mode only
		ja	set_mode_mcga_10
		test	ext_info,USE_FONT_8X16
		jnz	set_mode_mcga_8
		mov	al,2h			;Load 8x8 font
		jmp	set_mode_mcga_9

set_mode_mcga_8:
		mov	al,4h			;Load 8x16 font

set_mode_mcga_9:
		or	bl,bl
		mov	ah,al
		call	font_load_mcga
		call	down_load
		call	dds_bios
		assume	ds:bios_data

set_mode_mcga_10:
		call	clear_screen
		cmp	crt_mode,MONOCHROME
		ja	set_mode_mcga_11
		jz	set_mode_mcga_16
		cmp	crt_mode,COLOR_MODE_3
		jbe	set_mode_mcga_16	;go to check external text font 

set_mode_mcga_11:
		;	Check external graphic font 
		;
		les	bx,alt_tbl_ptr
		add	bx,000Ch	;point to graph	pointer
		les	bx,es:[bx]	
		mov	ax,es
		or	ax,bx
		jz	set_mode_mcga_15
		mov	si,0007h	;point to byte of mode

set_mode_mcga_12:
		mov	al,es:[bx+si]
		cmp	al,0ffh 	;end?
		jnz	set_mode_mcga_13
		jmp	set_mode_mcga_20	;go to enable crt

set_mode_mcga_13:
		cmp	al,crt_mode
		jz	set_mode_mcga_14
		inc	si
		jmp	set_mode_mcga_12

set_mode_mcga_14:
		;	Graphic font can be used in this CRT mode
		;
		cli
		mov	al,es:[bx]
		dec	al
		mov	rows,al
		mov	ax,es:[bx+1h]
		mov	points,ax
		mov	ax,es:[bx+3h]
		call	dds_abs0
		assume	ds:abs0

		mov	word ptr [int43_ptr],ax
		mov	ax,es:[bx+5h]
		mov	word ptr [int43_ptr]+2,ax
		sti

set_mode_mcga_15:
		jmp	set_mode_mcga_20	;go to enable crt	

set_mode_mcga_16:
		;	Check external text font pointer
		;
		call	dds_bios
		assume	ds:bios_data
		les	bx,alt_tbl_ptr
		add	bx,0008h	;pointer to alpha
		les	bx,es:[bx]	;aux. pointer
		mov	ax,es
		or	ax,bx
		jz	set_mode_mcga_20
		mov	si,000Bh	;byte of mode

set_mode_mcga_17:
		mov	al,es:[bx+si]
		cmp	al,0ffh		;end ?
		jz	set_mode_mcga_20
		cmp	al,crt_mode
		jz	set_mode_mcga_18
		inc	si
		jmp	set_mode_mcga_17

set_mode_mcga_18:
		;
		;	Text font can be used in this CRT mode
		;
		push	es
		push	bx

		mov	ah,es:[bx]	;byte per char
		mov	al,es:[bx+1h]	;block to load
		mov	cx,es:[bx+2h]	;no.of char
		mov	dx,es:[bx+4h]	;char offset
		mov	bp,es:[bx+6h]	;offset font
		mov	es,es:[bx+8h]	;segment font
		mov	bx,ax

		push	bx
		mov	ax,1110h	;user alpha load
		int	10h
		pop	bx

		cmp	bl,0		;block 0 ?
		jnz	set_mode_mcga_19
		call	set_block_mcga

set_mode_mcga_19:
		pop	bx
		pop	es
		mov	al,es:[bx+0Ah]	;max row
		cmp	al,0ffh 	;maximum
		jz	set_mode_mcga_20
		dec	al
		mov	rows,al

set_mode_mcga_20:
		call	disable_write	;make inhibit write to horz+vert reg.
		call	enable_crt

set_mode_mcga_x:;
		;	Exit from Set Mode 
		;
		mov	cs:init_thai_flag,NORMAL_VIDEO

		;
		;	Check Emulate tgaxface mode 8
		;
		test	cs:mode_option_2,EMTGA_MODE
		jz	set_mode_mcga_x1
		cmp	cs:video_handle,HANDLE_3
		jne	set_mode_mcga_x1

		call	dds_bios
		assume	ds:bios_data
		mov	crt_mode,THAI_MODE_8

set_mode_mcga_x1:
		pop	ds
		pop	bp
		ret

set_mode_mcga	endp

;============================================================================
;
;	SET_COLOR :- Set color palette register
;	
;	input:	BH = Palette color ID being set (1-127), for text mode
;		     color ID = 0 mean set border register
;		BL = Color value 
;
set_color_mcga	proc	near

		push	bp		;Save BP for stack reference
		push	ds
		call	dds_bios
		assume	ds:bios_data
		mov	dx,addr_6845
		add	dx,5h			;Point to border reg.
		mov	al,crt_palette

		;	
		;	Test for border id
		;
		or	bh,bh
		jnz	set_color_mcga_2
		and	al,0E0h			;Allow 32 color (5 bit)
		and	bl,1Fh
		or	al,bl

set_color_mcga_1:
		out	dx,al
		mov	crt_palette,al
		jmp	set_color_mcga_x

set_color_mcga_2:	;
		;	Set other palette
		;
		and	al,0DFh			;Select color set 0
		shr	bl,1
		jnb	set_color_mcga_1
		or	al,20h			;Select color set 1
		jmp	set_color_mcga_1

set_color_mcga_x:
		pop	ds
		pop	bp
		ret

set_color_mcga	endp


;============================================================================
;
;	SET_PALETTE :- Set palette register
;	not yet modify for save bp,ds
;	
set_palette_mcga	proc	near

		call	dds_bios
		assume	ds:bios_data
		mov	ah,al
		cmp	ah,10h
		jnb	set_palette_mcga_7
		or	ah,ah
		jnz	set_palette_mcga_2

		;
		;	AL = 0 Set individul palette
		;
		cmp	bx,0712h
		jnz	set_palette_mcga_1
		mov	dx,MCGA_PEL_MASK
		in	al,dx
		and	al,0F7h			;Cut bit 3
		out	dx,al
set_palette_mcga_1:
		jmp	set_palette_mcga_x

set_palette_mcga_2:
		cmp	ah,3h
		jnz	set_palette_mcga_6
		;
		;	AL = 3 toggle intensity/blink bit
		;
		mov	al,crt_mode_set
		or	bl,bl		;0 = enable intensity
		jnz	set_palette_mcga_3
		and	al,0DFh
		jmp	set_palette_mcga_4

set_palette_mcga_3:
		or	al,20h		;disable intensity
set_palette_mcga_4:
		mov	dx,MCGA_MODE
		cmp	addr_6845,MCGA_MODE
		jnz	set_palette_mcga_5
		mov	dl,0B8h		;for monochrome
set_palette_mcga_5:
		out	dx,al
		mov	crt_mode_set,al

set_palette_mcga_6:
		jmp	set_palette_mcga_x

set_palette_mcga_7:	;
		;	For AL > 10h
		;
		sub	ah,10h
		jnz	set_palette_mcga_8

		;
		;	AL = 10h Set individual color register
		;
		;	BX = Color register to set
		;	DH = red value
		;	CH = green value
		;	CL = blue value

		call	check_vsync_mcga
		mov	bp,word ptr ext_info
		and	bp,SUMMING_ENABLE
		call	write_single_pal	
		jmp	set_palette_mcga_x

set_palette_mcga_8:
		dec	ah
		jnz	set_palette_mcga_9	;???!!??

set_palette_mcga_9:
		dec	ah
		jnz	set_palette_mcga_16
		;
		;	AL = 12h Set Block  of color register
		;
		;	ES:DX = pointer to a table of color value
		;	BX    = first color register to set
		;	CX    = number of color registers to set
		;
		jcxz	set_palette_mcga_10
		mov	bp,word ptr ext_info
		and	bp,SUMMING_ENABLE
		mov	si,dx
		call	set_palette_mcga_11
set_palette_mcga_10:
		jmp	set_palette_mcga_x

set_palette_mcga_11	proc	near
		;
		;	This loop set color by 16 color per loop
		;
		cmp	cx,0010h
		ja	set_palette_mcga_12
		xor	ax,ax
		push	ax
		jmp	set_palette_mcga_13

set_palette_mcga_12:
		mov	ax,cx
		sub	ax,0010h
		mov	cx,0010h
		push	ax

set_palette_mcga_13:	call	check_vsync_mcga
set_palette_mcga_14:	push	cx
		mov	dh,es:[si]
		inc	si
		mov	cx,es:[si]
		xchg	ch,cl
		add	si,0002h
		call	write_single_pal
		inc	bx
		pop	cx
		loop	set_palette_mcga_14

		pop	ax
		or	ax,ax
		jz	set_palette_mcga_15
		mov	cx,ax
		jmp	set_palette_mcga_11

set_palette_mcga_15:
		ret

set_palette_mcga_11	endp

set_palette_mcga_16:
		dec	ah
		jnz	set_palette_mcga_17
		jmp	set_palette_mcga_31

set_palette_mcga_17:
		dec	ah
		jnz	set_palette_mcga_18
		jmp	set_palette_mcga_31

set_palette_mcga_18:
		dec	ah
		jnz	set_palette_mcga_19

		;
		;	AL = 15h Read individual color register
		;
		;	BX = Color register to set
		;	on return
		;	DH = red value
		;	CH = green value
		;	CL = blue value
		;
		call	check_vsync_mcga
		cli
		mov	dx,MCGA_PEL_READ
		mov	ax,bx
		out	dx,al
		add	dl,2h		;MCGA_PAL_DATA = 3c9
		in	al,dx		;read 3 byte
		and	al,3Fh
		mov	ah,al
		in	al,dx
		and	al,3Fh
		mov	ch,al
		in	al,dx
		and	al,3Fh
		mov	cl,al
		mov	dh,ah
		
		pop	bp
		push	bp
		mov	[bp].p_cx,cx
		mov	[bp].p_dh,dh
		jmp	set_palette_mcga_x

set_palette_mcga_19:
		dec	ah
		jnz	set_palette_mcga_20
		jmp	set_palette_mcga_31

set_palette_mcga_20:
		dec	ah
		jnz	set_palette_mcga_27
		;
		;	AL = 17h Read Block  of color register
		;
		;	ES:DX = pointer to a table of color value
		;	BX    = first color register to read
		;	CX    = number of color registers to read
		;
		jcxz	set_palette_mcga_21
		mov	ax,bx
		mov	bx,dx
		call	set_palette_mcga_22

set_palette_mcga_21:
		jmp	set_palette_mcga_x

set_palette_mcga_22	proc	near
		;
		;	This loop read color by 16 color per loop
		;
		cmp	cx,0010h
		ja	set_palette_mcga_23
		xor	bp,bp
		push	bp
		jmp	set_palette_mcga_24

set_palette_mcga_23:
		mov	bp,cx
		sub	bp,0010h
		mov	cx,0010h
		push	bp

set_palette_mcga_24:	call	check_vsync_mcga
set_palette_mcga_25:	push	cx
		push	bx
		mov	bx,ax
		call	read_single_pal
		pop	bx
		inc	ax
		mov	es:[bx],dh
		inc	bx
		mov	es:[bx],ch
		inc	bx
		mov	es:[bx],cl
		inc	bx
		pop	cx
		loop	set_palette_mcga_25

		pop	bp
		or	bp,bp
		jz	set_palette_mcga_26
		mov	cx,bp
		jmp	set_palette_mcga_22

set_palette_mcga_26:	ret

set_palette_mcga_22	endp

set_palette_mcga_27:
		dec	ah
		jnz	set_palette_mcga_28
		;
		;	AL = 18h Set PEL MASK register 
		;	(This function is undocumented in technical manual)
		;	BL    = Value to set PAL MASK
		;
		mov	ax,bx
		mov	dx,MCGA_PEL_MASK
		out	dx,al
		jmp	set_palette_mcga_31

set_palette_mcga_28:
		dec	ah
		jnz	set_palette_mcga_29
		;
		;	AL = 19h Read PEL MASK register 
		;	(This function is undocumented in technical manual)
		;	BL    = read value from PAL MASK
		;
		mov	dx,MCGA_PEL_MASK
		in	al,dx
		mov	[bp].p_bx,ax
		jmp	set_palette_mcga_x

set_palette_mcga_29:
		dec	ah
		jnz	set_palette_mcga_30
		jmp	set_palette_mcga_31

set_palette_mcga_30:
		dec	ah
		jnz	set_palette_mcga_31
		;
		;	AL = 1Bh Sum color value to gray shades
		;	BX = first color to sum
		;	CX = count of register to sum
		;
		call	set_palette_mcga_32
set_palette_mcga_31:
		jmp	set_palette_mcga_x

set_palette_mcga_32	proc	near
		push	dx

set_palette_mcga_33:
		cmp	cx,0008h
		ja	set_palette_mcga_34
		xor	ax,ax
		push	ax
		jmp	set_palette_mcga_35

set_palette_mcga_34:
		mov	ax,cx
		sub	ax,0008h
		mov	cx,0008h
		push	ax

set_palette_mcga_35:	call	check_vsync_mcga
set_palette_mcga_36:	push	cx
		push	bx
		call	read_single_pal
		mov	bp,0080h		;Not sunmming color
		call	write_single_pal
		pop	bx
		inc	bx
		pop	cx
		loop	set_palette_mcga_36

		pop	ax
		or	ax,ax
		jz	set_palette_mcga_37
		mov	cx,ax
		jmp	set_palette_mcga_33

set_palette_mcga_37:
		pop	dx
		ret

set_palette_mcga_32	endp

set_palette_mcga_x:
		ret

set_palette_mcga	endp

;============================================================================
;
;	CHAR_LOAD :- Character Generator load
;	
row_table	label	byte
		db	00h
		db	0Eh
		db	19h
		db	2Bh

char_load_mcga	proc	near

		push	bp
		push	ds
		call	dds_bios
		assume	ds:bios_data
		cmp	al,0	
		jnz	char_load_mcga_1

		;
		;	AL = 0 User alpha load
		;
		push	es
		pop	ds
		jmp	char_load_mcga_18

char_load_mcga_1:
		cmp	al,1h
		jnz	char_load_mcga_2
		;
		;	AL = 1 Reserved -> AL = 4 Load 8x16 font
		;
		add	al,3h
		jmp	char_load_mcga_18

char_load_mcga_2:
		cmp	al,2h
		jnz	char_load_mcga_3
		;
		;	AL = 2 Reserved -> Load 8x8 font
		;
		jmp	char_load_mcga_18

char_load_mcga_3:
		cmp	al,3h	
		jnz	char_load_mcga_4
		;
		;	AL = 3 Set block specifier
		;
		jmp	char_load_mcga_19

char_load_mcga_4:
		cmp	al,4h
		jnz	char_load_mcga_5
		;
		;	AL = 4 Load 8x16 font
		;
		jmp	char_load_mcga_18

char_load_mcga_5:
		cmp	al,10h
		jnz	char_load_mcga_6
		;
		;	AL = 10 Reserved -> AL = 0 User alpha load
		;
		push	es
		pop	ds
		jmp	char_load_mcga_9

char_load_mcga_6:
		cmp	al,11h
		jnz	char_load_mcga_7
		;
		;	AL = 11 Reserved -> AL = 4 Load 8x16 font
		;
		add	al,3h
		jmp	char_load_mcga_9

char_load_mcga_7:
		cmp	al,12h
		jnz	char_load_mcga_8
		;
		;	AL = 12 Reserved -> AL = 2 Load 8x8 font
		;
		jmp	char_load_mcga_9

char_load_mcga_8:
		cmp	al,14h
		jnz	char_load_mcga_10
		;
		;	AL = 14 Reserved -> AL = 4 Load 8x16 font
		;

char_load_mcga_9:
		sub	al,10h	     ;to char gen
		jmp	char_load_mcga_18

char_load_mcga_10:
		cmp	al,20h
		jnz	char_load_mcga_11
		;
		;	AL = 20 User graphic char font 8x8
		;
		jmp	char_load_mcga_20

char_load_mcga_11:
		cmp	al,21h
		jnz	char_load_mcga_12
		;
		;	AL = 20 User graphic char
		;
		jmp	char_load_mcga_21

char_load_mcga_12:
		cmp	al,22h
		jnz	char_load_mcga_13
		;
		;	AL = 22 Reserved -> AL = 24 Rom 8x16 font
		;
		jmp	char_load_mcga_21

char_load_mcga_13:
		cmp	al,23h
		jnz	char_load_mcga_14
		;
		;	AL = 23 Rom 8x8 font
		;
		jmp	char_load_mcga_21

char_load_mcga_14:
		cmp	al,24h
		jnz	char_load_mcga_15
		;
		;	AL = 24 Rom 8x16 font
		;
		jmp	char_load_mcga_21

char_load_mcga_15:
		cmp	al,25h
		jnz	char_load_mcga_16
		;
		;	AL = 25 Rom 8x16 font
		;
		jmp	char_load_mcga_21

char_load_mcga_16:
		cmp	al,30h	;get info
		jnz	char_load_mcga_17
		;
		;	AL = 30 Get information
		;
		jmp	char_load_mcga_29

char_load_mcga_17:
		jmp	char_load_mcga_x

char_load_mcga_18:
		;	Call Load font
		;
		push	bp
		mov	bp,[bp].p_bp	
		mov	ah,al
		call	font_load_mcga
		pop	bp
		jmp	char_load_mcga_x

char_load_mcga_19:
		call	set_block_mcga
		jmp	char_load_mcga_x

char_load_mcga_20:
		;	AL = 20 User graphic char font 8x8
		;
		call	dds_abs0
		assume	ds:abs0
		cli
		mov	ax,[bp].p_bp
		mov	word ptr [int1f_ptr],ax
		mov	ax,[bp].p_es
		mov	word ptr [int1f_ptr]+2,ax
		sti
		jmp	char_load_mcga_x

char_load_mcga_21:
		;	AL = 21 User graphic char
		;
		sub	al,20h
		push	dx
		sub	dx,dx		;segment 0
		mov	ds,dx
		pop	dx
		dec	al
		jz	char_load_mcga_24

		push	cs
		pop	es
		dec	al
		jz	char_load_mcga_23

		dec	al
		jnz	char_load_mcga_22

		;
		;	AL = 23 Rom 8x8 font
		;
		mov	cx,0008h
		les	di,dword ptr cs:[active_font8x8]
		jmp	char_load_mcga_24

char_load_mcga_22:
		dec	al
		jnz	char_load_mcga_28	;exit

		;
		;	AL = 24 Rom 8x16 font
		;
char_load_mcga_23:
		;
		;	AL = 22 Reserved -> AL = 24 Rom 8x16 font
		;
		mov	cx,0010h
		les	di,dword ptr cs:[active_font8x16]

char_load_mcga_24:
		;
		;	AL = 21 User graphic char
		;
		cli
		mov	word ptr [int43_ptr],di
		mov	word ptr [int43_ptr]+2,es
		sti
		call	dds_bios
		assume	ds:bios_data
		mov	points,cx
		mov	al,bl
		mov	bx,offset row_table
		or	al,al
		jnz	char_load_mcga_25
		mov	al,dl
		jmp	char_load_mcga_27

char_load_mcga_25:
		cmp	al,3h
		jbe	char_load_mcga_26
		mov	al,2h

char_load_mcga_26:
		xlat	cs:[bx]

char_load_mcga_27:
		dec	al
		mov	rows,al

char_load_mcga_28:
		jmp	char_load_mcga_x

char_load_mcga_29:
		;	AL = 30 Get information
		;
		cmp	bh,6h
		ja	char_load_mcga_28	;exit
		cmp	bh,5h
		jz	char_load_mcga_28	;exit
		mov	cx,points
		mov	[bp].p_cx,cx
		mov	dl,rows
		mov	[bp].p_dl,dl
		cmp	bh,1h
		ja	char_load_mcga_31

		;
		;	BH = 0 Return INT 1F pointer
		;
		call	dds_abs0
		assume	ds:abs0
		or	bh,bh
		jnz	char_load_mcga_30
		mov	ax,word ptr [int1f_ptr]
		mov	[bp].p_bp,ax
		mov	ax,word ptr [int1f_ptr]+2
		mov	[bp].p_es,ax
		jmp	char_load_mcga_x

char_load_mcga_30:
		;
		;	BH = 1 Return INT 43 pointer
		;
		mov	ax,word ptr [int43_ptr]
		mov	[bp].p_bp,ax
		mov	ax,word ptr [int43_ptr]+2
		mov	[bp].p_es,ax
		jmp	char_load_mcga_x

char_load_mcga_31:
		;
		;	BH = 2 Reserved if called BH -> 6
		;	BH = 3 Return Rom 8x8 font ptr
		;	BH = 4 Return Rom 8x16 font ptr
		;	BH = 6 Return Rom Alpha Alternate 8x16
		;
		cmp	bh,2
		jne	char_load_mcga_32
	     	mov	bh,6
char_load_mcga_32:
		sub	bh,2h
		mov	bl,bh
		sub	bh,bh
		shl	bx,1
		shl	bx,1
		add	bx,offset font_load_table
		mov	ax,cs:[bx]
		mov	[bp].p_bp,ax
		mov	ax,cs:[bx+2]
		mov	[bp].p_es,ax

char_load_mcga_x:
		pop	ds
		pop	bp
		ret

char_load_mcga	endp


;============================================================================
;
;	ALT_SELECT :- Alternate select
;	
alt_select_mcga	proc	near

		push	bp
		push	ds
		call	dds_bios
		assume	ds:bios_data
		cmp	bl,20h
		jb	alt_select_mcga_1
		jz	alt_select_mcga_2
		cmp	bl,31h	
		jz	alt_select_mcga_3
		cmp	bl,32h	
		jz	alt_select_mcga_5
		cmp	bl,33h	
		jz	alt_select_mcga_8
		cmp	bl,35h	
		jz	alt_select_mcga_12

alt_select_mcga_1:
		jmp	alt_select_mcga_11

alt_select_mcga_2: 
		;	BL = 20h Select alternate print screen routine
		;
		call	dds_abs0
		assume	ds:abs0
		cli
;		mov	word ptr [int05_ptr],offset L5DCE
;		mov	word ptr [int05_ptr]+2,cs
		sti
		jmp	alt_select_mcga_11

alt_select_mcga_3:
		;	BL = 31h Default palette loading
		;
		assume	ds:bios_data
		cmp	al,0
		jnz	alt_select_mcga_4
		;
		;	AL = 0 enable loading
		;
		and	ext_info,NOT DISABLE_LOAD_PAL
		jmp	alt_select_mcga_10

alt_select_mcga_4:
		cmp	al,1h
		jnz	alt_select_mcga_11
		;
		;	AL = 1 disable loading
		;
		or	ext_info,DISABLE_LOAD_PAL
		jmp	alt_select_mcga_10

alt_select_mcga_5:
		;	BL = Video
		;
		mov	ah,al
		mov	dx,0065h
		in	al,dx
		cmp	ah,0
		jnz	alt_select_mcga_6
		;
		;	AL = 0 enable video
		;
		or	al,4h
		jmp	alt_select_mcga_7

alt_select_mcga_6:
		;
		;	AL = 1 disable video
		;
		and	al,0FBh

alt_select_mcga_7:
		out	dx,al
		jmp	alt_select_mcga_10

alt_select_mcga_8:
		;	BL = 33h Summing to gray shades
		;
		cmp	al,0
		jnz	alt_select_mcga_9
		;
		;	AL = 0 enable summing
		;
		or	ext_info,SUMMING_ENABLE
		jmp	alt_select_mcga_10

alt_select_mcga_9:
		;
		;	AL = 1 disable summing
		;
		and	ext_info,NOT SUMMING_ENABLE

alt_select_mcga_10:
		mov	[bp].p_al,12h		;command complete

alt_select_mcga_11:
		jmp	alt_select_mcga_x

alt_select_mcga_12:
		;	BL = 35h Display switchs
		;
		;	AL = 00 Initial Feature video off
		;
		or	al,al
		jz	alt_select_mcga_11
		cmp	al,80h
		jnz	alt_select_mcga_13
		;
		;	AL = 80h ??
		;
		or	ext_info,40h
		jmp	alt_select_mcga_10

alt_select_mcga_13:
		test	ext_info,40h
		jz	alt_select_mcga_11

		cmp	al,1h
		jnz	alt_select_mcga_14
		;
		;	AL = 01 Initial System video on
		;
		call	out_65
		call	recall_crt_mode
		jmp	alt_select_mcga_10		;exit

alt_select_mcga_14:
		cmp	al,2h
		jnz	alt_select_mcga_15
		;
		;	AL = 02 Switch active video off
		;
		call	alt_select_mcga_16
		jmp	alt_select_mcga_10	  	;exit

alt_select_mcga_15:
		cmp	al,3h
		jnz	alt_select_mcga_11
		;
		;	AL = 03 Switch inactive video on
		;
		cli
		mov	bx,dx
		call	restore_bios_state_mcga
		call	out_65
		sti
		jmp	alt_select_mcga_10		;exit

alt_select_mcga_16:
		cli
		mov	bx,dx
		call	save_bios_state_mcga
		call	save_video_int
		mov	dx,0065h
		in	al,dx
		and	al,0FBh
		out	dx,al
		sti

alt_select_mcga_x:
		pop	ds
		pop	bp
		ret

alt_select_mcga	endp


;============================================================================
;
;	SAVE_VIDEO_INT : Save video interrupts and state buffer
;	
save_video_int	proc	near

		cli
		push	ds
		call	dds_abs0
		assume	ds:abs0
		les	bx,dword ptr [int42_ptr]
		mov	word ptr [int6d_ptr],bx
		mov	word ptr [int6d_ptr]+2,es
		mov	word ptr [int42_ptr],offset video_io
		mov	word ptr [int42_ptr]+2,cs
		pop	ds
		sti
		ret

save_video_int	endp


;============================================================================
;
;	RECALL_CRT_MODE : Recall color mode
;	
recall_crt_mode	proc	near

		call	dds_bios
		assume	ds:bios_data
		cli
		mov	word ptr [alt_tbl_ptr],offset save_tbl
		mov	word ptr [alt_tbl_ptr]+2,cs
		sti
		call	make_ext_info
		or	ext_info,40h
		mov	ax,0003h
		int	10h
		ret

recall_crt_mode	endp


;============================================================================
;
;	OUT_65 : CALL POS
;	
out_65	proc	near

		mov	dx,0065h
		in	al,dx
		or	al,4h
		out	dx,al
		ret

out_65	endp


;============================================================================
;
;	SAVE_STATE_BUFFER : Save current video interrupts and data to buffer
;	
save_bios_state_mcga	proc	near

		assume	ds:bios_data
		push	es
		mov	di,bx
		lea	si,crt_mode
		mov	cx,001eh
		repz	movsb
		lea	si,rows
		mov	cx,0007h
		repz	movsb
		cli
		lea	si,dword ptr [alt_tbl_ptr]
		call	move_dword
		lea	si,dword ptr [int05_ptr]
		call	move_dword
		lea	si,dword ptr [int1d_ptr]
		call	move_dword
		lea	si,dword ptr [int1f_ptr]
		call	move_dword
		lea	si,dword ptr [int43_ptr]
		call	move_dword
		pop	es
		sti
		ret

save_bios_state_mcga	endp


;============================================================================
;
;	RECALL_STATE_BUFFER : Recall current video data from buffer
;	
restore_bios_state_mcga	proc	near

		assume	ds:bios_data
		push	es
		mov	ax,ds
		push	es
		pop	ds
		mov	si,bx
		mov	es,ax
		lea	di,crt_mode
		mov	cx,001eh
		repz	movsb
		lea	di,rows
		mov	cx,0007h
		repz	movsb
		cli
		lea	di,dword ptr [alt_tbl_ptr]
		call	move_dword
		lea	di,dword ptr [int05_ptr]
		call	move_dword
		lea	di,dword ptr [int1d_ptr]
		call	move_dword
		lea	di,dword ptr [int1f_ptr]
		call	move_dword
		lea	di,dword ptr [int43_ptr]
		call	move_dword
		pop	es
		sti
		ret

restore_bios_state_mcga	endp

;============================================================================
;
;	Turn off cursor :- Turn off real cursor
;
;
turnoff_cursor_mcga	proc	near

		push	ax
		push	dx

		mov	dx,MCGA_INDEX
		mov	al,mcga_cur_start
		out	dx,al
		jmp	short $+2		;DELAY

		mov	dx,MCGA_DATA			
		in	al,dx
		jmp	short $+2		;DELAY
		
		or	al,20h			;Set hide cursor bit
		out	dx,al

		pop	dx
		pop	ax
		ret

turnoff_cursor_mcga	endp


;============================================================================
;
;	Turn off screen :- Turn off screen display
;
turnoff_screen_mcga	proc	near

		push	ax
		push	dx

		call	disable_crt

		pop	dx
		pop	ax
		ret

turnoff_screen_mcga	endp


;============================================================================
;
;	Turn on screen :- Turn on screen display
;
turnon_screen_mcga	proc	near

		push	ax
		push	dx

		call	enable_crt

		pop	dx
		pop	ax
		ret

turnon_screen_mcga	endp


;============================================================================
;
;	Get cursor position 
;
;	input  : none
;	output : DX = cursor position
;		 AX = real offset
;
get_real_cursor_posn_mcga	proc	near

		mov	dx,MCGA_INDEX
		mov	al,mcga_cur_pos_high
		out	dx,al
		jmp	short $+2		;DELAY

		mov	dx,MCGA_DATA
		in	al,dx			
		jmp	short $+2		;DELAY
		mov	ah,al

		mov	dx,MCGA_INDEX
		mov	al,mcga_cur_pos_low
		out	dx,al
		jmp	short $+2		;DELAY

		mov	dx,MCGA_DATA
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
		ret

get_real_cursor_posn_mcga	endp

;============================================================================
;
;	SET CURSOR POSITION :- Set cursor position in AX on screen
;
set_real_cursor_posn_mcga	proc	near		     

		assume	ds:bios_data
		call	position		;Call with AX = cursor	     
		mov	cx,ax		
		add	cx,crt_start	
		sar	cx,1			;/2 make real offset
		mov	ah,mcga_cur_pos_high	;= 0eh		
		call	out_cx		
		ret

set_real_cursor_posn_mcga	endp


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
set_cursor_posn_mcga	proc	near

		push	ax
		mov	ah,mcga_cur_pos_high
		call	out_cx@ah
		pop	ax
		ret				

set_cursor_posn_mcga	endp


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
set_cursor_type_mcga	proc	near

		push	ax
		mov	ah,mcga_cur_start
		call	out_cx@ah
		pop	ax
		ret				

set_cursor_type_mcga	endp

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
set_crt_start_mcga	proc	near

		push	ax
		mov	ah,mcga_crt_start_high				
		call	out_cx
		pop	ax
		ret				

set_crt_start_mcga	endp


;============================================================================
;
;	Select video parameter
;
;	If DH = 1 then select Thai video parameter else select
;	normal(English) video parameter.
;
;============================================================================
select_video_parms_mcga	proc	near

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
		je	select_video_parms_mcga_1	;yes

		;	
		;	select English parms.
		;
		les	bx,dword ptr [save_alt_tbl_ptr]
		les	bx,dword ptr es:[bx]	
		cmp	cs:video_band,IBM_ADAPTER
		je	select_video_parms_mcga_1

		mov	ax,cs
		mov	es,ax
		mov	bx,offset video_parms_mcga2
select_video_parms_mcga_1:
		mov	word ptr [video_parms_ptr],bx
		mov	word ptr [video_parms_ptr]+2,es

		pop	es
		pop	ds
		ret

select_video_parms_mcga	endp


;============================================================================
;
;	Select text display font
;
;	If DH = 1 then select Thai font else select English font
;
;============================================================================
select_font_mcga	proc	near

		push	ds
		push	ax

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		mov	alpha_font_size,16	;font high
		cmp	dh,1			;select Thai font ?
		je	select_font_mcga_1 	;yes

		;
		;	Select English font
		;
		mov	word ptr [alpha_font_tbl_ptr],0
		mov	word ptr [alpha_font_tbl_ptr]+2,0
	
		mov	ax,word ptr [save_font8x16]
		mov	word ptr [active_font8x16],ax
		mov	ax,word ptr [save_font8x16]+2
		mov	word ptr [active_font8x16]+2,ax

		jmp	select_font_mcga_x

select_font_mcga_1:
		;	Select Thai font
		;
		mov	word ptr [alpha_font_tbl_ptr],offset alpha_font_tbl
		mov	word ptr [alpha_font_tbl_ptr]+2,cs
	
		mov	word ptr [active_font8x16],offset font8x16_thai
		mov	word ptr [active_font8x16]+2,SEG font8x16_thai

		mov	word ptr [alpha_font_ptr],offset font8x16_thai
		mov	word ptr [alpha_font_ptr]+2,SEG font8x16_thai

select_font_mcga_x:
		;	Exit
		;
		mov	word ptr [active_font25_1],offset font25_thai_buf1
		mov	word ptr [active_font25_1]+2,SEG font25_thai_buf1

		mov	word ptr [active_font25_2],offset font25_thai_buf2
		mov	word ptr [active_font25_2]+2,SEG font25_thai_buf2

		pop	ax
		pop	ds
		ret

select_font_mcga	endp


;============================================================================
;
;	Change text display font
;
;	If DH = 1 then load Thai font else load english font
;
;============================================================================
change_font_mcga	proc	near

		push	bp
		push	ds

		;
		;	Select font by value in DH
		;
		call	select_font_mcga

		call	dds_bios
		assume	ds:bios_data

		mov	ax,1104h	;load rom 8 x 16
		mov	bl,0		;load font to ram block 0
		call	font_load_mcga
		mov	bl,0		;transfer font block 0 to adapter
		call	set_block_mcga

		pop	ds
		pop	bp
		ret

change_font_mcga	endp


;============================================================================
;
;	Change video mode
;
;	If DH = 1 then set Thai mode else set english mode
;
;============================================================================
change_video_mcga	proc	near
		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data

		cmp	dh,THAI_VIDEO
		je	change_video_mcga_1
		call	init_norm_screen_mcga
		jmp	change_video_mcga_x

change_video_mcga_1:
		call	init_thai_screen_mcga
change_video_mcga_x:

		pop	ds
		pop	bp
		ret

change_video_mcga	endp


;============================================================================
;
;	Change video page
;
;	If DH = 1 then set Thai mode else set english mode
;	AL = page number
;
;============================================================================
change_page_mcga	proc	near
		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data

		push	ax		;save page
		cmp	dh,THAI_VIDEO
		je	change_page_mcga_1

		;
		;	Set Normal mode
		;
		call	init_norm_screen_mcga
		pop	ax
		mov	active_page,al			
		mov	cx,crt_len			

		cbw					
		mov	bx,ax			;save page				
		mul	cx				
		mov	crt_start,ax			
		mov	cx,ax				
		sar	cx,1				
		call	set_crt_start_mcga

		shl	bx,1			;get cursor from page				
		mov	ax,cursor_posn[bx]		
		call	set_real_cursor_posn_mcga
		jmp	change_page_mcga_x

change_page_mcga_1:
		call	init_thai_screen_mcga
		pop	ax
		mov	active_page,al			
		mov	cx,crt_len			
		cbw					
		mov	bx,ax			;save page				
		mul	cx				
		mov	crt_start,ax			

		shl	bx,1			;get cursor from page				
		mov	ax,cursor_posn[bx]		
		call	set_real_cursor_posn_mcga

change_page_mcga_x:
		pop	ds
		pop	bp
		ret

change_page_mcga	endp

;============================================================================
;
;	Check text mode :- Check video mode weather or not text mode
;
;	input  : none
;	output : Zero flag set if it is text mode 80*25
;
check_text_mode_mcga	proc	near

		push	ax
		push	dx

		mov	dx,MCGA_INDEX
		mov	al,mcga_mode_ctrl
		out	dx,al
		jmp	short $+2		;DELAY

		mov	dx,MCGA_DATA
		in	al,dx
		
		and 	al,10001000b
		cmp	al,10001000b

		pop	dx
		pop	ax
		ret

check_text_mode_mcga	endp

;============================================================================
;
;	Init Normal Screen :- Set current video display to normal text mode
;	input  : none
;
init_norm_screen_mcga	proc	near

		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data

		call	disable_crt		;blank screen
		call	enable_write
		call	init_norm_mcga
		call	disable_write

		mov	cx,crt_start
		sar	cx,1				
		call	set_crt_start_mcga

		xor	bh,bh
		mov	bl,active_page
		shl	bx,1
		mov	ax,cursor_posn[bx]
		call	set_real_cursor_posn_mcga	;set real position in page

		mov	cx,cursor_mode
		call	set_cursor_type_mcga

		call	enable_crt
		pop	ds
		pop	bp
		ret

init_norm_screen_mcga	endp

;============================================================================
;
;	Init Thai Screen :- Set current video display to Thai text mode
;	input  : none
;
init_thai_screen_mcga	proc	near

		push	bp
		push	ds

		call	dds_bios
		assume	ds:bios_data

		call	disable_crt		;blank screen
		call	enable_write
		call	init_thai_mcga
		call	disable_write

		mov	cx,cursor_mode
		call	set_cursor_type_rf

		mov	dx,cursor_posn
		call	set_cursor_posn_rf

		test	cs:refresh_flag,SWAP_SCREEN
		jnz	init_thai_screen_mcga_x
		call	enable_crt

init_thai_screen_mcga_x:
		pop	ds
		pop	bp
		ret

init_thai_screen_mcga	endp


;============================================================================
;
;	Correct CRT start :- Set CRT start offset to thai 25 page
;	input  : none
;	All register saved
;
correct_crt_start_mcga	proc	near
		push	ax
		push	dx

		;
		;	Read before Set
		;
		mov	dx,MCGA_INDEX
		mov	al,mcga_crt_start_high
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		in	al,dx			
		jmp	short $+2		;DELAY
		dec	dx
		mov	ah,al

		mov	al,mcga_crt_start_low
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		in	al,dx			
		dec	dx
		cmp	ax,(CRT1_START_MCGA/2)
		je	ccr_mcga_x

		mov	al,mcga_crt_start_high
		out	dx,al
		jmp	short $+2

		inc	dx
		mov	al,HIGH (CRT1_START_MCGA/2)
		out	dx,al
		jmp	short $+2
		dec	dx

		mov	al,mcga_crt_start_low
		out	dx,al
		jmp	short $+2

		inc	dx
		mov	al,LOW (CRT1_START_MCGA/2)
		out	dx,al

ccr_mcga_x:
		pop	dx
		pop	ax
		ret		

correct_crt_start_mcga	endp

;============================================================================
;
;	INIT_THAI_GR_MCGA :- Initialize MCGA register to Thai Graphic mode
;
init_thai_gr_mcga	proc	near
		ret
init_thai_gr_mcga	endp

;============================================================================
;
;	Change screen mode
;
;	If DH = 1 then set Thai mode else set normal mode
;
;============================================================================
change_screen_mcga	proc	near
		ret
change_screen_mcga	endp

;============================================================================
;
;	ACER 1030 ALTERNATE VIDEO PARAMATER
;
;============================================================================
video_parms_mcga2	label	byte
;mcga_palette_color	label	byte
		db	00h,00h,00h	;00 Black
		db	00h,00h,2Ah	;01 Blue
		db	00h,2Ah,00h	;02 Green
		db	00h,2Ah,2Ah	;03 Cyan
		db	2Ah,00h,00h	;04 Red
		db	2Ah,00h,2Ah	;05 Magenta
		db	2Ah,15h,00h	;06 Brown
		db	2Ah,2Ah,2Ah	;07 White
		db	15h,15h,15h	;08 Gray
		db	15h,15h,3Fh	;09 Light blue
		db	15h,3Fh,15h	;0A Light green
		db	15h,3Fh,3Fh	;0B Light cyan
		db	3Fh,15h,15h	;0C Light red
		db	3Fh,15h,3Fh	;0D Light Magenta
		db	3Fh,3Fh,15h	;0E Light yellow
		db	3Fh,3Fh,3Fh	;0F Bight white

;mcga_crt_parms	label	byte
		;-----------------------
		; Color 0,1
		;-----------------------	
		db	28h,18h,08h	;Column,Row,Pels per Character
		dw	0800h		;Page Length
		db	00h,00h
;M1		=	$
		; CRT Controller Parameter
		db	37h, 27h, 2Fh, 34h,0FFh, 04h,0C7h,0E0h
		db	00h, 07h, 06h, 07h, 00h, 00h, 00h, 00h
		db	48h, 30h, 47h, 00h,0FFh
		db	0FFh		;Pel Mask register
		db	20h		;Mode Control register
		db	30h		;Border Control register
		db	01h		;Extended Mode Control register
;M2		=	$

		;-----------------------
		; Color 0,1 Emulated
		;-----------------------
		db	28h,18h,10h	;Column,Row,Pels per Character
		dw	0800h		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	30h, 27h, 2Ah, 26h,0B0h, 0Dh, 8Fh, 9Bh
		db	00h, 07h, 06h, 07h, 00h, 00h, 00h, 00h
		db	18h, 30h, 46h, 00h,0FFh
		db	0FFh		;Pel Mask register
		db	20h		;Mode Control register
		db	30h		;Border Control register
		db	00h		;Extended Mode Control register
;M3		=	$

		;-----------------------
		; Color 2,3
		;-----------------------
		db	50h,18h,08h	;Column,Row,Pels per Character
		dw	1000h		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	37h, 27h, 2Fh, 34h,0FFh, 04h,0C7h,0E0h
		db	00h, 07h, 06h, 07h, 00h, 00h, 00h, 00h
		db	48h, 30h, 47h, 00h,0FFh
		db	0FFh		;Pel Mask register
		db	21h		;Mode Control register
		db	30h		;Border Control register
		db	01h		;Extended Mode Control register
;mcga_normal_parms	label	byte
		;-----------------------
		; Color 2,3 Emulated (old value)  
		;-----------------------
		db	50h,18h,10h	;Column,Row,Pels per Character
		dw	1000h		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	30h, 27h, 2Ah, 26h,0B0h, 0Dh, 8Fh, 9Bh
		db	00h, 07h, 06h, 07h, 00h, 00h, 00h, 00h
		db	18h, 30h, 46h, 00h,0FFh
		db	0FFh		;Pel Mask register
		db	21h		;Mode Control register
		db	30h		;Border Control register
		db	00h		;Extended Mode Control register
		;-----------------------
		; Color 4,5 
		;-----------------------
		db	28h,18h,08h	;Column,Row,Pels per Character
		dw	4000h		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	37h, 27h, 2Fh, 34h,0FFh, 04h,0C7h,0E0h
		db	00h, 01h, 00h, 00h, 00h, 00h, 00h, 00h
		db	48h, 30h, 47h, 00h, 00h
		db	0FFh		;Pel Mask register
		db	02h		;Mode Control register
		db	30h		;Border Control register
		db	01h		;Extended Mode Control register

		;-----------------------
		; Color 4,5 Emulated
		;-----------------------
		db	28h,18h,10h	;Column,Row,Pels per Character
		dw	4000h		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	30h, 27h, 2Ah, 26h,0B0h, 0Dh, 8Fh, 9Bh
		db	00h, 01h, 00h, 00h, 00h, 00h, 00h, 00h
		db	18h, 30h, 46h, 00h, 00h
		db	0FFh		;Pel Mask register
		db	02h		;Mode Control register
		db	30h		;Border Control register
		db	00h		;Extended Mode Control register

		;-----------------------
		; Color 6 	 
		;-----------------------
		db	50h,18h,08h	;Column,Row,Pels per Character
		dw	4000h		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	37h, 27h, 2Fh, 34h,0FFh, 04h,0C7h,0E0h
		db	00h, 01h, 00h, 00h, 00h, 00h, 00h, 00h
		db	48h, 30h, 47h, 00h, 00h
		db	0FFh		;Pel Mask register
		db	10h		;Mode Control register
		db	3Fh		;Border Control register
		db	01h		;Extended Mode Control register

		;-----------------------
		; Color 6 Emulated
		;-----------------------
		db	50h,18h,10h	;Column,Row,Pels per Character
		dw	4000h		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	30h, 27h, 2Ah, 26h,0B0h, 0Dh, 8Fh, 9Bh
		db	00h, 01h, 00h, 00h, 00h, 00h, 00h, 00h
		db	18h, 30h, 46h, 00h, 00h
		db	0FFh		;Pel Mask register
		db	10h		;Mode Control register
		db	3Fh		;Border Control register
		db	00h		;Extended Mode Control register

;C11		=	$
		;-----------------------
		; Color  11
		;-----------------------
		db	50h,1Dh,10h	;Column,Row,Pels per Character
		dw	9800h		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	30h, 27h, 2Ah, 26h,0FFh, 0Ah,0DFh,0E9h
		db	00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
		db	12h, 30h, 04h, 00h, 00h
		db	0FFh		;Pel Mask register
		db	10h		;Mode Control register
		db	3Fh		;Border Control register
		db	00h		;Extended Mode Control register

;C13		=	$
		;-----------------------
		; Color  13
		;-----------------------
		db	28h,18h,08h	;Column,Row,Pels per Character
		dw	0FFFFh		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	37h, 27h, 2Fh, 34h,0FFh, 04h,0C7h,0E0h
		db	00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
		db	49h, 30h, 47h, 00h, 00h
		db	0FFh		;Pel Mask register
		db	00h		;Mode Control register
		db	30h		;Border Control register
		db	05h		;Extended Mode Control register

		;-----------------------
		; Color 13 Emulated 
		;-----------------------
		db	28h,18h,08h	;Column,Row,Pels per Character
		dw	0FFFFh		;Page Length
		db	00h,00h
		; CRT Controller Parameter
		db	30h, 27h, 2Ah, 26h,0B0h, 0Dh, 8Fh, 9Bh
		db	00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
		db	19h, 30h, 46h, 00h, 00h
		db	0FFh		;Pel Mask register
		db	00h		;Mode Control register
		db	30h		;Border Control register
		db	04h		;Extended Mode Control register

code		ends
		end

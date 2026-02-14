Title	V-TOSX.ASM --- dBASE III PLUS Thai OS (TOS) interface module
;============================================================================
;
;
;	Program : V-TOSX.ASM
;	Purpose : This module support Thai 25 lines mode function
;		  for Thai-dBASE III PLUS
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: ThaiSoft Co.,Ltd.
;	Start date	: Jan 3, 1990
;	Last update	:
;
;				
;	Tools		: MASM Version 5.1
;			: LINK Version 3.65
;
;
;	Compile Method	: MASM V-TOSX;
;
;============================================================================

include	tsm.inc			;common equates include file.
ifdef debug
include v-tosx.pub
endif

public	TOS_entry
public	mode_flag
public	tos_gate

extrn	write_thai		:NEAR
extrn	get_vc_offset		:NEAR
extrn	dds_bios		:NEAR
extrn	beep			:NEAR
extrn	backward_cursor		:NEAR

extrn	mark_cursor_clear	:NEAR
extrn	scroll_up_t25		:NEAR
extrn	scroll_down_t25		:NEAR
extrn	set_cursor_type_t25	:NEAR
extrn	set_cursor_posn_t25	:NEAR

extrn	vc1_seg			:WORD
extrn	vc2_seg			:WORD
extrn	thai_disp_seq_table	:BYTE
extrn	video_disp_table	:BYTE
extrn	thai_mode		:BYTE
extrn	thai_text_crt_mode	:BYTE

code		segment	para public 'code'
		assume	cs:code,ds:code
;==============================================================================
;
; 	TOS data area
;
tos_gate	db	0		;busy flag

;==============================================================================
;
;	Driver name table
;
sys_name	db	'TSM V1.30',0
vdo_name	db	0
kbd_name	db	0
prt_name	db	0
prt_install_msg	db	'printer driver V1.30',0

device_table	label	byte
sys_name_ptr	dd	sys_name
vdo_name_ptr	dd	vdo_name
kbd_name_ptr	dd	kbd_name
prt_name_ptr	dd	prt_name

;==============================================================================
;
;	Video data area
;
vdo_mode	db	1		;current video mode 
mode_flag	db	1		;mode has beeen changed
					;this flag will modify by tsm mode control
font_no		db	0		;current font no
font_type	db	01h		;current font type is Thai
disp_attr	db	0		;current attribute

;==============================================================================
;
;	Printer data area
;
;
pdrv_mode	db	0		;operation mode 00h = hook
					;		01h = interactive

pdrv_type	db	1		;device type    01h = parallel
					;		02h = serial

pdrv_port	dw	0		;port number (0,1,2...)
pdrv_row	dw	0		;current row (0 = top)
pdrv_col	dw	0		;current column (0 = begin line)

;==============================================================================
;
;	Character  data area
;

;
;	Graphic charcaters table
;
;for code-page# 437 (US)
;		     sp    t    b   tb    l   tl   bl   tbl   r   tr   br  tbr   lr  tlr  blr tblr null
;slblock	db 020h,0b3h,0b3h,0b3h,0c4h,0d9h,0bfh,0b4h,0c4h,0c0h,0dah,0c3h,0c4h,0c1h,0c2h,0c5h,0
;dbblock	db 020h,0bah,0bah,0bah,0cdh,0bch,0bbh,0b9h,0cdh,0c8h,0c9h,0cch,0cdh,0cah,0cbh,0ceh,0
;
;for test char
;		     sp    t    b   tb    l   tl   bl   tbl   r   tr   br  tbr   lr  tlr  blr tblr null
;slblock	db 020h, '|', '|', '|', '-', '+', '+', '|', '-', '+', '+', '|', '-', '|', '+', '+',0
;dbblock	db 020h,095h,095h,095h,096h,09bh,099h,09eh,096h,09ah,098h,09ch,096h,09fh,09dh,097h,0 
;
;for code-page SIC AT8708 character-set
;		     sp    t    b   tb    l   tl   bl   tbl   r   tr   br  tbr   lr  tlr  blr tblr null
slblock		db 020h,095h,095h,095h,096h,09bh,099h,09eh,096h,09ah,098h,09ch,096h,09fh,09dh,097h,0
dbblock		db 020h,095h,095h,095h,096h,09bh,099h,09eh,096h,09ah,098h,09ch,096h,09fh,09dh,097h,0 

graph_char_table	label	byte
slblock_ptr	dd	slblock
dbblock_ptr	dd	dbblock


subttl		TOS_entry
page
;==============================================================================
;
;	TOS (Thai OS Interface) is a set of Thai library functions for control
;	display, keyboard and printer.
;
;	calling format:
;
;		(AH) = TOS function
;			 00 - 2Fh  System set functions
;			 30 - 5Fh  Video set functions
;			 60 - 8Fh  Keyboard set functions
;			 90 - BFh  Printer set functions
;			 C0 - EFh  Character processing set functions
;			 F0 - FFh  Reserved
;	Other registers are call dependent
;
;==============================================================================
TOS_SYS_START	=	00h
TOS_VDO_START	=	30h
TOS_KBD_START	=	60h
TOS_PRT_START	=	90h
TOS_CHR_START	=	0C0h

TOS_SYS_table	label	word	
		dw	sys_get_drvname_tos	;00h
TOS_SYS_END	= ($ - offset TOS_SYS_table)/2 + TOS_SYS_START

TOS_VDO_table	label	word
		dw	vdo_get_mode_tos	;30h
		dw	vdo_set_mode_tos	;31h
		dw	vdo_get_font_tos	;32h
		dw	vdo_set_font_tos	;33h
		dw	vdo_get_datt_tos	;34h
		dw	vdo_set_datt_tos	;35h
		dw	vdo_get_cposn_tos	;36h
		dw	vdo_set_cposn_tos	;37h
		dw	vdo_get_ctype_tos	;38h
		dw	vdo_set_ctype_tos	;39h
		dw	vdo_read_char_tos	;3Ah
		dw	vdo_write_char_tos	;3Bh
		dw	vdo_write_str_tos	;3Ch
		dw	vdo_write_cstr_tos	;3Dh
		dw	vdo_write_grchar_tos	;3Eh
		dw	vdo_fill_char_tos	;3Fh
		dw	vdo_erase_box_tos	;40h
		dw	vdo_scroll_up_tos	;41h
		dw	vdo_scroll_down_tos	;42h
		dw	vdo_convert_color_tos	;43h
TOS_VDO_END	= ($ - offset TOS_VDO_table)/2 + TOS_VDO_START

TOS_KBD_table	label	word
		dw	kbd_get_stat_tos	;60h
		dw	kbd_set_stat_tos	;61h
		dw	kbd_get_mode_tos	;62h
		dw	kbd_set_mode_tos	;63h
		dw	kbd_get_stoke_tos	;64h
		dw	kbd_read_char_tos	;65h
TOS_KBD_END	= ($ - offset TOS_KBD_table)/2 + TOS_KBD_START

TOS_PRT_table	label	word
		dw	prt_get_mode_tos	;90h
		dw	prt_set_mode_tos	;91h
		dw	prt_open_drv_tos	;92h
		dw	prt_close_drv_tos	;93h
		dw	prt_get_pposn_tos	;94h
		dw	prt_set_pposn_tos	;95h
		dw	prt_port_stat_tos	;96h
		dw	prt_drv_stat_tos	;97h
		dw	prt_write_char_tos	;98h
TOS_PRT_END	= ($ - offset TOS_PRT_table)/2 + TOS_PRT_START

TOS_CHR_table	label	word
		dw	chr_get_grchar_tos	;0C0h
		dw	chr_wrap_str_tos	;0C1h
TOS_CHR_END	= ($ - offset TOS_CHR_table)/2 + TOS_CHR_START

;
TOS_entry	Proc	FAR
		;
		;	Now lets save the working registers on the user's
		;	stack for the moment until we can switch to the
		;	internal stack
		;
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

		inc	cs:[tos_gate]		;Set busy status
		call	dds_bios
		assume	ds:bios_data
		mov	ax,[bp].p_ax	       	;recall ax
		mov	al,ah
		xor	ah,ah

tos_entry_1:	;
		;	Decode the function call and dispatch it.
		;
		cmp	al,TOS_VDO_START
		jae	tos_entry_2
		cmp	al,TOS_SYS_END
		ja	tos_entry_x
;		sub	al,TOS_SYS_START
		mov	si,offset TOS_SYS_table
		jmp	tos_entry_go

tos_entry_2:	;
		cmp	al,TOS_KBD_START
		jae	tos_entry_3
		cmp	al,TOS_VDO_END
		ja	tos_entry_x
		sub	al,TOS_VDO_START
		mov	si,offset TOS_VDO_table
		jmp	tos_entry_go

tos_entry_3:	;
		cmp	al,TOS_PRT_START
		jae	tos_entry_4
		cmp	al,TOS_KBD_END
		ja	tos_entry_x
		sub	al,TOS_KBD_START
		mov	si,offset TOS_KBD_table
		jmp	tos_entry_go
tos_entry_4:	;
		cmp	al,TOS_CHR_START
		jae	tos_entry_5
		cmp	al,TOS_PRT_END
		ja	tos_entry_x
		sub	al,TOS_PRT_START
		mov	si,offset TOS_PRT_table
		jmp	tos_entry_go

tos_entry_5:	;
		cmp	al,TOS_CHR_END
		ja	tos_entry_x
		sub	al,TOS_CHR_START
		mov	si,offset TOS_CHR_table
;		jmp	tos_entry_go

tos_entry_go:	;
		shl	ax,1
		add	si,ax
		mov	ax,[bp].p_ax	       	;recall ax
		call	word ptr cs:[si]	;Go !

tos_entry_x:	;
		;	exit to caller
		;
		dec	cs:[tos_gate]		;Free status

		pop	bp
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		pop	ds
		pop	si
		pop	di
		pop	es
		ret
TOS_entry	Endp

;==============================================================================
;
;	GET DRIVER NAME
;
;	Return Thai system device driver name table and version
;
;	input	: (AL) = 00h
;
;	output	: (AL) = driver installed status
;			   00h  if driver or device not installed
;			   FFh  if driver or device installed
;		: (BX) = driver version number
;		: (ES:DI) = driver name table segment:offset
;
;==============================================================================
sys_get_drvname_tos	proc	near
		assume	ds:bios_data
		;
		;	Check printer driver installed
		;
		mov	dx,0			;first printer ID
gdn_1:
		cmp	dx,2			;last printer ID
		ja	gdn_2

		xor	ax,ax
		mov	es,ax			;Set ES = 0 for later checking.
		mov	ah,EXT_ID_FUNC
		push	bp
		push	dx
		int	PRINTER_INT
		pop	dx
		pop	bp
		inc	dx			;next printer ID
		mov	ax,es			;if No driver is active ES = same = 0
		or	ax,ax
		jz	gdn_1

		;	
		;	Set printer name
		;
		mov	word ptr cs:[prt_name_ptr],offset prt_install_msg
		mov	word ptr cs:[prt_name_ptr+2],cs

gdn_2:		;
		;	Return pointer to table name
		;
		mov	[bp].p_al,0FFh		;installed status
		mov	[bp].p_bx,VERSION_ID	;version ID
		mov	[bp].p_es,cs
		mov	[bp].p_di,offset device_table
		ret
sys_get_drvname_tos	endp


;==============================================================================
;
;	GET VIDEO MODE
;
;	Return current system mode
;
;	input	: none
;
;	output	: (AL) = return video mode
;			   00H if IBM normal mode
;			   01H if Thai mode
;		: (BL) = mode switch flag
;			   00h if current mode is the same as previous set
;			   01h if previous mode has been changed
;		: (BH) = crt mode used
;			   07h if monochrome
;			   03h if color
;			   12h if color
;
;==============================================================================
vdo_get_mode_tos	proc	near
		assume	ds:bios_data
		mov	al,cs:[vdo_mode]
		mov	[bp].p_al,al
		mov	al,cs:[mode_flag]
		mov	[bp].p_bl,al
		mov	al,cs:[thai_text_crt_mode]
		mov	[bp].p_bh,al
		ret
vdo_get_mode_tos	endp


;==============================================================================
;
;	SET VIDEO MODE
;
;	Set system video mode
;
;	input	: (AL) = mode select
;			   00H if IBM normal mode
;			   01H if Thai mode
;
;	output	: none
;
;==============================================================================
vdo_set_mode_tos	proc	near
		assume	ds:bios_data
svm_1:
		mov	cs:[vdo_mode],01h
		mov	dh,HANDLE_3		;select handle 
		mov	cx,0218h 	     	;save vcb+real cur+no thai status
		cmp	al,01h			;Is Thai mode?
		je	svm_2

		;
		;	Else IBM mode
		;
		mov	cs:[vdo_mode],00h
		mov	dh,HANDLE_0		;select handle 
		mov	cx,0h

svm_2:
	       	mov	ah,_TSM_MUX_NUM  
		mov	al,_V_VIDEO_HANDLE 
		mov	bh,_TVM_CHANNEL_NUM 
		mov	bl,_SET_VIDEO_HANDLE 
		mov	dl,cs:[thai_text_crt_mode]
		int	MULTIPLEXER_INT 

		mov	al,dl
		mov	ah,0
		int	VIDEO_INT
		mov	cs:[mode_flag],0	;reset mode flag
		ret
vdo_set_mode_tos	endp


;==============================================================================
;
;	GET CURRENT FONT
;
;	Return current system font number
;
;	input	: none
;
;	output	: (BH) = return font type
;			   00H if IBM charset font
;			   01H if Thai charset font
;		: (BL) = return current font number
;
;==============================================================================
vdo_get_font_tos	proc	near
		assume	ds:bios_data
		mov	bh,cs:[font_type];current font type
		mov	bl,cs:[font_no]	;current font number
		mov	[bp].p_al,al
		mov	[bp].p_bx,bx
		ret
vdo_get_font_tos	endp

;==============================================================================
;
;	SET CURRENT FONT
;
;	Return current system font number
;
;	input	: (AL) = font number
;
;	output	: (AL) = return code
;			   00H if font is not availble
;			   FFH if font is availble
;		: (BH) = return font type
;			   00H if IBM charset font
;			   01H if Thai charset font
;		: (BL) = return current font number
;
;==============================================================================
vdo_set_font_tos	proc	near
		assume	ds:bios_data
		cmp	al,0		;font system font?
		je	svf_1

;		
;		;** for test only ***
;		mov	cs:[font_no],al
;		mov	cs:[font_type],al
;		jmp	svf_1
;		;********************
;		
		;		
		;	No match Font
		;
		mov	al,00h		;font is not availble
		mov	bh,cs:[font_type];current font type
		mov	bl,cs:[font_no]	;current font number
		jmp	svf_x
		
svf_1:		;
		;	Font OK.
		;
		mov	al,0FFh		;font is availble
		mov	bh,cs:[font_type];current font type
		mov	bl,cs:[font_no]	;current font number
svf_x:
		mov	[bp].p_al,al
		mov	[bp].p_bx,bx
		ret
vdo_set_font_tos	endp


;==============================================================================
;
;	GET CURRENT DISPLAY ATTRIBUTE
;
;	Return current system display attribute
;
;	input	: none
;
;	output	: (AL) = return display attribute
;
;==============================================================================
vdo_get_datt_tos	proc	near
		assume	ds:bios_data
		mov	al,cs:[disp_attr]	;current attribute
		mov	[bp].p_al,al
		ret
vdo_get_datt_tos	endp


;==============================================================================
;
;	SET CURRENT DISPLAY ATTRIBUTE
;
;	Set system display attribute
;
;	input	: (AL) = display attribute
;
;	output	: none
;
;==============================================================================
vdo_set_datt_tos	proc	near
		assume	ds:bios_data
;
;		; Not available now
;		mov	cs:[disp_attr],al	;current attribute
;

		ret
vdo_set_datt_tos	endp

;==============================================================================
;
;	GET CURSOR POSITION
;
;	This procedure read current cursor position from bios data area
;	and also cursor mode set
;
;	input	: none
;
;	output	: (DX) = row, column of current cursor
;
;==============================================================================
vdo_get_cposn_tos	proc	near
		assume	ds:bios_data
		mov	ax,cursor_posn		;Get cursor position from BIOS
		mov	[bp].p_dx,ax		;Return cursor position
		ret
vdo_get_cposn_tos	endp


;==============================================================================
;
;	SET CURSOR POSITION
;
;	This procedure set position display of cursor on screen and save cursor
;	value in bios data area
;
;	input	: (DH) = cursor row <0-24>
;		: (DL) = cursor column <0-79>
;
;	output	: none
;
;==============================================================================
vdo_set_cposn_tos	proc	near
		assume	ds:bios_data
		mov	cursor_posn,dx		;Save cursor at page 0
		call	set_cursor_posn_t25
		ret
vdo_set_cposn_tos	endp


;==============================================================================
;
;	GET CURSOR TYPE
;
;	This procedure read current cursor type from bios data area
;	and also cursor mode set
;
;	input	: none
;
;	output	: (CX) = current cursor type
;		: (BX) = default cursor ON type
;		: (DX) = default cursor OFF type
;
;==============================================================================
vdo_get_ctype_tos	proc	near
		assume	ds:bios_data
		cmp	cs:[thai_text_crt_mode],MONOCHROME
		je	gct_1

		;
		;	Cursor type for color mode
		;
		mov	bx,0C0Dh		;cursor on type
		mov	dx,2000h		;cursor off type
		jmp	gct_x

gct_1:		;
		;	Cursor type for monochrome mode
		;
		mov	bx,0C0Dh		;cursor on type
		mov	dx,2000h		;cursor off type

gct_x:		;
		mov	cx,cursor_mode		;Get cursor position from BIOS
		mov	[bp].p_cx,cx		;Return cursor position
		mov	[bp].p_bx,bx		;Return cursor ON
		mov	[bp].p_dx,dx		;Return cursor OFF
		ret
vdo_get_ctype_tos	endp


;==============================================================================
;
;	SET CURSOR TYPE
;
;	This procedure set type display of cursor on screen and save cursor
;	value in bios data area
;
;	input	: (CH) = cursor value start line
;		: (CL) = cursor value stop  line
;
;	output	: none
;
;==============================================================================
vdo_set_ctype_tos	proc	near
		assume	ds:bios_data
		mov	cursor_mode,cx		;VALUE IN CX
		call	set_cursor_type_t25
		ret
vdo_set_ctype_tos	endp

;==============================================================================
;
;	READ CHARACTER
;
;	This procedure read Character and its Attribute at specify position
;
;	input	: (DX) = row, column to read
;
;	output	: (AL) = Character  at VC_1ST
;		: (AH) = Attribute  at VC_1ST
;		: (BL) = Character  at VC_2ND
;		: (BH) = Character  at VC_2ND+1
;
;==============================================================================
vdo_read_char_tos	proc	near
		assume	ds:bios_data
		call	get_vc_offset		;CONVERT TO OFFSET IN DX
		mov	ds,cs:vc1_seg		;LOAD VIRTUAL SCREEN RAM
		mov	ax,word ptr [di]	;GET CHAR + ATTRIBUTE AT VC_1ST
		mov	[bp].p_ax,ax		;RETURN TO CALLER

		mov	ds,cs:vc2_seg
		mov	ax,word ptr [di]	;GET CHAR + CHAR AT VC_2ND
		mov	[bp].p_bx,ax		;RETURN TO CALLER
		ret
vdo_read_char_tos 	endp


;==============================================================================
;
;	WRITE THAI CHARACTER (internal core used)
;
;	This procedure write Character on screens adjust display to 3 level
;	at current position
;
;	input	: (AL) = Character
;		: (AH) = Attribute
;		: (BX) = Current cursor offset
;		: (DI) = Offset to vc ram
;
;	output	: (AL) = cursor increment (0 or 1 column)
;
;==============================================================================
write_tos	proc	near
		;
		;	SAVE ALL ALTERED REGISTER
		;
		push	es
		push	ds
		push	di
		push	si
		push	dx
		push	cx
		push	bx
		push	ax

		mov	ds,cs:vc1_seg		;Set virtual screen 1 segment
		mov	es,cs:vc2_seg		;Set virtual screen 2 segment
		;
		; VC1_SEG:[DI]   = Character middle line
		; VC1_SEG:[DI+1] = Attribute middle line
		; VC2_SEG:[DI]   = Character ( Ñ Ô Õ Ö × Ø Ù Ú ç )
		; VC2_SEG:[DI+1] = Character ( è é ê ë ì í )
		;
		mov	dx,ax			;Save input char & attribute
		mov	cx,ax			;Dup in CX

		;
		;	Read character's sequence control value
		;
		mov	bx,offset thai_disp_seq_table
		xlat	cs:[bx]
			
		;
		;	Now character's sequence control value is in AL.
		;	if result of TEST is zero,then input character must
		;	be middle-line-level character.
		;
		test	al,CHAR_T01+CHAR_T02+CHAR_T03+CHAR_T04
		jnz	write_tos_0		;go to write vowel char

		;=========================================================
		;
		;	Now it must be middle-line-level character
		;
		mov	bx,ds:[di]		;Read previous char
						;erase so request to write
		mov	word ptr es:[di],0	;Clear virtual screen 2
		mov	word ptr ds:[di],dx	;Write char & attr
		call	write_thai		;write to screen
		mov	bl,1			;advance cusror
		jmp	write_tos_x

write_tos_0:	;
		;	Now make AH = char identify
		;
		mov	ah,al
		shr	ah,1
		shr	ah,1
		shr	ah,1
		shr	ah,1

		;
		;	if result of TEST is zero,then input character must
		;	be ( è é ê ë ì í ) character.
		;
		test	al,CHAR_T01
		jz	write_tos_2		;go to next check

write_tos_1:	;=========================================================
		;
		;	Now (CL) must be ( Ñ Ô Õ Ö × Ø Ù Ú ç )
		;	    (DH) is attribute
		;
		;	Remember! (CL) must be in ( Ñ Ô Õ Ö × Ø Ù Ú ç )
		;                 (CH) must be in ( è é ê ë ì í )
		;
		xor	ch,ch			;clear
		or	di,di			;Check offset
		jnz	write_tos_1a
		jmp	write_tos_4		;Jump if it is unable to

write_tos_1a:
		sub	di,2			;skip back one position
		cmp	word ptr es:[di],0	;check any vowels
		jz	write_tos_1b		;condition OK
		jmp	write_tos_3		;Wrong sequence vowel

write_tos_1b:	;
		;	Now we will make sequence check between middle char
		;	and input char.
		;
		mov	al,ds:[di]		;read middle char
		xlat	cs:[bx]

		and	al,ah
		jnz	write_tos_1c		;Jump if sequence is OK
		jmp	write_tos_3		;Wrong sequence vowel

write_tos_1c:	;
		mov	es:[di],cx
		call	write_thai		;write to screen
		mov	bl,0			;no advance cusror
		jmp	write_tos_x

write_tos_2:	;=========================================================
		;
		;	Now (CL) must be ( è é ê ë ì í )
		;	Remember! (CL) must be in ( Ñ Ô Õ Ö × Ø Ù Ú ç )
		;                 (CH) must be in ( è é ê ë ì í )
		;	
		mov	ch,cl			;Save input char to its byte
		xor	cl,cl
		or	di,di			;Check offset
		jnz	write_tos_2a
		jmp	write_tos_4		;Jump if it is unable to

write_tos_2a:
		sub	di,2			;skip back one position
		cmp	byte ptr es:[di+1],0	;check any vowels
		jz	write_tos_2b		;condition OK
		jmp	write_tos_3		;Wrong sequence vowel

write_tos_2b:	;
		;	Now we will make sequence check between middle char
		;	and input char.
		;
		mov	al,ds:[di]		;read middle char
		xlat	cs:[bx]

		and	al,ah
		jnz	write_tos_2c		;Jump if sequence is OK
		jmp	write_tos_3		;Wrong sequence vowel

write_tos_2c:	;
		;	Now we will make sequence check between previous vowel
		;	and input char.
		;
		mov	al,es:[di]		;read previous vowel char
		or	al,al			;has any vowel?
		jz	write_tos_2d		;no, so sequence OK
		xlat	cs:[bx]

		and	al,ah
		jnz	write_tos_2d		;Jump if sequence is OK
		jmp	write_tos_3		;Wrong sequence vowel

write_tos_2d:	;
		mov	es:[di+1],ch
		call	write_thai		;write to screen
		mov	bl,0			;advance cusror
		jmp	write_tos_x

write_tos_3:	;=========================================================
		;
		;	Handle wrong sequence vowel character
		;
		add	di,2
write_tos_4:
		mov	dl,SPACE
		mov	bx,ds:[di]		;Read previous char
						;erase so request to write
		mov	word ptr ds:[di],dx	;Write BLANK & attribute
		mov	word ptr es:[di],cx	;Write single vowel char
		call	write_thai		;write to screen
		mov	bl,1			;advance cusror

write_tos_x:	;
		;	Check cursor overwrite before exit
		;
		pop	ax
		mov	al,bl		;return cursor advance
		pop	bx
		cmp	di,bx
		jne	write_tos_x1
		call	mark_cursor_clear

write_tos_x1:	;
		pop	cx
		pop	dx
		pop	si
		pop	di
		pop	ds
		pop	es
		ret
write_tos	endp


;==============================================================================
;
;	WRITE A CHARACTER TO SCREEN
;
;	This procedure write the input Character at current position. Automatic
;	control cursor position movement.
;
;	input	: (AL) = character
;		: (BH) = attribute
;		: (DX) = cursor position
;
;	output	: (AL) = cursor increment
;			   00h  no movement
;			   01h  cursor advance
;			   FFh  cursor exceed end of screen
;		: (DX) = new cursor position
;
;==============================================================================
vdo_write_char_tos	proc	near
		assume	ds:bios_data
		cmp	al,SPACE		;Jmp if not CTRL-char
		jae	wvch_6			;For normal character

		;
		;	CHECK FOR SPECIAL CONTROL CHARACTER
		;
		cmp	al,BS			;IS IT A BACK SPACE ?
		je	wvch_1			;BACK SPACE

		cmp	al,CR			;IS IT A CARRIAGE RETURN ?
		je	wvch_2			;CARRIAGE RETURN

		cmp	al,LF			;IS IT A LINE FEED ?
		je	wvch_3			;LINE FEED

		cmp	al,BEL	 		;IS IT A BELL ?
		je	wvch_4			;BELL
		jmp	wvch_6			;unknown control char

wvch_1:		;
		;	HANDLE BACK SPACE
		;
		call	backward_cursor 	;Skip back 1 column
		mov	al,1			;Cursor move
		jmp	wvch_5			;Go set cursor position

wvch_2:		;
		;	HANDLE CARRIAGE RETURN
		;
		mov	dl,0			;Move to first column
		mov	al,1			;Cursor move
		jmp	wvch_5			;Go set cursor position

wvch_3:		;
		;	HANDLE LINE FEED
		;
		mov	al,1			;Cursor move
		inc	dh			;Skip 1 row
		cmp	dh,MAX_ROW		;Check for exceed screen row
		jb	wvch_5			;Go set cursor position
		mov	al,0FFh			;exceed end of screen
		jmp	wvch_x

wvch_4:		;
		;	HANDLE BELL
		;
		call	beep			;SOUND THE BELL
		mov	al,0			;no cursor move		
		jmp	wvch_x

wvch_5:		;
		;	Update cursor position only
		;
		mov	cursor_posn,dx
		push	ax
		call	set_cursor_posn_t25
		pop	ax
		jmp	wvch_x

wvch_6:		;
		;
		;	WRITE THE CHARACTER TO THE SCREEN
		;
		mov	ah,bh			;Keep attribute
		push	dx
		mov	dx,cursor_posn
		call	get_vc_offset		;Convert to offset in DI
		mov	bx,di			;Save cursor offset
		pop	dx
		call	get_vc_offset		;Convert to offset in DI

		call	write_tos		;Write thai character
		or	al,al			;skip ?
		jz	wvch_x

		inc	dl			;Skip column
		cmp	dl,MAX_COL		;Check for excess screen column
		jb	wvch_x			;Skip if ok

		mov	dl,0			;Set column to begin line
		inc	dh			;Skip row
		cmp	dh,MAX_ROW		;Check for excess screen row
		jb	wvch_x			;Skip if ok

		mov	al,0FFh			;exceed end of screen

wvch_x:		;
		;	Return cursor position
		;
		mov	[bp].p_al,al
		mov	[bp].p_dx,dx
		ret
vdo_write_char_tos	endp


;==============================================================================
;
;	WRITE A STRING TO SCREEN (termiante with count bytes)
;
;	This procedure write the input string at the specify position.
;	No control character allowed in string.
;
;	input	: (BH) = attribute
;		: (CX) = count
;		: (DX) = cursor position
;		: (ES:SI) = string pointer terminate with NULL
;
;	output	: (AL) = cursor increment
;			   00h  no movement
;			   01h  cursor advance
;			   FFh  cursor exceed end of screen
;		: (DX) = new cursor position
;
;==============================================================================
vdo_write_str_tos	proc	near
		assume	ds:bios_data
		mov	ah,bh			;Keep character attribute
		;
		;	Find current position offset
		;
		push	dx
		mov	dx,cursor_posn
		call	get_vc_offset		;Convert to offset in DI
		mov	bx,di			;Save cursor offset
		pop	dx
		call	get_vc_offset		;Convert to offset in DI

		push	di			;Save start write offset
		mov	si,[bp].p_si
		jcxz	wvst_3			;always check count

wvst_1:		;
		;	Loop write string
		;
		mov	al,es:[si]		;Fetch character
		inc	si
		call	write_tos		;Write thai character
		or	al,al			;skip ?
		jz	wvst_2

		add	di,2
		inc	dl			;Skip column
		cmp	dl,MAX_COL		;Check for excess screen column
		jb	wvst_2			;Skip if ok

		mov	dl,0			;Set column to begin line
		inc	dh			;Skip row
		cmp	dh,MAX_ROW		;Check for excess screen row
		jb	wvst_2			;Skip if ok

		pop	si			;discard start write position
		mov	al,0FFh			;exceed end of screen
		jmp	wvst_x

wvst_2:		;
		loop	wvst_1

wvst_3:		;
		;	Return cursor movement status
		;
		mov	al,1			;cursor	advance
		pop	si			;recall start write position
		cmp	si,di			;compare to last write positon
		jne	wvst_x
		xor	al,al			;if not skip		

wvst_x:		;
		;	Return cursor position
		;
		mov	[bp].p_al,al
		mov	[bp].p_dx,dx
		ret
vdo_write_str_tos	endp


;==============================================================================
;
;	WRITE A 'C' STRING TO SCREEN (terminate by null character)
;
;	This procedure write the input string at the specify position.
;	No control character allowed in string.
;
;	input	: (BH) = attribute
;		: (DX) = cursor position
;		: (ES:SI) = string pointer terminate with NULL
;
;	output	: (AL) = cursor increment
;			   00h  no movement
;			   01h  cursor advance
;			   FFh  cursor exceed end of screen
;		: (DX) = new cursor position
;
;==============================================================================
vdo_write_cstr_tos	proc	near
		assume	ds:bios_data
;
;		;** for test only ***
;		cmp	cs:[font_no],0
;		jz	x_1
;		mov	bh,70h
;		jmp	x_x
;x_1:
;		cmp	cs:[disp_attr],0
;		jz	x_x
;		mov	bh,71h
;x_x:
;		;********************

		mov	ah,bh			;Keep character attribute
		;
		;	Find current position offset
		;
		push	dx
		mov	dx,cursor_posn
		call	get_vc_offset		;Convert to offset in DI
		mov	bx,di			;Save cursor offset
		pop	dx
		call	get_vc_offset		;Convert to offset in DI

		push	di			;Save start write offset
		mov	si,[bp].p_si

wvcs_1:		;
		;	Loop write string
		;
		mov	al,es:[si]		;Fetch character
		inc	si
		or	al,al
		jz	wvcs_2			;exit loop

		call	write_tos		;Write thai character
		or	al,al			;skip ?
		jz	wvcs_1

		add	di,2
		inc	dl			;Skip column
		cmp	dl,MAX_COL		;Check for excess screen column
		jb	wvcs_1			;Skip if ok

		mov	dl,0			;Set column to begin line
		inc	dh			;Skip row
		cmp	dh,MAX_ROW		;Check for excess screen row
		jb	wvcs_1			;Skip if ok

		pop	si			;discard start write position
		mov	al,0FFh			;exceed end of screen
		jmp	wvcs_x

wvcs_2:		;
		;	Return cursor movement status
		;
		mov	al,1			;cursor	advance
		pop	si			;recall start write position
		cmp	si,di			;compare to last write positon
		jne	wvcs_x
		xor	al,al			;if not skip		
wvcs_x:		;
		;	Return cursor position
		;
		mov	[bp].p_al,al
		mov	[bp].p_dx,dx
		ret
vdo_write_cstr_tos	endp


;==============================================================================
;
;	WRITE GRAPHIC CHARACTER
;
;	This procedure write graphic charcater at the specify position.
;
;	input	: (AL) = character
;		: (BH) = attribute
;		: (BL) = line graphic type
;			   00h single line
;			   01h double line
;		: (CX) = count
;		: (DX) = cursor position
;
;	output	: (AL) = cursor increment
;			   00h  no movement
;			   01h  cursor advance
;			   FFh  cursor exceed end of screen
;		: (DX) = new cursor position
;
;==============================================================================
vdo_write_grchar_tos	proc	near
		assume	ds:bios_data
;		;** for test only ***
;		cmp	bl,1			;check double line
;		jne	wvxx_x
;		jne	wvxx_x
;		mov	al,20h			;use reverse boxes
;		mov	bh,70h
;wvxx_x:
;		;********************
;		
		or	cx,cx
		jnz	wvgc_0
		xor	al,al			;no cursor move
		jmp	wvgc_x
		
wvgc_0:		;
		;	Setup fill register
		;
		mov	si,cursor_posn		;Keep current cursor
		push	ds
		push	es

		mov	ah,bh			;Keep attribute
		call	get_vc_offset		;Convert to offset in DI
		mov	ds,cs:vc1_seg		;Set virtual screen 1 segment
		mov	es,cs:vc2_seg		;Set virtual screen 2 segment

wvgc_1:		;
		;
		;	WRITE GRAPHIC CHARACTER TO THE SCREEN
		;	* note : now we don't check for graphic type in BL
		;
		mov	bx,ds:[di]		;Read previous char
		mov	word ptr es:[di],0	;Clear virtual screen 2
		mov	word ptr ds:[di],ax	;Write char & attr

		push	ax
		push	cx
		push	dx
		push	di
		push	si
		push	es
		push	ds
		call	write_thai		;write to screen
		pop	ds
		pop	es
		pop	si
		pop	di
		pop	dx
		pop	cx
		pop	ax

		cmp	dx,si			;Is cursor overwrite?
		jne	wvgc_1a			;no
		call	mark_cursor_clear

wvgc_1a:	;
		add	di,2
		inc	dl			;Skip column
		cmp	dl,MAX_COL		;Check for excess screen column
		jb	wvgc_2			;Skip if ok

		mov	dl,0			;Set column to begin line
		inc	dh			;Skip row
		cmp	dh,MAX_ROW		;Check for excess screen row
		jb	wvgc_2			;Skip if ok

		mov	al,0FFh			;exceed end of screen
		jmp	wvgc_3

wvgc_2:		;
		loop	wvgc_1
		mov	al,1			;indecate cursor move

wvgc_3:		;
		pop	es
		pop	ds

wvgc_x:		;
		;	Return cursor position
		;
		mov	[bp].p_al,al
		mov	[bp].p_dx,dx
		ret
vdo_write_grchar_tos	endp


;==============================================================================
;
;	FILL CHARACTER
;
;	This procedure fill the input Character at the specify position.
;
;	input	: (AL) = character
;		: (BH) = attribute
;		: (CX) = count
;		: (DX) = cursor position
;
;	output	: (AL) = cursor increment
;			   00h  no movement
;			   01h  cursor advance
;			   FFh  cursor exceed end of screen
;		: (DX) = new cursor position
;
;==============================================================================
vdo_fill_char_tos	proc	near
		assume	ds:bios_data
		or	cx,cx
		jnz	fvch_0
		xor	al,al			;no cursor move
		jmp	fvch_x
		
fvch_0:		;
		;	Setup fill register
		;
		mov	si,cursor_posn		;Keep current cursor
		push	ds
		push	es

		mov	ah,bh			;Keep attribute
		call	get_vc_offset		;Convert to offset in DI
		mov	ds,cs:vc1_seg		;Set virtual screen 1 segment
		mov	es,cs:vc2_seg		;Set virtual screen 2 segment

fvch_1:		;
		;
		;	FILL THE CHARACTER TO THE SCREEN
		;
		mov	bx,ds:[di]		;Read previous char
		mov	word ptr es:[di],0	;Clear virtual screen 2
		mov	word ptr ds:[di],ax	;Write char & attr

		push	ax
		push	cx
		push	dx
		push	di
		push	si
		push	es
		push	ds
		call	write_thai		;write to screen
		pop	ds
		pop	es
		pop	si
		pop	di
		pop	dx
		pop	cx
		pop	ax

		cmp	dx,si			;Is cursor overwrite?
		jne	fvch_1a			;no
		call	mark_cursor_clear

fvch_1a:	;
		add	di,2
		inc	dl			;Skip column
		cmp	dl,MAX_COL		;Check for excess screen column
		jb	fvch_2			;Skip if ok

		mov	dl,0			;Set column to begin line
		inc	dh			;Skip row
		cmp	dh,MAX_ROW		;Check for excess screen row
		jb	fvch_2			;Skip if ok

		mov	al,0FFh			;exceed end of screen
		jmp	fvch_3

fvch_2:		;
		loop	fvch_1
		mov	al,1			;indecate cursor move

fvch_3:		;
		pop	es
		pop	ds

fvch_x:		;
		;	Return cursor position
		;
		mov	[bp].p_al,al
		mov	[bp].p_dx,dx
		ret
vdo_fill_char_tos	endp


;==============================================================================
;
;	ERASE SCREEN WINDOW
;
;	This procedure clear area of screen by specific row ,column
;	and fill blank line with given attribute
;
;	input	: (BH) = fill value for blank line
;		: (CX) = upper left
;		: (DX) = lower right
;
;	output	: none
;
;==============================================================================
vdo_erase_box_tos	proc	near
		assume	ds:bios_data
		mov	[bp].p_al,0		;Blank Area
		call	scroll_up_t25
		ret
vdo_erase_box_tos	endp


;==============================================================================
;
;	SCROLL SCREEN UP
;
;	This procedure scroll rows of screen up by specific row ,column
;	and fill blank line with given attribute
;
;	input	: (AL) = # of row to scroll (al = 0 means blank window)
;		: (BH) = fill value for blank line
;		: (CX) = upper left
;		: (DX) = lower right
;
;	output	: none
;
;==============================================================================
vdo_scroll_up_tos	proc	near
		assume	ds:bios_data
		call	scroll_up_t25
		ret
vdo_scroll_up_tos	endp


;==============================================================================
;
;	SCROLL SCREEN DOWN
;
;	This procedure scroll rows of screen down by specific row ,column
;	and fill blank line with given attribute
;
;	input	: (AL) = # of row to scroll (al = 0 means blank window)
;		: (BH) = fill value for blank line
;		: (CX) = upper left
;		: (DX) = lower right
;
;	output	: none
;
;==============================================================================
vdo_scroll_down_tos	proc	near
		assume	ds:bios_data
		call	scroll_down_t25
		ret
vdo_scroll_down_tos	endp

		
;==============================================================================
;
;	CONVERT VIDEO COLOR
;
;	Select video color attribute
;
;	input	: (BX) = display attribute
;
;	output	: (AL) = video attribute
;
;==============================================================================

; for monochrome only
STDCLR		equ	0001H		; Default standard attribute  ***
ENHCLR		equ	0201H		; Default enhanced attribute  ***
GLBCLR		equ	0000H		; Default global attribute    ***

CLRINTEN	equ	0100H		; High intensity	      ***		
CLRREV		equ	0200H		; Reverse video	(mono only)   ***
CLRUL		equ	0400H		; Underline (mono only)	      ***
CLRBLINK	equ	0800H		; Blink			      ***
CLRBLANK	equ	1000H		; Blank			      ***
CLRRESET	equ	2000H		; Reset			      ***
CLRBINTEN	equ	1000H		; Border intensity	      ***

SETINTEN	equ	08H		; Set High intensity	      ***		
SETUL		equ	01H		; Set Underline		      ***
SETBLINK	equ	80H		; Set Blink		      ***

vdo_convert_color_tos	proc	near
		assume	ds:bios_data
		cmp	cs:[thai_text_crt_mode],MONOCHROME
		je	convert_4		;else mono

		;
		;	Handle for Color
		;
		xor	al,al			;Keep output in (AL)
		test	bh,HIGH CLRINTEN	;Test if bright mode (01)
		jz	convert_1
		or	al,SETINTEN		;Set bright attribute
convert_1:
		test	bh,HIGH CLRBLINK	;Test if blink mode (08)
		jz	convert_2
		or	al,SETBLINK		;Set blink attribute
convert_2:
		test	bh,HIGH CLRBLANK	;Test if blank mode (10)
		jnz	convert_x		;Quit if true
convert_3:
		and	bl,77H			;get fg/bg colors
		or	al,bl			;Add intensity or blink
		jmp	convert_x		;Exit

convert_4:	;
		;	Handle for Monochrome
		;
		xor	al,al			;Keep output in (AL)
		test	bh,HIGH CLRINTEN	;Test if bright mode (01)
		jz	convert_5
		or	al,SETINTEN		;Set bright attribute
convert_5:
		test	bh,HIGH CLRBLINK	;Test if blink mode (08)
		jz	convert_6
		or	al,SETBLINK		;Set blink attribute
convert_6:
		test	bh,HIGH CLRBLANK	;Test if blank mode (10)
		jnz	convert_x		;Quit if true

		test	bh,HIGH CLRUL		;Test if underline mode (04)
		jz	convert_7
		or	al,SETUL		;Set underline mode
convert_7:
		test	bh,HIGH CLRREV		;Test if reverse mode (02)
		jz	convert_8
		and	al,88H
		or	al,70H
		jmp	convert_x
convert_8:
		test	al,SETUL
		jnz	convert_x
		and	bl,7
		jz	convert_x
		or	al,7
;		jmp	convert_x
convert_x:
		mov	[bp].p_al,al
		ret
vdo_convert_color_tos	endp

;==============================================================================
;
;	GET KEYBOARD STATUS
;
;	Get current BIOS keyboard shift status
;
;	input	: none
;
;	output	: (AX) = current keyboard shift status
;
;==============================================================================
kbd_get_stat_tos	proc	near
		assume	ds:bios_data
		mov	ah,2		;get shift status
		int	KB_IO
		mov	[bp].p_ax,ax
		ret
kbd_get_stat_tos	endp


;==============================================================================
;
;	SET KEYBOARD STATUS
;
;	Set current BIOS keyboard status
;
;	input	: (AL) = keyboard status
;
;	output	: none
;
;==============================================================================
kbd_set_stat_tos	proc	near
		assume	ds:bios_data
		mov	[kb_flag],al
		ret
kbd_set_stat_tos	endp


;==============================================================================
;
;	GET KEYBOARD MODE
;
;	Get current Thai keyboard mode
;
;	input	: none
;
;	output	: (AX) = current keyboard mode
;			   00h  English keyboard
;			   01h  Thai keyboard
;
;==============================================================================
kbd_get_mode_tos	proc	near
		assume	ds:bios_data
		mov	ax,1
		cmp	cs:[thai_mode],TRUE	;Is thai mode?
		jz	gkm_1
		mov	ax,0
gkm_1:
		mov	[bp].p_ax,ax
		ret
kbd_get_mode_tos	endp


;==============================================================================
;
;	SET KEYBOARD MODE
;
;	Set current Thai keyboard mode
;
;	input	: (AL) = keyboard mode
;			   00h  English keyboard
;			   01h  Thai keyboard
;
;	output	: none
;
;==============================================================================
kbd_set_mode_tos	proc	near
		assume	ds:bios_data
		mov	ah,TRUE
		cmp	al,1		;Set to thai mode?
		jz	skm_1
		mov	ah,FALSE
skm_1:
		mov	cs:[thai_mode],ah
		ret
kbd_set_mode_tos	endp


;==============================================================================
;
;	GET KEYSTOKES STATUS
;
;	Set current BIOS keystoke status
;
;	input	: none
;
;	output	: (AX) = current keystokr status
;			   00h  if no character waiting
;			   01h  if character waiting
;
;==============================================================================
kbd_get_stoke_tos	proc	near
		assume	ds:bios_data
		mov	ah,1		;get status
		int	KB_IO
		mov	ax,1		;if any character waiting
		jnz	gksk_1
		xor	ax,ax
gksk_1:
		mov	[bp].p_ax,ax
		ret
kbd_get_stoke_tos	endp


;==============================================================================
;
;	READ KEYBOARD CHARACTER
;
;	Return character and scan code from BIOS Keyboard bufffer
;
;	input	: none
;
;	output	: (AL) = TISI character code
;		: (AH) = Scan code
;
;==============================================================================
kbd_read_char_tos	proc	near
		assume	ds:bios_data
		mov	ah,0		;read character & scan code
		int	KB_IO
		mov	[bp].p_ax,ax
		ret
kbd_read_char_tos	endp


;==============================================================================
;
;	GET PRINTING DEVICE MODE
;
;	Get printing operation mode
;
;	input	: none
;
;	output	: (AX) = printing mode
;			   00h = hook vector mode (hook int 17h)
;			   01h = interactive mode (can query print position)
;
;	*Note*  deafult mode for dBASE III PLUS is hook mode
;
;==============================================================================
prt_get_mode_tos	proc	near
		assume	ds:bios_data
		mov	al,cs:[pdrv_mode]
		xor	ah,ah
		mov	[bp].p_ax,ax
		ret
prt_get_mode_tos	endp

;==============================================================================
;
;	SET PRINTING DEVICE MODE
;
;	Change printing operation mode
;
;	input	: (AL) = printing mode
;			   00h = hook vector mode (hook int 17h)
;			   01h = interactive mode (can query print position)
;
;	output	: none
;	*Note*  deafult mode for dBASE III PLUS is hook mode
;
;==============================================================================
prt_set_mode_tos	proc	near
		assume	ds:bios_data
;
;		*** Not support now ***
;
;		mov	cs:[pdrv_mode],al
;
		ret
prt_set_mode_tos	endp


;==============================================================================
;
;	OPEN PRINTING DEVICE
;
;	Initilize printing device before printing
;
;	input	: (AL) = printing device
;			   00h = default default
;			   01h = parallel printer
;			   02h = serial printer
;		: (DX) = printing port number
;
;	output	: (AL) = return code
;			   00h = open OK
;			   01h = open error
;			
;==============================================================================
prt_open_drv_tos	proc	near
		assume	ds:bios_data
		cmp	al,0			;default ?
		jne	popen_1

		;
		;	For default device
		;
		mov	cs:[pdrv_type],1	;parallel printer
		mov	cs:[pdrv_port],0	;parallel printer no. 1

popen_1:	;
		;	For Parallel printer
		;
		cmp	al,1			;parallel ?
		jne	popen_2

		mov	ah,2			;get printer status
		int	PRINTER_INT
		test	ah,29h			;any error ?
		jnz	popen_3			;error

		mov	cs:[pdrv_type],1	;parallel printer
		mov	cs:[pdrv_port],dx	;parallel printer no
		mov	al,0			;open OK.
		jmp	popen_x

popen_2:	;
		;	For Serial printer
		;

;		*** Not support now ***
;
;		mov	cs:[pdrv_type],2	;parallel printer
;		mov	cs:[pdrv_port],dx	;parallel printer no
;		mov	al,0			;open OK.
;		jmp	popen_x

popen_3:	;
		;	Open Error
		;
		mov	al,1			;return error

popen_x:	;
		xor	ah,ah
		mov	[bp].p_ax,ax
		ret
prt_open_drv_tos	endp


;==============================================================================
;
;	CLOSE PRINTING DEVICE
;
;	Close printing device after printing
;
;	input	: (AL) = printing device
;			   00h = default default
;			   01h = parallel printer
;			   02h = serial printer
;		: (DX) = printing port number
;
;	output	: (AL) = return code
;			   00h = close OK
;			   01h = close error
;			
;==============================================================================
prt_close_drv_tos	proc	near
		assume	ds:bios_data
;
;		*** Not support now ***
;
		mov	al,0			;close OK
		xor	ah,ah
		mov	[bp].p_ax,ax
		ret
prt_close_drv_tos	endp


;==============================================================================
;
;	GET PRINTING POSITION
;
;	Get current printing row and column
;
;	input	: none
;
;	output	: (CX) = printing row ( 0 = top )
;		: (DX) = printing column ( 0 = begin line )
;
;==============================================================================
prt_get_pposn_tos	proc	near
		assume	ds:bios_data
		mov	ax,cs:[pdrv_row]
		mov	[bp].p_cx,ax
		mov	ax,cs:[pdrv_col]
		mov	[bp].p_dx,ax
		ret
prt_get_pposn_tos	endp


;==============================================================================
;
;	SET PRINTING POSITION
;
;	Set current printing row and column
;
;	input	: (CX) = printing row ( 0 = top )
;		: (DX) = printing column ( 0 = begin line )
;
;	output	: none
;
;==============================================================================
prt_set_pposn_tos	proc	near
		assume	ds:bios_data
		mov	cs:[pdrv_row],cx
		mov	cs:[pdrv_col],dx
		ret
prt_set_pposn_tos	endp


;==============================================================================
;
;	GET PORT STATUS
;
;	Return port device status
;
;	input	: (AL) = printing device
;			   00h = default default
;			   01h = parallel printer
;			   02h = serial printer
;		: (DX) = printing port number
;
;	output	: (AX) = return code
;			
;	*note*  dBASE III PLUS single user expecting return value
;
;		for parallel printer
;		  AH = 02h mean port invalid
;		  AH = B0h or 30h mean valid port but no printer
;
;		for serial printer
;		  AX = 0300h mean port invalid
;		  AX = 6000h mean valid port but no printer
;
;==============================================================================
prt_port_stat_tos	proc	near
		assume	ds:bios_data
		cmp	al,2
		jae	postat_1

		;
		;	For Parallel printer
		;
		mov	ah,2			;get status
		int	PRINTER_INT
		jmp	postat_x

postat_1:	;
		;	For Serial printer
		;
		mov	ah,3			;get status
		int	14h
;		jmp	postat_x

postat_x:	;
		mov	[bp].p_ax,ax
		ret
prt_port_stat_tos	endp


;==============================================================================
;
;	GET PRINTER DRIVER STATUS
;
;	Return printer driver  status
;
;	input	: none
;
;	output	: (AX) = return code status
;			   bit 0 = 0  mean driver OK
;			         = 1  driver busy
;			(may be use for other information also) 
;			
;==============================================================================
prt_drv_stat_tos	proc	near
		assume	ds:bios_data
		mov	ax,0
		mov	[bp].p_ax,ax
		ret
prt_drv_stat_tos	endp


;==============================================================================
;
;	WRITE CHARACTER TO PRINTER
;
;	Send output to printing device
;
;	input	: (AL) = character
;
;	output	: (AX) = current printer status
;			   00h = print OK
;			   01h = print error
;		: (CX) = next printing row
;		: (DX) = next printing column
;
;==============================================================================
prt_write_char_tos	proc	near
		assume	ds:bios_data
		cmp	cs:[pdrv_type],1	;is parallel ?
		jne	pwrc_1

		;
		;	For Parallel printer
		;
		mov	ah,0			;write character
		mov	dx,cs:[pdrv_port]	;at port
		int	PRINTER_INT
		test	ah,29h
		jnz	pwrc_2			;error
		mov	ax,0
		jmp	pwrc_x

pwrc_1:		;
		;	For Serial printer
		;
		mov	ah,1			;write character
		mov	dx,cs:[pdrv_port]	;at port
		int	14h
		test	ah,80h			;time out ?
		jnz	pwrc_2			;error
		mov	ax,0
		jmp	pwrc_x

pwrc_2:		;
		;	Print error
		;
		mov	ax,1

pwrc_x:		;
		mov	[bp].p_ax,ax
		mov	ax,cs:[pdrv_row]
		mov	[bp].p_cx,ax
		mov	ax,cs:[pdrv_col]
		mov	[bp].p_dx,ax
		ret
prt_write_char_tos	endp


;==============================================================================
;
;	GET GRAPHIC CHARACTER
;
;	Return system graphic character
;
;	input	: none
;
;	output	: (ES:DI) = graphic character table segment:offset
;
;==============================================================================
chr_get_grchar_tos	proc	near
		assume	ds:bios_data
		;
		;	Return pointer to table
		;
		mov	[bp].p_es,cs
		mov	[bp].p_di,offset graph_char_table
		ret
chr_get_grchar_tos	endp


;==============================================================================
;
;	WRAP STRING
;
;	Return system graphic character
;
;	input	: (ES:DI) = string pointer
;		: (CX)	= length
;
;	output	: (AX) = return byte offset from string pointer
;			 or Zero if function not support
;
;==============================================================================
chr_wrap_str_tos	proc	near
		assume	ds:bios_data
;
;		*** Not supoart now ***
;
		mov	ax,0
		mov	[bp].p_ax,ax
		ret
chr_wrap_str_tos	endp

code		ends
		end

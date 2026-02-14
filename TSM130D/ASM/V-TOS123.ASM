Title	V-TOS123.ASM --- Lotus 1-2-3 Thai OS (TOS) interface module
;============================================================================
;
;
;	Program : V-TOS123.ASM
;	Purpose : This module support Thai 25 lines mode function
;		  for Lotus 1-2-3 Release 2.2
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: ThaiSoft Co.,Ltd.
;	Start date	: June 27, 1991
;	Last update	:
;
;				
;	Tools		: MASM Version 5.1
;			: LINK Version 3.65
;
;
;	Compile Method	: MASM V-TOS123;
;
;============================================================================

include	tsm.inc			;common equates include file.
ifdef debug
include v-tos123.pub
endif

public	TOS123_entry

extrn	write_thai		:NEAR
extrn	write_t25		:NEAR
extrn	get_vc_offset		:NEAR
extrn	dds_bios		:NEAR
extrn	beep			:NEAR
extrn	backward_cursor		:NEAR
extrn	update_char		:NEAR

extrn	mark_cursor_clear	:NEAR
extrn	hide_cursor_t25		:NEAR
extrn	scroll_up_t25		:NEAR
extrn	scroll_down_t25		:NEAR
extrn	scroll_left_t25		:NEAR
extrn	scroll_right_t25	:NEAR
extrn	set_cursor_type_t25	:NEAR
extrn	set_cursor_posn_t25	:NEAR

extrn	vc1_seg			:WORD
extrn	vc2_seg			:WORD
extrn	thai_disp_seq_table	:BYTE
extrn	video_disp_table	:BYTE
extrn	thai_mode		:BYTE
extrn	thai_text_crt_mode	:BYTE
extrn	mode_flag		:BYTE
extrn	tos_gate		:BYTE
extrn	video_enable		:BYTE

code		segment	para public 'code'
		assume	cs:code,ds:code

;==============================================================================
;
;	Video data area
;
vdo_mode	db	1		;current video mode 

;==============================================================================
;
;	Printer data area
;
;
current_int17	dd	0		;save old int 17h

;==============================================================================
;
;	Character  data area
;
graphic_table	label	byte
	;00
	db	 20h , '˜' , '–' , '™' , '•' , '›' , '–' , 'š'
	db	 '•' , '˜' , '–' , '™' , '•' , '›' , '–' , 'š'
	;10
	db	 '•' , 10h , '<' , '>' , 11h , '.' , 1Bh , 'š'
	db	 '›' , 1Ah , 18h , 19h , 1Ah , 1Bh , 'ž' , 'œ'

GRAPHIC_SIZE	= $ - offset graphic_table

attr_table	label	byte	;color
	db 007h			;normal
	db 030h			;reverse
	db 00ah			;intense
	db 020h			;reverse intense
	db 001h			;under (= normal)
	db 010h			;under reverse (= reverse)
	db 00dh			;under intense (= intense)
	db 050h			;under intense reverse (= reverse intense)

	db 085h			;blink normal
	db 0c0h			;blink reverse
	db 08eh			;blink intense
	db 0e8h			;blink reverse intense (= blink reverse)
	db 081h			;blink under (= blink)
	db 090h			;blink under reverse (= blink reverse)
	db 08dh			;blink under intense (= blink intense)
	db 0ddh			;blink under intense reverse (= blink reverse)
ATTR_SIZE	= $ - offset attr_table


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
TOS_SYS_END	= ($ - offset TOS_SYS_table)/2 + TOS_SYS_START

TOS_VDO_table	label	word
		dw	vdo_get_mode_tos	;30h
		dw	vdo_set_mode_tos	;31h
		dw	vdo_get_cposn_tos	;32h
		dw	vdo_set_cposn_tos	;33h
		dw	vdo_get_ctype_tos	;34h
		dw	vdo_set_ctype_tos	;35h
		dw	vdo_set_atable_tos	;36h
		dw	vdo_set_gtable_tos	;37h
		dw	vdo_read_str_tos	;38h
		dw	vdo_read_wstr_tos	;39h
		dw	vdo_sync_tos		;3Ah
		dw	vdo_write_char_tos	;3Bh
		dw	vdo_write_str_tos	;3Ch
		dw	vdo_write_wstr_tos	;3Dh
		dw	vdo_fill_char_tos	;3Eh
		dw	vdo_set_attr_tos	;3Fh
		dw	vdo_mark_attr_tos	;40h
		dw	vdo_clear_attr_tos	;41h
		dw	vdo_inv_attr_tos	;42h
		dw	vdo_scroll_up_tos	;43h
		dw	vdo_scroll_down_tos	;44h
		dw	vdo_scroll_left_tos	;45h
		dw	vdo_scroll_right_tos	;46h
TOS_VDO_END	= ($ - offset TOS_VDO_table)/2 + TOS_VDO_START

TOS_KBD_table	label	word
		dw	kbd_get_stat_tos	;60h
		dw	kbd_set_stat_tos	;61h
		dw	kbd_get_mode_tos	;62h
		dw	kbd_set_mode_tos	;63h
		dw	kbd_get_stoke_tos	;64h
		dw	kbd_read_char_tos	;65h
		dw	kbd_lock_mode_tos	;66h
TOS_KBD_END	= ($ - offset TOS_KBD_table)/2 + TOS_KBD_START

TOS_PRT_table	label	word
		dw	prt_open_par_tos	;90h
		dw	prt_close_par_tos	;91h
		dw	prt_reset_par_tos	;92h
		dw	prt_port_stat_tos	;93h
		dw	prt_write_char_tos	;94h
		dw	prt_open_graph_tos	;95h
		dw	prt_close_graph_tos	;96h
TOS_PRT_END	= ($ - offset TOS_PRT_table)/2 + TOS_PRT_START

TOS_CHR_table	label	word
TOS_CHR_END	= ($ - offset TOS_CHR_table)/2 + TOS_CHR_START

;
TOS123_entry	Proc	FAR
		;
		;	Now lets save the working registers on the user's
		;	stack for the moment until we can switch to the
		;	internal stack
		;
		pushf				;must save flag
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
		popf
		ret
TOS123_entry	Endp

attr_L_to_I	proc	near
		;
		;	Input  : AH = Lotus attribute	
		;	Output : AH = Standard attribute
		;
		push	bx
		xor	bh,bh
		mov	bl,ah
		mov	ah,cs:attr_table[bx]
		pop	bx
		ret
attr_L_to_I	endp

attr_I_to_L	proc	near
		;
		;	Input  : AH = Standard attribute
		;	Output : AH = Lotus attribute	
		;
		push	di
		push	cx
		push	bx

		lea	di,cs:[attr_table]

		mov	bx,-1
		mov	cx,ATTR_SIZE
attr_I_to_L_1:	inc	bx		; look up in our attr table
		cmp	ah,cs:[di+bx]
		loopne	attr_I_to_L_1
		je	attr_I_to_L_x
		xor	bx,bx		; set to normal if not found

attr_I_to_L_x:	mov	ah,bl
		pop	bx
		pop	cx
		pop	di
		ret

attr_I_to_L	endp
		

char_L_to_I	proc	near
		;
		;	Input  : AL = Lotus character
		;	Output : AL = Standard character
		;
		cmp	al,GRAPHIC_SIZE
		jb	char_L_to_I_1
		ret

char_L_to_I_1:
		push	bx
		xor	bh,bh
		mov	bl,al
		mov	al,cs:graphic_table[bx]
		pop	bx
		ret

char_L_to_I	endp


char_I_to_L	proc	near
		;
		;	Input  : AL = Standard attribute
		;	Output : AL = Lotus attribute	
		;
		push	di
		push	cx
		push	bx

		lea	di,cs:[graphic_table]

		mov	bx,-1
		mov	cx,GRAPHIC_SIZE
char_I_to_L_1:	inc	bx		; look up in our attr table
		cmp	al,cs:[di+bx]
		loopne	char_I_to_L_1
		jne	char_I_to_L_x	; not found
		mov	al,bl		; return char index
char_I_to_L_x:
		pop	bx
		pop	cx
		pop	di
		ret

char_I_to_L	endp
		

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
;			   02H if Thai graphic mode
;		: (BL) = mode switch flag
;			   00h if current mode is the same as previous set
;			   01h if previous mode has been changed
;		: (BH) = crt mode used
;			   07h if monochrome
;			   0Bh if hercules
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
;			   02H if Thai graphic mode
;
;	output	: none
;
;==============================================================================
vdo_set_mode_tos	proc	near
		assume	ds:bios_data
svm_1:
		cmp	al,01h			;Is Thai mode?
		je	svm_2
		cmp	al,02h			;Is Thai graphic mode?
		je	svm_3

		;
		;	Else IBM mode
		;
		mov	cs:[vdo_mode],00h
		mov	dh,HANDLE_0		;select handle 
		mov	dl,cs:[thai_text_crt_mode]
		mov	cx,0h			;mode option
		jmp	svm_4

svm_2:		;
		;	Thai Text mode
		;
		mov	cs:[vdo_mode],01h
		mov	dh,HANDLE_3		;select handle 
		mov	dl,cs:[thai_text_crt_mode]
		mov	cx,0208h 	     	;save vcb+real cur+no thai status
		jmp	svm_4

svm_3:		;
		;	Thai graphic mode
		;
		mov	cs:[vdo_mode],02h
		mov	cx,0h			;mode option
		mov	al,cs:[thai_text_crt_mode]
		cmp	al,7			;Is mono ?
		jne	svm_3a

		mov	dh,HANDLE_6		;Thai graphic = handle 6
		mov	dl,0Bh			;page 1
		jmp	svm_4

svm_3a:		;
		mov	dh,HANDLE_7			;Thai english graphic = handle 7
		mov	dl,12h			;VGA mode
		cmp	cs:[video_enable],EGA_ENABLE
		jne	svm_4
		mov	dl,10h			;EGA mode

;		jmp	svm_4
svm_4:
	       	mov	ah,_TSM_MUX_NUM  
		mov	al,_V_VIDEO_HANDLE 
		mov	bh,_TVM_CHANNEL_NUM 
		mov	bl,_SET_VIDEO_HANDLE 
		int	MULTIPLEXER_INT 

		mov	al,dl
		mov	ah,0
		int	VIDEO_INT
		mov	cs:[mode_flag],0	;reset mode flag
		ret
vdo_set_mode_tos	endp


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
;	SET ATTRIBUTE TABLE
;
;	This procedure setup the attribute table for useing in mono
;	or color mode.
;
;	input	: (DS:SI) = pointer to attribute table to copy
;
;	output	: none
;
;==============================================================================
vdo_set_atable_tos	proc	near
		assume	ds:bios_data
		mov	ds,[bp].p_ds
		mov	si,[bp].p_si
		mov	ax,cs
		mov	es,ax
		lea	di,cs:[attr_table]
		mov	cx,ATTR_SIZE
		rep	movsb
		ret
vdo_set_atable_tos	endp

;==============================================================================
;
;	SET GRAPHIC TABLE
;
;	This procedure setup the graphic table for useing in write routine
;
;	input	: (DS:SI) = pointer to graphic table to copy
;
;	output	: none
;
;==============================================================================
vdo_set_gtable_tos	proc	near
		assume	ds:bios_data
		mov	ds,[bp].p_ds
		mov	si,[bp].p_si
		mov	ax,cs
		mov	es,ax
		lea	di,cs:[graphic_table]
		mov	cx,GRAPHIC_SIZE
		rep	movsb
		ret
vdo_set_gtable_tos	endp

;==============================================================================
;
;	READ STRING
;
;	This procedure read the characters on screen to bufer
;
;	input	: (CX) = byte count
;		  (SI) = read screen offset
;		  (DS:DI) = read buffer pointer
;
;	output	: none
;
;==============================================================================
vdo_read_str_tos	proc	near
		assume	ds:bios_data
		jcxz	read_str_x

		mov	es,[bp].p_ds
		mov	si,[bp].p_si
read_str_1:
		mov	ds,cs:[vc1_seg]
		mov	ax,[si]
		call	char_I_to_L
		stosb				;put char vc 1
		dec	cx
		jz	read_str_x

		mov	ds,cs:[vc2_seg]
		mov	ax,[si]			
		or	al,al
		jz	read_str_2
		call	char_I_to_L
		stosb				;put char vc 2
		dec	cx
		jz	read_str_x

read_str_2:	;
		or	ah,ah
		jz	read_str_3
		mov	al,ah
		call	char_I_to_L
		stosb				;put char vc 2
		dec	cx
		jz	read_str_x

read_str_3:	;
		add	si,2			;skip
		jmp	read_str_1

read_str_x:	;
		ret
vdo_read_str_tos 	endp

;==============================================================================
;
;	READ STRING WITH ATTRIBUTE
;
;	This procedure read the characters & attribute on screen to bufer
;
;	input	: (CX) = word count
;		  (SI) = read screen offset
;		  (DS:DI) = read buffer offset
;
;	output	: none
;
;==============================================================================
vdo_read_wstr_tos	proc	near
		assume	ds:bios_data
		jcxz	read_wstr_x

		mov	es,[bp].p_ds
		mov	si,[bp].p_si
read_wstr_1:
		mov	ds,cs:[vc1_seg]
		mov	ax,[si]			
		call	attr_I_to_L
		call	char_I_to_L
		stosw				;put char vc 1
		dec	cx
		jz	read_wstr_x

		mov	ds,cs:[vc2_seg]
		mov	bx,[si]			
		or	bl,bl
		jz	read_wstr_2
		mov	al,bl
		call	char_I_to_L
		stosw				;put char vc 2
		dec	cx
		jz	read_wstr_x

read_wstr_2:	;
		or	bh,bh
		jz	read_wstr_3
		mov	al,bh
		call	char_I_to_L
		stosw				;put char vc 2
		dec	cx
		jz	read_wstr_x

read_wstr_3:	;
		add	si,2			;skip
		jmp	read_wstr_1

read_wstr_x:	;
		ret
vdo_read_wstr_tos	endp

;==============================================================================
;
;	SYNCHRONIZE BUFFER WITH SCREEN
;
;	This procedure synchronize buffer with screen
;	(not required if buffer is screen)
;
;	input	: none
;
;	output	: none
;
;==============================================================================
vdo_sync_tos	proc	near
		ret
vdo_sync_tos	endp

;==============================================================================
;
;	WRITE A CHARACTER TO SCREEN
;
;	This procedure write a character & attribute at offset position
;
;	input	: (AL) = character
;		: (BH) = attribute
;		: (DI) = screen position offset
;
;	output	: none
;
;==============================================================================
vdo_write_char_tos	proc	near
		assume	ds:bios_data
		call	hide_cursor_t25
		call	char_L_to_I	;Convert character
		mov	ah,bh		;Convert attribute				
		call	attr_L_to_I
		mov	bl,ah		
		xor	si,si		;use write ac
		jmp	write_t25
vdo_write_char_tos	endp

;==============================================================================
;
;	WRITE A STRING WITH ATTRIBUTE
;
;	This procedure write a string & attribute at offset position
;
;	input	: (BH) = attribute
;		: (CX) = byte count
;		: (DI) = screen position offset
;		: (DS:SI) = string buffer pointer
;
;	output	: none
;
;==============================================================================
vdo_write_str_tos	proc	near
		assume	ds:bios_data
		jcxz	write_str_x

		call	hide_cursor_t25
		mov	ds,[bp].p_ds
		mov	si,[bp].p_si
		
		mov	ah,bh		;Convert attribute				
		call	attr_L_to_I
		xor	bx,bx		;Set index reg.

write_str_1:
		lodsb			;get char
		call	char_L_to_I	;Convert character

		mov	bl,al
		mov	bl,cs:video_disp_table[bx]
		test	bl,ATTR_0+ATTR_1+ATTR_5
		jnz	write_str_2
		test	bl,ATTR_2+ATTR_3+ATTR_4
		jnz	write_str_3

		mov	es,cs:[vc1_seg]
		mov	word ptr es:[di],ax
		mov	es,cs:[vc2_seg]
		mov	word ptr es:[di],0
		add	di,2
		cmp	di,CRT_BUF_SIZE
		ja	write_str_4
		loop	write_str_1		;Continue
		jmp	write_str_4

write_str_2:
		or	di,di
		je	write_str_1		;Continue
		mov	es,cs:[vc2_seg]
		mov	es:[di-2],al
		loop	write_str_1		;Continue
		jmp	write_str_4

write_str_3:
		or	di,di
		je	write_str_1		;Continue
		mov	es,cs:[vc2_seg]
		mov	es:[di-1],al		;Continue
		loop	write_str_1		;Continue
;		jmp	write_str_4

write_str_4:	;
update_area:	;	Common area for write function
		mov	cx,di
		mov	di,[bp].p_di		;make DI = start update area
		sub	cx,di			
		shr	cx,1			;make CX = byte count
		call	update_char		
write_str_x:
		ret		
vdo_write_str_tos	endp


;==============================================================================
;
;	WRITE A STRING WITH CONTROL ATTRIBUTE
;
;	This procedure write a string & control attribute at offset position
;
;	input	: (CX) = word count
;		: (DI) = screen position offset
;		: (DS:SI) = string buffer pointer
;
;	output	: none
;
;==============================================================================
vdo_write_wstr_tos	proc	near
		assume	ds:bios_data
		jcxz	write_wstr_x

		call	hide_cursor_t25
		mov	ds,[bp].p_ds
		mov	si,[bp].p_si
		xor	bx,bx		;Set index reg.

write_wstr_1:
		lodsw			;get char + attr
		call	attr_L_to_I
		call	char_L_to_I	;Convert character

		mov	bl,al
		mov	bl,cs:video_disp_table[bx]
		test	bl,ATTR_0+ATTR_1+ATTR_5
		jnz	write_wstr_2
		test	bl,ATTR_2+ATTR_3+ATTR_4
		jnz	write_wstr_3

		mov	es,cs:[vc1_seg]
		mov	word ptr es:[di],ax
		mov	es,cs:[vc2_seg]
		mov	word ptr es:[di],0
		add	di,2
		cmp	di,CRT_BUF_SIZE
		ja	write_wstr_4
		loop	write_wstr_1		;Continue
		jmp	write_wstr_4

write_wstr_2:
		or	di,di
		je	write_wstr_1		;Continue
		mov	es,cs:[vc2_seg]
		mov	es:[di-2],al
		loop	write_wstr_1		;Continue
		jmp	write_wstr_4

write_wstr_3:
		or	di,di
		je	write_wstr_1		;Continue
		mov	es,cs:[vc2_seg]
		mov	es:[di-1],al		;Continue
		loop	write_wstr_1		;Continue
;		jmp	write_wstr_4

write_wstr_4:	;
		jmp	update_area
write_wstr_x:	;
		ret
vdo_write_wstr_tos	endp

;==============================================================================
;
;	FILL CHARACTER
;
;	This procedure fill the input Character at the specify position.
;
;	input	: (AL) = character
;		: (BH) = attribute
;		: (CX) = byte count
;		: (DI) = screen offset position
;
;	output	: none
;
;==============================================================================
vdo_fill_char_tos	proc	near
		assume	ds:bios_data
		jcxz	fill_char_x

		call	hide_cursor_t25
		call	char_L_to_I	;Convert character
		mov	ah,bh		;Convert attribute				
		call	attr_L_to_I

		xor	bx,bx
		mov	bl,al
		mov	bl,cs:video_disp_table[bx]
		test	bl,ATTR_0+ATTR_1+ATTR_5
		jnz	fill_char_x
		test	bl,ATTR_2+ATTR_3+ATTR_4
		jnz	fill_char_x

		mov	ds,cs:[vc1_seg]
		mov	es,cs:[vc2_seg]
fill_char_1:
		mov	word ptr ds:[di],ax
		mov	word ptr es:[di],0
		add	di,2
		cmp	di,CRT_BUF_SIZE
		ja	fill_char_2
		loop	fill_char_1		;Continue

fill_char_2:	;
		jmp	update_area
fill_char_x:
		ret		

vdo_fill_char_tos	endp


;==============================================================================
;
;	SET ATTRIBUTE
;
;	This procedure set screen attribute without effect character
;
;	input	: (BH) = attribute
;		: (CX) = byte count
;		: (DI) = screen offset position
;
;	output	: none
;
;==============================================================================
vdo_set_attr_tos	proc	near
		assume	ds:bios_data
		jcxz	set_attr_x

		call	hide_cursor_t25
		mov	ah,bh				
		call	attr_L_to_I		;Convert attribute

		mov	ds,cs:[vc1_seg]
		inc	di			;Skip to attribute

set_attr_1:
		mov	[di],ah			;Set Attribute
		add	di,2
		cmp	di,CRT_BUF_SIZE
		ja	set_attr_2
		loop	set_attr_1

set_attr_2:	;
		dec	di			;Adjust back
		jmp	update_area
set_attr_x:	;
		ret

vdo_set_attr_tos	endp


;==============================================================================
;
;	MARK ATTRIBUTE
;
;	This procedure mark screen attribute without effect character
;
;	input	: (BH) = attribute
;		: (CX) = byte count
;		: (DI) = screen offset position
;
;	output	: none
;
;==============================================================================
vdo_mark_attr_tos	proc	near
		assume	ds:bios_data
		jcxz	mark_attr_x

		call	hide_cursor_t25
		mov	ds,cs:vc1_seg
		inc	di

mark_attr_1:
		mov	ah,[di]
		call	attr_I_to_L
		or	ah,bh			;Mark attribute
		call	attr_L_to_I
		mov	[di],ah
		add	di,2
		cmp	di,CRT_BUF_SIZE
		ja	mark_attr_2
		loop	mark_attr_1

mark_attr_2:	;
		dec	di			;Adjust back
		jmp	update_area

mark_attr_x:	;
		ret
vdo_mark_attr_tos	endp


;==============================================================================
;
;	CLEAR ATTRIBUTE
;
;	This procedure clear mark screen attribute without effect character
;
;	input	: (BH) = attribute
;		: (CX) = byte count
;		: (DI) = screen offset position
;
;	output	: none
;
;==============================================================================
vdo_clear_attr_tos	proc	near
		assume	ds:bios_data
		jcxz	clear_attr_x

		call	hide_cursor_t25
		mov	ds,cs:vc1_seg
		inc	di
		not	bh

clear_attr_1:
		mov	ah,[di]
		call	attr_I_to_L
		and	ah,bh			;Clear attribute
		call	attr_L_to_I
		mov	[di],ah
		add	di,2
		cmp	di,CRT_BUF_SIZE
		ja	clear_attr_2
		loop	clear_attr_1

clear_attr_2:	;
		dec	di			;Adjust back
		jmp	update_area

clear_attr_x:	;
		ret
vdo_clear_attr_tos	endp


;==============================================================================
;
;	INVERSE ATTRIBUTE
;
;	This procedure inverse screen attribute without effect character
;
;	input	: (BH) = attribute
;		: (CX) = byte count
;		: (DI) = screen offset position
;
;	output	: none
;
;==============================================================================
vdo_inv_attr_tos	proc	near
		assume	ds:bios_data
		jcxz	inv_attr_x

		call	hide_cursor_t25
		mov	ds,cs:vc1_seg
		inc	di

inv_attr_1:
		mov	ah,[di]
		call	attr_I_to_L
		xor	ah,bh			;Inverse attribute
		call	attr_L_to_I
		mov	[di],ah
		add	di,2
		cmp	di,CRT_BUF_SIZE
		ja	inv_attr_2
		loop	inv_attr_1

inv_attr_2:	;
		dec	di			;Adjust back
		jmp	update_area

inv_attr_x:	;
		ret
vdo_inv_attr_tos	endp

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
;	SCROLL SCREEN LEFT
;
;	This procedure scroll rows of screen left by specific row ,column
;	and fill blank line with given attribute
;
;	input	: (AL) = # of column to scroll (al = 0 means blank window)
;		: (BH) = fill value for blank column
;		: (CX) = upper left
;		: (DX) = lower right
;
;	output	: none
;
;==============================================================================
vdo_scroll_left_tos	proc	near
		assume	ds:bios_data
		call	scroll_left_t25
		ret
vdo_scroll_left_tos	endp


;==============================================================================
;
;	SCROLL SCREEN RIGHT
;
;	This procedure scroll rows of screen right by specific row ,column
;	and fill blank line with given attribute
;
;	input	: (AL) = # of column to scroll (al = 0 means blank window)
;		: (BH) = fill value for blank column
;		: (CX) = upper left
;		: (DX) = lower right
;
;	output	: none
;
;==============================================================================
vdo_scroll_right_tos	proc	near
		assume	ds:bios_data
		call	scroll_right_t25
		ret
vdo_scroll_right_tos	endp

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
;	SET KEYBOARD MODE
;
;	Lock /Unlock Thai keyboard mode
;
;	input	: (AL) = lock mode
;			   00h  Unlock
;			   01h  Lock English mode
;			   02h  Lock Thai mode
;			   03h  Lock current mode
;
;	output	: none
;
;==============================================================================
kbd_lock_mode_tos	proc	near
		assume	ds:bios_data
		mov	dl, [bp].p_al		;get mode
	       	mov	ah,_TSM_MUX_NUM  
		mov	al, 2 
		mov	bh,_TKM_CHANNEL_NUM 
		mov	bl, 1
		int	MULTIPLEXER_INT 
		ret
kbd_lock_mode_tos	endp

;==============================================================================
;
;	OPEN PARALLEL PORT
;
;	Initilize printing device before printing for text printing
;
;	input	: (DX) = printing port number
;
;	output	: none
;			
;==============================================================================
prt_open_par_tos	proc	near
		assume	ds:bios_data
		mov	ah,_TSM_MUX_NUM
		mov	al,4		;Set table printing mode on
		mov	bh,3
		mov	bl,2		;Extent up & down
		int	MULTIPLEXER_INT 
		ret
prt_open_par_tos	endp


;==============================================================================
;
;	CLOSE PARALLEL PORT
;
;	Close printing device after printing for text printing
;
;	input	: (DX) = printing port number
;
;	output	: none
;			
;==============================================================================
prt_close_par_tos	proc	near
		assume	ds:bios_data
		ret
prt_close_par_tos	endp


;==============================================================================
;
;	RESET PARALLEL PORT
;
;	Initilize printing buffer for text printing
;
;	input	: (DX) = printing port number
;
;	output	: (AX) = printer status
;			
;==============================================================================
prt_reset_par_tos	proc	near
		assume	ds:bios_data
		;
		;	For Parallel printer
		;
		mov	ah,1			;Initialize printer
		int	PRINTER_INT
		mov	[bp].p_ax,ax		;return status
		ret
prt_reset_par_tos	endp


;==============================================================================
;
;	GET PORT STATUS
;
;	Return port device status
;
;	input	: (DX) = printing port number
;
;	output	: (AX) = return status
;			
;==============================================================================
prt_port_stat_tos	proc	near
		assume	ds:bios_data
		;
		;	For Parallel printer
		;
		mov	ah,2			;get status
		int	PRINTER_INT
		mov	[bp].p_ax,ax
		ret
prt_port_stat_tos	endp

;==============================================================================
;
;	WRITE CHARACTER TO PRINTER
;
;	Send output to printing device
;
;	input	: (AL) = character
;		: (DX) = printing port number
;
;	output	: (AX) = return status
;
;==============================================================================
prt_write_char_tos	proc	near
		assume	ds:bios_data
		;
		;	For Parallel printer
		;
		mov	ah,0			;write character
		int	PRINTER_INT
		mov	[bp].p_ax,ax
		ret
prt_write_char_tos	endp


;==============================================================================
;
;	OPEN GRAPHIC PARALLEL PORT
;
;	Initilize printing device before printing for graphic printing
;
;	input	: none
;
;	output	: none
;			
;==============================================================================
prt_open_graph_tos	proc	near
		assume	ds:bios_data

		mov	ax,3517h	; get current vector
		int	21h
		mov	word ptr cs:current_int17,bx
		mov	word ptr cs:current_int17[2],es

		xor	di,di		;clear address
		mov	es,di
		mov	ah,0E7h		;Call TSM
		mov	al,3		;get old int 17
		mov	bh,3
		int	2fH

		;
		;	Check pointer
		;
		mov	ax,es		;get segment
		or	ax,di		;if thai printer exist ?
		je	opg_x		;No, do nothing

		;
		;	Else set interrupt
		;
		mov	dx,di
		mov	ax,es
		mov	ds,ax
		mov	ax,2517h	; set printer interrupt to
		int	21h		; old service routine

opg_x:		ret
prt_open_graph_tos	endp


;==============================================================================
;
;	CLOSE GRAPHIC PARALLEL PORT
;
;	Close printing device after printing for graphic printing
;
;	input	: none
;
;	output	: none
;			
;==============================================================================
prt_close_graph_tos	proc	near
		assume	ds:bios_data
		lds	dx,cs:current_int17
		mov	ax,ds
		or	ax,dx		; if null ?
		je	pcg_x

		mov	ax,2517h	; restore printer interrupt vector
		int	21h		; to as before entering print graph
pcg_x:		ret
prt_close_graph_tos	endp



code		ends
		end

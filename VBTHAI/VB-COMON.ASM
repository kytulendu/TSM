Page	60,132
;============================================================================
;
;	Module	: VB-COMON.ASM
;	Purpose : Provide Common Routine & Data
;
;	Written by	: Supoat Satirapiputkun
;
;============================================================================

init_mode_ptr		dw	?
exit_mode_ptr		dw	?
write_char_ptr		dw	?
clear_row_ptr		dw	?
clear_lrow_ptr		dw	?
set_cursor_ptr		dw	?
set_color_ptr		dw	?


;============================================================================
;
;	Video data area
;
save_crt_mode			db	0	; save current crt mode
select_monitor_type		db	MONO_MONITOR
video_type			db	0
monitor_type			db	0

font_pointer			dw	0
font_dot_width			db	0
font_mask_count			db	0
font_top_offset			db	0

row_address			dw	0
byte_offset			dw	0
dot_offset			db	0
dot_offset_mask			db	0
clear_offset_stop		dw	0
clear_offset_stop_mask		db	0
char_mask_count			db	0
char_mask			db	3 dup (0)
mask_count			db	0
mask_image			db	32 dup (0)

bg_color			db	0
fg_color			db	0ffh
underline_color			db	0
dunderline_color		db	0
reverse_color			db	0

display_char			dw	0
display_font_size		db	0
display_font_style		dw	0
display_font_pointer		dw	0
display_font_top_offset		db	0
display_write_mode		db	0
display_fg_color		db	0
display_bg_color		db	32 dup (0)
display_font_image		db	128 dup(0)
display_row_address		dw	0
display_char_dot_width		db	0
display_scan_line_no		db	0
display_scan_line_count		db	0
display_mask_count		db	0

previous_char			db	0	;save display_char
previous_font_style		dw	-1


;============================================================================
; make_char_code
;	input	[display_char]
;		[previous_char]
;
;	return	[display_char]
;
make_char_code	proc	near
		assume	ds:VB_TEXT
		mov	ax,[display_char]
		xor	ah,ah

		cmp	al,MI_1
		jb	make_char_code_x
		cmp	al,MI_0
		ja	make_char_code_x

make_char_code_1:
		mov	ah,[previous_char]

		cmp	ah,PUT_CHAR
		jne	make_char_code_2
		mov	ah,00h
		jmp	make_char_code_7

make_char_code_2:
		cmp	ah,EE_CHAR
		jne	make_char_code_3
		mov	ah,04h
		jmp	make_char_code_7

make_char_code_3:
		cmp	ah,EU_CHAR
		jne	make_char_code_4
		mov	ah,08h
		jmp	make_char_code_7

make_char_code_4:
		cmp	ah,EA_CHAR
		jne	make_char_code_5
		mov	ah,0Ch
		jmp	make_char_code_7

make_char_code_5:
		cmp	ah,EI_CHAR
		jne	make_char_code_6
		mov	ah,10h
		jmp	make_char_code_7

make_char_code_6:
		cmp	ah,UPPER_DOT_CHAR
		jne	make_char_code_x
		mov	ah,15h

make_char_code_7:
		sub	al,MI_1
		add	al,ah
		mov	ah,01h			;begin form ASCII 100h
		mov	[display_char],ax

make_char_code_x:
		mov	[previous_char],al
		ret
make_char_code	endp

;============================================================================
;
;	convert_menu_attr
;	Purpose: convert menu write attribute
;	input	AH = menu char attribute
;
;	output	DI = display font style
;
;============================================================================
convert_menu_attr	proc	near
		;
		;	Convert display attribute
		;
		xor	di,di				;clear menu attribute
		test	ah,UNDERLINE_MENU_MASK
		jz	cma_1
		or	di,UNDERLINE_MASK

cma_1:		test	ah,REVERSE_MENU_MASK
		jz	cma_1a
		or	di,REVERSE_MASK

cma_1a:		test	ah,ENLARGE_MENU_MASK
		jz	cma_1b
		or	di,ENLARGE_MASK

cma_1b:		test	ah,SUPER_SCRIPT_MENU_MASK
		jz	cma_1c
		or	di,SUPER_SCRIPT_MASK

cma_1c:		test	ah,SUB_SCRIPT_MENU_MASK
		jz	cma_x
		or	di,SUB_SCRIPT_MASK

cma_x:		ret
convert_menu_attr	endp


;============================================================================
;
;	convert_menu_position
;	Purpose: convert menu write position
;	input	DL = text column position
;		DH = text row position
;
;	output	DX = row position
;		CX = unit column position
;
;============================================================================
convert_menu_position	proc	near
		;
		;	Convert position
		;
		push	ax
		push	dx
		xor	dh,dh			;DL = column
		mov	ax,CPI_10_UNIT_SIZE
		mul	dx
		mov	cx,ax
		pop	dx
		pop	ax

		mov	dl,dh			;DH = row
		xor	dh,dh
		ret

convert_menu_position	endp


;============================================================================
;
;	convert_menu_color
;	Purpose: convert menu write color
;	input	BL = attr
;		DI = display font style
;
;	output	DI = display font style
;
;============================================================================
convert_menu_color	proc	near
		;
		;	Setup color
		;
		push	bx
		shr	bl,1
		shr	bl,1
		shr	bl,1
		shr	bl,1
		xor	bh,bh
		and	bl,0fh
;		mov	bl,ds:menu_color_map[bx]
		mov	[bg_color],bl
		pop	bx
		mov	[previous_font_style],-1

		mov	bh,bl
		shl	bh,1
		shl	bh,1
		shl	bh,1
		shl	bh,1
		and	bh,0f0h
		xor	bl,bl
		or	di,bx
		ret
convert_menu_color	endp

;============================================================================
; check_graphic_position
;	input	CX = unit column position
;		DX = row position
;	return	Carry flag set if invalid position
;
check_graphic_position	proc	near

		cmp	cx,MAX_SCREEN_UNIT
		jb	check_row_gr_1
		ret				;exit with error
check_row_gr_1:
		cmp	dx,480
		jae	check_row_gr_x
		clc				;Position OK.
		ret
check_row_gr_x:
		stc				;Position invalid
		ret
check_graphic_position	endp


;============================================================================
; check_text_position
;	input	DL = text column position
;		DH = text row position
;	return	Carry flag set if invalid position
;
check_text_position	proc	near
		cmp	dl,MAX_DISPLAY_COLUMN
		jb	check_row_1
		ret				;exit with error
check_row_1:
		cmp	dh,MAX_DISPLAY_ROW
		jae	check_row_x
		clc				;Position OK.
		ret
check_row_x:
		stc				;Position invalid
		ret
check_text_position	endp

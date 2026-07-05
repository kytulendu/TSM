Page	60,132
;============================================================================
;
;	Module	: VB-VGA.ASM
;
;	Written by	: Supoat Satirapiputkun
;
;============================================================================


;============================================================================
;
;	Define Constants for VGA
;
;============================================================================
VGA_TEXT_MODE		= 003h
VGA_GRAPHIC_MODE	= 012h
VGA_GRAPHIC_SEGMENT	= 0A000h
VGA_MAX_SCAN_LINE	= 480		;Scan line
VGA_SCAN_LINE_SIZE	= (640/8)	;Byte

VGA_CHAR_HEIGHT		= 19		;Scan line
VGA_UNDERLINE_LINE	= 16		;Scan line
VGA_DUNDERLINE_LINE	= 18		;Scan line
VGA_SUBSCRIPT_POSITION	= 7		;Scan line
VGA_GRAPHIC_REG		= 03CEh		;I/O port
VGA_SEQUENCE_REG	= 03C4h		;I/O port

VGA_REVERSE_COLOR	= YELLOW_COLOR
VGA_CURSOR_COLOR	= INTENSITY_WHITE_COLOR


;============================================================================
;
;	Define Constants for MCGA
;
;============================================================================
MCGA_TEXT_MODE		= 003h
MCGA_GRAPHIC_MODE	= 011h
MCGA_GRAPHIC_SEGMENT	= 0A000h
MCGA_MAX_SCAN_LINE	= 480		;Scan line
MCGA_SCAN_LINE_SIZE	= 640/8		;Byte

MCGA_CHAR_HEIGHT	= 19		;Scan line
MCGA_NORMAL_COLOR	= 0		;normal
MCGA_REVERSE_COLOR	= 0FFh		;make reverse
MCGA_CURSOR_COLOR	= 0FFh		;make reverse

;============================================================================
;
;	Define Constants for EGA
;
;============================================================================
EGA_TEXT_MODE		= 003h
EGA_GRAPHIC_MODE	= 010h
EGA_GRAPHIC_SEGMENT	= 0A000h
EGA_MAX_SCAN_LINE	= 400		;Scan line
EGA_SCAN_LINE_SIZE	= (640/8)	;Byte

EGA_CHAR_HEIGHT		= 16		;Scan line
EGA_UNDERLINE_LINE	= 13		;Scan line
EGA_DUNDERLINE_LINE	= 14		;Scan line
EGA_SUBSCRIPT_POSITION	= 6		;Scan line
EGA_GRAPHIC_REG		= 03CEh		;I/O port
EGA_SEQUENCE_REG	= 03C4h		;I/O port

EGA_REVERSE_COLOR	= YELLOW_COLOR
EGA_CURSOR_COLOR	= WHITE_COLOR
EGA_NORMAL_MONO		= 0		;normal
EGA_REVERSE_MONO	= 0FFh		;make reverse
EGA_CURSOR_MONO		= 0FFh		;make reverse


cpi10_font_size label	word
		dw	fc10_font	; font table
		db	8		; font dot width

cpi12_font_size label	word
		dw	fc12_font	; font table
		db	7		; font dot width

cpi17_font_size label	word
		dw	fc17_font	; font table
		db	5		; font dot width

cpi20_font_size label	word
		dw	fc17_font	; font table
		db	4		; font dot width

cpi15_font_size label	word
		dw	fc17_font	; font table
		db	7		; font dot width

vga_font_size_table label	word
		dw	cpi10_font_size ; 0 = 10 cpi (pica)
		dw	cpi12_font_size ; 1 = 12 cpi (elite)
		dw	cpi17_font_size ; 2 = 17 cpi (condense)
		dw	cpi20_font_size ; 3 = 20 cpi (condense+elite)
		dw	cpi15_font_size ; 4 = 15 cpi
		dw	cpi15_font_size ; 5 = 15 cpi
		dw	cpi15_font_size ; 6 = 15 cpi
		dw	cpi15_font_size ; 7 = 15 cpi
		dw	cpi15_font_size ; 8 = 15 cpi

scan_line_offset_table	label	word
		dw	0 * VGA_SCAN_LINE_SIZE
		dw	1 * VGA_SCAN_LINE_SIZE
		dw	2 * VGA_SCAN_LINE_SIZE
		dw	3 * VGA_SCAN_LINE_SIZE
		dw	4 * VGA_SCAN_LINE_SIZE
		dw	5 * VGA_SCAN_LINE_SIZE
		dw	6 * VGA_SCAN_LINE_SIZE
		dw	7 * VGA_SCAN_LINE_SIZE
		dw	8 * VGA_SCAN_LINE_SIZE
		dw	9 * VGA_SCAN_LINE_SIZE
		dw	10* VGA_SCAN_LINE_SIZE
		dw	11* VGA_SCAN_LINE_SIZE
		dw	12* VGA_SCAN_LINE_SIZE
		dw	13* VGA_SCAN_LINE_SIZE
		dw	14* VGA_SCAN_LINE_SIZE
		dw	15* VGA_SCAN_LINE_SIZE
		dw	16* VGA_SCAN_LINE_SIZE
		dw	17* VGA_SCAN_LINE_SIZE
		dw	18* VGA_SCAN_LINE_SIZE
		dw	19* VGA_SCAN_LINE_SIZE
		dw	20* VGA_SCAN_LINE_SIZE
		dw	21* VGA_SCAN_LINE_SIZE
		dw	22* VGA_SCAN_LINE_SIZE
		dw	23* VGA_SCAN_LINE_SIZE
		dw	24* VGA_SCAN_LINE_SIZE

vga_font_width_mask_table	label	word
		dw	1000000000000000b	;width = 1 dot
		dw	1100000000000000b	;width = 2 dot
		dw	1110000000000000b	;width = 3 dot
		dw	1111000000000000b	;width = 4 dot
		dw	1111100000000000b	;width = 5 dot
		dw	1111110000000000b	;width = 6 dot
		dw	1111111000000000b	;width = 7 dot
		dw	1111111100000000b	;width = 8 dot
		dw	1111111110000000b	;width = 9 dot
		dw	1111111111000000b	;width = 10 dot
		dw	1111111111100000b	;width = 11 dot
		dw	1111111111110000b	;width = 12 dot
		dw	1111111111111000b	;width = 13 dot
		dw	1111111111111100b	;width = 14 dot
		dw	1111111111111110b	;width = 15 dot
		dw	1111111111111111b	;width = 16 dot

vga_bit_map_table	label	byte
		db	00000000b		;double dot for 0
		db	00000011b		;double dot for 1
		db	00001100b		;double dot for 2
		db	00001111b		;double dot for 3
		db	00110000b		;double dot for 4
		db	00110011b		;double dot for 5
		db	00111100b		;double dot for 6
		db	00111111b		;double dot for 7
		db	11000000b		;double dot for 8
		db	11000011b		;double dot for 9
		db	11001100b		;double dot for A
		db	11001111b		;double dot for B
		db	11110000b		;double dot for C
		db	11110011b		;double dot for D
		db	11111100b		;double dot for E
		db	11111111b		;double dot for F

VGA_CURSOR_HEIGHT	=	VGA_CHAR_HEIGHT
VGA_CURSOR_DOT_WIDTH	=	5
cursor_font_image	label	byte
		db	00000000b	; *...*...  0
		db	00110000b	; .*.*....  1
		db	00110000b	; ..*.....  2
		db	00110000b	; ..*.....  3
		db	00110000b	; ..*.....  4
		db	00110000b	; ..*.....  5
		db	00110000b	; ..*.....  6
		db	00110000b	; ..*.....  7
		db	00110000b	; ..*.....  8
		db	00110000b	; ..*.....  9
		db	00110000b	; ..*.....  10
		db	00110000b	; ..*.....  11
		db	00110000b	; ..*.....  12
		db	00110000b	; ..*.....  13
		db	00110000b	; ..*.....  14
		db	00110000b	; ..*.....  15
		db	00110000b	; ..*.....  16
		db	00110000b	; .*.*....  17
		db	00000000b	; *...*...  18


;==============================================================================
;
;	Thai display attribute table
;
;==============================================================================
active_crt_mode			db	0

cursor_row_address		dw	0
cursor_byte_offset		db	0
cursor_dot_offset		db	0
cursor_mask_count		db	0
cursor_color			db	0
display_cursor_image		db	4*(VGA_CHAR_HEIGHT+1) dup(0)

previous_font_size		db	-1
previous_row			dw	-1
previous_column			dw	-1
previous_fg_color		db	-1
previous_cursor_row		dw	-1
previous_cursor_column		dw	-1
previous_cursor_dot_offset	db	-1


;============================================================================
; make_vga_row_address
;	input	DX = row scan line (0-479)
;
;	return	DX = row offset address
;
make_vga_row_address	proc	near
		assume	ds:VB_TEXT
		push	ax
		mov	ax,dx
		mov	dx,VGA_SCAN_LINE_SIZE
		mul	dx
		mov	dx,ax
		pop	ax
		ret				;return DX = row address
make_vga_row_address	endp


;============================================================================
; make_vga_column_address
;	input	CX = unit column position
;
;	return	CL = byte offset in row
;		CH = dot offset in byte offset
;
make_vga_column_address	proc	near
		assume	ds:VB_TEXT
		;-----------------------------------------------------------
		;  sw screen column resolution unit = 4080*8 dot unit
		; vga screen column resolution unit =	 640 dot unit
		;  and vga memory 1 byte	    =	   8 dot unit
		;so, X column of sw  =	640*X/(4080*8) vga dot
		;		     =	X/51	       vga dot
		;
		push	ax
		push	dx

		mov	ax,cx
		xor	dx,dx
		mov	cx,51
		div	cx		;AX = dots ,DX = remainder

		mov	cl,8
		div	cl		;AL = byte offset, AH = dot offset in byte
		mov	cx,ax

		pop	dx
		pop	ax
		ret

make_vga_column_address	endp


;============================================================================
; make_vga_font_size
;	input	[display_font_size]
;		[display_font_style]
;
;	return	[font_pointer]
;		[font_dot_width]
;
make_vga_font_size	proc	near
		assume	ds:VB_TEXT
		mov	al,[display_font_size]
		and	ax,07h
		shl	ax,1

		mov	si,ax
		mov	si,vga_font_size_table[si]
		mov	ax,[si]
		mov	[font_pointer],ax

		mov	al,[si+2]
		mov	[font_dot_width],al

		ret
make_vga_font_size	endp


;============================================================================
; make_vga_font_style
;	input	[display_font_style]
;		[font_pointer]
;		[font_dot_width]
;
;	return	[display_font_pointer]
;		[display_font_top_offset]
;		[display_char_dot_width]
;
make_vga_font_style proc	near
		assume	ds:VB_TEXT
		mov	si,[font_pointer]
		mov	al,[font_dot_width]
		xor	ah,ah			;font top offset

		mov	di,[display_font_style]
		test	di,SUPER_SCRIPT_MASK+SUB_SCRIPT_MASK
		jz	make_vga_font_style_1
		mov	si,offset fcsc_font	;use script font

make_vga_font_style_1:
		test	di,SUB_SCRIPT_MASK
		jz	make_vga_font_style_2
		mov	ah,7			;bias top offset

make_vga_font_style_2:
		test	di,ENLARGE_MASK
		jz	make_vga_font_style_3
		shl	al,1			;double char width

make_vga_font_style_3:
		mov	[display_font_pointer],si
		mov	[display_font_top_offset],ah
		mov	[display_char_dot_width],al

		ret
make_vga_font_style endp


;============================================================================
; make_vga_bg_color (for graphic mode only)
;	input	[display_font_style]
;		[bg_color]
;
;	return	[display_bg_color]
;
make_vga_bg_color	proc	near
		assume	ds:VB_TEXT
		mov	ax,VB_TEXT
		mov	es,ax
		mov	dx,[display_font_style]
		cld

		cmp	[select_monitor_type],COLOR_MONITOR
		je	make_vga_bg_color_2

		;
		;	For monochrome monitor
		;
		mov	al,MCGA_NORMAL_COLOR	;set background color
		mov	ah,MCGA_REVERSE_COLOR	;set foreground color
		test	dx,REVERSE_MASK
		jz	make_vga_bg_color_1

		xchg	ah,al

make_vga_bg_color_1:
		mov	[display_fg_color],ah
		jmp	make_vga_bg_color_4

make_vga_bg_color_2:;
		;	For color monitor
		;
		mov	al,[bg_color]		;find background color
		test	dx,REVERSE_MASK
		jz	make_vga_bg_color_3
		mov	al,VGA_REVERSE_COLOR

make_vga_bg_color_3:
		cmp	al,[display_fg_color]
		jne	make_vga_bg_color_4

		mov	[display_fg_color],BLACK_COLOR

make_vga_bg_color_4:
		mov	di,offset display_bg_color
		mov	cx,VGA_CHAR_HEIGHT
		rep	stosb

make_vga_bg_color_5:
		test	dx,UNDERLINE_MASK
		jz	make_vga_bg_color_6

		mov	al,[display_fg_color]
		mov	display_bg_color[VGA_UNDERLINE_LINE],al

make_vga_bg_color_6:
		test	dx,DUNDERLINE_MASK
		jz	make_vga_bg_color_x

		mov	al,[display_fg_color]
		mov	display_bg_color[VGA_UNDERLINE_LINE],al
		mov	display_bg_color[VGA_DUNDERLINE_LINE],al

make_vga_bg_color_x:
		ret

make_vga_bg_color	endp


;============================================================================
; make_vga_fg_color
;	input	DI = font_style
;
;	return	[display_fg_color]
;		[display_font_style]
;
make_vga_fg_color	proc	near
		assume	ds:VB_TEXT
		mov	al,[fg_color]
		mov	[display_fg_color],al	;save foreground color

		and	di,0FFFh		;cut color bit
		mov	[display_font_style],di
		ret
make_vga_fg_color	endp

;============================================================================
; make_vga_font_mask
;	input	[display_char_dot_width]
;		[font_width_mask_table] (constant table)
;		[dot_offset]
;
;	return	[char_mask]
;		[char_mask_count]
;
make_vga_font_mask	proc	near
		assume	ds:VB_TEXT
		mov	al,[display_char_dot_width]
		dec	al
		xor	ah,ah
		shl	ax,1
		mov	si,ax
		mov	ax,vga_font_width_mask_table[si]
		mov	dl,al			;save low byte

		;
		;	Make char mask in byte
		;
		mov	cl,[dot_offset]
		shr	ax,cl

		mov	si,offset char_mask
		mov	[si],ah			;fist mask byte
		inc	si
		or	al,al			;Has 2nd byte?
		jz	make_vga_font_mask_1	;NO

		mov	[si],al			;2nd mask byte
		inc	si

		mov	ah,dl
		xor	al,al
		shr	ax,cl
		or	al,al			;Has 3rd byte?
		jz	make_vga_font_mask_1	;NO

		mov	[si],al			;3rd mask byte
		inc	si

make_vga_font_mask_1:
		mov	ax,si
		sub	ax,offset char_mask
		mov	[char_mask_count],al

		ret
make_vga_font_mask	endp


;============================================================================
; make_vga_column_limit : prevent row address not to wrap around
;	input	[char_mask_count]
;		[byte_offset]
;
;	return	[display_mask_count]
;
make_vga_column_limit	proc	near
		assume	ds:VB_TEXT
		;
		;	Check exceed row
		;
		mov	al,[char_mask_count]
		mov	[display_mask_count],al
		add	al,byte ptr [byte_offset]
		cmp	al,VGA_SCAN_LINE_SIZE
		jle	make_vga_column_limit_x

		sub	al,VGA_SCAN_LINE_SIZE
		sub	[display_mask_count],al

make_vga_column_limit_x:
		ret
make_vga_column_limit	endp


;============================================================================
; make_vga_font_image
;	input
;		DS:SI = source font pointer
;		DS:DI = target font image pointer
;		CL = dot offset
;		CH = display mask count
;		BL = scan line count
;		DX = font style
;
;	return
;
make_vga_font_image proc	near
		assume	ds:VB_TEXT
		cmp	bl,VGA_CHAR_HEIGHT
		ja	make_vga_font_image_x

		cld
		test	dx,ENLARGE_MASK
		jnz	make_vga_font_image_3	;jump if enlarge

make_vga_font_image_1:
		;
		;	Make font image normal
		;
		lodsb				;get font
		mov	ah,al
		xor	al,al
		shr	ax,cl

		mov	bh,ch			;display_mask_count
		mov	[di],ah
		inc	di
		dec	bh
		jz	make_vga_font_image_2

		mov	[di],al
		inc	di

make_vga_font_image_2:
		dec	bl
		jnz	make_vga_font_image_1
		jmp	make_vga_font_image_x

make_vga_font_image_3:
		;
		;	Make font image enlarged
		;
		lodsb				;get font

		push	bx
		mov	ah,al			;save low nibble
		shr	ah,1
		shr	ah,1
		shr	ah,1
		shr	ah,1
		mov	bl,ah
		xor	bh,bh
		mov	ah,vga_bit_map_table[bx]
		and	al,0Fh
		mov	bl,al
		mov	al,vga_bit_map_table[bx]
		pop	bx

		mov	dh,al			;save byte 2
		shr	ax,cl

		mov	bh,ch			;[display_mask_count]
		mov	[di],ah
		inc	di
		dec	bh
		jz	make_vga_font_image_4

		mov	[di],al
		inc	di
		dec	bh
		jz	make_vga_font_image_4

		mov	ah,dh
		xor	al,al
		shr	ax,cl
		mov	[di],al
		inc	di

make_vga_font_image_4:
		dec	bl
		jnz	make_vga_font_image_3
make_vga_font_image_x:
		ret

make_vga_font_image endp


;============================================================================
; set_write_mode : select graphic write
;	input	AL = 00 data unmodified
;		     08 data ANDed with latched data
;		     10 data ORed  with latched data
;		     18 data XORed with latched data
;
;	return	NONE
;
set_write_mode	proc	near
		assume	ds:VB_TEXT
		cmp	[select_monitor_type],COLOR_MONITOR
		jne	set_write_mode_x

		push	ax
		push	dx

		push	ax
		mov	dx,VGA_SEQUENCE_REG
		mov	ax,0f02h	;enable 4 memory maps
		out	dx,ax

		mov	dx,VGA_GRAPHIC_REG
		mov	ax,0205h	;write mode 2
		out	dx,ax

		pop	ax
		mov	ah,al		;AL = data mode
		mov	al,3		;select data mode
		out	dx,ax

		pop	dx
		pop	ax
set_write_mode_x:
		ret

set_write_mode	endp


;============================================================================
; recall write mode
;
recall_write_mode	proc	near
		assume	ds:VB_TEXT
		cmp	[select_monitor_type],COLOR_MONITOR
		jne	recall_write_mode_x

		push	ax
		push	dx

		mov	dx,VGA_SEQUENCE_REG
		mov	ax,0f02h	;enable 4 memory maps
		out	dx,ax

		mov	dx,VGA_GRAPHIC_REG
		mov	ax,0005h	;write mode 0
		out	dx,ax

		mov	ax,0003		;select data mode unmod mode
		out	dx,ax

		pop	dx
		pop	ax

recall_write_mode_x:
		ret

recall_write_mode	endp

;============================================================================
; clear_bit_mask_mcga : clear char mask with background color
;
;	input
;		CL = no. scan line to write
;		ES = video graphic segment
;		DI = scan line address
;		BP = scan line index
;
;		[display_bg_color]
;		[display_mask_count]
;		[char_width_mask]
;
clear_bit_mask_mcga	proc	near
		assume	ds:VB_TEXT
		test	[display_write_mode],OR_MODE
		jnz	clear_bit_mask_mcga_x

		mov	dl,[display_mask_count]

clear_bit_mask_mcga_1:
		xor	bx,bx			;char mask index
		mov	dh,ds:display_bg_color[bp]

clear_bit_mask_mcga_2:
		;	Clear byte with background color
		;
		mov	al,char_mask[bx]	;get char mask
		or	dh,dh			;Reserse?
		jz	clear_bit_mask_mcga_3

		;
		;	Clear reverse
		;
		or	es:[bx+di],al
		jmp	clear_bit_mask_mcga_4

clear_bit_mask_mcga_3:
		;
		;	Clear normal
		;
		not	al
		and	es:[bx+di],al

clear_bit_mask_mcga_4:
		inc	bl
		cmp	bl,dl			;[display_mask_count]
		jb	clear_bit_mask_mcga_2

		inc	bp			;next scan line
		add	di,VGA_SCAN_LINE_SIZE
		loop	clear_bit_mask_mcga_1

clear_bit_mask_mcga_x:
		ret

clear_bit_mask_mcga	endp


;============================================================================
; write_bit_mask_mcga : write character font
;	input
;		SI = pointer to font image
;		CL = no. scan line to write
;		ES = video graphic segment
;		DI = scan line address
;		BP = scan line index
;		[display_write_mode]
;		[display_bg_color]
;		[display_fg_color]
;		[display_mask_count]
;		[char_width_mask]
;
write_bit_mask_mcga	proc	near
		assume	ds:VB_TEXT

		mov	dl,[display_mask_count]

write_bit_mask_mcga_1:
		xor	bx,bx			;char mask index
		mov	dh,ds:display_bg_color[bp]

write_bit_mask_mcga_2:
		;
		;	Write background color
		;
		mov	al,[si]			;get font image
		mov	ah,char_mask[bx]	;get char mask

		test	[display_write_mode],OR_MODE
		jz	write_bit_mask_mcga_3	;Go if NOT OR mode

		and	al,ah			;cut mask
		xor	es:[bx+di],al		;get font image
		jmp	write_bit_mask_mcga_4

write_bit_mask_mcga_3:
		xor	al,dh			;handle reverse
		and	al,ah			;cut mask
		not	ah
		and	es:[bx+di],ah		;cut mask
		xor	es:[bx+di],al		;get font image

write_bit_mask_mcga_4:
		inc	si
		inc	bl
		cmp	bl,dl			;[display_mask_count]
		jb	write_bit_mask_mcga_2

		add	di,VGA_SCAN_LINE_SIZE
		loop	write_bit_mask_mcga_1

write_bit_mask_mcga_x:
		ret

write_bit_mask_mcga	endp


;============================================================================
; clear_row_bit_mask_mcga
;	input
;		BL = character height (scan line)
;		ES = video graphic segment
;		DI = scan line address
;		BP = byte offset
;		[bg_color]
;		[dot_offset_mask]
;
clear_row_bit_mask_mcga	proc	near
		assume	ds:VB_TEXT
		cld
		mov	dh,[dot_offset_mask]
		not	dh
		xor	al,al			;Clear value
		mov	si,di			;save current scan line
		mov	cx,[clear_offset_stop]	;byte size
		sub	cx,bp
		mov	bp,cx

clear_row_bit_mask_mcga_1:
		mov	di,si
		mov	cx,bp			;byte size

		jcxz	clear_row_bit_mask_mcga_3

		or	dh,dh
		jz	clear_row_bit_mask_mcga_2

		and	es:[di],dh		;clear first bytes

		inc	di
		dec	cx

clear_row_bit_mask_mcga_2:
		jcxz	clear_row_bit_mask_mcga_4
		rep	stosb			;clear to end of line

clear_row_bit_mask_mcga_3:
		mov	dl,[clear_offset_stop_mask]
		not	dl
		or	dl,dl
		jz	clear_row_bit_mask_mcga_4

		and	es:[di],dl		;clear last bytes

clear_row_bit_mask_mcga_4:
		add	si,VGA_SCAN_LINE_SIZE

		dec	bl
		jnz	clear_row_bit_mask_mcga_1

clear_row_bit_mask_mcga_x:
		ret

clear_row_bit_mask_mcga	endp


;============================================================================
; set_cursor_bit_mask_mcga
;	input
;		SI = cursor font image
;		CX = cursor height (scan line)
;		ES = video graphic segment
;		DI = scan line address
;		[cursor_color]
;		[cursor_mask_count]
;
set_cursor_bit_mask_mcga	proc	near
		assume	ds:VB_TEXT

		mov	dl,[cursor_mask_count]

set_cursor_bit_mask_mcga_1:
		xor	bx,bx			;char mask index

set_cursor_bit_mask_mcga_2:
		mov	al,[si]			;get font mask
		inc	si
		xor	es:[bx+di],al		;write foreground

		inc	bl
		cmp	bl,dl			;[cursor_mask_count]
		jb	set_cursor_bit_mask_mcga_2

		add	di,VGA_SCAN_LINE_SIZE
		loop	set_cursor_bit_mask_mcga_1

set_cursor_bit_mask_mcga_x:
		ret

set_cursor_bit_mask_mcga	endp


;============================================================================
; clear_bit_mask : clear char mask with background color
;
;	input
;		CL = no. scan line to write
;		ES = video graphic segment
;		DI = scan line address
;		BP = scan line index
;
;		[display_bg_color]
;		[display_mask_count]
;		[char_width_mask]
;
clear_bit_mask	proc	near
		assume	ds:VB_TEXT
		cmp	[select_monitor_type],COLOR_MONITOR
		je	clear_bit_mask_0
		jmp	clear_bit_mask_mcga

clear_bit_mask_0:
		test	[display_write_mode],OR_MODE
		jnz	clear_bit_mask_x

		mov	dx,VGA_GRAPHIC_REG
		mov	al,8			;bit mask register

clear_bit_mask_1:
		xor	bx,bx			;char mask index

clear_bit_mask_2:
		;	Clear byte with background color
		;
		mov	ah,char_mask[bx]	;get char mask
		out	dx,ax			;enable bit mask

		mov	ah,ds:display_bg_color[bp]
		xchg	es:[bx+di],ah		;write background

		inc	bl
		cmp	bl,[display_mask_count]
		jb	clear_bit_mask_2

		inc	bp			;next scan line
		add	di,VGA_SCAN_LINE_SIZE
		loop	clear_bit_mask_1

clear_bit_mask_x:
		ret

clear_bit_mask	endp


;============================================================================
; write_bit_mask : write character font
;	input
;		SI = pointer to font image
;		CL = no. scan line to write
;		ES = video graphic segment
;		DI = scan line address
;		BP = scan line index
;		[display_write_mode]
;		[display_bg_color]
;		[display_fg_color]
;		[display_mask_count]
;		[char_width_mask]
;
write_bit_mask	proc	near
		assume	ds:VB_TEXT
		cmp	[select_monitor_type],COLOR_MONITOR
		je	write_bit_mask_0
		jmp	write_bit_mask_mcga

write_bit_mask_0:

		mov	dx,VGA_GRAPHIC_REG
		mov	al,8			;bit mask register

write_bit_mask_1:
		xor	bx,bx			;char mask index

write_bit_mask_2:
		;
		;	Write background color
		;
		test	[display_write_mode],OR_MODE
		jnz	write_bit_mask_3	;Go if OR mode

		mov	ah,char_mask[bx]	;get char mask
		xor	ah,[si]			;cut forground bit
		out	dx,ax			;enable bit mask, AL = 8

		mov	ah,ds:display_bg_color[bp]
		xchg	es:[bx+di],ah		;write background

write_bit_mask_3:
		mov	ah,[si]			;get font mask
		inc	si
		out	dx,ax			;enable bit mask, AL = 8

		mov	ah,[display_fg_color]
		xchg	es:[bx+di],ah		;write foreground

		inc	bl
		cmp	bl,[display_mask_count]
		jb	write_bit_mask_2

		inc	bp			;next scan line
		add	di,VGA_SCAN_LINE_SIZE
		loop	write_bit_mask_1

write_bit_mask_x:
		ret

write_bit_mask	endp

;============================================================================
; clear_row_bit_mask
;	input
;		BL = character height (scan line)
;		ES = video graphic segment
;		DI = scan line address
;		BP = byte offset
;		[bg_color]
;		[dot_offset_mask]
;
clear_row_bit_mask	proc	near
		assume	ds:VB_TEXT

		cmp	[select_monitor_type],COLOR_MONITOR
		je	clear_row_bit_mask_0
		jmp	clear_row_bit_mask_mcga

clear_row_bit_mask_0:
		mov	dx,VGA_GRAPHIC_REG
		mov	al,8			;bit mask register

		mov	bh,[bg_color]
clear_row_bit_mask_1:
		push	di			;save current scan line
		mov	cx,[clear_offset_stop]	;byte size
		sub	cx,bp			;byte_offset
		jcxz	clear_row_bit_mask_4

		mov	ah,[dot_offset_mask]	;clear first byte
		cmp	ah,0FFh
		je	clear_row_bit_mask_2

		out	dx,ax
		mov	ah,bh			;background color
		xchg	es:[di],ah		;write background

		inc	di
		dec	cx

clear_row_bit_mask_2:
		jcxz	clear_row_bit_mask_4

		mov	ah,0FFh			;open all bit mask
		out	dx,ax

clear_row_bit_mask_3:
		mov	ah,bh			;background color
		xchg	es:[di],ah		;write background
		inc	di
		loop	clear_row_bit_mask_3

clear_row_bit_mask_4:
		mov	ah,[clear_offset_stop_mask]	;clear last byte
		cmp	ah,0h
		je	clear_row_bit_mask_5

		out	dx,ax
		mov	ah,bh			;background color
		xchg	es:[di],ah		;write background

clear_row_bit_mask_5:
		pop	di
		add	di,VGA_SCAN_LINE_SIZE

		dec	bl
		jz	clear_row_bit_mask_x
		jmp	clear_row_bit_mask_1

clear_row_bit_mask_x:
		ret

clear_row_bit_mask	endp


;============================================================================
; set_cursor_bit_mask
;	input
;		SI = cursor font image
;		CX = cursor height (scan line)
;		ES = video graphic segment
;		DI = scan line address
;		[cursor_color]
;		[cursor_mask_count]
;
set_cursor_bit_mask	proc	near
		assume	ds:VB_TEXT
		cmp	[select_monitor_type],COLOR_MONITOR
		je	set_cursor_bit_mask_0
		jmp	set_cursor_bit_mask_mcga

set_cursor_bit_mask_0:
		mov	dx,VGA_GRAPHIC_REG
		mov	al,8			;bit mask register

set_cursor_bit_mask_1:
		xor	bx,bx			;char mask index

set_cursor_bit_mask_2:
		mov	ah,[si]			;get font mask
		inc	si
		out	dx,ax			;enable bit mask, AL = 8

		mov	ah,[cursor_color]
		xchg	es:[bx+di],ah		;write foreground

		inc	bl
		cmp	bl,[cursor_mask_count]
		jb	set_cursor_bit_mask_2

		add	di,VGA_SCAN_LINE_SIZE
		loop	set_cursor_bit_mask_1

set_cursor_bit_mask_x:
		ret

set_cursor_bit_mask	endp



;============================================================================
; write_char_gr_vga
;	input	AL = character ASCII code
;		AH = font size select
;		DI = font style select
;		BX = character unit width
;		CX = unit column position
;		DX = row scan line
;		BP = base point to save register
;		DS = VB_TEXT segment
;
FG_COLOR_CHANGED	=	000000001b
ROW_CHANGED		=	000000010b
COLUMN_CHANGED		=	000000100b
FONT_SIZE_CHANGED	=	000001000b
FONT_STYLE_CHANGED	=	000010000b
FONT_MASK_CHANGED	=	000100000b

write_char_gr_vga	proc	near
		assume	ds:VB_TEXT
		;
		;	Compute font parameters
		;
		mov	[display_font_size],ah	;save size
		xor	ah,ah
		mov	[display_char],ax

		call	make_vga_fg_color
		xor	bl,bl			;keep changed information

		;
		;	Check foreground color changed
		;
		mov	al,[display_fg_color]
		cmp	al,[previous_fg_color]
		je	write_char_gr_vga_1
		mov	[previous_fg_color],al
		or	bl,FG_COLOR_CHANGED

write_char_gr_vga_1:;
		;	Check Row changed
		;
		cmp	dx,[previous_row]
		je	write_char_gr_vga_2

		mov	[previous_row],dx
		call	make_vga_row_address
		mov	[row_address],dx
		or	bl,ROW_CHANGED

write_char_gr_vga_2:;
		;	Check Column changed
		;
		cmp	cx,[previous_column]
		je	write_char_gr_vga_3

		mov	[previous_column],cx
		call	make_vga_column_address
		mov	byte ptr [byte_offset],cl
		mov	[dot_offset],ch
		or	bl,COLUMN_CHANGED

write_char_gr_vga_3:;
		;	Check font size changed
		;
		mov	al,[display_font_size]
		cmp	al,[previous_font_size]
		je	write_char_gr_vga_4

		mov	[previous_font_size],al
		call	make_vga_font_size
		or	bl,FONT_SIZE_CHANGED

write_char_gr_vga_4:;
		;	Check font style changed
		;
		mov	ax,[display_font_style]
		cmp	ax,[previous_font_style]
		jne	write_char_gr_vga_4a

		test	bl,FONT_SIZE_CHANGED
		jz	write_char_gr_vga_4b
write_char_gr_vga_4a:
		mov	[previous_font_style],ax
		call	make_vga_font_style
		or	bl,FONT_STYLE_CHANGED
write_char_gr_vga_4b:
		test	bl,FONT_STYLE_CHANGED+FG_COLOR_CHANGED
		jz	write_char_gr_vga_5
		call	make_vga_bg_color

write_char_gr_vga_5:;
		;	Check font mask changed
		;
		test	bl,FONT_SIZE_CHANGED+FONT_STYLE_CHANGED+COLUMN_CHANGED
		jz	write_char_gr_vga_6
		call	make_vga_font_mask
		or	bl,FONT_MASK_CHANGED

write_char_gr_vga_6:;
		;	Check column limit
		;
		test	bl,FONT_MASK_CHANGED+COLUMN_CHANGED
		jz	write_char_gr_vga_7
		call	make_vga_column_limit

write_char_gr_vga_7:;
		;	Check display code
		;
		test	bl,ROW_CHANGED+COLUMN_CHANGED
		jnz	write_char_gr_vga_7a
		call	make_char_code
		jmp	write_char_gr_vga_8

write_char_gr_vga_7a:;
		mov	ax,[display_char]
		mov	[previous_char],al
write_char_gr_vga_8:;
		;
		;	Find new address to write font
		;
		xor	ah,ah
		mov	al,byte ptr [byte_offset]
		add	ax,[row_address]
		mov	[display_row_address],ax

		;
		;	Get font pointer
		;
		mov	ax,[display_char]
		shl	ax,1
		add	ax,[display_font_pointer]
		mov	si,ax
		mov	si,word ptr [si]

		;
		;	Setup VGA memory
		;
		mov	al,0			;use data unmode mode
		call	set_write_mode

		mov	ax,VGA_GRAPHIC_SEGMENT
		mov	es,ax

write_char_gr_vga_9:;
		;	Get character image information
		;
		cld
		lodsb				;get font write mode
		mov	[display_write_mode],al

		;
		;	Clear scan line until start scan line
		;
		lodsb				;get start scan line
		add	al,[display_font_top_offset]
		mov	[display_scan_line_count],al	;start scan line
		mov	[display_scan_line_no],0	;start from top char

		or	al,al				;start at 0 ?
		jz	write_char_gr_vga_10		;yes

		xor	bx,bx
		mov	bl,[display_scan_line_no]
		mov	bp,bx				;save scan line index

		shl	bx,1
		mov	di,scan_line_offset_table[bx]
		add	di,[display_row_address]

		xor	cx,cx
		mov	cl,[display_scan_line_count]	;scan line count

		call	clear_bit_mask
		mov	al,[display_scan_line_count]	;start scan line
		add	[display_scan_line_no],al

write_char_gr_vga_10:
		;	Write font image
		;
		lodsb				;get font height
		or	al,al			;check scan line size
		jz	write_char_gr_vga_11

		mov	[display_scan_line_count],al
		mov	bl,al			;scan line count
		mov	ch,[display_mask_count]
		mov	cl,[dot_offset]
		mov	dx,[display_font_style]
		mov	di,offset display_font_image
		call	make_vga_font_image

		xor	bx,bx
		mov	bl,[display_scan_line_no]
		mov	bp,bx			;save scan line index

		shl	bx,1
		mov	di,scan_line_offset_table[bx]
		add	di,[display_row_address]

		mov	si,offset display_font_image
		xor	cx,cx
		mov	cl,[display_scan_line_count]	;scan line count
		call	write_bit_mask

		mov	al,[display_scan_line_count]	;start scan line
		add	[display_scan_line_no],al

write_char_gr_vga_11:;
		;	Clear scan line until char height
		;
		mov	al,VGA_CHAR_HEIGHT
		sub	al,[display_scan_line_no]
		jz	write_char_gr_vga_x

		mov	[display_scan_line_count],al	;start scan line
		xor	bx,bx
		mov	bl,[display_scan_line_no]
		mov	bp,bx			;save scan line index

		shl	bx,1
		mov	di,scan_line_offset_table[bx]
		add	di,[display_row_address]

		xor	cx,cx
		mov	cl,[display_scan_line_count]	;scan line count

		call	clear_bit_mask

write_char_gr_vga_x:
		call	recall_write_mode
		ret

write_char_gr_vga	endp

;============================================================================
; clear_row_gr_vga
;	input
;		CX = unit column position
;		DX = row scan line position
;		BP = base point to save register
;		DS = VB_TEXT segment
;
clear_row_gr_vga	proc	near
		assume	ds:VB_TEXT
		mov	al,0
		call	set_write_mode

		call	make_vga_row_address
		mov	di,dx

		call	make_vga_column_address
		xor	ah,ah
		mov	al,cl			;byte offset
		add	di,ax
		mov	bp,ax			;save in BP

		mov	al,0FFh			;make dot mask
		mov	cl,ch			;dot offset
		shr	al,cl
		mov	[dot_offset_mask],al

		mov	bl,VGA_CHAR_HEIGHT

		mov	ax,VGA_GRAPHIC_SEGMENT
		mov	es,ax
		mov	[clear_offset_stop],VGA_SCAN_LINE_SIZE
		mov	[clear_offset_stop_mask],0
		call	clear_row_bit_mask
		call	recall_write_mode
		ret

clear_row_gr_vga	endp

;============================================================================
; clear_lrow_gr_vga
;	input
;		AX = unit column stop position
;		CX = unit column start position
;		DX = row scan line position
;		BP = base point to save register
;		DS = VB_TEXT segment
;
clear_lrow_gr_vga	proc	near
		assume	ds:VB_TEXT
		call	make_vga_row_address
		mov	di,dx

		push	cx			;save start position
		mov	cx,ax
		call	make_vga_column_address
		xor	ah,ah
		mov	al,cl
		mov	[clear_offset_stop],ax
		mov	al,0FFh			;make dot mask
		mov	cl,8			; 8 dot
		sub	cl,ch
		shl	al,cl
		mov	[clear_offset_stop_mask],al

		pop	cx			;recall start position
		call	make_vga_column_address
		xor	ah,ah
		mov	al,cl			;byte offset
		add	di,ax
		mov	bp,ax			;save in BP

		mov	al,0FFh			;make dot mask
		mov	cl,ch			;dot offset
		shr	al,cl
		mov	[dot_offset_mask],al

		mov	bl,VGA_CHAR_HEIGHT

		mov	ax,VGA_GRAPHIC_SEGMENT
		mov	es,ax

		mov	al,0
		call	set_write_mode
		call	clear_row_bit_mask
		call	recall_write_mode
		ret

clear_lrow_gr_vga	endp


;============================================================================
; set_cursor_gr_vga
;	input
;		CX = unit column position
;		DX = row scan line position
;		BP = base point to save register
;		DS = VB_TEXT segment
;
set_cursor_gr_vga	proc	near
		assume	ds:VB_TEXT
		;
		;	Check Row changed
		;
		cmp	dx,[previous_cursor_row]
		je	set_cursor_gr_vga_1

		mov	[previous_cursor_row],dx
		call	make_vga_row_address
		mov	[cursor_row_address],dx

set_cursor_gr_vga_1:;
		;	Check Column changed
		;
		cmp	cx,[previous_cursor_column]
		je	set_cursor_gr_vga_2

		mov	[previous_cursor_column],cx
		call	make_vga_column_address
		mov	[cursor_byte_offset],cl
		mov	[cursor_dot_offset],ch

		cmp	ch,[previous_cursor_dot_offset]
		je	set_cursor_gr_vga_2

		mov	[previous_cursor_dot_offset],ch
		;
		;	Find cursor mask count
		;
		mov	al,VGA_CURSOR_DOT_WIDTH
		add	al,[cursor_dot_offset]
		mov	ch,1			;default cursor mask count
		cmp	al,8			;exceed byte?
		jbe	set_cursor_gr_vga_1a
		mov	ch,2			;2 byte

set_cursor_gr_vga_1a:
		mov	[cursor_mask_count],ch
		mov	bl,VGA_CURSOR_HEIGHT	;scan line count
		mov	cl,[cursor_dot_offset]
		mov	dx,0			;Normal display_font_style
		mov	di,offset display_cursor_image
		mov	si,offset cursor_font_image
		call	make_vga_font_image

set_cursor_gr_vga_2:;
		;
		;	Find new address to write cursor
		;
		xor	ah,ah
		mov	al,[cursor_byte_offset]
		add	ax,[cursor_row_address]
		mov	di,ax

		mov	al,18h			;use XOR mode
		call	set_write_mode

		mov	si,offset display_cursor_image
		mov	cx,VGA_CURSOR_HEIGHT

		mov	ax,VGA_GRAPHIC_SEGMENT
		mov	es,ax

		call	set_cursor_bit_mask

set_cursor_gr_vga_x:
		call	recall_write_mode
		ret

set_cursor_gr_vga	endp


;============================================================================
;
;	* Set Color *
;	-------------
;		Set default foreground & background color
;
;	Input	: BH = background color
;		  BL = foreground color
;
;	Output	: None
;
;============================================================================
set_color_gr_vga	proc	near

		cmp	[select_monitor_type],COLOR_MONITOR
		je	set_color_1

		;
		;	For monochrome monitor
		;
		mov	[bg_color],BLACK_COLOR	;background = black
		mov	[fg_color],WHITE_COLOR	;foreground = white
		jmp	set_color_x

set_color_1:	;
		;	For color monitor
		;
		mov	[fg_color],bl
		mov	[bg_color],bh

set_color_x:	;
		;	Reset previous variables
		;
		mov	[previous_font_style],-1
		xor	ax,ax			;set flag OK.

		ret

set_color_gr_vga	endp


;============================================================================
;
;	Init EGA mode
;
;============================================================================
init_gr_ega	proc	near
		mov	ax,10h
		int	10h
		ret
init_gr_ega	endp

;============================================================================
;
;	Init MCGA mode
;
;============================================================================
init_gr_mcga	proc	near
		mov	ax,11h
		int	10h
		ret
init_gr_mcga	endp

;============================================================================
;
;	Init VGA mode
;
;============================================================================
init_gr_vga	proc	near
		mov	ax,12h
		int	10h
		ret
init_gr_vga	endp

;============================================================================
;
;	Exit VGA mode
;
;============================================================================
exit_gr_vga	proc	near
		mov	ax,3
		int	10h
		ret
exit_gr_vga	endp

;============================================================================
;
;	Setup VGA
;
;	Purpose: Setup some useful data for VGA adapter
;
;============================================================================
setup_vga	proc	near

		mov	ax,VB_TEXT
		mov	ds,ax
		assume	ds:VB_TEXT

		;
		;	Select graphic mode for VGA adapter
		;
		mov	[write_char_ptr],offset write_char_gr_vga
		mov	[clear_row_ptr],offset clear_row_gr_vga
		mov	[clear_lrow_ptr],offset clear_lrow_gr_vga
		mov	[set_cursor_ptr],offset set_cursor_gr_vga
		mov	[set_color_ptr],offset set_color_gr_vga

		;
		;	For test only
		;
		mov	[init_mode_ptr],offset init_gr_vga
		mov	[exit_mode_ptr],offset exit_gr_vga

		mov	[reverse_color],VGA_REVERSE_COLOR
		mov	[cursor_color],VGA_CURSOR_COLOR
		mov	[active_crt_mode],VGA_GRAPHIC_MODE
		mov	[select_monitor_type],COLOR_MONITOR

;
; Fource use mode EGA 17 row
;
;		mov	[active_crt_mode],EGA_GRAPHIC_MODE
		mov	[active_crt_mode],VGA_GRAPHIC_MODE
		ret

setup_vga	endp


;============================================================================
;
;	Setup MCGA
;
;	Purpose: Setup some useful data for MCGA adapter
;
;============================================================================
setup_mcga	proc	near

		call	setup_vga

		mov	[reverse_color],MCGA_REVERSE_COLOR
		mov	[cursor_color],MCGA_CURSOR_COLOR
		mov	[active_crt_mode],MCGA_GRAPHIC_MODE
		mov	[select_monitor_type],MONO_MONITOR
		ret

setup_mcga	endp

;============================================================================
;
;	Setup EGA
;
;	Purpose: Setup some useful data for MCGA adapter
;
;============================================================================
setup_ega	proc	near

		call	setup_vga

		mov	[reverse_color],VGA_REVERSE_COLOR
		mov	[cursor_color],VGA_CURSOR_COLOR
		mov	[active_crt_mode],EGA_GRAPHIC_MODE
		mov	[select_monitor_type],COLOR_MONITOR
		ret

setup_ega	endp

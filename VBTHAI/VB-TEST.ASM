;============================================================================
;
;	Module	: VB-TEST.ASM
;	Purpose : Provide Video Graphics Routines
;
;	Written by	: Supoat Satirapiputkun
;
;============================================================================

last_key	db	0dh		;CR
save_crt	db	0
cur_row		dw	0
cur_col		dw	0
cur_bg_color	db	3
cur_fg_color	db	1
dot_size	dw	51		;dot size = 51 for VGA,46 for TGA
test_font_size_table	label	word
		dw	CPI_10_UNIT_SIZE
		dw	CPI_12_UNIT_SIZE
		dw	CPI_17_UNIT_SIZE
		dw	CPI_20_UNIT_SIZE
		dw	CPI_15_UNIT_SIZE

;============================================================================
; wait_key
;
wait_key	proc	near
		push	ax
		cmp	cs:last_key,0dh		;Is it CR?
		jne	wait_key1
		mov	ax,0
		int	16h
		mov	cs:last_key,al		;save
		cmp	al,1bh
		jne	wait_key1
		jmp	test_main_x
wait_key1:
		pop	ax
		ret
wait_key	endp

;============================================================================
; get_size
;	input	AH = font size
;		DI = font style
;	return	BX = unit size
;
get_size	proc	near
		mov	bl,ah
		and	bx,7
		shl	bx,1
		mov	bx,test_font_size_table[bx]
		test	di,ENLARGE_MASK
		jz	get_size_x
		shl	bx,1
get_size_x:
		ret
get_size	endp


;============================================================================
; show_error
;
show_error	proc	near
		push	ax
		push	cx
		mov	cx,10
show_error_1:
		push	cx
		mov	ah,0Eh		;write tty
		mov	al,BEL
		int	10h
		pop	cx
		loop	show_error_1

		pop	ax
		pop	cx
		ret
show_error	endp


;============================================================================
; get_next_char
;	AL = current character
;	CX = current unit position
;
get_next_char	proc	near
		add	al,1
		cmp	al,0d0h			;only middle char
		jb	get_next_char_1x
		mov	al,0
get_next_char_1x:
		ret

		push	es
		push	cx
		push	bx
		mov	bx,40h
		mov	es,bx

get_next_char_1:
		xor	bx,bx
		mov	bl,al
		shl	bx,1
		shl	bx,1

get_next_char_1a:
		or	bx,bx
		dec	bx
		jnz	get_next_char_1a

		mov	bx,06ch			;Timer counter
		add	cx,es:[bx]
		add	cx,es:[bx+2]
		xor	bl,bh
		add	al,bl

		cmp	al,0d0h			;only middle char
		ja	get_next_char_1

		pop	bx
		pop	cx
		pop	es
		ret
get_next_char	endp


;============================================================================
; show_color_page
;
show_color_page	proc	near
		push	di
		push	si
		push	dx
		push	cx
		push	bx
		push	ax

		mov	ax,cs
		mov	ds,ax
		assume	ds:VB_TEXT

		mov	bh,0
		mov	bl,7
		mov	cur_bg_color,bh
		mov	cur_fg_color,bl
		call	[set_color_ptr]

		mov	dx,0			;row 0
		mov	di,0			;style
		mov	cx,0			;unit column 0
		mov	bx,CPI_10_UNIT_SIZE
		mov	ah,0
		call	get_size

show_color_page_1:
		mov	al,NUL

show_color_page_2:
		push	ax
		push	bx
		push	cx
		push	dx
		push	si
		push	di
		call	[write_char_ptr]
		pop	di
		pop	si
		pop	dx
		pop	cx
		pop	bx
		pop	ax

		call	get_next_char		;next char
		add	cx,bx
		cmp	cx,MAX_SCREEN_UNIT
		jb	show_color_page_2

		mov	cx,0
		add	di,01000h		;next fg color
		add	dx,19
		cmp	dx,480
		jbe	show_color_page_1

		pop	ax
		pop	bx
		pop	cx
		pop	dx
		pop	si
		pop	di
		ret
show_color_page	endp

;============================================================================
; show_gr_page
;	BH = bg_color
;	BL = fg_color
;	DI = font style
;	AH = font size
;
show_gr_page	proc	near
		push	di
		push	si
		push	dx
		push	cx
		push	bx
		push	ax

		push	ax

		mov	ax,cs
		mov	ds,ax
		assume	ds:VB_TEXT

		mov	cur_bg_color,bh
		mov	cur_fg_color,bl
		call	[set_color_ptr]

		pop	ax
		call	get_size
		mov	al,NUL
		mov	cx,0			;unit column 0
		mov	dx,0			;row 0

show_gr_page_1:
		push	ax
		push	bx
		push	cx
		push	dx
		push	si
		push	di
		call	[write_char_ptr]
		pop	di
		pop	si
		pop	dx
		pop	cx
		pop	bx
		pop	ax

		call	get_next_char		;next char
		add	cx,bx
		cmp	cx,MAX_SCREEN_UNIT
		jb	show_gr_page_1

		mov	cx,0
		add	dx,19			;font height
		cmp	dx,480
		jbe	show_gr_page_1

		pop	ax
		pop	bx
		pop	cx
		pop	dx
		pop	si
		pop	di
		ret
show_gr_page	endp

;============================================================================
; show_normal_page
;
show_normal_page	proc	near
		push	ax
		push	bx
		push	cx
		push	di

		mov	ah,CPI_10
		mov	bh,BLUE_COLOR
		mov	bl,YELLOW_COLOR
		mov	di,(YELLOW_COLOR shl 12)
		call	show_gr_page

		pop	di
		pop	cx
		pop	bx
		pop	ax
		ret
show_normal_page	endp

;============================================================================
; show_font_style
; input	DI = font style
show_font_style	proc	near
		push	ax
		push	bx
		push	cx
		push	di

		mov	ah,CPI_10
		mov	bh,RED_COLOR
		mov	bl,GREEN_COLOR
		or	di,(YELLOW_COLOR shl 12)
		call	show_gr_page
		call	wait_key

		pop	di
		pop	cx
		pop	bx
		pop	ax
		ret
show_font_style	endp

;============================================================================
; show_size_page
;	input	DI = font style
;
show_size_page	proc	near

		call	show_normal_page
		mov	ah,CPI_12
		mov	bh,BROWN_COLOR
		mov	bl,WHITE_COLOR
		push	di
		and	di,0FFFh
		or	di,(BLACK_COLOR shl 12)
		call	show_gr_page
		pop	di
		call	wait_key

;		call	show_normal_page
		mov	ah,CPI_15
		mov	bh,GREEN_COLOR
		mov	bl,LIGHT_RED_COLOR
		push	di
		and	di,0FFFh
		or	di,(BLACK_COLOR shl 12)
		call	show_gr_page
		pop	di
		call	wait_key

;		call	show_normal_page
		mov	ah,CPI_17
		mov	bh,BLACK_COLOR
		mov	bl,CYAN_COLOR
		push	di
		and	di,0FFFh
		or	di,(BLACK_COLOR shl 12)
		call	show_gr_page
		pop	di
		call	wait_key

;		call	show_normal_page
		mov	ah,CPI_20
		mov	bh,WHITE_COLOR
		mov	bl,GREEN_COLOR
		push	di
		and	di,0FFFh
		or	di,(BLACK_COLOR shl 12)
		call	show_gr_page
		pop	di
		call	wait_key

		ret
show_size_page	endp

;============================================================================
; test_clear_row
;
test_clear_row	proc	near

		mov	bh,WHITE_COLOR
		mov	bl,RED_COLOR
		call	[set_color_ptr]

		xor	dx,dx			;row 0
		xor	cx,cx			;column 0

test_clear_row_1:
		push	cx
		push	dx
		call	[clear_row_ptr]
		pop	dx
		pop	cx
		add	cx,500
		add	dx,19
		cmp	dx,480
		jb	test_clear_row_1


		ret
test_clear_row	endp


;============================================================================
; test_clear_lrow
;
test_clear_lrow	proc	near

		mov	bh,WHITE_COLOR
		mov	bl,WHITE_COLOR
		call	[set_color_ptr]

		xor	dx,dx			;row 0
		mov	cx,INCH_UNIT_SIZE*7	;column
		mov	ax,[dot_size]		;dot size

test_clear_lrow_1:
		push	ax
		push	cx
		push	dx
		add	ax,cx
		call	[clear_lrow_ptr]
		pop	dx
		pop	cx
		pop	ax
		add	ax,[dot_size]	;1 vga dot
		add	dx,19
		cmp	dx,480
		jb	test_clear_lrow_1


		ret
test_clear_lrow	endp


;============================================================================
;
;	* Test Main *
;	-------------
;
test_main	proc	near
		mov	ax,cs
		mov	ds,ax
		mov	es,ax
		assume	ds:VB_TEXT
		mov	ah,0fh			;Check crt mode
		int	10h
		mov	save_crt,al
		cmp	al,7			;Is monochrome?
		jne	test_main_1

		mov	ax,0			;graphic mode
		mov	bl,MONO_MONITOR
		call	setup_tga		;set graphic mode
		mov	[dot_size],46
		jmp	test_main_2

test_main_1:
		mov	ax,0			;graphic mode
		mov	bl,COLOR_MONITOR
		call	setup_vga		;set graphic mode
;		call	setup_mcga		;set graphic mode
		mov	[dot_size],51

test_main_2:
		call	[init_mode_ptr]

		call	show_normal_page
		call	wait_key

		call	test_clear_row
		call	wait_key

		call	show_normal_page
		call	test_clear_lrow
		call	wait_key

test_main_3:
;;		jmp	test_main_4

		mov	di,NORMAL_FONT_STYLE+ENLARGE_MASK
		call	show_font_style

		mov	di,NORMAL_FONT_STYLE+SUPER_SCRIPT_MASK
		call	show_font_style

		mov	di,NORMAL_FONT_STYLE+SUB_SCRIPT_MASK
		call	show_font_style

		mov	di,NORMAL_FONT_STYLE+UNDERLINE_MASK
		call	show_font_style

		mov	di,NORMAL_FONT_STYLE
		call	show_size_page

		mov	di,SUPER_SCRIPT_MASK+REVERSE_MASK
		call	show_size_page

		mov	di,SUB_SCRIPT_MASK
		call	show_size_page

		mov	di,SUPER_SCRIPT_MASK+ENLARGE_MASK
		call	show_size_page

		mov	di,SUB_SCRIPT_MASK+ENLARGE_MASK
		call	show_size_page
test_main_4:

test_main_x:
		call	[exit_mode_ptr]

		mov	ax,4c00h
		int	21h
test_main	endp

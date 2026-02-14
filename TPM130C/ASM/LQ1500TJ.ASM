PAGE    62,132
TITLE   TSM THAI PRINTER DRIVER : JUSIFY PROCESS MODULE

;**************************************************************************
;
;	Program:	Printer interrupt (int 17h)
;			(to support 3-level thai characters)
;
;			--------------------------------
;			For Epson's LQ1500 printers.
;			--------------------------------
;
;	Module :	Justify process			LQ1500TJ.ASM
;			(other modules are	Buffer process
;							LQ1500TB.ASM
;						Printer process
;							PRINT17T.ASM
;						Download Module
;							LQ1500TD.ASM
;						Control code process
;							LQ1500TC.ASM)
;	written:	02/24/88
;	by     :	Chuchart Chaiboonruang
;	For    :	Sahaviriya Infortech Company
;
;	Update :
;
;**************************************************************************

;************************** CONSTANTS SECTION *****************************
;
;**************************************************************************

include	tpm.inc

;************* VARS SECTION *******************************************

code    segment	para	public	'code'
	assume  cs:code,ds:code

;******************************** data section *****************************

public	line_mode_array

justify_table	label	word
		dw	left_justify_entry
		dw	centering_entry
		dw	right_justify_entry
		dw	full_justify_entry

line_mode_array_prefix	db	0		;for faster cmp method in
						;print 2nd underline proc.
line_mode_array		db	LINE_BUFF_SZ dup(0),0
ins_buffer_ptr		dw	?
not_ins_buff_ptr	dw	?
effective_right_margin	dw	?
number_column_print	dw	?
column_print_remain	db	0
remain_column		dw	?
remain_column_1		db	0
start_column_ptr	dw	?
mode_para_ptr		db	0
number_byte_insert	dw	?
right_just_ins_mode	db	?
blank_found		db	FALSE
first_skip_found	db	FALSE
fill_sp_column		dw	0
fill_sp_remain		db	0
front_sp_column		dw	0
front_sp_remain		db	0

column_width_mode	label	byte
			db	00000000b
			db	00000001b
			db	00000100b
			db	00000101b
			db	00100000b
			db	00100001b
			db	00100100b
			db	00100101b
			db	00000010b
			db	00000011b
			db	00000110b
			db	00000111b
			db	00100010b
			db	00100011b
			db	00100110b
			db	00100111b

;-------------- EXTERNALS  ----------------

extrn	line_0_buff:byte
extrn	line_1_buff:byte
extrn	line_2_buff:byte
extrn	line_0_num:word
extrn	line_1_num:word
extrn	line_2_num:word
extrn	line_0_flag_array:byte
extrn	line_1_flag_array:byte
extrn	line_2_flag_array:byte
extrn	right_margin:byte
extrn	left_margin:byte
extrn	effective_master_style:byte
extrn	effective_print_style:word
extrn	justify_mode_data:byte
extrn	curr_print_col:word
extrn	column_width_vary:byte

;******************************** code section *****************************
;
;***************************************************************************

;------------ PUBLIC ROUTINES -----------------

public	justify_texts
public	center_justify_process
public	right_justify_process
public	full_justify_process
public	find_number_column_print
public	insert_mode_array

justify_texts	proc	near
	push	dx
	xor	bh,bh
	mov	bl,[justify_mode_data]
	cmp	bl,0
	jl	set_left_justify
	cmp	bl,3
	jle	jump_justify_mode
set_left_justify:
	mov	bl,0
jump_justify_mode:
	mov	si,offset justify_table
	shl	bx,1
	jmp	word ptr [si][bx]

left_justify_entry:
	call	left_justify_process
	jmp	justify_texts_exit
centering_entry:
	call	center_justify_process
	mov	ax,[line_1_num]
	mov	[curr_print_col],ax
	jmp	justify_texts_exit
right_justify_entry:
	call	right_justify_process
	mov	ax,[line_1_num]
	mov	[curr_print_col],ax
	jmp	justify_texts_exit
full_justify_entry:
	call	full_justify_process
	mov	ax,[line_1_num]
	mov	[curr_print_col],ax
justify_texts_exit:
	pop	dx
	ret
justify_texts	endp

;----------------------------------------------------------------------------

left_justify_process	proc	near
	ret
left_justify_process	endp

;----------------------------------------------------------------------------

center_justify_process	proc	near
	push	ds
	pop	es
	xor	ah,ah
	mov	al,[right_margin]
	sub	al,[left_margin]
	mov	cl,100
	mul	cl
	mov	[effective_right_margin],ax
	call	find_last_non_blank
	mov	cx,[line_1_num]
	jcxz	center_justify_exit
	call	find_number_column_print
	mov	[fill_sp_column],0
	mov	[fill_sp_remain],0
	mov	ax,[effective_right_margin]
	cmp	ax,[number_column_print]
	jl	center_justify_exit
	jg	center_justify_0
	cmp	[column_print_remain],0
	je	center_justify_2
	jmp	center_justify_exit
center_justify_0:
	sub	ax,[number_column_print]
	cmp	[column_print_remain],0
	je	center_justify_1
	mov	bl,100
	sub	bl,[column_print_remain]
	add	[fill_sp_remain],bl
	dec	ax
center_justify_1:
	add	[fill_sp_column],ax
center_justify_2:
	call	find_total_space_column
	call	right_justify_0
center_justify_exit:
	ret
center_justify_process	endp

;----------------------------------------------------------------------------

right_justify_process	proc	near
	push	ds
	pop	es
	xor	ah,ah
	mov	al,[right_margin]
	sub	al,[left_margin]
	mov	cl,100
	mul	cl
	mov	[effective_right_margin],ax
	call	find_last_non_blank
	mov	cx,[line_1_num]
	jcxz	right_justify_exit
	call	find_number_column_print
	mov	ax,[effective_right_margin]	
	cmp	ax,[number_column_print]
	jl	right_justify_exit
	sub	ax,[number_column_print]
	mov	[remain_column],ax
	cmp	[column_print_remain],0
	jg	right_justify_4
	mov	[remain_column_1],0
	jmp	right_justify_0
right_justify_4:
	mov	al,100
	sub	al,[column_print_remain]
	mov	[remain_column_1],al
	dec	[remain_column]
right_justify_0:
	cmp	[remain_column],0
	jle	right_justify_exit
	mov	si,offset line_mode_array
	mov	al,byte ptr [si]
	mov	[right_just_ins_mode],al
	call	find_mode_pointer
	call	read_width_variable
	mov	dl,ah
	xor	ah,ah
	mov	cl,100
	mul	cl
	add	al,dl
	jnc	right_justify_1
	inc	ah
right_justify_1:
	mov	bx,ax			; store number width per column
	mov	ax,[remain_column]
	mov	cx,100
	mul	cx
	mov	cl,[remain_column_1]
	xor	ch,ch
	add	ax,cx
	jnc	right_justify_2
	inc	dx
right_justify_2:
	mov	cx,bx
	div	cx
	mov	[number_byte_insert],ax
	call	check_inc_insert		; !!!!!
right_justify_3:
	call	ins_left_blank_buffer
	mov	ax,[number_byte_insert]
	add	[line_1_num],ax
right_justify_end:
	call	fill_terminate_code
right_justify_exit:
	ret
right_justify_process	endp

;----------------------------------------------------------------------------

full_justify_process	proc	near
	push	ds
	pop	es
	mov	[ins_buffer_ptr],0
	mov	[not_ins_buff_ptr],0
	mov	[first_skip_found],FALSE
	xor	ah,ah
	mov	al,[right_margin]
	sub	al,[left_margin]
	mov	cl,100
	mul	cl
	mov	[effective_right_margin],ax
	call	find_first_non_blank
	call	find_last_non_blank
full_justify_start:
	mov	cx,[line_1_num]
	jcxz	full_justify_end
	call	find_number_column_print
	mov	ax,[effective_right_margin]	
	cmp	ax,[number_column_print]
	jle	full_justify_end
	sub	ax,[number_column_print]
	mov	[remain_column],ax
	cmp	[column_print_remain],0
	jle	full_justify_1
	mov	al,100
	sub	al,[column_print_remain]
	mov	[remain_column_1],al
	dec	[remain_column]
full_justify_1:
	cmp	[ins_buffer_ptr],0
	jne	full_justify_2
	call	set_ins_buffer_ptr
	cmp	[blank_found],TRUE
	je	full_justify_3
	jmp	full_justify_end
full_justify_2:
	call	find_next_ins_ptr
	cmp	[blank_found],TRUE
	je	full_justify_3
	mov	[ins_buffer_ptr],0
	jmp	full_justify_4
full_justify_3:
	call	fill_blank_in_buffer
	jnc	full_justify_4
	cmp	[first_skip_found],TRUE
	jne	full_justify_skip
	mov	[first_skip_found],FALSE
	jmp	full_justify_4
full_justify_skip:
	mov	ax,[ins_buffer_ptr]
	cmp	ax,[not_ins_buff_ptr]
	jne	full_justify_4
	jmp	full_justify_end
full_justify_4:
	jmp	full_justify_start
full_justify_end:
	call	fill_terminate_code
full_justify_exit:
	ret
full_justify_process	endp

;----------------------------------------------------------------------------

find_first_non_blank	proc	near
	xor	bx,bx
	mov	cx,[line_1_num]
	jcxz	ff_exit
	lea	si, line_1_buff
	cld
ff_loop:
	lodsb
	and	al, 7fh
	cmp	al, BLANK
	jne	ff_exit
	cmp	line_0_buff[bx], BLANK
	jne	ff_exit
	cmp	line_2_buff[bx], BLANK
	jne	ff_exit
	inc	bx
	loop	ff_loop
ff_exit:
	mov	[start_column_ptr],bx
	ret
find_first_non_blank	endp

;----------------------------------------------------------------------------

find_last_non_blank	proc	near
	xor	bx,bx
	mov	cx,[line_1_num]
	jcxz	fl_return
	lea	si, line_1_buff
	mov	bx,cx
	dec	bx
	add	si,bx
	std
fl_loop:
	lodsb
	and	al, 7fh
	cmp	al, BLANK
	jne	fl_end
	cmp	line_0_buff[bx], BLANK
	jne	fl_end
	cmp	line_2_buff[bx], BLANK
	jne	fl_end
	dec	bx
	loop	fl_loop
	jmp	fl_exit
fl_end:
	add	si, 2
	mov	byte ptr [si], CLOSE
fl_exit:
	mov	cx, [line_1_num]
	inc	bx
	mov	[line_1_num], bx
	call	change_last_ctrl_code
fl_return:
	ret
find_last_non_blank	endp

;----------------------------------------------------------------------------

change_last_ctrl_code	proc	near
	sub	cx,bx
	jcxz	change_last_exit
	inc	cx
	mov	si,offset line_0_flag_array
	call	sum_number_ctrl_code
	mov	si,offset line_1_flag_array
	call	sum_number_ctrl_code
	mov	si,offset line_2_flag_array
	call	sum_number_ctrl_code
change_last_exit:
	ret
change_last_ctrl_code	endp

;----------------------------------------------------------------------------

sum_number_ctrl_code	proc	near
	push	cx
	xor	ah,ah
	add	si,[line_1_num]
	cld
sum_number_loop:
	lodsb
	add	ah,al
	loop	sum_number_loop
	pop	cx
	sub	si,cx
	mov	byte ptr [si],ah
	ret
sum_number_ctrl_code	endp

;----------------------------------------------------------------------------

find_number_column_print	proc	near
	mov	[number_column_print],0
	mov	[column_print_remain],0
	mov	si,offset line_mode_array
	cld
find_right_column:
	lodsb
	call	find_mode_pointer
	call	read_width_variable
	mov	dl,[column_print_remain]
	add	dl,ah
	cmp	dl,100
	jb	store_right_column
	sub	dl,100
	inc	al
store_right_column:
	mov	[column_print_remain],dl
	xor	ah,ah
	add	[number_column_print],ax
	loop	find_right_column
find_right_column_exit:
	ret
find_number_column_print	endp

;----------------------------------------------------------------------------

read_width_variable	proc	near
	xor	bh,bh
	mov	bl,[mode_para_ptr]
	shl	bl,1
	mov	ax,word ptr column_width_vary[bx]
	ret
read_width_variable	endp

;----------------------------------------------------------------------------

find_mode_pointer	proc	near
	push	cx
	push	si
	mov	si,offset column_width_mode
	mov	cx,16

	;	turn off unneeded bits.

	test	al, N_BIT
	jz	fm_1
	and	al, not C_BIT
fm_1:
	test	al, P15_BIT
	jz	fm_2
	and	al, not (E_BIT + C_BIT)
fm_2:
	and	al, P15_BIT + DW_BIT + C_BIT + E_BIT
	mov	ah, al
	xor	bl, bl
find_mode_loop:
	lodsb
	cmp	al,ah
	je	find_mode_ok
	inc	bl
	loop	find_mode_loop
	mov	bl,0
find_mode_ok:
	mov	[mode_para_ptr],bl
	pop	si
	pop	cx
	ret
find_mode_pointer	endp

;----------------------------------------------------------------------------

set_ins_buffer_ptr	proc	near
	mov	bx,[line_1_num]
	mov	[ins_buffer_ptr],bx
	call	find_next_ins_ptr
	ret
set_ins_buffer_ptr	endp

;----------------------------------------------------------------------------

find_next_ins_ptr	proc	near
	mov	[blank_found], FALSE
	mov	ax, [ins_buffer_ptr]
	dec	ax
	mov	bx, ax
	lea	si, line_1_buff
	add	si, ax
	std
find_ins_ptr:
	lodsb
	and	al, 7fh
	cmp	al, BLANK
	jne	fn_1
	cmp	line_0_buff[bx], BLANK
	jne	fn_1
	cmp	line_2_buff[bx], BLANK
	je	update_ins_ptr
fn_1:
	cmp	[blank_found],TRUE
	jne	find_ins_ptr_cont
	jmp	find_ins_ptr_exit
update_ins_ptr:
	mov	[ins_buffer_ptr],bx
	mov	[blank_found],TRUE
find_ins_ptr_cont:
	dec	bx
	cmp	bx,[start_column_ptr]
	jle	find_ins_ptr_exit
	jmp	find_ins_ptr
find_ins_ptr_exit:
	ret
find_next_ins_ptr	endp

;----------------------------------------------------------------------------

fill_blank_in_buffer	proc	near
	mov	dx,[ins_buffer_ptr]
	mov	cx,[line_1_num]
	sub	cx,dx
	dec	cx
	jcxz	fill_blank_exit
fill_blank_start:
	call	fill_mode_line
	jnc	fill_blank_cont
	cmp	[not_ins_buff_ptr],0
	jne	fill_blank_skip
	mov	dx,[ins_buffer_ptr]
	mov	[not_ins_buff_ptr],dx
	mov	[first_skip_found],TRUE
fill_blank_skip:
	stc
	jmp	fill_blank_exit
fill_blank_cont:
	mov	[not_ins_buff_ptr], 0
	call	fill_line_0_buffer
	call	fill_line_1_buffer
	call	fill_line_2_buffer
	call	fill_line_0_flag
	call	fill_line_1_flag
	call	fill_line_2_flag
	inc	[line_1_num]
	clc
fill_blank_exit:
	ret
fill_blank_in_buffer	endp

;----------------------------------------------------------------------------

fill_line_0_buffer	proc	near
	push	cx
	mov	si,offset line_0_buff
	add	si,[line_1_num]
	mov	di,si
	dec	si
	std
	rep	movsb
	mov	al,BLANK
	stosb
	pop	cx
	ret
fill_line_0_buffer	endp

;----------------------------------------------------------------------------

fill_line_1_buffer	proc	near
	push	cx
	mov	si,offset line_1_buff
	add	si,[line_1_num]
	mov	di,si
	dec	si
	std
	rep	movsb
	mov	al,BLANK
	stosb
	pop	cx
	ret
fill_line_1_buffer	endp

;----------------------------------------------------------------------------

fill_line_2_buffer	proc	near
	push	cx
	mov	si,offset line_2_buff
	add	si,[line_1_num]
	mov	di,si
	dec	si
	std
	rep	movsb
	mov	al,BLANK
	stosb
	pop	cx
	ret
fill_line_2_buffer	endp

;----------------------------------------------------------------------------

fill_line_0_flag	proc	near
	push	cx
	mov	si,offset line_0_flag_array
	add	si,[line_1_num]
	mov	di,si
	inc	di
	inc	cx
	std
	rep	movsb
	mov	al,ZERO
	stosb
	pop	cx
	ret
fill_line_0_flag	endp

;----------------------------------------------------------------------------

fill_line_1_flag	proc	near
	push	cx
	mov	si,offset line_1_flag_array
	add	si,[line_1_num]
	mov	di,si
	inc	di
	inc	cx
	std
	rep	movsb
	mov	al,ZERO
	stosb
	pop	cx
	ret
fill_line_1_flag	endp

;----------------------------------------------------------------------------

fill_line_2_flag	proc	near
	push	cx
	mov	si,offset line_2_flag_array
	add	si,[line_1_num]
	mov	di,si
	inc	di
	inc	cx
	std
	rep	movsb
	mov	al,ZERO
	stosb
	pop	cx
	ret
fill_line_2_flag	endp

;----------------------------------------------------------------------------

fill_mode_line	proc	near
	push	cx
	mov	si,offset line_mode_array
	add	si,dx
	mov	al,byte ptr[si]
	cld
	call	find_mode_pointer
	call	read_width_variable
	mov	dl,ah
	xor	ah,ah
	cmp	ax,[remain_column]
	jl	fill_mode_line_start
	jg	fill_mode_cancel
	cmp	dl,0
	je	fill_mode_line_start
fill_mode_cancel:
	stc
	jmp	fill_mode_exit
fill_mode_line_start:
	mov	si,offset line_mode_array
	add	si,[line_1_num]
	mov	di,si
	dec	si
	std
	rep	movsb
	movsb
	clc
fill_mode_exit:
	pop	cx
	ret
fill_mode_line	endp

;----------------------------------------------------------------------------

fill_terminate_code	proc	near
	mov	bx,[line_1_num]
	mov	al,CLOSE
	mov	byte ptr line_0_buff[bx],al
	mov	byte ptr line_1_buff[bx],al
	mov	byte ptr line_2_buff[bx],al
	ret
fill_terminate_code	endp

;----------------------------------------------------------------------------

insert_mode_array	proc	near
	mov	al, [effective_master_style]
	and	al, not (DU_BIT + N_BIT + P15_BIT)
	test	[effective_print_style], DOUBLE_UNDERSCORE_BIT
	jz	im_1
	or	al, DU_BIT
im_1:
	test	[effective_print_style], NLQ_BIT
	jz	im_2
	or	al, N_BIT
im_2:	test	[effective_print_style], PITCH_15_BIT
	jz	im_3
	or	al, P15_BIT
im_3:
 	mov	line_mode_array [di], al
	ret
insert_mode_array	endp

;----------------------------------------------------------------------------

ins_left_blank_buffer	proc	near
	mov	cx,[line_1_num]
	jcxz	ins_blank_exit
ins_blank_start:
	call	left_mode_line
	call	left_line_0_buffer
	call	left_line_1_buffer
	call	left_line_2_buffer
	call	left_line_0_flag
	call	left_line_1_flag
	call	left_line_2_flag
ins_blank_exit:
	ret
ins_left_blank_buffer	endp

;----------------------------------------------------------------------------

left_line_0_buffer	proc	near
	push	cx
	mov	si,offset line_0_buff
	add	si,[line_1_num]
	mov	di,si
	add	di,[number_byte_insert]
	dec	di
	dec	si
	std
	rep	movsb
	mov	al,BLANK
	mov	cx,[number_byte_insert]
	rep	stosb
	pop	cx
	ret
left_line_0_buffer	endp

;----------------------------------------------------------------------------

left_line_1_buffer	proc	near
	push	cx
	mov	si,offset line_1_buff
	add	si,[line_1_num]
	mov	di,si
	add	di,[number_byte_insert]
	dec	di
	dec	si
	std
	rep	movsb
	mov	al,BLANK
	mov	cx,[number_byte_insert]
	rep	stosb
	pop	cx
	ret
left_line_1_buffer	endp

;----------------------------------------------------------------------------

left_line_2_buffer	proc	near
	push	cx
	mov	si,offset line_2_buff
	add	si,[line_1_num]
	mov	di,si
	add	di,[number_byte_insert]
	dec	di
	dec	si
	std
	rep	movsb
	mov	al,BLANK
	mov	cx,[number_byte_insert]
	rep	stosb
	pop	cx
	ret
left_line_2_buffer	endp

;----------------------------------------------------------------------------

left_line_0_flag	proc	near
	push	cx
	mov	si,offset line_0_flag_array
	add	si,[line_1_num]
	mov	di,si
	add	di,[number_byte_insert]
	std
	rep	movsb
	mov	al,ZERO
	mov	cx,[number_byte_insert]
	rep	stosb
	pop	cx
	ret
left_line_0_flag	endp

;----------------------------------------------------------------------------

left_line_1_flag	proc	near
	push	cx
	mov	si,offset line_1_flag_array
	add	si,[line_1_num]
	mov	di,si
	add	di,[number_byte_insert]
	std
	rep	movsb
	mov	al,ZERO
	mov	cx,[number_byte_insert]
	rep	stosb
	pop	cx
	ret
left_line_1_flag	endp

;----------------------------------------------------------------------------

left_line_2_flag	proc	near
	push	cx
	mov	si,offset line_2_flag_array
	add	si,[line_1_num]
	mov	di,si
	add	di,[number_byte_insert]
	std
	rep	movsb
	mov	al,ZERO
	mov	cx,[number_byte_insert]
	rep	stosb
	pop	cx
	ret
left_line_2_flag	endp

;----------------------------------------------------------------------------

left_mode_line	proc	near
	push	cx
	mov	si,offset line_mode_array
	add	si,[line_1_num]
	mov	di,si
	add	di,[number_byte_insert]
	dec	di
	dec	si
	std
	rep	movsb
	mov	al,[right_just_ins_mode]
	mov	cx,[number_byte_insert]
	rep	stosb
	pop	cx
	ret
left_mode_line	endp

;----------------------------------------------------------------------------

check_inc_insert	proc	near
	cmp	dx,0
	je	check_inc_exit
	mov	cl,[right_just_ins_mode]
	test	cl,00000100b
	jnz	check_inc_exit
	test	cl,00000001b
	jz	check_inc_exit
	inc	[number_byte_insert]
check_inc_exit:
	ret
check_inc_insert	endp

;----------------------------------------------------------------------------

find_total_space_column	proc	near
	mov	cx,[line_1_num]
	mov	[front_sp_column],0
	mov	[front_sp_remain],0
	mov	di,offset line_mode_array
	mov	si,offset line_1_buff
	cld
find_front_sp_loop:
	lodsb
	and	al, 7fh
	cmp	al, BLANK
	jne	find_front_sp_end
	mov	al,byte ptr ds:[di]
	call	find_mode_pointer
	call	read_width_variable
	add	[fill_sp_remain],ah
	add	[front_sp_remain],ah
	xor	ah,ah
	add	[fill_sp_column],ax
	add	[front_sp_column],ax
	inc	di
	loop	find_front_sp_loop
find_front_sp_end:
	xor	dx,dx
	mov	ax,[fill_sp_column]
	mov	cx,2
	div	cx
	mov	[fill_sp_column],ax
	mov	ax,dx
	mov	cl,100
	mul	cl
	add	al,[fill_sp_remain]
	xor	ah,ah
	mov	cl,2
	div	cl
	mov	[fill_sp_remain],al
	mov	ax,[fill_sp_column]
	sub	ax,[front_sp_column]
	mov	bl,[fill_sp_remain]
	cmp	bl,[front_sp_remain]
	jge	find_total_sp_1
	add	bl,100
	dec	ax
find_total_sp_1:
	sub	bl,[front_sp_remain]
	mov	[remain_column],ax
	mov	[remain_column_1],bl
find_total_sp_exit:
	ret
find_total_space_column	endp

code	ends
	end

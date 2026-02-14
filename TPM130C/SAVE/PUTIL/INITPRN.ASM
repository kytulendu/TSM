;===========================================================================
;
;	Program :	INITPRN.ASM
;	Purpose :	To reset TSM printer driver to default operating
;			condition.
;				- reset driver to DPCB values
;			To be called from dBASE program file to reset
;			EX800TX.COM driver to initialized condition.
;			This is should be done at the start of each printing
;			loop if serial interface is being used, to insure that
;			no data remains in the driver's print buffer. This may
;			happen if the printer becomes off-line and then dBASE
;			redirects output to screen as a result, leaving some
;			data in the driver's print buffer in the process.
;
;	Written :	Jan 4, 1988
;	By	:	Chuchart Chaiboonruang
;	For	:	SAHAVIRIYA OA GROUP
;
;	Update	:
;===========================================================================

include	tsm-tpd.inc
include	..\tsm.inc

PSP_COMMAND_TAIL_OFFSET	=	81h	;offset in PSP where command tail
					;are stored.

;----------- COMMAND TAIL SWITCH ------

PRINTER_SWITCH		=	'P'	; Select printer number (port)

code	segment
	assume	cs:code, ds:code
	org	100h

begin:	jmp	start

printer_number		dw	0
command_tail		db	128 dup(0)
cmmd_tail_err_mssg	db	7,'USAGE    : [d:][path]INITPRN [/P=n]', CR,LF
			db	'SWITCHES : /P=n --- Select parallel printer port',CR,LF
			db	'                    where n = 1 means LPT: (default)', CR,LF
			db	'                              2       LPT2:',CR,LF
			db	'                              3       LPT3:',CR,LF,'$'
pause_mssg		db	'Press any key to continue.', CR,LF,'$'

;===========================================================================
;
;	display_mssg
;
; Purpose: Display a $-terminated message string.
; Input: DS:DX <-- ptr to message string.
; Return: None.
;===========================================================================
display_mssg	proc	near
	push	ax
	mov	ah, PRINT_STRING
	int	DOS
	pop	ax
	ret
display_mssg	endp

;===========================================================================
;
;	display_error_mssg
;
; Purpose: Display an error message and pause until a KB key is
;	struck.
; Input: DS:DX <-- '$'-terminated message string.
; Return: None.
;===========================================================================
display_error_mssg	proc	near
	push	ax
	push	dx
	call	display_mssg		;display error message

	lea	dx, pause_mssg		;display pause message.
	call	display_mssg

	mov	ah, KB_READ		;wait until a key is struck.
	int	KB_IO

	pop	dx
	pop	ax
	ret
display_error_mssg	endp

;===========================================================================
;
;	get_command_parameter
;
; Purpose: Get command parameter from Program Segment Prefix
;		(.COM file only)
;		(offset 81h - ffh with # of bytes at byte 80h)
; Input:  ES:DI <-- ptr to dst string
;	  SI <-- offset of PSP to start parameter search
; Return: CY <-- no more parameter
;	  SI <-- offset in PSB of byte after parameter found.
;===========================================================================
get_command_parameter	proc	near
	assume	cs:code, ds:code
	push	di
	push	ax
	push	ds
	push	cx

	cld
	mov	ax, cs
	mov	ds, ax

L$_gc_skip_spaces:
	lodsb
	cmp	al, BLANK
	je	L$_gc_skip_spaces
	cmp	al, TAB
	je	L$_gc_skip_spaces
	dec	si

	push	si
	mov	si, 80h
	xor	ch, ch
	mov	cl, [si]
	add	cx, 81h
	pop	si
	cmp	si, cx
	jl	L$_gc_copy_para
	stc
	jmp	short L$_gc_return

L$_gc_copy_para:
	cmp	si, cx
	jge	l$_gc_append_null
	lodsb
	cmp	al, BLANK
	je	L$_gc_append_null
	cmp	al, TAB
	je	L$_gc_append_null
	stosb
	cmp	byte ptr [si], '/'
	je	L$_gc_append_null
	jmp	short L$_gc_copy_para

L$_gc_append_null:
	mov	al, NUL
	stosb
	clc

L$_gc_return:
	pop	cx
	pop	ds
	pop	ax
	pop	di
	ret
get_command_parameter	endp

;===========================================================================
;
;	uppercase_string
;
; Purpose: Change all lowercase chars of a string to uppercases.
; INPUT: DS:SI <-- src string
;===========================================================================
uppercase_string	proc	near
	push	si
	push	ax

L$_us_convert:
	mov	al, [si]
	cmp	al, 0
	je	L$_us_return
	cmp	al, 'a'
	jb	L$_us_not_lower_case
	cmp	al, 'z'
	ja	L$_us_not_lower_case
	sub	al, 20h
	mov	[si], al
L$_us_not_lower_case:
	inc	si
	jmp	short L$_us_convert
L$_us_return:
	pop	ax
	pop	si
	ret
uppercase_string	endp

;===========================================================================
;
;	convert_string_to_number
;
; Purpose: Convert a null-terminated char string to an integer
;		value.
;		the string is assumed to be no more than 4 byte long
;		and contains only chars in '0' to '9' range.
; INPUT:  DS:SI <-- SRC string.
; RETURN: CY <-- illegal src string
;	  CN <-- convert ok
;		AX <-- converted value.
;===========================================================================
convert_string_to_number	proc	near
	push	bx
	push	cx
	push	dx
	push	si
	cld
	mov	bx, 10		;multiplying factor
	mov	cx, 4		;loop count
	xor	ax, ax		;init result
cs_convert:
	mul	bx
	push	cx		;save loop count
	push	ax		;save running result
	lodsb
	cmp	al, '0'
	jl	cs_error
	cmp	al, '9'
	jg	cs_error
	sub	al, '0'
	xor	ah, ah
	pop	cx		;load cx with running result
	add	ax, cx		;ax <-- new running result.
	pop	cx
	cmp	byte ptr [si], 0
	je	cs_done
	loop	cs_convert
	cmp	byte ptr [si], 0	;check string length
	jne	cs_error2
cs_done:
	clc
	jmp	cs_ret

cs_error:	
	pop	ax
	pop	cx
cs_error2:
	stc
cs_ret:
	pop	si
	pop	dx
	pop	cx
	pop	bx
	ret
convert_string_to_number	endp

;===========================================================================
;
;	get_key_char
;
; Purpose: Decode a given a null-terminate string in the form
;		'k', '/k' or 'k=nnnn' where
;		nnnn is a number beteen 1 and 9999 and
;		k is the key character. (between 'A' and 'Z')
; INPUT: DS:SI <-- src string
; RETURN: CY <--- illegal src string
;	  CN <--- key found
;		AL <--- key char
;		CX <--- integer value of nnnn if present.
;			0ffffh	if not present
;===========================================================================
get_key_char	proc	near
	push	si
	cld
	lodsb
	cmp	al, '/'
	jne	gk_1
	lodsb				;skip to key char
gk_1:
	cmp	al, 'A'
	jl	gk_err
	cmp	al, 'Z'
	jg	gk_err
	push	ax			;save key char in ah
	lodsb
	cmp	al, 0
	je	gk_key_alone
	cmp	al, '='
	jne	gk_para_err
	call	convert_string_to_number
	jc	gk_para_err
	mov	cx, ax			;para value return in cx
	jmp	gk_done

gk_key_alone:
	mov	cx, 0ffffh
gk_done:
	pop	ax			;get back key char
	pop	si
	clc
	ret

gk_para_err:
	pop	ax
gk_err:
	stc
	pop	si
	ret
get_key_char	endp

;===========================================================================
;
;	process_printer_switch
;
; Purpose: Process printer switch
; Input	: CX <-- parameter value found with switch
; Return: CY <-- parameter error
;	  CN <-- all ok.
;===========================================================================
process_printer_switch	proc	near
	dec	cx
	cmp	cx, MAX_PRN_NUM
	ja	pp_err
	mov	[printer_number], cx
	clc
	ret

pp_err:
	stc
	ret
process_printer_switch	endp

;===========================================================================
;
;	decode_cmmd_tail
;
; Purpose: get operating parameters from command tail.
; Return: CY <-- illegal command tail found
;	  CN <-- Legal or no command tail
;		 [deactivate] <--
;			TRUE if cmmd tail has /d
;			FALSE otherwise
;===========================================================================
decode_cmmd_tail	proc	near
	push	ax
	push	cx
	push	dx
	push	si
	push	di
	push	es

	push	cs
	pop	es

	mov	di, offset command_tail		;temp buffer
	mov	si, PSP_COMMAND_TAIL_OFFSET
	call	get_command_parameter
	jc	dc_ok_ret

dc_have_cmmd_tail:
	push	si			;save cmmd tail index.
	mov	si, di
	call	uppercase_string
	call	get_key_char
	pop	si
	jc	dc_cmmd_tail_err

	cmp	al, PRINTER_SWITCH	; Printer number switch?
	jne	dc_cmmd_tail_err
	call	process_printer_switch
	jc	dc_cmmd_tail_err

dc_decode_next_para:
	call	get_command_parameter
	jnc	dc_have_cmmd_tail

dc_ok_ret:
	clc
	jmp	dc_ret
		
dc_cmmd_tail_err:
	lea	dx, cmmd_tail_err_mssg
	call	display_error_mssg
	stc
dc_ret:
	pop	es
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	ax
	ret
decode_cmmd_tail	endp

start:
	call	decode_cmmd_tail	;get switch option
	jc	init_exit
	xor	ax, ax
	mov	es, ax
	mov	bx, ax
	mov	ah, EXT_ID_FUNC
	mov	dx, [printer_number]
	int	17h
	cmp	ax, MIN_TSM_PRN_ID
	jl	init_exit
	mov	ax, es
	cmp	ax, 0
	je	init_exit
	cmp	bx, 0
	je	init_exit
	cmp	es:[bx].p_drv_id, MIN_TSM_PRN_ID
	jl	init_exit
	mov	si, di			;driver's DPCB's offset
	push	ds
	push	es
	pop	ds
	mov	ah, P_INIT_FROM_PCB_FUNC
	call	es:[bx].p_priv_entry
	pop	ds

init_exit:
	mov	ax, 4c00h
	int	21h

code	ends
	end	begin



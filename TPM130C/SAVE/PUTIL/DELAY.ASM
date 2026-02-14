;===========================================================================
;
;	Program	: Delay.asm
;	Purpose : Put a delay loop in timer interrupt to slow things down
;	Written	: May 15, 1988
;	By	: Chuchart Chaiboonruang
;
;	Usage   : DELAY  [/C=nnnn] [/D]
;	
;		  Switches
;			/C=nnnn	Set delay count
;				where nnnn is an integer between 1 and 9999
;			/D	Deactivate.
;
;===========================================================================

code		segment
		assume	cs:code, ds:code
		org	100h
begin:		jmp	initialize

NUL		equ	0
BEL		equ	07h
BLANK		equ	20h
CR		equ	0dh
LF		equ	0ah
TAB		equ	09h

PSP_ENV_SEG_OFFSET	=	2ch	;offset in program segment prefix
					;where the environment segment is
					;stored.
PSP_COMMAND_TAIL_OFFSET	=	81h	;offset in PSP where command tail
					;are stored.

;----------- COMMAND TAIL SWITCH ------

DEACTIVATE_SWITCH	=	'D'	; deactivate
DELAY_COUNT_SWITCH	=	'C'	; Delay count

DEACT_CMMD		=	0001h		;deactivate
DELAY_COUNT_CMMD	=	0002h		;delay count

ID_STRING		equ	'DELAY'
VERSION_STR		equ	'1.00'
DATE_STR		equ	'MAY 15, 1988'
VERSION_ID		equ	100h

;============================================================================
;
;	new MULTIPLEXER interrupt's number and functions
;============================================================================
DELAY_MUX_ID			equ	0e8h
GET_INSTALLED_STATE_FUNC	equ	0
DEACT_FUNC			equ	1
SET_DELAY_COUNT_FUNC		equ	2

PRINT_STRING		equ	09h	;Print string
SET_VECTOR		equ	25h	;Set interrupt vector
GET_DOS_VER		equ	30h	;Get DOS version number
KEEP_PROCESS		equ	31h	;Terminate and remain resident
GET_VECTOR		equ	35h	;Get interrupt vector
MEM_DEALLOC		equ	49h	;Free alocated memory
TERMINATE		equ	4Ch	;Terminate process

TIMER_INT		equ	08h	;Timer    
KB_IO			equ	16h	;Keyboard 
KB_READ			equ	0
PRINTER_INT		equ	17h	;Printer  
MUX_INT			equ	2fh

old_int_timer	dd	?
old_mux_int	dd	?
delay_count	dw	200

;============================================================================
;
;	Delay
;
;	Input	: CX <-- delay count
;============================================================================
delay		proc	near
delay_0:
		push	cx
		mov	cx, 50
delay_1:
		loop	delay_1
		pop	cx
		loop	delay_0
		ret
delay		endp

;============================================================================
;
;	New_int_timer
;============================================================================
new_int_timer	proc	far
		pushf
		call	cs:[old_int_timer]
		push	cx
		mov	cx, cs:[delay_count]
		call	delay
		pop	cx
		iret
new_int_timer	endp

deact_delay	proc	near
		push	ax
		push	dx
		push	ds
		lds	dx, cs:[old_int_timer]	;restore timer int
		mov	al, TIMER_INT
		mov	ah, SET_VECTOR
		int	21h
		lds	dx, cs:[old_mux_int]	;restore mux int
		mov	al, MUX_INT
		mov	ah, SET_VECTOR
		int	21h
		pop	ds
		pop	dx
		pop	ax
		ret
deact_delay	endp

;============================================================================
;
;	New_mux_int
;
;	The new multiplexer int
;
;	MUX #	= e8h	(AH = 0e8h)
;	FUNCTIONS :
;			al = 0  get installed state
;				input	AH = 0e8h
;					AL = 0
;				return: AL = 0ffh
;					BX = version #
;			al = 1  deactivate DELAY
;				input	AH = 0e8h
;					AL = 1
;				return:	ES = DELAY's code segment
;			al = 2	set delay count
;				input	AH = 0e8h
;					AL = 2
;					CX = delay count
;============================================================================
new_mux_int	proc	far
		cmp	ah, DELAY_MUX_ID
		je	new_mux_int_i
		jmp	cs:[old_mux_int]

new_mux_int_i:
		cmp	al, 0
		je	new_mux_int_0
		cmp	al, 1
		je	new_mux_int_1
		cmp	al, 2
		jne	new_mux_int_x
		mov	cs:[delay_count], cx	;set delay count
		iret

new_mux_int_1:
		;	deactivate DELAY

		call	deact_delay
		push	cs
		pop	es		;return code segment
		iret

new_mux_int_0:
		;	return installed state.

		mov	al, 0ffh
		mov	bx, VERSION_ID
new_mux_int_x:
		iret
new_mux_int	endp

last_byte	label	byte
;============================================================================
;
;	NON-RESIDENT CODE & DATA AREA
;============================================================================
cmmd_tail_switch	dw	0		; Status of cmmd tail switches
command_tail		db	128 dup(0)
installed_mssg		db	ID_STRING, ' ', VERSION_STR, TAB
			DB	DATE_STR,CR,LF,'$'
cmmd_tail_err_mssg	db	BEL,'USAGE    : [d:][path]',ID_STRING,' [/D][/C=n]', CR,LF
			db	'SWITCHES : /D   --- Deactivate ',ID_STRING,' driver',CR,LF
			db	'           /C=n --- Select delay count',CR,LF
			db	'                    where 1 <= n <= 9999', CR,LF,'$'
cmmd_tail_err_mssg2	db	BEL,ID_STRING,' has not been installed.'
			db	CR,LF,'$'
pause_mssg		db	'Press any key to continue.', CR,LF,'$'
deact_err_mssg2		db	BEL,'ERROR --- ',ID_STRING,' deactivation error. Please'
			db	' reboot.',CR,LF,'$'
deact_mssg		db	ID_STRING,' deactivated.',CR,LF,'$'
DOS_ver_err_mssg	db	BEL,'Warning --- ',ID_STRING,BLANK,VERSION_STR,' requires '
			db	'DOS 3.10',CR,LF,'$'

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
	int	21h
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

;------------------- check_DOS_version -------------
;
; Purpose: Make sure DOS is version 3.10 or later.
; Input: None.
; Return: CY <-- not DOS 3.10 or later.

check_DOS_version	proc	near
	push	ax
	push	bx
	push	cx

	mov	ah, GET_DOS_VER
	int	21h
	xchg	ah, al
	cmp	ax, 30ah
	jae	cD_ok_ret

cD_err_ret:
	push	dx
	lea	dx, DOS_ver_err_mssg
	call	display_error_mssg		; DOS VERSION ERROR
	stc
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

cD_ok_ret:
	clc
	pop	cx
	pop	bx
	pop	ax
	ret
check_DOS_version	endp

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
;	process_deact_switch
;
; Purpose: Process deactivation switch
; Input	: CX <-- parameter value found with switch
; Return: CY <-- parameter error
;	  CN <-- all ok.
;===========================================================================
process_deact_switch	proc	near
	cmp	cx, 0ffffh
	jne	pd_err
	or	[cmmd_tail_switch], DEACT_CMMD
	clc
	ret
pd_err:
	stc
	ret
process_deact_switch	endp

;===========================================================================
;
;	process_delay_count_switch
;
; Purpose: Process delay_count switch
; Input	: CX <-- parameter value found with switch
; Return: CY <-- parameter error
;	  CN <-- all ok.
;===========================================================================
process_delay_count_switch	proc	near
	cmp	cx, 0ffffh
	je	pdl_err
	mov	[delay_count], cx
	or	[cmmd_tail_switch], DELAY_COUNT_CMMD
	clc
	ret
pdl_err:
	stc
	ret
process_delay_count_switch	endp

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

	cmp	al, DEACTIVATE_SWITCH	; DEACTIVATION SWITCH?
	jne	dc_try_delay_count
	call	process_deact_switch
	jc	dc_cmmd_tail_err
	jmp	dc_decode_next_para

dc_try_delay_count:
	cmp	al, DELAY_COUNT_SWITCH	; Delay count switch?
	jne	dc_cmmd_tail_err
	call	process_delay_count_switch
	jc	dc_cmmd_tail_err

dc_decode_next_para:
	call	get_command_parameter
	jnc	dc_have_cmmd_tail

dc_ok_ret:
	clc
	jmp	dc_ret
		
dc_cmmd_tail_err:
	lea	dx, installed_mssg
	call	display_mssg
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

;===========================================================================
;
;	Display_install_mssg
;===========================================================================
display_install_mssg	proc	near
	push	dx
	lea	dx, installed_mssg
	call	display_mssg
	pop	dx
	ret
display_install_mssg	endp

;===========================================================================
;
;	Install_delay
;
;	Purpose: Install DELAY
;===========================================================================
install_delay	proc	near
		push	ax
		push	bx
		push	dx
		push	es

		mov	al, MUX_INT		;record old multiplexer int
		mov	ah, GET_VECTOR
		int	21h
		mov	word ptr [old_mux_int], bx
		mov	word ptr old_mux_int[2], es

		mov	al, TIMER_INT		;record old int timer
		mov	ah, GET_VECTOR
		int	21h
		mov	word ptr [old_int_timer], bx
		mov	word ptr old_int_timer[2], es

		lea	dx, new_mux_int		;install DELAY's mux int
		mov	al, MUX_INT
		mov	ah, SET_VECTOR
		int	21h

		lea	dx, new_int_timer		;install DELAY's timer int
		mov	al, TIMER_INT
		mov	ah, SET_VECTOR
		int	21h

		call	display_install_mssg

		pop	es
		pop	dx
		pop	bx
		pop	ax
		ret
install_delay	endp

;===========================================================================
;
;	Check_installed_state
;
;	Purpose: See if DELAY has been installed.
;
;	Input: None
;	Return	: NZ <-- not yet installed
;		  ZR <-- already installed
;===========================================================================
check_installed_state	proc	near
		push	ax
		mov	ah, DELAY_MUX_ID
		mov	al, GET_INSTALLED_STATE_FUNC
		int	2fh
		cmp	al, 0ffh
		pop	ax
		ret
check_installed_state	endp

;===========================================================================
;
;	Deactivate_delay
;
;	Purpose:	Deactivate installed DELAY
;===========================================================================
deactivate_delay	proc	near
		push	ax
		push	dx
		push	es
		mov	ah, DELAY_MUX_ID
		mov	al, DEACT_FUNC
		int	2fh
		mov	ah, MEM_DEALLOC		;free DELAY's memory space
		int	21h
		jnc	deactivate_delay_x
		lea	dx, deact_err_mssg2
		call	display_error_mssg
		pop	es
		pop	dx
		pop	ax
		ret

deactivate_delay_x:
		lea	dx, deact_mssg
		call	display_mssg
		pop	es
		pop	dx
		pop	ax
		ret
deactivate_delay	endp

;===========================================================================
;
;	Set_delay_count
;
;	Purpose: Set installed DELAY's delay count
;===========================================================================
set_delay_count	proc	near
		push	ax
		push	cx
		mov	ah, DELAY_MUX_ID
		mov	al, SET_DELAY_COUNT_FUNC
		mov	cx, [delay_count]
		int	2fh
		pop	cx
		pop	ax
		ret
set_delay_count	endp

;===========================================================================
;
;	I N I T I A L I Z E
;===========================================================================
initialize	label	near
		assume	cs:code, ds:code
		push	cs
		pop	ds

		call	check_DOS_version
		jc	init_exit		;Exit if incorrect DOS version.
		call	decode_cmmd_tail	;get switch option
		jc	init_exit
		call	check_installed_state
		jnz	init_install

		;	DELAY has been installed.

		test	[cmmd_tail_switch], DEACT_CMMD
		jz	init_try_set_count
		call	deactivate_delay
		jmp	init_exit

init_try_set_count:
		call	set_delay_count
		call	display_install_mssg
init_exit:
		mov	ah, TERMINATE
		mov	al, 0
		int	21h

init_install:
		test	[cmmd_tail_switch], DEACT_CMMD
		jz	init_install_2
		lea	dx, cmmd_tail_err_mssg2
		call	display_error_mssg
		jmp	init_exit

init_install_2:
		;	install DELAY

		call	install_delay
		lea	dx, last_byte
		mov	cl, 4
		shr	dx, cl
		inc	dx			;dx <-- code size in paragraph.
		mov	ah, KEEP_PROCESS
		int	21h

code		ends
		end	begin


	     	

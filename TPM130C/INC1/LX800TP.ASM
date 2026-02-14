;===========================================================================
;
;	FILE : LX800TP.ASM
;
;	PRINT17T.ASM'S INCLUDE FILE FOR LX800T
;===========================================================================

;-------------------- get_effective_char_size -------------------------------
; Purpose: Return code indicating effective character size.
;		This code can be used as an index to column_width_vary table.
; Return: AL <-- character size code.

get_effective_char_size	proc	near
	mov	al, [effective_master_style]
	test	al, EMPHASIZED_BIT
	jnz	ge_1
	test	[effective_print_style], NLQ_BIT
	jz	ge_2
ge_1:
	and	al, not C_BIT
ge_2:
	and	al, E_BIT + C_BIT + DW_BIT
	test	[effective_print_style], DOUBLE_UNDERSCORE_BIT
	jz	ge_ret
	or	al, DU_BIT
ge_ret:
	ret
get_effective_char_size	endp

in_cmmd_set		dw	1 + 2 + 4 + 8	;ESC '6'     command available
						;ESC '7'     command available
						;ESC 'e' m n command available
						;ESC 'f' m n command available
						;ESC 'i' n   command NOT available
						;ESC 'j' n   command NOT available

MAX_INIT_STR_LEN	equ	128
init_str		label	byte
init_str_len		db	0		;actual length byte
init_str_body		db	MAX_INIT_STR_LEN dup(0)

enable_thai_char_seq	db	5,_ESC,'m',4,_ESC,'6'
line_init_str		label	byte
			db	0			;init string to be sent

reset_HT_seq		label	byte
			db	RESET_HT_SEQ_LEN
reset_HT_seq_data	db	_ESC,'D',9,17,25,33,41,49,57,65,73,81
			db	91,98,106,114,122,130,0
RESET_HT_SEQ_LEN	=	offset $ - offset reset_HT_seq_data

forward_adjust_table	db	?
backward_adjust_table	db	?

column_width_vary	label	byte
			db	100,0		; pica
			db	 83,33		; elite
			db	 58,37		; condense
			db	 50,0		; e & c
			db	200,0		; enlarge
			db	167,67		; l & e
			db	116,73		; l & c
			db	100,0		; l & c & e

			db	66,67		; 15 pitch
			db	66,67		; 15 & e -> 15
			db	66,67		; 15 & c -> 15
			db	66,67		; 15 & c & e -> 15
			db	133,33		; 15 pitch & larged.
			db	133,33		; 15 & l & e
			db	133,33		; 15 & l & c
			db	133,33		; 15 & l & e & c


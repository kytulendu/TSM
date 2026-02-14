;===========================================================================
;
;	FILE : SEIKO_TP.ASM
;
;	PRINT17N.ASM'S INCLUDE FILE FOR SEIKO_T
;===========================================================================

extrn	effective_sup_sub:byte
;===========================================================================
;
;	get_effective_char_size
;
;	Purpose: Return code indicating effective character size.
;		This code can be used as an index to column_width_vary table.
;	Return: AL <-- character size code.
;===========================================================================
get_effective_char_size	proc	near
	mov	al, [effective_master_style]
	and	al, E_BIT + C_BIT + DW_BIT	;Elite, condensed & enlarged
	test	[effective_print_style], DOUBLE_UNDERSCORE_BIT
	jz	ge_1
	or	al, DU_BIT
ge_1:
	cmp	[effective_sup_sub], SUP_SUB_OFF
	je	ge_ret
	or	al, SS_BIT			;if SUP/SUBSCRIPT mode is on then
	and	al, not C_BIT			;condensed is preempted.
ge_ret:						;ITALIC BIT is here used for
	ret					;indicating 15-pitch is on.
get_effective_char_size	endp

in_cmmd_set		dw	0		;ESC '6'     command NOT available
						;ESC '7'     command NOT available
						;ESC 'e' m n command NOT available
						;ESC 'f' m n command NOT available

MAX_INIT_STR_LEN	equ	128
init_str		label	byte
init_str_len		db	0			;actual length byte
init_str_body		db	MAX_INIT_STR_LEN dup(0)

enable_thai_char_seq	label	byte			;cmmd to enable thai chars.
			db	0
line_init_str		label	byte
			db	0			;init string to be sent
							;at begining of each line.
reset_HT_seq		label	byte
			db	RESET_HT_SEQ_LEN
reset_HT_seq_data	db	_ESC,'D',9,17,25,33,41,49,57,65,73,81
			db	91,98,106,114,122,130,0
RESET_HT_SEQ_LEN	=	offset $ - offset reset_HT_seq_data

forward_adjust_table	db	?
backward_adjust_table	db	?

column_width_vary	label	byte		; for SEIKOSHA BP-5420AI
			db	100,0		; pica
			db	 83,43		; elite
			db	 62,68		; condense
			db	 62,50		; e & c
			db	200,0		; enlarge
			db	166,66		; l & e	;was 167,90
			db	125,0		; l & c
			db	125,0		; l & c & e

			db	50,0		;sup/sub
			db	50,0		;s & e
			db	50,0		;s & c
			db	50,0		;s & e & c
			db	100,0		;s & l
			db	100,0		;s & l & e
			db	100,0		;s & l & c
			db	100,0		;s & l & c & e


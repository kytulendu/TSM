;===========================================================================
;
;	FILE : LQ1000TP.ASM
;
;	PRINT17N.ASM'S INCLUDE FILE FOR LQ1000T
;===========================================================================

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
	test	[effective_print_style], DOUBLE_HEIGHT_BIT
	jz	ge_0
	or	al, DH_BIT
ge_0:
	test	[effective_print_style], DOUBLE_UNDERSCORE_BIT
	jz	ge_1
	or	al, DU_BIT
ge_1:
	test	[effective_print_style], PITCH_15_BIT
	jz	ge_ret
	or	al, P15_BIT			;if 15 pitch mode is on then
	and	al, not (E_BIT + C_BIT)		;elite is cancelled and
						;condensed is preempted.
ge_ret:						;ITALIC BIT is here used for
	ret					;indicating 15-pitch is on.
get_effective_char_size	endp

in_cmmd_set		dw	4 + 8		;ESC '6'     command NOT available
						;ESC '7'     command NOT available
						;ESC 'e' m n command available
						;ESC 'f' m n command available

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

forward_adjust_table	db	6,6,6,6,5,6,5,6,10,11,10,11,5,5,5,5
			db	6,6,6,6,5,5,5,5,10,10,10,10,5,5,5,5
			db     11,11,11,11,11,11,11,11,20,19,20,19,11,11,11,11
			db     11,11,11,11,11,11,11,11,19,19,19,19,11,11,11,11

			db	6,6,6,6,3,3,3,3,6,6,6,6,3,3,3,3
			db	6,6,6,6,3,3,3,3,6,6,6,6,3,3,3,3
			db	12,11,12,11,6,6,6,6,11,11,11,11,6,6,6,6
			db	11,11,11,11,6,6,6,6,11,11,11,11,6,6,6,6

backward_adjust_table	db	5,5,5,5,5,5,5,5,10,10,10,10,5,5,5,5
			db	6,6,6,6,5,5,5,5,10,10,10,10,5,5,5,5
			db	11,11,11,11,10,10,10,10,20,19,20,19,9,9,9,9
			db     11,10,11,10,10,10,10,10,18,18,18,18,10,10,10,10

			db	3,3,3,3,2,2,2,2,3,3,3,3,2,2,2,2
			db	3,3,3,3,2,2,2,2,3,3,3,3,2,2,2,2
			db	6,6,6,6,4,4,4,4,6,6,6,6,4,4,4,4
			db	6,6,6,6,4,4,4,4,6,6,6,6,4,4,4,4

column_width_vary	label	byte		; for LQ-1050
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
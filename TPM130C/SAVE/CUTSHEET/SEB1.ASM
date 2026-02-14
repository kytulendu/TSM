rom		segment	at 0F000h
		org	0EFD2h
printer_io	label	far

rom		ends

ESC		=	01Bh		;ESCAPE
EM		=	019h		;FEEDER
LPT1		=	0		;LOGICAL PRINTER NO.1
PRINTER_ERROR	=	00101001B	;TEST OUT OF PAPER
					;+ I/O ERROR + TIME OUT
code		segment para public 'code'
		assume ds:code,cs:code,es:code
		org	100h
start		proc	far
		jmp	begin
				
;==============================================================================
;
;	PRINT CHAR
;
;	This procedure send one byte of character to printer device (LPT1)
;	if error occurred STATUS will be set
;
;	input	:  (AL) - Char to print
;
;	output	:	- if device error then CF set
;
;
;==============================================================================

print_char	proc	near

		push	bx
		push	cx
		push	dx
		push	si
		push	di
		push	es
		push	ds

		mov	dx,LPT1 		;SELECT PRINTER PORT
		mov	ah,0			;PRINT ONE CHAR FUNCTION

		pushf
		call	printer_io

		test	ah,PRINTER_ERROR	;TEST PRINTER READY
		jz	print_char_x		;NO ERROR OCCUR
		stc				;SET ERROR

print_char_x:	;
		;	EXIT PRINT CHAR
		;
		pop	ds
		pop	es
		pop	di
		pop	si
		pop	dx
		pop	cx
		pop	bx
		ret

print_char	endp

;==============================================================================
;
;	PRINT STRING
;
;	This procedure send one string of character to printer device (LPT1)
;	if error occurred ,STATUS will be set
;
;	input	:  byte ptr (SI)    - No. of Char to print (0-255)
;		   Word ptr (Si+1)  - Start of Char to print
;
;	output	:	- if device error then CF set
;
;
;==============================================================================
print_string	proc	near

		push	ds
		push	si
		push	cx
		push	bx
		push	ax

		push	cs
		pop	ds
		cld
		xor	ax,ax
		lodsb				;GET LENGTH OF CHAR
		mov	cx,ax			;KEEP IN CX

print_string_1: ;
		;	LOOP PRINT STRING
		;
		lodsb				;GET NEXT CHAR
		call	print_char		;PRINT IT
		jc	print_string_x		;ERROR OCCUR
		loop	print_string_1

print_string_x: ;
		;	EXIT FROM PRINT STRING
		;
		pop	ax
		pop	bx
		pop	cx
		pop	si
		pop	ds
		ret

print_string	endp

error_msg	db	07h,0dh,0ah,'printer error',0dh,0ah,'$'
control_string	db	6,ESC,EM,'4',ESC,EM,'1'
		db	20 dup(0)

begin		proc	near

		assume	ds:code,cs:code
		mov	ax,cs
		mov	ds,ax
		mov	si,offset control_string
		call	print_string
		jnc	exit

		mov	ah,9h
		mov	dx,offset error_msg
		int	21h

exit:		mov	ax,4c00h
		int	21h
begin		endp

start		endp
code		ends
		end	start

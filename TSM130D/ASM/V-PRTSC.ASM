page	60,132
Title	V-PRTSC.ASM --- Video Print Screen
;==============================================================================
;
;
;	Program : V-PRTSC.ASM
;	Purpose : This module handle hard copy operation
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: Jan 5 , 1988
;	Last update	:
;
;
;	Tools		: MASM Version 4.0
;			: LINK Version 3.51
;
;
;	Compile Method	: MASM V-PRTSC;
;
;==============================================================================

include	tsm.inc	
ifdef debug
include	v-prtsc.pub
endif

extrn	video_handle		:BYTE
extrn	video_mode		:BYTE
extrn	save_int05		:DWORD

extrn	check_text_mode		:NEAR
extrn	read_screen		:NEAR
extrn	control_pos_adj		:NEAR

public	hard_copy

code		segment public para 'code'
		assume	cs:code,ds:code

subttl		Thai Print Screen driver
page
;==============================================================================
;
;	INTERRUPT 05 - HARD COPY
;
;	This procedure handle hard copy in Thai mode
;
;
;==============================================================================
hard_copy	proc	far
		sti
		push	es
		push	di
		push	si
		push	ds
		push	ax
		push	bx
		push	cx
		push	dx
		push	bp

		;
		;	CHECK SCREEN MODE FOR HARD COPY
		;
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		call	check_text_mode
		jnz	hard_copy_x		;exit

		cmp	video_handle,HANDLE_3
		je	hard_copy_1

		cmp	video_handle,HANDLE_1
		ja	hard_copy_x		;exit

		cmp	video_mode,THAI_VIDEO
		jne	hard_copy_x		;exit
		je	hard_copy_1

hard_copy_x:	;
		;	JUMP TO OLD HARD COPY
		;
		pop	bp
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		pop	ds
		pop	si
		pop	di
		pop	es
		jmp	cs:save_int05

page
hard_copy_1:	;
		;	CHECK FOR REENTER
		;
		call	read_status_flag	;TEST PRINT SCREEN NOW IS
		cmp	al,PRTSC_WORKING	; IN PROCESS ?

		jne	hard_copy_2		;FREE, THEN DO PRINT SCREEN
		jmp	hard_copy_ret		;ELSE RETURN

hard_copy_2:	;
		;	TEST PRINTER
		;
		call	check_printer
		jz	hard_copy_2x		;no error
		jmp	hard_copy_ret

hard_copy_2x:	;
		mov	al,NUL	 		;NULL CHARACTER
		call	print_char		;PRINT IT
		jnc	hard_copy_3		;IF NO ERROR CONTINUE
		jmp	hard_copy_ret		;ELSE RETURN

hard_copy_3:	;
		;	SELECT MODE OF HARD COPY
		;
		mov	al,PRTSC_WORKING	;MARK WORKING STATUS
		call	set_status_flag

		call	hcopy_text		;DUMP THAI TEXT MODE

		;
		;	CHECK IF OPERATION FAIL
		;
		call	read_status_flag	;READ STATUS
		cmp	al,PRTSC_ERROR
		je	hard_copy_ret

		mov	al,PRTSC_FREE		;FREE STATUS FLAG
		call	set_status_flag

hard_copy_ret:	;
		;	EXIT HARD COPY
		;
		pop	bp
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		pop	ds
		pop	si
		pop	di
		pop	es
		iret

hard_copy	endp

subttl		<----  Subroutine -  Read Key Break   ---->
page
;==============================================================================
;
;	READ KEYBOARD BREAK
;
;	This procedure check if ESC key is pressed or not
;
;	input	:  none
;
;	output	:  - if ESC is pressed ,CF set
;
;
;==============================================================================
read_key_break	proc	near

		mov	ah,KEYSTROKE_STATUS	;CHECK KEYBOARD BREAK
		int	KB_IO
		jz	read_key_break_x	;NO KEY IS PRESSED

		mov	ah,KB_READ		;HAS KEY PRESS
		int	KB_IO			;READ IT

		cmp	al,_ESC			;IS BREAK KEY ?
		jnz	read_key_break_x	;NO, CONTINUE

		stc				;MARK ESC IS PRESSED
		ret

read_key_break_x:
		clc				;NO ESC
		ret

read_key_break	endp

subttl		<----  Subroutine -  Check Printer   ---->
;==============================================================================
;
;	CHECK PRINTER
;
;	This procedure check if printer is conect to computer before printing
;	if error occurred STATUS will be set
;
;	input	:  none
;
;	output	:	- if ok then ZR set
;
;
;==============================================================================
check_printer	proc	near
		push	ax
		push	bx
		push	cx
		push	dx
		push	si
		push	di
		push	es
		push	ds

		mov	dx,LPT1 		;SELECT PRINTER PORT
		mov	ah,2			;Check status

		int	PRINTER_INT		;CHAR IN AL

		test	ah,29h			;if not conect return C8h
						;    power off return 30h
		; jz if no error

		pop	ds
		pop	es
		pop	di
		pop	si
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		ret

check_printer	endp


subttl		<----  Subroutine -  Print Char   ---->
page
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

		int	PRINTER_INT		;CHAR IN AL

		test	ah,PRINTER_ERROR	;TEST PRINTER READY
		jz	print_char_x		;NO ERROR OCCUR

		mov	al,PRTSC_ERROR		;MARK ERROR OCCUR
		call	set_status_flag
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


subttl		<----  Subroutine -  Print String   ---->
page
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
print_str	proc	near

		push	ds
		push	si
		push	cx
		push	bx
		push	ax

		mov	ax,cs
		mov	ds,ax
		assume	ds:code
		cld
		xor	ax,ax
		lodsb				;GET LENGTH OF CHAR
		mov	cx,ax			;KEEP IN CX

print_str_1: 	;
		;	LOOP PRINT STRING
		;
		lodsb				;GET NEXT CHAR
		call	print_char		;PRINT IT
		jc	print_str_x		;ERROR OCCUR
		loop	print_str_1

print_str_x: 	;
		;	EXIT FROM PRINT STRING
		;
		pop	ax
		pop	bx
		pop	cx
		pop	si
		pop	ds
		ret

print_str	endp


subttl		<----  Subroutine - Read PrtSc Status	---->
page
;==============================================================================
;
;	READ PRINT SCREEN STATUS
;
;	This procedure read status of print screen at bios_data segment
;
;	input	:  none
;
;	output	:  (AL) - Status of Print Screen
;
;
;==============================================================================
read_status_flag	proc	near

		push	ds
		
		mov	ax,bios_data
		mov	ds,ax
		assume	ds:bios_data
		mov	al,prtsc_status 	;READ PRINT SCREEN STATUS FLAG

		pop	ds
		ret

read_status_flag	endp

subttl		<----  Subroutine - Set PrtSc Status   ---->
page
;==============================================================================
;
;	SET PRINT SCREEN STATUS
;
;	This procedure set status of print screen at bios_data segment
;
;	input	:  (AL) - Status of Print Screen to set
;
;	output	:  none
;
;
;==============================================================================
set_status_flag 	proc	near

		push	ds
		push	ax

		mov	ax,bios_data
		mov	ds,ax
		assume	ds:bios_data
		mov	prtsc_status,al 	;READ PRINT SCREEN STATUS FLAG

		pop	ax
		pop	ds
		ret

set_status_flag 	endp

subttl		<----	Hard Copy - TEXT MODE  ---->
page
;==============================================================================
;
;	HARD COPY - TEXT MODE 
;
;	This procedure dump screen of thai text mode to printer
;
;
;==============================================================================
hcopy_text_row	proc	near

		push	dx			;SAVE CURRENT ROW COUNTER
		mov	dl,0			;SET START COLUMN TO TOP
		mov	cx,MAX_COL		;COUNTER

hcopy_text_row_1:
		;	LOOP PRINT ONE ROW
		;
		call	read_screen		;READ AC FROM SCREEN

		call	print_char		;PRINT MIDDLE LINE IN AL
		jc	hcopy_text_row_x	;EXIT IF PRINT ERROR
		or	bl,bl			;HAS TOP LINE ?
		jz	hcopy_text_row_2	;NO,SKIP

		mov	al,bl
		call	print_char		;PRINT TOP LINE IN BL
		jc	hcopy_text_row_x	;EXIT IF PRINT ERROR

hcopy_text_row_2:
		or	bh,bh			;HAS BOTTOM LINE ?
		jz	hcopy_text_row_3	;NO,SKIP

		mov	al,bh
		call	print_char		;PRINT BOTTOM LINE IN BH
		jc	hcopy_text_row_x	;EXIT IF PRINT ERROR

hcopy_text_row_3:
		inc	dl			;SKIP COLUMN
		loop	hcopy_text_row_1	;UNTIL END ROW

		mov	al,CR
		call	print_char
		jc	hcopy_text_row_x	;EXIT IF PRINT ERROR
		mov	al,LF
		call	print_char

hcopy_text_row_x:
		;	EXIT
		;
		pop	dx
		ret

hcopy_text_row	endp

page
hcopy_text	proc	near
		;
		;	SETUP SEGMENT
		;
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		mov	al,0			;disable position adjust
		call	control_pos_adj
		push	ax			;Save old value

		mov	dx,0000h		;DX = CURRENT CURSOR

hcopy_text_1:	;
		;	START LOOP OF HARD COPY
		;	ALWAYS WAIT FOR BREAK KEY
		;
		call	read_key_break		;READ 'ESC' IS PRESSED
		jnc	hcopy_text_2		;JUMP IF NO BREAK KEY
		jmp	hcopy_text_x		;EXIT

hcopy_text_2:	;
		;	HARD COPY ONE ROW
		;
		call	check_printer
		jnz	hcopy_text_x
		call	hcopy_text_row		;ONE LINE PRINT
		jc	hcopy_text_x		;IF PRINTER ERROR EXIT

		inc	dh			;SKIP TO NEXT ROW
		cmp	dh,MAX_ROW		;END OF SCREEN ?
		jb	hcopy_text_1		;UNTIL END

hcopy_text_x:	;
		;	EXIT FROM HARD COPY TEXT
		;
		pop	ax			;recall adjust status
		call	control_pos_adj
		ret

hcopy_text	endp

code		ends
;
end

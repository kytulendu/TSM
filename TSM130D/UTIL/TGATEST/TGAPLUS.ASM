page	59,132
title	TGA+ testing program

; ***** Equiate Section *****

MONO_SEG	EQU	0b000h
DMC_PORT	EQU	03b8h
STATUS_PORT	EQU	03bah
INDEX_REG	EQU	03b4h
DATA_REG	EQU	03b5h
SCRN_ON_B	EQU	28h
SCRN_ON_NB	EQU	08h
SCRN_OFF	EQU	20h
ROM_GENERATOR	EQU	0		;xModeReg bit 0
RAM_FONT	EQU	1
NINE_WIDE	EQU	0		;xModeReg bit 1
EIGHT_WIDE	EQU	2	
FNT_4K		EQU	0		;xModeReg bit 2
FNT_48K		EQU	4
xModeReg	EQU	14h
ScoreReg	EQU	15h
STRIKEREG	EQU	16h
SCR_ON		EQU	28h
SCRN_OFF_TEXT  	EQU	20h
ID_MASK		EQU	00110000b
ID_CODE		EQU	00010000b
BLANK_CNT	EQU	2000h
FONT_SEG	EQU	0b400h
BLINK_ON_BIT	EQU	00100000b
NORMAL_MODE	EQU	0
MODE_4k		EQU	1
MODE_48k	EQU	2
Thai_48k_MODE	EQU	3
ThaiModeReg	EQU	3Fh

NORMAL_BLANK	EQU	0720h
BLANK_48k	EQU	0020h

;*****	MARCO section	*****

check_key	macro
	mov	ah,1
	int	16h
	endm

get_key	macro
	mov	ah,0
	int	16h
	endm

display_string	macro
	mov	ah,9
	int	21h
	endm

terminate	macro
	mov	ah,4Ch			; 'L'
	int	21h			; DOS Services  ah=function 4Ch
	endm

blink_on	macro
	mov	dx,DMC_PORT
	in	al,dx
	or	al,BLINK_ON_BIT
	out	dx,al
	endm

blink_off	macro
	mov	dx,DMC_PORT
	in	al,dx
	and	al,not BLINK_ON_BIT
	out	dx,al
	endm

cursor_off       macro
	mov	ah,01h		;set cursor off
	mov	ch,10h
	mov	cl,00h
	int	10h
        endm

cursor_on       macro
	mov	ah,01h		;set cursor off
	mov	ch,00h
	mov	cl,01h
	int	10h
        endm

set_normal_mode	macro
	mov	al,NORMAL_MODE
	mov	bx,NORMAL_BLANK
	call	prog_6845
	mov	dx,DMC_PORT
	mov	al,SCR_ON
	out	dx,al
	endm

set_4k_mode	macro
	mov	al,NORMAL_MODE
	mov	bx,NORMAL_BLANK
	call	prog_6845

	mov	dx,INDEX_REG		; port 3B4h, TGA+ reg index
	mov	al,xModeReg		;  al = 14h, select Ramfont modes
	out	dx,al			
	mov	dx,DATA_REG
	mov	al,5			; Use RamFont,9 bit wide,48k RamFont
	out	dx,al			; port 3B5h, TGA+ indxd data

	mov	dx,INDEX_REG		; port 3B4h, TGA+ reg index
	mov	al,ThaiModeReg		;  al = 3Fh, select Thai modes
	out	dx,al			
	mov	dx,DATA_REG
	mov	al,3			; Select Thai , clear P0 status
	out	dx,al			; port 3B5h, TGA+ indxd data

	mov	dx,INDEX_REG		; port 3B4h, TGA+ reg index
	mov	al,ScoreReg		;  al = 15h, define underscore position
	out	dx,al			
	mov	dx,DATA_REG
	mov	al,27			; Set underscore at 22th scan line
	out	dx,al			; port 3B5h, TGA+ indxd data

	mov	dx,INDEX_REG		; port 3B4h, TGA+ reg index
	mov	al,StrikeReg		;  al = 16h, define overstrike position
	out	dx,al			
	mov	dx,DATA_REG
	mov	al,22			; Set overstrike at 13th scan line
	out	dx,al			; port 3B5h, TGA+ indxd data
	endm

set_48k_mode	macro
	mov	al,MODE_48k
	mov	bx,BLANK_48k
	call	prog_6845

	mov	dx,INDEX_REG		; port 3B4h, TGA+ reg index
	mov	al,xModeReg		;  al = 14h, select Ramfont modes
	out	dx,al			
	mov	dx,DATA_REG
	mov	al,5			; Use RamFont,9 bit wide,48k RamFont
	out	dx,al			; port 3B5h, TGA+ indxd data

	mov	dx,INDEX_REG		; port 3B4h, TGA+ reg index
	mov	al,ThaiModeReg		;  al = 3Fh, select Thai modes
	out	dx,al			
	mov	dx,DATA_REG
	mov	al,0			; Select Thai , clear P0 status
	out	dx,al			; port 3B5h, TGA+ indxd data

	mov	dx,INDEX_REG		; port 3B4h, TGA+ reg index
	mov	al,ScoreReg		;  al = 15h, define underscore position
	out	dx,al			
	mov	dx,DATA_REG
	mov	al,13			; Set underscore at 22th scan line
	out	dx,al			; port 3B5h, TGA+ indxd data

	mov	dx,INDEX_REG		; port 3B4h, TGA+ reg index
	mov	al,StrikeReg		;  al = 16h, define overstrike position
	out	dx,al			
	mov	dx,DATA_REG
	mov	al,7			; Set overstrike at 13th scan line
	out	dx,al			; port 3B5h, TGA+ indxd data

	mov	dx,DMC_PORT
	mov	al,SCR_ON
	out	dx,al

	endm

set_Thai_48k_mode	macro
	mov	al,Thai_48k_MODE
	mov	bx,BLANK_48k
	call	prog_6845

	mov	dx,INDEX_REG		; port 3B4h, TGA+ reg index
	mov	al,xModeReg		;  al = 14h, select Ramfont modes
	out	dx,al			
	mov	dx,DATA_REG
	mov	al,5			; Use RamFont,9 bit wide,48k RamFont
	out	dx,al			; port 3B5h, TGA+ indxd data

	mov	dx,INDEX_REG		; port 3B4h, TGA+ reg index
	mov	al,ThaiModeReg		;  al = 3Fh, select Thai modes
	out	dx,al			
	mov	dx,DATA_REG
	mov	al,3			; Select Thai , clear P0 status
	out	dx,al			; port 3B5h, TGA+ indxd data

	mov	dx,INDEX_REG		; port 3B4h, TGA+ reg index
	mov	al,ScoreReg		;  al = 15h, define underscore position
	out	dx,al			
	mov	dx,DATA_REG
	mov	al,27			; Set underscore at 22th scan line
	out	dx,al			; port 3B5h, TGA+ indxd data

	mov	dx,INDEX_REG		; port 3B4h, TGA+ reg index
	mov	al,StrikeReg		;  al = 16h, define overstrike position
	out	dx,al			
	mov	dx,DATA_REG
	mov	al,22			; Set overstrike at 13th scan line
	out	dx,al			; port 3B5h, TGA+ indxd data

	mov	dx,DMC_PORT
	mov	al,SCR_ON
	out	dx,al
	endm

show_Block_1	macro	DispLine,Dispcol,offpat,NumLine,Attrb,Round
	local	dd11,dd22
	mov     di,160*DispLine+2*Dispcol
	mov	ax,MONO_SEG
	mov     es,ax
	mov	si,offpat
	mov 	bl,NumLine	     ;data  25 lines
dd11:
        mov	cx,Round	     ;80 column
dd22:
	mov	ah,Attrb
   	mov 	al,ds:[si]
	mov	es:[di],ax
	add	si,1
	add	di,2
	loop	dd22

	dec	bl
	mov	ax,NumLine
	xor	bh,bh
	sub	ax,bx
	mov	cx,160
	mul	cx
	add	ax,160*DispLine+2*Dispcol
	mov	di,ax

	or	bl,bl 
	jnz	dd11

	endm
show_Block_Thai_48k	macro	DispLine,Dispcol,offpat,NumLine,Attrb,Character,Round
	local	l11,l22
	mov     di,160*DispLine+2*Dispcol
	mov	ax,MONO_SEG
	mov	es,ax
	mov	si,offpat
	mov 	bl,NumLine
l11:
	
	mov	cx,Round
l22:
	mov	ah,Attrb			;0 = attr , a = table 10th
	mov     al,ds:[si]
	mov 	es:[di+4096],ax

	mov     ah,Character
   	mov 	al,ds:[si+80]
	mov	es:[di+4096*2],ax

	mov     ah,Attrb
	mov	al,ds:[si+80*2]
	mov     es:[di+4096*3],ax

	add	si,1
	add	di,2
	loop	l22

	add	si,160
	add	bp,1
	dec	bl

	mov	ax,NumLine
	xor	bh,bh
	sub	ax,bx
	mov	cx,160
	mul	cx
	add	ax,160*DispLine+2*Dispcol
	mov	di,ax

	or	bl,bl 
	jnz	l11
	endm

clear_screen	macro	blank,count
	cld
	mov	ax,MONO_SEG
	mov	es,ax
	xor	di,di
	mov	ax,blank
	mov	cx,count
	rep	stosw
	endm

code	segment para public
	assume cs:code,ds:data,es:nothing,ss:stack
;*****	Code Section	*****
start:
	mov	ax,data
	mov	ds,ax
	push	es
	mov	ax,stack
	add	ax,(128*2)/16+1
	mov	bx,es
	sub	ax,bx
	mov	bx,ax
	add	bx,10h+1		;for psp
	mov	ah,4Ah			; 'J'
	int	21h			; DOS Services  ah=function 4Ah
					;  change mem allocation, bx=siz
	pop	es
	jnc	size_ok
	assume	ds:data
	mov	dx,offset mem_error
	mov	ah,9
	int	21h
	mov	ax,4c00h
	int	21h

size_ok:
	mov	ax,es:[2ch]
	mov	comseg,ax
	mov	es,ax
	mov	di,0
	cld
scan:	mov	cx,8			; COMSPEC length
	mov	si,offset comspec
next_scan:
	lodsb
	scasb
	jnz	scan
	loop	next_scan
	mov	si,di
	mov	di,offset command_data
	mov	ax,ds
	push	ds
	push	es
	pop	ds
	mov	es,ax
next_move:
	lodsb
	or	al,al
	jz	end_move
	stosb
	jmp	next_move
end_move:
	pop	ds
	call	test_board		; See if we have a TGA+ LCS-8855/T
	cmp	byte ptr board_error_flag,0
	je	RamFont_ok
end_program:
	terminate
RamFont_ok:
	cld
	mov	ax,MONO_SEG
	mov	es,ax
	set_normal_mode
	blink_on
        cursor_off
	call	show_string
	call	read_key
	clear_screen NORMAL_BLANK,BLANK_CNT
	blink_off
        cursor_off
	call	show_string
	call	read_key
	clear_screen NORMAL_BLANK,BLANK_CNT

;	test_4k
;	set_4k_mode

	mov	dx,3BFh
	mov	al,3
	out	dx,al			; port 3BFh
	
	mov	data_0045,offset text_4k_data
	call	load_font
	
	cld
	mov	ax,MONO_SEG
	mov	es,ax
	blink_on
        cursor_off
	call	show_string_2
	call	read_key
	clear_screen NORMAL_BLANK,BLANK_CNT
	blink_off
        ;
cursor_off
	call	show_string_2

	call	read_key
	clear_screen NORMAL_BLANK,BLANK_CNT


;	test_48k
	mov	data_0045,offset text_48k_data	; (8125:04F0=0)
	call	load_font		; (3147)
	set_48k_mode
	blink_on
        ;
cursor_off
	call	show_string_48k
	call	read_key
	clear_screen BLANK_48k,BLANK_CNT
	blink_off
        ;
cursor_off
	call	show_string_48k
	call	read_key
	clear_screen BLANK_48k,BLANK_CNT
        cursor_on


;	test_Thai_48k
	set_Thai_48k_mode
	blink_on
	call	show_string_Thai_48k
	call	read_key
	clear_screen BLANK_48k,BLANK_CNT
	blink_off
	call	show_string_Thai_48k
	call	read_key
	clear_screen BLANK_48k,BLANK_CNT


;	test_end
	mov	data_0045,offset test_end_data
	call	load_font
	clear_screen NORMAL_BLANK,BLANK_CNT
	jmp end_program

;*****	Subroutines Section	*****

;***************************************************************************
;				PROG_6845
;
;	This procedure programs the 6845 for 9 x 14 matrix
;
;	bx = the blanking value used to clear the text buffer
;		blanking value = 0720h for text mode and 4k ramfont mode
;		blanking value = 020h for 48k ramfont mode.
;
;****************************************************************************

prog_6845	proc	near
;save blanking value
	push	bx
	
;select the appropriate data table
	or	al,al
	jnz	test_4k_mode
	mov	si,offset text_9x14
	jmp	short screen_off
test_4k_mode:
	dec	al
	jnz	test_48k_mode
	mov	si,offset text_9x14
	jmp	short screen_off
test_48k_mode:
	dec	al
	jnz	test_Thai_48k_mode
	mov	si,offset text_48k
	jmp	short screen_off
test_Thai_48k_mode:
	dec	al
	jnz	test_48k_mode
	mov	si,offset thai_48k

;turn the screen off
screen_off:
	mov	al,scrn_off_text
	mov	dx,dmc_port
	out	dx,al

;program the 6845
	mov	dx,index_reg
	mov	cx,14

	xor	ah,ah			;start from register 0

loadtable:
	mov	al,ah
	out	dx,al			;output the register number

	inc	dx			;point to the data register
	lodsb				;load al with next table value

	out	dx,al			;output data value

	inc	ah			;point to next register
	dec	dx			;point to index register

	loop	loadtable		;continue loading until done

;clear the text buffer, but leave the screen off

setup_ptr:
	mov	ax,MONO_SEG
	mov	es,ax
	xor	di,di
	mov	cx,blank_cnt
	pop	ax			;get blanking value

;clear the buffer
	rep	stosw

	ret

prog_6845	endp

;* * * * * * * * * * * * * * * * *
; TEST_BOARD - Performs two tests - first, makes sure that the current
;	       display mode is monochrome mode, then checks that it is
;	       a TGA+ card.
; RETURNS -  board_error_flag = 1 if TGA+ card is not detected
;* * * * * * * * * * * * * * * * *

test_board	proc	near

	int	11h			;check equipment list
	and	ax,0000000000110000b
	cmp	ax,0000000000110000b	;are "switches" set for monochrome?
	je	mono_ok	   		;yes - continue

	mov	dx,offset fail_message1 ;no - quit
	jmp	test_failed

mono_ok:		       	
	mov	dx,status_port		; record state 
	in	al,dx			
	and	al,80h			; save bit 7 for test
	mov	ah,al

	mov	cx,8000h

examine:
	in	al,dx			; take another reading
	and	al,80h			; again save bit seven
	cmp	al,ah
	jne	hgc  			; if bit 7 changes, then it
	loop	examine			; is a Hercules Graphics Card
    
	mov	dx,offset fail_message1
	jmp	test_failed		; after this long it must be
					; something else - quit.
        
hgc:	in	al,dx			; test for GB112
	and	al,id_mask		; clear all but bits 4 and 5

	cmp	al,id_code		; test ID bits
	jne	t_f_1			; exit if failed - not a GB112

; *** There must be a Thai testing routine inserted here ***

	ret				; normal return

t_f_1:
	mov	dx,offset fail_message2

test_failed:
	display_string
	mov	board_error_flag,1

	ret				; error return

test_board	endp			

show_string_Thai_48k	proc	near
	mov    offsetpat,offset pattern_3
        show_Block_Thai_48k    	0,0,offsetpat,7,8ah,80h,80

	mov    offsetpat,offset pattern_7 
        show_Block_Thai_48k    	7,0,offsetpat,6,0bh,0bh,80

	mov    offsetpat,offset pattern_6
        show_Block_Thai_48k    	12,0,offsetpat,5,8ah,80h,80

	mov    offsetpat,offset pattern_9
        show_Block_Thai_48k    	17,0,offsetpat,5,0ah,05h,80

      	mov    offsetpat,offset pattern_3
        show_Block_Thai_48k    	23,0,offsetpat,1,8ah,83h,80

      	mov    offsetpat,offset pattern_3
        show_Block_Thai_48k    	24,0,offsetpat,1,0cah,0c4h,80
	ret
show_string_Thai_48k	endp

show_string_48k	proc	near
	mov    offsetpat,offset pattern_0
        show_Block_1   0,0,offsetpat,6,88h,80
	mov     di,160*6 ;
	mov	ax,MONO_SEG
	mov     es,ax
	mov	si,offset pattern_2
	mov 	bl,19	   ;data 25 lines
	mov	bp,offset attr_pattern_48k
d11:

        mov	cx,80	   ;80 colunm
d22:
	mov	ah,ds:[bp]
   	mov 	al,ds:[si]
	mov	es:[di],ax
	add	si,1
	add	di,2
	loop	d22

	mov	al,82h
	mov	es:[di-1],al
	mov	es:[di-159],al

	add	bp,1
	dec	bl
	jnz	d11

	mov    offsetpat,offset pattern_11
        show_Block_1   21,1,offsetpat,3,00h,78

	mov    offsetpat,offset pattern_4
        show_Block_1   23,1,offsetpat,1,0c0h,78
	ret
show_string_48k	endp

show_string	proc	near
	mov    offsetpat,offset pattern_0
        show_Block_1   0,0,offsetpat,6,00001111b,80	 ;
	mov    offsetpat,offset pattern_1
        show_Block_1   6,0,offsetpat,19,00000111b,80	 ;
	mov    offsetpat,offset pattern_11
        show_Block_1   21,1,offsetpat,3,01111000b,78	 ; position of line,kide of pattern,number of line for data,attribute
	mov    offsetpat,offset pattern_4
        show_Block_1   23,1,offsetpat,1,11111000b,78 	 ; position of line,kide of pattern,number of line for data,attribute
	ret
show_string	endp

show_string_2	proc	near
	mov    offsetpat,offset pattern_10
        show_Block_1   0,0,offsetpat,20,00001111b,80	 ; position of line,kide of pattern,number of line for data,attribute
	mov    offsetpat,offset pattern_8
        show_Block_1   20,0,offsetpat,8,11111000b,80	 ;
	mov    offsetpat,offset pattern_11
        show_Block_1   21,1,offsetpat,3,01111000b,78	 ;
	ret
show_string_2	endp


read_key	proc	near
chk_key:
	check_key
	jz	chk_key
	get_key
	ret
read_key	endp

;฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
;			       SUBROUTINE
;ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
  
load_font	proc	near
		push	ds
		push	di
		push	si
		mov	ax,MONO_SEG
		mov	es,ax
		mov	dx,offset command_data
		mov	bx,offset data_0025
		mov	data_0025,0		; (8125:02C1=0)
		mov	ax,data_0045		; (8125:04F0=0)
		mov	data_0026,ax		; (8125:02C3=0)
		mov	data_0027,ds		; (8125:02C5=0)
		mov	data_0028,5Ch		; (8125:02C7=0)
		mov	data_0029,es		; (8125:02C9=0)
		mov	data_0030,6Ch		; (8125:02CB=0)
		mov	data_0031,es		; (8125:02CD=0)
		mov	ax,ds
		mov	es,ax
		mov	ax,4B00h
		int	21h			; DOS Services  ah=function 4Bh
						;  run progm @ds:dx, parm @es:bx
		pop	si
		pop	di
		pop	ds
		ret
load_font	endp
code	ends

data	segment	para public
	assume cs:code,ds:data,es:nothing,ss:stack
pattern_0	label	byte
db	'01234567890123456789012345678901234567890123456789012345678901234567890123456789'
db	'      ฺฤฤฤฤยฤฤฤฤฟ        ึฤฤฤฤาฤฤฤฤท        ีออออัออออธ        ษออออหออออป      '
db	'      ณ    ณ    ณ        บ    บ    บ        ณ    ณ    ณ        บ    บ    บ      '
db	'      รฤฤฤฤลฤฤฤฤด        วฤฤฤฤืฤฤฤฤถ        ฦออออุออออต        ฬออออฮออออน      '
db	'      ณ    ณ    ณ        บ    บ    บ        ณ    ณ    ณ        บ    บ    บ      '
db	'      ภฤฤฤฤมฤฤฤฤู        ำฤฤฤฤะฤฤฤฤฝ        ิออออฯออออพ        ศออออสออออผ      '
pattern_1	label 	byte     
db	'อออออออออออออออออออออออออหออออออออออออออออออออออออออออหอออออออออออออออออออออออออ'
db	'                         บ  OBJECTED-ORIENTED DESIGN  บ                         '
db	'                         ศออออออออออออออออออออออออออออผ                         '
db	'          Object-oriented design(OOD),like other information-oriented design    '
db	'     methodologies,create a representation of the real-world problem domain     '
db	'     and maps it into a solution domain that is software .Unlike other method,  '
db	'     OOD results in a design that interconnects data objects (data items) and   '
db	'     processing operations in a way that modularizes information and processing '
db	'     rather than procssing alone.                                               '
db	'          The unique nature of object-oriented design lies in its ability to    ' 
db	'     build upon three important software design concept|abstraction,information '
db	'     and modularity.All design methods strive for software that exhibits these  '
db	'     fundamental  characteristics,but only OOD provudes a mechanism that enable '
db	'     the designer to achieve all three without complexity or compromise.        '
db	'ีออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออธ'
db	'ณ                                                                             	ณ'
db	'ณ                                                                              ณ'
db	'ณ                                                                              ณ'
db	'ิออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออพ'
pattern_11	label	byte
db	'  "\/?.,!@#$`~{}[]\|?=-!@#$%^&*()_+!@#$%^&*()_+=-!@#$%^&*()_+=-!@#$%^`~\|'
db      27h,3ah,3bh,20h
db	'                < QUICK  BROWN  FOX  JUMPS  OVER  THE  LAZY  DOG >            '
pattern_4	label 	byte     
db	'                  "quick  brown fox  jumps  over  the lazy  dog"              '
pattern_2	label 	byte     
db	'ีออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออธ'
db	'ณ               ็    ์       ิ  ิ   ่          ่        ั ์  ั                 ณ'
db	'ณ         "    เปนมนษยสดประเสรฐเลศคณคา        กวาบรรดาฝงสตวเดรจฉาน             ณ'
db	'ณ                  ุ  ุ           ุ                   ู                        ณ'
db	'ณ           ่ ั ั   ิ                          ่ ้         ่ ่ ี  Ü            ณ'
db	'ณ         จงฝาฟนพฒนาวชาการ                    อยาลางผลาญฤๅเขนฆาบฑาÞคร          ณ'
db	'ณ                                                                              ณ'
db	'ณ         Ý่ื Û  Û    ่ ั ึ ั ่               ั  ั   ื  ั ี  ั   ั             ณ'
db	'ณ         ÞมถอÞทษÞกรธแชงซดฮดฮดดา              หดอภยเหมอนนกกฬาอชฌาสย            ณ'
db	'ณ                                                                              ณ'
db	'ณ          ิัิ     ิ  ํ    Ü                      Ü้  ๊    ๋   ่ ั             ณ'
db	'ณ         ปฏบตประพฤตกฎกาหนดÞจ                 พดจาÞห  จะ ๆ จา  นาฟงเอย ฯ "     ณ'
db	'ณ                                             ู                                ณ'
db	'ณ         ๐๑๒๓๔๕๖๗๘๙๐๑๒๓๔๕๖๗๘๙๐๑๒๓๔๕๖๗๘๙๐๑๒๓๔๕๖๗๘๙๐๑๒๓๔๕๖๗๘๙๐๑๒๓๔๕๖๗๘๙         ณ'
db	'ฦออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออต'
db	'ณ                                                                             	ณ'
db	'ณ                                                                              ณ'
db	'ณ                                                                              ณ'
db	'ภฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤู'
pattern_3	label 	byte     
db      '                                                                                '
db	'01234567890123456789012345678901234567890123456789012345678901234567890123456789'
db      '                                                                                '
db      '                                                                                '
db	'      ฺฤฤฤฤยฤฤฤฤฟ        ึฤฤฤฤาฤฤฤฤท        ีออออัออออธ        ษออออหออออป      '
db      '      ณ    ณ    ณ        บ    บ    บ        ณ    ณ    ณ        บ    บ    บ      '
db      '      ณ    ณ    ณ        บ    บ    บ        ณ    ณ    ณ        บ    บ    บ      '
db	'      ณ    ณ    ณ        บ    บ    บ        ณ    ณ    ณ        บ    บ    บ      '
db      '      ณ    ณ    ณ        บ    บ    บ        ณ    ณ    ณ        บ    บ    บ      '
db      '      ณ    ณ    ณ        บ    บ    บ        ณ    ณ    ณ        บ    บ    บ      '
db	'      รฤฤฤฤลฤฤฤฤด        วฤฤฤฤืฤฤฤฤถ        ฦออออุออออต        ฬออออฮออออน      '
db      '      ณ    ณ    ณ        บ    บ    บ        ณ    ณ    ณ        บ    บ    บ      '
db      '      ณ    ณ    ณ        บ    บ    บ        ณ    ณ    ณ        บ    บ    บ      '
db	'      ณ    ณ    ณ        บ    บ    บ        ณ    ณ    ณ        บ    บ    บ      '
db      '      ณ    ณ    ณ        บ    บ    บ        ณ    ณ    ณ        บ    บ    บ      '
db      '      ณ    ณ    ณ        บ    บ    บ        ณ    ณ    ณ        บ    บ    บ      '
db	'      ภฤฤฤฤมฤฤฤฤู        ำฤฤฤฤะฤฤฤฤฝ        ิออออฯออออพ        ศออออสออออผ      '
db      '                                                                                '
db      '                                                                                '
db	'ออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออ'
db      '                                                                                '
pattern_7      label 	byte     
db	'                þ    ์  ý    ิ  ิ   ่          ่      ý ั ์  ั                  '
db	'          "    เนมนษยสดระเสรเลศคณคา        กวาบรรดางสตวเดรจฉาน              '
db	'                   ุ  ุ       “   ุ                   ู                         '
db	'            ÿ ü ั   ิ                          ่ ้         ่ ่ ี  Ü             '
db	'          จงานพฒนาวชาการ                    อยาลางผลาๅเขนฆาบฑาÞคร           '
db	'                                                       ””                      '
db	'          Ý่ื Û  Û    ่ ั ึ ั ่               ั  ั   ื  ั ี  ั   ั              '
db	'          ÞมถอÞทษÞกรธแชงซดฮดฮดดา              หดอภยเหมอนนกกฬาอชฌาสย             '
db	'                                                                                '
db	'          ýิัิý    ิ  ํ    Ü                      Ü้  ๊    ๋   ่ ü              '
db	'          บตระพตกกาหนดÞจ                 พดจาÞห  จะ ๆ จา  นางเอย ฯ "      '
db	'           ’      ”  ‘                        ู          ”                      '
db	'                                                                                '
db	'          ๐๑๒๓๔๕๖๗๘๙๐๑๒๓๔๕๖๗๘๙๐๑๒๓๔๕๖๗๘๙๐๑๒๓๔๕๖๗๘๙๐๑๒๓๔๕๖๗๘๙๐๑๒๓๔๕๖๗๘๙          '
db	'                                                                                '
pattern_10      label 	byte     		    
db	'01234567890123456789012345678901234567890123456789012345678901234567890123456789'
db	'      ––––––––        ––––––––        ––––––––        ––––––––      '
db	'      •    •    •        •    •    •        •    •    •        •    •    •      '
db	'      ––––—––––        ––––—––––        ––––—––––        ––––—––––      '
db	'      •    •    •        •    •    •        •    •    •        •    •    •      '
db	'      ––––––––        ––––––––        ––––––––        ––––––––      '
pattern_9      label 	byte     		    
db	'                ็    ์       ิ  ิ   ่          ่        ั ์  ั                  '
db	'          "    เปนมนษยสดประเสรฐเลศคณคา        กวาบรรดาฝงสตวเดรจฉาน              '
db	'                   ุ  ุ           ุ                   ู                         '
db	'            ่ ั ั   ิ                          ่ ้         ่ ่ ี  Ü             '
db	'          จงฝาฟนพฒนาวชาการ                    อยาลางผลาญฤๅเขนฆาบฑาÞคร           '
db	'                                                                                '
db	'          Ý่ื Û  Û    ่ ั ึ ั ่               ั  ั   ื  ั ี  ั   ั              '
db	'          ÞมถอÞทษÞกรธแชงซดฮดฮดดา              หดอภยเหมอนนกกฬาอชฌาสย             '
db	'                                                                                '
db	'           ิัิ     ิ  ํ    Ü                      Ü้  ๊    ๋   ่ ั              '
db	'          ปฏบตประพฤตกฎกาหนดÞจ                 พดจาÞห  จะ ๆ จา  นาฟงเอย ฯ "      '
db	'                                              ู                                 '
db	'                                                                                '
db	'          ๐๑๒๓๔๕๖๗๘๙๐๑๒๓๔๕๖๗๘๙๐๑๒๓๔๕๖๗๘๙๐๑๒๓๔๕๖๗๘๙๐๑๒๓๔๕๖๗๘๙๐๑๒๓๔๕๖๗๘๙          '
db	'                                                                                '
pattern_8      label 	byte     		    
db	'––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––'
db	'•                                                                              •'
db	'•                                                                              •'
db	'•                                                                              •'
db	'––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––'
pattern_6	label 	byte     
db	'                                                                                '
db	'ีออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออธ'
db	'ณ                                                                              ณ'
db	'ณ                                                                              ณ'
db	'ณ  "\/?.,!@#$`~{}[]\|?=-!@#$%^&*()_+!@#$%^&*()_+=-!@#$%^&*()_+=-!@#$%^`~\|    ณ'
db	'ณ                                                                              ณ'
db	'ณ                                                                              ณ'
db	'ณ                < QUICK  BROWN  FOX  JUMPS  OVER  THE  LAZY  DOG >            ณ'
db	'ณ                                                                              ณ'
db	'ณ                                                                              ณ'
db	'ณ                  "quick  brown fox  jumps  over  the lazy  dog"              ณ'
db	'ณ                                                                              ณ'
db	'ณ                                                                              ณ'
db	'ภฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤฤู'
db	'                                                                                '
attr_pattern_48k	label	byte
	db     82h;   7
	db     05h;   8
	db     05h;   9
	db     05h;   10
	db     05h;   11
	db     05h;   12
	db     05h;   13
	db     05h;   14
	db     05h;   15
	db     05h;   16
	db     05h;   17
	db     05h;   18
	db     05h;   19
	db     05h;   20
	db     82h;   21
	db     82h;   22
	db     82h;   23
	db     82h;   24
	db     82h;   25
board_error_flag	db	?
;demo_graphics	db	offset text_48k_data - offset $ - 1
;		db	'/C DEMOX.EXE', 0Dh
text_48k_data	db	offset test_end_data - offset $ - 1
		db	'/C RF.COM DEMO3.FNT', 0Dh
test_end_data	db	offset text_4k_data - offset $ - 1
		db	'/C RF.COM',0Dh
text_4k_data	db	offset command_data - offset $ - 1
		db	'/C RF.COM THAI.BIN', 0Dh
command_data	db	64 dup(0)
comspec		db	'COMSPEC='
offsetpat	dw	?
comseg		dw	?
data_0025	dw	0
data_0026	dw	0
data_0027	dw	0
data_0028	dw	0
data_0029	dw	0
data_0030	dw	0
data_0031	dw	0

data_0045	dw	0

fail_message1	db	0dh,0ah,'ERROR - Program can not run in this '
		db	'display mode.',0dh,0ah,'$'
fail_message2	db	0dh,0ah,'ERROR - TGA+ Card not detected in '
		db	'system.',0dh,0ah,'$'
;the data below is used to program the 6845 for 9 dot text
; ***	9 dots wide 14 dots high   ***
text_9x14	db	61h,50h,52h,0Fh,19h,6,19h,19h,2,0Dh,0Bh,0Ch,0,0
; ***	9 dots wide 14 dots high with blink cursor   ***
text_48k	db	61h,50h,52h,0Fh,19h,6,19h,19h,2,0Dh,0Bh,0Ch,0,0
; ***	9 dots wide 14 dots high with blink cursor   ***
thai_48k	db	61h,50h,52h,0Fh,19h,6,19h,19h,3,1bh,2Bh,0Ch,0,0

; ***	Hercules graphics 720 * 350   ***
hercules_parms	db	35h, 2Dh, 2Eh, 7, 5Bh, 2
		db	57h, 57h, 2, 3, 0, 0

; ***	Hercules graphics 720 * 350   ***
high_hercules_parms	db	35h, 2Dh, 2Eh, 7, 5Bh, 2
			db	58h, 58h, 3, 7, 0, 0

mem_error	db	'Not enough memory',0dh,0ah,'$'
data	ends

stack	segment	para stack
	dw	128 dup (0)
stack	ends
	end	start


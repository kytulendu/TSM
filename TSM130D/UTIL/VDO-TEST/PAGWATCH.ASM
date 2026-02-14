POST1		=	( 0*80 + 70 )*2
POST2		=	POST1 + 10

bios_data	segment at 40h 
		org	49h
crt_mode	db	?		;Current crt mode
crt_cols	dw	?		;Number of column on screen
crt_len 	dw	?		;Length of regen in byte
crt_start	dw	?		;Starting address in regen buffer
cursor_posn	dw	8 dup(?)	;Cursor for each of up to 8 pages
cursor_mode	dw	?		;Current cursor mode setting
active_page	db	?		;Current page being displayed
addr_6845	dw	?		;Base address for active display card
crt_mode_set	db	?		;Current setting of 3x8 register
crt_palette	db	?		;Current palette setting of color card

bios_data	ends


code		segment para public 'code'
		assume	cs:code,ds:code
		org	100h
start		proc	far
		jmp	main
SELECT_INT	=	08h*4	;TIMER int
intxx	label	dword
intxx_code	dw	?
intxx_seg	dw	?
crt_port	dw	0
crt_seg		dw	0
creal_type	dw	0
creal_posn	dw	0
real_page_offset	dw	0

int_timer	proc	far
		assume	cs:code
		pushf
		call	dword ptr cs:intxx
		call	test_page
		iret
int_timer	endp

test_page	proc	near
		push	ax
		push	bx
		push	cx
		push	dx
		push	si
		push	di
		push	bp
		push	ds
		push	es
		
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		call	get_real_page_offset
		mov	cs:real_page_offset,ax

		mov	ax,040h			;bios
		mov	es,ax
		assume	es:bios_data

		mov	al,es:active_page
		xor	ah,ah
		mov	di,ax
		mov	ax,POST1		;at
		call	show_hex
		
		mov	di,cs:real_page_offset	;show offset
		mov	ax,POST2		;at
		call	show_hex

		pop	es
		pop	ds
		pop	bp
		pop	di
		pop	si
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		ret
test_page	endp

;============================================================================
; Get Page Offset
;
; Return: AX = Offset
;
get_real_page_offset	proc	near

		assume	ds:code,es:nothing
		mov	dx,cs:crt_port
		mov	al,0ch			;Start address high
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		in	al,dx
		jmp	short $+2		;DELAY
		mov	ah,al

		dec	dx
		mov	al,0dh			;Start address low
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		in	al,dx
		shl	ax,1			;make offset
		ret

get_real_page_offset	endp


;============================================================================
; Show Hex
; input DI = 4 hex number
;       AX = offset on B000 segment
;
		assume	ds:code,es:nothing
hex_table	db	'0123456789ABCDEF'
show_1		proc	near
		and	al,0fh
		xlat	cs:[bx]
		mov	ah,70h		;rev attr
		mov	es:[di],ax
		add	di,2
		ret		
show_1		endp

show_2		proc	near
		push	ax
		mov	ax,0720h
		mov	es:[di],ax
		mov	es:[di+2],ax
		mov	es:[di+4],ax
		mov	es:[di+6],ax
		pop	ax
		ret
show_2		endp


show_hex	proc	near
		assume	ds:code,es:nothing
		push	ax
		push	bx
		push	cx
		push	dx
		push	di
		push	es

		mov	dx,di	;hex
		mov	di,ax	;addr
		add	di,cs:real_page_offset
		
		mov	ax,cs:crt_seg
		mov	es,ax
		call	show_2	;clear

		mov	bx,offset hex_table
		mov	cl,4		;shift
		; 1 nibble
		mov	al,dh
		shr	al,cl
		call	show_1
				
		; 2 nibble
		mov	al,dh
		call	show_1
		
		; 3 nibble
		mov	al,dl
		shr	al,cl
		call	show_1
				
		; 4 nibble
		mov	al,dl
		call	show_1

		pop	es
		pop	di
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		ret
show_hex	endp

main:
		assume	cs:code,es:nothing
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		mov	ah,0fh			;get mode
		int	10h
		mov	dx,03B4h		;for mono
		mov	di,0b000h

		cmp	al,07h
		je	set_port
		mov	dx,03D4h		;for color
		mov	di,0b800h

set_port:
		mov	crt_port,dx
		mov	crt_seg,di

		xor	ax,ax
		mov	es,ax
		mov	ax,es:[SELECT_INT]
		mov	cs:intxx_code,ax
		mov	ax,es:[SELECT_INT+2]
		mov	cs:intxx_seg,ax

		cli
		mov	ax,offset int_timer
		mov	es:[SELECT_INT],ax
		mov	ax,cs
		mov	es:[SELECT_INT+2],ax
		sti

		mov	dx,offset main
		inc	dx
		int	27h

start		endp
code		ends
		end	start


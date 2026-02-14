;
; Cursor Watch Utilities
;

POST1		=	(0*80 + 60)*2
POST2		=	(1*80 + 60)*2
POST3		=	(2*80 + 60)*2
PWIDTH		=	(5)*2

POST1_1		=	POST1 
POST1_2		=	POST1 + 1*PWIDTH
POST1_3		=	POST1 + 2*PWIDTH

POST2_1		=	POST2 
POST2_2		=	POST2 + 1*PWIDTH
POST2_3		=	POST2 + 2*PWIDTH

POST3_1		=	POST3 
POST3_2		=	POST3 + 1*PWIDTH
POST3_3		=	POST3 + 2*PWIDTH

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
int08		label	dword
int08_code	dw	?
int08_seg	dw	?
int10		label	dword
int10_code	dw	?
int10_seg	dw	?
crt_port	dw	0
crt_seg		dw	0
creal_type	dw	0
creal_posn	dw	0
creal_offset	dw	0

;
; Test Set Cursor by BIOS
;
int_video	proc	far
		assume	cs:code
		cmp	ah,1		;set cursor type
		jne	int_v1
		call	disp_cursor_type
		jmp	int_vx

int_v1:
		cmp	ah,2		;set cursor posn
		jne	int_vx
		call	disp_cursor_posn
		jmp	int_vx

int_vx:
		pushf
		call	dword ptr cs:[int10]
		iret
int_video	endp

;
; show set cursor type by BIOS in CX
;
disp_cursor_type	proc	near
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

		mov	di,cx			;show cursor type
		mov	ax,POST3_1		;at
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
disp_cursor_type	endp

;
; show set cursor posn by BIOS in DX
;
disp_cursor_posn	proc	near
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

		mov	di,dx			;show cursor posn
		mov	ax,POST3_2		;at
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
disp_cursor_posn	endp

;
; Test Set Cursor by TIMER
;
int_timer	proc	far
		assume	cs:code
		pushf
		call	dword ptr cs:[int08]
		call	test_cursor
		iret
int_timer	endp

test_cursor	proc	near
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

		call	get_real_cursor_type
		mov	creal_type,ax

		call	get_real_cursor_posn
		mov	creal_offset,ax
		mov	creal_posn,dx

		mov	di,creal_type		;show ctype
		mov	ax,POST1_1		;at
		call	show_hex
				
		mov	di,creal_posn		;show cposn
		mov	ax,POST1_2		;at
		call	show_hex

		mov	di,creal_offset		;show coffset
		mov	ax,POST1_3		;at
		call	show_hex

		mov	ax,040h			;bios
		mov	es,ax
		assume	es:bios_data

		mov	di,es:cursor_mode
		mov	ax,POST2_1		;at
		call	show_hex
		
		mov	di,es:cursor_posn
		mov	ax,POST2_2		;at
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
test_cursor	endp

;============================================================================
; Get Cursor Position
;
; Return: AX = crt offset
;	  DX = row,column
;
get_real_cursor_posn	proc	near
		assume	ds:code,es:nothing
		mov	dx,cs:crt_port
		mov	al,0eh
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		in	al,dx
		jmp	short $+2		;DELAY
		mov	ah,al

		dec	dx
		mov	al,0fh
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		in	al,dx

		push	ax
		mov	dl,80
		div	dl
		mov	dh,al			;ROW
		mov	dl,ah			;COLUMN
		pop	ax
		ret

get_real_cursor_posn	endp

;============================================================================
; Get Cursor Type
;
; Return: AX = Type
;
get_real_cursor_type	proc	near

		assume	ds:code,es:nothing
		mov	dx,cs:crt_port
		mov	al,0ah
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		in	al,dx
		jmp	short $+2		;DELAY
		mov	ah,al

		dec	dx
		mov	al,0bh
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		in	al,dx
		ret

get_real_cursor_type	endp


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

set_port:	mov	crt_port,dx
		mov	crt_seg,di

		xor	ax,ax
		mov	es,ax


		;
		;	Setup Video interrupt
		;
		mov	ax,es:[10h*4]
		mov	cs:int10_code,ax
		mov	ax,es:[10h*4 + 2]
		mov	cs:int10_seg,ax

		cli
		mov	ax,offset int_video
		mov	es:[10h*4],ax
		mov	ax,cs
		mov	es:[10h*4 +2],ax
		sti


		;
		;	Setup Timer interrupt
		;
		mov	ax,es:[08h*4]
		mov	cs:int08_code,ax
		mov	ax,es:[08h*4 + 2]
		mov	cs:int08_seg,ax

		cli
		mov	ax,offset int_timer
		mov	es:[08h*4],ax
		mov	ax,cs
		mov	es:[08h*4 +2],ax
		sti

		mov	dx,offset main
		inc	dx
		int	27h

start		endp
code		ends
		end	start


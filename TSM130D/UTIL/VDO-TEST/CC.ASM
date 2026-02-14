code	segment
	assume	cs:code,ds:code
	org	100h
start:
	call	set_real_cursor_posn_tgap
	call	get_real_cursor_posn_tgap
;	call	check_tgap
	mov	ax,0
	int	16h
	int	3

	mov	ax,4c00h
	int	21h


set_real_cursor_type_tgap	proc	near
		mov	cx,0b0ch
		mov	dx,3b4h
		mov	al,0ah
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		mov	al,ch
		out	dx,al
		jmp	short $+2		;DELAY
		mov	ah,al

		dec	dx
		mov	al,0bh
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		mov	al,cl
		out	dx,al
		ret

set_real_cursor_type_tgap	endp

set_real_cursor_posn_tgap	proc	near
		mov	cx,0ffffh
		mov	dx,3d4h
		mov	al,0eh
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		mov	al,ch
		out	dx,al
		jmp	short $+2		;DELAY

		dec	dx
		mov	al,0fh
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		mov	al,cl
		out	dx,al
		ret

set_real_cursor_posn_tgap	endp

get_real_cursor_type_tgap	proc	near

		mov	dx,3b4h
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

get_real_cursor_type_tgap	endp

get_real_cursor_posn_tgap	proc	near

		mov	dx,3d4h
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
		mov	bx,ax

		shl	ax,1	;* note this point is differ from vga,ega,mcga

		ret

get_real_cursor_posn_tgap	endp

in_p3f		proc	near
		push	dx
		mov	dx,3b4h
		mov	al,3fh
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		in	al,dx
		pop	dx
		ret
in_p3f		endp

out_p3f		proc	near
		push	dx
		push	ax
		mov	dx,3b4h
		mov	al,3fh
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		pop	ax
		out	dx,al
		pop	dx
		ret
out_p3f		endp

check_tgap	proc	near
		xor	dx,dx
		call	in_p3f
		push	ax

		mov	ah,al
		and	ax,7f7fh
		call	out_p3f
		call	in_p3f
		cmp	ah,al
		mov	dx,1
		jne	check_tgap_err

		and	al,7fh
		call	out_p3f
		push	es
		mov	ax,0b000h
		mov	es,ax
		mov	di,80*25*2 + 1
		xchg	al,es:[di]		
		xchg	al,es:[di]		
		pop	es
		call	in_p3f
		test	al,80h		
		mov	dx,2
		jz	check_tgap_err
		
		pop	ax
		call	out_p3f
		mov	ax,-1
		mov	dx,3
		ret
check_tgap_err:
		pop	ax
		call	out_p3f
		mov	ax,0
		ret

check_tgap	endp
code	ends
end	start


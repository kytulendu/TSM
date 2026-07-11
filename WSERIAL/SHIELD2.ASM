; SHIELD2.ASM - Perform decrypt exe file content that encrypt by WSERIAL.EXE
;		This is the shield no 2,3
;
; 19 Sep 1991  Create by Supoat Satirapiputkun
;
PAGE 60,132

cipher_record	struc
cipher		db	?	;00h = cipher byte
next_jmp	dw	?	;01h = next address
cipher_record	ends

code		segment	para public 'code'

		assume	cs:code,ds:code,es:nothing
start		proc	near
		pop	si		;Make SI = start of cifer record
		jmp	shield1

buff_ds		dw	0
buff_es		dw	0

start_offset	equ	(offset start   - offset skip)
save_ds		equ	(offset buff_ds - offset skip)
save_es		equ	(offset buff_es - offset skip)

shield1:	call	skip		;make BX = base	of storage variable
skip:		pop	bx

		;
		;	Save register
		;
		mov	cs:save_ds[bx],ds	;save psp segment
		mov	cs:save_es[bx],es	;save psp segment

		;set up all segment to com file
		mov	ax,cs
		mov	ds,ax
		mov	es,ax

		lea	di,start_offset[bx]	;get end address to decript
		mov	cx,di
		sub	cx,si			;get count
		lea	di,[si].cipher

xor_loop:	;
		;	Decript by contstant xor with cipher key
		;
		;
		mov	al,[di+1]
		xor	[di],al
		inc	di
		loop	xor_loop

		mov	ax,si			;next cipher record
		add	ax,3
		push	ax			;keep in stack
		mov	si,[si].next_jmp
		mov	ds,cs:save_ds[bx]	;recall psp segment
		mov	es,cs:save_es[bx]	;recall psp segment
		jmp	si			;Jmp next address

start		endp
code		ends
		end	start

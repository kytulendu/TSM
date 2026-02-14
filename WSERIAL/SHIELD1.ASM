; SHIELD1.ASM - Perform decript exe file content that encript by WSERIAL.EXE
;		This is the first shield and it will call to shield 2,3,4
; 
; 19 Sep 1991  Create by Supoat Satirapiputkun
; 11 Dec 1992  Put code to check that the exe file has been write serial
;	       if not, Tell user to contact ThaiSoft technical support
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

err_msg		db	'EXE file corrupted.'
		db 	' Please contact ThaiSoft technical support.'
		db	0dh,0ah,'$'

buff_ds		dw	0
buff_es		dw	0

err_offset	equ	(offset err_msg   - offset skip)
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

		;
		;	Check signature 1 2 3 4
		; 	to make sure that this exe file has been
		;	write serial no. if not, terminate program
		;
		cmp	byte ptr [di+0],1	;cipfer 1
		jne	xor_loop		;ok
		cmp	byte ptr [di+3],2	;cipfer 2
		jne	xor_loop		;ok
		cmp	byte ptr [di+6],3	;cipfer 3
		jne	xor_loop		;ok
		cmp	byte ptr [di+9],4	;cipfer 4
		jne	xor_loop		;ok

		lea	dx,err_offset[bx]
		mov	ah,9			;write string
		int	21h
		mov	ax,4c01h		;exit program
		int	21h
		
		;
xor_loop:	;
		;	Decript by contstant xor with cipher key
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


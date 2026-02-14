;Patch interupt 17h to reject function that greter than 3h
;because some machine will hang eg. TWIN head 590
;note: must tell user to run this before TSM

code		segment para public 'code'
		assume	cs:code,ds:code
		org	100h
start		proc	far
		jmp	main
SELECT_INT	=	17h*4	;Printer int

intxx	label	dword
intxx_code	dw	?
intxx_seg	dw	?

int_prt		proc	far
		assume	cs:code
		cmp	ah,3
		ja	int_prt_x
		pushf
		call	dword ptr cs:intxx
int_prt_x:	iret
int_prt		endp

main:
		assume	cs:code,es:nothing
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		xor	ax,ax
		mov	es,ax
		mov	ax,es:[SELECT_INT]
		mov	cs:intxx_code,ax
		mov	ax,es:[SELECT_INT+2]
		mov	cs:intxx_seg,ax

		cli
		mov	ax,offset int_prt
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
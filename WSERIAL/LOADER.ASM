; LOADER.ASM - perform exe file relocate by add this module to end of
;              exe file and put jump struction to begin of file
; 
; 29 Aug 1987  Create by Supoat Satirapiputkun
; 19 Sep 1991  modiify to make exe output file
;
PAGE 60,132

exe_header	struc
file_type	db	?	;00h = 4D
		db	?	;01h = 5A
last_page	dw	?	;02h = Last page byte size
file_size	dw	?	;04h = Size of file in 512-byte page
relo_number	dw	?	;06h = Number of reloaction table item
header_size	dw	?	;08h = Size of header in 16-byte
min_para	dw	?	;0Ah
max_para	dw	?	;0Ch
ss_value	dw	?	;0Eh
sp_value	dw	?	;10h
check_sum	dw	?	;12h
ip_value	dw	?	;14h
cs_value	dw	?	;16h
first_relo	dw	?	;18h
exe_header	ends

psp_header	struc
go_int20h	db	?	;00h = CD
		db	?	;01h = 20
top_mem		dw	?	;02h = Top of memory
		db	6 dup(?)
terminate_ip	dw	?	;0A
terminate_cs	dw	?	;0C
brk_exit_ip	dw	?	;0E
brk_exit_cs	dw	?	;10
cr_error_ip	dw	?	;12		
cr_error_cs	dw	?	;14		
		db	3ah dup(?)
dos_call	dw	?	;50h
		db	0ah dup(?)
fcb_1		db	10h dup(?)	;05Ch
fcb_2		db	10h dup(?)	;06Ch
		db	04h dup(?)	;07Ch
cmd_line	db	80h dup(?)	;080h

psp_header	ends

PSP_LENGTH	=	100h	;byte length

code		segment	para public 'code'

		assume	cs:code,ds:code,es:nothing
start		proc	near
		pop	si	;Make SI = start of load file
		jmp	load

buff_ip		dw	0100h	;-0B = IP
buff_cs		dw	0	;- 9 = CS + start file header
buff_sp		dw	0fffeh	;- 7 = SP
buff_ss		dw	0	;- 5 = SS + start file header		

save_ip		equ	(offset buff_ip - offset skip)		
save_cs		equ	(offset buff_cs - offset skip)	
save_sp		equ	(offset buff_sp - offset skip)	
save_ss		equ	(offset buff_ss - offset skip)	

load:		call	skip		;make BX = base	of storage variable	
skip:		pop	bx				

		push	ds		;save psp segment
		push	es
	
		;set up all setment to com file
		mov	ax,cs
		mov	ds,ax
		mov	es,ax
	
		mov	save_cs[bx],ax	;assume com file  		
		mov	save_ss[bx],ax

;		We use address at file type to keep address of serial message

;;		cmp	word ptr file_type[si],05A4Dh	;is it exe file ?	
;;		jne     move_code
	
		;Yes, then perform relocate items of exe file
		call	relocate

move_code:
		mov	cx,bx			;BX = base of loader		
		sub	cx,si			;SI = start of code	
		sub	cx,(offset skip - offset start) 

;;		mov	di,PSP_LENGTH		;place code at end psp segment	
		mov	di,0
		cld
		repz	movsb			;move code		

		;
		; Pop before setup stack
		;
		pop	es			;recall psp segment
		pop	ax			;recall psp

		cli				;set up stack segment	
		mov	ss,save_ss[bx]			
		mov	sp,save_sp[bx]			
		sti
		mov	ds,ax			;recall psp

		;Execute it!
		jmp	dword ptr cs:save_ip[bx]

start		endp


relocate	proc	near

		mov	ax,cs			;set up segment	
;;;		add	ax,psp_length/10h		
		;
		;now AX = segment to place code = relocate value
		;so,we can set SS:SP,CS:IP of exe file 
		;
		mov	cx,word ptr ss_value[si]	
		add	cx,ax				
		mov	save_ss[bx],cx			
		mov	cx,word ptr cs_value[si]	
		add	cx,ax				
		mov	save_cs[bx],cx			
		mov	cx,word ptr sp_value[si]	
		mov	save_sp[bx],cx			
		mov	cx,word ptr ip_value[si]	
		mov	save_ip[bx],cx			

		; Check how many items 
		mov	cx,word ptr relo_number[si]	
		jcxz	relocate_2		;skip if no items found				

		; Start relocate
		mov	di,word ptr first_relo[si]	
		add	di,si			;bias with start of  header

relocate_1:
		mov	dx,word ptr header_size[si]
	       	add	dx,word ptr [di+2]	;get segment offset
		shl	dx,1			;make segment of offset
		shl	dx,1
		shl	dx,1
		shl	dx,1 

		add	dx,word ptr [di]	;add with offset
		add	dx,si			;bias with start of header		
	
		xchg	dx,di			;I need base register !
		add	[di],ax			;relocate !
		xchg	dx,di			;recall DI
		add	di,4			;skip item
		loop	relocate_1

relocate_2:
		mov	dx,word ptr header_size[si]
		shl	dx,1			;make segment of offset
		shl	dx,1
		shl	dx,1
		shl	dx,1
		add	si,dx			;make SI point to start of code
		ret

relocate 	endp
code		ends
		end	start


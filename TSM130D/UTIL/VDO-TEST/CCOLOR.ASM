page	60,132
TITLE	CCOLOR.ASM --- Set color cursor 
;============================================================================
;
;
;	Program 	: CCOLOR.ASM
;	Written by	: Supoat Satirapiputkun
;	Date		: May 15 ,1990
;
;============================================================================

include	tsm.inc				; common equates include file.

ENVIRONMENT_SEG	=	02Ch		;Segment Address of the Environment
SIB_OFFSET	=	0F0h		;AZ-EVERTRAK SIB far pointer
CMD_PARM_LENGTH	=	080h
CMD_PARM_BUFFER	=	081h

code		segment para public 'code'
		assume	cs:code, ds:code
		org	100h
start:		jmp	begin
tsm_not_found	db	BEL,'Run TSM before set cursor color.',CR,LF,'$'
invalid_version	db	BEL,'Use TSM version 1.10 or 1.20 only.',CR,LF,'$'
invalid_command	db	BEL,'Useage: ccolor <color value>',CR,LF
		db	    '        <color value> = 1 to 7',CR,LF,'$'

invalid_address	db	BEL,'Internal address error',CR,LF,'$'

;==============================================================================
;
;	Check TSM install :- Check TSM has been installed or not
;	Output : Carry Flag set if TSM has installed
;
;==============================================================================
check_TSM_install	proc	near
		push	ax
		mov	ah,_TSM_MUX_NUM			;Call get install 
		mov	al,_S_GET_INSTALLED_STATE	;state of TSM.
		mov	bh,_SYS_CHANNEL_NUM
		int	MULTIPLEXER_INT

		;
		;	Return AL = Install state
		;	       BX = TSM VERSION #
		cmp	al, 0ffh			;set return flag.
		je	check_TSM_install_x
		clc
		pop	ax
		ret

check_TSM_install_x:	;TSM has been installed
		stc
		pop	ax
		ret
check_TSM_install	endp


begin:		;
		;	Main start here
		;
		mov	ax,cs
		mov	ds,ax
		assume	cs:code,ds:code

		call	check_TSM_install
		jc	begin_1		;tsm install
		mov	dx,offset tsm_not_found
		jmp	error_exit

begin_1:	;
		;	Allow only tsm 1.0 or tsm 1.2
		;
		cmp	bx,110h			;1.10 ?
		je	begin_2
		cmp	bx,120h			;1.20 ?
		je	begin_2
		mov	dx,offset invalid_version
		jmp	error_exit
		
begin_2:	;
		;	Get color
		;
		mov	si,CMD_PARM_LENGTH
		mov	cl,ds:[si]
		inc	si			;skip to data
		xor	ch,ch
		cmp	cx,0
		jne	begin_3

		mov	dx,offset invalid_command
		jmp	error_exit
		
begin_3:	;
		;	Scan color
		;
		mov	al,[si]
		inc	si
		cmp	al,' '			;space
		je	begin_next
		cmp	al,'1'
		jb	begin_next
		cmp	al,'7'
		ja	begin_next
		jmp	begin_4
begin_next:
		loop	begin_3
		mov	dx,offset invalid_command
		jmp	error_exit
		
begin_4:	;
		;	Set color
		;
		and	al,0fh
		shl	al,1
		shl	al,1
		shl	al,1
		shl	al,1
		mov	dl,al			;save

		;
		;	Get color address
		;
		xor	di,di			;clear address
		mov	es,di	
		mov	ah,0a1h			;get video gate	
		mov	al,2			;for video gete
		int	10h
		
		cmp	di,0
		je	begin_err
		mov	ax,es
		cmp	ax,0
		je	begin_err

		mov	es:[di+02dh],dl		;set refresh mode cursor color
		mov	es:[di+030h],dl		;set t25 dash cursor color
		mov	es:[di+031h],dl		;set t25 block cursor color

		mov	ax,4c00h
		int	21h
			
begin_err:	mov	dx,offset invalid_address
error_exit:	mov	ah,9
		int	21h
		mov	ax,4c00h
		int	21h
code		ends
		end	start











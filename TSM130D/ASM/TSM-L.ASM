page	60,132
Title	Thai System Manager (TSM)
;============================================================================
;
;	Program 	: TSM-L.ASM
;	Module		: Loader for printer driver
;
;	Written by	: Supoat Satirapiputkun
;	Start date	: Feb 11, 1988
;
;	System		: PC DOS 3.1,3.3
;	Tools		: MASM Version 4.0
;			: LINK Version 3.51
;			: EXE2BIN Version 3.1
;
;	Compile Method	: MASM TSM-L;
;
;
;============================================================================

page
subttl		Public And External Declarations
;============================================================================
;
;	Public And External Declarations
;
;============================================================================
public	break_state
public	psp_segment
public	env_segment
public	TSM_path_name_len
public	TSM_path_name
public	prt_file_name
public	terminate_resident

extrn	temp_stack			:WORD
extrn	system_scb			:BYTE

include tsm.inc
ifdef debug
include tsm-l.pub
endif

page
subttl		Code Section
;============================================================================
;
;	Code Section
;
;============================================================================
code		segment para	public	'code'
		assume	cs:code, ds:code

;;;code_head	db	'TSM : Thai System Manager V1.30',CR,LF
;;;		db	'Copyright (c) 1988-1991 '
;;;		db	'by ThaiSoft Co.,Ltd.',CR,LF,0
;;;
;;;		db	'Chuchart Chaiboonruang,'
;;;		db	'Supoat Satirapiputkun,'
;;;		db	'Vipas VI',CR,LF

subttl		Terminate_resident
;==============================================================================
;
;	This procedure will load Thai printer driver when TSM is first loaded
;
;==============================================================================

break_state		db	?
psp_segment		dw	0
env_segment		dw	0
resident_size		dw	0		;Size in paragraph
save_sp			dw	?
save_ss			dw	?

prt_fcb			db	0
			db	11 dup(BLANK)
			db	4  dup(0)

prt_cmd_line		db	0

parameter_block label	word			;use for load + execute function
child_env_seg		dw	0000h		;Enviroment Segment

cmd_line_ptr		dw	prt_cmd_line	;Command line pointer
			dw	0000h

defa_fcb1_ptr		dw	prt_fcb		;Default FCB 1 pointer
			dw	0000h

defa_fcb2_ptr		dw	prt_fcb		;Default FCB 1 pointer
			dw	0000h

TSM_path_name_len	dw	0
TSM_path_name		db	64 dup(0)
prt_file_name		db	13 dup (0)

mem_err_1	label	byte
	db	BEL,'Invalid function.',CR,LF,'$'

mem_err_2	label	byte
	db	BEL,'Printer Driver file not found.',CR,LF,'$'

mem_err_7	label	byte
	db	BEL,'Memory control blocks damaged.',CR,LF,'$'

mem_err_8	label	byte
	db	BEL,'Insufficient memory to load printer driver.',CR,LF,'$'

mem_err_9	label	byte
	db	BEL,'Incorrect segment.',CR,LF,'$'

mem_err_10	label	byte
	db	BEL,'Bad environment.',CR,LF,'$'


terminate_resident	proc	near

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		;
		;	Be careful. after this point you have no stack
		;
		cli
		lea	sp,[temp_stack-2]	;use this area as stack
		mov	bx,cs
		mov	ss,bx
		sti

		;
		;	Reduce size of TSM
		; 
		mov	ax,psp_segment
		mov	es,ax			;start resident segment

		mov	dx,cs			;segment between psp & cs
		sub	dx,ax

		lea	bx,[temp_stack]		;last resident addr
		mov	cl,4			;make paragraph
		shr	bx,cl
		add	bx,1h			;+ last paragraph license
		add	bx,dx			;+ psp seg bias
		mov	resident_size,bx	;save

		mov	ah,SET_MEMBLOCK		;es = seg
		int	DOS			;bx = size

		;
		;	Be careful. after this point you have no stack
		;
		cli
		lea	sp,[temp_stack-2]	;use this area as stack
		mov	bx,cs
		mov	ss,bx
		sti				
		mov	ds,bx
		jnc	terminate_resident_1
		jmp	terminate_resident_2   	;Exit with error code

terminate_resident_1:
		;
		;	Check auto load prt
		;
		cmp	system_scb.s_auto_load_prt,ON
		je	terminate_resident_2
		jmp	terminate_resident_x

terminate_resident_2:
		;
		;	Load printer driver at current directory
		;
		mov	ax,env_segment
		mov	child_env_seg,ax

		mov	ax,cs			
		mov	[cmd_line_ptr]+2,ax
		mov	[defa_fcb1_ptr]+2,ax
		mov	[defa_fcb2_ptr]+2,ax

		mov	es,ax			;es:bx = parameter block
		lea	bx,[parameter_block]
		lea	dx,[prt_file_name]	;ds:dx = asciiz

		mov	si,dx
		mov	al,[si]
		cmp	al,0			;has printer name ?
		jnz	terminate_resident_3
		jmp	terminate_resident_x
		
terminate_resident_3:
		mov	ah,LOAD_EXEC
		mov	al,0			;load + exec
		int	DOS

		cli
		lea	sp,[temp_stack-2] 	;use this area as stack
		mov	bx,cs
		mov	ss,bx
		sti				
		mov	ds,bx
		jc	terminate_resident_3a	;retry with tsm path
		mov	ax,0			;No error
		jmp	terminate_resident_4

terminate_resident_3a:
		;
		;	Load printer driver at TSM directory
		;
		mov	ax,cs
		mov	es,ax
		lea	di,[TSM_path_name]
		add	di,[TSM_path_name_len]
		mov	cx,13
		lea	si,[prt_file_name]
		rep	movsb
		
		mov	ax,env_segment
		mov	child_env_seg,ax

		mov	ax,cs			
		mov	[cmd_line_ptr]+2,ax
		mov	[defa_fcb1_ptr]+2,ax
		mov	[defa_fcb2_ptr]+2,ax

		mov	es,ax			;es:bx = parameter block
		lea	bx,[parameter_block]
		lea	dx,[TSM_path_name]	;ds:dx = asciiz

		mov	ah,LOAD_EXEC
		mov	al,0			;load + exec
		int	DOS

		cli
		lea	sp,[temp_stack-2] 	;use this area as stack
		mov	bx,cs
		mov	ss,bx
		sti				
		mov	ds,bx
		jc	terminate_resident_4
		mov	ax,0			;No error

terminate_resident_4:
		;
		;	Display Error code
		;
		mov	bx,cs
		mov	ds,bx
		assume	ds:code
		cmp	ax,0
		je	terminate_resident_x		
		
		lea	dx,mem_err_10
		cmp	ax,10
		je	terminate_resident_5

		lea	dx,mem_err_9
		cmp	ax,9
		je	terminate_resident_5

		lea	dx,mem_err_8
		cmp	ax,8
		je	terminate_resident_5

		lea	dx,mem_err_7
		cmp	ax,7
		je	terminate_resident_5

		lea	dx,mem_err_2
		cmp	ax,2
		je	terminate_resident_5

		lea	dx,mem_err_1

terminate_resident_5:
		;
		;	Display error message
		;
		push	ax		;Save error code
		mov	ah,PRINT_STRING
		int	DOS
		pop	ax

terminate_resident_x:
		;
		;	Exit
		;
		mov	bx,cs
		mov	ds,bx
		assume	ds:code

		;
		;	Free Environment Block
		;
		mov	es, env_segment
		mov	ah, MEM_DEALLOC
		int	DOS			;Ignore error code

		;
		;	Recall  break state
		;
		mov	ah,SET_BREAK_KEY
		mov	al,1			;set current state
		mov	dl,break_state		;set current state 
		int	DOS

		mov	bx,cs
		mov	ds,bx
		assume	ds:code
		mov	dx,resident_size

		mov	ah, KEEP_PROCESS
		int	DOS

terminate_resident	endp

code	ends
	end



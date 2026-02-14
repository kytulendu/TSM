page	60,132
Title	Thai System Manager (TSM)
;============================================================================
;
;	Program 	: TSM-E2.ASM
;	Module		: Entry point of Thai System Manager 2
;	Purpose 	: Provide entry point to TSM manager 2
;
;	Written by	: Supoat Satirapiputkun
;	Start date	: July 5,1989
;
;============================================================================

page
subttl		Public And External Declarations
;============================================================================
;
;	Public And External Declarations
;
;============================================================================
public	tsm2_entry
public	tsm2_mux_int_vector

public	check_ret_BX
public	check_ret_CX
public	check_ret_DX

extrn	old_mux_int_vector		:WORD
extrn	TOS_entry			:FAR
extrn	TOS123_entry			:FAR

include tsm.inc
ifdef debug
include tsm-e2.pub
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

subttl		Get_TSM2_protection_number
;============================================================================
;
;	Get_TSM2_protection_number
;
;	Purpose: TSM2 proctection number used for check wheather TSM has
;		 installed in memory. After a application got this number,
;		 it must decript this number and call back to TSM function
;		 Check_TSM2_proction_number. these two functions are undocumented
;		 in TSM functions call reference.
;
;	Input  : AH = _TSM_MUX_NUM2 (0E8h)	
;	 	 AL = TSM2 function number (01h)
;
;	Return : AH = ERR_NONE
;		 BX,CX,DX see below
;
;============================================================================
check_ret_BX	dw	0	;this 3 vaule is init in tsm-i.asm
check_ret_CX	dw	0	;make_protection_number
check_ret_DX	dw	0

Get_TSM2_protection_number	proc	near
		assume	ds:code
		;
		;	Make protection number	
		;
		mov	ax,check_ret_BX
		mov	[bp].p_bx,ax
		mov	ax,check_ret_CX
		mov	[bp].p_cx,ax
		mov	ax,check_ret_DX
		mov	[bp].p_dx,ax
		mov	ah,ERR_NONE
		ret
Get_TSM2_protection_number	endp

subttl		TOS Control Manager
;============================================================================
;
;	TOS Control Manager
;
;	Purpose: TOS Control Manager handle allocate and free resources for
;		 applications. Typical resource are :-
;			- Thai library interface
;			- Printer driver
;			- Font
;
;	Input  : AL = TSM2 function number (01h)
;		 BH = TOS ID number = 5
;		 BL = sub function
;			00h = exit TOS
;			01h = init TOS
;		 DH = application main code number
;		 DL = application sub  code number
;			DX = 0100h for dBASE III PLUS
;			DX = 0200h for Lotus 1-2-3 Release 2.2
;
;	Return : AH = Error code
;			00h = TOS is not available
;			FFh = TOS available
;		 ES:BX = segment:offset to TOS entry
;
;============================================================================
TOS_control_manager	proc	near
		assume	ds:code
		cmp	dx,0100h	;check dBASE III PLUS TOS number
		jne	toscm_1

		cmp	bl,00h		;exit tos ?
		je 	toscm_ok

		cmp	bl,01h		;init tos ?
		jne 	toscm_e

		;
		;	Return dBASE III PLUS TOS address
		;
		mov	ax,offset TOS_entry
		mov	[bp].p_bx,ax
		mov	ax,SEG TOS_entry
		mov	[bp].p_es,ax
		jmp	toscm_ok

toscm_1:	;
		;	Check Lotus 1-2-3 ID
		;
		cmp	dx,0200h	;check Lotus 1-2-3 2.2 ID
		jne	toscm_e

		cmp	bl,00h		;exit tos ?
		je 	toscm_ok

		cmp	bl,01h		;init tos ?
		jne 	toscm_e

		;
		;	Return Lotus 1-2-3 TOS address
		;
		mov	ax,offset TOS123_entry
		mov	[bp].p_bx,ax
		mov	ax,SEG TOS123_entry
		mov	[bp].p_es,ax

toscm_ok:
		mov	ah,0FFh
		ret
toscm_e:
		mov	ah,0		;error code 0
		ret
TOS_control_manager	endp

subttl		tsm2_entry
page
;==============================================================================
;
;	This procedure is the interrupt entry point for calls to TSM 2.
;
;	All calls have the following format:
;
;		AH = TSM2 mux. number
;		BH = TSM channel number: 0 - System function channel
;
;		AL = Main function of channel
;		BL = Subfunction of channel
;
;		Other registers are call dependent
;
;
;==============================================================================
tsm2_mux_int_vector	dd	?	;Store TSM2 MUX int. vector here.

;
tsm2_entry	proc	far
		;
		;	Examine multiplexer number of int 2fh. if it is
		;	equal to TSM mux.number then chain to old multi-
		;	plexer interrupt.
		;
		assume	cs:code
		cmp	ah,_TSM_MUX_NUM2 	;AH keep mux. number
		je	tsm2_entry_1		;jump if mux. ok

tsm2_entry_0x:	;
		;	else chain to another.
		;
		jmp	dword ptr cs:[old_mux_int_vector]


tsm2_entry_1:	;
		;	Now lets save the working registers on the user's
		;	stack for the moment until we can switch to the
		;	internal stack
		;
		sti
		push	es
		push	di
		push	si
		push	ds
		push	ax
		push	bx
		push	cx
		push	dx
		push	bp
		mov	bp,sp

		push	cs			;point ds
		pop	ds			;  to code segment
		assume	ds:code

		;
		;	Decode the function call and dispatch it.
		;
		cmp	bh,_SYS_CHANNEL_NUM
		jne	tsm2_tos_1

		;
		;	Call the appropriate procedure
		;
		cmp	al,01h			;AL = subfunction
		jne	tsm2_entry_e		;bad channel
		call	Get_TSM2_protection_number	
		jmp	tsm2_entry_w

tsm2_tos_1:	;
		cmp	bh,_TOS_CHANNEL_NUM
		jne	tsm2_entry_e		;bad channel
		cmp	al,01h			;AL = subfunction
		jne	tsm2_entry_e		;bad channel
		call	TOS_control_manager
		jmp	tsm2_entry_w

tsm2_entry_w:	;
		;	Return error code in ah
		;
		mov	[bp].p_ah,ah

tsm2_entry_x:	;
		;
		;	exit to caller
		;
		mov	sp,bp
		pop	bp
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		pop	ds
		pop	si
		pop	di
		pop	es
		iret

tsm2_entry_e:	;
		;	invalid function code
		;
		mov	ah,ERR_BAD_FUNC
		jmp	tsm2_entry_w

tsm2_entry	endp

code	ends
	end



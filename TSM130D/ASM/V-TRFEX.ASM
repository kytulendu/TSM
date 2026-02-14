page	60,132
Title	V-TRFEX.ASM --- Video Thai Refresh Mode extended function
;============================================================================
;
;
;	Program : V-TRFEX.ASM
;	Purpose : This module support Thai Refresh mode extened function
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: Nov 21, 1988
;	Last update	: Feb 27, 1989
;
;				
;	Tools		: MASM Version 5.1
;			: LINK Version 3.65
;
;
;	Compile Method	: MASM V-TRFEX;
;
;============================================================================

include	tsm.inc			;common equates include file.
ifdef debug
include v-trfex.pub
endif

public	move_screen_rf
public	set_busy_status
public	get_busy_flag_addr
public	select_update_mode
public	program_busy

extrn	check_window		:NEAR
extrn	get_vc_offset		:NEAR
extrn	request_update_screen	:NEAR
extrn	vc3_seg			:WORD
extrn	delay_update_count	:BYTE
extrn	refresh_flag		:BYTE
extrn	refresh_flag2		:BYTE
extrn	select_row_update_table	:BYTE
extrn	int9_busy		:BYTE
extrn	video_gate		:BYTE


code		segment	para public 'code'
		assume	cs:code,ds:code

subttl		move_screen_rf
page
;==============================================================================
;
;	MOVE SCREEN - function 81h
;
;	This procedure read or write data to screen by buffer allow quick
;	access to screen and support window handle
;
;	input	: (CX) = Upper left
;		: (DX) = Lower right
;		: (AL) = 0 Move Screen to Buffer (Read)
;		       = 1 Move Buffer to Screen (Write)
;		: (ES:DI) = Pointer to Buffer
;		  Length of Buffer = 2*(DH-CH+1)*(DL-CL+1)
;
;	output	: (ES:DI) = Screen data (Read Mode)
;
;==============================================================================

		;===============================
		;	 - SUBROUTINE -
		;      MOVE VIDEO RAM TO BUFFER
		;
		;===============================

vram_to_buff	proc	near

		push	si			;SAVE SI
		push	dx			;SAVE DX
		push	cx			;SAVE CX

		xor	cx,cx			;CLEAR CX

vram_to_buff_1:	;
		;	READ ROWS FROM VIDEO RAM
		;
		push	si			;POINT TO VIDEO RAM
		mov	cl,dl			;WORD MOVE
		rep	movsw
		pop	si			;RECALL POINTER
		add	si,bx			;NEXT ROW OFF SCREEN
		dec	dh			;COUNT OF ROW
		jnz	vram_to_buff_1		;ROW LOOP

		pop	cx
		pop	dx
		pop	si			;RECALL SOURCE ADDRESS
		ret

vram_to_buff	endp

page
		;===============================
		;	 - SUBROUTINE -
		;      MOVE BUFFER TO VIDEO RAM
		;
		;===============================

buff_to_vram	proc	near

		push	di			;SAVE DI
		push	dx			;SAVE DX
		push	cx			;SAVE CX

		xor	cx,cx			;CLEAR CX

buff_to_vram_1:	;
		;	WRITE ROWS TO VIDEO RAM
		;
		push	di			;POINT TO VIDEO RAM
		mov	cl,dl			;WORD MOVE
		rep	movsw
		pop	di			;RECALL POINTER
		add	di,bx			;NEXT ROW OFF SCREEN
		dec	dh			;COUNT OF ROW
		jnz	buff_to_vram_1		;ROW LOOP

		pop	cx
		pop	dx
		pop	di			;RECALL SOURCE ADDRESS
		ret

buff_to_vram	endp

page
move_screen_rf	proc	near

		assume	ds:bios_data
		;
		;	SET DIRECTION FOR MOVE OPERATION
		;
		cld
		call	check_window		;CORRECT INPUT PARAMETER

		;
		;	FIND START OFFSET OF VC
		;
		xchg	dx,cx			;FIND START OFFSET TO MOVE
		xchg	di,si
		call	get_vc_offset		;CONVERT CURSOR POSITION IN DX
		xchg	dx,cx			;TO OFFSET VALUE IN DI
		xchg	di,si

		sub	dx,cx			;destination - source
		inc	dh			;= # ROW
		inc	dl			;= # COLUMN

		mov	bx,MAX_COL*2		;GET # OF COLUMN IN DISPLAY

page
		;
		;	SUMMERY OF CURRENT STATUS
		;
		;   DS:SI = POINTER TO VIDEO RAM
		;   ES:DI = POINTER TO BUFFER READ OR WRITE
		;      DH = # ROW
		;      DL = # COLUMN
		;      BX = # COLUMN ON SCREEN * 2
		;

		;
		;	DO SUB FUNCTION
		;
		mov	al,[bp].p_al		;RECALL AL VALUE
		cmp	al,0			;READ FUNCTION
		jz	move_screen_rf_1	;GOTO READ
		cmp	al,1			;WRITE FUNCTION
		jz	move_screen_rf_2	;GOTO WRITE
		jmp	move_screen_rf_x	;EXIT

move_screen_rf_1:
		;	READ SCREEN TO BUFFER
		;
		mov	ds,cs:vc3_seg		;USE VIDEO RAM
		call	vram_to_buff
		jmp	move_screen_rf_x	;EXIT

move_screen_rf_2:
		;	WRITE BUFFER TO SCREEN
		;
		push	es			;
		pop	ds
		xchg	si,di			;EXCHANGE OFFSET

		push	di			;SAVE START OFFSET
		mov	es,cs:vc3_seg		;USE VIDEO RAM
		call	buff_to_vram
		pop	di			;RECALL START OFFSET

move_screen_rf_x:
		;	EXIT FORM MOVE SCREEN
		;
		ret				;EXIT

move_screen_rf	endp


subttl		set_busy_status
page
;==============================================================================
;
;	Set busy status - function 0A0h
;
;	This procedure set program busy status to prevent timer interrupt
;
;	input	: AL = 0 not busy
;		:      1 busy
;
;==============================================================================
program_busy		db	0	;not busy
set_busy_status	proc	near
		assume	ds:bios_data
		and	al,1
		mov	cs:[program_busy],al
		cmp	al,0			;set not busy ?
		jne	set_busy_status_x	;yes 
		mov	cs:[delay_update_count],1	;else also delay update time
set_busy_status_x:
		ret
set_busy_status	endp

subttl		get_busy_flag_addr
page
;==============================================================================
;
;	Get Busy Flag Address  - function 0A1h
;
;	This procedure return busy flag byte address. The zero values of
;	these bytes indicate not-busy status.
;
;	input	: AL = 0 get interrupt 8   (timer) busy flag address
;		       1 get interrupt 9   (keyboard) busy flag address
;		       2 get interrupt 10h (video) busy flag address
;
;	Return	: ES:DI = pointer to busy flag address
;
;==============================================================================
get_busy_flag_addr	proc	near
		assume	ds:bios_data
		push	ds
		push	cs
		pop	ds
		assume	ds:code
		
		cmp	al,0		;get timer address ?
		jne	get_busy_flag_addr_1
		mov	di,offset refresh_flag
		jmp	get_busy_flag_addr_ok

get_busy_flag_addr_1:
		cmp	al,1		;get keyboard address ?
		jne	get_busy_flag_addr_2
		mov	di,offset int9_busy
		jmp	get_busy_flag_addr_ok

get_busy_flag_addr_2:
		cmp	al,2		;get video address ?
		jne	get_busy_flag_addr_x
		mov	di,offset video_gate

get_busy_flag_addr_ok:
		mov	[bp].p_di,di
		mov	[bp].p_es,cs

get_busy_flag_addr_x:
		pop	ds
		ret
get_busy_flag_addr	endp

subttl		select_update_mode
page
;==============================================================================
;
;	Select refresh update mode - function 0A2h
;
;	This procedure force timer interrupt to update on a specific row
;
;	input	: AL = 0 Update all rows
;		:    = 1 Update only row number in DH
;			 	DH = row numver (0-24)
;		     = 2 Update a request row at one time
;			 	DH = row numver (0-24)
;
;==============================================================================
select_update_mode	proc	near
		assume	ds:bios_data
		push	ds
		push	cs
		pop	ds
		assume	ds:code

		cmp	al,0			;Update all row ?
		jne	select_update_mode_1

		mov	[refresh_flag2],0	;clear all mode
		jmp	select_update_mode_x

select_update_mode_1:
		;
		;	Update only one row
		;
		cmp	al,1			;Update select row ?
		jne	select_update_mode_2

		cmp	dh,MAX_ROW
		jae	select_update_mode_x

		;
		;	Clear previous select row
		;
		mov	ax,cs
		mov	es,ax
		mov	di,offset select_row_update_table
		mov	al,0
		mov	cx,MAX_ROW
		cld
		rep	stosb

		xor	bh,bh
		mov	bl,dh
		or	select_row_update_table[bx],NEED_UPDATE
		and	[refresh_flag2],NOT UPDATE_REQUEST_ROW ;disable
		or	[refresh_flag2],UPDATE_SELECT_ROW
		jmp	select_update_mode_x

select_update_mode_2:
		;
		;	Update a request row
		;
		cmp	al,2			;Update a request row ?
		jne	select_update_mode_x

		cmp	dh,MAX_ROW
		jae	select_update_mode_x

		;
		;	Clear previous select row
		;
		xor	bh,bh
		mov	bl,dh
		or	select_row_update_table[bx],NEED_UPDATE
		and	[refresh_flag2],NOT UPDATE_SELECT_ROW	;disable
		or	[refresh_flag2],UPDATE_REQUEST_ROW
		jmp	select_update_mode_x

select_update_mode_x:
		pop	ds
		ret
select_update_mode	endp

code		ends
		end

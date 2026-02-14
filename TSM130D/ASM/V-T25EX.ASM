page	60,132
Title	V-T25EX.ASM --- Video Thai 25 line driver extended function
;============================================================================
;
;
;	Program : V-T25EX.ASM
;	Purpose : This module support Thai 25 lines mode extened function
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: Feb 2, 1988
;	Last update	: June 28, 1991 
;			   - Remove Lotus Set function to TOS
;				
;	Tools		: MASM Version 4.0
;			: LINK Version 3.51
;
;
;	Compile Method	: MASM V-THAI25;
;
;============================================================================

include	tsm.inc			;common equates include file.
ifdef debug
include v-t25ex.pub
endif

public	check_group
public	move_screen
public	read_sequence
public	check_group2
public	scroll_left_t25
public	scroll_right_t25
public	lotus_set

extrn	group_middle		:NEAR
extrn	write_thai		:NEAR
extrn	write_t25		:NEAR
extrn	get_vc_offset		:NEAR
extrn	check_window		:NEAR
extrn	read_cursor		:NEAR

extrn	request_update_cursor	:NEAR
extrn	mark_cursor_clear	:NEAR
extrn	hide_cursor_t25		:NEAR
extrn	show_cursor_t25		:NEAR
extrn	set_cursor_type_t25	:NEAR
extrn	set_cursor_posn_t25	:NEAR
extrn	prepare_scroll_t25	:NEAR
extrn	move_row		:NEAR
extrn	clear_row		:NEAR
extrn	move_col		:NEAR
extrn	update_attr		:NEAR
extrn	update_char		:NEAR

extrn	vc1_seg			:WORD
extrn	vc2_seg			:WORD
extrn	thai_disp_seq_table	:BYTE
extrn	video_disp_table	:BYTE

code		segment	para public 'code'
		assume	cs:code,ds:code

subttl		check_group
page
;==============================================================================
;
;	CHECK GROUP MIDDLE OF ASCII CHARACTER - function 80h
;
;	This procedure find group middle line of ASCII character classed by SMO
;
;	input	: (AL) =  ASCII Character
;
;	output	: CF   =  0  mean (AL) = Group Middle
;
;==============================================================================
check_group	proc	near

		call	group_middle		;CHECK GROUP

		;
		;	NOW OUTPUT IS IN CARRY FLAG
		;
		jc	check_group_1

		;
		;	MIDDLE GROUP
		;
		mov	ax,0			;CLEAR CALLER FLAG VALUE
		jmp	check_group_x		;EXIT

check_group_1:	;
		;	NOT MIDDLE GROUP
		;
		mov	ax,1			;SET CALLER FLAG VALUE

check_group_x:	;
		;	RETURN FLAG TO CALLER
		;
		and	[bp].p_flags,0fffeh	;MARK CARRY FLAG
		or	[bp].p_flags,ax		;SET CARRY FLAG
		ret

check_group	endp


subttl		move_screen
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
;			    +----------------+
;			    | VC 1ST BUFFER  |
;			    +----------------+
;			    | VC 2ND BUFFER  |
;			    +----------------+
;		  Length of Buffer = 4*(DH-CH+1)*(DL-CL+1)
;
;	output	: (ES:DI) = Screen data (Read Mode)
;
;==============================================================================

		;===============================
		;	 - SUBROUTINE -
		;      MOVE VC TO BUFFER
		;
		;===============================

vc_to_buff	proc	near

		push	si			;SAVE SI
		push	dx			;SAVE DX
		push	cx			;SAVE CX

		xor	cx,cx			;CLEAR CX

vc_to_buff_1:	;
		;	READ ROWS FROM VC
		;
		push	si			;POINT TO VC
		mov	cl,dl			;WORD MOVE
		rep	movsw
		pop	si			;RECALL VC
		add	si,bx			;NEXT ROW OFF SCREEN
		dec	dh			;COUNT OF ROW
		jnz	vc_to_buff_1		;ROW LOOP

		pop	cx
		pop	dx
		pop	si			;RECALL SOURCE ADDRESS
		ret

vc_to_buff	endp

page
		;===============================
		;	 - SUBROUTINE -
		;      MOVE BUFFER TO VC
		;
		;===============================

buff_to_vc	proc	near

		push	di			;SAVE DI
		push	dx			;SAVE DX
		push	cx			;SAVE CX

		xor	cx,cx			;CLEAR CX

buff_to_vc_1:	;
		;	WRITE ROWS TO VC
		;
		push	di			;POINT TO VC
		mov	cl,dl			;WORD MOVE
		rep	movsw
		pop	di			;RECALL VC
		add	di,bx			;NEXT ROW OFF SCREEN
		dec	dh			;COUNT OF ROW
		jnz	buff_to_vc_1		;ROW LOOP

		pop	cx
		pop	dx
		pop	di			;RECALL SOURCE ADDRESS
		ret

buff_to_vc	endp

page
		;===============================
		;	 - SUBROUTINE -
		;      UPDATE VC SCREEN
		;
		;===============================

update_vc	proc	near

		push	di			;SAVE DI
		push	dx			;SAVE DX
		push	cx			;SAVE CX

		xor	cx,cx			;CLEAR CX

update_vc_1:	;
		;	UPDATE ONE ROW OF CHAR LOOP
		;
		push	di			;SAVE POINT TO VC ROW
		push	dx			;SAVE COUNTER OF THIS LOOP
		push	bx			;SAVE NEXT ROW BIAS OFFSET
		mov	cl,dl			;NO. OF CHAR TO UPDATE

update_vc_2:	;
		;	UPDATE ONE CHAR LOOP
		;
		push	di			;SAVE CURRENT POSITION
		push	cx			;SAVE COUNTER OF THIS LOOP
		call	write_thai		;REDRAW CHAR
		pop	cx
		pop	di
		add	di,2			;SKIP TO NEXT CHAR
		loop	update_vc_2		;UNTIL END ROW

		pop	bx			;RECALL BIAS OFFSET
		pop	dx			;RECALL COUNTER
		pop	di			;RECALL VC OFFSET
		add	di,bx			;NEXT ROW OFF SCREEN
		dec	dh			;COUNT OF ROW
		jnz	update_vc_1		;ROW LOOP

		pop	cx
		pop	dx
		pop	di			;RECALL SOURCE ADDRESS
		ret

update_vc	endp

page
move_screen	proc	near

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
		;   DS:SI = POINTER TO VC BUFFER
		;   ES:DI = POINTER TO BUFFER READ OR WRITE
		;      DH = # ROW OF VC
		;      DL = # COLUMN OF VC
		;      BX = # COLUMN ON SCREEN * 2
		;

		;
		;	DO SUB FUNCTION
		;
		mov	al,[bp].p_al		;RECALL AL VALUE
		cmp	al,0			;READ FUNCTION
		jz	move_screen_1		;GOTO READ
		cmp	al,1			;WRITE FUNCTION
		jz	move_screen_2		;GOTO WRITE
		jmp	move_screen_x		;EXIT

move_screen_1:	;
		;	READ SCREEN TO BUFFER
		;
		mov	ds,cs:vc1_seg		;USE VC_1ST
		call	vc_to_buff		;MOVE VC_1ST TO BUFFER
		mov	ds,cs:vc2_seg		;USE VC_2ND
		call	vc_to_buff		;MOVE VC_2ND TO BUFFER

		jmp	move_screen_x		;EXIT

move_screen_2:	;
		;	WRITE BUFFER TO SCREEN
		;
		push	es			;
		pop	ds
		xchg	si,di			;EXCHANGE OFFSET
		push	di			;SAVE VC START OFFSET

		mov	es,cs:vc1_seg		;USE VC_1ST
		call	buff_to_vc		;MOVE BUFFER TO VC_1ST
		mov	es,cs:vc2_seg		;USE VC_2ND
		call	buff_to_vc		;MOVE BUFFER TO VC_2ND

page
		;
		;	UPDATE SCREEN
		;
		pop	di			;RECALL VC START OFFSET
		call	hide_cursor_t25		;Turn off cursor
		call	update_vc		;UPDATE SCREEN
		call	show_cursor_t25		;Recall cursor

move_screen_x:	;
		;	EXIT FORM MOVE SCREEN
		;
		ret				;EXIT

move_screen	endp

subttl		read_sequence
page
;==============================================================================
;
;	READ AC SEQUENCE - function 82h
;
;	This procedure read Character and its Attribute at current cursor
;	position -1
;
;	input	: None
;
;	output	: (AL) = Character  at VC_1ST
;		: (AH) = Attribute  at VC_1ST
;		: (BL) = Character  at VC_2ND
;		: (BH) = Character  at VC_2ND+1
;
;==============================================================================
read_sequence	proc	near

		assume	ds:bios_data
		;
		;	FIND CURSOR POSITION OFFSET
		;
		call	read_cursor		;READ CURSOR TO DX
		cmp	dl,0			;IS COLUMN 0?
		je	read_sequence_1

		;
		;	READ AC
		;
		dec	dl			;READ BACK 1 COLUMN
		call	get_vc_offset		;CONVERT TO OFFSET IN DX
		mov	ds,cs:vc1_seg		;LOAD VIRTUAL SCREEN RAM
		mov	ax,word ptr [di]	;GET CHAR + ATTRIBUTE AT VC_1ST
		mov	ds,cs:vc2_seg		;LOAD VIRTUAL SCREEN RAM
		mov	bx,word ptr [di]	;GET CHAR + CHAR AT VC_2ND
		jmp	read_sequence_2

read_sequence_1:
		mov	ax,0			;Return nul
		mov	bx,0

read_sequence_2:
		mov	[bp].p_ax,ax		;RETURN TO CALLER
		mov	[bp].p_bx,bx		;RETURN TO CALLER
		;
		;	EXIT FROM READ AC CURRENT
		;
		ret

read_sequence	endp

subttl		check_group2
page
;==============================================================================
;
;	CHECK GROUP MIDDLE OF ASCII CHARACTER 2	- function 83h
;
;	This procedure perform like check_group function but return output
;	in AH
;
;	input	: (AL) =  ASCII Character
;
;	output	: (AH) = 0 if character in AL is not in middle group
;
;==============================================================================
check_group2	proc	near

		call	group_middle		;CHECK GROUP

		;
		;	NOW OUTPUT IS IN CARRY FLAG
		;
		jc	check_group2_1

		;
		;	MIDDLE GROUP
		;
		mov	al,0ffh			;Return non-zero value
		jmp	check_group2_x		;EXIT

check_group2_1:	;
		;	NOT MIDDLE GROUP
		;
		mov	al,0			;Return zero

check_group2_x:	;
		;	RETURN VALUETO CALLER
		;
		mov	[bp].p_ah,al
		ret

check_group2	endp


subttl		move_col_t25
page
;==============================================================================
;
;	MOVE COL
;
;	This procedure called by scroll routine in order to move both
;	virtual screen and physical screen
;
;	input	: (SI) = Offset of source
;		: (DI) = Offset of destination
;		: (BX) = Length of filled bytes	(word counter)
;		: (CX) = Length of moved bytes	(word counter)
;		: (AX) = Filled value
;		:  DF  = Direction
;
;	output	: none
;
;==============================================================================
move_col_t25	proc	near
		;
		;	SAVE REGISTER
		;
		push	es
		push	ds

		;
		;	CHECK VALID OFFSET AND CORRECT IT IF NECESSARY
		;
		cmp	di,CRT_BUF_SIZE		;END OF VC RAM
		jbe	move_col_t25_1		;JUMP IF OK
		mov	di,CRT_BUF_SIZE		;ASSIGN MAX VALUE
move_col_t25_1:	cmp	si,CRT_BUF_SIZE		;END OF VC RAM
		jbe	move_col_t25_2		;JUMP IF OK
		mov	si,CRT_BUF_SIZE		;ASSIGN MAX VALUE

move_col_t25_2:	;
		;	MOVE COLUMN IN VC 1 ST
		;
		mov	ds,cs:vc1_seg
		mov	es,cs:vc1_seg

		push	di			;SAVE DESTINATION ADDRESS
		push	si			;SAVE SOURCE ADDRESS
		push	cx

		rep	movsw
		mov	cx,bx
		rep	stosw
		
		pop	cx
		pop	si
		pop	di

		;
		;	MOVE COLUMN IN VC 2 ST
		;
		mov	ds,cs:vc2_seg
		mov	es,cs:vc2_seg

		push	di			;SAVE DESTINATION ADDRESS
		push	si			;SAVE SOURCE ADDRESS
		push	cx

		rep	movsw
		mov	cx,bx
		rep	stosw
		
		pop	cx
		pop	si
		pop	di

		;
		;	MOVE COLUMN IN VIDEO SCREEN
		;
		call	move_col

		;
		;	RESTORE REGISTER BEFORE EXIT
		;
		pop	ds
		pop	es
		ret

move_col_t25	endp


subttl		setup_scroll_lf_t25
page
;==============================================================================
;
;	SET UP SCROLL LEFT-RIGHT 
;
;	This procedure is common routine for scroll left and scroll right
;	it will prepare new parameter from given parameter
;
;	input	: (CX) = Upper left
;		: (DX) = Lower right
;		: (AL) = # of column to scroll (al = 0 means blank window)
;
;	output	: (SI) = Left offset in row
;      		: (DI) = Right offset in row
;		: (BX) = Length of filled bytes
;		: (CX) = Length of moved bytes
;		: (DH) = # of Row in window
;
;==============================================================================
setup_scroll_lt_t25	proc	near

		assume	ds:bios_data
		;
		;	FIND OFFSET TO START
		;
		mov	bx,dx			;Save DX
		mov	dx,cx			;FIND START OFFSET TO MOVE
		call	get_vc_offset		;CONVERT CURSOR POSITION IN DX
		mov	si,di			;SET SOURCE ADDRESS

		mov	dx,bx			;Recall DX
		mov	dh,ch			;Use the same row
		call	get_vc_offset		;CONVERT CURSOR POSITION IN DX

		;
		;	FIND COUNTER
		;
		mov	dx,bx			;Recall DX
		sub	dh,ch			;destination - source
		inc	dh			;= # ROW

		;
		;	FIND OFFSET BETWEEN SOURCE & DESTINATION
		;
		xor	ah,ah
		shl	ax,1			;*2
		mov	bx,ax

		;
		;	FIND LENGTH OF ONE ROW
		;
		mov	cx,di
		sub	cx,si
		add	cx,2			;adjust count
		sub	cx,ax
		ret

setup_scroll_lt_t25	endp


subttl		scroll_left_t25
page
;==============================================================================
;
;	SCROLL SCREEN LEFT - function 86h
;
;	This procedure scroll column of screen left by specific row ,column
;	and fill blank line with given attribute
;
;	input	: (CX) = Upper left
;		: (DX) = Lower right
;		: (BH) = Fill value for blank line
;		: (AL) = # of column to scroll (al = 0 means blank window)
;
;	output	: none
;
;==============================================================================
scroll_left_t25	proc	near

		assume	ds:bios_data
		or	al,al
		jz	scroll_left_t25_x

		call	prepare_scroll_t25

		;
		;	SET DIRECTION FOR SCROLL LEFT
		;
		cld
		call	check_window		;CORRECT INPUT PARAMETER
		mov	al,[bp].p_al		;GET ACTUAL VALUE OF COLUMN

		;
		;	COMPUTE PARAMETER FOR SCROLL
		;
		call	setup_scroll_lt_t25	

		;
		;	DO SCROLL LEFT
		;
		mov	di,si
		add	si,bx			;FROM OFFSET
		mov	al,SPACE		;CLEAR WITH BLANK
		mov	ah,[bp].p_bh		;LOAD CLEAR ATTRIBUTE

		shr	bx,1			;Use word counter
		shr	cx,1

scroll_left_t25_1:
		;	COLUMN MOVE LEFT LOOP
		;
		call	move_col_t25		;MOVE ONE ROW LEFT
		add	si,ROW_SIZE		;NEXT ROW
		add	di,ROW_SIZE		;POINT TO NEXT LINE IN BOX
		dec	dh			;COUNT OF LINE TO MOVE
		jnz	scroll_left_t25_1	;ROW LOOP

		;
		;	EXIT FROM SCROLL LEFT
		;
		call	show_cursor_t25
scroll_left_t25_x:
		ret

scroll_left_t25	endp


subttl		scroll_right_t25
page
;==============================================================================
;
;	SCROLL SCREEN RIGHT - function 87h
;
;	This procedure scroll column of screen right by specific row ,column
;	and fill blank line with given attribute
;
;	input	: (CX) = Upper right
;		: (DX) = Lower right
;		: (BH) = Fill value for blank line
;		: (AL) = # of column to scroll (al = 0 means blank window)
;
;	output	: none
;
;==============================================================================
scroll_right_t25	proc	near

		assume	ds:bios_data
		or	al,al
		jz	scroll_right_t25_x

		call	prepare_scroll_t25

		;
		;	SET DIRECTION FOR SCROLL RIGHT
		;
		std
		call	check_window		;CORRECT INPUT PARAMETER
		mov	al,[bp].p_al		;GET ACTUAL VALUE OF COLUMN

		;
		;	COMPUTE PARAMETER FOR SCROLL
		;
		call	setup_scroll_lt_t25	

		;
		;	DO SCROLL RIGHT
		;
		mov	si,di
		sub	si,bx			;FROM OFFSET
		mov	al,SPACE		;CLEAR WITH BLANK
		mov	ah,[bp].p_bh		;LOAD CLEAR ATTRIBUTE

		shr	bx,1			;Use word counter
		shr	cx,1


scroll_right_t25_1:
		;	COLUMN MOVE RIGHT LOOP
		;
		call	move_col_t25		;MOVE ONE ROW RIGHT
		add	si,ROW_SIZE		;NEXT ROW
		add	di,ROW_SIZE		;POINT TO NEXT LINE IN BOX
		dec	dh			;COUNT OF LINE TO MOVE
		jnz	scroll_right_t25_1	;ROW LOOP

		;
		;	EXIT FROM SCROLL LEFT
		;
		call	show_cursor_t25
scroll_right_t25_x:
		ret

scroll_right_t25	endp


subttl		lotus_set
page
;==============================================================================
;
;	Lotus video function set - function 89h
;	no longer support after TSM 1.30
;
;==============================================================================
unsupport_msg	db	'Thai system does not support this application.',0dh,0ah
		db	'Please reboot to exit the program.'
UNSUPPORT_SIZE	=	$ - offset unsupport_msg
lotus_set	proc	near

		assume	ds:bios_data
		push	bp
		mov	ax,cs
		mov	es,ax
		mov	bp, offset unsupport_msg
		mov	cx, UNSUPPORT_SIZE
		mov	dx,0			;top screen
		mov	bh,0			;page 0
		mov	bl,07			;normal attribute
		mov	al,1			;move cursor
		mov	ah,13h			;write string
		int	10h
		pop	bp

		mov	ax,0			;wait for notisfy
		int	16h			;get key

		ret
lotus_set	endp


comment	*
==============
============== No loanger support this function after TSM 1.30
==============
subttl		lotus_set
page
;==============================================================================
;
;	Lotus video function set - function 89h
;
;==============================================================================
lotus_set	proc	near

		assume	ds:bios_data
		;
		;	CHECK FOR VALID PARAMETER
		;
		cmp	di,CRT_BUF_SIZE
		ja	lotus_set_x
		
		cmp	bl,0
		je	lotus_set_0		;Write function 0
		jcxz	lotus_set_x

		cmp	bl,1
		je	lotus_set_1		;Write function 1
		cmp	bl,2 		
		je	lotus_set_2		;Write function 2
		cmp	bl,3 		
		je	lotus_set_3		;Write function 3
		cmp	bl,4
		je	lotus_set_4		;Write function 4
		cmp	bl,5
		je	lotus_set_5		;Write function 5
		cmp	bl,6 		
		je	lotus_set_6		;Write function 6
		cmp	bl,7 		
		je	lotus_set_7		;Write function 7
		cmp	bl,8 		
		je	lotus_set_8		;Read  function 8
		cmp	bl,9 		
		je	lotus_set_9		;Write function 9
		ret

lotus_set_0: ;
		jmp	write_func_0
lotus_set_1: ;
		jmp	write_func_1
lotus_set_2: ;
		jmp	write_func_2
lotus_set_3: ;
		jmp	write_func_3
lotus_set_4: ;
		jmp	write_func_4
lotus_set_5: ;
		jmp	write_func_5
lotus_set_6: ;
		jmp	write_func_6
lotus_set_7: ;
		jmp	write_func_7
lotus_set_8: ;
		jmp	read_func_8
lotus_set_9: ;
		jmp	read_func_9
lotus_set_x: ;
		ret

lotus_set	endp


attr_L_to_I	proc	near
		;
		;	Input  : AH = Lotus attribute	
		;	Output : AH = Standard attribute
		;
		push	es
		push	bx

		xor	bh,bh
		mov	bl,ah
		
		add	bx,[bp].p_bp
		mov	es,[bp].p_es

		mov	ah,es:[bx]

		pop	bx
		pop	es
		ret
attr_L_to_I	endp

ATTR_TABLE_SIZE		=	10h	;Lotus attribute table size
attr_I_to_L	proc	near
		;
		;	Input  : AH = Standard attribute
		;	Output : AH = Lotus attribute	
		;
		push	es
		push	di
		push	cx
		push	bx

		mov	di,[bp].p_bp
		mov	es,[bp].p_es

		mov	bx,-1
		mov	cx,ATTR_TABLE_SIZE
attr_I_to_L_1:	inc	bx		; look up in our attr table
		cmp	ah,es:[di+bx]
		loopne	attr_I_to_L_1
		je	attr_I_to_L_x
		xor	bx,bx		; set to normal if not found

attr_I_to_L_x:	mov	ah,bl
		pop	bx
		pop	cx
		pop	di
		pop	es
		ret

attr_I_to_L	endp
		

NO_OF_GROUP	=	15			;Number of Lotus group
char_L_to_I	proc	near
		;
		;	Input  : AL = Lotus character
		;	Output : AH = Standard character
		;
		push	es
		push	bx

		xor	bh,bh
		mov	bl,al
		
		add	bx,[bp].p_dx
		mov	es,[bp].p_es

		mov	bl,es:[bx]
		cmp	bl,NO_OF_GROUP
		jb	char_L_to_I_x
		mov	al,bl

char_L_to_I_x:
		pop	bx
		pop	es
		ret

char_L_to_I	endp


write_func_0	proc	near
		;
		;	Write 1 character
		;	AL = character
		;	BH = attribute
		;	ES:DX = group display table	
		;	ES:BP = attribute table	
		;
		call	hide_cursor_t25
		call	char_L_to_I	;Convert character
		mov	ah,bh		;Convert attribute				
		call	attr_L_to_I
		mov	bl,ah		
		xor	si,si		;use write ac
		jmp	write_t25

write_func_0	endp

write_func_1	proc	near
		;
		;	Write string with the same attribute
		;	BH = attribute
		;	CX = column count
		;	DS:SI = character string	
		;	ES:DX = group display table	
		;	ES:BP = attribute table	
		;
		call	hide_cursor_t25
		mov	ds,[bp].p_ds
		mov	si,[bp].p_si
		
		mov	ah,bh		;Convert attribute				
		call	attr_L_to_I
		xor	bx,bx

write_func_1_1:
		lodsb			;get char
		call	char_L_to_I	;Convert character

		mov	bl,al
		mov	bl,cs:video_disp_table[bx]
		test	bl,ATTR_0+ATTR_1+ATTR_5
		jnz	write_func_1_2
		test	bl,ATTR_2+ATTR_3+ATTR_4
		jnz	write_func_1_3

		mov	es,cs:vc1_seg
		mov	word ptr es:[di],ax
		mov	es,cs:vc2_seg
		mov	word ptr es:[di],0
		add	di,2
		cmp	di,CRT_BUF_SIZE
		ja	write_func_1_4
		loop	write_func_1_1		;Continue
		jmp	write_func_1_4

write_func_1_2:
		or	di,di
		je	write_func_1_1		;Continue
		mov	es,cs:vc2_seg
		mov	es:[di-2],al
		jmp	write_func_1_1 		;Continue

write_func_1_3:
		or	di,di
		je	write_func_1_1		;Continue
		mov	es,cs:vc2_seg
		mov	es:[di-1],al		;Continue
		jmp	write_func_1_1

write_func_1_4:	;
		;	Handle last column
		;
		mov	bl,al
		mov	bl,cs:thai_disp_seq_table[bx]
		cmp	bl,SEQ_G01
		jne	write_func_1_8	;No more write

write_func_1_5:	;
		;	Last vowel char
		;
		lodsb			;get char
		call	char_L_to_I	;Convert character

		mov	bl,al
		mov	bl,cs:video_disp_table[bx]
		test	bl,ATTR_0+ATTR_1+ATTR_5
		jnz	write_func_1_6
		test	bl,ATTR_2+ATTR_3+ATTR_4
		jnz	write_func_1_7
		jmp	write_func_1_8

write_func_1_6:
		or	di,di
		je	write_func_1_5		;Continue
		mov	es,cs:vc2_seg
		mov	es:[di-2],al
		jmp	write_func_1_5 		;Continue

write_func_1_7:
		or	di,di
		je	write_func_1_5		;Continue
		mov	es,cs:vc2_seg
		mov	es:[di-1],al		;Continue
		jmp	write_func_1_5

write_func_1_8:
		mov	di,[bp].p_di
		mov	ax,[bp].p_cx
		sub	ax,cx	
		mov	cx,ax
		call	update_char
write_func_1_x:
		ret		

write_func_1	endp

write_func_2	proc	near
		;
		;	Write string with control attribute
		;	CX = column count
		;	DS:SI = character string	
		;	ES:DX = group display table	
		;	ES:BP = attribute table	
		;
		call	hide_cursor_t25
		mov	ds,[bp].p_ds
		mov	si,[bp].p_si
		
		xor	bx,bx

write_func_2_1:
		lodsw			;get char + attr
		call	char_L_to_I	;Convert character
		call	attr_L_to_I

		mov	bl,al
		mov	bl,cs:video_disp_table[bx]
		test	bl,ATTR_0+ATTR_1+ATTR_5
		jnz	write_func_2_2
		test	bl,ATTR_2+ATTR_3+ATTR_4
		jnz	write_func_2_3

		mov	es,cs:vc1_seg
		mov	word ptr es:[di],ax
		mov	es,cs:vc2_seg
		mov	word ptr es:[di],0
		add	di,2
		cmp	di,CRT_BUF_SIZE
		ja	write_func_2_4
		loop	write_func_2_1		;Continue
		jmp	write_func_2_4

write_func_2_2:
		or	di,di
		je	write_func_2_1		;Continue
		mov	es,cs:vc2_seg
		mov	es:[di-2],al
		jmp	write_func_2_1 		;Continue

write_func_2_3:
		or	di,di
		je	write_func_2_1		;Continue
		mov	es,cs:vc2_seg
		mov	es:[di-1],al		;Continue
		jmp	write_func_2_1

write_func_2_4:	;
		;	Handle last column
		;
		mov	bl,al
		mov	bl,cs:thai_disp_seq_table[bx]
		cmp	bl,SEQ_G01
		jne	write_func_2_8	;No more write

write_func_2_5:	;
		;	Last vowel char
		;
		lodsw			;get char
		call	char_L_to_I	;Convert character

		mov	bl,al
		mov	bl,cs:video_disp_table[bx]
		test	bl,ATTR_0+ATTR_1+ATTR_5
		jnz	write_func_2_6
		test	bl,ATTR_2+ATTR_3+ATTR_4
		jnz	write_func_2_7
		jmp	write_func_2_8

write_func_2_6:
		or	di,di
		je	write_func_2_5		;Continue
		mov	es,cs:vc2_seg
		mov	es:[di-2],al
		jmp	write_func_2_5 		;Continue

write_func_2_7:
		or	di,di
		je	write_func_2_5		;Continue
		mov	es,cs:vc2_seg
		mov	es:[di-1],al		;Continue
		jmp	write_func_2_5

write_func_2_8:
		mov	di,[bp].p_di
		mov	ax,[bp].p_cx
		sub	ax,cx	
		mov	cx,ax
		call	update_char
write_func_2_x:
		ret		

write_func_2	endp


write_func_3	proc	near
		;
		;	Write dup character
		;	AL = character
		;	BH = attribute
		;	CX = count
		;	ES:DX = group display table	
		;	ES:BP = attribute table	
		;
		call	hide_cursor_t25
		call	char_L_to_I	;Convert character
		mov	ah,bh		;Convert attribute				
		call	attr_L_to_I

		xor	bx,bx
		mov	bl,al
		mov	bl,cs:video_disp_table[bx]
		test	bl,ATTR_0+ATTR_1+ATTR_5
		jnz	write_func_3_x
		test	bl,ATTR_2+ATTR_3+ATTR_4
		jnz	write_func_3_x

		mov	ds,cs:vc1_seg
		mov	es,cs:vc2_seg
write_func_3_1:
		mov	word ptr ds:[di],ax
		mov	word ptr es:[di],0
		add	di,2
		cmp	di,CRT_BUF_SIZE
		ja	write_func_3_2
		loop	write_func_3_1		;Continue

write_func_3_2:
		mov	di,[bp].p_di
		mov	ax,[bp].p_cx
		sub	ax,cx	
		mov	cx,ax
		call	update_char
write_func_3_x:
		ret		

write_func_3	endp

write_func_4	proc	near
		;
		;	Change Attribute
		;	BH = attribute
		;	CX = count
		;	ES:DX = group display table	
		;	ES:BP = attribute table	
		;
		call	hide_cursor_t25
		mov	ah,bh				
		call	attr_L_to_I		;Convert attribute

		mov	ds,cs:vc1_seg
		inc	di			;Skip to attribute

write_func_4_1:
		mov	[di],ah
		add	di,2
		cmp	di,CRT_BUF_SIZE
		ja	write_func_4_2
		loop	write_func_4_1

write_func_4_2:
		mov	di,[bp].p_di
		mov	ax,[bp].p_cx
		sub	ax,cx	
		mov	cx,ax
		call	update_attr
		ret

write_func_4	endp

write_func_5	proc	near
		;
		;	Set Attribute
		;	BH = attribute
		;	CX = count
		;	ES:DX = group display table	
		;	ES:BP = attribute table	
		;
		call	hide_cursor_t25
		mov	ds,cs:vc1_seg
		inc	di

write_func_5_1:
		mov	ah,[di]
		call	attr_I_to_L
		or	ah,bh
		call	attr_L_to_I
		mov	[di],ah
		add	di,2
		cmp	di,CRT_BUF_SIZE
		ja	write_func_5_2
		loop	write_func_5_1

write_func_5_2:
		mov	di,[bp].p_di
		mov	ax,[bp].p_cx
		sub	ax,cx	
		mov	cx,ax
		call	update_attr
		ret

write_func_5	endp

write_func_6	proc	near
		;
		;	Reset Attribute
		;	BH = attribute
		;	CX = count
		;	ES:DX = group display table	
		;	ES:BP = attribute table	
		;
		call	hide_cursor_t25
		mov	ds,cs:vc1_seg
		inc	di
		not	bh

write_func_6_1:
		mov	ah,[di]
		call	attr_I_to_L
		and	ah,bh
		call	attr_L_to_I
		mov	[di],ah
		add	di,2
		cmp	di,CRT_BUF_SIZE
		ja	write_func_6_2
		loop	write_func_6_1

write_func_6_2:
		mov	di,[bp].p_di
		mov	ax,[bp].p_cx
		sub	ax,cx	
		mov	cx,ax
		call	update_attr
		ret

write_func_6	endp

write_func_7	proc	near
		;
		;	Invert Attribute
		;	BH = attribute
		;	CX = count
		;	ES:DX = group display table	
		;	ES:BP = attribute table	
		;
		call	hide_cursor_t25
		mov	ds,cs:vc1_seg
		inc	di

write_func_7_1:
		mov	ah,[di]
		call	attr_I_to_L
		xor	ah,bh
		call	attr_L_to_I
		mov	[di],ah
		add	di,2
		cmp	di,CRT_BUF_SIZE
		ja	write_func_7_2
		loop	write_func_7_1

write_func_7_2:
		mov	di,[bp].p_di
		mov	ax,[bp].p_cx
		sub	ax,cx	
		mov	cx,ax
		call	update_attr
		ret

write_func_7	endp

read_func_8	proc	near
		;
		;	Read string
		;	CX = count
		;	SI = read offset
		;	DS:DI = read buffer
		;
		mov	es,[bp].p_ds
		mov	si,[bp].p_si

read_func_8_1:
		mov	ds,cs:vc1_seg
		mov	ax,[si]			
		stosb				;put char vc 1
		dec	cx
		jz	read_func_8_x

		mov	ds,cs:vc2_seg
		mov	ax,[si]			
		or	al,al
		jz	read_func_8_2
		stosb				;put char vc 2
		dec	cx
		jz	read_func_8_x

read_func_8_2:	;
		or	ah,ah
		jz	read_func_8_3
		mov	al,ah
		stosb				;put char vc 2
		dec	cx
		jz	read_func_8_x

read_func_8_3:	;
		add	si,2			;skip
		jmp	read_func_8_1

read_func_8_x:	;
		ret

read_func_8	endp

read_func_9	proc	near
		;
		;	Read string with attribute
		;	CX = count
		;	SI = read offset
		;	DS:DI = read buffer
		;	ES:BP = attribute table	
		;
		mov	es,[bp].p_ds
		mov	si,[bp].p_si

read_func_9_1:
		mov	ds,cs:vc1_seg
		mov	ax,[si]			
		call	attr_I_to_L
		stosw				;put char vc 1
		dec	cx
		jz	read_func_9_x

		mov	ds,cs:vc2_seg
		mov	bx,[si]			
		or	bl,bl
		jz	read_func_9_2
		mov	al,bl
		stosw				;put char vc 2
		dec	cx
		jz	read_func_9_x

read_func_9_2:	;
		or	bh,bh
		jz	read_func_9_3
		mov	al,bh
		stosw				;put char vc 2
		dec	cx
		jz	read_func_9_x

read_func_9_3:	;
		add	si,2			;skip
		jmp	read_func_9_1

read_func_9_x:	;
		ret

read_func_9	endp
======= End of comment
	*
code		ends
		end

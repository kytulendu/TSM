page	60,132
Title	V-THAI25.ASM --- Video Thai 25 line driver
;============================================================================
;
;
;	Program : V-THAI25.ASM
;	Purpose : This module support Thai 25 lines mode
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: Nov 16, 1987
;	Last update	:
;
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
include v-thai25.pub
endif

public	thai25_vector
public	get_vc_offset
public	get_bios_seg
public	check_window
public	group_middle
public	write_t25
public	read_cursor
public	backward_cursor
public	scroll_up_t25
public	scroll_down_t25

extrn	set_mode		:NEAR
extrn	char_load		:NEAR
extrn	change_page		:NEAR
extrn	change_video		:NEAR
extrn	video_ret		:NEAR
extrn	write_thai		:NEAR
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
extrn	beep			:NEAR
extrn	update_attr		:NEAR
extrn	update_char		:NEAR

extrn	vc1_seg			:WORD
extrn	vc2_seg			:WORD
extrn	thai_disp_seq_table	:BYTE
extrn	video_disp_table	:BYTE
extrn	enable_real_cursor	:BYTE
extrn	debug_mode		:BYTE
extrn	thai_text_crt_mode	:BYTE

code		segment	para public 'code'
		assume	cs:code,ds:code

subttl		thai25_vector
thai25_vector		label	word
			dw	set_mode	;00 Set display mode
			dw	set_ctype_t25	;01 Set cursor type
			dw	set_cposn_t25	;02 Set cursor position
			dw	read_cur_posn	;03 Read cursor position
			dw	read_pen	;04 Read light pen
			dw	select_page_t25	;05 Select active page
			dw	scroll_up_t25	;06 Scroll up
			dw	scroll_down_t25	;07 Scroll down
			dw	read_ac 	;08 Read ac current
			dw	write_ac	;09 Write ac current
			dw	write_c 	;0A Write c current
			dw	set_color_t25	;0B Set color palette
			dw	write_dot	;0C Write dot
			dw	read_dot	;0D Read dot
			dw	write_tty	;0E Write teletype
			dw	read_vstate	;0F Read video state
			dw	set_palette_t25	;10 Set palatte
			dw	char_load_t25	;11 Char load
			dw	alt_select_t25	;12 Alternate select
			dw	write_string	;13 Write string
			dw	video_ret	;14 Reserve	
			dw	video_ret	;15 Reserve	
			dw	video_ret	;16 Reserve	
			dw	video_ret	;17 Reserve	
			dw	video_ret	;18 Reserve	
			dw	video_ret	;19 Reserve	
			dw	video_ret	;1A Read/Write display code
			dw	video_ret	;1B Return func. & info.	
			dw	video_ret	;1C Save video state 


subttl		get_bios_seg
page
;==============================================================================
;
;	GET BIOS SEGMENT
;
;	Load BIOS DATA segment to DATA segment.
;	On return :-
;
;		DS  = BIOS DATA segment
;
;==============================================================================
get_bios_seg	proc	near

		push	ax			;Save ax
		mov	ax,bios_data		;Load bios data segment
		mov	ds,ax			;Copy to data segment
		pop	ax			;Restore ax
		ret

get_bios_seg	endp


subttl		read_crt_mode
page
;==============================================================================
;
;	READ CRT MODE
;
;	Get CRT mode from BIOS data area
;	On return :-
;
;		AL = CRT mode
;
;==============================================================================
read_crt_mode	proc	near

		push	ds			;Save ds
		call	get_bios_seg		;Load bios data segment
		assume	ds:bios_data
		mov	al,crt_mode		;Load crt mode
		pop	ds			;Restore ds
		ret

read_crt_mode	endp

subttl		read_cursor
page
;==============================================================================
;
;	READ CURSOR POSITION
;
;	This procedure read current cursor position of current page from
;	from BIOS data area
;	On return :-
;	
;		DL = cursor column (0-79)
;		DH = cursor row (0-24)
;
;==============================================================================
read_cursor	proc	near

		push	ds			;Save ds
		push	bx			;Save bx

		call	get_bios_seg		;Load bios data segment
		assume	ds:bios_data

		xor	bh,bh			;Clear high byte
		mov	bl,active_page		;Get current page
		shl	bx,1			;Make word offset

		mov	dx,cursor_posn[bx]	;Load cursor position

		pop	bx			;Restore bx
		pop	ds			;Restore ds
		ret

read_cursor	endp

subttl		forward_cursor
page
;==============================================================================
;
;	FORWARD CURSOR POSITION
;
;	This procedure skip current cursor position of current page by 1
;	On entry  :-
;		DX = current cursor position
;
;	On return :-
;		DX = new cursor	position
;		CY = 1 if end of screen occurs 
;
;==============================================================================
forward_cursor	proc	near

		inc	dl			;Skip column
		cmp	dl,MAX_COL		;Check for excess screen column
		jb	forward_cursor_x	;Skip if ok

		mov	dl,0			;Set column to begin line
		inc	dh			;Skip row
		cmp	dh,MAX_ROW		;Check for excess screen row
		jb	forward_cursor_x	;Skip if ok

		mov	dh,MAX_ROW-1		;Point at end screen
		stc				;Error occur
		ret

forward_cursor_x:
		;	EXIT
		;
		clc
		ret

forward_cursor	endp


subttl		backword_cursor
page
;==============================================================================
;
;	BACKWARD CURSOR POSITION
;
;	This procedure skip back current cursor position of current page by 1
;	On entry  :-
;		DX = current cursor position
;
;	On return :-
;		DX = new cursor position
;		CY = 1 if top of screen occur
;
;==============================================================================
backward_cursor proc	near

		cmp	dl,0			;Check for begin of row
		je	backward_cursor_1	;Skip to back line

		dec	dl			;Skip column back
		jmp	backward_cursor_x 	;Skip if ok

backward_cursor_1:
		mov	dl,MAX_COL-1		;Point at end column
		cmp	dh,0			;Check for top to screen
		je	backward_cursor_2	;Skip if top of screen

		dec	dh			;Skip back row
		jmp	backward_cursor_x 	;Skip if ok

backward_cursor_2:
		xor	dx,dx			;Point at top of screen
		stc				;Mark error
		ret

backward_cursor_x:
		;	EXIT
		;
		clc
		ret

backward_cursor endp

subttl		get_vc_offset
page
;==============================================================================
;
;	GET VIRTUAL SCREEN OFFSET
;
;	This procedure compute screen offset from given ROW,COLUMN of cursor
;	On entry  :-
;
;		DH = cursor row <0-24>
;		DL = cursor column <0-79>
;
;	On return :-
;		DI = Offset Virtual Screen
;
;==============================================================================
get_vc_offset	proc	near

		xchg	ax,di			;Save AX

		mov	al,MAX_COL		;Multiply row with 
		mul	dh			; total column on screen

		add	al,dl			;Add with current column
		adc	ah,0			;Add with carry
		shl	ax,1			;Multiply 2 for attribute

		cmp	ax,CRT_BUF_SIZE		;Make sure offset correct
		jbe	get_vc_offset_x 	;Jump if it's OK
		mov	ax,CRT_BUF_SIZE		;else set to max. value

get_vc_offset_x:
		;	EXIT
		;
		xchg	ax,di			;Return value in DI
		ret				;Restore register AX

get_vc_offset	ENDP


subttl		check_window
page
;==============================================================================
;
;	CHECK WINDOW PARAMETER
;
;	This procedure is check input parameter of window boundary
;	to protect operation from invalid parameter.
;
;	input	: (CX) = Upper left
;		: (DX) = Lower right
;		: (AL) = # of row to scroll (al = 0 means blank window)
;
;	output	: correct values of
;		: (CX) = Upper left
;		: (DX) = Lower right
;		: (AL) = # of row to scroll (al = 0 means blank window)
;		: (AH) = # of row in window (DH-CH+1)
;
;==============================================================================
check_window	proc	near
		;
		;	CHECK COLUMN VALUE
		;
		cmp	cl,MAX_COL-1		;CHECK COLUMN OF UPPER LEFT
		jbe	check_window_1		;JUMP IF OK
		mov	cl,MAX_COL-1		;DEFAULT TO MAX VALUE

check_window_1: cmp	dl,MAX_COL-1		;CHECK COLUMN OF LOWER RIGHT
		jbe	check_window_2		;JUMP IF OK
		mov	dl,MAX_COL-1		;DEFAULT TO MAX VALUE

check_window_2: ;
		;	CHECK ROW VALUE
		;
		cmp	ch,MAX_ROW-1		;CHECK ROW OF UPPER LEFT
		jbe	check_window_3		;JUMP IF OK
		mov	ch,MAX_ROW-1		;DEFAULT TO MAX VALUE

check_window_3: cmp	dh,MAX_ROW-1		;CHECK ROW OF LOWER RIGHT
		jbe	check_window_4		;JUMP IF OK
		mov	dh,MAX_ROW-1		;DEFAULT TO MAX VALUE

check_window_4: ;
		;	CHECK UPPER VS LOWER
		;
		cmp	cl,dl			;IS UPPER EXCESS LOWER ?
		jbe	check_window_5		;JUMP IF OK
		mov	cl,dl			;DEFAULT TO LOWER VALUE

check_window_5: cmp	ch,dh			;IS UPPER EXCESS LOWER ?
		jbe	check_window_6		;JUMP IF OK
		mov	ch,dh			;DEFAULT TO LOWER VALUE

page
check_window_6: ;
		;	CHECK NUMBER OF ROW TO SCROLL
		;
		mov	ah,dh			;END ROW
		sub	ah,ch			;SUBTRACT WITH START ROW
		inc	ah			;MAKE CORRECT VALUE
		or	al,al			;BLANK LINE ?
		jz	check_window_x
		cmp	al,ah			;COMPARE TO NO.ROW TO SCROLL
		jb	check_window_x		;JUMP IF OK

		mov	al,0			;IF EXCESS MAX VALUE
						;   THEN BLANK SCREEN
check_window_x: ;
		;	EXIT
		;
		ret

check_window	endp


subttl		set_ctype_t25
page
;==============================================================================
;
;	SET CURSOR TYPE
;
;	This procedure set type display of cursor on screen and save cursor
;	value in bios data area
;
;	input	: (CH) =  Cursor value start line
;		: (CL) =  Cursor value stop  line
;
;	output	: none
;
;==============================================================================
set_ctype_t25	proc	near

		assume	ds:bios_data
		;
		;	KEEP THIS SETTING IN BIOS AREA
		;
		mov	cursor_mode,cx		;VALUE IN CX

		;
		;	SET THIS CURSOR VALUE ON SCREEN
		;
		call	set_cursor_type_t25
		;
		;	EXIT FROM SET CURSOR TYPE
		;
		ret

set_ctype_t25	endp


subttl		set_cposn_t25
page
;==============================================================================
;
;	SET CURSOR POSITION
;
;	This procedure set position display of cursor on screen and save cursor
;	value in bios data area
;
;	input	: (DH) =  Cursor Row <0-24>
;		: (DL) =  Cursor Column <0-79>
;		: (BH) =  Page
;
;	output	: none
;
;==============================================================================
set_cposn_t25	proc	near

		assume	ds:bios_data
		cmp	dx,cursor_posn		;check set at old position
		jne	set_cposn_t25_1

		;
		;	Set cursor at old position
		;
		cmp	cs:enable_real_cursor,ON
		je	set_cposn_t25_x		;do nothing
		
set_cposn_t25_1:;
		;
		;	SAVE SET VALUE TO BIOS DATA
		;
		mov	cursor_posn,dx		;Save cursor at page 0

		;
		;	SET CURSOR POSITION ON SCREEN
		;
		call	set_cursor_posn_t25

set_cposn_t25_x:;
		;	EXIT FORM SET CURSOR POSITION
		;
		ret

set_cposn_t25	endp


subttl		read_cur_posn
page
;==============================================================================
;
;	READ CURSOR POSITION
;
;	This procedure read current cursor position from bios data area
;	and also cursor mode set
;
;	input	: (BH) = Select page
;
;	output	: (CX) = Current Cursor mode
;		: (DX) = Row,Column of current cursor
;
;==============================================================================
read_cur_posn	proc	near

		assume	ds:bios_data
		;
		;	READ CURSOR FROM SELECTED PAGE
		;
		mov	ax,cursor_posn		;Get cursor position from buffer

		;
		;	RETURN VALUE TO CALLER
		;
		mov	[bp].p_dx,ax		;Return cursor position
		mov	ax,cursor_mode
		mov	[bp].p_cx,ax		;Return cursor mode

		;
		;	EXIT FROM READ CURSOR POSITION
		;
		ret

read_cur_posn	endp

subttl		read_pen
page
;==============================================================================
;
;	READ LIGHT PEN
;
;	This procedure is not implemented in this version
;
;
;==============================================================================
read_pen	proc	near

		ret

read_pen	endp


subttl		move_row_t25
page
;==============================================================================
;
;	MOVE ROW
;
;	This procedure called by scroll routine in order to move both
;	virtual screen and physical screen
;
;	input	: (SI) = Offset of source
;		: (DI) = Offset of destination
;		: (DL) = # of column to move
;		:  DF  = Forward Direction
;
;	output	: none
;
;==============================================================================
move_row_t25	proc	near
		;
		;	SAVE REGISTER
		;
		push	es
		push	ds
		push	di
		push	si
		push	cx
		push	ax

		;
		;	CHECK VALID OFFSET AND CORRECT IT IF NECESSARY
		;
		cmp	di,CRT_BUF_SIZE		;END OF VC RAM
		jbe	move_row_t25_1		;JUMP IF OK
		mov	di,CRT_BUF_SIZE		;ASSIGN MAX VALUE
move_row_t25_1:	cmp	si,CRT_BUF_SIZE		;END OF VC RAM
		jbe	move_row_t25_2		;JUMP IF OK
		mov	si,CRT_BUF_SIZE		;ASSIGN MAX VALUE

move_row_t25_2:	;
		;	MOVE ROW IN VC 1 ST
		;
		mov	ax,cs:vc1_seg
		mov	ds,ax
		mov	es,ax

		push	di			;SAVE DESTINATION ADDRESS
		push	si			;SAVE SOURCE ADDRESS
		xor	ch,ch
		mov	cl,dl			;# OF BYTES TO MOVE
		rep	movsw
		pop	si
		pop	di

		;
		;	MOVE ROW IN VC 2 ST
		;
		mov	ax,cs:vc2_seg
		mov	ds,ax
		mov	es,ax

		push	di			;SAVE DESTINATION ADDRESS
		push	si			;SAVE SOURCE ADDRESS
		xor	ch,ch
		mov	cl,dl			;# OF BYTES TO MOVE
		rep	movsw
		pop	si
		pop	di

		;
		;	MOVE ROW IN VIDEO SCREEN
		;
		call	move_row

		;
		;	RESTORE REGISTER BEFORE EXIT
		;
		pop	ax
		pop	cx
		pop	si
		pop	di
		pop	ds
		pop	es
		ret

move_row_t25	endp


subttl		clear_row_t25
page
;==============================================================================
;
;	CLEAR ROW
;
;	This procedure called by scroll routine in order to clear both
;	line on virtual screen and blank line on physical screen
;
;	input	: (DI) = Offset of destination
;		: (AX) = Char + Attribute to clear
;		:  DF  = Forward Direction
;
;	output	: none
;
;==============================================================================
clear_row_t25	proc	near
		;
		;	SAVE REGISTER
		;
		push	es
		push	di
		push	cx
		push	ax

		;
		;	CHECK VALID OFFSET AND CORRECT IT IF NECESSARY
		;
		cmp	di,CRT_BUF_SIZE		;END OF VC RAM
		jbe	clear_row_t25_1		;JUMP IF OK
		mov	di,CRT_BUF_SIZE		;ASSIGN MAX VALUE

clear_row_t25_1:;
		;	CLEAR ROW IN VC 1 ST
		;
		mov	es,cs:vc1_seg
		pop	ax			;RECALL CLEAR VALUE
		push	ax

		push	di			;SAVE DESTINATION ADDRESS
		xor	ch,ch
		mov	cl,dl			;# OF BYTES TO CLEAR
		rep	stosw
		pop	di

page
		;
		;	CLEAR ROW IN VC 2 ST
		;
		mov	es,cs:vc2_seg
		xor	ax,ax			;FILLED VALUE IS ZERO
		push	di			;SAVE DESTINATION ADDRESS
		xor	ch,ch
		mov	cl,dl			;# BYTES TO CLEAR
		rep	stosw
		pop	di

		;
		;	CLEAR ROW IN VIDEO SCREEN
		;
		pop	ax			;RECALL CLEAR VALUE
		call	clear_row

		;
		;	RESTORE REGISTER BEFORE EXIT
		;
		pop	cx
		pop	di
		pop	es
		ret

clear_row_t25	endp

subttl		setup_scroll
page
;==============================================================================
;
;	SET UP SCROLL
;
;	This procedure is common routine for scroll up and scroll down
;	it will prepare new parameter from given parameter
;
;	input	: (CX) = Upper left
;		: (DX) = Lower right
;		: (AX) = (CX) if scroll up
;		       = (DX) if scroll down
;		: STACK(AL) = # of row to scroll (al = 0 means blank window)
;
;	output	: (SI) = (DI) = Offset of source row
;		: (AX) = Offset from source row to destination row
;		: (BX) = Offset of 1 row
;		: (DH) = # of Row in window
;		: (DL) = # of Column in window
;		:  ZF  = Blank fill
;
;==============================================================================
setup_scroll_t25	proc	near

		assume	ds:bios_data
		;
		;	FIND OFFSET TO START
		;
		xchg	ax,dx			;FIND START OFFSET TO MOVE
		call	get_vc_offset		;CONVERT CURSOR POSITION IN DX
						;TO OFFSET VALUE
		xchg	ax,dx			;RESTORE VALUE
		mov	si,di			;SET SOURCE ADDRESS

		;
		;	FIND COUNTER
		;
		sub	dx,cx			;destination - source
		inc	dh			;= # ROW
		inc	dl			;= # COLUMN

page
		;
		;	FIND LENGTH OF ONE ROW
		;
		mov	bx,MAX_COL*2		;GET # OF COLUMN IN DISPLAY

		;
		;	FIND OFFSET BETWEEN SOURCE & DESTINATION
		;
		mov	al,[bp].p_al		;GET SAVE VALUE OF LINE COUNT
		mov	ah,MAX_COL
		mul	ah			;DETERMINE OFFSET FROM ADDRESS
		add	ax,ax			;DOUBLE FOR ATTRIBUTE

		;
		;	SET FLAG IF WANT TO BLANK FIELD
		;
		cmp	[bp].p_al,0		;0 MEAN BLANK FIELD
		ret

setup_scroll_t25	endp


subttl		scroll_up_t25
page
;==============================================================================
;
;	SCROLL SCREEN UP
;
;	This procedure scroll rows of screen up by specific row ,column
;	and fill blank line with given attribute
;
;	input	: (CX) = Upper left
;		: (DX) = Lower right
;		: (BH) = Fill value for blank line
;		: (AL) = # of row to scroll (al = 0 means blank window)
;
;	output	: none
;
;==============================================================================
scroll_up_t25	proc	near

		assume	ds:bios_data
		call	prepare_scroll_t25

		;
		;	SET DIRECTION FOR SCROLL UP
		;
		cld
		call	check_window		;CORRECT INPUT PARAMETER
		mov	[bp].p_al,al		;SAVE ACTUAL VALUE OF ROW
		;
		;	COMPUTE PARAMETER FOR SCROLL
		;
		mov	ax,cx			;PARAMETER TO SETUP SCROLL
		call	setup_scroll_t25	;MUST BE CALL BOTH UP AND DOWN
		jz	scroll_up_t25_2		;SKIP TO BLANK FIELD

		;
		;	DO SCROLL UP
		;
		add	si,ax			;FROM OFFSET
		sub	dh,[bp].p_al		;# ROW TO BE MOVE

scroll_up_t25_1:;
		;	ROW MOVE UP LOOP
		;
		call	move_row_t25		;MOVE ONE ROW UP
		add	si,bx			;NEXT ROW
		add	di,bx			;POINT TO NEXT LINE IN BOX
		dec	dh			;COUNT OF LINE TO MOVE
		jnz	scroll_up_t25_1		;ROW LOOP

		;
		;	CLEAR BLANK LINE
		;
		mov	dh,[bp].p_al		;# OF LINE TO SCROLL
		jmp	scroll_up_t25_3		;GOTO TO CLEAR BLANK LINE

page
scroll_up_t25_2:;
		;	CLEAR ENTIRE WINDOW
		;
		jmp	scroll_up_t25_3

scroll_up_t25_3:;
		;	DO CLEAR WINDOW
		;
		mov	al,SPACE		;CLEAR WITH BLANK
		mov	ah,[bp].p_bh		;LOAD CLEAR ATTRIBUTE

scroll_up_t25_4:;
		;	ROW CLEAR LOOP
		;
		call	clear_row_t25		;CLEAR ONE ROW
		add	di,bx			;POINT TO NEXT LINE
		dec	dh			;COUNTER TO LINE TO SCROLL
		jnz	scroll_up_t25_4		;CLEAR LOOP

		;
		;	EXIT FROM SCROLL UP
		;
		call	show_cursor_t25
		ret

scroll_up_t25	endp


subttl		scroll_down_t25
page
;==============================================================================
;
;	SCROLL SCREEN DOWN
;
;	This procedure scroll rows of screen down by specific row ,column
;	and fill blank line with given attribute
;
;	input	: (CX) = Upper left
;		: (DX) = Lower right
;		: (BH) = Fill value for blank line
;		: (AL) = # of row to scroll (al = 0 means blank window)
;
;	output	: none
;
;==============================================================================
scroll_down_t25	proc	near

		assume	ds:bios_data
		call	prepare_scroll_t25
		;
		;	SET DIRECTION FOR SCROLL DOWN
		;
		cld
		call	check_window		;CORRECT INPUT PARAMETER
		mov	[bp].p_al,al		;SAVE ACTUAL VALUE OF ROW
		;
		;	COMPUTE PARAMETER FOR SCROLL
		;
		mov	ah,dh			;PARAMETER TO SETUP SCROLL
		mov	al,cl
		call	setup_scroll_t25	;MUST BE CALL BOTH UP AND DOWN
		jz	scroll_down_t25_2	;SKIP TO BLANK FIELD

		;
		;	DO SCROLL DOWN
		;
		sub	si,ax			;FROM OFFSET
		sub	dh,[bp].p_al		;# ROW TO BE MOVE

scroll_down_t25_1:
		;	ROW MOVE DOWN LOOP
		;
		call	move_row_t25		;MOVE ONE ROW DOWN
		sub	si,bx			;NEXT ROW
		sub	di,bx			;POINT TO NEXT LINE IN BOX
		dec	dh			;COUNT OF LINE TO MOVE
		jnz	scroll_down_t25_1	;ROW LOOP

		;
		;	CLEAR BLANK LINE
		;
		mov	dh,[bp].p_al		;# OF LINE TO SCROLL
		jmp	scroll_down_t25_3	;GOTO TO CLEAR BLANK LINE

page
scroll_down_t25_2:
		;	CLEAR ENTIRE WINDOW
		;
		jmp	scroll_down_t25_3

scroll_down_t25_3:
		;	DO CLEAR WINDOW
		;
		mov	al,SPACE		;CLEAR WITH BLANK
		mov	ah,[bp].p_bh		;LOAD CLEAR ATTRIBUTE

scroll_down_t25_4:
		;	ROW CLEAR LOOP
		;
		call	clear_row_t25		;CLEAR ONE ROW
		sub	di,bx			;POINT TO NEXT LINE
		dec	dh			;COUNTER TO LINE TO SCROLL
		jnz	scroll_down_t25_4	;CLEAR LOOP

		;
		;	EXIT FROM SCROLL DOWN
		;
		call	show_cursor_t25
		ret

scroll_down_t25	endp


subttl		read_ac
page
;==============================================================================
;
;	READ AC CURRENT
;
;	This procedure read Character and its Attribute at current cursor
;	position of selected screen page
;
;	input	: (BH) = Select page
;
;	output	: (AL) = Character  at VC_1ST
;		: (AH) = Attribute  at VC_1ST
;		: (BL) = Character  at VC_2ND
;		: (BH) = Character  at VC_2ND+1
;
;==============================================================================
read_ac 	proc	near

		assume	ds:bios_data
		;
		;	FIND CURSOR POSITION OFFSET
		;
		call	read_cursor		;READ CURSOR TO DX
		call	get_vc_offset		;CONVERT TO OFFSET IN DX

		;
		;	READ AC
		;
		mov	ds,cs:vc1_seg		;LOAD VIRTUAL SCREEN RAM
		mov	ax,word ptr [di]	;GET CHAR + ATTRIBUTE AT VC_1ST
		mov	[bp].p_ax,ax		;RETURN TO CALLER

		mov	ds,cs:vc2_seg
		mov	ax,word ptr [di]	;GET CHAR + CHAR AT VC_2ND
		mov	[bp].p_bx,ax		;RETURN TO CALLER
		;
		;	EXIT FROM READ AC CURRENT
		;
		ret

read_ac 	endp

subttl		group_middle
page
;==============================================================================
;
;	DETERMINE GROUP MIDDLE OF ASCII CHARACTER
;
;	This procedure find group middle line of ASCII character classed
;	by SMO
;	On entry  :-
;		AL = ASCII Character
;
;	On return :- 
;		CY = 1 if AL <> group middle
;
;==============================================================================
group_middle	proc	near

		push	bx			;Save BX
		xor	bx,bx			;Make char index
		mov	bl,al				
		mov	bl,cs:thai_disp_seq_table[bx]
		test	bl,CHAR_T01+CHAR_T02+CHAR_T03+CHAR_T04
		jz	group_middle_x

		stc				;MARK FLAG NOT MIDDLE GROUP
group_middle_x: ;
		;	EXIT
		;
		pop	bx
		ret

group_middle	endp


subttl		write_t25
page
;==============================================================================
;
;	WRITE THAI CHARACTER
;
;	This procedure write Character on screens adjust display to 3 level
;	at current position
;
;	On entry  :-
;		AL = Character
;		BL = Attribute
;		DI = Offset to vc ram
;		SI = Zero use write ac  
;		     else use write c
;
;	output	: none
;
;==============================================================================
write_t25	proc	near
		;
		;	SAVE ALL ALTERED REGISTER
		;
		push	es
		push	ds
		push	di
		push	si
		push	dx
		push	cx
		push	bx
		push	ax

		mov	ds,cs:vc1_seg		;Set virtual screen 1 segment
		mov	es,cs:vc2_seg		;Set virtual screen 2 segment
		;
		; VC1_SEG:[DI]   = Character middle line
		; VC1_SEG:[DI+1] = Attribute middle line
		; VC2_SEG:[DI]   = Character ( Ñ Ô Õ Ö × Ø Ù Ú ç )
		; VC2_SEG:[DI+1] = Character ( è é ê ë ì í )
		;
		mov	dl,al			;Save input char in DL
		mov	dh,bl			;Save input attibute in DH

		;
		;	Read character's sequence control value
		;
		mov	bx,offset thai_disp_seq_table
		xlat	cs:[bx]			
			
		;
		;	Now character's sequence control value is in AL.
		;	if result of TEST is zero,then input character must
		;	be middle-line-level character.
		;
		test	al,CHAR_T01+CHAR_T02+CHAR_T03+CHAR_T04
		jz	write_t25_3		;go to write middle char

		;
		;	Now input character must not be middle-line-level
		;	character. So we must write it on backword position
		;	and this must not underflow the segment limit
		;
		or	di,di			;Check offset
		jnz	write_t25_a		
		jmp	write_t25_x		;Jump if it is unable to
						;  skip back
write_t25_a:
		sub	di,2			;skip back one position

		;
		;	Now we will read previous characters and make 
		;	sequence check with input character.
		;
		;	Remember ! DL = Character ( Ñ Ô Õ Ö × Ø Ù Ú ç )
		;                  DH = Character ( è é ê ë ì í )
		;
		mov	cx,dx			;Save input in CX
		mov	dx,es:[di]		;Read virtual screen 2 char

		;
		;	if result of TEST is zero,then input character must
		;	be ( è é ê ë ì í ) character.
		;
		test	al,CHAR_T01
		jz	write_t25_1		;go to next check

		;=========================================================
		;
		;	Now it must be ( Ñ Ô Õ Ö × Ø Ù Ú ç )
		;	Remember ! DL = Character ( Ñ Ô Õ Ö × Ø Ù Ú ç )
		;                  DH = Character ( è é ê ë ì í )
		;	
		mov	dl,cl			;Save input char to its byte
		or	dh,dh			;Is there a char to make 
						; sequence check ?
		jz	write_t25_2		;No, go to save DX in
						; virtual screen 2
		;
		;	Now we will make sequence check between previos char
		;	and input char. To do this by TEST character's 
		;	sequence control value of input char and previous
		;	char
		;
		mov	ah,al			;Save input seq. value
		mov	al,dh			;find previous seq. value
		xlat	cs:[bx]

		shr	al,1			;Now AH = forword seg. value
		shr	al,1			;    AL = follow  seg. value
		shr	al,1			;Shift AL 4 bit to get its
		shr	al,1			;SEQ_Gxx 
		;
		;	if result of TEST is not zero ,sequence is OK
		;	else we will destroy previous char
		;
		and	ah,al
		jnz	write_t25_2		;Jump if sequence is OK		
		
		xor	dh,dh			;Clear previous char
		jmp	write_t25_2		;Go to save DX in
						; virtual screen 2

write_t25_1:	;=========================================================
		;
		;	Now it must be ( è é ê ë ì í )
		;	Remember ! DL = Character ( Ñ Ô Õ Ö × Ø Ù Ú ç )
		;                  DH = Character ( è é ê ë ì í )
		;	
		mov	dh,cl			;Save input char to its byte
		or	dl,dl			;Is there a char to make 
						; sequence check ?
		jz	write_t25_2		;No, go to save DX in
						; virtual screen 2
		;
		;	Now we will make sequence check between previos char
		;	and input char. To do this by TEST character's 
		;	sequence control value of input char and previous
		;	char
		;
		mov	ah,al			;Save input seq. value
		mov	al,dl			;find previous seq. value
		xlat	cs:[bx]

		shr	ah,1			;Now AL = forword seg. value
		shr	ah,1			;    AH = follow  seg. value
		shr	ah,1			;Shift AH 4 bit to get its
		shr	ah,1			;SEQ_Gxx 
		;
		;	if result of TEST is not zero ,sequence is OK
		;	else we will destroy previous char
		;
		and	al,ah
		jnz	write_t25_2		;Jump if sequence is OK		
		xor	dl,dl			;Clear previous char

write_t25_2:	;=========================================================
		;
		;	Save virtuarl screen 2 character
		;
		mov	es:[di],dx
		jmp	write_t25_4

write_t25_3:	;=========================================================
		;
		;	Now it must be middle-line-level character
		;
		call	mark_cursor_clear
		mov	bx,ds:[di]		;Read previous char
						;erase so request to write
		mov	word ptr es:[di],0	;Clear virtual screen 2
		mov	byte ptr ds:[di],dl	;Write char
		or	si,si			;Check write ac
		jnz	write_t25_4
		mov	byte ptr ds:[di+1],dh	;Use write ac current

write_t25_4:	;
		;	Write to screen
		;
		call	write_thai

write_t25_x:	;
		;
		;	EXIT FROM WRITE THAI CHARACTER
		pop	ax
		pop	bx
		pop	cx
		pop	dx
		pop	si
		pop	di
		pop	ds
		pop	es
		ret

write_t25	endp


subttl		write_ac
page
;==============================================================================
;
;	WRITE AC CURRENT
;
;	This procedure write Character and its Attribute at current cursor
;	position of selected screen page
;
;	On entry  :-
;		AL = Character
;		BL = Attribute
;		BH = Select page
;		CX = Count of char to write
;
;	output	: none
;
;==============================================================================
write_ac	proc	near

		assume	ds:bios_data
		xor	si,si			;Set flag write ac

write_c_1:	; ***
		; ***	This entry for write c to jump in with  SI = 1
		; ***
		jcxz	write_ac_x
		call	read_cursor		;Read cursor to DX

write_ac_1:	;
		;	Write char
		;
		call	get_vc_offset		;Convert to offset in DI
		call	write_t25		;Write thai character
		call	forward_cursor		;Advance cursor in DX
		loop	write_ac_1		;Until end

write_ac_x:	;
		;	EXIT FROM WRITE AC CURRENT
		;
		ret

write_ac	endp

subttl		write_c
page
;==============================================================================
;
;	WRITE C CURRENT
;
;	This procedure write Character by not change its Attribute at current
;	cursor position of selected screen page
;
;	On entry  :-
;		AL = Character
;		BH = Select page
;		CX = Count of char to write
;
;	output	: none
;
;==============================================================================
write_c 	proc	near

		assume	ds:bios_data
		mov	si,1			;Set flag write c
		jmp	write_c_1		;Use write ac routine	

write_c 	endp


subttl		set_color
page
;==============================================================================
;
;	SET COLOR PALETTE
;
;	This procedure is not implemented in this version
;
;
;==============================================================================
set_color_t25	proc	near

		ret

set_color_t25	endp


subttl		write_dot
page
;==============================================================================
;
;	WRITE DOT
;
;	This procedure is not implemented in this version
;
;
;==============================================================================
write_dot	proc	near

		ret

write_dot	endp


subttl		read_dot
page
;==============================================================================
;
;	READ DOT
;
;	This procedure is not implemented in this version
;
;
;==============================================================================
read_dot	proc	near

		ret

read_dot	endp


subttl		write_tty
page
;==============================================================================
;
;	WRITE TELETYPE
;
;	This procedure write the input Character at current position. Automatic
;	control cursor position movement.
;
;	input	: (AL) = Character
;
;	output	: none
;
;==============================================================================
write_tty	proc	near

		assume	ds:bios_data
		;
		;	GET CURRENT CURSOR POSITION
		;
		call	read_cursor		;READ CURRENT CURSOR INTO DX

		;
		;	CHECK FOR SPECIAL CONTROL CHARACTER
		;
		cmp	al,BS			;IS IT A BACK SPACE ?
		je	write_tty_1		;BACK SPACE

		cmp	al,CR			;IS IT A CARRIAGE RETURN ?
		je	write_tty_2		;CARRIAGE RETURN

		cmp	al,LF			;IS IT A LINE FEED ?
		je	write_tty_3		;LINE FEED

		cmp	al,BEL	 		;IS IT A BELL ?
		je	write_tty_4		;BELL

		;
		;	WRITE THE CHARACTER TO THE SCREEN
		;
		mov	ah,10			;WRITE C CURRENT FUNCTION
		mov	bh,0			;PAGE 0
		mov	cx,1			;ONLY ONE CHAR
		int	10h			;WRITE BEGIN

		;
		;	POSITION CURSOR FOR THE NEXT CHAR
		;
		call	group_middle		;CHECK THAI CHARACTER GROUP
		jc	write_tty_x		;NOT CHANGE CURSOR

page
		;
		;	NORMALLY FORWARD CURSOR
		;
		call	forward_cursor		;ADVANCE CURSOR
		jc	write_tty_5		;IF ERROR GO TO SCROLL
		jmp	write_tty_x		;ELSE SET CURSOR

write_tty_1:	;
		;	HANDLE BACK SPACE
		;
		call	backward_cursor 	;SKIP BACK
		jmp	write_tty_x		;SET CURSOR

write_tty_2:	;
		;	HANDLE CARRIAGE RETURN
		;
		mov	dl,0			;MOVE TO FIRST COLUMN
		jmp	write_tty_x		;SET_CURSOR

write_tty_3:	;
		;	HANDLE LINE FEED
		;
		cmp	dh,MAX_ROW-1		;EXCESS SCREEN ?
		jae	write_tty_5		;GO TO SCROLL UP
		inc	dh			;NEXT ROW
		jmp	write_tty_x		;SET CURSOR

write_tty_4:	;
		;	HANDLE BELL
		;
		call	beep			;SOUND THE BELL
		jmp	write_tty_x		;SET CURSOR

write_tty_5:	;
		;	HANDLE SCROLL UP
		;
		mov	ah,8			;READ ATTRIBUTE AT
		mov	bh,0
		int	10h			;CURRENT CURSOR

		mov	bh,ah			;STORE IN BH
		mov	ax,601h 		;SCROLL ONE LINE
		xor	cx,cx			;UPPER LEFT CORNER
		mov	dh,MAX_ROW-1		;LOWER RIGHT ROW
		mov	dl,MAX_COL-1		;LOWER RIGHT ROW

		int	10h			;SCROLL
		mov	dl,0			;GO BEGIN OF LINE

page
write_tty_x:	;
		;	SET CURSOR POSITION BEFORE EXIT
		;
		mov	ah,2			;SET CURSOR FUNCTION
		mov	bh,0
		int	10h

		ret

write_tty	endp


subttl		read_vstate
page
;==============================================================================
;
;	READ VIDEO STATE
;
;	This procedure return the current video state
;
;	input	: none
;
;	output	: (AH) = # of column
;		  (AL) = Current video mode
;		  (BH) = Current active page
;
;==============================================================================
read_vstate	proc	near

		assume	ds:bios_data
		;
		;	LOAD VIDEO INFORMATION
		;
		mov	ah,MAX_COL		;READ # OF COLUMN
		mov	al,crt_mode		;READ CRT MODE
		mov	[bp].p_ax,ax		;RETURN IN AH,AL

		mov	al,active_page		;READ ACTIVE PAGE
		mov	[bp].p_bh,al		;RETURN IN BH

		;
		;	EXIT FROM READ VIDEO STATE
		ret

read_vstate	endp


subttl		write_string
page
;==============================================================================
;
;	WRITE STRING
;
;	This procedure write a string of Character to crt. also support
;	thai string
;
;	input	: (ES) = String segment
;		: (BP) = String offset
;		: (CX) = Length of Character string to written
;		: (DX) = Cursor position for string Character
;		: (BH) = Page Number
;
;	       if (AL) = 0
;			 (BL)	= Attribute
;			 String = {Char,Char,..,Char}
;			 Cursor = Not Move
;
;	       if (AL) = 1
;			 (BL)	= Attribute
;			 String = {Char,Char,..,Char}
;			 Cursor = Move
;
;	       if (AL) = 2
;			 String = {Char,Attr,Char,Attr,..,Char,Attr}
;			 Cursor = Not Move
;
;	       if (AL) = 3
;			 String = {Char,Attr,Char,Attr,..,Char,Attr}
;			 Cursor = Move
;	output	: none
;
;==============================================================================
write_string	proc	near

		assume	ds:bios_data
		;
		;	CHECK FOR VALID PARAMETER
		;
		cmp	[bp].p_al,03h 		;TEST FOR INVALID WRITE OPTION
		ja	write_string_x		;RETURN IF INVALID
		or	cx,cx			;TEST FOR ZERO LENGTH STRING
		jz	write_string_x		;RETURN IF ZERO

page
		;
		;	SET STRING POSITION
		;
		mov	bh,0			;SET PAGE 0
		call	read_cursor		;SAVE OLD CURSOR
		push	dx			;IN DX
		mov	dx,[bp].p_dx		;GET SET POSITION
		mov	cursor_posn,dx
		mov	di,[bp].p_bp		;STRING ADDRESS

write_string_1: ;
		;	LOOP WRITE ONE CHAR
		;
		mov	al,es:[di]		;CHAR TO WRITE
		inc	di			;SKIP

		cmp	al,BS			;IS IT BACK SPACE
		je	write_string_2		;BACK SPACE
		cmp	al,CR			;IS IT CARRIAGE RETURN
		je	write_string_2		;CARRIAGE RETURN
		cmp	al,LF			;IS IT LINE FEED
		je	write_string_2		;LINE FEED
		cmp	al,BEL	 		;IS IT BELL
		jne	write_string_3		;IF NOT THEN DO WRITE CHARACTER

write_string_2: ;
		;	WRITE CONTROL CHAR
		;
		mov	ah,14			;WRITE TELETYPE
		int	10h
		mov	dx,cursor_posn		;GET CURSOR POSITION
		jmp	write_string_6		;CHECK END LOOP

write_string_3: ;
		;	GET ATTRIBUTE
		;
		cmp	[bp].p_al,2		;IS THE ATTRIBUTE IN STRING
		jb	write_string_4		;IF NOT THEN JUMP
		mov	bl,es:[di]		;GET ATTRIBUTE
		inc	di

write_string_4: ;
		;	WRITE CHARACTER
		;
		push	cx			;SAVE COUNTER
		mov	cx,1			;ONE CHAR
		mov	ah,9			;WRITE AC FUNCTION
		int	10h
		pop	cx

page
		;
		;	POSITION CURSOR FOR THE NEXT CHAR
		;
		call	group_middle		;CHECK THAI CHARACTER GROUP
		jc	write_string_6		;NOT CHANGE CURSOR

		;
		;	NORMALLY FORWARD CURSOR
		;
		call	forward_cursor		;ADVANCE CURSOR
		jc	write_string_5		;IF ERROR GO TO SCROLL
		jmp	write_string_6		;ELSE SET CURSOR

write_string_5: ;
		;	SCROLL UP
		;
		mov	ah,14			;SCROLL BY WRITE LINE FEED
		mov	al,LF
		int	10h
		dec	dh

write_string_6: ;
		;	CHECK LOOP
		;
		mov	cursor_posn,dx		;SET POSITION
		loop	write_string_1

		;
		;	SET NEW CURSOR POSITION
		;
		pop	cx			;RECALL OLD CURSOR TO CX
		cmp	[bp].p_al,1		;IF OPTION 1 OR 3
		je	write_string_7		;   THEN CHANGE CURSOR
		cmp	[bp].p_al,3		;
		je	write_string_7		;
		mov	dx,cx			;   ELSE USE OLD CURSOR

write_string_7: ;
		;	CALL SET CURSOR
		;
		mov	ah,2
		int	10h

write_string_x: ;
		;	EXIT
		;
		ret

write_string	endp


subttl		select_page_t25
;==============================================================================
;
;	SELECT ACTIVE PAGE
;
;	This procedure select which page (0-7) will display on screen
;
;	input	: (AL) =  Select page
;
;	output	: none
;
;==============================================================================
select_page_t25	proc	near
		assume	ds:bios_data
		cmp	al,0			;page 0
		jne	selp_x
		cmp	cs:[debug_mode],NORM_DEBUG_SCREEN
		jne	selp_1

		mov	al,cs:[thai_text_crt_mode]
		or	al,80h			;not clear screen
		mov	ah,0			;set mode
		int	10h
		jmp	selp_2

selp_1:
		cmp	cs:[debug_mode],THAI_DEBUG_SCREEN
		jne	selp_x

		mov	al,8
		or	al,80h			;not clear screen
		mov	ah,0			;set mode
		int	10h
selp_2:
		mov	cs:[debug_mode],NO_DEBUG_SCREEN
selp_x:
		ret

select_page_t25	endp

subttl		set_palette_t25
;==============================================================================
;
;	SET COLOR PALETTE REGISTER function (10h)
;
;	input	: see BIOS reference
;
;	output	: none
;
;	Note	:= debug_norm_screen
;
;==============================================================================
set_palette_t25	proc	near

		mov	cs:[debug_mode],NORM_DEBUG_SCREEN
		jmp	video_ret

set_palette_t25	endp

subttl		char_load_t25
;==============================================================================
;
;	CHARACTER GENERATOR LOAD function (11h)
;
;	input	: see BIOS reference
;
;	output	: none
;
;	Note	:= debug_thai_screen
;
;==============================================================================
char_load_t25	proc	near

		mov	cs:[debug_mode],THAI_DEBUG_SCREEN
		jmp	char_load	;continue

char_load_t25	endp


subttl		alt_select_t25
;==============================================================================
;
;	ALTERNATE SELECT function (12h)
;
;	input	: see BIOS reference
;
;	output	: none
;
;	Note	:
;
;==============================================================================
alt_select_t25	proc	near

		jmp	video_ret

alt_select_t25	endp

code		ends
		end




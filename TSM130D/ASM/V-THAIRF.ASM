page	60,132
Title	V-THAIRF.ASM --- Video Thai refresh mode driver
;============================================================================
;
;
;	Program : V-THAIRF.ASM
;	Purpose : This module support Thai refresh mode
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: Oct 16, 1987
;	Last update	: Nov 21, 1988
;
;				
;	Tools		: MASM Version 5.1
;			: LINK Version 3.65
;
;
;	Compile Method	: MASM V-THAIRF;
;
;============================================================================

include	tsm.inc			;common equates include file.
ifdef debug
include	v-thairf.pub
endif

public	thairf_vector
public	set_cursor_type_rf
public	set_cursor_posn_rf
public	set_ctype_rf
public	set_cposn_rf

extrn	video_mode		:BYTE
extrn	video_handle		:BYTE
extrn	video_type		:BYTE
extrn	current_cursor_type	:WORD
extrn	cursor_block_set	:WORD
extrn	cursor_dash_set		:WORD
extrn	cursor_bias		:WORD
extrn	cursor_flag		:BYTE
extrn	enable_real_cursor	:BYTE
extrn	video_lock		:BYTE
extrn	vc3_seg			:WORD
extrn	vc3_buffer_seg		:WORD

extrn	check_hide_cursor_ega	:NEAR
extrn	set_ctype_ega		:NEAR
extrn	set_mode		:NEAR
extrn	char_load		:NEAR
extrn	alt_select		:NEAR
extrn	video_ret		:NEAR
extrn	video_done		:NEAR
extrn	check_text_mode		:NEAR
extrn	turnoff_cursor		:NEAR
extrn	turnoff_screen		:NEAR
extrn	turnon_screen		:NEAR
extrn	set_cursor_posn		:NEAR
extrn	set_cursor_type		:NEAR
extrn	get_real_cursor_posn	:NEAR
extrn	change_video		:NEAR
extrn	change_page		:NEAR
extrn	beep			:NEAR
extrn	get_vc_offset		:NEAR
extrn	check_window		:NEAR
extrn	move_row		:NEAR
extrn	clear_row		:NEAR
extrn	hide_cursor_rf		:NEAR
extrn	show_cursor_rf		:NEAR
extrn	clean_screen_rf		:NEAR

extrn	get_video_offset	:NEAR
extrn	get_position_offset	:NEAR
code		segment	para public 'code'
		assume	cs:code,ds:code

;
;	This table defines the routines which the various types of interrupts
;	which can occur on the interrupt video interface.
;
thairf_vector		label	word
			dw	set_mode	;00 Set display mode
			dw	set_ctype_rf	;01 Set cursor type
			dw	set_cposn_rf	;02 Set cursor position
			dw	video_ret	;03 Read cursor position
			dw	video_ret	;04 Read light pen
			dw	select_page_rf	;05 Select active page
			dw	scroll_up_rf	;06 Scroll up
			dw	scroll_down_rf	;07 Scroll down
			dw	video_ret	;08 Read ac current
			dw	video_ret	;09 Write ac current
			dw	video_ret	;0A Write c current
			dw	video_ret	;0B Set color palette
			dw	video_ret	;0C Write dot
			dw	video_ret	;0D Read dot
			dw	write_tty_rf	;0E Write teletype
			dw	video_ret	;0F Read video state
			dw	video_ret	;10 Set palatte
			dw	char_load	;11 Char load
			dw	alt_select	;12 Alternate select
			dw	video_ret	;13 Write string
			dw	video_ret	;14 Reserve	
			dw	video_ret	;15 Reserve	
			dw	video_ret	;16 Reserve	
			dw	video_ret	;17 Reserve	
			dw	video_ret	;18 Reserve	
			dw	video_ret	;19 Reserve	
			dw	video_ret	;1A Read/Write display code
			dw	video_ret	;1B Return func. & info.	
			dw	video_ret	;1C Save video state 

subttl		check_mode_rf
page
;==============================================================================
;
;	CHECK THAI REFRESH MODE
;
;	This procedure check if current mode is thai refresh mode
;	Return CY set if not in thai refresh mode
;
;==============================================================================
check_mode_rf	proc	near

		assume	ds:bios_data
		call	check_text_mode
		jnz	check_mode_rf_x		;not thai refresh - exit

		cmp	cs:video_handle,HANDLE_1
		ja	check_mode_rf_x		;not thai refresh - exit

		cmp	cs:video_mode,THAI_VIDEO
		jne	check_mode_rf_x		;not thai refresh - exit

		ret				;Mode OK.
check_mode_rf_x:
		;
		;	Mode is not OK. ERROR
		;
		stc
		ret

check_mode_rf	endp

subttl		set_cursor_type_rf
page
;==============================================================================
;
;	SET CURSOR TYPE 
;
;	This procedure send cursor set value to TGA card ,which make cursor type
;	on screen change.
;
;	input	: (CH) =  Cursor value start line
;		  (CL) =  Cursor value stop  line
;
;	output	: None
;
;
;==============================================================================
set_cursor_type_rf	proc	 near

		push	ds
		mov	ax,cs
		mov	ds,ax
		assume	ds:code
		;
		;	CHECK FOR HIDE CURSOR
		;
		test	ch,20h
		jnz	set_cursor_type_rf_off	;SKIP TO HIDE CURSOR

		cmp	cl,ch			;IF START LINE > END LINE
		jb	set_cursor_type_rf_off	;SKIP TO HIDE CURSOR

		;
		;	CHECK FOR NORMAL DASH CURSOR
		;
		cmp	cx,0b0ch		;IF NORMAL CURSOR OF MONOCHROME
		jz	set_cursor_type_rf_dash	;SKIP IF OK

		cmp	cx,0b0dh		;IF NORMAL CURSOR OF MONOCHROME
		jz	set_cursor_type_rf_dash	;SKIP IF OK

		cmp	cx,0d0eh		;IF NORMAL CURSOR OF MONOCHROME
		jz	set_cursor_type_rf_dash	;SKIP IF OK

		cmp	cx,0607h		;IF NORMAL CURSOR OF COLOR
		jz	set_cursor_type_rf_dash ;SKIP IF OK

		;
		;	CHECK FOR INVALID RANGE
		;
		cmp	ch,0fh			;IF EXCESS LINE
		ja	set_cursor_type_rf_off	;SKIP TO HIDE CURSOR

		mov	al,cl
		sub	al,ch
		cmp	al,3
		jae	set_cursor_type_rf_block
						;ELSE SHOW CURSOR
set_cursor_type_rf_dash:
		;
		;	SHOW CURSOR
		;
		or	cursor_flag,CURSOR_VISIBLE
		mov	cx,cursor_dash_set
		cmp	enable_real_cursor,ON
		je	set_cursor_type_rf_1

		or	ch,20h
		call	check_hide_cursor_ega
		jmp	set_cursor_type_rf_1

set_cursor_type_rf_block:
		;
		;	SHOW CURSOR
		;
		or	cursor_flag,CURSOR_VISIBLE
		mov	cx,cursor_block_set
		cmp	enable_real_cursor,ON
		je	set_cursor_type_rf_1

		or	ch,20h
		call	check_hide_cursor_ega
		jmp	set_cursor_type_rf_1

set_cursor_type_rf_off:
		;
		;	HIDE CURSOR
		;
		and	cursor_flag,NOT CURSOR_VISIBLE
		mov	cx,cursor_dash_set

		or	ch,20h
		call	check_hide_cursor_ega
		jmp	set_cursor_type_rf_1

set_cursor_type_rf_1:
		;	SET CURSOR REGISTER
		;
		mov	current_cursor_type,cx
		call	hide_cursor_rf
		call	set_cursor_type
		call	show_cursor_rf
set_cursor_type_rf_2:
		test	[cursor_flag],CURSOR_VISIBLE
		jnz	set_cursor_type_rf_x
		cmp	[enable_real_cursor],ON
		jne	set_cursor_type_rf_x
		cmp	video_type,IRC_DEVICE
		jne	set_cursor_type_rf_x
		mov	cx,[cursor_bias]
		call	set_cursor_posn		;OUT VALUE TO REGISTER
set_cursor_type_rf_x:
		pop	ds
		ret

set_cursor_type_rf	endp


subttl		set_cursor_posn_rf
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
set_cursor_posn_rf	proc	near

		push	ds
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		call	hide_cursor_rf

		or	cursor_flag,CURSOR_INPAGE
		cmp	dh,MAX_ROW
		jb	set_cursor_posn_rf_1
		and	cursor_flag,NOT CURSOR_INPAGE

set_cursor_posn_rf_1:
		test	[cursor_flag],CURSOR_VISIBLE
		jnz	set_cursor_posn_rf_2
		cmp	[enable_real_cursor],ON
		jne	set_cursor_posn_rf_2
		cmp	video_type,IRC_DEVICE
		jne	set_cursor_posn_rf_2
		jmp	set_cursor_posn_rf_x


set_cursor_posn_rf_2:
		call	get_vc_offset		;GET NORMAL OFFSET INTO DI

		;
		;	DIVIDE BY 2 (IGNORE ATTRIBUTE LENGTH)
		;
		shr	di,1			;DIVIDE BY 2

		;
		;	SEND VALUE TO 6845 REGISTER
		;
		mov	cx,di			;VALUE IN DI
		or	cx,cursor_bias
		call	set_cursor_posn

		;
		;	EXIT
		;
set_cursor_posn_rf_x:
		call	show_cursor_rf
		pop	ds
		ret

set_cursor_posn_rf	endp


subttl		set_ctype_rf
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
set_ctype_rf	proc	near

		call	check_mode_rf		;Check Thai refresh mode
		jnc	set_ctype_rf_1

		cmp	cs:video_type,EGA_DEVICE
		je	set_ctype_rf_0

;;		cmp	cs:video_type,EGAP_DEVICE
;;		je	set_ctype_rf_0
		jmp	video_ret		;Goto BIOS routine

set_ctype_rf_0:	;
		;	Correct bug of EGA
		;
		call	set_ctype_ega		
		jmp	video_done		;Exit

set_ctype_rf_1:	;
		;	ASSUME PAGE 0 IN THAI MODE
		;	SAVE SET VALUE TO BIOS DATA
		;
		assume	ds:bios_data
		mov	cursor_mode,cx		;VALUE IN CX

		;
		;	SET THIS CURSOR VALUE ON SCREEN
		;
		call	set_cursor_type_rf
		;
		;	EXIT FROM SET CURSOR TYPE
		;
		ret

set_ctype_rf	endp


subttl		set_cposn_rf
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
set_cposn_rf	proc	near

		call	check_mode_rf		;Check Thai refresh mode
		jnc	set_cposn_rf_1
		jmp	video_ret		;Goto BIOS routine

set_cposn_rf_1:	;
		;	ASSUME PAGE 0 IN THAI MODE
		;	SAVE SET VALUE TO BIOS DATA
		;
		assume	ds:bios_data
		cmp	dx,cursor_posn		;check set at old position
		jne	set_cposn_rf_2

		;
		;	Set cursor at old position
		;
		cmp	cs:enable_real_cursor,ON
		je	set_cposn_rf_x		;do nothing
		
set_cposn_rf_2:	;
		mov	cursor_posn,dx		;Save cursor at page 0

		;
		;	SET CURSOR POSITION ON SCREEN
		;
		call	set_cursor_posn_rf

set_cposn_rf_x:	;
		;	EXIT FORM SET CURSOR POSITION
		;
		ret

set_cposn_rf	endp


subttl		select_page
page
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
select_page_rf	proc	near

		assume	ds:bios_data
		cmp	al,0			;Select Page 0	?
		jne	select_page_rf_1	;Skip
		mov	cs:video_lock,UNLOCK_MODE

select_page_rf_1:
		call	check_mode_rf		;Check Thai refresh mode
		jnc	select_page_rf_2
		jmp	video_ret		;Goto BIOS routine

select_page_rf_2:
		cmp	al,0			;Select Page 0	?
		jne	select_page_rf_3	;No go change mode
		ret				;Do nothing if page 0

select_page_rf_3:
		;
		;	Now it is in thai refresh mode but
		;	a program wants to select another page.
		;		
		mov	cs:video_lock,LOCK_MODE
		mov	dh,NORMAL_VIDEO
		mov	cs:video_mode,dh		;Set video mode
		call	change_page
		ret

select_page_rf	endp


subttl		move_row_rf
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
move_row_rf	proc	near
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
		jbe	move_row_rf_1		;JUMP IF OK
		mov	di,CRT_BUF_SIZE		;ASSIGN MAX VALUE
move_row_rf_1:	cmp	si,CRT_BUF_SIZE		;END OF VC RAM
		jbe	move_row_rf_2		;JUMP IF OK
		mov	si,CRT_BUF_SIZE		;ASSIGN MAX VALUE

move_row_rf_2:	;
		;	MOVE ROW IN VC 1 ST
		;
		mov	ax,cs:vc3_seg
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
		;	MOVE ROW IN VC 3
		;
		mov	ax,cs:vc3_buffer_seg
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

move_row_rf	endp


subttl		clear_row_rf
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
clear_row_rf	proc	near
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
		jbe	clear_row_rf_1		;JUMP IF OK
		mov	di,CRT_BUF_SIZE		;ASSIGN MAX VALUE

clear_row_rf_1:	;
		;	CLEAR ROW IN VC 1 ST
		;
		mov	es,cs:vc3_seg
		pop	ax			;RECALL CLEAR VALUE
		push	ax

		push	di			;SAVE DESTINATION ADDRESS
		xor	ch,ch
		mov	cl,dl			;# OF BYTES TO CLEAR
		rep	stosw
		pop	di

page
		;
		;	CLEAR ROW IN VC 3
		;
		mov	es,cs:vc3_buffer_seg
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
		and	ah,FONT1_ATTR
		call	clear_row

		;
		;	RESTORE REGISTER BEFORE EXIT
		;
		pop	cx
		pop	di
		pop	es
		ret

clear_row_rf	endp

subttl		prepare_scroll_rf
page
;==============================================================================
;
;	PREPARE SCROLL
;
;	This procedure check input of scrolling in refresh mode and current 
;	status of refresh mode
;
;==============================================================================
prepare_scroll_rf	proc	near

		assume	ds:bios_data
		call	check_mode_rf		;Check Thai refresh mode
		jc	prepare_scroll_rf_err	;no -exit

		cmp	cl,0			;must at column 0
		jne	prepare_scroll_rf_err	;else exit

		cmp	dl,MAX_COL-1		;must at end of row
		jne	prepare_scroll_rf_err	;else exit

		;
		;	Condition OK then set up screen
		;	
		call	clean_screen_rf
		ret

prepare_scroll_rf_err:
;
;* 28 Aug 1991 correct bug in clear screen for 1-2-3 2.2/Thai bitmap drivers
;* 19 Sep 1991 remove code; not neccessary to used it
;
;		assume	ds:bios_data
;		cmp	al,0		;blank ?
;		jne	sc_ok
;		cmp	bh,7		;normal attr ?
;		jne	sc_ok
;		cmp	cx,0		;from top ?
;		jne	sc_ok
;		cmp	dx,184fh	;to bottom ?
;		jne	sc_ok
;		cmp	crt_mode,10h	;EGA mode ?
;		je	sc_clear
;		cmp	crt_mode,11h	;MCGA mode ?
;		je	sc_clear
;		cmp	crt_mode,12h	;VGA mode ?
;		jne	sc_ok
;
;sc_clear:	mov	[bp].p_bh,0	;correct attribute

sc_ok:		jmp	video_ret

prepare_scroll_rf	endp


subttl		setup_scroll_rf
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
setup_scroll_rf	proc	near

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

setup_scroll_rf	endp


subttl		scroll_up_rf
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
scroll_up_rf	proc	near

		assume	ds:bios_data
		call	prepare_scroll_rf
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
		call	setup_scroll_rf		;MUST BE CALL BOTH UP AND DOWN
		jz	scroll_up_rf_2		;SKIP TO BLANK FIELD

		;
		;	DO SCROLL UP
		;
		add	si,ax			;FROM OFFSET
		sub	dh,[bp].p_al		;# ROW TO BE MOVE

scroll_up_rf_1:	;
		;	ROW MOVE UP LOOP
		;
		call	move_row_rf		;MOVE ONE ROW UP
		add	si,bx			;NEXT ROW
		add	di,bx			;POINT TO NEXT LINE IN BOX
		dec	dh			;COUNT OF LINE TO MOVE
		jnz	scroll_up_rf_1		;ROW LOOP

		;
		;	CLEAR BLANK LINE
		;
		mov	dh,[bp].p_al		;# OF LINE TO SCROLL
		jmp	scroll_up_rf_3		;GOTO TO CLEAR BLANK LINE

page
scroll_up_rf_2:	;
		;	CLEAR ENTIRE WINDOW
		;
		jmp	scroll_up_rf_3

scroll_up_rf_3:	;
		;	DO CLEAR WINDOW
		;
		mov	al,SPACE		;CLEAR WITH BLANK
		mov	ah,[bp].p_bh		;LOAD CLEAR ATTRIBUTE

scroll_up_rf_4:	;
		;	ROW CLEAR LOOP
		;
		call	clear_row_rf		;CLEAR ONE ROW
		add	di,bx			;POINT TO NEXT LINE
		dec	dh			;COUNTER TO LINE TO SCROLL
		jnz	scroll_up_rf_4		;CLEAR LOOP

		;
		;	EXIT FROM SCROLL UP
		;
		call	show_cursor_rf
		ret

scroll_up_rf	endp


subttl		scroll_down_rf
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
scroll_down_rf	proc	near

		assume	ds:bios_data
		call	prepare_scroll_rf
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
		call	setup_scroll_rf		;MUST BE CALL BOTH UP AND DOWN
		jz	scroll_down_rf_2	;SKIP TO BLANK FIELD

		;
		;	DO SCROLL DOWN
		;
		sub	si,ax			;FROM OFFSET
		sub	dh,[bp].p_al		;# ROW TO BE MOVE

scroll_down_rf_1:;
		;	ROW MOVE DOWN LOOP
		;
		call	move_row_rf		;MOVE ONE ROW DOWN
		sub	si,bx			;NEXT ROW
		sub	di,bx			;POINT TO NEXT LINE IN BOX
		dec	dh			;COUNT OF LINE TO MOVE
		jnz	scroll_down_rf_1	;ROW LOOP

		;
		;	CLEAR BLANK LINE
		;
		mov	dh,[bp].p_al		;# OF LINE TO SCROLL
		jmp	scroll_down_rf_3	;GOTO TO CLEAR BLANK LINE

page
scroll_down_rf_2:
		;	CLEAR ENTIRE WINDOW
		;
		jmp	scroll_down_rf_3

scroll_down_rf_3:
		;	DO CLEAR WINDOW
		;
		mov	al,SPACE		;CLEAR WITH BLANK
		mov	ah,[bp].p_bh		;LOAD CLEAR ATTRIBUTE

scroll_down_rf_4:
		;	ROW CLEAR LOOP
		;
		call	clear_row_rf		;CLEAR ONE ROW
		sub	di,bx			;POINT TO NEXT LINE
		dec	dh			;COUNTER TO LINE TO SCROLL
		jnz	scroll_down_rf_4	;CLEAR LOOP

		;
		;	EXIT FROM SCROLL DOWN
		;
		call	show_cursor_rf
		ret

scroll_down_rf	endp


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
write_tty_rf	proc	near

		assume	ds:bios_data
		mov	bh,active_page		;Get current page
		mov	si,bx
		mov	cl,8
		shr	si,cl
		shl	si,1
		mov	dx,cursor_posn[si]	;Get current cursor

write_tty_rf_1:
		cmp	al,CR
		jbe	write_tty_rf_9

write_tty_rf_2:	;
		;	Write noraml character
		;
		mov	ah,10			;Write c current function
		mov	cx,1			;Only one char
		int	10h			;Write begin

		inc	dl			;Next position			
		cmp	dl,byte ptr crt_cols
		jnz	write_tty_rf_8

		xor	dl,dl
		cmp	dh,rows
		jnz	write_tty_rf_7

write_tty_rf_3:	;
		;	Must scroll screen up
		;
		mov	ah,2			;Set cursor function
		int	10h
		mov	ah,8			;Read attribute at
		int	10h			;current cursor

write_tty_rf_5:
		mov	bh,ah			;Fill attribute
		mov	ax,601h 		;Scroll up 1 row
		xor	cx,cx			;Top left
		mov	dh,rows			;Bottom right
		mov	dl,byte ptr crt_cols
		dec	dl
		int	10h
		ret

write_tty_rf_7:	inc	dh			;Next row
write_tty_rf_8:	mov	ah,2			;Set cursor function
		int	10h
		ret

write_tty_rf_9:	;
		;	Write Control Character
		;
		jz	write_tty_rf_10
		cmp	al,LF
		jz	write_tty_rf_11
		cmp	al,BEL
		jz	write_tty_rf_12
		cmp	al,BS
		jnz	write_tty_rf_2
		or	dl,dl
		jz	write_tty_rf_8
		dec	dx
		jmp	write_tty_rf_8

write_tty_rf_10:
		xor	dl,dl
		jmp	write_tty_rf_8

write_tty_rf_11:
		cmp	dh,rows
		jnz	write_tty_rf_7
		jmp	write_tty_rf_3

write_tty_rf_12:
		call	beep
		ret

write_tty_rf	endp

code		ends
end

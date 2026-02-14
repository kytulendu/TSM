;======================================================================
;  NV.ASM -- The Note Viewer
;  9/01/1991 modify from TED :- The Tiny EDitor
;  PC Magazine * Tom Kihlken * tktktk
;----------------------------------------------------------------------
cseg		segment
		assume	cs:cseg, ds:nothing, es:nothing
		org	100h		;Beginning for .COM programs
start:
		jmp	begin

;-----------------------------------------------------------------------
; Local data area
;-----------------------------------------------------------------------
TRUE		EQU	1
FALSE		EQU	0

TAB		EQU	9
CR		EQU	13
LF		EQU	10
FF		EQU	12
EOF		EQU	1AH
ESCAPE		EQU	1BH
SPACE		EQU	20H

BOTTOM_KEY	=	4FH		;END/1 KEY
TOP_KEY		=	47H		;HOME/7 KEY
PGUP_KEY	=	49H		;PGUP/9 KEY
PGDN_KEY	=	51H		;PGDN/3 KEY

ROWS		EQU	23		;text 23 row, status 2 row
COLUMNS		EQU	79

copyright	db	'NV : Note Viewer '
		db	'1.0 January 1991  Copyright (c) 1989,1991 ThaiSoft Co., Ltd.',0

file_too_big	db	"File too big$"
read_err_mess	db	"Read file error$"
open_err_mess	db	"Open file error$"
memory_error	db	"Not enough memory$"
tsm_not_found	db	"Please run TSM before use this programs$"
read_file	db	'TSMUSR.DOC',0

top_line_string	db	" คำแนะนำการใช้งาน TSM 1.30                    "
		db	"                ThaiSoft Co., Ltd.",0
prompt_string	db	" กดแป้นพิมพ์ <ESC> = เลิกการทำงาน,"
		db	" <Page Up> หรือ <Page Down> = ดูหน้าถัดไป "
		db	"           ",0
display_flag	db	TRUE
last_page	db	FALSE
normal		db	07H		
inverse		db	16H		;default for color, else = inverse
save_crt	db	00H		;0 = if not yet init tsm video mode
EVEN
save_psp	dw	0
file_seg	dw	0
top_of_screen	dw	0
cursor		dw	0
last_char	dw	0

;-----------------------------------------------------------------------
; We start by initialize the display, then allocate memory for the file
; and paste segments.  Parse the command line for a filename, if one was
; input, read in the file.  Finally set the INT 23 and 24 vectors.
;-----------------------------------------------------------------------
begin:
		assume	ds:nothing, es:nothing
		mov	ax,es
		mov	[save_psp],ax

		mov	ax,cs
		mov	bx,offset [new_stack]
		cli
		mov	ss,ax
		mov	sp,bx		;Move the stack downward
		sti
		
		add	bx,15
		mov	cl,4		;Convert program size to
		shr	bx,cl		; paragraphs
		mov	ax,cs
		add	bx,ax		;Make end segment
		mov	ax,es		;Sub with PSP
		sub	bx,ax

		mov	ah,4ah		;Deallocate unused memory
		int	21h

		mov	bx,1000h	;Request 64K for file segment
		mov	ah,48h
		int	21h
		jnc	open_file	;If enough memory, continue

		;
		;	Not enough memory
		;
		mov	dx,offset [memory_error]
		jmp	err_exit

open_file:
		mov	[file_seg],ax	;for next used
		push	cs
		pop	ds
		mov	dx,offset [read_file]
		mov	ax,3d00h	;Setup to open file
		int	21h
		jnc	file_opened 	;If we can't open, just exit

		mov	dx,offset [open_err_mess]
		jmp	err_exit

file_opened:
		assume	ds:nothing
		mov	ds,[file_seg]
		mov	bx,ax		;Get the handle into BX
		xor	dx,dx		;Point to file buffer
		mov	ah,3fh		;Read service
		mov	cx,0fffeh	;Read almost 64K bytes
		int	21h
		mov	di,ax		;Number of bytes read in
		jnc	look_for_eof	;If no error, take jump

		mov	dx,offset [read_err_mess]
		jmp	err_exit

look_for_eof:
		cmp	byte ptr [di-1],EOF ;Was last char an EOF mark?
		jne	no_eof		;If not, everything is OK
		dec	di		;Backup to last character
no_eof:
		mov	[last_char],di	;Save the file size
		cmp	cx,ax		;Did the buffer fill?
		jne	close_file

		mov	dx,offset [file_too_big]
		jmp	err_exit

close_file:
		mov	ah,3eh
		int	21h		;Close the file

start_page:
		assume	ds:nothing, es:nothing
		call	setup_tsm

		mov	es,[file_seg]
		mov	ds,[file_seg]
		call	redo_prompt	;Draw the prompt line
		call	display_screen

;-----------------------------------------------------------------------
; Here's the main loop.  It updates the screen, then reads a keystroke.
;-----------------------------------------------------------------------
read_a_key:
		xor	ah,ah		;Read the next key
		int	16h
		or	al,al		;Is this an extended code?
		jz	check_top

		cmp	al,ESCAPE	;Was it the escape key?
		jne	check_blank
		call	exit_to_dos
check_blank:
		cmp	al,SPACE	;Was it the space key?
		jne	check_top
		call	pgdn		;Do page dowwn
		jmp	update_screen
check_top:
		cmp	ah,TOP_KEY	;Is it control PgUp?
		jne	check_bottom
		call	top
		jmp	update_screen
check_bottom:
		cmp	ah,BOTTOM_KEY	;Is it control PgDn?
		jne	check_pgup
		call	bottom
		jmp	update_screen
check_pgup:
		cmp	ah,PGUP_KEY
		jne	check_pgdn
		call	pgup
		jmp	update_screen
check_pgdn:
		cmp	ah,PGDN_KEY
		jne	check_bad
		call	pgdn
		jmp	update_screen
check_bad:
;		call	bad_key
		jmp	read_a_key

update_screen:
		cmp	[display_flag],TRUE
		jne	read_a_key

		call	display_screen	;Redraw the screen
		mov	[display_flag],FALSE
		jmp	read_a_key

;-----------------------------------------------------------------------
; This moves the cursor to the top of the file.
;-----------------------------------------------------------------------
top		proc	near
		mov	si,[top_of_screen]
		or	si,si		;Alreadt at top
		jz	top_x

		xor	ax,ax		;Get a zero into AX
		mov	[cursor],ax	;Cursor to start of file
		mov	[top_of_screen],ax
		mov	[display_flag],TRUE
		mov	[last_page],FALSE
top_x:		ret
top		endp

;-----------------------------------------------------------------------
; This moves the cursor to the bottom of the file
;-----------------------------------------------------------------------
bottom		proc	near
		call	top
bot_loop:
		cmp	[last_page],TRUE
		je	bot_x

		call	pgdn
		jmp	bot_loop
bot_x:
		mov	[display_flag],TRUE
		ret
bottom		endp


;-----------------------------------------------------------------------
; This moves the cursor up one row.  If the cursor is at the first row,
; the screen is scrolled down.
;-----------------------------------------------------------------------
up		proc	near
		mov	si,[cursor]
		or	si,si		;At start of file?
		jz	up_x		;If at top, then do nothing

		call	find_previous	;Find the preceeding line
		mov	[cursor],si	;This is the new cursor
up_x:		ret
up		endp

;-----------------------------------------------------------------------
; This moves the cursor down one row.  When the last row is reached,
; the screen is shifted up one row.
;-----------------------------------------------------------------------
down		proc	near
		mov	si,[cursor]	;Get position in file
		cmp	si,[last_char]	;Get cursor offset
		je	down_last

		call	find_next	;Find the offset of next line
		jnc	down_x		;If not end of file
down_last:
		mov	[last_page],TRUE
down_x:
		mov	[cursor],si	;This is the new cursor
		ret

down		endp

;-----------------------------------------------------------------------
; These two routines move the screen one page at a time by calling the
; UP and DOWN procedures.
;-----------------------------------------------------------------------
pgdn		proc	near
		mov	[display_flag],FALSE
		mov	[last_page],FALSE
		mov	si,[top_of_screen]
		mov	[cursor],si
		mov	cx,ROWS
pgdn_loop:
		push	cx
		call	down		;Move the cursor down
		pop	cx
		loop	pgdn_loop	;Loop for one page length

		cmp	[last_page],TRUE;Already in last page ?
		je	pgdn_x

		mov	si,[cursor]
		mov	[top_of_screen],si
		mov	[display_flag],TRUE
pgdn_x:		ret
pgdn		endp

pgup		proc	near
		mov	[display_flag],FALSE
		mov	si,[top_of_screen]
		or	si,si		;TOP File ?
		je	pgup_x
		
		mov	[cursor],si
		mov	cx,ROWS
pgup_loop:
		push	cx
		call	up		;Move the cursor down
		pop	cx
		loop	pgup_loop	;Loop for one page length

		mov	si,[cursor]
		mov	[top_of_screen],si
		mov	[display_flag],TRUE
pgup_x:		ret
pgup		endp


;-----------------------------------------------------------------------
; This moves the cursor to the row/column in DX.
;-----------------------------------------------------------------------
set_cursor	proc	near
		xor	bh,bh		;Were using page zero
		mov	ah,2		;BIOS set cursor function
		int	10h
		ret
set_cursor	endp

;-----------------------------------------------------------------------
; This subroutine displays a character by writing directly
; to the screen buffer.  To avoid screen noise (snow) on the color
; card, the horizontal retrace has to be monitored.
;-----------------------------------------------------------------------
write_inverse	proc	near
		assume	ds:nothing, es:nothing
		mov	bl,[inverse]	;Attribute for inverse video
		jmp	write_screen
write_normal:
		mov	bl,[normal]	;Attribute for normal video
write_screen:
		push	ax
		push	cx

		push	ax
		call	set_cursor
		pop	ax

		mov	ah,9		;Write BIOS + ATTR
		mov	cx,1		;Count
		int	10h

		pop	cx
		pop	ax

		;
		;	Check for increment next column
		;
		mov	ah,83H		;AL = character to check
		int	10h
		or	ah,ah
		jz	write_x		;jump if vowel

		inc	dl
		
write_x:	ret
write_inverse	endp

;-----------------------------------------------------------------------
; This erases from the location in DX to the right edge of the screen
;-----------------------------------------------------------------------
erase_eol	proc	near
		mov	cx,COLUMNS+1	;Get screen size
		sub	cl,dl		;Subtract current position
		jcxz	no_clear
		
		call	set_cursor
		mov	al,SPACE	;Write blanks to erase
		mov	ah,9		;Write BIOS + ATTR
		mov	bl,[normal]	;Attribute for normal video
		int	10h

no_clear:	ret
erase_eol	endp

;-----------------------------------------------------------------------
; This displays the function key prompt and insert mode state
;-----------------------------------------------------------------------
show_line	proc	near
		assume	ds:nothing, es:nothing

show_line_loop:
		lodsb
		or	al,al		;Last letter in word?
		jz	show_x
		call	write_inverse	;Display the letter
		jmp	show_line_loop

show_x:		ret
show_line	endp


redo_prompt	proc	near
		assume	ds:nothing, es:nothing
		push	ds
		push	cs
		pop	ds
		assume	ds:cseg

		xor	dx,dx		;Top of screen
		mov	si,offset [top_line_string]
		call	show_line

		xor	dx,dx		;Bottom
		mov	dh,24		;Put prompt at last row
		mov	si,offset [prompt_string]
		call	show_line

		pop	ds
		ret
redo_prompt	endp

;-----------------------------------------------------------------------
; This displays the file buffer on the screen.
;-----------------------------------------------------------------------
display_screen	proc	near
		assume	ds:nothing, es:nothing
		mov	si,[top_of_screen];Point to first char on screen
		xor	dx,dx		;Start at first row
		mov	dh,1
		mov	cx,ROWS
next_row:
		push	cx
		push	dx
		push	si

		call	display_line	;Display a line

		pop	si
		pop	dx
		pop	cx
		
		inc	dh		;Move to the next row
		dec	cx		;At end of screen yet?
		jz	next_x

		call	find_next
		jmp	next_row
next_x:
		ret
display_screen	endp

;-----------------------------------------------------------------------
; This subroutine displays a single line to the screen. DH holds the 
; row number, SI has the offset into the file buffer. Tabs are expanded.
; Adjustment is made for side shift.
;-----------------------------------------------------------------------
display_line	proc	near
		xor	dl,dl		;Start at column zero
		mov	cx,dx		;Use CL to count the columns
next_char:
		cmp	si,[last_char]	;At end of file?
		jae	line_done

		lodsb			;Get next character

		cmp	al,FF		;Is it form feed
		je	next_char	;Don't display it

		cmp	al,CR		;Is it a carriage return?
		je	line_done	;Quit when a CR is found

		cmp	al,LF		;Is it a carriage return?
		je	line_done	;Quit when a CR is found

		cmp	al,TAB		;Is this a Tab character
		je	expand_tab	;If yes, expand to spaces

		call	write_normal	;Put character onto screen

tab_done:
		cmp	dl,COLUMNS	;At right edge of screen?
		jbe	next_char
		jmp	display_line_x

expand_tab:
		mov	al,SPACE	;Convert Tabs to spaces
		call	write_normal
		test	dl,00000111b	;At even multiple of eight?
		jnz	expand_tab	;If not keep adding spaces
		jmp	tab_done
line_done:
		call	erase_eol	;Erase the rest of the line

display_line_x:	ret
display_line	endp

;-----------------------------------------------------------------------
; This subroutine skips past the CR and LF at SI.  SI returns new offset
;-----------------------------------------------------------------------
skip_cr_lf	proc	near
		cmp	si,[last_char]	;At last char in the file?
		jae	no_skip		;If yes, dont skip anything
		cmp	byte ptr [si],CR;Is first character a CR?
		jne	no_skip
		inc	si		;Look at next character
		cmp	si,[last_char]	;Is it at the end of file?
		jae	no_skip		;If yes, dont skip anymore
		cmp	byte ptr [si],LF;Is next character a line feed?
		jne	no_skip		;Skip any line feeds also
		inc	si
no_skip:
		ret
skip_cr_lf	endp

;-----------------------------------------------------------------------
; This subroutine finds the beginning of the previous line.
;-----------------------------------------------------------------------
find_previous	proc	near
		push	[cursor]	;Save the cursor location
		call	find_cr		;Find start of this line
		mov	[cursor],si	;Save the new cursor
		call	find_start	;Find the start of this line
		pop	[cursor]	;Get back starting cursor
		ret
find_previous	endp

;-----------------------------------------------------------------------
; This searches for the previous carriage return.  Search starts at SI.
;-----------------------------------------------------------------------
find_cr		proc	near
		push	cx
		mov	al,CR		;Look for a carriage return
		mov	di,si
		mov	cx,si
		jcxz	at_beginning
		dec	di
		std			;Search backwards
		repne	scasb		;Scan for the character
		cld			;Restore direction flag
		inc	di
		mov	si,di
at_beginning:
		pop	cx
		ret
find_cr		endp

;-----------------------------------------------------------------------
; This subroutine computes the location of the start of current line.
; Returns SI pointing to the first character of the current line.
;-----------------------------------------------------------------------
find_start	proc	near
		mov	si,[cursor]	;Get the current cursor
		or	si,si		;At start of the file?
		jz	at_start	;If yes, were done
		call	find_cr		;Find the 
		call	skip_cr_lf
at_start:
		ret
find_start	endp

;-----------------------------------------------------------------------
; This finds the offset of the start of the next line.  The search is 
; started at location ES:SI.  On return CF=1 of no CR was found.
;-----------------------------------------------------------------------
find_next	proc	near
		push	cx
		call	find_eol	;Find the end of this line
		jc	at_next		;If at end of file, return
		call	skip_cr_lf	;Skip past CR and LF
		clc			;Indicate end of line found
at_next:                  
		pop	cx
		ret
find_next	endp

;-----------------------------------------------------------------------
; This searches for the next carriage return in the file.  The search
; starts at the offset in register SI.
;-----------------------------------------------------------------------
find_eol	proc	near
		mov	al,CR		;Look for a carriage return
		mov	cx,[last_char]	;Last letter in the file
		sub	cx,si		;Count for the search
		mov	di,si
		jcxz	at_end		;If nothing to search, return
		repne	scasb		;Scan for the character
		mov	si,di		;Return the location of the CR
		jcxz	at_end		;If not found, return
		dec	si
		clc			;Indicate the CR was found
		ret
at_end:
		stc			;Indicate CR was not found
		ret
find_eol	endp

;-----------------------------------------------------------------------
; Setup and check for TSM in memory
;-----------------------------------------------------------------------
setup_tsm	proc	near
		assume	ds:nothing
		mov	ah,0E7H		;TSM mux num.
		mov	al,000H		;_S_GET_INSTALLED_STATE
		mov	bh,000H		;_SYS_CHANNEL_NUM
		int	2Fh		; Return AL = 0FFh if installed

		cmp	al,0ffh		;set return flag.
		je	setup_tsm_1	;jump if ok

		mov	dx, offset tsm_not_found
		jmp	err_exit

setup_tsm_1:	;
		;	Check color or monochrome
		;
		mov	ah,0Fh		;Get video mode
		int	10h

		mov	[save_crt],al	;recall later
		cmp	al,07h		;Is monochrome
		jne	setup_tsm_2	;No
		
		;
		;	Set monochrome attribute
		;
		mov	[inverse],70h

setup_tsm_2:	;
		;	Set Thai mode
		;
		mov	dl,al		;select mode
	       	mov	ah,0E7H		;_TSM_MUX_NUM  
		mov	al,01H		;_V_VIDEO_HANDLE 
		mov	bh,01H		;_TVM_CHANNEL_NUM 
		mov	bl,01H		;_SET_VIDEO_HANDLE 
		mov	dh,03H		;select handle 
		mov	cx,00H		;mode option
		int	2FH

		mov	al,[save_crt]
		mov	ah,00H		;Set mode
		int	10H

		mov	ah,01h		;Turn off cursor
		mov	cx,2000h
		int	10H

		ret

setup_tsm	endp

;-----------------------------------------------------------------------
; This prompts for a verify keystroke then exits without saving the file
;-----------------------------------------------------------------------
exit_to_dos	proc	near
		assume	ds:nothing
		mov	al,[save_crt]
		mov	ah,00H		;Set mode
		int	10H

		mov	ax,4c00h
		int	21h

exit_to_dos	endp

err_exit	proc	near
		push	cs
		pop	ds
		mov	ah,9		;Write the error message
		int	21h		;DOS display service
		mov	ax,4C00h
		int	21h		;Terminate
err_exit	endp


;-----------------------------------------------------------------------
even
new_stack	equ	$ + 500h
cseg		ends
;-----------------------------------------------------------------------
end		start

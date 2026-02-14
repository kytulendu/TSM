PAGE	55,132
TITLE	TERMTH - dBASE III IBM PC Terminal OS (TOS) Interface 
SUBTTL	TERMTH - Main Code
;
;=======================================================================;
;				CHANGE LOG				;
;	$Log:	termpc.asm,v $
; Revision 2.12  85/11/15  08:32:17  jsg
; 	dev	skip unnecessary border color changes
; 
; Revision 2.11  85/10/24  14:58:05  jsg
; 	3169	change conout() to skip scroll check on output of bell char
; 
; Revision 2.10  85/10/07  22:19:20  jebl
; 	????   Fix  erabox() so that first row and last row can be equal.
; 
; Revision 2.9  85/10/04  09:42:54  paulca
; Remove definitions and variables already
; existing in TERMEURO.ASM
; 
; Revision 2.8  85/08/20  17:07:43  jsg
; 	dev	HIC  chg seg DATA to seg DGROUP
; 
; Revision 2.7  85/08/15  23:14:47  jebl
; 	PTR 2193  Fix B/W cursor shape.
; 
; Revision 2.6  85/08/12  22:48:47  jebl
; ;	dev	See NOTE 1 below.
; 
;
; Revision 2.5  85/07/07  23:48:27  jebl
; 	dev	Finally, curon value is fetched in xcinit and used to
; 		restore cursor after it is turned off.
; 
; Revision 2.4  85/07/07  22:52:03  jebl
; 	dev	Change "curon" back to block because B/W and color have
; 		different code. curon = 607 for color; = 0c0b for B/W
; 		and it may be different for Herc. EGA, etc.
; 
; Revision 2.3  85/07/07  22:21:00  jebl
; 	dev	Change cursor from block to underline (curon = 607h)
; 
; Revision 2.2  85/06/13  09:35:38  nelson
; 	dev	took out LSTOUT LISTER PRTCOL PRTROW and transfer them to iout.c
; 
; Revision 2.1  85/06/12  21:59:02  jsg
; 	dev	fix erabox() to erase box
; 		add scursor(), region(), setscrl(), swcolor(),
; 		schilit(), numlock()
; 
; Revision 2.0  85/06/03  22:21:51  dbase
; 		Initial version under RCS
; 
; NOTE 1: Changes made by mdt on 85/08/05  12:00:00
;
;		Seperated code and data into different segments.
;
;		Added code to read break state ( in xcinit ) save,
;		set to OFF while dbase is running and then restore
;		on exit.
;
;		Made calls to european translate routines unconditional
;
;		Fix bug with BAKUP. Backing to 0,0 will now leave the
;		cursor at 0,0.
;
;		Remove equs and macros to work with new DOS.MAC
;=======================================================================;
;	05/14/85 1258	jsg	reinitialize color if re-entry		;
;	05/08/85 1237	jsg	remove code for old fix to /W problem	;
;	05/06/85	pc	Add UK English, move European table	;
;				includes into termeuro.inc		;
;	04/10/85	pc	Add European support			;
;				Add Swedish and Spanish support		;
;	04/03/85	jsg	change routine entry/exit		;
;				change prtline to word			;
;				change cursor left comment for scceos()	;
;				added routine to ignore CTRL-C		;
;	03/22/85	jsg	support /W in SCOLOR			;
;	02/21/85 1073	rjd	Correct scrolling problem in SCRUP().	;
;	02/01/85	jsg	handle border intensity properly	;
;	01/31/85	jsg	reset colors on monitor swap		;
;	01/29/85	jsg	creation of IBM PC term module		;
;	01/18/85	jsg	remove fastmsg()			;
;				change getcolor() to gcolor()		;
;	01/16/85	jsg	changed cinit() to xcinit()		;
;				changed sconoff() to cswitch()		;
;	01/08/85	jsg	creation of skeleton term module	;
;									;
;=======================================================================;

INCLUDE DOS.MAC
;
; The following defines which language to assemble for
;
;


BS	equ	08H		; Backspace
CR	equ	0DH		; Carriage return
LF	equ	0AH		; Line feed
FF	equ	0CH		; Form feed
ESC	equ	27		; Escape character

MSDOS	equ	21H		; Generic DOS calls
VIDEO	equ	10H		; IBM CRT Output interrupt
KBDIO	equ	16H		; IBM Keyboard Input interrupt
;
;
; The following are mask definitions for the character
; attributes of the collation table and define whether
; a character appears in either TWO1TAB or ONE2TAB
;
;
STDCLR	 equ	0001H		; Default standard attribute  ***
ENHCLR	 equ	0201H		; Default enhanced attribute  ***
GLBCLR	 equ	0000H		; Default global attribute    ***
CLRINTEN equ	0100H		; High intensity	      ***		

CUROFF	 equ	0F00H		; Cursor off
LOWR	 equ	184FH		; Lower right address;

				; IN CONFIGDB.C !!!!
	PAGE

;=======================================================================;
; Lines ending with *** are to be set appropriately for the hardware.	;
; Color prefernece: standard color - white; enhanced color -		;
; reverse white; and background/border - black.  BOTTOM line is last	;
; positionable line +1. I.E. on a 25 line screen, lines are 0 to 24,	;
; BOTTOM should be set to 25.						;
;=======================================================================;


;
;	Data Area
;

	DSEG

curon	 dw	0		; Cursor on mode 
color	 dw	STDCLR		; Current attribute
colorstd dw	STDCLR		; Standard attribute
colorenh dw	ENHCLR		; Enhanced attribute
colorglb dw	GLBCLR		; Global attribute

crtaddr	 dw	0		; Video RAM address
curpos	 dw	0		; Cursor position
bottom	 db	25		; Bottom line  ***

upleft	 dw	0		; upper left corner (row,col)
lowright dw	LOWR		; Lower right corner (25,79)

active	 db	0		; Active screen
brstate	 db	0		; Original system break state
arrows	 db	'A'-40H		; Home
	 db	'E'-40H		;  ^
	 db	'R'-40H		; PgUp
	 db	0
	 db	'S'-40H		;  <-
	 db	0
	 db	'D'-40H		;  ->
	 db	0
	 db	'F'-40H		;  End
	 db	'X'-40H		;  v
	 db	'C'-40H		; PgDn
	 db	'V'-40H		; Ins
	 db	'G'-40H		; Del
	 db	'Z'-40H		; ^<-
	 db	'B'-40H		; ^->
	 db	'W'-40H		; ^End
	 db	1EH		; ^PgDn
	 db	1DH		; ^Home
	 db	1FH		; ^PgUp

	ENDDS

;
;	Program Segment
;

	TPSEG

extrn	xlatip:near, xlatop:near


;=======================================================================;
;									;
;	Identification: XCINIT						;
;									;
;	Description:	Initializes CRT attributes and returns		;
;			color/mono setting.				;
;									;
;	Syntax:		flgcolor = xcinit()				;
;				Returns TRUE for Color CRTs		;
;					FALSE for Mono CRTs		;
;									;
;	Cursor left:	Don't care					;
;									;
;=======================================================================;

	Fentry	XCINIT
	push	ds
	mov	ax,seg irout
	mov	ds,ax
	mov	dx,offset irout
	mov	ah,25H
	mov	al,23H
	int	MSDOS		; Set INT 23H vector to IROUT
	pop	ds

;	Now read current break state and strore, then set break off

	mov	ah,33h		;Read break state
	mov	al,0		
	int 	MSDOS
	mov	[brstate],dl	;Save current break state - restore on exit
	mov	ah,33h
	mov	al,1		;Set break state
	mov	dl,0		;off
	int	MSDOS
 
	mov	ah,3
	mov	bh,[active]
	int	VIDEO
	mov	[curpos],dx
	mov	ah,15
	int	VIDEO
	mov	bx,0B000H	;BW CRT
	mov	cx,0c0dh	; cursor for B/W
	cmp	al,7		; BW?
	jz	cinit1
	mov	bx,0B800H	;COLOR CRT
	mov	cx,0607h	; cursor for color CRT
cinit1:
	mov	[curon],cx	; Save cursor shape mode
	cmp	bx,[crtaddr]	; test if different
	jz	cinit4		; jump if same, no color change
	cmp	bh,0B8h		; Color now?
	jz	cinit2		; Jump if true
	mov	ax,STDCLR
	mov	cx,ENHCLR	; Load standard mono colors
	mov	dx,GLBCLR
	jmp	short cinit3
cinit2:
	mov	ax,0007H
	mov	cx,0070H	; Load standard color colors
	xor	dx,dx
cinit3:
	mov	[color],ax
	mov	[colorstd],ax
	mov	[colorenh],cx
	mov	[colorglb],dx
	mov	[crtaddr],bx
cinit4:
	xor	ax,ax		; assume B/W
	cmp	bh,0B8h		; Color?
	jne	cinit5		; jump if B/W
	mov	ax,[colorglb]
	call	setbrd		; turn on border
	mov	ax,1		; set True = color
cinit5:
	Fexit	XCINIT
;
;	Control Break Interrupt Handler
;

IROUT	Proc	Far
	clc			; Clear carry to ignore CTRL-C
	ret
IROUT	Endp

;=======================================================================;
;									;
;	Identification: CEXIT						;
;									;
;	Description:	Deinitializes CRT before dBASE III exits.	;
;									;
;	Syntax:		cexit()						;
;									;
;	Cursor left:	Don't care					;
;									;
;=======================================================================;

	Fentry	CEXIT

;	Restore original break state

	mov	ah,33h		; Set break state
	mov	al,1
	mov	dl,[brstate]
	int	MSDOS

	Fexit	CEXIT

;=======================================================================;
;									;
;	Identification: CONTST						;
;									;
;	Description:	Returns keyboard status.			;
;			If status test is a destructive read, any	;
;			character found must be buffered for input	;
;			by conin().					;
;									;
;	Syntax:		status = contst()				;
;				Returns FALSE if no character waiting	;
;					TRUE if character waiting	;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	CONTST
	mov	ah,1			; Get keyboard status
	int	KBDIO
	mov	ax,1			; Function = TRUE
	jnz	contst1
	xor	ax,ax			; Return FALSE

contst1:
	Fexit	CONTST	

;=======================================================================;
;									;
;	Identification: CONIN						;
;									;
;	Description:	Input character from keyboard.			;
;			Returns a character if one is available or	;
;			waits until one is available.  Special keys	;
;			should be translated by the following table	;
;			where ever possible.  Only keys with labels	;
;			similiar to those defined below may be		;
;			substituted.					;
;									;
;				Function      Returns	IBM Key		;
;				========      =======	=======		;
;				Left Arrow	^S	Left Arrow	;
;				Right Arrow	^D	Right Arrow	;
;				Up Arrow	^E	Up Arrow	;
;				Down Arrow	^X	Down Arrow	;
;				Back Word	^A	Home		;
;				Forward Word	^F	End		;
;				Page Up		^R	PgUp		;
;				Page Down	^C	PgDp		;
;				Insert		^V	Ins		;
;				Insert Line	^N			;
;				Delete		^G	Del		;
;				Delete Word	^T			;
;				Delete Line	^Y			;
;				Backspace	RUB			;
;				Abort		ESC	Esc		;
;				Pan Left 	^Z	^Left Arrow	;
;				Pan Right	^B	^Right Arrow	;
;				Options		^]	^Home		;
;				Save		^W	^End		;
;				Zoom In		^_	^PgUp		;
;				Zoom Out	^^	^PgDn		;
;				Help		^\			;
;									;
;				Function keys return small negative	;
;				integers.  If a Help key is available,	;
;				then all function keys are considered	;
;				to be programmable.  If no Help key	;
;				is available, the first function key	;
;				should be used as a Help key.		;
;									;
;				Function Key 1	^\ if no Help key	;
;						-1 if Help key		;
;				Function Key 2	-1 if no Help key	;
;						-2 if Help key		;
;				...					;
;									;
;	Syntax:		char = conin()					;
;				Returns character input			;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	CONIN

	mov	ah,0			; Get a char (wait if necessary)
	int	KBDIO
	test	al,al			; Extended char?
	jz	conin2			; Jmp if extended
	cmp	al,8
	jnz	conin1			; Jmp if not big left arrow
	cmp	ah,14
	jnz	conin1			; Jmp if legit CTRL-H
	mov	al,07FH			; Else, alter to RUB
	jmp	short conin3

conin1:
	call	xlatip
	jmp	short conin3			; and exit with it

conin2:
	mov	al,ah
	xor	ah,ah
	cmp	al,59			; < F1 key?
	jc	conin1
	je	coninf1				
	cmp	al,69			; > F10 key?
	jnc	conin2a
	sub	ax,59			; Return -1 to -9 for function keys
	neg	ax			; Make it negative
	jmp	conin3a

coninf1:
	mov	ax,1CH			; Return ^\ for F1
	jmp	conin3a

conin2a:
	cmp	al,84			; > Del Key?
	jnc	conin2b
	sub	al,71			; Debias key
	jmp	conin2x

conin2b:
	cmp	al,115			; < CTRL <--
	jc	conin1
	cmp	al,120
	jc	conin2c			; Jmp if less than CTRL-Home
	mov	al,18
	jmp	conin2x

conin2c:
	sub	al,115-13		; Debias key, add table offset

conin2x:
	mov	si,ax
	mov	al,[si+arrows]	; Substitute character

conin3:
	xor	ah,ah

conin3a:
	Fexit	CONIN

;=======================================================================;
;									;
;	Identification: CONOUT						;
;									;
;	Description:	Outputs a single character to the display.	;
;			in the COLOR attribute.  Handles ^G (bell),	;
;			^J (linefeed), and ^M (return).  Handles	;
;			line wrap at column 80.  Handles screen		;
;			scrolling.  Handles blank attribute if not	;
;			done in hardware.  Handles graphics and other	;
;			special characters defined in dbmsxxxx.c module.;
;									;
;	Syntax:		conout(char)					;
;				CHAR - Character to to output		;
;									;
;	Cursor left:	Advanced as required.  Outputting a ^G does	;
;			not affect cursor position.			;
;									;
;=======================================================================;

	Fentry	CONOUT
	mov	ax,[bp+TARG1]		; CHAR

	mov	dx,[curpos]		; Cursor position
	cmp	al,20H			; Jmp if not CTRL-char
	jnc	conout4
	cmp	al,CR			; Carriage return?
	jnz	conout2
	mov	dl,0
	jmp	short conout6

conout2:
	cmp	al,LF			; Line feed?
	jnz	conout3
	inc	dh
	jmp	short conout5

conout3:
	cmp	al,7			; Bell?
	jnz	conout4
	mov	ah,14			; Output character
	int	VIDEO
	jmp	short conout7

conout4:
	call	xlatop			; Translate output character
	push	ax
	mov	ax,[color]
	call	convrt
	mov	bl,ah
	pop	ax
	mov	ah,9			
	mov	bh,[active]
	mov	cx,1
	int	VIDEO
	inc	dl			; Bump cursor
	cmp	dl,80			; Fall off right side?
	jc	conout6			; Jmp if still on screen
	inc	dh			; Else bump row #
	mov	dl,0			; Reset column #

conout5:
	cmp	dh,[bottom]		; Check for bottom of screen
	jb	conout6
	mov	ax,[colorstd]
	call	convrt
	mov	bh,ah
	mov	ax,601H			; OP 6, Scroll 1 line
	mov	cx,[upleft]
	mov	dx,[lowright]
	int	VIDEO
	mov	dx,[lowright]		; Park cursor at bottom left
	xor	dl,dl

conout6:
	mov	[curpos],dx
	mov	bh,[active]
	mov	ah,2
	int	VIDEO

conout7:
	Fexit	CONOUT

;=======================================================================;
;									;
;	Identification: SCURSOR						;
;									;
;	Description:	Turn cursor on or off.                  	;
;									;
;	Syntax:		scursor(flag)					;
;			turn cursor on (flag = true) 			;
;			        or off (flag = false)			;
;	Cursor left:	no change					;
;									;
;=======================================================================;

	Fentry	SCURSOR
	mov	ax,[bp+TARG1]		; flag
	mov	cx,curon		; Turn cursor on?
	or	ax,ax
	jnz	scur1			; jump if cursor is to be turned on
	mov	cx,CUROFF
scur1:
	mov	ah,1			; BIOS set cursor control function.
	int	VIDEO			; set cursor
	Fexit	SCURSOR

;=======================================================================;
;									;
;	Identification: BAKUP						;
;									;
;	Description:	Backup and erase character before cursor	;
;			Must handle backing up to end of previous line. ;
;									;
;	Syntax:		bakup()						;
;									;
;	Cursor left:	Previous character position			;
;									;
;=======================================================================;

	Fentry	BAKUP
	mov	dx,[curpos]
	dec	dl			; Decrement column
	jns	bakok			; Jump if on same line
	mov	dl,79			; Else set to RHE of screen
	dec	dh			; Decrement row
	jns	bakok			; Jump if row >= 0
	mov	dx,0			; Else set row to 0 and col to 0

bakok:
	mov	[curpos],dx		; New cursor position
	mov	bh,[active]
	mov	ah,2
	int	VIDEO			; Position cursor
	mov	ah,10			; Write a blank
	mov	cx,1
	mov	al,' '
	int	VIDEO
	Fexit	BAKUP

;=======================================================================;
;									;
;	Identification: FASTMS1						;
;									;
;	Description:	Transfer a line of data directly to CRT at	;
;			current position in the COLOR attribute.	;
;			Message	will not contain any control		;
;			characters.  Handles line wrap at column 80	;
;			and truncates message if end of screen		;
;			encountered.  Handles blank attribute if	;
;			not done in hardware.  Handles graphics and	;
;			other special characters defined in		;
;			dbmsxxxx.c module.				;
;									;
;	Syntax:		fastms1(message)				;
;				MESSAGE - Pointer to message		;
;					  NULL terminated		;
;									;
;	Cursor left:	End of message					;
;									;
;=======================================================================;

	Fentry	FASTMS1
	push	ds
	mov	ax,[crtaddr]	; CRT base address
	mov	es,ax
	mov	ax,[color]	; Attribute
	call	convrt
	mov	dx,[curpos]	; Cursor location
	ldptr	bx,TARG1		; MESSAGE pointer
	call	fast1
	pop	ds
	Fexit	FASTMS1

;=======================================================================;
;									;
;	Identification: SCFILL						;
;									;
;	Description:	Fills CRT with COUNT characters starting at	;
;			address ROW,COL using the COLOR attribute.	;
;			Character will not be a control character and	;
;			filling must not extend past end of line.	;
;			Must not attempt zero or negative fill counts.	;
;			Handles graphics and other special characters	;
;			defined in dbmsxxxx.c module.			;
;									;
;	Syntax:		scfill(row, col, char, count)			;
;				ROW   - Row to start fill		;
;				COL   - Column to start fill		;
;				CHAR  - Character to display		;
;				COUNT - Number of characters to output	;
;									;
;	Cursor left:	End of filled area				;
;									;
;=======================================================================;

	Fentry	SCFILL
	push	ds

	mov	dh,[bp+TARG1]		; ROW
	mov	dl,[bp+TARG2]		; COL

	mov	al,[bp+TARG3]		; CHAR
	mov	ah,[bp+TARG4]		; COUNT
	or	ah,ah
	jbe	scfill6

	push	ax
	mov	[curpos],dx
	mov	ax,[crtaddr]		; CRT base address
	mov	es,ax
	mov	ah,0
	mov	al,dh			; Row
	mov	cx,160			; Columns/Row
	mul	cl			; Address =  80*ROW + 2*COL
	mov	cl,dl
	add	ax,cx
	add	ax,cx
	mov	di,ax			; Relative address to stuff chars
	mov	ax,es
	jmp	scfill2			; Don't check for VGA

	cmp	ah,0B8H			; Color?
	jnz	scfill2

	push	dx			; If so, wait for horiz. retrace
	mov	dx,3DAH

scfill1:
	in	al,dx			; Get status
	test	al,8			; Low?
	jz	scfill1

	mov	dx,3D8H
	mov	al,25H
	out	dx,al
	pop	dx

scfill2:
	pop	ax
	mov	cl,ah			; Count
	push	dx
	push	ax
	mov	ax,[color]		; Attribute
	call	convrt
	mov	dl,ah
	pop	ax			; AL = character
	call	xlatop			; Translate output character
	mov	ah,dl
	pop	dx

scfill3:
	or	cl,cl
	jz	scfill4
	mov	es:[di],ax
	inc	bx
	inc	di
	inc	di
	inc	dl			; Column
	dec	cl
	cmp	dl,80
	jc	scfill3
	inc	dh
	mov	dl,0

scfill4:
	mov	ax,es
	jmp	scfill5			; Don't check for VGA

	cmp	ah,0B8H			; Color?
	jnz	scfill5
	push	dx
	mov	dx,3D8H			; Turn it back on
	mov	al,2DH
	out	dx,al
	pop	dx

scfill5:
	mov	[curpos],dx
	mov	bh,[active]
	mov	ah,2			; Position cursor
	int	VIDEO

scfill6:
	pop	ds
	Fexit	SCFILL

;=======================================================================;
;									;
;	Identification: SCPOS						;
;									;
;	Description:	Position cursor to specified row and column.	;
;			0,0 is upper left hand corner.			;
;									;
;	Syntax:		scpos(row,col)					;
;				ROW - Row to position to		;
;				COL - Column to position to		;
;									;
;	Cursor left:	Position specified				;
;									;
;=======================================================================;

	Fentry	SCPOS
	mov	dh,[bp+TARG1]		; ROW
	mov	dl,[bp+TARG2]		; COL
	mov	[curpos],dx
	mov	bh,[active]		; Screen #
	mov	ah,2			; Cursor position
	int	VIDEO
	Fexit	SCPOS

;=======================================================================;
;									;
;	Identification: SCRCOL						;
;									;
;	Description:	Returns current CRT column.			;
;			0 is left hand edge.				;
;									;
;	Syntax:		col = scrcol()					;
;				Returns current CRT column		;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	SCRCOL
	xor	ax,ax
	mov	al,byte ptr [curpos]
	Fexit	SCRCOL

;=======================================================================;
;									;
;	Identification: SCRROW						;
;									;
;	Description:	Returns current CRT row.			;
;			0 is top row.					;
;									;
;	Syntax:		row = scrrow()					;
;				Returns current CRT row			;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	SCRROW
	xor	ax,ax
	mov	al,byte ptr [curpos+1]
	Fexit	SCRROW

;=======================================================================;
;									;
;	Identification: ERABOX						;
;									;
;	Description:	Erase a box.  Clears a box to spaces with	;
;			the COLORSTD attribute if practical.		;
;			Must not attempt zero or negative line erases.	;
;									;
;	Syntax:		erabox(rowu, colu, rowl, coll)			;
;				ROWU - Top row in region to scroll	;
;				ROWL - Last row in region		;
;				COLU - Left column in region to scroll	;
;				COLL - Right column in region		;
;									;
;	Cursor left:	Don't care					;
;									;
;=======================================================================;

	Fentry	ERABOX
	mov	ch,[bp+TARG1]		; ROWU
	mov	dh,[bp+TARG3]		; ROWL
	cmp	dh,ch			; Number of lines
	jl	erabox1

	mov	ax,[colorstd]		; STD attribute
	call	convrt
	mov	bh,ah
	mov	ax,700H			; Op 7, scroll down, blank out box
	mov	cl,[bp+TARG2]		; COLU
	mov	dl,[bp+TARG4]		; COLL
	int	VIDEO

erabox1:
	Fexit	ERABOX

;=======================================================================;
;									;
;	Identification: SCCEOL						;
;									;
;	Description:	Erase to END-OF-LINE from cursor position,	;
;			fill with spaces in the COLORSTD attribute	;
;			if practical.					;
;									;
;	Syntax:		scceol()					;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	SCCEOL

	mov	dx,[curpos]
	mov	cx,80
	sub	cl,dl		; Compute # of spaced needed
	mov	ax,[colorstd]
	call	convrt
	mov	bl,ah
	mov	ah,9		; Op 9, write char
	mov	al,' '
	mov	bh,[active]
	int	VIDEO		; Write spaces with same attribute

	Fexit	SCCEOL

;=======================================================================;
;									;
;	Identification: SCCEOS						;
;									;
;	Description:	Erases window to right and below current	;
;			cursor position, fill with spaces in the	;
;			COLORSTD attribute if practical.		;
;									;
;	Syntax:		scceos()					;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	SCCEOS

	mov	ax,[colorstd]
	call	convrt
	mov	bh,ah
	mov	cx,[curpos]	; Upper left
	mov	dx,LOWR
	mov	ax,700H		; Op 7, scroll down, blank entire page
	int	VIDEO

	Fexit	SCCEOS

;=======================================================================;
;									;
;	Identification: SCERASE						;
;									;
;	Description:	Erase screen and home cursor.			;
;									;
;	Syntax:		scerase()					;
;									;
;	Cursor left:	At home (0,0)					;
;									;
;=======================================================================;

	Fentry	SCERASE

	mov	cx,0			; Upper left
	mov	dx,LOWR
	mov	ax,[colorstd]		; Clear attribute
	call	convrt
	mov	bh,ah
	mov	ax,600H			; AH = 6 (scroll) AL = 0 (entire wndow)
	int	VIDEO
	mov	dx,0			; Row,col = 0,0
	mov	[curpos],dx
	mov	bh,[active]		; Screen #
	mov	ah,2			; Cursor position
	int	VIDEO

	Fexit	SCERASE

;=======================================================================;
;									;
;	Identification: REGION						;
;									;
;	Description:	Function that returns TRUE if scroll region	;
;			code is implemented. 				;
;									;
;	Syntax:		status = region()				;
;									;
;			status is TRUE if scrolling regions allowed     ;
;			For IBMPC status is TRUE			;
;	Cursor left:	Don't care					;
;									;
;=======================================================================;

	Fentry	REGION
	mov	ax,1		; return a TRUE
	Fexit	REGION

;=======================================================================;
;									;
;  	Identification: SETSCRL						;
;									;
;	Description:	Set scroll window				;
;									;
;	Syntax:		setscrl(upper,lower)				;
;				UPPER - top row to scroll		;
;				LOWER - bottom row to scroll		;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;
;									;
	Fentry	SETSCRL
	mov	al,[bp+TARG1]		;TOP line
	mov	byte Ptr [upleft+1],al		 
	mov	al,[bp+TARG2]		;BOTTOM line
	mov	byte Ptr [lowright+1],al
	inc	al
	mov	[bottom],al		; Save last line for compare
	Fexit	SETSCRL

;=======================================================================;
;									;
;	Identification: SCDEL						;
;									;
;	Description:	Delete line at current cursor line, scroll	;
;			remainder of screen up one line, new line	;
;			at bottom of screen is filled with spaces	;
;			in the COLORSTD attribute if practical.		;
;									;
;	Syntax:		scdel()						;
;									;
;	Cursor left:	Don't care					;
;									;
;=======================================================================;

	Fentry	SCDEL

	mov	ax,[colorstd]
	call	convrt
	mov	bh,ah
	mov	ax,601H			; Op 6, scroll 1 line
	mov	cx,[curpos]		; Upper left
	mov	dx,LOWR
	int	VIDEO

	Fexit	SCDEL

;=======================================================================;
;									;
;	Identification: SCINS						;
;									;
;	Description:	Insert blank line at current cursor line,	;
;			scroll screen down one line, line at bottom	;
;			of screen is lost.  Blank line is in the	;
;			COLORSTD attribute if practical.		;
;									;
;	Syntax:		scins()						;
;									;
;	Cursor left:	Don't care					;
;									;
;=======================================================================;

	Fentry	SCINS

	mov	ax,[colorstd]
	call	convrt
	mov	bh,ah
	mov	ax,701H			; Op 7, scroll up 1 line
	mov	cx,[curpos]		; Upper left
	mov	dx,LOWR
	int	VIDEO

	Fexit	SCINS

;=======================================================================;
;									;
;	Identification: SCRDOWN (Original version but can't use any more;
;									;
;	Description:	Scroll region down one line.  Line at botom	;
;			of region is deleted.  Blank line is inserted	;
;			at top of region.  Blank line is filled with	;
;			spaces in the COLORSTD attribute if practical.	;
;			May be implemented using delete/insert line,	;
;			if no hardware/software support.		;
;			Must not attempt zero or negative length	;
;			regions.					;
;									;
;	Syntax:		scrdown(rowu, colu, rowl, coll)			;
;				ROWU - Top row in region		;
;				COLU - Left column in region		;
;				ROWL - Last row in region		;
;				COLL - Right column in region		;
;									;
;	Cursor left:	Don't care					;
;									;
;=======================================================================;
;
;	Fentry	SCRDOWN
;	mov	ch,[bp+TARG1]		; ROWU
;	mov	dh,[bp+TARG3]		; ROWL
;	cmp	dh,ch			; Number of lines
;	jbe	scrd1
;
;	mov	ax,[colorstd]
;	call	convrt
;	mov	bh,ah
;	mov	ax,701H			; Op 7, scroll down 1 line
;	mov	cl,[bp+TARG2]		; COLU
;	mov	dl,[bp+TARG4]		; COLL
;	int	VIDEO
;
;scrd1:
;	Fexit	SCRDOWN
;
;=======================================================================;
;									;
;	Identification: SCRUP (Original version but can't use any more)	;
;									;
;	Description:	Scroll region up one line.  Line at top of	;
;			region is deleted.  Blank line is insered at	;
;			bottom of region.  Blank line is filled with	;
;			spaces in the COLORSTD attribute if practical.	;
;			May be implemented using delete/insert line,	;
;			if no hardware/software support.		;
;			Must not attempt zero or negative length	;
;			regions.					;
;									;
;	Syntax:		scrup(rowu, colu, rowl, coll)			;
;				ROWU - Top row in region		;
;				COLU - Left column in region		;
;				ROWL - Last row in region		;
;				COLL - Right column in region		;
;									;
;	Cursor left:	Don't care					;
;									;
;=======================================================================;
;
;	Fentry	SCRUP
;	mov	ch,[bp+TARG1]		; ROWU
;	mov	dh,[bp+TARG3]		; ROWL
;	cmp	dh,ch			; Number of lines
;	jbe	scrup1
;
;	mov	ax,[colorstd]
;	call	convrt
;	mov	bh,ah
;	mov	ax,601H			; Op 6, scroll up 1 line
;	mov	cl,[bp+TARG2]		; COLU
;	mov	dl,[bp+TARG4]		; COLL
;	int	VIDEO
;
;scrup1:
;	Fexit	SCRUP
;

;=======================================================================;
;									;
;	Identification: SCRDOWN						;
;									;
;	Description:	Scroll region down one line.  Line at botom	;
;			of region is deleted.  Blank line is inserted	;
;			at top of region.  Blank line is filled with	;
;			spaces in the COLORSTD attribute if practical.	;
;			May be implemented using delete/insert line,	;
;			if no hardware/software support.		;
;			Must not attempt zero or negative length	;
;			regions.					;
;									;
;	Syntax:		scrdown(rowu, rowl)				;
;				ROWU - Top row in region		;
;				ROWL - Last row in region		;
;									;
;	Cursor left:	Don't care					;
;									;
;=======================================================================;

	Fentry	SCRDOWN
	mov	ch,[bp+TARG1]		; ROWU
	mov	dh,[bp+TARG2]		; ROWL
	cmp	dh,ch			; Number of lines
	jbe	scrd1

	mov	ax,colorstd
	call	convrt
	mov	bh,ah
	mov	ax,701H			; Op 7, scroll down 1 line
	mov	cl,0			; COLU
	mov	dl,79			; COLL
	int	VIDEO

scrd1:
	Fexit	SCRDOWN

;=======================================================================;
;									;
;	Identification: SCRUP						;
;									;
;	Description:	Scroll region up one line.  Line at top of	;
;			region is deleted.  Blank line is insered at	;
;			bottom of region.  Blank line is filled with	;
;			spaces in the COLORSTD attribute if practical.	;
;			May be implemented using delete/insert line,	;
;			if no hardware/software support.		;
;			Must not attempt zero or negative length	;
;			regions.					;
;									;
;	Syntax:		scrup(rowu, rowl)				;
;				ROWU - Top row in region		;
;				ROWL - Last row in region		;
;									;
;	Cursor left:	Don't care					;
;									;
;=======================================================================;

	Fentry	SCRUP
	mov	ch,[bp+TARG1]		; ROWU
	mov	dh,[bp+TARG2]		; ROWL
	cmp	dh,ch			; Number of lines
	jbe	scrup1

	mov	ax,colorstd
	call	convrt
	mov	bh,ah
	mov	ax,601H			; Op 6, scroll up 1 line
	mov	cl,0			; COLU
	mov	dl,79			; COLL
	int	VIDEO

scrup1:
	Fexit	SCRUP

;=======================================================================;
;									;
;	Identification: GCOLOR						;
;									;
;	Description:	Returns values for STANDARD, ENAHNCED, and	;
;			GLOBAL attributes.				;
;									;
;	Syntax:		gcolor(array)					;
;				Returns					;
;				    ARRAY[0] - Standard attribute	;
;				    ARRAY[1] - Enhanced attribute	;
;				    ARRAY[2] - Global attribute		;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	GCOLOR
	push	ds
	leptr	bx,TARG1		; address of returned attribute array
	mov	ax,[colorstd]
	mov	es:[bx],ax
	mov	ax,[colorenh]
	mov	es:[bx+2],ax
	mov	ax,[colorglb]
	mov	es:[bx+4],ax
	pop	ds
	Fexit	GCOLOR

;=======================================================================;
;									;
;	Identification: SCOLOR						;
;									;
;	Description:	Set display attributes.				;
;									;
;	Syntax:		scolor(standard,enhanced,global)		;
;				STANDARD - Normal display attribute	;
;				ENHANCED - Enhanced display attribute	;
;				GLOBAL   - Global display attribute	;
;									;
;	STANDARD / ENHANCED	Bits	Meaning				;
;				0-3	Foreground color		;
;				4-7	Background color		;
;				8	Intensity			;
;				9	Reverse				;
;				10	Underline			;
;				11	Blink				;
;				12	Blank				;
;				13	Reset to default		;
;									;
;	GLOBAL			Bits	Meaning				;
;				0-3	Foreground color		;
;				4-7	Background color		;
;				8-11	Border color			;
;				12	Border intensity		;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	SCOLOR
	mov	ax,[bp+TARG1]		; STANDARD
	test	ah,20H
	jnz	scolor2			; Jump if reset to default
	mov	[colorstd],ax
	mov	[color],ax

	mov	ax,[bp+TARG2]		; ENHANCED
	mov	[colorenh],ax

	mov	ax,[bp+TARG3]		; GLOBAL
	cmp	ax,[colorglb]		; Test if border color changes
	jz	scolor6			; Done if not true
	mov	[colorglb],ax

scolor1:
	call	setbrd			; Set up border color
	jmp	short scolor6

scolor2:
	mov	bx,[crtaddr]
	cmp	bh,0B8H			; Test if color display
	jz	scolor3			; Jump true
	mov	ax,STDCLR
	mov	[colorstd],ax		; Reset standard color
	mov	[color],ax		; Reset current color
	mov	ax,ENHCLR
	mov	[colorenh],ax		; Reset enhanced color
	mov	ax,GLBCLR
	mov	[colorglb],ax		; Reset global color
	jmp	short scolor1

scolor3:
	mov	ax,0007H
	mov	[color],ax		; Reset standard color
	mov	[colorstd],ax		; Reset current color
	mov	ax,0070H
	mov	[colorenh],ax		; Reset enhanced color
	mov	ax,GLBCLR
	mov	[colorglb],ax		; Reset global color
	jmp	short scolor1

scolor6:
	Fexit	SCOLOR

;=======================================================================;
;	(Temporary fix for COLOR problem:  color = swcolor(newcolor)    ;
;								        ;
;       Identification: SWCOLOR					        ;
;								        ;
;       Description:    Sets current display attribute to new value.    ;
;		        and returns old display attribute (COLOR) value.;
;								        ;
;       Syntax:	 old_color = swcolor(new_color)				;
;			      Returns old display attribute	        ;
;		 	      new_color - new display attribute value   ;
;								        ;
;       Cursor left:    Not moved				        ;
;								        ;
;=======================================================================;

	Fentry	SWCOLOR
	mov	bx,[bp+TARG1]		; fetch new color argument
	mov	ax,[color]		; return old 'COLOR' to user
	mov	[color],bx
	Fexit	SWCOLOR

;=======================================================================;
;								        ;
;       Identification: NUMLOCK					        ;
;								        ;
;       Description:    Returns current NUMLOCK and CAPS status	        ;
;		        0 both off; 1 caps ON; 2 numlock on   	        ;
;			3 both on					;
;								        ;
;       Syntax:	 status = numlock()				        ;
;			       Returns current status		        ;
;								        ;
;       Cursor left:    Not moved				        ;
;								        ;
;=======================================================================;

	Fentry	NUMLOCK
	mov	ah,2
	int     KBDIO		; get status
	and	ax,96
	mov	cl,5
	ror	al,cl
	Fexit	NUMLOCK

;=======================================================================;
;									;
;	Identification: CSWITCH						;
;									;
;	Description:	Select mono/color monitor.			;
;			Returns FALSE if selection can be made		;
;			otherwise returns TRUE.				;
;									;
;	Syntax:		cswitch(flgcolor)				;
;				FLGCOLOR  = 0  Set to mono		;
;					 <> 0  Set to color		;
;									;
;				Returns FALSE if set is possible	;
;					TRUE if set is not possible	;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	CSWITCH
	mov	ax,1
	jmp	scon2    		; Return TRUE set is not possible

	mov	al,[bp+TARG1]		; FLGCOLOR

	mov	bx,0B800H
	test	al,al
	mov	cl,20H
	mov	ax,3
	jnz	scon1
	mov	cl,30H
	mov	ax,7			; Set to MONO
	mov	bx,0B000H

scon1:
	push	ax
	mov	es,bx			; bx points to CRT
	mov	ah,es:[0]		; Save first character
	xor	al,al
	mov	es:[0],al		; Stuff a zero
	mov	al,es:[0]		; Pick it up
	mov	es:[0],ah		; Restore old value
	cmp	al,0			; If not equal, we have no CRT there
	pop	ax
	jnz	scon2    		; Return FALSE if screen does not exist

	mov	[crtaddr],bx
	xor	bx,bx
	mov	es,bx
	mov	ch,es:[0410H]
	AND	ch,0CFH
	or	ch,cl
	mov	es:[0410H],ch
	int	VIDEO
	mov	ax,0			; Return FALSE

scon2:
	Fexit	CSWITCH

;=======================================================================;
;									;
;	Identification: SCBRITE						;
;									;
;	Description:	Set display to display further characters	;
;			at enhanced intensity.	Inverse video is	;
;			choice of preference followed by bright and	;
;			underline modes.				;
;									;
;	Syntax:		scbrite()					;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	SCBRITE
	mov	ax,[colorenh]
	mov	[color],ax		; Color for bright
	Fexit	SCBRITE

;=======================================================================;
;									;
;	Identification: SCHILIT						;
;									;
;	Description:	Set display to display further characters	;
;			at high intensity.				;
;									;
;	Syntax:		schilit()					;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	SCHILIT
	mov	ax,[color]
	or	ax,CLRINTEN
	mov	[color],ax		; Color for bright
	Fexit	SCHILIT

;=======================================================================;
;									;
;	Identification: SCSTD						;
;									;
;	Description:	Set display to display further characters	;
;			at standard intensity.				;
;									;
;	Syntax:		scstd()						;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	SCSTD
	mov	ax,[colorstd]
	mov	[color],ax		; Color for standard
	Fexit	SCSTD

;=======================================================================;
;	Internal routine to convert attribute codes to local format	;
;=======================================================================;

CONVRT	Proc	NEAR

	push	bx
	xor	bl,bl
	test	ah,1			; Test if bright mode
	jz	convrt1
	or	bl,8			; Set bright attribute
convrt1:
	test	ah,8			; Test if blink mode
	jz	convrt2
	or	bl,80H			; Set blink attribute
convrt2:
	test	ah,10H			; Test if blank mode
	jnz	convrt4			; Quit if true
	push	ax
	mov	ax,[crtaddr]
	cmp	ah,0B8H			; Color display?
	jz	convrt3
	pop	ax
	test	ah,4			; Test if underline mode
	jz	convrt5
	or	bl,1			; Set underline mode
convrt5:
	test	ah,2			; Test if reverse mode
	jz	convrt6
	and	bl,88H
	or	bl,70H
	jmp	convrt4
convrt6:
	test	bl,1
	jnz	convrt4
	and	al,7
	jz	convrt4
	or	bl,7
	jmp	convrt4
convrt3:
	pop	ax
	and	al,77H			; get fg/bg colors
	or	bl,al
convrt4:
	mov	ah,bl
	pop	bx
	ret

CONVRT	Endp

;=======================================================================;
;	Internal routine to output a message in fast mode		;
;=======================================================================;

FAST1	Proc	NEAR

	push	ax
	mov	ah,0
	mov	al,dh		; Row
	mov	cx,160		; Columns/Row
	mul	cl		; Address =  80*ROW + 2*COL
	mov	cl,dl
	add	ax,cx
	add	ax,cx		;  
	mov	di,ax		; Relative address to stuff message
	mov	ax,es
	jmp	fast1c		; Don't check for VGA

	cmp	ah,0B8H		; Color?
	jnz	fast1c
	push	dx		; If so, wait for horiz. retrace
	mov	dx,3DAH
fast1a:
	in	al,dx		; Get status
	test	al,8		; Low?
	jz	fast1a
fast1b:
	mov	dx,3D8H
	mov	al,25H
	out	dx,al
	pop	dx
fast1c:
	pop	ax		; Fetch attribute in AH
fast2:
	mov	al,[bx]
	or	al,al
	jz	fast3
	call	xlatop		; Translate output character
	mov	es:[di],ax
	inc	bx
	inc	di
	inc	di
	inc	dl		; Column
	cmp	dl,80
	jc	fast2
	inc	dh
	mov	dl,0
	jmp	short fast2
fast3:
	mov	ax,es
	jmp	fast4		; Don't check for VGA

	cmp	ah,0B8H		; Color?
	jnz	fast4
	push	dx
	mov	dx,3D8H		; Turn it back on
	mov	al,2DH
	out	dx,al
	pop	dx
fast4:
	mov	ax,seg DGROUP
	mov	ds,ax		; Restore local data area
	mov	[curpos],dx
	mov	bh,[active]
	mov	ah,2		; Position cursor
	int	VIDEO
	ret

FAST1	Endp

;=======================================================================;
;	Internal routine to set border color				;
;=======================================================================;

SETBRD	Proc	NEAR
	mov	bl,ah
	and	ah,10H
	and	bl,7
	shr	ah,1
	or	bl,ah
	mov	bh,0
	mov	ah,11
	int	VIDEO
	ret
SETBRD	Endp
;
;=======================================================================;
;
.xlist

	ENDTPS

	END




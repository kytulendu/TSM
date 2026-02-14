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

;CUROFF	 equ	0F00H		; Cursor off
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
EXTRN	ERRNO:WORD		;Actual error code for file ops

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

curoff		dw	0	;Cursor OFF type
crt_mode	db	0	;CRT mode before enter dBASE III
tos_entry	dd	0	;TOS entry call far address
cur_color	dw	-1	;Current select convert color
cur_attr	db	0	;Current convert attribute

; For printing
pdrv_mode	db	0	;Printing device mode
pdrv_row	dw	0	;Printing row
pdrv_col	dw	0	;Printing column
	ENDDS

; TOS function call number
SYS_GET_DRVNAME		= 00h
VDO_GET_MODE		= 30h
VDO_SET_MODE		= 31h
VDO_GET_FONT		= 32h
VDO_SET_FONT		= 33h
VDO_GET_DATT		= 34h
VDO_SET_DATT		= 35h
VDO_GET_CPOSN		= 36h
VDO_SET_CPOSN		= 37h
VDO_GET_CTYPE		= 38h
VDO_SET_CTYPE		= 39h
VDO_READ_CHAR		= 3Ah
VDO_WRITE_CHAR		= 3Bh
VDO_WRITE_STR		= 3Ch
VDO_WRITE_CSTR		= 3Dh
VDO_WRITE_GRCHAR	= 3Eh
VDO_FILL_CHAR		= 3Fh
VDO_ERASE_BOX		= 40h
VDO_SCROLL_UP		= 41h
VDO_SCROLL_DOWN		= 42h
VDO_CONVERT_COLOR	= 43h
KBD_GET_STAT		= 60h
KBD_SET_STAT		= 61h
KBD_GET_MODE		= 62h
KBD_SET_MODE		= 63h
KBD_GET_STOKE		= 64h
KBD_READ_CHAR		= 65h
PRT_GET_MODE		= 90h
PRT_SET_MODE		= 91h
PRT_OPEN_DRV		= 92h
PRT_CLOSE_DRV		= 93h
PRT_GET_PPOSN		= 94h
PRT_SET_PPOSN		= 95h
PRT_PORT_STAT		= 96h
PRT_DRV_STAT		= 97h
PRT_WRITE_CHAR		= 98h
CHR_GET_GRCHAR		= 0C0h
CHR_WRAP_STR		= 0C1h

;
;	Program Segment
;

	TPSEG

;=======================================================================;
;									;
;	Identification: TOSINIT						;
;									;
;	Description:	Set up for Thai OS				;
;									;
;	Syntax:		status = tosinit()				;
;				Returns TRUE if Thai OS is available	;
;					FALSE if not			;
;									;
;=======================================================================;
	Fentry	TOSINIT

	mov	ah,0E8h			;TOS MUX number
	mov	bh,05h			;05 = tos number
	mov	al,01h			;TOS function
	mov	bl,01h			;01 = init & get TOS address
	mov	dx,0100h		;0100h = application ID
	int	2fh			;call mux int.
	cmp	ah,0FFh			;check error code
	jne	tos_error
	
	mov	word ptr [tos_entry],bx
	mov	word ptr [tos_entry]+2,es

	;
	;	Set Thai Video Mode
	;
	mov	ah,VDO_SET_MODE
	mov	al,01h		; Thai mode
	call	tos_entry

	;
	;	Get printer device mode
	;
	mov	ah,PRT_GET_MODE
	call	tos_entry
	mov	[pdrv_mode],al

	mov	ax,1			;return true
	jmp	tos_x

tos_error:
	xor	ax,ax			;return false
tos_x:
	Fexit	TOSINIT

;=======================================================================;
;									;
;	Identification: TOSEXIT						;
;									;
;	Description:	Exit from for Thai OS				;
;									;
;	Syntax:		(void)(tosexit()				;
;									;
;=======================================================================;
	Fentry	TOSEXIT
	;
	;	Set Normal Video Mode
	;
	mov	ah,VDO_SET_MODE
	mov	al,00h			;Normal mode
	call	tos_entry

	mov	ah,0E8h			;TOS MUX number
	mov	bh,05h			;05 = tos number
	mov	al,01h			;TOS function
	mov	bl,00h			;00 = exit TOS
	mov	dx,0100h		;0100h = application ID
	int	2fh			;call mux int.

	Fexit	TOSEXIT

;=======================================================================;
;									;
;	Identification: DRVNAME						;
;									;
;	Description:	Get system driver name				;
;									;
;	Syntax:		char *drvname(void)				;
;	Return:		Return far a pointer to array of 4 far pointers	;
;			that terminated by zero				;
;			pointer[0] = OS driver name			;				= 2 if Local video mode			;
;			pointer[1] = Video driver name			;				= 2 if Local video mode			;
;			pointer[2] = Keyboard driver name 		;				= 2 if Local video mode			;
;			pointer[3] = Printer driver name 		;				= 2 if Local video mode			;
;									;
;=======================================================================;
	Fentry	DRVNAME
	
	push	di
	mov	ah,SYS_GET_DRVNAME
	call	tos_entry
	mov	dx,es			;Return far pointer string
	mov	ax,di
	pop	di

	Fexit	DRVNAME

;=======================================================================;
;									;
;	Identification: GRCHTBL						;
;									;
;	Description:	Get system graphic charcater table		;
;									;
;	Syntax:		char *grchtbl(void)				;
;	Return:		Return far a pointer to array of 2 far pointers	;
;			that terminated by zero				;
;			pointer[0] = single line graphic char table	;
;			pointer[1] = double line graphic char table	;
;									;
;=======================================================================;
	Fentry	GRCHTBL
	
	push	di
	mov	ah,CHR_GET_GRCHAR
	call	tos_entry
	mov	dx,es			;Return far pointer string
	mov	ax,di
	pop	di

	Fexit	GRCHTBL

;=======================================================================;
;									;
;	Identification: CHRWRAP						;
;									;
;	Description:	make string wrap				;
;									;
;	Syntax:		int chwrap(char *s, int len)			;
;	Return:		Return int offset from string s to wrap location;
;									;
;=======================================================================;
	Fentry	CHRWRAP
	
	push	di
	leptr	si,TARG1		;String pointer
	mov	cx,[bp+TARG3]		;length
	mov	ah,CHR_WRAP_STR
	call	tos_entry		;return offset in AX
	pop	di

	Fexit	CHRWRAP

;=======================================================================;
;	Internal routine to convert attribute codes to local format	;
;=======================================================================;

convert	proc	near
	cmp	ax,[cur_color]		;check for advoid unnecessry convertion
	jne	convert_1
	mov	bh,[cur_attr]
	ret

convert_1:
	mov	[cur_color],ax		;Set new value
	mov	bx,ax
	mov	ah,VDO_CONVERT_COLOR
	call	tos_entry		;Return color in AL
	mov	[cur_attr],al		;Set new value
	mov	bh,al
convert_x:
	ret

convert	endp

;=======================================================================;
;	Internal routine to park cursor position after write characters	;
;=======================================================================;

parkpos	proc	near
	or	al,al			;skip ?
	jz	parkpos_x
	cmp	al,0FFh			;exceed screen ?
	jne	parkpos_1

	mov	dx,[lowright]
parkpos_1:
	mov	[curpos],dx
	mov	ah,VDO_SET_CPOSN	;Position cursor
	call	tos_entry

parkpos_x:
	ret
parkpos	endp

;=======================================================================;
;									;
;	Identification: SETLVM						;
;									;
;	Description:	Set Local video mode				;
;									;
;	Syntax:		void setlvm(lvm)				;
;			int lvm = 1 US video mode			;
;				= 2 Local video mode			;
;									;
;=======================================================================;
	Fentry	SETLVM

	mov	ax,[bp+TARG1]
	and	ax,3
	jz	setlvm_x
	cmp	al,2
	ja	setlvm_x
	dec	al
	mov	ah,VDO_SET_MODE		;Set video mode in AL
	call	tos_entry
setlvm_x:
	Fexit	SETLVM

;=======================================================================;
;									;
;	Identification: GETLVM						;
;									;
;	Description:	Get current Local video mode			;
;									;
;	Syntax:		int getlvm(void)				;
;	Return:		Return current video mode			;
;				= 1 if US video mode			;
;				= 2 if Local video mode			;
;									;
;=======================================================================;
	Fentry	GETLVM

	mov	ah,VDO_GET_MODE		;Return AL = video mode
	call	tos_entry		;	BH = crtmode
	inc	al			;	BL = mode changed flag
	and	ax,3

	Fexit	GETLVM

;=======================================================================;
;									;
;	Identification: GETLVSF						;
;									;
;	Description:	Get current Local video mode has been changed	;
;									;
;	Syntax:		int getlvsf(void)				;
;	Return:		Return True if video has been changed		;
;									;
;=======================================================================;
	Fentry	GETLVSF

	mov	ah,VDO_GET_MODE		;Return AL = video mode
	call	tos_entry		;	BH = crt mode
	mov	al,bl			;	BL = mode changed flag
	and	ax,1

	Fexit	GETLVSF

;=======================================================================;
;									;
;	Identification: SETLVF						;
;									;
;	Description:	Set video font number				;
;									;
;	Syntax:		void setlvf(fontno)				;
;			int fontno = select system font number		;
;									;
;=======================================================================;
	Fentry	SETLVF

	mov	ax,[bp+TARG1]		;get character
	mov	ah,VDO_SET_FONT
	call	tos_entry

	Fexit	SETLVF

;=======================================================================;
;									;
;	Identification: SETLVV						;
;									;
;	Description:	Set video display attribute			;
;									;
;	Syntax:		void setlvv(attribute)				;
;			int fontno = select system display attribute	;
;									;
;=======================================================================;
	Fentry	SETLVV

	mov	ax,[bp+TARG1]		;get character
	mov	ah,VDO_SET_DATT
	call	tos_entry

	Fexit	SETLVV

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
	int	MSDOS			;Set INT 23H vector to IROUT
	pop	ds

;
;	Now read current break state and strore, then set break off
;
	mov	ah,33h			;Read break state
	mov	al,0		
	int 	MSDOS
	mov	[brstate],dl		;Save current break state - restore on exit
	mov	ah,33h
	mov	al,1			;Set break state
	mov	dl,0			;off
	int	MSDOS
; 
;	Now save video information
;
	mov	ah,VDO_GET_CPOSN	;Return DX = cursor position
	call	tos_entry
	mov	[curpos],dx

	mov	ah,VDO_GET_CTYPE	;Return CX = current cursor type
	call	tos_entry		;	BX = cursor on type
	mov	[curon],bx		;	DX = cursor off type
	mov	[curoff],dx

	mov	ah,VDO_GET_MODE		;Return AL = video mode
	call	tos_entry		;	BH = crt mode
	mov	al,bh			;	BL = mode changed flag

	cmp	al,[crt_mode]		;test if different
	jz	cinit_3			;jump if same, no color change

	mov	[crt_mode],al		;save crt mode
	cmp	al,7			;if Monochrome ?
	jnz	cinit_1

	mov	ax,STDCLR 		;Load standard mono colors
	mov	cx,ENHCLR	
	mov	dx,GLBCLR
	jmp	cinit_2

cinit_1:
	mov	ax,0007H		;Load standard color colors
	mov	cx,0070H	
	xor	dx,dx
cinit_2:
	mov	[color],ax
	mov	[colorstd],ax
	mov	[colorenh],cx
	mov	[colorglb],dx

cinit_3:;
	;	Return color flag
	;
	xor	ax,ax			;assume B/W
	cmp	[crt_mode],7		;Monochrome?
	je	cinit_x			;jump if monochrome

	mov	ax,1			;set True = color
cinit_x:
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
;	Description:	Deinitializes CRT before dBASE III exits	;
;			or make shell.					;
;									;
;	Syntax:		cexit()						;
;									;
;	Cursor left:	Don't care					;
;									;
;=======================================================================;

	Fentry	CEXIT
	;
	;	Restore original break state
	;
	mov	ah,33h		; Set break state
	mov	al,1
	mov	dl,[brstate]
	int	MSDOS

	Fexit	CEXIT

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

	mov	ax,[bp+TARG1]		;Get flag
	mov	cx,[curon]		;Turn cursor on?
	or	ax,ax
	jnz	scur_1			;Jump if cursor is to be turned on
	mov	cx,[curoff]
scur_1:
	mov	ah,VDO_SET_CTYPE	;Set cursor shape
	call	tos_entry

	Fexit	SCURSOR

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

	mov	dh,[bp+TARG1]		;ROW
	mov	dl,[bp+TARG2]		;COL
	mov	[curpos],dx

	mov	ah,VDO_SET_CPOSN	;Set cursor position
	call	tos_entry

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

	mov	ax,1		;Return TRUE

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

	Fentry	SETSCRL

	mov	al,[bp+TARG1]		;TOP line
	mov	byte Ptr [upleft+1],al		 
	mov	al,[bp+TARG2]		;BOTTOM line
	mov	byte Ptr [lowright+1],al
	inc	al
	mov	[bottom],al		;Save last line for compare

	Fexit	SETSCRL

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

	mov	ax,[bp+TARG1]		;Character
	mov	dx,[curpos]		;Cursor position
	cmp	al,20H			;Jmp if not CTRL-char
	jnc	conout4
	cmp	al,CR			;Carriage return?
	jnz	conout1
	mov	dl,0
	jmp	conout6

conout1:
	cmp	al,BS			;Back sapce?
	jnz	conout2
	dec	dl			;Decrement column
	jns	conout6			;Jump if on same line
	mov	dl,79			;Else set to RHE of screen
	dec	dh			;Decrement row
	jns	conout6			;Jump if row >= 0
	mov	dx,0			;Else set row to 0 and col to 0
	jmp	conout6

conout2:
	cmp	al,LF			;Line feed?
	jnz	conout3
	inc	dh
	jmp	conout5

conout3:
	cmp	al,7			;Bell?
	jnz	conout4
	mov	ah,VDO_WRITE_CHAR	;Write single char
	call	tos_entry
	jmp	conout7

conout4:
	push	ax
	mov	ax,[color]
	call	convert			;Return attribute in (BH)
	pop	ax

	mov	ah,VDO_WRITE_CHAR	;Write single char
	call	tos_entry		;Return DX = current cursor position

	or	al,al			;Check cursor increment
	jz	conout7			;no movement

conout5:
	cmp	dh,[bottom]		;Check for bottom of screen
	jb	conout6

	mov	ax,[colorstd]
	call	convert			;Return attribute in (BH)

	mov	ah,VDO_SCROLL_UP	;Scroll screen up
	mov	al,1			;only 1 row
	mov	cx,[upleft]
	mov	dx,[lowright]
	call	tos_entry

	mov	dx,[lowright]		;Park cursor at bottom left
	xor	dl,dl

conout6:
	mov	[curpos],dx
	mov	ah,VDO_SET_CPOSN
	call	tos_entry
conout7:
	Fexit	CONOUT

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
	dec	dl			;Decrement column
	jns	bakok			;Jump if on same line
	mov	dl,79			;Else set to RHE of screen
	dec	dh			;Decrement row
	jns	bakok			;Jump if row >= 0
	mov	dx,0			;Else set row to 0 and col to 0

bakok:
	mov	[curpos],dx		;New cursor position
	push	dx

	mov	ax,[color]		;Make attribute
	call	convert			;Return attribute in (BH)

	mov	ah,VDO_FILL_CHAR	;Fill character
	mov	al,' '			;with space
	mov	cx,1
	call	tos_entry		;don't park cursor

	pop	dx
	mov	ah,VDO_SET_CPOSN
	call	tos_entry

	Fexit	BAKUP

;=======================================================================;
;									;
;	Identification: SCGRCH						;
;									;
;	Description:	Write graphic boxes charcater to screen		;
;									;
;	Syntax:		scgrch(row, col, count, type, char)		;
;				ROW   - Row to start write		;
;				COL   - Column to start write		;
;				COUNT - Number of characters to output	;
;				TYPE  - Character type			;
;				CHAR  - Graphic character to write	;
;									;
;	Cursor left:	Not move					;
;									;
;=======================================================================;

	Fentry	SCGRCH

	xor	ch,ch
	mov	cl,[bp+TARG3]		;Count
	jcxz	scgrch_x

	mov	ax,[color]		;Attribute
	call	convert			;Return attribute in (BH)

	mov	ah,VDO_WRITE_GRCHAR	;Write graphic character
	mov	al,[bp+TARG5]		;Character 
	mov	dh,[bp+TARG1]		;ROW
	mov	dl,[bp+TARG2]		;COL
	mov	bl,[bp+TARG4]		;Type
	call	tos_entry
scgrch_x:
	Fexit	SCGRCH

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

	xor	ch,ch
	mov	cl,[bp+TARG4]		;Count
	jcxz	scfill_x

	mov	ax,[color]		;Attribute
	call	convert			;Return attribute in (BH)

	mov	ah,VDO_FILL_CHAR	;Fill character
	mov	al,[bp+TARG3]		;Character 
	mov	dh,[bp+TARG1]		;ROW
	mov	dl,[bp+TARG2]		;COL
	call	tos_entry
	call	parkpos
scfill_x:
	Fexit	SCFILL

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

	push	si
	mov	ax,[color]	;Attribute
	call	convert		;Return attribute in (BH)

	mov	dx,[curpos]	;Cursor location
	leptr	si,TARG1	;MESSAGE pointer

	mov	ah,VDO_WRITE_CSTR
	call	tos_entry
	call	parkpos
	pop	si

	Fexit	FASTMS1

;=======================================================================;
;									;
;	Identification: FASTMS2						;
;									;
;	Description:	Transfer a line of data directly to CRT at	;
;			current position. Do the same as fastms1 but    ;
;			Ignor all control characters. 			;
;									;
;	Syntax:		fastms2(message,count)				;
;	Cursor left:	End of message					;
;									;
;=======================================================================;

	Fentry	FASTMS2

	push	si
	mov	ax,[color]	;Attribute
	call	convert		;Return attribute in (BH)

	mov	dx,[curpos]	;Cursor location
	leptr	si,TARG1	;MESSAGE pointer
	mov	cx,[bp+TARG3]	;count

	mov	ah,VDO_WRITE_STR
	call	tos_entry
	call	parkpos
	pop	si

	Fexit	FASTMS2

;=======================================================================;
;									;
;	Identification: FASTMS3						;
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
;	Syntax:		fastms3(row,col,message)			;
;				ROW   - Row to start write		;
;				COL   - Column to start write		;
;				MESSAGE - Pointer to message		;
;					  NULL terminated		;
;									;
;	Cursor left:	Not effect					;
;									;
;=======================================================================;

	Fentry	FASTMS3

	push	si
	mov	ax,[color]	;Attribute
	call	convert		;Return attribute in (BH)

	mov	dh,[bp+TARG1]	;ROW
	mov	dl,[bp+TARG2]	;COL
	leptr	si,TARG3	;MESSAGE pointer

	mov	ah,VDO_WRITE_CSTR
	call	tos_entry
	pop	si

	Fexit	FASTMS3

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

	mov	ch,[bp+TARG1]		;ROWU
	mov	dh,[bp+TARG3]		;ROWL
	cmp	dh,ch			;Number of lines
	jl	erabox_x

	mov	ax,[colorstd]		;STD attribute
	call	convert			;Return attribute in (BH)

	mov	ah,VDO_ERASE_BOX	;Erase box
	mov	al,0			;Blank entire region
	mov	cl,[bp+TARG2]		;COLU
	mov	dl,[bp+TARG4]		;COLL
	call	tos_entry
erabox_x:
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

	mov	ax,[colorstd]
	call	convert			;Return attribute in (BH)

	mov	ah,VDO_FILL_CHAR	;Fill character
	mov	al,' '			;with Blank 
	mov	dx,[curpos]
	mov	cx,80
	sub	cl,dl			;Compute # of spaced needed
	call	tos_entry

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
	call	convert			;Return attribute in (BH)

	mov	ah,VDO_ERASE_BOX	;Erase box
	mov	al,0			;Blank entire region
	mov	cx,[curpos]		;Upper left
	mov	dx,LOWR
	call	tos_entry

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

	mov	ax,[colorstd]		;Clear attribute
	call	convert			;Return attribute in (BH)

	mov	ah,VDO_ERASE_BOX	;Erase Box
	mov	al,0			;Blank entire region
	mov	cx,0			;Upper left
	mov	dx,LOWR			;Lower right
	call	tos_entry

	mov	dx,0			;Home cursor
	mov	[curpos],dx
	mov	ah,VDO_SET_CPOSN	;Cursor position
	call	tos_entry

	Fexit	SCERASE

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
	call	convert			;Return attribute in (BH)

	mov	ah,VDO_SCROLL_UP	;Scroll screen up
	mov	al,1			;only 1 row
	mov	cx,[curpos]		;Upper left
	mov	dx,LOWR
	call	tos_entry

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
	call	convert			;Return attribute in (BH)

	mov	ah,VDO_SCROLL_DOWN	;Scroll screen down
	mov	al,1			;only 1 row
	mov	cx,[curpos]		;Upper left
	mov	dx,LOWR
	call	tos_entry

	Fexit	SCINS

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

	mov	ch,[bp+TARG1]		;ROWU
	mov	dh,[bp+TARG2]		;ROWL
	cmp	dh,ch			;Number of lines
	jbe	scrd_x

	mov	ax,[colorstd]
	call	convert			;Return attribute in (BH)

	mov	ah,VDO_SCROLL_DOWN	;Scroll screen down
	mov	al,1			;only 1 row
	mov	cl,0			;COLU
	mov	dl,79			;COLL
	call	tos_entry
scrd_x:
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

	mov	ch,[bp+TARG1]		;ROWU
	mov	dh,[bp+TARG2]		;ROWL
	cmp	dh,ch			;Number of lines
	jbe	scrup_x

	mov	ax,[colorstd]
	call	convert			;Return attribute in (BH)

	mov	ah,VDO_SCROLL_UP	;Scroll screen up
	mov	al,1			;only 1 row
	mov	cl,0			;COLU
	mov	dl,79			;COLL
	call	tos_entry
scrup_x:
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
	leptr	bx,TARG1		;address of returned attribute array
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

	mov	ax,[bp+TARG1]		;STANDARD
	test	ah,20H
	jnz	scolor_1		;Jump if reset to default

	mov	[colorstd],ax		;STANDARD
	mov	[color],ax

	mov	ax,[bp+TARG2]		;ENHANCED
	mov	[colorenh],ax

	mov	ax,[bp+TARG3]		;GLOBAL
	cmp	ax,[colorglb]		;Test if border color changes
	jz	scolor_x		;Done if not true
	mov	[colorglb],ax
	jmp	scolor_x		;Done

scolor_1:
	;	Reset Monochrome color
	;
	cmp	[crt_mode],7		;Test if mono display
	jne	scolor_2		;Jump if color

	mov	ax,STDCLR
	mov	[colorstd],ax		;Reset standard color
	mov	[color],ax		;Reset current color
	mov	ax,ENHCLR
	mov	[colorenh],ax		;Reset enhanced color
	mov	ax,GLBCLR
	mov	[colorglb],ax		;Reset global color
	jmp	scolor_x

scolor_2:
	;	Reset Color color
	;
	mov	ax,0007H
	mov	[color],ax		;Reset standard color
	mov	[colorstd],ax		;Reset current color
	mov	ax,0070H
	mov	[colorenh],ax		;Reset enhanced color
	mov	ax,GLBCLR
	mov	[colorglb],ax		;Reset global color
scolor_x:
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
;									;
;	Identification: CSWITCH						;
;									;
;	Description:	Select mono/color monitor.			;
;			Returns FALSE if selection can be made		;
;			otherwise returns TRUE.				;
;									;
;	Syntax:		cswitch(flgcolor)				;
;				FLGCOLOR  = 0  Set to mono		;
;					 <> 0  mode select		;
;									;
;				Returns FALSE if set is possible	;
;					TRUE if set is not possible	;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	CSWITCH

	mov	al,[bp+TARG1]		; FLGCOLOR
	or	al,al
	jnz	csw_1			;Set Color

	;
	;	Set Mono mode
	;
	xor	ax,ax			;Return FALSE if set if possible
	cmp	[crt_mode],7
	je	csw_x
	mov	ax,1			;else return true
	jmp	csw_x

csw_1:	;
	;	Set Color mode
	;
	cmp	[crt_mode],al	
	jne	csw_2
	xor	ax,ax			;Return FALSE if set if possible
	jmp	csw_x

csw_2:	;
	mov	ax,1			;else return true
;	jmp	csw_x
csw_x:	;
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
	mov	[color],ax		;Color for bright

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
	mov	[color],ax		;Color for standard

	Fexit	SCSTD


;=======================================================================;
;									;
;	Identification: SETLKS						;
;									;
;	Description:	Set Local keyboard status			;
;									;
;	Syntax:		void setlks(lks)				;
;			int lks = 1 US keyboard				;
;				= 2 Local keyboard			;
;									;
;=======================================================================;
	Fentry	SETLKS

	mov	ax,[bp+TARG1]
	and	ax,3
	jz	setlks_x
	cmp	al,2
	ja	setlks_x
	dec	al
	mov	ah,KBD_SET_MODE		;Set keyboard mode in AL
	call	tos_entry
setlks_x:
	Fexit	SETLKS

;=======================================================================;
;									;
;	Identification: GETLKS						;
;									;
;	Description:	Get current Local keyboard status		;
;									;
;	Syntax:		int getlks()					;
;	Return:		keyboard status					;
;				= 1 US keyboard				;
;				= 2 Local keyboard			;
;									;
;=======================================================================;
	Fentry	GETLKS

	mov	ah,KBD_GET_MODE		;Return AL = keyboard mode
	call	tos_entry
	inc	al
	and	ax,3

	Fexit	GETLKS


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

	mov	ah,KBD_GET_STOKE	;Get keystoke status
	call	tos_entry		;Return AX = 0 if no char waiting

	Fexit	CONTST	

;=======================================================================;
;								        ;
;       Identification: NUMLOCK					        ;
;								        ;
;       Description:    Returns current NUMLOCK,CAPS and THAI status	;
;			bit 0 = Num					;
;			    1 = Caps				        ;
;			    2 = <Ready> (unused)		        ;
;			    3 = Thai				        ;
;								        ;
;       Syntax:	 status = numlock()				        ;
;			       Returns current status		        ;
;								        ;
;       Cursor left:    Not moved				        ;
;								        ;
;=======================================================================;

	Fentry	NUMLOCK

	mov	ah,KBD_GET_STAT	; get keyboard shift status
	call	tos_entry
	and	ax,96
	mov	cl,5
	ror	al,cl
	and	ax,07h

	push	ax
	mov	ah,KBD_GET_MODE	; get keyboard mode
	call	tos_entry
	or	ax,ax
	pop	ax
	jz	numl_x
	or	al,08h		; set Thai bit
numl_x:
	Fexit	NUMLOCK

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

	mov	ah,KBD_READ_CHAR	;Get a char (wait if necessary)
	call	tos_entry		;Return AL = char, AH = scan code
	test	al,al			; Extended char?
	jz	conin2			; Jmp if extended
	cmp	al,8
	jnz	conin1			; Jmp if not big left arrow
	cmp	ah,14
	jnz	conin1			; Jmp if legit CTRL-H
	mov	al,07FH			; Else, alter to RUB
	jmp	conin3

conin1:
	jmp	conin3			; and exit with it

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
;	Identification: PDRVMODE					;
;									;
;	Description:	Return printer driver operation mode		;
;									;
;	Syntax:		int pdrvmode(void)				;
;			return value					;
;			      0 = normal mode				;
;			      1 = interactive mode			;
;									;
;=======================================================================;

	Fentry	PDRVMODE
	
	mov	al,[pdrv_mode]		;return mode
	xor	ah,ah			;clear high byte

	Fexit	PDRVMODE

;=======================================================================;
;									;
;	Identification: GPDRVROW					;
;									;
;	Description:	Return current printing row			;
;									;
;	Syntax:		int gpdrvrow(void)				;
;									;
;=======================================================================;

	Fentry	GPDRVROW

	mov	ax,[pdrv_row]		;current row

	Fexit	GPDRVROW

;=======================================================================;
;									;
;	Identification: GPDRVCOL					;
;									;
;	Description:	Return current printing column			;
;									;
;	Syntax:		int gpdrvcol(void)				;
;									;
;=======================================================================;

	Fentry	GPDRVCOL

	mov	ax,[pdrv_col]		;current column

	Fexit	GPDRVCOL

;=======================================================================;
;									;
;	Identification: SPDRVPOS					;
;									;
;	Description:	Set printing position				;
;									;
;	Syntax:		void spdrvpos(row,col)				;
;									;
;=======================================================================;

	Fentry	SPDRVPOS

	mov	cx,[bp+TARG1]		;Set row
	mov	dx,[bp+TARG2]		;Set column
	mov	[pdrv_row],cx		;also save position
	mov	[pdrv_col],dx
	mov	ah,PRT_SET_PPOSN
	call	tos_entry

	Fexit	SPDRVPOS

;=======================================================================;
;									;
;	Identification: PDRVWRT						;
;									;
;	Description:	Send data to printing device			;
;									;
;	Syntax:		int pdrvwrt(char)				;
;			return value					;
;			   0 = print OK					;
;			   1 = print error				;
;									;
;=======================================================================;

	Fentry	PDRVWRT

	mov	al,[bp+TARG1]		;get character
	mov	ah,PRT_WRITE_CHAR
	call	tos_entry
	mov	[pdrv_row],cx		;also save next position
	mov	[pdrv_col],dx

	Fexit	PDRVWRT

;=======================================================================;
;									;
;	Identification: PDRVOPEN					;
;									;
;	Description:	Open printer driver				;
;									;
;	Syntax:		int pdrvopen(printer)				;
;			printer number					;
;			   0 = PRN					;
;			   1 = LPT1					;
;			   2 = LPT2					;
;			   3 = LPT3					;
;			   4 = COM1					;
;			   5 = COM2					;
;									;
;			return value					;
;			      3 = open COMx OK				;
;			      4 = open LPTx or PRN OK			;
;			     -1 = open error (error code in [errno])	;
;									;
;=======================================================================;

	Fentry	PDRVOPEN

	mov	dl,[bp+TARG1]		;get printer number
	xor	dh,dh
	cmp	dl,4			;is serial printer
	jae	pdopen_1

	;
	;	For parallel printer
	;
	sub	dl,1			;adjust port number
	mov	al,1			;open parallel printer
	mov	ah,PRT_OPEN_DRV	
	call	tos_entry
	or	al,al			;is error ?
	jnz	pdopen_2		;error
	mov	[errno],0		;Zero out errno
	mov	ax,4			;standard PRN handle (DOS)
	jmp	pdopen_x
	
pdopen_1:
	;	For serial printer
	;
	sub	dl,4			;adjust port number
	mov	al,2			;open serial printer
	mov	ah,PRT_OPEN_DRV	
	call	tos_entry
	or	al,al			;is error ?
	jnz	pdopen_2		;error
	mov	[errno],0		;Zero out errno
	mov	ax,3			;standard AUX handle (DOS)
	jmp	pdopen_x

pdopen_2:
	;	Open error
	;
	mov	ax,28			;valid printer port, but no (printer)
	mov	[errno],ax
	mov	ax,-1
pdopen_x:
	Fexit	PDRVOPEN

;=======================================================================;
;									;
;	Identification: PDRVCLOSE					;
;									;
;	Description:	Close printer driver				;
;									;
;	Syntax:		int pdrvclose(printer)				;
;			printer number					;
;			   0 = PRN					;
;			   1 = LPT1					;
;			   2 = LPT2					;
;			   3 = LPT3					;
;			   4 = COM1					;
;			   5 = COM2					;
;									;
;			return value					;
;			      0 = close OK				;
;			     -1 = close error (error code in [errno])	;
;									;
;=======================================================================;

	Fentry	PDRVCLOSE

	mov	dl,[bp+TARG1]		;get printer number
	xor	dh,dh
	cmp	dl,4			;is serial printer
	jae	pdclos_1

	;
	;	For parallel printer
	;
	sub	dl,1			;adjust port number
	mov	al,1			;close parallel printer
	mov	ah,PRT_CLOSE_DRV	
	call	tos_entry
	or	al,al			;is error ?
	jnz	pdclos_2		;error
	mov	[errno],0		;Zero out errno
	mov	ax,0
	jmp	pdclos_x
	
pdclos_1:
	;	For serial printer
	;
	sub	dl,4			;adjust port number
	mov	al,2			;close serial printer
	mov	ah,PRT_CLOSE_DRV	
	call	tos_entry
	or	al,al			;is error ?
	jnz	pdclos_2		;error
	mov	[errno],0		;Zero out errno
	mov	ax,0
	jmp	pdclos_x

pdclos_2:
	;	Close error
	;
	mov	ax,28			;valid printer port, but no (printer)
	mov	[errno],ax
	mov	ax,-1
pdclos_x:
	Fexit	PDRVCLOSE

;=======================================================================;
;									;
;	Identification: GPRTSTAT					;
;									;
;	Description:	Get paralle port status				;
;									;
;	Syntax:		int gprtstat(printer)				;
;			printer number					;
;			   0 = PRN					;
;			   1 = LPT1					;
;			   2 = LPT2					;
;			   3 = LPT3					;
;			   4 = COM1					;
;			   5 = COM2					;
;									;
;			return value					;
;			      0 = print OK				;
;			     -1 = print error (error code in [errno])	;
;									;
;=======================================================================;

	Fentry	GPRTSTAT

	mov	dl,[bp+TARG1]		;get printer number
	sub	dl,1			;get the right printer port
	xor	dh,dh
	mov	al,1			;for parallel printer
	mov	ah,PRT_PORT_STAT
	call	tos_entry
	
	;
	;	Check return error code
	;
	mov	al,ah
	cmp	al,02H			;what it mean?
	jnz	gpstat_1
	mov	al,62			;error code:no printer port
	jmp	gpstat_4		;set error flag

gpstat_1:
	cmp	al,0B0H			;printer select,not busy but out of paper
	jnz	gpstat_2
	mov	al,28			;valid printer port, but no (printer)
	jmp	gpstat_4		;set error flag

gpstat_2:
	cmp	al,30H			;printer select,but busy and out of paper
	jnz	gpstat_3
	mov	al,28			;valid printer port, but no (printer)
	jmp	gpstat_4		;set error flag

gpstat_3:
	;	Printer OK
	;
	xor	ax,ax
	mov	[errno],ax		; Zero out errno
	jmp	gpstat_x

gpstat_4:
	;	Printer Error
	;
	xor	ah,ah
	mov	[errno],ax
	mov	ax,-1
gpstat_x:
	Fexit	GPRTSTAT

;=======================================================================;
;									;
;	Identification: GCOMSTAT					;
;									;
;	Description:	Get serial port status				;
;									;
;	Syntax:		int gcomstat(port)				;
;			printer number					;
;			   0 = PRN					;
;			   1 = LPT1					;
;			   2 = LPT2					;
;			   3 = LPT3					;
;			   4 = COM1					;
;			   5 = COM2					;
;									;
;			return value					;
;			      0 = print OK				;
;			     -1 = print error (error code in [errno])	;
;									;
;=======================================================================;

	Fentry	GCOMSTAT

	mov	dl,[bp+TARG1]		;get printer number
	sub	dl,4			;get the right serial port
	xor	dh,dh
	mov	al,2			;for serial printer
	mov	ah,PRT_PORT_STAT
	call	tos_entry
	
	;
	;	Check return error code
	;
	cmp	ax,300H			;what it mean?
	jnz	gcstat_1
	mov	al,62			;error code:no printer port
	jmp	gcstat_3		;set error flag

gcstat_1:
	cmp	ax,6000H		;transmit holding and shift register empty
	jnz	gcstat_2
	mov	al,28			;valid printer port, but no (printer)
	jmp	gcstat_3		;set error flag

gcstat_2:
	;	Printer OK
	;
	xor	ax,ax
	mov	[errno],ax		; Zero out errno
	jmp	gcstat_x

gcstat_3:
	;	Printer Error
	;
	xor	ah,ah
	mov	[errno],ax
	mov	ax,-1
gcstat_x:
	Fexit	GCOMSTAT

;=======================================================================;
;
	ENDTPS

	END



PAGE		80, 120			; for 1/8" line-spacing
TITLE		TSM/L : Thai System Manager /Library
; FILE		tsm_int.asm
; NAME		I/O routines for TSM/l
; CREATE	DEC.16/87 -- VI S.prasit
; SYSTEM	MS-DOS 3.20
; REQUIRE	TSM
; MAKE		masm /Ml /Mx ...
;;
INCLUDE		msc.equ
INCLUDE		tsml.equ

I_KBD		equ 16H
I_VDO		equ 10H
VDO_PAGE	equ 0

;*****************************************************************************
SUBTTL		Keyboard interrupt(16) functions

;~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
; FUNCTION	get keyboard-buffer data
; SYNOPSIS	(WORD)getkbd(int) = ((no wait) &&zf)? 0xffff: scan.char;
;;
@getkbd STRUC
		dw	ARG_GAP dup(?)
 gk_wait	dw	?		; int
@getkbd ENDS

FUNCTION getkbd
	entry
	cmp	[bp].gk_wait, 0
	jnz	gk_10			; get kbd, wait if none
	mov	ah, 1			; get only if kbd exists, check
	int	I_KBD
	jnz	gk_10			; kbd exists, get it
	mov	ax, 0ffffH		; return none
	jmp	short gk_end
gk_10:
	xor	ah, ah
	int	I_KBD
gk_end:
	return
ENDF getkbd

FUNCTION getkbdx
	entry
	cmp	[bp].gk_wait, 0
	jnz	gkx_10			; get kbd, wait if none
	mov	ah, 11H			; get only if kbd exists, check
	int	I_KBD
	jnz	gkx_10			; kbd exists, get it
	mov	ax, 0ffffH		; return none
	jmp	short gkx_end
gkx_10:
	mov	ah, 10H
	int	I_KBD
gkx_end:
	return
ENDF getkbdx

;~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
; FUNCTION	get shift status
; SYNTAX	(WORD)chkkbd(void)
; RETURN
;	ah = press status (extended only)
;	 ________________________________________________________
;	/ SysRq / Cap / Num / Scr / AltR / CtrlR / AltL / CtrlL /
;	~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
;	al = lock/press status
;	 ___________________________________________________________
;	/ Ins / Cap / Num / Scr / Alt(s) / Ctrl(s) / ShftL / ShftR /
;	~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
;;
FUNCTION chkkbd
	mov	ah, 2
	int	I_KBD
	xor	ah, ah		; reserved
	ret
ENDF chkkbd

FUNCTION chkkbdx
	mov	ah, 12H
	int	I_KBD
	ret
ENDF chkkbdx

;*****************************************************************************
SUBTTL		Video Interrupt (10H) functions

;~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
; NAME		write teletype
; SYNTAX	(void)putvdo(char)
;;
FUNCTION putvdo
@putvdo STRUC
		dw	ARG_GAP dup(?)
 putvdo_what	dw	?
@putvdo ENDS
	entry
	mov	al, byte ptr [bp].putvdo_what
	mov	ah, 0eH
	int	I_VDO
	return
ENDF putvdo

;~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
; NAME		write character at current cursor position
; SYNTAX	(void)fillvdo(char, WORD, int)
;;
FUNCTION fillvdo
@fillvdo STRUC
		dw	ARG_GAP dup(?)
 fillvdo_what	dw	?
 fillvdo_len	dw	?
 fillvdo_how	dw	?		; (how >=0)? (BYTE)attribute
@fillvdo ENDS
	entry
	mov	bx, [bp].fillvdo_how
	or	bx, bx
	mov	ah, 0ah			;= write char
	js	fv10
	dec	ah			;= write attr/char
fv10:
	mov	cx, [bp].fillvdo_len
	mov	bh, VDO_PAGE
	mov	al, byte ptr [bp].fillvdo_what
	int	I_VDO
	return
ENDF fillvdo

;~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
; NAME		set cursor position using combine row-column
; SYNTAX	(void)setloc(WORD)
;;
FUNCTION setloc
@setloc STRUC
		dw	ARG_GAP dup(?)
 loc_where	dw	?
@setloc ENDS
	entry
	mov	dx, [bp].loc_where
	mov	bh, VDO_PAGE
	mov	ah, 2
	int	I_VDO
	return
ENDF setloc

;~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
; NAME		set cursor position using separate row-column
; SYNTAX	(void)setloc2(WORD, WORD)
;;
FUNCTION setloc2
@setloc2 STRUC
		dw	ARG_GAP dup(?)
 loc_row	dw	?	;/ accessed as BYTE
 loc_col	dw	?	;\
@setloc2 ENDS
	entry
	mov	dh, byte ptr [bp].loc_row
	mov	dl, byte ptr [bp].loc_col
	mov	bh, VDO_PAGE
	mov	ah, 2
	int	I_VDO
	return
ENDF setloc2

;~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
; NAME		read cursor position
; SYNOPSIS	(WORD)getloc = row.col
;;
FUNCTION getloc
	mov	bh, VDO_PAGE
	mov	ah, 3
	int	I_VDO
	mov	ax, dx
	ret
ENDF getloc

;~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
; NAME		disable/enable cursor
; SYNOPSIS	(WORD)setcursor(int) = row.col
;;
CURSOR_DISABLE	equ 00100000B

FUNCTION setcursor
@setcursor STRUC
		dw	ARG_GAP dup(?)
 setcsr_how	dw	?		; non-zero/zero
@setcursor ENDS
	entry
	mov	bh, VDO_PAGE
	mov	ah, 3
	int	I_VDO
	cmp	word ptr [bp].setcsr_how, 0
	jz	setcsr_0
	and	ch, not CURSOR_DISABLE
	jmp	short setcsr_end
setcsr_0:
	or	ch, CURSOR_DISABLE
setcsr_end:
	mov	ah, 1
	int	I_VDO
	mov	ax, dx
	return
ENDF setcursor

END

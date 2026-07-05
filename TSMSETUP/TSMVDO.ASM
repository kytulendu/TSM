PAGE		80, 120			; for 1/8" line-spacing
TITLE		TSM/L : Thai System Manager /Library
SUBTTL		tsmvdo : set/get TSM video mode
; FILE		tsmvdo.asm
; REFER		tsml (MAKE)
; CREATE	FEB.01/87 -- VI S.prasit
; SYSTEM	MS-DOS 3.20
; REQUIRE	TSM, AT8708 char-set
; MAKE		masm /Mx ...
; REMARK
;	1	depend on TSM (vdo)
;
; SYNOPSIS	(void)tsmvdo(int, VDO_ARG*)
;;
INCLUDE		msc.equ
INCLUDE		tsml.equ

;~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
FUNCTION tsmvdo
@tsmvdo STRUC
		dw	ARG_GAP dup(?)
 tsmvdo_which	dw	?		; (which)? set: get
 tsmvdo_what	dw	ARG_PTR dup(?)
@tsmvdo ENDS
	entry
	cmp	[bp].tsmvdo_which, 0
	jnz	tsmvdo10
	mov	bx, 100H						;1
	mov	ax, 0e701H						;1
	int	MUX_INT
IFDEF FAR_D
	les	bx, dword ptr [bp].tsmvdo_what
	mov	byte ptr es:[bx].vdo_handle, dh
	mov	byte ptr es:[bx].vdo_mode, dl
	mov	es:[bx].vdo_option, cx
ELSE
	mov	bx, [bp].tsmvdo_what
	mov	byte ptr [bx].vdo_handle, dh
	mov	byte ptr [bx].vdo_mode, dl
	mov	[bx].vdo_option, cx
ENDIF
	jmp	short tsmvdo_end

tsmvdo10:
IFDEF FAR_D
	les	bx, dword ptr [bp].tsmvdo_what
	mov	dh, byte ptr es:[bx].vdo_handle
	mov	dl, byte ptr es:[bx].vdo_mode
	mov	cx, es:[bx].vdo_option
ELSE
	mov	bx, [bp].tsmvdo_what
	mov	dh, byte ptr [bx].vdo_handle
	mov	dl, byte ptr [bx].vdo_mode
	mov	cx, [bx].vdo_option
ENDIF
	mov	bx, 101H						;1
	mov	ax, 0e701H						;1
	int	MUX_INT
	mov	al, dl
	xor	ah, ah
	int	10H
tsmvdo_end:
	return
ENDF tsmvdo

END

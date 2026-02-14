PAGE		80, 120			; for 1/8" line-spacing
TITLE		TSM/L : Thai System Manager /Library
SUBTTL		tsm&lib : TSM-library interface
; FILE		tsm&lib.asm
; RELATE	libjmp.asm
; CREATE	JAN.13/87 -- VI S.prasit
; SYSTEM	MS-DOS 3.20
; REQUIRE	TSM, AT8708 char-set
; USE		masm 4.00
; REMARK
;	1	depend on TSM
;
; This is a part of TSM mother-module.  It contains interrupt routines
; necessary for interfacing between application and TSM/l via TSM.
;;

INCLUDE		tsm.inc							;1
IFDEF debug								;1
 INCLUDE	tsm&lib.pub
ENDIF

LIB_NO		equ 0
LIB_YES		equ not 0

s_pointer STRUC			; pointer variable
 ofs		dw	?
 sgm		dw	?
s_pointer ENDS

;*****************************************************************************
CODE SEGMENT byte public 'CODE'						;1
ASSUME cs: CODE, ds: CODE						;1

tsml_release	dw	0
tsml_vector	s_pointer <>

;~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
; NAME		lib_hello
; FUNCTION	get installed state of TSM/l
; RELATE	hello_lib, hello_tsml
; ENTRY
;	ah.al	tsm_mux_id.00
;	bh	tsm_lib_id
; RETURN
;	ax	YES (lib_hello exists, whether installed or not)
;	bx	release (major.minor, 0 = not installed)
;	es:di	vector to library-dispatcher
;;
lib_hello PROC near
PUBLIC lib_hello
	les	di, tsml_vector
	mov	ax, tsml_release	; mov bx, tsml_release		;1
	mov	[bp].p_es, es						;1
	mov	[bp].p_di, di						;1
	mov	[bp].p_bx, ax						;1
	mov	[bp].p_al, LIB_YES						;1
	ret
lib_hello ENDP

;~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
; NAME		lib_keep
; FUNCTION	install/uninstall TSM/l
; RELATE	keep_lib
; ENTRY
;	ah.al	tsm_mux_id.01
;	bh	tsm_lib_id
;	ch.cl	release (major.minor, 0 = uninstall)
;	es:di	vector to library-dispatcher
; RETURN	none
;;
lib_keep PROC near
PUBLIC lib_keep
	jcxz	lib_keep00		; (cx)? install: uninstall
	mov	tsml_vector.sgm, es
	mov	tsml_vector.ofs, di
	mov	tsml_release, cx
	ret
lib_keep00:
	xor	ax, ax
	mov	tsml_release, ax
	mov	tsml_vector.ofs, ax
	mov	tsml_vector.sgm, ax
	ret
lib_keep ENDP

CODE ENDS								;1
END

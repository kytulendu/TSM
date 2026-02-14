PAGE		80, 120			; for 1/8" line-spacing
TITLE		TSM/L : Thai System Manager /Library
SUBTTL		cxlat : character translate
; FILE		cxlat.asm
; REFER		tsml (MAKE), cxlat.doc
; CREATE	NOV.23/87 -- VI S.prasit
; SYSTEM	MS-DOS 3.20
; REQUIRE	TSM, AT8708 char-set
; MAKE		masm /Ml /Mx ...
; REMARK
;	1	offset by 'mov' is relative from SEGMENT
;		offset by 'lea' is relative from GROUP
;
; SYNTAX	(int)cxlat(char)
; RETURN	character group
;;
INCLUDE		msc.equ
INCLUDE		tsml.equ

;*****************************************************************************
_DATA SEGMENT word public 'DATA'

cxlat_table LABEL byte
	db	20H dup(NUL)			; 00..1f
	db	ALL, 7 dup(ETC)			; SPC ! " # $ % & '
	db	5 dup(ETC), ALL, 2 dup(ETC)	; ( ) * + , - . /
	db	10H dup(ETC)			; 0..9 : ; < = > ?
	db	20H dup(ETC)			; @ A..Z [ \ ] ^ _
	db	1fH dup(ETC), NUL		; ` a..z { | } ~ DEL
	db	20H dup(ETC)			; 80..9f
	db	0eH dup(ALL), 3 dup(TX2)	; a0..ad CHDA, PTAK, THAN
	db	13H dup(ALL)			; b1..c3
	db	TX1, ALL, TX1, 8 dup(ALL), ETC	; RUE LING LUE c7..ce PIYAL
	db	BV1, OV2, BV2, BV3		; AA PAD AH AM
	db	OV1, 3 dup(OV2)			; II EE UE EU
	db	UV1, UV2, UAC			; UU OO NIKHIT
	db	5 dup(ETC)			; T_O/MUAN/MLAI/OI BAHT
	db	2 dup(FV1), 3 dup(FV2)		; MI_A/AE/O/MUAN/MLAI
	db	BV2, ETC			; AH2 MI_YMOK
	db	TA2, 4 dup(TA1)			; MI_8/1/2/3/4
	db	OA2, OA1, 2 dup(ETC)		; TNTKHT NIKHIT YAMKRN FONG
	db	10H dup(ETC)			; T_0..9 UNGKAN KOMUTR fc..ff

_DATA ENDS

;*****************************************************************************
;~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
FUNCTION cxlat
@cxlat STRUC
		dw	ARG_GAP dup(?)
 what		dw	?		; char
@cxlat ENDS
	entry
IFDEF FAR_D
	push	ds
	mov	bx, DGROUP
	mov	ds, bx
ENDIF
	mov	al, byte ptr [bp].what
	lea	bx, cxlat_table						;1
	xlat
	xor	ah, ah
IFDEF FAR_D
	pop	ds
ENDIF
	return
ENDF cxlat

END

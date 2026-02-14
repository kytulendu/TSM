PAGE	60,132
TITLE	Check Video Adapter type program
;
;	CHKVDO.ASM - Check video adapter in system routines.
;
;	Create: 21 Jan 1991 by Supoat Satirapiputkun
;
;	int CheckVideo( void )		- check video type in system
;	int CheckMonitor( void )	- check monitor type in system
;	int CheckTSM( void )		- check TSM installed ?
;	void SetModeTSM( int mode )	- Set video mode (normal | refresh)
;	void SetFontTSM( int font )	- Set video font (eng | thai )
;

;
;	C callable header
;
_TEXT           SEGMENT BYTE PUBLIC 'CODE'
                assume cs:_TEXT

;
; C prototype:	int CheckVideo( void );
; Return value:
;		0	=	Unsupported video type
;		1	=	Thai card type TGA II,III,4 (default)
; 		2	=	MCGA
; 		3	=	VGA
; 		4	=	EGA
; 		5	=	EGA Plus (no longer supported)
;		6	=	Thai card TGA Plus
; 		7	=	VGA LCD (Acer 1100 LX)
;	
		PUBLIC	_CheckVideo
_CheckVideo	PROC
		push	bp
		mov	bp,sp

		push	si
		push	di
		push	ds
		push	es

		call	check_video_type	;internal reoutine
		jnc	ReturnVideo

		;
		;	Set unsupported code
		;
		xor	cx,cx
ReturnVideo:
		xor	ah,ah			;make integer
		mov	al,ch			;Return video type code in CH

		pop	es
		pop	ds
		pop	di
		pop	si
		pop	bp
		ret
_CheckVideo	ENDP

;
; C prototype:	int CheckMonitor( void );
; Return value:
;		0	=	Monochrome monitor
;		1	=	Color monitor
;	
		PUBLIC	_CheckMonitor
_CheckMonitor	PROC
		push	bp
		mov	bp,sp

		push	si
		push	di
		push	ds
		push	es

		call	check_video_type	;internal reoutine
		jnc	ReturnMonitor

		;
		;	Set unsupported code
		;
		xor	cx,cx
ReturnMonitor:
		xor	ah,ah			;make integer
		mov	al,cl			;Return monitor type code

		pop	es
		pop	ds
		pop	di
		pop	si
		pop	bp
		ret
_CheckMonitor	ENDP


;
; C prototype:	int CheckTSM( void );
; Return value:
;		0	=	if TSM not present
;		non-zero=	TSM version number
;
		PUBLIC	_CheckTSM
_CheckTSM	PROC
		push	bp
		mov	bp,sp

		push	si
		push	di
		push	ds
		push	es

		mov	ah,0E7h			;_TSM_MUX_NUM
		mov	al,000h			;_S_GET_INSTALLED_STATE
		mov	bh,000h			;_SYS_CHANNEL_NUM
		int	2Fh

		;
		;	Return AL = Install state
		;	       BX = TSM VERSION # (DOS format)
		cmp	al, 0ffh			;set return flag.
		je	ReturnTSM


		;
		;	Set error code
		;
		xor	bx,bx

ReturnTSM:
		mov	ax,bx
		xchg	ah,al			;make integer format

		pop	es
		pop	ds
		pop	di
		pop	si
		pop	bp
		ret
_CheckTSM	ENDP

;
; C prototype:	void SetModeTSM( int video_mode );
;	video mode
;		0	=	select ENGLISH mode
;		1	=	select THAI 25 Line mode (Refresh)
;
		PUBLIC	_SetModeTSM
_SetModeTSM	PROC
		push	bp
		mov	bp,sp

		push	si
		push	di
		push	ds
		push	es

		mov	ax,[bp+4]		;Get selection
		mov	dh,al			;set in DH

		mov	ah,0E7h			;_TSM_MUX_NUM
		mov	al,003h			;Select current video mode
		mov	bh,001h
		mov	bl,001h
		int	2Fh

		pop	es
		pop	ds
		pop	di
		pop	si
		pop	bp
		ret
_SetModeTSM	ENDP


;
; C prototype:	void SetFontTSM( int font_mode );
;	video mode
;		0	=	select ENGLISH font
;		1	=	select THAI font (8 line)
;
		PUBLIC	_SetFontTSM
_SetFontTSM	PROC
		push	bp
		mov	bp,sp

		push	si
		push	di
		push	ds
		push	es

		mov	ax,[bp+4]		;Get selection
		mov	dh,al			;set in DH

		mov	ah,0E7h			;_TSM_MUX_NUM
		mov	al,004h			;Select current video font
		mov	bh,001h
		mov	bl,001h
		int	2Fh

		pop	es
		pop	ds
		pop	di
		pop	si
		pop	bp
		ret
_SetFontTSM	ENDP


;
; Video constants
;
TGA_DEVICE	=	1		;Thai card type TGA II,II,4
MCGA_DEVICE	=	2	
VGA_DEVICE	=	3
EGA_DEVICE	=	4	
;EGAP_DEVICE	=	5		;no longer support
TGAP_DEVICE	=	6		;Thai card type TGA PLUS
LCD_DEVICE	=	7		;VGA LCD
TOTAL_DEVICE	=	7

MONO_MONITOR	=	0
COLOR_MONITOR	=	1

VIDEO_NOT_SUPPORT	=	0
VIDEO_SUPPORT		=	1

;==============================================================================
;
;	Check TGA PLUS :- Check TGA PLUS adapter in system
;	return zero flag if TGA PLUS presents
;
;==============================================================================
MDA_INDEX	=	03B4h		;CRT controller index register port
MDA_STATUS	=	03BAh		;Status port
MDA_SEG 	=	0b000h    	;Monochrome Display Adapter Segment

ID_MASK		=	30h
ID_CODE		=	10h
P3F_PORT	=	3fh

in_p3f		proc	near
		push	dx
		mov	dx,MDA_INDEX
		mov	al,P3F_PORT
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		in	al,dx
		pop	dx
		ret
in_p3f		endp

out_p3f		proc	near
		push	dx
		push	ax
		mov	dx,MDA_INDEX
		mov	al,P3F_PORT
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx
		pop	ax
		out	dx,al
		pop	dx
		ret
out_p3f		endp

; return carry flag clear if TGA PLUS CARD
check_p3f	proc	near
		call	in_p3f
		push	ax			;Save current port value

		mov	ah,al
		and	ax,7f7fh		;clear protect page bit
		and	ax,9f9fh		;cut reserved bit
		cli
		call	out_p3f
		call	in_p3f
		sti
		and	ax,9f9fh		;cut reserved bit
		cmp	ah,al
		jne	check_p3f_err

		push	es
		mov	di,MDA_SEG
		mov	es,di
		mov	di,(80*25*2 + 1)	;not visible area
		and	al,7fh			;clear protect bit

		cli
		call	out_p3f
		xchg	al,es:[di]		;Test Write
		xchg	al,es:[di]		;And recall value
		call	in_p3f
		sti

		pop	es
		test	al,80h			;Is protect bit set?		
		jz	check_p3f_err
		
		pop	ax
		call	out_p3f
		clc
		ret
check_p3f_err:
		pop	ax
		call	out_p3f
		stc
		ret

check_p3f	endp

check_tgap	proc	near
		push	dx
		push	ax

		mov	dx,MDA_STATUS
		in	al,dx
		and	al,80h			;Save bit 7 for next test
		mov	ah,al

		mov	cx,8000h		;set counter
check_tgap_1:
		in	al,dx			;take another reading
		and	al,80h			;again save bit 7
		cmp	al,ah
		jne	check_tgap_2
		loop	check_tgap_1
		jmp	check_tgap_3		;Not TGA PLUS

check_tgap_2:	;
		;	If bit 7 changes,then 
		;	It must be Normal Hercules Card
		;
		in	al,dx			;test for GB112
		and	al,ID_MASK		;clear all but bit 4 and 5

		cmp	al,ID_CODE		;test ID bit
		jne	check_tgap_3		;Not TGA PLUS
		
		;
		;	If found Hercules Plus, continue chekc for TGA PLUS
		;	Set zero flag if TGA PLUS
		;
		call	check_p3f		;check THAI Port
		jc	check_tgap_3
		xor	ax,ax
		jmp	check_tgap_x
		
check_tgap_3:	;
		;	Clear zero flag if not TGA PLUS
		or	ax,-1
check_tgap_x:	;
		pop	ax
		pop	dx
		ret
check_tgap	endp
		
;==============================================================================
;
;	Check VGA LCD :- Check VGA LCD adapter in system
;	return zero flag if LCD presents
;
;==============================================================================
VGA_CRT_CO_INDEX	=	03D4h

check_lcd	proc	near
		push	ax
		push	bx
		push	cx
		push	dx

		;
		;	If current adapter is VGA, continue check for
		;	Eagle VGA 610/620 ship by condition
		;	(index port 0Ch) xor (index port 1Fh) == 0ECh
		;
		mov	dx,VGA_CRT_CO_INDEX	;index port 03D4
		mov	al,01Fh			;Eagle VGA Identification reg
		out	dx,al
		jmp	short $+2		;DELAY
		
		inc	dx			;data port
		in	al,dx			;read port
		mov	cl,al			;save

		dec	dx			;back to index port
		mov	al,0Ch			;Screen start high byte
		out	dx,al
		jmp	short $+2		;DELAY
		
		inc	dx			;data port
		in	al,dx			;read port
		xor	al,cl
		cmp	al,0ECh			;check signature
		jnz	check_lcd_x		;no exit

		;
		;	Next check LCD display attached
		;	by read (index port 0C2) bit 3-2 == 01
		;
		mov	dx,03C4h		;Eagle Extened port
		mov	al,0C2h			;LCD control register 2
		out	dx,al
		jmp	short $+2		;DELAY

		inc	dx			;data port
		in	al,dx			;read port
		and	al,00001100b
		cmp	al,00000100b		;Is LCD ?
		jne	check_lcd_x		;no exit

		;
		;	Because some Acer VGA with Analog monitor
		;	can pass this test and we couldn't get the
		;	actual Acer LX (VGA LCD). so we continue to
		;	check BIOS return value by call INT 10h with
		;	AX = 1200h and BX = 0080h (we have seen from LCD.COM)
		;	and BIOS will AX = 8003h. we hope that we can get 
		;	more technical manuals.
		;
		mov	ax,1200h
		mov	bx,0080h
		int	10h
		cmp	ax,8003h

		;
		;	Return zero flag if found
		;
check_lcd_x:
		pop	dx
		pop	cx
		pop	bx
		pop	ax		
		ret
check_lcd	endp


;==============================================================================
;
;	Find Video Type :- Check Video Adapter in system
;	Input : AH = display code
;
;==============================================================================
find_video_type	proc	near
		cmp	ah,7		;VGA + MONOCHROME
		jne	find_video_type_1
		mov	ch,VGA_DEVICE
		mov	cl,MONO_MONITOR
		jmp	find_video_type_ok

find_video_type_1:
		cmp	ah,8		;VGA + COLOR
		jne	find_video_type_2
		mov	ch,VGA_DEVICE
		mov	cl,COLOR_MONITOR
		jmp	find_video_type_ok

find_video_type_2:
		cmp	ah,0bh		;MCGA + MONOCHROME
		jne	find_video_type_3
		mov	ch,MCGA_DEVICE
		mov	cl,MONO_MONITOR
		jmp	find_video_type_ok
				
find_video_type_3:
		cmp	ah,0ch		;MCGA + COLOR
		jne	find_video_type_4
		mov	ch,MCGA_DEVICE
		mov	cl,COLOR_MONITOR
		jmp	find_video_type_ok

find_video_type_4:
		cmp	ah,05h		;EGA + MONOCHROME
		jne	find_video_type_5
		mov	ch,EGA_DEVICE
		mov	cl,MONO_MONITOR
		jmp	find_video_type_err
				
find_video_type_5:
		cmp	ah,04h		;EGA + COLOR
		jne	find_video_type_6
		mov	ch,EGA_DEVICE
		mov	cl,COLOR_MONITOR
		jmp	find_video_type_ok

find_video_type_6:
find_video_type_err:
		mov	al,VIDEO_NOT_SUPPORT
		ret

find_video_type_ok:
		mov	al,VIDEO_SUPPORT
		ret

find_video_type	endp


;==============================================================================
;
;	Check Video Type :- Check Video Adapter in system
;	return ch = video type
;	       cl = monitor type
;
;==============================================================================
check_video_type	proc	near
		;
		;	CHECK VGA
		;
		mov	ah,1ah		;Read Display Code
		mov	al,00h
		int	10h
		xor	cx,cx
		cmp	al,1ah
		je	check_video_type_1
		jmp	check_video_type_3

check_video_type_1:
		call	check_lcd
		jz	check_video_type_2a

		mov	ah,bl		;Check Active Display code
		call	find_video_type
		cmp	al,VIDEO_SUPPORT
		jne	check_video_type_2
		jmp	check_video_type_20

check_video_type_2:
		mov	ah,bh		;Check Alternate Display code
		call	find_video_type
		jmp	check_video_type_20

check_video_type_2a:
		;
		;	VGA LCD DEVICE
		;
		mov	ch,LCD_DEVICE
		mov	cl,MONO_MONITOR
		mov	al,VIDEO_SUPPORT
		jmp	check_video_type_20

check_video_type_3:
		;
		;	CHECK EGA
		;
		mov	ah,12h			;Get EGA info.
		mov	bl,10h
		int	10h
		cmp	bl,10h
		jne	check_video_type_4
		jmp	check_video_type_6

check_video_type_4:
		cmp	bh,00h
		jne	check_video_type_5
		mov	ch,EGA_DEVICE
		mov	cl,COLOR_MONITOR
		mov	al,VIDEO_SUPPORT
		jmp	check_video_type_20
				
check_video_type_5:
		mov	ch,EGA_DEVICE
		mov	cl,MONO_MONITOR
		mov	al,VIDEO_NOT_SUPPORT
		jmp	check_video_type_20
		
check_video_type_6:
		;
		;	Check TGA PLUS
		;
		call	check_tgap
		jnz	check_video_type_7
		mov	ch,TGAP_DEVICE
		mov	cl,MONO_MONITOR
		mov	al,VIDEO_SUPPORT
		jmp	check_video_type_20
		
check_video_type_7:
		;
		;	ASSUME TGA DEVICE
		;
		;	TGA CARD
		;
		mov	ch,TGA_DEVICE
		mov	cl,MONO_MONITOR
		mov	al,VIDEO_SUPPORT

check_video_type_20:
		cmp	al,VIDEO_SUPPORT
		je	check_video_type_x

		stc				;Video error.
		ret

check_video_type_x:
		clc				;Video OK.
		ret

check_video_type	endp

_TEXT           ENDS
;* end of program *
		END




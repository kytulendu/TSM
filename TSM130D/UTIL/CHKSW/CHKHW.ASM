page	60,132
TITLE	CHKHW.ASM --- Check hardware for TSM installation.

;==============================================================================
;
;	Defineing CRT Controller port address for MDA (Monochrome)
;
;==============================================================================

MDA_INDEX	=	03B4h		;CRT controller index register port
MDA_DATA	=	03B5h		;CRT controller data register port
MDA_MODE	=	03B8h		;Mode control port
MDA_STATUS	=	03BAh		;Status port
MDA_CONFIG	=	03BFh		;Configuration switch port
MDA_SEG 	=	0b000h    	;Monochrome Display Adapter Segment

TGA_DEVICE	=	1		;Thai card type TGA II,II,4
MCGA_DEVICE	=	2	
VGA_DEVICE	=	3
EGA_DEVICE	=	4	
EGAP_DEVICE	=	5
TGAP_DEVICE	=	6		;Thai card type TGA PLUS

MONO_MONITOR	=	0
COLOR_MONITOR	=	1

ID_MASK		=	30h
ID_CODE		=	10h
P3F_PORT	=	3fh

VIDEO_NOT_SUPPORT	=	0
VIDEO_SUPPORT		=	1

PRINT_STRING		=	09h	;Print string
VIDEO_INT		=	10h
DOS			=	21h  	;DOS interrupt

code		segment para public 'code'
		assume	cs:code, ds:code
		org	100h
start:
		mov	ax,cs
		mov	ds,ax

;==============================================================================
;
;	Check Video Type :- Check Video Adapter in system
;
;==============================================================================
		mov	ah,1ah		;Read Display Code
		mov	al,00h
		int	VIDEO_INT
		xor	cx,cx
		cmp	al,1ah		
		je	check_video_type_1
		jmp	check_video_type_3

check_video_type_1:
		mov	ah,bl		;Check Active Display code
		mov	al,VIDEO_NOT_SUPPORT
		call	find_video_type
		or	al,al
		je	check_video_type_2
		jmp	check_video_type_20

check_video_type_2:
		mov	ah,bh		;Check Alternate Display code
		mov	al,VIDEO_NOT_SUPPORT
		call	find_video_type
		jmp	check_video_type_20

check_video_type_3:
		;
		;	CHECK EGA
		;
		mov	ah,12h			;Get EGA info.
		mov	bl,10h
		int	VIDEO_INT
		cmp	bl,10h
		jne	check_video_type_4
		jmp	check_video_type_6

check_video_type_4:
		cmp	bh,00h
		jne	check_video_type_5
;		mov	ch,EGA_DEVICE
;		mov	cl,COLOR_MONITOR
		mov	al,EGA_DEVICE
		jmp	check_video_type_20
				
check_video_type_5:
;		mov	ch,EGA_DEVICE
;		mov	cl,MONO_MONITOR
		mov	al,EGA_DEVICE
		jmp	check_video_type_20
		
check_video_type_6:
		;
		;	Check TGA PLUS
		;
		call	check_tgap
		jnz	check_video_type_7
;		mov	ch,TGAP_DEVICE
;		mov	cl,MONO_MONITOR
		mov	al,TGAP_DEVICE
		jmp	check_video_type_20
		
check_video_type_7:
		;
		;	ASSUME TGA DEVICE
		;
		;	TGA CARD
		;
;		mov	ch,TGA_DEVICE
;		mov	cl,MONO_MONITOR
		mov	al,TGA_DEVICE

check_video_type_20:
check_video_type_x:
		mov	ah,4ch
		int	DOS

;==============================================================================
;
;	Check TGA PLUS :- Check TGA PLUS adapter in system
;	return zero flag if TGA PLUS presents
;
;==============================================================================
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
		cli
		call	out_p3f
		call	in_p3f
		sti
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

find_video_type	proc	near
		cmp	ah,7		;VGA + MONOCHROME
		jne	find_video_type_1
;		mov	ch,VGA_DEVICE
;		mov	cl,MONO_MONITOR
		mov	al,VGA_DEVICE
		jmp	find_video_type_ok
				
find_video_type_1:
		cmp	ah,8		;VGA + COLOR
		jne	find_video_type_2
;		mov	ch,VGA_DEVICE
;		mov	cl,COLOR_MONITOR
		mov	al,VGA_DEVICE
		jmp	find_video_type_ok

find_video_type_2:
		cmp	ah,0bh		;MCGA + MONOCHROME
		jne	find_video_type_3
;		mov	ch,MCGA_DEVICE
;		mov	cl,MONO_MONITOR
		mov	al,MCGA_DEVICE
		jmp	find_video_type_ok
				
find_video_type_3:
		cmp	ah,0ch		;MCGA + COLOR
		jne	find_video_type_4
;		mov	ch,MCGA_DEVICE
;		mov	cl,COLOR_MONITOR
		mov	al,MCGA_DEVICE
		jmp	find_video_type_ok

find_video_type_4:
		cmp	ah,05h		;EGA + MONOCHROME
		jne	find_video_type_5
;		mov	ch,EGA_DEVICE
;		mov	cl,MONO_MONITOR
		mov	al,EGA_DEVICE
		jmp	find_video_type_err
				
find_video_type_5:
		cmp	ah,04h		;EGA + COLOR
		jne	find_video_type_6
;		mov	ch,EGA_DEVICE
;		mov	cl,COLOR_MONITOR
		mov	al,EGA_DEVICE
find_video_type_6:
find_video_type_err:
find_video_type_ok:
		ret

find_video_type	endp

code		ends
		end	start


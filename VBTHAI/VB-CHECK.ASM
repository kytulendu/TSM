PAGE	60,132
TITLE	Check Video Adapter type program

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
		mov	ah,bl		;Check Active Display code
		call	find_video_type
		cmp	al,VIDEO_SUPPORT
		jne	check_video_type_2
		jmp	check_video_type_20

check_video_type_2:
		mov	ah,bh		;Check Alternate Display code
		call	find_video_type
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
check_video_type_x:
		ret

check_video_type	endp

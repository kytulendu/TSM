;============================================================================
;
;	Module	: VBTHAI.ASM
;	Purpose : Provide Video Graphics Routines for Turbo Pascal 6.0
;
;	Written by	: Supoat Satirapiputkun
;
;============================================================================
include	vb.inc

VB_TEXT		segment public byte
		assume	cs:VB_TEXT,ds:VB_TEXT,es:NOTHING

include vb-comon.asm
.XLIST
include vb-fc10.asm
include vb-fc12.asm
include vb-fc17.asm
include vb-fcsc.asm
.LIST
include vb-tga.asm
include vb-vga.asm
include vb-check.asm

;============================================================================
;
; procedure WriteVBChar(Ux, Y: Integer, Char: Char;
;			 Fsize, Fstyle, Uwidth: Integer);
;
WriteVBChar	proc	far
		public	WriteVBChar

		arg	Uwidth,Fstyle,Fsize:word, Char:byte, Y,Ux:word
		save_reg

		mov	ax,VB_TEXT
		mov	ds,ax
		assume	ds:VB_TEXT
		mov	ax,[Fsize]
		mov	ah,al
		mov	al,[Char]
		mov	di,[Fstyle]
		mov	bx,[Uwidth]
		mov	cx,[Ux]
		mov	dx,[Y]

		call	check_graphic_position		;Valid Position
		jc	write_char_x
		call	[write_char_ptr]

write_char_x:
		recall_reg
		ret     12
WriteVBChar	endp

;============================================================================
;
; procedure ClearVBEOL(Ux,Y: Integer);
; Cleear a row Y at column Ux to end of line
;
ClearVBEOL	proc	far
		public	ClearVBEOL
		arg	Y,Ux:word
		save_reg
		mov	ax,VB_TEXT
		mov	ds,ax
		assume	ds:VB_TEXT

		mov	cx,[Ux]
		mov	dx,[Y]

		call	check_graphic_position		;Valid Position
		jc	clear_row_x
		call	[clear_row_ptr]
clear_row_x:
		recall_reg
		ret	4
ClearVBEOL	endp

;============================================================================
;
; procedure ClearVBLine(Ux,Y,Ul: Integer);
; Cleear a row Y at column Ux to Ul unit
;
ClearVBLine	proc	far
		public	ClearVBLine
		arg	Ul,Y,Ux:word
		save_reg
		mov	ax,VB_TEXT
		mov	ds,ax
		assume	ds:VB_TEXT

		mov	cx,[Ux]
		mov	dx,[Y]

		call	check_graphic_position		;Valid Position
		jc	clear_lrow_x


		mov	ax,[Ul]
		add	ax,cx
		cmp	cx,MAX_SCREEN_UNIT
		jb	clear_lrow_1

		call	[clear_row_ptr]
		jmp	clear_lrow_x

clear_lrow_1:
		call	[clear_lrow_ptr]
clear_lrow_x:
		recall_reg
		ret	6
ClearVBLine	endp

;============================================================================
;
; procedure SetVBColor(Fg, Bg: Integer);
; Set foreground & background color for writing
;
;============================================================================
SetVBColor	proc	far
		public	SetVBColor
		arg	Bg,Fg:word
		save_reg

		mov	ax,VB_TEXT
		mov	ds,ax
		assume	ds:VB_TEXT

		mov	ax,[Bg]
		mov	bx,[Fg]
		mov	bh,al
		call	[set_color_ptr]

		recall_reg
		ret	4
SetVBColor	endp


;============================================================================
;
; procedure SetVBMode(Mode:Integer);
; Set write mode to be HGC or VGA,EGA,MCGA
;
;============================================================================
SetVBMode	proc	far
		public	SetVBMode
		arg	Mode:word
		save_reg

		mov	ax,VB_TEXT
		mov	ds,ax
		assume	ds:VB_TEXT

		;
		;	Select graphic mode
		;
		mov	ax,[Mode]
		cmp	al,0				;HGC
		jne	init_mode_1
		call	setup_tga
		call	init_gr_tga
		jmp	init_mode_x

init_mode_1:
		cmp	al,1				;EGA
		jne	init_mode_2
		call	setup_ega
		call	init_gr_ega
		jmp	init_mode_x

init_mode_2:
		cmp	al,2				;MCGA
		jne	init_mode_3
		call	setup_mcga
		call	init_gr_mcga
		jmp	init_mode_x

init_mode_3:
		cmp	al,3				;VGA
		jne	init_mode_4
		call	setup_vga
		call	init_gr_vga
		jmp	init_mode_x

init_mode_4:
init_mode_x:
		recall_reg

		ret	2
SetVBMode	endp


;============================================================================
;
; procedure DetectVBMode
;
DetectVBMode	proc	far
		public	DetectVBMode
		save_reg
		mov	ax,VB_TEXT
		mov	ds,ax
		assume	ds:VB_TEXT

		;	return ch = video type
		;	       cl = monitor type
		;
		call	check_video_type

		mov	video_type,ch
		mov	monitor_type,cl

		recall_reg

		;	Return value
		mov	al,cs:video_type
		xor	ah,ah
		ret
DetectVBMode	endp

;============================================================================
;
; procedure ExitVBMode
;
ExitVBMode	proc	far
		public	ExitVBMode
		save_reg
		mov	ax,VB_TEXT
		mov	ds,ax
		assume	ds:VB_TEXT

		mov	al,7
		cmp	video_type,TGA_DEVICE
		je	exit_vb_x

		mov	al,3
exit_vb_x:
		mov	ah,0		;set crt mode
		int	10h

		recall_reg
		ret
ExitVBMode	endp

;;test low level routine
;;include vb-test.asm

VB_TEXT		ends

;;		end	test_main
		end

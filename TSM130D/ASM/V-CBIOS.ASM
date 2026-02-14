page	60,132
Title	V-CBIOS.ASM --- Video Common Routine BIOS
;============================================================================
;
;
;	Program : V-CBIOS.ASM
;	Purpose : This module contains some common modules of BIOS
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: April 11, 1988
;	Last update	:
;
;
;	Tools		: MASM Version 5.0
;			: LINK Version 3.61
;
;
;	Compile Method	: MASM V-CBIOS;
;
;============================================================================

include tsm.inc
ifdef debug
include v-cbios.pub
endif

public	clear_screen
public	clear_screen_thai
public	clear_disp_page
public	move_dword

public	dds_bios
public	dds_abs0
public	position
public	beep
public	out_cx@ah
public	check_hide_cursor_ega

extrn	video_offset_table	:WORD
extrn	video_type		:BYTE
extrn	video_seg		:WORD
extrn	vc1_seg			:WORD
extrn	vc2_seg			:WORD
extrn	vc3_seg			:WORD
extrn	vc3_buffer_seg 		:WORD

code		segment public para 'code'
		assume	cs:code,ds:code

;=============================================================================
;
;	GET BIOS SEGMENT
;
;	This procedure load BIOS DATA segment to DATA segment
;
;	input	: NONE
;
;	output	: (DS)	- BIOS DATA segment
;
;=============================================================================
dds_bios	proc	near

		push	ax			;SAVE AX
		mov	ax,bios_data		;LOAD AX WITH BIOS DATA SEGMENT
		mov	ds,ax			;COPY TO DATA SEGMENT
		pop	ax			;RESTORE AX
		ret

dds_bios	endp

;=============================================================================
;
;	GET ABS0 SEGMENT
;
;	This procedure load ABS0 segment to DATA segment
;
;	input	: NONE
;
;	output	: (DS)	- ABS0 DATA segment
;
;=============================================================================
dds_abs0	proc	near

		push	ax			;SAVE AX
		mov	ax,abs0			;LOAD AX WITH BIOS DATA SEGMENT
		mov	ds,ax			;COPY TO DATA SEGMENT
		pop	ax			;RESTORE AX
		ret

dds_abs0	endp

;============================================================================
;
;	CLEAR SCREEN :- Clear screen for mormal mode
;	used in ega, mcga and vga only
;
clear_screen	proc	near
		push	ds
		call	dds_bios
		assume	ds:bios_data

		test	info,NOT_CLEAR_CRT
		jnz	clear_screen_x

		mov	dx,CGA_SEG
		mov	al,crt_mode
		cmp	al,COLOR_MODE_6
		jbe	clear_screen_1

		mov	dx,MDA_SEG
		cmp	al,MONOCHROME
		jz	clear_screen_1
		mov	dx,VGA_SEG

clear_screen_1:
		mov	es,dx
		mov	bx,0720h
		cmp	al,COLOR_MODE_4
		jb	clear_screen_2
		cmp	al,MONOCHROME
		jz	clear_screen_2
		sub	bx,bx

clear_screen_2:
		mov	cx,crt_len
		jcxz	clear_screen_x
		mov	cx,8000h
		cmp	dh,HIGH VGA_SEG
		jz	clear_screen_3
		mov	ch,40h

clear_screen_3:
		mov	ax,bx
		sub	di,di
		repz	stosw

clear_screen_x:
		pop	ds
		ret

clear_screen	endp

;============================================================================
;
;	CLEAR SCREEN THAI :- Clear screen Thai
;	always called after clear_scren
;
clear_screen_thai	proc	near
		push	ax
		push	cx
		push	di
		push	es
		cld

		mov	es,cs:video_seg 	;Clear Thai display page
		mov	cx,(8000h)/2
		mov	ax,0720h
		xor	di,di

		cmp	cs:video_type,TGAP_DEVICE
		jne	clear_screen_thai_1

		;
		;	For TGA PLUS only
		;
		mov	ax,0020h		;blank char in font 0
		mov	cx,(4000h)/2		;4 pages

clear_screen_thai_1:
		rep	stosw

		;
		;	Clear video screen Page 0 with normal attr
		;
		mov	es,cs:video_seg 	;Clear page 0
		mov	cx,CRT_BUF_SIZE/2
		mov	ax,0720h
		xor	di,di
		rep	stosw


		;
		;	Clear External Thai screen page buffer (at video ram)
		;
		mov	es,cs:vc3_seg
		mov	cx,CRT_BUF_SIZE/2
		mov	ax,0720h
		xor	di,di
		rep	stosw

		;
		;	Clear Internal Thai screen page buffer
		;
		mov	es,cs:vc1_seg
		mov	cx,CRT_BUF_SIZE/2
		mov	ax,0720h
		xor	di,di
		rep	stosw

		mov	es,cs:vc2_seg
		mov	cx,CRT_BUF_SIZE/2
		xor	ax,ax
		xor	di,di
		rep	stosw

;;
;; after TSM 1.20 Augst vc3_buffer used same area at vc1_seg
;; after TSM 1.30C vc3_buffer used same area at vc1_seg
;;
		mov	es,cs:vc3_buffer_seg
		mov	cx,CRT_BUF_SIZE/2
		mov	ax,0720h
		xor	di,di
		rep	stosw

		pop	es
		pop	di
		pop	cx
		pop	ax
		ret

clear_screen_thai	endp


;============================================================================
;
;	CLEAR DISPLAY PAGE :- Clear screen only display page to
;			      provent garbages on screen when change  mode
;
clear_disp_page	proc	near
		push	es
		push	ax
		push	di	
		push	cx
;;
;; fix bug on 15 Oct 1992 for TSM 1.30C
;; some machine such as AST note book Premium Excel 386SX/20
;; use RAM as video bios at C000h: but it attribue still RAM
;; so any program still can write to that location
;; So in previos version of TSM; clear_disp_page will clear
;; memory from B800h:0 to C000:7FFFh (why?)
;; So this routine must fix to clear only half segment
;;
		mov	es,cs:video_seg
		mov	di,cs:video_offset_table	;get top of display
		mov	cx,8000h	;half segment size
		mov	ax,es
		cmp	ax,CGA_SEG
		je	clear_disp_page_1
		mov	cx,-1		;else full segment size
clear_disp_page_1:
		sub	cx,di		;adjust size
		shr	cx,1		;use word store	
		mov 	ax,0		;clear value

		cld
		rep	stosw

		pop	cx
		pop	di
		pop	ax
		pop	es
		ret

clear_disp_page	endp


;============================================================================
;
;	MOVE DOBBLE WORD
;
move_dword	proc	near
		mov	cx,4
		repz	movsb
		ret
move_dword	endp

;============================================================================
;
;	POSITION :- Convert cursor position in AX to offset in AX
;
position	proc	near	
		push	ds
		push	bx		

		call	dds_bios
		assume	ds:bios_data

		mov	bx,ax		
		mov	al,ah			;Set Row in AL		
		mul	byte ptr crt_cols	;Multiply with column on row
		xor	bh,bh		
		add	ax,bx			;Add with column
		shl	ax,1			;Multiply 2 for attribute

		pop	bx		
		pop	ds
		ret

position	endp


;==============================================================================
;
;	BEEP
;
;	This procedure make speaker sound
;
;	input	: none
;
;	output	: Bell Sound
;
;==============================================================================
beep		proc	near

		push	ax			;SAVE REGISTER
		push	bx
		push	cx

		mov	bl,1			;TIME
		mov	al,10110110b		;SEL TIM 2,LSB,MSB,BINARY
		out	TIMER+3,al		;WRITE TIMER MODE REGISTER
		jmp	short $+2		;DELAY

		mov	ax,533h 		;DIVISOR FOR 1000HZ
		out	TIMER+2,al		;WRITE TIMER 2	CNT - LSB
		jmp	short $+2		;DELAY

		mov	al,ah
		out	TIMER+2,al		;WRITE TIMER 2	CNT - MSB
		jmp	short $+2		;DELAY

		in	al,PORT_B		;GET CURRENT SETTING OF PORT B
		jmp	short $+2		;DELAY
		mov	ah,al			;SAVE THAT SETTING
		or	al,03			;TURN SPEAKER
		out	PORT_B,al
		jmp	short $+2		;DELAY
		mov	cx,0000h		;SET COUNTER TO WAIT 500 MS

beep_1: 	loop	beep_1			;DELAY BEFORE TURN IT OFF
		dec	bl			;DELAY COUNTER EXPIRED ?
		jnz	beep_1			;NO, CONTINUE BEEP SPEAKER

		mov	al,ah			;RECOVER VALUE OF PORT
		out	PORT_B,al

		pop	cx
		pop	bx
		pop	ax
		ret

beep		endp


;==============================================================================
;
;	OUT CRT CONTROLLER
;
;	This procedure out value(word) to registers of CRT controller
;	On entry  :-
;		AH = Start to register to write
;		CH = High byte set value
;		CL = Low byte set value
;
;	output	: Register (AH)   <= (CH)
;		: Register (AH+1) <= (CL)
;
;==============================================================================
out_cx@ah	proc	near

		push	ds
		push	dx
		push	ax

		;
		;	LOAD ADDRESS OF 6845 BASE
		;
		call	dds_bios
		assume	ds:bios_data
		mov	dx,addr_6845		;ADDRESS REGISTER

		;
		;	SELECT 6845 REGISTER
		;
		mov	al,ah			;GET REGISTER ADDRESS
		out	dx,al			;RESISTER SELECT
		jmp	short $+2		;DELAY

		;
		;	SEND HIGH BYTE TO DATA PORT
		;
		inc	dx			;POINT TO DATA REGISTER
		mov	al,ch			;DATA HIGH BYTE
		out	dx,al			;OUT DATA TO DATA PORT
		jmp	short $+2		;DELAY

		;
		;	SELECT NEXT 6845 REGISTER
		;
		dec	dx			;POINT TO INDEX REGISTER
		mov	al,ah			;POINT TO NEXT REGISTER
		inc	al
		out	dx,al			;SELECT IT
		jmp	short $+2		;DELAY

		;
		;	SEND LOW BYTE TO DATA PORT
		;
		inc	dx			;POINT TO DATA PORT
		mov	al,cl			;OUT LOW BYTE
		out	dx,al

		;
		;	EXIT FROM SET 6845 REGISTER
		;
		pop	ax
		pop	dx
		pop	ds
		ret

out_cx@ah	endp

;==============================================================================
;
;	CHECK EGA HIDE CURSOR 
;
;	This procedure return EGA hide cursor value if current video is EGA
;	On entry  :-
;		CX = cursor type
;
;	output	: CX = hide cursor value
;
;==============================================================================
check_hide_cursor_ega	proc	near
;;		cmp	cs:video_type,EGAP_DEVICE
;;		je	check_hide_cursor_ega_1

		cmp	cs:video_type,EGA_DEVICE
		je	check_hide_cursor_ega_1

		ret				;Unchange value

check_hide_cursor_ega_1:
		mov	cx,1E00h
		ret

check_hide_cursor_ega	endp

code	ends
end

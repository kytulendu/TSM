page	60,132
Title	Video Thai Font 25 buffer
;============================================================================
;
;	Program 	: V-F25BUF.ASM
;	Module		: Vido Thai 8x16 Font
;	Purpose 	: 
;
;	Written by	: Supoat Satirapiputkun
;	Start date	: May 10, 1988
;
;	System		: PC DOS 3.1,3.3
;	Tools		: MASM Version 4.0
;			: LINK Version 3.51
;			: EXE2BIN Version 3.1
;
;	Compile Method	: MASM V-F25BUF;
;
;
;============================================================================

public	font25_thai_buf1
public	font25_thai_buf2

include tsm.inc
ifdef debug
include	v-f25buf.pub
endif

fontseg	segment para public 'code'
	assume ds:fontseg
;==============================================================================
;
;	Thai 25 font Buffer
;
;==============================================================================
ALIGN	16 ;make paragraph
font25_thai_buf1	label	byte
		db	256*FONT_SIZE dup(?)

font25_thai_buf2	label	byte
		db	256*FONT_SIZE dup(?)

fontseg	ends
;
end		



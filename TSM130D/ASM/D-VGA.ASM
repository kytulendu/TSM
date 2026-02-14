page	60,132
TITLE	D-VGA.ASM --- DUMMY MODULE FOR VGA
;============================================================================
;
;
;	Program : D-VGA.ASM
;	Purpose : This module is the dummy module of VGA.
;
;	Written by	: Supoat Satirapiputkun
;
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: May 16, 1988
;	Last update	: August 15, 1990
;
;============================================================================

include	tsm.inc			; common equates include file.
ifdef debug
include d-vga.pub
endif

public	video_enable			

public	video_entry_table_mcga
public	video_parms_mcga		

public	video_entry_table_lcd
public	video_parms_lcd

public	video_write_table_ega
public	video_entry_table_ega
public	video_parms_ega		

public	video_write_table_tga
public	video_entry_table_tga
public	video_parms_tga		

public	video_write_table_tgap
public	video_entry_table_tgap
public	video_parms_tgap		

public	video_write_table_irc
public	video_entry_table_irc
public	video_parms_irc

public	font8x14_thai		

public	set_ctype_ega

public	font25_thai_ega	    	
public	font25_thai_ega_ext	
public	total_ext_ega_cnt	

code		segment para public 'code'
		assume	cs:code, ds:code

video_enable			db	VGA_ENABLE

video_entry_table_mcga		label	word
video_parms_mcga		label	word

video_entry_table_lcd		label	word
video_parms_lcd			label	word

video_write_table_ega		label	word
video_entry_table_ega		label	word
video_parms_ega			label	word

video_write_table_tga		label	word
video_entry_table_tga		label	word
video_parms_tga			label	byte

video_write_table_tgap		label	word
video_entry_table_tgap		label	word
video_parms_tgap		label	byte

video_write_table_irc		label	word
video_entry_table_irc		label	word
video_parms_irc			label	byte

font8x14_thai			label	byte

set_ctype_ega	proc	near
set_ctype_ega	endp

code		ends

tmp_seg		segment para public 'code'

font25_thai_ega	    		label	byte
font25_thai_ega_ext		label	byte
total_ext_ega_cnt		label	byte

tmp_seg		ends
end




page	60,132
TITLE	D-IRC.ASM --- DUMMY MODULE FOR IRC
;============================================================================
;
;
;	Program : D-IRC.ASM
;	Purpose : This module is the dummy module of IRC.
;
;	Written by	: Supoat Satirapiputkun
;
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: May 16, 1988
;	Last update	: August 15,1990
;
;============================================================================

include	tsm.inc			; common equates include file.
ifdef debug
include d-irc.pub
endif

public	video_enable			

public	video_write_table_vga	
public	video_entry_table_vga	
public	video_parms_vga		

public	video_entry_table_mcga
public	video_parms_mcga	

public	video_entry_table_lcd
public	video_parms_lcd

public	video_write_table_ega	
public	video_entry_table_ega	
public	video_parms_ega		

public	video_write_table_tgap
public	video_entry_table_tgap	
public	video_parms_tgap		

public	video_write_table_tga
public	video_entry_table_tga	
public	video_parms_tga		

public	font25_thai_buf1	
public	font25_thai_buf2	
public	font8x14_thai		
public	font8x16_thai		

public	set_ctype_ega

public	font25_thai_vga	    	
public	font25_thai_vga_ext	
public	total_ext_vga_cnt	

public	font25_thai_ega	    	
public	font25_thai_ega_ext	
public	total_ext_ega_cnt	

code		segment para public 'code'
		assume	cs:code, ds:code

video_enable			db	IRC_ENABLE

video_write_table_vga		label	word
video_entry_table_vga		label	word
video_parms_vga			label	byte

video_entry_table_mcga		label	word
video_parms_mcga		label	byte

video_entry_table_lcd		label	word
video_parms_lcd			label	byte

video_write_table_ega		label	word
video_entry_table_ega		label	word
video_parms_ega			label	byte

video_write_table_tgap		label	word
video_entry_table_tgap		label	word
video_parms_tgap		label	byte

video_write_table_tga		label	word
video_entry_table_tga		label	word
video_parms_tga			label	byte

font25_thai_buf1		label	byte
font25_thai_buf2		label	byte
font8x14_thai			label	byte
font8x16_thai			label	byte

set_ctype_ega	proc	near
set_ctype_ega	endp

code		ends

tmp_seg		segment para public 'code'

font25_thai_vga	    		label	byte
font25_thai_vga_ext		label	byte
total_ext_vga_cnt		label	byte
font25_thai_ega	    		label	byte
font25_thai_ega_ext		label	byte
total_ext_ega_cnt		label	byte

tmp_seg		ends

end










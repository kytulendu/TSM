page	60,132
Title	TSM-V.ASM --- THAI VIDEO MANAGER MODULE OF THAI SYSTEM MANAGER.
;============================================================================
;
;
;	Program : TSM-V.ASM
;	Purpose : This module is the Thai Video Manager of TSM.
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: Sept 14, 1987
;	Last update	: Nov 23,1990
;
;
;	Tools		: MASM Version 4.0
;			: LINK Version 3.51
;
;
;	Compile Method	: MASM TSM-V;
;
;============================================================================

include tsm.inc 		;common equates include file.
ifdef debug
include	tsm-v.pub
endif

public	deactivate_TVM

public	V_get_TVM_installed_state
public	V_video_handle
public	V_video_vcb
public	V_video_mode
public	V_font_mode
public	V_check_blank
public	V_display_status
public	V_window_support
public	V_debug_support

extrn	return_code		:BYTE
extrn	deactivate_video	:NEAR
extrn	change_font		:NEAR
extrn	change_video		:NEAR
extrn	change_screen		:NEAR
extrn	load_font8		:NEAR
extrn	load_font25		:NEAR
extrn	request_update_screen	:NEAR
extrn	request_swap_screen	:NEAR
extrn	check_text_mode		:NEAR
extrn	control_sec_pos_adj	:NEAR
extrn	control_pos_adj_parm	:NEAR
extrn	compute_status_addr	:NEAR
extrn	beep			:NEAR

extrn	system_vcb		:BYTE
extrn	ccrt_mode		:BYTE
extrn	ecrt_mode		:BYTE
extrn	mode_option		:WORD
extrn	video_mode		:BYTE
extrn	font_mode		:BYTE
extrn	video_lock		:BYTE
extrn	font_lock		:BYTE
extrn	check_blank		:BYTE
extrn	chk_blk_cnt		:BYTE
extrn	chk_spe_cnt		:BYTE
extrn	chk_spe_ptr		:DWORD
extrn	chk_atb_cnt		:BYTE
extrn	chk_atb_ptr		:DWORD
extrn	chk_dbc_cnt		:BYTE
extrn	chk_dbc_ptr		:DWORD
extrn	vc1_seg			:WORD
extrn	vc2_seg			:WORD
extrn	vc3_seg			:WORD
extrn	disp_status		:BYTE
extrn	thai_posn		:WORD
extrn	numl_posn		:WORD
extrn	scrl_posn		:WORD
extrn	capl_posn		:WORD
extrn	inst_posn		:WORD
extrn	time_posn		:WORD
extrn	thai_attr		:BYTE
extrn	numl_attr		:BYTE
extrn	scrl_attr		:BYTE
extrn	capl_attr		:BYTE
extrn	inst_attr		:BYTE
extrn	time_attr		:BYTE

extrn	video_type		:BYTE
extrn	video_handle		:BYTE
extrn	current_vcb		:WORD
extrn	select_handle		:BYTE
extrn	select_mode		:BYTE
extrn	select_vcb		:WORD
extrn	select_option		:WORD
extrn	activate_flag		:BYTE
extrn	vcb_table		:WORD
extrn	vcb0			:WORD
extrn	vcb_max			:BYTE
extrn	pad_blank_table		:BYTE
extrn	vdo_prt_sync		:BYTE
extrn	enable_video_debuging	:BYTE


code		segment para public 'code'
		assume	cs:code,ds:code

subttl		check_handle
page
;============================================================================
;
;	Check video handle
;
;	On entry  :-
;
;		DH = <video handle>
;
;	On return :-
;		SI = <vcb offset>		
;		CY = 1 if video handle invalid
;
;
;============================================================================
check_handle	proc	near
		;
		;	Make sure that video handle is valid
		;
		cmp	dh,vcb_max		;Compare with maximum value
		ja	check_handle_e		;Handle not availabel

		xor	bh,bh
		mov	bl,dh
		shl	bx,1
		mov	si,vcb_table[bx]	;Get pointer to VCB
		cmp	si,NUL			;NUL = this handle is not
		je	check_handle_e		;implement on video adapter
		clc
		ret

check_handle_e: ;
		;	Handle invalid.
		;
		mov	return_code,ERR_BAD_HANDLE
		stc
		ret

check_handle	endp

subttl		get_handle
page
;============================================================================
;
;	Get video handle
;
;	Get current video information value.
;	On return :-
;		AL = <video type> (* update after version 1.20C)
;		DH = <current video handle>
;		DL = <current enable CRT mode>
;		CX = <mode option>
;
;============================================================================
get_handle	proc	near

		mov	al,video_type	 	;Return video type
		mov	[bp].p_al,al

		mov	al,video_handle 	;Return video handle
		mov	[bp].p_dh,al

		mov	al,ecrt_mode		;Return enable crt mode
		mov	[bp].p_dl,al

		mov	ax,mode_option		;Return mode option
		mov	[bp].p_cx,ax
		ret

get_handle	endp

subttl		set_handle
page
;============================================================================
;
;	Set video handle
;
;	Change video handle by the selected handle in DH
;	On entry  :-
;		DH = <video handle>
;		DL = <selected CRT mode>
;		CX = <mode option>
;
;		     D0 - 0 TSM initialize mode
;		          1 BIOS initialize mode 
;
;		     D1 - 0 Save current VCB before changing handle
;		          1 Unsave current VCB
;
;		     D2 - 0 Set CRT mode = DL
;			  1 Unchange CRT mode
;
;		     D3 - 0 Use emulated cursor type
;			  1 Use real cursor type
;
;		     D4 - 0 Dash cursor 
;			  1 Block cursor
;			
;		     D5	- 0 Normal dash cursor
;			  1 Dash cursor but depending on a character
;
;		     D6 - 0 Unchange attribute
;			  1 Convert  attribute
;				for tga : underline=>reverse
;
;		     D7 - 0 Use monochrome palette for monochrome display
;		          1 Use color palette for monochrome display
;
;		     D8 - 0 Disable adjust blank when attr. changed
;		          1 Enable adjust blank when attr. changed
;
;		     D9 - 0 Enable status in Thai 25 line mode
;		          1 Disable status in Thai 25 line mode
;
;		     DA - 0 Disable adjust blank of special char
;		          1 Enable adjust blank  of special char
;
;		     DB - 0 Disable emulate tgaxface mode
;			  1 Enable emulate tgaxface mode
;
;============================================================================
set_handle	proc	near

		call	check_handle		;if handle is valid,
		jnc	set_handle_1		;   return SI = VCB pointer.
		ret

set_handle_1:
		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		mov	select_vcb,si		;save selected vcb
		mov	al,[bp].p_dh
		mov	select_handle,al	;save selected handle

		mov	al,[bp].p_dl
		mov	select_mode,al		;save selected mode

		mov	ax,[bp].p_cx
		mov	select_option,ax	;save mode option

		mov	activate_flag,ON	;set flag
		ret

set_handle	endp

subttl		get_vcb
page
;============================================================================
;
;	Get copy of VCB
;
;	Return VCB pointer in ES:DI
;
;============================================================================
get_vcb 	proc	near

		call	check_handle		;If handle is valid,
		jnc	get_vcb_1		;   return SI = VCB pointer.
		ret

get_vcb_1:
		cmp	dh,video_handle 	;If select active handle
		jne	get_vcb_2		;   return system VCB.
		mov	si,offset system_vcb

get_vcb_2:	;
		;
		;	Return pointer of selected VCB
		;
		mov	[bp].p_di,si
		mov	[bp].p_es,cs
		ret

get_vcb 	endp

subttl		set_vcb
page
;============================================================================
;
;	Set copy of VCB
;
;	Load VCB in DS:SI to selected VCB.
;
;============================================================================
mask_pad_table	proc	near

		xor	ch,ch
		jcxz	mask_pad_table_x

		push	ax 			;exit if it's null pointer
		mov	ax,ds
		or	ax,si
		pop	ax
		jz	mask_pad_table_x

		push	ax			
		push	bx
		push	di
		push	ds

		push	cx			;save cx = count	
		mov	cl,ah			;ah = shift value
		shl	al,cl			;al = mask

		mov	di,offset pad_blank_table
		mov	cx,256
		not	al			;clear mask

mask_pad_table_1:;
		;	Clear pad loop
		;
		and	cs:[di],al		;mask & clear
		inc	di
		loop	mask_pad_table_1

		pop	cx			;recall count
		not	al
		mov	ah,al			;copy mask to ah
		xor	bx,bx

mask_pad_table_2:;
		;	Mask pad loop
		;
		lodsb				;load char
		mov	bl,al
		or	cs:pad_blank_table[bx],ah
		loop	mask_pad_table_2

		pop	ds
		pop	di
		pop	bx
		pop	ax

mask_pad_table_x:
		ret

mask_pad_table	endp

set_vcb 	proc	near

		call	check_handle		;If handle is valid,
		jnc	set_vcb_1		;   return SI = VCB pointer.
		ret

set_vcb_1:	;
		;	Load the selected VCB
		;
		push	ds			;save data segment
		mov	di,si			;select vcb
		mov	ax,cs			;Set target.
		mov	es,ax			;  = selected vcb

		mov	ds,[bp].p_ds		;Set source.
		mov	si,[bp].p_si		;  = DS:SI

		mov	ax,[si].vcb_mode_option
		mov	es:[di].vcb_mode_option,ax
		
		;
		;	Load special char & attribute
		;	if user select refresh mode
		;
		mov	al,[bp].p_dh		;get handle
		cmp	al,HANDLE_1		;is it refresh mode ?
		jle	set_vcb_2		;yes,load
		jmp	set_vcb_3		;no,skip

set_vcb_2:	;
		;	Make shift count from handle 0-1
		;
		mov	cl,4			;make shift value
		mul	cl
		mov	ah,al			;keep in ah

		;
		;	Mask special character
		;
		mov	al,MASK_SPE		;set mask value
		mov	cl,[si].vcb_chk_spe_cnt

		push	ds
		push	si
		lds	si,dword ptr [si].vcb_chk_spe_ptr
		call	mask_pad_table
		pop	si
		pop	ds

		;
		;	Mask special attribute
		;
		mov	al,MASK_ATB
		mov	cl,[si].vcb_chk_atb_cnt

		push	ds
		push	si
		lds	si,dword ptr [si].vcb_chk_atb_ptr
		call	mask_pad_table
		pop	si
		pop	ds

		;
		;	Mask define blank character
		;
		mov	al,MASK_DBC
		mov	cl,[si].vcb_chk_dbc_cnt

		push	ds
		push	si
		lds	si,dword ptr [si].vcb_chk_dbc_ptr
		call	mask_pad_table
		pop	si
		pop	ds

		;
		;	Set video & font
		;
		mov	al,[si].vcb_video_mode
		mov	es:[di].vcb_video_mode,al

		mov	al,[si].vcb_font_mode
		mov	es:[di].vcb_font_mode,al
		
		mov	al,[si].vcb_check_blank
		mov	es:[di].vcb_check_blank,al
		
		mov	al,[si].vcb_chk_blk_cnt
		mov	es:[di].vcb_chk_blk_cnt,al
		
set_vcb_3:
		mov	ax,vcb_disp_status
		mov	cx,VCB_LEN
		sub	cx,ax
		add	si,ax
		add	di,ax
		cld				;Copy
		rep	movsb			;

		pop	ds
		ret

set_vcb 	endp

subttl		get_rvcb
page
;============================================================================
;
;	Get copy of real VCB (not symtem vcb)
;
;	Return REAL VCB pointer in ES:DI (this function used on init TSM)
;
;============================================================================
get_rvcb 	proc	near

		call	check_handle		;If handle is valid,
		jnc	get_rvcb_1		;   return SI = VCB pointer.
		ret

get_rvcb_1:	;
		;	Return pointer of selected VCB
		;
		mov	[bp].p_di,si
		mov	[bp].p_es,cs
		ret

get_rvcb 	endp


subttl		get_video_mode
page
;============================================================================
;
;	Get video mode
;
;	Return video mode in DH.
;		0 - Normal mode
;		1 - Thai mode
;
;============================================================================
get_video_mode	proc	near

		mov	al,video_mode		;Return video mode
		mov	[bp].p_dh,al
		ret

get_video_mode	endp

subttl		set_video_mode
page
;============================================================================
;
;	Set video mode
;
;	Set video mode by value in DH.
;		0 - Normal mode
;		1 - Thai mode
;
;============================================================================
set_video_mode	proc	near

		cmp	dh,THAI_VIDEO		;Check input parm.
		jle	set_video_mode_1
		mov	return_code,ERR_BAD_PARM
		ret

set_video_mode_1:
		mov	al,video_lock		;Get locking status
		cmp	al,UNLOCK_MODE		;0 = Unlock
		je	set_video_mode_2
		call	beep
		ret

set_video_mode_2:
		call	check_text_mode
		jz	set_video_mode_3
		call	beep
		ret

set_video_mode_3:
		cmp	video_handle,HANDLE_1
		jbe	set_video_mode_4
		call	beep
		ret

set_video_mode_4:
		cmp	dh,THAI_VIDEO
		jne	set_video_mode_5
		call	request_update_screen
		call	request_swap_screen

set_video_mode_5:
		mov	video_mode,dh		;Set video mode
		call	change_video

set_video_mode_x:
		ret

set_video_mode	endp


subttl		toggle_video_mode
page
;============================================================================
;
;	Toggle video mode
;
;	Toggle between normal mode and thai mode
;
;============================================================================
toggle_video_mode	proc	near

		mov	al,video_mode		;Get video mode
		not	al			;Toggle
		and	al,1
		mov	dh,al
		call	set_video_mode		;call set mode
		ret

toggle_video_mode	endp

subttl		get_video_lock_mode
page
;============================================================================
;
;	Get video locking mode
;
;	Return video locking status in DH.
;		0 - Unlock mode
;		1 - Lock mode
;
;============================================================================
get_video_lock_mode	proc	near

		mov	al,video_lock		;Read video locking
		mov	[bp].p_dh,al
		ret

get_video_lock_mode	endp

subttl		set_video_locking_mode
page
;============================================================================
;
;	Set video locking mode
;
;	Set locking status by value in DH.
;		0 - Unlock mode
;		1 - Lock mode
;
;============================================================================
set_video_lock_mode	proc	near

		cmp	dh,LOCK_MODE			;Check input parm.
		jle	set_video_lock_mode_1
		mov	return_code,ERR_BAD_PARM
		ret

set_video_lock_mode_1:
		mov	video_lock,dh		;Set video mode
		ret

set_video_lock_mode	endp


subttl		get_font_mode
page
;============================================================================
;
;	Get font mode
;
;	Return font mode in DH.
;		0 - English font mode
;		1 - Thai font mode
;
;============================================================================
get_font_mode	proc	near

		mov	al,font_mode		;Return font mode
		mov	[bp].p_dh,al
		ret

get_font_mode	endp

subttl		set_font_mode
page
;============================================================================
;
;	Set font mode
;
;	Set font mode by value in DH.
;		0 - English font mode
;		1 - Thai font mode
;
;============================================================================
set_font_mode	proc	near

		cmp	dh,THAI_FONT		;Check input parm.
		jle	set_font_mode_1
		mov	return_code,ERR_BAD_PARM
		ret

set_font_mode_1:
		mov	al,font_lock		;Get locking status
		cmp	al,UNLOCK_MODE		;0 = Unlock
		je	set_font_mode_2
		call	beep
		ret

set_font_mode_2:
		call	check_text_mode
		jz	set_font_mode_3
		call	beep
		ret

set_font_mode_3:
		cmp	video_handle,HANDLE_1
		jbe	set_font_mode_4
		call	beep
		ret
		
set_font_mode_4:
		cmp	video_mode,NORMAL_VIDEO
		je	set_font_mode_5
		call	beep
		ret

set_font_mode_5:
		mov	font_mode,dh		;Set font mode
		call	change_font
		ret

set_font_mode	endp


subttl		toggle_font_mode
page
;============================================================================
;
;	Toggle font mode
;
;	Toggle between normal mode and thai mode
;
;============================================================================
toggle_font_mode	proc	near

		mov	al,font_mode		;Get font mode
		not	al			;Toggle
		and	al,1
		mov	dh,al
		call	set_font_mode		;call set mode
		ret

toggle_font_mode	endp

subttl		get_font_lock_mode
page
;============================================================================
;
;	Get font locking mode
;
;	Return font locking status in DH.
;		0 - Unlock mode
;		1 - Lock mode
;
;============================================================================
get_font_lock_mode	proc	near

		mov	al,font_lock		;Read font locking
		mov	[bp].p_dh,al
		ret

get_font_lock_mode	endp

subttl		set_font_locking_mode
page
;============================================================================
;
;	Set font locking mode
;
;	Set locking status by value in DH.
;		0 - Unlock mode
;		1 - Lock mode
;
;============================================================================
set_font_lock_mode	proc	near

		cmp	dh,LOCK_MODE		;Check input parm.
		jle	set_font_lock_mode_1
		mov	return_code,ERR_BAD_PARM
		ret

set_font_lock_mode_1:
		mov	font_lock,dh		;Set font mode
		ret

set_font_lock_mode	endp

subttl		download_font
page
;============================================================================
;
;	Download font
;
;	Load new font to system font buffer.
;		DH = <font mode>	0 - English font mode
;					1 - Thai font mode
;
;		DL = <font type>	0 - 8 lines font
;					1 - 25 lines font
;
;============================================================================
download_font	proc	near

		push	ds
		call	check_text_mode
		jnz	download_font_x

		mov	ds,[bp].p_ds
		mov	si,[bp].p_si

		cmp	dx,0101h		;load thai 25 font
		jne	download_font_1
		call	load_font25
		jmp	download_font_x

download_font_1:
		cmp	dx,0100h		;load thai 8 font
		jne	download_font_1
		call	load_font8
		jmp	download_font_x

download_font_x:
		pop	ds
		ret

download_font	endp

subttl		get_check_blank
page
;============================================================================
;
;	Get check blank mode
;
;	Return check blank mode information.
;		DH = <check blank mode> 0 - check blank not active
;					1 - check blank active
;
;		DL = <check blank count>
;
;============================================================================
get_check_blank proc	near

		mov	al,check_blank		;Return check blank mode
		mov	[bp].p_dh,al

		mov	al,chk_blk_cnt		;Return check blank count
		mov	[bp].p_dl,al
		ret

get_check_blank endp

subttl		set_check_blank
page
;============================================================================
;
;	Set check blank mode
;
;	Set check blank mode parameter.
;		DH = <check blank mode> 0 - check blank not active
;					1 - check blank active
;
;		DL = <check blank count>
;
;============================================================================
set_check_blank proc	near

		cmp	dh,ACTIVE_MODE		;Check input parm.
		jle	set_check_blank_1
		mov	return_code,ERR_BAD_PARM
		ret

set_check_blank_1:
		call	check_text_mode
		jz	set_check_blank_2
		call	beep
		ret

set_check_blank_2:
		cmp	video_handle,HANDLE_1
		jbe	set_check_blank_3
		call	beep
		ret

set_check_blank_3:
		cmp	video_mode,THAI_VIDEO
		jbe	set_check_blank_4
		call	beep
		ret

set_check_blank_4:
		mov	check_blank,dh		;Set check blank mode
		mov	chk_blk_cnt,dl		;Set check blank count

		cmp	vdo_prt_sync,ON		;Must sync with printer ?
		jne	set_check_blank_x	;no

		mov	bl,mask_spe		;Mask special char
		call	control_pos_adj_parm

		mov	al,dh			;also control at printer
		call	control_sec_pos_adj	

set_check_blank_x:

		call	request_update_screen
		ret

set_check_blank endp


subttl		toggle_check_blank
page
;============================================================================
;
;	Toggle check blank mode
;
;	Toggle between check-blank mode and non-check_blank mode
;
;============================================================================
toggle_check_blank	proc	near

		mov	al,check_blank		;Get check blank mode
		not	al			;Toggle
		and	al,1
		mov	dh,al
		mov	dl,chk_blk_cnt		;set check blank count
		call	set_check_blank 	;call set check blank mode
		ret

toggle_check_blank	endp

subttl		set_status_key
page
;============================================================================
;
;	Set status key
;
;	Set parameter of status key.
;		CL = <selected key>
;		CH = <status attribute>
;		DX = <status position>
;
;============================================================================
set_status_key	proc	near

		mov	si,current_vcb
		xor	bx,bx
		mov	bl,cl
		mov	vcb_thai_attr[si+bx],ch
		shl	bx,1			;*2
		mov	vcb_thai_posn[si+bx],dx
		call	enable_status_key
		call	compute_status_addr
		call	request_update_screen
		ret

set_status_key	endp

subttl		enable_status_key
page
;============================================================================
;
;	Enable status key
;
;	Enable display status after it has beed disable.
;		CL = <selected key>
;
;============================================================================
enable_status_key	proc	near

		mov	al,1			;Set mark
		shl	al,cl
		or	disp_status,al
		call	request_update_screen
		ret

enable_status_key	endp

subttl		disable_status_key
page
;============================================================================
;
;	Disable status key
;
;	Disable display status on screen.
;		CL = <selected key>
;
;============================================================================
disable_status_key	proc	near

		mov	al,1			;Set mark
		shl	al,cl
		not	al
		and	disp_status,al
		call	request_update_screen
		ret

disable_status_key	endp

subttl		read_window_size
page
;============================================================================
;
;	Read window size
;
;	Read window buffer size to keep window.
;		CX = <upper left>  ( 0,0  = top left )
;		DX = <lower right> (24,79 = bottom right)
;
;	On return
;		CX = <required buffer size(byte)>
;
;============================================================================
read_window_size	proc	near
		ret
read_window_size	endp

subttl		save_window
page
;============================================================================
;
;	Save window
;
;	Save window of current screen (text mode only).
;		CX = <upper left>  ( 0,0  = top left )
;		DX = <lower right> (24,79 = bottom right)
;		DS:SI = buffer pointer
;
;============================================================================
save_window	proc	near
		ret
save_window	endp

subttl		restore_window
page
;============================================================================
;
;	Restore window
;
;	Restore window of current screen (text mode only).
;		CX = <upper left>  ( 0,0  = top left )
;		DX = <lower right> (24,79 = bottom right)
;		DS:SI = buffer pointer
;
;============================================================================
restore_window	proc	near
		ret
restore_window	endp

subttl		set_screen_mode
page
;============================================================================
;
;	Set Screen mode
;
;	Set screen mode by value in DH.
;		0 - Normal mode
;		1 - Thai mode
;
;============================================================================
set_screen_mode	proc	near

		cmp	dh,THAI_VIDEO		;Check input parm.
		jle	set_screen_mode_1
		mov	return_code,ERR_BAD_PARM
		ret

set_screen_mode_1:
		test	[enable_video_debuging],1
		jnz	set_screen_mode_2
		ret

set_screen_mode_2:
		mov	video_mode,dh		;Set screen mode
		call	change_screen

set_screen_mode_x:
		ret

set_screen_mode	endp


subttl		toggle_screen
page
;============================================================================
;
;	Toggle screen
;
;	Toggle screen between current mode(any mode) and normal mode
;
;============================================================================
toggle_screen	proc	near

		mov	al,video_mode		;Get video mode
		not	al			;Toggle
		and	al,1
		mov	dh,al
		call	set_screen_mode		;call set mode
		ret

toggle_screen	endp

subttl		save_screen
page
;============================================================================
;
;	Save screen
;
;	Save screen of current screen (any mode).
;
;============================================================================
save_screen	proc	near
		ret
save_screen	endp

subttl		restore_screen
page
;============================================================================
;
;	Restore screen
;
;	Restore screen of current screen (any mode).
;
;============================================================================
restore_screen	proc	near
		ret
restore_screen	endp

subttl		V_get_TVM_installed_state
page
;============================================================================
;
;	Get TVM installed state
;
;	Purpose: Tell TVM installed state and TVM version.
;
;	Return:
;		AL = Installed state
;		BH = TVM Major version number
;		BL = TVM Minor version number
;
;============================================================================
V_get_TVM_installed_state	proc	near

		mov	[bp].p_al,INSTALLED	;Return installed state
		mov	[bp].p_bx,VERSION_ID	;and TVM version
		ret

V_get_TVM_installed_state	endp


subttl		V_video_handle
page
;============================================================================
;
;	Control Video Handle
;
;	Purpose: 1) Determined which handle is actived.
;		 2) Make current video displays with the specific
;		    configuration of a handle.
;
;	* Note * Handle is the identifier that used in referring to the
;	configuration of screen.
;
;	Handle	Configuration of screen     Program type
;	------	-----------------------     ---------------------------------
;	0	Normal & Refresh mode 0     All unmodified packages
;	1	Normal & Refresh mode 1     Modified communication packages
;	2	Thai  8 lines mode	    Thai 8 lines accounting packages
;	3	Thai 25 lines mode	    Modified Thai standard packages
;	4	Thai graphic mode	    Thai word processor
;	5	Hercules graphic mode 0     Hercules packages page 0 (B000)
;	6	Hercules graphic mode 1     Hercules packages page 1 (B800)
;	7	English graphic  mode	    Standard graphic mode of bios
;	---------------------------------------------------------------------
;
;	The register programming is as follows:
;
;		BL = <sub-function code>
;		DH = <selected handle>
;
;	The <sub-function code> values are as follows:
;
;		 0 - Get video handle
;		 1 - Set video handle
;
;============================================================================
v_handle_table	label	word
		dw	get_handle		; 0 - get video handle
		dw	set_handle		; 1 - set video handle
v_handle_table_end	=($ - v_handle_table)/2 -1

V_video_handle	proc	near

		mov	bl,[bp].p_bl		;Get sub-function
		cmp	bl,v_handle_table_end	;Check parameter
		ja	V_video_handle_e

		;
		;	Call the appropriate procedure
		;
		xor	bh,bh
		shl	bx,1
		jmp	v_handle_table[bx]

V_video_handle_e:
		;
		;	invalid function code
		;
		mov	return_code,ERR_BAD_PARM
		ret

V_video_handle	endp

subttl		V_video_vcb
page
;============================================================================
;
;	Control Video VCB
;
;	Purpose: To program the configuration of a video handle. The register
;		programming is as follows:
;
;		BL = <sub-function code>
;		DH = <selected handle>
;
;	The <sub-function code> values are as follows:
;
;		 0 - Get copy of VCB
;		 1 - Set copy of VCB
;
;============================================================================
v_vcb_table	label	word
		dw	get_vcb 		; 0 - get VCB
		dw	set_vcb 		; 1 - set VCB
		dw	get_rvcb 		; 2 - get real VCB
v_vcb_table_end =($ - v_vcb_table)/2 -1

V_video_vcb	proc	near

		mov	bl,[bp].p_bl		;Get sub-function
		cmp	bl,v_vcb_table_end	;Check parameter
		ja	V_video_vcb_e

		;
		;	Call the appropriate procedure
		;
		xor	bh,bh
		shl	bx,1
		jmp	v_vcb_table[bx]

V_video_vcb_e:
		;
		;	invalid function code
		;
		mov	return_code,ERR_BAD_PARM
		ret

V_video_vcb	endp

subttl		V_video_mode
page
;============================================================================
;
;	Control video mode
;
;	Purpose: Manage switching video mode. The register programming
;		is as follows:
;
;		BL = <sub-function code>
;		DH = <selected mode>
;
;	The <sub-function code> values are as follows:
;
;		 0 - Get video mode
;		 1 - Set video mode
;		 2 - Toggle video mode
;		 3 - Get video locking mode
;		 4 - Set video locking mode
;
;============================================================================
v_mode_table	label	word
		dw	get_video_mode		; 0 - get video mode
		dw	set_video_mode		; 1 - set video mode
		dw	toggle_video_mode	; 2 - toggle video mode
		dw	get_video_lock_mode	; 3 - get video lock mode
		dw	set_video_lock_mode	; 4 - set video lock mode
v_mode_table_end	=($ - v_mode_table)/2 -1

V_video_mode	proc	near

		mov	bl,[bp].p_bl		;Get sub-function
		cmp	bl,v_mode_table_end	;Check parameter
		ja	V_video_mode_e

		;
		;	Call the appropriate procedure
		;
		xor	bh,bh
		shl	bx,1
		jmp	v_mode_table[bx]

V_video_mode_e:
		;
		;	invalid function code
		;
		mov	return_code,ERR_BAD_PARM
		ret

V_video_mode	endp

subttl		V_font_mode
page
;============================================================================
;
;	Control font mode
;
;	Purpose: Manage switching video font. The register programming
;		is as follows:
;
;		BL = <sub-function code>
;		DH = <font mode>
;
;	The <sub-function code> values are as follows:
;
;		 0 - Get font mode
;		 1 - Set font mode
;		 2 - Toggle font mode
;		 3 - Get font locking mode
;		 4 - Set font locking mode
;		 5 - Download font
;
;============================================================================
v_font_table	label	word
		dw	get_font_mode		; 0 - get font mode
		dw	set_font_mode		; 1 - set font mode
		dw	toggle_font_mode	; 2 - toggle font mode
		dw	get_font_lock_mode	; 3 - get font lock mode
		dw	set_font_lock_mode	; 4 - set font lock mode
		dw	download_font		; 5 - download font
v_font_table_end	=($ - v_font_table)/2 -1

V_font_mode	proc	near

		mov	bl,[bp].p_bl		;Get sub-function
		cmp	bl,v_font_table_end	;Check parameter
		ja	V_font_mode_e

		;
		;	Call the appropriate procedure
		;
		xor	bh,bh
		shl	bx,1
		jmp	v_font_table[bx]

V_font_mode_e:
		;
		;	invalid function code
		;
		mov	return_code,ERR_BAD_PARM
		ret

V_font_mode	endp

subttl		V_check_blank
page
;============================================================================
;
;	Control check blank mode
;
;	Purpose: Control switching video check blank mode. The register
;		 programming is as follows:
;
;		BL = <sub-function code>
;		DH = <check blank mode>
;		DH = <check blank count>
;
;	The <sub-function code> values are as follows:
;
;		 0 - Get video check blank mode
;		 1 - Set video check blank mode
;		 2 - Toggle video check blank mode
;
;============================================================================
v_chblk_table	label	word
		dw	get_check_blank 	; 0 - get check blank mode
		dw	set_check_blank 	; 1 - set check blank mode
		dw	toggle_check_blank	; 2 - toggle check blank mode
v_chblk_table_end	=($ - v_chblk_table)/2 -1

V_check_blank	proc	near

		mov	bl,[bp].p_bl		;Get sub-function
		cmp	bl,v_chblk_table_end	;Check parameter
		ja	V_check_blank_e

		;
		;	Call the appropriate procedure
		;
		xor	bh,bh
		shl	bx,1
		jmp	v_chblk_table[bx]

V_check_blank_e:
		;
		;	invalid function code
		;
		mov	return_code,ERR_BAD_PARM
		ret

V_check_blank	endp

subttl		V_display_status
page
;============================================================================
;
;	Control display on-line status
;
;	Purpose: Control display on-line status line on screen. The register
;		 programming is as follows:
;
;		BL = <sub-function code>
;		CL = <selected key>
;		CH = <status attribute>
;		DX = <status position>
;
;	The <selected key> values are as follows:
;
;		 0 - THAI KEY
;		 1 - NUM KEY
;		 2 - SCROLL KEY
;		 3 - CAP KEY
;		 4 - INS KEY
;		 5 - TIMER
;
;	The <sub-function code> values are as follows:
;
;		 0 - Set status key
;		 1 - Enable status key
;		 2 - Disable status key
;
;============================================================================
v_status_table	label	word
		dw	set_status_key		; 0 - set status key
		dw	enable_status_key	; 1 - enable status key
		dw	disable_status_key	; 2 - disable status key
v_status_table_end	=($ - v_status_table)/2 -1

V_display_status	proc	near

		mov	bl,[bp].p_bl		;Get sub-function
		cmp	bl,v_status_table_end	;Check parameter
		ja	V_display_status_e

		cmp	cl,5			;Key valid ?
		ja	V_display_status_e

		;
		;	Call the appropriate procedure
		;
		xor	bh,bh
		shl	bx,1
		jmp	v_status_table[bx]

V_display_status_e:
		;
		;	invalid function code
		;
		mov	return_code,ERR_BAD_PARM
		ret

V_display_status	endp

subttl		V_window_support
page
;============================================================================
;
;	Control window support
;
;	Purpose: Control save and restore windows of current channel
;		(text mode). The register programming is as follows:
;
;		BL = <sub-function code>
;		CX = <upper left>  ( 0,0  = top left )
;		DX = <lower right> (24,79 = bottom right)
;		DS:SI = buffer pointer
;
;	The <sub-function code> values are as follows:
;
;		0 - Read window buffer size (byte)
;		1 - Save window
;		2 - Restore window
;
;============================================================================
v_window_table	label	word
		dw	read_window_size	; 0 - read window size
		dw	save_window		; 1 - save window
		dw	restore_window		; 2 - restore window
v_window_table_end	=($ - v_window_table)/2 -1

V_window_support	proc	near

		mov	bl,[bp].p_bl		;Get sub-function
		cmp	bl,v_window_table_end	;Check parameter
		ja	V_window_support_e

		;
		;	Call the appropriate procedure
		;
		xor	bh,bh
		shl	bx,1
		jmp	v_window_table[bx]

V_window_support_e:
		;
		;	invalid function code
		;
		mov	return_code,ERR_BAD_PARM
		ret

V_window_support	endp

subttl		V_debug_support
page
;============================================================================
;
;	Control debuging support
;
;	Purpose: Aid facility to control video for programmer. The register
;		programming is as follows:
;
;		BL = <sub-function code>
;
;	The <sub-function code> values are as follows:
;
;		0 - Toggle normal and current mode
;		1 - Save screen
;		2 - Restore screen
;
;============================================================================
v_debug_table	label	word
		dw	toggle_screen		; 0 - toggle screen
		dw	save_screen		; 1 - save screen
		dw	restore_screen		; 2 - restore screen
v_debug_table_end	=($ - v_debug_table)/2 -1

V_debug_support proc	near

		mov	bl,[bp].p_bl		;Get sub-function
		cmp	bl,v_debug_table_end	;Check parameter
		ja	V_debug_support_e

		;
		;	Call the appropriate procedure
		;
		xor	bh,bh
		shl	bx,1
		jmp	v_debug_table[bx]

V_debug_support_e:
		;
		;	invalid function code
		;
		mov	return_code,ERR_BAD_PARM
		ret

V_debug_support endp

subttl		deactivate_TVM
page
;============================================================================
;
;	Deactivate Thai Video Manager
;
;	Purpose: Recall video state & discard TVM driver
;
;============================================================================
deactivate_TVM	proc	near

		push	ds
		push	es
		call	deactivate_video
		pop	es
		pop	ds
		ret

deactivate_TVM	endp

code	ends
	end



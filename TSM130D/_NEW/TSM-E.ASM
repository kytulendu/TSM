page	60,132
Title	Thai System Manager (TSM)
;============================================================================
;
;	Program 	: TSM-E.ASM
;	Module		: Entry point of Thai System Manager
;	Purpose 	: Provide entry point to TSM manager
;
;	Written by	: Chuchart Chaiboonruang
;			  Supoat Satirapiputkun
;	Start date	: Sept 14, 1987
;
;	System		: PC DOS 3.1,3.3
;	Tools		: MASM Version 4.0
;			: LINK Version 3.51
;			: EXE2BIN Version 3.1
;
;	Compile Method	: MASM TSM-E;
;
;	Related modules : TSM-S.ASM	System manager module
;			: TSM-V.ASM	Thai video manager module
;			  TSM-K.ASM	Thai keyboard manager module
;			  TSM-P.ASM	Thai printer manager module
;			  TSM-I.ASM	Initialize module
;
;	Related files	: TSM.INC	Constant declaration file
;
;============================================================================

page
subttl		Public And External Declarations
;============================================================================
;
;	Public And External Declarations
;
;============================================================================
public	tsm_entry
public	deactivate_MUX
public	old_mux_int_vector
public	return_code

extrn	tsm_gate			:BYTE
extrn	tsm2_mux_int_vector		:WORD
extrn	S_get_TSM_installed_state	:NEAR
extrn	S_deactivate_TSM		:NEAR
extrn	S_system_scb			:NEAR

extrn	V_get_TVM_installed_state	:NEAR
extrn	V_video_handle			:NEAR
extrn	V_video_vcb			:NEAR
extrn	V_video_mode			:NEAR
extrn	V_font_mode			:NEAR
extrn	V_check_blank			:NEAR
extrn	V_display_status		:NEAR
extrn	V_window_support		:NEAR
extrn	V_debug_support 		:NEAR

extrn	K_get_TKM_installed_state	:NEAR
extrn	K_get_set_KB_input_status	:NEAR
extrn	K_lock_unlock_KB_input_mode	:NEAR
extrn	K_enable_reserved_key_call	:NEAR
extrn	K_sound_a_tone			:NEAR
extrn	K_select_special_keypad_mode	:NEAR
extrn	K_select_thai_KB_mappings	:NEAR
extrn	K_enable_kb_hot_keys		:NEAR
extrn	K_enable_kb_features		:NEAR
extrn	K_enable_extended_buffer	:NEAR
extrn	K_enable_TSM_menu		:NEAR
extrn	K_get_set_KCB			:NEAR

extrn	P_get_TPM_installed_state	:NEAR
extrn	P_install_a_thai_printer_driver :NEAR
extrn	P_deactivate_thai_printer_driver:NEAR
extrn	P_return_original_int17h_vector :NEAR
extrn	P_select_table_printing_mode	:NEAR
extrn	P_get_set_PCB			:NEAR
extrn	P_get_set_DPCB			:NEAR
extrn	P_select_bypass_mode		:NEAR
extrn	P_select_A0_expansion_mode	:NEAR
extrn	P_return_to_def_tab_settings	:NEAR
extrn	P_set_init_string		:NEAR

extrn	lib_hello			:NEAR
extrn	lib_keep			:NEAR


include tsm.inc
ifdef debug
include tsm-e.pub
endif

page
subttl		Code Section
;============================================================================
;
;	Code Section
;
;============================================================================
code		segment para	public	'code'
		assume	cs:code, ds:code

subttl		Deactivate Multiplexer interrupt
;==============================================================================
;
;	This procedure restore old interrupt 2Fh to system
;
;==============================================================================
deactivate_MUX	proc	near

		push	ax			;Save register
		push	bx
		push	ds
		push	es

		xor	ax,ax			;Set data segment
		mov	es,ax
		mov	ax,cs
		mov	ds,ax
		assume	ds:code,es:nothing

		mov	bx,MULTIPLEXER_INT * 4
		mov	ax,word ptr old_mux_int_vector
		cli
		mov	es:[bx],ax
		mov	ax,word ptr old_mux_int_vector+2
		mov	es:[bx+2],ax
		sti

		pop	es
		pop	ds
		pop	bx			;Rrestore register
		pop	ax
		ret

deactivate_MUX	endp


subttl		tsm_entry
page
;==============================================================================
;
;	This procedure is the interrupt entry point for calls to TSM.
;
;	All calls have the following format:
;
;		AH = TSM mux. number
;		BH = TSM channel number: 0 - System function channel
;					 1 - Thai video manager channel
;					 2 - Thai keyboard manager channel
;					 3 - Thai printer manager channel
;					 4 - Thai library manager channel
;
;		AL = Main function of channel
;		BL = Subfunction of channel
;
;		Other registers are call dependent
;
;	On return, the following is always true:
;
;		AH = error code:	0 - function complete
;					1 - invalid parameter
;					2 - handle not available
;					3 - function not available
;					5 - unable to deactivate
;					6 - memory deallocation error
;
;==============================================================================
SYS_table	label	word
		dw	S_get_TSM_installed_state	;0
		dw	S_deactivate_TSM		;1
		dw	S_system_scb			;2
MAX_SYS_FUNC	= ($ - offset SYS_table)/2 - 1

TVM_table	label	word
		dw	V_get_TVM_installed_state	;0
		dw	V_video_handle			;1
		dw	V_video_vcb			;2
		dw	V_video_mode			;3
		dw	V_font_mode			;4
		dw	V_check_blank			;5
		dw	V_display_status		;6
		dw	V_window_support		;7
		dw	V_debug_support 		;8
MAX_TVM_FUNC	= ($ - offset TVM_table)/2 - 1

TKM_table	label	word
		dw	K_get_TKM_installed_state	;0
		dw	K_get_set_KB_input_status	;1
		dw	K_lock_unlock_KB_input_mode	;2
		dw	K_enable_reserved_key_call	;3
		dw	K_sound_a_tone			;4
		dw	K_select_special_keypad_mode	;5
		dw	K_select_thai_KB_mappings	;6
		dw	K_enable_kb_hot_keys		;7
		dw	K_enable_kb_features		;8
		dw	K_enable_extended_buffer	;9
		dw	K_enable_TSM_menu		;10
		dw	K_get_set_KCB			;11
MAX_TKM_FUNC	= ($ - offset TKM_table)/2 - 1

LIB_table	label	word
		dw	lib_hello			;0
		dw	lib_keep			;1
MAX_LIB_FUNC	= ($ - offset LIB_table)/2 - 1

TPM_table	label	word
		dw	P_get_TPM_installed_state	;0
		dw	P_install_a_thai_printer_driver ;1
		dw	P_deactivate_thai_printer_driver;2
		dw	P_return_original_int17h_vector ;3
		dw	P_select_table_printing_mode	;4
		dw	P_get_set_PCB			;5
		dw	P_get_set_DPCB			;6
		dw	P_select_bypass_mode		;7
		dw	P_select_A0_expansion_mode	;8
		dw	P_return_to_def_tab_settings	;9
		dw	P_set_init_string		;10
MAX_TPM_FUNC	= ($ - offset TPM_table)/2 - 1

Manager_table	label	word
		dw	SYS_table		;0 - System manager
		dw	TVM_table		;1 - Thai video manager
		dw	TKM_table		;2 - Thai keyboard manager
		dw	TPM_table		;3 - Thai printer manager
		dw	LIB_table		;4 - Thai library manager
MAX_MANAGER	= ($ - offset Manager_table)/2 - 1

max_func_table	label	byte
		db	MAX_SYS_FUNC
		db	MAX_TVM_FUNC
		db	MAX_TKM_FUNC
		db	MAX_TPM_FUNC
		db	MAX_LIB_FUNC

return_code		db	0	;Return error code from tsm_entry
old_mux_int_vector	dd	?	;Store old MUX int. vector here.

;
tsm_entry	proc	far
		;
		;	Examine multiplexer number of int 2fh. if it is
		;	equal to TSM mux.number then chain to old multi-
		;	plexer interrupt.
		;
		assume	cs:code
		cmp	ah,_TSM_MUX_NUM 	;AH keep mux. number
		je	tsm_entry_1		;jump if mux. ok

		;
		;	Trap TISCON & TGAXFACE function
		;
		cmp	ah,80h			;TISCON MUX & TGAXFACE MUX
		jne	tsm_entry_0x		;No,go next mux.
		or	al,al			;Install function
		jnz	tsm_entry_0		;exit
		mov	al,0ffh			;move install fumction
tsm_entry_0:
		iret

tsm_entry_0x:	;
		;	I want to fool someone who debug to this location
		;
		jmp	dword ptr cs:[tsm2_mux_int_vector]


tsm_entry_1:	;
		;	Now lets save the working registers on the user's
		;	stack for the moment until we can switch to the
		;	internal stack
		;
		push	es
		push	di
		push	si
		push	ds
		push	ax
		push	bx
		push	cx
		push	dx
		push	bp
		mov	bp,sp

		push	cs			;point ds
		pop	ds			;  to code segment
		assume	ds:code
		mov	return_code,ERR_NONE

;;;;;;;;;;;;;;;;;call	turnoff_keyboard
		cli
		inc	tsm_gate		;Set busy status
		sti

		call	net51_call

		;
		;	Decode the function call and dispatch it.
		;
		cmp	bh,MAX_MANAGER
		ja	tsm_entry_e		;bad channel

		;
		;	convert BH into an index into the manager table
		;
		mov	bl,bh
		xor	bh,bh
		cmp	al,max_func_table[bx]	;AL = subfunction
		ja	tsm_entry_e		;bad subfunction

		;
		;	Call the appropriate procedure
		;
		shl	bx,1
		mov	bx,manager_table[bx]	;get channel table
		xor	ah,ah			;add with sub-function entry
		shl	ax,1
		add	bx,ax
		mov	ax,[bx]

		mov	bx,[bp].p_bx		;recall bx
		call	ax			;go.

tsm_entry_w:	;
		;	Return error code in ah
		;
		mov	al, [return_code]
		mov	[bp].p_ah,al

tsm_entry_x:	;
		;
		;	exit to caller
		;
;;;;;;;;;;;;;;;;call	turnon_keyboard
		cli
		dec	cs:tsm_gate		;Free status
		sti

		mov	sp,bp
		pop	bp
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		pop	ds
		pop	si
		pop	di
		pop	es
		iret

tsm_entry_e:	;
		;	invalid function code
		;
		mov	[return_code],ERR_BAD_FUNC
		jmp	tsm_entry_w

tsm_entry	endp

net51_call	proc	near
		cmp	bh,1	;video
		je	net51_call_1
		cmp	bh,2	;kbd
		je	net51_call_1
		jne	net51_call_x
net51_call_1:
		push	es
		push	di
		push	si
		push	ds
		push	ax
		push	bx
		push	cx
		push	dx
		push	bp

		int	51h

		pop	bp
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		pop	ds
		pop	si
		pop	di
		pop	es

net51_call_x:	ret
net51_call	endp
code	ends
	end




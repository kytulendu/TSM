page	60,80
Title	Thai System Manager (TSM)
;============================================================================
;
;	Program		: TSM-S.ASM
;	Module		: System Manager of Thai System Manager 
;	Purpose		: Provide TSM kernel.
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
;	Compile Method	: MASM TSM-S;
;
;	Related modules	: TSM-E.ASM	TSM entry point module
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

public	S_get_TSM_installed_state      
public	S_deactivate_TSM	       
public	S_system_scb

public	system_scb
public	start_handle
public	vdo_prt_sync
public	auto_load_prt

extrn	return_code		:byte
extrn	psp_segment		:word
extrn	temp_stack		:word
extrn	deactivate_TKM		:near		;Restore keyboard interrupts
extrn	deactivate_TVM		:near		;Restore Video interrupt(s)
extrn	deactivate_MUX		:near		;Restore mux interrupt(s)
extrn	deactivate_TPM		:near		;Deactivate TPM's driver(s)

include	tsm.inc	
ifdef debug
include tsm-s.pub
endif

code		segment	para public 'code'
		assume	cs:code, ds:code
system_scb		label	byte
start_handle		db	START_VIDEO_HANDLE	;Start video handle
vdo_prt_sync		db	ON	;Vido & Printer adjustment synch.
auto_load_prt		db	OFF	;Auto loading printer driver flag

subttl		get_scb
page
;============================================================================
;
;	Get pointer to SCB
;
;	Return SCB pointer in ES:DI
;
;============================================================================
get_scb 	proc	near

		mov	[bp].p_di,offset system_scb
		mov	[bp].p_es,cs
		ret

get_scb 	endp

subttl		set_scb
page
;============================================================================
;
;	Set copy of SCB
;
;	Load SCB by DS:SI
;
;============================================================================
set_scb		proc	near
		;
		;	Copy the SCB
		;
		push	ds			;save data segment

		mov	ds,[bp].p_ds		;Set source.
		mov	si,[bp].p_si		;  = DS:SI

		mov	ax,cs			;Set target.
		mov	es,ax			;  = system scb
		lea	di,system_scb		;
		
		mov	cx,SCB_LEN
		cld				;Copy
		rep	movsb			;

		pop	ds
		ret

set_scb 	endp

subttl		S_get_TSM_installed_state		
;============================================================================
;
;	S_get_TSM_installed_state
;
;	Purpose: Get the installed state of TSM.
;	Input  : AH = _TSM_MUX_NUM	
;	 	 AL = _S_GET_INSTALLED_STATE
;	         BH = _SYS_CHANNEL_NUM
;
;	Return : AL <-- 0	TSM NOT INSTALLED
;	                0FFH	TSM INSTALLED
;
;	         BX <-- TSM VERSION #
;		 BH <--	MAJOR VERSION #
;		 BL <--	MINOR VERSION #
;
;============================================================================
S_get_TSM_installed_state	proc	near

		mov	[bp].p_al,INSTALLED
		mov	[bp].p_bx,VERSION_ID
		ret

S_get_TSM_installed_state	endp


subttl		S_deactivate_TSM		
;============================================================================
;
;	S_deactivate_TSM
;
;	Purpose: De-install TSM.
;	         Deactivate all TSM's drivers. (when possible)
;	         Restore interrupt vectors changed by TSM.
;	         Deallocate memory allocated to TSM.
;
;       Input :  AH = _TSM_MUX_NUM	
;	         AL = _S_DEACTIVATE	
;	         BH = _SYS_CHANNEL_NUM
;
;       Return:  AH <-- error code
;			ERR_NONE
;			ERR_MEM_DEALLC
;		 if ERR_NONE then ES <-- TSM's code segment.
;============================================================================
S_deactivate_TSM	proc	near

		call	deactivate_TKM		;Restore keyboard interrupts
		jnc	s_d_1
      		mov	[return_code], ERR_DEACT_FAIL
		ret
s_d_1:
		call	deactivate_TVM		;Restore Video interrupt(s)
		call	deactivate_TPM		;Deactivate TSM's printer drivers.
		call	deactivate_MUX		;Restore mux. interrupt(s)

		mov	ax,cs:psp_segment
		mov	[bp].p_es,ax
s_d_ret:
		ret

S_deactivate_TSM	endp


subttl		V_system_scb
page
;============================================================================
;
;	Control System SCB
;
;	Purpose: To program the configuration of a scb. The register
;		programming is as follows:
;
;		BL = <sub-function code>
;
;	The <sub-function code> values are as follows:
;
;		 0 - Get copy of SCB
;		 1 - Set copy of SCB
;
;============================================================================
s_scb_table	label	word
		dw	get_scb 		; 0 - get SCB
		dw	set_scb 		; 1 - set SCB
s_scb_table_end =($ - s_scb_table)/2 -1

S_system_scb	proc	near

		mov	bl,[bp].p_bl		;Get sub-function
		cmp	bl,s_scb_table_end	;Check parameter
		ja	S_system_scb_e

		;
		;	Call the appropriate procedure
		;
		xor	bh,bh
		shl	bx,1
		jmp	s_scb_table[bx]

S_system_scb_e:
		;
		;	invalid function code
		;
		mov	return_code,ERR_BAD_PARM
		ret

S_system_scb	endp

code	ends
	end



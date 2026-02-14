TITLE	TSM-P.ASM --- THAI PRINTER DRIVER MANAGER MODULE OF THAI SYSTEM MANAGER.

;============================================================================
;
;	PROGRAM : TSM-P.ASM
;	PURPOSE : A Thai printer manager for TSM.
;
;	WRITTEN BY	:	
;	WRITTEN FOR	: 	SAHAVIRIYA OA GROUP
;	DATE STARTED	:	SEPT 14, 1987
;	LAST UPDATED	:	April 19,1990
;	ENVIRONMENT	:	DOS 3.XX
;	INTERRUPTS CHANGED:	
;				
;	RELATED INTERRUPT:	INT 2FH
;	OTHER MODULES	:	TSM-S.ASM --- SYSTEM FUNCTIONS MODULE
;				TSM-V.ASM --- THAI VIDEO MANAGER MODULE.
;				TSM-K.ASM --- THAI KEYBOARD MANAGER MODULE
;				TSM-I.ASM --- INITIALIZE MODULE
;
;	RELATED FILES	:	TSM.INC
;
;	TOOLS		:	MASM V4.00
;				LINK V3.51
;				EXE2BIN
;
;				LINK TSM-S TSM-V TSM-K TSM-P TSM-I, TSM;
;				EXE2BIN TSM.EXE TSM.COM
;
;	UPDATE		:
;
;
;============================================================================

Page
;************************* CONSTANT SECTION ************************

include	tsm.inc					; common equates include file.

Page
;************************* VARS SECTION ****************************

code	segment	para	public	'code'
	assume	cs:code, ds:code

extrn	return_code:byte
extrn	mask_spe_byte:byte
extrn	system_vcb:byte
extrn	pad_blank_table:byte

public	pcb
public	dpcb
public	pcb_tbl

;============================================================================
;
;	TPM's printer control block
;============================================================================
pcb	label	byte
	dw	0		;Printer driver id # : Not active
	dw	?		;Printer driver type
	dw	0		;Printer number : 0
	dd	?		;Original int 17h vector
	dd	?		;Old int 17h vector
	dd	?		;Thai printer driver entry point
	dd	?		;Thai printer driver private entry point
	db	0		;Cut sheet : Not using
	db	0		;Page Orientation : Portrait
	dw	0b00h		;Paper length : 11 inch
	db	1		;Paper size : A4
	db	0		;Bottom margin : 0
	db	0		;Left margin : 0
	db	?		;Right margin
	db	?		;Line spacing
	db	?		;Inter-line spacing
	db	0		;Font : Roman
	db	?		;Character table 
	db	0		;International character set : USA
	dw	0		;Print style : Normal
	db	0		;Color : black
	db	0		;Character style : normal
	db	0		;Justification : left justification
;*supoat after v.1.30 change this option to 1 = extend down
;	db	0		;Table printing mode : normal
	db	1		;Table printing mode : extend down
	db	0		;Bypass mode : normal
	db	ON		;Position adjustment status : active
	db	ON		;Secondary positional adjustment status : active
	db	2		;A0-expansion mode : 2
	db	0		;Check blank mode status : Not on
	db	DEFAULT_BLANK	;Check blank count
	dd	?		;Ptr to special char check table
	db	0		;Special char check mask byte : Not checking
;*supoat after v.1.10B change this option to OFF
;	db	ON		;Status pre-checking flag : on
	db	OFF		;Status pre-checking flag : off
;*supoat after v.1.30 add one pass printing
	db	OFF		;One pass print flag
	db	15 dup(0)	;Reserved
	dw	?		;Available 1
	dw	?		;Available 2
;*supoat after v.1.20 add download font status
;	db	4 dup(0)	;Reserved
	db	0		;Download font status
	db	0		;CG code
	db	2 dup(0)	;Reserved Extend

dpcb	label	byte
	dw	0		;Printer driver id # : Not active
	dw	?		;Printer driver type
	dw	0		;Printer number : 0
	dd	?		;Original int 17h vector
	dd	?		;Old int 17h vector
	dd	?		;Thai printer driver entry point
	dd	?		;Thai printer driver private entry point
	db	0		;Cut sheet : Not using
	db	0		;Page Orientation : Portrait
	dw	0b00h		;Paper length : 11 inch
	db	1		;Paper size : A4
	db	0		;Bottom margin : 0
	db	0		;Left margin : 0
	db	?		;Right margin
	db	?		;Line spacing
	db	?		;Inter-line spacing
	db	0		;Font : Roman
	db	?		;Character table 
	db	0		;International character set : USA
	dw	0		;Print style : Normal
	db	0		;Color : black
	db	0		;Character style : normal
	db	0		;Justification : left justification
;*supoat after v.1.30 change this option to 1 = extend down
;	db	0		;Table printing mode : normal
	db	1		;Table printing mode : extend down
	db	0		;Bypass mode : normal
	db	ON		;Position adjustment status : active
	db	ON		;Secondary position adjustment status : active
	db	2		;A0-expansion mode : 2
	db	0		;Check blank mode status : Not on
	db	DEFAULT_BLANK	;Check blank count
	dd	?		;Ptr to special char check table
	db	0		;Special char check mask byte : Not checking
;*supoat after v.1.10B change this option to OFF
;	db	ON		;Status pre-checking flag : on
	db	OFF		;Status pre-checking flag : off
;*supoat after v.1.30 add one pass printing
	db	OFF		;One pass print flag
	db	15 dup(0)	;Reserved
	dw	?		;Available 1
	dw	?		;Available 2
;*supoat after v.1.20 add download font status
;	db	4 dup(0)	;Reserved
	db	0		;Download font status
	db	0		;CG code
	db	2 dup(0)	;Reserved

;============================================================================
;	PCB pointer table
;============================================================================
pcb_tbl	label	dword
	dw	offset pcb
	dw	seg pcb
	dw	offset dpcb
	dw	seg dpcb
	dw	offset pcb
	dw	seg pcb
	dw	offset dpcb
	dw	seg dpcb
	dw	offset pcb
	dw	seg pcb
	dw	offset dpcb
	dw	seg dpcb


;************************* CODE SECTION ****************************

public	deactivate_TPM
public	init_PCB_adj_modes
public	copy_PCB_para

public	P_get_TPM_installed_state
public	P_install_a_thai_printer_driver
public	P_deactivate_thai_printer_driver
public	P_return_original_int17h_vector
public	P_select_table_printing_mode
public	P_get_set_PCB
public	P_get_set_DPCB
public	P_select_bypass_mode
public	P_select_A0_expansion_mode
public	P_return_to_def_tab_settings
public	P_set_init_string

;===========================================================================
;
;	Deactivate_TPM
;
;	Purpose: Deactivate any active TSM's printer driver(s).
;	Input:	None
;	Return:	[return_code]
;===========================================================================
deactivate_TPM	proc	near
	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	push	si
	push	es

	;	Deactivate latest installed driver first.
dt_0:
	xor	di, di			;index to PCB table.
	mov	cx, 3			;loop counter.
	xor	al, al			;Used al to indicate # drivers 
					;deactivated in a pass
dt_1:
	push	ax
	mov	ah, GET_VECTOR		;Get current int 17h vector
	mov	al, PRINTER_INT
	int	DOS			;values return in ES:BX
	pop	ax
	mov	dx, es			;save code segment for comparison.
	les	si, dword ptr pcb_tbl[di]
	cmp	bx, word ptr es:[si].p_tpd_entry
	jne	dt_2
	cmp	dx, word ptr es:[si].p_tpd_entry + 2
	jne	dt_2
	mov	ah, P_DEACT_FUNC
	call	es:[si].p_priv_entry	;call printer driver's deactivate func.
	cmp	ah, ERR_NONE
	jne	dt_err
	inc	al
dt_2:
	add	di, 8
	loop	dt_1
	cmp	al, 0			;If no latest installed drv found then
	je	dt_ret			;try no more.
	jmp	dt_0			;Go back for another pass.

dt_err:
	mov	[return_code], ERR_MEM_DEALLC
dt_ret:
	pop	es
	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
deactivate_TPM	endp

;===========================================================================
;
;	Init_PCB_adj_modes
;
;	Purpose: Initialize a PCB with the current columnal adjust modes of
;		 the currently active VCB.
;		 The modes are
;			- check blank mode
;			- special character chaeck mode
;
;	Input: ES:DI <-- ptr to PCB or DPCB
;	       CS:BX    <-- ptr to VCB
;	       mask_spe_byte <-- mask use in special character checking.
;===========================================================================
init_PCB_adj_modes	proc	near
	push	ax
	mov	al, cs:[bx].vcb_check_blank	;Check blank status
	mov	es:[di].p_check_blank, al
	mov	al, cs:[bx].vcb_chk_blk_cnt	;Check blank character count
	mov	es:[di].p_chk_blk_cnt, al
	lea	ax, cs:pad_blank_table		;Check special char ptr
	mov	word ptr es:[di].p_chk_spe_ptr, ax
	mov	ax, cs
	mov	word ptr es:[di].p_chk_spe_ptr + 2, ax
	mov	al, cs:[mask_spe_byte]
	mov	es:[di].p_mask_spc_tbl, al
	pop	ax
	ret
init_PCB_adj_modes	endp

;============================================================================
;
;	Prep_for_PCB_access
;
;	Purpose: Init ES, Di register for access to a driver's PCB
;
;	Input: [BP].P_DX <-- driver's assigned printer number
;	Return: ES:DI ---> driver's PCB
;============================================================================

prep_for_PCB_access	proc	near
	push	cx
	mov	di, [bp].p_dx
	mov	cl, 3
	shl	di, cl
	les	di, dword ptr pcb_tbl[di]
	pop	cx
	ret
prep_for_PCB_access	endp

;============================================================================
;
;	Prep_for_DPCB_access
;
;	Purpose: Init ES, Di register for access to a driver's DPCB
;
;	Input: [BP].P_DX <-- driver's assigned printer number
;	Return: ES:DI ---> driver's DPCB
;============================================================================

prep_for_DPCB_access	proc	near
	push	cx
	mov	di, [bp].p_dx
	mov	cl, 3
	shl	di, cl
	add	di, 4
	les	di, dword ptr pcb_tbl[di]
	pop	cx
	ret
prep_for_DPCB_access	endp

;============================================================================
;
;	Check_print_number
;
;	Purpose: Check input printer number.
;
;	Input: [BP].P_DX <-- input printer number
;	Return: CY <-- illegal printer number
;			[return_code] <-- ERR_BAD_PARM
;		CN <-- printer number ok.
;============================================================================

check_printer_number	proc	near
	cmp	[bp].p_dx, MAX_PRN_NUM
	jbe	cp_1
	stc
	mov	[return_code], ERR_BAD_PARM
	ret

cp_1:
	clc
	ret
check_printer_number	endp

;============================================================================
;
;	Check_print_number_and_para
;
;	Purpose: Check input printer number and parameter
;
;	Input:	[BP].P_DX <-- input printer number
;		[BP].P_BL <-- parameter
;		BL <-- max value for parameter
;	Return: CY <-- illegal printer number or parameter
;			[return_code] <-- ERR_BAD_PARM
;		CN <-- printer number and parameter ok.
;============================================================================

check_printer_number_and_para	proc	near
	cmp	[bp].p_dx, MAX_PRN_NUM
	jbe	cpp_1
cpp_0:
	stc
	mov	[return_code], ERR_BAD_PARM
	ret

cpp_1:
	cmp	[bp].p_bl, bl
	ja	cpp_0
	clc
	ret
check_printer_number_and_para	endp

;===========================================================================
;
;	Check_driver_status
;
;	Purpose: See if specified driver is installed.
;
;	Input:	ES:DI <-- ptr to driver's PCB
;	Return:	CY <-- driver not installed
;			[return_code] <-- ERR_PRN_DRV_STA
;		CN <-- driver installed.
;===========================================================================

check_driver_status	proc	near
	cmp	es:[di].p_drv_id, 0
	ja	cd_2
	stc
	mov	[return_code], ERR_PRN_DRV_STA
	ret

cd_2:
	clc
	ret
check_driver_status	endp

;===========================================================================
;
;	Copy_PCB_para
;
;	Purpose: Copy operating parameters of a src PCB to a dst PCB
;	Input:	DS:SI <-- ptr to source PCB
;		ES:DI <-- ptr to destination PCB
;	Note:	A value of -1 in source PCB indicate that the entry is to be 
;		skipped.
;===========================================================================
copy_PCB_para	proc	near
	push	ax
	mov	al, [si].p_cut_sheet
	cmp	al, -1
	je	copy_PCB_para_1
	mov	es:[di].p_cut_sheet, al
copy_PCB_para_1:
	mov	al, [si].p_orientation
	cmp	al, -1
	je	copy_PCB_para_2
	mov	es:[di].p_orientation, al
copy_PCB_para_2:
	mov	ax, [si].p_paper_len
	cmp	ax, -1
	je	copy_PCB_para_3
	mov	es:[di].p_paper_len, ax
copy_PCB_para_3:
	mov	al, [si].p_paper_sz
	cmp	al, -1
	je	copy_PCB_para_4
	mov	es:[di].p_paper_sz, al
copy_PCB_para_4:
	mov	al, [si].p_bot_marg
	cmp	al, -1
	je	copy_PCB_para_5
	mov	es:[di].p_bot_marg, al
copy_PCB_para_5:
	mov	al, [si].p_left_marg
	cmp	al, -1
	je	copy_PCB_para_6
	mov	es:[di].p_left_marg, al
copy_PCB_para_6:
	mov	al, [si].p_right_marg
	cmp	al, -1
	je	copy_PCB_para_7
	mov	es:[di].p_right_marg, al
copy_PCB_para_7:
	mov	al, [si].p_line_spc
	cmp	al, -1
	je	copy_PCB_para_8
	mov	es:[di].p_line_spc, al
copy_PCB_para_8:
	mov	al, [si].p_int_line_spc
	cmp	al, -1
	je	copy_PCB_para_9
	mov	es:[di].p_int_line_spc, al
copy_PCB_para_9:
	mov	al, [si].p_font
	cmp	al, -1
	je	copy_PCB_para_10
	mov	es:[di].p_font, al
copy_PCB_para_10:
	mov	al, [si].p_chr_tbl
	cmp	al, -1
	je	copy_PCB_para_11
	mov	es:[di].p_chr_tbl, al
copy_PCB_para_11:
	mov	al, [si].p_intl_chr_set
	cmp	al, -1
	je	copy_PCB_para_12
	mov	es:[di].p_intl_chr_set, al
copy_PCB_para_12:
	mov	ax, [si].p_style
	cmp	ax, -1
	je	copy_PCB_para_13
	mov	es:[di].p_style, ax
copy_PCB_para_13:
	mov	al, [si].p_color
	cmp	al, -1
	je	copy_PCB_para_14
	mov	es:[di].p_color, al
copy_PCB_para_14:
	mov	al, [si].p_chr_style
	cmp	al, -1
	je	copy_PCB_para_15
	mov	es:[di].p_chr_style, al
copy_PCB_para_15:
	mov	al, [si].p_just
	cmp	al, -1
	je	copy_PCB_para_16
	mov	es:[di].p_just, al
copy_PCB_para_16:
	mov	al, [si].p_tbl_prn
	cmp	al, -1
	je	copy_PCB_para_17
	mov	es:[di].p_tbl_prn, al
copy_PCB_para_17:
	mov	al, [si].p_bypass
	cmp	al, -1
	je	copy_PCB_para_18
	mov	es:[di].p_bypass, al
copy_PCB_para_18:
	mov	al, [si].p_pos_adj
	cmp	al, -1
	je	copy_PCB_para_19
	mov	es:[di].p_pos_adj, al
copy_PCB_para_19:
	mov	al, [si].p_sec_pos_adj
	cmp	al, -1
	je	copy_PCB_para_20
	mov	es:[di].p_sec_pos_adj, al
copy_PCB_para_20:
	mov	al, [si].p_a0_exp
	cmp	al, -1
	je	copy_PCB_para_21
	mov	es:[di].p_a0_exp, al
copy_PCB_para_21:
	mov	al, [si].p_status_check
	cmp	al, -1
	je	copy_PCB_para_22
	mov	es:[di].p_status_check, al

;*supoat after v.1.20 add download font status
copy_PCB_para_22:
	mov	al, [si].p_dlfont
	cmp	al, -1
	je	copy_PCB_para_23
	mov	es:[di].p_dlfont, al

;*supoat after v.1.20 add Thai CG code
copy_PCB_para_23:
	mov	al, [si].p_cg_code
	cmp	al, -1
	je	copy_PCB_para_24
	mov	es:[di].p_cg_code, al

;*supoat after v.1.30 add one pass printing
copy_PCB_para_24:
	mov	al, [si].p_one_pass
	cmp	al, -1
	je	copy_PCB_para_25
	mov	es:[di].p_one_pass, al

copy_PCB_para_25:
copy_PCB_para_r1:
	mov	al, [si].p_resrv1
	cmp	al, -1
	je	copy_PCB_para_r2
	mov	es:[di].p_resrv1, al

copy_PCB_para_r2:
	mov	al, [si].p_resrv2
	cmp	al, -1
	je	copy_PCB_para_r3
	mov	es:[di].p_resrv2, al

copy_PCB_para_r3:
	mov	al, [si].p_resrv3
	cmp	al, -1
	je	copy_PCB_para_r4
	mov	es:[di].p_resrv3, al

copy_PCB_para_r4:
	mov	al, [si].p_resrv4
	cmp	al, -1
	je	copy_PCB_para_r5
	mov	es:[di].p_resrv4, al

copy_PCB_para_r5:
	mov	al, [si].p_resrv5
	cmp	al, -1
	je	copy_PCB_para_r6
	mov	es:[di].p_resrv5, al

copy_PCB_para_r6:
	mov	al, [si].p_resrv6
	cmp	al, -1
	je	copy_PCB_para_r7
	mov	es:[di].p_resrv6, al

copy_PCB_para_r7:
	mov	al, [si].p_resrv7
	cmp	al, -1
	je	copy_PCB_para_r8
	mov	es:[di].p_resrv7, al

copy_PCB_para_r8:
	mov	al, [si].p_resrv8
	cmp	al, -1
	je	copy_PCB_para_r9
	mov	es:[di].p_resrv8, al

copy_PCB_para_r9:
	mov	al, [si].p_resrv9
	cmp	al, -1
	je	copy_PCB_para_r10
	mov	es:[di].p_resrv9, al

copy_PCB_para_r10:
	mov	al, [si].p_resrv10
	cmp	al, -1
	je	copy_PCB_para_r11
	mov	es:[di].p_resrv10, al

copy_PCB_para_r11:
	mov	al, [si].p_resrv11
	cmp	al, -1
	je	copy_PCB_para_r12
	mov	es:[di].p_resrv11, al

copy_PCB_para_r12:
	mov	al, [si].p_resrv12
	cmp	al, -1
	je	copy_PCB_para_r13
	mov	es:[di].p_resrv12, al

copy_PCB_para_r13:
	mov	al, [si].p_resrv13
	cmp	al, -1
	je	copy_PCB_para_r14
	mov	es:[di].p_resrv13, al

copy_PCB_para_r14:
	mov	al, [si].p_resrv14
	cmp	al, -1
	je	copy_PCB_para_r15
	mov	es:[di].p_resrv14, al

copy_PCB_para_r15:
	mov	al, [si].p_resrv15
	cmp	al, -1
	je	copy_PCB_para_x
	mov	es:[di].p_resrv15, al

copy_PCB_para_x:
	pop	ax
	ret
copy_PCB_para	endp

Subttl		Get TPM installed state.
Page
;============================================================================
;
;	P_get_TPM_installed_state
;
;	Purpose: Check to see if TPM is installed and
;		 if a thai printer driver is active.
;
;	Input: AH = e7h  -> TSM mux #
;	       BH = 3	 -> TPM channel #
;	       AL = 0	 -> get TPM installed state
;	       DX = PRINTER NUMBER (0, 1 or 2)
;	 		0 = LPT1 driver
;	 		1 = LPT2 driver
;	 		2 = LPT3 driver.
;
;	Return: AH <-- error code
;		AL <-- 0     -> TPM NOT INSTALLED
;		       0ffh  -> TPM INSTALLED
;	  	BX <-- THAI PRINTER MANAGER'S VERSION #
;	  	CX <-- ID OF ACTIVE THAI PRINTER DRIVER (with assigned printer #)
;	  	       (= 0 if no driver is active.)
;	  	DX <-- DRIVER TYPE
;	  		BIT 0 = 0 9-PIN
;	  			1 24-PIN
;	  		BIT 1 = 0 SHORT CARRIAGE
;	  			1 LONG CARRIAGE
;	Note: Corresponding values are return in BX, CX and DX only if
;	      TPM is installed.
;
;	Assigned thai printer driver's ID numbers are:
;
;	===================================
;		NON TSM's DRIVERS
;	===================================
;
;	101h	LQ800L		;EPSON 24-PIN'S
;	102h	LQ1000L
;	103h	LQ1500L
;	104h	LQ2500L
;	105h	SEIKO_L
;	106h	GQ3500L
;	107h	LQ1050L
;
;	111h	LQ800
;	112h	LQ1000
;	113h	LQ1500
;	114h	LQ2500
;	115h	SEIKOSHA
;	116h	GQ3500
;	117h	LQ1050
;
;	121H	LX80L		;EPSON 9-PIN'S
;	122H	FX80L
;	123H	FX85L
;	124H	FX100L
;	125H	FX105L
;	126H	FX800L
;	127H	FX1000L
;	128H	EX800L
;	129H	EX1000L
;	12AH	RX80L
;	12BH	RX80FTPL
;	12CH	RX100L
;	
;	141H	LX80
;	142H	FX80
;	143H	FX85
;	144H	FX100
;	145H	FX105
;	146H	FX800
;	147H	FX1000
;	148H	EX800
;	149H	EX1000
;	14AH	RX80
;	14BH	RX80FTP
;	14CH	RX100
;	
;	;	NON EPSON PRINTERS
;	
;	161H	C. ITOH CI3500 (Model 20)
;	162H	COMPUPRINTER
;	163H	KIENZLE PASSBOOK PRINTER
;	166H	GENICOML
;	167h	LQ1500BL	; BAY'S 15 CPI
;	168h	LQ1500PL	; PTT's (sup/sub)
;
;	181h	C. ITOH CI3500L
;	183h	KIENZLE PASSBOOK PRINTER (LAN config)
;	184h	LQ2500A (BANK AYUDHAYA VERSION)
;	185h	SEIKO_A (BANK AYUDHAYA VERSION)
;	186H	GENICOM
;	187H	LQ1500B		; BAY'S 15 CPI
;	188h	LQ1500P		; PTT's (sup/sub)
;	
;	===================================
;		   TSM's DRIVERS
;	===================================
;
;	201h	LQ800T		;EPSON 24-PIN'S
;	202h	LQ1000T
;	203h	LQ1500T
;	204h	LQ2500T
;	205h	SEIKO_T
;	206h	LQ1050T
;	
;	301H	LX80T		;EPSON 9-PIN'S
;	302H	LX800T
;	303H	FX80T
;	304H	FX85T
;	305H	FX100T
;	306H	FX105T
;	307H	FX800T
;	308H	FX1000T
;	309H	EX800T
;	30AH	EX1000T
;	30BH	RX80T
;	30CH	RX80FTPT
;	30DH	RX100T
;	
;	;	NON EPSON PRINTERS
;	
;	401H	CI3500T (C. ITOH Model 20)
;	
;	;	LASER PRINTERS 
;	
;	501H	GQ3500T
;============================================================================

P_get_TPM_installed_state	proc	near
	mov	[bp].p_al, INSTALLED
	mov	[bp].p_bx, VERSION_ID
	call	check_printer_number
	jc	p_gi_ret
	call	prep_for_PCB_access		;Return driver ID & type
	mov	ax, es:[di].p_drv_id
	mov	[bp].p_cx, ax
	mov	ax, es:[di].p_drv_type
	mov	[bp].p_dx, ax
p_gi_ret:
	ret
P_get_TPM_installed_state	endp

Subttl		Install a thai printer driver
Page
;============================================================================
;
;	P_install_a_thai_printer_driver
;
;	Purpose: Allow a TSM printer driver being installed to
;		 identify itself to TSM so that TSM will know of its existence.
;		 Initialize the driver's printer control blocks and operating parameters
;		 from TSM's printer control blocks and operating parameters.
;		 A printer driver has 2 control blocks --- printer control block (PCB) 
;		 and default printer control block (DPCB).
;
;	Input:	AH = e7h  -> TSM mux #
;	 	BH = 3    -> TPM channel #
;		AL = 1    -> install a thai printer driver
;	 	DX = PRINTER NUMBER (0, 1 or 2)
;	 	DS:SI = Ptr to driver's printer control block. (PCB)
;	 	DS:DI = Ptr to driver's default printer control block. (DPCB)
;
;	Return: AH = error code
;============================================================================

P_install_a_thai_printer_driver	proc	near
	call	check_printer_number
	jc	p_i_ret

	;	Store pointers to drivers's PCB & DPCB in system table.

	mov	bx, [bp].p_dx
	mov	cl, 3
	shl	bx, cl
	mov	ax, [bp].p_ds
	mov	word ptr pcb_tbl[bx + 2], ax
	mov	word ptr pcb_tbl[bx + 6], ax
	mov	ax, [bp].p_si
	mov	word ptr pcb_tbl[bx], ax
	mov	ax, [bp].p_di
	mov	word ptr pcb_tbl[bx + 4], ax

	;	Init. driver's check blank & special character check modes.

	lea	bx, system_vcb
	mov	ax, [bp].p_ds
	mov	es, ax
	mov	di, [bp].p_si
	call	init_PCB_adj_modes
	mov	di, [bp].p_di
	call	init_PCB_adj_modes

	;	Init operating parameters of TSM's printer driver.

	cmp	[bp].p_dx, 0
	jne	p_i_ret
	lea	si, pcb			;values from tsm.cfg file are now in system PCB.
	mov	ah, P_INIT_DPCB_FUNC
	call	es:[di].p_priv_entry

;	lea	si, pcb			;values from tsm.cfg file are now in system PCB.
;	mov	ah, P_INIT_FROM_PCB_FUNC
;	call	es:[di].p_priv_entry
p_i_ret:
	ret
P_install_a_thai_printer_driver	endp

Subttl		Deactivate thai printer driver
Page
;============================================================================
;
;	P_deactivate_thai_printer_driver 
;
;	Purpose: Notify TPM that an active printer driver is about to be deactivated.
;		 Change entries in TPM's PCB table to reflect new status.
;	Input: AH = e7h  -> TSM mux #
;	       BH = 3	 -> TPM channel #
;	       AL = 2	 -> deactivate thai printer driver
;	       DX = PRINTER NUMBER (0, 1 or 2)
;
;	Return: AH = error code
;============================================================================

P_deactivate_thai_printer_driver	proc	near
	call	check_printer_number
	jc	p_d_ret
	mov	bx, [bp].p_dx
	mov	cl, 3
	shl	bx, cl
	mov	ax, cs
	mov	word ptr pcb_tbl[bx + 2], ax
	mov	word ptr pcb_tbl[bx + 6], ax
	lea	ax, pcb
	mov	word ptr pcb_tbl[bx], ax
	lea	ax, dpcb
	mov	word ptr pcb_tbl[bx + 4], ax
p_d_ret:
	ret
P_deactivate_thai_printer_driver	endp

Subttl		Return original int17h vector
Page
;============================================================================
;
;	P_return_original_int17h_vector
;
;	Purpose: Get original int 17h vector. The original int 17h
;		 vector is the vector before any TSM printer driver is intalled.
;
;	Input:	AH = e7h  -> TSM mux #
;		BH = 3    -> TPM channel #
;		AL = 3    -> return original int17h vector
;
;	Return: AH = error code
;		ES:DI <-- ORIGINAL INT 17H VECTOR (segment:offset)
;============================================================================

P_return_original_int17h_vector	proc	near
	lea	di, pcb
	les	di, [di].p_org_int17
	mov	[bp].p_di, di
	mov	[bp].p_es, es
	ret
P_return_original_int17h_vector	endp

Subttl		Select table printing mode
Page
;============================================================================
;
;	P_select_table_printing_mode
;
;	Purpose: Set the table printing mode of an active TSM printer driver.
;
;	Input:	AH = e7h  -> TSM mux #
;		BH = 3    -> TPM channel #
;		AL = 4    -> select table printing mode
;		BL = 0	SELECT NORMAL MODE
;			(cancel table printing mode)
;		     1	SELECT TABLE PRINTING MODE 1
;			Enter the table printing mode in which special
;			graphic characters are extended downward so
;			that gap between the graphic chars are reduced.
;		     2	SELECT TABLE PRINTING MODE 2
;			Enter table printing mode 2, special graphic
;			chars are extended both upward and downward.
;		DX = PRINTER NUMBER (0, 1 or 2)
;
;	Return: AH = error code
;
;	Note:	Also selectable through ESC 0bfh n command.
;		ESC '@' will reset the driver's table printing mode to the
;		default as specified by the driver's DPCB.
;============================================================================

P_select_table_printing_mode	proc	near
	call	check_printer_number
	jc	p_t_ret

	;	Call appropriate private routine of printer driver.

	call	prep_for_PCB_access
	call	check_driver_status
	jc	p_t_ret
	mov	ah, P_TBL_PRN_FUNC
	mov	al, [bp].p_bl
	call	dword ptr es:[di].p_priv_entry
	cmp	ah, ERR_NONE
	je	p_t_ret
	mov	[return_code], ERR_BAD_PARM
p_t_ret:
	ret
P_select_table_printing_mode	endp

;============================================================================
;
;	Get_PCB
;
;	Input:	[BP].P_DX <-- printer number
;	Return:	[BP].P_ES : [BP]._P_DI ---> ptr to driver's PCB
;============================================================================

get_PCB	proc	near
	call	prep_for_PCB_access
	call	check_driver_status
	jc	gp_ret
	mov	[bp].p_es, es
	mov	[bp].p_di, di
gp_ret:
	ret
get_PCB	endp

;============================================================================
;
;	Set_PCB
;
;	Input:	[BP].P_DS : [BP].P_SI <--- ptr to source DPCB
;		[BP].P_DX <--- printer number
;============================================================================

set_PCB	proc	near
	;	Call appropriate private routine of printer driver.

	call	prep_for_PCB_access
	call	check_driver_status
	jc	sp_ret
	mov	ah, P_INIT_FROM_PCB_FUNC
	mov	bx, [bp].p_si
	mov	si, bx
	mov	bx, [bp].p_ds
	push	ds
	mov	ds, bx
	call	dword ptr es:[di].p_priv_entry
	pop	ds
	cmp	ah, ERR_NONE
	je	sp_ret
	mov	[return_code], ERR_BAD_PARM
sp_ret:
	ret
set_PCB	endp

Subttl		Get/set PCB
Page
;============================================================================
;
;	P_get_set_PCB
;
;	Purpose: 1) To obtain current operational parameters of an active
;		    TSM printer driver.
;		 2) To set the operational parameters of an active TSM printer driver.
;		    Values in source PCB will be copied to driver's PCB.
;		    Control strings will be sent to printer to set 
;		    its operation to match the values in source PCB.
;
;	Input:	AH = e7h  -> TSM mux #
;		BH = 3    -> TPM channel #
;		AL = 5    -> Get/set PCB
;		DX = PRINTER NUMBER (0, 1 or 2)
;
;	case:	BL = 0	  -> Get printer control block
;			     To obtain current operational parameters of an active
;			     TSM printer driver.
;			
;			     Return: AH = error code
;				     ES = segment of driver's PCB.
;				     DI = offset of driver's PCB.
;
;	case:	BL = 1    -> set printer control block
;			     DS = segment of source PCB
;			     SI = offset  of source PCB
;
;			     Return: AH = error code
;
;	Note: Contents of a driver's PCB should NOT be
;	      changed. If they are the result will be unpredictable.
;============================================================================
P_get_set_PCB_table	label	word
		dw	get_PCB		; 0 - get PCB
		dw	set_PCB		; 1 - set PCB
P_GET_SET_PCB_TABLE_END	= ($ - P_get_set_PCB_table)/2 -1

P_get_set_PCB	proc	near
	mov	bl, P_GET_SET_PCB_TABLE_END
	call	check_printer_number_and_para
	jc	p_gs_ret

	;	Call the appropriate procedure
	;
	mov	bl, [bp].p_bl		;Get sub-function
	xor	bh, bh
	shl	bx, 1
	jmp	P_get_set_PCB_table[bx]

p_gs_ret:
	ret
P_get_set_PCB	endp

;============================================================================
;
;	Get_DPCB
;
;	Input:	[BP].P_DX <-- printer number
;	Return:	[BP].P_ES : [BP]._P_DI ---> ptr to driver's DPCB
;============================================================================

get_DPCB	proc	near
	call	prep_for_DPCB_access
	call	check_driver_status
	jc	gd_ret
	mov	[bp].p_es, es
	mov	[bp].p_di, di
gd_ret:
	ret
get_DPCB	endp

;============================================================================
;
;	Set_DPCB
;
;	Input:	[BP].P_DS : [BP].P_SI <--- ptr to source DPCB
;		[BP].P_DX <--- printer number
;============================================================================

set_DPCB	proc	near
	;	Call appropriate private routine of printer driver.

	call	prep_for_DPCB_access
	call	check_driver_status
	jc	sd_ret
	mov	ah, P_INIT_DPCB_FUNC
	mov	bx, [bp].p_si
	mov	si, bx
	mov	bx, [bp].p_ds
	push	ds
	mov	ds, bx
	call	dword ptr es:[di].p_priv_entry
	pop	ds
	cmp	ah, ERR_NONE
	je	sd_ret
	mov	[return_code], ERR_BAD_PARM
sd_ret:
	ret
set_DPCB	endp

Subttl		Get/set DPCB
Page
;============================================================================
;
;	P_get_set_DPCB
;
;	Purpose: 1) To get an active TSM printer driver's default operating
;		    parameters.
;		    When the printer driver receives an initialize
;		    printer command (ESC '@'), all settings will revert
;		    to the default values as specified by its default printer
;		    control block. (DPCB).
;		 2) To set an active TSM printer driver's default operating parameters.
;		    Values in source DPCB will be copied to the driver's DPCB.
;
;	Input:	AH = e7h  -> TSM mux #
;		BH = 3    -> TPM channel #
;		AL = 6    -> Get/set default printer control block
;		DX = PRINTER NUMBER (0, 1 or 2)
;
;	case:	BL = 0	  -> Get default printer control block
;			     Return: AH = error code
;				     ES = segment of driver's DPCB.
;				     DI = offset of driver's DPCB.
;
;	case:	BL = 1    -> set default printer control block
;			     DS = segment of source DPCB.
;			     SI = offset of source DPCB.
;			     Return: AH = error code
;
;	Note: Contents of a driver's default printer control
;	      block should NOT be changed. If they are the
;	      result will be unpredictable.
;============================================================================
P_get_set_DPCB_table	label	word
		dw	get_DPCB		; 0 - get PCB
		dw	set_DPCB		; 1 - set PCB
P_GET_SET_DPCB_TABLE_END	= ($ - P_get_set_DPCB_table)/2 -1

P_get_set_DPCB	proc	near
	mov	bl, P_GET_SET_DPCB_TABLE_END
	call	check_printer_number_and_para
	jc	p_gsd_ret

	;	Call the appropriate procedure
	;
	mov	bl, [bp].p_bl		;Get sub-function
	xor	bh, bh
	shl	bx, 1
	jmp	P_get_set_DPCB_table[bx]

p_gsd_ret:
	ret
P_get_set_DPCB	endp

Subttl		Select BYPASS mode
Page
;============================================================================
;
;	P_select_bypass_mode
;
;	Purpose: Set the BYPASS mode of an active TSM printer driver.
;
;	Input:	AH = e7h  -> TSM mux #
;		BH = 3    -> TPM channel #
;		AL = 7    -> select bypass mode
;		BL = 0	ENTER NORMAL MODE
;		   = 1	ENTER BYPASS MODE in which all requests are
;			passed through to original 17h handler.
;		DX = PRINTER NUMBER (0, 1 or 2)
;
;	Return: AH = error code
;
;	Note: ESC 0B7H n command will also select BYPASS mode but only temporarily.
;	      ESC '@' will reset the driver's BYPASS mode to the
;	      default as specified by the driver's DPCB.
;============================================================================

P_select_bypass_mode	proc	near
	call	check_printer_number
	jc	p_b_ret

	;	Call appropriate private routine of printer driver.

	call	prep_for_PCB_access
	call	check_driver_status
	jc	p_b_ret
	mov	ah, P_BYPASS_FUNC
	mov	al, [bp].p_bl
	call	dword ptr es:[di].p_priv_entry
	cmp	ah, ERR_NONE
	je	p_b_ret
	mov	[return_code], ERR_BAD_PARM
p_b_ret:
	ret
P_select_bypass_mode	endp

Subttl		Select A0-expansion mode
Page
;============================================================================
;
;	P_select_A0_expansion_mode
;
;	Purpose: Set the A0-EXPANSION mode of an active TSM printer driver.
;
;	Input:	AH = e7h  -> TSM mux #
;		BH = 3    -> TPM channel #
;		AL = 8    -> select A0-expansion mode
;		BL = 0	CANCEL A0-EXPANSION MODE
;			The character A0 is treated no differently than
;			other printable character.
;		     1	ENTER A0-EXPANSION MODE 1
;			In this mode, the driver keeps a running count
;			of all lower vowels and upper vowels seen
;			since the beginning of the current line or
;			the last A0 character seen. When the next A0 is
;			received, if n is the number of lower and
;			upper vowels seen since the beginning of the
;			line or the last A0 seen, then the driver will
;			expand A0 to n spaces.
;		     2	ENTER A0-EXPANSION MODE 2
;			Same as mode 1 except that the # of spaces is
;			n + 1 instead. This is the default operating
;			mode at driver installation time.
;		DX = PRINTER NUMBER (0, 1 or 2)
;
;	Return: AH = error code
;
;	Note:	ESC 0b7h n will also select A0 expansion mode.
;		ESC '@' will reset A0-expansion mode to the
;		default as specified by the driver's DPCB.
;============================================================================

P_select_A0_expansion_mode	proc	near
	call	check_printer_number
	jc	p_e_ret

	;	Call appropriate private routine of printer driver.

	call	prep_for_PCB_access
	call	check_driver_status
	jc	p_e_ret
	mov	ah, P_A0_EXP_FUNC
	mov	al, [bp].p_bl
	call	dword ptr es:[di].p_priv_entry
	cmp	ah, ERR_NONE
	je	p_e_ret
	mov	[return_code], ERR_BAD_PARM
p_e_ret:
	ret
P_select_A0_expansion_mode	endp

Subttl		Return to default tab settings
Page
;============================================================================
;
;	P_return_to_def_tab_settings
;
;	Purpose: Set a printer's tab stops at columns 9, 17, 25, 33 ...
;		 (relative to 10 CPI)
;
;	Input:	AH = e7h  -> TSM mux #
;		BH = 3    -> TPM channel #
;		AL = 9    -> return to default tab settings
;		DX = PRINTER NUMBER (0, 1 or 2)
;
;	Return: AH = error code
;============================================================================

P_return_to_def_tab_settings	proc	near
	call	check_printer_number
	jc	p_ts_ret

	;	Call appropriate private routine of printer driver.

	call	prep_for_PCB_access
	call	check_driver_status
	jc	p_ts_ret
	mov	ah, P_RESET_HT_FUNC
	call	dword ptr es:[di].p_priv_entry
	cmp	ah, ERR_NONE
	je	p_ts_ret
	mov	[return_code], ERR_BAD_PARM
p_ts_ret:
	ret
P_return_to_def_tab_settings	endp

;===========================================================================
;
;	P_set_init_string
;
;	Purpose: Set the initialize string which is to be sent to printer
;		 every time the driver receives an initialize printer command
;		 (ESC '@'). The initialize routine of the driver will
;		 send the initialize string before it does anything else.
;
;	Input:	AH = e7h
;		AL = 0ah
;		BH = 3
;		CX = String length ( <= 128)
;		DX = PRINTER NUMBER (0, 1 or 2)
;		DS:SI = Ptr to initialize string.
;
;	Return:	AH = error code
;
;===========================================================================
P_set_init_string	proc	near
	call	check_printer_number
	jc	p_si_ret

	;	Call appropriate private routine of printer driver.

	call	prep_for_PCB_access
	call	check_driver_status
	jc	p_si_ret
	mov	ah, P_SET_INIT_STR_FUNC
	mov	cx, [bp].p_cx
	mov	si, [bp].p_si
	mov	bx, [bp].p_ds
	push	ds
	mov	ds, bx
	call	dword ptr es:[di].p_priv_entry
	pop	ds
	cmp	ah, ERR_NONE
	je	p_si_ret
	mov	[return_code], ERR_BAD_PARM
p_si_ret:
	ret
P_set_init_string	endp

code	ends
	end











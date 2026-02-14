PAGE    62,132
TITLE   TSM THAI PRINTER DRIVER : INT 17h MODULE

;===========================================================================
;
;	Program:	PRINT17T.ASM
;
;			--------------------------------
;			For Epson's printers.
;			--------------------------------
;
;	Module :	Printer process
;			(other modules are	Buffer process
;						Control code process
;						Justify process)
;	written:	11/16/87
;
;	by     :	Chuchart Chaiboonruang
;			
;	For    :	Sahaviriya Infortech Company
;
;	Update :
;		02/23/88	Add version id function
;		29 Mar 1991	Release version 1.20P
;				- support 7 code
;				- fix bugs.
;		5 April 1991	Release version 1.20P for national bank.
;				- fix esc 6 bugs.
;
;		31 Oct 1991	Support LQ1170 with one-pass printing.
;
;		12 May 1992	Support DTM code
;
;		21 Sep 1992	Release with TSM 1.30B Beta 1
;				fix problem on Twin Head 590 in case
;				call to ext func. in BIOS will hang system
;
;		16 Oct 1992	Release with TSM 1.30B with TSM 1.30C
;
;		27 Sep 1993	Release with TSM 1.30C with TSM 1.30C
;				add Thai SANYO Code for KUNG THAI BANK
;
;		Assigned ID numbers are:
;			101h	LQ800L		;EPSON 24-PIN'S
;			102h	LQ1000L
;			103h	LQ1500L
;			104h	LQ2500L
;			105h	SEIKO_L		;SEIKOSHA BP-5420AI
;			106h	LQ850L
;			107h	LQ1050L
;			108h	LQ500L
;
;			111h	LQ800
;			112h	LQ1000
;			113h	LQ1500
;			114h	LQ2500
;			115h	SEIKOSHA	;SEIKOSHA BP-5420AI
;			116h	LQ850
;			117h	LQ1050
;			118h	LQ500
;
;			121H	LX80L		;EPSON 9-PIN'S
;			122H	FX80L
;			123H	FX85L
;			124H	FX100L
;			125H	FX105L
;			126H	FX800L
;			127H	FX1000L
;			128H	EX800L
;			129H	EX1000L
;			12AH	RX80L
;			12BH	RX80FTPL
;			12CH	RX100L
;			12DH	LX800L
;			12EH	BP5420FL	;SEIKOSHA BP-5420FA
;
;			141H	LX80
;			142H	FX80
;			143H	FX85
;			144H	FX100
;			145H	FX105
;			146H	FX800
;			147H	FX1000
;			148H	EX800
;			149H	EX1000
;			14AH	RX80
;			14BH	RX80FTP
;			14CH	RX100
;			14DH	LX800
;			14EH	BP5420FA	;SEIKOSHA BP-5420FA
;
;			;	NON EPSON PRINTERS
;
;			161H	C. ITOH CI3500 (Model 20)
;			162H	COMPUPRINTER
;			163H	KIENZLE PASSBOOK PRINTER
;			166H	GENICOML
;			167h	LQ1500BL	; BAY'S 15 CPI (OLD SIC ASCII)
;			168h	LQ1500PL	; PTT's (sup/sub)
;			169H	LQ1500SL	; ESSO'S 15 CPI (NEW ASCII)
;
;			181h	C. ITOH CI3500L
;			183h	KIENZLE PASSBOOK PRINTER (LAN config)
;			184h	LQ2500A		; SPC VERSION FOR BANK SRI.
;			185h	SEIKO_A		; SPC VERSION FOR BANK SRI.
;			186H	GENICOM
;			187H	LQ1500B		; BAY'S 15 CPI (OLD SIC ASCII)
;			188h	LQ1500P		; PTT's (sup/sub)
;			189H	LQ1500S		; ESSO'S 15 CPI (NEW ASCII)
;
;			;	SPECIAL CASE
;
;			200h	GQ3500 LASER PRINTER
;
;			===================================
;				   TSM's DRIVERS
;			===================================
;		
;			201h	LQ800T		;EPSON 24-PIN'S
;			202h	LQ1000T
;			203h	LQ1500T
;			204h	LQ2500T
;			205h	SEIKO_T
;			206h	LQ850T
;			207h	LQ1050T
;			208h	LQ500T
;			209h	LQ2550T
;			20Ah	LQ1170T
;
;			240h	EPSONLQT (LQ2550)
;			250h	NECLQT
;
;			284h	LQ2500TB	;BAY's old SIC ASCII
;		
;			301H	LX80T		;EPSON 9-PIN'S
;			302H	LX800T
;			303H	FX80T
;			304H	FX85T
;			305H	FX100T
;			306H	FX105T
;			307H	FX800T
;			308H	FX1000T
;			309H	EX800T
;			30AH	EX1000T
;			30BH	RX80T
;			30CH	RX80FTPT
;			30DH	RX100T
;		
;			340H	EPSONFXT (FX1050)
;
;			389H	EX800TX
;			38AH	EX1000TX
;
;			;	NON EPSON PRINTERS
;		
;			401H	CI3500T (C. ITOH Model 20)
;		
;			;	LASER PRINTERS 
;		
;			501H	GQ3500T
;
;			;	HP LASER PRINTERS
;
;			601H	TSF1LJ2 (HP LaserJet soft-font)
;			602H	TNW1LJ2 (HP LaserJet catridge-font)
;
;			701H	TSF1PDJ (HP DeskJet soft-font)
;
;			801H	TSF1PJ  (HP PaintJet soft-font)
;			802H	TSF1PJXL (HP PaintJet XL soft-font)
;
;
;		*Note*	GENEUS and any Thai applications that use
;			Turbo Pascal Library assume printer id.
;			100-120 and 200-300 are LQ printers
;			else assume FX printers
;
;		*Note*	GENEUS VAT version assume
;			printer id. 100-120 and 200-300 are LQ printers
;			printer id. 300-400 are FX (9 pin) printers
;			assume LQ for other value & when no driver 
;
;	 COMMAND TAIL SWITCHES
;
;		/D	Deactivate.
;		/T	Set default line spacing as 1/4 inch
;			(for printing of thai texts)
;			Default = 1/6 inch
;		/S	Enable status pre-checking
;			Normal printer status check is bypassed at entry of
;			int 17h's function 0 (AH = 0) but this switch will
;			specify that a printer status check is to be performed
;			at the entry to int 17h's function 0.
;			This feature is for application programs need
;			to have status of printer returned quickly.
;			Default = no status pre-checking.
;		/P=n	Select printer port.
;				n = 0	Select printer port 0.
;				n = 1	Select printer port 1.
;				n = 2	Select printer port 2.
;				Default = printer port 0.
;		/A=n	Enable/disable check blank & special character check modes
;				n = 0	disable
;				n = 1	enable
;		/C=n	Select code translation table
;				n = 1   Sahaviriya TISI code
;				n = 2   TISI 988-2533 code
;				n = 3   IBM TISI code
;				n = 4   IRC TISI code
;				n = 5   Old Sahaviriya code
;				n = 6   KU-1 code
;				n = 7   KU-2 code
;				n = 8   DTM code
;				n = 9   SANYO code
;
;		/L=n	Select Line Pass printing
;				n = 1   One pass
;				n = 3   Three pass
;
;===========================================================================

include	tpm.inc

PSP_ENV_SEG_OFFSET	=	2ch	;offset in program segment prefix
					;where the environment segment is
					;stored.
PSP_COMMAND_TAIL_OFFSET	=	81h	;offset in PSP where command tail
					;are stored.

;----------- COMMAND TAIL SWITCH ------

DEACTIVATE_SWITCH	=	'D'	; deactivate
THAI_SWITCH		=	'T'	; Init line spacing for thai.
STATUS_SWITCH		=	'S'	; status pre-checking switch
PRINTER_SWITCH		=	'P'	; Select printer number (port)
ADJUST_MODE_SWITCH	=	'A'	; Enable/disable check blank + special
					;	character check modes.
CG_SWITCH		=	'C'	; Thai CG code 
ONE_PASS_SWITCH		=	'L'	; Line Pass print 

;------------ CMMD_TAIL_SWITCH WORD's BIT MAP --------------

DEACT_DRV_CMMD		=	0001h		;deactivate GQ3500 driver
THAI_SPC_CMMD		=	0002h		;init line spacing for thai.
STATUS_CMMD		=	0004h		;status pre-checking switch
PRINTER_CMMD		=	0008h		;Select printer number (port)
ADJUST_CMMD		=	0010h		;Enable/disable check blank mode
						;	& special character check modes.
CG_CMMD			=	0020h		;Thai CG
ONE_PASS_CMMD		=	0040h		;One pass

;============= VARS SECTION ================================================

public	code_option
public	cg_code
public	check_blank
public	A0_exp_mode
public	main_buffer
public	init_str
public	line_init_str
public	line_0_ctrl_code_buff
public	line_1_ctrl_code_buff
public	line_2_ctrl_code_buff
public	cut_sheet_selected
public	total_line_spacing
public	opt_intra_line_spacing
public	def_total_line_spacing
public	xmit_buffer
public	xmit_buff_cnt
public	xmit_buff_head
public	printer_number
public	avail1
public	avail2
public	pcb
public	dpcb
public	forward_adjust_table
public	backward_adjust_table
public	pcb_paper_len
public	pcb_bot_marg
public	pcb_left_marg
public	pcb_right_marg
public	pcb_font
public	pcb_chr_tbl
public	pcb_intl_chr_set
public	effective_master_style
public	effective_print_style
public	pcb_color
public	pcb_chr_style
public	pcb_just
public	in_cmmd_set
public	check_blank_cnt
public	spc_chr_chk_tbl
public	spc_chr_chk_mask
public	pos_adj
public	sec_pos_adj
public	reset_HT_seq
public	column_width_vary
public	enable_thai_char_seq
public	one_pass

extrn	process_table1:word
extrn	process_table2:word
extrn	process_table3:word

;----------------------------------------
;       ROM BIOS DATA AREAS             :
;----------------------------------------

data    segment at 40h
        org     8h
printer_base    dw      4 dup(?)        ; address of printers
        org     78h
print_tim_out   db      4 dup(?)        ; printer time-out variable
data    ends

code    segment	para	public	'code'
	assume  cs:code, ds:code

;-------------- EXTERNALS ----------------

extrn	write_buff:near
extrn	init_printer_prep:near
extrn	init_line_spacing:near
extrn	line1:near
extrn	line1_grph:near
extrn	line1_grph1:near
extrn	line1_grph2:near
extrn	reset_HT:near
extrn	check_PCB:near
extrn	init_from_PCB:near
extrn	copy_PCB:near
extrn	dump_xmit_buffer:near

public	set_code_option
public	codetrans
public	printer
public	print
public	initialize
public	setup_tbl_prn_mode
public	check_printer_status
public	set_bypass_mode
public	get_effective_char_size

;-------------- VARS ---------------------

return_code		db	?
reset_wait_count	dw	RESET_WAIT_VALUE
status_retry_count	dw	STATUS_RETRY_VALUE
wait_status_count	dw	WAIT_STATUS_VALUE
active_handler		dw	offset normal_handler	;jmp addr to active 
							;int 17h handler
psp_seg			dw	?		;current psp segment

%out	Include	CODETRAN.inc ...
include	codetran.inc		;code translation table
code_option		dw	DEFAULT_OPTION

;===========================================================================
;
;	set_code_option
;
;	Purpose: select code option from cg_code
;
set_code_option		proc	near
	push	ax
	push	bx

	cmp	cs:cg_code,USE_DEFAULT
	je	sco_1
	cmp	cs:cg_code,MAX_CODE
	jbe	sco_2
sco_1:
	mov	cs:cg_code,TIS_SIC_CODE
sco_2:
	xor	bx,bx
	mov	bl,cs:cg_code
	add	bx,bx
	mov	ax,cs:codetrans_option[bx]
	mov	cs:code_option,ax

	pop	bx
	pop	ax
	ret
set_code_option		endp

;===========================================================================
;
;	Codetrans
;
;	Purpose: Convert Thai data code befor send to printer
;
;	INPUT :	AL <-- data byte
;	OUTPUT: AL = translate data
;===========================================================================
codetrans	proc    near
	cmp	al,80h		;Is Thai data
	jae	codet_1		;yes
	jmp	codet_x
codet_1:
	cmp	cs:cg_code,DEFAULT_CODE
	je	codet_x

	cmp	cs:cg_code,TIS_SIC_CODE
	jne	codet_2
	jmp	codet_x
codet_2:
	cmp	cs:cg_code,MAX_CODE
	jbe	codet_3
	jmp	codet_x
codet_3:
	push	bx
	xor	bx,bx
	mov	bl,cs:cg_code
	add	bx,bx
	mov	bx,cs:codetrans_table[bx]
	sub	al,80h
	xlat	cs:[bx]
	pop	bx
codet_x:
	;
	;	Test stub here
	;
	ret
codetrans	endp

;===========================================================================
;
;	p_deact
;
;	Purpose: Deactivate driver
;			- restore int 17h vector
;			- deallocate driver's allocated memory.
;	Return: AH <-- error code
;			ERR_NONE	successful
;			ERR_MEM_DEALLC	Driver memory deallocation error.
;===========================================================================
p_deact	proc	near
	;	Restore printer int vector.
	;
	push	ds
	lds	dx, [old_int17]
	mov	al, PRINTER_INT
	mov	ah, SET_VECTOR
	int	DOS
	pop	ds
	push	cs
	pop	es
	mov	ah, MEM_DEALLOC		;free program's space
	int	DOS
	jnc	p_d_ret
	mov	[return_code], ERR_MEM_DEALLC
p_d_ret:
	ret
p_deact	endp

;===========================================================================
;
;	Set_bypass_mode
;
;	Input:	AL <-- mode selector.
;	Return: None
;===========================================================================
set_bypass_mode	proc	near
	cmp	al, 1
	ja	sb_ret
	mov	cs:[pcb_bypass], al
	je	sb_1
	mov	cs:[active_handler], offset normal_handler
	ret
sb_1:
	mov	cs:[active_handler], offset bypass_handler
sb_ret:
	ret
set_bypass_mode	endp

;===========================================================================
;
;	p_select_bypass_mode
;
;	Purpose: Select bypass mode
;	Input:	AL <-- mode selection
;			0 select normal mode
;		  	1 select bypass mode --- all call are routed to
;						 original 17h handler.
;	Return: AH <- error code
;===========================================================================
p_select_bypass_mode	proc	near
	mov	al, [bp].p_al
	cmp	al, 1
	ja	p_sb_2
	call	set_bypass_mode
	ret
p_sb_2:
	mov	[return_code], ERR_BAD_PARM
	ret
p_select_bypass_mode	endp

;===========================================================================
;
;	Setup_tbl_prn_mode
;
;	Input:	AL <-- table printing mode selector
;	Return:	None.
;===========================================================================
setup_tbl_prn_mode	proc	near
	cmp	al, 2
	ja	stp_ret
	mov	[pcb_tbl_prn], al
	je	stp_2
	cmp	al, 1
	je	stp_1

stp_0:	; reset to normal mode

	mov	[process_table1], offset line1
	mov	[process_table2], offset line1
	mov	[process_table3], offset line1
	ret

stp_1:	; select table printing mode 1

	mov	[process_table1], offset line1_grph
	mov	[process_table2], offset line1_grph
	mov	[process_table3], offset line1
	ret

stp_2:	; select table printing mode 2

	mov	[process_table1], offset line1_grph1
	mov	[process_table2], offset line1_grph
	mov	[process_table3], offset line1_grph2
stp_ret:
	ret
setup_tbl_prn_mode	endp

;===========================================================================
;
;	p_select_table_printing_mode
;
;	Purpose: Select driver's table printing mode
;	Input:	AL = 0	SELECT NORMAL MODE
;			(cancel table printing mode)
;		     1	SELECT TABLE PRINTING MODE 1
;			Enter the table printing mode in which special
;			graphic characters are extended downward so
;			that gap between the graphic chars are reduced.
;		     2	SELECT TABLE PRINTING MODE 2
;			Enter table printing mode 2, special graphic
;			chars are extended both upward and downward.
;	Return:	AH = error code
;===========================================================================
p_select_table_printing_mode	proc	near
	mov	al, [bp].p_al
	cmp	al, 2
	jbe	p_stp_1
	mov	[return_code], ERR_BAD_PARM
	ret

p_stp_1:
	call	setup_tbl_prn_mode
	ret
p_select_table_printing_mode	endp

;===========================================================================
;
;	p_select_A0_expansion_mode
;
;	Purpose: Select driver's A0-expansion mode.
;	Input:	AL = 0	CANCEL A0-EXPANSION MODE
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
;	Return:	AH = return code
;===========================================================================
p_select_A0_expansion_mode	proc	near
	cmp	[bp].p_al, _A0_EXP_MODE_2
	jbe	p_ae_1
	mov	[return_code], ERR_BAD_PARM
	ret

p_ae_1:
	mov	al, [bp].p_al
	mov	[a0_exp_mode], al
	ret
p_select_A0_expansion_mode	endp

;===========================================================================
;
;	p_reset_HT
;
;	Purpose: Set printer's tab stops at columns 9, 17, 25, 33 ...
;		(relative to 10 CPI)
;	Input:	None.
;===========================================================================
p_reset_HT	proc	near
	call	reset_HT
	ret
p_reset_HT	endp

;===========================================================================
;
;	p_init_from_PCB
;
;	Purpose: To copy values in a source PCB to driver's PCB.
;		 Initialize printer to match parameters set in PCB
;	Input:	DS:SI = Ptr to source PCB
;===========================================================================
p_init_from_PCB	proc	near
	mov	si, [bp].p_si
	push	ds
	mov	ds, [bp].p_ds
	call	check_PCB
	jnc	p_ip_1
	pop	ds
	mov	[return_code], ERR_BAD_PARM
	ret

p_ip_1:
	lea	di, pcb
	push	cs
	pop	es
	call	copy_PCB
	pop	ds
	lea	si, pcb
	call	init_from_PCB
	ret
p_init_from_PCB	endp

;===========================================================================
;
;	p_init_DPCB
;
;	Purpose: To copy values in a source DPCB into driver's DPCB
;	Input:	DS:SI = Ptr to source DPCB
;===========================================================================
p_init_DPCB	proc	near
	mov	si, [bp].p_si
	push	ds
	mov	ds, [bp].p_ds
	call	check_PCB
	jnc	p_id_1
	pop	ds
	mov	[return_code], ERR_BAD_PARM
	ret

p_id_1:
	lea	di, dpcb
	push	cs
	pop	es
	call	copy_PCB

	lea	di, pcb
	push	cs
	pop	es
	call	copy_PCB

	pop	ds
	ret
p_init_DPCB	endp

;===========================================================================
;
;	p_set_init_str
;
;	Purpose: Set the initialize string which is to be sent to printer
;		every time the driver receives an initialize printer command
;		(ESC '@'). The initialize routine of the driver will
;		send the initialize string before it does anything else.
;	Input:	CX = String length ( <= 128)
;		DS:SI = Ptr to initialize string.
;	Return: AH = error code
;===========================================================================
p_set_init_str	proc	near
	cmp	[bp].p_cx, MAX_INIT_STR_LEN
	jbe	p_is_1
	mov	[return_code], ERR_BAD_PARM
	ret

p_is_1:
	mov	cx, [bp].p_cx
	mov	[init_str_len], cl
	lea	di, init_str_body
	mov	si, [bp].p_si
	push	cs
	pop	es
	cld
	push	ds
	mov	ds, [bp].p_ds
	rep	movsb
	pop	ds
p_is_ret:
	ret
p_set_init_str	endp

;===========================================================================
;
;	p_set_def_line_spc
;
;	Purpose: Set the default line spacing value and init line spacing
;		to the specified default value.
;	Input:	AL <-- default line spacing value.
;===========================================================================
p_set_def_line_spc	proc	near
	mov	al, [bp].p_al
	mov	[def_total_line_spacing], al
	call	init_line_spacing
	ret
p_set_def_line_spc	endp

;===========================================================================
;
;	Private_entry_point
;
;	This is the entry point for all calls to this driver's private
;	functions.
;
;	Input:	AH <-- function #
;
;		Case :	AH = 0	Deactivate driver
;				Entry:	None
;
;			     1	Select bypass mode
;				Entry:	AL = bypass mode selector
;						0 = normal mode
;						1 = bypass mode
;
;			     2	Select table printing mode
;				Entry:	AL = table printing mode selector
;						0 = normal mode
;						1 = table printing mode 1
;						2 = table printing mode 2
;
;			     3	Select A0-expansion mode
;				Entry:	AL = A0-expansion mode selector
;						0 = cancel a0-expansion mode
;						1 = a0-expansion mode 1
;						2 = a0-expansion mode 2
;
;			     4	Reset horizontal tab settings
;				Ensry:	None
;				
;			     5	Init from PCB
;				Entry:	DS:SI = Ptr to source PCB
;
;			     6	Init DPCB
;				Entry:	DS:SI = Ptr to source DPCB
;
;			     7	Set initialize string
;				Entry:	CX = string length
;					DS:SI = ptr to string
;
;			     8	Set default line spacing
;				Entry:	AL = default line spacing value
;
;	Return: AH <-- error code
;			0	function complete
;			1	invalid parameter
;			3	function not available
;			8	printer not ready
;===========================================================================
private_func_tbl	label	word
	dw	p_deact
	dw	p_select_bypass_mode
	dw	p_select_table_printing_mode
	dw	p_select_A0_expansion_mode
	dw	p_reset_HT
	dw	p_init_from_PCB
	dw	p_init_DPCB
	dw	p_set_init_str
	dw	p_set_def_line_spc
PRIVATE_FUNC_TBL_END	=	(offset $ - offset private_func_tbl) / 2 - 1

private_entry_point	proc	far
	;	Save the working registers on the user's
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
	mov	bp, sp

	push	cs			;point ds
	pop	ds			;  to code segment
	assume	cs:code, ds:code
	mov	[return_code], ERR_NONE

	;
	;	Decode the function call and dispatch it.
	;
	mov	bl,ah
	xor	bh,bh
	cmp	bl, PRIVATE_FUNC_TBL_END
	ja	pe_e			;bad subfunction

	;
	;	Call the appropriate procedure
	;
	shl	bx, 1
	call	private_func_tbl[bx]
pe_ret:
	mov	al, [return_code]
	mov	[bp].p_ah, al

	;
	;	exit to caller
	;
	mov	sp, bp
	pop	bp
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	ds
	pop	si
	pop	di
	pop	es
	ret

pe_e:
	mov	[return_code], ERR_BAD_FUNC
	jmp	pe_ret
private_entry_point	endp

;===========================================================================
;
;	select_check_blank_mode
;
; Purpose: Turn on/off check blank mode
; Input: AL <-- mode selector
;===========================================================================
select_check_blank_mode	proc	near
	cmp	al, 1
	ja	scb_ret
	mov	cs:[check_blank], al
scb_ret:
	ret
select_check_blank_mode	endp

;===========================================================================
;
;	wait_printer_status
;
;	Purpose: Wait for a duration until the printer is on-line
;		 Return as soon as printer is on-line.
;		 If wait time expire then return with status.
;	Input :	DX <-- printer #
;		CX <-- wait value
;	Return : AH <-- printer status
;		 CY <-- printer off-line
;	   	 CN <-- printer on-line
;===========================================================================

wait_printer_status	proc	near
	push	cx
wp_0:
	push	dx			;Save in case of redirection,
	mov	ah, CHK_STATUS_FUNC	;get printer status.
	pushf				; on some dos version , DX is not save.
	call	dword ptr cs:[org_int17]
	pop	dx
	test	ah, 29h
	jnz	wp_2
	test	ah, 80h
	jz	wp_2
	test	ah, 10h
	jnz	wp_3
wp_2:
	loop	wp_0
	stc
	pop	cx
	ret
wp_3:
	clc
	pop	cx
	ret
wait_printer_status	endp

;===========================================================================
;
;	check_printer_status
;
; Purpose: See if the printer is on-line
; Input : DX <-- printer #
; Return : AH <-- printer status
;	   CY <-- printer off-line
;	   CN <-- printer on-line
;===========================================================================

check_printer_status	proc	near
	push	cx
	mov	cx, cs:[status_retry_count]
	call	wait_printer_status
	jnc	cp_ret
	mov	ah, 29h
cp_ret:
	pop	cx
	ret
check_printer_status	endp

;--- INT 17 ----------------------------------------------------------------
; PRINTER_IO
;       THIS ROUTINE PROVIDES COMMUNICATION WITH THE PRINTER
;
; INPUT
;
;		---------------------------------------
;		* S T A N D A R D   F U N C T I O N S *
;		---------------------------------------
;
; Case:	(AH)=0  PRINT THE CHARACTER IN (AL)
;		Entry:	AH = 0
;			AL = character to be printed	;			DX = Printer number (0, 1, 2)
;		Return:	AH = printer status
;
;       (AH)=1  INITIALIZE THE PRINTER PORT
;		Entry:	AH = 1
;			DX = Printer number (0, 1, 2)
;		Return:	AH = printer status
;
;       (AH)=2  READ THE PRINTER STATUS INTO (AH)
;               7       6       5       4       3       2-1  0
;               |       |       |       |       |       |    |_TIME_OUT
;               |       |       |       |       |       |_ UNUSED
;               |       |       |       |       |_ 1 = I/O ERROR
;               |       |       |       |_ 1 = SELECTED
;               |       |       |_ 1 = OUT OF PAPER
;               |       |_ 1 = ACKNOWLEDGE
;               |_ 1 = NOT BUSY
;
;		---------------------------------------
;		* S T A N D A R D   F U N C T I O N S *
;		---------------------------------------
;
; Case:	(AH)='I' ID 
;		Entry:	AH = 'I'
;			DX = Printer number (0, 1, 2)
;		Return:	AX = Driver's assigned ID number
;
;	(AH)='g' GET ORIGINAL INT 17H VECTOR
;		Entry:	AH = 'g'
;		Return:	ES:BX = original int 17h vector.
;			Original int 17h vector is the value of the
;			int 17h vector before any thai printer driver is
;			installed.
;
;	(AH)='B' SET "BYPASS" MODE
;		Entry:	AH = 'B'
;			AL = bypass mode specification
;				0 = Return to normal mode (cancel bypass mode)
;				1 = Enter BYPASS mode in which all print requests are
;				    passed through to original 17h handler.
;			DX = Printer number (0, 1, 2)
;		Return: None
;
;	(AH)=80h SET "CHECK BLANK" MODE
;		Entry:	AH = 80h
;			AL = check blank mode
;				0 = Return to normal mode
;				1 = Enter check blank mode. In this mode if 2
;				    consecutive blanks are received then the
;				    blanks are expanded to 2 + n blanks,
;				    where n is the total number of upper or
;				    lower vowels seen since the beginning of
;				    the line or the last blank expansion 
;				    whichever is the latest.
;				    This is done to align columnal thai texts.
;			DX = Printer number (0, 1, 2)
;		Return:	None
;
;	(AH)=81h EXTENDED ID
;		Entry:	AH = 81h
;			DX = Printer number (0, 1, 2)
;		Return:	AX = Driver's assigned ID number
;			ES:BX = ptr to driver's PCB
;			ES:DI = ptr to driver's DPCB
;
;	(AH)=82h VERSION ID
;		Entry:	AH = 82h
;			DX =Printer number (0, 1, 2)
;		Return:	AX = Driver's assigned ID number
;			BX = Driver's version number
;				BH = major version #
;				BL = minor version #
;			CX = ASCII code table used
;				0 = old SIC ASCII
;				1 = new SIC ASCII
;
; note: data area's printer_base contains the base address of the printer
; card(s) available (located at beginning of data segment,
; 408 absolute, 3 words)
;
; data area print_tim_out (byte) may be changed to cause different
; time_out waits. default=20
;
; REGISTERS:	If not used for returning result then unchanged
;------------------------------------------------------------------------
printer_io      proc    far
	assume	cs:code
        sti                             ; interrupts back on
	cmp	ah, GET_VECTOR_FUNC	; test for get original int 17h vector
	je	pi_1			; function (ah = 'g').
	cmp	dx, cs:[printer_number]	; Check printer number
	je	pi_2

	;	Chain to next int 17h handler for other values of dx
	;
	jmp	dword ptr cs:[old_int17]

pi_1:
	;	return original int 17h vector in ES:BX
	;
	les	bx, cs:[org_int17]
	iret

pi_2:
        or      ah, ah                  ; test for (ah)=0
        jz      nh_6                    ; print_al
	cmp	ah, CHK_STATUS_FUNC	; test for ah = 2
	je	nh_0			; check printer status
	cmp	ah, 1			; init printer port
	je	nh_1
	cmp	ah, ID_FUNC		; test for id inquiry function
	je	nh_3			; (ah = 'I')
	cmp	ah, BYPASS_FUNC		; test for set bypass function
	je	nh_4			; (ah = 'B')
	cmp	ah, CHK_BLANK_FUNC	; test for check blank function
	je	nh_5			; (ah = 80h)
	cmp	ah, EXT_ID_FUNC		; test for Extended ID function
	je	nh_2			; (ah = 81h)
	cmp	ah, VERSION_ID_FUNC	; test for Version ID function
	je	nh_v			; (ah = 82h)

	;	jump to original int 17h handler for all un-recognized function calls
	;
	jmp	dword ptr cs:[org_int17]

nh_0:
	cmp	cs:[xmit_buff_cnt], 0
	je	nh_0_1
	call	dump_xmit_buffer
	jnc	nh_0_1
	mov	ah, 19h
	iret
nh_0_1:
	push	cx
	mov	cx, cs:[wait_status_count]
	call	wait_printer_status
	pop	cx
	iret

nh_1:
	pushf
	call	dword ptr cs:[org_int17]
	call	init_printer_prep
	iret

nh_2:
	mov	ax, cs			; Extended ID function.
	mov	es, ax
	lea	bx, pcb
	lea	di, dpcb
	mov	ax, PRINTER_ID
	iret
	
nh_3:
	;	Return this driver's id number in AH.
	;
	mov	ax, PRINTER_ID
	iret

nh_4:	;	set BYPASS function
	;
	call	set_bypass_mode
	iret

nh_5:	;	set check blank function
	;
	call	select_check_blank_mode
	iret

nh_v:
	mov	ax, PRINTER_ID
	mov	bx, TPD_VERSION
	mov	cx, ASCII_TBL_NUM
	iret

nh_6:
	cmp	cs:[xmit_buff_cnt], 0
	je	nh_6_1
	call	dump_xmit_buffer
	jnc	nh_6_1
	mov	ah, 19h
	iret
nh_6_1:
	jmp	cs:[active_handler]

	;-----------------------------------------
	;	Normal handler for int 17h calls
	;-----------------------------------------

normal_handler:
	;	before process input char, check printer status first

	cmp	cs:[status_check], ON
	jne	nh_8
	call	check_printer_status
	jc	nh_ret
nh_8:
	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	push	si
	push	ds
	push	es

	push	cs
	pop	ds
        call    write_buff
	pop	es
	pop	ds
	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	mov	ah, 90h
nh_ret:
        iret

	;--------------------------------------------------------------
	;	bypass_handler
	;
	; In "BYPASS" mode all print calls to int 17h are sent through to 
	;	original handler.
	;--------------------------------------------------------------

bypass_handler:
	jmp	cs:[org_int17]
printer_io      endp

;===========================================================================
;
;	Printer
;
;	Purpose: Send a data byte to printer.
;		 Loop until byte is sent successfully.
;
;	INPUT :	AL <-- data byte
;		PRINT_NUMBER <-- printer #
;===========================================================================
printer proc    near
	push	dx

p_0:
	push	ax
p_1:
	;	loop till printer ready for data.

	mov	ah, CHK_STATUS_FUNC    	;get printer status
	mov	dx, [printer_number]
	pushf
	call	dword ptr [org_int17]
	test	ah, 00101001b		;out-of-paper, i/o error & time-out bits
	jnz	p_1
	test	ah, 10000000b		; ready bit
	jz	p_1
	test	ah, 00010000b		; selected bit
	jz	p_1
	pop	ax			;get char back

	;	send char to be printed.
	push	ax
	xor	ah, ah
	mov	dx, [printer_number]
	pushf
	call	dword ptr [org_int17]
	test	ah, 29h
	jnz	p_1
	pop	ax
	pop	dx
	ret
printer         endp

;===========================================================================
;
;	Print
;
;	Purpose: Send a data byte to printer.
;		 If printer is not ready then retry. If after a period
;		cannot send successfully then return to caller.
;
;	Input :	AL <-- data byte
;		PRINT_NUMBER <-- printer #
;	Return:	CY <-- unsuccessful
;		CN <-- data sent.
;===========================================================================
print	proc    near
	push	ax
	push	cx
	push	dx
	mov	cx, 5			;Retry count
pr_0:
	mov	dx, [printer_number]
	call	check_printer_status
	jc	pr_ret

	xor	ah, ah			;Send char to be printed.
	mov	dx, [printer_number]
	pushf
	call	dword ptr [org_int17]
	test	ah, 29h
	jnz	pr_1
	clc
	jmp	pr_ret
pr_1:
	loop	pr_0
	stc
pr_ret:
	pop	dx
	pop	cx
	pop	ax
	ret
print	endp

;===========================================================================
;
;	Reset_printer
;
;	Purpose: call function 1 of int 17h (init printer)
;===========================================================================
reset_printer	proc	near
	push	ax
	push	bx
	push	cx
	push	dx
	mov	ah, 1
	mov	dx, [printer_number]
	pushf
	call	dword ptr [org_int17]
;;	test	ah, 29h
;;	jnz	rp_2

;;
;;After 1.30 check printer ready by time
;;	mov	cx, [reset_wait_count]
	mov	ah,2Ch				;Get time from DOS
	int	21h
	mov	bx,dx				;save stop time
	add	bh,RESET_SECOND_DELAY		;get new value for second delay
	cmp	bh,59				;Over minute ?
	jna	rp_0				;No
	sub	bh,60				;skip back
rp_0:
	push	bx
	mov	ah, 1
	mov	dx, [printer_number]
	call	check_printer_status
	pop	bx
	jnc	rp_2				;Ready OK

	mov	ah,2Ch				;Get time from DOS
	int	21h
	cmp	dh,bh				;The time is come ?
	jne	rp_0
rp_2:
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
reset_printer	endp

;===========================================================================
;
;	Init_and_TSR
;
;	Purpose: Init printer and driver
;		 terminate and stay resident
;===========================================================================
init_and_TSR	proc	near

	;	free the environment's segment space
	;
	mov	es, cs:[psp_seg]
	mov	es, word ptr es:[PSP_ENV_SEG_OFFSET]
	mov	ah, MEM_DEALLOC
	int	DOS

	;	Exit and leave printer driver code resident.
	;

	lea	dx, main_buffer
	add	dx, MAIN_BUFFER_LEN + (3*CTRL_CODE_BUFF_SZ)
	mov	cl, 4
	shr	dx, cl
	inc	dx			;dx <-- code size in paragraph.
	mov	es, cs:[psp_seg]
	mov	ax, cs
	cmp	ax, cs:[psp_seg]	;Is .com file ?
	jne	TSR_exe
	mov	ah, KEEP_PROCESS
	int	DOS
	
	;
	;	For .EXE file
	;
TSR_exe:
	mov	bx, dx			;para size
	add	bx, 10h			;for psp size
	push	bx			;save
	mov	ah, SET_MEMBLOCK
	int	DOS
	pop	dx			;use DX
	mov	ah, KEEP_PROCESS
	int	DOS

init_and_TSR	endp

geninc	%TPM,<p.asm>		;include file -- have constant and temp
				;vars used by initialize


IFDEF	DEBUG
%out  Not support command switchs in test version.
geninc	PRTTEST,<.inc>		;Test print
ENDIF

;===========================================================================
;
;	PRINTER CONTROL BLOCK
;===========================================================================
pcb		label	byte
			dw	PRINTER_ID		;Printer driver id #
			dw	DRV_TYPE		;Printer driver type
printer_number		dw	0			;Printer number : 0
org_int17		dd	?			;vector of int17 before being replaced
							;by any of the thai drivers.
old_int17		dd	?			;Old int 17h vector
			dd	?			;Thai printer driver entry point
			dd	?			;Thai printer driver call table ptr.
cut_sheet_selected	db	NO			;Cut sheet : Not using
pcb_orientation		db	_DEF_PG_ORIENTATION	;Page Orientation
pcb_paper_len		dw	0b00h			;Paper length : 11 inch
pcb_paper_sz		db	_DEF_PAPER_SZ		;Paper size
pcb_bot_marg		db	_DEF_BOT_MARGIN		;Bottom margin
pcb_left_marg		db	_DEF_LEFT_MARGIN	;Left margin
pcb_right_marg		db	_DEF_RIGHT_MARGIN	;Right margin
total_line_spacing	db	_DEF_LINE_SPACING	;Line spacing
opt_intra_line_spacing	db	_OPT_INTRA_LINE_SPACING	;Intra-line spacing
pcb_font		db	_DEF_CHR_FONT		;Font
pcb_chr_tbl		db	_DEF_CHR_TBL		;Character table 
pcb_intl_chr_set	db	_DEF_INTL_CHR_SET	;International character set
effective_master_style	label	byte
effective_print_style	dw	0			;Print style : Normal
pcb_color		db	_DEF_COLOR		;Color
pcb_chr_style		db	0			;Character style : normal
pcb_just		db	_DEF_JUSTIFICATION	;Justification
;*supoat after v.1.30 use extend down print
pcb_tbl_prn		db	1			;Table printing mode : extend down
pcb_bypass		db	OFF			;Bypass mode : normal
pos_adj			db	ON			;Position adjustment status : active
sec_pos_adj		db	OFF			;Secondary positional adjustment status : inactive
A0_exp_mode		db	_A0_EXP_MODE_2		;A0-expansion mode : 2
check_blank		db	ON			;Check blank mode status : Not on
check_blank_cnt		db	DEFAULT_BLANK		;Check blank count
spc_chr_chk_tbl		dd	0			;Ptr to special char check table
spc_chr_chk_mask	db	0			;Special char check mask byte : Not checking
status_check		db	OFF			;Status pre-checking flag byte : ON
;*supoat after v.1.30 add one-pass flag
one_pass		db	OFF			;One pass mode flag
			db	15 dup(0)		;Reserved
avail1			dw	CAPABILITY_1		;Available 1
avail2			dw	CAPABILITY_2		;Available 2
;*supoat after v.1.20 add download font status
;*supoat after v.1.20 add Thai CG code
;			db	4 dup(0)		;Reserved
dlfont			db	0			;Download font status
cg_code			db	DEFAULT_CODE		;Thai CG code 0=default
			db	2 dup(0)		;Reserved

;===========================================================================
;
;	DEFAULT PRINTER CONTROL BLOCK
;===========================================================================
dpcb		label	byte
			dw	PRINTER_ID		;Printer driver id #
			dw	DRV_TYPE		;Printer driver type
			dw	0			;Printer number : 0
			dd	?			;vector of int17 before being replaced
							;by any of the thai drivers.
			dd	?			;Old int 17h vector
			dd	?			;Thai printer driver entry point
			dd	?			;Thai printer driver call table ptr.
			db	OFF			;Cut sheet : Not using
			db	_DEF_PG_ORIENTATION	;Page Orientation
                        dw      0b00h                   ;Paper length : 11 inch
			db	_DEF_PAPER_SZ		;Paper size
			db	_DEF_BOT_MARGIN		;Bottom margin
			db	_DEF_LEFT_MARGIN	;Left margin
			db	_DEF_RIGHT_MARGIN	;Right margin
def_total_line_spacing	db	_DEF_LINE_SPACING	;Line spacing
def_intra_line_spacing	db	_OPT_INTRA_LINE_SPACING	;Intra-line spacing
			db	_DEF_CHR_FONT		;Font
			db	_DEF_CHR_TBL		;Character table 
			db	_DEF_INTL_CHR_SET	;International character set
			dw	0			;Print style : Normal
			db	_DEF_COLOR		;Color
			db	0			;Character style : normal
			db	_DEF_JUSTIFICATION	;Justification
;*supoat after v.1.30 use extend down print
			db	1			;Table printing mode : extend down
			db	OFF			;Bypass mode : normal
			db	ON			;Position adjustment status : active
			db	OFF			;Secondary positional adjustment status : inactive
			db	_A0_EXP_MODE_2		;A0-expansion mode : 2
			db	ON			;Check blank mode status : Not on
			db	DEFAULT_BLANK		;Check blank count
			dd	0			;Ptr to special char check table
			db	0			;Special char check mask byte : Not checking
			db	OFF			;Status pre-checking flag byte : ON
;*supoat after v.1.30 add one-pass flag
			db	OFF			;One pass mode flag
			db	15 dup(0)		;Reserved
			dw	CAPABILITY_1		;Available 1
			dw	CAPABILITY_2		;Available 2
;*supoat after v.1.20 add download font status
;*supoat after v.1.20 add Thai CG code
;			db	4 dup(0)		;Reserved
			db	0			;Download font status
			db	DEFAULT_CODE		;Thai CG code 0=default
			db	2 dup(0)		;Reserved

;===========================================================================
;
;	Some buffers are declared here to reduced file size
;===========================================================================

CC_BUFF_0_OFFSET	=	offset main_buffer + MAIN_BUFFER_LEN
CC_BUFF_1_OFFSET	=	CC_BUFF_0_OFFSET + CTRL_CODE_BUFF_SZ
CC_BUFF_2_OFFSET	=	CC_BUFF_1_OFFSET + CTRL_CODE_BUFF_SZ
XMIT_BUFF_OFFSET	=	offset main_buffer	;Use main buffer as xmit buffer also
line_0_ctrl_code_buff	dw	CC_BUFF_0_OFFSET	;Ptr to buffer for line 0's ctrl codes
line_1_ctrl_code_buff	dw	CC_BUFF_1_OFFSET	;Ptr to buffer for line 1's ctrl codes
line_2_ctrl_code_buff	dw	CC_BUFF_2_OFFSET	;Ptr to buffer for line 2's ctrl codes
xmit_buffer		dw	XMIT_BUFF_OFFSET	;Ptr to transmit buffer
xmit_buff_cnt		dw	0			;# data bytes in xmit buffer.
xmit_buff_head		dw	XMIT_BUFF_OFFSET	;Start of data in xmit buffer.
main_buffer	label	byte				;Start of main input buffer

;===========================================================================
;
;	Temporary variables used by initialize
;===========================================================================

installed_drv		dw	0		; ID of installed driver.
drv_PCB_ptr		dd	?		; Ptr to installed driver's PCB
TPM_installed		db	?		; Status of Thai Printer Manager
cmmd_tail_switch	dw	0		; Status of cmmd tail switches
command_tail		db	128 dup(0)
driver_installed	db	FALSE		; Status of printer driver
newline_mssg	        db      CR,LF,'$'
installed_mssg1         db      ID_STRING,PRODUCT_NAME,'$'
installed_mssg2		db	VERSION_NAME,CR,LF,'$'
cmmd_tail_err_mssg	db	7,'Usage : [d:][path]',ID_STRING,' [options]      (*) = default',CR,LF
			db	' /D            --  Deactivate ',ID_STRING,' driver',CR,LF
			db	' /T            --  Select default Thai line spacing (44 lines per page)',CR,LF
			db	' /S            --  Check printer status before print characters',CR,LF
			db	' /P={123}      --  Select printer port :',CR,LF
			db	'                      1 - LPT1 (*)      2 - LPT2      3 - LPT3',CR,LF
			db	' /A={01}       --  Select Blank-compensation mode :',CR,LF
			db	'                      0 - Disable (*)   1 - Enable',CR,LF
			db	' /C={123456789}--  Select Thai code translation table :',CR,LF
			db	'                      1 - Sahaviriya TISI code (*)    6 - KU-1 Code',CR,LF
			db	'                      2 - TISI 988-2533 code          7 - KU-2 Code',CR,LF
			db	'                      3 - IBM TISI code               8 - DTM Code',CR,LF
			db	'                      4 - Gerneral TISI code          9 - SANYO Code',CR,LF
			db	'                      5 - Sahaviriya code (old)',CR,LF
			db	' /L={13}       --  Select Thai line pass printing :',CR,LF
			db	'                      1 - 1 pass printing (*)',CR,LF
			db	'                      3 - 3 pass printing',CR,LF
			db	'$'

cmmd_tail_err_mssg2	db	BEL,ID_STRING,' driver has not been installed.'
			db	CR,LF,'$'
pause_mssg		db	'Press any key to continue.$'
deact_err_mssg1		db	BEL,'ERROR --- Must deactivate driver in reverse order of'
			db	' installation.',CR,LF,'$'
deact_err_mssg2		db	BEL,'ERROR --- ',ID_STRING,' driver deactivation error. Please'
			db	' reboot.',CR,LF,'$'
deact_err_mssg3		db	BEL,'ERROR --- Memory deallocation error. Please'
			db	' reboot.',CR,LF,'$'
install_err_mssg	db	BEL,'ERROR --- Another printer driver is already active'
			db	CR,LF,'$'
deact_mssg		db	ID_STRING,' driver deactivated.',CR,LF,'$'
online_mssg		db	'Printer status : On-line',CR,LF,'$'
offline_mssg		db	'Printer status : Off-line',CR,LF,'$'
cg_code_mssg		db	'               : ','$'
one_pass_mssg		db	'               : 1 pass printing',CR,LF,'$'
tree_pass_mssg		db	'               : 3 pass printing',CR,LF,'$'
port_err_mssg		db	BEL,'ERROR --- Printer port not present.',CR,LF,'$'
DOS_ver_err_mssg	db	BEL,'Warning --- ',ID_STRING,BLANK,VERSION_STR,' requires '
			db	'DOS 3.10',CR,LF,'$'

;===========================================================================
;
;	display_mssg
;
; Purpose: Display a $-terminated message string.
; Input: DS:DX <-- ptr to message string.
; Return: None.
;===========================================================================
display_mssg	proc	near
	push	ax
	mov	ah, PRINT_STRING
	int	DOS
	pop	ax
	ret
display_mssg	endp

;===========================================================================
;
;	display_install_mssg
;
; Purpose: Display printer driver install message
; Input: None.
; Return: None.
;===========================================================================
display_inst_mssg	proc	near
	push	bx

	mov	dx,offset installed_mssg1
	call	display_mssg

	mov	dx,offset newline_mssg
	call	display_mssg

	mov	dx,offset installed_mssg2
	call	display_mssg

	pop	bx
	ret
display_inst_mssg	endp

;===========================================================================
;
;	display_error_mssg
;
; Purpose: Display an error message and pause until a KB key is
;	struck.
; Input: DS:DX <-- '$'-terminated message string.
; Return: None.
;===========================================================================
display_error_mssg	proc	near
	push	ax
	push	dx
	call	display_mssg		;display error message

	lea	dx, pause_mssg		;display pause message.
	call	display_mssg

	mov	ah, KB_READ		;wait until a key is struck.
	int	KB_IO

	lea	dx, newline_mssg
	call	display_mssg

	pop	dx
	pop	ax
	ret
display_error_mssg	endp

;------------------- check_DOS_version -------------
;
; Purpose: Make sure DOS is version 3.10 or later.
; Input: None.
; Return: CY <-- not DOS 3.10 or later.

check_DOS_version	proc	near
	push	ax
	push	bx
	push	cx

	mov	ah, GET_DOS_VER
	int	DOS
	xchg	ah, al
	cmp	ax, 30ah
	jae	cD_ok_ret

cD_err_ret:
	push	dx
	lea	dx, DOS_ver_err_mssg
	call	display_error_mssg		; DOS VERSION ERROR
	stc
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

cD_ok_ret:
	clc
	pop	cx
	pop	bx
	pop	ax
	ret
check_DOS_version	endp

;===========================================================================
;
;	get_command_parameter
;
; Purpose: Get command parameter from Program Segment Prefix
;		(.COM file only)
;		(offset 81h - ffh with # of bytes at byte 80h)
; Input:  ES:DI <-- ptr to dst string
;	  SI <-- offset of PSP to start parameter search
; Return: CY <-- no more parameter
;	  SI <-- offset in PSB of byte after parameter found.
;===========================================================================
get_command_parameter	proc	near
	assume	cs:code, ds:code
	push	di
	push	ax
	push	ds
	push	cx

	cld
	mov	ax, cs
	mov	ds, ax

L$_gc_skip_spaces:
	lodsb
	cmp	al, BLANK
	je	L$_gc_skip_spaces
	cmp	al, TAB
	je	L$_gc_skip_spaces
	dec	si

	push	si
	mov	si, 80h
	xor	ch, ch
	mov	cl, [si]
	add	cx, 81h
	pop	si
	cmp	si, cx
	jl	L$_gc_copy_para
	stc
	jmp	short L$_gc_return

L$_gc_copy_para:
	cmp	si, cx
	jge	l$_gc_append_null
	lodsb
	cmp	al, BLANK
	je	L$_gc_append_null
	cmp	al, TAB
	je	L$_gc_append_null
	stosb
	cmp	byte ptr [si], '/'
	je	L$_gc_append_null
	jmp	short L$_gc_copy_para

L$_gc_append_null:
	mov	al, NUL
	stosb
	clc

L$_gc_return:
	pop	cx
	pop	ds
	pop	ax
	pop	di
	ret
get_command_parameter	endp

;===========================================================================
;
;	uppercase_string
;
; Purpose: Change all lowercase chars of a string to uppercases.
; INPUT: DS:SI <-- src string
;===========================================================================
uppercase_string	proc	near
	push	si
	push	ax

L$_us_convert:
	mov	al, [si]
	cmp	al, 0
	je	L$_us_return
	cmp	al, 'a'
	jb	L$_us_not_lower_case
	cmp	al, 'z'
	ja	L$_us_not_lower_case
	sub	al, 20h
	mov	[si], al
L$_us_not_lower_case:
	inc	si
	jmp	short L$_us_convert
L$_us_return:
	pop	ax
	pop	si
	ret
uppercase_string	endp

;===========================================================================
;
;	convert_string_to_number
;
; Purpose: Convert a null-terminated char string to an integer
;		value.
;		the string is assumed to be no more than 4 byte long
;		and contains only chars in '0' to '9' range.
; INPUT:  DS:SI <-- SRC string.
; RETURN: CY <-- illegal src string
;	  CN <-- convert ok
;		AX <-- converted value.
;===========================================================================
convert_string_to_number	proc	near
	push	bx
	push	cx
	push	dx
	push	si
	cld
	mov	bx, 10		;multiplying factor
	mov	cx, 4		;loop count
	xor	ax, ax		;init result
cs_convert:
	mul	bx
	push	cx		;save loop count
	push	ax		;save running result
	lodsb
	cmp	al, '0'
	jl	cs_error
	cmp	al, '9'
	jg	cs_error
	sub	al, '0'
	xor	ah, ah
	pop	cx		;load cx with running result
	add	ax, cx		;ax <-- new running result.
	pop	cx
	cmp	byte ptr [si], 0
	je	cs_done
	loop	cs_convert
	cmp	byte ptr [si], 0	;check string length
	jne	cs_error2
cs_done:
	clc
	jmp	cs_ret

cs_error:	
	pop	ax
	pop	cx
cs_error2:
	stc
cs_ret:
	pop	si
	pop	dx
	pop	cx
	pop	bx
	ret
convert_string_to_number	endp

;===========================================================================
;
;	get_key_char
;
; Purpose: Decode a given a null-terminate string in the form
;		'k', '/k' or 'k=nnnn' where
;		nnnn is a number beteen 1 and 9999 and
;		k is the key character. (between 'A' and 'Z')
; INPUT: DS:SI <-- src string
; RETURN: CY <--- illegal src string
;	  CN <--- key found
;		AL <--- key char
;		CX <--- integer value of nnnn if present.
;			0ffffh	if not present
;===========================================================================
get_key_char	proc	near
	push	si
	cld
	lodsb
	cmp	al, '/'
	jne	gk_1
	lodsb				;skip to key char
gk_1:
	cmp	al, 'A'
	jl	gk_err
	cmp	al, 'Z'
	jg	gk_err
	push	ax			;save key char in ah
	lodsb
	cmp	al, 0
	je	gk_key_alone
	cmp	al, '='
	jne	gk_para_err
	call	convert_string_to_number
	jc	gk_para_err
	mov	cx, ax			;para value return in cx
	jmp	gk_done

gk_key_alone:
	mov	cx, 0ffffh
gk_done:
	pop	ax			;get back key char
	pop	si
	clc
	ret

gk_para_err:
	pop	ax
gk_err:
	stc
	pop	si
	ret
get_key_char	endp

;===========================================================================
;
;	process_deact_switch
;
; Purpose: Process deactivation switch
; Input	: CX <-- parameter value found with switch
; Return: CY <-- parameter error
;	  CN <-- all ok.
;===========================================================================
process_deact_switch	proc	near
	cmp	cx, 0ffffh
	jne	pd_err
	or	[cmmd_tail_switch], DEACT_DRV_CMMD
	clc
	ret
pd_err:
	stc
	ret
process_deact_switch	endp

;===========================================================================
;
;	process_thai_switch
;
; Purpose: Process thai line spacing switch
; Input	: CX <-- parameter value found with switch
; Return: CY <-- parameter error
;	  CN <-- all ok.
;===========================================================================
process_thai_switch	proc	near
	cmp	cx, 0ffffh
	jne	pt_err
	or	[cmmd_tail_switch], THAI_SPC_CMMD
	mov	[def_total_line_spacing], _DEF_LINE_SPACING_FOR_THAI
	call	init_line_spacing
	clc
	ret
pt_err:
	stc
	ret
process_thai_switch	endp

;===========================================================================
;
;	process_status_switch
;
; Purpose: Process status switch
; Input	: CX <-- parameter value found with switch
; Return: CY <-- parameter error
;	  CN <-- all ok.
;===========================================================================
process_status_switch	proc	near
	cmp	cx, 0ffffh
	jne	ps_err
	or	[cmmd_tail_switch], STATUS_CMMD
	mov	[status_check], ON
	mov	[dpcb].p_status_check, ON
	clc
	ret

ps_err:
	stc
	ret
process_status_switch	endp

;===========================================================================
;
;	process_printer_switch
;
; Purpose: Process printer switch
; Input	: CX <-- parameter value found with switch
; Return: CY <-- parameter error
;	  CN <-- all ok.
;===========================================================================
process_printer_switch	proc	near
	dec	cx
	cmp	cx, MAX_PRN_NUM
	ja	pp_err
	or	[cmmd_tail_switch], PRINTER_CMMD
	mov	[printer_number], cx
	mov	[dpcb].p_prn_num, cx
	clc
	ret

pp_err:
	stc
	ret
process_printer_switch	endp

;===========================================================================
;
;	process_adjustment_switch
;
; Purpose: Process adjustment mode switch
;	   For enable/disabling check blank mode & special character check
;		modes.
; Input	: CX <-- parameter value found with switch
; Return: CY <-- parameter error
;	  CN <-- all ok.
;===========================================================================
process_adjustment_switch	proc	near
	push	cx
	cmp	cx, 0ffffh
	jne	pa_1
	mov	cx, ON
pa_1:
	cmp	cx, ON
	ja	pa_err
	or	[cmmd_tail_switch], ADJUST_CMMD
	mov	[sec_pos_adj], cl
	mov	[dpcb].p_sec_pos_adj, cl
	clc
	pop	cx
	ret

pa_err:
	stc
	pop	cx
	ret
process_adjustment_switch	endp

;===========================================================================
;
;	process_cg_select_switch
;
; Purpose: Process Thai CG select switch
; Input	: CX <-- parameter value found with switch
; Return: CY <-- parameter error
;	  CN <-- all ok.
;===========================================================================
process_cg_select_switch	proc	near
	push	cx
	cmp	cx, 0ffffh
	jne	pcg_1
	mov	cx, TIS_SIC_CODE
pcg_1:
	cmp	cl, USE_DEFAULT
	je	pcg_err
	cmp	cl, MAX_CODE
	ja	pcg_err
	or	[cmmd_tail_switch], CG_CMMD
	mov	[dpcb.p_cg_code], cl
	mov	[pcb.p_cg_code], cl
	mov	[cg_code], cl
	call	set_code_option
	clc
	pop	cx
	ret

pcg_err:
	stc
	pop	cx
	ret
process_cg_select_switch	endp

;===========================================================================
;
;	process_one_pass_select_switch
;
; Purpose: Process Thai Line pass select switch
; Input	: CX <-- parameter value found with switch
; Return: CY <-- parameter error
;	  CN <-- all ok.
;===========================================================================
process_one_pass_select_switch	proc	near
	push	cx
	cmp	cx, 0ffffh
	jne	pop_1
	mov	cx, 0
pop_1:
	cmp	cl, 1
	je	pop_2
	cmp	cl, 3
	jne	pop_err
	mov	cl, 0	;3 pass

pop_2:
	or	[cmmd_tail_switch], ONE_PASS_CMMD
	mov	[dpcb.p_one_pass],cl
	mov	[pcb.p_one_pass],cl
	mov	[one_pass], cl
	clc
	pop	cx
	ret

pop_err:
	stc
	pop	cx
	ret
process_one_pass_select_switch	endp

;===========================================================================
;
;	decode_cmmd_tail
;
; Purpose: get operating parameters from command tail.
; Return: CY <-- illegal command tail found
;	  CN <-- Legal or no command tail
;		 [deactivate] <--
;			TRUE if cmmd tail has /d
;			FALSE otherwise
;===========================================================================
decode_cmmd_tail	proc	near
	push	ax
	push	cx
	push	dx
	push	si
	push	di
	push	es

	push	cs
	pop	es

	mov	di, offset command_tail		;temp buffer
	mov	si, PSP_COMMAND_TAIL_OFFSET
	call	get_command_parameter
	jc	dc_ok_ret

dc_have_cmmd_tail:
	push	si			;save cmmd tail index.
	mov	si, di
	call	uppercase_string
	call	get_key_char
	pop	si
	jc	dc_cmmd_tail_err

	cmp	al, DEACTIVATE_SWITCH	; DEACTIVATION SWITCH?
	jne	dc_try_thai_spc
	call	process_deact_switch
	jc	dc_cmmd_tail_err
	jmp	dc_decode_next_para

dc_try_thai_spc:
	cmp	al, THAI_SWITCH		; THAI line spacing switch?
	jne	dc_try_prn
	call	process_thai_switch
	jc	dc_cmmd_tail_err
	jmp	dc_decode_next_para
	
dc_try_prn:
	cmp	al, PRINTER_SWITCH	; Printer number switch?
	jne	dc_try_status
	call	process_printer_switch
	jc	dc_cmmd_tail_err
	jmp	dc_decode_next_para
	
dc_try_status:
	cmp	al, STATUS_SWITCH	; Status switch?
	jne	dc_try_adj
	call	process_status_switch
	jc	dc_cmmd_tail_err
	jmp	dc_decode_next_para

dc_try_adj:
	cmp	al, ADJUST_MODE_SWITCH	; ADJUSTMENT mode switch?
	jne	dc_try_cg
	call	process_adjustment_switch
	jc	dc_cmmd_tail_err
	jmp	dc_decode_next_para

dc_try_cg:
	cmp	al, CG_SWITCH		; CG select switch?
	jne	dc_try_one_pass
	call	process_cg_select_switch
	jc	dc_cmmd_tail_err
	jmp	dc_decode_next_para

dc_try_one_pass:
	cmp	al, ONE_PASS_SWITCH	; One pass select switch?
	jne	dc_cmmd_tail_err
	call	process_one_pass_select_switch
	jc	dc_cmmd_tail_err
	jmp	dc_decode_next_para

dc_decode_next_para:
	call	get_command_parameter
	jnc	dc_have_cmmd_tail

dc_ok_ret:
	clc
	jmp	dc_ret
		
dc_cmmd_tail_err:
	call	display_inst_mssg
	lea	dx, cmmd_tail_err_mssg
	call	display_error_mssg
	stc
dc_ret:
	pop	es
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	ax
	ret
decode_cmmd_tail	endp

;===========================================================================
;
;	Init_TPD
;
;	Purpose: Initialize driver's data structure
;===========================================================================
init_TPD	proc	near
	push	ax
	push	bx
	push	dx
	push	es

	;
	;	Get original int 17h vector from DOS
	;	return in ES:BX
	;
	mov	al, PRINTER_INT
	mov	ah, GET_VECTOR
	int	DOS
	mov	word ptr [old_int17],bx
	mov	word ptr old_int17[2],es

	;
	;	Check vector in ROM or not
	;	Some machine will hang if we call unknown function
	;	(eg. Twin head 590)
	mov	dx,es
	cmp	dx,0f000h		;in ROM ?
	je	init_TPD_1		;Skip call

	;
	;	Get original int 17h vector from printer driver
	;	return in ES:BX
	;
	xor	dx, dx
	mov	ah, GET_VECTOR_FUNC
	int	PRINTER_INT

init_TPD_1:
	mov	word ptr [org_int17], bx
	mov	word ptr org_int17[2], es

	lea	bx, pcb
	mov	ax, cs
	mov	word ptr [bx].p_tpd_entry + 2, ax
	mov	word ptr [bx].p_priv_entry + 2, ax
	lea	ax, printer_io
	mov	word ptr [bx].p_tpd_entry, ax
	lea	ax, private_entry_point
	mov	word ptr [bx].p_priv_entry, ax

	lea	bx, dpcb
	mov	ax, cs
	mov	word ptr [bx].p_tpd_entry + 2, ax
	mov	word ptr [bx].p_priv_entry + 2, ax
	lea	ax, printer_io
	mov	word ptr [bx].p_tpd_entry, ax
	lea	ax, private_entry_point
	mov	word ptr [bx].p_priv_entry, ax
	pop	es
	pop	dx
	pop	bx
	pop	ax
	ret
init_TPD	endp

;===========================================================================
;
;	Get_TSM_and_drv_status
;
;	Purpose: Check to see if TSM is already active.
;	Input: [printer_number]
;	Return: [installed_drv] <-- ID of installed driver with assigned prn #
;		[drv_PCB_ptr]   <-- ptr to installed driver's PCB (if installed)
;		[TPM_installed] <-- status of TPM
;===========================================================================
get_TPM_and_drv_status	proc	near
	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	push	es

	mov	ah, _TSM_MUX_NUM
	mov	bh, _TPM_CHANNEL_NUM
	mov	al, _P_GET_INSTALLED_STATE
	mov	dx, [printer_number]
	int	MULTIPLEXER_INT
	mov	[TPM_installed], al

	;
	;	Get original int 17h vector from DOS
	;	return in ES:BX
	;
	mov	al, PRINTER_INT
	mov	ah, GET_VECTOR
	int	DOS

	;
	;	Check vector in ROM or not
	;	Some machine will hang if we call unknown function
	;	(eg. Twin head 590)
	mov	dx,es
	cmp	dx,0f000h		;in ROM ?
	je	gt_ret			;Skip call

	xor	ax, ax
	mov	es, ax			;Set ES = 0 for later checking.
	mov	ah, EXT_ID_FUNC
	mov	dx, [printer_number]
	int	PRINTER_INT
	mov	cx, es			;if No driver is active ES = same = 0
	jcxz	gt_ret
	mov	[installed_drv], ax
	mov	word ptr [drv_PCB_ptr], bx
	mov	word ptr drv_PCB_ptr[2], es

gt_ret:
	pop	es
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
get_TPM_and_drv_status	endp

;===========================================================================
;
;	Deact_installed_drv
;
;	Purpose: Deactivate an installed TSM's printer driver
;	Input:	[drv_PCB_ptr] <-- ptr to driver's PCB
;		[TPM_installed] <-- installation status of TPM
;	Return: None.
;===========================================================================
deact_installed_drv	proc	near
	push	ax
	push	bx
	push	dx
	push	es

	;	Only deactivate if driver is the last installed
	;	int 17h handler.

	mov	al, PRINTER_INT
	mov	ah, GET_VECTOR
	int	DOS
	mov	ax, es
	mov	dx, bx
	les	bx, [drv_PCB_ptr]
	cmp	dx, word ptr es:[bx].p_tpd_entry
	jne	di_err
	cmp	ax, word ptr es:[bx].p_tpd_entry + 2
	jne	di_err

	;	Notify TPM about driver deactivation.

	cmp	[TPM_installed], INSTALLED
	jne	di_1
	mov	ah, _TSM_MUX_NUM
	mov	bh, _TPM_CHANNEL_NUM
	mov	al, _P_DEACT_TPD
	mov	dx, [printer_number]
	int	MULTIPLEXER_INT
di_1:
	les	bx, [drv_PCB_ptr]
	mov	ah, P_DEACT_FUNC	;call printer driver's deactivate
	call	es:[bx].p_priv_entry	;function.
	cmp	ah, ERR_NONE
	jne	di_err2
	lea	dx, deact_mssg		;Successful deactivation
	call	display_mssg
	jmp	di_ret

di_err:
	lea	dx, deact_err_mssg1	;can not deactivate.
	jmp	di_2

di_err2:
	lea	dx, deact_err_mssg2	;Memory deallcation error
di_2:
	call	display_error_mssg

di_ret:
	pop	es
	pop	dx
	pop	bx
	pop	ax
	ret
deact_installed_drv	endp

;===========================================================================
;
;	Set_installed_drv_para
;
;	Purpose: Alter operating parameters of installed driver as directed by
;	         the command tail switches.
;	Input:	[cmmd_tail_switch]
;		[drv_PCB_ptr] <-- installed driver's PCB
;	Return:	None
;===========================================================================
set_installed_drv_para	proc	near
	push	ax
	push	bx
	push	si
	push	es
	
	;
	;	Copy resident value
	;
	les	bx, [drv_PCB_ptr]
	test	[cmmd_tail_switch], CG_CMMD
	jnz	set_read_1		;if not cmd-line overwrite

	mov	al,es:[bx].p_cg_code
	cmp	al,-1
	je	set_read_1
	mov	dpcb.p_cg_code, al
	mov	pcb.p_cg_code, al

set_read_1:
	test	[cmmd_tail_switch], ONE_PASS_CMMD
	jnz	set_read_2		;if not cmd-line overwrite

	mov	al,es:[bx].p_one_pass
	cmp	al,-1
	je	set_read_2
	mov	dpcb.p_one_pass, al
	mov	pcb.p_one_pass, al

set_read_2:
	;
	;	Copy value back to resident value
	;
	
	les	bx, [drv_PCB_ptr]
	lea	si, dpcb
	mov	ah, P_INIT_DPCB_FUNC
	call	es:[bx].p_priv_entry
	lea	si, pcb
	mov	ah, P_INIT_FROM_PCB_FUNC
	call	es:[bx].p_priv_entry
sid_ret:
	pop	es
	pop	si
	pop	bx
	pop	ax
	ret
set_installed_drv_para	endp

;===========================================================================
;
;	Display_status_mssg
;===========================================================================
display_status_mssg	proc	near
	push	ax
	push	dx
	call	display_inst_mssg
	mov	dx, [printer_number]
	call	check_printer_status
	jc	dim_off

	mov	ah, 0			;Try sending NUL.
	mov	dx, [printer_number]
	mov	al, NUL
	pushf
	call	[org_int17]
	test	ah, 29h
	jnz	dim_off
	lea	dx, online_mssg
	jmp	dim_1
dim_off:
	lea	dx, offline_mssg
dim_1:
	call	display_mssg

	;
	;	Display current code
	;
	lea	dx, cg_code_mssg
	call	display_mssg

	xor	bx,bx
	mov	bl,cs:cg_code
	add	bx,bx
	mov	dx,cs:codetrans_name[bx]
	call	display_mssg

	lea	dx, tree_pass_mssg
     	cmp	cs:one_pass,ON
	jne	dim_2
	lea	dx, one_pass_mssg
dim_2:
	call	display_mssg
dim_x:
	pop	dx
	pop	ax
	ret
display_status_mssg	endp

;===========================================================================
;
;	Check_prn_port
;
;	Purpose: See if printer port is present
;	Input:	DX <-- printer number
;===========================================================================
check_prn_port	proc	near
	push	bx
	push	dx
	mov	bx, dx
	shl	bx, 1
        mov     dx, data
	push	ds
        mov     ds, dx
	assume	ds:data
        cmp	printer_base[bx], 0     ; test base address for printer card
	pop	ds
	assume	ds:code
	jne	cpp_1
	lea	dx, port_err_mssg
	call	display_error_mssg
	stc
	pop	dx
	pop	bx
	ret

cpp_1:
	clc
	pop	dx
	pop	bx
	ret
check_prn_port	endp

;===========================================================================
;
;	Deact_active_drv
;
;	Purpose: A different TSM's printer driver of the same assigned printer 
;		number is active. Must deactivate first.
;	Input:	[printer_number] <-- assigned printer number
;		[drv_PCB_ptr] <-- ptr to installed driver's PCB
;	Return: CN <-- deactivation successful
;		CY <-- can not deactivate or deactivation error
;===========================================================================
deact_active_drv	proc	near
	push	ax
	push	bx
	push	dx
	push	es

	mov	al, PRINTER_INT		;Deactivate only if driver is
	mov	ah, GET_VECTOR		;last int 17h handler installed.
	int	DOS
	mov	ax, es
	mov	dx, bx
	les	bx, [drv_PCB_ptr]
	cmp	dx, word ptr es:[bx].p_tpd_entry
	jne	da_err1
	cmp	ax, word ptr es:[bx].p_tpd_entry + 2
	jne	da_err1
	mov	ah, P_DEACT_FUNC	;Deactivate driver
	call	es:[bx].p_priv_entry
	cmp	ah, ERR_NONE
	jne	da_err2

	;	get new current int17h vector
	;
	mov	al, PRINTER_INT
	mov	ah, GET_VECTOR
	int	DOS
	mov	word ptr [old_int17],bx
	mov	word ptr old_int17[2],es
	clc
	jmp	da_ret

da_err1:
	lea	dx, install_err_mssg
	jmp	da_1

da_err2:
	lea	dx, deact_err_mssg3
da_1:
	call	display_error_mssg
	stc
da_ret:
	pop	es
	pop	dx
	pop	bx
	pop	ax
	ret
deact_active_drv	endp

;===========================================================================
;
;	Install_driver
;
;	Purpose: Install driver's int 17h handler
;		 Notify TPM
;===========================================================================
install_driver	proc	near
	push	ax
	push	bx
	push	dx
	push	di
	push	si

	lea	dx, printer_io		;replace 17h vector with
	mov	al,PRINTER_INT		;thai driver's.
	mov	ah,SET_VECTOR
	int	DOS

	;	Notify TPM.

	cmp	[TPM_installed], INSTALLED
	jne	id_x
	mov	ah, _TSM_MUX_NUM
	mov	bh, _TPM_CHANNEL_NUM
	mov	al, _P_INSTALL_TPD
	mov	dx, [printer_number]
	lea	si, pcb
	lea	di, dpcb
	int	MULTIPLEXER_INT
id_x:

	pop	si
	pop	di
	pop	dx
	pop	bx
	pop	ax
	ret
install_driver	endp

;===========================================================================
;
;	I N I T I A L I Z E
;===========================================================================
initialize	label	near
	assume	cs:code, ds:code
	push	cs
	pop	ds
	mov	[psp_seg],es		;save psp segment

	call	check_DOS_version
	jc	init_exit		;Exit if incorrect DOS version.

	call	decode_cmmd_tail	;get switch option
	jc	init_exit

	call	init_TPD		;record old int 17h vectors
	call	get_TPM_and_drv_status

	cmp	[installed_drv], PRINTER_ID
	jne	new_entry

	test	[cmmd_tail_switch], DEACT_DRV_CMMD	;driver already installed,
	jz	init_installed				;is this a deactivation?

	;-------------------------------------------------------------
	;	Deactivate printer drivers and free program memory space.
	;-------------------------------------------------------------

	call	deact_installed_drv
	jmp	init_exit

init_installed:
	;	Installed already
	;	Alter operating parameters of installed driver as directed by
	;	the command tail switches.
	;
	mov	[driver_installed],TRUE
	call	reset_printer
	call	set_installed_drv_para
	call	set_code_option
	call	display_status_mssg
init_exit:
	mov	ah, TERMINATE
	mov	al, 0
	int	DOS

new_entry:	;	Install driver.

	test	[cmmd_tail_switch], DEACT_DRV_CMMD
	jz	new_entry2
	lea	dx, cmmd_tail_err_mssg2
	call	display_error_mssg
	jmp	init_exit

new_entry2:
	mov	dx, [printer_number]
	call	check_prn_port
	jc	init_exit

	cmp	[installed_drv], MIN_TSM_PRN_ID
	jl	new_entry3
	
	;	A different TSM's printer driver of the same assigned printer 
	;	number is active. Must deactivate first.

	call	deact_active_drv
	jc	init_exit

new_entry3:
	call	reset_printer
	call	install_driver		;install & show message
	call	set_code_option
	call	display_status_mssg

IFDEF	DEBUG
;* call test_print hear if you want to before terminate
%out	Test printing will perform when start printer driver
	call    test_print
ENDIF
	call	init_printer_prep	;setup init string
	call	init_and_TSR

code    ends
        end

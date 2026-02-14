page	60,132
TITLE	TSM-M.ASM --- MAIN MODULE OF THAI SYSTEM MANAGER.
;============================================================================
;
;
;	Program : TSM-M.ASM
;	Purpose : This module is the main module of TSM.
;
;	Written by	: Chuchart Chaiboonruang
;			: Supoat Satirapiputkun
;
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: Sept 14, 1987
;	Last update	:
;
;	20/06/88	update to version 1.01
;			- correct cursor pad-blank in refresh mode
;			- correct bug of enchance keybord
;			- add load printer driver from TSM path
;			- change help message & version message
;			- use masm 5.10 & link 5.01 as tools
;
;	13/07/88	update to version 1.02
;			- correct bug of tga when set mode(error clear screen
;			- add capture real cursor on screen
;
;	01/08/88	update to version 1.03
;			- support set EGA 400 line mode for SWORD
;			- correct bug (garbage on display) when change mode
;			  from graphic to thai mode on VGA & EGA
;
;	24/08/88	update to version 1.04
;			- correct bug when hard copy in mode 8 of TGA
;			- correct bug because printer expand blank in mode 8
;			- add search cfg file at TSM path
;			- add set zero scan code option
;
;	15/10/88	update to version 1.05 (temperary version)
;			- correct bug when repated enchanced keyboard occured.
;			- correct bug when deactivate TSM
;			
;	 1/11/88	update to version 1.06 but not release
;			- refine version 1.05
;			- discard interrupt 9 monitor option
;			- change default pad blank from 2 to 3 blank
;			- default disable extended keyboard buffer
;			- init TVM before TPM (internal changed)
;
;	21/11/88	update version 1.06 for UNIX emulation
;			- add int 10h save & restore screen in refresh mode
;			- not update cursor if it's set at same position
;			- always turn off real cursor in VGA,MCGA and EGA
;			- change _VERSION to 106
;			- change install and unstall message
;
;	28/12/88	update version 1.06 for POLYCOMM program
;			- add int 10h function 0a0h, 0a1h for set & set busy
;
;	 3/1/89		release unprotected tsmvga.exe (1.05) to BAY
;
;	21/2/89		update version to 1.06A for UNIX terminal
;			- add int 10h function 0a2h for select update row
;			- find bug of 1.06 in PS/2 model 30 check key busy
;			- use original vga crt parms when in normal mode
;			-  and restore system crt parm before call old int 10h
;
;	28/2/89		update version to 1.06B for UNIX terminal
;			- add int 10h function 0a2h for request update row
;
;	21/4/89		update version to 1.06C
;			- correct command line option /VT (set video type)
;			  to work correctly on dual video adpater
;
;	23/5/89		update version to 1.06D
;			- add option correct crt start offset (/AF)
;			- add save bp before call old int 10 for BIOS XT
;			- correct bug of 1.06A,1.06B,1.06C on Acer 1030
;				1. check machine type to scan 'Acer' band
;				2. use internal video parm of TSM only
;
;	25/5/89		update version to 1.06E
;			- make /C option on EGA to change high-light attribute
;			  to reverse attribute
;			- correct bug on /D option for all TSM 1.06x can't
;			  deactivate TSM previous version 
;			- add /PB option to set printer check blank
;			- correct vdo_prt_sync when activate handle
;
;	13/6/89		update version to 1.06F
;			- add /VD option to toggle screen mode by ALT_END
;
;	28/6/89		update version to 1.06G
;			- support underline attribute on TGA for
;			  Korngan new thai card
;
;	05/7/89		update version to 1.10
;			- add check protection number function
;
;	24/11/89	update version to 1.10a
;			- support TGA PLUS device
;
;	22/02/90	update version to 1.10b
;			- check /C option
;				1. also read tsm.cfg
;				2. ignore kb port check in refresh mode
;				3. correct bug 'b' letter -> spacebar
;
;			- correct printing bug (data lost)
;			  by always set [Status pre-checking flag] to off
;
;	12/03/90	update version to 1.10c
;			- check /C option
;				1. make NULL char also pad blank			
;			- correct bug in help messages
;			*note also find bug in PAD_XBS in pad_blank_table
;			not work because convert to blank char occured before
;			check special character
;
;	28/03/90	update version to 1.20
;			- add TOS module to support dBASE III PLUS 1.1T
;			- add Program Logging Information and Serial Number
;			- separate product to ThaiSoft and Sahaviriya
;			- setup new file system for complie and link
;			- correct bug of A0 character in refresh mode
;
;	31/03/90	make version 1.20 (Beta Release) for SIC
;
;	19/04/90	make version 1.20 April for ThaiSoft (Retail Version)
;			- add display serial no. message by EVERTRAK 1.01
;			- add dounload font flag in pcb for Laser Printer
;
;	05/06/90	make version 1.20 June SIC (Internal Update)
;			- correct snow problem on EPSON PC/e
;
;	02/08/90	make version 1.20 August for ThaiSoft (Internal Update)
;			- correct bug of initailze stack by change class name
;			- correct snow problem on EPSON PC/e
;			- disable IRQ2 for VGA Compatible to advoid
;			  network error problem
;			- use minimum memory strategy
;				* vc3 use same area at vc1
;				* ioslate vga,mcga data & code from ega
;				* ioslate vga,mcga data & code from tga,tgap
;			- no longer support EGA PLUS
;			- support VGA LCD
;			- changed install message
;				* show driver name
;				* show cfg name
;			- use New version of EVERTRAK so change display
;			  series format (SIB)
;
;	27/08/90	make version 1.20B August for SIC (Customize for CHULA)
;			with default timer_delay = 2, no .exe files keep
;
;	28/08/90	make version 1.20A August for ThaiSoft (Internal Update)
;
;	04/09/90	correct bugs
;			- correct bugs cursor size when use T25 mode
;			  and go back to Normal mode in BIOS module
;
;	02/10/90	make version 1.20C October for CHULA (Special Customize)
;			- correct bugs when programs hide cursor by set 
;			  cursor position out of page. we add CUSRORE_INPAGE
;			  to control cursor_flag.
;			  with default timer_delay = 2, no .exe files keep
;
;	03/10/90	correct bugs
;			- add display serial no. message by EVERTRAK 2.00
;
;	23/11/90	make version 1.20C Noverber for SIC (Internal Update)
;			- update function get video handle to return video type
;			  to support TSMSETUP 1.13 (LCD screen check problem)
;			- update check TGAPLUS logic due to
;			  uncompatible problem (reserved bit not consistancy)
;
;	02/01/91	release TSM 1.20P for ThaiSoft with new evertrak
;			(evaluation version)
;			serial no. format:-
;			30-x-xx		for TSM product
;			xx-0-xx		Evaluation group
;			xx-1-xx		Retail group
;			xx-x-12		version 1.20
;			xx-x-13		version 1.20P
;
;	04/02/91	Use PKLite and not use EXEPACK with TSM 1.20P
;			for ThaiSoft to reduce disk space for evertrak 2.00
;
;	05/02/91	Find problem of EVERTRAK
;			- Update display serial message to display both
;			  EVERTRAK 1.01 and 2.00
;			- We found that EVERTRAK 2.00 need more disk spaces
;			  than version 1.01 so if we want to use it, we must
;			  compress size of some files.
;			- We have PKLite 1.00 beta that can compress EXE file
;			  but we don't feel safty to use it because EVERTRAK
;			  manual warning about compressed files.
;			- We also found that files generated from EVERTRAK
;			  1.01 or 2.00 couldn't run on Netware with XMS shell
;			  It cause divide by zero or system hang.
;
;			Concludsion:-
;			1. We still use EVERTRAK 1.01 with EXEPACK option
;			   although EXERTRAK manual warning that programs
;			   may cause unpredictable result.
;			2. We will contact AZ-Software to slove this problem
;			3. On the next TSM version we may try to use PKLite   
;	
;	20/09/91	Release TSM 1.30 (Lotus version)
;			- Support Lotus 2.2/Thai.
;			- No longer support reverse engineer lotus.
;			- Change new display message.
;			- No longer use EVERTRAK
;
;	22/11/91	Update TSM 1.30 (Retail version) but not release
;			- change default pad blank from 3 to 2 blank
;			- change for accept new data in pcb
;
;	26/12/91	Release TSM 1.30 (Beta 5)
;			- Support IRC Standard
;
;	16/2/92		Release TSM 1.30A (Retail version)
;			- Correct bug on check VGA Mono
;			- Correct bug on TSM 1.30 wrong version_id (1.20)
;
;	21/9/92		Release TSM 1.30B Beta 1
;			- Fix problem on Twin Head 590 machine in case
;			  call to extent 17 func. in BIOS will hang system
;
;	15/10/92	Release TSM 1.30C
;			- Fix problem on AST Premium Exec 386SX/20 Note Book
;			  because BIOS shadow ram is writable 
;			  So TSM clear_disp routine clear 0b800h to 0c800
;			  erase all int 10h code -> system hange in refresh mode
;
;			- Fix bug on press Ctrl-Break in int 9
;
;			- Use vc3 same area at vc1 to reduce memory
;
;	31/10/92	Release TSM 1.30D
;			- Fix bug in TSM 1.30C in init part that forget to
;			  call install_TPM  that make printer error
;
;	18/6/93		Release TSM 1.30D (1993)
;			- Fix bug in check TSM version by recompile
;			- Change year to 1993
;
;============================================================================

include	tsm.inc				; common equates include file.
geninc	%PD,<msg.inc>

ifdef debug
include tsm-m.pub
endif

public	prt_cmd_switch
public	vdo_disable_cursor
public	last_code_addr

extrn	pad_blank_table			:BYTE
extrn	current_kb_convert_tbl_no	:BYTE
extrn	current_kb_convert_tbl		:WORD
extrn	kb_layout_table			:WORD
extrn	enabled_kb_features		:WORD
extrn	ext_buffer_size			:WORD
extrn	ext_buffer_head			:WORD
extrn	ext_buffer_tail			:WORD
extrn	ext_buffer_end			:WORD
extrn	ext_buffer_cnt			:WORD
extrn	ext_buffer			:WORD
extrn	break_state			:BYTE
extrn	check_KB_int9			:BYTE
extrn	ignore_KB_port			:BYTE

extrn	terminate_resident		:NEAR
extrn	psp_segment			:WORD
extrn	env_segment			:WORD
extrn	TSM_path_name_len		:WORD
extrn	TSM_path_name			:BYTE
extrn	prt_file_name			:BYTE

extrn	check_TSM_install		:NEAR	
extrn	check_IBM_machine		:NEAR	
extrn	check_video_type		:NEAR	
extrn	set_video_type			:NEAR	
extrn	deactivate_TSM			:NEAR
extrn	install_TSM			:NEAR
extrn	process_set_scb			:NEAR
extrn	process_set_vcb			:NEAR
extrn	process_set_kcb			:NEAR
extrn	process_set_pcb			:NEAR
extrn	process_set_handle		:NEAR
extrn	system_scb			:BYTE
extrn	kcb				:BYTE
extrn	pcb				:BYTE
extrn	vcb0				:BYTE
extrn	vcb1				:BYTE
extrn	vcb3				:BYTE
extrn	enable_correct_crt_start	:BYTE
extrn	enable_video_debuging		:BYTE
extrn	enable_use_bw			:BYTE
extrn	timer_delay			:BYTE
extrn	disable_adp_check		:BYTE
extrn	video_type			:BYTE
extrn	video_enable			:BYTE

ENVIRONMENT_SEG	=	02Ch		;Segment Address of the Environment
CMD_PARM_LENGTH	=	080h
CMD_PARM_BUFFER	=	081h

;==============================================================================
;
;	Install Data Area 
;
;==============================================================================
initstack	segment para stack 'stack'
		dw	200h dup (?)
initstack	ends

code		segment para public 'code'
		assume	cs:code, ds:code
make_installation	db	FALSE
sys_cmd_switch		dw	0		;System command switchs
DEACT_TSM_CMD		=	0001h
VDO_PRT_SYNC_CMD	=	0002h
HELP_DISP_CMD		=	0004h
WAIT_CFG_CMD		=	0008h
IGNORE_CFG_CMD		=	0010h

vdo_cmd_switch		dw	0		;Video command switchs
VDO_HANDLE_CMD		=	0001h
VDO_MODE_CMD		=	0002h
VDO_FONT_CMD		=	0004h
VDO_CHECK_BLANK_CMD	=	0008h
VDO_CHK_BLK_CNT_CMD	=	0010h
VDO_DISABLE_CURSOR_CMD	=	0020h
VDO_TYPE_CMD		=	0040h
VDO_CORRECT_CRT		=	0080h
VDO_DEBUGING		=	0100h
VDO_USE_BW		=	0200h
VDO_SET_DELAY		=	0400h
VDO_NO_ADP_CHECK	=	0800h

kb_cmd_switch		dw	0		;Keyboard command switchs
KB_LAYOUT_CMD		=	0001h
EXT_KB_BUF_CMD		=	0002h
KB_INT9_CHECK_CMD	=	0004h
KB_ZERO_SCAN_CODE_CMD	=	0008h

prt_cmd_switch		dw	0		;Printer command switchs
PRT_CHECK_BLANK_CMD	=	0001h

vdo_prt_sync_select	db	0
kb_layout_select	db	0
kb_buffer_select	dw	0
kb_int9_check_select	db	0
vdo_handle_select	db	0
vdo_mode_select		db	0
vdo_font_select		db	0
vdo_check_blank_select	db	0
vdo_chk_blk_cnt_select	db	0
vdo_disable_cursor	db	OFF
vdo_type_select		db	0
select_video_type	db	0
select_monitor_type	db	0
prt_check_blank_select	db	0
vdo_set_delay_select	db	0
save_previous_TSM_version	dw	0

;==============================================================================
;
;	TSM Command Line Parameters
;	(begin with string size)
;
;	Command Tail Switchs:
;	/D	Deactivate TSM
;	/KL=n	Select thai keyboard layout
;		   n = 1 Patachote KB layout
;		       2 Gesmanee KB layout
;		       other value is ignored.
;		       default layout is Patachote.
;
;	/KB=nnn	Select extended keyboard buffer size
;		 nnn = 0 Disable extended keyboard buffer feature
;		 1 - 128 Set extended KB buffer size = nnn entries.
;
;==============================================================================

help_parm		db	5,'/HELP'	;Display help
deactivate_parm		db	2,'/D'		;Deactivate TSM switch
wait_cfg_parm		db	2,'/W'		;Wait before read cfg. file
ignore_cfg_parm		db	2,'/I'		;Ignore cfg. file 
vdo_normal_parm		db	2,'/E'		;Normal English mode
vdo_thai_parm		db	2,'/T'		;Noraml Thai mode
vdo_refresh_parm	db	2,'/R'		;Thai refresh mode
vdo_comm_parm		db	2,'/C'		;Thai comm. refresh mode

kb_zscan_code_parm	db	3,'/KZ'		;Enable use zero scan code
kb_layout_parm		db	4,'/KL='     	;Keyboard layout switch
kb_buffer_parm		db	4,'/KB='	;Keyboard extended buffer size switch
kb_int9_check_parm	db	4,'/KC='	;Keyboard int 9 check switch

prt_check_blank_parm	db	4,'/PB='	;Set printer check blank on / off

vdo_prt_sync_parm	db	4,'/VP='	;Make video control prt blank
vdo_handle_parm		db	4,'/VH='	;Set Video handle 1 2 3
vdo_mode_parm		db	4,'/VM='	;Set Video Mode	normal & Thai
vdo_font_parm		db	4,'/VF='	;Set Video Font	English & Thai
vdo_check_blank_parm	db	4,'/VB='	;Set Video pad blank on / off
vdo_chk_blk_cnt_parm	db	4,'/VC='	;Set Video check blank count
vdo_type_parm		db	4,'/VT='	;Set video adapter type
vdo_debuging_parm	db	3,'/VD'		;Enable video debuging
vdo_correct_crt_parm	db	3,'/AF'		;Enable correct crt offset
vdo_set_delay_parm	db	4,'/AD='	;Set Video refresh delay time
vdo_disable_cursor_parm	db	3,'/NC'		;Disable real cursor
vdo_no_adp_check_parm	db	3,'/NA'		;Turn off adapter check
vdo_use_bw_parm		db	3,'/BW'		;Enable Emulate Color PAL

env_size		dw	0
env_start_line		dw	0
env_end_line		dw	0

cfg_env_name		db	'TSM'
CFG_ENV_NAME_LEN	=	$-offset cfg_env_name

CFG_NOT_FOUND		=	0
CFG_IN_CUR_DIR		=	1
CFG_IN_ENV_PATH		=	2
CFG_IN_LOAD_PATH	=	3
cfg_file_used		db	CFG_NOT_FOUND

cfg_file_name		db	'TSM.CFG',0
CFG_FILE_NAME_LEN	=	$-offset cfg_file_name

cfg_path_name		db	64 dup(0)
cfg_path_name_len	dw	0

config_buffer		db	CFG_LEN dup(0)
temp_msg_line		db	80 dup(0)

;==============================================================================
;
;	Normal Message Areas
;
;==============================================================================
id_string	db	'**MSG**'	;for scan version message
version_msg	label	byte
;***************************************************************************
; Don't forget to update version name in V-TOSX module
	db	PRODUCT_NAME,CR,LF
	db	VERSION_NAME,CR,LF,'$'
;
; Make area 3 line (240 character);
END_MSG = $ - offset version_msg
X	=	0
	REPT	(240-END_MSG)
	db	X
X	=	X + 1
	ENDM

help_msg	label	byte
	db	CR,LF,'Usage: TSM [options]',CR,LF
	db	'Options are:',CR,LF
	db	TAB, '/t', TAB, 'set Thai font mode',CR,LF
	db	TAB, '/r', TAB, 'set Thai refresh mode',CR,LF
	db	TAB, '/e', TAB, 'set English font mode',CR,LF
	db	TAB, '/i', TAB, 'ignore .CFG file',CR,LF
	db	TAB, '/w', TAB, 'wait before process .CFG file',CR,LF
	db	TAB, '/d', TAB, 'uninstall TSM',CR,LF
	db	TAB, '/help', TAB, 'usage summary',CR,LF

	db	CR,LF,'Hot Keys List:',CR,LF
	db	'             <Alt> toggle Thai & English keyboard',CR,LF
	db	' <Alt><Left-Shift> toggle Thai & English font',CR,LF
	db	'<Alt><Right-Shift> toggle video display mode',CR,LF
	db	'        <Alt><Ins> toggle blank-check mode',CR,LF,'$'

stat_line_msg	label	byte
	db	CR,LF
	db	'Current Status:',CR,LF,'$'

dev_installed_msg	label	byte
	db	'  Video Adapter: $'
cfg_installed_msg	label	byte
	db	'  Configuration File: $'

no_cfg_installed_msg	label	byte
	db	'  No configuration file used.',CR,LF,'$'

deactivate_ok_msg 	label	byte
	db	'Uninstall TSM complete.',CR,LF,'$'

not_installed_msg	label	byte
	db	BEL,'TSM has not been installed.',CR,LF,'$'

unable_to_deact_msg	label	byte
	db	BEL,'TSM can not be deactivated, operation aborted.',CR,LF,'$'

deactivate_err_msg	label	byte
	db	BEL,'TSM deactivation error. Please reboot.',CR,LF,'$'

DOS_ver_msg	label	byte
	db	BEL,'TSM can operate only on DOS 3.10 or later.',CR,LF,'$'

TSM_ver_msg	label	byte
	db	BEL,'Please uninstall previous version of TSM using command TSM /D',CR,LF
	db	'and run TSM again.',CR,LF,'$'

dev_err_msg0	label	byte
	db	BEL,'TSM can not detect video adapter type in system',CR,LF,'$'
dev_err_msg1	label	byte
	db	BEL,'TSM detect video adapter in system is a $'
dev_err_msg2	label	byte
	db	'and this TSM could be used for only $'
dev_err_msg3	label	byte
	db	'Please change TSM that match your video adapter.',CR,LF,'$'

unknown_name	db	'unknown$'
tga_name	db	'Thai Card (TGA series)$'
mcga_name	db	'Multi Color Graphics Adapter (MCGA)$'
vga_name	db	'Video Graphics Arrays (VGA)$'
ega_name	db	'Enchanced Graphics Adapter (EGA)$'
tgap_name	db	'Thai Card (TGA PLUS)$'
lcd_name	db	'VGA on LCD monitor$'
irc_name	db	'Hercules (IRC Standard)$'

video_adapter_name_table	label	word
	dw	unknown_name		;0
	dw	tga_name		;1
	dw	mcga_name		;2
	dw	vga_name		;3
	dw	ega_name		;4
	dw	unknown_name		;5
	dw	tgap_name		;6
	dw	lcd_name		;7
	dw	irc_name		;8

;==============================================================================
;
;	Parameter Error Message Areas
;
;==============================================================================
kb_layout_msg	label	byte
	db	BEL,'Invalid keyboard layout number.',CR,LF,'$'

kb_buffer_msg	label	byte
	db	BEL,'Invalid keyboard buffer size.',CR,LF,'$'

kb_int9_check_msg	label	byte
	db	BEL,'Invalid value in /KC option.',CR,LF,'$'

vdo_prt_sync_msg	label	byte
	db	BEL,'Invalid value in /VP option.',CR,LF,'$'

vdo_handle_msg	label	byte
	db	BEL,'Invalid value in /VH option.',CR,LF,'$'

vdo_mode_msg	label	byte
	db	BEL,'Invalid value in /VM option.',CR,LF,'$'

vdo_font_msg	label	byte
	db	BEL,'Invalid value in /VF option.',CR,LF,'$'

vdo_check_blank_msg	label	byte
	db	BEL,'Invalid value in /VB option.',CR,LF,'$'

vdo_chk_blk_cnt_msg	label	byte
	db	BEL,'Invalid value in /VC option.',CR,LF,'$'

vdo_type_msg	label	byte
	db	BEL,'Invalid value in /VT option.',CR,LF,'$'

prt_check_blank_msg	label	byte
	db	BEL,'Invalid value in /PB option.',CR,LF,'$'

pause_msg	label	byte
	db	CR,LF,'Press any key to continue. $'

wait_cfg_msg	label	byte
	db	CR,LF,'Press any key when ready . . . $'

new_line_msg	label	byte
	db	CR,LF,'$'

error_message_table	label	word

KB_LAYOUT_ERR		=	0
	dw	OFF,kb_layout_msg	;Keyboard layout value error

KB_BUFFER_ERR		=	1
	dw	OFF,kb_buffer_msg	;Keyboard buffer size error

KB_INT9_CHECK_ERR	=	2
	dw	OFF,kb_int9_check_msg	;Keyboard int 9 check error

VDO_PRT_SYN_ERR		=	3
	dw	OFF,vdo_prt_sync_msg	;Video Printer sync. value error

VDO_HANDLE_ERR		=	4
	dw	OFF,vdo_handle_msg	;Video handle value error

VDO_MODE_ERR		=	5
	dw	OFF,vdo_mode_msg	;Video mode value error

VDO_FONT_ERR		=	6
	dw	OFF,vdo_font_msg	;Video font value error

VDO_CHECK_BLANK_ERR	=	7
	dw	OFF,vdo_check_blank_msg	;Video check blank value error

VDO_CHK_BLK_CNT_ERR	=	8
	dw	OFF,vdo_chk_blk_cnt_msg	;Video check blank count value error

VDO_TYPE_ERR		=	9
	dw	OFF,vdo_type_msg	;Video type value error

PRT_CHECK_BLANK_ERR	=	10
	dw	OFF,prt_check_blank_msg	;Printer check blank value error

ERROR_MESSAGE_END	= ($-offset error_message_table)/4 - 1


;==============================================================================
;
;	Display Message :- Send a string to console by use DOS function
;	Input : DS:DX	= string pointer
;
;==============================================================================
display_msg	proc	near
		push	ax
		mov	ah, PRINT_STRING
		int	DOS
		pop	ax
		ret
display_msg	endp

;==============================================================================
;
;	Make Lower Case :- Change input character to lower case character
;	Input  : AL	= character
;	Output : AL	= lower case character
;
;==============================================================================
make_lower	proc	near
		cmp	al, 'A'
		jb	make_lower_x
		cmp	al, 'Z'
		ja	make_lower_x
		add	al, 20h
make_lower_x:	
		ret
make_lower	endp


;==============================================================================
;
;	Make Message Line :- Convert null terminate string to DOS string
;	Input  : DS:SI	= offset null terminate string
;	       : DS:DI  = offset to DOS string buffer
;
;==============================================================================
make_msg_line	proc	near
		assume	ds:code
		
make_msg_line_1:
		mov	al,[si]
		or	al,al
		jz	make_msg_line_x
		call	make_lower
		mov	[di],al
		inc	si
		inc	di
		jmp	make_msg_line_1
		
make_msg_line_x:
		mov	al,'$'
		mov	[di],al
		ret
make_msg_line	endp

;==============================================================================
;
;	Mark Error Conditions:- set flags for each error conditions in 
;			        error message table.
;	Input : AL = Error code
;
;==============================================================================
mark_error	proc	near

		cmp	al,ERROR_MESSAGE_END	;Check for end of table
		ja	mark_error_x

		push	bx
		xor	bx,bx			;Make table index
		mov	bl,al			
		shl	bx,1			;* 4
		shl	bx,1

		mov	word ptr cs:error_message_table[bx],ON
		pop	bx

mark_error_x:	ret
mark_error	endp


;==============================================================================
;
;	Display Error Message :- Show error messages on screen
;
;==============================================================================
display_error_msg	proc	near

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		lea	si,error_message_table
		mov	cx,ERROR_MESSAGE_END+1
		xor	bx,bx			;Count error

display_error_msg_1:
		cmp	word ptr [si],ON	;check error
		jne	display_error_msg_2	;no error

		mov	dx,[si+2]		;get error message pointer
		call	display_msg
		inc	bx			;Increse error count
	
display_error_msg_2:
		add	si,4			;skip next entry
		loop	display_error_msg_1

		or	bx,bx			;Has any error ?
		jz	display_error_msg_x	;NO , exit

		;
		;	Pause if error
		;
		lea	dx,pause_msg
		call	display_msg
		
		mov	ah, KB_READ		;wait until a key is struck.
		int	KB_IO

		lea	dx,new_line_msg
		call	display_msg

display_error_msg_x:
		ret

display_error_msg	endp


;==============================================================================
;
;	Get Device Name :- Get current name string
;	input	al = video device name code
;	output	dx = offset to name string terminate with '$'
;
;==============================================================================
get_device_name	proc	near
		assume	ds:code
		cmp	al,TOTAL_DEVICE
		jbe	get_device_name_1

		mov	al,0		;assume unknown

get_device_name_1:
		mov	bl,al		;make table index
		xor	bh,bh
		shl	bx,1
		mov	dx,video_adapter_name_table[bx]
		ret
get_device_name	endp

;==============================================================================
;
;	Get Device code :- Get current name code
;	input	ah = video device enable name code
;	output	al = video device name code
;
;==============================================================================
get_device_code	proc	near
		assume	ds:code
		mov	al,IRC_DEVICE
		test	ah,IRC_ENABLE
		jnz	get_device_code_x

		mov	al,LCD_DEVICE
		test	ah,LCD_ENABLE
		jnz	get_device_code_x

		mov	al,TGAP_DEVICE
		test	ah,TGAP_ENABLE
		jnz	get_device_code_x

		mov	al,EGA_DEVICE
		test	ah,EGA_ENABLE
		jnz	get_device_code_x

		mov	al,VGA_DEVICE
		test	ah,VGA_ENABLE
		jnz	get_device_code_x

		mov	al,MCGA_DEVICE
		test	ah,MCGA_ENABLE
		jnz	get_device_code_x

		mov	al,TGA_DEVICE
		test	ah,TGA_ENABLE
		jnz	get_device_code_x

		mov	al,0			;unknow

get_device_code_x:
		ret
get_device_code	endp

;==============================================================================
;
;	Display Device Message :- Show error from video adapter.
;
;==============================================================================
display_device_msg	proc	near

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		cmp	video_type,0		;Is unknown type
		jne	display_device_msg_1
		
		mov	dx,offset dev_err_msg0
		call	display_msg
		jmp	display_device_msg_x

display_device_msg_1:
		mov	dx,offset dev_err_msg1
		call	display_msg

		mov	al,video_type		;device code
		call	get_device_name
		call	display_msg

		mov	dx,offset new_line_msg
		call	display_msg

		mov	dx,offset dev_err_msg2
		call	display_msg

		mov	ah,video_enable		;device code
		call	get_device_code
		call	get_device_name
		call	display_msg

		mov	dx,offset new_line_msg
		call	display_msg

		mov	dx,offset dev_err_msg3
		call	display_msg

display_device_msg_x:
		ret

display_device_msg	endp

;*
;* 19 Sep 1991 :- No longer use EVERTRAK to display serial message
;*
;==============================================================================
;
;	Display Serial Message :- Show version with serial no. messages
;
;==============================================================================
;
; This is the format of EVERTRAK version 1.01
;
;EV101_SIB_OFFSET	=	0F0h		;AZ-EVERTRAK SIB far pointer
;ev101_sib_def		struc
;ev101_sib_id		db	4 dup(?)	;SIB ID signature "AZTR"
;			db	3 dup(?)	;Reserved
;ev101_drive_no		db	?		;Drive# program was loaded from
;			db	?		;Reserved
;ev101_Program		db	13 dup(?)	;Progran name ASCIIZ string
;ev101_Serial_no		dd	?		;Program Serial#	
;ev101_System_no		dd	?		;EVERTAK System Serial#	
;			db	2 dup(?)	;Reserved
;ev101_EDL		dw	?		;# days till program expires
;ev101_Exp_Date		db	9 dup(?)	;Expire Date ASCIIZ string
;
;			db	7 dup(?)	;Reserved
;ev101_Sec_Str		db	150 dup(?)	;Secure-String (ASCIIZ)
;ev101_sib_def		ends
;
;;
;; This is the format of EVERTRAK version 2.00
;;
;EV200_SIB_OFFSET	=	0FCh		;AZ-EVERTRAK SIB far pointer
;ev200_sib_def		struc
;ev200_sib_id		db	4 dup(?)	;SIB ID signature "AZTR"
;			db	3 dup(?)	;Reserved
;ev200_drive_no		db	?		;Drive# program was loaded from
;			db	?		;Reserved
;ev200_Program		db	13 dup(?)	;Progran name ASCIIZ string
;ev200_Serial_no		dd	?		;Program Serial#	
;ev200_System_no		dd	?		;EVERTAK System Serial#	
;			db	2 dup(?)	;Reserved
;ev200_EDL		dw	?		;# days till program expires
;ev200_Exp_Date		db	9 dup(?)	;Expire Date ASCIIZ string
;
;ev200_Cur_Users		db	?		;Current # of prgram Users
;ev200_Max_Users		db	?		;Maximum # of prgram Users
;			db	19 dup(?)	;Reserved
;ev200_Sec_Str		db	1024 dup(?)	;Secure-String (ASCIIZ)
;ev200_sib_def		ends
;
;
;sib_id_str	db	'AZTR'
;SIB_ID_LEN	=	4
;
;
;;==============================================================================
;;
;;	check_sib:- check AZTR signature in psp segment
;;	Input : SI = SIB offset;
;;	Output: Zero flag set if found
;;		ES:DI = point to start of sib
;;
;;==============================================================================
;check_sib	proc	near
;		push	ds
;		mov	ds,cs:psp_segment	;Setup AZ pointer
;		mov	di,ds:[si]		;Get far pointer
;		mov	es,ds:[si+2]
;
;		mov	ax,cs
;		mov	ds,ax
;		assume	ds:code
;		mov	si,offset sib_id_str
;		mov	cx,SIB_ID_LEN
;
;		mov	bx,di			;Save sib offset
;check_sib_1:
;		mov	al,ds:[si]		;read source
;		inc	si
;		call	make_upper
;		mov	ah,al
;		mov	al,es:[di]		;read environment
;		inc	di
;		call	make_upper
;		cmp	ah,al
;		jne	check_sib_2		;strings different
;		loop	check_sib_1		;continue
;
;		;
;		;	Found signature
;		;
;		xor	ax,ax			;set zero flag
;		mov	di,bx			;recall offset
;		jmp	check_sib_x
;
;check_sib_2:	;
;		;	Not found
;		;
;		or	al,0FFh			;clear zero flag
;check_sib_x:
;		pop	ds
;		ret
;check_sib	endp
;
;display_serial_msg	proc	near
;
;		push	ds
;
;		;
;		;	Check Evertrak version 1.01
;		;
;		mov	si,EV101_SIB_OFFSET
;		call	check_sib
;		mov	bx,EV101_Sec_Str
;		jz	display_serial_1	;found sib
;
;		;
;		;	Check Evertrak version 2.00
;		;
;		mov	si,EV200_SIB_OFFSET
;		call	check_sib
;		mov	bx,EV200_Sec_Str
;		jz	display_serial_1	;found sib
;
;		;
;		;	Normal display message
;		;
;		mov	ax,cs
;		mov	ds,ax
;		assume	ds:code
;		lea	dx,version_msg		;Dispaly version + copy right
;		call	display_msg
;		jmp	display_serial_x
;
;display_serial_1:
;		add	di,bx			;point to copyright message
;
;display_serial_2:
;		mov	al,es:[di]
;		inc	di
;		cmp	al,NUL
;		jz	display_serial_x
;
;		mov	ah,2			;Character output
;		mov	dl,al
;		int	DOS
;		jmp	display_serial_2
;		
;display_serial_x:
;		pop	ds
;		ret
;display_serial_msg	endp
;

;==============================================================================
;
;	Display Version Message :- Show version with messages
;
;==============================================================================
display_version_msg	proc	near

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

;;;;		call	display_serial_msg

		lea	dx,version_msg		;Dispaly version + copyright
		call	display_msg

		lea	dx,stat_line_msg
		call	display_msg

		cmp	make_installation,TRUE
		jne	display_version_msg_1

		;
		;	Show driver name line
		;
		lea	dx,dev_installed_msg	;Display install complete
		call	display_msg

		mov	al,video_type
		call	get_device_name
		call	display_msg

		lea	dx,new_line_msg
		call	display_msg

display_version_msg_1:
		;
		;	Show configrulation file name line
		;
		cmp	cfg_file_used,CFG_NOT_FOUND
		jne	display_version_msg_2	;skip

		lea	dx,no_cfg_installed_msg	;Display cfg
		call	display_msg
		jmp	display_version_msg_3	;go next

display_version_msg_2:
		lea	dx,cfg_installed_msg	;Display cfg
		call	display_msg

		;
		;	Make lower case message  line
		;
		lea	si,cfg_file_name
		cmp	cfg_file_used,CFG_IN_CUR_DIR
		je	display_version_msg_2a	;skip
		lea	si,cfg_path_name

display_version_msg_2a:
		mov	di,offset temp_msg_line
		call	make_msg_line

		mov	dx,offset temp_msg_line
		call	display_msg

		lea	dx,new_line_msg
		call	display_msg

display_version_msg_3:
		;
		;	Show other error msg
		;
		call	display_error_msg	;Display cmd switch error
		ret

display_version_msg	endp
	

;==============================================================================
;
;	Process deactivate TSM :- Erase TSM driver from memory
;
;==============================================================================
process_deactivate	proc	near
		push	ax
		push	bx
		push	dx

		call	check_TSM_install
		jc	process_deactivate_1

		;
		;	If TSM is not installed then exit
		;
		lea	dx,not_installed_msg
		call	display_msg
		jmp	process_deactivate_x

process_deactivate_1:
		call	deactivate_TSM	
		jnc	process_deactivate_2
		lea	dx,unable_to_deact_msg
		call	display_msg
		jmp	process_deactivate_x

process_deactivate_2:
		;	deallocated TSM memory segment

		mov	ah, MEM_DEALLOC
		int	DOS
		jnc	process_deactivate_3

		lea	dx,deactivate_err_msg
		call	display_msg
		jmp	process_deactivate_x
		
process_deactivate_3:
		lea	dx,deactivate_ok_msg
		call	display_msg

process_deactivate_x:
		pop	dx
		pop	bx
		pop	ax
		ret

process_deactivate	endp

;==============================================================================
;
;	Process Set Video Type
;
;==============================================================================
process_set_video_type	proc	near
		push	ax
		push	cx

		mov	al,vdo_type_select

		mov	ch,TGAP_DEVICE
		mov	cl,MONO_MONITOR
		cmp	ch,al
		je	process_set_video_type_1

		mov	ch,TGA_DEVICE
		mov	cl,MONO_MONITOR
		cmp	ch,al
		je	process_set_video_type_1

		mov	ch,MCGA_DEVICE
		mov	cl,COLOR_MONITOR
		cmp	ch,al
		je	process_set_video_type_1

		mov	ch,VGA_DEVICE
		mov	cl,COLOR_MONITOR
		cmp	ch,al
		je	process_set_video_type_1

		mov	ch,EGA_DEVICE
		mov	cl,COLOR_MONITOR
		cmp	ch,al
		je	process_set_video_type_1
		
		mov	ch,LCD_DEVICE
		mov	cl,COLOR_MONITOR
		cmp	ch,al
		je	process_set_video_type_1

		mov	ch,IRC_DEVICE
		mov	cl,MONO_MONITOR
		cmp	ch,al
		je	process_set_video_type_1
		jmp	process_set_video_type_x
		
process_set_video_type_1:
		;
		;	Overwrite detect value
		;
		mov	select_video_type,ch	;Save video type
		mov	select_monitor_type,cl

process_set_video_type_x:
		pop	cx
		pop	ax
		ret
process_set_video_type	endp

;==============================================================================
;
;	Process set keyboard layout number
;
;==============================================================================
process_kb_layout	proc	near
		push	ax
		push	dx

		mov	al,kb_layout_select
		dec	al
		cmp	al,MAX_KB_LAYOUT_NUM	;check valid layout no.
		jb	process_kb_layout_1

		mov	al,KB_LAYOUT_ERR
		call	mark_error
		jmp	process_kb_layout_x

process_kb_layout_1:
		mov	[config_buffer].c_kcb.k_current_kb_convert_tbl_no,al

process_kb_layout_x:
		pop	dx
		pop	ax
		ret

process_kb_layout	endp

;==============================================================================
;
;	Process set keyboard buffer size
;
;==============================================================================
process_kb_buffer	proc	near
		push	ax
		push	dx

		mov	ax,kb_buffer_select
		cmp	ax, 0
		ja	process_kb_buffer_1

		;
		;	/KB=0 switch found. Disable extended keyboard buffer.
		;							     
		mov	[config_buffer].c_kcb.k_ext_buffer_size,0
		and	[config_buffer].c_kcb.k_enabled_kb_features, not EXT_BUF_ENABLE
		jmp	process_kb_buffer_x

process_kb_buffer_1:
		;
		;	/KB=nnn switch found. Set extended KB buffer size.
		;
		cmp	ax,EXT_BUF_SZ		;Check for valid size
		jbe	process_kb_buffer_2

		mov	al,KB_BUFFER_ERR
		call	mark_error
		jmp	process_kb_buffer_x

process_kb_buffer_2:
		or	[config_buffer].c_kcb.k_enabled_kb_features,EXT_BUF_ENABLE
		mov	[config_buffer].c_kcb.k_ext_buffer_size, ax

process_kb_buffer_x:
		pop	dx
		pop	ax
		ret

process_kb_buffer	endp

;==============================================================================
;
;	Process keyboard int 9 check enable/disable
;
;==============================================================================
process_kb_int9_check	proc	near
		push	ax
		push	dx

		mov	[check_KB_int9], FALSE		;Disable int 9 check as default

;supoat* make v.1.10B difference from v.1.06x
		mov	[ignore_KB_port],TRUE		;ignore port check

		mov	al, [kb_int9_check_select]
		cmp	al, ON
		ja	process_kb_int9_check_1
		jb	process_kb_int9_check_x		;/KC=0 found
		;
		;	/KC=1 switch found. Enable KB int 9 check.
		;
		mov	[check_KB_int9], TRUE
		jmp	process_kb_int9_check_x

process_kb_int9_check_1:
		mov	al,KB_INT9_CHECK_ERR
		call	mark_error

process_kb_int9_check_x:
		pop	dx
		pop	ax
		ret

process_kb_int9_check	endp


;==============================================================================
;
;	Process enable zero scan code option
;
;==============================================================================
process_kb_zscan_code	proc	near

		or	[config_buffer].c_kcb.k_enabled_kb_features,ZERO_SCAN_CODE_ENABLE
		ret

process_kb_zscan_code	endp

;==============================================================================
;
;	Process correct crt start
;
;==============================================================================
process_correct_crt_start	proc	near

		mov	[enable_correct_crt_start],ON
		ret

process_correct_crt_start	endp

;==============================================================================
;
;	Process video debuging
;
;==============================================================================
process_video_debuging	proc	near

		or	[enable_video_debuging],1
		or	[config_buffer].c_kcb.k_enabled_hot_keys,VIDEO_MODE_KEY_ENABLE
		ret

process_video_debuging	endp


;==============================================================================
;
;	Process video use bw (black an white)
;
;==============================================================================
process_video_use_bw	proc	near

		mov	[enable_use_bw],ON
		ret

process_video_use_bw	endp

;==============================================================================
;
;	Process video set delay
;
;==============================================================================
process_video_set_delay	proc	near

		mov	al,[vdo_set_delay_select]	
		mov	[timer_delay],al
		ret

process_video_set_delay	endp

;==============================================================================
;
;	Check DOS Version :- Check system DOS version is 3.10 or later.
;	Input  : None
;	Output : 1. Carry Flag set if it is not DOS 3.10 or later.
;		 2. Display error message on screen
;
;==============================================================================
check_DOS_version	proc	near
		push	ax
		push	bx
		push	cx
		push	dx

		mov	ah, GET_DOS_VER
		int	DOS
		xchg	ah, al
		cmp	ax, 30ah
		jae	check_DOS_version_2

check_DOS_version_1:				;Incorrect DOS version
		stc
		jmp	check_DOS_version_x
		
check_DOS_version_2:
		clc				;Version OK.

check_DOS_version_x:
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		ret

check_DOS_version	endp


;==============================================================================
;
;	Make Upper Case :- Change input character to upper case character
;	Input  : AL	= character
;	Output : AL	= upper case character
;
;==============================================================================
make_upper	proc	near
		cmp	al, 'a'
		jb	make_upper_x
		cmp	al, 'z'
		ja	make_upper_x
		sub	al, 20h
make_upper_x:	
		ret
make_upper	endp


;==============================================================================
;
;	Skip Blank :- Scan until find non-blank or tab character
;	Input  : ES:DI	= string character
;		 CX	= count
;
;	Output : ES:DI point to non-blank or tab character
;		 if end of string then Carry Flag set
;
;==============================================================================
skip_blank	proc	near

		jcxz	skip_blank_err

skip_blank_1:
		mov	al,es:[di]
		cmp	al, BLANK
		je	skip_blank_2
		cmp	al, TAB
		je	skip_blank_2
		jmp	skip_blank_ok
		
skip_blank_2:
		inc	di
		loop	skip_blank_1

skip_blank_err:
		stc			;set error
		ret
skip_blank_ok:
		clc
		ret
skip_blank	endp		

;==============================================================================
;
;	Get numeric :- Get numeric parameter from cmd line
;	Input  : ES:DI	= string character
;		 CX	= count
;
;	Output : AX	= numeric value
;		if end of string or invalid numeric value then Carry Flag set
;
;==============================================================================
get_numeric	proc	near
		push	bx
		push	dx
		
		jcxz	get_numeric_err

		call	skip_blank
		jc	get_numeric_err
		xor	bh,bh			;Number of digit read
		xor	dx,dx			;Clear save sum

get_numeric_1:
		mov	al,es:[di]
		cmp	al, '0'
		jl	get_numeric_2
		cmp	al, '9'
		jg	get_numeric_2
		sub	al, '0'
		xor	ah,ah			;Clear high byte

		xchg	ax,dx
		mov	bl,10
		mul	bl
		
		add	dx,ax
		jo	get_numeric_err		;jump if overflow

		inc	bh			;count digit
		inc	di			;next character
		loop	get_numeric_1
		
get_numeric_2:	;
		;	Check amount of digits
		;
		cmp	bh,0			;Get any digit ?
		je	get_numeric_err		;No,error

		mov	ax,dx			;return value
		clc				;clear flag
		jmp	get_numeric_x

get_numeric_err:
		stc
		
get_numeric_x:
		pop	dx
		pop	bx
		ret
get_numeric	endp


;==============================================================================
;
;	Scan Command Line Parameters :- Check input paramters on cmd-line
;	Input : DS:SI	= Pointer to sacned string with string length
;			  at the first byte
;	Output: If scaned string found
;			ES:DI point to next paramter on cmd line
;			CX = remain count character on cmd line
;		else
;		   Carry Flag set
;
;==============================================================================
scan_cmd_parm	proc	near

		cld
		lodsb				;Get string length
		mov	dl,al			;Save for compare count

		mov	es,cs:psp_segment	;Setup cmd line
		mov	bx,CMD_PARM_LENGTH		
		xor	cx,cx
		mov	cl,es:[bx]
		jcxz	scan_cmd_parm_err

		mov	di,CMD_PARM_BUFFER

scan_cmd_parm_1:
		lodsb				;Get scan character
		call	make_upper		;Convert source to upper case
		mov	ah,al

scan_cmd_parm_2:
		mov	al,es:[di]		;Get cmd line character
		call	make_upper		;Convert target to upper case
		cmp	al,ah
		je	scan_cmd_parm_4		;if it's equal then compare
						;next character					
scan_cmd_parm_3:
		inc	di
		loop	scan_cmd_parm_2
		jmp	scan_cmd_parm_err

scan_cmd_parm_4:				;Compre whole string
		push	si
		push	di
		push	dx
		push	cx
		push	ax

		inc	di
		dec	dl			;check count
		jz	scan_cmd_parm_6

scan_cmd_parm_5:
		lodsb
		call	make_upper		;Convert source to upper case
		mov	ah,al
		mov	al,es:[di]		;Get cmd line character
		call	make_upper		;Convert target to upper case
		cmp	al,ah
		jne	scan_cmd_parm_7		;String is not equal
		inc	di
		dec	dl
		jz	scan_cmd_parm_6
		loop	scan_cmd_parm_5
		jmp	scan_cmd_parm_7		;End of string occured

scan_cmd_parm_6:
		;
		;	String OK
		;
		pop	dx			;discard old ax
		pop	dx			;discard old cx
		pop	dx			;discard old dx
		pop	dx			;discard old di
		pop	dx			;discard old si
		jmp	scan_cmd_parm_ok
		
scan_cmd_parm_7:
		pop	ax
		pop	cx
		pop	dx
		pop	di
		pop	si
		jmp	scan_cmd_parm_3	

scan_cmd_parm_err:
		stc
		ret

scan_cmd_parm_ok:
		clc
		ret

scan_cmd_parm	endp

;==============================================================================
;
;	Get Environment size 
;	Return  env_size   = Environment size
;
;==============================================================================
get_env_size	proc	near
		push	es
		push	ds

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		;
		;	Find length of environment
		;
		mov	es,env_segment		;set environment address
		mov	cx,0ffffh		;give max segment size
		xor	di,di
		mov	al,NUL		
		cld

get_env_size_1:	;
		;	Find double NUL character
		;
		repne	scasb			;Can't use SACSW because
		scasb				;might be on odd address
		jne	get_env_size_1
		mov	env_size,di		;save size of environment
		
		pop	ds
		pop	es
		ret

get_env_size	endp

;==============================================================================
;
;	Copy Environment Parameters
;	Input  : DS:SI	= Pointer to path buffer
;	       : ES:DI	= Pointer to environment parameter
;
;	Output : CX	= lenght of path name
;
;==============================================================================
copy_env	proc	near
		xor	cx,cx
copy_env_1:
		mov	al,es:[di]
		inc	di

		cmp	al,NUL
		je	copy_env_2
		cmp	al,';'
		je	copy_env_2
		
		call	make_upper
		mov	ds:[si],al
		inc	si
		inc	cx
		jmp	copy_env_1

copy_env_2:
		mov	al,'\'
		cmp	ds:[si-1],al
		je	copy_env_x
		mov	ds:[si],al
		inc	si
		inc	cx
copy_env_x:
		ret
copy_env	endp

;==============================================================================
;
;	Compare Environment string to Environment line
;	Input   env_start_line
;		env_end_line
;		DS:SI = Environment string pointer
;		   CX = Environment string length
;
;	Return  if compare OK. then
;		No carry
;		ES:DI = pointer to environment after '='
;
;==============================================================================
compare_env	proc	near
		jcxz	compare_env_4		;different !
		
compare_env_1:	;	
		mov	al,ds:[si]		;read source
		inc	si
		call	make_upper
		mov	ah,al
		mov	al,es:[di]		;read environment
		inc	di
		call	make_upper
		cmp	ah,al
		jne	compare_env_4		;strings different
		loop	compare_env_1		;continue

compare_env_2:	;	
		mov	al,es:[di]		;read environment
		inc	di
		call	make_upper
		cmp	al,NUL
		je	compare_env_4		;end strings
		cmp	al,'='
		jne	compare_env_2		;continue

compare_env_3:	;	
		;	Cut BLANK & TAB
		;
		mov	al,es:[di]
		inc 	di
		cmp	al,TAB
		je	compare_env_3
				
		cmp	al,BLANK
		je	compare_env_3
		
		;
		;	Return ES:DI and no carry
		;
		dec	di
		clc
		ret

compare_env_4:	;	
		;	Compare error
		;
		stc
		ret
compare_env	endp

			
;==============================================================================
;
;	Get TSM Environment path
;	Return  cfg_path_name 	   = TSM Environment path name
;		cfg_path_neme_len  = path length
;
;==============================================================================
get_env_path	proc	near

		push	es
		push	ds

		mov	ax,cs
		mov	ds,ax
		assume	ds:code
get_env_path_1:
		mov	es,env_segment		;set environment address
		mov	bx,0			;start scan

get_env_path_2:
		mov	al,NUL		
		mov	di,bx
		mov	cx,env_size
		sub	cx,di
		jcxz	get_env_path_4		;no more scan
		repne	scasb			;sacn terminate string
		mov	bx,di			;save end string

		lea	si,cfg_env_name
		mov	cx,CFG_ENV_NAME_LEN
		call	compare_env		
		jc	get_env_path_2		;continue if not find env.

get_env_path_3:
		lea	si,cfg_path_name	;read TSM cfg. path
		call	copy_env
		mov	cfg_path_name_len,cx
		clc				;READ OK.
		jmp	get_env_path_x

get_env_path_4:
		stc				;READ not found
get_env_path_x:
		pop	ds
		pop	es
		ret

get_env_path	endp		


;==============================================================================
;
;	Get prt program. file path
;	Return  TSM_path_name  	   = TSM program path name
;		TSM_path_neme_len  = path length
;
;==============================================================================
get_TSM_path	proc	near

		push	es
		push	ds

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		;
		;	Find length of environment
		;
		mov	es,env_segment		;set environment address
		mov	di,env_size		;give max segment size
		or	di,di
		jz	get_TSM_path_1

		add	di,2			
		mov	si,di			;save start addr.
		mov	cx,0ffffh
		mov	al,NUL		
		cld
		repne	scasb	

get_TSM_path_1:	;
		;	Scan '\' backward
		;
		cmp	si,di
		jae	get_TSM_path_2		;no '\'
		dec	di
		cmp	byte ptr es:[di],'\'
		jne	get_TSM_path_1

		mov	cx,di
		sub	cx,si
		inc	cx
		mov	TSM_path_name_len,cx

		mov	ax,es
		mov	ds,ax
		mov	ax,cs
		mov	es,ax
		assume	es:code
		lea	di,TSM_path_name
		repnz	movsb
		
		clc
		jmp	get_TSM_path_x
		
get_TSM_path_2:
		stc
get_TSM_path_x:
		pop	ds
		pop	es
		ret

get_TSM_path	endp		

;==============================================================================
;
;	Read Configrulation files to config buffer
;	Input : DS:SI = ASCIIZ of config file
;		DS:DI = Config file buffer
;		   CX = Length to read
;
;==============================================================================
read_config	proc	near

		mov	dx,si			;get asciiz
		mov	ah,OPEN_FILE
		mov	al,00100000b		;open with inherited
						;+deny write+read only mode

		int	DOS
		jc	read_config_x
		
		mov	bx,ax			;file handle
		mov	dx,di
		mov	ah,READ_FILE		;read by cx count
		int	DOS
		jc	read_config_x

		mov	ah,CLOSE_FILE
		int	DOS

read_config_x:
		ret

read_config	endp		

;==============================================================================
;
;	Read all system control blocks to setup control block
;
;==============================================================================
read_control_block	proc	near

		mov	ax,cs
		mov	ds,ax
		mov	es,ax
		assume	ds:code
		cld

		lea	di,config_buffer.c_scb
		lea	si,system_scb
		mov	cx,SCB_LEN
		rep	movsb

		lea	di,config_buffer.c_vcb0
		lea	si,vcb0
		mov	cx,VCB_LEN
		rep	movsb

		lea	di,config_buffer.c_vcb3
		lea	si,vcb3
		mov	cx,VCB_LEN
		rep	movsb

		lea	di,config_buffer.c_kcb
		lea	si,kcb
		mov	cx,KCB_LEN
		rep	movsb

		;
		;	Fill PCB with 0ffh
		;
		lea	di,config_buffer.c_pcb
		mov	cx,PCB_LEN
		mov	al,0ffh
		rep	stosb

		ret
read_control_block	endp


;==============================================================================
;
;	Check Configrulation files
;
;==============================================================================
decode_config	proc	near
		push	ax
		push	bx
		push	cx
		push	dx
		push	si
		push	di
		push	ds
		push	es

		mov	ax,cs
		mov	ds,ax
		mov	es,ax
		assume	ds:code

		test	[sys_cmd_switch],IGNORE_CFG_CMD
		jz	decode_config_1
		jmp	decode_config_x

decode_config_1:
		test	[sys_cmd_switch],WAIT_CFG_CMD
		jz	decode_config_2

		lea	dx,wait_cfg_msg
		call	display_msg
		
		mov	ah, KB_READ		;wait until a key is struck.
		int	KB_IO

		lea	dx,new_line_msg
		call	display_msg

decode_config_2:;
		;	1. Try to read .CFG at current directory
		;
		lea	si,cfg_file_name	;read at current directory
		lea	di,config_buffer
		mov	cx,CFG_LEN
		call	read_config
		mov	al,CFG_IN_CUR_DIR
		jnc	decode_config_3

		;
		;	2. Try reading at TSM Environment path
		;
		call	get_env_path	
		jc	decode_config_2a

		;	
		;	Add file name to path
		;
		cld
		lea	di,cfg_path_name
		add	di,cfg_path_name_len
		lea	si,cfg_file_name
		mov	cx,CFG_FILE_NAME_LEN
		rep	movsb

		lea	si,cfg_path_name	;read at TSM Environment path
		lea	di,config_buffer
		mov	cx,CFG_LEN
		call	read_config
		mov	al,CFG_IN_ENV_PATH
		jnc	decode_config_3
		jmp	decode_config_x

decode_config_2a:;
		;
		;	3. Try reading at TSM Load path
		;
		cld
		lea	di,cfg_path_name	;Copy TSM load path to cfg path
		lea	si,TSM_path_name
		mov	cx,TSM_path_name_len
		mov	cfg_path_name_len,cx
		rep	movsb

		;	
		;	Add file name to path
		;
		lea	di,cfg_path_name
		add	di,cfg_path_name_len
		lea	si,cfg_file_name
		mov	cx,CFG_FILE_NAME_LEN
		rep	movsb

		lea	si,cfg_path_name	;read at TSM load path
		lea	di,config_buffer
		mov	cx,CFG_LEN
		call	read_config
		mov	al,CFG_IN_LOAD_PATH
		jnc	decode_config_3
		jmp	decode_config_x

decode_config_3:;
		;	If read ok then copy printer name
		;
		mov	cfg_file_used,al	;save found indicator
		mov	ax,cs
		mov	ds,ax
		mov	es,ax
		assume	ds:code
		lea	si,config_buffer.c_prt_name
		lea	di,prt_file_name
		mov	cx,13			;name(8)+dot(1)+ext(3)+NUL(1)
		cld
		rep	movsb

decode_config_x:
		pop	es
		pop	ds
		pop	di
		pop	si
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		ret

decode_config	endp


;==============================================================================
;
;	Decode command line switch :- Get option from command line
;
;==============================================================================
decode_cmd	proc	near
		push	ax
		push	bx
		push	cx
		push	dx
		push	si
		push	di
		push	ds
		push	es

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		;
		;	Check deactivate command
		;
		lea	si,deactivate_parm
		call	scan_cmd_parm
		jc	decode_cmd_1		
		or	[sys_cmd_switch],DEACT_TSM_CMD

decode_cmd_1:	;
		;	Check set keyboard layout command
		;
		lea	si,kb_layout_parm
		call	scan_cmd_parm
		jc	decode_cmd_2		;parameter not found

		call	get_numeric
		jc	decode_cmd_1a		;numeric value error

		or	[kb_cmd_switch],KB_LAYOUT_CMD
		mov	kb_layout_select,al
		jmp	decode_cmd_2
		
decode_cmd_1a:	;	mark keyboard error message
		mov	al,KB_LAYOUT_ERR
		call	mark_error

decode_cmd_2:	;
		;	Check set keyboard buffer command
		;
		lea	si,kb_buffer_parm
		call	scan_cmd_parm
		jc	decode_cmd_3		;parameter not found

		call	get_numeric
		jc	decode_cmd_2a		;numeric value error

		or	[kb_cmd_switch],EXT_KB_BUF_CMD
		mov	kb_buffer_select,ax
		jmp	decode_cmd_3

decode_cmd_2a:	;	mark keyboard buffer error message
		mov	al,KB_BUFFER_ERR
		call	mark_error

decode_cmd_3:	;
		;	Check check keyboard int 9 command
		;
		lea	si,kb_int9_check_parm
		call	scan_cmd_parm
		jc	decode_cmd_4		;parameter not found

		call	get_numeric
		jc	decode_cmd_3a		;numeric value error

		or	[kb_cmd_switch],KB_INT9_CHECK_CMD
		mov	kb_int9_check_select,al
		jmp	decode_cmd_4

decode_cmd_3a:	;	mark keyboard int 9 check error message
		mov	al,KB_INT9_CHECK_ERR
		call	mark_error

decode_cmd_4:	;
		;	Check set video handle command
		;
		lea	si,vdo_handle_parm
		call	scan_cmd_parm
		jc	decode_cmd_5		;parameter not found

		call	get_numeric
		jc	decode_cmd_4b		;numeric value error

		;
		;	Allow only Handle 0 & 3
		;
		cmp	ax,HANDLE_0
		je	decode_cmd_4a		;OK
		cmp	ax,HANDLE_3
		je	decode_cmd_4a		;OK
		jmp	decode_cmd_4b		;numeric value error
		
decode_cmd_4a:	;
		or	[vdo_cmd_switch],VDO_HANDLE_CMD
		mov	vdo_handle_select,al
		jmp	decode_cmd_5

decode_cmd_4b:	;	
		;	mark video handle error message
		;
		mov	al,VDO_HANDLE_ERR
		call	mark_error

decode_cmd_5:	;
		;	Check set video mode command
		;
		lea	si,vdo_mode_parm
		call	scan_cmd_parm
		jc	decode_cmd_6		;parameter not found

		call	get_numeric
		jc	decode_cmd_5a		;numeric value error

		;
		;	Allow only English & Thai
		;
		cmp	ax,THAI_VIDEO
		ja	decode_cmd_5a		;numeric value error
		
		or	[vdo_cmd_switch],VDO_MODE_CMD
		mov	vdo_mode_select,al
		jmp	decode_cmd_6

decode_cmd_5a:	;	mark video mode error message
		mov	al,VDO_MODE_ERR
		call	mark_error

decode_cmd_6:	;
		;	Check set video font command
		;
		lea	si,vdo_font_parm
		call	scan_cmd_parm
		jc	decode_cmd_7		;parameter not found

		call	get_numeric
		jc	decode_cmd_6a		;numeric value error

		;
		;	Allow only English & Thai
		;
		cmp	ax,THAI_FONT
		ja	decode_cmd_6a		;numeric value error
		
		or	[vdo_cmd_switch],VDO_FONT_CMD
		mov	vdo_font_select,al
		jmp	decode_cmd_7

decode_cmd_6a:	;	mark video font error
		mov	al,VDO_FONT_ERR
		call	mark_error

decode_cmd_7:	;
		;	Check set video & printer sync command
		;
		lea	si,vdo_prt_sync_parm
		call	scan_cmd_parm
		jc	decode_cmd_8		;parameter not found

		call	get_numeric
		jc	decode_cmd_7a		;numeric value error

		;
		;	Allow only ON & OFF
		;
		cmp	ax,ON
		ja	decode_cmd_7a	       	;numeric value error
		
		or	[sys_cmd_switch],VDO_PRT_SYNC_CMD
		mov	vdo_prt_sync_select,al
		jmp	decode_cmd_8

decode_cmd_7a:	;
		; 	mark video & printer sync. error message
		;
		mov	al,VDO_PRT_SYN_ERR
		call	mark_error

decode_cmd_8:	;
		;	Check Help message
		;
		lea	si,help_parm
		call	scan_cmd_parm
		jc	decode_cmd_9

		or	[sys_cmd_switch],HELP_DISP_CMD

decode_cmd_9:	;
		;	Check set video check blank mode command
		;
		lea	si,vdo_check_blank_parm
		call	scan_cmd_parm
		jc	decode_cmd_10		;parameter not found

		call	get_numeric
		jc	decode_cmd_9a		;numeric value error

		;
		;	Allow only ON & OFF
		;
		cmp	ax,ON
		ja	decode_cmd_9a		;numeric value error
		
		or	[vdo_cmd_switch],VDO_CHECK_BLANK_CMD
		mov	vdo_check_blank_select,al
		jmp	decode_cmd_10

decode_cmd_9a:	; 	mark video check blank value error message
		mov	al,VDO_CHECK_BLANK_ERR
		call	mark_error

decode_cmd_10:	;
		;	Check set video check blank count command
		;
		lea	si,vdo_chk_blk_cnt_parm
		call	scan_cmd_parm
		jc	decode_cmd_11		;parameter not found

		call	get_numeric
		jc	decode_cmd_10a		;numeric value error

		;
		;	Allow only 1 2 3
		;
		cmp	ax,3
		ja	decode_cmd_10a		;numeric value error
		
		or	[vdo_cmd_switch],VDO_CHK_BLK_CNT_CMD
		mov	vdo_chk_blk_cnt_select,al
		jmp	decode_cmd_11

decode_cmd_10a:	;	
		; 	mark video check blank count error message
		;
		mov	al,VDO_CHK_BLK_CNT_ERR
		call	mark_error

decode_cmd_11:	;
		;	Check disable real cursor
		;
		lea	si,vdo_disable_cursor_parm
		call	scan_cmd_parm
		jc	decode_cmd_12		;parameter not found

		or	[vdo_cmd_switch],VDO_DISABLE_CURSOR_CMD
		mov	[vdo_disable_cursor],ON

decode_cmd_12:	;
		;	Check select video type
		;
		lea	si,vdo_type_parm
		call	scan_cmd_parm
		jc	decode_cmd_13		;parameter not found

		call	get_numeric
		jc	decode_cmd_12a		;numeric value error

		;
		;	Allow only 1 2 3 4 5 6 7 8
		;
		or	ax,ax
		jz	decode_cmd_12a		;numeric value error
		cmp	ax,TOTAL_DEVICE
		ja	decode_cmd_12a		;numeric value error
		
		or	[vdo_cmd_switch],VDO_TYPE_CMD
		mov	vdo_type_select,al
		jmp	decode_cmd_13

decode_cmd_12a:	;
		; 	mark video type error message
		;
		mov	al,VDO_TYPE_ERR
		call	mark_error

decode_cmd_13:	;
		;	Check set normal video mode command
		;
		lea	si,vdo_normal_parm
		call	scan_cmd_parm
		jc	decode_cmd_14		;parameter not found
		
		mov	al,HANDLE_0
		mov	bl,NORMAL_VIDEO
		mov	bh,ENGLISH_FONT
		jmp	decode_cmd_17		;set it

decode_cmd_14:	;
		;	Check set Thai video mode command
		;
		lea	si,vdo_thai_parm
		call	scan_cmd_parm
		jc	decode_cmd_15		;parameter not found
		
		mov	al,HANDLE_0
		mov	bl,NORMAL_VIDEO
		mov	bh,THAI_FONT
		jmp	decode_cmd_17		;set it

decode_cmd_15:	;
		;	Check set refresh video mode command
		;
		lea	si,vdo_refresh_parm
		call	scan_cmd_parm
		jc	decode_cmd_16		;parameter not found
		
		mov	al,HANDLE_0
		mov	bl,THAI_VIDEO
		mov	bh,THAI_FONT
		jmp	decode_cmd_17		;set it

decode_cmd_16:	;
		;	Check set comm. refresh video mode command
		;
		lea	si,vdo_comm_parm
		call	scan_cmd_parm
		jc	decode_cmd_18		;parameter not found
		
		or	[kb_cmd_switch],KB_INT9_CHECK_CMD
		mov	kb_int9_check_select,ON

		mov	al,HANDLE_1
		mov	bl,THAI_VIDEO
		mov	bh,THAI_FONT
		jmp	decode_cmd_17		;set it

decode_cmd_17:	;
		;	Set int
		;
		mov	cx,VDO_HANDLE_CMD+VDO_MODE_CMD+VDO_FONT_CMD
		or	[vdo_cmd_switch],cx
		mov	vdo_handle_select,al
		mov	vdo_mode_select,bl
		mov	vdo_font_select,bh
		jmp	decode_cmd_18

decode_cmd_18:	;
		;	Check ignore config command
		;
		lea	si,ignore_cfg_parm
		call	scan_cmd_parm
		jc	decode_cmd_19		
		or	[sys_cmd_switch],IGNORE_CFG_CMD

decode_cmd_19:	;
		;	Check wait for config file command
		;
		lea	si,wait_cfg_parm
		call	scan_cmd_parm
		jc	decode_cmd_20		
		or	[sys_cmd_switch],WAIT_CFG_CMD

decode_cmd_20:	;
		;	Check enable zero scan code command
		;
		lea	si,kb_zscan_code_parm
		call	scan_cmd_parm
		jc	decode_cmd_21		;parameter not found

		or	[kb_cmd_switch],KB_ZERO_SCAN_CODE_CMD
		
decode_cmd_21:	;
		;	Check enable correct crt offset command
		;
		lea	si,vdo_correct_crt_parm
		call	scan_cmd_parm
		jc	decode_cmd_22		;parameter not found

		or	[vdo_cmd_switch],VDO_CORRECT_CRT
		
decode_cmd_22:	;
		;	Check set printer check blank mode command
		;
		lea	si,prt_check_blank_parm
		call	scan_cmd_parm
		jc	decode_cmd_23		;parameter not found

		call	get_numeric
		jc	decode_cmd_22a		;numeric value error

		;
		;	Allow only ON & OFF
		;
		cmp	ax,ON
		ja	decode_cmd_22a		;numeric value error
		
		or	[prt_cmd_switch],PRT_CHECK_BLANK_CMD
		mov	prt_check_blank_select,al
		jmp	decode_cmd_23

decode_cmd_22a:	;
		; 	mark prt check blank value error message
		;
		mov	al,PRT_CHECK_BLANK_ERR
		call	mark_error

decode_cmd_23:	;
		;	Check enable video debuging
		;
		lea	si,vdo_debuging_parm
		call	scan_cmd_parm
		jc	decode_cmd_24		;parameter not found

		or	[vdo_cmd_switch],VDO_DEBUGING
decode_cmd_24:	;
		;	Check enable mono PAL
		;
		lea	si,vdo_use_bw_parm
		call	scan_cmd_parm
		jc	decode_cmd_25		;parameter not found

		or	[vdo_cmd_switch],VDO_USE_BW

decode_cmd_25:	;
		;	Check set video set delay
		;
		lea	si,vdo_set_delay_parm
		call	scan_cmd_parm
		jc	decode_cmd_26		;parameter not found

		call	get_numeric
		jc	decode_cmd_26		;numeric value error skip

		;
		;	Allow only 0 - 8
		;
		cmp	ax,8
		ja	decode_cmd_26		;numeric value error skip
		
		or	[vdo_cmd_switch],VDO_SET_DELAY
		mov	vdo_set_delay_select,al
		jmp	decode_cmd_26

decode_cmd_26:	;
		;	Check turn off adapter check
		;
		lea	si,vdo_no_adp_check_parm
		call	scan_cmd_parm
		jc	decode_cmd_27		;parameter not found

		or	[vdo_cmd_switch],VDO_NO_ADP_CHECK

decode_cmd_27:	;
decode_cmd_x:	;
		pop	es
		pop	ds
		pop	di
		pop	si
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		ret

decode_cmd	endp

;==============================================================================
;
;	Process Option from config file & command line switch
;
;==============================================================================
process_option	proc	near
		push	ax
		push	bx
		push	cx
		push	dx
		push	si
		push	di
		push	ds
		push	es

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

process_option_1:
		test	[kb_cmd_switch],KB_LAYOUT_CMD
		jz	process_option_2
		call	process_kb_layout

process_option_2:
		test	[kb_cmd_switch],EXT_KB_BUF_CMD
		jz	process_option_3
		call	process_kb_buffer
process_option_3:
		test	[kb_cmd_switch],KB_INT9_CHECK_CMD
		jz	process_option_4
		call	process_kb_int9_check
process_option_4:
		test	[vdo_cmd_switch],VDO_HANDLE_CMD
		jz	process_option_5
		mov	al,vdo_handle_select
		mov	config_buffer.c_scb.s_start_handle,al
		
;*supoat after tsm v.1.10B allow /C to read tsm.cfg
		cmp	al,HANDLE_0
		je	process_option_5
		cmp	al,HANDLE_1
		je	process_option_5
		jmp	process_option_7

process_option_5:
		test	[vdo_cmd_switch],VDO_MODE_CMD
		jz	process_option_6
		mov	al,vdo_mode_select
		mov	config_buffer.c_vcb0.vcb_video_mode,al

process_option_6:
		test	[vdo_cmd_switch],VDO_FONT_CMD
		jz	process_option_7

		cmp	config_buffer.c_vcb0.vcb_video_mode,THAI_VIDEO
		je	process_option_7	;not change font in Thai mode
		mov	al,vdo_font_select
		mov	config_buffer.c_vcb0.vcb_font_mode,al

process_option_7:
		test	[sys_cmd_switch],VDO_PRT_SYNC_CMD
		jz	process_option_8
		mov	al,vdo_prt_sync_select
		mov	config_buffer.c_scb.s_vdo_prt_sync,al

process_option_8:
		test	[vdo_cmd_switch],VDO_CHECK_BLANK_CMD
		jz	process_option_9
		mov	al,vdo_check_blank_select
		mov	config_buffer.c_vcb0.vcb_check_blank,al

process_option_9:
		test	[vdo_cmd_switch],VDO_CHK_BLK_CNT_CMD
		jz	process_option_10
		mov	al,vdo_chk_blk_cnt_select
		mov	config_buffer.c_vcb0.vcb_chk_blk_cnt,al

process_option_10:
		test	[kb_cmd_switch],KB_ZERO_SCAN_CODE_CMD
		jz	process_option_11
		call	process_kb_zscan_code

process_option_11:
		;
		;	This option can be used only fist time TSM installed
		;	due to data segment
		;
		test	[vdo_cmd_switch],VDO_CORRECT_CRT
		jz	process_option_12
		call	process_correct_crt_start

process_option_12:
		test	[prt_cmd_switch],PRT_CHECK_BLANK_CMD
		jz	process_option_13
		mov	al,prt_check_blank_select
		mov	[config_buffer].c_pcb.p_sec_pos_adj,al

process_option_13:
		;
		;	This option can be used only fist time TSM installed
		;	due to data segment
		;
		test	[vdo_cmd_switch],VDO_DEBUGING
		jz	process_option_14
		call	process_video_debuging

process_option_14:
		;
		;	This option can be used only fist time TSM installed
		;	due to data segment
		;
		test	[vdo_cmd_switch],VDO_USE_BW
		jz	process_option_15
		call	process_video_use_bw

process_option_15:
		;
		;	This option can be used only fist time TSM installed
		;	due to data segment
		;
		test	[vdo_cmd_switch],VDO_SET_DELAY
		jz	process_option_16
		call	process_video_set_delay

process_option_16:
process_option_x:
		pop	es
		pop	ds
		pop	di
		pop	si
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		ret

process_option	endp

;==============================================================================
;
;	Process Set Control BLOCK
;
;==============================================================================
set_control_block	proc	near
		push	ax
		push	bx
		push	cx
		push	dx
		push	si
		push	di
		push	ds
		push	es

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		;
		;	Load all system control block
		;
		lea	si,config_buffer.c_scb
		call	process_set_scb

		lea	si,config_buffer.c_vcb0
		mov	dh,HANDLE_0
		call	process_set_vcb

;*supoat after tsm v.1.10B allow /C to read tsm.cfg
		cmp	config_buffer.c_scb.s_start_handle,HANDLE_1
		jne	set_control_block_1

		mov	cx,config_buffer.c_vcb0.vcb_mode_option
		or	cl,CONVERT_ATB
		or	ch,SPECHAR_ADJUST
		mov	config_buffer.c_vcb0.vcb_mode_option,cx
		
		mov	byte ptr config_buffer.c_vcb0.vcb_video_mode,THAI_VIDEO
		mov	byte ptr config_buffer.c_vcb0.vcb_font_mode,THAI_FONT
		mov	byte ptr config_buffer.c_vcb0.vcb_thai_attr,21h

;*supoat after tsm v.1.10C allow /C to make NULL char also pad blank
		mov	pad_blank_table,PAD_SPE

		lea	si,config_buffer.c_vcb0
		mov	dh,HANDLE_1
		call	process_set_vcb
;
;
set_control_block_1:
		lea	si,config_buffer.c_vcb3
		mov	dh,HANDLE_3
		call	process_set_vcb

		lea	si,config_buffer.c_kcb
		call	process_set_kcb

		lea	si,config_buffer.c_pcb
		call	process_set_pcb

		call	process_set_handle

		pop	es
		pop	ds
		pop	di
		pop	si
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		ret

set_control_block	endp

;==============================================================================
;
;	Process Special Option before INSTALL TSM
;
;==============================================================================
process_special_option	proc	near

		mov	ax,cs
		mov	ds,ax
		assume	ds:code

		test	[sys_cmd_switch],DEACT_TSM_CMD
		jz	process_special_option_1

		;
		;	Deactivate TSM
		;
		call	process_deactivate
		jmp	terminate_process

process_special_option_1:

		test	[sys_cmd_switch],HELP_DISP_CMD
		jz	process_special_option_2

		;
		;	Display Help message
		;
		lea	dx,version_msg		;Dispaly version + copyright
		call	display_msg

		lea	dx,help_msg
		call	display_msg
		jmp	terminate_process
		
process_special_option_2:

		test	[vdo_cmd_switch],VDO_TYPE_CMD
		jz	process_special_option_3
		call	process_set_video_type
		jmp	process_special_option_x

process_special_option_3:
		test	[vdo_cmd_switch],VDO_NO_ADP_CHECK
		jz	process_special_option_4

		mov	disable_adp_check,ON
		mov	ah,video_enable		;device code
		call	get_device_code
		mov	vdo_type_select,al
		call	process_set_video_type
process_special_option_4:
process_special_option_x:
		ret

process_special_option	endp

;-------------------- I N I T I A L I Z E  ------------------------------
;
;	INSTALL TSM.
;	OR IF TSM WAS INSTALL PREVIOUSLY, THEN 
;		- DEINSTALL IF THE DEACTIVATION SWITCH WAS SPECIFIED THROUGH 
;		  THE COMMAND TAIL.
;		- Make a switch to desired thai KB layout if specified in
;		  command tail.
;------------------------------------------------------------------------
initialize	proc	near
		
		mov	ax,ds
		mov	cs:psp_segment,ax
		mov	es,ax
		mov	ax,es:[ENVIRONMENT_SEG]
		mov	cs:env_segment,ax
		call	get_env_size
		call	get_TSM_path

		mov	ax,cs
		mov	ds,ax
		mov	es,ax
		assume	cs:code, ds:code

		mov	ah,SET_BREAK_KEY
		mov	al,0			;get current state
		int	DOS
		mov	break_state,dl		;save

		mov	ah,SET_BREAK_KEY
		mov	al,1			;set current state
		mov	dl,0			;set current state off
		int	DOS

		call	check_DOS_version
		jnc	init_1			

		lea	dx,DOS_ver_msg
		call	display_msg
		jmp	terminate_process	;Exit if DOS verison error

init_1:		;
		;	Check TSM installed state	
		;
		call	check_TSM_install	;Check if TSM installed yet
		jc	init_2			
		jmp	init_new_entry		;Not install,then go install

init_2:		;
		;	Save TSM version id.
		;
		mov	save_previous_TSM_version,bx

init_3:		;
		;	Check config & command line options
		;
		call	decode_cmd		;Get command switch option
		call	read_control_block	;Get default system option
		call	decode_config		;Get config. file option
		call	process_special_option	;Do special options
		call	process_option		;Do normal optons

		;
		;	Check TSM version
		;
		cmp	save_previous_TSM_version,VERSION_ID
		je	init_4			;Go on if same version

		lea	dx,TSM_ver_msg
		call	display_msg
		jmp	terminate_process	;Exit if TSM verison error

init_4:		;
		call	set_control_block	;Set control block to system

		;
		;	Display Message before exit
		;
		call	display_version_msg

terminate_process:
		;
		;	Recall  break state
		;
		mov	ah,SET_BREAK_KEY
		mov	al,1			;set current state
		mov	dl,break_state
		int	DOS

		;
		;	Terminate Process
		;
		mov	ah,TERMINATE
		mov	al,0			;Return Error code none
		int	DOS

init_new_entry:	;============================================================
		;
		;	**** INSTALL TSM HERE ****
		;
		call	check_IBM_machine
		call	check_video_type
		jnc	init_new_entry_1

		call	display_device_msg
		jmp	terminate_process	;Exit if device  error

init_new_entry_1:
		mov	select_video_type,ch	;Save video type
		mov	select_monitor_type,cl
		mov	make_installation,TRUE

		call	decode_cmd		;Get command switch option
		call	read_control_block	;Get default system option
		call	decode_config		;Get config. file option
		call	process_special_option	;Do special options

		mov	ch,select_video_type
		mov	cl,select_monitor_type
		call	set_video_type
		jnc	init_new_entry_2

		call	display_device_msg
		jmp	terminate_process	;Exit if device error

init_new_entry_2:
		call	install_TSM		;Set interupts
		call	process_option		;Do normal optons
		call	set_control_block	;Set control block to system

		;
		;	Display Message before stay resident
		;
		call	display_version_msg
		jmp	terminate_resident

initialize	endp
last_code_addr	label	byte			;use to find file size
code		ends
		end	initialize











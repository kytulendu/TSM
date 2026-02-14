IFDEF LIST_TSMINC
.LIST
ELSE
.XLIST
ENDIF
page
;==============================================================================
;
;	ASCII Character Set Equates.
;
;==============================================================================

NUL			equ	000h	;Null
BEL			equ	007h	;Bell 
BS			equ	008h	;Back space
HT			equ	009h	;Horizontal tab
LF			equ	00Ah	;Line feed
VT			equ	00Bh	;Vertical tab
FF			equ	00Ch	;Form feed
CR			equ	00Dh	;Carriage return
SO			equ	00Eh	;Shift out
SI_MODE			equ	00Fh	;Shift in
DC1			equ	011h	;Device control 1
DC2			equ	012h	;Device control 2
DC3			equ	013h	;Device control 3
DC4			equ	014h	;Device control 4
CAN			equ	018h	;Cancel
EM			equ	019h
EOF			equ	01Ah	;End of file
_ESC			equ	01Bh	;Escape
US			equ	01Fh
SPACE			equ	020h	;Space bar
DEL			equ	07Fh	;Delete

TAB			equ	009h	;Horizontal tab
BLANK			equ	020h	;Blank 

FALSE			equ	0
TRUE			equ	not FALSE

OFF			equ	0
ON			equ	1
ON_OFF_MASK		equ	00000001b

TURN_ON			equ	1
TURN_OFF		equ	0

YES			equ	1
NO			equ	0

page
;==============================================================================
;
;	DOS interrupts
;
;==============================================================================

DOS			equ	21h  	;DOS interrupt
TERM_RES		equ	27h  	;Terminate but stay resident
MULTIPLEXER_INT		equ	2fh  	;Multiplexer interrupt

;==============================================================================
;
;	DOS (INT 21h) function calls
;
;==============================================================================

PRINT_STRING		equ	09h	;Print string
SET_VECTOR		equ	25h	;Set interrupt vector
GET_DOS_VER		equ	30h	;Get DOS version number
KEEP_PROCESS		equ	31h	;Terminate and remain resident
SET_BREAK_KEY		equ	33h	;Control-Break check
GET_VECTOR		equ	35h	;Get interrupt vector
OPEN_FILE		equ	3Dh	;Open file handle
CLOSE_FILE		equ	3Eh	;Close file handle
READ_FILE		equ	3Fh	;Read file handle
MEM_DEALLOC		equ	49h	;Free alocated memory
SET_MEMBLOCK		equ	4Ah	;Modify Allocated Memory Blocks
LOAD_EXEC		equ	4Bh	;Load or Execute a program	
TERMINATE		equ	4Ch	;Terminate process

;==============================================================================
;
;	BIOS interrupts
;
;==============================================================================

PRTSC_INT		equ	05h	;Print screen 
TIMER_INT		equ	08h	;Timer    
KB_INT			equ	09h	;Keyboard 
VIDEO_INT		equ	10h	;Video    
KB_IO			equ	16h	;Keyboard 
PRINTER_INT		equ	17h	;Printer  

subttl		TSM's Main functions Declaration 
page
;==============================================================================
;
;	TSM'S Constant
;
;==============================================================================

VERSION_ID		equ	134h	  ;TSM version number 1.30D
_TSM_MUX_NUM		equ	0E7h	  ;TSM multiplexer number
_TSM_MUX_NUM2		equ	0E8h	  ;TSM second multiplexer number
INSTALLED		equ	0FFh

;============================================================================
;
;	Error codes returned by TSM_ENTRY
;
;============================================================================

ERR_NONE		equ	0	;function complete
ERR_BAD_PARM		equ	1	;invalid parameter
ERR_BAD_HANDLE		equ	2	;handle not available
ERR_BAD_FUNC		equ	3	;function not available
ERR_DEACT_FAIL		equ	5	;unable to deactivate
ERR_MEM_DEALLC		equ	6	;memory deallocation error
ERR_PRN_DRV_STA		equ	7	;printer driver not installed

;==============================================================================
;
;	TSM'S Assigned Sub-channel
;
;==============================================================================

_SYS_CHANNEL_NUM	equ	0	;Channel number of system functions
_TVM_CHANNEL_NUM	equ	1	;Channel number of Thai video mgr.
_TKM_CHANNEL_NUM	equ	2	;Channel number of Thai kb mgr.
_TPM_CHANNEL_NUM	equ	3	;Channel number of Thai printer mgr.
_TLM_CHANNEL_NUM	equ	4	;Channel number of Thai library mgr.
_TOS_CHANNEL_NUM	equ	5	;Channel number of TOS mgr.

page
;=============================================================================
;
;	SYS Channel's Main functions
;
;==============================================================================

_S_GET_INSTALLED_STATE	equ	0
_S_DEACTIVATE		equ	1
_S_SYSTEM_SCB		equ	2

;==============================================================================
;
;	SYS :- System Control Block's Sub-functions
;
_GET_SYSTEM_SCB		equ	0	;Get system control block
_SET_SYSTEM_SCB		equ	1	;Set system control block

;==============================================================================
;
;	TVM Channel's Main functions
;
;==============================================================================

_V_GET_INSTALLED_STATE	equ	0	;Get Thai video mgr installed state.
_V_VIDEO_HANDLE		equ	1	;Control active video handle
_V_VIDEO_VCB		equ	2	;Control video VCB
_V_MODE			equ	3	;Control video mode
_V_CG_FONT		equ	4	;Control current video CG font.
_V_CHECK_BLANK		equ	5	;Control check blank mode.
_V_DISPLAY_STATUS	equ	6	;Display on-line status.
_V_WINDOW_SUPPORT	equ	7	;Window support routines.
_V_DEBUG_SUPPORT	equ	8	;Debuging support routines.

;==============================================================================
;
;	TKM Channel's Main functions
;
;==============================================================================

_K_GET_INSTALLED_STATE	equ	0
_K_THAI_STATUS		equ	1
_K_INPUT_MODE_LOCK	equ	2
_K_RESERVED_KEY_CALL	equ	3
_K_SOUND_TONE		equ	4
_K_SET_KEYPAD_MODE	equ	5
_K_SET_THAI_KB_MAPPINGS	equ	6
_K_KB_HOT_KEYS		equ	7
_K_KB_FEATURES		equ	8
_K_EXTENDED_BUFFER	equ	9
_K_TSM_MENU		equ	0Ah
_K_GET_SET_KCB		equ	0bh

page
;==============================================================================
;
;	TPM Channel's Main functions
;
;==============================================================================

_P_GET_INSTALLED_STATE	equ	0
_P_INSTALL_TPD		equ	1
_P_DEACT_TPD		equ	2
_P_GET_ORG_VECTOR	equ	3
_P_TBL_PRINTING_MODE	equ	4
_P_PCB			equ	5
_P_DPCB			equ	6
_P_BYPASS_MODE		equ	7
_P_A0_EXPANSION_MODE	equ	8
_P_DEF_TAB_SETTINGS	equ	9
_P_SET_INIT_STR		equ	10

subttl		TVM's Sub-function Declaration
page
;==============================================================================
;
;	TVM :- Video Handle's Sub-functions
;
_GET_VIDEO_HANDLE	equ	0	;Get video handle
_SET_VIDEO_HANDLE	equ	1	;Set video handle

;==============================================================================
;
;	TVM :- Video Control Block's Sub-functions
;
_GET_VIDEO_VCB		equ	0	;Get video control block
_SET_VIDEO_VCB		equ	1	;Set video control block
_GET_VIDEO_RVCB		equ	2	;Get real video control block

;==============================================================================
;
;	TVM :- Video Mode's Sub-functions
;
_GET_VIDEO_MODE		equ	0	;Get video mode
_SET_VIDEO_MODE		equ	1	;Set video mode
_TOGGLE_VIDEO_MODE	equ	2	;Toggle video mode
_GET_VIDEO_LOCK_MODE	equ	3	;Get video locking mode status
_SET_VIDEO_LOCK_MODE	equ	4	;Set vidoe locking mode

;==============================================================================
;
;	TVM :- Video Check-Blank mode's Sub-functions
;
_GET_CHECK_BLANK_MODE	equ	0	;Get check-blank mode status
_SET_CHECK_BLANK_MODE	equ	1	;Get check-blank mode status
_TOGGLE_CHECK_BLANK_MODE=	2	;Toggle check-blank mode status

;==============================================================================
;
;	TVM :- Video font mode's Sub-functions
;
_GET_FONT_MODE		equ	0	;Get video font mode
_SET_FONT_MODE		equ	1	;Set video font mode
_TOGGLE_FONT_MODE	equ	2	;Toggle video font mode
_GET_FONT_LOCK_MODE	equ	3	;Get video font locking mode status
_SET_FONT_LOCK_MODE	equ	4	;Get video font locking mode
_DOWNLOAD_FONT		equ	5	;Download video font 

;==============================================================================
;
;	TVM :- Video display status's Sub-functions
;
_SET_STATUS_KEY		equ	0	;Set status key attribute
_ENABLE_STATUS_KEY	equ	1	;Enable display status
_DISABLE_STATUS_KEY	equ	2	;Disable display status

;==============================================================================
;
;	TVM :- Video Debuging support's Sub-functions
;
_TOGGLE_SCREEN		equ	0 	;Toggle current screen
_SAVE_SCREEN		equ	1	;Save current screen
_RESTORE_SCREEN		equ	2	;Restore current screen


subttl		TKM's Constant Declaration
page
;==============================================================================
;
;	TKM constant declaration
;
;==============================================================================

EXT_BUF_SZ		equ	128	 ;Extended keyboard buffer size
DOS_BUF_SZ		equ	16	 ;DOS keyboard buffer size.
MAX_KB_LAYOUT_NUM	equ	2	 ;# KB LAYOUTS CHOOSABLE.

;==============================================================================
;
;	Interrupt 16h functions
;
;==============================================================================

KB_READ			equ	0
KEYSTROKE_STATUS	equ	1
SHIFT_STATUS		equ	2
SET_TYPEMATIC_RATE	equ	3
KB_WRITE		equ	5
EXT_KB_READ		equ	10h
EXT_KEYSTROKE_STATUS	equ	11h
EXT_SHIFT_STATUS	equ	12h
EMV3_KB_BUSY		equ	'R'		;Set busy flag for Emulation
						; program version 3.00
STATUS_FUNC		equ	'S'		;* New interrupt 16h function
						;  return keyboard status
;==============================================================================
;
;	ENABLED_KB_FEATURES BIT MAP
;
RESERVED_KEY_CALL_ENABLE	equ	0001h
GRAPHIC_KEYPAD_ENABLE		equ	0002h
THAI_NUMERIC_KEYPAD_ENABLE	equ	0004h
KB_CLICK_ENABLE			equ	0008h
EXT_BUF_ENABLE			equ	0010h
TSM_MENU_ENABLE			equ	0020h
ZERO_SCAN_CODE_ENABLE		equ	0040h

;==============================================================================
;
;	ENABLED_HOT_KEYS WORD's BIT MAP
;
FONT_KEY_ENABLE			equ	0001h
REFRESH_KEY_ENABLE		equ	0002h
CHECK_BLANK_KEY_ENABLE		equ	0004h
KEYPAD_KEY_ENABLE		equ	0008h
VIDEO_MODE_KEY_ENABLE		equ	0010h
RESERVED_KEY_ENABLE		equ	0020h
TSM_MENU_KEY_ENABLE		equ	0040h

;==============================================================================
;
;	ENABLED_SELECT_THAI_KEYS BYTE's BIT MAP
;
ENABLE_ALT_KEY			equ	0001h
ENABLE_SCROLL_LOCK_KEY		equ	0002h
ENABLE_ALT_SPACE_KEY		equ	0004h
ENABLE_SPEC_SELECT_THAI_KEY	equ	0008h

;==============================================================================
;
;	TKM EXTENDED BUFFER's SUBFUNCTIONS
;
_DISABLE_EXT_BUF		equ	0
_ENABLE_EXT_BUF			equ	1

;==============================================================================
;
;	TKM GET/SET KCB's SUBFUNCTIONS
;
_GET_KCB			equ	0
_SET_KCB			equ	1


;==============================================================================
;
;	TPM'S Constant
;
;==============================================================================
MAX_PRN_NUM	equ	2
MIN_TSM_PRN_ID	equ	201h


;===========================================================================
;
;	Extra functions of TSM printer drivers
;	(Through normal entry point of int 17h)
;
;===========================================================================
CHK_STATUS_FUNC	equ	2
ID_FUNC		equ	'I'
GET_VECTOR_FUNC	equ	'g'
BYPASS_FUNC	equ	'B'
CHK_BLANK_FUNC	equ	80H
EXT_ID_FUNC	equ	81H
VERSION_ID_FUNC	equ	82h

;===========================================================================
;
;	Extra functions of TSM printer drivers
;	(Through private entry point of driver)
;
;===========================================================================
P_DEACT_FUNC		equ	0
P_BYPASS_FUNC		equ	1
P_TBL_PRN_FUNC		equ	2
P_A0_EXP_FUNC		equ	3
P_RESET_HT_FUNC		equ	4
P_INIT_FROM_PCB_FUNC	equ	5
P_INIT_DPCB_FUNC	equ	6
P_SET_INIT_STR_FUNC	equ	7
P_DEF_LINE_SPC_FUNC	equ	8

subttl		Stack Structure Definition
page
;============================================================================
;
;	The stack frame defines the locations of the parameters on the stack
;
;============================================================================
stack_frame_1	struc			;map stack to all 16 bits register
p_bp		dw	?
p_dx		dw	?
p_cx		dw	?
p_bx		dw	?
p_ax		dw	?
p_ds		dw	?
p_si		dw	?
p_di		dw	?
p_es		dw	?
p_ip		dw	?
p_cs		dw	?
p_flags 	dw	?
stack_frame_1	ends

stack_frame_2	struc			;map stack to all 8 bits register
		dw	?
p_dl		db	?
p_dh		db	?
p_cl		db	?
p_ch		db	?
p_bl		db	?
p_bh		db	?
p_al		db	?
p_ah		db	?
stack_frame_2	ends

;============================================================================
;
;	Structure for Video Control Blocks (VCB)
;
;============================================================================
vcb_def		struc
vcb_ccrt_mode	db	0		;Current BIOS CRT mode
vcb_ecrt_mode	db	0		;Enable CRT mode
vcb_mode_option	dw	0		;Mode option
vcb_video_mode	db	0		;Current video mode (Normal & Thai)
vcb_font_mode	db	0		;Current font mode  (English& Thai)
vcb_video_lock	db	0		;Video locking status (Lock & Unlock)
vcb_font_lock	db 	0		;Font locking status  (Lock & Unlock)
vcb_check_blank	db	0		;Check blank mode status (On & Off)
vcb_chk_blk_cnt	db	0		;Check blank character count  
vcb_chk_spe_cnt	db	0		;Check special character count
vcb_chk_spe_ptr	dd	0		;Check special character pointer
vcb_chk_atb_cnt	db	0		;Check attribute count
vcb_chk_atb_ptr	dd	0		;Check attribute pointer
vcb_chk_dbc_cnt	db	0		;Check define blank character count
vcb_chk_dbc_ptr	dd	0		;Check define blank character pointer
vcb_vc1_seg	dw	0		;Virtual screen 1 segment
vcb_vc2_seg	dw	0		;Virtual screen 2 segment
vcb_vc3_seg	dw	0		;Virtual screen 3 segment
vcb_disp_status	db	0		;Display status enable
vcb_thai_posn	dw	0		;Thai key display position
vcb_numl_posn	dw	0		;Num lock key display position
vcb_scrl_posn	dw	0		;Scroll lock key display position
vcb_capl_posn	dw	0		;Caps lock key display position
vcb_inst_posn	dw	0		;Insert key display position
vcb_time_posn	dw	0		;Timer key display position
vcb_thai_attr	db	0		;Thai key display attribute
vcb_numl_attr	db	0		;Num lock key display attribute
vcb_scrl_attr	db	0		;Scroll lock key display attribute
vcb_capl_attr	db	0		;Caps lock key display attribute
vcb_inst_attr	db	0		;Insert key display attribute
vcb_time_attr	db	0		;Timer key display attribute
		db	22 dup(0)	;Reserve byte
vcb_def		ends

VCB_LEN 	=	TYPE vcb_def


_UNLOCK				equ	0
_NORMAL_KEYPAD_MODE		equ	0
LEFT_KEY			equ	42		; SCAN CODE FOR LEFT SHIFT
RIGHT_KEY			equ	54		; SCAN CODE FOR RIGHT SHIFT
KEYPAD_INS_KEY			equ	52H		;INS/0 KEY
KEYPAD_END_KEY			equ	4FH		;END/1 KEY
KEYPAD_PGDN_KEY			equ	51H		;PGDN/3 KEY
KEYPAD_LEFT_KEY			equ	4BH		;LEFT/4 KEY
KEYPAD_HOME_KEY			equ	47H		;HOME/7 KEY

;============================================================================
;
;	Structure for Keyboard Control Blocks (KCB)
;
;============================================================================
kcb_def				struc
k_thai_mode			db	FALSE			; Current KB input mode : ENG
k_kb_lock_mode			db	_UNLOCK			; lock status of kb input mode
k_keypad_mode			db	_NORMAL_KEYPAD_MODE	; Current keypad mode
k_enabled_kb_features		dw	001EH			; kb features enabled word
								;  reserved key call disabled
								;  graphic keypad enabled
								;  thai numeric keypad enabled
								;  kb click enabled.
								;  extended keyboard enabled.
								;  TSM menu disabled.
k_enabled_hot_keys		dw	0ffffh			;  kb hot keys enable word
								;   all hot keys enabled
k_video_CG_font_key		db	LEFT_KEY		;Next video CG font
k_toggle_refresh_mode_key	db	RIGHT_KEY		;Toggle between normal & 
								;thai refresh modes
k_check_blank_mode_key		db	KEYPAD_INS_KEY		;toggle check blank mode
k_keypad_mode_key		db	KEYPAD_LEFT_KEY		;toggle spec. keypad input mode.
k_toggle_video_mode_key		db	KEYPAD_END_KEY		;toggle between normal & 
								;current video modes.
k_reserved_key			db	KEYPAD_PGDN_KEY		;Reserved hot key
k_TSM_menu_key			db	KEYPAD_HOME_KEY		;TSM menu hot key.
k_reserved_key_call_addr	dd	?			; Store reserved key call addr here.
k_TSM_menu_call_addr		dd	?			; Store TSM menu call addr here.
k_current_kb_convert_tbl_no	db	0
k_current_kb_convert_tbl	dw	?			; addr of table to
								; be used for assigning THAI ASCII
								; code to scan codes.
k_kb_layout_table		dw	?			; 3-entry table containing
				dw	?			;  addr of kb code convert tables
				dw	?
k_click_duration		dw	40			;duration value for KB click
k_click_tone			dw	400			;tone value for KB click.
k_ext_buffer_size		dw	EXT_BUF_SZ		;
k_ext_buffer_head		dw	?
k_ext_buffer_tail		dw	?
k_ext_buffer_start		dw	?
k_ext_buffer_end		dw	?
k_ext_buffer_cnt		dw	0
k_enabled_select_thai_keys	db	ENABLE_ALT_KEY		;enable byte for various select-thai keys
k_spec_select_thai_key		dw	?			;value of special select-thai key
k_reserved			db	14 dup (0)
kcb_def				ends

KCB_LEN		=	TYPE kcb_def

;============================================================================
;
;	Structure for Printer Control Blocks (PCB)
;
;============================================================================
pcb_def		struc
p_drv_id	dw	?		;Printer driver id #
p_drv_type	dw	?		;Printer driver type
p_prn_num	dw	?		;Printer number
p_org_int17	dd	?		;Original int 17h vector
p_old_int17	dd	?		;Old int 17h vector
p_tpd_entry	dd	?		;Thai printer driver entry point
p_priv_entry	dd	?		;Thai printer driver private entry point
p_cut_sheet	db	?		;Cut sheet
p_orientation	db	?		;Page Orientation
p_paper_len	dw	?		;Paper length
p_paper_sz	db	?		;Paper size
p_bot_marg	db	?		;Bottom margin
p_left_marg	db	?		;Left margin
p_right_marg	db	?		;Right margin
p_line_spc	db	?		;Line spacing
p_int_line_spc	db	?		;Intra-line spacing
p_font		db	?		;Font.
p_chr_tbl	db	?		;Character table
p_intl_chr_set	db	?		;International character set
p_style		dw	?		;Print style
p_color		db	?		;Color
p_chr_style	db	?		;Character style
p_just		db	?		;Justification
p_tbl_prn	db	?		;Table printing mode
p_bypass	db	?		;Bypass mode
p_pos_adj	db	?		;Position adjustment status
p_sec_pos_adj	db	?		;Secondary positional adjustment status
p_a0_exp	db	?		;A0-expansion mode
p_check_blank	db	?		;Check blank mode status
p_chk_blk_cnt	db	?		;Check blank count
p_chk_spe_ptr	dd	?		;Ptr to special char check table
p_mask_spc_tbl	db	?		;Special char check mask byte
p_status_check	db	?		;Status pre-checking flag
p_one_pass	db	?		;One pass printing flag
p_resrv1	db	?		;Reserved 1
p_resrv2	db	?		;Reserved 2
p_resrv3	db	?		;Reserved 3
p_resrv4	db	?		;Reserved 4
p_resrv5	db	?		;Reserved 5
p_resrv6	db	?		;Reserved 6
p_resrv7	db	?		;Reserved 7
p_resrv8	db	?		;Reserved 8
p_resrv9	db	?		;Reserved 9
p_resrv10	db	?		;Reserved 10
p_resrv11	db	?		;Reserved 11
p_resrv12	db	?		;Reserved 12
p_resrv13	db	?		;Reserved 13
p_resrv14	db	?		;Reserved 14
p_resrv15	db	?		;Reserved 15
p_avail1	dw	?		;Available 1
p_avail2	dw	?		;Available 2
p_dlfont	db	?		;Download font status
p_cg_code	db	?		;Thai CG code
p_resrv_ext	db	2 dup(?)	;Reserved extened
pcb_def		ends

PCB_LEN 	=	TYPE pcb_def


;============================================================================
;
;	Structure for System Control Block (SCB)
;
;============================================================================
scb_def			struc
s_start_handle		db	?	;Start video handle
s_vdo_prt_sync		db	?	;Vido & Printer adjustment synch.
s_auto_load_prt		db	?	;Auto loading printer driver flag
scb_def			ends

SCB_LEN 	=	TYPE scb_def

;============================================================================
;
;	Structure for TSM Configuration files
;
;============================================================================
cfg_def			struc
c_release		dw	?		;Config. file release
c_prt_name		db	13 dup (?)	;System printer name
c_scb			db	SCB_LEN dup(?)
c_vcb0			db	VCB_LEN dup(?)
c_vcb3			db	VCB_LEN dup(?)
c_kcb			db	KCB_LEN dup(?)
c_pcb			db	PCB_LEN dup(?)
cfg_def			ends

CFG_LEN		=	TYPE cfg_def

;==============================================================================
;
;	Thai display sequence check table
;
; Structure of byte
; -----------------				    1	  2	3     4
;                                                òñññññùñññññùñññññùñññññô
;                                                ï —   ï  Ë  ï  Ì  ï  Ï  ï
;                                                ï ‘ ÿ ï  È  ï     ï     ï
;                                                ï ’ Ÿ ï  Í  ï     ï     ï
;                                                ï ÷ ⁄ ï  Î  ï     ï     ï
;                                                ï ◊ Á ï     ï     ï     ï
;                                                ï     ï     ï     ï     ï
; òññññññññññññññññññññññùñññññùñññññùñññññùñññññóñññññóñññññóñññññóñññññû
; ï 1. °..Œ              ï  0  ï  0  ï  0  ï  0  ï  1  ï  1  ï  1  ï  1  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï 2. Æ Ø ∞             ï  0  ï  0  ï  0  ï  0  ï  1? ï  1  ï  1  ï  1  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï 3. ‡ · „ ‚ ‰ ” – œ   ï  0  ï  0  ï  0  ï  0  ï  0  ï  0  ï  0  ï  0  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï 4. ENGLISH ƒ ∆       ï  0  ï  0  ï  0  ï  0  ï  0  ï  0  ï  0  ï  0  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï 5. ÿ                 ï  1  ï  0  ï  0  ï  0  ï  0  ï  1  ï  1  ï  1  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï 6. Ÿ                 ï  1  ï  0  ï  0  ï  0  ï  0  ï  1  ï  0  ï  0  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï 7. ⁄ Á               ï  1  ï  0  ï  0  ï  0  ï  0  ï  0  ï  0  ï  0  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï 8. ‘                 ï  1  ï  0  ï  0  ï  0  ï  0  ï  1  ï  0  ï  1  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï 9. — ’ ÷ ◊           ï  1  ï  0  ï  0  ï  0  ï  0  ï  1  ï  0  ï  0  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï10. Ë È Í Î           ï  0  ï  1  ï  0  ï  0  ï  0  ï  0  ï  0  ï  0  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï11. Ì                 ï  0  ï  0  ï  1  ï  0  ï  0  ï  0  ï  0  ï  0  ï
; úññññññññññññññññññññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññóñññññû
; ï12. Ï                 ï  0  ï  0  ï  0  ï  1  ï  0  ï  0  ï  0  ï  0  ï
; öññññññññññññññññññññññüñññññüñññññüñññññüñññññüñññññüñññññüñññññüñññññõ
;
;==============================================================================

SEQ_G01			=	00001111b	; 1. °..Œ       
SEQ_G02			=	SEQ_G01		; 2. Æ Ø ∞      
SEQ_G03			=	00000000b	; 3. ‡ · „ ‚ ‰ ” – œ
SEQ_G04			=	00000000b	; 4. ENGLISH ƒ ∆
SEQ_G05			=	10000111b	; 5. ÿ          
SEQ_G06			=	10000100b	; 6. Ÿ          
SEQ_G07			=	10000000b	; 7. ⁄ Á        
SEQ_G08			=	10000101b	; 8. ‘          
SEQ_G09			=	10000100b	; 9. — ’ ÷ ◊    
SEQ_G10			=	01000000b	;10. Ë È Í Î    
SEQ_G11			=	00100000b	;11. Ì          
SEQ_G12			=	00010000b	;12. Ï          

CHAR_T01		=	10000000b
CHAR_T02		=	01000000b
CHAR_T03		=	00100000b
CHAR_T04		=	00010000b

ALLOW_COMBINE_T01	=	00001000b
ALLOW_COMBINE_T02	=	00000100b
ALLOW_COMBINE_T03	=	00000010b
ALLOW_COMBINE_T04	=	00000001b
ALLOW_COMBINE_ALL	=	00001111b

;==============================================================================
;
;	Thai Refresh Mode control constant
;
;==============================================================================

; Video display Thai attribute information
ATTR_0			=	00000001b	; — ‘ ’ ÷ ◊ 
ATTR_1			=	00000010b	; Á
ATTR_2			=	00000100b	; Ì
ATTR_3			=	00001000b	; Ë È Í Î 
ATTR_4			=	00010000b	; Ï
ATTR_5			=	00100000b	; ÿ Ÿ ⁄
ATTR_6			=	01000000b	;extend top
ATTR_7			=	10000000b	;enchange write

; Default value in Video display attribute table (video_disp_table)
DISP_NORM		=	00000000b	;normal char
DISP_G0			=	ATTR_7+ATTR_0	;enchange write + — ‘ ’ ÷ ◊ 
DISP_G1			=	ATTR_7+ATTR_1	;enchange write + Á
DISP_G2			=	ATTR_7+ATTR_2	;enchange write + Ì
DISP_G3			=	ATTR_7+ATTR_3	;enchange write + Ë È Í Î 
DISP_G4			=	ATTR_7+ATTR_4	;enchange write + Ï
DISP_G5			=	ATTR_7+ATTR_5	;enchange write + ÿ Ÿ ⁄
DISP_EXT		=	ATTR_7+ATTR_6	;enchange write + extend top
DISP_ENH		=	ATTR_7		;enchange write

; Mask attribute for check adjust column
MASK_SPE		=	00000001b	;Mask special character	
MASK_ATB		=	00000010b	;Mask special attribute
MASK_DBC		=	00000100b	;Mask define blank character	

; Default Mask vaule in Pad blank table (pad_blank_table)
PAD_NORM		=	NUL
PAD_DBC			=	(MASK_DBC SHL 4)+MASK_DBC
PAD_SPE			=	(MASK_SPE SHL 4)+MASK_SPE
PAD_XBS			=	PAD_DBC+PAD_SPE

; Column display attribute information use in write thai refresh
HAS_TOP			=	00000001b	;Ë È Í Î Ï Ì
HAS_UP			=	00000010b	;— ‘ ’ ÷ ◊ Á
HAS_BOTTOM		=	00000100b	;ÿ Ÿ ⁄
HAS_UM			=	00001000b	;SALA UM
HAS_COMBINE		=	00010000b	;COMBINE
CAN_COMBINE		=	00100000b	;CAN HAS COMBINE

; Row update table information (row_update_table)
HAS_THAI		=	00000001b	;Thai status 
HAS_NUM			=	00000010b	;Num lock status
HAS_SCROLL		=	00000100b	;Scroll lock status
HAS_CAPS		=	00001000b	;Caps lock status
HAS_INSERT		=	00010000b	;Insert status
HAS_TIMER		=	00100000b	;Timer status
HAS_CURSOR		=	01000000b

; Refresh status flag (refresh_flag)
UPDATE_SCREEN		=	00000001b
UPDATE_STATUS		=	00000010b
UPDATE_CURSOR		=	00000100b
DISABLE_SCREEN		=	00001000b
DISABLE_STATUS		=	00010000b
DISABLE_CURSOR		=	00100000b
SWAP_SCREEN		=	01000000b
REFRESH_WORKING		=	10000000b

; Refresh status flag 2 (refresh_flag2)
REDRAW_SCREEN		=	00000001b
UPDATE_SELECT_ROW	=	00000010b
UPDATE_REQUEST_ROW	=	00000100b
PREIOD_SCREEN		=	00100000b
PREIOD_STATUS		=	01000000b
PREIOD_CURSOR		=	10000000b

; Select row update table information (select_row_upadte_table)
NEED_UPDATE		=	00000001b

; Display status flag
THAI_STATUS		=	00000001b	;Thai status on
NUM_STATUS		=	00000010b	;Num lock status on
SCROLL_STATUS		=	00000100b	;Scroll lock status on
CAPS_STATUS		=	00001000b	;Caps lock status on
INSERT_STATUS		=	00010000b	;Insert status on
TIMER_STATUS		=	00100000b	;Timer status on

;
; Cursor status	flag
;
; CURSOR_INPAGE   - when cursor position in 80 x 25
; CURSOR_VISIBLE  - set ctype function force this bit on & off.
; CURSOR_SET      - cursor is still on screen and save old cursor position is valid.
; CURSOR_CLEAR    - (NOT CURSOR_SET) no cursor is on screen but it will appear
;                   on a proper time and save old cursor position is now invalid.
;                   so we must recalulate it's position again.
;                   normally cursor is cleared when recall cursor
; CURSOR_UPDATE   - while in find cursor position operation
;

CURSOR_INPAGE		=	00000001b
CURSOR_VISIBLE		=	00000010b
CURSOR_SET		=	00000100b
CURSOR_CLEAR		=	NOT CURSOR_SET
CURSOR_UPDATE		=	00001000b

; video_description byte 1
SUPPORT_DL_FONT		=	00000001b	;support down load font

; video driver
TGA_ENABLE		=	00000001b	;allow tga 
MCGA_ENABLE		=	00000010b	;allow mcga
VGA_ENABLE		=	00000100b	;allow vga 
EGA_ENABLE		=	00001000b	;allow ega 
;;EGAP_ENABLE		=	00010000b	;allow ega plus no longer
TGAP_ENABLE		=	00100000b	;allow tga plus
LCD_ENABLE		=	01000000b	;allow vga lcd
IRC_ENABLE		=	10000000b	;allow vga irc

; pad_blank_flag
BLANK_COUNT_PAD		=	00000001b	;precess pad blank count
SPECIAL_CHAR_PAD	=	00000010b	;precess pad special char
CHANGE_ATTR_PAD		=	00000100b	;precess pad change attr.


;==============================================================================
;
;	TSM control operation constant
;
;==============================================================================
; video handle
HANDLE_0		=	0		;0 - Normal & Refresh mode 0
HANDLE_1		=	1		;1 - Normal & Refresh mode 1
HANDLE_2		=	2		;2 - Thai  8 lines mode
HANDLE_3		=	3		;3 - Thai 25 lines mode
HANDLE_4		=	4		;4 - Thai graphic mode
HANDLE_5		=	5		;5 - Hercules graphic mode 0
HANDLE_6		=	6		;6 - Hercules graphic mode 1
HANDLE_7		=	7		;7 - English graphic  mode

; video mode
NORMAL_VIDEO		=	0
THAI_VIDEO		=	1

; video font
ENGLISH_FONT		=	0
THAI_FONT		=	1

; video & font lock
UNLOCK_MODE		=	0
LOCK_MODE		=	1

; check blank status
IDLE_MODE		=	0
ACTIVE_MODE		=	1
;CHECK_BLANK_ACTIVE	=	00000001b
;CHECK_SPEC_ACTIVE	=	00000010b
;CHECK_ATTR_ACTIVE	=	00000100b

; delay update count
DEFAULT_DELAY		=	3

; mode option 1
BIOS_INIT		=	00000001b
UNSAVE_VCB		=	00000010b
UNCHANGE_CRT		=	00000100b
REAL_CURSOR		=	00001000b
BLOCK_CURSOR		=	00010000b
CURSOR_STYE1		=	00100000b
CONVERT_ATB		=	01000000b
EMU_COLOR_PAL		=	10000000b	;Emulate color pal (mono)

; mode option 2
ATTR_ADJUST		=	00000001b
DISABLE_MSTATUS		=	00000010b
SPECHAR_ADJUST		=	00000100b
EMTGA_MODE		=	00001000b

; debug_mode
NO_DEBUG_SCREEN		=	0
NORM_DEBUG_SCREEN	=	1
THAI_DEBUG_SCREEN	=	2

;==============================================================================
;
;	Font table constant
;
;==============================================================================
FONT1_PAGE		=	00000000b
FONT2_PAGE		=	00001000b

FONT_BLOCK_1		=	0*2
FONT_BLOCK_2		=	1*2
FONT_BLOCK_3		=	2*2
FONT_BLOCK_4		=	3*2
FONT_BLOCK_5		=	4*2
FONT_BLOCK_6		=	5*2


page
;==============================================================================
;
;	Defines 8255 peripheral port address
;
;==============================================================================

PORT_A		=	60h		;8255 PORT A ADDRESS
PORT_B		=	61h		;8255 PORT B ADDRESS
PORT_C		=	62h		;8255 PORT C ADDRESS
TIMER		=	40h		;TIMER CONTROL PORT

;==============================================================================
;
;	Defineing MCGA Registers
;
;==============================================================================
MCGA_INDEX	=	03D4h		;CRT controller index register port
MCGA_DATA	=	03D5h		;CRT controller data register port
MCGA_MODE	=	03D8h		;Mode control port
MCGA_BORDER	=	03D9h		;Border cobtrol port
MCGA_STATUS	=	03DAh		;Status port
MCGA_EXTM	=	03DDh		;Extended mode control
MCGA_PEL_MASK	=	03C6h		;PEL Mask
MCGA_PEL_READ	=	03C7h		;Palette read address
MCGA_PEL_INDEX	=	03C8h		;Palette address
MCGA_PEL_DATA	=	03C9h		;Palette data

;==============================================================================
;
;	Defineing VGA Registers
;
;==============================================================================
VGA_CONFIG_PORT		=	46E8h
VGA_CRT_MONO_INDEX	=	03B4h
VGA_CRT_MONO_DATA	=	03B5h
VGA_CRT_MONO_MODE	=	03B8h
VGA_INPUT_MONO_STATUS1	=	03BAh
VGA_CRT_MONO_CONFIG	=	03BFh
VGA_ATTRIBUTE_ADDR	=	03C0h
VGA_ATTRIBUTE_READ	=	03C1h
VGA_MISC_OUTPUT_WRITE	=	03C2h
VGA_VIDEO_ENABLE	=	03C3h
VGA_SEQUENCE_ADDR	=	03C4h
VGA_SEQUENCE_DATA	=	03C5h
VGA_PEL_MASK		=	03C6h
VGA_PEL_ADDR_READ	=	03C7h
VGA_PEL_ADDR_WRITE	=	03C8h
VGA_PEL_DATA		=	03C9h
VGA_FEATURE_CONTROL	=	03CAh
VGA_MISC_OUTPUT_READ	=	03CCh
VGA_GRAPHICS_ADDR	=	03CEh
VGA_GRAPHICS_DATA	=	03CFh
VGA_CRT_CO_INDEX	=	03D4h
VGA_CRT_CO_DATA		=	03D5h
VGA_CRT_CO_MODE		=	03D8h
VGA_INPUT_CO_STATUS1	=	03DAh
VGA_CRT_CO_CONFIG	=	03DFh

;==============================================================================
;
;	Defineing EGA Registers
;
;==============================================================================
EGA_CRT_MONO_INDEX	=	03B4h
EGA_CRT_MONO_DATA	=	03B5h
EGA_CRT_MONO_MODE	=	03B8h
EGA_INPUT_MONO_STATUS1	=	03BAh
EGA_CRT_MONO_CONFIG	=	03BFh
EGA_ATTRIBUTE_ADDR	=	03C0h
EGA_ATTRIBUTE_READ	=	03C1h
EGA_MISC_OUTPUT_WRITE	=	03C2h
EGA_SEQUENCE_ADDR	=	03C4h
EGA_SEQUENCE_DATA	=	03C5h
EGA_GRAPHIC_2_POS	=	03CAh
EGA_GRAPHIC_1_POS	=	03CCh
EGA_GRAPHICS_ADDR	=	03CEh
EGA_GRAPHICS_DATA	=	03CFh
EGA_CRT_CO_INDEX	=	03D4h
EGA_CRT_CO_DATA		=	03D5h
EGA_CRT_CO_MODE		=	03D8h
EGA_INPUT_CO_STATUS1	=	03DAh

;==============================================================================
;
;	Defineing CRT Controller port address for MDA (Monochrome)
;
;==============================================================================

MDA_INDEX	=	03B4h		;CRT controller index register port
MDA_DATA	=	03B5h		;CRT controller data register port
MDA_MODE	=	03B8h		;Mode control port
MDA_STATUS	=	03BAh		;Status port
MDA_CONFIG	=	03BFh		;Configuration switch port

;==============================================================================
;
;	Defineing TGA II,III Thai Card Control Port 
;
;==============================================================================

CONFIG_REG_1	=	11C8h		;Config register 1 of Thai card
CONFIG_REG_2	=	11C0h		;Config register 2 of Thai card
CONFIG_REG_3	=	11C1h		;Config register 3 of Thai card
CONFIG_TGA4_1	=	03bdh		;TGA 4 CONFIG PORT 1
CONFIG_TGA4_2	=	0379h		;TGA 4 CONFIG PORT 2
CONFIG_IRC_1	=	03b2h		;IRC CONFIG PORT 1
CONFIG_IRC_2	=	03bah		;IRC CONFIG PORT 2

TGA_DEVICE	=	1		;Thai card type TGA II,II,4
MCGA_DEVICE	=	2	
VGA_DEVICE	=	3
EGA_DEVICE	=	4	
;EGAP_DEVICE	=	5		;no longer support
TGAP_DEVICE	=	6		;Thai card type TGA PLUS
LCD_DEVICE	=	7		;VGA LCD
IRC_DEVICE	=	8		;IRC Standard
TOTAL_DEVICE	=	8

MONO_MONITOR	=	0
COLOR_MONITOR	=	1

VIDEO_NOT_SUPPORT	=	0
VIDEO_SUPPORT		=	1

IBM_ADAPTER		=	0	;video band
ACER_ADAPTER		=	1

IBM_BAND		=	0	;machine band
ACER_BAND		=	1
UNKNOWN_BAND		=	0FFh	

PC_1			=	0FFh
PC_XT_1			=	0FEh
PC_XT_2			=	0FBh
PC_AT			=	0FCh
PC_XT_286		=	0FCh
PS2_MODEL_30		=	0FAh
PS2_MODEL_50		=	0FCh
PS2_MODEL_60		=	0FCh
PS2_MODEL_80		=	0F8h
PS2_MODEL_70		=	0F8h
PS2_MODEL_30_286	=	0FCh

;==============================================================================
;
;	CRT display mode 
;
;==============================================================================

COLOR_MODE_0	=	0
COLOR_MODE_1	=	1
COLOR_MODE_2	=	2
COLOR_MODE_3	=	3
COLOR_MODE_4	=	4
COLOR_MODE_5	=	5
COLOR_MODE_6	=	6
COLOR_MODE_8	=	8
COLOR_MODE_9	=	9
COLOR_MODE_A	=	0Ah
COLOR_MODE_B	=	0Bh
COLOR_MODE_C	=	0Ch
COLOR_MODE_D	=	0Dh
COLOR_MODE_E	=	0Eh
COLOR_MODE_F	=	0Fh
COLOR_MODE_10	=	10h
COLOR_MODE_11	=	11h
COLOR_MODE_12	=	12h
COLOR_MODE_13	=	13h

MONOCHROME	=	7		;Monochrome display mode
THAI_MODE_8	=	8		;Thai text mode
THAI_MODE_9	=	9		;Thai graphic mode
HGC_MODE_A	=	0Ah		;Hercules page 0
HGC_MODE_B	=	0Bh		;Hercules page 1

;==============================================================================
;
;	Miscellaneous constants for MCGA
;
;==============================================================================

FONT2_ATTR	=	00001000b	;Select font 2 (OR)
FONT1_ATTR	=	NOT FONT2_ATTR	;Select font 1 (AND)
SELECT_FONT1	=	2		;Select font block 2
SELECT_FONT2	=	3		;Select font block 3
FONT_SIZE	=	4		;Size of character per block
FONT_BLOCK_VGA	=	5		;Block of character per row
;FONT_BLOCK_EGAP=	5		;Block of character per row
FONT_BLOCK_EGA	=	4		;Block of character per row
FONT_BLOCK_MCGA	=	5		;Block of character per row
FONT_BLOCK_TGA	=	4		;Block of character per row
FONT_BLOCK_TGAP	=	1		;Block of character per row
FONT_BLOCK_LCD	=	4		;Block of character per row
FONT_BLOCK_IRC	=	1		;Block of character per row

FONT_PAGE_VGA	=	1		;Thai Video Hardware page
FONT_PAGE_EGA	=	1		;
FONT_PAGE_MCGA	=	1		;
FONT_PAGE_TGA	=	1		;
FONT_PAGE_TGAP	=	3		;
FONT_PAGE_LCD	=	1		;
FONT_PAGE_IRC	=	2		;

CRT1_START_MCGA	=	2020h		;Start display offset of MCGA
CRT1_END_MCGA	=	5EA0h		;End display offset of MCGA
CRT2_START_MCGA	=	6020h		;Start display offset 2 of MCGA

CRT1_START_VGA	=	2000h		;Start display offset of VGA
CRT1_START_EGA	=	2000h		;Start display offset of EGA
CRT1_START_TGA	=	0000h		;Start display offset of TGA
CRT1_START_TGAP	=	1000h		;Start display offset of TGA PLUS
CRT1_START_LCD	=	2000h		;Start display offset of VGA LCD
CRT1_START_IRC	=	4000h		;Start display offset of IRC

MAX_ROW 	=	25		;MAXIMUM ROW
MAX_COL 	=	80		;MAXIMUM COLUMN
ROW_SIZE	=	MAX_COL*2	;SIZE OF ONE ROW
CRT_BUF_SIZE	=	MAX_ROW*ROW_SIZE;CRT BUFFER SIZE

;==============================================================================
;
;	Print Screen Control Constant
;
;==============================================================================
PSC_CASE_1		=	1	;Case “	(0D2h)
PSC_CASE_2		=	2	;Case ﬁ	(0DEh)

LPT1			=	0		;LOGICAL PRINTER NO.1
LPT2			=	1		;LOGICAL PRINTER NO.2
PRN			equ	LPT1		;STANDARD PRINTER DEVICE

PRINTER_ERROR		=	00101001B	;TEST OUT OF PAPER
						;+ I/O ERROR + TIME OUT


;==============================================================================
;
;	Misc Video Constant
;
;==============================================================================
THAI25_COLOR_MODE	=	COLOR_MODE_3
THAI25_MONO_MODE	=	MONOCHROME
START_VIDEO_HANDLE	=	HANDLE_0
START_THAI25_MODE	=	THAI25_COLOR_MODE
DEFAULT_BLANK		=	2
TKMSG_COLOR_0		=	017h	;Thai Key Status Attribute for vcb 0
TKMSG_COLOR_1		=	021h	;Thai Key Status Attribute for vcb 1
TKMSG_COLOR_3		=	047h	;Thai Key Status Attribute for vcb 3
TKMSG_MONO		=	070h	;Thai Key Status Attribute for mono
CURSOR_BLOCK_COLOR	=	030h	;Emulate cursor attribute
CURSOR_DASH_COLOR	=	010h	;Emulate cursor attribute
CURSOR_MONO		=	070h	;Emulate cursor attribute for mono

;============================================================================
;
;	Monochrome palette attribute
;
;	   Color Number		Color Name	  Old		New	Level 
;	dec.	   bin.				palette	      palette	 no.
;
;	00	0000-0000	Black		  00h		00h	0	
;
;	01	0000-0101	Blue      	  05h		08h	1
;	04	0000-1000	Red	      	  08h		
;
;	05	0000-1011	Magenta   	  0Bh		0Eh	2
;	08	0000-1110	Gray      	  0Eh		
;
;	02	0001-0001	Green     	  11h		14h	3
;	06	0001-0100	Brown     	  14h		
;	09	0001-1000	Light blue	  18h		
;
;	03	0001-1100	Cyan		  1Ch		20h	4
;	12	0010-0000	Light red	  20h		
;	13	0010-0100	Light Magenta	  24h		
;
;	07	0010-1000	White		  28h		2Dh	5
;	10	0010-1011	Light green	  2Dh		
;
;	11	0011-0010	Light cyan	  32h		32h	6
;	14	0011-1000	Light yellow	  38h	
;
;	15	0011-1111	Bight white	  3Fh		3Fh	7
;
SHADE_LEVEL_0		=	00h
SHADE_LEVEL_1		=	08h
SHADE_LEVEL_2		=	0Eh
SHADE_LEVEL_3		=	14h
SHADE_LEVEL_4		=	20h
SHADE_LEVEL_5		=	28h
SHADE_LEVEL_6		=	32h
SHADE_LEVEL_7		=	3Fh

SHADE_LEVEL_0		=	00h
SHADE_LEVEL_1		=	08h
SHADE_LEVEL_2		=	0Eh
SHADE_LEVEL_3		=	14h
SHADE_LEVEL_4		=	20h
SHADE_LEVEL_5		=	2Dh
SHADE_LEVEL_6		=	32h
SHADE_LEVEL_7		=	3Fh
SHADE_LEVEL_8		=	00h
SHADE_LEVEL_9		=	08h
SHADE_LEVEL_10		=	0Eh
SHADE_LEVEL_11		=	14h
SHADE_LEVEL_12		=	20h
SHADE_LEVEL_13		=	2Dh
SHADE_LEVEL_14		=	32h
SHADE_LEVEL_15		=	3Fh

FN_BLACK		=	0		;Level 	
FN_BLUE  		=	3		;old = 1
FN_GREEN 		=	3
FN_CYAN  		=	4
FN_RED			=	3		;old = 1
FN_MAGENTA 		=	3		;old = 2
FN_YELLOW		=	3
FN_WHITE 		=	5
FI_BLACK		=	2
FI_BLUE  		=	3
FI_GREEN 		=	5
FI_CYAN  		=	6
FI_RED			=	4
FI_MAGENTA 		=	4
FI_YELLOW		=	6
FI_WHITE 		=	7

BN_BLACK		=	00h		;Level 			
BN_BLUE  		=	30h		;old = 10h	
BN_GREEN 		=	30h	
BN_CYAN  		=	40h	
BN_RED			=	30h		;old = 10h	
BN_MAGENTA 		=	30h		;old = 20h
BN_YELLOW		=	30h
BN_WHITE 		=	60h		;old = 50h

BI_BLACK		=	20h + 80h	
BI_BLUE  		=	30h + 80h	
BI_GREEN 		=	50h + 80h	
BI_CYAN  		=	60h + 80h	
BI_RED			=	40h + 80h	
BI_MAGENTA 		=	40h + 80h	
BI_YELLOW		=	60h + 80h	
BI_WHITE 		=	70h + 80h	

;============================================================================
;
;	Monochrome attribute for TGA PLUS
;

; 48k RAM Font Mode Blink-Disable Set Attribute
BOLD_ATB		=	10000000b	;Bold attribute
REVS_ATB		=	01000000b	;Reverse attribute
OVRS_ATB		=	00100000b	;Overstrike attribute
UNDL_ATB		=	00010000b	;Underline attribute

; 48k RAM Font Mode Blink-Enable Set Attribute (not used now)
HINT_ATB		=	10000000b	;High Intensity attribute
BLNK_ATB		=	01000000b	;Blink attribute
;OVRS_ATB		=	00100000b	;Overstrike attribute
;UNDL_ATB		=	00010000b	;Underline attribute

; Attribute convertion for monochrome attribute to 48k RAM Font attribute
MR_BLANK		=	0FFh		;Non-Display
MR_NORM			=	00h		;Normal
MR_UNDL			=	UNDL_ATB	;Underline
MR_REVS			=	REVS_ATB	;Reverse
MR_HINT			=	BOLD_ATB	;High Intensity

; RAM Font ID
RMF_0			=	0	;For IBM Graphics only (bit 9 dup)
RMF_1			=	1	;For IBM Graphics only (bit 9 dup)
RMF_2			=	2	;For IBM Graphics only (bit 9 dup)
RMF_3			=	3	;For IBM Graphics only (bit 9 dup)
RMF_4			=	4	;For Thai font (bit 9 zero)
RMF_5			=	5
RMF_6			=	6
RMF_7			=	7
RMF_8			=	8
RMF_9			=	9
RMF_10			=	10
RMF_11			=	11

; Port index 3F
; bit	7	- Page 0 protect status (1 if memory write to page 0)
;	6	- Reserved 1 \ { on fisrt version of TGAP card this 2 but = 0
;	5	- Reserved 2 / { but later version may be 1 ???
;	4	- Graphics control (0=text, 1=Graphic)
;	3	- Ramfont mode status (1=ramfont mode)
;	2	- 48 K Ramfont mode status (1= 48K ramfont mode)
;	1	- Page 1,2,3 protect status
;	0	- Thai mode bit (Set & Read)
;

; Video PAGE SIZE
PAGE_SIZE		=	1000h

;
subttl		<----	BIOS Reference Data Area   ---->
page
;==============================================================================
;
;	Mapping Useful data of BIOS used by interrupt video
;
;==============================================================================

bios_data	segment at 40h 
		org	10h
equip_flag	dw	?		;Installed hardware
COLOR_CRT	=	00100000b	;Color card connected
MONO_CRT	=	00110000b	;Monochrome card connected

		org	17h
kb_flag		db	?		;Keyboard shift keys status flag
INS_STATE	=	80h		;Insert state is active
CAPS_STATE	=	40h		;Caps lock state is active
NUM_STATE	=	20h		;Num lock state is active
SCROLL_STATE	=	10h		;Scroll lock state is active
kb_flag_1	db	?		;addtional keyboard flag
alt_input	db	?
buffer_head	dw	?		;Keyboard buffer head pointer
buffer_tail	dw	?		;Keyboard buffer tail pointer
dos_buffer	dw	DOS_BUF_SZ dup(?)

		org	49h
crt_mode	db	?		;Current crt mode
crt_cols	dw	?		;Number of column on screen
crt_len 	dw	?		;Length of regen in byte
crt_start	dw	?		;Starting address in regen buffer
cursor_posn	dw	8 dup(?)	;Cursor for each of up to 8 pages
cursor_mode	dw	?		;Current cursor mode setting
active_page	db	?		;Current page being displayed
addr_6845	dw	?		;Base address for active display card
crt_mode_set	db	?		;Current setting of 3x8 register
crt_palette	db	?		;Current palette setting of color card

		org	71h
bios_break	db	?		;Break Key state
reset_flag	db	?		;Reset flag value

		org	80h
buffer_start	dw	?		;Keyboard Buffer Start Offset Pointer
buffer_end	dw	?		;Keyboard Buffer End Offset Pointer

		org	84h
rows		db	?		;Row on the screen
points		dw	?		;Bytes per character
info		db	?		;Miscellaneous information byte
NOT_CLEAR_CRT	=	10000000b
MEMORY_SIZE	=	01100000b
EGA_NOT_ACTIVE	=	00001000b
WAIT_WRITE	=	00000100b
MONO_ATTACHED	=	00000010b
DISABLE_CUR_EML	=	00000001b

					; D7 high bit of mode set
					;    0 = clear
					;    1 = no clear
					; D6-D5 memory size
					;    00 =  64kb
					;    01 = 128kb
					;    10 = 192kb
					;    11 = 256kb
					; D4 reserved
					; D3 ega status
					;    0 = ega active
					;    1 = ega not active
					; D2 write operation
					;    0 = write any time
					;    1 = wait for display enable
					; D1 1 = ega has monochrome attacted
					; D0 0 = emulate cursor type

info_3		db	?		; D7-D4  feather bits
					; D3-D0  dip switches

		org	89h
ext_info	db	?		;Extended information
USE_BLANK_BG		=	00100000b	;Select blink background
USE_FONT_8X16		=	00010000b	;Select 8 x 16 font text mode
DISABLE_LOAD_PAL	=	00001000b	;Default Palette Loading
MONO_ANALOG_ATTACHED	=	00000100b	;Monochrome attached
SUMMING_ENABLE		=	00000010b	;Video Summing Enable	
ALL_MODE_ACTIVE		=	00000001b	;ALL video mode active	

ext_info_2	db	?		;Extended information 2

		org	96h
kb_mode		db	?		;Keyboard Mode State and Type Flags
kb_flag_2	db	?		;Keyboard LED Flags

		org	0a8h
alt_tbl_ptr	label	dword		;Pointer to Alternate Parameter Table


		org	0f0h
scn_mode	db	?		;Screen mode for hard copy
					;  08h = thai mode 8
					;  09h = thai mode 9
					;  0ah = hercules mode page 0
					;  0bh = hercules mode page 1
		org	100h
prtsc_status	db	?		;Print screen status flag
PRTSC_FREE	=	0		;Print screen free
PRTSC_WORKING	=	1		;Print screen in process
PRTSC_ERROR	=	255		;Print screen fail

bios_data	ends

;==============================================================================
;
;	Segment Page 0
;
;==============================================================================

abs0		segment at 0000h

		org	05*4
int05_ptr	label	dword		;Print Screen

		org	08*4
int08_ptr	label	dword		;Print Screen

		org	10h*4
int10_ptr	label	dword		;Video io

		org	01dh*4		
int1d_ptr	label	dword		;CRT parameter

		org	01fh*4
int1f_ptr 	label	dword		;High portion graphic font

		org	042h*4
int42_ptr	label	dword		;Alternate video io

		org	043h*4
int43_ptr 	label	dword		;Extend high port grpahic font

		org	06dh*4
int6d_ptr	label	dword		;Active video io

		org	410h
_equip_flag	db	?		;Installed hardware

		org	449h
_crt_mode	db	?		;Current crt mode
_crt_cols	dw	?		;Number of column on screen
_crt_len 	dw	?		;Length of regen in byte
_crt_start	dw	?		;Starting address in regen buffer
_cursor_posn	dw	8 dup(?)	;Cursor for each of up to 8 pages
_cursor_mode	dw	?		;Current cursor mode setting
_active_page	db	?		;Current page being displayed
_addr_6845	dw	?		;Base address for active display card
_crt_mode_set	db	?		;Current setting of 3x8 register
_crt_palette	db	?		;Current palette setting of color card

		org	484h
_rows		db	?		;Row on the screen
_points		dw	?		;Bytes per character
_info		db	?		;Miscellaneous information byte
					; D7 high bit of mode set
					;    0 = clear
					;    1 = no clear
					; D6-D5 memory size
					;    00 =  64kb
					;    01 = 128kb
					;    10 = 192kb
					;    11 = 256kb
					; D4 reserved
					; D3 ega status
					;    0 = ega active
					;    1 = ega not active
					; D2 write operation
					;    0 = write any time
					;    1 = wait for display enable
					; D1 1 = ega has monochrome attacted
					; D0 0 = emulate cursor type

_info_3		db	?		; D7-D4  feather bits
					; D3-D0  dip switches

		org	489h
_ext_info	db	?		;Extended information
_ext_info_2	db	?		;Extended information 2

		org	4a8h
_alt_tbl_ptr	label	dword		;Pointer to Alternate Parameter Table

		org	500h
_prtsc_status	db	?		;Print screen status flag

abs0		ends

;==============================================================================
;
;	Video Ram segment location
;
;==============================================================================

VGA_SEG 	equ	0a000h		;Video Graphic Array Segment
MDA_SEG 	equ	0b000h    	;Monochrome Display Adapter Segment
CGA_SEG 	equ	0b800h		;Color Graphic Adapter Segment
HGC_PAGE0	equ	0b000h		;Hercules Graphic Card Segment page 0
HGC_PAGE1	equ	0b800h		;Hercules Graphic Card Segment page 1
RMF_SEG		equ	0b400h		;Hercules RAM Font Segment


; macro for generate include file 
; useage:	geninc	%FV,<ext.inc>	;FV is a defined variable
geninc	macro	file,type
IFDEF ??version		;Turbo Assembler
%out	Include	file&type ...
ELSE
IF1			;Macro Assembler
%out	Include	file&type ...
ENDIF
ENDIF
include	file&type
	endm

.LIST


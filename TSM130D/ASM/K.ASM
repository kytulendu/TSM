TITLE   TSM-K.ASM --- THAI KEYBOARD MANAGER MODULE OF THAI SYSTEM MANAGER.
PAGE	62, 80
;============================================================================
;
;	PROGRAM : TSM-K.ASM
;	PURPOSE : A new thai keyboard interrupt handler.
;		  TKM, a thai keyboard manager for thai system that provide an
;		  interface to the thai keyboard interrupt handler.
;
;	WRITTEN BY	:	CHUCHART CHAIBOONRUANG
;	WRITTEN FOR	: 	SAHAVIRIYA OA GROUP
;	DATE STARTED	:	SEPT 14, 1987
;	LAST UPDATED	:	APRIL 17, 1988
;	ENVIRONMENT	:	DOS 3.XX
;	INTERRUPTS CHANGED:	INT 16H
;				INT 9
;	RELATED INTERRUPT:	INT 2FH
;	OTHER MODULES	:	TSM-S.ASM --- SYSTEM FUNCTIONS MODULE
;				TSM-V.ASM --- THAI VIDEO MANAGER MODULE
;				TSM-P.ASM --- THAI PRINTER DRIVER MANAGER
;					      MODULE.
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
;				6/17/87 To fix cursor keypad output's bug
;					when in thai or graphic keypad mode.
;
;	~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
;
;	KEYBOARD USAGE:
;
;		ALT             --- Select-thai key
;				    Toggle THAI/ENGLISH input mode.
;		ALT-LEFT SHIFT  --- Next video CG font.
;		ALT-RIGHT SHIFT --- Toggle between normal and Thai
;				    Refresh video modes
;		ALT-INS		--- Toggle "check blank" mode.
;
;	        alternate select-thai key (selectable by software)
;			SCROLL LOCK
;			ALT-SPACE BAR
;			other key may be defined.
;
;	PROPOSED KEY USAGE:
;
;		( Key pad area)
;
;		ALT-END		--- Toggle between normal and current
;				    video modes
;		ALT-PG DN	--- Reserved hot key
;		ALT-LEFT	--- Toggle Special Keypad Input mode.
;		ALT-HOME	--- TSM menu (Future plan. Not documented)
;				    
;
;	PRIORITY:
;
;		ALT-LEFT SHIFT  --- Next video CG font.
;		ALT-RIGHT SHIFT --- Toggle between normal and Thai
;				    Refresh video modes
;		ALT-INS		--- Toggle "check blank" mode.
;		ALT-LEFT	--- Toggle Special Keypad Input mode.
;		ALT-END		--- Toggle between normal and current
;				    video modes
;		ALT-PG DN	--- Reserved hot key
;		ALT_HOME	--- TSM menu.
;
;	NOTE: The above 7 HOT-KEY COMBINATIONS will be disabled if keyboard is
;	      in NUM LOCK state.
;
;	PLANNED FEATURES:
;		Features provide with the new keyboard interrupt handler are:
;
;		1) INPUT MODE.
;		   thai characters may be entered from the keyboard.
;		   ALT key when depressed will toggle kb input mode
;		   between ENGLISH and THAI mode. A bell will sound at each
;		   status change.
;		   In THAI mode, the numeric keypad, if in NUM LOCK state, will
;		   produce thai numeric ASCII codes instead of english numbers.
;		   (Thai numeric keypad feature)
;
;	        2) video display mode can be switched between current video
;		   mode and normal video mode (ENGLISH MODE).
;		   ALT & RIGHT SHIFT keys when pressed at the same time then
;		   released will toggle the video mode between current mode
;		   and normal video modes.
;
;	        3) video display CG font can be switched between THAI and
;		   ENGLISH font.
;		   ALT & LEFT SHIFT key when depressed at the same time will
;		   toggle the character font.
;
;		4) RESERVED KEY CALL. 
;		   Pressing ALT then PG DN will result in a call to the
;		   reserved-key-call function. The function's address
;		   can be set up by a user through TKM.
;
;		5) SPECIAL KEYPAD MODE.
;		   Graphic keypad feature may be enabled or disabled.
;		   Pressing ALT-LEFT will toggle the keypad input mode between
;		   	- normal mode
;			- Graphic Keypad mode
;
;	        6) CHECK BLANK MODE.
;		   thai-25 refresh mode's check blank function state can be
;		   toggled between check and not check state.
;		   Pressing ALT then INS key will toggle the check blank state.
;
;
;	FEATURES PROVIDE THROUGH THAI KEYBOARD MANAGER:
;
;	        1) Keyboard input mode can be set to either ENGLISH or THAI.
;
;		2) Keyboard input mode may be locked or unlocked.
;		   	- unlock keyboard input mode if locked.
;			- lock kb input in ENGLISH mode.
;			  Thai chars can not be entered in this mode.
;			- lock kb input in THAI mode.
;			- lock kb input in current mode, ie.,
;			  disable ALT key in regard to thai mode toggling.
;		   When the keyboard input mode is locked, ALT key is rendered
;		   ineffective for use in toggling the input mode.
;
;		3) RESERVED KEY CALL.
;		   Call address to be used for reserved-key-call hot key can
;		   be set by users.
;		   
;		4) SPECIAL KEYPAD MODE
;		   Keypad modes selectable are
;		   	- Normal mode
;			- Graphic keypad mode
;
;		5) THAI KEYBOARD MAPPINGS
;		   Keyboard mappings for thai characters can be chosen from
;			- Patachote KB mappings
;			- Gesmanee KB mappings
;			- a user supplied KB mappings.
;
;	OTHER FEATURES:
;		1) WHEN SYSTEM RESET IS DETECTED (CTRL-ALT-DEL), 
;		   the video display mode will be normalized before entering
;		   system start up routine.
;		2) A bigger keyboard input buffer. (Extended Keyboard)
;		3) More complete thai keyboard mappings.
;
;	WARNING	--- To use TSM on IBM PS/2 with other resident programs such
;		    as SUPERKEY and SIDEKICK, the order of installations must
;		    be
;			1) SUPERKEY first then
;			2) TSM then
;			3) SIDEKICK last
;		    Otherwise the keyboard will go dead and the system may
;			hang!!!!!
;
;	24/8/88	   add new option to enable_kb_feature flag:- ZERO_SCAN_CODE_ENABLE.
;		If this option is enable. for all extened character code will			
;		be return scan code = 0 when keboard read occur.
;
;	01/11/88   add logic to correct bug when repete enchance keyboard
;		   add int 16 function 'R' set emulation busy flag
;		   discard 2nd keyboard interrupt
;
;============================================================================

PAGE
;************************* CONSTANT SECTIONS ********************

include	tsm.inc				; common equates include file.

VIDEO_RAM	=	0b000h
REVERSE_ATTR	=	70h
NORMAL_ATTR	=	07h
PRV_ATTR	=	030h
CUR_ATTR	=	0E0h


SALA_A		=	0E0H		;Sala-a vowel.
T_ZERO		=	0F0H		;Thai numeric zero.
SPC_CODE	=	080H		;Use for representing SALA-A and
					;thai numeric zero.
KEY_17		=	010H		;Scan code of 'Q' key.
KEY_35		=	022H		;Scan code of 'G' key.
KEY_39		=	026H		;Scan code of 'L' key

ERR_TONE	=	300
ERR_DURATION	=	150

;----------- INT 16H KB WRITE RETURN CODES ---------------------

SUCCESSFUL	=	0
BUFFER_FULL	=	1

;----------- KB INPUT STATUS SUBFUNCTIONS ----------------------

_GET_THAI_STATUS	=	0
_SET_THAI_STATUS	=	1

;---------- SUBFUNCTIONS OF KB MODE LOCK FUNCTION -----

_LOCK_STATUS		=	0
_LOCK_INPUT_MODE	=	1

_UNLOCK			=	0
_LOCK_IN_ENG		=	1
_LOCK_IN_THAI		=	2
_LOCK_IN_CURR		=	3

;----------- RESERVED KEY CALL SUBFUNCTIONS -------------------

_RESERVED_KEY_DISABLE	=	0
_RESERVED_KEY_ENABLE	=	1

;----------- KEYPAD MODES SUBFUNCTIONS ------------------------

_KEYPAD_MODE_STATUS		=	0
_SET_KEYPAD_MODE		=	1

_NORMAL_KEYPAD_MODE		=	0
_GRAPHIC_KEYPAD_MODE		=	1

;------------ KB LAYOUTS (MAPPINGS) SUBFUNCTIONS ---------------

_PATACHOTE_MAPPINGS	=	0
_GESMANEE_MAPPINGS	=	1
_USER_DEFINED_MAPPINGS	=	2

;------------ KB HOT KEYS SUBFUNCTIONS -------------------------

_ENABLED_HOT_KEYS_STATUS	=	0
_ENABLE_HOT_KEYS		=	1

;------------ KB FEATURES SUBFUNCTIONS -------------------------

_KB_FEATURES_STATUS	=	0
_ENABLE_KB_FEATURES	=	1

;------------ TSM MENU's SUBFUNCTIONS --------------------------

_TSM_MENU_DISABLE	=	0
_TSM_MENU_ENABLE	=	1

;------------- KEYBOARD EQUATES -----------------------------------

PORT_A		EQU	60H		; 8042 KEYBOARD SCAN/DIAG OUTPUTS

STATUS_PORT	EQU	64H		; 8042 STATUS PORT
INPT_BUF_FULL	EQU	02H		; 1 = +INPUT BUFFER FULL

;--------------- KB COMMANDS -------------------

ENA_KBD		EQU	0AEH		; ENABLE KEYBOARD COMMAND
DIS_KBD		EQU	0ADH		; DISABLE KEYBOARD COMMAND

;--------------- KB/LED COMMANDS ---------------

KB_ENABLE	EQU	0F4H		; KEYBOARD ENABLE
LED_CMD		EQU	0EDH		; LED WRITE COMMAND


KB_DATA		EQU	60H		; KEYBOARD SCAN CODE PORT
KB_ERR		EQU	80H		; KEYBOARD TRANSMIT ERROR FLAG

;---------------- KB RESPONSE ------------------

KB_ACK		EQU	0FAH		; ACKNOWLEDGE FROM TRANSMISSION
KB_RESEND	EQU	0FEH		; RESEND REQUEST
KB_FA		EQU	010H		; ACK RECEIVED
KB_FE		EQU	020H		; RESEND RECEIVED FLAG
KB_PR_LED	EQU	040H		; MODE INDICATOR UPDATE

;----------------- INTERRUPT EQUATES -----------

INTA00		EQU	20H		; 8259 PORT
INTA01		EQU	21H		; 8259 PORT
EOI		EQU	20H

;-----------------------------------------------
;	SHIFT FLAG EQUATES WITHIN KB_FLAG
;-----------------------------------------------

INS_STATE	EQU	80H		; INSERTY STATE IS ACTIVE
CAPS_STATE	EQU	40H		; CAPS LOCK STATE HAS BEEN TOGGLED
NUM_STATE	EQU	20H		; NUM LOCK STATE HAS BEEN TOGGLED
SCROLL_STATE	EQU	10H		; SCROLL LOCK STATE HAS BEEN TOGGLED
ALT_SHIFT	EQU	08H		; ALTERNATE SHIFT KEY DEPRESSED
CTL_SHIFT	EQU	04H		; CONTROL SHIFT KEY DEPRESSED
LEFT_SHIFT	EQU	02H		; LEFT SHIFT KEY DEPRESSED
RIGHT_SHIFT	EQU	01H		; RIGHTS SHIFT KEY DEPRESSED
INS_SHIFT	EQU	80H		; INSERT KEY IS DEPRESSED
CAPS_SHIFT	EQU	40H		; CAPS LOCK KEY IS DEPRESSED
NUM_SHIFT	EQU	20H		; NUM LOCK KEY IS DEPRESSED
SCROLL_SHIFT	EQU	10H		; SCROLL LOCK KEY IS DEPRESSED
HOLD_STATE	EQU	08H		; SUSPEND KEY HAS BEEN TOGGLED
SYS_SHIFT	EQU	04H		; SYSTEM KEY DEPRESSED AND HELD
NUM_KEY		EQU	69		; SCAN CODE FOR NUMBER LOCK
SCROLL_KEY	EQU	70		; SCROLL LOCK KEY
ALT_KEY		EQU	56		; ALTERNATE SHIFT KEY SCAN CODE
CTL_KEY		EQU	29		; SCAN CODE FOR CONTROL KEY
CAPS_KEY	EQU	58		; SCAN CODE FOR SHIFT LOCK
LEFT_KEY	EQU	42		; SCAN CODE FOR LEFT SHIFT
RIGHT_KEY	EQU	54		; SCAN CODE FOR RIGHT SHIFT
INS_KEY		EQU	82		; SCAN CODE FOR INSERT KEY
DEL_KEY		EQU	83		; SCAN CODE FOR DELETE KEY
SYS_KEY		EQU	54H		; SCAN CODE FOR SYSTEM KEY

CAPS_LED_BIT	EQU	04h		; CAPS LED BIT IN KB_FLAG_2

SKEYS		EQU	CAPS_SHIFT+NUM_SHIFT+SCROLL_SHIFT+SYS_SHIFT+HOLD_STATE

SPACE_CODE	equ	3920h		; Scan code + ASCII code of SPACE

;-------------- KEYPAD KEYS SCAN CODES -------------------------------

KEYPAD_INS_KEY		=	52H		;INS/0 KEY
KEYPAD_DEL_KEY		=	53H		;DEL/. KEY
KEYPAD_END_KEY		=	4FH		;END/1 KEY
KEYPAD_DOWN_KEY		=	50H		;DOWN/2 KEY
KEYPAD_PGDN_KEY		=	51H		;PGDN/3 KEY
KEYPAD_LEFT_KEY		=	4BH		;LEFT/4 KEY
KEYPAD_CTR_KEY		=	4CH		;CENTER/5 KEY
KEYPAD_RIGHT_KEY	=	4DH		;RIGHT/6 KEY
KEYPAD_HOME_KEY		=	47H		;HOME/7 KEY
KEYPAD_UP_KEY		=	48H		;UP/8 KEY
KEYPAD_PGUP_KEY		=	49H		;PGUP/9 KEY

VIDEO_PORT		EQU	11C0H		; VIDEO PORT ADDRESS
VIDEO_PORT2		EQU	11C8H		; VIDEO PORT ADDRESS
VIDEO_PORT3		EQU	03bdH		; VIDEO PORT ADDR
VIDEO_PORT4		EQU	0379H		; VIDEO PORT ADDR

PAGE
;*************************** VARS SECTION ***********************************

extrn	return_code:byte
extrn	vc3_seg:word
extrn	thai_disp_seq_table:byte
;----------------------------------------------------------------------------
;extrn   display_msg:near
;               zid++
public  Test_tsm_menu
;----------------------------------------------------------------------------
public	choose_next_video_CG_font
public	toggle_video_refresh_mode
public	kcb
public	old_kb_int_vector
public	old_kb_int_vector2
public	old_kb_io_vector
public	current_kb_convert_tbl_no
public	current_kb_convert_tbl
public	kb_layout_table
public	reserved_key_call_addr
public	enabled_kb_features
public	enabled_hot_keys
public	ext_buffer_size
public	ext_buffer_head
public	ext_buffer_tail
public	ext_buffer_end
public	ext_buffer_cnt
public	ext_buffer
public	thai_mode
public	enabled_select_thai_keys
public	spec_select_thai_key
public	check_KB_int9
public	ignore_KB_port
public	int9_busy

code	segment	para public 'code'
	assume	cs:code, ds:code

;============================================================================
;
;	KEYBOARD CONTROL BLOCK
;============================================================================
kcb			label	byte
thai_mode		db	FALSE		; current KB mode : thai or english.
kb_lock_mode		db	_UNLOCK		; status of input mode lock/unlock
keypad_mode		db	_NORMAL_KEYPAD_MODE	;Indicate current keypad mode.
						;0 for normal
						;1 for graphic keypad mode
enabled_kb_features     dw      003EH           ;reserved key call disabled
						;graphic keypad enabled
						;thai numeric keypad enabled
						;kb click enabled.
                                                ;extended keyboard enabled./zid/
                                                ;TSM menu enabled./zid/


enabled_hot_keys	dw	0ffffh		;all hot keys enabled

;------------- HOT KEY ASSIGNMENTS -------------------------------
; Second key to be pressed with ALT key.

video_CG_font_key	db	LEFT_KEY	;Next video CG font
toggle_refresh_mode_key	db	RIGHT_KEY	;Toggle between normal & 
						;thai refresh modes
check_blank_mode_key	db	KEYPAD_INS_KEY	;toggle check blank mode
keypad_mode_key		db	KEYPAD_LEFT_KEY	;toggle spec. keypad input mode.
toggle_video_mode_key	db	KEYPAD_END_KEY	;toggle between normal & 
						;current video modes.
reserved_key		db	KEYPAD_PGDN_KEY	;Reserved hot key
TSM_menu_key		db	KEYPAD_HOME_KEY	;TSM menu hot key.

reserved_key_call_addr	dd	?		; Store reserved key call addr here.
TSM_menu_call_addr      dw      ?;code
                        dw      ?;offset  Test_tsm_menu
;TSM_menu_call_addr      dd      ?               ; Store TSM menu call addr here.

;-------- table for selecting alternate thai keyboard layout 

current_kb_convert_tbl_no	db	0
current_kb_convert_tbl		dw	offset kb_convert_table1	
						; addr of table to
						; be used for assigning THAI ASCII
						; code to scan codes.
kb_layout_table			dw	offset kb_convert_table1
				dw	offset kb_convert_table2
				dw	offset user_kb_convert_table
KB_LAYOUT_TBL_SZ		=	(offset $ - offset kb_layout_table) / 2

click_duration			dw	40		;duration value for KB click
click_tone			dw	400		;tone value for KB click.
ext_buffer_size			dw	EXT_BUF_SZ
ext_buffer_head			dw	offset ext_buffer
ext_buffer_tail			dw	offset ext_buffer
ext_buffer_start		dw	offset ext_buffer
ext_buffer_end			dw	offset ext_buffer + EXT_BUF_SZ * 2
ext_buffer_cnt			dw	0
enabled_select_thai_keys	db	ENABLE_ALT_KEY	;enable byte for various select-thai key
spec_select_thai_key		dw	0		;value of special select-thai key
kcb_reserved_bytes		db	14 dup(0)

;============================================================================
;
;	TKM LOCAL VARS
;
;============================================================================

old_kb_int_vector	dd	?	; save old int 9 vector here.
old_kb_int_vector2	dd	?	; save usurper's int 9 vector here.
old_kb_io_vector	dd	?	; save old int 16h vector here.
prev_kb_flag		db	0	; record old value of KB_FLAG here.
prev_kb_flag_1		db	0	; record old value of KB_FLAG_1 here.
tsm_engaged		db	FALSE	; TSM busy?
alt_struck_alone	db	FALSE	; was ALT KEY struck alone?
is_alt_hot_key		db	FALSE	; Indicate alt-hot key pressed?
prev_scan_code		db	?	; scan code of previous kb int
curr_scan_code		db	?	; scan code of current kb int
check_KB_int9		db	FALSE	; enable/disable kb int 9 check.
int9_busy		db	0		;not busy
ignore_KB_port		db	FALSE	; ignore kb port check
prev_ASCII_code		db	?	; ASCII code of previous kb int
;curr_ASCII_code	db	?	; scan code of current kb int

;---------------- THAI ASCII CODES --------------------------------
; For translation of keyboard scan codes from printable english chars
;	to thai character codes.
;	The even entries are the base-case codes. (e.e., unshifted)
;	The odd entries are the the corresponding shift-case codes.
;	( FOR SCAN CODE 1 TO 53)
;------------------------------------------------------------------
kb_convert_table1	db	 _ESC,  _ESC	;      --- ESC key
;			db	0A0H,  '#'	; A0 # --- '1' KEY
			db	0EFH,  '#'	; ï # --- '1' KEY
			DB	 '/', 0F1H	; / ñ --- '2' KEY
			DB	 '_', 0F2H	; _ ò --- '3' KEY
			DB	0C0H, 0F3H	; À ó --- '4' KEY
			DB	0B6H, 0F4H	; ¶ ô --- '5' KEY
			DB	0D8H, 0D9H	; Ø Ù --- '6' KEY
			DB	0D6H, 0DFH	; Ö BAHT -- '7' KEY
			DB	0A4H, 0F5H	; ¤ õ --- '8' KEY
			DB	0B5H, 0F6H	; µ ö --- '9' KEY
			DB	0A8H, 0F7H	; ¨ ÷ --- '0' KEY
			DB	0A2H, 0F8H	; ¢ ø --- '-' KEY
			DB	0AAH, 0F9H	; ª ù --- '=' KEY
			DB	  BS,   BS	;     --- BS KEY
			DB	  HT,  NUL	;     --- TAB KEY
;	NOTE:
;		DOS 3.3 int 16h seems to have reserved the ASCII code
;		0F0h and 0E0H (ð and à) for some special purposes which
;		is unclear at the moment, so must assign different codes
;		for the 2 characters or DOS will discard them.
;		The code to be used for both will be 080h. Steps to convert
;		the arbitrarily assigned codes back to the correct ASCII codes
;		will be included in the new int 16h. (using the unchanged
;		scan codes).
;			DB	0E6H, 0F0H	; æ ð --- 'Q' KEY
			DB	0E6H, SPC_CODE	; æ ð --- 'Q' KEY
			DB	0E4H,  '"'	; ä " --- 'W' KEY
			DB	0D3H, 0AEH	; Ó ® --- 'E' KEY
			DB	0BEH, 0B1H	; ¾ ± --- 'R' KEY
			DB	0D0H, 0B8H	; Ð ¸ --- 'T' KEY
			DB	0D1H, 0EDH	; Ñ í --- 'Y' KEY
			DB	0D5H, 0EAH	; Õ ê --- 'U' KEY
			DB	0C3H, 0B3H	; Ã ³ --- 'I' KEY
			DB	0B9H, 0CFH	; ¹ Ï --- 'O' KEY
			DB	0C2H, 0ADH	; Â ­ --- 'P' KEY
			DB	0BAH, 0B0H	; º ° --- '[' KEY
			DB	0C5H,  ','	; Å , --- ']' KEY
			DB	  CR,   CR	;     --- CR KEY
			DB	0FFH, 0FFH	;     --- CTRL KEY
			DB	0BFH, 0C4H	; ¿ Ä --- 'A' KEY
			DB	0CBH, 0A6H	; Ë ¦ --- 'S' KEY
			DB	0A1H, 0AFH	; ¡ ¯ --- 'D' KEY
			DB	0B4H, 0E2H	; ´ â --- 'F' KEY
;			DB	0E0H, 0ACH	; à ¬ --- 'G' KEY
			DB	SPC_CODE, 0ACH	; à ¬ --- 'G' KEY
			DB	0E9H, 0E7H	; é ç --- 'H' KEY
			DB	0E8H, 0EBH	; è ë --- 'J' KEY
			DB	0D2H, 0C9H	; Ò É --- 'K' KEY
			DB	0CAH, 0C8H	; Ê È --- 'L' KEY
			DB	0C7H, 0ABH	; Ç « --- ';' KEY
			DB	0A7H,  '.'	; § . --- ''' KEY
;			DB	 '-',  '%'	; - % --- '`' KEY
			DB	0E5H, 0FAH	; å ú --- '`' KEY
			DB	0FFH, 0FFH
			DB	0A3H, 0A5H	;     --- '\' KEY
			DB	0BCH,  '('	; ¼ ( --- 'Z' KEY
			DB	0BBH,  ')'	; » ) --- 'X' KEY
			DB	0E1H, 0A9H	; á © --- 'C' KEY
			DB	0CDH, 0CEH	; Í Î --- 'V' KEY
			DB	0D4H, 0DAH	; Ô Ú --- 'B' KEY
			DB	0D7H, 0ECH	; × ì --- 'N' KEY
			DB	0B7H,  '?'	; · ? --- 'M' KEY
			DB	0C1H, 0B2H	; Á ² --- ',' KEY
			DB	0E3H, 0CCH	; ã Ì --- '.' KEY
			DB	0BDH, 0C6H	; ½ Æ --- '/' KEY
CONVERT_TABLE_SZ	=	(offset $ - offset kb_convert_table1) / 2

;---------- ALTERNATE THAI KEYBOARD LAYOUT TABLE 2 --------
;			(Patachote Layout)

kb_convert_table2	db	 _ESC, _ESC	;     --- ESC key
			db	 '=',  '#'	; = # --- '1' KEY
			DB	 '2',  '"'	; 2 " --- '2' KEY
			DB	 '3',  '%'	; 3 % --- '3' KEY
			DB	 '4',  ','	; 4 , --- '4' KEY
			DB	 '5',  '?'	; 5 ? --- '5' KEY
			DB	0D9H, 0D8H	; Ù Ø --- '6' KEY
			DB	 '7', 0DFH	; 7 BAHT -- '7' KEY
			DB	 '8',  '.'	; 8 . --- '8' KEY
			DB	 '9',  '('	; 9 ( --- '9' KEY
			DB	 '0',  ')'	; 0 ) --- '0' KEY
			DB	 '1',  '-'	; 1 - --- '-' KEY
			DB	 '6',  '+'	; 6 + --- '=' KEY
			DB	  BS,  BS	;     --- BS KEY
			DB	  HT,  NUL	;     --- TAB KEY
;	NOTE:
;		DOS 3.3 int 16h seems to have reserved the ASCII code
;		0F0h and 0E0H (ð and à) for some special purposes which
;		is unclear at the moment, so must assign different codes
;		for the 2 characters or DOS will discard them.
;		The code to be used for both will be 080h. Steps to convert
;		the arbitrarily assigned codes back to the correct ASCII codes
;		will be included in the new int 16h. (using the unchanged
;		scan codes).
			DB	0E7H, 0EAH	; ç ê --- 'Q' KEY
			DB	0B5H, 0C4H	; µ Ä --- 'W' KEY
			DB	0C2H, 0E6H	; Â æ --- 'E' KEY
			DB	0CDH, 0ADH	; Í ­ --- 'R' KEY
			DB	0C3H, 0C9H	; Ã É --- 'T' KEY
			DB	0E8H, 0D6H	; è Ö --- 'Y' KEY
			DB	0B4H, 0BDH	; ´ ½ --- 'U' KEY
			DB	0C1H, 0ABH	; Á « --- 'I' KEY
			DB	0C7H, 0B6H	; Ç ¶ --- 'O' KEY
			DB	0E1H, 0B2H	; á ² --- 'P' KEY
			DB	0E3H, 0CFH	; ã Ï --- '[' KEY
			DB	0ACH, 0C6H	; ¬ Æ --- ']' KEY
			DB	  CR,   CR	;     --- CR KEY
			DB	0FFH, 0FFH	;     --- CTRL KEY
			DB	0E9H, 0EBH	; é ë --- 'A' KEY
			DB	0B7H, 0B8H	; · ¸ --- 'S' KEY
			DB	0A7H, 0D3H	; § Ó --- 'D' KEY
			DB	0A1H, 0B3H	; ¡ ³ --- 'F' KEY
			DB	0D1H, 0ECH	; Ñ ì --- 'G' KEY
			DB	0D5H, 0D7H	; Õ × --- 'H' KEY
			DB	0D2H, 0BCH	; Ò ¼ --- 'J' KEY
			DB	0B9H, 0AAH	; ¹ ª --- 'K' KEY
;			DB	0E0H, 0E2H	; à â --- 'L' KEY
			DB	SPC_CODE, 0E2H	; à â --- 'L' KEY
			DB	0E4H, 0A6H	; ä ¦ --- ';' KEY
			DB	0A2H, 0B1H	; ¢ ± --- ''' KEY
			DB	 '-',  '%'	; - % --- '`' KEY
			DB	0FFH, 0FFH
			DB	 '\',  '|'	; \ |    --- '\' KEY
			DB	0BAH, 0AEH	; º ® --- 'Z' KEY
			DB	0BBH, 0AFH	; » ¯ --- 'X' KEY
			DB	0C5H, 0B0H	; Å ° --- 'C' KEY
			DB	0CBH, 0C0H	; Ë À --- 'V' KEY
			DB	0D4H, 0DAH	; Ô Ú --- 'B' KEY
			DB	0A4H, 0C8H	; ¤ È --- 'N' KEY
			DB	0CAH, 0CEH	; Ê Î --- 'M' KEY
			DB	0D0H, 0BFH	; Ð ¿ --- ',' KEY
			DB	0A8H, 0A9H	; ¨ © --- '.' KEY
			DB	0BEH, 0CCH	; ¾ Ì --- '/' KEY

;------------------- user defined KB convert table ----------------

user_kb_convert_table	db	2 * CONVERT_TABLE_SZ dup(0)
user_kb_sala_a_scan_code	db	?	;scan code for sala-a key
user_kb_thai_0_scan_code	db	?	;scan code for thai 0 key

thai_numeric_tbl	db	0f7h,0f8h,0f9h
			db	02dh,0f4h,0f5h
			db	0f6h,02bh,0f1h
			db	0f2h,0f3h,SPC_CODE
			db	02eh
thai_graphic_tbl	db	098h,09dh,099h
			db	02dh,09ch,097h
			db	09eh,02bh,09ah
			db	09fh,09bh,096h
			db	095h


;---------------------- extended keyboard buffer area ---------------
;
; TSM keyboard buffer is made up of 2 buffers
;	1) DOS keyboard buffer (16 entries)
;	2) TSM extended buffer. (n extries).
; When the extended keyboard buffer feature is enabled the data are stored
; as follows:-
;  	* When the buffers are not full
;		- the first 14 entries are stored in DOS keyboard buffer.
;		- the next 1 - n entries are stored in extended keyboard buffer.
;	* When the buffers are full
;		- the first 15 entries are stored in DOS keyboard buffer.
;		- the next n entries are stored in extended keyboard buffer.
;	* The two buffers together form an input queue.
; When the extended keyboard buffer feature is disabled then entries are 
; stored as normally in DOS keyboard buffer.

ext_buffer		dw	EXT_BUF_SZ dup(0)

PAGE
;************************** CODE SECTION ***********************

public	deactivate_TKM
public	keyboard_io
public	keyboard_interrupt
public	K_get_TKM_installed_state
public	K_get_set_KB_input_status
public	K_lock_unlock_KB_input_mode
public	K_enable_reserved_key_call
public	K_sound_a_tone
public	K_select_special_keypad_mode
public	K_select_thai_KB_mappings
public	K_enable_kb_hot_keys
public	K_enable_kb_features
public	K_enable_extended_buffer
public	K_enable_TSM_menu
public	K_get_set_KCB


;============================================================================
;
;	deactivate_TKM
;
;	Purpose: Restore all interrupt vectors changed by Thai Keyboard
;		 Manager.
;	Input: None.
;	Return: CN <-- all ok
;		CY <-- can't deactivate because
;			another program has installed int 9 on top of TSM's.
;============================================================================
deactivate_TKM	proc	near
	push	ax			; SAVE REGISTERS
	push	bx
	push	ds

	xor	bx, bx			; SET DATA SEGMENT FOR INTERRUPT
	mov	ds, bx			; VECTORS RESTORATION.
	mov	bx, KB_INT * 4

	;	check if another program has installed int 9 handler also

	mov	ax, word ptr [bx]
	cmp	ax, offset keyboard_interrupt
	je	deactivate_TKM_1
	stc
	jmp	deactivate_TKM_ret

deactivate_TKM_1:
	mov	cs:[check_KB_int9], FALSE

	;	RESTORE OLD INT 9.
	mov	ax, word ptr cs:[old_kb_int_vector]
	cli				; DISABLE INTERRUPTS.
	mov	word ptr [bx], ax
	mov	ax, word ptr cs:old_kb_int_vector[2]
	mov	word ptr [bx + 2], ax

	;	RESTORE OLD INT 16H.

	mov	bx, KB_IO * 4
	mov	ax, word ptr cs:[old_kb_io_vector]
	mov	word ptr [bx], ax
	mov	ax, word ptr cs:old_kb_io_vector[2]
	mov	word ptr [bx + 2], ax
	sti				; ENABLE INTERRUPTS
	clc				; set return flag

deactivate_TKM_ret:
	pop	ds			; RESTORE REGISTERS.
	pop	bx
	pop	ax
	ret
deactivate_TKM	endp

		;****************************************
		;	TSM CHANNEL'S ROUTINES		*
		;****************************************


Subttl		Get TKM installed state.
Page
;============================================================================
;
;	K_get_TKM_installed_state
;
;	Purpose: Check to see if thai keyboard manager is installed.
;
;	Input:	AH = e7h	-> TSM mux #
;		AL = 0		-> Get TKM installed state
;		BH = 2		-> TKM channel #
;
;	Return: AH <--	error code
;		AL <--	0	keyboard driver NOT INSTALLED
;	        	0FFH	keyboard driver INSTALLED
;		BX <--	thai keyboard driver VERSION #
;	  		BH <--	MAJOR VERSION #
;	  		BL <--	MINOR VERSION #
;
;============================================================================
K_get_TKM_installed_state	proc	near
	mov	[bp].p_al, INSTALLED
	mov	[bp].p_bx, VERSION_ID
	ret
K_get_TKM_installed_state	endp

;============================================================================
;
;	Match_thai_scroll_lock_state
;
;	Purpose: Set scroll lock state to match current keyboard input mode
;============================================================================
match_thai_scroll_lock_state	proc	near
	push	ax
	push	es
	test	[enabled_select_thai_keys], ENABLE_ALT_KEY
	jnz	match_thai_x
	test	[enabled_select_thai_keys], ENABLE_SCROLL_LOCK_KEY
	jz	match_thai_x		;Do so if SCROLL LOCK key is enabled as 
	mov	ax, bios_data  		; select-thai key.
	mov	es, ax
	mov	al, [thai_mode]		;if in thai input mode then
	and	al, SCROLL_STATE	;set scroll lock state on else off.
	and	es:[kb_flag], not SCROLL_STATE
	or	es:[kb_flag], al
match_thai_x:
	pop	es
	pop	ax
	ret
match_thai_scroll_lock_state	endp

Subttl		Get/set KB input status
Page
;============================================================================
;
;	K_get_set_KB_input_status
;
;	Purpose: 1) Determine whether the current keyboard input
;		    mode is THAI or ENGLISH.
;		 2) Set keyboard input mode to THAI or ENGLISH.
;		    if keyboard input mode is locked in either
;		    THAI or ENGLISH then this function will have no effect.
;
;	Input:	AH = e7h     -> TSM mux #
;		BH = 2	     -> TKM channel #
;		AL = 1	     -> Get/set KB input status
;
;	case:	BL = 0	     -> GET CURRENT KB INTPUT MODE
;				Return: AH <-- error code
;					DL <-- [KB_FLAG]
;		       			DH <-- THAI STATUS
;						BIT 0 = 0 MEANS	IN ENGLISH MODE
;							1 MEANS	IN THAI MODE
;
;	case:	BL = 1	     -> SET KB INPUT MODE
;				DH = MODE PARAMETER
;		       			BIT 0 = 0 SET INPUT MODE TO ENGLISH
;		       	     			1 SET INPUT MODE TO THAI
;				Return: AH <-- error code
;
;============================================================================
K_get_set_KB_input_status	proc	near
	cmp	[bp].p_bl, _SET_THAI_STATUS	;Valid functions?
	ja	K_is_err			;No, return error code
	jne	K_get_thai_status

	;---------- SET KB INPUT MODE 

K_set_input_mode:				; SET KB INPUT MODE TO THAI/ENG
	cmp	[kb_lock_mode], _UNLOCK
	jne	K_status_ret			; SKIP IF KB INPUT MODE LOCKED.
	mov	[thai_mode], FALSE
	test	[bp].p_dh, 1			; SET TO ENGLISH MODE?
	jz	K_status_1
	mov	[thai_mode], TRUE

k_status_1:
	;	Set scroll lock state to input mode if enabled as select-thai key

	call	match_thai_scroll_lock_state
	
K_status_ret:
	ret

K_get_thai_status:			; RETURN CURRENT KEYBOARD INPUT MODE
	mov	ax, bios_data		; AND CURRENT SHIFT STATUS.
	mov	es, ax
	mov	al, es:[kb_flag]
	mov	ah, [thai_mode]
	and	ah, 1
	mov	[bp].p_dx, ax
	ret

K_is_err:
	mov	[return_code], ERR_BAD_FUNC
	ret
K_get_set_KB_input_status	endp

Subttl		Lock/unlock KB input mode
Page
;============================================================================
;
;	K_lock_unlock_KB_input_mode
;
;	Purpose: 1) Get lock status on KB input mode.
;		 2) Lock/Unlock keyboard input mode.
;		    When kb input is locked then ALT key will be disabled
;		    temporarily as the input mode toggle until the kb input
;		    mode is unlocked.
;
;	Input:	AH = e7h     -> TSM mux #
;		BH = 2	     -> TKM channel #
;		AL = 2	     -> Lock/unlock KB input mode
;
;	case:	BL = 0	     -> GET LOCK STATUS
;				Return: AH = error code
;					DL = LOCK STATUS
;						0 = UNLOCK
;						1 = LOCK IN ENGLISH
;						2 = LOCK IN THAI
;						3 = LOCK IN CURRENT MODE
;
;	case:	BL = 1	     -> LOCK/UNLOCK KB INPUT MODE
;				DL = 0	UNLOCK
;				     1	LOCK KB INPUT MODE IN ENGLISH
;		       			Also enters ENGLISH input mode.
;				     2	LOCK KB INPUT MODE IN THAI
;					Also enters THAI input mode.
;				     3	LOCK KB INPUT MODE IN CURRENT MODE
;				Return: AH = error code
;
;============================================================================
K_lock_unlock_KB_input_mode	proc	near
	cmp	[bp].p_bl, _LOCK_INPUT_MODE	; VALID SUBFUNCTION?
	ja	K_lock_err			; NO, return error code.
	je	K_lock
	mov	al, [kb_lock_mode]		;Return lock status.
	mov	[bp].p_dl, al
	ret

K_lock_err:
	mov	[return_code], ERR_BAD_FUNC
	ret

K_lock:
	cmp	[bp].p_dl, _LOCK_IN_CURR
	ja	K_lock_para_err
	mov	al, [bp].p_dl
	mov	[kb_lock_mode], al		; UPDATE LOCK MODE INDICATOR
	cmp	al, _LOCK_IN_ENG		; LOCK IN ENG SUB-FUNCTION?
	je	K_lock_eng
	cmp	al, _LOCK_IN_THAI
	je	K_lock_in_thai
	ret

K_lock_eng:
	mov	[thai_mode], FALSE		; LOCK IN ENGLISH
	call	match_thai_scroll_lock_state
	ret					; RETURN

K_lock_in_thai:
	mov	[thai_mode], TRUE		; LOCK IN THAI
	call	match_thai_scroll_lock_state
	ret

K_lock_para_err:
	mov	[return_code], ERR_BAD_PARM
	ret
K_lock_unlock_KB_input_mode	endp

Subttl		Enable reserved key call
Page
;============================================================================
;
;	K_enable_reserved_key_call
;
;	Purpose: Enable/disable reserved-key-call feature.
;		 One keyboard key combination will be set aside as a 'reserved hot key',
;		 (ALT-PG DN), which when enabled and and pressed the supplied call
;		 address will be called as a response.
;
;	Input:	AH = e7h     ->	TSM mux #
;		BH = 2	     -> TKM channel #
;		AL = 3	     -> Enable/disable reserved key call
;
;	Case:	BL = 0	     -> Disable reserved-key-call feature.
;				Return: AH = error code
;
;	Case	BL = 1	     -> Enable reserved-key-call feature.
;				DS:SI = call address value to be used (SEG:OFFSET).
;				Return: AH = error code
;
;============================================================================
K_enable_reserved_key_call	proc	near
	cmp	[bp].p_bl, _RESERVED_KEY_ENABLE
	ja	K_RKC_err
	jne	K_disable_RKC

	;	Enable reserved-key-call feature.

	mov	ax, [bp].p_si
	mov	word ptr [reserved_key_call_addr], ax
	mov	ax, [bp].p_ds
	mov	word ptr reserved_key_call_addr[2], ax
	or	[enabled_kb_features], RESERVED_KEY_CALL_ENABLE
	ret

	;	Disable reserved-key-call feature.
K_disable_RKC:
	and	[enabled_kb_features], not RESERVED_KEY_CALL_ENABLE
	ret

K_RKC_err:
	mov	[return_code], ERR_BAD_FUNC
	ret
K_enable_reserved_key_call	endp

Subttl		Make sound
Page
;============================================================================
;
;	Sound
; 
;	Purpose: Generate a speaker tone.
;	Input: AX <-- tone.
;============================================================================
sound	proc	near
	PUSH   AX
	PUSH   BX
	PUSH   DX
	MOV    BX,AX
	MOV    AX,34DDH
	MOV    DX,0012H
	CMP    DX,BX
	JNC    s_ret
	DIV    BX
	MOV    BX,AX
	IN     AL,61H
	TEST   AL,03H
	JNE    s_1
	OR     AL,03H
	OUT    61H,AL
	MOV    AL,0B6H
	OUT    43H,AL
s_1:
	MOV    AL,BL
	OUT    42H,AL
	MOV    AL,BH
	OUT    42H,AL
s_ret:
	POP    DX
	POP    BX
	POP    AX
	RET
sound	endp

;============================================================================
;
;	Delay1
;============================================================================
delay1	proc	near
	PUSH   CX
	MOV    CX,00EEH
d1_1:	LOOP   d1_1
	POP    CX
	RET
delay1	endp

;============================================================================
;
;	Delay
;
;	Purpose: Perform a do nothing loop.
;	Input: AX <-- loop count.
;
;============================================================================
delay	proc	near
	PUSH   CX
	MOV    CX,AX
	JCXZ   d_ret
d_1:
	CALL   delay1
	LOOP 	d_1
d_ret:
	POP    CX
	RET
delay	endp

;============================================================================
;
;	No_sound
;============================================================================
no_sound	proc	near
	PUSH   AX
	IN     AL,61H
	AND    AL,0FCH
	OUT    61H,AL
	POP    AX
	RET
no_sound	endp

;============================================================================
;
;	Make_sound
;
;	Input:	CX <---- duration
;		DX <---- tone
;============================================================================
make_sound	proc	near
	PUSH   AX
	MOV    AX,DX
	CALL   sound
	MOV    AX,CX
	CALL   delay
	CALL   no_sound
	POP    AX
	RET
make_sound	endp

Subttl		Sound a tone
Page
;============================================================================
;
;	K_sound_a_tone
;
;	Purpose: Make a sound.
;
;	Input:	AH = e7h	-> TSM mux #
;		BH = 2		-> TKM channel #
;		AL = 4		-> Make a sound
;		CX = DURATION
;		DX = TONE
;
;	Return: AH = error code
;============================================================================
K_sound_a_tone	proc	near
	mov	cx, [bp].p_cx
	mov	dx, [bp].p_dx
	call	make_sound
	ret
K_sound_a_tone	endp

Subttl		Select special keypad mode
Page
;============================================================================
;
;	K_select_special_keypad_mode
;
;	Purpose: 1) Find the current special keypad mode.
;		 2) Select "graphic keypad" mode in which special graphic
;		    characters use for drawing tables can be entered through
;		    the numeric keypad.
;	Input:	AH = e7h     ->	TSM mux #
;		BH = 2	     ->	TKM channel #
;		AL = 5	     ->	Select specail keypad mode
;
;	Case:	BL = 0	     ->	GET SPECIAL KEYPAD MODE
;				Return: AH = error code
;					DL = 0	IN NORMAL MODE
;			     		     1	IN GRAPHIC KEYPAD MODE
;
;	Case:	BL = 1	     ->	SET SPECIAL KEYPAD MODE
;				DL = 0	SELECT NORMAL MODE
;				     1	SELECT GRAPHIC KEYPAD MODE
;				Return: AH = error code
;
;	Note: The Graphic Keypad mode once selected will be effective
;	      only when in NUM LOCK state. The mode can only be selected
;	      when this keyboard feature is enabled.
;	      (See ENABLE KB FEATURES function.)
;
;============================================================================
K_select_special_keypad_mode	proc	near
	cmp	[bp].p_bl, _SET_KEYPAD_MODE	;Valid function call?
	ja	K_KP_err			;No, return error code.
	je	K_set_KP
	mov	al, [keypad_mode]		;Return keypad mode.
	mov	[bp].p_dl, al
	ret

K_set_KP:
	cmp	[bp].p_dl, _NORMAL_KEYPAD_MODE	;Set keypad mode to normal?
	je	K_KP_ok_ret			;Yes, go set mode indicator.
	cmp	[bp].p_dl, _GRAPHIC_KEYPAD_MODE	;Set to normal?
	jne	K_KP_para_err  			;No, bad parameter.

K_KP_ok_ret:
	mov	al, [bp].p_dl
	mov	[keypad_mode], al
K_KP_ret:
	ret

K_KP_para_err:
	mov	[return_code], ERR_BAD_PARM
	ret

K_KP_err:
	mov	[return_code], ERR_BAD_FUNC
	ret
K_select_special_keypad_mode	endp

Subttl		Select thai KB mappings
Page
;============================================================================
;
;	K_select_thai_KB_mappings
;
;	Purpose: Select keyboard mapping for thai characters.
;
;	Input:	AH = e7h     ->	TSM mux #
;		BH = 2	     ->	TKM channel #
;		AL = 6	     -> Select thai KB mappings
;
;	Case:	BL = 0	     ->	Select Patachote KB mapping.
;				Return: AH = error code
;
;	Case:	BL = 1	     -> Select Gesmanee KB mapping
;				Return: AH = error code
;
;	Case:	BL = 2	     -> Select user supplied KB mapping.
;				DS:SI = Seg:offset of thai keyboard mapping
;					table to used.
;				CX    = scan code for special thai character keys
;				        CH = scan code of SALA-A ('à') key
;					CL = scan code of thai 0 ('ð') key
;				Return: AH = error code
;
;	Note: A mapping table should contain 53 entries,
;	      supplying ASCII code mappings to scan code 1 - 53.
;	      The first entry supplies ASCII code mappings
;	      for KB scan code 1, the second for 2, and so on.
;	      Each table entry consists of 2 data bytes. The
;	      first byte is the ASCII code mapping for non-shift state,
;	      the second is the ASCII code mapping for shift state.
;	      The supplied mapping table is therefore 106 bytes long.
;	      Data in the supplied table will be copied to
;	      an internal system table for use.
;
;============================================================================
K_select_thai_KB_mappings	proc	near
	mov	bl, [bp].p_bl
	cmp	bl, KB_LAYOUT_TBL_SZ		; LEGAL LAYOUT TABLE SPECIFIED?
	jae	K_layout_err			; No, return error code.
	mov	[current_kb_convert_tbl_no], bl
	cmp	bl, _USER_DEFINED_MAPPINGS	; SELECT USER'S MAPPINGS?
	jne	K_layout_1			; No, skip ahead

	mov	cx, [bp].p_cx			;copy special keys' scan codes
	mov	[user_kb_sala_a_scan_code], ch
	mov	[user_kb_thai_0_scan_code], cl

	;	Copy user mappings data into convert table.

	mov	cx, cs
	mov	es, cx
	push	ds
	mov	si, [bp].p_si
	mov	ds, [bp].p_ds
	lea	di, user_kb_convert_table
	mov	cx, CONVERT_TABLE_SZ
	cld
	rep	movsw
	pop	ds

K_layout_1:				; SETUP TO USE SPECIFIED KB
	xor	bh, bh			;  LAYOUT IN THAI CHAR CODE
	shl	bx, 1			;  CONVERSION.
	mov	bx, kb_layout_table[bx]
	mov	[current_kb_convert_tbl], bx
	ret

K_layout_err:
	mov	[return_code], ERR_BAD_FUNC
	ret
K_select_thai_KB_mappings	endp

Subttl		Enable KB hot keys
Page
;============================================================================
;
;	K_enable_kb_hot_keys
;
;	Purpose: 1) Get status of enabled hot keys.
;		 2) Enable or disable various keyboard hot keys
;
;	Input:	AH = e7h     ->	TSM mux #
;		BH = 2	     ->	TKM channel #
;		AL = 7	     ->	Enable KB hot keys
;
;	Case:	BL = 0	     ->	GET ENABLED KB HOT KEYS STATUS
;				Return: AH = error code
;					DX = Enabled keyboard hot keys status word.
;			    		     (See below for bit mapping.)
;
;	Case:	BL = 1	     ->	ENABLE KB HOT KEYS
;				DX = ENABLE MASK
;		       			BIT 0 = 1   Enable Next-video-CG-font hot key
;					    1 = 1   Enable toggle-Thai-refresh-mode hot key
;					    2 = 1   Enable check-blank-mode hot key
;					    3 = 1   Enable Toggle-special-keypad-input-mode hot key
;				            4 = 1   Enable toggle-current-video-mode hot key
;				            5 = 1   Enable reserved-key-call hot key
;					BIT 6 - 15  Reserved. (set to 0)
;				Return: AH = error code
;
;============================================================================
K_enable_kb_hot_keys	proc	near
	cmp	[bp].p_bl, _ENABLE_HOT_KEYS
	ja	K_h_err
	je	K_h_enable
	mov	ax, [enabled_hot_keys]		;Return enabled hot-key status.
	mov	[bp].p_dx, ax
	ret

K_h_enable:					;Enable hot-keys.
	mov	ax, [bp].p_dx
	and	ax, 07fh
	and	[enabled_hot_keys], not 07fh
	or	[enabled_hot_keys], ax
	ret

K_h_err:
	mov	[return_code], ERR_BAD_FUNC
	ret
K_enable_kb_hot_keys	endp

Subttl		Enable KB features
Page
;============================================================================
;
;	K_enable_kb_features
;
;	Purpose: 1) Get kb features are enabled.
;		 2) Enable or disable various keyboard features
;
;	Input:	AH = e7h     ->	TSM mux #
;		AL = 8	     ->	Enable KB features
;		BH = 2	     ->	TKM channel #
;
;	Case:	BL = 0	     ->	GET ENABLED KB FEATURE STATUS
;				Return: AH = error code
;					DX = Enabled KB features status word
;			     		     (See below for bit mapping.)
;
;	Case:	BL = 1	     ->	ENABLE KB FEATURES
;				DX = ENABLE MASK
;					BIT 0	    Reserved (Not care)
;					    1 = 1   Enable Graphic Keypad feature
;					    2 = 1   Enable Thai Numeric Keypad feature
;					    3 = 1   Enable Keyboard Click feature
;					    4 	    Reserved (Not care)
;					    5 	    Reserved (Not care)
;					    6 = 1   Enable Zero scan code feature
;					BIT 7 - 15  Reserved. (set to 0)
;				Return: AH = error code
;
;============================================================================
K_enable_kb_features	proc	near
	cmp	[bp].p_bl, _ENABLE_KB_FEATURES
	ja	K_f_err
	je	K_f_enable
	mov	ax, [enabled_kb_features]
	mov	[bp].p_dx, ax
	ret

K_f_enable:
	mov	ax, [bp].p_dx
	and	ax, 04eh		;add enable zero scan code option
	and	[enabled_kb_features], not 04eh
	or	[enabled_kb_features], ax
	ret

K_f_err:
	mov	[return_code], ERR_BAD_FUNC
	ret
K_enable_kb_features	endp

Subttl		Enable extended buffer
Page
;============================================================================
;
;	K_enable_extended_buffer
;
;	Purpose: 1) Disable extended keyboard buffer feature.
;		    Discard any entries left in the extended buffer.
;		 2) Enable extended keyboard buffer feature.
;		    Reinitialized the extended buffer and
;		    set the limit on the # of entries it can hold.
;
;	Input:	AH = e7h     ->	TSM mux #
;		AL = 9	     ->	Enable extended buffer
;		BH = 2	     ->	TKM channel #
;
;	Case:	BL = 0	     ->	DISABLE EXTENDED KEYBOARD BUFFER
;				Return: AH = error code
;
;	Case:	BL = 1	     -> ENABLE EXTENDED KEYBOARD BUFFER
;				CX = Desired size of extended buffer
;				     (# entries, 1 to 128)
;				Return: AH = error code
;
; Note:	If the specified buffer size (in CX) is not within the allowable range 
;	then the maximum buffer size will be used.
;
;============================================================================
K_enable_extended_buffer	proc	near
	cmp	[bp].p_bl, _ENABLE_EXT_BUF
	ja	k_e_err
	je	K_e_1

	;	Disable extended buffer.

	and	[enabled_kb_features], not EXT_BUF_ENABLE
	xor	cx, cx
	jmp	K_e_4

	;	Enable extended keyboard buffer.
K_e_1:
	mov	cx, [bp].p_cx
	cmp	cx, 0			; Use max buffer size if specified
	je	K_e_2			; size is not within allowable range.
	cmp	cx, EXT_BUF_SZ
	jbe	K_e_3
K_e_2:
	mov	cx, EXT_BUF_SZ
K_e_3:
	or	[enabled_kb_features], EXT_BUF_ENABLE
	mov	[ext_buffer_size], cx
K_e_4:
	lea	bx, ext_buffer		; Set buffer size.
	mov	[ext_buffer_start], bx
	shl	cx, 1
	add	bx, cx
	mov	[ext_buffer_end], bx
	mov	[ext_buffer_cnt], 0	; Init. extended buffer.
	mov	bx, [ext_buffer_head]
	mov	[ext_buffer_tail], bx
	ret

K_e_err:
	mov	[return_code], ERR_BAD_FUNC
	ret
K_enable_extended_buffer	endp
;----------------------------------------------------------------------------
;       Test_TSM_menu                           ++zid/05/11/91
;       Purpose: Test ALT-HOME hot key has been pressed, Activate TSM menu
;		 as a response.
;	Input: None
;       Return: None;
;----------------------------------------------------------------------------
Test_tsm_menu   proc    near
                mov     ah,0e7h;    -> TSM mux #
                mov     BH,2  ;     -> TKM channel #
                mov     AL,0ah;     -> Enable TSM menu
                mov     bl,1
;	Case:	BL = 0	     ->	Disable TSM menu feature.
;				Return: None
;
;	Case:	BL = 1	     -> Enable TSM menu feature.
;				DS:SI = call address value to be used (SEG:OFFSET).
;				Return: None
                push    cs
                pop     ds
                mov     si,offset tsm_menu
                int     2fh
                ret
Test_tsm_menu   endp

Tsm_menu        proc    far
message1:       db      '//////Test+++$',0
                push    ds
                mov     ax,cs
                mov     ds,ax
                mov     si,offset message1
                cld
test_tsm_mnu00: lodsb
                cmp     al,0
                jz      test_tsm_menuX
                mov     ah,02
                int     21h
                jmp     test_tsm_mnu00
                pop     ds
test_tsm_menuX: ret
Tsm_menu   endp

Subttl          Enable TSM menu
Page
;============================================================================
;
;	K_enable_TSM_menu
;
;	Purpose: Enable/disable TSM menu feature.
;		 One keyboard key combination will be set aside as TSM menu hot key
;		 (ALT-HOME), which when enabled and pressed the
;		 supplied call address will be called as a response.
;
;	Input:	AH = e7h     ->	TSM mux #
;		BH = 2	     -> TKM channel #
;		AL = 0ah     -> Enable TSM menu
;
;	Case:	BL = 0	     ->	Disable TSM menu feature.
;				Return: None
;
;	Case:	BL = 1	     -> Enable TSM menu feature.
;				DS:SI = call address value to be used (SEG:OFFSET).
;				Return: None
;
;	Note : This feature should not be documented.
;
;============================================================================
K_enable_TSM_menu	proc	near
	cmp	[bp].p_bl, _TSM_MENU_ENABLE
	ja	K_menu_err
	je	K_enable_menu

	;	Disable TSM menu feature.
K_disable_menu:
	and	[enabled_kb_features], not TSM_MENU_ENABLE
	ret

	;	Enable TSM menu feature.
K_enable_menu:
	mov	ax, [bp].p_si
	mov	word ptr [TSM_menu_call_addr], ax
	mov	ax, [bp].p_ds
	mov	word ptr TSM_menu_call_addr[2], ax
	or	[enabled_kb_features], TSM_MENU_ENABLE
	ret

K_menu_err:
	mov	[return_code], ERR_BAD_FUNC
	ret
K_enable_TSM_menu	endp

;============================================================================
;
;	Check_KCB
;
;	Purpose: Check values in a KCB for validity
;	Input:	ES:DI <-- ptr to src KCB
;	Return:	CN <-- all ok
;		CY <-- illegal values found in src KCB
;============================================================================
check_KCB	proc	near
	cmp	es:[di].k_thai_mode, FALSE
	je	c_k_1
	cmp	es:[di].k_thai_mode, TRUE
	jne	c_k_err
c_k_1:
	cmp	es:[di].k_kb_lock_mode, _LOCK_IN_CURR
	ja	c_k_err
	cmp	es:[di].k_keypad_mode, _GRAPHIC_KEYPAD_MODE
	ja	c_k_err
	test	es:[di].k_enabled_kb_features, RESERVED_KEY_CALL_ENABLE
	jz	c_k_2
	cmp	word ptr es:[di].reserved_key_call_addr, 0
	je	c_k_err
	cmp	word ptr es:[di].reserved_key_call_addr + 2, 0
	je	c_k_err
c_k_2:
	test	es:[di].k_enabled_kb_features, TSM_MENU_ENABLE
	jz	c_k_3
	cmp	word ptr es:[di].TSM_menu_call_addr, 0
	je	c_k_err
	cmp	word ptr es:[di].TSM_menu_call_addr + 2, 0
	je	c_k_err
c_k_3:
	cmp	es:[di].k_current_kb_convert_tbl_no, KB_LAYOUT_TBL_SZ
	jae	c_k_err
	clc
	ret

c_k_err:
	stc
	ret
check_KCB	endp

;============================================================================
;
;	Init_from_KCB
;
;	Purpose: Initialize operation of keyboard drivers according to values
;		set in a src KCB
;	Input:	ES:DI <-- ptr to src KCB
;	Return: None
;============================================================================
init_from_KCB	proc	near
	mov	al, es:[di].k_thai_mode
	mov	[thai_mode], al
	mov	al, es:[di].k_kb_lock_mode
	mov	[kb_lock_mode], al
	cmp	al, _LOCK_IN_ENG
	je	i_k_0
	cmp	al, _LOCK_IN_THAI
	jne	i_k_1
	mov	[thai_mode], TRUE
	jmp	i_k_1
i_k_0:
	mov	[thai_mode], FALSE
i_k_1:
	mov	al, es:[di].k_keypad_mode
	mov	[keypad_mode], al

	mov	ax, es:[di].k_enabled_kb_features
	and	ax, 7fh
	mov	[enabled_kb_features], ax
	mov	ax, es:[di].k_enabled_hot_keys
	mov	[enabled_hot_keys], ax

	mov	al, es:[di].k_video_CG_font_key
	mov	[video_CG_font_key], al
	mov	al, es:[di].k_toggle_refresh_mode_key
	mov	[toggle_refresh_mode_key], al
	mov	al, es:[di].k_check_blank_mode_key
	mov	[check_blank_mode_key], al
	mov	al, es:[di].k_keypad_mode_key
	mov	[keypad_mode_key], al
	mov	al, es:[di].k_toggle_video_mode_key
	mov	[toggle_video_mode_key], al
	mov	al, es:[di].k_reserved_key
	mov	[reserved_key], al
	mov	al, es:[di].k_TSM_menu_key
	mov	[TSM_menu_key], al

	mov	ax, word ptr es:[di].k_reserved_key_call_addr
	mov	word ptr [reserved_key_call_addr], ax
	mov	ax, word ptr es:[di].k_reserved_key_call_addr + 2
	mov	word ptr reserved_key_call_addr[2], ax
	mov	ax, word ptr es:[di].k_TSM_menu_call_addr
	mov	word ptr [TSM_menu_call_addr], ax
	mov	ax, word ptr es:[di].k_TSM_menu_call_addr + 2
	mov	word ptr TSM_menu_call_addr[2], ax

	mov	bl, es:[di].k_current_kb_convert_tbl_no
	mov	[current_kb_convert_tbl_no], bl
	xor	bh, bh
	shl	bx, 1
	mov	bx, kb_layout_table[bx]
	mov	[current_kb_convert_tbl], bx

	mov	ax, es:[di].k_click_duration
	mov	[click_duration], ax
	mov	ax, es:[di].k_click_tone
	mov	[click_tone], ax

	mov	cx, es:[di].k_ext_buffer_size
	mov	[ext_buffer_size], cx
	test	[enabled_kb_features], EXT_BUF_ENABLE
	jnz	i_k_3
	xor	cx, cx
	jmp	i_k_5
i_k_3:
	cmp	cx, 0
	je	i_k_4
	cmp	cx, EXT_BUF_SZ
	jbe	i_k_5
i_k_4:
	mov	cx, EXT_BUF_SZ
i_k_5:
	lea	bx, ext_buffer		; Set buffer size.
	mov	[ext_buffer_start], bx
	shl	cx, 1
	add	bx, cx
	mov	[ext_buffer_end], bx
	mov	[ext_buffer_cnt], 0	; Init. extended buffer.
	mov	bx, [ext_buffer_head]
	mov	[ext_buffer_tail], bx

	mov	al, es:[di].k_enabled_select_thai_keys
	test	al, 00001111b			;Any key enabled as select-thai key?
	jnz	init_from_KCB_6
	or	al, ENABLE_ALT_KEY		;atleast ALT key must be enabled.
init_from_KCB_6:
	mov	[enabled_select_thai_keys], al
	mov	ax, es:[di].k_spec_select_thai_key
	mov	[spec_select_thai_key], ax
	call	match_thai_scroll_lock_state
	
init_from_KCB_x:
	ret
init_from_KCB	endp

Subttl		Get/set KCB
Page
;============================================================================
;
;	K_get_set_KCB
;
;	Purpose: 1) To obtain current operational parameters of TSM keyboard driver.
;		 2) To set the operational parameters of TSM keyboard driver.
;		    Values in source PCB will be used to set operation of
;		    TSM keyboard driver.
;
;	Input:	AH = e7h  -> TSM mux #
;		BH = 2    -> TKM channel #
;		AL = 0bh  -> Get/set KCB
;
;	case:	BL = 0	  -> Get TSM's keyboard control block
;			     To obtain current operational parameters of
;			     TSM keyboard driver.
;			
;			     Return: AH = error code
;				     ES = segment of TSM's KCB.
;				     DI = offset of TSM's KCB.
;
;	case:	BL = 1    -> set keyboard control block
;			     DS = segment of source KCB
;			     SI = offset  of source KCB
;
;			     Return: AH = error code
;
;	Note: Contents of TSM's KCB should NOT be
;	      changed. If they are the result will be unpredictable.
;============================================================================
K_get_set_KCB	proc	near
	cmp	[bp].p_bl, _SET_KCB
	ja	K_KCB_err
	je	K_set_KCB
	mov	ax, cs
	mov	[bp].p_es, ax
	mov	[bp].p_di, offset kcb
	ret

K_set_KCB:
	mov	es, [bp].p_ds
	mov	di, [bp].p_si
	call	check_KCB
	jc	K_KCB_para_err
	call	init_from_KCB
	ret

K_KCB_para_err:
	mov	[return_code], ERR_BAD_PARM
	ret

K_KCB_err:
	mov	[return_code], ERR_BAD_FUNC
	ret
K_get_set_KCB	endp

Subttl		Keyboard I/O (int 16h)
PAGE
		;****************************************
		;	KEYBOARD_IO			*
		;	NEW KEYBOARD SERVICE INTERRUPT	*
		;		(INT 16H)		*
		;****************************************

;============================================================================
;
;	dses
;
;	Purpose: Set DS <-- TSM code segment
;		     ES <-- DOS keyboard bios_data segment.
;============================================================================
dses	proc	near
	push	ax
	mov	ax, cs
	mov	ds, ax
	mov	ax, bios_data
	mov	es, ax
	pop	ax
	ret
dses	endp

;============================================================================
;
;	adv_dos_buf_ptr
;
;	Purpose: Increment DOS kb buffer head/tail ptr by one entry.
;	Input: BX <-- current buffer ptr.
;	Return: BX <-- buffer ptr incremented.
;============================================================================
adv_dos_buf_ptr	proc	near
	assume	cs:code, ds:code, es:bios_data
	inc	bx
	inc	bx
	cmp	bx, es:[buffer_end]
	jne	ad_1
	mov	bx, es:[buffer_start]
ad_1:
	ret
adv_dos_buf_ptr	endp

;===========================================================================
;
;	dec_dos_buf_ptr
;
;	Purpose: Decrement DOS kb buffer head/tail ptr by one entry.
;	Input: BX <-- current buffer ptr.
;	Return: BX <-- buffer ptr decremented.
;============================================================================
dec_dos_buf_ptr	proc	near
	assume	cs:code, ds:code, es:bios_data
	cmp	bx, es:[buffer_start]
	jne	dd_1
	mov	bx, es:[buffer_end]
dd_1:
	dec	bx
	dec	bx
	ret
dec_dos_buf_ptr	endp

;============================================================================
;
;	adv_ext_buf_ptr
;
;	Purpose: Increment extended kb buffer head/tail ptr by one entry.
;	Input: BX <-- current extended buffer ptr.
;	Return: BX <-- extended buffer ptr incremented.
;============================================================================
adv_ext_buf_ptr	proc	near
	assume	cs:code, ds:code, es:bios_data
	inc	bx
	inc	bx
	cmp	bx, [ext_buffer_end]
	jne	ae_1
	mov	bx, [ext_buffer_start]
ae_1:
	ret
adv_ext_buf_ptr	endp

;============================================================================
;
;	get_dos_buf_cnt
;
;	Purpose: See how many entries are in DOS keyboard buffer.
;	Input: None.
;	Return: CX <-- # entries in DOS keyboard buffer.
;============================================================================
get_dos_buf_cnt	proc	near
	assume	cs:code, ds:code, es:bios_data
	mov	cx, es:[buffer_tail]
	cmp	cx, es:[buffer_head]
	jl	gdk_2
	sub	cx, es:[buffer_head]
	shr	cx, 1
	ret

gdk_2:	sub	cx, es:[buffer_start]
	push	bx
	mov	bx, es:[buffer_end]
	sub	bx, es:[buffer_head]
	add	cx, bx
	pop	bx
	shr	cx, 1
	ret
get_dos_buf_cnt	endp

;============================================================================
;
;	get_last_dos_buf_entry
;
;	Purpose: Return last entry in DOS keyboard buffer.
;	Input: None
;	Return: NZ    AX <-- last dos kb entry
;	      			AH <-- scan code
;				AL <-- ASCII code
;		      BX <-- buffer offset of last entry
;	  	ZR <-- No entry in buffer.
;============================================================================
get_last_dos_buf_entry	proc	near
	mov	bx, es:[buffer_tail]
	cmp	bx, es:[buffer_head]
	je	gl_ret			;if DOS buffer empty, return.
	call	dec_dos_buf_ptr
	mov	ax, es:[bx]
	or	bx, bx			;set return flag.
gl_ret:
	ret
get_last_dos_buf_entry	endp

;============================================================================
;
;	ins_ext_buf
;
;	Purpose: Insert an entry into extended keyboard buffer.
;		 (Append to end of queue).
;	Input: AX <-- entry value
;			AH <-- scan code
;			AL <-- ASCII code
;	Return: CY <-- buffer full
;		CN <-- operation successful.
;============================================================================
ins_ext_buf	proc	near
	push	bx
	push	si
	mov	bx, [ext_buffer_tail]
	mov	si, bx
	call	adv_ext_buf_ptr
	cmp	bx, [ext_buffer_head]
	je	ie_err_ret
	mov	[si], ax
	mov	[ext_buffer_tail], bx
	inc	[ext_buffer_cnt]
	clc
	jmp	ie_ret

ie_err_ret:
	stc
ie_ret:
	pop	si
	pop	bx
	ret
ins_ext_buf	endp

;============================================================================
;
;	ins_dos_buf
;
;	Purpose: Insert an entry into DOS keyboard buffer. (Append to end
;		 of queue).
;	Input: AX <-- entry value
;			AH <-- scan code
;			AL <-- ASCII code
;	Return: CY <-- buffer full
;		CN <-- operation successful.
;============================================================================
ins_dos_buf	proc	near
	push	bx
	push	si
	mov	bx, es:[buffer_tail]
	mov	si, bx
	call	adv_dos_buf_ptr
	cmp	bx, es:[buffer_head]
	je	id_err_ret

	mov	es:[si], ax
	mov	es:[buffer_tail], bx
	clc
	jmp	id_ret

id_err_ret:
	stc
id_ret:
	pop	si
	pop	bx
	ret
ins_dos_buf	endp

;============================================================================
;
;	shift_one_to_ext_buf
;
;	Purpose: Shift last entry of DOS keyboard to extended keyboard buffer.
;	Input: None.
;	Return: CY <-- extended keyboard buffer full
;		CN <-- operation successful.
;============================================================================
shift_one_to_ext_buf	proc	near
	push	ax
	push	bx
	call	get_last_dos_buf_entry
	jz	st_ok_ret
	call	ins_ext_buf
	jc	st_ret
	mov	es:[buffer_tail], bx
st_ok_ret:
	clc
st_ret:
	pop	bx
	pop	ax
	ret
shift_one_to_ext_buf	endp

;============================================================================
;
;	shift_from_ext_buf
;
;	Purpose: Shift entries in the extended keyboard buffer forward into
;		 DOS keyboard buffer.
;	Input: None.
;	Return: None
;============================================================================
shift_from_ext_buf	proc	near
	push	ax
	push	bx
	push	cx
	test	[enabled_kb_features], EXT_BUF_ENABLE
	jz	sf_ret

sf_1:
	cmp	[ext_buffer_cnt], 0	;Skip if no entries to shift.
	jle	sf_ret
	call	get_dos_buf_cnt
	cmp	cx, DOS_BUF_SZ - 2	;Done if # entries in DOS buffer >= 14.
	jge	sf_ret
	mov	bx, [ext_buffer_head]
	mov	ax, [bx]
	call	ins_dos_buf
	jc	sf_ret
	call	adv_ext_buf_ptr
	mov	[ext_buffer_head], bx
	dec	[ext_buffer_cnt]
	jmp	sf_1
sf_ret:
	pop	cx
	pop	bx
	pop	ax
	ret
shift_from_ext_buf	endp

;============================================================================
;
;	shift_one_from_ext_buf
;
;	Purpose: Shift one entry in the extended keyboard buffer forward into
;		 DOS keyboard buffer.
;	Input: None.
;	Return: None
;============================================================================
shift_one_from_ext_buf	proc	near
	push	ax
	push	bx

	cmp	[ext_buffer_cnt], 0	;Skip if no entries to shift.
	jle	sof_ret
	mov	bx, [ext_buffer_head]
	mov	ax, [bx]
	call	ins_dos_buf
	jc	sof_ret
	call	adv_ext_buf_ptr
	mov	[ext_buffer_head], bx
	dec	[ext_buffer_cnt]
sof_ret:
	pop	bx
	pop	ax
	ret
shift_one_from_ext_buf	endp

;============================================================================
;
;	prep_kb_buf_for_read
;
;	Purpose: Shift entries from extended keyboard buffer to DOS keyboard
;		 buffer to prepare for keyboard read or keystroke status check.
;	Input: None.
;	Return: None.
;============================================================================
prep_kb_buf_for_read	proc	near
	push	ds
	push	es
	call	dses			; DS <-- CS, ES <-- DATA
	call	shift_from_ext_buf
	pop	es
	pop	ds
	ret
prep_kb_buf_for_read	endp

;============================================================================
;
;	prep_kb_buf_for_input
;
;	Purpose: Shift an entry from DOS keyboard buffer to extended buffer
;		 to make room for additional input from keyboard.
;	Input: None
;	Return: None.
;============================================================================
prep_kb_buf_for_input	proc	near
	push	cx
	test	[enabled_kb_features], EXT_BUF_ENABLE
	jz	pi_ret
	call	get_dos_buf_cnt
	cmp	cx, DOS_BUF_SZ - 2
	jl	pi_1
	je	pi_ret
	
pi_0:
	call	shift_one_to_ext_buf
	pop	cx
	ret

pi_1:
	call	shift_from_ext_buf
pi_ret:
	pop	cx
	ret
prep_kb_buf_for_input	endp

;============================================================================
;
;	add_to_kb_buffer
;
;	Purpose: Append an character code/scan code pair to keyboard buffer.
;	Input: AX : AH <-- Scan code
;		      AL <-- ASCII code
;	Return: CY <-- buffer full
;		CN <-- operation successful.
;============================================================================
add_to_kb_buffer	proc	near
	assume	cs:code, ds:code, es:bios_data
	push	cx
	test	[enabled_kb_features], EXT_BUF_ENABLE
	jz	atb_3
	call	get_dos_buf_cnt
	cmp	cx, DOS_BUF_SZ - 2		;check # entries in DOS buffer.
	jl	atb_3
	je	atb_2

	;	DOS buffer full.
	;	This condition should only occur at
	;		1) All buffers full condition.
	;		2) At TSM installation.
	;	(Assume no other processes directly input into DOS KB buffer.)
	;	Try shifting last entry to extended buffer.

atb_1:
	call	shift_one_to_ext_buf
	jc	atb_ret			;buffers all full, return.

	;	# entries in DOS buf = 14
atb_2:
	call	ins_ext_buf		;Try add entry into extended buffer.
	jnc	atb_ret
	call	shift_one_from_ext_buf	;Ext. buffer full. Shift all entries
					;forward first.
	call	ins_ext_buf		;Then add entry into extended buffer.
	pop	cx
	ret

atb_3:
	call	ins_dos_buf		;Try add entry into DOS buffer.
atb_ret:
	pop	cx
	ret
add_to_kb_buffer	endp

;============================================================================
;
;	Convert_KB_entry
;
;	Purpose: Convert keyboard entry which have been encoded by int 9 handler
;		 (to solve characters 'ð' and 'à' problem) back to
;		what it should be.
;	Input:	AX <-- keyboard entry to be converted.
;			AH = scan code
;			AL = ASCII code
;	Return: AX <-- converted entry value
;
;	24/08/88	add option make zero scancode for compatible with
;			some applications
;
;============================================================================
convert_KB_entry	proc	near
	cmp	al, SPC_CODE		; CHECK ENTRY'S ASCII CODE
	jne	convert_KB_entry_z	; FOR ALTERED CODE.
	cmp	ah, KEYPAD_INS_KEY	;thai numeric 0 KEYPAD entry?
	je	convert_KB_entry_0
	cmp	cs:[current_kb_convert_tbl_no], 0
	jne	convert_KB_entry_3
	cmp	ah, KEY_17		; IS SCAN CODE THAT OF ASCII 0F0H (ð)?
	jne	convert_KB_entry_1

convert_KB_entry_0:
	mov	al, T_ZERO		; CHAR IS REALLY 0F0H.
	xor	ah, ah
	ret

convert_KB_entry_1:
	cmp	ah, KEY_35		; IS SCAN CODE THAT OF ASCII 0E0h (à)?
	jne	convert_KB_entry_x
convert_KB_entry_2:
	mov	al, SALA_A		; CHAR IS REALLY 0E0H.
	xor	ah, ah
	ret

convert_KB_entry_3:
	cmp	cs:[current_kb_convert_tbl_no], 1
	jne	convert_KB_entry_4
	cmp	ah, KEY_39
	je	convert_KB_entry_2
	ret

convert_KB_entry_4:
	cmp	cs:[current_kb_convert_tbl_no], 2
	jne	convert_KB_entry_x
	cmp	ah, cs:[user_kb_sala_a_scan_code]
	je	convert_KB_entry_2
	cmp	ah, cs:[user_kb_thai_0_scan_code]
	je	convert_KB_entry_0

convert_KB_entry_x:
	ret
convert_KB_entry_z:
	test	cs:[enabled_kb_features],ZERO_SCAN_CODE_ENABLE	
	jz	convert_KB_entry_x	;if option not available

	test	al,80h			;use zero scan for extened character
	jz	convert_KB_entry_x	;if it normal exit

	cmp	al,0E0h			;check extended code	
	je	convert_KB_entry_x	

	xor	ah,ah			;zero scan code
	ret
convert_KB_entry	endp


Subttl		New keyboard service interrupt (int 16h)
PAGE
;============================================================================
;	new keyboard service interrupt (int 16h )
;
; Functions of INT 16H (PC's)
;	(AH) = 00H	Keyboard Read
;	(AH) = 01H	Keystroke Status
;	(AH) = 02H	Shift Status
;
; Addtional functions of INT 16H (PS/2's)
;	(AH) = 03H	Set Typematic Rate
;	(AH) = 05H	Keyboard Write
;	(AH) = 10H	Extended Keyboard Read
;	(AH) = 11H	Extended Keystroke Status
;	(AH) = 12H	Extended Shift Status
;
; New functions implemented:
;
;	(AH) = 'S'	return KB input mode (THAI/ENGLISH) in AH
;				and the current KB shift status in AL.
;			( similar to function (AH) =2, but this
;			  also return the current keyboard input mode
;			  in AH
;			  Note: return values
;				AL <-- [KB_FLAG]
;				AH <-- 0 MEANS KB INPUT MODE IS ENGLISH
;				       not 0   KB INPUT MODE IS THAI).
;			
; Altered functions:
;	(AH) = 0	read the next character struck from the KB.
;			Return: AL <-- ASCII code
;				AH <-- Scan code.
;	(AH) = 1	set the Z flag to indicate if an ASCII
;			character is available to be read.
;			(ZF) = 1 -- no code available.
;			(ZF) = 0 -- code is available.
;			if code is available
;				(AL) <-- ASCII code
;				(AH) <-- Scan code
;	(AH) = 5	Keyboard write
;			Input: (CL) <-- ASCII character
;			       (CH) <-- Scan code
;			Return: (AL) <-- 00	Successful operation
;					 01	Buffer full.
;	(AH) = 10H	Extended keyboard read.
;			Return: AL <-- ASCII code
;				AH <-- Scan code.
;	(AH) = 11H	Extended keystroke status.
;			Return:	(ZF) = 1 -- no code available.
;				(ZF) = 0 -- code is available.
;				if code is available
;					(AL) <-- ASCII code
;					(AH) <-- Scan code
; ALL other registers unchanged.
;
; Note : (1) Functions 0, 1, 10h and 11h are also modified slightly to
;	     allow 2 ASCII codes, 0E0h and 0F0h, (sala-a and thai numeric zero
;	     to be entered from the KB while in THAI mode.
;	     DOS 3.3 int 16h seems to have reserved the ASCII code
;	     0F0h and 0E0H (ð and à) for some special purposes which
;	     is unclear at the moment. so the new int 9 will assign
;	     different codes for the 2 ASCII characters.
;	     The code used for both is 080h. Steps to convert the
;	     assigned code back to their correct ASCII codes will be included
;	     in this new int 16h. (using the unchanged scan codes).
;	 (2) Function 5 is modified so it will work with the larger TSM 
;	     keyboard buffer.
;		
;============================================================================
keyboard_io	proc	far
	assume	cs:code
	sti				; ENABLE INTERRUPTS
	cmp	ah, KB_READ		; READ NEXT CHAR FUNCTION?
	je	ki_read_char
	cmp	ah, KEYSTROKE_STATUS	; CHECK CHAR AVAILABILITY FUNC.?
	je	ki_check_buffer
	cmp	ah, KB_WRITE		; KB WRITE FUNCTION?
	je	ki_write
	cmp	ah, EXT_KB_READ		; Extended KB read?
	je	ki_read_char
	cmp	ah,EXT_KEYSTROKE_STATUS	; Extended keystoke status?
	je	ki_check_buffer
	cmp	ah, STATUS_FUNC		; CHECK THAI INPUT STATUS?
	je	ki_thai_status

	jmp	cs:[old_kb_io_vector]	; CALL OLD INT 16H
	;	read next char from keyboard.
	;	Must check result so that
	;		1) 80h ASCII code with scan code = 10h convert to 0f0h
	;		2) 80h ASCII code with scan code = 22h convert to 0e0h

ki_read_char:
	call	prep_kb_buf_for_read
	pushf
	call	cs:[old_kb_io_vector]	; CALL OLD INT 16H
	call	convert_KB_entry
	iret

	;------- WRITE CHAR IN KB BUFFER.

ki_write:
	push	ds
	push	es

	push	ax
	call	dses			; DS <-- CS, ES <-- DATA
	call	shift_from_ext_buf
	mov	ax, cx
	call	add_to_kb_buffer
	pop	ax
	mov	al, SUCCESSFUL
	jnc	ki_w_1
	mov	al, BUFFER_FULL
ki_w_1:
	pop	es
	pop	ds
	iret
	
	;------- GET INPUT MODE STATUS

ki_thai_status:				; RETURN CURRENT KEYBOARD INPUT MODE
	assume	cs:code, ds:bios_data
	push	ds			; AND CURRENT SHIFT STATUS.
	mov	ax, bios_data
	mov	ds, ax
	mov	al, [kb_flag]
	mov	ah, cs:[thai_mode]
	pop	ds
	iret

	;	see if char avail to be read from keyboard.
	;	Must check result so that
	;		1) 80h ASCII code with scan code = 10h convert to 0f0h
	;		2) 80h ASCII code with scan code = 22h convert to 0e0h

ki_check_buffer:
	call	prep_kb_buf_for_read
	pushf
	call	cs:[old_kb_io_vector]	; CALL OLD INT 16H
	pushf				; SAVE RETURN FLAG FROM OLD INT 16H
	call	convert_KB_entry
	popf				; RESTORE RETURN FLAG FROM OLD INT 16H
	ret	2			; RETURN TO CALLER.
keyboard_io	endp

comment	*

;============================================================================
;
;	convert_to_print_num
;
;	Input : AL <-- value 1 to 15
;	Return: AL <-- print code equivalent
;============================================================================
convert_to_print_num	proc	near
	and	al, 0fh
	cmp	al, 9
	jbe	cpn_1
	add	al, 7
cpn_1:
	add	al, 30h
	ret
convert_to_print_num	endp

;============================================================================
;
;	display_num
;	Input:	AL <-- # (1 - 15)
;		ES:BX <-- video ram offset
;============================================================================
display_num	proc	near
	push	ax
	push	cx
	push	ax
	and	al, 0f0h
	mov	cl, 4
	shr	al, cl
	call	convert_to_print_num
	mov	ah, NORMAL_ATTR
	mov	es:[bx], ax
	pop	ax
	and	al, 0fh
	call	convert_to_print_num
	mov	ah, NORMAL_ATTR
	mov	es:[bx + 2], ax

	pop	cx
	pop	ax
	ret
display_num	endp

;============================================================================
;
;	display_char
;
;	Input:	AL <-- char
;		ES:BX <-- video ram offset
;============================================================================
display_char	proc	near
	push	ax
	mov	ah, NORMAL_ATTR
	mov	es:[bx], ax
	pop	ax
	ret
display_char	endp

;============================================================================
;
;	display_dos_buffer
;
;	Input: ES:BX <-- video ram offset
;============================================================================
display_dos_buffer	proc	near
	push	ax
	push	bx
	push	cx
	push	si
	push	ds
	mov	ax, bios_data
	mov	ds, ax
	mov	cx, 7
	lea	si, kb_flag
	cld
ddb_1:
	lodsb
	call	display_num
	add	bx, 4
	mov	al, 0
	call	display_char
	add	bx, 2
	call	display_char
	add	bx, 2
	loop	ddb_1

	mov	cx, DOS_BUF_SZ
ddb_2:
	lodsb
	call	display_num
	add	bx, 4
	call	display_char
	add	bx, 2
	mov	al, 0
	call	display_char
	add	bx, 2

	lodsb
	call	display_num
	add	bx, 4
	mov	al, 0
	call	display_char
	add	bx, 2
	call	display_char
	add	bx, 2
	loop	ddb_2

	pop	ds
	pop	si
	pop	cx
	pop	bx
	pop	ax
	ret
display_dos_buffer	endp

;============================================================================
;
;	display_ext_buffer
;
;	Input: ES:BX <-- video ram offset
;============================================================================
display_ext_buffer	proc	near
	push	ax
	push	bx
	push	cx
	push	si
	push	ds
	mov	ax, cs
	mov	ds, ax
	mov	cx, 10
	lea	si, ext_buffer_head
	cld
de_1:
	lodsb
	call	display_num
	add	bx, 4
	mov	al, 0
	call	display_char
	add	bx, 2
	call	display_char
	add	bx, 2
	loop	de_1

	mov	cx, EXT_BUF_SZ
	lea	si, ext_buffer
de_2:
	lodsb
	call	display_num
	add	bx, 4
	call	display_char
	add	bx, 2
	mov	al, 0
	call	display_char
	add	bx, 2

	lodsb
	call	display_num
	add	bx, 4
	mov	al, 0
	call	display_char
	add	bx, 2
	call	display_char
	add	bx, 2
	loop	de_2

	pop	ds
	pop	si
	pop	cx
	pop	bx
	pop	ax
	ret
display_ext_buffer	endp

;============================================================================
;
;	display_kb_buffer
;
;	Purpose: Display contents of keyboard buffers.
;	Input: BX <-- screen offset
;	Return: None.
;============================================================================
display_kb_buffer	proc	near
	push	ax
	push	bx
	push	es
     	cmp	cs:[keypad_mode], _GRAPHIC_KEYPAD_MODE
	jne	dkb_1
	mov	ax, VIDEO_RAM
	mov	es, ax
	shl	bx, 1
	call	display_dos_buffer
	add	bx, 320
	call	display_ext_buffer
dkb_1:
	pop	es
	pop	bx
	pop	ax
	ret
display_kb_buffer	endp

;============================================================================
;
;	display_kb_status
;============================================================================
display_kb_status	proc	near
	push	ax
	push	bx
	push	ds
	push	es
     	cmp	cs:[keypad_mode], _GRAPHIC_KEYPAD_MODE
	jne	dk_ret
	mov	ax, VIDEO_RAM
	mov	ds, ax
	mov	ax, bios_data
	mov	es, ax
	mov	bx, 80
	mov	al, cs:[prev_kb_flag]
	and	al, 0FH
	cmp	al, 9
	jbe	dk_0
	add	al, 7
dk_0:
	add	al, 30h
	mov	ah, REVERSE_ATTR
	mov	[bx], ax
	mov	al, cs:[prev_kb_flag_1]
	shr	al,1
	shr	al,1
	shr	al,1
	shr	al,1
	and 	al, 0fh
	cmp	al, 9
	jbe	dk_1
	add	al, 7
dk_1:
	add	al, 30h
	mov	ah, REVERSE_ATTR
	mov	[bx + 2], ax
	mov	al, es:[kb_flag]
	and	al, 0fh
	cmp	al, 9
	jbe	dk_2
	add	al, 7
dk_2:
	add	al, 30h
	mov	ah, REVERSE_ATTR
	mov	[bx + 4], ax
	mov	al, es:[kb_flag_1]
	shr	al,1
	shr	al,1
	shr	al,1
	shr	al,1
	and 	al, 0fh
	cmp	al, 9
	jbe	dk_3
	add	al, 7
dk_3:
	add	al, 30h
	mov	ah, REVERSE_ATTR
	mov	[bx + 6], ax
dk_ret:
	pop	es
	pop	ds
	pop	bx
	pop	ax
	ret
display_kb_status	endp

;============================================================================
;
;	marker
;============================================================================
marker	proc	near
	push	ax
	push	bx
	push	ds
     	cmp	cs:[keypad_mode], _GRAPHIC_KEYPAD_MODE
	jne	m_2
	jmp	m_1
dummy	db	0a1h
m_1:
	mov	ax, VIDEO_RAM
	mov	ds, ax
	xor	bx, bx
	mov	ah, REVERSE_ATTR
	mov	al, cs:[dummy]
	mov	[bx], ax
	inc	cs:[dummy]
	cmp	cs:[dummy], 0b1h
	jbe	m_2
	mov	cs:[dummy], 0a1h
m_2:
	pop	ds
	pop	bx
	pop	ax
	ret
marker	endp

;============================================================================
;
;	marker1
;============================================================================
marker1	proc	near
	push	ax
	push	bx
	push	ds
;     	cmp	cs:[keypad_mode], _GRAPHIC_KEYPAD_MODE
;	jne	m1_2
	jmp	m1_1
dummy1	db	0a1h
m1_1:
	mov	ax, VIDEO_RAM
	mov	ds, ax
	xor	bx, bx
	mov	ah, REVERSE_ATTR
	mov	al, cs:[dummy1]
	mov	[bx + 160], ax
	inc	cs:[dummy1]
	cmp	cs:[dummy1], 0b1h
	jbe	m1_2
	mov	cs:[dummy1], 0a1h
m1_2:
	pop	ds
	pop	bx
	pop	ax
	ret
marker1	endp

;============================================================================
;
;	marker2
;
;	Input: AH <-- scan code
;============================================================================
marker2	proc	near
	push	ax
	push	bx
	push	ds
     	cmp	cs:[keypad_mode], _GRAPHIC_KEYPAD_MODE
	jne	m2_2
	mov	bx, VIDEO_RAM
	mov	ds, bx
	xor	bx, bx
	mov	al, REVERSE_ATTR
	xchg	ah, al
	mov	[bx + 320], ax
m2_2:
	pop	ds
	pop	bx
	pop	ax
	ret
marker2	endp

;============================================================================
;
;	marker3
;
;	Input: AH <-- scan code
;============================================================================
marker3	proc	near
	push	ax
	push	bx
	push	ds
;     	cmp	cs:[keypad_mode], _GRAPHIC_KEYPAD_MODE
;	jne	m3_1
	mov	bx, VIDEO_RAM
	mov	ds, bx
	xor	bx, bx
	mov	al, REVERSE_ATTR
	xchg	ah, al
	mov	[bx + 480], ax

	call	marker1
m3_1:
	pop	ds
	pop	bx
	pop	ax
	ret
marker3	endp

display_kb_buffer	proc	near
	ret
display_kb_buffer	endp

display_kb_status	proc	near
	ret
display_kb_status	endp

marker	proc	near
	ret
marker	endp

marker1	proc	near
	ret
marker1	endp

;-------------------------------
; Input: AH <-- scan code

marker2	proc	near
	ret
marker2	endp

;-------------------------------
; Input: AH <-- scan code

marker3	proc	near
	ret
marker3	endp

	*

;============================================================================
;
;	choose_next_video_CG_font
;
;	Purpose: Toggle the character generator's font between THAI and ENGLISH.
;	Input: None.
;	Return: None.
;============================================================================
choose_next_video_CG_font	proc	near
	assume	cs:code, ds:code
	test	[enabled_hot_keys], FONT_KEY_ENABLE
	jz	cn_ret
	cmp	[tsm_engaged], TRUE		; IF TSM BUSY, SKIP
	je	cn_ret				; TO PREVENT CALL OVERLAPPING.

	;	Call TSM function for choosing next video CG font.

	mov	[tsm_engaged], TRUE		; INDICATE TSM NOW BUSY
	push	ax
	push	bx
	mov	ah, _TSM_MUX_NUM
	mov	bh, _TVM_CHANNEL_NUM
	mov	al, _V_CG_FONT
	mov	bl, _TOGGLE_FONT_MODE
	int	MULTIPLEXER_INT
	pop	bx
	pop	ax
	mov	[tsm_engaged], FALSE		; CLEAR BUSY FLAG

cn_ret:
	ret
choose_next_video_CG_font	endp

;============================================================================
;
;	toggle_video_refresh_mode
;
;	Purpose: Toggle the video display mode between english and thai refresh modes.
;	Input: None.
;	Return: None.
;============================================================================
toggle_video_refresh_mode	proc	near
	test	[enabled_hot_keys], REFRESH_KEY_ENABLE
	jz	tv_ret
	cmp	[tsm_engaged], TRUE		; SKIP IF TSM BUSY.
	je	tv_ret				; TO PREVENT CALL OVERLAPPING.

	;	Call TSM function for toggling thai refresh mode.

	mov	[tsm_engaged], TRUE		; SET BUSY FLAG
	push	ax
	push	bx
	mov	ah, _TSM_MUX_NUM
	mov	bh, _TVM_CHANNEL_NUM
	mov	al, _V_MODE
	mov	bl, _TOGGLE_VIDEO_MODE
	int	MULTIPLEXER_INT
	pop	bx
	pop	ax
	mov	[tsm_engaged], FALSE		; CLEAR BUSY FLAG

tv_ret:
	ret
toggle_video_refresh_mode	endp

;============================================================================
;
;	toggle_check_blank_mode
;
;	Purpose: Toggle the check blank mode of the THAI REFRESH video mode.
;	Input: None.
;	Return: None.
;============================================================================
toggle_check_blank_mode	proc	near
	test	[enabled_hot_keys], CHECK_BLANK_KEY_ENABLE
	jz	tcb_ret
	cmp	[tsm_engaged], TRUE		; SKIP IF TSM BUSY.
	je	tcb_ret				; TO PREVENT CALL OVERLAPPING.
	mov	[tsm_engaged], TRUE		; SET BUSY FLAG
	push	ax
	push	bx
	mov	ah, _TSM_MUX_NUM
	mov	bh, _TVM_CHANNEL_NUM
	mov	al, _V_CHECK_BLANK
	mov	bl, _TOGGLE_CHECK_BLANK_MODE
	int	MULTIPLEXER_INT
	pop	bx
	pop	ax
	mov	[tsm_engaged], FALSE		; CLEAR BUSY FLAG

tcb_ret:
	ret
toggle_check_blank_mode	endp

;============================================================================
;
;	toggle_video_mode
;
;	Purpose: Toggle the video display mode between normal and current
;		 display modes.
;	Input: None.
;	Return: None.
;============================================================================
toggle_video_mode	proc	near
	test	[enabled_hot_keys], VIDEO_MODE_KEY_ENABLE
	jz	tvm_ret
	cmp	[tsm_engaged], TRUE		; SKIP IF TSM BUSY.
	je	tvm_ret				; TO PREVENT CALL OVERLAPPING.

	;	Call TSM function for toggling current video mode

	mov	[tsm_engaged], TRUE		; SET BUSY FLAG
	push	ax
	push	bx
	mov	ah, _TSM_MUX_NUM
	mov	bh, _TVM_CHANNEL_NUM
	mov	al, _V_DEBUG_SUPPORT
	mov	bl, _TOGGLE_SCREEN
	int	MULTIPLEXER_INT
	pop	bx
	pop	ax
	mov	[tsm_engaged], FALSE		; CLEAR BUSY FLAG

tvm_ret:
	ret
toggle_video_mode	endp

;============================================================================
;
;	choose_next_keypad_mode
;
;	Purpose: Select the next keypad input mode.
;	Input: None.
;	Return: None.
;============================================================================
choose_next_keypad_mode	proc	near
	test	[enabled_hot_keys], KEYPAD_KEY_ENABLE
	jz	cnk_ret
	inc	[keypad_mode]
	cmp	[keypad_mode], _GRAPHIC_KEYPAD_MODE	;go past last mode?
	ja	cnk_ret_0				;Yes, set to first mode.

cnk_1:
	test	[enabled_kb_features], GRAPHIC_KEYPAD_ENABLE
	jnz	cnk_ret

cnk_ret_0:
	mov	[keypad_mode], _NORMAL_KEYPAD_MODE
cnk_ret:
	ret
choose_next_keypad_mode	endp

;============================================================================
;
;	make_reserved_key_call
;
;	Purpose: ALT-PG DN hot key has been pressed, make a reserved key call
;		 that has been set up as a response.
;	Input: None
;	Return: None
;============================================================================
make_reserved_key_call	proc	near
	test	[enabled_hot_keys], RESERVED_KEY_ENABLE
	jz	mr_ret
	test	[enabled_kb_features], RESERVED_KEY_CALL_ENABLE
	jz	mr_ret
	cmp	[tsm_engaged], TRUE		; SKIP IF TSM BUSY.
	je	mr_ret				; TO PREVENT CALL OVERLAPPING.

	mov	[tsm_engaged], TRUE		; SET BUSY FLAG
	mov	es:[alt_input], 0	;Zero alternate input value.
	call	dword ptr [reserved_key_call_addr]
	mov	[tsm_engaged], FALSE

mr_ret:
	ret
make_reserved_key_call	endp

;============================================================================
;
;	Activate_TSM_menu
;
;	Purpose: ALT-HOME hot key has been pressed, Activate TSM menu
;		 as a response.
;	Input: None
;	Return: None
;============================================================================
activate_TSM_menu	proc	near
	test	[enabled_hot_keys], TSM_MENU_KEY_ENABLE
	jz	am_ret
	test	[enabled_kb_features], TSM_MENU_ENABLE
	jz	am_ret
	cmp	[tsm_engaged], TRUE		; SKIP IF TSM BUSY.
	je	mr_ret				; TO PREVENT CALL OVERLAPPING.

	mov	[tsm_engaged], TRUE		; Set busy flag.
	mov	es:[alt_input], 0	;Zero alternate input value.
	call	dword ptr [TSM_menu_call_addr]
	mov	[tsm_engaged], FALSE

am_ret:
	ret
activate_TSM_menu	endp





;============================================================================
;
;	normalize_video_mode
;
;	Purpose: Reset video display mode to normal.
;============================================================================
normalize_video_mode	proc	near
	push	ax
	push	dx
	mov	al, 0
	mov	dx, VIDEO_PORT
	out	dx, al			; RESET VIDEO MODE TO NORMAL.
	mov	dx, VIDEO_PORT2
	mov	al, 40h			; Reset display page.
	out	dx, al
	mov	dx, VIDEO_PORT3
	mov	al, 0
	out	dx, al
	mov	dx, VIDEO_PORT4
	mov	al, 0
	out	dx, al
	mov	dx, MDA_INDEX		; For TGA PLUS only
	mov	al, 14h			; xMode  register
	out	dx, al
	inc	dx
	mov	al, 0			; select ROM font & 4k RamFont mode
	out	dx, al
	pop	dx
	pop	ax
	ret
normalize_video_mode	endp

;============================================================================
;
;	kb_click
;
;	Purpose: Generate a clicking sound.
;	Input: None
;	Return: None.
;============================================================================
kb_click	proc	near
	push	cx
	push	dx
	test	[enabled_kb_features], KB_CLICK_ENABLE
	jz	kc_ret
	mov	cx, [click_duration]
	mov	dx, [click_tone]
	cmp	[thai_mode], TRUE
	jne	kc_1
	shl	dx, 1
kc_1:
	call	make_sound
kc_ret:
	pop	dx
	pop	cx
	ret
kb_click	endp

;============================================================================
;
;	sound_error
;
;	Input: None
;	Return: None.
;============================================================================
sound_error	proc	near
	push	cx
	push	dx
	mov	cx, ERR_DURATION
	mov	dx, ERR_TONE
	call	make_sound
	pop	dx
	pop	cx
	ret
sound_error	endp

Subttl		Process scan code
Page
;============================================================================
;
;	process_scan_code
;
;	Purpose: ALT key is being held, check just received a break code.
;		 If it indicate that a TSM function is requested from keyboard
;		 thru a hot key then call the appropriate TSM function.
; 		 Note: All keypad hot keys are disabled when in NUM LOCK STATE.
;	Input: AH <-- Scan code. (with 7th bit cleared.)
;	Return: None
;============================================================================
process_scan_code	proc	near
	assume	cs:code, ds:code, es:bios_data
	cmp	[is_alt_hot_key], FALSE		;Possible ALT-HOT KEY?
	je	ps_ret				;No, skip.
	cmp	ah, [video_CG_font_key]		;ALT-LEFT SHIFT?
	jne	ps_1
	test	[prev_kb_flag], LEFT_SHIFT	;Skip if not first make.
	jnz	ps_ret
	test	es:[kb_flag], RIGHT_SHIFT
	jnz	ps_ret
	call	choose_next_video_CG_font
	ret

ps_1:
	cmp	ah, [toggle_refresh_mode_key]	;ALT-RIGHT SHIFT?
	jne	ps_2_0
	test	[prev_kb_flag], RIGHT_SHIFT	;Skip if not first make.
	jnz	ps_ret
	test	es:[kb_flag], LEFT_SHIFT
	jnz	ps_ret
	call	toggle_video_refresh_mode
ps_ret:
	ret

ps_2_0:
	test	es:[kb_flag], NUM_STATE		;Skip if in NUM LOCK state.
	jnz	ps_ret
	test	es:[kb_flag], LEFT_SHIFT + RIGHT_SHIFT
	jnz	ps_ret_1			;Skip if either left or right shift key
						;is being pressed.
	cmp	ah, [prev_scan_code]		;Skip if not first make.
	je	ps_ret_1
	cmp	ah, [check_blank_mode_key]
	jne	ps_3
	call	toggle_check_blank_mode
ps_ret_1_jmp:
	jmp	ps_ret_1

ps_3:
	cmp	ah, [keypad_mode_key]
	jne	ps_4
	call	choose_next_keypad_mode
	jmp	ps_ret_1

ps_4:
	cmp	ah, [toggle_video_mode_key]
	jne	ps_5
	call	toggle_video_mode
	jmp	ps_ret_1

ps_5:	cmp	ah, [reserved_key]
	jne	ps_6
	call	make_reserved_key_call
	jmp	ps_ret_1

ps_6:
	cmp	ah, [TSM_menu_key]
	jne	ps_7
	call	activate_TSM_menu
	jmp	ps_ret_1

ps_7:
	cmp	ah, KEYPAD_HOME_KEY	;Cancel effect on alternate input
	jb	ps_ret			;for all numeric keys of keypad.
	cmp	ah, KEYPAD_DEL_KEY
	ja	ps_ret

ps_ret_1:
	mov	es:[alt_input], 0	;Zero alternate input value.
	ret
process_scan_code	endp

;============================================================================
;
;	Toggle_KB_input_mode
;
;	Purpose: Toggle input mode of keyboard (thai/english).
;============================================================================
toggle_KB_input_mode	proc	near
	cmp	[kb_lock_mode], _UNLOCK	; IS KB INPUT MODE LOCKED?
	jne	toggle_KB_input_mode_x	; YES, RETURN

	not	[thai_mode]		; TOGGLE THAI MODE.
	call	kb_click		; Make clicking sound.

toggle_KB_input_mode_x:
	ret
toggle_KB_input_mode	endp

;============================================================================
;
;	Check_select_thai_key
;
;	Purpose: A break code has just been received see if it is a release
;		of an enabled select-thai key and take appropriate action
;		to set keyboard input mode.
;	Input:	AH <-- keyboard break code
;
;============================================================================
check_select_thai_key	proc	near
	assume	cs:code, ds:code, es:bios_data
	push	ax
	cmp	ah, 0e0h		;ALT Right just released?
	je	check_select_thai_key_x
	and	ah, 7fh			;clear 7th bit.
	cmp	ah, ALT_KEY		;ALT key just released?
	je	check_select_thai_key_0
	mov	[alt_struck_alone], FALSE
	jmp	check_select_thai_key_x

	;	ALT key just released.

check_select_thai_key_0:
	test	[enabled_select_thai_keys], ENABLE_ALT_KEY
	jz	check_select_thai_key_x
	cmp	[alt_struck_alone], TRUE
	jne	check_select_thai_key_x
	call	toggle_KB_input_mode
check_select_thai_key_x:
	pop	ax
	ret
check_select_thai_key	endp

;============================================================================
;
;	Check_select_thai_key2
;
;	Purpose: A keyboard entry has just been received see if it is a release
;		of an enabled select-thai key and take appropriate action
;		to set keyboard input mode.
;	Input:	Ax <-- keyboard entry
;			AH = scan code
;			AL = ASCII code
;	Return: CY <-- entry is from select-thai key
;
;============================================================================
check_select_thai_key2	proc	near
	assume	cs:code, ds:code, es:bios_data
	test	[enabled_select_thai_keys], ENABLE_ALT_KEY + ENABLE_SCROLL_LOCK_KEY
	jnz	check_select_thai_key2_x
	test	[enabled_select_thai_keys], ENABLE_ALT_SPACE_KEY
	jz	check_select_thai_key2_1	;ALT-SPACE BAR enabled as select-thai key?
	cmp	ax, SPACE_CODE			;entry received is from SPACE BAR?
	jne	check_select_thai_key2_x
	test	es:[kb_flag], ALT_SHIFT
	jz	check_select_thai_key2_x
	test	es:[kb_flag], CTL_SHIFT	+ LEFT_SHIFT + RIGHT_SHIFT	;Skip if CTRL-SHIFT key being pressed.
	jnz	check_select_thai_key2_x
	test	es:[kb_flag_1], SKEYS + INS_SHIFT	;Skip if NUM, SCROLL, SYS, CAPS &
	jnz	check_select_thai_key2_x		;INS shift keys being pressed.
				    		;ALT-SPACE BAR pressed alone.
check_select_thai_key2_0:
	call	toggle_KB_input_mode
	stc
	ret

check_select_thai_key2_1:
	test	[enabled_select_thai_keys], ENABLE_SPEC_SELECT_THAI_KEY
	jz	check_select_thai_key2_x
	cmp	ax, [spec_select_thai_key]	;special select-thai key enabled
	je	check_select_thai_key2_0		;Special select-thai key pressed.

check_select_thai_key2_x:
	clc
	ret
check_select_thai_key2	endp

;============================================================================
;
;	Check_scroll_lock_state
;
;	Purpose: Check to see if the state of SCROLL LOCK has just been changed.
;		If so and SCROLL LOCK is enabled as a select-thai key then
;		adjust keyboard input mode to SCROLL LOCK state.
;============================================================================
check_scroll_lock_state	proc	near
	assume	cs:code, ds:code, es:bios_data
	push	ax
	test	[enabled_select_thai_keys], ENABLE_ALT_KEY
	jnz	check_scroll_lock_state_x
	test	[enabled_select_thai_keys], ENABLE_SCROLL_LOCK_KEY
	jz	check_scroll_lock_state_x
	mov	al, [prev_kb_flag]		;see if SCROLL LOCK state has changed.
	xor	al, es:[kb_flag]
	test	al, SCROLL_STATE
	jz	check_scroll_lock_state_x	;No change.
	mov	al, es:[kb_flag]		;toggle input mode if needed
	xor	al, [thai_mode]
	test	al, SCROLL_STATE
	jz	check_scroll_lock_state_x	;input mode = SCROLL LOCK state no action needed
	call	toggle_KB_input_mode
check_scroll_lock_state_x:
	pop	ax
	ret
check_scroll_lock_state	endp

Subttl		Check shift keys
Page
;============================================================================
;
;	check_shift_keys
;
;	Input: [curr_scan_code] <-- scan code received with current activation of
;				    int 9h.
;	       [prev_scan_code] <-- scan code received at last int 9h activation.
;============================================================================
check_shift_keys	proc	near
	assume	cs:code, ds:code, es:bios_data
	push	ax
	mov	ah, [curr_scan_code]
	test	ah, 80h			;Break code received?
	jz	cs_make			;Skip if not.

	;	Break code received.
	;
	call	check_select_thai_key

cs_ret:
	pop	ax
	ret

	;	A make code just received.
cs_make:
	cmp	ah, ALT_KEY			;Skip if not ALT key
	jne	cs_m_1
	test	[prev_kb_flag], ALT_SHIFT	;Skip if not 1st make.
	jnz	cs_ret
						;Skip if any other shift keys
						;are begin pressed.
	test	es:[kb_flag], CTL_SHIFT + LEFT_SHIFT + RIGHT_SHIFT
	jnz	cs_ret
	test	es:[kb_flag_1], SKEYS + INS_SHIFT
	jnz	cs_ret
	mov	[alt_struck_alone], TRUE	;indicate ALT key begin pressed
						;alone.
	mov	[is_alt_hot_key], TRUE		;Indicate possible start of
						;Alt-hot key.
	pop	ax
	ret

cs_m_1:
	test	es:[kb_flag], ALT_SHIFT	;Skip if ALT key not being pressed.
	jz	cs_ret
	test	es:[kb_flag], CTL_SHIFT			;Skip if CTRL-SHIFT key being pressed.
	jnz	cs_ret
	test	es:[kb_flag_1], SKEYS + INS_SHIFT	;Skip if NUM, SCROLL, SYS, CAPS &
	jnz	cs_ret					;INS shift keys being pressed.
	call	process_scan_code
	pop	ax
	ret
check_shift_keys	endp

Subttl		Check NUM LOCK state
Page
;============================================================================
;
;	check_num_lock_state
;
;	Purpose: Check whether keyboard is in NUM LOCK state.
;	Input: None.
;	Return: CY <-- in NUM LOCK state.
;============================================================================
check_num_lock_state	proc	near
	assume	cs:code, ds:code, es:bios_data
	test	es:[kb_flag], NUM_STATE
	jz	cnl_0
	test	es:[kb_flag], LEFT_SHIFT + RIGHT_SHIFT
	jnz	cnl_no
cnl_yes:
	stc
	ret

cnl_0:
	test	es:[kb_flag], LEFT_SHIFT + RIGHT_SHIFT
	jnz	cnl_yes
cnl_no:
	clc
	ret
check_num_lock_state	endp

Subttl		Convert KB input
Page
;============================================================================
;
;	convert_kb_input
;
;	Purpose: A scan code - ASCII code pair has just been added to keyboard 
;	 	 buffer
;		 For certain character codes:
;			If in THAI input mode then convert them to thai character.
;			If in graphic keypad mode then convert them to graphic character.
;	Input: AX <--  code to be converted.
;			 AH <-- scan code
;			 AL <-- ASCII code
;	Return: CY <-- discard code
;		CN <-- code converted
;			 AX <-- converted code
;============================================================================
convert_kb_input	proc	near
	assume	cs:code, ds:code, es:bios_data
	push	bx
	push	di

	call	check_select_thai_key2	;if entry is from select-thai key then
	jnc	ck_0			; discard entry.
	jmp	ck_ret
ck_0:
	test	es:[kb_flag], ALT_SHIFT + CTL_SHIFT	; IF ALTERNATE OR
	jnz	ck_ok_ret		; CTRL KEY IS BEING HELD DOWN THEN
					; NO CONVERTION ACTION REQUIRED.
	cmp	[thai_mode], TRUE	; IN THAI MODE?
	jne	ck_keypad		; NO, GO CHECK KEYPAD MODE
	cmp	ah, 35h			; IF CHAR'S SCAN CODE > 35H
	ja	ck_1			; THEN GO CHECK FOR KEYPAD INPUT
	cmp	ah, 0			; CODE WITH SCAN CODE = 0
	je	ck_ok_ret		; ALSO DOES NOT REQUIRE REMAPPING.

	;	REMAP ASCII CODE TO THAI CHARACTER.
	;	REMAPPING DEPENDS ON THE STATE OF CAPS LOCK AND
	;	THE STATE OF LEFT-SHIFT AND RIGHT-SHIFT KEYS.

	xor	bx, bx
	mov	bl, ah
	dec	bl
	shl	bx, 1
	test	es:[kb_flag], LEFT_SHIFT + RIGHT_SHIFT
	jz	ck_convert_to_thai
	inc	bx

ck_convert_to_thai:
	mov	di, [current_kb_convert_tbl]
	mov	al, [bx + di]
	cmp	al, -1			; Is code undefined?
	jne	ck_ok_ret		; No, return code.
	stc				; set return flag to discard code.
	jmp	ck_ret

ck_1:	;	in thai mode, convert keypad input to thai number if in
	;	NUM LOCK state.

	call	check_num_lock_state
	jnc	ck_ok_ret
	test	[enabled_kb_features], GRAPHIC_KEYPAD_ENABLE
	jz	ck_2
	cmp	[keypad_mode], _GRAPHIC_KEYPAD_MODE
	je	ck_graphic
ck_2:
	test	[enabled_kb_features], THAI_NUMERIC_KEYPAD_ENABLE
	jz	ck_ok_ret
	lea	bx, thai_numeric_tbl
	jmp	ck_keypad2

	;	Not in THAI input mode.
	;	Check for graphic keypad mode.

ck_keypad:
	test	[enabled_kb_features], GRAPHIC_KEYPAD_ENABLE
	jz	ck_ok_ret
	cmp	[keypad_mode], _GRAPHIC_KEYPAD_MODE
	jne	ck_ok_ret
	call	check_num_lock_state
	jnc	ck_ok_ret
ck_graphic:
	lea	bx, thai_graphic_tbl

ck_keypad2:
	cmp	ah, 47h
	jb	ck_ok_ret
	cmp	ah, 53h
	ja	ck_ok_ret
	cmp	al, 0e0h
	je	ck_ok_ret	; Skip if input is from a cursor key.
	mov	al, ah
	sub	al, 47h
	xlat

ck_ok_ret:
	clc			; Set ok return flag.
ck_ret:
	pop	di
	pop	bx
	ret
convert_kb_input	endp

comment	*

check_kb_sequence	proc	near
	push	bx
	push	ax
	mov	bx,0
	mov	bl,al
	mov	al,cs:[thai_disp_seq_table+bx]

	cmp	al,SEQ_G01
	je	kb_seq_right
	cmp	al,SEQ_G03
	je	kb_seq_right

	mov	bl,cs:[prev_ASCII_code]
	mov	bl,cs:[thai_disp_seq_table+bx]
	and	bl,00001111b
	shl	bl,1
	shl	bl,1
	shl	bl,1
	shl	bl,1
	and	al,bl
	jz	kb_seq_wrong
kb_seq_right:
	clc
	pop	ax
	mov	cs:[prev_ASCII_code],al
	pop	bx
	ret
kb_seq_wrong:
	call	sound_error
	stc
	pop	ax
	pop	bx
	ret
check_kb_sequence	endp

	*

Subttl		Keyboard interrupt (int 9)
Page
		;****************************************
		;	KB_INT				*
		;	NEW KEYBOARD INTERRUPT HANDLER	*
		;		(INT 9H)		*
		;****************************************

;===========================================================================
;
;	New keyboard interrupt (int 9)
;
;	THE NEW KEYBOARD INTERRUPT WILL PROVIDE SEVERAL HOT-KEYS
;	TO ALLOW
;		1) SWITCHING OF KEYBOARD MODE BETWEEN THAI & ENGLISH MODE.
;		   (BY PRESSING ALT KEY)
;		2) SWITCHING OF VIDEO DISPLAY MODE BETWEEN
;		   THAI 8-LINE OR 25-LINE DISPLAY.
;		   (THROUGH ALT-RIGHT SHIFT KEY COMBINATION, BY PRESSING
;		   BOTH AT THE SAME TIME THEN LET GO).
;		   THIS FUNCTION WILL ACTUALLY CALL INT 2FH WHICH IS ASSUMED
;		   TO BE IMPLEMENTED BY ANOTHER RESIDENT PROGRAM.
;		3) SWITCHING OF VIDEO CHARACTER FONT BETWEEN THAI AND ENGLISH
;		   CHARACTER FONTS.
;		   (THROUGH ALT-LEFT SHIFT KEY COMBINATION, BY STRIKING
;		   BOTH KEYS AT THE SAME TIME THEN LET GO)
;		   AGAIN THIS FUNCTION WILL ACTUALLY CALL INT 2FH WHICH IS
;		   ASSUMED TO BE IMPLEMENTED BY ANOTHER RESIDENT PROGRAM.
;		4) TOGGLE CHECK BLANK OPERATION MODE OF THAI-25 REFRESH VIDEO
;		   MODE BETWEEN CHECK/UNCHECK STATE.
;		   (PRESSING ALT THEN INS KEY WILL TOGGLE THE STATE.)
;	NOTE:
;		IN THAI MODE, BECAUSE DOS 3.30'S INT 16H SEEMS TO IGNORE
;		TWO ASCII CODES, 0E0H AND 0F0H, FOR SOME UNKNOWN REASONS, SO
;		WHEN A CODE TO BE STORED IN THE KEYBOARD BUFFER IS ONE OF
;		OF THE TWO, THAIKEY WILL STORE 080H CODE IN THE BUFFER
;		INSTEAD. THE NEW INT 16H WHEN TAKING CHARACTER FROM THE BUFFER
;		WILL WATCH FOR THE ASCII CODE AND CHANGE IT BACK TO ITS TRUE
;		ASCII CODE.
;
;===========================================================================
keyboard_interrupt	proc	far
	assume	cs:code, ds:code, es:bios_data
	push	ax			; SAVE REGISTERS
	push	si
	push	ds
	push	es

	call	dses			; INIT ES REGISTER FOR ACCESS
					; TO SYSTEM KEYBOARD DATA AREA.
					; INIT DS FOR LOCAL DATA ACCESS
;;1120sxbug        cmp     [int9_busy],0
;;1120sxbug        je      ki_x
;;1120sxbug        jmp     ki_ret_x3
ki_x:
	mov	[int9_busy],1		; set busy

	mov	al,[curr_scan_code]
	mov	[prev_scan_code],al

	in	al,KB_DATA		; GET IN-COMING SCAN CODE
	mov	[curr_scan_code],al	; AND RECORD

	;
	;	Check Ctrl-Alt-Delete Key
	;
	cmp	al,DEL_KEY		; CHECK FOR CTL-ALT-DEL SEQUENCE
	jne	ki_0			; IF FOUND THEN INIT VIDEO PORT
	test	es:[kb_flag],ALT_SHIFT	; SO WHEN SYSTEM IS RESET
	jz	ki_0			; VIDEO DISPLAY WILL BE CORRECT
	test	es:[kb_flag],CTL_SHIFT	; IRREGARDLESS OF CURRENT
	jz	ki_0			; DISPLAY MODE.
	call	normalize_video_mode

ki_0:
	test	al,80h			; IS IT A BREAK CODE?
	jnz	ki_1			; JMP IF NOT
	cmp	al,ALT_KEY		; NOT BREAK CODE, IS IT ALT KEY CODE?
	je	ki_1			; SKIP IF YES
	mov	[alt_struck_alone],FALSE ; OTHERWISE SET FLAG TO INDICATE
					; THAT IF IN ALT STATE THEN THE ALT
					; KEY WAS NOT DEPRESSED ALONE.
ki_1:	
	call	prep_kb_buf_for_input
	mov	si,es:[buffer_tail]	; SAVE OLD BUFFER TAIL PTR.
	pushf				; CALL OLD INT 9
	call	[old_kb_int_vector]

	cmp	si,es:[buffer_tail]	; ANY NEW CHAR ENTERED?
	je	ki_check_shift_keys	; NO, JUST SHIFT KEYS PRESS/UNPRESS.
	mov	[is_alt_hot_key],FALSE	; If a new char is generated then it could
					; not be alt-hot key.
	mov	ax,es:[si]		; GET ENTER CHAR'S CODE
	mov	es:[buffer_tail],si	; Remove entry from buffer.
	cmp	[curr_scan_code],0e0h
	je	ki_ret2

	call	convert_kb_input	; Convert to thai if needed.
	jc	ki_ret			; If code is to be discarded then skip.

;	cmp	[thai_mode], TRUE	; IN THAI MODE?
;	jne	add_to_buff
;	clc
;	call	check_kb_sequence	; Check if Thai char sequence is right
;	jc	ki_ret_seq

;add_to_buff:
	call	add_to_kb_buffer	; Add converted code to keyboard buffer.
	jnc	ki_ret

;ki_ret_seq:
	call	sound_error
	jmp	ki_ret

ki_check_shift_keys:

	;	NO NEW CHAR WAS ENTERED FROM KEYBOARD.
	;	THIS INT 9 CALL WAS INITIATED BY
	;	1) A SHIFT KEY BEING STRUCK
	;          EX: CTRL, ALT, CAPS LOCK, LEFT SHIFT, RIGHT SHIFT
	;	       SCROLL LOCK, NUM LOCK AND INSERT.
	;	2) ANY KEY BEING RELEASED.
	;	3) ANY KEY HELD DOWN AND REPEAT CODES ARE RECEIVED FROM THE
	;	   KEYBOARD.

	call	check_shift_keys

ki_ret:
	call	check_scroll_lock_state
	cmp	[curr_scan_code],0e0h
	jne	ki_ret_x

ki_ret2:
	;	Handle 0E0H
	;
	mov	ah,es:[kb_flag]
	mov	al,[prev_kb_flag]
	and	ax,0303h
	cmp	ah,al
	je	ki_ret_x
	
	and	es:[kb_flag],NOT 3
	or	es:[kb_flag],al		
	
ki_ret_x:
	mov	al,es:[kb_flag]		; RECORD OLD KB_FLAG VALUE.
	mov	[prev_kb_flag],al
	mov	al,es:[kb_flag_1]	; RECORD OLD KB_FLAG_1 VALUE
	mov	[prev_kb_flag_1],al

ki_ret_x2:
	mov	[int9_busy],0
ki_ret_x3:
	pop	es
	pop	ds			; RESTORE REGISTERS.
	pop	si
	pop	ax
	iret
keyboard_interrupt	endp

code	ends
	end






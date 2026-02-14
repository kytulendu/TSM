;****************************************************************************
; FILE          KD-CONST.INC
; MODULE        KEYBOARD DRIVER
; CREATE BY     SAK  WONGTHANAKARN
; CREATE DATE   July 17, 1991
; MODIFY BY     -
; MODIFY DATE   -
; DESCRIPTION   Define keyboard driver constant.
;****************************************************************************

KB_SIZE      equ        16             ; Keyboad buffer size
BUFFER_FULL  equ        1              ; Keyboard buffer full 

; ASCII Character Set Equates.
;----------------------------------------------------------------------------
NUL       equ           000h           ;Null
BEL       equ           007h           ;Bell 
BS        equ           008h           ;Back space
HT        equ           009h           ;Horizontal tab
LF        equ           00Ah           ;Line feed
VT        equ           00Bh           ;Vertical tab
FF        equ           00Ch           ;Form feed
CR        equ           00Dh           ;Carriage return
SO        equ           00Eh           ;Shift out
SI_MODE   equ           00Fh           ;Shift in
DC1       equ           011h           ;Device control 1
DC2       equ           012h           ;Device control 2
DC3       equ           013h           ;Device control 3
DC4       equ           014h           ;Device control 4
CAN       equ           018h           ;Cancel
EM        equ           019h
EOF       equ           01Ah           ;End of file
_ESC      equ           01Bh           ;Escape
US        equ           01Fh
SPACE     equ           020h           ;Space bar
DEL       equ           07Fh           ;Delete

TAB       equ	009h           ;Horizontal tab
BLANK     equ	020h           ;Blank 
SPC_CODE  equ	080H           ;Use for representing SALA-A and

SALA_A                  equ              0E0H           ;Sala-a vowel.
T_ZERO                  equ              0F0H           ;Thai numeric zero.
SPC_CODE                equ              080H           ;Use for representing SALA-A and
                                                        ;thai numeric zero.
KEY_17                  equ              010H           ;Scan code of 'Q' key.
KEY_35                  equ              022H           ;Scan code of 'G' key.
KEY_39                  equ              026H           ;Scan code of 'L' key


; LOCK KEYBOARD STATUS
;----------------------------------------------------------------------------
UNLOCK                  equ              0


; KEYPAD MODES SUBFUNCTIONS 
;----------------------------------------------------------------------------

NORMAL_KEYPAD_MODE        equ            0
THAI_NUMERIC_KEYPAD_MODE  equ            1
GRAPHIC_KEYPAD_MODE       equ            2
ZERO_SCAN_CODE_ENABLE     equ            4

; KB COMMANDS 
;----------------------------------------------------------------------------
KB_DATA                 equ            60H            ; KEYBOARD SCAN CODE PORT

; SHIFT FLAG EQUATES WITHIN KB_FLAG
;----------------------------------------------------------------------------
INS_STATE	              equ            80H            ; INSERTY STATE IS ACTIVE
CAPS_STATE              equ            40H            ; CAPS LOCK STATE HAS BEEN TOGGLED
NUM_STATE               equ            20H            ; NUM LOCK STATE HAS BEEN TOGGLED
SCROLL_STATE            equ            10H            ; SCROLL LOCK STATE HAS BEEN TOGGLED
ALT_SHIFT               equ            08H            ; ALTERNATE SHIFT KEY DEPRESSED
CTL_SHIFT               equ            04H            ; CONTROL SHIFT KEY DEPRESSED
LEFT_SHIFT              equ            02H            ; LEFT SHIFT KEY DEPRESSED
RIGHT_SHIFT             equ            01H            ; RIGHTS SHIFT KEY DEPRESSED
INS_SHIFT               equ            80H            ; INSERT KEY IS DEPRESSED
CAPS_SHIFT              equ            40H            ; CAPS LOCK KEY IS DEPRESSED
NUM_SHIFT               equ            20H            ; NUM LOCK KEY IS DEPRESSED
SCROLL_SHIFT            equ            10H            ; SCROLL LOCK KEY IS DEPRESSED
HOLD_STATE              equ            08H            ; SUSPEND KEY HAS BEEN TOGGLED
SYS_SHIFT               equ            04H            ; SYSTEM KEY DEPRESSED AND HELD
NUM_KEY                 equ            69             ; SCAN CODE FOR NUMBER LOCK
SCROLL_KEY              equ            70             ; SCROLL LOCK KEY
ALT_KEY                 equ            56             ; ALTERNATE SHIFT KEY SCAN CODE
CTL_KEY                 equ            29             ; SCAN CODE FOR CONTROL KEY
CAPS_KEY                equ            58             ; SCAN CODE FOR SHIFT LOCK
LEFT_KEY                equ            42             ; SCAN CODE FOR LEFT SHIFT
RIGHT_KEY               equ            54             ; SCAN CODE FOR RIGHT SHIFT
INS_KEY                 equ            82             ; SCAN CODE FOR INSERT KEY
DEL_KEY                 equ            83             ; SCAN CODE FOR DELETE KEY
SYS_KEY                 equ            54H            ; SCAN CODE FOR SYSTEM KEY

CAPS_LED_BIT            equ            04h            ; CAPS LED BIT IN KB_FLAG_2

SKEYS                   equ            CAPS_SHIFT+NUM_SHIFT+SCROLL_SHIFT+SYS_SHIFT+HOLD_STATE

SPACE_CODE              equ            3920h          ; Scan code + ASCII code of SPACE


; KEYPAD KEYS SCAN CODES 
;----------------------------------------------------------------------------
KEYPAD_INS_KEY          equ              52H            ;INS/0 KEY
KEYPAD_DEL_KEY          equ              53H            ;DEL/. KEY
KEYPAD_END_KEY          equ              4FH            ;END/1 KEY
KEYPAD_DOWN_KEY         equ              50H            ;DOWN/2 KEY
KEYPAD_PGDN_KEY         equ              51H            ;PGDN/3 KEY
KEYPAD_LEFT_KEY         equ              4BH            ;LEFT/4 KEY
KEYPAD_CTR_KEY          equ              4CH            ;CENTER/5 KEY
KEYPAD_RIGHT_KEY        equ              4DH            ;RIGHT/6 KEY
KEYPAD_HOME_KEY         equ              47H            ;HOME/7 KEY
KEYPAD_UP_KEY           equ              48H            ;UP/8 KEY
KEYPAD_PGUP_KEY         equ              49H            ;PGUP/9 KEY


; ENABLED_HOT_KEYS WORD's BIT MAP
;----------------------------------------------------------------------------
FONT_KEY_ENABLE                 equ            0001h
GRAPHIC_KEYPAD_KEY_ENABLE       equ            0002h
THAI_NUMERIC_KEYPAD_KEY_ENABLE  equ            0004h
TSM_MENU_KEY_ENABLE             equ            0008h
CHAR_CODE_KEY_ENABLE            equ            0010h

; ENABLED_SELECT_THAI_KEYS BYTE's BIT MAP
;----------------------------------------------------------------------------
ENABLE_ALT_KEY                         equ            0001h
ENABLE_SCROLL_LOCK_KEY                 equ            0002h
ENABLE_ALT_SPACE_KEY                   equ            0004h
ENABLE_SPEC_SELECT_THAI_KEY            equ            0008h


; ENABLED_KB_FEATURES BIT MAP
;----------------------------------------------------------------------------
GRAPHIC_KEYPAD_ENABLE                  equ            0001h
THAI_NUMERIC_KEYPAD_ENABLE             equ            0002h
KB_CLICK_ENABLE                        equ            0004h


; KEYBOARD STATE
;----------------------------------------------------------------------------
INS_STATE               equ            80h            ;Insert state is active
CAPS_STATE              equ            40h            ;Caps lock state is active
NUM_STATE               equ            20h            ;Num lock state is active
SCROLL_STATE            equ            10h            ;Scroll lock state is active


; Defineing CRT Controller port address for MDA (Monochrome)
;----------------------------------------------------------------------------
MDA_INDEX               equ              03B4h          ;CRT controller index register port


; VIDEO PORT NUMBER
;----------------------------------------------------------------------------
VIDEO_PORT              equ            11C0H          ; VIDEO PORT ADDRESS
VIDEO_PORT2             equ            11C8H          ; VIDEO PORT ADDRESS
VIDEO_PORT3             equ            03bdH          ; VIDEO PORT ADDR
VIDEO_PORT4             equ            0379H          ; VIDEO PORT ADDR

; Make sound
;----------------------------------------------------------------------------
ERR_TONE                equ              300
ERR_DURATION            equ              150

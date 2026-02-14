;============================================================================
; The stack frame defines the locations of the parameters on the stack
stack_frame_1     struc               ;map stack to all 16 bits register
p_bp          dw     ?
p_dx          dw     ?
p_cx          dw     ?
p_bx          dw     ?
p_ax          dw     ?
p_ds          dw     ?
p_si          dw     ?
p_di          dw     ?
p_es          dw     ?
p_ip          dw     ?
p_cs          dw     ?
p_flags       dw     ?
stack_frame_1     ends

stack_frame_2     struc               ;map stack to all 8 bits register
              dw     ?
p_dl          db     ?
p_dh          db     ?
p_cl          db     ?
p_ch          db     ?
p_bl          db     ?
p_bh          db     ?
p_al          db     ?
p_ah          db     ?
stack_frame_2     ends

DOS_BUF_SZ	equ	  16	               ;DOS keyboard buffer size.

;============================================================================
bios_data     segment at 40h 
               org   10h
equip_flag     dw    ?                 ;Installed hardware
COLOR_CRT      =     00100000b         ;Color card connected
MONO_CRT       =     00110000b         ;Monochrome card connected

               org   17h
kb_flag        db    ?                 ;Keyboard shift keys status flag
INS_STATE      =     80h               ;Insert state is active
CAPS_STATE     =     40h               ;Caps lock state is active
NUM_STATE      =     20h               ;Num lock state is active
SCROLL_STATE   =     10h               ;Scroll lock state is active
kb_flag_1      db    ?                 ;addtional keyboard flag
alt_input      db    ?
buffer_head    dw    ?                 ;Keyboard buffer head pointer
buffer_tail    dw    ?                 ;Keyboard buffer tail pointer
dos_buffer     dw    DOS_BUF_SZ dup(?)

               org   49h
crt_mode       db    ?                 ;Current crt mode
crt_cols       dw    ?                 ;Number of column on screen
crt_len        dw    ?                 ;Length of regen in byte
crt_start      dw    ?                 ;Starting address in regen buffer
cursor_posn    dw    8 dup(?)          ;Cursor for each of up to 8 pages
cursor_mode    dw    ?                 ;Current cursor mode setting
active_page    db    ?                 ;Current page being displayed
addr_6845      dw    ?                 ;Base address for active display card
crt_mode_set   db    ?                 ;Current setting of 3x8 register
crt_palette    db    ?                 ;Current palette setting of color card
                                      
               org   71h
bios_break     db    ?                 ;Break Key state
reset_flag     db    ?                 ;Reset flag value
                                      
               org   80h
buffer_start   dw    ?                 ;Keyboard Buffer Start Offset Pointer
buffer_end     dw    ?                 ;Keyboard Buffer End Offset Pointer

               org   84h
rows           db    ?                 ;Row on the screen
points         dw    ?                 ;Bytes per character
info           db    ?                 ;Miscellaneous information byte
NOT_CLEAR_CRT  =     10000000b
MEMORY_SIZE    =     01100000b
EGA_NOT_ACTIVE =     00001000b
WAIT_WRITE     =     00000100b
MONO_ATTACHED  =     00000010b
DISABLE_CUR_EML=     00000001b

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

info_3         db    ?                 ; D7-D4  feather bits
                                       ; D3-D0  dip switches

               org   89h
ext_info       db    ?                 ;Extended information
USE_BLANK_BG         =     00100000b   ;Select blink background
USE_FONT_8X16        =     00010000b   ;Select 8 x 16 font text mode
DISABLE_LOAD_PAL     =     00001000b   ;Default Palette Loading
MONO_ANALOG_ATTACHED =     00000100b   ;Monochrome attached
SUMMING_ENABLE       =     00000010b   ;Video Summing Enable     
ALL_MODE_ACTIVE      =     00000001b   ;ALL video mode active     

ext_info_2     db    ?                 ;Extended information 2

               org   96h
kb_mode        db    ?                 ;Keyboard Mode State and Type Flags
kb_flag_2      db    ?                 ;Keyboard LED Flags

               org   0a8h
alt_tbl_ptr    label     dword         ;Pointer to Alternate Parameter Table


               org   0f0h
scn_mode       db     ?                ;Screen mode for hard copy
;  08h = thai mode 8
;  09h = thai mode 9
;  0ah = hercules mode page 0
;  0bh = hercules mode page 1

               org   100h
prtsc_status   db    ?                 ;Print screen status flag
PRTSC_FREE     =     0                 ;Print screen free
PRTSC_WORKING  =     1                 ;Print screen in process
PRTSC_ERROR    =     255               ;Print screen fail

bios_data     ends

;============================================================================
; Miscellaneous  
NULL                    equ            0
TRUE                    equ            1
FALSE                   equ            0
OFF                     equ            0
ON                      equ            1
FAIL                    equ            1
SUCCESS                 equ            0
YES                     equ            1
NO                      equ            0
NOT_ALLOCATE_MEM        equ            0
ALLOCATE_MEM            equ            1

;============================================================================
; Ascii code
SPACE                   equ            20h
BS                      equ            08h
CR                      equ            0dh
LF                      equ            0ah  
BEL                     equ            07h


;============================================================================
; BIOS interrupts
PRTSC_INT               equ            05h            ; Print screen 
TIMER_INT               equ            08h            ; Timer    
TIMER_CALL              equ            1ch            ;
KB_INT                  equ            09h            ; Keyboard 
VIDEO_INT               equ            10h            ; Video    
KB_IO                   equ            16h            ; Keyboard 
PRINTER_INT             equ            17h            ; Printer  

;============================================================================
; Keyboard BIOS interrupt services
KB_READ                 equ            0
KEYSTROKE_STATUS        equ            1
KB_WRITE                equ            5
EXT_KB_READ             equ            10h
EXT_KEYSTROKE_STATUS    equ            11h

;============================================================================
; TSM Multiplexer
MULTIPLEXER_INT         equ            2fh            ; Multiplexer interrupt
TSM_MUX_NUM_E8          equ            0e8h           ; TSM Multiplexer number
TSM_MUX_NUM_E7          equ            0e7h           ; TSM Multiplexer number

INSTALLED               equ            0ffh
NOT_INSTALLED           equ            0
MAJOR_VISION_ID         equ            0fh
MINOR_VISION_ID         equ            0f0h

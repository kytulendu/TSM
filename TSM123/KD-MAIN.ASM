include  tsm.inc
include  dos.inc
include  kd-const.inc

public  _kLockInputMode 
public  _kSetInputMode  
public  _kGetInputMode  
public  pOldKbIntVector
public  pOldKbIOVector 
public  keyboardIO_interrupt
public  keyboard_interrupt
public  wBufferStart
public  wBufferEnd  
public  wKbBuffer

extrn  _bKDControlBlock        :BYTE
extrn  _bInputMode             :BYTE      ; Current Keyboard input mode
extrn  _bLockMode              :BYTE      ; Lock status of Keyboard input mode
extrn  _bKeypadMode            :BYTE      ; Current Keypad mode
extrn  _wKbFeatureEnable       :WORD      ; Keyboard feature enable word
extrn  _wKbHotKeyEnable        :WORD      ; Keyboard hot keys enable word
extrn  _bGraphicKeyPadModeKey  :BYTE      ; Scan code of key assigned to graphic keypad mode hot key
extrn  _bThaiKeyPadModeKey     :BYTE      ; Scan code of key assigned to Thai numeric keypad mode hot key
extrn  _bKbTableNumber         :BYTE      ; Current convert table number
extrn  _wClickDuration         :WORD      ; Click duration
extrn  _wClickTone             :WORD      ; Click tone
extrn  _bThaiKeyEnable         :BYTE      ; Select Thai keys enable byte
extrn  _wSpecialThaiKey        :WORD      ; Special select Thai key value

; External funcations
extrn  ccMakeSound     :NEAR
extrn  ccSoundError    :NEAR
extrn  start_prog      :NEAR

; External variables                                  
extrn  _bKbConvertTable1          :BYTE
; extrn  _bKbConvertTable2          :BYTE     
extrn  _bUserKbSALA_A_ScanCode    :BYTE
extrn  _bUserKbThai_0_ScanCode    :BYTE
extrn  _bThaiNumericTable         :BYTE
extrn  _bThaiGraphicTable         :BYTE

BiosData  segment  at  40h 
    org  17h
bKbFlag       db   ?                   ; Keyboard shift keys status flag
bKbFlag_1     db   ?                   ; Addtional keyboard flag
bAltInput     db   ?
wBufferHead   dw   ?                   ; Keyboard buffer head pointer
wBufferTail   dw   ?                   ; Keyboard buffer tail pointer
wKbBuffer     dw   KB_SIZE dup(?)

    org  80h
wBufferStart  dw   ?                   ; Keyboard Buffer Start Offset Pointer
wBufferEnd    dw   ?                   ; Keyboard Buffer End Offset Pointer

BiosData	 ends



Codesg  segment  para  public  'code'
    assume  cs:Codesg ,ds:Codesg
    org  100h

begin:
    jmp  start_prog
    
pOldKbIntVector         dd             ?              ; save old int 9 vector here.
pOldKbIOVector          dd             ?              ; save old int 16 vector here.
bPrevKbFlag             db             0              ; record old value of KB_FLAG here.
bPrevKbFlag1            db             0              ; record old value of KB_FLAG_1 here.
bAltStruckAlone         db             FALSE          ; was ALT KEY struck alone?
bIsAltHotKey         	db             FALSE          ; Indicate alt-hot key pressed?
bPrevScanCode           db             ?              ; scan code of previous kb int
bCurrScanCode           db             ?              ; scan code of current kb int
bCheckKbInt9            db             FALSE          ; enable/disable kb int 9 check.
bInt9Busy               db             0              ;not busy

; bKbTable              dw   offset     _bKbConvertTable1
;                       dw   offset     _bKbConvertTable2

bKbTable                 dw   offset     _bKbConvertTable1
bHotKeyScanCode         db   0


;****************************************************************************
; Increment DOS kb buffer head/tail ptr by one entry.
; Input
;   BX    current buffer ptr
; Return
;   BX    buffer ptr incremented
;****************************************************************************

ccIncKbBufPtr  proc near
    assume  cs:Codesg, ds:Codesg, es:BiosData

    inc   bx
    inc   bx
    cmp   bx, es:[wBufferEnd]
    jne   ad_1
    mov   bx, es:[wBufferStart]

ad_1:
    ret
ccIncKbBufPtr  endp


;****************************************************************************
; Decrement DOS kb buffer head/tail ptr by one entry.
; Input
;   BX    current buffer ptr.
; Return
;   BX    buffer ptr decremented.
;****************************************************************************

ccDecKbBufPtr proc    near
    assume  cs:Codesg, ds:Codesg, es:BiosData

    cmp   bx, es:[wBufferStart]
    jne   dd_1
    mov   bx, es:[wBufferEnd]
dd_1:

    dec   bx
    dec   bx
    ret
ccDecKbBufPtr endp


;****************************************************************************
; Insert an entry into DOS keyboard buffer. (Append to end of queue).
; Input
;   AX    entry value
;   AH    scan code
;   AL    ASCII code
; Return
;   CY    buffer full
;	CN    operation successful.
;****************************************************************************

ccInsKbBuf  proc  near
    push  bx
    push  si

    mov   bx, es:[wBufferTail]
    mov   si, bx
    call  ccIncKbBufPtr
    cmp   bx, es:[wBufferHead]
    je    id_err_ret
    mov   es:[si], ax
    mov   es:[wBufferTail], bx
    clc
    jmp   id_ret

id_err_ret:
    stc

id_ret:
    pop   si
    pop   bx

    ret
ccInsKbBuf  endp


;****************************************************************************
; See how many entries are in keyboard buffer.
; Input
;   None.
; Return 
;   CX    entries in keyboard buffer.
;****************************************************************************

ccGetBuffCount  proc  near
    assume  cs:Codesg, ds:Codesg, es:BiosData

    mov   cx, es:[wBufferTail]
    cmp   cx, es:[wBufferHead]
    jl    gdk_2
    sub   cx, es:[wBufferHead]
    shr   cx, 1
    ret

gdk_2:	
    sub   cx, es:[wBufferStart]
    push  bx
    mov   bx, es:[wBufferEnd]
    sub   bx, es:[wBufferHead]
    add   cx, bx
    pop   bx
    shr   cx, 1
    ret
ccGetBuffCount  endp


;****************************************************************************
; Append an character code/scan code pair to keyboard buffer.
; Input
;   AH    Scan code
;   AL    ASCII code
; Return:
;   CY    buffer full
;   CN    operation successful.
;============================================================================

ccAddToKbBuffer  proc  near
    assume  cs:Codesg, ds:Codesg, es:BiosData

    push  cx
    call  ccGetBuffCount
    cmp   cx, KB_SIZE - 2              ;check # entries in DOS buffer.
    jae   atb_ret

    call  ccInsKbBuf                   ;Try add entry into DOS buffer.

atb_ret:
    pop   cx
    ret
ccAddToKbBuffer  endp


;****************************************************************************
; Convert keyboard entry which have been encoded by int 9 handler
; (to solve characters 'ð' and 'à' problem) back to what it should be.
; Input
;   AH    scan code
;   AL    ASCII code
; Return: 
;   AX    converted entry value
;****************************************************************************

ccConvertKbEntry  proc  near
    cmp   al, SPC_CODE                 ; CHECK ENTRY'S ASCII CODE
    jne   convert_KB_entry_x           ; FOR ALTERED CODE.

    cmp   ah, KEYPAD_INS_KEY           ;thai numeric 0 KEYPAD entry?
    je    convert_KB_entry_1

    cmp   ah, KEY_17                   ; IS SCAN CODE THAT OF ASCII 0F0H (ð)?
    je    convert_KB_entry_1

    cmp   ah, KEY_35                   ; IS SCAN CODE THAT OF ASCII 0E0h (à)?
    jne   convert_KB_entry_z

convert_KB_entry_0:
    mov   al, SALA_A                   ; CHAR IS REALLY 0E0H.
    ret

convert_KB_entry_1:
    mov   al, T_ZERO                   ; CHAR IS REALLY 0F0H.
    ret
convert_KB_entry_x:
    test  cs:[_wKbFeatureEnable], ZERO_SCAN_CODE_ENABLE	
    jz    convert_KB_entry_z	

    test  al, 80h                      ; Use zero scan for extended character
    jz    convert_KB_entry_z	; if it normal exit

    cmp   al, 0E0h	               ; Check extended code
    je    convert_KB_entry_z	

    xor   ah, ah                       ;zero scan code

convert_KB_entry_z:
    ret
ccConvertKbEntry  endp


;****************************************************************************
; Reset video display mode to normal.
; Input
;   none
; Return
;   none
;****************************************************************************

ccNormalizeVideoMode  proc  near
    push  ax
    push  dx

    mov   al, 0
    mov   dx, VIDEO_PORT
    out   dx, al                       ; RESET VIDEO MODE TO NORMAL.
    mov   dx, VIDEO_PORT2
    mov   al, 40h                      ; Reset display page.
    out   dx, al
    mov   dx, VIDEO_PORT3
    mov   al, 0
    out   dx, al
    mov   dx, VIDEO_PORT4
    mov   al, 0
    out   dx, al
    mov   dx, MDA_INDEX                ; For TGA PLUS only
    mov   al, 14h                      ; xMode  register
    out   dx, al
    inc   dx
    mov   al, 0                        ; select ROM font & 4k RamFont mode
    out   dx, al

    pop   dx
    pop   ax
    ret
ccNormalizeVideoMode  endp

;****************************************************************************
; Toggle graphic  keypad input mode.
; Input
;   None
; Return 
;   None
;****************************************************************************

ccToggleGraphicKeypadMode  proc  near
    test  _wKbHotKeyEnable, GRAPHIC_KEYPAD_KEY_ENABLE
    jz    cnk_ret

    cmp   _bKeypadMode, GRAPHIC_KEYPAD_MODE    ; go past last mode?
    je    cnk_ret_0                            ; Yes, set to first mode.

cnk_1:  
    test  _wKbFeatureEnable, GRAPHIC_KEYPAD_ENABLE
    jnz   cnk_ret_1

cnk_ret_0:
    mov   _bKeypadMode, NORMAL_KEYPAD_MODE
    jmp   cnk_ret

cnk_ret_1: 
    mov   _bKeypadMode, GRAPHIC_KEYPAD_MODE

cnk_ret:
    ret
ccToggleGraphicKeypadMode  endp


;****************************************************************************
; Toggle Thai numeric keypad input mode.
; Input
;   None
; Return 
;   None
;****************************************************************************

ccToggleThaiKeypadMode  proc  near
    test  _wKbHotKeyEnable, THAI_NUMERIC_KEYPAD_KEY_ENABLE
    jz    cnt_ret

    cmp   _bKeypadMode, THAI_NUMERIC_KEYPAD_MODE
    je    cnt_ret_0     

cnt_1:  
    test  _wKbFeatureEnable, THAI_NUMERIC_KEYPAD_ENABLE
    jnz   cnt_ret_1

cnt_ret_0:
    mov   _bKeypadMode, NORMAL_KEYPAD_MODE
    jmp   cnt_ret

cnt_ret_1: 
    mov   _bKeypadMode, THAI_NUMERIC_KEYPAD_MODE

cnt_ret:
    ret
ccToggleThaiKeypadMode  endp


;****************************************************************************
; Generate a clicking sound.
; Input
;   None
; Return
;   None.
;****************************************************************************

ccKbClick  proc  near
    push  cx
    push  dx

    test  _wKbFeatureEnable, KB_ClICK_ENABLE
    jz    kc_ret
    mov   cx, _wClickDuration
    mov   dx, _wClickTone
    cmp   _bInputMode, TRUE
    jne   kc_1
    shl   dx, 1

kc_1:
    call  ccMakeSound

kc_ret: 

    pop   dx
    pop   cx
    ret
ccKbClick  endp

;****************************************************************************
;  ALT key is being held, check just received a break code.
;  If it indicate that a TSM function is requested from keyboard
;  thru a hot key then call the appropriate TSM function.
;  Note: All keypad hot keys are disabled when in NUM LOCK STATE.
; Input
;   AH    Scan code. (with 7th bit cleared.)
; Return
;   None
;****************************************************************************

ccProcessScanCode       proc    near
    assume  cs:Codesg, ds:Codesg, es:BiosData

    cmp   [bIsAltHotKey], FALSE        ;Possible ALT-HOT KEY?
    je    ps_ret                       ;No, skip.

ps_1:   

    cmp   ah, _bGraphicKeyPadModeKey
    jne   ps_2

    call  ccToggleGraphicKeypadMode
    jmp   ps_ret_1

ps_2:
    cmp   ah, _bThaiKeyPadModeKey
    jne   ps_3

    call  ccToggleThaiKeypadMode
    jmp   ps_ret_1


ps_3:

    cmp   ah, KEYPAD_HOME_KEY          ;Cancel effect on alternate input
    jb    ps_ret                       ;for all numeric keys of keypad.

    cmp   ah, KEYPAD_DEL_KEY
    ja    ps_ret

ps_ret_1:

     mov  es:[bAltInput], 0            ;Zero alternate input value.
 
ps_ret:
    ret
ccProcessScanCode  endp


;****************************************************************************
; Toggle input mode of keyboard (thai/english).
; Input
;   none
; Return
;   none
;****************************************************************************

ccToggleKbInputMode    proc    near
    cmp   _bLockMode, UNLOCK           ; IS KB INPUT MODE LOCKED?
    jne   ccToggleKBInputMode_x        ; YES, RETURN

    xor   _bInputMode, TRUE            ; TOGGLE THAI MODE.

    call  ccKbClick                    ; Make clicking sound.

ccToggleKBInputMode_x:

	ret
ccToggleKbInputMode    endp


;****************************************************************************
; A break code has just been received see if it is a release
; of an enabled select-thai key and take appropriate action
; to set keyboard input mode.
; Input:	
;   AH    keyboard break code
; Return
;    none
;****************************************************************************

ccCheckSelectThaiKey  proc  near
    assume  cs:Codesg, ds:Codesg, es:BiosData
    push  ax

    cmp   ah, 0e0h                     ;ALT Right just released?
    je    ccCheckSelectThaiKey_x
    and   ah, 7fh                      ;clear 7th bit.
    cmp   ah, ALT_KEY                  ;ALT key just released?
    je    ccCheckSelectThaiKey_0
    mov   [bAltStruckAlone], FALSE
    jmp   ccCheckSelectThaiKey_x

; ALT key just released.

ccCheckSelectThaiKey_0:

    test  _bThaiKeyEnable, ENABLE_ALT_KEY

    jz    ccCheckSelectThaiKey_x
    cmp   [bAltStruckAlone], TRUE

    jne   ccCheckSelectThaiKey_x
    call  ccToggleKbInputMode

ccCheckSelectThaiKey_x:

    pop   ax
    ret
ccCheckSelectThaiKey   endp


;****************************************************************************
; A keyboard entry has just been received see if it is a release
; of an enabled select-thai key and take appropriate action
; to set keyboard input mode.
; Input
;	AH    scan code
;	AL    ASCII code
; Return
;    CY   entry is from select-thai key
;****************************************************************************

ccCheckSelectThaiKey2  proc  near
    assume  cs:Codesg, ds:Codesg, es:BiosData

    test  _bThaiKeyEnable, ENABLE_ALT_KEY + ENABLE_SCROLL_LOCK_KEY
    jnz   ccCheckSelectThaiKey2_x

    test  _bThaiKeyEnable, ENABLE_ALT_SPACE_KEY
    jz    ccCheckSelectThaiKey2_1      ;ALT-SPACE BAR enabled as select-thai key?

    cmp   ax, SPACE_CODE               ;entry received is from SPACE BAR?
    jne   ccCheckSelectThaiKey2_x

    test  es:[bKbFlag], ALT_SHIFT
    jz    ccCheckSelectThaiKey2_x

    test  es:[bKbFlag], CTL_SHIFT + LEFT_SHIFT + RIGHT_SHIFT  
                                       ;Skip if CTRL-SHIFT key being pressed.
    jnz   ccCheckSelectThaiKey2_x

    test  es:[bKbFlag_1], SKEYS + INS_SHIFT           ;Skip if NUM, SCROLL, SYS, CAPS &
    jnz   ccCheckSelectThaiKey2_x      ;INS shift keys being pressed.
                                       ;ALT-SPACE BAR pressed alone.
ccCheckSelectThaiKey2_0:

    call  ccToggleKbInputMode
    stc
    ret
ccCheckSelectThaiKey2_1:

    test  _bThaiKeyEnable, ENABLE_SPEC_SELECT_THAI_KEY
    jz    ccCheckSelectThaiKey2_x

    cmp   ax, _wSpecialThaiKey         ;special select-thai key enabled
    je    ccCheckSelectThaiKey2_0      ;Special select-thai key pressed.

ccCheckSelectThaiKey2_x:

    clc
    ret
ccCheckSelectThaiKey2  endp


;****************************************************************************
; Check to see if the state of SCROLL LOCK has just been changed.
; If so and SCROLL LOCK is enabled as a select-thai key then
; adjust keyboard input mode to SCROLL LOCK state.
;****************************************************************************

ccCheckScrollLockState proc    near
    assume  cs:Codesg, ds:Codesg, es:BiosData
    push  ax

    test  _bThaiKeyEnable, ENABLE_ALT_KEY
    jnz   ccCheckScrollLockState_x

    test  _bThaiKeyEnable, ENABLE_SCROLL_LOCK_KEY
    jz    ccCheckScrollLockState_x

    mov   al, [bPrevKbFlag]            ;see if SCROLL LOCK state has changed.
    xor   al, es:[bKbFlag]

    test  al, SCROLL_STATE
    jz    ccCheckScrollLockState_x     ;No change.

    mov   al, es:[bKbFlag]             ;toggle input mode if needed
    xor   al, _bInputMode

    test  al, SCROLL_STATE
    jz    ccCheckScrollLockState_x     ;input mode = SCROLL LOCK state no action needed

    call  ccToggleKbInputMode

ccCheckScrollLockState_x:

    pop   ax
    ret
ccCheckScrollLockState endp


;****************************************************************************
; Input
;   [bCurrScanCode]    scan code received with current activation of
;		       int 9h.
;   [bPrevScanCode]    scan code received at last int 9h activation.
; Return
;   none
;****************************************************************************

ccCheckShiftKey  proc near
    assume  cs:Codesg, ds:Codesg, es:BiosData

    push  ax

    mov   ah, [bCurrScanCode]

    test  ah, 80h	               ; Break code received?
    jz    cs_make	               ; Skip if not.

    call  ccCheckSelectThaiKey         ; Break code received.

cs_ret:

    pop   ax
    ret

cs_make:                               ; A make code just received.

    cmp   ah, ALT_KEY                  ; Skip if not ALT key
    jne   cs_m_1

    test  [bPrevKbFlag], ALT_SHIFT     ; Skip if not 1st make.
    jnz   cs_ret
		                             ; Skip if any other shift keys
		                             ; are begin pressed.

    test  es:[bKbFlag], CTL_SHIFT + LEFT_SHIFT + RIGHT_SHIFT
    jnz   cs_ret

    test  es:[bKbFlag_1], SKEYS + INS_SHIFT
    jnz   cs_ret

    mov   [bAltStruckAlone], TRUE      ; indicate ALT key begin pressed
                                       ; alone.
    mov   [bIsAltHotKey], TRUE         ; Indicate possible start of
                                       ; Alt-hot key.
    pop   ax
    ret

cs_m_1:

    test  es:[bKbFlag], ALT_SHIFT      ;Skip if ALT key not being pressed.
    jz    cs_ret

    test  es:[bKbFlag], CTL_SHIFT      ; + NUM_STATE + CAPS_STATE + SCROLL_STATE                
                                       ; Skip if CTRL-SHIFT key being pressed.
    jnz   cs_ret

    test  es:[bKbFlag_1], SKEYS + INS_SHIFT           ; Skip if NUM, SCROLL, SYS, CAPS &
    jnz   cs_ret                       ; INS shift keys being pressed.

    call  ccProcessScanCode

    pop   ax
    ret
ccCheckShiftKey  endp

;****************************************************************************
; Check whether keyboard is in NUM LOCK state.
; Input
;   None.
; Return
;   CY    in NUM LOCK state.
;****************************************************************************

ccCheckNumLockState  proc  near
    assume  cs:Codesg, ds:Codesg, es:BiosData

    test  es:[bKbFlag], NUM_STATE
    jz    cnl_0
    test  es:[bKbFlag], LEFT_SHIFT + RIGHT_SHIFT
    jnz   cnl_no

cnl_yes:
    stc
    ret

cnl_0:
    test  es:[bKbFlag], LEFT_SHIFT + RIGHT_SHIFT
    jnz   cnl_yes

cnl_no:
    clc
    ret       
ccCheckNumLockState  endp


;****************************************************************************
; A scan code - ASCII code pair has just been added to keyboard 
; buffer
; For certain character codes:
; If in THAI input mode then convert them to thai character.
; If in graphic keypad mode then convert them to graphic character.
; Input
;   AH    scan code
;   AL    ASCII code
; Return
;   CY    discard code
;	CN    code converted
;   AX    converted code
;****************************************************************************

ccConvertKbInput  proc  near
    assume  cs:Codesg, ds:Codesg, es:BiosData
    push  bx
    push  di
    push  si

    call  ccCheckSelectThaiKey2        ;if entry is from select-thai key then
    jnc   ck_0                         ; discard entry.
    jmp   ck_ret

ck_0:
    test  es:[bKbFlag], ALT_SHIFT + CTL_SHIFT         ; IF ALTERNATE OR
    jnz   ck_ok_retz                   ; CTRL KEY IS BEING HELD DOWN THEN
                                       ; NO CONVERTION ACTION REQUIRED.
    cmp   _bInputMode, TRUE            ; IN THAI MODE?
    jne   ck_keypad                    ; NO, GO CHECK KEYPAD MODE    

    cmp   ah, 35h                      ; IF CHAR'S SCAN CODE > 35H
    ja    ck_1                         ; THEN GO CHECK FOR KEYPAD INPUT

    cmp   ah, 0                        ; CODE WITH SCAN CODE = 0
    je    ck_ok_retz                   ; ALSO DOES NOT REQUIRE REMAPPING.

; REMAP ASCII CODE TO THAI CHARACTER.
; REMAPPING DEPENDS ON THE STATE OF CAPS LOCK AND
; THE STATE OF LEFT-SHIFT AND RIGHT-SHIFT KEYS.

    xor   bx, bx
    mov   bl, ah
    dec   bl
    shl   bx, 1

    test  es:[bKbFlag], LEFT_SHIFT + RIGHT_SHIFT
    jz    ck_convert_to_thai

    inc   bx

ck_convert_to_thai:
 
    push  bx

    mov   si, word ptr _bKbTableNumber 
    and   si, 00ffh
    shl   si, 1
    mov   bx, offset  bKbTable
    mov   di, word ptr [bx+si]

    pop   bx

    mov   al, [bx + di]
    cmp   al, -1                       ; Is code undefined?
    jne   ck_ok_retz                   ; No, return code.

    stc                                ; set return flag to discard code.
    jmp   ck_ret

ck_1:	
; in thai mode, convert keypad input to thai number if in
; NUM LOCK state.

    call  ccCheckNumLockState
    jnc   ck_ok_ret

    test  _wKbFeatureEnable, GRAPHIC_KEYPAD_ENABLE
    jz    ck_2

    cmp   _bKeypadMode, GRAPHIC_KEYPAD_MODE
    je    ck_graphic

    jmp   ck_2

ck_ok_retz: 

    jmp   ck_ok_ret

ck_2:   

    test  _wKbFeatureEnable, THAI_NUMERIC_KEYPAD_ENABLE
    jz    ck_ok_ret

;    cmp   _bKeypadMode, THAI_NUMERIC_KEYPAD_MODE
;    jne   ck_ok_ret

    lea   bx, _bThaiNumericTable
    jmp   ck_keypad2

; Not in THAI input mode.
; Check for graphic keypad mode.

ck_keypad:

    test  _wKbFeatureEnable, GRAPHIC_KEYPAD_ENABLE
    jz    ck_ok_ret

    cmp   _bKeypadMode, GRAPHIC_KEYPAD_MODE
    jne   ck_ok_ret

    call  ccCheckNumLockState
    jnc   ck_ok_ret

ck_graphic:

    lea   bx, _bThaiGraphicTable

ck_keypad2:

    cmp   ah, 47h
    jb    ck_ok_ret

    cmp   ah, 53h
    ja    ck_ok_ret

    cmp   al, 0e0h
    je    ck_ok_ret                    ; Skip if input is from a cursor key.

    mov   al, ah
    sub   al, 47h
    xlat

ck_ok_ret:

    clc                                ; Set ok return flag.
ck_ret:

    pop   si
    pop   di
    pop   bx
    ret
ccConvertKbInput  endp


;****************************************************************************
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
;****************************************************************************

keyboard_interrupt  proc  far
    assume  cs:Codesg, ds:Codesg, es:BiosData
    push  ax                           ; SAVE REGISTERS
    push  si
    push  ds
    push  es

    push  cs
    pop   ds

    mov   ax,BiosData
    mov   es,ax

ki_x:
    mov   [bInt9Busy],1                ; SET BUSY
    mov   bHotKeyScanCode, 0           ; CLEAR HOT-KEY SCAN CODE
    mov   al,[bCurrScanCode]
    mov   [bPrevScanCode],al
    in    al,KB_DATA                   ; GET IN-COMING SCAN CODE
    mov   [bCurrScanCode],al           ; AND RECORD

    ; Check Ctrl-Alt-Delete Key

    cmp   al,DEL_KEY                   ; CHECK FOR CTL-ALT-DEL SEQUENCE
    jne   ki_0                         ; IF FOUND THEN INIT VIDEO PORT
    test  es:[bKbFlag],ALT_SHIFT       ; SO WHEN SYSTEM IS RESET
    jz    ki_0                         ; VIDEO DISPLAY WILL BE CORRECT
    test  es:[bKbFlag],CTL_SHIFT       ; IRREGARDLESS OF CURRENT
    jz    ki_0                         ; DISPLAY MODE.
    call  ccNormalizeVideoMode

ki_0:

    test  al,80h                       ; IS IT A BREAK CODE?
    jnz   ki_1                         ; JMP IF NOT
    cmp   al,ALT_KEY                   ; NOT BREAK CODE, IS IT ALT KEY CODE?
    je    ki_1                         ; SKIP IF YES
    mov   [bAltStruckAlone],FALSE      ; OTHERWISE SET FLAG TO INDICATE
                                       ; THAT IF IN ALT STATE THEN THE ALT
                                       ; KEY WAS NOT DEPRESSED ALONE.
ki_1:
    mov   si,es:[wBufferTail]          ; SAVE OLD BUFFER TAIL PTR.

    pushf                              ; CALL OLD INT 9
    call  [pOldKbIntVector]
    cmp   si,es:[wBufferTail]          ; ANY NEW CHAR ENTERED?
    je    ki_ccCheckShiftKey           ; NO, JUST SHIFT KEYS PRESS/UNPRESS.

    mov   [bIsAltHotKey],FALSE         ; If a new char is generated then it could
                                       ; not be alt-hot key.
    mov   ax,es:[si]                   ; GET ENTER CHAR'S CODE
    mov   es:[wBufferTail],si          ; Remove entry from buffer.
    cmp   [bCurrScanCode],0e0h
    je    ki_ret2

    call  ccConvertKbInput             ; Convert to thai if needed.
    jc    ki_ret                       ; If code is to be discarded then skip.

    call  ccAddToKbBuffer              ; Add converted code to keyboard buffer.
    jnc   ki_ret

;ki_ret_seq:
    call  ccSoundError
    jmp   ki_ret

ki_ccCheckShiftKey:

; NO NEW CHAR WAS ENTERED FROM KEYBOARD.
; THIS INT 9 CALL WAS INITIATED BY
; 1) A SHIFT KEY BEING STRUCK
;    EX: CTRL, ALT, CAPS LOCK, LEFT SHIFT, RIGHT SHIFT
;        SCROLL LOCK, NUM LOCK AND INSERT.
; 2) ANY KEY BEING RELEASED.
; 3) ANY KEY HELD DOWN AND REPEAT CODES ARE RECEIVED FROM THE
;    KEYBOARD.

    call  ccCheckShiftKey

ki_ret:
    call  ccCheckScrollLockState
    cmp   [bCurrScanCode],0e0h
    jne   ki_ret_x

ki_ret2:
; Handle 0E0H

    mov   ah,es:[bKbFlag]
    mov   al,[bPrevKbFlag]
    and   ax,0303h
    cmp   ah,al
    je    ki_ret_x
    and   es:[bKbFlag],NOT 3
    or    es:[bKbFlag],al

ki_ret_x:
    mov   al,es:[bKbFlag]              ; RECORD OLD KB_FLAG VALUE.
    mov   [bPrevKbFlag],al
    mov   al,es:[bKbFlag_1]            ; RECORD OLD KB_FLAG_1 VALUE
    mov   [bPrevKbFlag1],al

ki_ret_x2:

    mov   [bInt9Busy],0
ki_ret_x3:
    pop   es
    pop   ds                           ; RESTORE REGISTERS.
    pop   si
    pop   ax
    iret
keyboard_interrupt  endp


;****************************************************************************
; new keyboard service interrupt (int 16h )
; Input
; Functions of INT 16H (PC's)
;   (AH) = 00H          Keyboard Read
;   (AH) = 01H          Keystroke Status
;   (AH) = 02H          Shift Status
;
; Addtional functions of INT 16H (PS/2's)
;   (AH) = 03H          Set Typematic Rate
;   (AH) = 05H          Keyboard Write
;   (AH) = 10H          Extended Keyboard Read
;   (AH) = 11H          Extended Keystroke Status
;   (AH) = 12H          Extended Shift Status
;
; (AH) = 0              read the next character struck from the KB.
; Input
;   none
; Return   
;   AL    ASCII code
;   AH    Scan code.
;
; (AH) = 1            set the Z flag to indicate if an ASCII
;                       character is available to be read.
; Input
;   none
; Return
;   ZF    1 no code available.
;   ZF    0 code is available.
;         if code is available
;            AL    ASCII code
;            AH    Scan code
;
; (AH) = 5              Keyboard write
; Input
;   CL    ASCII character
;   CH    Scan code
; Return
;  AL     0             Successful operation
;         1             Buffer full.
;
; (AH) = 10H            Extended keyboard read.
; Input
;   none
; Return
;   AL    ASCII code
;   AH    Scan code.
;
; (AH) = 11H            Extended keystroke status.
; Input
;   none
; Return
;   ZF    1 no code available.
;   ZF    0 code is available.
;         if code is available
;            AL    ASCII code
;            AH    Scan code
;
; ALL other registers unchanged.
;
; Note : (1) Functions 0, 1, 10h and 11h are also modified slightly to
;        allow 2 ASCII codes, 0E0h and 0F0h, (sala-a and thai numeric zero
;        to be entered from the KB while in THAI mode.
;        DOS 3.3 int 16h seems to have reserved the ASCII code
;        0F0h and 0E0H (ð and à) for some special purposes which
;        is unclear at the moment. so the new int 9 will assign
;        different codes for the 2 ASCII characters.
;        The code used for both is 080h. Steps to convert the
;        assigned code back to their correct ASCII codes will be included
;        in this new int 16h. (using the unchanged scan codes).
;        (2) Function 5 is modified so it will work with the larger TSM 
;        keyboard buffer.
;****************************************************************************

keyboardIO_interrupt  proc  far
    assume  cs:Codesg, ds:Codesg, es:BiosData

    sti                                ; ENABLE INTERRUPTS
    push  ds
    push  es

    push  ax
    mov   ax, cs
    mov   ds, ax
    mov   ax, BiosData
    mov   es, ax
    pop   ax

    cmp	ah, KB_READ                  ; READ NEXT CHAR FUNCTION?
    je	ReadChar

    cmp	ah, KEYSTROKE_STATUS         ; CHECK CHAR AVAILABILITY FUNC.?
    je	CheckBuffer

    cmp	ah, KB_WRITE                 ; KB WRITE FUNCTION?
    je	WriteChar

    cmp	ah, EXT_KB_READ              ; Extended KB read?
    je	ReadChar

    cmp	ah,EXT_KEYSTROKE_STATUS      ; Extended keystoke status?
    je	CheckBuffer

    pop   es
    pop   ds
    jmp	dword ptr cs:[pOldKbIOVector] ; CALL OLD INT 16H

; read next char from keyboard.
; Must check result so that
; 1) 80h ASCII code with scan code = 10h convert to 0f0h
; 2) 80h ASCII code with scan code = 22h convert to 0e0h

ReadChar:
    push  cs
    call  _kGetKey

    pop   es
    pop   ds
	iret

; WRITE CHAR IN KB BUFFER.

WriteChar:
    push  cs
    call  _kWriteBuffer 

    pop   es
    pop   ds
	iret
	
; see if char avail to be read from keyboard.
; Must check result so that
;  1) 80h ASCII code with scan code = 10h convert to 0f0h
;  2) 80h ASCII code with scan code = 22h convert to 0e0h

CheckBuffer:
    push  cs
    call  _kStroke

    pop   es
    pop   ds
    ret	2                            ; RETURN TO CALLER.
keyboardIO_interrupt  endp

;****************************************************************************
; Read next keyboard buffer
; Input
;   AH    Read function
; Return
;   AH    scan code
;   AL    character code
;****************************************************************************

_kGetKey  proc  near
    pushf
    call  cs:[pOldKbIOVector]          ; Call old INT 16
    call  ccConvertKbEntry
    retf
_kGetKey  endp


;****************************************************************************
; Write keyboard buffer
; Input 
;   CH    scan-code
;   CL    character code
; Return
;   AL    error code
;         0 - operation successful
;         1 - buffer full
;****************************************************************************

_kWriteBuffer  proc  near
	call	ccAddToKbBuffer
	mov	al, SUCCESS
	jnc	ki_w_1
	mov	al, BUFFER_FULL
ki_w_1:
    retf
_kWriteBuffer  endp


;****************************************************************************
; Get keystoke
; Input
;   none
; Return
;   ZF    1 no code available.
;   ZF    0 code is available.
;         if code is available
;            AL    ASCII code
;            AH    Scan code
;****************************************************************************

_kStroke  proc  near
	pushf
	call	cs:[pOldKbIOVector]          ; CALL OLD INT 16H

    pushf                              ; SAVE RETURN FLAG FROM OLD INT 16H
    call  ccConvertKbEntry
    popf                               ; RESTORE RETURN FLAG FROM OLD INT 16H

    retf
_kStroke  endp


;****************************************************************************
; Lock/Unlock keyboard input mode
; Input
;   AL    lock mode
; Return
;   none
;****************************************************************************

_kLockInputMode  proc  near     
    push  ds

    push  cs
    pop   ds

    mov   _bLockMode, al
    cmp   al, 1
    je    LockEnglishMode

    cmp   al, 2
    jne   ExitkLockInputMode

LockThaiMode:
    mov   _bInputMode, 1
    jmp   ExitkLockInputMode

LockEnglishMode:
    mov   _bInputMode, 0

ExitkLockInputMode:
    pop   ds
    ret
_kLockInputMode  endp


;****************************************************************************
; Set keyboard input mode
; Input
;   AL   input mode
; Return
;   none
;****************************************************************************

_kSetInputMode  proc  near     
    pushf

    cmp   cs:[_bLockMode], 1           ; keyboard lock to English mode
    je    ExitkSetInputMode

    cmp   cs:[_bLockMode], 2           ; keyboard lock to Thai mode
    je    ExitkSetInputMode

    mov  cs:[_bInputMode], al

ExitkSetInputMode:
    popf
    ret
_kSetInputMode  endp  


;****************************************************************************
; Get keyboard input mode
; Input
;   none
; Return
;   AL    input mode
;****************************************************************************

_kGetInputMode  proc  near     
    mov   al, cs:[_bInputMode]
    ret
_kGetInputMode  endp 

Codesg  ends
        end  begin


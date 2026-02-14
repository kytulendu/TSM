public _bKDControlBlock
public _bInputMode       
public _bKeypadMode
public _bLockMode        
public _bGraphicKeyPadModeKey  
public _bThaiKeyPadModeKey     
public _wKbFeatureEnable 
public _wKbHotKeyEnable  
public _bKbTableNumber   
public _wClickDuration   
public _wClickTone       
public _bThaiKeyEnable   
public _wSpecialThaiKey  

Codesg  segment  para  public  'code'
      assume  cs:Codesg, ds:Codesg

_bKDControlBlock  label  byte
    _bInputMode             db     0       ; Current Keyboard input mode                 
    _bLockMode              db     0       ; Lock status of Keyboard input mode
    _bKeypadMode            db     0       ; Current Keypad mode
    _bKbTableNumber         db     0       ; Current convert table number
                                           ; (keyboard layout 0 - Patachote, 1 - Gesmanee
    _wKbFeatureEnable       dw     07h     ; Keyboard feature enable word
    _wKbHotKeyEnable        dw     02h     ; Keyboard hot keys enable word 
    _bGraphicKeyPadModeKey  db     4bh     ; Scan code of key assigned to graphic keypad mode hot key
    _bThaiKeyPadModeKey     db     4dh     ; Scan code of key assigned to Thai numeric keypad mode hot key
    _wClickDuration         dw     120     ; Click duration
    _wClickTone             dw     400     ; Click tone
    _bThaiKeyEnable         db     1       ; Select Thai keys enable byte
    _wSpecialThaiKey        dw     0       ; Special select Thai key value
Codesg  ends
        end  



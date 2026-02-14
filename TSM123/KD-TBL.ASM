include kd-const.inc

public  _bKbConvertTable1
; public  _bKbConvertTable2
public  _bUserKbSALA_A_ScanCode
public  _bUserKbThai_0_ScanCode
public  _bThaiNumericTable
public  _bThaiGraphicTable

;****************************************************************************
; THAI ASCII CODES
; For translation of keyboard scan codes from printable english chars
; to thai character codes.
; The even entries are the base-case codes. (e.e., unshifted)
; The odd entries are the the corresponding shift-case codes.
; ( FOR SCAN CODE 1 TO 53)
;****************************************************************************

Codesg  segment  para  public  'code'
    assume  cs:codesg, ds:codesg

_bKbConvertTable1       db  _ESC,  _ESC               ;     --- ESC key
                        db  0EFH,  '#'	               ; ï # --- '1' KEY
                        db  '/',   0F1H               ; / ñ --- '2' KEY
                        db  '_',   0F2H               ; _ ò --- '3' KEY
                        db  0C0H,  0F3H               ; À ó --- '4' KEY
                        db  0B6H,  0F4H               ; ¶ ô --- '5' KEY
                        db  0D8H,  0D9H               ; Ø Ù --- '6' KEY
                        db  0D6H,  0DFH               ; Ö BAHT -- '7' KEY
                        db  0A4H,  0F5H               ; ¤ õ --- '8' KEY
                        db  0B5H,  0F6H               ; µ ö --- '9' KEY
                        db  0A8H,  0F7H               ; ¨ ÷ --- '0' KEY
                        db  0A2H,  0F8H               ; ¢ ø --- '-' KEY
                        db  0AAH,  0F9H               ; ª ù --- '=' KEY
                        db  BS,    BS  	;     --- BS KEY
                        db  HT,    NUL	               ;     --- TAB KEY


;****************************************************************************
;  NOTE:
;  DOS 3.3 int 16h seems to have reserved the ASCII code
;  0F0h and 0E0H (ð and à) for some special purposes which
;  is unclear at the moment, so must assign different codes
;  for the 2 characters or DOS will discard them.
;  The code to be used for both will be 080h. Steps to convert
;  the arbitrarily assigned codes back to the correct ASCII codes
;  will be included in the new int 16h. (using the unchanged
;  scan codes).
;****************************************************************************

                        db  0E6H,  SPC_CODE	; æ ð --- 'Q' KEY
                        db  0E4H,  '"'	               ; ä " --- 'W' KEY
                        db  0D3H,  0AEH               ; Ó ® --- 'E' KEY
                        db  0BEH,  0B1H               ; ¾ ± --- 'R' KEY
                        db  0D0H,  0B8H               ; Ð ¸ --- 'T' KEY
                        db  0D1H,  0EDH               ; Ñ í --- 'Y' KEY
                        db  0D5H,  0EAH               ; Õ ê --- 'U' KEY
                        db  0C3H,  0B3H               ; Ã ³ --- 'I' KEY
                        db  0B9H,  0CFH               ; ¹ Ï --- 'O' KEY
                        db  0C2H,  0ADH               ; Â ­ --- 'P' KEY
                        db  0BAH,  0B0H               ; º ° --- '[' KEY
                        db  0C5H,  ','	               ; Å , --- ']' KEY
                        db  CR,    CR	               ;     --- CR KEY
                        db  0FFH,  0FFH               ;     --- CTRL KEY
                        db  0BFH,  0C4H               ; ¿ Ä --- 'A' KEY
                        db  0CBH,  0A6H               ; Ë ¦ --- 'S' KEY
                        db  0A1H,  0AFH               ; ¡ ¯ --- 'D' KEY
                        db  0B4H,  0E2H               ; ´ â --- 'F' KEY
                        db  SPC_CODE, 0ACH            ; à ¬ --- 'G' KEY
                        db  0E9H,  0E7H               ; é ç --- 'H' KEY
                        dB  0E8H,  0EBH               ; è ë --- 'J' KEY
                        db  0D2H,  0C9H               ; Ò É --- 'K' KEY
                        db  0CAH,  0C8H               ; Ê È --- 'L' KEY
                        db  0C7H,  0ABH               ; Ç « --- ';' KEY
                        db  0A7H,  '.'	               ; § . --- ''' KEY
                        db  0E5H,  0FAH               ; å ú --- '`' KEY
                        db  0FFH,  0FFH
                        db  0A3H,  0A5H               ;     --- '\' KEY
                        db  0BCH,  '('	               ; ¼ ( --- 'Z' KEY
                        db  0BBH,  ')'	               ; » ) --- 'X' KEY
                        db  0E1H,  0A9H               ; á © --- 'C' KEY
                        db  0CDH,  0CEH               ; Í Î --- 'V' KEY
                        db  0D4H,  0DAH               ; Ô Ú --- 'B' KEY
                        db  0D7H,  0ECH               ; × ì --- 'N' KEY
                        db  0B7H,  '?'	               ; · ? --- 'M' KEY
                        db  0C1H,  0B2H               ; Á ² --- ',' KEY
                        db  0E3H,  0CCH               ; ã Ì --- '.' KEY
                        db  0BDH,  0C6H               ; ½ Æ --- '/' KEY

CONVERT_TABLE_SZ  =  (offset $ - offset _bKbConvertTable1) / 2

comment %
_bKbConvertTable2       db  _ESC,  _ESC               ;     --- ESC key
                        db  '=',  '#'	               ; = # --- '1' KEY
                        db  '2',  '"'	               ; 2 " --- '2' KEY
                        db  '3',  '%'	               ; 3 % --- '3' KEY
                        db  '4',  ','	               ; 4 , --- '4' KEY
                        db  '5',  '?'	               ; 5 ? --- '5' KEY
                        db  0D9H, 0D8H	               ; Ù Ø --- '6' KEY
                        db  '7', 0DFH	               ; 7 BAHT -- '7' KEY
                        db  '8',  '.'	               ; 8 . --- '8' KEY
                        db  '9',  '('	               ; 9 ( --- '9' KEY
                        db  '0',  ')'	               ; 0 ) --- '0' KEY
                        db  '1',  '-'	               ; 1 - --- '-' KEY
                        db  '6',  '+'	               ; 6 + --- '=' KEY
                        db  BS,  BS	               ;     --- BS KEY
                        db  HT,  NUL	               ;     --- TAB KEY

;****************************************************************************
;	NOTE:
;	DOS 3.3 int 16h seems to have reserved the ASCII code
;	0F0h and 0E0H (ð and à) for some special purposes which
;	is unclear at the moment, so must assign different codes
;	for the 2 characters or DOS will discard them.
;	The code to be used for both will be 080h. Steps to convert
;	the arbitrarily assigned codes back to the correct ASCII codes
;	will be included in the new int 16h. (using the unchanged
;	scan codes).
;****************************************************************************

                        db  0E7H, 0EAH	               ; ç ê --- 'Q' KEY
                        db  0B5H, 0C4H	               ; µ Ä --- 'W' KEY
                        db  0C2H, 0E6H	               ; Â æ --- 'E' KEY
                        db  0CDH, 0ADH 	; Í ­ --- 'R' KEY
                        db  0C3H, 0C9H	               ; Ã É --- 'T' KEY
                        db  0E8H, 0D6H	               ; è Ö --- 'Y' KEY
                        db  0B4H, 0BDH	               ; ´ ½ --- 'U' KEY
                        db  0C1H, 0ABH	               ; Á « --- 'I' KEY
                        db  0C7H, 0B6H	               ; Ç ¶ --- 'O' KEY
                        db  0E1H, 0B2H	               ; á ² --- 'P' KEY
                        db  0E3H, 0CFH	               ; ã Ï --- '[' KEY
                        db  0ACH, 0C6H	               ; ¬ Æ --- ']' KEY
                        db  CR,   CR	               ;     --- CR KEY
                        db  0FFH, 0FFH	               ;     --- CTRL KEY
                        db  0E9H, 0EBH	               ; é ë --- 'A' KEY
                        db  0B7H, 0B8H	               ; · ¸ --- 'S' KEY
                        db  0A7H, 0D3H	               ; § Ó --- 'D' KEY
                        db  0A1H, 0B3H	               ; ¡ ³ --- 'F' KEY
                        db  0D1H, 0ECH	               ; Ñ ì --- 'G' KEY
                        db  0D5H, 0D7H	               ; Õ × --- 'H' KEY
                        db  0D2H, 0BCH	               ; Ò ¼ --- 'J' KEY
                        db  0B9H, 0AAH	               ; ¹ ª --- 'K' KEY
                        db  SPC_CODE, 0E2H	; à â --- 'L' KEY
                        db  0E4H, 0A6H	               ; ä ¦ --- ';' KEY
                        db  0A2H, 0B1H	               ; ¢ ± --- ''' KEY
                        db  '-',  '%'	               ; - % --- '`' KEY
                        db  0FFH, 0FFH
                        db  '\',  '|'	               ; \ |    --- '\' KEY
                        db  0BAH, 0AEH	               ; º ® --- 'Z' KEY
                        db  0BBH, 0AFH	               ; » ¯ --- 'X' KEY
                        db  0C5H, 0B0H	               ; Å ° --- 'C' KEY
                        db  0CBH, 0C0H	               ; Ë À --- 'V' KEY
                        db  0D4H, 0DAH	               ; Ô Ú --- 'B' KEY
                        db  0A4H, 0C8H	               ; ¤ È --- 'N' KEY
                        db  0CAH, 0CEH	               ; Ê Î --- 'M' KEY
                        db  0D0H, 0BFH	               ; Ð ¿ --- ',' KEY
                        db  0A8H, 0A9H	               ; ¨ © --- '.' KEY
                        db  0BEH, 0CCH	               ; ¾ Ì --- '/' KEY

%
_bUserKbSALA_A_ScanCode   db  ?       ;scan code for sala-a key
_bUserKbThai_0_ScanCode   db  ?       ;scan code for thai 0 key


;****************************************************************************
; Thai numeric table
;****************************************************************************

_bThaiNumericTable      db  0F7H, 0F8H, 0F9H
                        db  02DH, 0F4H, 0F5H
                        db  0F6H, 02BH, 0F1H
                        db  0F2H, 0F3H, SPC_CODE
                        db  02EH


;****************************************************************************
; Thai graphics table
;****************************************************************************

_bThaiGraphicTable      db  098H, 09DH, 099H
                        db  02DH, 09CH, 097H
                        db  09EH, 02BH, 09AH
                        db  09FH, 09BH, 096H
                        db  095H

Codesg  ends
        end  


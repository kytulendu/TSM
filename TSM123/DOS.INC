;****************************************************************************
; FILE          DOS.INC
; MODULE        -
; CREATE BY     SAK  WONGTHANAKARN
; CREATE DATE   June 26, 1991
; MODIFY BY     -
; MODIFY DATE   -
; DESCRIPTION   Define constant variable of dos function calls
;****************************************************************************


DOS                     equ            21h            ; DOS interrupt
PSP_SIZE                equ            100h
TERM_RES                equ            27h            ; Terminate but stay resident
ENVIRONMENT_SEG         equ            02Ch           ;Segment Address of the Environment
CMD_PARM_LENGTH         equ            080h
CMD_PARM_BUFFER         equ            081h


;  DOS (INT 21h) function calls

PRINT_STRING            equ            09h            ; Print string
SET_VECTOR              equ            25h            ; Set interrupt vector
GET_VECTOR              equ            35h            ; Get interrupt vector
OPEN_FILE               equ            3Dh            ; Open file handle
CLOSE_FILE              equ            3Eh            ; Close file handle
READ_FILE               equ            3Fh            ; Read file handle
MOVE_FILE_PTR           equ            42h            ; Move file pointer       
MEM_ALLOC               equ            48h            ; Allocated memory
MEM_DEALLOC             equ            49h            ; Free allocated memory
MEM_MODIFY              equ            4Ah            ; Modify allocated memory
TERMINATE               equ            4Ch            ; Terminate process

; Mode of function

READ_ONLY               equ            00100000b      ; read only, deny write mode
BEGIN_FILE              equ            0              ; move file pointer from beginning of file
END_FILE                equ            2              ; move file pointer from end of file

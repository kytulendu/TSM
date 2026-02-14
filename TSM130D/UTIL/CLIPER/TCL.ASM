        PAGE    60,132
        NAME    TCL
;************
;
;       TCL.ASM
;
;       This file contains somes useful routines for Thai mode handle
;       using the CLIPPER assembly interface.
;
;       Function source.....
;
;               TMODE(switch)		- set video mode to English/Thai
;               CHKBLANK(switch,count)	- set video check blank count
;		KBDMODE(switch)		- set keyboard input mode to English/Thai
;		PRTMODE(switch)		- set printer pad blank Off/On
;
;	15 July 1990 	-	create by Supoat.
;	11 April 1991	-	add new function by Supoat.
;					
;
        INCLUDE EXTENDA.INC


;***************
;
;       define segment names
;
        CODESEG TCL
        DATASEG


;***************
;
;       declaration of public functions
;
        CLpublic <TMODE>
        CLpublic <CHKBLANK>
        CLpublic <KBDMODE>
        CLpublic <PRTMODE>


;***************
;
;       Static data
;
        CLstatic <int dummy 0>

;***************
;
;       Equates
;

$define FALSE                   0000H
$define TRUE                    0001H
$define TSM                     002FH

;******
;
;       TMODE()
;       Satirapiputkun S.
;       15/07/90
;
;       Switch video mode to Thai mode or normal mode by cal to TSM
;
;       TMODE(switch)
;
;               switch:         numeric -- switch 0 or 1
;					0 = English mode
;					1 = Thai mode
;
        CLfunc void TMODE <int switch>

        CLcode
                MOV     AH,0E7h                 ; TSM mutiplexer number
                MOV     AL,00h                  ; Get instlled state function
                MOV     BH,00h                  ; of SYS manager
                INT     TSM

        ; Retuen AL = installed state (0FFh)
        ;        BX = TSM version number

                CMP     AL,0FFh
                JNE     TMODE_X                 ; No TSM installed

        ; Check video type mono or color

                INT     11H                     ; Get equipment flag
                AND     AL,30h
                MOV     DL,07h                  ; Default is monochrome
                CMP     AL,30h                  ; Is monochrome
                JE      TMODE_1                 ; OK.
                MOV     DL,03h                  ; Else assume color

        ; Set Video handle
TMODE_1:
                MOV     AH,0E7h                 ; TSM mutiplexer number
                MOV     AL,01h                  ; Video handle function
                MOV     BL,01h                  ; Set handle
                MOV     BH,01h                  ; of VDO manager
                MOV     DH,00h                  ; Refresh mode handle
                MOV     CX,00h                  ; Mode options
                INT     TSM

                MOV     AL,DL                   ; Set BIOS mode
                MOV     AH,00h
                INT     10h

                MOV     AH,0E7h                 ; TSM mutiplexer number
                MOV     AL,03h                  ; Video mode function
                MOV     BL,01h                  ; Set video
                MOV     BH,01h                  ; of VDO manager
                MOV     DX,switch               ; use input switch
                AND     DX,1
                MOV     DH,DL                   ; DH = 0 or 1
                INT     TSM

TMODE_X:

        ; no return value
        CLret


;******
;
;       CHKBLANK()
;       Satirapiputkun S.
;       15/07/90
;
;       Enable check blank mode on or off
;
;       CHKBLANK(switch,count)
;
;               switch:         numeric -- switch 0 or 1
;               count:          numeric -- number of blank count 0-7
;
        CLfunc void CHKBLANK <int switch,int count>

        CLcode
                MOV     AH,0E7h                 ; TSM mutiplexer number
                MOV     AL,05h                  ; Check Blank function
                MOV     BL,00h                  ; Get function
                MOV     BH,01h                  ; of VDO manager
                INT     TSM                     ; Read current check blank

        ; Return DH = check blank status (0 = off)
        ;        DL = check blank count
        ;

                MOV     AX,switch               ; use input switch
                AND     AX,1
                MOV     DH,AL                   ; DH = 0 or 1
                CMP     DH,0                    ; disable
                JE      CHKBLANK_1

                MOV     AX,count                ; use input count
                AND     AX,07h
                MOV     DL,AL                   ; DL = blank count

CHKBLANK_1:
                MOV     AH,0E7h                 ; TSM mutiplexer number
                MOV     AL,05h                  ; Check Blank function
                MOV     BL,01h                  ; Set function
                MOV     BH,01h                  ; of VDO manager
                INT     TSM

        ; no return value
        CLret


;******
;
;       KBDMODE()
;       Satirapiputkun S.
;       11/04/91
;
;       Switch keyboard layout to English or Thai
;
;       KBDMODE(switch)
;
;               switch:         numeric -- switch 0 or 1
;					0 = English mode
;					1 = Thai mode
;
        CLfunc void KBDMODE <int switch>

        CLcode
                MOV     AX,switch               ; use input switch
                AND     AX,1
                MOV     DH,AL                   ; DH = 0 or 1

		MOV     AH,0E7h                 ; TSM mutiplexer number
                MOV     AL,01h                  ; Select function 1
                MOV     BL,01h                  ; Set keyboard input mode func.
                MOV     BH,02h                  ; of KBD manager
                INT     TSM

        ; no return value
        CLret


;******
;
;       PRTMODE()
;       Satirapiputkun S.
;       11/04/91
;
;       Set printer pad blank mode
;
;       PRTMODE(switch)
;
;               switch:         numeric -- switch 0 , 1 or 2
;					0 = disable pad blank
;					1 = enable pad blank to n
;					2 = enable pad blank to n+1 (default)
;
;	Note:- Reset command (ESC '@') will change print mode to default (2)
;
        CLfunc void PRTMODE <int switch>

        CLcode
                MOV     AX,switch               ; use input switch
                AND     AX,3
                MOV     BL,AL                   ; BL = 0 , 1 or 2

		MOV     AH,0E7h                 ; TSM mutiplexer number
                MOV     AL,08h                  ; Select function 8
                MOV     BH,03h                  ; of PRT manager
                INT     TSM

        ; no return value
        CLret


; end of assembly
                END
; eof TCL.ASM


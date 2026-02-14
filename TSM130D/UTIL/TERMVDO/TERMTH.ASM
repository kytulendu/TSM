PAGE	55,132
TITLE	TERMTH - dBASE III IBM PC Terminal OS (TOS) Interface 
SUBTTL	TERMTH - Main Code
;
;=======================================================================;
;				CHANGE LOG				;
;	$Log:	termpc.asm,v $
; Revision 2.12  85/11/15  08:32:17  jsg
; 	dev	skip unnecessary border color changes
; 
; Revision 2.11  85/10/24  14:58:05  jsg
; 	3169	change conout() to skip scroll check on output of bell char
; 
; Revision 2.10  85/10/07  22:19:20  jebl
; 	????   Fix  erabox() so that first row and last row can be equal.
; 
; Revision 2.9  85/10/04  09:42:54  paulca
; Remove definitions and variables already
; existing in TERMEURO.ASM
; 
; Revision 2.8  85/08/20  17:07:43  jsg
; 	dev	HIC  chg seg DATA to seg DGROUP
; 
; Revision 2.7  85/08/15  23:14:47  jebl
; 	PTR 2193  Fix B/W cursor shape.
; 
; Revision 2.6  85/08/12  22:48:47  jebl
; ;	dev	See NOTE 1 below.
; 
;
; Revision 2.5  85/07/07  23:48:27  jebl
; 	dev	Finally, curon value is fetched in xcinit and used to
; 		restore cursor after it is turned off.
; 
; Revision 2.4  85/07/07  22:52:03  jebl
; 	dev	Change "curon" back to block because B/W and color have
; 		different code. curon = 607 for color; = 0c0b for B/W
; 		and it may be different for Herc. EGA, etc.
; 
; Revision 2.3  85/07/07  22:21:00  jebl
; 	dev	Change cursor from block to underline (curon = 607h)
; 
; Revision 2.2  85/06/13  09:35:38  nelson
; 	dev	took out LSTOUT LISTER PRTCOL PRTROW and transfer them to iout.c
; 
; Revision 2.1  85/06/12  21:59:02  jsg
; 	dev	fix erabox() to erase box
; 		add scursor(), region(), setscrl(), swcolor(),
; 		schilit(), numlock()
; 
; Revision 2.0  85/06/03  22:21:51  dbase
; 		Initial version under RCS
; 
; NOTE 1: Changes made by mdt on 85/08/05  12:00:00
;
;		Seperated code and data into different segments.
;
;		Added code to read break state ( in xcinit ) save,
;		set to OFF while dbase is running and then restore
;		on exit.
;
;		Made calls to european translate routines unconditional
;
;		Fix bug with BAKUP. Backing to 0,0 will now leave the
;		cursor at 0,0.
;
;		Remove equs and macros to work with new DOS.MAC
;=======================================================================;
;	05/14/85 1258	jsg	reinitialize color if re-entry		;
;	05/08/85 1237	jsg	remove code for old fix to /W problem	;
;	05/06/85	pc	Add UK English, move European table	;
;				includes into termeuro.inc		;
;	04/10/85	pc	Add European support			;
;				Add Swedish and Spanish support		;
;	04/03/85	jsg	change routine entry/exit		;
;				change prtline to word			;
;				change cursor left comment for scceos()	;
;				added routine to ignore CTRL-C		;
;	03/22/85	jsg	support /W in SCOLOR			;
;	02/21/85 1073	rjd	Correct scrolling problem in SCRUP().	;
;	02/01/85	jsg	handle border intensity properly	;
;	01/31/85	jsg	reset colors on monitor swap		;
;	01/29/85	jsg	creation of IBM PC term module		;
;	01/18/85	jsg	remove fastmsg()			;
;				change getcolor() to gcolor()		;
;	01/16/85	jsg	changed cinit() to xcinit()		;
;				changed sconoff() to cswitch()		;
;	01/08/85	jsg	creation of skeleton term module	;
;									;
;=======================================================================;

INCLUDE DOS.MAC
;
; The following defines which language to assemble for
;
;


BS	equ	08H		; Backspace
CR	equ	0DH		; Carriage return
LF	equ	0AH		; Line feed
FF	equ	0CH		; Form feed
ESC	equ	27		; Escape character

MSDOS	equ	21H		; Generic DOS calls
VIDEO	equ	10H		; IBM CRT Output interrupt
KBDIO	equ	16H		; IBM Keyboard Input interrupt
;
;
; The following are mask definitions for the character
; attributes of the collation table and define whether
; a character appears in either TWO1TAB or ONE2TAB
;
;
STDCLR	 equ	0001H		; Default standard attribute  ***
ENHCLR	 equ	0201H		; Default enhanced attribute  ***
GLBCLR	 equ	0000H		; Default global attribute    ***
CLRINTEN equ	0100H		; High intensity	      ***		

CUROFF	 equ	0F00H		; Cursor off
LOWR	 equ	184FH		; Lower right address;

				; IN CONFIGDB.C !!!!
	PAGE

;=======================================================================;
; Lines ending with *** are to be set appropriately for the hardware.	;
; Color prefernece: standard color - white; enhanced color -		;
; reverse white; and background/border - black.  BOTTOM line is last	;
; positionable line +1. I.E. on a 25 line screen, lines are 0 to 24,	;
; BOTTOM should be set to 25.						;
;=======================================================================;


;
;	Data Area
;

	DSEG

curon	 dw	0		; Cursor on mode 
color	 dw	STDCLR		; Current attribute
colorstd dw	STDCLR		; Standard attribute
colorenh dw	ENHCLR		; Enhanced attribute
colorglb dw	GLBCLR		; Global attribute

crtaddr	 dw	0		; Video RAM address
curpos	 dw	0		; Cursor position
bottom	 db	25		; Bottom line  ***

upleft	 dw	0		; upper left corner (row,col)
lowright dw	LOWR		; Lower right corner (25,79)

active	 db	0		; Active screen
brstate	 db	0		; Original system break state
arrows	 db	'A'-40H		; Home
	 db	'E'-40H		;  ^
	 db	'R'-40H		; PgUp
	 db	0
	 db	'S'-40H		;  <-
	 db	0
	 db	'D'-40H		;  ->
	 db	0
	 db	'F'-40H		;  End
	 db	'X'-40H		;  v
	 db	'C'-40H		; PgDn
	 db	'V'-40H		; Ins
	 db	'G'-40H		; Del
	 db	'Z'-40H		; ^<-
	 db	'B'-40H		; ^->
	 db	'W'-40H		; ^End
	 db	1EH		; ^PgDn
	 db	1DH		; ^Home
	 db	1FH		; ^PgUp

;==============================================================================
;
;	TSM'S Assigned Sub-channel
;
;==============================================================================
MULTIPLEXER_INT		equ	02fh	;Multiplexer interrupt
_TSM_MUX_NUM		equ	0E7h	;TSM multiplexer number
INSTALLED		equ	0FFh

_SYS_CHANNEL_NUM	equ	0	;Channel number of system functions
_TVM_CHANNEL_NUM	equ	1	;Channel number of Thai video mgr.
_TKM_CHANNEL_NUM	equ	2	;Channel number of Thai kb mgr.
_TPM_CHANNEL_NUM	equ	3	;Channel number of Thai printer mgr.
_TLM_CHANNEL_NUM	equ	4	;Channel number of Thai library mgr.

_S_GET_INSTALLED_STATE	equ	0
_V_VIDEO_HANDLE		equ	1	;Control active video handle
_K_THAI_STATUS		equ	1

;TVM :- Video Handle's Sub-functions
_GET_VIDEO_HANDLE	equ	0	;Get video handle
_SET_VIDEO_HANDLE	equ	1	;Set video handle
HANDLE_3		=	3	;3 - Thai 25 lines mode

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

boffset_table	label	byte
	db	SEQ_G04		;00 NUL
	db	SEQ_G04		;01 SOH
	db	SEQ_G04		;02 STX
	db	SEQ_G04		;03 EXT
	db	SEQ_G04		;04 EOT
	db	SEQ_G04		;05 ENQ
	db	SEQ_G04		;06 ACK
	db	SEQ_G04		;07 BEL
	db	SEQ_G04		;08 BS
	db	SEQ_G04		;09 HT
	db	SEQ_G04		;0A LF
	db	SEQ_G04		;0B VT
	db	SEQ_G04		;0C FF
	db	SEQ_G04		;0D CR
	db	SEQ_G04		;0E SO
	db	SEQ_G04		;0F SI
	db	SEQ_G04		;10 DLE
	db	SEQ_G04		;11 DC1
	db	SEQ_G04		;12 DC2 
	db	SEQ_G04		;13 DC3
	db	SEQ_G04		;14 DC4
	db	SEQ_G04		;15 NAK
	db	SEQ_G04		;16 SYN
	db	SEQ_G04		;17 ETB
	db	SEQ_G04		;18 CAN
	db	SEQ_G04		;19 EM
	db	SEQ_G04		;1A SUB
	db	SEQ_G04		;1B ESC
	db	SEQ_G04		;1C FS
	db	SEQ_G04		;1D GS
	db	SEQ_G04		;1E RS
	db	SEQ_G04		;1F US
	db	SEQ_G04		;20 SP
	db	SEQ_G04		;21 !
	db	SEQ_G04		;22 "
	db	SEQ_G04		;23 #
	db	SEQ_G04		;24 $
	db	SEQ_G04		;25 %
	db	SEQ_G04		;26 &
	db	SEQ_G04		;27 '
	db	SEQ_G04		;28 (
	db	SEQ_G04		;29 )
	db	SEQ_G04		;2A *
	db	SEQ_G04		;2B +
	db	SEQ_G04		;2C ,
	db	SEQ_G04		;2D -
	db	SEQ_G04		;2E .
	db	SEQ_G04		;2F /
	db	SEQ_G04		;30 0
	db	SEQ_G04		;31 1
	db	SEQ_G04		;32 2
	db	SEQ_G04		;33 3
	db	SEQ_G04		;34 4
	db	SEQ_G04		;35 5
	db	SEQ_G04		;36 6
	db	SEQ_G04		;37 7
	db	SEQ_G04		;38 8
	db	SEQ_G04		;39 9
	db	SEQ_G04		;3A :
	db	SEQ_G04		;3B ;
	db	SEQ_G04		;3C <
	db	SEQ_G04		;3D =
	db	SEQ_G04		;3E >
	db	SEQ_G04		;3F ?
	db	SEQ_G04		;40 @
	db	SEQ_G04		;41 A
	db	SEQ_G04		;42 B
	db	SEQ_G04		;43 C
	db	SEQ_G04		;44 D
	db	SEQ_G04		;45 E
	db	SEQ_G04		;46 F
	db	SEQ_G04		;47 G
	db	SEQ_G04		;48 H
	db	SEQ_G04		;49 I
	db	SEQ_G04		;4A J
	db	SEQ_G04		;4B K
	db	SEQ_G04		;4C L
	db	SEQ_G04		;4D M
	db	SEQ_G04		;4E N
	db	SEQ_G04		;4F O
	db	SEQ_G04		;50 P
	db	SEQ_G04		;51 Q
	db	SEQ_G04		;52 R
	db	SEQ_G04		;53 S
	db	SEQ_G04		;54 T
	db	SEQ_G04		;55 U
	db	SEQ_G04		;56 V
	db	SEQ_G04		;57 W
	db	SEQ_G04		;58 X
	db	SEQ_G04		;59 Y
	db	SEQ_G04		;5A Z
	db	SEQ_G04		;5B [
	db	SEQ_G04		;5C \
	db	SEQ_G04		;5D ]
	db	SEQ_G04		;5E ^
	db	SEQ_G04		;5F _
	db	SEQ_G04		;60 `
	db	SEQ_G04		;61 a
	db	SEQ_G04		;62 b
	db	SEQ_G04		;63 c
	db	SEQ_G04		;64 d
	db	SEQ_G04		;65 e
	db	SEQ_G04		;66 f
	db	SEQ_G04		;67 g
	db	SEQ_G04		;68 h
	db	SEQ_G04		;69 i
	db	SEQ_G04		;6A j
	db	SEQ_G04		;6B k
	db	SEQ_G04		;6C l
	db	SEQ_G04		;6D m
	db	SEQ_G04		;6E n
	db	SEQ_G04		;6F o
	db	SEQ_G04		;70 p
	db	SEQ_G04		;71 q
	db	SEQ_G04		;72 r
	db	SEQ_G04		;73 s
	db	SEQ_G04		;74 t
	db	SEQ_G04		;75 u
	db	SEQ_G04		;76 v
	db	SEQ_G04		;77 w
	db	SEQ_G04		;78 x
	db	SEQ_G04		;79 y
	db	SEQ_G04		;7A z
	db	SEQ_G04		;7B {
	db	SEQ_G04		;7C |
	db	SEQ_G04		;7D }
	db	SEQ_G04		;7E ~
	db	SEQ_G04		;7F DEL
	db	SEQ_G04		;80 Ä
	db	SEQ_G04		;81 Å
	db	SEQ_G04		;82 Ç
	db	SEQ_G04		;83 É
	db	SEQ_G04		;84 Ñ
	db	SEQ_G04		;85 Ö
	db	SEQ_G04		;86 Ü
	db	SEQ_G04		;87 á
	db	SEQ_G04		;88 à
	db	SEQ_G04		;89 â
	db	SEQ_G04		;8A ä
	db	SEQ_G04		;8B ã
	db	SEQ_G04		;8C å
	db	SEQ_G04		;8D ç
	db	SEQ_G04		;8E é
	db	SEQ_G04		;8F è
	db	SEQ_G04		;90 ê
	db	SEQ_G04		;91 ë
	db	SEQ_G04		;92 í
	db	SEQ_G04		;93 ì
	db	SEQ_G04		;94 î
	db	SEQ_G04		;95 ï
	db	SEQ_G04		;96 ñ
	db	SEQ_G04		;97 ó
	db	SEQ_G04		;98 ò
	db	SEQ_G04		;99 ô
	db	SEQ_G04		;9A ö
	db	SEQ_G04		;9B õ
	db	SEQ_G04		;9C ú
	db	SEQ_G04		;9D ù
	db	SEQ_G04		;9E û
	db	SEQ_G04		;9F ü
	db	SEQ_G04		;A0 †
	db	SEQ_G01		;A1 °
	db	SEQ_G01		;A2 ¢
	db	SEQ_G01		;A3 £
	db	SEQ_G01		;A4 §
	db	SEQ_G01		;A5 •
	db	SEQ_G01		;A6 ¶
	db	SEQ_G01		;A7 ß
	db	SEQ_G01		;A8 ®
	db	SEQ_G01		;A9 ©
	db	SEQ_G01		;AA ™
	db	SEQ_G01		;AB ´
	db	SEQ_G01		;AC ¨
	db	SEQ_G01		;AD ≠
	db	SEQ_G02		;AE Æ
	db	SEQ_G02		;AF Ø
	db	SEQ_G02		;B0 ∞
	db	SEQ_G01		;B1 ±
	db	SEQ_G01		;B2 ≤
	db	SEQ_G01		;B3 ≥
	db	SEQ_G01		;B4 ¥
	db	SEQ_G01		;B5 µ
	db	SEQ_G01		;B6 ∂
	db	SEQ_G01		;B7 ∑
	db	SEQ_G01		;B8 ∏
	db	SEQ_G01		;B9 π
	db	SEQ_G01		;BA ∫
	db	SEQ_G01		;BB ª
	db	SEQ_G01		;BC º
	db	SEQ_G01		;BD Ω
	db	SEQ_G01		;BE æ
	db	SEQ_G01		;BF ø
	db	SEQ_G01		;C0 ¿
	db	SEQ_G01		;C1 ¡
	db	SEQ_G01		;C2 ¬
	db	SEQ_G01		;C3 √
	db	SEQ_G04		;C4 ƒ
	db	SEQ_G01		;C5 ≈
	db	SEQ_G04		;C6 ∆
	db	SEQ_G01		;C7 «
	db	SEQ_G01		;C8 »
	db	SEQ_G01		;C9 …
	db	SEQ_G01		;CA  
	db	SEQ_G01		;CB À
	db	SEQ_G01		;CC Ã
	db	SEQ_G01		;CD Õ
	db	SEQ_G01		;CE Œ
	db	SEQ_G03		;CF œ
	db	SEQ_G03		;D0 –
	db	SEQ_G09		;D1 —
	db	SEQ_G03		;D2 “
	db	SEQ_G03		;D3 ”
	db	SEQ_G08		;D4 ‘
	db	SEQ_G09		;D5 ’
	db	SEQ_G09		;D6 ÷
	db	SEQ_G09		;D7 ◊
	db	SEQ_G05		;D8 ÿ
	db	SEQ_G06		;D9 Ÿ
	db	SEQ_G07		;DA ⁄
	db	SEQ_G03		;DB €
	db	SEQ_G03		;DC ‹
	db	SEQ_G03		;DD ›
	db	SEQ_G03		;DE ﬁ
	db	SEQ_G03		;DF ﬂ
	db	SEQ_G03		;E0 ‡
	db	SEQ_G03		;E1 ·
	db	SEQ_G03		;E2 ‚
	db	SEQ_G03		;E3 „
	db	SEQ_G03		;E4 ‰
	db	SEQ_G03		;E5 Â
	db	SEQ_G03		;E6 Ê
	db	SEQ_G07		;E7 Á
	db	SEQ_G10		;E8 Ë
	db	SEQ_G10		;E9 È
	db	SEQ_G10		;EA Í
	db	SEQ_G10		;EB Î
	db	SEQ_G12		;EC Ï
	db	SEQ_G11		;ED Ì
	db	SEQ_G03		;EE Ó
	db	SEQ_G03		;EF Ô
	db	SEQ_G03		;F0 
	db	SEQ_G03		;F1 Ò
	db	SEQ_G03		;F2 Ú
	db	SEQ_G03		;F3 Û
	db	SEQ_G03		;F4 Ù
	db	SEQ_G03		;F5 ı
	db	SEQ_G03		;F6 ˆ
	db	SEQ_G03		;F7 ˜
	db	SEQ_G03		;F8 ¯
	db	SEQ_G03		;F9 ˘
	db	SEQ_G03		;FA ˙
	db	SEQ_G03		;FB ˚
	db	SEQ_G04		;FC ¸
	db	SEQ_G04		;FD ˝
	db	SEQ_G04		;FE ˛
	db	SEQ_G04		;FF


prv_offset	dw	0	;temperay keep previous offset
cur_offset	dw	0	;temperay keep current offset
crt_mode	db	0	;CRT mode before enter dBASE III
	ENDDS


;
;	Program Segment
;

	TPSEG

;extrn	xlatip:near, xlatop:near


;=======================================================================;
;									;
;	Identification: CCOMBINE					;
;									;
;	Description:	compute how many bytes in 1 column		;
;									;
;	input:	ES:SI	= string pointer 				;
;									;
;	return: AX	= number of byte in 1 column (1,2,3 only)	;
;	Other registers save						;									;
;									;
;=======================================================================;
ccombine	proc	near
	push	si
	push	bx

	mov	bx,offset DGROUP:boffset_table
	mov	al,es:[si]		;Get char no.1
	inc	si
	xlat
	
	cmp	al,SEQ_G01		
	je	cc_1			;Go to next check
	jmp	cc_x			;   else exit

cc_1:	;
	;	Sequence checking between char no.1 and char no.2
	;
	mov	ah,al			;Keep char no.1 sequence
	mov	al,es:[si]		;Read char no.2
	xlat
	shl	ah,1			;Check by AND
	shl	ah,1			;  high nibble of char no.1
	shl	ah,1			;  low  nibble of char no.2
	shl	ah,1			;Zero set = invalid seq.
	and	ah,al
	jnz	cc_2			;Combine OK, save it
	jmp	cc_x			;Invalid sequence
		
cc_2:	;
	;	Sequence checking between char no.2 and char no.3
	;
	mov	ah,al			;Keep char no.2 sequence
	inc	si			;col is 2 bytes
	mov	al,es:[si]		;Read char no.3
	xlat
	shl	ah,1			;Check by AND
	shl	ah,1			;  high nibble of char no.2
	shl	ah,1			;  low  nibble of char no.3
	shl	ah,1			;Zero set = invalid seq.
	and	ah,al
	jz	cc_x

	inc	si			;col is 3 bytes

cc_x:	;
	;	Find col count
	;
	pop	bx
	mov	ax,si
	pop	si
	sub	ax,si			;return count in AX
	ret
ccombine	endp

;=======================================================================;
;									;
;	Identification: COLBYTE						;
;									;
;	Description:	compute how many bytes in 1 column		;
;									;
;	Syntax:		int colbyte(message)				;
;				MESSAGE - Pointer to message		;
;					  NULL terminated		;
;									;
;=======================================================================;
	Fentry	COLBYTE
	push	si
	les	si,[bp+TARG1]		;MESSAGE pointer
	call	ccombine
	pop	si
	Fexit	COLBYTE

;=======================================================================;
;									;
;	Identification: COLINFO						;
;									;
;	Description:	find character column infomation		;
;									;
;	Syntax:		int colinfo(data_begin,offset,array)		;
;			char *data_begin/* point to start count addr */	;
;			int  offset	/* how many byte offset */	;
;									;
;	Return:		array[0]	/* column offset */		;
;			array[1]	/* previous column byte offset*/;
;			array[2]	/* current column byte offset*/	;
;			array[3]	/* next column byte offset */	;
;									;
;=======================================================================;
COFFSET		=	0
PRV_BOFFSET	=	2
CUR_BOFFSET	=	4
NXT_BOFFSET	=	6

	Fentry	COLINFO
	push	si
	push	di
	push	bx
	push	cx

	les	si,[bp+TARG1]		;data_begin (far pointer)
	mov	di,[bp+TARG3]		;offset	to stop	(int)

	add	di,si			;make offset stop address
	mov	[prv_offset],si		;set previous offset
	dec	[prv_offset]
	mov	[cur_offset],si		;set current offset
	xor	cx,cx			;set counter
cl_1:
	cmp	si,di
	jb	cl_1a
	;
	;	If equal then find next column offset
	;
	call	ccombine
	add	si,ax			;next column offset
	jmp	cl_4
	
cl_1a:
	call	ccombine		;test next address
	mov	bx,si
	add	bx,ax
	cmp	bx,di
	ja	cl_3
	je	cl_2

	;
	;	If below then save previous column offset
	;
	inc	cx			;count up
	mov	[prv_offset],si		;save previous column offset
	mov	[cur_offset],bx		;save current offset
	mov	si,bx
	jmp	cl_1a

cl_2:	;
	;	If equal then find next column offset
	;
	inc	cx			;count up
	mov	[prv_offset],si		;save previous column offset
	mov	[cur_offset],bx		;save current offset
	mov	si,bx
	call	ccombine
	add	si,ax			;next column offset
	jmp	cl_4
	
cl_3:	;
	;	If above  then BX is next address
	;
	mov	si,bx

cl_4:	;
	;	Return parameter
	;
	les	di,[bp+TARG1]		;get start offset
	les	bx,[bp+TARG4]		;load array pointer

	sub	si,di
	mov	es:[bx+NXT_BOFFSET],si	;next byte offset
	mov	ax,[cur_offset]
	sub	ax,di
	mov	es:[bx+CUR_BOFFSET],ax	;current byte offset
	mov	ax,[prv_offset]
	sub	ax,di
	mov	es:[bx+PRV_BOFFSET],ax	;previous byte offset
	mov	es:[bx+COFFSET],cx	;column width
	xor	ax,ax
	pop	cx
	pop	bx
	pop	di
	pop	si
	Fexit	COLINFO

;=======================================================================;
;									;
;	Identification: ISUDV						;
;									;
;	Description:	check for up and down vowel			;
;									;
;	Syntax:		int isudv(char)					;
;	Return		True if char is up or down vowel		;
;									;
;=======================================================================;
	Fentry	ISUDV
	push	bx
	mov	ax,[bp+TARG1]		;get character
	mov	bx,offset DGROUP:boffset_table
	xlat
	xor	ah,ah
	and	al,CHAR_T01+CHAR_T02+CHAR_T03+CHAR_T04
	jz	ud_1			;not in group bound
	mov	ax,1
ud_1:
	pop	bx
	Fexit	ISUDV
	
;=======================================================================;
;									;
;	Identification: SETLKS						;
;									;
;	Description:	Set Local keyboard status			;
;									;
;	Syntax:		void setlks(lks)				;
;			int lks = 1 US keyboard				;
;				= 2 Local keyboard			;
;									;
;=======================================================================;
	Fentry	SETLKS
	mov	ax,[bp+TARG1]		;get character
	and	ax,3
	jz	setlks_x
	cmp	al,2
	ja	setlks_x
	dec	al
	mov	ah,SET_KBD_MODE
	call	tos_entry
setlks_x:
	Fexit	SETLKS

;=======================================================================;
;									;
;	Identification: GETLKS						;
;									;
;	Description:	Get current Local keyboard status		;
;									;
;	Syntax:		int getlks()					;
;	Return:		keyboard status					;
;				= 1 US keyboard				;
;				= 2 Local keyboard			;
;									;
;=======================================================================;
	Fentry	GETLKS
	mov	ah,GET_KBD_MODE
	call	tos_entry
	inc	al
	and	ax,3
	Fexit	GETLKS

;==============================================================================
;
;	Check TSM install :- Check TSM has been installed or not
;	Output : Carry Flag set if TSM has installed
;
;==============================================================================
check_TSM_install	proc	near
		push	ax
		mov	ah,_TSM_MUX_NUM			;Call get install 
		mov	al,_S_GET_INSTALLED_STATE	;state of TSM.
		mov	bh,_SYS_CHANNEL_NUM
		int	MULTIPLEXER_INT

		;
		;	Return AL = Install state
		;	       BX = TSM VERSION #
		cmp	al, 0ffh			;set return flag.
		je	check_TSM_install_x
		clc
		pop	ax
		ret

check_TSM_install_x:	;TSM has been installed
		stc
		pop	ax
		ret
check_TSM_install	endp


;=======================================================================;
;									;
;	Identification: INIT_VIDEO					;
;									;
;	Description:	Set up Thai Video mode				;
;									;
;=======================================================================;
init_video	proc	near
		call	check_TSM_install
		jc	inv_1
		;
		;	No Thai System Driver. Put error message here 
		;
		ret

inv_1:		;
		;	Initialize Mode
		;
		mov	dl,7			;monochrome mode
		cmp	[crt_mode],7
		je	inv_2
		mov	dl,3			;color mode
		   
inv_2:	       	mov	ah,_TSM_MUX_NUM  
		mov	al,_V_VIDEO_HANDLE 
		mov	bh,_TVM_CHANNEL_NUM 
		mov	bl,_SET_VIDEO_HANDLE 
		mov	dh,HANDLE_3		;select handle 
		mov	cx,0218h 	     	;Unsave vcb+adjust attr
		int	MULTIPLEXER_INT 

		mov	al,dl
		mov	ah,0
		int	VIDEO
		ret
init_video	endp

;=======================================================================;
;									;
;	Identification: XCINIT						;
;									;
;	Description:	Initializes CRT attributes and returns		;
;			color/mono setting.				;
;									;
;	Syntax:		flgcolor = xcinit()				;
;				Returns TRUE for Color CRTs		;
;					FALSE for Mono CRTs		;
;									;
;	Cursor left:	Don't care					;
;									;
;=======================================================================;

	Fentry	XCINIT
	push	ds
	mov	ax,seg irout
	mov	ds,ax
	mov	dx,offset irout
	mov	ah,25H
	mov	al,23H
	int	MSDOS		; Set INT 23H vector to IROUT
	pop	ds

;	Now read current break state and strore, then set break off

	mov	ah,33h		;Read break state
	mov	al,0		
	int 	MSDOS
	mov	[brstate],dl	;Save current break state - restore on exit
	mov	ah,33h
	mov	al,1		;Set break state
	mov	dl,0		;off
	int	MSDOS
 
	mov	ah,3
	mov	bh,[active]
	int	VIDEO
	mov	[curpos],dx
	mov	ah,15
	int	VIDEO
	mov	[crt_mode],al

	mov	bx,0B000H	;BW CRT
	mov	cx,0c0dh	; cursor for B/W
	cmp	al,7		; BW?
	jz	cinit1
	mov	bx,0B800H	;COLOR CRT
	mov	cx,0607h	; cursor for color CRT
cinit1:
	mov	[curon],cx	; Save cursor shape mode
	cmp	bx,[crtaddr]	; test if different
	jz	cinit4		; jump if same, no color change
	cmp	bh,0B8h		; Color now?
	jz	cinit2		; Jump if true
	mov	ax,STDCLR
	mov	cx,ENHCLR	; Load standard mono colors
	mov	dx,GLBCLR
	jmp	short cinit3
cinit2:
	mov	ax,0007H
	mov	cx,0070H	; Load standard color colors
	xor	dx,dx
cinit3:
	mov	[color],ax
	mov	[colorstd],ax
	mov	[colorenh],cx
	mov	[colorglb],dx
	mov	[crtaddr],bx

cinit4:	;
	;	Set Thai Video Mode
	;
	call	init_video	

	xor	ax,ax		; assume B/W
	cmp	bh,0B8h		; Color?
	jne	cinit5		; jump if B/W
;	mov	ax,[colorglb]
;	call	setbrd		; turn on border
	mov	ax,1		; set True = color
cinit5:
	Fexit	XCINIT
;
;	Control Break Interrupt Handler
;

IROUT	Proc	Far
	clc			; Clear carry to ignore CTRL-C
	ret
IROUT	Endp

;=======================================================================;
;									;
;	Identification: CEXIT						;
;									;
;	Description:	Deinitializes CRT before dBASE III exits.	;
;									;
;	Syntax:		cexit()						;
;									;
;	Cursor left:	Don't care					;
;									;
;=======================================================================;

	Fentry	CEXIT
	;
	;	Set Normal Video Mode
	;
	mov	al,[crt_mode]
	int	VIDEO

	;	Restore original break state
	mov	ah,33h		; Set break state
	mov	al,1
	mov	dl,[brstate]
	int	MSDOS

	Fexit	CEXIT

;=======================================================================;
;									;
;	Identification: CONTST						;
;									;
;	Description:	Returns keyboard status.			;
;			If status test is a destructive read, any	;
;			character found must be buffered for input	;
;			by conin().					;
;									;
;	Syntax:		status = contst()				;
;				Returns FALSE if no character waiting	;
;					TRUE if character waiting	;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	CONTST

	mov	ah,GET_KBD_STOKE	;Get keystoke status
	call	tos_entry		;Return AX = 0 if no char waiting

	Fexit	CONTST	

;=======================================================================;
;									;
;	Identification: CONIN						;
;									;
;	Description:	Input character from keyboard.			;
;			Returns a character if one is available or	;
;			waits until one is available.  Special keys	;
;			should be translated by the following table	;
;			where ever possible.  Only keys with labels	;
;			similiar to those defined below may be		;
;			substituted.					;
;									;
;				Function      Returns	IBM Key		;
;				========      =======	=======		;
;				Left Arrow	^S	Left Arrow	;
;				Right Arrow	^D	Right Arrow	;
;				Up Arrow	^E	Up Arrow	;
;				Down Arrow	^X	Down Arrow	;
;				Back Word	^A	Home		;
;				Forward Word	^F	End		;
;				Page Up		^R	PgUp		;
;				Page Down	^C	PgDp		;
;				Insert		^V	Ins		;
;				Insert Line	^N			;
;				Delete		^G	Del		;
;				Delete Word	^T			;
;				Delete Line	^Y			;
;				Backspace	RUB			;
;				Abort		ESC	Esc		;
;				Pan Left 	^Z	^Left Arrow	;
;				Pan Right	^B	^Right Arrow	;
;				Options		^]	^Home		;
;				Save		^W	^End		;
;				Zoom In		^_	^PgUp		;
;				Zoom Out	^^	^PgDn		;
;				Help		^\			;
;									;
;				Function keys return small negative	;
;				integers.  If a Help key is available,	;
;				then all function keys are considered	;
;				to be programmable.  If no Help key	;
;				is available, the first function key	;
;				should be used as a Help key.		;
;									;
;				Function Key 1	^\ if no Help key	;
;						-1 if Help key		;
;				Function Key 2	-1 if no Help key	;
;						-2 if Help key		;
;				...					;
;									;
;	Syntax:		char = conin()					;
;				Returns character input			;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	CONIN

	mov	ah,READ_KBD_CHAR	;Get a char (wait if necessary)
	call	tos_entry		;Return AL = char, AH = scan code
	test	al,al			; Extended char?
	jz	conin2			; Jmp if extended
	cmp	al,8
	jnz	conin1			; Jmp if not big left arrow
	cmp	ah,14
	jnz	conin1			; Jmp if legit CTRL-H
	mov	al,07FH			; Else, alter to RUB
	jmp	short conin3

conin1:
;	call	xlatip
	jmp	short conin3			; and exit with it

conin2:
	mov	al,ah
	xor	ah,ah
	cmp	al,59			; < F1 key?
	jc	conin1
	je	coninf1				
	cmp	al,69			; > F10 key?
	jnc	conin2a
	sub	ax,59			; Return -1 to -9 for function keys
	neg	ax			; Make it negative
	jmp	conin3a

coninf1:
	mov	ax,1CH			; Return ^\ for F1
	jmp	conin3a

conin2a:
	cmp	al,84			; > Del Key?
	jnc	conin2b
	sub	al,71			; Debias key
	jmp	conin2x

conin2b:
	cmp	al,115			; < CTRL <--
	jc	conin1
	cmp	al,120
	jc	conin2c			; Jmp if less than CTRL-Home
	mov	al,18
	jmp	conin2x

conin2c:
	sub	al,115-13		; Debias key, add table offset

conin2x:
	mov	si,ax
	mov	al,[si+arrows]	; Substitute character

conin3:
	xor	ah,ah

conin3a:
	Fexit	CONIN

;=======================================================================;
;									;
;	Identification: CONOUT						;
;									;
;	Description:	Outputs a single character to the display.	;
;			in the COLOR attribute.  Handles ^G (bell),	;
;			^J (linefeed), and ^M (return).  Handles	;
;			line wrap at column 80.  Handles screen		;
;			scrolling.  Handles blank attribute if not	;
;			done in hardware.  Handles graphics and other	;
;			special characters defined in dbmsxxxx.c module.;
;									;
;	Syntax:		conout(char)					;
;				CHAR - Character to to output		;
;									;
;	Cursor left:	Advanced as required.  Outputting a ^G does	;
;			not affect cursor position.			;
;									;
;=======================================================================;

	Fentry	CONOUT

	mov	ax,[bp+TARG1]		;Character
	mov	dx,[curpos]		;Cursor position
	cmp	al,20H			;Jmp if not CTRL-char
	jnc	conout4
	cmp	al,CR			;Carriage return?
	jnz	conout2
	mov	dl,0
	jmp	conout6

conout2:
	cmp	al,LF			;Line feed?
	jnz	conout3
	inc	dh
	jmp	conout5

conout3:
	cmp	al,7			;Bell?
	jnz	conout4
	mov	ah,SOUND_BELL		;Output character
	mov	al,0			;BELL
	call	tos_entry
	jmp	conout7

conout4:
;	call	xlatop			;Translate output character
	push	ax
	mov	ax,[color]
	call	convrt
	mov	bh,ah
	pop	ax

	mov	ah,WRIET_VDO_CHAR	;Write single char
	call	tos_entry		;Return DX = current cursor position

	or	al,al			;Check cursor increment
	jz	conout_7		;no movement

conout5:
	cmp	dh,[bottom]		;Check for bottom of screen
	jb	conout6
	mov	ax,[colorstd]
	call	convrt
	mov	bh,ah

	mov	ax,[colorstd]
	call	convrt
	mov	bh,ah

	mov	ah,SCROLL_VDO_UP	;Scroll screen up
	mov	al,1			;only 1 row
	mov	cx,[upleft]
	mov	dx,[lowright]
	call	tos_entry

	mov	dx,[lowright]		;Park cursor at bottom left
	xor	dl,dl

conout6:
	mov	[curpos],dx
	mov	ah,SET_CURSOR_POSN
	call	tos_entry

conout7:
	Fexit	CONOUT

;=======================================================================;
;									;
;	Identification: SCURSOR						;
;									;
;	Description:	Turn cursor on or off.                  	;
;									;
;	Syntax:		scursor(flag)					;
;			turn cursor on (flag = true) 			;
;			        or off (flag = false)			;
;	Cursor left:	no change					;
;									;
;=======================================================================;

	Fentry	SCURSOR

	mov	ax,[bp+TARG1]		;Get flag
	mov	cx,curon		;Turn cursor on?
	or	ax,ax
	jnz	scur1			;Jump if cursor is to be turned on
	mov	cx,CUROFF
scur1:
	mov	ah,SET_CURSOR_TYPE	;Set cursor shape
	call	tos_entry

	Fexit	SCURSOR

;=======================================================================;
;									;
;	Identification: BAKUP						;
;									;
;	Description:	Backup and erase character before cursor	;
;			Must handle backing up to end of previous line. ;
;									;
;	Syntax:		bakup()						;
;									;
;	Cursor left:	Previous character position			;
;									;
;=======================================================================;

	Fentry	BAKUP

	mov	dx,[curpos]
	dec	dl			;Decrement column
	jns	bakok			;Jump if on same line
	mov	dl,79			;Else set to RHE of screen
	dec	dh			;Decrement row
	jns	bakok			;Jump if row >= 0
	mov	dx,0			;Else set row to 0 and col to 0

bakok:
	mov	[curpos],dx		;New cursor position

	mov	ax,[color]		;Make attribute
	call	convrt
	mov	bh,ah

	mov	ah,FILL_VDO_CHAR	;Fill character
	mov	al,' '			;with space
	mov	cx,1
	call	tos_entry

	mov	ah,SET_CURSOR_POSN
	call	tos_entry

	Fexit	BAKUP

;=======================================================================;
;									;
;	Identification: FASTMS1						;
;									;
;	Description:	Transfer a line of data directly to CRT at	;
;			current position in the COLOR attribute.	;
;			Message	will not contain any control		;
;			characters.  Handles line wrap at column 80	;
;			and truncates message if end of screen		;
;			encountered.  Handles blank attribute if	;
;			not done in hardware.  Handles graphics and	;
;			other special characters defined in		;
;			dbmsxxxx.c module.				;
;									;
;	Syntax:		fastms1(message)				;
;				MESSAGE - Pointer to message		;
;					  NULL terminated		;
;									;
;	Cursor left:	End of message					;
;									;
;=======================================================================;

	Fentry	FASTMS1

	push	si
	mov	ax,[color]	;Attribute
	call	convrt
	mov	bh,ah

	mov	dx,[curpos]	;Cursor location
	leptr	si,TARG1	;MESSAGE pointer

	mov	ah,WRITE_VDO_CSTR
	call	tos_entry

	pop	si

	Fexit	FASTMS1

;=======================================================================;
;									;
;	Identification: FASTMS2						;
;									;
;	Description:	Transfer a line of data directly to CRT at	;
;			current position. Do the same as fastms1 but    ;
;			Ignor all control characters. 			;
;									;
;	Syntax:		fastms2(message,count)				;
;	Cursor left:	End of message					;
;									;
;=======================================================================;

	Fentry	FASTMS2
	push	si
	push	di
	mov	ax,[color]	; Attribute
	call	convrt
	mov	dx,[curpos]	; Cursor location
	leptr	si,TARG1	; MESSAGE pointer
	mov	cx,[bp+TARG3]	; COUNT
	jcxz	fastms2_x
	call	fast2
fastms2_x:
	pop	di
	pop	si
	Fexit	FASTMS2

;=======================================================================;
;									;
;	Identification: SCFILL						;
;									;
;	Description:	Fills CRT with COUNT characters starting at	;
;			address ROW,COL using the COLOR attribute.	;
;			Character will not be a control character and	;
;			filling must not extend past end of line.	;
;			Must not attempt zero or negative fill counts.	;
;			Handles graphics and other special characters	;
;			defined in dbmsxxxx.c module.			;
;									;
;	Syntax:		scfill(row, col, char, count)			;
;				ROW   - Row to start fill		;
;				COL   - Column to start fill		;
;				CHAR  - Character to display		;
;				COUNT - Number of characters to output	;
;									;
;	Cursor left:	End of filled area				;
;									;
;=======================================================================;

	Fentry	SCFILL

	xor	ch,ch
	mov	cl,[bp+TARG4]		;Count
	jcxz	scfill_x

	mov	ax,[color]		;Attribute
	call	convrt
	mov	bh,ah

	mov	ah,FILL_VDO_CHAR	;Fill character
	mov	al,[bp+TARG3]		;Character 
	mov	dh,[bp+TARG1]		;ROW
	mov	dl,[bp+TARG2]		;COL
	call	tos_entry

	cmp	al,0FFh			;exceed screen ?
	jne	scfill_1

	mov	dx,[lowright]
scfill_1:
	mov	[curpos],dx
	mov	ah,SET_CURSOR_POSN	;Position cursor
	call	tos_entry

scfill_x:
	Fexit	SCFILL

;=======================================================================;
;									;
;	Identification: SCPOS						;
;									;
;	Description:	Position cursor to specified row and column.	;
;			0,0 is upper left hand corner.			;
;									;
;	Syntax:		scpos(row,col)					;
;				ROW - Row to position to		;
;				COL - Column to position to		;
;									;
;	Cursor left:	Position specified				;
;									;
;=======================================================================;

	Fentry	SCPOS

	mov	dh,[bp+TARG1]		;ROW
	mov	dl,[bp+TARG2]		;COL
	mov	[curpos],dx

	mov	ah,SET_CUSROR_POSN	;Set cursor position
	call	tos_entry

	Fexit	SCPOS

;=======================================================================;
;									;
;	Identification: SCRCOL						;
;									;
;	Description:	Returns current CRT column.			;
;			0 is left hand edge.				;
;									;
;	Syntax:		col = scrcol()					;
;				Returns current CRT column		;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	SCRCOL

	xor	ax,ax
	mov	al,byte ptr [curpos]

	Fexit	SCRCOL

;=======================================================================;
;									;
;	Identification: SCRROW						;
;									;
;	Description:	Returns current CRT row.			;
;			0 is top row.					;
;									;
;	Syntax:		row = scrrow()					;
;				Returns current CRT row			;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	SCRROW

	xor	ax,ax
	mov	al,byte ptr [curpos+1]

	Fexit	SCRROW

;=======================================================================;
;									;
;	Identification: ERABOX						;
;									;
;	Description:	Erase a box.  Clears a box to spaces with	;
;			the COLORSTD attribute if practical.		;
;			Must not attempt zero or negative line erases.	;
;									;
;	Syntax:		erabox(rowu, colu, rowl, coll)			;
;				ROWU - Top row in region to scroll	;
;				ROWL - Last row in region		;
;				COLU - Left column in region to scroll	;
;				COLL - Right column in region		;
;									;
;	Cursor left:	Don't care					;
;									;
;=======================================================================;

	Fentry	ERABOX

	mov	ch,[bp+TARG1]		;ROWU
	mov	dh,[bp+TARG3]		;ROWL
	cmp	dh,ch			;Number of lines
	jl	erabox_x

	mov	ax,[colorstd]		;STD attribute
	call	convrt
	mov	bh,ah

	mov	ah,ERASE_VDO_BOX	;Erase box
	mov	al,0			;Blank entire region
	mov	cl,[bp+TARG2]		;COLU
	mov	dl,[bp+TARG4]		;COLL
	call	tos_entry

erabox_x:
	Fexit	ERABOX

;=======================================================================;
;									;
;	Identification: SCCEOL						;
;									;
;	Description:	Erase to END-OF-LINE from cursor position,	;
;			fill with spaces in the COLORSTD attribute	;
;			if practical.					;
;									;
;	Syntax:		scceol()					;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	SCCEOL

	mov	ax,[colorstd]
	call	convrt
	mov	bh,ah

	mov	ah,FILL_VDO_CHAR	;Fill character
	mov	al,' '			;with Blank 
	mov	dx,[curpos]
	mov	cx,80
	sub	cl,dl			;Compute # of spaced needed
	call	tos_entry

	Fexit	SCCEOL

;=======================================================================;
;									;
;	Identification: SCCEOS						;
;									;
;	Description:	Erases window to right and below current	;
;			cursor position, fill with spaces in the	;
;			COLORSTD attribute if practical.		;
;									;
;	Syntax:		scceos()					;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	SCCEOS

	mov	ax,[colorstd]
	call	convrt
	mov	bh,ah

	mov	ah,ERASE_VDO_BOX	;Erase box
	mov	al,0			;Blank entire region
	mov	cx,[curpos]		;Upper left
	mov	dx,LOWR
	call	tos_entry

	Fexit	SCCEOS

;=======================================================================;
;									;
;	Identification: SCERASE						;
;									;
;	Description:	Erase screen and home cursor.			;
;									;
;	Syntax:		scerase()					;
;									;
;	Cursor left:	At home (0,0)					;
;									;
;=======================================================================;

	Fentry	SCERASE

	mov	ax,[colorstd]		;Clear attribute
	call	convrt
	mov	bh,ah

	mov	ah,ERASE_VDO_BOX	;Erase Box
	mov	al,0			;Blank entire region
	mov	cx,0			;Upper left
	mov	dx,LOWR			;Lower right
	call	tos_entry

	mov	dx,0			;Home cursor
	mov	[curpos],dx
	mov	ah,SET_CURSOR_POSN	;Cursor position
	call	tos_entry

	Fexit	SCERASE

;=======================================================================;
;									;
;	Identification: REGION						;
;									;
;	Description:	Function that returns TRUE if scroll region	;
;			code is implemented. 				;
;									;
;	Syntax:		status = region()				;
;									;
;			status is TRUE if scrolling regions allowed     ;
;			For IBMPC status is TRUE			;
;	Cursor left:	Don't care					;
;									;
;=======================================================================;

	Fentry	REGION

	mov	ax,1		;Return TRUE

	Fexit	REGION

;=======================================================================;
;									;
;  	Identification: SETSCRL						;
;									;
;	Description:	Set scroll window				;
;									;
;	Syntax:		setscrl(upper,lower)				;
;				UPPER - top row to scroll		;
;				LOWER - bottom row to scroll		;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	SETSCRL

	mov	al,[bp+TARG1]		;TOP line
	mov	byte Ptr [upleft+1],al		 
	mov	al,[bp+TARG2]		;BOTTOM line
	mov	byte Ptr [lowright+1],al
	inc	al
	mov	[bottom],al		;Save last line for compare

	Fexit	SETSCRL

;=======================================================================;
;									;
;	Identification: SCDEL						;
;									;
;	Description:	Delete line at current cursor line, scroll	;
;			remainder of screen up one line, new line	;
;			at bottom of screen is filled with spaces	;
;			in the COLORSTD attribute if practical.		;
;									;
;	Syntax:		scdel()						;
;									;
;	Cursor left:	Don't care					;
;									;
;=======================================================================;

	Fentry	SCDEL

	mov	ax,[colorstd]
	call	convrt
	mov	bh,ah

	mov	ah,SCROLL_VDO_UP	;Scroll screen up
	mov	al,1			;only 1 row
	mov	cx,[curpos]		;Upper left
	mov	dx,LOWR
	call	tos_entry

	Fexit	SCDEL

;=======================================================================;
;									;
;	Identification: SCINS						;
;									;
;	Description:	Insert blank line at current cursor line,	;
;			scroll screen down one line, line at bottom	;
;			of screen is lost.  Blank line is in the	;
;			COLORSTD attribute if practical.		;
;									;
;	Syntax:		scins()						;
;									;
;	Cursor left:	Don't care					;
;									;
;=======================================================================;

	Fentry	SCINS

	mov	ax,[colorstd]
	call	convrt
	mov	bh,ah

	mov	ah,SCROLL_VDO_DOWN	;Scroll screen down
	mov	al,1			;only 1 row
	mov	cx,[curpos]		;Upper left
	mov	dx,LOWR
	call	tos_entry

	Fexit	SCINS

;=======================================================================;
;									;
;	Identification: SCRDOWN						;
;									;
;	Description:	Scroll region down one line.  Line at botom	;
;			of region is deleted.  Blank line is inserted	;
;			at top of region.  Blank line is filled with	;
;			spaces in the COLORSTD attribute if practical.	;
;			May be implemented using delete/insert line,	;
;			if no hardware/software support.		;
;			Must not attempt zero or negative length	;
;			regions.					;
;									;
;	Syntax:		scrdown(rowu, rowl)				;
;				ROWU - Top row in region		;
;				ROWL - Last row in region		;
;									;
;	Cursor left:	Don't care					;
;									;
;=======================================================================;

	Fentry	SCRDOWN

	mov	ch,[bp+TARG1]		;ROWU
	mov	dh,[bp+TARG2]		;ROWL
	cmp	dh,ch			;Number of lines
	jbe	scrd_x

	mov	ax,[colorstd]
	call	convrt
	mov	bh,ah

	mov	ah,SCROLL_VDO_DOWN	;Scroll screen down
	mov	al,1			;only 1 row
	mov	cl,0			;COLU
	mov	dl,79			;COLL
	call	tos_entry

scrd_x:
	Fexit	SCRDOWN

;=======================================================================;
;									;
;	Identification: SCRUP						;
;									;
;	Description:	Scroll region up one line.  Line at top of	;
;			region is deleted.  Blank line is insered at	;
;			bottom of region.  Blank line is filled with	;
;			spaces in the COLORSTD attribute if practical.	;
;			May be implemented using delete/insert line,	;
;			if no hardware/software support.		;
;			Must not attempt zero or negative length	;
;			regions.					;
;									;
;	Syntax:		scrup(rowu, rowl)				;
;				ROWU - Top row in region		;
;				ROWL - Last row in region		;
;									;
;	Cursor left:	Don't care					;
;									;
;=======================================================================;

	Fentry	SCRUP

	mov	ch,[bp+TARG1]		;ROWU
	mov	dh,[bp+TARG2]		;ROWL
	cmp	dh,ch			;Number of lines
	jbe	scrup_x

	mov	ax,[colorstd]
	call	convrt
	mov	bh,ah

	mov	ah,SCROLL_VDO_UP	;Scroll screen up
	mov	al,1			;only 1 row
	mov	cl,0			;COLU
	mov	dl,79			;COLL
	call	tos_entry

scrup_x:
	Fexit	SCRUP

;=======================================================================;
;									;
;	Identification: GCOLOR						;
;									;
;	Description:	Returns values for STANDARD, ENAHNCED, and	;
;			GLOBAL attributes.				;
;									;
;	Syntax:		gcolor(array)					;
;				Returns					;
;				    ARRAY[0] - Standard attribute	;
;				    ARRAY[1] - Enhanced attribute	;
;				    ARRAY[2] - Global attribute		;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	GCOLOR

	push	ds
	leptr	bx,TARG1		;address of returned attribute array
	mov	ax,[colorstd]
	mov	es:[bx],ax
	mov	ax,[colorenh]
	mov	es:[bx+2],ax
	mov	ax,[colorglb]
	mov	es:[bx+4],ax
	pop	ds

	Fexit	GCOLOR

;=======================================================================;
;									;
;	Identification: SCOLOR						;
;									;
;	Description:	Set display attributes.				;
;									;
;	Syntax:		scolor(standard,enhanced,global)		;
;				STANDARD - Normal display attribute	;
;				ENHANCED - Enhanced display attribute	;
;				GLOBAL   - Global display attribute	;
;									;
;	STANDARD / ENHANCED	Bits	Meaning				;
;				0-3	Foreground color		;
;				4-7	Background color		;
;				8	Intensity			;
;				9	Reverse				;
;				10	Underline			;
;				11	Blink				;
;				12	Blank				;
;				13	Reset to default		;
;									;
;	GLOBAL			Bits	Meaning				;
;				0-3	Foreground color		;
;				4-7	Background color		;
;				8-11	Border color			;
;				12	Border intensity		;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	SCOLOR

	mov	ax,[bp+TARG1]		;STANDARD
	test	ah,20H
	jnz	scolor2			;Jump if reset to default
	mov	[colorstd],ax
	mov	[color],ax

	mov	ax,[bp+TARG2]		;ENHANCED
	mov	[colorenh],ax

	mov	ax,[bp+TARG3]		;GLOBAL
	cmp	ax,[colorglb]		;Test if border color changes
	jz	scolor6			;Done if not true
	mov	[colorglb],ax

scolor1:
;	call	setbrd			;Set up border color
	jmp	short scolor6

scolor2:
	mov	bx,[crtaddr]
	cmp	bh,0B8H			;Test if color display
	jz	scolor3			;Jump true
	mov	ax,STDCLR
	mov	[colorstd],ax		;Reset standard color
	mov	[color],ax		;Reset current color
	mov	ax,ENHCLR
	mov	[colorenh],ax		;Reset enhanced color
	mov	ax,GLBCLR
	mov	[colorglb],ax		;Reset global color
	jmp	short scolor1

scolor3:
	mov	ax,0007H
	mov	[color],ax		;Reset standard color
	mov	[colorstd],ax		;Reset current color
	mov	ax,0070H
	mov	[colorenh],ax		;Reset enhanced color
	mov	ax,GLBCLR
	mov	[colorglb],ax		;Reset global color
	jmp	short scolor1

scolor6:
	Fexit	SCOLOR

;=======================================================================;
;	(Temporary fix for COLOR problem:  color = swcolor(newcolor)    ;
;								        ;
;       Identification: SWCOLOR					        ;
;								        ;
;       Description:    Sets current display attribute to new value.    ;
;		        and returns old display attribute (COLOR) value.;
;								        ;
;       Syntax:	 old_color = swcolor(new_color)				;
;			      Returns old display attribute	        ;
;		 	      new_color - new display attribute value   ;
;								        ;
;       Cursor left:    Not moved				        ;
;								        ;
;=======================================================================;

	Fentry	SWCOLOR

	mov	bx,[bp+TARG1]		; fetch new color argument
	mov	ax,[color]		; return old 'COLOR' to user
	mov	[color],bx

	Fexit	SWCOLOR

;=======================================================================;
;								        ;
;       Identification: NUMLOCK					        ;
;								        ;
;       Description:    Returns current NUMLOCK,CAPS and THAI status	;
;			bit 0 = Num					;
;			    1 = Caps				        ;
;			    2 = <Ready> (unused)		        ;
;			    3 = Thai				        ;
;								        ;
;       Syntax:	 status = numlock()				        ;
;			       Returns current status		        ;
;								        ;
;       Cursor left:    Not moved				        ;
;								        ;
;=======================================================================;

	Fentry	NUMLOCK

	mov	ah,GET_KBD_STAT	; get keyboard shift status
	call	tos_entry
	and	ax,96
	mov	cl,5
	ror	al,cl
	and	ax,07h

	push	ax
	mov	ah,GET_KBD_MODE	; get keyboard mode
	call	tos_entry
	or	ax,ax
	pop	ax
	jz	numl_x
	or	al,08h		; set Thai bit
numl_x:
	Fexit	NUMLOCK

;=======================================================================;
;									;
;	Identification: CSWITCH						;
;									;
;	Description:	Select mono/color monitor.			;
;			Returns FALSE if selection can be made		;
;			otherwise returns TRUE.				;
;									;
;	Syntax:		cswitch(flgcolor)				;
;				FLGCOLOR  = 0  Set to mono		;
;					 <> 0  Set to color		;
;									;
;				Returns FALSE if set is possible	;
;					TRUE if set is not possible	;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	CSWITCH

	mov	ax,1			;Always return TRUE set is not possible

	Fexit	CSWITCH

;=======================================================================;
;									;
;	Identification: SCBRITE						;
;									;
;	Description:	Set display to display further characters	;
;			at enhanced intensity.	Inverse video is	;
;			choice of preference followed by bright and	;
;			underline modes.				;
;									;
;	Syntax:		scbrite()					;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	SCBRITE

	mov	ax,[colorenh]
	mov	[color],ax		; Color for bright

	Fexit	SCBRITE

;=======================================================================;
;									;
;	Identification: SCHILIT						;
;									;
;	Description:	Set display to display further characters	;
;			at high intensity.				;
;									;
;	Syntax:		schilit()					;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	SCHILIT

	mov	ax,[color]
	or	ax,CLRINTEN
	mov	[color],ax		;Color for bright

	Fexit	SCHILIT

;=======================================================================;
;									;
;	Identification: SCSTD						;
;									;
;	Description:	Set display to display further characters	;
;			at standard intensity.				;
;									;
;	Syntax:		scstd()						;
;									;
;	Cursor left:	Not moved					;
;									;
;=======================================================================;

	Fentry	SCSTD

	mov	ax,[colorstd]
	mov	[color],ax		;Color for standard

	Fexit	SCSTD

;=======================================================================;
;	Internal routine to convert attribute codes to local format	;
;=======================================================================;

CONVRT	Proc	NEAR

	push	bx
	xor	bl,bl
	test	ah,1			; Test if bright mode
	jz	convrt1
	or	bl,8			; Set bright attribute
convrt1:
	test	ah,8			; Test if blink mode
	jz	convrt2
	or	bl,80H			; Set blink attribute
convrt2:
	test	ah,10H			; Test if blank mode
	jnz	convrt4			; Quit if true
	push	ax
	mov	ax,[crtaddr]
	cmp	ah,0B8H			; Color display?
	jz	convrt3
	pop	ax
	test	ah,4			; Test if underline mode
	jz	convrt5
	or	bl,1			; Set underline mode
convrt5:
	test	ah,2			; Test if reverse mode
	jz	convrt6
	and	bl,88H
	or	bl,70H
	jmp	convrt4
convrt6:
	test	bl,1
	jnz	convrt4
	and	al,7
	jz	convrt4
	or	bl,7
	jmp	convrt4
convrt3:
	pop	ax
	and	al,77H			; get fg/bg colors
	or	bl,al
convrt4:
	mov	ah,bl
	pop	bx
	ret

CONVRT	Endp

;=======================================================================;
;	FAST1 Internal routine to output a message in fast mode		;
;=======================================================================;

FAST1	Proc	NEAR
	mov	bl,ah			; BL = write attribute

	mov	ah,2			; set cursor position in DX
	mov	bh,0			; page 0
	int	VIDEO

fast1_2:;
	;	LOOP WRITE ONE CHAR
	;
	mov	al,es:[si]		;CHAR TO WRITE
	inc	si			;SKIP
	or	al,al
	jz	fast1_4

	;
	;	WRITE CHARACTER
	;
	mov	cx,1			;ONE CHAR
	mov	ah,9			;WRITE AC FUNCTION
	int	VIDEO

	;
	;	Check cursor incresemnt
	;
	mov	ah,83h
	int	VIDEO
	or	ah,ah
	jz	fast1_2			;Jmp if still on same column

	inc	dl			;Skip column
	cmp	dl,80			;Check for excess screen column
	jb	fast1_3			;Skip if ok

	mov	dl,0			;Set column to begin line
	inc	dh			;Skip row
	cmp	dh,25			;Check for excess screen row
	jb	fast1_3			;Skip if ok

	mov	dx,184Fh		;Point at end screen
	mov	ah,2			; set cursor position in DX
	mov	bh,0			; page 0
	int	VIDEO
	jmp	fast1_4			;Skip if ok

fast1_3:
	mov	ah,2			; set cursor position in DX
	mov	bh,0			; page 0
	int	VIDEO
	jmp	fast1_2			; loop write 

fast1_4:
	mov	[curpos],dx		;save cursor
	ret

FAST1	Endp

;=======================================================================;
;	FAST2 Internal routine to output a message in fast mode		;
;=======================================================================;

FAST2	Proc	NEAR
	mov	bl,ah			; BL = write attribute

	mov	ah,2			; set cursor position in DX
	mov	bh,0			; page 0
	int	VIDEO

fast2_2:;
	;	LOOP WRITE ONE CHAR
	;
	mov	al,es:[si]		;CHAR TO WRITE
	inc	si			;SKIP
	
	push	cx			;save count
	;
	;	WRITE CHARACTER
	;
	mov	cx,1			;ONE CHAR
	mov	ah,9			;WRITE AC FUNCTION
	int	VIDEO

	;
	;	Check cursor incresemnt
	;
	mov	ah,83h
	int	VIDEO
	or	ah,ah
	jz	fast2_3a		;Jmp if still on same column

	inc	dl			;Skip column
	cmp	dl,80			;Check for excess screen column
	jb	fast2_3			;Skip if ok

	mov	dl,0			;Set column to begin line
	inc	dh			;Skip row
	cmp	dh,25			;Check for excess screen row
	jb	fast2_3			;Skip if ok

	mov	dx,184Fh		;Point at end screen
	mov	ah,2			; set cursor position in DX
	mov	bh,0			; page 0
	int	VIDEO
	jmp	fast2_4			;Skip if ok

fast2_3:
	mov	ah,2			; set cursor position in DX
	mov	bh,0			; page 0
	int	VIDEO
fast2_3a:
	pop	cx
	loop	fast2_2			; loop write 

fast2_4:
	mov	[curpos],dx		;save cursor
	ret

FAST2	Endp
;=======================================================================;
;
	ENDTPS

	END



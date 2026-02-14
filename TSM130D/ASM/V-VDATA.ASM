page	60,132
Title	V-VDATA.ASM --- THAI VIDEO DATA MODULE for VGA.
;============================================================================
;
;
;	Program : V-VDATA.ASM
;	Purpose : This module keep the for VGA
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: SAHAVIRIYA OA GROUP
;	Start date	: July 5, 1989
;	Last update	:
;
;
;	Tools		: MASM Version 5.10
;			: LINK Version 3.65
;
;
;	Compile Method	: MASM V-VDATA;
;
;============================================================================

include tsm.inc 		;common equates include file.
ifdef debug
include	v-vdata.pub
endif

public	thai_color_PEL
public	thai_mono_PEL
public	thai_bw_PEL
public	mono_attr_table_vga
public	bw_attr_table
public	print_screen_table_vga
public	enchance_disp_table_vga
public	font_95

code		segment public para 'code'
		assume	cs:code,ds:code

;============================================================================
;
;	VIDEO BIOS DATA TABLE
;
;============================================================================
thai_color_PEL	label	byte
		db	00h,00h,00h	;00 Black
		db	05h,05h,2Fh	;01 Blue
		db	00h,2Ah,00h	;02 Green
		db	00h,2Ah,2Ah	;03 Cyan
		db	2Ah,00h,00h	;04 Red
		db	2Ah,00h,2Ah	;05 Magenta
		db	2Fh,2Fh,05h	;06 Light yellow
		db	2Fh,2Fh,2Fh	;07 White
		db	15h,15h,15h	;08 Gray
		db	15h,15h,3Fh	;09 Light blue
		db	15h,3Fh,15h	;0A Light green
		db	15h,3Fh,3Fh	;0B Light cyan
		db	3Fh,15h,15h	;0C Light red
		db	3Fh,15h,3Fh	;0D Light Magenta
		db	3Fh,3Fh,15h	;0E Light yellow
		db	3Fh,3Fh,3Fh	;0F Bight white

;==============================================================================
;
;	Video shade attribute on VGA monochrome
;
;==============================================================================
thai_mono_PEL	label	byte
		db	SHADE_LEVEL_0	;00 Black
		db	SHADE_LEVEL_1	;01 Blue
		db	SHADE_LEVEL_2	;02 Green
		db	SHADE_LEVEL_3	;03 Cyan
		db	SHADE_LEVEL_4	;04 Red
		db	SHADE_LEVEL_5	;05 Magenta
		db	SHADE_LEVEL_6	;06 Brown
		db	SHADE_LEVEL_7	;07 White
		db	SHADE_LEVEL_8	;08 Gray
		db	SHADE_LEVEL_9	;09 Light blue
		db	SHADE_LEVEL_10	;0A Light green
		db	SHADE_LEVEL_11	;0B Light cyan
		db	SHADE_LEVEL_12	;0C Light red
		db	SHADE_LEVEL_13	;0D Light Magenta
		db	SHADE_LEVEL_14	;0E Light yellow
		db	SHADE_LEVEL_15	;0F Bight white

mono_attr_table_vga	label	byte

		db	BN_BLACK+FN_BLACK       ;00 NUL
		db	BN_BLACK+FN_BLUE  	;01 SOH
		db	BN_BLACK+FN_GREEN 	;02 STX
		db	BN_BLACK+FN_CYAN  	;03 EXT
		db	BN_BLACK+FN_RED		;04 EOT
		db	BN_BLACK+FN_MAGENTA 	;05 ENQ
		db	BN_BLACK+FN_YELLOW	;06 ACK
		db	BN_BLACK+FN_WHITE 	;07 BEL
		db	BN_BLACK+FI_BLACK	;08 BS
		db	BN_BLACK+FI_BLUE  	;09 HT
		db	BN_BLACK+FI_GREEN 	;0A LF
		db	BN_BLACK+FI_CYAN  	;0B VT
		db	BN_BLACK+FI_RED		;0C FF
		db	BN_BLACK+FI_MAGENTA 	;0D CR
		db	BN_BLACK+FI_YELLOW	;0E SO
		db	BN_BLACK+FI_WHITE 	;0F SI
		db	BN_BLUE+FN_BLACK	;10 DLE
		db	BN_BLUE+FN_BLUE  	;11 DC1
		db	BN_BLUE+FN_GREEN 	;12 DC2 
		db	BN_BLUE+FN_CYAN  	;13 DC3
		db	BN_BLUE+FN_RED		;14 DC4
		db	BN_BLUE+FN_MAGENTA 	;15 NAK
		db	BN_BLUE+FN_YELLOW	;16 SYN
		db	BN_BLUE+FN_WHITE 	;17 ETB
		db	BN_BLUE+FI_BLACK	;18 CAN
		db	BN_BLUE+FI_BLUE  	;19 EM
		db	BN_BLUE+FI_GREEN 	;1A SUB
		db	BN_BLUE+FI_CYAN  	;1B ESC
		db	BN_BLUE+FI_RED		;1C FS
		db	BN_BLUE+FI_MAGENTA 	;1D GS
		db	BN_BLUE+FI_YELLOW	;1E RS
		db	BN_BLUE+FI_WHITE 	;1F US
		db	BN_GREEN+FN_BLACK	;20 SP
		db	BN_GREEN+FN_BLUE  	;21 !
		db	BN_GREEN+FN_GREEN 	;22 "
		db	BN_GREEN+FN_CYAN  	;23 #
		db	BN_GREEN+FN_RED		;24 $
		db	BN_GREEN+FN_MAGENTA 	;25 %
		db	BN_GREEN+FN_YELLOW	;26 &
		db	BN_GREEN+FN_WHITE 	;27 '
		db	BN_GREEN+FI_BLACK	;28 (
		db	BN_GREEN+FI_BLUE  	;29 )
		db	BN_GREEN+FI_GREEN 	;2A *
		db	BN_GREEN+FI_CYAN  	;2B +
		db	BN_GREEN+FI_RED		;2C ,
		db	BN_GREEN+FI_MAGENTA 	;2D -
		db	BN_GREEN+FI_YELLOW	;2E .
		db	BN_GREEN+FI_WHITE 	;2F /
		db	BN_CYAN+FN_BLACK	;30 0
		db	BN_CYAN+FN_BLUE  	;31 1
		db	BN_CYAN+FN_GREEN 	;32 2
		db	BN_CYAN+FN_CYAN  	;33 3
		db	BN_CYAN+FN_RED		;34 4
		db	BN_CYAN+FN_MAGENTA 	;35 5
		db	BN_CYAN+FN_YELLOW	;36 6
		db	BN_CYAN+FN_WHITE 	;37 7
		db	BN_CYAN+FI_BLACK	;38 8
		db	BN_CYAN+FI_BLUE  	;39 9
		db	BN_CYAN+FI_GREEN 	;3A :
		db	BN_CYAN+FI_CYAN  	;3B ;
		db	BN_CYAN+FI_RED		;3C <
		db	BN_CYAN+FI_MAGENTA 	;3D =
		db	BN_CYAN+FI_YELLOW	;3E >
		db	BN_CYAN+FI_WHITE 	;3F ?
		db	BN_RED+FN_BLACK		;40 @
		db	BN_RED+FN_BLUE  	;41 A
		db	BN_RED+FN_GREEN 	;42 B
		db	BN_RED+FN_CYAN  	;43 C
		db	BN_RED+FN_RED		;44 D
		db	BN_RED+FN_MAGENTA 	;45 E
		db	BN_RED+FN_YELLOW	;46 F
		db	BN_RED+FN_WHITE 	;47 G
		db	BN_RED+FI_BLACK		;48 H
		db	BN_RED+FI_BLUE  	;49 I
		db	BN_RED+FI_GREEN 	;4A J
		db	BN_RED+FI_CYAN  	;4B K
		db	BN_RED+FI_RED		;4C L
		db	BN_RED+FI_MAGENTA 	;4D M
		db	BN_RED+FI_YELLOW	;4E N
		db	BN_RED+FI_WHITE 	;4F O
		db	BN_MAGENTA+FN_BLACK	;50 P
		db	BN_MAGENTA+FN_BLUE  	;51 Q
		db	BN_MAGENTA+FN_GREEN 	;52 R
		db	BN_MAGENTA+FN_CYAN  	;53 S
		db	BN_MAGENTA+FN_RED	;54 T
		db	BN_MAGENTA+FN_MAGENTA 	;55 U
		db	BN_MAGENTA+FN_YELLOW	;56 V
		db	BN_MAGENTA+FN_WHITE 	;57 W
		db	BN_MAGENTA+FI_BLACK	;58 X
		db	BN_MAGENTA+FI_BLUE  	;59 Y
		db	BN_MAGENTA+FI_GREEN 	;5A Z
		db	BN_MAGENTA+FI_CYAN  	;5B [
		db	BN_MAGENTA+FI_RED	;5C \
		db	BN_MAGENTA+FI_MAGENTA 	;5D ]
		db	BN_MAGENTA+FI_YELLOW	;5E ^
		db	BN_MAGENTA+FI_WHITE 	;5F _
		db	BN_YELLOW+FN_BLACK	;60 `
		db	BN_YELLOW+FN_BLUE  	;61 a
		db	BN_YELLOW+FN_GREEN 	;62 b
		db	BN_YELLOW+FN_CYAN  	;63 c
		db	BN_YELLOW+FN_RED	;64 d
		db	BN_YELLOW+FN_MAGENTA 	;65 e
		db	BN_YELLOW+FN_YELLOW	;66 f
		db	BN_YELLOW+FN_WHITE 	;67 g
		db	BN_YELLOW+FI_BLACK	;68 h
		db	BN_YELLOW+FI_BLUE  	;69 i
		db	BN_YELLOW+FI_GREEN 	;6A j
		db	BN_YELLOW+FI_CYAN  	;6B k
		db	BN_YELLOW+FI_RED	;6C l
		db	BN_YELLOW+FI_MAGENTA 	;6D m
		db	BN_YELLOW+FI_YELLOW	;6E n
		db	BN_YELLOW+FI_WHITE 	;6F o
		db	BN_WHITE+FN_BLACK	;70 p
		db	BN_WHITE+FN_BLUE  	;71 q
		db	BN_WHITE+FN_GREEN 	;72 r
		db	BN_WHITE+FN_CYAN  	;73 s
		db	BN_WHITE+FN_RED		;74 t
		db	BN_WHITE+FN_MAGENTA 	;75 u
		db	BN_WHITE+FN_YELLOW	;76 v
		db	BN_WHITE+FN_WHITE 	;77 w
		db	BN_WHITE+FI_BLACK	;78 x
		db	BN_WHITE+FI_BLUE  	;79 y
		db	BN_WHITE+FI_GREEN 	;7A z
		db	BN_WHITE+FI_CYAN  	;7B {
		db	BN_WHITE+FI_RED		;7C |
		db	BN_WHITE+FI_MAGENTA 	;7D }
		db	BN_WHITE+FI_YELLOW	;7E ~
		db	BN_WHITE+FI_WHITE 	;7F DEL
		db	BI_BLACK+FN_BLACK	;80 Ä
		db	BI_BLACK+FN_BLUE  	;81 Å
		db	BI_BLACK+FN_GREEN 	;82 Ç
		db	BI_BLACK+FN_CYAN  	;83 É
		db	BI_BLACK+FN_RED		;84 Ñ
		db	BI_BLACK+FN_MAGENTA 	;85 Ö
		db	BI_BLACK+FN_YELLOW	;86 Ü
		db	BI_BLACK+FN_WHITE 	;87 á
		db	BI_BLACK+FI_BLACK	;88 à
		db	BI_BLACK+FI_BLUE  	;89 â
		db	BI_BLACK+FI_GREEN 	;8A ä
		db	BI_BLACK+FI_CYAN  	;8B ã
		db	BI_BLACK+FI_RED		;8C å
		db	BI_BLACK+FI_MAGENTA 	;8D ç
		db	BI_BLACK+FI_YELLOW	;8E é
		db	BI_BLACK+FI_WHITE 	;8F è
		db	BI_BLUE+FN_BLACK	;90 ê
		db	BI_BLUE+FN_BLUE  	;91 ë
		db	BI_BLUE+FN_GREEN 	;92 í
		db	BI_BLUE+FN_CYAN  	;93 ì
		db	BI_BLUE+FN_RED		;94 î
		db	BI_BLUE+FN_MAGENTA 	;95 ï
		db	BI_BLUE+FN_YELLOW	;96 ñ
		db	BI_BLUE+FN_WHITE 	;97 ó
		db	BI_BLUE+FI_BLACK	;98 ò
		db	BI_BLUE+FI_BLUE  	;99 ô
		db	BI_BLUE+FI_GREEN 	;9A ö
		db	BI_BLUE+FI_CYAN  	;9B õ
		db	BI_BLUE+FI_RED		;9C ú
		db	BI_BLUE+FI_MAGENTA 	;9D ù
		db	BI_BLUE+FI_YELLOW	;9E û
		db	BI_BLUE+FI_WHITE 	;9F ü
		db	BI_GREEN+FN_BLACK	;A0 †
		db	BI_GREEN+FN_BLUE  	;A1 °
		db	BI_GREEN+FN_GREEN 	;A2 ¢
		db	BI_GREEN+FN_CYAN  	;A3 £
		db	BI_GREEN+FN_RED		;A4 §
		db	BI_GREEN+FN_MAGENTA 	;A5 •
		db	BI_GREEN+FN_YELLOW	;A6 ¶
		db	BI_GREEN+FN_WHITE 	;A7 ß
		db	BI_GREEN+FI_BLACK	;A8 ®
		db	BI_GREEN+FI_BLUE  	;A9 ©
		db	BI_GREEN+FI_GREEN 	;AA ™
		db	BI_GREEN+FI_CYAN  	;AB ´
		db	BI_GREEN+FI_RED		;AC ¨
		db	BI_GREEN+FI_MAGENTA 	;AD ≠
		db	BI_GREEN+FI_YELLOW	;AE Æ
		db	BI_GREEN+FI_WHITE 	;AF Ø
		db	BI_CYAN+FN_BLACK	;B0 ∞
		db	BI_CYAN+FN_BLUE  	;B1 ±
		db	BI_CYAN+FN_GREEN 	;B2 ≤
		db	BI_CYAN+FN_CYAN  	;B3 ≥
		db	BI_CYAN+FN_RED		;B4 ¥
		db	BI_CYAN+FN_MAGENTA 	;B5 µ
		db	BI_CYAN+FN_YELLOW	;B6 ∂
		db	BI_CYAN+FN_WHITE 	;B7 ∑
		db	BI_CYAN+FI_BLACK	;B8 ∏
		db	BI_CYAN+FI_BLUE  	;B9 π
		db	BI_CYAN+FI_GREEN 	;BA ∫
		db	BI_CYAN+FI_CYAN  	;BB ª
		db	BI_CYAN+FI_RED		;BC º
		db	BI_CYAN+FI_MAGENTA 	;BD Ω
		db	BI_CYAN+FI_YELLOW	;BE æ
		db	BI_CYAN+FI_WHITE 	;BF ø
		db	BI_RED+FN_BLACK		;C0 ¿
		db	BI_RED+FN_BLUE  	;C1 ¡
		db	BI_RED+FN_GREEN 	;C2 ¬
		db	BI_RED+FN_CYAN  	;C3 √
		db	BI_RED+FN_RED		;C4 ƒ
		db	BI_RED+FN_MAGENTA 	;C5 ≈
		db	BI_RED+FN_YELLOW	;C6 ∆
		db	BI_RED+FN_WHITE 	;C7 «
		db	BI_RED+FI_BLACK		;C8 »
		db	BI_RED+FI_BLUE  	;C9 …
		db	BI_RED+FI_GREEN 	;CA  
		db	BI_RED+FI_CYAN  	;CB À
		db	BI_RED+FI_RED		;CC Ã
		db	BI_RED+FI_MAGENTA 	;CD Õ
		db	BI_RED+FI_YELLOW	;CE Œ
		db	BI_RED+FI_WHITE 	;CF œ
		db	BI_MAGENTA+FN_BLACK	;D0 –
		db	BI_MAGENTA+FN_BLUE  	;D1 —
		db	BI_MAGENTA+FN_GREEN 	;D2 “
		db	BI_MAGENTA+FN_CYAN  	;D3 ”
		db	BI_MAGENTA+FN_RED	;D4 ‘
		db	BI_MAGENTA+FN_MAGENTA 	;D5 ’
		db	BI_MAGENTA+FN_YELLOW	;D6 ÷
		db	BI_MAGENTA+FN_WHITE 	;D7 ◊
		db	BI_MAGENTA+FI_BLACK	;D8 ÿ
		db	BI_MAGENTA+FI_BLUE  	;D9 Ÿ
		db	BI_MAGENTA+FI_GREEN 	;DA ⁄
		db	BI_MAGENTA+FI_CYAN  	;DB €
		db	BI_MAGENTA+FI_RED	;DC ‹
		db	BI_MAGENTA+FI_MAGENTA 	;DD ›
		db	BI_MAGENTA+FI_YELLOW	;DE ﬁ
		db	BI_MAGENTA+FI_WHITE 	;DF ﬂ
		db	BI_YELLOW+FN_BLACK	;E0 ‡
		db	BI_YELLOW+FN_BLUE  	;E1 ·
		db	BI_YELLOW+FN_GREEN 	;E2 ‚
		db	BI_YELLOW+FN_CYAN  	;E3 „
		db	BI_YELLOW+FN_RED	;E4 ‰
		db	BI_YELLOW+FN_MAGENTA 	;E5 Â
		db	BI_YELLOW+FN_YELLOW	;E6 Ê
		db	BI_YELLOW+FN_WHITE 	;E7 Á
		db	BI_YELLOW+FI_BLACK	;E8 Ë
		db	BI_YELLOW+FI_BLUE  	;E9 È
		db	BI_YELLOW+FI_GREEN 	;EA Í
		db	BI_YELLOW+FI_CYAN  	;EB Î
		db	BI_YELLOW+FI_RED	;EC Ï
		db	BI_YELLOW+FI_MAGENTA 	;ED Ì
		db	BI_YELLOW+FI_YELLOW	;EE Ó
		db	BI_YELLOW+FI_WHITE 	;EF Ô
		db	BI_WHITE+FN_BLACK	;F0 
		db	BI_WHITE+FN_BLUE  	;F1 Ò
		db	BI_WHITE+FN_GREEN 	;F2 Ú
		db	BI_WHITE+FN_CYAN  	;F3 Û
		db	BI_WHITE+FN_RED		;F4 Ù
		db	BI_WHITE+FN_MAGENTA 	;F5 ı
		db	BI_WHITE+FN_YELLOW	;F6 ˆ
		db	BI_WHITE+FN_WHITE 	;F7 ˜
		db	BI_WHITE+FI_BLACK	;F8 ¯
		db	BI_WHITE+FI_BLUE  	;F9 ˘
		db	BI_WHITE+FI_GREEN 	;FA ˙
		db	BI_WHITE+FI_CYAN  	;FB ˚
		db	BI_WHITE+FI_RED		;FC ¸
		db	BI_WHITE+FI_MAGENTA 	;FD ˝
		db	BI_WHITE+FI_YELLOW	;FE ˛
		db	BI_WHITE+FI_WHITE      	;FF

;==============================================================================
;
;	Video Black&White attribute on VGA monochrome
;
;==============================================================================
thai_bw_PEL	label	byte
		db	00h,00h,00h	;00 Black
		db	2Fh,2Fh,2Fh	;01 Blue  (underline)
		db	2Fh,2Fh,2Fh	;02 Green (white)
		db	2Fh,2Fh,2Fh	;03 Cyan
		db	2Fh,2Fh,2Fh	;04 Red
		db	2Fh,2Fh,2Fh	;05 Magenta
		db	2Fh,2Fh,2Fh	;06 Light yellow
		db	3Fh,3Fh,3Fh	;07 White (intensity white)
		db	00h,00h,00h	;08 Gray
		db	3Fh,3Fh,3Fh	;09 Light blue
		db	3Fh,3Fh,3Fh	;0A Light green
		db	3Fh,3Fh,3Fh	;0B Light cyan
		db	3Fh,3Fh,3Fh	;0C Light red
		db	3Fh,3Fh,3Fh	;0D Light Magenta
		db	3Fh,3Fh,3Fh	;0E Light yellow
		db	3Fh,3Fh,3Fh	;0F Bight white


F_BLACK		=	00h		;forground black
F_UNDLI		=	01h		;forground white underline
F_WHITE		=	02h		;forground white
F_INTEN		=	07h		;forground white inten
B_BLACK		=	00h		;background black
B_WHITE		=	20h		;background white
B_INTEN		=	70h		;background white inten
B_BLINK		=	80h		;background white blink

bw_attr_table	label	byte

		db	B_BLACK+F_BLACK		;00 NUL	 BN_BLACK+FN_BLACK       
		db	B_BLACK+F_UNDLI		;01 SOH	 BN_BLACK+FN_BLUE  	
		db	B_BLACK+F_WHITE		;02 STX	 BN_BLACK+FN_GREEN 	
		db	B_BLACK+F_WHITE		;03 EXT	 BN_BLACK+FN_CYAN  	
		db	B_BLACK+F_WHITE		;04 EOT	 BN_BLACK+FN_RED		
		db	B_BLACK+F_WHITE		;05 ENQ	 BN_BLACK+FN_MAGENTA 	
		db	B_BLACK+F_WHITE		;06 ACK	 BN_BLACK+FN_YELLOW	
		db	B_BLACK+F_WHITE		;07 BEL	 BN_BLACK+FN_WHITE 	
		db	B_BLACK+F_BLACK		;08 BS	 BN_BLACK+FI_BLACK	
		db	B_BLACK+F_INTEN		;09 HT	 BN_BLACK+FI_BLUE  	
		db	B_BLACK+F_INTEN		;0A LF	 BN_BLACK+FI_GREEN 	
		db	B_BLACK+F_INTEN		;0B VT	 BN_BLACK+FI_CYAN  	
		db	B_BLACK+F_INTEN		;0C FF	 BN_BLACK+FI_RED		
		db	B_BLACK+F_INTEN		;0D CR	 BN_BLACK+FI_MAGENTA 	
		db	B_BLACK+F_INTEN		;0E SO	 BN_BLACK+FI_YELLOW	
		db	B_BLACK+F_INTEN		;0F SI	 BN_BLACK+FI_WHITE 	
		db	B_WHITE+F_BLACK		;10 DLE	 BN_BLUE+FN_BLACK	
		db	B_WHITE+F_WHITE		;11 DC1	 BN_BLUE+FN_BLUE  	
		db	B_WHITE+F_BLACK		;12 DC2  BN_BLUE+FN_GREEN 	
		db	B_WHITE+F_BLACK		;13 DC3	 BN_BLUE+FN_CYAN  	
		db	B_WHITE+F_BLACK		;14 DC4	 BN_BLUE+FN_RED		
		db	B_WHITE+F_BLACK		;15 NAK	 BN_BLUE+FN_MAGENTA 	
		db	B_WHITE+F_BLACK		;16 SYN	 BN_BLUE+FN_YELLOW	
		db	B_WHITE+F_BLACK		;17 ETB	 BN_BLUE+FN_WHITE 	
		db	B_WHITE+F_BLACK		;18 CAN	 BN_BLUE+FI_BLACK	
		db	B_WHITE+F_BLACK		;19 EM	 BN_BLUE+FI_BLUE  	
		db	B_WHITE+F_BLACK		;1A SUB	 BN_BLUE+FI_GREEN 	
		db	B_WHITE+F_BLACK		;1B ESC	 BN_BLUE+FI_CYAN  	
		db	B_WHITE+F_BLACK		;1C FS	 BN_BLUE+FI_RED		
		db	B_WHITE+F_BLACK		;1D GS	 BN_BLUE+FI_MAGENTA 	
		db	B_WHITE+F_BLACK		;1E RS	 BN_BLUE+FI_YELLOW	
		db	B_WHITE+F_BLACK		;1F US	 BN_BLUE+FI_WHITE 	
		db	B_WHITE+F_BLACK		;20 SP	 BN_GREEN+FN_BLACK	
		db	B_WHITE+F_BLACK		;21 !	 BN_GREEN+FN_BLUE  	
		db	B_WHITE+F_WHITE		;22 "	 BN_GREEN+FN_GREEN 	
		db	B_WHITE+F_BLACK		;23 #	 BN_GREEN+FN_CYAN  	
		db	B_WHITE+F_BLACK		;24 $	 BN_GREEN+FN_RED		
		db	B_WHITE+F_BLACK		;25 %	 BN_GREEN+FN_MAGENTA 	
		db	B_WHITE+F_BLACK		;26 &	 BN_GREEN+FN_YELLOW	
		db	B_WHITE+F_BLACK		;27 '	 BN_GREEN+FN_WHITE 	
		db	B_WHITE+F_BLACK		;28 (	 BN_GREEN+FI_BLACK	
		db	B_WHITE+F_BLACK		;29 )	 BN_GREEN+FI_BLUE  	
		db	B_WHITE+F_BLACK		;2A *	 BN_GREEN+FI_GREEN 	
		db	B_WHITE+F_BLACK		;2B +	 BN_GREEN+FI_CYAN  	
		db	B_WHITE+F_BLACK		;2C ,	 BN_GREEN+FI_RED		
		db	B_WHITE+F_BLACK		;2D -	 BN_GREEN+FI_MAGENTA 	
		db	B_WHITE+F_BLACK		;2E .	 BN_GREEN+FI_YELLOW	
		db	B_WHITE+F_BLACK		;2F /	 BN_GREEN+FI_WHITE 	
		db	B_WHITE+F_BLACK		;30 0	 BN_CYAN+FN_BLACK	
		db	B_WHITE+F_BLACK		;31 1	 BN_CYAN+FN_BLUE  	
		db	B_WHITE+F_BLACK		;32 2	 BN_CYAN+FN_GREEN 	
		db	B_WHITE+F_WHITE		;33 3	 BN_CYAN+FN_CYAN  	
		db	B_WHITE+F_BLACK		;34 4	 BN_CYAN+FN_RED		
		db	B_WHITE+F_BLACK		;35 5	 BN_CYAN+FN_MAGENTA 	
		db	B_WHITE+F_BLACK		;36 6	 BN_CYAN+FN_YELLOW	
		db	B_WHITE+F_BLACK		;37 7	 BN_CYAN+FN_WHITE 	
		db	B_WHITE+F_BLACK		;38 8	 BN_CYAN+FI_BLACK	
		db	B_WHITE+F_BLACK		;39 9	 BN_CYAN+FI_BLUE  	
		db	B_WHITE+F_BLACK		;3A :	 BN_CYAN+FI_GREEN 	
		db	B_WHITE+F_BLACK		;3B ;	 BN_CYAN+FI_CYAN  	
		db	B_WHITE+F_BLACK		;3C <	 BN_CYAN+FI_RED		
		db	B_WHITE+F_BLACK		;3D =	 BN_CYAN+FI_MAGENTA 	
		db	B_WHITE+F_BLACK		;3E >	 BN_CYAN+FI_YELLOW	
		db	B_WHITE+F_BLACK		;3F ?	 BN_CYAN+FI_WHITE 	
		db	B_WHITE+F_BLACK		;40 @ 	 BN_RED+FN_BLACK		
		db	B_WHITE+F_BLACK		;41 A	 BN_RED+FN_BLUE  	
		db	B_WHITE+F_BLACK		;42 B	 BN_RED+FN_GREEN 	
		db	B_WHITE+F_BLACK		;43 C	 BN_RED+FN_CYAN  	
		db	B_WHITE+F_WHITE		;44 D	 BN_RED+FN_RED		
		db	B_WHITE+F_BLACK		;45 E	 BN_RED+FN_MAGENTA 	
		db	B_WHITE+F_BLACK		;46 F	 BN_RED+FN_YELLOW	
		db	B_WHITE+F_BLACK		;47 G	 BN_RED+FN_WHITE 	
		db	B_WHITE+F_BLACK		;48 H	 BN_RED+FI_BLACK		
		db	B_WHITE+F_BLACK		;49 I	 BN_RED+FI_BLUE  	
		db	B_WHITE+F_BLACK		;4A J	 BN_RED+FI_GREEN 	
		db	B_WHITE+F_BLACK		;4B K	 BN_RED+FI_CYAN  	
		db	B_WHITE+F_BLACK		;4C L	 BN_RED+FI_RED		
		db	B_WHITE+F_BLACK		;4D M	 BN_RED+FI_MAGENTA 	
		db	B_WHITE+F_BLACK		;4E N	 BN_RED+FI_YELLOW	
		db	B_WHITE+F_BLACK		;4F O	 BN_RED+FI_WHITE 	
		db	B_WHITE+F_BLACK		;50 P	 BN_MAGENTA+FN_BLACK	
		db	B_WHITE+F_BLACK		;51 Q	 BN_MAGENTA+FN_BLUE  	
		db	B_WHITE+F_BLACK		;52 R	 BN_MAGENTA+FN_GREEN 	
		db	B_WHITE+F_BLACK		;53 S	 BN_MAGENTA+FN_CYAN  	
		db	B_WHITE+F_BLACK		;54 T	 BN_MAGENTA+FN_RED	
		db	B_WHITE+F_WHITE		;55 U	 BN_MAGENTA+FN_MAGENTA 	
		db	B_WHITE+F_BLACK		;56 V	 BN_MAGENTA+FN_YELLOW	
		db	B_WHITE+F_BLACK		;57 W	 BN_MAGENTA+FN_WHITE 	
		db	B_WHITE+F_BLACK		;58 X	 BN_MAGENTA+FI_BLACK	
		db	B_WHITE+F_BLACK		;59 Y	 BN_MAGENTA+FI_BLUE  	
		db	B_WHITE+F_BLACK		;5A Z	 BN_MAGENTA+FI_GREEN 	
		db	B_WHITE+F_BLACK		;5B [	 BN_MAGENTA+FI_CYAN  	
		db	B_WHITE+F_BLACK		;5C \	 BN_MAGENTA+FI_RED	
		db	B_WHITE+F_BLACK		;5D ]	 BN_MAGENTA+FI_MAGENTA 	
		db	B_WHITE+F_BLACK		;5E ^	 BN_MAGENTA+FI_YELLOW	
		db	B_WHITE+F_BLACK		;5F _	 BN_MAGENTA+FI_WHITE 	
		db	B_WHITE+F_BLACK		;60 `	 BN_YELLOW+FN_BLACK	
		db	B_WHITE+F_BLACK		;61 a	 BN_YELLOW+FN_BLUE  	
		db	B_WHITE+F_BLACK		;62 b	 BN_YELLOW+FN_GREEN 	
		db	B_WHITE+F_BLACK		;63 c	 BN_YELLOW+FN_CYAN  	
		db	B_WHITE+F_BLACK		;64 d	 BN_YELLOW+FN_RED	
		db	B_WHITE+F_BLACK		;65 e	 BN_YELLOW+FN_MAGENTA 	
		db	B_WHITE+F_WHITE		;66 f	 BN_YELLOW+FN_YELLOW	
		db	B_WHITE+F_BLACK		;67 g	 BN_YELLOW+FN_WHITE 	
		db	B_WHITE+F_BLACK		;68 h	 BN_YELLOW+FI_BLACK	
		db	B_WHITE+F_BLACK		;69 i	 BN_YELLOW+FI_BLUE  	
		db	B_WHITE+F_BLACK		;6A j	 BN_YELLOW+FI_GREEN 	
		db	B_WHITE+F_BLACK		;6B k	 BN_YELLOW+FI_CYAN  	
		db	B_WHITE+F_BLACK		;6C l	 BN_YELLOW+FI_RED	
		db	B_WHITE+F_BLACK		;6D m	 BN_YELLOW+FI_MAGENTA 	
		db	B_WHITE+F_BLACK		;6E n	 BN_YELLOW+FI_YELLOW	
		db	B_WHITE+F_BLACK		;6F o	 BN_YELLOW+FI_WHITE 	
		db	B_WHITE+F_BLACK		;70 p	 BN_WHITE+FN_BLACK	
		db	B_WHITE+F_BLACK		;71 q	 BN_WHITE+FN_BLUE  	
		db	B_WHITE+F_BLACK		;72 r	 BN_WHITE+FN_GREEN 	
		db	B_WHITE+F_BLACK		;73 s	 BN_WHITE+FN_CYAN  	
		db	B_WHITE+F_BLACK		;74 t	 BN_WHITE+FN_RED		
		db	B_WHITE+F_BLACK		;75 u	 BN_WHITE+FN_MAGENTA 	
		db	B_WHITE+F_BLACK		;76 v	 BN_WHITE+FN_YELLOW	
		db	B_WHITE+F_WHITE		;77 w	 BN_WHITE+FN_WHITE 	
		db	B_WHITE+F_BLACK		;78 x	 BN_WHITE+FI_BLACK	
		db	B_WHITE+F_BLACK		;79 y	 BN_WHITE+FI_BLUE  	
		db	B_WHITE+F_BLACK		;7A z	 BN_WHITE+FI_GREEN 	
		db	B_WHITE+F_BLACK		;7B {	 BN_WHITE+FI_CYAN  	
		db	B_WHITE+F_BLACK		;7C |	 BN_WHITE+FI_RED		
		db	B_WHITE+F_BLACK		;7D }	 BN_WHITE+FI_MAGENTA 	
		db	B_WHITE+F_BLACK		;7E ~	 BN_WHITE+FI_YELLOW	
		db	B_WHITE+F_BLACK		;7F DEL	 BN_WHITE+FI_WHITE 	
		db	B_BLACK+F_BLACK+B_BLINK	;80 Ä	 BI_BLACK+FN_BLACK	
		db	B_BLACK+F_UNDLI+B_BLINK	;81 Å	 BI_BLACK+FN_BLUE  	
		db	B_BLACK+F_WHITE+B_BLINK	;82 Ç	 BI_BLACK+FN_GREEN 	
		db	B_BLACK+F_WHITE+B_BLINK	;83 É	 BI_BLACK+FN_CYAN  	
		db	B_BLACK+F_WHITE+B_BLINK	;84 Ñ	 BI_BLACK+FN_RED		
		db	B_BLACK+F_WHITE+B_BLINK	;85 Ö	 BI_BLACK+FN_MAGENTA 	
		db	B_BLACK+F_WHITE+B_BLINK	;86 Ü	 BI_BLACK+FN_YELLOW	
		db	B_BLACK+F_WHITE+B_BLINK	;87 á	 BI_BLACK+FN_WHITE 	
		db	B_BLACK+F_BLACK+B_BLINK	;88 à	 BI_BLACK+FI_BLACK	
		db	B_BLACK+F_INTEN+B_BLINK	;89 â	 BI_BLACK+FI_BLUE  	
		db	B_BLACK+F_INTEN+B_BLINK	;8A ä	 BI_BLACK+FI_GREEN 	
		db	B_BLACK+F_INTEN+B_BLINK	;8B ã	 BI_BLACK+FI_CYAN  	
		db	B_BLACK+F_INTEN+B_BLINK	;8C å	 BI_BLACK+FI_RED		
		db	B_BLACK+F_INTEN+B_BLINK	;8D ç	 BI_BLACK+FI_MAGENTA 	
		db	B_BLACK+F_INTEN+B_BLINK	;8E é	 BI_BLACK+FI_YELLOW	
		db	B_BLACK+F_INTEN+B_BLINK	;8F è	 BI_BLACK+FI_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;90 ê	 BI_BLUE+FN_BLACK	
		db	B_WHITE+F_WHITE+B_BLINK	;91 ë	 BI_BLUE+FN_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;92 í	 BI_BLUE+FN_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;93 ì	 BI_BLUE+FN_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;94 î	 BI_BLUE+FN_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;95 ï	 BI_BLUE+FN_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;96 ñ	 BI_BLUE+FN_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;97 ó	 BI_BLUE+FN_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;98 ò	 BI_BLUE+FI_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;99 ô	 BI_BLUE+FI_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;9A ö	 BI_BLUE+FI_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;9B õ	 BI_BLUE+FI_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;9C ú	 BI_BLUE+FI_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;9D ù	 BI_BLUE+FI_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;9E û	 BI_BLUE+FI_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;9F ü	 BI_BLUE+FI_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;A0 †	 BI_GREEN+FN_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;A1 °	 BI_GREEN+FN_BLUE  	
		db	B_WHITE+F_WHITE+B_BLINK	;A2 ¢	 BI_GREEN+FN_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;A3 £	 BI_GREEN+FN_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;A4 §	 BI_GREEN+FN_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;A5 •	 BI_GREEN+FN_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;A6 ¶	 BI_GREEN+FN_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;A7 ß	 BI_GREEN+FN_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;A8 ®	 BI_GREEN+FI_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;A9 ©	 BI_GREEN+FI_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;AA ™	 BI_GREEN+FI_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;AB ´	 BI_GREEN+FI_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;AC ¨	 BI_GREEN+FI_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;AD ≠	 BI_GREEN+FI_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;AE Æ	 BI_GREEN+FI_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;AF Ø	 BI_GREEN+FI_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;B0 ∞	 BI_CYAN+FN_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;B1 ±	 BI_CYAN+FN_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;B2 ≤	 BI_CYAN+FN_GREEN 	
		db	B_WHITE+F_WHITE+B_BLINK	;B3 ≥	 BI_CYAN+FN_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;B4 ¥	 BI_CYAN+FN_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;B5 µ	 BI_CYAN+FN_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;B6 ∂	 BI_CYAN+FN_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;B7 ∑	 BI_CYAN+FN_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;B8 ∏	 BI_CYAN+FI_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;B9 π	 BI_CYAN+FI_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;BA ∫	 BI_CYAN+FI_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;BB ª	 BI_CYAN+FI_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;BC º	 BI_CYAN+FI_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;BD Ω	 BI_CYAN+FI_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;BE æ	 BI_CYAN+FI_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;BF ø	 BI_CYAN+FI_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;C0 ¿	 BI_RED+FN_BLACK		
		db	B_WHITE+F_BLACK+B_BLINK	;C1 ¡	 BI_RED+FN_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;C2 ¬	 BI_RED+FN_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;C3 √	 BI_RED+FN_CYAN  	
		db	B_WHITE+F_WHITE+B_BLINK	;C4 ƒ	 BI_RED+FN_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;C5 ≈	 BI_RED+FN_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;C6 ∆	 BI_RED+FN_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;C7 «	 BI_RED+FN_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;C8 »	 BI_RED+FI_BLACK		
		db	B_WHITE+F_BLACK+B_BLINK	;C9 …	 BI_RED+FI_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;CA  	 BI_RED+FI_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;CB À	 BI_RED+FI_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;CC Ã	 BI_RED+FI_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;CD Õ	 BI_RED+FI_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;CE Œ	 BI_RED+FI_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;CF œ	 BI_RED+FI_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;D0 –	 BI_MAGENTA+FN_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;D1 —	 BI_MAGENTA+FN_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;D2 “	 BI_MAGENTA+FN_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;D3 ”	 BI_MAGENTA+FN_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;D4 ‘	 BI_MAGENTA+FN_RED	
		db	B_WHITE+F_WHITE+B_BLINK	;D5 ’	 BI_MAGENTA+FN_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;D6 ÷	 BI_MAGENTA+FN_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;D7 ◊	 BI_MAGENTA+FN_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;D8 ÿ	 BI_MAGENTA+FI_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;D9 Ÿ	 BI_MAGENTA+FI_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;DA ⁄	 BI_MAGENTA+FI_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;DB €	 BI_MAGENTA+FI_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;DC ‹	 BI_MAGENTA+FI_RED	
		db	B_WHITE+F_BLACK+B_BLINK	;DD ›	 BI_MAGENTA+FI_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;DE ﬁ	 BI_MAGENTA+FI_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;DF ﬂ	 BI_MAGENTA+FI_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;E0 ‡	 BI_YELLOW+FN_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;E1 ·	 BI_YELLOW+FN_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;E2 ‚	 BI_YELLOW+FN_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;E3 „	 BI_YELLOW+FN_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;E4 ‰	 BI_YELLOW+FN_RED	
		db	B_WHITE+F_BLACK+B_BLINK	;E5 Â	 BI_YELLOW+FN_MAGENTA 	
		db	B_WHITE+F_WHITE+B_BLINK	;E6 Ê	 BI_YELLOW+FN_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;E7 Á	 BI_YELLOW+FN_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;E8 Ë	 BI_YELLOW+FI_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;E9 È	 BI_YELLOW+FI_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;EA Í	 BI_YELLOW+FI_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;EB Î	 BI_YELLOW+FI_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;EC Ï	 BI_YELLOW+FI_RED	
		db	B_WHITE+F_BLACK+B_BLINK	;ED Ì	 BI_YELLOW+FI_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;EE Ó	 BI_YELLOW+FI_YELLOW	
		db	B_WHITE+F_BLACK+B_BLINK	;EF Ô	 BI_YELLOW+FI_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;F0 	 BI_WHITE+FN_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;F1 Ò	 BI_WHITE+FN_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;F2 Ú	 BI_WHITE+FN_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;F3 Û	 BI_WHITE+FN_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;F4 Ù	 BI_WHITE+FN_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;F5 ı	 BI_WHITE+FN_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;F6 ˆ	 BI_WHITE+FN_YELLOW	
		db	B_WHITE+F_WHITE+B_BLINK	;F7 ˜	 BI_WHITE+FN_WHITE 	
		db	B_WHITE+F_BLACK+B_BLINK	;F8 ¯	 BI_WHITE+FI_BLACK	
		db	B_WHITE+F_BLACK+B_BLINK	;F9 ˘	 BI_WHITE+FI_BLUE  	
		db	B_WHITE+F_BLACK+B_BLINK	;FA ˙	 BI_WHITE+FI_GREEN 	
		db	B_WHITE+F_BLACK+B_BLINK	;FB ˚	 BI_WHITE+FI_CYAN  	
		db	B_WHITE+F_BLACK+B_BLINK	;FC ¸	 BI_WHITE+FI_RED		
		db	B_WHITE+F_BLACK+B_BLINK	;FD ˝	 BI_WHITE+FI_MAGENTA 	
		db	B_WHITE+F_BLACK+B_BLINK	;FE ˛	 BI_WHITE+FI_YELLOW	
		db	B_WHITE+F_WHITE+B_BLINK	;FF	 BI_WHITE+FI_WHITE      	

;==============================================================================
;
;	Thai print screen look up table
;
;==============================================================================
print_screen_table_vga	label	byte

		db	20h		;00 NUL
		db	20h		;01 SOH
		db	20h		;02 STX
		db	20h		;03 EXT
		db	20h		;04 EOT
		db	20h		;05 ENQ
		db	20h		;06 ACK
		db	20h		;07 BEL
		db	20h		;08 BS
		db	20h		;09 HT
		db	20h		;0A LF
		db	20h		;0B VT
		db	20h		;0C FF
		db	20h		;0D CR
		db	20h		;0E SO
		db	20h		;0F SI
		db	20h		;10 DLE
		db	20h		;11 DC1
		db	20h		;12 DC2 
		db	20h		;13 DC3
		db	20h		;14 DC4
		db	20h		;15 NAK
		db	20h		;16 SYN
		db	20h		;17 ETB
		db	0FDh		;18 CAN
		db	0FFh		;19 EM
		db	0FEh		;1A SUB
		db	0FCh		;1B ESC
		db	20h		;1C FS
		db	20h		;1D GS
		db	20h		;1E RS
		db	20h		;1F US
		db	20h		;20 SP
		db	21h		;21 !
		db	22h		;22 "
		db	23h		;23 #
		db	24h		;24 $
		db	25h		;25 %
		db	26h		;26 &
		db	27h		;27 '
		db	28h		;28 (
		db	29h		;29 )
		db	2Ah		;2A *
		db	2Bh		;2B +
		db	2Ch		;2C ,
		db	2Dh		;2D -
		db	2Eh		;2E .
		db	2Fh		;2F /
		db	30h		;30 0
		db	31h		;31 1
		db	32h		;32 2
		db	33h		;33 3
		db	34h		;34 4
		db	35h		;35 5
		db	36h		;36 6
		db	37h		;37 7
		db	38h		;38 8
		db	39h		;39 9
		db	3Ah		;3A :
		db	3Bh		;3B ;
		db	3Ch		;3C <
		db	3Dh		;3D =
		db	3Eh		;3E >
		db	3Fh		;3F ?
		db	40h		;40 @
		db	41h		;41 A
		db	42h		;42 B
		db	43h		;43 C
		db	44h		;44 D
		db	45h		;45 E
		db	46h		;46 F
		db	47h		;47 G
		db	48h		;48 H
		db	49h		;49 I
		db	4Ah		;4A J
		db	4Bh		;4B K
		db	4Ch		;4C L
		db	4Dh		;4D M
		db	4Eh		;4E N
		db	4Fh		;4F O
		db	50h		;50 P
		db	51h		;51 Q
		db	52h		;52 R
		db	53h		;53 S
		db	54h		;54 T
		db	55h		;55 U
		db	56h		;56 V
		db	57h		;57 W
		db	58h		;58 X
		db	59h		;59 Y
		db	5Ah		;5A Z
		db	5Bh		;5B [
		db	5Ch		;5C \
		db	5Dh		;5D ]
		db	5Eh		;5E ^
		db	5Fh		;5F _
		db	60h		;60 `
		db	61h		;61 a
		db	62h		;62 b
		db	63h		;63 c
		db	64h		;64 d
		db	65h		;65 e
		db	66h		;66 f
		db	67h		;67 g
		db	68h		;68 h
		db	69h		;69 i
		db	6Ah		;6A j
		db	6Bh		;6B k
		db	6Ch		;6C l
		db	6Dh		;6D m
		db	6Eh		;6E n
		db	6Fh		;6F o
		db	70h		;70 p
		db	71h		;71 q
		db	72h		;72 r
		db	73h		;73 s
		db	74h		;74 t
		db	75h		;75 u
		db	76h		;76 v
		db	77h		;77 w
		db	78h		;78 x
		db	79h		;79 y
		db	7Ah		;7A z
		db	7Bh		;7B {
		db	7Ch		;7C |
		db	7Dh		;7D }
		db	7Eh		;7E ~
		db	20h		;7F DEL
		db	80h		;80 Ä
		db	81h		;81 Å
		db	82h		;82 Ç
		db	83h		;83 É
		db	84h		;84 Ñ
		db	85h		;85 Ö
		db	86h		;86 Ü
		db	87h		;87 á
		db	88h		;88 à
		db	89h		;89 â
		db	8Ah		;8A ä
		db	8Bh		;8B ã
		db	8Ch		;8C å
		db	8Dh		;8D ç
		db	8Eh		;8E é
		db	8Fh		;8F è
		db	90h		;90 ê
		db	91h		;91 ë
		db	92h		;92 í
		db	93h		;93 ì
		db	94h		;94 î
		db	0EFh		;95 ï
		db	0EFh		;96 ñ
		db	0EFh		;97 ó
		db	0EFh		;98 ò
		db	0EFh		;99 ô
		db	0EFh		;9A ö
		db	0EFh		;9B õ
		db	0EFh		;9C ú
		db	0EFh		;9D ù
		db	0EFh		;9E û
		db	0EFh		;9F ü
		db	20h		;A0 †
		db	0A1h		;A1 °
		db	0A2h		;A2 ¢
		db	0A3h		;A3 £
		db	0A4h		;A4 §
		db	0A5h		;A5 •
		db	0A6h		;A6 ¶
		db	0A7h		;A7 ß
		db	0A8h		;A8 ®
		db	0A9h		;A9 ©
		db	0AAh		;AA ™
		db	0ABh		;AB ´
		db	0ACh		;AC ¨
		db	0ADh		;AD ≠
		db	0AEh		;AE Æ
		db	0AFh		;AF Ø
		db	0B0h		;B0 ∞
		db	0B1h		;B1 ±
		db	0B2h		;B2 ≤
		db	0B3h		;B3 ≥
		db	0B4h		;B4 ¥
		db	0B5h		;B5 µ
		db	0B6h		;B6 ∂
		db	0B7h		;B7 ∑
		db	0B8h		;B8 ∏
		db	0B9h		;B9 π
		db	0BAh		;BA ∫
		db	0BBh		;BB ª
		db	0BCh		;BC º
		db	0BDh		;BD Ω
		db	0BEh		;BE æ
		db	0BFh		;BF ø
		db	0C0h		;C0 ¿
		db	0C1h		;C1 ¡
		db	0C2h		;C2 ¬
		db	0C3h		;C3 √
		db	0C4h		;C4 ƒ
		db	0C5h		;C5 ≈
		db	0C6h		;C6 ∆
		db	0C7h		;C7 «
		db	0C8h		;C8 »
		db	0C9h		;C9 …
		db	0CAh		;CA  
		db	0CBh		;CB À
		db	0CCh		;CC Ã
		db	0CDh		;CD Õ
		db	0CEh		;CE Œ
		db	0CFh		;CF œ
		db	0D0h		;D0 –
		db	0D1h		;D1 —
		db	PSC_CASE_1	;D2 “
		db	0EFh		;D3 ”
		db	0D4h		;D4 ‘
		db	0D5h		;D5 ’
		db	0D6h		;D6 ÷
		db	0D7h		;D7 ◊
		db	0D8h		;D8 ÿ
		db	0D9h		;D9 Ÿ
		db	0DAh		;DA ⁄
		db	0DBh		;DB €
		db	0DCh		;DC ‹
		db	0DDh		;DD ›
		db	PSC_CASE_2	;DE ﬁ
		db	0DFh		;DF ﬂ
		db	0E0h		;E0 ‡
		db	0E1h		;E1 ·
		db	0EFh		;E2 ‚
		db	0EFh		;E3 „
		db	0EFh		;E4 ‰
		db	0EFh		;E5 Â
		db	0E6h		;E6 Ê
		db	0E7h		;E7 Á
		db	0E8h		;E8 Ë
		db	0E9h		;E9 È
		db	0EAh		;EA Í
		db	0EBh		;EB Î
		db	0ECh		;EC Ï
		db	0EDh		;ED Ì
		db	0EEh		;EE Ó
		db	0EFh		;EF Ô
		db	0F0h		;F0 
		db	0F1h		;F1 Ò
		db	0F2h		;F2 Ú
		db	0F3h		;F3 Û
		db	0F4h		;F4 Ù
		db	0F5h		;F5 ı
		db	0F6h		;F6 ˆ
		db	0F7h		;F7 ˜
		db	0F8h		;F8 ¯
		db	0F9h		;F9 ˘
		db	0FAh		;FA ˙
		db	0FBh		;FB ˚
		db	0EFh		;FC ¸
		db	0EFh		;FD ˝
		db	0EFh		;FE ˛
		db	20h		;FF

;==============================================================================
;
;	Enchance Display font table
;
;==============================================================================
enchance_disp_table_vga	label	word

	dw    font_00,font_01,font_02,font_03,font_04,font_05,font_06,font_07
	dw    font_08,font_09,font_0a,font_0b,font_0c,font_0d,font_0e,font_0f

	dw    font_10,font_11,font_12,font_13,font_14,font_15,font_16,font_17
	dw    font_18,font_19,font_1a,font_1b,font_1c,font_1d,font_1e,font_1f

	dw    font_20,font_21,font_22,font_23,font_24,font_25,font_26,font_27
	dw    font_28,font_29,font_2a,font_2b,font_2c,font_2d,font_2e,font_2f

	dw    font_30,font_31,font_32,font_33,font_34,font_35,font_36,font_37
	dw    font_38,font_39,font_3a,font_3b,font_3c,font_3d,font_3e,font_3f

	dw    font_40,font_41,font_42,font_43,font_44,font_45,font_46,font_47
	dw    font_48,font_49,font_4a,font_4b,font_4c,font_4d,font_4e,font_4f

	dw    font_50,font_51,font_52,font_53,font_54,font_55,font_56,font_57
	dw    font_58,font_59,font_5a,font_5b,font_5c,font_5d,font_5e,font_5f

	dw    font_60,font_61,font_62,font_63,font_64,font_65,font_66,font_67
	dw    font_68,font_69,font_6a,font_6b,font_6c,font_6d,font_6e,font_6f

	dw    font_70,font_71,font_72,font_73,font_74,font_75,font_76,font_77
	dw    font_78,font_79,font_7a,font_7b,font_7c,font_7d,font_7e,font_7f

	dw    font_80,font_81,font_82,font_83,font_84,font_85,font_86,font_87
	dw    font_88,font_89,font_8a,font_8b,font_8c,font_8d,font_8e,font_8f

	dw    font_90,font_91,font_92,font_93,font_94,font_95,font_96,font_97
	dw    font_98,font_99,font_9a,font_9b,font_9c,font_9d,font_9e,font_9f

	dw    font_a0,font_a1,font_a2,font_a3,font_a4,font_a5,font_a6,font_a7
	dw    font_a8,font_a9,font_aa,font_ab,font_ac,font_ad,font_ae,font_af

	dw    font_b0,font_b1,font_b2,font_b3,font_b4,font_b5,font_b6,font_b7
	dw    font_b8,font_b9,font_ba,font_bb,font_bc,font_bd,font_be,font_bf

	dw    font_c0,font_c1,font_c2,font_c3,font_c4,font_c5,font_c6,font_c7
	dw    font_c8,font_c9,font_ca,font_cb,font_cc,font_cd,font_ce,font_cf

	dw    font_d0,font_d1,font_d2,font_d3,font_d4,font_d5,font_d6,font_d7
	dw    font_d8,font_d9,font_da,font_db,font_dc,font_dd,font_de,font_df

	dw    font_e0,font_e1,font_e2,font_e3,font_e4,font_e5,font_e6,font_e7
	dw    font_e8,font_e9,font_ea,font_eb,font_ec,font_ed,font_ee,font_ef

	dw    font_f0,font_f1,font_f2,font_f3,font_f4,font_f5,font_f6,font_f7
	dw    font_f8,font_f9,font_fa,font_fb,font_fc,font_fd,font_fe,font_ff

font_00 label	byte
font_01 label	byte
font_02 label	byte
font_03 label	byte
font_04 label	byte
font_05 label	byte
font_06 label	byte
font_07 label	byte
font_08 label	byte
font_09 label	byte
font_0a label	byte
font_0b label	byte
font_0c label	byte
font_0d label	byte
font_0e label	byte
font_0f label	byte
font_10 label	byte
font_11 label	byte
font_12 label	byte
font_13 label	byte
font_14 label	byte
font_15 label	byte
font_16 label	byte
font_17 label	byte
font_18 label	byte
font_19 label	byte
font_1a label	byte
font_1b label	byte
font_1c label	byte
font_1d label	byte
font_1e label	byte
font_1f label	byte
font_20 label	byte
font_21 label	byte
font_22 label	byte
font_23 label	byte
font_24 label	byte
	db	020h,FONT1_PAGE
	db	08eh,FONT2_PAGE
	db	024h,FONT1_PAGE
	db	024h,FONT2_PAGE
	db	08fh,FONT2_PAGE

font_25 label	byte
font_26 label	byte
font_27 label	byte
font_28 label	byte
font_29 label	byte
font_2a label	byte
font_2b label	byte
font_2c label	byte
font_2d label	byte
font_2e label	byte
font_2f label	byte
font_30 label	byte
font_31 label	byte
font_32 label	byte
font_33 label	byte
font_34 label	byte
font_35 label	byte
font_36 label	byte
font_37 label	byte
font_38 label	byte
font_39 label	byte
font_3a label	byte
font_3b label	byte
font_3c label	byte
font_3d label	byte
font_3e label	byte
font_3f label	byte
font_40 label	byte
font_41 label	byte
font_42 label	byte
font_43 label	byte
font_44 label	byte
font_45 label	byte
font_46 label	byte
font_47 label	byte
font_48 label	byte
font_49 label	byte
font_4a label	byte
font_4b label	byte
font_4c label	byte
font_4d label	byte
font_4e label	byte
font_4f label	byte
font_50 label	byte
font_51 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	051h,FONT1_PAGE
	db	051h,FONT2_PAGE
	db	0e2h,FONT1_PAGE

font_52 label	byte
font_53 label	byte
font_54 label	byte
font_55 label	byte
font_56 label	byte
font_57 label	byte
font_58 label	byte
font_59 label	byte
font_5a label	byte
font_5b label	byte
font_5c label	byte
font_5d label	byte
font_5e label	byte
font_5f label	byte
font_60 label	byte
font_61 label	byte
font_62 label	byte
font_63 label	byte
font_64 label	byte
font_65 label	byte
font_66 label	byte
font_67 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	067h,FONT1_PAGE
	db	067h,FONT2_PAGE
	db	0e2h,FONT2_PAGE

font_68 label	byte
font_69 label	byte
font_6a label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	06ah,FONT1_PAGE
	db	06ah,FONT2_PAGE
	db	0e3h,FONT1_PAGE

font_6b label	byte
font_6c label	byte
font_6d label	byte
font_6e label	byte
font_6f label	byte
font_70 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	070h,FONT1_PAGE
	db	070h,FONT2_PAGE
	db	0e3h,FONT2_PAGE

font_71 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	071h,FONT1_PAGE
	db	071h,FONT2_PAGE
	db	0e4h,FONT1_PAGE

font_72 label	byte
font_73 label	byte
font_74 label	byte
font_75 label	byte
font_76 label	byte
font_77 label	byte
font_78 label	byte
font_79 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	079h,FONT1_PAGE
	db	079h,FONT2_PAGE
	db	0e4h,FONT2_PAGE

font_7a label	byte
font_7b label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0d3h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	087h,FONT2_PAGE

font_7c label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0e5h,FONT1_PAGE
	db	0d3h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	087h,FONT2_PAGE

font_7d label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	091h,FONT1_PAGE
	db	0d3h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	087h,FONT2_PAGE

font_7e label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	092h,FONT1_PAGE
	db	0d3h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	087h,FONT2_PAGE

font_7f label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0e5h,FONT2_PAGE
	db	0d3h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	087h,FONT2_PAGE

font_80 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	080h,FONT1_PAGE
	db	0d1h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	081h,FONT2_PAGE	

font_81 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	081h,FONT1_PAGE
	db	0d1h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	081h,FONT2_PAGE	

font_82 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	082h,FONT1_PAGE
	db	0d1h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	081h,FONT2_PAGE	

font_83 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	083h,FONT1_PAGE
	db	0d1h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	081h,FONT2_PAGE	

font_84 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	084h,FONT1_PAGE
	db	0d5h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	083h,FONT2_PAGE	

font_85 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	085h,FONT1_PAGE
	db	0d5h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	083h,FONT2_PAGE	

font_86 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	086h,FONT1_PAGE
	db	0d5h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	083h,FONT2_PAGE	

font_87 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	087h,FONT1_PAGE
	db	0d5h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	083h,FONT2_PAGE	

font_88 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	088h,FONT1_PAGE
	db	0d6h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	084h,FONT2_PAGE	

font_89 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	089h,FONT1_PAGE
	db	0d6h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	084h,FONT2_PAGE	

font_8a label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	08ah,FONT1_PAGE
	db	0d6h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	084h,FONT2_PAGE	

font_8b label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	08bh,FONT1_PAGE
	db	0d6h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	084h,FONT2_PAGE	

font_8c label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	08ch,FONT1_PAGE
	db	0d7h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	085h,FONT2_PAGE	

font_8d label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	08dh,FONT1_PAGE
	db	0d7h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	085h,FONT2_PAGE	

font_8e label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	08eh,FONT1_PAGE
	db	0d7h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	085h,FONT2_PAGE	

font_8f label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	08fh,FONT1_PAGE
	db	0d7h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	085h,FONT2_PAGE	

font_90 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	090h,FONT1_PAGE
	db	0d4h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	082h,FONT2_PAGE	

font_91 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	091h,FONT1_PAGE
	db	0d4h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	082h,FONT2_PAGE	

font_92 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	092h,FONT1_PAGE
	db	0d4h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	082h,FONT2_PAGE	

font_93 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	093h,FONT1_PAGE
	db	0d4h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	082h,FONT2_PAGE	
     
font_94 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	094h,FONT1_PAGE
	db	0d4h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	082h,FONT2_PAGE	

font_95 label	byte
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE

font_96 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0ddh,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

font_97 label	byte
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0dch,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE

font_98 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0d8h,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE

font_99 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0d9h,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE

font_9a label	byte
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0dah,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

font_9b label	byte
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0dbh,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

font_9c label	byte
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0dah,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE

font_9d label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0ddh,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE

font_9e label	byte
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0dbh,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE

font_9f label	byte
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0dch,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

font_a0 label	byte
font_a1 label	byte
font_a2 label	byte
font_a3 label	byte
font_a4 label	byte
font_a5 label	byte
font_a6 label	byte
font_a7 label	byte
font_a8 label	byte
font_a9 label	byte
font_aa label	byte
	db	020h,FONT1_PAGE
	db	080h,FONT2_PAGE
	db	0aah,FONT1_PAGE
	db	0aah,FONT2_PAGE
	db	020h,FONT1_PAGE

font_ab label	byte
	db	020h,FONT1_PAGE
	db	080h,FONT2_PAGE
	db	0abh,FONT1_PAGE
	db	0abh,FONT2_PAGE
	db	020h,FONT1_PAGE

font_ac label	byte
font_ad label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0adh,FONT1_PAGE
	db	0adh,FONT2_PAGE
	db	090h,FONT2_PAGE

font_ae label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0aeh,FONT1_PAGE
	db	0aeh,FONT2_PAGE
	db	091h,FONT2_PAGE

font_af label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0afh,FONT1_PAGE
	db	0afh,FONT2_PAGE
	db	092h,FONT2_PAGE

font_b0 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0b0h,FONT1_PAGE
	db	0b0h,FONT2_PAGE
	db	093h,FONT2_PAGE

font_b1 label	byte
font_b2 label	byte
font_b3 label	byte
font_b4 label	byte
font_b5 label	byte
font_b6 label	byte
font_b7 label	byte
font_b8 label	byte
font_b9 label	byte
font_ba label	byte
font_bb label	byte
	db	020h,FONT1_PAGE
	db	080h,FONT2_PAGE
	db	0bbh,FONT1_PAGE
	db	0bbh,FONT2_PAGE
	db	020h,FONT1_PAGE

font_bc label	byte
font_bd label	byte
	db	020h,FONT1_PAGE
	db	080h,FONT2_PAGE
	db	0bdh,FONT1_PAGE
	db	0bdh,FONT2_PAGE
	db	020h,FONT1_PAGE

font_be label	byte
font_bf label	byte
	db	020h,FONT1_PAGE
	db	080h,FONT2_PAGE
	db	0bfh,FONT1_PAGE
	db	0bfh,FONT2_PAGE
	db	020h,FONT1_PAGE

font_c0 label	byte
font_c1 label	byte
font_c2 label	byte
font_c3 label	byte
font_c4 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0c4h,FONT1_PAGE
	db	0c4h,FONT2_PAGE
	db	094h,FONT2_PAGE

font_c5 label	byte
font_c6 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0c6h,FONT1_PAGE
	db	0c6h,FONT2_PAGE
	db	094h,FONT2_PAGE

font_c7 label	byte
font_c8 label	byte
	db	020h,FONT1_PAGE
	db	080h,FONT2_PAGE
	db	0c8h,FONT1_PAGE
	db	0c8h,FONT2_PAGE
	db	020h,FONT1_PAGE

font_c9 label	byte
font_ca label	byte
	db	020h,FONT1_PAGE
	db	080h,FONT2_PAGE
	db	0cah,FONT1_PAGE
	db	0cah,FONT2_PAGE
	db	020h,FONT1_PAGE

font_cb label	byte
font_cc label	byte
	db	020h,FONT1_PAGE
	db	080h,FONT2_PAGE
	db	0cch,FONT1_PAGE
	db	0cch,FONT2_PAGE
	db	020h,FONT1_PAGE

font_cd label	byte
font_ce label	byte
	db	020h,FONT1_PAGE
	db	080h,FONT2_PAGE
	db	0ceh,FONT1_PAGE
	db	0ceh,FONT2_PAGE
	db	020h,FONT1_PAGE

font_cf label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0cfh,FONT1_PAGE
	db	0cfh,FONT2_PAGE
	db	094h,FONT2_PAGE

font_d0 label	byte
font_d1 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0d1h,FONT1_PAGE
	db	0d1h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	081h,FONT2_PAGE

font_d2 label	byte
font_d3 label	byte
	db	020h,FONT1_PAGE
	db	0d3h,FONT1_PAGE
	db	0d2h,FONT1_PAGE
	db	0d2h,FONT2_PAGE
	db	020h,FONT1_PAGE

font_d4 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0d4h,FONT1_PAGE
	db	0d4h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	082h,FONT2_PAGE

font_d5 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0d5h,FONT1_PAGE
	db	0d5h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	083h,FONT2_PAGE

font_d6 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0d6h,FONT1_PAGE
	db	0d6h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	084h,FONT2_PAGE

font_d7 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0d7h,FONT1_PAGE
	db	0d7h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	085h,FONT2_PAGE

font_d8 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0d8h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

font_d9 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0d9h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

font_da label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0dah,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

font_db label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0dbh,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

font_dc label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0dch,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

font_dd label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0ddh,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

font_de label	byte
font_df label	byte
	db	020h,FONT1_PAGE
	db	08eh,FONT2_PAGE
	db	0dfh,FONT1_PAGE
	db	0dfh,FONT2_PAGE
	db	08fh,FONT2_PAGE

font_e0 label	byte
font_e1 label	byte
font_e2 label	byte
	db	020h,FONT1_PAGE
	db	0dbh,FONT1_PAGE
	db	0deh,FONT1_PAGE
	db	0deh,FONT2_PAGE
	db	020h,FONT1_PAGE

font_e3 label	byte
	db	020h,FONT1_PAGE
	db	0dch,FONT1_PAGE
	db	0deh,FONT1_PAGE
	db	0deh,FONT2_PAGE
	db	020h,FONT1_PAGE

font_e4 label	byte
	db	020h,FONT1_PAGE
	db	0ddh,FONT1_PAGE
	db	0deh,FONT1_PAGE
	db	0deh,FONT2_PAGE
	db	020h,FONT1_PAGE

font_e5 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0d2h,FONT1_PAGE
	db	0d2h,FONT2_PAGE
	db	094h,FONT2_PAGE

font_e6 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0e6h,FONT1_PAGE
	db	0e6h,FONT2_PAGE
	db	094h,FONT2_PAGE

font_e7 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0e7h,FONT1_PAGE
	db	0e7h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	086h,FONT2_PAGE

font_e8 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0e8h,FONT1_PAGE
	db	0e8h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	088h,FONT2_PAGE

font_e9 label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0e9h,FONT1_PAGE
	db	0e9h,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	089h,FONT2_PAGE

font_ea label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0eah,FONT1_PAGE
	db	0eah,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	08ah,FONT2_PAGE

font_eb label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0ebh,FONT1_PAGE
	db	0ebh,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	08bh,FONT2_PAGE

font_ec label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0ech,FONT1_PAGE
	db	0ech,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	08ch,FONT2_PAGE

font_ed label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0edh,FONT1_PAGE
	db	0edh,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	08dh,FONT2_PAGE

font_ee label	byte
font_ef label	byte
font_f0 label	byte
font_f1 label	byte
font_f2 label	byte
	db	020h,FONT1_PAGE
	db	095h,FONT2_PAGE
	db	0f2h,FONT1_PAGE
	db	0f2h,FONT2_PAGE
	db	020h,FONT1_PAGE

font_f3 label	byte
font_f4 label	byte
	db	020h,FONT1_PAGE
	db	097h,FONT2_PAGE
	db	0f4h,FONT1_PAGE
	db	0f4h,FONT2_PAGE
	db	020h,FONT1_PAGE

font_f5 label	byte
	db	020h,FONT1_PAGE
	db	096h,FONT2_PAGE
	db	0f5h,FONT1_PAGE
	db	0f5h,FONT2_PAGE
	db	020h,FONT1_PAGE

font_f6 label	byte
	db	020h,FONT1_PAGE
	db	095h,FONT2_PAGE
	db	0f6h,FONT1_PAGE
	db	0f6h,FONT2_PAGE
	db	020h,FONT1_PAGE

font_f7 label	byte
	db	020h,FONT1_PAGE
	db	097h,FONT2_PAGE
	db	0f7h,FONT1_PAGE
	db	0f7h,FONT2_PAGE
	db	020h,FONT1_PAGE

font_f8 label	byte
	db	020h,FONT1_PAGE
	db	097h,FONT2_PAGE
	db	0f8h,FONT1_PAGE
	db	0f8h,FONT2_PAGE
	db	020h,FONT1_PAGE

font_f9 label	byte
	db	020h,FONT1_PAGE
	db	097h,FONT2_PAGE
	db	0f9h,FONT1_PAGE
	db	0f9h,FONT2_PAGE
	db	020h,FONT1_PAGE

font_fa label	byte
font_fb label	byte
font_fc label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	01bh,FONT1_PAGE
	db	01bh,FONT2_PAGE
	db	020h,FONT1_PAGE

font_fd label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	018h,FONT1_PAGE
	db	018h,FONT2_PAGE
	db	020h,FONT1_PAGE

font_fe label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	01ah,FONT1_PAGE
	db	01ah,FONT2_PAGE
	db	020h,FONT1_PAGE

font_ff label	byte
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	019h,FONT1_PAGE
	db	019h,FONT2_PAGE
	db	020h,FONT1_PAGE

code		ends
;
end	



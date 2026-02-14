page	60,132
Title	V-TDATA.ASM --- THAI VIDEO DATA MODULE for TGA.
;============================================================================
;
;
;	Program : V-TDATA.ASM
;	Purpose : This module keep data for TGA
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
;	Compile Method	: MASM V-TDATA;
;
;============================================================================

include tsm.inc 		;common equates include file.
ifdef debug
include	v-tdata.pub
endif

public	print_screen_table_tga

code		segment public para 'code'
		assume	cs:code,ds:code

;==============================================================================
;
;	Thai print screen look up table
;
;==============================================================================
print_screen_table_tga	label	byte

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
		db	0h		;80 Ä
		db	0h		;81 Å
		db	0h		;82 Ç
		db	0h		;83 É
		db	0h		;84 Ñ
		db	0h		;85 Ö
		db	0h		;86 Ü
		db	0h		;87 á
		db	0h		;88 à
		db	0h		;89 â
		db	0h		;8A ä
		db	0h		;8B ã
		db	0h		;8C å
		db	0h		;8D ç
		db	0h		;8E é
		db	0h		;8F è
		db	0h		;90 ê
		db	0h		;91 ë
		db	0h		;92 í
		db	0h		;93 ì
		db	0h		;94 î
		db	95h		;95 ï
		db	96h		;96 ñ
		db	97h		;97 ó
		db	98h		;98 ò
		db	99h		;99 ô
		db	9Ah		;9A ö
		db	9Bh		;9B õ
		db	9Ch		;9C ú
		db	9Dh		;9D ù
		db	9Eh		;9E û
		db	9Fh		;9F ü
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
		db	0h		;D1 —
		db	0D2h		;D2 “
		db	0D3h		;D3 ”
		db	0h		;D4 ‘
		db	0h		;D5 ’
		db	0h		;D6 ÷
		db	0h		;D7 ◊
		db	0h		;D8 ÿ
		db	0h		;D9 Ÿ
		db	0h		;DA ⁄
		db	0DBh		;DB €
		db	0DCh		;DC ‹
		db	0DDh		;DD ›
		db	0DEh		;DE ﬁ
		db	0DFh		;DF ﬂ
		db	0E0h		;E0 ‡
		db	0E1h		;E1 ·
		db	0E2h		;E2 ‚
		db	0E3h		;E3 „
		db	0E4h		;E4 ‰
		db	0E5h		;E5 Â
		db	0E6h		;E6 Ê
		db	0h		;E7 Á
		db	0h		;E8 Ë
		db	0h		;E9 È
		db	0h		;EA Í
		db	0h		;EB Î
		db	0h		;EC Ï
		db	0h		;ED Ì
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
		db	0FCh		;FC ¸
		db	0FDh		;FD ˝
		db	0FEh		;FE ˛
		db	0FFh		;FF
code		ends
;
end	



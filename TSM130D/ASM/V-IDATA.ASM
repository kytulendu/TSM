page	60,132
Title	V-IDATA.ASM --- THAI VIDEO DATA MODULE for IRC
;============================================================================
;
;
;	Program : V-IDATA.ASM
;	Purpose : This module keep data for IRC
;
;	Written by	: Supoat Satirapiputkun
;	Written for	: ThaiSoft Co., Ltd.
;	Start date	: December 23, 1991
;	Last update	:
;
;
;============================================================================

include tsm.inc 		;common equates include file.
ifdef debug
include	v-idata.pub
endif

public	print_screen_table_irc
public	enchance_disp_table_irc

code		segment public para 'code'
		assume	cs:code,ds:code

;==============================================================================
;
;	Thai print screen look up table
;
;==============================================================================
print_screen_table_irc	label	byte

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
		db	0dbh		;12 DC2 
		db	0dch		;13 DC3
		db	0ddh		;14 DC4
		db	PSC_CASE_2	;15 NAK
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
		db	097h		;89 â
		db	098h		;8A ä
		db	099h		;8B ã
		db	09ah		;8C å
		db	09bh		;8D ç
		db	095h		;8E é
		db	096h		;8F è
		db	0f0h		;90 ê
		db	0f1h		;91 ë
		db	0f2h		;92 í
		db	0f3h		;93 ì
		db	0f4h		;94 î
		db	0f5h		;95 ï
		db	0f6h		;96 ñ
		db	0f7h		;97 ó
		db	0f8h		;98 ò
		db	0f9h		;99 ô
		db	0h		;9A ö
		db	0h		;9B õ
		db	09fh		;9C ú
		db	09dh		;9D ù
		db	09eh		;9E û
		db	09ch		;9F ü
		db	20h		;A0 †
		db	0A1h		;A1 °
		db	0A2h		;A2 ¢
		db	0A4h		;A3 £
		db	0A6h		;A4 §
		db	0A7h		;A5 •
		db	0A8h		;A6 ¶
		db	0A9h		;A7 ß
		db	0AAh		;A8 ®
		db	0ABh		;A9 ©
		db	0ACh		;AA ™
		db	0ADh		;AB ´
		db	0AEh		;AC ¨
		db	0AFh		;AD ≠
		db	0B0h		;AE Æ
		db	0B1h		;AF Ø
		db	0B2h		;B0 ∞
		db	0B3h		;B1 ±
		db	0B4h		;B2 ≤
		db	0B5h		;B3 ≥
		db	0B6h		;B4 ¥
		db	0B7h		;B5 µ
		db	0B8h		;B6 ∂
		db	0B9h		;B7 ∑
		db	0BAh		;B8 ∏
		db	0BBh		;B9 π
		db	0BCh		;BA ∫
		db	0BDh		;BB ª
		db	0BEh		;BC º
		db	0BFh		;BD Ω
		db	0C0h		;BE æ
		db	0C1h		;BF ø
		db	0C2h		;C0 ¿
		db	0C3h		;C1 ¡
		db	0C4h		;C2 ¬
		db	0C5h		;C3 √
		db	0C7h		;C4 ƒ
		db	0C8h		;C5 ≈
		db	0C9h		;C6 ∆
		db	0CAh		;C7 «
		db	0CBh		;C8 »
		db	0CCh		;C9 …
		db	0CDh		;CA  
		db	0CEh		;CB À
		db	0D0h		;CC Ã
		db	0h		;CD Õ
		db	PSC_CASE_1	;CE Œ
		db	0D3h		;CF œ
		db	0E0h		;D0 –
		db	0E1h		;D1 —
		db	0E2h		;D2 “
		db	0E3h		;D3 ”
		db	0E4h		;D4 ‘
		db	0E6h		;D5 ’
		db	0CFh		;D6 ÷
		db	0D8h		;D7 ◊
		db	0D9h		;D8 ÿ
		db	0D4h		;D9 Ÿ
		db	0D5h		;DA ⁄
		db	0D6h		;DB €
		db	0D7h		;DC ‹
		db	0D1h		;DD ›
		db	0EDh		;DE ﬁ
		db	0E7h		;DF ﬂ
		db	0E8h		;E0 ‡
		db	0E9h		;E1 ·
		db	0EAh		;E2 ‚
		db	0EBh		;E3 „
		db	0ECh		;E4 ‰
		db	020h		;E5 Â
		db	0h		;E6 Ê
		db	0h		;E7 Á
		db	0h		;E8 Ë
		db	0h		;E9 È
		db	080h		;EA Í
		db	081h		;EB Î
		db	082h		;EC Ï
		db	083h		;ED Ì
		db	090h		;EE Ó
		db	091h		;EF Ô
		db	092h		;F0 
		db	093h		;F1 Ò
		db	094h		;F2 Ú
		db	084h		;F3 Û
		db	085h		;F4 Ù
		db	086h		;F5 ı
		db	087h		;F6 ˆ
		db	088h		;F7 ˜
		db	089h		;F8 ¯
		db	08Ah		;F9 ˘
		db	08Bh		;FA ˙
		db	08Ch		;FB ˚
		db	08Dh		;FC ¸
		db	08Eh		;FD ˝
		db	08Fh		;FE ˛
		db	0h		;FF

;==============================================================================
;
;	Enchance Display font table
;
;==============================================================================
NO_CHAR	=	0E5h

enchance_disp_table_irc	label	word
ifnt_00 label	byte
	db	020h
	db	000h
ifnt_01 label	byte
	db	020h
	db	001h
ifnt_02 label	byte
	db	020h
	db	002h
ifnt_03 label	byte
	db	020h
	db	003h
ifnt_04 label	byte
	db	020h
	db	004h
ifnt_05 label	byte
	db	020h
	db	005h
ifnt_06 label	byte
	db	020h
	db	006h
ifnt_07 label	byte
	db	020h
	db	007h
ifnt_08 label	byte
	db	020h
	db	008h
ifnt_09 label	byte
	db	020h
	db	009h
ifnt_0a label	byte
	db	020h
	db	00Ah
ifnt_0b label	byte
	db	020h
	db	00Bh
ifnt_0c label	byte
	db	020h
	db	00Ch
ifnt_0d label	byte
	db	020h
	db	00Dh
ifnt_0e label	byte
	db	020h
	db	00Eh
ifnt_0f label	byte
	db	020h
	db	00Fh
ifnt_10 label	byte
	db	020h
	db	010h
ifnt_11 label	byte
	db	020h
	db	011h
ifnt_12 label	byte
	db	020h
	db	012h
ifnt_13 label	byte
	db	020h
	db	013h
ifnt_14 label	byte
	db	020h
	db	014h
ifnt_15 label	byte
	db	020h
	db	015h
ifnt_16 label	byte
	db	020h
	db	016h
ifnt_17 label	byte
	db	020h
	db	017h
ifnt_18 label	byte
	db	020h
	db	018h
ifnt_19 label	byte
	db	020h
	db	019h
ifnt_1a label	byte
	db	020h
	db	01Ah
ifnt_1b label	byte
	db	020h
	db	01Bh
ifnt_1c label	byte
	db	020h
	db	01Ch
ifnt_1d label	byte
	db	020h
	db	01Dh
ifnt_1e label	byte
	db	020h
	db	01Eh
ifnt_1f label	byte
	db	020h
	db	01Fh
ifnt_20 label	byte
; Note: this portion is used for simulate hidden attribute for RAM FONT
; Don't delete it
	db	020h
	db	020h

ifnt_21 label	byte
	db	020h
	db	021h
ifnt_22 label	byte
	db	020h
	db	022h
ifnt_23 label	byte
	db	020h
	db	023h
ifnt_24 label	byte
	db	020h
	db	024h
ifnt_25 label	byte
	db	020h
	db	025h
ifnt_26 label	byte
	db	020h
	db	026h
ifnt_27 label	byte
	db	020h
	db	027h
ifnt_28 label	byte
	db	020h
	db	028h
ifnt_29 label	byte
	db	020h
	db	029h
ifnt_2a label	byte
	db	020h
	db	02Ah
ifnt_2b label	byte
	db	020h
	db	02Bh
ifnt_2c label	byte
	db	020h
	db	02Ch
ifnt_2d label	byte
	db	020h
	db	02Dh
ifnt_2e label	byte
	db	020h
	db	02Eh
ifnt_2f label	byte
	db	020h
	db	02Fh
ifnt_30 label	byte
	db	020h
	db	030h
ifnt_31 label	byte
	db	020h
	db	031h
ifnt_32 label	byte
	db	020h
	db	032h
ifnt_33 label	byte
	db	020h
	db	033h
ifnt_34 label	byte
	db	020h
	db	034h
ifnt_35 label	byte
	db	020h
	db	035h
ifnt_36 label	byte
	db	020h
	db	036h
ifnt_37 label	byte
	db	020h
	db	037h
ifnt_38 label	byte
	db	020h
	db	038h
ifnt_39 label	byte
	db	020h
	db	039h
ifnt_3a label	byte
	db	020h
	db	03Ah
ifnt_3b label	byte
	db	020h
	db	03Bh
ifnt_3c label	byte
	db	020h
	db	03Ch
ifnt_3d label	byte
	db	020h
	db	03Dh
ifnt_3e label	byte
	db	020h
	db	03Eh
ifnt_3f label	byte
	db	020h
	db	03Fh
ifnt_40 label	byte
	db	020h
	db	040h
ifnt_41 label	byte
	db	020h
	db	041h
ifnt_42 label	byte
	db	020h
	db	042h
ifnt_43 label	byte
	db	020h
	db	043h
ifnt_44 label	byte
	db	020h
	db	044h
ifnt_45 label	byte
	db	020h
	db	045h
ifnt_46 label	byte
	db	020h
	db	046h
ifnt_47 label	byte
	db	020h
	db	047h
ifnt_48 label	byte
	db	020h
	db	048h
ifnt_49 label	byte
	db	020h
	db	049h
ifnt_4a label	byte
	db	020h
	db	04Ah
ifnt_4b label	byte
	db	020h
	db	04Bh
ifnt_4c label	byte
	db	020h
	db	04Ch
ifnt_4d label	byte
	db	020h
	db	04Dh
ifnt_4e label	byte
	db	020h
	db	04Eh
ifnt_4f label	byte
	db	020h
	db	04Fh
ifnt_50 label	byte
	db	020h
	db	050h
ifnt_51 label	byte
	db	020h
	db	051h
ifnt_52 label	byte
	db	020h
	db	052h
ifnt_53 label	byte
	db	020h
	db	053h
ifnt_54 label	byte
	db	020h
	db	054h
ifnt_55 label	byte
	db	020h
	db	055h
ifnt_56 label	byte
	db	020h
	db	056h
ifnt_57 label	byte
	db	020h
	db	057h
ifnt_58 label	byte
	db	020h
	db	058h
ifnt_59 label	byte
	db	020h
	db	059h
ifnt_5a label	byte
	db	020h
	db	05Ah
ifnt_5b label	byte
	db	020h
	db	05Bh
ifnt_5c label	byte
	db	020h
	db	05Ch
ifnt_5d label	byte
	db	020h
	db	05Dh
ifnt_5e label	byte
	db	020h
	db	05Eh
ifnt_5f label	byte
	db	020h
	db	05Fh
ifnt_60 label	byte
	db	020h
	db	060h
ifnt_61 label	byte
	db	020h
	db	061h
ifnt_62 label	byte
	db	020h
	db	062h
ifnt_63 label	byte
	db	020h
	db	063h
ifnt_64 label	byte
	db	020h
	db	064h
ifnt_65 label	byte
	db	020h
	db	065h
ifnt_66 label	byte
	db	020h
	db	066h
ifnt_67 label	byte
	db	020h
	db	067h
ifnt_68 label	byte
	db	020h
	db	068h
ifnt_69 label	byte
	db	020h
	db	069h
ifnt_6a label	byte
	db	020h
	db	06Ah
ifnt_6b label	byte
	db	020h
	db	06Bh
ifnt_6c label	byte
	db	020h
	db	06Ch
ifnt_6d label	byte
	db	020h
	db	06Dh
ifnt_6e label	byte
	db	020h
	db	06Eh
ifnt_6f label	byte
	db	020h
	db	06Fh
ifnt_70 label	byte
	db	020h
	db	070h
ifnt_71 label	byte
	db	020h
	db	071h
ifnt_72 label	byte
	db	020h
	db	072h
ifnt_73 label	byte
	db	020h
	db	073h
ifnt_74 label	byte
	db	020h
	db	074h
ifnt_75 label	byte
	db	020h
	db	075h
ifnt_76 label	byte
	db	020h
	db	076h
ifnt_77 label	byte
	db	020h
	db	077h
ifnt_78 label	byte
	db	020h
	db	078h
ifnt_79 label	byte
	db	020h
	db	079h
ifnt_7a label	byte
	db	020h
	db	07Ah
ifnt_7b label	byte
	db	020h
	db	07Bh
ifnt_7c label	byte
	db	020h
	db	07Ch
ifnt_7d label	byte
	db	020h
	db	07Dh
ifnt_7e label	byte
	db	020h
	db	07Eh
ifnt_7f label	byte
	db	020h
	db	07Fh
ifnt_80 label	byte
	db	020h
	db	0EAh
ifnt_81 label	byte
	db	020h
	db	0EBh
ifnt_82 label	byte
	db	020h
	db	0ECh
ifnt_83 label	byte
	db	020h
	db	0EDh
ifnt_84 label	byte
	db	020h
	db	0F3h
ifnt_85 label	byte
	db	020h
	db	0F4h
ifnt_86 label	byte
	db	020h
	db	0F5h
ifnt_87 label	byte
	db	020h
	db	0F6h
ifnt_88 label	byte
	db	020h
	db	0F7h
ifnt_89 label	byte
	db	020h
	db	0F8h
ifnt_8a label	byte
	db	020h
	db	0F9h
ifnt_8b label	byte
	db	020h
	db	0FAh
ifnt_8c label	byte
	db	020h
	db	0FBh
ifnt_8d label	byte
	db	020h
	db	0FCh
ifnt_8e label	byte
	db	020h
	db	0FDh
ifnt_8f label	byte
	db	020h
	db	0FEh
ifnt_90 label	byte
	db	020h
	db	0EEh
ifnt_91 label	byte
	db	020h
	db	0EFh
ifnt_92 label	byte
	db	020h
	db	0F0h
ifnt_93 label	byte
	db	020h
	db	0F1h
ifnt_94 label	byte
	db	020h
	db	0F2h
ifnt_95 label	byte
	db	08Eh
	db	08Eh
ifnt_96 label	byte
	db	020h
	db	08Fh
ifnt_97 label	byte
	db	08Eh
	db	089h
ifnt_98 label	byte
	db	011h
	db	08Ah
ifnt_99 label	byte
	db	011h
	db	08Bh
ifnt_9a label	byte
	db	010h
	db	08Ch
ifnt_9b label	byte
	db	010h
	db	08Dh
ifnt_9c label	byte
	db	08Eh
	db	09Fh
ifnt_9d label	byte
	db	011h
	db	09Dh
ifnt_9e label	byte
	db	08Eh
	db	09Eh
ifnt_9f label	byte
	db	010h
	db	09Ch
ifnt_a0 label	byte
	db	020h
	db	0A0h
ifnt_a1 label	byte
	db	020h
	db	0A1h
ifnt_a2 label	byte
	db	020h
	db	0A2h
ifnt_a3 label	byte
	db	020h
	db	NO_CHAR
ifnt_a4 label	byte
	db	020h
	db	0A3h
ifnt_a5 label	byte
	db	020h
	db	NO_CHAR
ifnt_a6 label	byte
	db	020h
	db	0A4h
ifnt_a7 label	byte
	db	020h
	db	0A5h
ifnt_a8 label	byte
	db	020h
	db	0A6h
ifnt_a9 label	byte
	db	020h
	db	0A7h
ifnt_aa label	byte
	db	020h
	db	0A8h
ifnt_ab label	byte
	db	020h
	db	0A9h
ifnt_ac label	byte
	db	020h
	db	0AAh
ifnt_ad label	byte
	db	020h
	db	0ABh
ifnt_ae label	byte
	db	020h
	db	0ACh
ifnt_af label	byte
	db	020h
	db	0ADh
ifnt_b0 label	byte
	db	020h
	db	0AEh
ifnt_b1 label	byte
	db	020h
	db	0AFh
ifnt_b2 label	byte
	db	020h
	db	0B0h
ifnt_b3 label	byte
	db	020h
	db	0B1h
ifnt_b4 label	byte
	db	020h
	db	0B2h
ifnt_b5 label	byte
	db	020h
	db	0B3h
ifnt_b6 label	byte
	db	020h
	db	0B4h
ifnt_b7 label	byte
	db	020h
	db	0B5h
ifnt_b8 label	byte
	db	020h
	db	0B6h
ifnt_b9 label	byte
	db	020h
	db	0B7h
ifnt_ba label	byte
	db	020h
	db	0B8h
ifnt_bb label	byte
	db	020h
	db	0B9h
ifnt_bc label	byte
	db	020h
	db	0BAh
ifnt_bd label	byte
	db	020h
	db	0BBh
ifnt_be label	byte
	db	020h
	db	0BCh
ifnt_bf label	byte
	db	020h
	db	0BDh
ifnt_c0 label	byte
	db	020h
	db	0BEh
ifnt_c1 label	byte
	db	020h
	db	0BFh
ifnt_c2 label	byte
	db	020h
	db	0C0h
ifnt_c3 label	byte
	db	020h
	db	0C1h
ifnt_c4 label	byte
	db	020h
	db	0C2h
ifnt_c5 label	byte
	db	020h
	db	0C3h
ifnt_c6 label	byte
	db	020h
	db	NO_CHAR
ifnt_c7 label	byte
	db	020h
	db	0C4h
ifnt_c8 label	byte
	db	020h
	db	0C5h
ifnt_c9 label	byte
	db	020h
	db	0C6h
ifnt_ca label	byte
	db	020h
	db	0C7h
ifnt_cb label	byte
	db	020h
	db	0C8h
ifnt_cc label	byte
	db	020h
	db	0C9h
ifnt_cd label	byte
	db	020h
	db	0CAh
ifnt_ce label	byte
	db	020h
	db	0CBh
ifnt_cf label	byte
	db	020h
	db	0D6h
ifnt_d0 label	byte
	db	020h
	db	0CCh
ifnt_d1 label	byte
	db	020h
	db	0DDh
ifnt_d2 label	byte
	db	020h
	db	0CEh
ifnt_d3 label	byte
	db	020h
	db	0CFh
ifnt_d4 label	byte
	db	020h
	db	0D9h
ifnt_d5 label	byte
	db	020h
	db	0DAh
ifnt_d6 label	byte
	db	020h
	db	0DBh
ifnt_d7 label	byte
	db	020h
	db	0DCh
ifnt_d8 label	byte
	db	020h
	db	0D7h
ifnt_d9 label	byte
	db	020h
	db	0D8h
ifnt_da label	byte
	db	020h
	db	NO_CHAR
ifnt_db label	byte
	db	020h
	db	012h
ifnt_dc label	byte
	db	020h
	db	013h
ifnt_dd label	byte
	db	020h
	db	014h
ifnt_de label	byte
	db	020h
	db	015h
ifnt_df label	byte
	db	020h
	db	NO_CHAR
ifnt_e0 label	byte
	db	020h
	db	0D0h
ifnt_e1 label	byte
	db	020h
	db	0D1h
ifnt_e2 label	byte
	db	020h
	db	0D2h
ifnt_e3 label	byte
	db	020h
	db	0D3h
ifnt_e4 label	byte
	db	020h
	db	0D4h
ifnt_e5 label	byte
	db	020h
	db	0CEh
ifnt_e6 label	byte
	db	020h
	db	0D5h
ifnt_e7 label	byte
	db	020h
	db	0DFh
ifnt_e8 label	byte
	db	020h
	db	0E0h
ifnt_e9 label	byte
	db	020h
	db	0E1h
ifnt_ea label	byte
	db	020h
	db	0E2h
ifnt_eb label	byte
	db	020h
	db	0E3h
ifnt_ec label	byte
	db	020h
	db	0E4h
ifnt_ed label	byte
	db	020h
	db	0DEh
ifnt_ee label	byte
	db	020h
	db	NO_CHAR
ifnt_ef label	byte
	db	020h
	db	NO_CHAR
ifnt_f0 label	byte
	db	020h
	db	090h
ifnt_f1 label	byte
	db	020h
	db	091h
ifnt_f2 label	byte
	db	020h
	db	092h
ifnt_f3 label	byte
	db	020h
	db	093h
ifnt_f4 label	byte
	db	020h
	db	094h
ifnt_f5 label	byte
	db	020h
	db	095h
ifnt_f6 label	byte
	db	020h
	db	096h
ifnt_f7 label	byte
	db	020h
	db	097h
ifnt_f8 label	byte
	db	020h
	db	098h
ifnt_f9 label	byte
	db	020h
	db	099h
ifnt_fa label	byte
	db	020h
	db	NO_CHAR
ifnt_fb label	byte
	db	020h
	db	NO_CHAR
ifnt_fc label	byte
	db	020h
	db	01Bh
ifnt_fd label	byte
	db	020h
	db	018h
ifnt_fe label	byte
	db	020h
	db	01Ah
ifnt_ff label	byte
	db	020h
	db	019h

code		ends
;
end	



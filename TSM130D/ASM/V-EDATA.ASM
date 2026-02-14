page	60,132
Title	V-EDATA.ASM --- THAI VIDEO DATA MODULE for EGA.
;============================================================================
;
;
;	Program : V-EDATA.ASM
;	Purpose : This module keep the for EGA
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
;	Compile Method	: MASM V-EDATA;
;
;============================================================================

include tsm.inc 		;common equates include file.
ifdef debug
include	v-edata.pub
endif

public	bw_attr_table
public	print_screen_table_ega
public	enchance_disp_table_ega
public	efnt_95

code		segment public para 'code'
		assume	cs:code,ds:code

bw_attr_table	label	byte	;dummy

;==============================================================================
;
;	Thai print screen look up table
;	Note: This table is the same as of print_screen_table_vga
;
;==============================================================================
print_screen_table_ega	label	byte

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
;	Enchance Display font table for EGA
;
;==============================================================================
enchance_disp_table_ega	label	word

	dw    efnt_00,efnt_01,efnt_02,efnt_03,efnt_04,efnt_05,efnt_06,efnt_07
	dw    efnt_08,efnt_09,efnt_0a,efnt_0b,efnt_0c,efnt_0d,efnt_0e,efnt_0f

	dw    efnt_10,efnt_11,efnt_12,efnt_13,efnt_14,efnt_15,efnt_16,efnt_17
	dw    efnt_18,efnt_19,efnt_1a,efnt_1b,efnt_1c,efnt_1d,efnt_1e,efnt_1f

	dw    efnt_20,efnt_21,efnt_22,efnt_23,efnt_24,efnt_25,efnt_26,efnt_27
	dw    efnt_28,efnt_29,efnt_2a,efnt_2b,efnt_2c,efnt_2d,efnt_2e,efnt_2f

	dw    efnt_30,efnt_31,efnt_32,efnt_33,efnt_34,efnt_35,efnt_36,efnt_37
	dw    efnt_38,efnt_39,efnt_3a,efnt_3b,efnt_3c,efnt_3d,efnt_3e,efnt_3f

	dw    efnt_40,efnt_41,efnt_42,efnt_43,efnt_44,efnt_45,efnt_46,efnt_47
	dw    efnt_48,efnt_49,efnt_4a,efnt_4b,efnt_4c,efnt_4d,efnt_4e,efnt_4f

	dw    efnt_50,efnt_51,efnt_52,efnt_53,efnt_54,efnt_55,efnt_56,efnt_57
	dw    efnt_58,efnt_59,efnt_5a,efnt_5b,efnt_5c,efnt_5d,efnt_5e,efnt_5f

	dw    efnt_60,efnt_61,efnt_62,efnt_63,efnt_64,efnt_65,efnt_66,efnt_67
	dw    efnt_68,efnt_69,efnt_6a,efnt_6b,efnt_6c,efnt_6d,efnt_6e,efnt_6f

	dw    efnt_70,efnt_71,efnt_72,efnt_73,efnt_74,efnt_75,efnt_76,efnt_77
	dw    efnt_78,efnt_79,efnt_7a,efnt_7b,efnt_7c,efnt_7d,efnt_7e,efnt_7f

	dw    efnt_80,efnt_81,efnt_82,efnt_83,efnt_84,efnt_85,efnt_86,efnt_87
	dw    efnt_88,efnt_89,efnt_8a,efnt_8b,efnt_8c,efnt_8d,efnt_8e,efnt_8f

	dw    efnt_90,efnt_91,efnt_92,efnt_93,efnt_94,efnt_95,efnt_96,efnt_97
	dw    efnt_98,efnt_99,efnt_9a,efnt_9b,efnt_9c,efnt_9d,efnt_9e,efnt_9f

	dw    efnt_a0,efnt_a1,efnt_a2,efnt_a3,efnt_a4,efnt_a5,efnt_a6,efnt_a7
	dw    efnt_a8,efnt_a9,efnt_aa,efnt_ab,efnt_ac,efnt_ad,efnt_ae,efnt_af

	dw    efnt_b0,efnt_b1,efnt_b2,efnt_b3,efnt_b4,efnt_b5,efnt_b6,efnt_b7
	dw    efnt_b8,efnt_b9,efnt_ba,efnt_bb,efnt_bc,efnt_bd,efnt_be,efnt_bf

	dw    efnt_c0,efnt_c1,efnt_c2,efnt_c3,efnt_c4,efnt_c5,efnt_c6,efnt_c7
	dw    efnt_c8,efnt_c9,efnt_ca,efnt_cb,efnt_cc,efnt_cd,efnt_ce,efnt_cf

	dw    efnt_d0,efnt_d1,efnt_d2,efnt_d3,efnt_d4,efnt_d5,efnt_d6,efnt_d7
	dw    efnt_d8,efnt_d9,efnt_da,efnt_db,efnt_dc,efnt_dd,efnt_de,efnt_df

	dw    efnt_e0,efnt_e1,efnt_e2,efnt_e3,efnt_e4,efnt_e5,efnt_e6,efnt_e7
	dw    efnt_e8,efnt_e9,efnt_ea,efnt_eb,efnt_ec,efnt_ed,efnt_ee,efnt_ef

	dw    efnt_f0,efnt_f1,efnt_f2,efnt_f3,efnt_f4,efnt_f5,efnt_f6,efnt_f7
	dw    efnt_f8,efnt_f9,efnt_fa,efnt_fb,efnt_fc,efnt_fd,efnt_fe,efnt_ff

efnt_00 label	byte
efnt_01 label	byte
efnt_02 label	byte
efnt_03 label	byte
efnt_04 label	byte
efnt_05 label	byte
efnt_06 label	byte
efnt_07 label	byte
efnt_08 label	byte
efnt_09 label	byte
efnt_0a label	byte
efnt_0b label	byte
efnt_0c label	byte
efnt_0d label	byte
efnt_0e label	byte
efnt_0f label	byte
efnt_10 label	byte
efnt_11 label	byte
efnt_12 label	byte
efnt_13 label	byte
efnt_14 label	byte
efnt_15 label	byte
efnt_16 label	byte
efnt_17 label	byte
efnt_18 label	byte
efnt_19 label	byte
efnt_1a label	byte
efnt_1b label	byte
efnt_1c label	byte
efnt_1d label	byte
efnt_1e label	byte
efnt_1f label	byte
efnt_20 label	byte
efnt_21 label	byte
efnt_22 label	byte
efnt_23 label	byte
efnt_24 label	byte
	db	08eh,FONT2_PAGE
	db	024h,FONT1_PAGE
	db	024h,FONT2_PAGE
	db	08fh,FONT2_PAGE

efnt_25 label	byte
efnt_26 label	byte
efnt_27 label	byte
efnt_28 label	byte
efnt_29 label	byte
efnt_2a label	byte
efnt_2b label	byte
efnt_2c label	byte
efnt_2d label	byte
efnt_2e label	byte
efnt_2f label	byte
efnt_30 label	byte
efnt_31 label	byte
efnt_32 label	byte
efnt_33 label	byte
efnt_34 label	byte
efnt_35 label	byte
efnt_36 label	byte
efnt_37 label	byte
efnt_38 label	byte
efnt_39 label	byte
efnt_3a label	byte
efnt_3b label	byte
efnt_3c label	byte
efnt_3d label	byte
efnt_3e label	byte
efnt_3f label	byte
efnt_40 label	byte
efnt_41 label	byte
efnt_42 label	byte
efnt_43 label	byte
efnt_44 label	byte
efnt_45 label	byte
efnt_46 label	byte
efnt_47 label	byte
efnt_48 label	byte
efnt_49 label	byte
efnt_4a label	byte
efnt_4b label	byte
efnt_4c label	byte
efnt_4d label	byte
efnt_4e label	byte
efnt_4f label	byte
efnt_50 label	byte
efnt_51 label	byte
	db	020h,FONT1_PAGE
	db	051h,FONT1_PAGE
	db	051h,FONT2_PAGE
	db	0e2h,FONT1_PAGE

efnt_52 label	byte
efnt_53 label	byte
efnt_54 label	byte
efnt_55 label	byte
efnt_56 label	byte
efnt_57 label	byte
efnt_58 label	byte
efnt_59 label	byte
efnt_5a label	byte
efnt_5b label	byte
efnt_5c label	byte
efnt_5d label	byte
efnt_5e label	byte
efnt_5f label	byte
efnt_60 label	byte
efnt_61 label	byte
efnt_62 label	byte
efnt_63 label	byte
efnt_64 label	byte
efnt_65 label	byte
efnt_66 label	byte
efnt_67 label	byte
	db	020h,FONT1_PAGE
	db	067h,FONT1_PAGE
	db	067h,FONT2_PAGE
	db	0e2h,FONT2_PAGE

efnt_68 label	byte
efnt_69 label	byte
efnt_6a label	byte
	db	020h,FONT1_PAGE
	db	06ah,FONT1_PAGE
	db	06ah,FONT2_PAGE
	db	0e3h,FONT1_PAGE

efnt_6b label	byte
efnt_6c label	byte
efnt_6d label	byte
efnt_6e label	byte
efnt_6f label	byte
efnt_70 label	byte
	db	020h,FONT1_PAGE
	db	070h,FONT1_PAGE
	db	070h,FONT2_PAGE
	db	0e3h,FONT2_PAGE

efnt_71 label	byte
	db	020h,FONT1_PAGE
	db	071h,FONT1_PAGE
	db	071h,FONT2_PAGE
	db	0e4h,FONT1_PAGE

efnt_72 label	byte
efnt_73 label	byte
efnt_74 label	byte
efnt_75 label	byte
efnt_76 label	byte
efnt_77 label	byte
efnt_78 label	byte
efnt_79 label	byte
	db	020h,FONT1_PAGE
	db	079h,FONT1_PAGE
	db	079h,FONT2_PAGE
	db	0e4h,FONT2_PAGE

efnt_7a label	byte
efnt_7b label	byte
efnt_7c label	byte
efnt_7d label	byte
efnt_7e label	byte
efnt_7f label	byte
efnt_80 label	byte
	db	020h,FONT1_PAGE
	db	080h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	080h,FONT1_PAGE
	db	080h,FONT1_PAGE

efnt_81 label	byte
	db	020h,FONT1_PAGE
	db	081h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	081h,FONT1_PAGE
	db	081h,FONT1_PAGE

efnt_82 label	byte
	db	020h,FONT1_PAGE
	db	082h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	082h,FONT1_PAGE
	db	082h,FONT1_PAGE

efnt_83 label	byte
	db	020h,FONT1_PAGE
	db	083h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	083h,FONT1_PAGE
	db	083h,FONT1_PAGE

efnt_84 label	byte
	db	020h,FONT1_PAGE
	db	084h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	084h,FONT1_PAGE
	db	084h,FONT1_PAGE

efnt_85 label	byte
	db	020h,FONT1_PAGE
	db	085h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	085h,FONT1_PAGE
	db	085h,FONT1_PAGE

efnt_86 label	byte
	db	020h,FONT1_PAGE
	db	086h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	086h,FONT1_PAGE
	db	086h,FONT1_PAGE

efnt_87 label	byte
	db	020h,FONT1_PAGE
	db	087h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	087h,FONT1_PAGE
	db	087h,FONT1_PAGE

efnt_88 label	byte
	db	020h,FONT1_PAGE
	db	088h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	088h,FONT1_PAGE
	db	088h,FONT1_PAGE

efnt_89 label	byte
	db	020h,FONT1_PAGE
	db	089h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	089h,FONT1_PAGE
	db	089h,FONT1_PAGE

efnt_8a label	byte
	db	020h,FONT1_PAGE
	db	08ah,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	08ah,FONT1_PAGE
	db	08ah,FONT1_PAGE

efnt_8b label	byte
	db	020h,FONT1_PAGE
	db	08bh,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	08bh,FONT1_PAGE
	db	08bh,FONT1_PAGE

efnt_8c label	byte
	db	020h,FONT1_PAGE
	db	08ch,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	08ch,FONT1_PAGE
	db	08ch,FONT1_PAGE

efnt_8d label	byte
	db	020h,FONT1_PAGE
	db	08dh,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	08dh,FONT1_PAGE
	db	08dh,FONT1_PAGE

efnt_8e label	byte
	db	020h,FONT1_PAGE
	db	08eh,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	08eh,FONT1_PAGE
	db	08eh,FONT1_PAGE

efnt_8f label	byte
	db	020h,FONT1_PAGE
	db	08fh,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	08fh,FONT1_PAGE
	db	08fh,FONT1_PAGE

efnt_90 label	byte
	db	020h,FONT1_PAGE
	db	090h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	090h,FONT1_PAGE
	db	090h,FONT1_PAGE

efnt_91 label	byte
	db	020h,FONT1_PAGE
	db	091h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	091h,FONT1_PAGE
	db	091h,FONT1_PAGE

efnt_92 label	byte
	db	020h,FONT1_PAGE
	db	092h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	092h,FONT1_PAGE
	db	092h,FONT1_PAGE

efnt_93 label	byte
	db	020h,FONT1_PAGE
	db	093h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	093h,FONT1_PAGE
	db	093h,FONT1_PAGE
     
efnt_94 label	byte
	db	020h,FONT1_PAGE
	db	094h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	094h,FONT1_PAGE
	db	094h,FONT1_PAGE

efnt_95 label	byte
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE

efnt_96 label	byte
	db	020h,FONT1_PAGE
	db	0ddh,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

efnt_97 label	byte
	db	0d3h,FONT2_PAGE
	db	0dch,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE

efnt_98 label	byte
	db	020h,FONT1_PAGE
	db	0d8h,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE

efnt_99 label	byte
	db	020h,FONT1_PAGE
	db	0d9h,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE

efnt_9a label	byte
	db	0d3h,FONT2_PAGE
	db	0dah,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

efnt_9b label	byte
	db	0d3h,FONT2_PAGE
	db	0dbh,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

efnt_9c label	byte
	db	0d3h,FONT2_PAGE
	db	0dah,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE

efnt_9d label	byte
	db	020h,FONT1_PAGE
	db	0ddh,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE

efnt_9e label	byte
	db	0d3h,FONT2_PAGE
	db	0dbh,FONT2_PAGE
	db	0d3h,FONT2_PAGE
	db	0d3h,FONT2_PAGE

efnt_9f label	byte
	db	0d3h,FONT2_PAGE
	db	0dch,FONT2_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

efnt_a0 label	byte
efnt_a1 label	byte
efnt_a2 label	byte
efnt_a3 label	byte
efnt_a4 label	byte
efnt_a5 label	byte
efnt_a6 label	byte
efnt_a7 label	byte
efnt_a8 label	byte
efnt_a9 label	byte
efnt_aa label	byte
	db	080h,FONT2_PAGE
	db	0aah,FONT1_PAGE
	db	0aah,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_ab label	byte
	db	080h,FONT2_PAGE
	db	0abh,FONT1_PAGE
	db	0abh,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_ac label	byte
efnt_ad label	byte
	db	020h,FONT1_PAGE
	db	0adh,FONT1_PAGE
	db	0adh,FONT2_PAGE
	db	090h,FONT2_PAGE

efnt_ae label	byte
	db	020h,FONT1_PAGE
	db	0aeh,FONT1_PAGE
	db	0aeh,FONT2_PAGE
	db	091h,FONT2_PAGE

efnt_af label	byte
	db	020h,FONT1_PAGE
	db	0afh,FONT1_PAGE
	db	0afh,FONT2_PAGE
	db	092h,FONT2_PAGE

efnt_b0 label	byte
	db	020h,FONT1_PAGE
	db	0b0h,FONT1_PAGE
	db	0b0h,FONT2_PAGE
	db	093h,FONT2_PAGE

efnt_b1 label	byte
efnt_b2 label	byte
efnt_b3 label	byte
efnt_b4 label	byte
efnt_b5 label	byte
efnt_b6 label	byte
efnt_b7 label	byte
efnt_b8 label	byte
efnt_b9 label	byte
efnt_ba label	byte
efnt_bb label	byte
	db	080h,FONT2_PAGE
	db	0bbh,FONT1_PAGE
	db	0bbh,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_bc label	byte
efnt_bd label	byte
	db	080h,FONT2_PAGE
	db	0bdh,FONT1_PAGE
	db	0bdh,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_be label	byte
efnt_bf label	byte
	db	080h,FONT2_PAGE
	db	0bfh,FONT1_PAGE
	db	0bfh,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_c0 label	byte
efnt_c1 label	byte
efnt_c2 label	byte
efnt_c3 label	byte
efnt_c4 label	byte
	db	020h,FONT1_PAGE
	db	0c4h,FONT1_PAGE
	db	0c4h,FONT2_PAGE
	db	094h,FONT2_PAGE

efnt_c5 label	byte
efnt_c6 label	byte
	db	020h,FONT1_PAGE
	db	0c6h,FONT1_PAGE
	db	0c6h,FONT2_PAGE
	db	094h,FONT2_PAGE

efnt_c7 label	byte
efnt_c8 label	byte
	db	080h,FONT2_PAGE
	db	0c8h,FONT1_PAGE
	db	0c8h,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_c9 label	byte
efnt_ca label	byte
	db	080h,FONT2_PAGE
	db	0cah,FONT1_PAGE
	db	0cah,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_cb label	byte
efnt_cc label	byte
	db	080h,FONT2_PAGE
	db	0cch,FONT1_PAGE
	db	0cch,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_cd label	byte
efnt_ce label	byte
	db	080h,FONT2_PAGE
	db	0ceh,FONT1_PAGE
	db	0ceh,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_cf label	byte
	db	020h,FONT1_PAGE
	db	0cfh,FONT1_PAGE
	db	0cfh,FONT2_PAGE
	db	094h,FONT2_PAGE

efnt_d0 label	byte
efnt_d1 label	byte
	db	020h,FONT1_PAGE
	db	0d1h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0d1h,FONT1_PAGE
	db	081h,FONT2_PAGE

efnt_d2 label	byte
efnt_d3 label	byte
	db	0d3h,FONT1_PAGE
	db	0d2h,FONT1_PAGE
	db	0d2h,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_d4 label	byte
	db	020h,FONT1_PAGE
	db	0d4h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0d4h,FONT1_PAGE
	db	082h,FONT2_PAGE

efnt_d5 label	byte
	db	020h,FONT1_PAGE
	db	0d5h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0d5h,FONT1_PAGE
	db	083h,FONT2_PAGE

efnt_d6 label	byte
	db	020h,FONT1_PAGE
	db	0d6h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0d6h,FONT1_PAGE
	db	084h,FONT2_PAGE

efnt_d7 label	byte
	db	020h,FONT1_PAGE
	db	0d7h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0d7h,FONT1_PAGE
	db	085h,FONT2_PAGE

efnt_d8 label	byte
	db	020h,FONT1_PAGE
	db	0d8h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

efnt_d9 label	byte
	db	020h,FONT1_PAGE
	db	0d9h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

efnt_da label	byte
	db	020h,FONT1_PAGE
	db	0dah,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

efnt_db label	byte
	db	020h,FONT1_PAGE
	db	0dbh,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

efnt_dc label	byte
	db	020h,FONT1_PAGE
	db	0dch,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

efnt_dd label	byte
	db	020h,FONT1_PAGE
	db	0ddh,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE

efnt_de label	byte
efnt_df label	byte
	db	08eh,FONT2_PAGE
	db	0dfh,FONT1_PAGE
	db	0dfh,FONT2_PAGE
	db	08fh,FONT2_PAGE

efnt_e0 label	byte
efnt_e1 label	byte
efnt_e2 label	byte
	db	0dbh,FONT1_PAGE
	db	0deh,FONT1_PAGE
	db	0deh,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_e3 label	byte
	db	0dch,FONT1_PAGE
	db	0deh,FONT1_PAGE
	db	0deh,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_e4 label	byte
	db	0ddh,FONT1_PAGE
	db	0deh,FONT1_PAGE
	db	0deh,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_e5 label	byte
	db	020h,FONT1_PAGE
	db	0d2h,FONT1_PAGE
	db	0d2h,FONT2_PAGE
	db	094h,FONT2_PAGE

efnt_e6 label	byte
	db	020h,FONT1_PAGE
	db	0e6h,FONT1_PAGE
	db	0e6h,FONT2_PAGE
	db	094h,FONT2_PAGE

efnt_e7 label	byte
	db	020h,FONT1_PAGE
	db	0e7h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0e7h,FONT1_PAGE
	db	086h,FONT2_PAGE

efnt_e8 label	byte
	db	020h,FONT1_PAGE
	db	0e8h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0e8h,FONT1_PAGE
	db	088h,FONT2_PAGE

efnt_e9 label	byte
	db	020h,FONT1_PAGE
	db	0e9h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0e9h,FONT1_PAGE
	db	089h,FONT2_PAGE

efnt_ea label	byte
	db	020h,FONT1_PAGE
	db	0eah,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0eah,FONT1_PAGE
	db	08ah,FONT2_PAGE

efnt_eb label	byte
	db	020h,FONT1_PAGE
	db	0ebh,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0ebh,FONT1_PAGE
	db	08bh,FONT2_PAGE

efnt_ec label	byte
	db	020h,FONT1_PAGE
	db	0ech,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0ech,FONT1_PAGE
	db	08ch,FONT2_PAGE

efnt_ed label	byte
	db	020h,FONT1_PAGE
	db	0edh,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	020h,FONT1_PAGE
	db	0edh,FONT1_PAGE
	db	08dh,FONT2_PAGE

efnt_ee label	byte
efnt_ef label	byte
efnt_f0 label	byte
efnt_f1 label	byte
efnt_f2 label	byte
	db	095h,FONT2_PAGE
	db	0f2h,FONT1_PAGE
	db	0f2h,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_f3 label	byte
efnt_f4 label	byte
	db	097h,FONT2_PAGE
	db	0f4h,FONT1_PAGE
	db	0f4h,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_f5 label	byte
	db	096h,FONT2_PAGE
	db	0f5h,FONT1_PAGE
	db	0f5h,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_f6 label	byte
	db	095h,FONT2_PAGE
	db	0f6h,FONT1_PAGE
	db	0f6h,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_f7 label	byte
	db	097h,FONT2_PAGE
	db	0f7h,FONT1_PAGE
	db	0f7h,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_f8 label	byte
	db	097h,FONT2_PAGE
	db	0f8h,FONT1_PAGE
	db	0f8h,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_f9 label	byte
	db	097h,FONT2_PAGE
	db	0f9h,FONT1_PAGE
	db	0f9h,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_fa label	byte
efnt_fb label	byte
efnt_fc label	byte
	db	020h,FONT1_PAGE
	db	01bh,FONT1_PAGE
	db	01bh,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_fd label	byte
	db	020h,FONT1_PAGE
	db	018h,FONT1_PAGE
	db	018h,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_fe label	byte
	db	020h,FONT1_PAGE
	db	01ah,FONT1_PAGE
	db	01ah,FONT2_PAGE
	db	020h,FONT1_PAGE

efnt_ff label	byte
	db	020h,FONT1_PAGE
	db	019h,FONT1_PAGE
	db	019h,FONT2_PAGE
	db	020h,FONT1_PAGE

	code		ends
;
end	



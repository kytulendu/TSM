Page	60,132
;============================================================================
;
;	Module	: VB-FCSC.ASM
;	Purpose : SuperScript & SubScriptI Font for VGA and MCGA
;
;============================================================================

fcsc_font	label	word

	dw	vcsc_00, vcsc_01, vcsc_02, vcsc_03
	dw	vcsc_04, vcsc_05, vcsc_06, vcsc_07
	dw	vcsc_08, vcsc_09, vcsc_0a, vcsc_0b
	dw	vcsc_0c, vcsc_0d, vcsc_0e, vcsc_0f

	dw	vcsc_10, vcsc_11, vcsc_12, vcsc_13
	dw	vcsc_14, vcsc_15, vcsc_16, vcsc_17
	dw	vcsc_18, vcsc_19, vcsc_1a, vcsc_1b
	dw	vcsc_1c, vcsc_1d, vcsc_1e, vcsc_1f

	dw	vcsc_20, vcsc_21, vcsc_22, vcsc_23
	dw	vcsc_24, vcsc_25, vcsc_26, vcsc_27
	dw	vcsc_28, vcsc_29, vcsc_2a, vcsc_2b
	dw	vcsc_2c, vcsc_2d, vcsc_2e, vcsc_2f

	dw	vcsc_30, vcsc_31, vcsc_32, vcsc_33
	dw	vcsc_34, vcsc_35, vcsc_36, vcsc_37
	dw	vcsc_38, vcsc_39, vcsc_3a, vcsc_3b
	dw	vcsc_3c, vcsc_3d, vcsc_3e, vcsc_3f

	dw	vcsc_40, vcsc_41, vcsc_42, vcsc_43
	dw	vcsc_44, vcsc_45, vcsc_46, vcsc_47
	dw	vcsc_48, vcsc_49, vcsc_4a, vcsc_4b
	dw	vcsc_4c, vcsc_4d, vcsc_4e, vcsc_4f

	dw	vcsc_50, vcsc_51, vcsc_52, vcsc_53
	dw	vcsc_54, vcsc_55, vcsc_56, vcsc_57
	dw	vcsc_58, vcsc_59, vcsc_5a, vcsc_5b
	dw	vcsc_5c, vcsc_5d, vcsc_5e, vcsc_5f

	dw	vcsc_60, vcsc_61, vcsc_62, vcsc_63
	dw	vcsc_64, vcsc_65, vcsc_66, vcsc_67
	dw	vcsc_68, vcsc_69, vcsc_6a, vcsc_6b
	dw	vcsc_6c, vcsc_6d, vcsc_6e, vcsc_6f

	dw	vcsc_70, vcsc_71, vcsc_72, vcsc_73
	dw	vcsc_74, vcsc_75, vcsc_76, vcsc_77
	dw	vcsc_78, vcsc_79, vcsc_7a, vcsc_7b
	dw	vcsc_7c, vcsc_7d, vcsc_7e, vcsc_7f

	dw	vcsc_00, vcsc_00, vcsc_00, vcsc_00
	dw	vcsc_00, vcsc_00, vcsc_00, vcsc_00
	dw	vcsc_00, vcsc_00, vcsc_00, vcsc_00
	dw	vcsc_00, vcsc_00, vcsc_00, vcsc_00

	dw	vcsc_00, vcsc_00, vcsc_00, vcsc_00
	dw	vcsc_00, vcsc_95, vcsc_96, vcsc_97
	dw	vcsc_98, vcsc_99, vcsc_9a, vcsc_9b
	dw	vcsc_9c, vcsc_9d, vcsc_9e, vcsc_9f

	dw	vcsc_20, vcsc_a1, vcsc_a2, vcsc_a3
	dw	vcsc_a4, vcsc_a5, vcsc_a6, vcsc_a7
	dw	vcsc_a8, vcsc_a9, vcsc_aa, vcsc_ab
	dw	vcsc_ac, vcsc_ad, vcsc_ae, vcsc_af

	dw	vcsc_b0, vcsc_b1, vcsc_b2, vcsc_b3
	dw	vcsc_b4, vcsc_b5, vcsc_b6, vcsc_b7
	dw	vcsc_b8, vcsc_b9, vcsc_ba, vcsc_bb
	dw	vcsc_bc, vcsc_bd, vcsc_be, vcsc_bf

	dw	vcsc_c0, vcsc_c1, vcsc_c2, vcsc_c3
	dw	vcsc_c4, vcsc_c5, vcsc_c6, vcsc_c7
	dw	vcsc_c8, vcsc_c9, vcsc_ca, vcsc_cb
	dw	vcsc_cc, vcsc_cd, vcsc_ce, vcsc_cf

	dw	vcsc_d0, vcsc_d1, vcsc_d2, vcsc_d3
	dw	vcsc_d4, vcsc_d5, vcsc_d6, vcsc_d7
	dw	vcsc_d8, vcsc_d9, vcsc_da, vcsc_00
	dw	vcsc_00, vcsc_00, vcsc_00, vcsc_df

	dw	vcsc_e0, vcsc_e1, vcsc_e2, vcsc_e3
	dw	vcsc_e4, vcsc_e5, vcsc_e6, vcsc_e7
	dw	vcsc_e8, vcsc_e9, vcsc_ea, vcsc_eb
	dw	vcsc_ec, vcsc_ed, vcsc_ee, vcsc_ef

	dw	vcsc_f0, vcsc_f1, vcsc_f2, vcsc_f3
	dw	vcsc_f4, vcsc_f5, vcsc_f6, vcsc_f7
	dw	vcsc_f8, vcsc_f9, vcsc_fa, vcsc_fb
	dw	vcsc_fc, vcsc_fd, vcsc_fe, vcsc_ff

	dw	vcsc_100, vcsc_101, vcsc_102, vcsc_103
	dw	vcsc_104, vcsc_105, vcsc_106, vcsc_107
	dw	vcsc_108, vcsc_109, vcsc_10a, vcsc_10b
	dw	vcsc_10c, vcsc_10d, vcsc_10e, vcsc_10f

	dw	vcsc_110, vcsc_111, vcsc_112, vcsc_113
	dw	vcsc_114, vcsc_115, vcsc_116, vcsc_117
	dw	vcsc_118

;= $00 0
vcsc_00 label	byte
	db	NORMAL_FONT
	db	3,7
	db	11110000b	; ****. 3
	db	10010000b	; *..*. 4
	db	10010000b	; *..*. 5
	db	10010000b	; *..*. 6
	db	10010000b	; *..*. 7
	db	10010000b	; *..*. 8
	db	11110000b	; ****. 9
;= $01 1
vcsc_01 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01110000b	; .***.  3
	db	10001000b	; *...*  4
	db	11011000b	; **.**  5
	db	10001000b	; *...*  6
	db	11111000b	; *****  7
	db	10001000b	; *...*  8
	db	01110000b	; .***.  9
;= $02 2
vcsc_02 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01110000b	; .***.  3
	db	11111000b	; *****  4
	db	10101000b	; *.*.*  5
	db	11111000b	; *****  6
	db	10001000b	; *...*  7
	db	11111000b	; *****  8
	db	01110000b	; .***.  9
;= $03 3
vcsc_03 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01010000b	; .*.*.  3
	db	11011000b	; **.**  4
	db	11111000b	; *****  5
	db	11111000b	; *****  6
	db	01110000b	; .***.  7
	db	00100000b	; ..*..  8
	db	00100000b	; ..*..  9
;= $04 4
vcsc_04 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00100000b	; ..*..  3
	db	01110000b	; .***.  4
	db	01110000b	; .***.  5
	db	11111000b	; *****  6
	db	01110000b	; .***.  7
	db	01110000b	; .***.  8
	db	00100000b	; ..*..  9
;= $05 5
vcsc_05 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00100000b	; ..*..  3
	db	01110000b	; .***.  4
	db	00100000b	; ..*..  5
	db	10101000b	; *.*.*  6
	db	11111000b	; *****  7
	db	00100000b	; ..*..  8
	db	01110000b	; .***.  9
;= $06 6
vcsc_06 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00100000b	; ..*..  3
	db	01110000b	; .***.  4
	db	11111000b	; *****  5
	db	11111000b	; *****  6
	db	11111000b	; *****  7
	db	00100000b	; ..*..  8
	db	01110000b	; .***.  9
;= $07 7
vcsc_07 label	byte
	db	NORMAL_FONT
	db	4,4
	db	00100000b	; ..*..  4
	db	01110000b	; .***.  5
	db	01110000b	; .***.  6
	db	00100000b	; ..*..  7
;= $08 8
vcsc_08 label	byte
	db	NORMAL_FONT
	db	1,10
	db	11111000b	; *****  1
	db	11111000b	; *****  2
	db	11111000b	; *****  3
	db	11011000b	; **.**  4
	db	10001000b	; *...*  5
	db	10001000b	; *...*  6
	db	11011000b	; **.**  7
	db	11111000b	; *****  8
	db	11111000b	; *****  9
	db	11111000b	; *****  10
;= $09 9
vcsc_09 label	byte
	db	NORMAL_FONT
	db	4,6
	db	01110000b	; .***.  4
	db	11011000b	; **.**  5
	db	10001000b	; *...*  6
	db	10001000b	; *...*  7
	db	11011000b	; **.**  8
	db	01110000b	; .***.  9
;= $0a 10
vcsc_0a label	byte
	db	NORMAL_FONT
	db	1,10
	db	11111000b	; *****  1
	db	11111000b	; *****  2
	db	11111000b	; *****  3
	db	11011000b	; **.**  4
	db	10101000b	; *.*.*  5
	db	10101000b	; *.*.*  6
	db	11011000b	; **.**  7
	db	11111000b	; *****  8
	db	11111000b	; *****  9
	db	11111000b	; *****  10
;= $0b 11
vcsc_0b label	byte
	db	NORMAL_FONT
	db	3,7
	db	01111000b	; ..***  3
	db	00011000b	; ...**  4
	db	00101000b	; ..*.*  5
	db	01100000b	; .**..  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	01100000b	; .**..  9
;= $0c 12
vcsc_0c label	byte
	db	NORMAL_FONT
	db	3,7
	db	01110000b	; .***.  3
	db	10001000b	; *...*  4
	db	10001000b	; *...*  5
	db	01110000b	; .***.  6
	db	00100000b	; ..*..  7
	db	11111000b	; *****  8
	db	00100000b	; ..*..  9
;= $0d 13
vcsc_0d label	byte
	db	NORMAL_FONT
	db	3,7
	db	00111000b	; ..***  3
	db	00100000b	; ..*..  4
	db	00111000b	; ..***  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	01100000b	; .**..  8
	db	11100000b	; ***..  9
;= $0e 14
vcsc_0e label	byte
	db	NORMAL_FONT
	db	3,7
	db	01111000b	; .****  3
	db	01001000b	; .*..*  4
	db	01111000b	; .****  5
	db	01001000b	; .*..*  6
	db	01011000b	; .*.**  7
	db	11011000b	; **.**  8
	db	11010000b	; **.*.  9
;= $0f 15
vcsc_0f label	byte
	db	NORMAL_FONT
	db	3,7
	db	00100000b	; ..*..  3
	db	10101000b	; *.*.*  4
	db	01110000b	; .***.  5
	db	11011000b	; **.**  6
	db	01110000b	; .***.  7
	db	10101000b	; *.*.*  8
	db	00100000b	; ..*..  9
;= $10 16
vcsc_10 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01000000b	; .*...  3
	db	01100000b	; .**..  4
	db	01100000b	; .**..  5
	db	01110000b	; .***.  6
	db	01100000b	; .**..  7
	db	01100000b	; .**..  8
	db	01000000b	; .*...  9
;= $11 17
vcsc_11 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00010000b	; ...*.  3
	db	00110000b	; ..**.  4
	db	00110000b	; ..**.  5
	db	01110000b	; .***.  6
	db	00110000b	; ..**.  7
	db	00110000b	; ..**.  8
	db	00010000b	; ...*.  9
;= $12 18
vcsc_12 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00100000b	; ..*..  3
	db	01110000b	; .***.  4
	db	00100000b	; ..*..  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	01110000b	; .***.  8
	db	00100000b	; ..*..  9
;= $13 19
vcsc_13 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01010000b	; .*.*.  3
	db	01010000b	; .*.*.  4
	db	01010000b	; .*.*.  5
	db	01010000b	; .*.*.  6
	db	01010000b	; .*.*.  7
	db	00000000b	; .....  8
	db	01010000b	; .*.*.  9
;= $14 20
vcsc_14 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01111000b	; .****  3
	db	10101000b	; *.*.*  4
	db	10101000b	; *.*.*  5
	db	01101000b	; .**.*  6
	db	00101000b	; ..*.*  7
	db	00101000b	; ..*.*  8
	db	00101000b	; ..*.*  9
;= $15 21
vcsc_15 label	byte
	db	NORMAL_FONT
	db	1,10
	db	01100000b	; .**..  1
	db	10010000b	; *..*.  2
	db	01000000b	; .*...  3
	db	01100000b	; .**..  4
	db	10010000b	; *..*.  5
	db	10010000b	; *..*.  6
	db	01100000b	; .**..  7
	db	00100000b	; ..*..  8
	db	10010000b	; *..*.  9
	db	01100000b	; .**..  10
;= $16 22
vcsc_16 label	byte
	db	NORMAL_FONT
	db	7,3
	db	11110000b	; ****.  7
	db	11110000b	; ****.  8
	db	11110000b	; ****.  9
;= $17 23
vcsc_17 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00100000b	; ..*..  3
	db	01110000b	; .***.  4
	db	00100000b	; ..*..  5
	db	00100000b	; ..*..  6
	db	01110000b	; .***.  7
	db	00100000b	; ..*..  8
	db	11111000b	; *****  9
;= $18 24
vcsc_18 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00100000b	; ..*..  3
	db	01110000b	; .***.  4
	db	00100000b	; ..*..  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	00100000b	; ..*..  8
	db	00100000b	; ..*..  9
;= $19 25
vcsc_19 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00100000b	; ..*..  3
	db	00100000b	; ..*..  4
	db	00100000b	; ..*..  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	01110000b	; .***.  8
	db	00100000b	; ..*..  9
;= $1a 26
vcsc_1a label	byte
	db	NORMAL_FONT
	db	5,3
	db	00010000b	; ...*.  5
	db	11111000b	; *****  6
	db	00010000b	; ...*.  7
;= $1b 27
vcsc_1b label	byte
	db	NORMAL_FONT
	db	5,3
	db	01000000b	; .*...  5
	db	11111000b	; *****  6
	db	01000000b	; .*...  7
;= $1c 28
vcsc_1c label	byte
	db	NORMAL_FONT
	db	5,4
	db	01000000b	; .*...  5
	db	01000000b	; .*...  6
	db	01000000b	; .*...  7
	db	01111000b	; .****  8
;= $1d 29
vcsc_1d label	byte
	db	NORMAL_FONT
	db	5,3
	db	01010000b	; .*.*.  5
	db	11111000b	; *****  6
	db	01010000b	; .*.*.  7
;= $1e 30
vcsc_1e label	byte
	db	NORMAL_FONT
	db	3,7
	db	00100000b	; ..*..  3
	db	00100000b	; ..*..  4
	db	01110000b	; .***.  5
	db	01110000b	; .***.  6
	db	01110000b	; .***.  7
	db	11111000b	; *****  8
	db	11111000b	; *****  9
;= $1f 31
vcsc_1f label	byte
	db	NORMAL_FONT
	db	3,7
	db	11111000b	; *****  3
	db	11111000b	; *****  4
	db	01110000b	; .***.  5
	db	01110000b	; .***.  6
	db	01110000b	; .***.  7
	db	00100000b	; ..*..  8
	db	00100000b	; ..*..  9
;= $20 34
vcsc_20 label	byte
	db	NORMAL_FONT
	db	12,0
;= $21 33
vcsc_21 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00100000b	; ..*..  3
	db	00100000b	; ..*..  4
	db	00100000b	; ..*..  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	00000000b	; .....  8
	db	00100000b	; ..*..  9
;= $22 34
vcsc_22 label	byte
	db	NORMAL_FONT
	db	3,3
	db	01010000b	; .*.*.  3
	db	01010000b	; .*.*.  4
	db	01010000b	; .*.*.  5
;= $23 35
vcsc_23 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01010000b	; .*.*.  3
	db	11111000b	; *****  4
	db	01010000b	; .*.*.  5
	db	01010000b	; .*.*.  6
	db	01010000b	; .*.*.  7
	db	11111000b	; *****  8
	db	01010000b	; .*.*.  9
;= $24 36
vcsc_24 label	byte
	db	NORMAL_FONT
	db	2,9
	db	00100000b	; ..*..  2
	db	01110000b	; .***.  3
	db	10101000b	; *.*.*  4
	db	10100000b	; *.*..  5
	db	01110000b	; .***.  6
	db	00101000b	; ..*.*  7
	db	10101000b	; *.*.*  8
	db	01110000b	; .***.  9
	db	00100000b	; ..*.. 10
;= $25 37
vcsc_25 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01001000b	; .*..*  3
	db	10101000b	; *.*.*  4
	db	01010000b	; .*.*.  5
	db	00100000b	; ..*..  6
	db	01010000b	; .*.*.  7
	db	10101000b	; *.*.*  8
	db	10010000b	; *..*.  9
;= $26 38
vcsc_26 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00100000b	; ..*..  3
	db	01010000b	; .*.*.  4
	db	00100000b	; ..*..  5
	db	01001000b	; .*..*  6
	db	10110000b	; *.**.  7
	db	10010000b	; *..*.  8
	db	01101000b	; .**.*  9
;= $27 39
vcsc_27 label	byte
	db	NORMAL_FONT
	db	3,3
	db	01100000b	; .**..  3
	db	00100000b	; ..*..  4
	db	01000000b	; .*...  5
;= $28 40
vcsc_28 label	byte
	db	NORMAL_FONT
	db	2,9
	db	00010000b	; ...*.  2
	db	00100000b	; ..*..  3
	db	01000000b	; .*...  4
	db	01000000b	; .*...  5
	db	01000000b	; .*...  6
	db	01000000b	; .*...  7
	db	01000000b	; .*...  8
	db	00100000b	; ..*..  9
	db	00010000b	; ...*.  10
;= $29 41
vcsc_29 label	byte
	db	NORMAL_FONT
	db	2,9
	db	10000000b	; *....  2
	db	01000000b	; .*...  3
	db	00100000b	; ..*..  4
	db	00100000b	; ..*..  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	00100000b	; ..*..  8
	db	01000000b	; .*...  9
	db	10000000b	; *....  10
;= $2a 42
vcsc_2a label	byte
	db	NORMAL_FONT
	db	3,7
	db	00100000b	; ..*..  3
	db	10101000b	; *.*.*  4
	db	01110000b	; .***.  5
	db	11111000b	; *****  6
	db	01110000b	; .***.  7
	db	10101000b	; *.*.*  8
	db	00100000b	; ..*..  9
;= $2b 43
vcsc_2b label	byte
	db	NORMAL_FONT
	db	4,5
	db	00100000b	; ..*..  4
	db	00100000b	; ..*..  5
	db	11111000b	; *****  6
	db	00100000b	; ..*..  7
	db	00100000b	; ..*..  8
;= $2c 44
vcsc_2c label	byte
	db	NORMAL_FONT
	db	8,4
	db	01100000b	; .**..  8
	db	01100000b	; .**..  9
	db	00100000b	; ..*..  10
	db	01000000b	; .*...  11
;= $2d 45
vcsc_2d label	byte
	db	NORMAL_FONT
	db	6,1
	db	01110000b	; .***.  6
;= $2e 46
vcsc_2e label	byte
	db	NORMAL_FONT
	db	8,2
	db	01100000b	; .**..  8
	db	01100000b	; .**..  9
;= $2f 47
vcsc_2f label	byte
	db	NORMAL_FONT
	db	2,8
	db	00010000b	; ...*.  2
	db	00010000b	; ...*.  3
	db	00100000b	; ..*..  4
	db	00100000b	; ..*..  5
	db	01000000b	; .*...  6
	db	01000000b	; .*...  7
	db	10000000b	; *....  8
	db	10000000b	; *....  9
;= $30 48
vcsc_30 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01100000b	; .**..  3
	db	10010000b	; *..*.  4
	db	10110000b	; *.**.  5
	db	11010000b	; **.*.  6
	db	11010000b	; **.*.  7
	db	10010000b	; *..*.  8
	db	01100000b	; .**..  9
;= $31 49
vcsc_31 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00100000b	; ..*..  3
	db	01100000b	; .**..  4
	db	00100000b	; ..*..  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	00100000b	; ..*..  8
	db	01110000b	; .***.  9
;= $32 50
vcsc_32 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01100000b	; .**..  3
	db	10010000b	; *..*.  4
	db	00010000b	; ...*.  5
	db	00100000b	; ..*..  6
	db	01000000b	; .*...  7
	db	10000000b	; *....  8
	db	11110000b	; ****.  9
;= $33 51
vcsc_33 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01100000b	; .**..  3
	db	10010000b	; *..*.  4
	db	00010000b	; ...*.  5
	db	01100000b	; .**..  6
	db	00010000b	; ...*.  7
	db	10010000b	; *..*.  8
	db	01100000b	; .**..  9
;= $34 52
vcsc_34 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00010000b	; ...*.  3
	db	00110000b	; ..**.  4
	db	01010000b	; .*.*.  5
	db	10010000b	; *..*.  6
	db	11111000b	; *****  7
	db	00010000b	; ...*.  8
	db	00111000b	; ..***  9
;= $35 53
vcsc_35 label	byte
	db	NORMAL_FONT
	db	3,7
	db	11110000b	; ****.  3
	db	10000000b	; *....  4
	db	11100000b	; ***..  5
	db	00010000b	; ...*.  6
	db	00010000b	; ...*.  7
	db	10010000b	; *..*.  8
	db	01100000b	; .**..  9
;= $36 54
vcsc_36 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01110000b	; .***.  3
	db	10000000b	; *....  4
	db	11100000b	; ***..  5
	db	10010000b	; *..*.  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	01100000b	; .**..  9
;= $37 55
vcsc_37 label	byte
	db	NORMAL_FONT
	db	3,7
	db	11110000b	; ****.  3
	db	00010000b	; ...*.  4
	db	00100000b	; ..*..  5
	db	01000000b	; .*...  6
	db	01000000b	; .*...  7
	db	01000000b	; .*...  8
	db	01000000b	; .*...  9
;= $38 56
vcsc_38 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01100000b	; .**..  3
	db	10010000b	; *..*.  4
	db	10010000b	; *..*.  5
	db	01100000b	; .**..  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	01100000b	; .**..  9
;= $39 57
vcsc_39 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01100000b	; .**..  3
	db	10010000b	; *..*.  4
	db	10010000b	; *..*.  5
	db	10010000b	; *..*.  6
	db	01110000b	; .***.  7
	db	00010000b	; ...*.  8
	db	11100000b	; ***..  9
;= $3a 58
vcsc_3a label	byte
	db	NORMAL_FONT
	db	4,5
	db	01100000b	; .**..  4
	db	01100000b	; .**..  5
	db	00000000b	; .....  6
	db	01100000b	; .**..  7
	db	01100000b	; .**..  8
;= $3b 59
vcsc_3b label	byte
	db	NORMAL_FONT
	db	4,7
	db	01100000b	; .**..  4
	db	01100000b	; .**..  5
	db	00000000b	; .....  6
	db	01100000b	; .**..  7
	db	01100000b	; .**..  8
	db	00100000b	; ..*..  9
	db	01000000b	; .*...  10
;= $3c 60
vcsc_3c label	byte
	db	NORMAL_FONT
	db	3,7
	db	00010000b	; ...*.  3
	db	00100000b	; ..*..  4
	db	01000000b	; .*...  5
	db	10000000b	; *....  6
	db	01000000b	; .*...  7
	db	00100000b	; ..*..  8
	db	00010000b	; ...*.  9
;= $3d 61
vcsc_3d label	byte
	db	NORMAL_FONT
	db	5,3
	db	01110000b	; .***.  5
	db	00000000b	; .....  6
	db	01110000b	; .***.  7
;= $3e 62
vcsc_3e label	byte
	db	NORMAL_FONT
	db	3,7
	db	10000000b	; *....  3
	db	01000000b	; .*...  4
	db	00100000b	; ..*..  5
	db	00010000b	; ...*.  6
	db	00100000b	; ..*..  7
	db	01000000b	; .*...  8
	db	10000000b	; *....  9
;= $3f 63
vcsc_3f label	byte
	db	NORMAL_FONT
	db	3,7
	db	01100000b	; .**..  3
	db	10010000b	; *..*.  4
	db	10010000b	; *..*.  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	00000000b	; .....  8
	db	00100000b	; ..*..  9
;= $40 64
vcsc_40 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01100000b	; .**..  3
	db	10010000b	; *..*.  4
	db	11010000b	; **.*.  5
	db	11010000b	; **.*.  6
	db	10100000b	; ***..  7
	db	10000000b	; *....  8
	db	01100000b	; .**..  9
;= $41 65
vcsc_41 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01100000b	; .**..  3
	db	10010000b	; *..*.  4
	db	10010000b	; *..*.  5
	db	11110000b	; ****.  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	10010000b	; *..*.  9
;= $42 66
vcsc_42 label	byte
	db	NORMAL_FONT
	db	3,7
	db	11100000b	; ***..  3
	db	10010000b	; *..*.  4
	db	10010000b	; *..*.  5
	db	11100000b	; ***..  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	11100000b	; ***..  9
;= $43 67
vcsc_43 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01100000b	; .**..  3
	db	10010000b	; *..*.  4
	db	10000000b	; *....  5
	db	10000000b	; *....  6
	db	10000000b	; *....  7
	db	10010000b	; *..*.  8
	db	01100000b	; .**..  9
;= $44 68
vcsc_44 label	byte
	db	NORMAL_FONT
	db	3,7
	db	11000000b	; **...  3
	db	10100000b	; *.*..  4
	db	10010000b	; *..*.  5
	db	10010000b	; *..*.  6
	db	10010000b	; *..*.  7
	db	10100000b	; *.*..  8
	db	11000000b	; **...  9
;= $45 69
vcsc_45 label	byte
	db	NORMAL_FONT
	db	3,7
	db	11110000b	; ****.  3
	db	10000000b	; *....  4
	db	10000000b	; *....  5
	db	11100000b	; ***..  6
	db	10000000b	; *....  7
	db	10000000b	; *....  8
	db	11110000b	; ****.  9
;= $46 70
vcsc_46 label	byte
	db	NORMAL_FONT
	db	3,7
	db	11110000b	; ****.  3
	db	10000000b	; *....  4
	db	10000000b	; *....  5
	db	11100000b	; ***..  6
	db	10000000b	; *....  7
	db	10000000b	; *....  8
	db	10000000b	; *....  9
;= $47 71
vcsc_47 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01110000b	; .***.  3
	db	10000000b	; *....  4
	db	10000000b	; *....  5
	db	10110000b	; *.**.  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	01110000b	; .***.  9
;= $48 72
vcsc_48 label	byte
	db	NORMAL_FONT
	db	3,7
	db	10010000b	; *..*.  3
	db	10010000b	; *..*.  4
	db	10010000b	; *..*.  5
	db	11110000b	; ****.  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	10010000b	; *..*.  9
;= $49 73
vcsc_49 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01110000b	; .***.  3
	db	00100000b	; ..*..  4
	db	00100000b	; ..*..  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	00100000b	; ..*..  8
	db	01110000b	; .***.  9
;= $4a 74
vcsc_4a label	byte
	db	NORMAL_FONT
	db	3,7
	db	00010000b	; ...*.  3
	db	00010000b	; ...*.  4
	db	00010000b	; ...*.  5
	db	00010000b	; ...*.  6
	db	00010000b	; ...*.  7
	db	10010000b	; *..*.  8
	db	01100000b	; .**..  9
;= $4b 75
vcsc_4b label	byte
	db	NORMAL_FONT
	db	3,7
	db	10010000b	; *..*.  3
	db	10010000b	; *. *.  4
	db	10100000b	; * *..  5
	db	11000000b	; **...  6
	db	10100000b	; * *..  7
	db	10010000b	; *. *.  8
	db	10010000b	; *..*.  9
;= $4c 76
vcsc_4c label	byte
	db	NORMAL_FONT
	db	3,7
	db	10000000b	; *....  3
	db	10000000b	; *....  4
	db	10000000b	; *....  5
	db	10000000b	; *....  6
	db	10000000b	; *....  7
	db	10000000b	; *....  8
	db	11110000b	; ****.  9
;= $4d 77
vcsc_4d label	byte
	db	NORMAL_FONT
	db	3,7
	db	10001000b	; *...*  3
	db	11011000b	; **.**  4
	db	10101000b	; *.*.*  5
	db	10001000b	; *...*  6
	db	10001000b	; *...*  7
	db	10001000b	; *...*  8
	db	10001000b	; *...*  9
;= $4e 78
vcsc_4e label	byte
	db	NORMAL_FONT
	db	3,7
	db	10010000b	; *..*.  3
	db	11010000b	; **.*.  4
	db	11010000b	; **.*.  5
	db	10110000b	; *.**.  6
	db	10110000b	; *.**.  7
	db	10010000b	; *..*.  8
	db	10010000b	; *..*.  9
;= $4f 79
vcsc_4f label	byte
	db	NORMAL_FONT
	db	3,7
	db	01100000b	; .**..  3
	db	10010000b	; *..*.  4
	db	10010000b	; *..*.  5
	db	10010000b	; *..*.  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	01100000b	; .**..  9
;= $50 80
vcsc_50 label	byte
	db	NORMAL_FONT
	db	3,7
	db	11100000b	; ***..  3
	db	10010000b	; *..*.  4
	db	10010000b	; *..*.  5
	db	11100000b	; ***..  6
	db	10000000b	; *....  7
	db	10000000b	; *....  8
	db	10000000b	; *....  9
;= $51 81
vcsc_51 label	byte
	db	NORMAL_FONT
	db	3,8
	db	01100000b	; .**..  3
	db	10010000b	; *..*.  4
	db	10010000b	; *..*.  5
	db	10010000b	; *..*.  6
	db	10010000b	; *..*.  7
	db	11010000b	; **.*.  8
	db	01100000b	; .**..  9
	db	00010000b	; ...*.  10
;= $52 82
vcsc_52 label	byte
	db	NORMAL_FONT
	db	3,7
	db	11100000b	; ***..  3
	db	10010000b	; *..*.  4
	db	10010000b	; *..*.  5
	db	11100000b	; ***..  6
	db	10100000b	; *.*..  7
	db	10010000b	; *..*.  8
	db	10010000b	; *..*.  9
;= $53 83
vcsc_53 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01110000b	; .***.  3
	db	10000000b	; *....  4
	db	10000000b	; *....  5
	db	01100000b	; .**..  6
	db	00010000b	; ...*.  7
	db	00010000b	; ...*.  8
	db	11100000b	; ***..  9
;= $54 84
vcsc_54 label	byte
	db	NORMAL_FONT
	db	3,7
	db	11111000b	; *****  3
	db	00100000b	; ..*..  4
	db	00100000b	; ..*..  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	00100000b	; ..*..  8
	db	00100000b	; ..*..  9
;= $55 85
vcsc_55 label	byte
	db	NORMAL_FONT
	db	3,7
	db	10010000b	; *..*.  3
	db	10010000b	; *..*.  4
	db	10010000b	; *..*.  5
	db	10010000b	; *..*.  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	01100000b	; .**..  9
;= $56 86
vcsc_56 label	byte
	db	NORMAL_FONT
	db	3,7
	db	10010000b	; *..*.  3
	db	10010000b	; *..*.  4
	db	10010000b	; *..*.  5
	db	10010000b	; *..*.  6
	db	10010000b	; *..*.  7
	db	01100000b	; .**..  8
	db	01100000b	; .**..  9
;= $57 87
vcsc_57 label	byte
	db	NORMAL_FONT
	db	3,7
	db	10001000b	; *...*  3
	db	10001000b	; *...*  4
	db	10001000b	; *...*  5
	db	10001000b	; *...*  6
	db	10101000b	; *.*.*  7
	db	11011000b	; **.**  8
	db	10001000b	; *...*  9
;= $58 88
vcsc_58 label	byte
	db	NORMAL_FONT
	db	3,7
	db	10010000b	; *..*.  3
	db	10010000b	; *..*.  4
	db	10010000b	; *..*.  5
	db	01100000b	; .**..  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	10010000b	; *..*.  9
;= $59 89
vcsc_59 label	byte
	db	NORMAL_FONT
	db	3,7
	db	10001000b	; *...*  3
	db	10001000b	; *...*  4
	db	01010000b	; .*.*.  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	00100000b	; ..*..  8
	db	00100000b	; ..*..  9
;= $5a 90
vcsc_5a label	byte
	db	NORMAL_FONT
	db	3,7
	db	11110000b	; ****.  3
	db	00010000b	; ...*.  4
	db	00100000b	; ..*..  5
	db	01000000b	; .*...  6
	db	01000000b	; .*...  7
	db	10000000b	; *....  8
	db	11110000b	; ****.  9
;= $5b 91
vcsc_5b label	byte
	db	NORMAL_FONT
	db	3,7
	db	01110000b	; .***.  3
	db	01000000b	; .*...  4
	db	01000000b	; .*...  5
	db	01000000b	; .*...  6
	db	01000000b	; .*...  7
	db	01000000b	; .*...  8
	db	01110000b	; .***.  9
;= $5c 92
vcsc_5c label	byte
	db	NORMAL_FONT
	db	2,8
	db	10000000b	; *....  2
	db	10000000b	; *....  3
	db	01000000b	; .*...  4
	db	01000000b	; .*...  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	00010000b	; ...*.  8
	db	00010000b	; ...*.  9
;= $5d 93
vcsc_5d label	byte
	db	NORMAL_FONT
	db	3,7
	db	11100000b	; ***..  3
	db	00100000b	; ..*..  4
	db	00100000b	; ..*..  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	00100000b	; ..*..  8
	db	11100000b	; ***..  9
;= $5e 94
vcsc_5e label	byte
	db	NORMAL_FONT
	db	3,3
	db	00100000b	; ..*..  3
	db	01010000b	; .*.*.  4
	db	10001000b	; *...*  5
;= $5f 95
vcsc_5f label	byte
	db	NORMAL_FONT
	db	9,1
	db	11111000b	; *****  9
;= $60 96
vcsc_60 label	byte
	db	NORMAL_FONT
	db	3,3
	db	01000000b	; .*...  3
	db	01000000b	; .*...  4
	db	00100000b	; ..*..  5
;= $61 97
vcsc_61 label	byte
	db	NORMAL_FONT
	db	5,5
	db	01100000b	; .**..  5
	db	00010000b	; ...*.  6
	db	01110000b	; .***.  7
	db	10010000b	; *..*.  8
	db	01110000b	; .***.  9
;= $62 98
vcsc_62 label	byte
	db	NORMAL_FONT
	db	3,7
	db	10000000b	; *....  3
	db	10000000b	; *....  4
	db	11100000b	; ***..  5
	db	10010000b	; *..*.  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	11100000b	; ***..  9
;= $63 99
vcsc_63 label	byte
	db	NORMAL_FONT
	db	5,5
	db	01110000b	; .***.  5
	db	10000000b	; *....  6
	db	10000000b	; *....  7
	db	10000000b	; *....  8
	db	01110000b	; .***.  9
;= $64 100
vcsc_64 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00010000b	; ...*.  3
	db	00010000b	; ...*.  4
	db	01110000b	; .***.  5
	db	10010000b	; *..*.  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	01110000b	; .***.  9
;= $65 101
vcsc_65 label	byte
	db	NORMAL_FONT
	db	5,5
	db	01100000b	; .**..  5
	db	10010000b	; *..*.  6
	db	11110000b	; ****.  7
	db	10000000b	; *....  8
	db	01110000b	; .***.  9
;= $66 102
vcsc_66 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00110000b	; ..**.  3
	db	01000000b	; .*...  4
	db	11110000b	; ****.  5
	db	01000000b	; .*...  6
	db	01000000b	; .*...  7
	db	01000000b	; .*...  8
	db	01000000b	; .*...  9
;= $67 103
vcsc_67 label	byte
	db	NORMAL_FONT
	db	5,7
	db	01100000b	; .**..  5
	db	10010000b	; *..*.  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	01110000b	; .***.  9
	db	00010000b	; ...*.  10
	db	11100000b	; ***..  11
;= $68 104
vcsc_68 label	byte
	db	NORMAL_FONT
	db	3,7
	db	10000000b	; *....  3
	db	10000000b	; *....  4
	db	11100000b	; ***..  5
	db	10010000b	; *..*.  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	10010000b	; *..*.  9
;= $69 105
vcsc_69 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00100000b	; ..*..  3
	db	00000000b	; .....  4
	db	01100000b	; .**..  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	00100000b	; ..*..  8
	db	01110000b	; .***.  9
;= $6a 106
vcsc_6a label	byte
	db	NORMAL_FONT
	db	3,9
	db	00100000b	; ..*..  3
	db	00000000b	; .....  4
	db	01100000b	; .**..  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	00100000b	; ..*..  8
	db	00100000b	; ..*..  9
	db	00100000b	; ..*..  10
	db	11000000b	; **...  11
;= $6b 107
vcsc_6b label	byte
	db	NORMAL_FONT
	db	3,7
	db	10000000b	; *....  3
	db	10000000b	; *....  4
	db	10010000b	; *..*.  5
	db	10100000b	; *.*..  6
	db	11000000b	; **...  7
	db	10100000b	; *.*..  8
	db	10010000b	; *..*.  9
;= $6c 108
vcsc_6c label	byte
	db	NORMAL_FONT
	db	3,7
	db	01100000b	; .**..  3
	db	00100000b	; ..*..  4
	db	00100000b	; ..*..  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	00100000b	; ..*..  8
	db	01110000b	; .***.  9
;= $6d 109
vcsc_6d label	byte
	db	NORMAL_FONT
	db	5,5
	db	11010000b	; **.*.  5
	db	10101000b	; *.*.*  6
	db	10101000b	; *.*.*  7
	db	10101000b	; *.*.*  8
	db	10101000b	; *.*.*  9
;= $6e 110
vcsc_6e label	byte
	db	NORMAL_FONT
	db	5,5
	db	10100000b	; *.*..  5
	db	11010000b	; **.*.  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	10010000b	; *..*.  9
;= $6f 111
vcsc_6f label	byte
	db	NORMAL_FONT
	db	5,5
	db	01100000b	; .**..  5
	db	10010000b	; *..*.  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	01100000b	; .**..  9
;= $70 112
vcsc_70 label	byte
	db	NORMAL_FONT
	db	5,7
	db	11100000b	; ***..  5
	db	10010000b	; *..*.  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	11100000b	; ***..  9
	db	10000000b	; *....  10
	db	10000000b	; *....  11
;= $71 113
vcsc_71 label	byte
	db	NORMAL_FONT
	db	5,7
	db	01110000b	; .***.  5
	db	10010000b	; *..*.  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	01110000b	; .***.  9
	db	00010000b	; ...*.  10
	db	00010000b	; ...*.  11
;= $72 114
vcsc_72 label	byte
	db	NORMAL_FONT
	db	5,5
	db	01011000b	; .*.**  5
	db	01100000b	; .**..  6
	db	01000000b	; .*...  7
	db	01000000b	; .*...  8
	db	01000000b	; .*...  9
;= $73 115
vcsc_73 label	byte
	db	NORMAL_FONT
	db	5,5
	db	01110000b	; .***.  5
	db	10000000b	; *....  6
	db	01100000b	; .**..  7
	db	00010000b	; ...*.  8
	db	11100000b	; ***..  9
;= $74 116
vcsc_74 label	byte
	db	NORMAL_FONT
	db	3,7
	db	01000000b	; .*...  3
	db	01000000b	; .*...  4
	db	11110000b	; ****.  5
	db	01000000b	; .*...  6
	db	01000000b	; .*...  7
	db	01000000b	; .*...  8
	db	00110000b	; ..**.  9
;= $75 117
vcsc_75 label	byte
	db	NORMAL_FONT
	db	5,5
	db	10010000b	; *..*.  5
	db	10010000b	; *..*.  6
	db	10010000b	; *..*.  7
	db	10110000b	; *.**.  8
	db	01010000b	; .*.*.  9
;= $76 118
vcsc_76 label	byte
	db	NORMAL_FONT
	db	5,5
	db	10010000b	; *..*.  5
	db	10010000b	; *..*.  6
	db	10010000b	; *..*.  7
	db	01100000b	; .**..  8
	db	01100000b	; .**..  9
;= $77 119
vcsc_77 label	byte
	db	NORMAL_FONT
	db	5,5
	db	10101000b	; *.*.*  5
	db	10101000b	; *.*.*  6
	db	10101000b	; *.*.*  7
	db	10101000b	; *.*.*  8
	db	01010000b	; .*.*.  9
;= $78 120
vcsc_78 label	byte
	db	NORMAL_FONT
	db	5,5
	db	10010000b	; *..*.  5
	db	10010000b	; *..*.  6
	db	01100000b	; .**..  7
	db	10010000b	; *..*.  8
	db	10010000b	; *..*.  9
;= $79 121
vcsc_79 label	byte
	db	NORMAL_FONT
	db	5,7
	db	1001000b	; *..*.  5
	db	1001000b	; *..*.  6
	db	1001000b	; *..*.  7
	db	1001000b	; *..*.  8
	db	0111000b	; .***.  9
	db	0001000b	; ...*.  10
	db	1110000b	; ***..  11
;= $7a 122
vcsc_7a label	byte
	db	NORMAL_FONT
	db	5,5
	db	11110000b	; ****.  5
	db	00010000b	; .. *.  6
	db	00100000b	; . *..  7
	db	01000000b	; .*...  8
	db	11110000b	; ****.  9
;= $7b 123
vcsc_7b label	byte
	db	NORMAL_FONT
	db	3,7
	db	00110000b	; ..**.  3
	db	01000000b	; .*...  4
	db	01000000b	; .*...  5
	db	10000000b	; *....  6
	db	01000000b	; .*...  7
	db	01000000b	; .*...  8
	db	00110000b	; ..**.  9
;= $7c 124
vcsc_7c label	byte
	db	NORMAL_FONT
	db	2,9
	db	01000000b	; .*...  2
	db	01000000b	; .*...  3
	db	01000000b	; .*...  4
	db	01000000b	; .*...  5
	db	00000000b	; .....  6
	db	00000000b	; .....  7
	db	01000000b	; .*...  8
	db	01000000b	; .*...  9
	db	01000000b	; .*...  10
;= $7d 125
vcsc_7d label	byte
	db	NORMAL_FONT
	db	3,7
	db	11000000b	; **...  3
	db	00100000b	; ..*..  4
	db	00100000b	; ..*..  5
	db	00010000b	; ...*.  6
	db	00100000b	; ..*..  7
	db	00100000b	; ..*..  8
	db	11000000b	; **...  9
;= $7e 126
vcsc_7e label	byte
	db	NORMAL_FONT
	db	3,3
	db	01001000b	; .*..*  3
	db	10101000b	; *.*.*  4
	db	10010000b	; *..*.  5
;= $7f 127
vcsc_7f label	byte
	db	NORMAL_FONT
	db	5,5
	db	00100000b	; ..*..  5
	db	01010000b	; .*.*.  6
	db	10001000b	; *...*  7
	db	10001000b	; *...*  8
	db	11111000b	; *****  9
;= $95 149
vcsc_95 label	byte
	db	NORMAL_FONT
	db	0,12
	db	00100000b	; ..*.....  0
	db	00100000b	; ..*.....  1
	db	00100000b	; ..*.....  2
	db	00100000b	; ..*.....  3
	db	00100000b	; ..*.....  4
	db	00100000b	; ..*.....  5
	db	00100000b	; ..*.....  6
	db	00100000b	; ..*.....  7
	db	00100000b	; ..*.....  8
	db	00100000b	; ..*.....  9
	db	00100000b	; ..*.....  10
	db	00100000b	; ..*.....  11
;= $96 150 make font 8 dot width
vcsc_96 label	byte
	db	NORMAL_FONT
	db	6,1
	db	11111111b	; ********  6
;= $97 151 make font 8 dot width
vcsc_97 label	byte
	db	NORMAL_FONT
	db	0,12
	db	00100000b	; ..*.....  0
	db	00100000b	; ..*.....  1
	db	00100000b	; ..*.....  2
	db	00100000b	; ..*.....  3
	db	00100000b	; ..*.....  4
	db	00100000b	; ..*.....  5
	db	11111111b	; ********  6
	db	00100000b	; ..*.....  7
	db	00100000b	; ..*.....  8
	db	00100000b	; ..*.....  9
	db	00100000b	; ..*.....  10
	db	00100000b	; ..*.....  11
;= $98 152 make font 8 dot width
vcsc_98 label	byte
	db	NORMAL_FONT
	db	6,6
	db	00111111b	; ..******  6
	db	00100000b	; ..*.....  7
	db	00100000b	; ..*.....  8
	db	00100000b	; ..*.....  9
	db	00100000b	; ..*.....  10
	db	00100000b	; ..*.....  11
;= $99 153
vcsc_99 label	byte
	db	NORMAL_FONT
	db	6,6
	db	11100000b	; ***.....  6
	db	00100000b	; ..*.....  7
	db	00100000b	; ..*.....  8
	db	00100000b	; ..*.....  9
	db	00100000b	; ..*.....  10
	db	00100000b	; ..*.....  11
;= $9a 154 make font 8 dot width
vcsc_9a label	byte
	db	NORMAL_FONT
	db	0,7
	db	00100000b	; ..*.....  0
	db	00100000b	; ..*.....  1
	db	00100000b	; ..*.....  2
	db	00100000b	; ..*.....  3
	db	00100000b	; ..*.....  4
	db	00100000b	; ..*.....  5
	db	00111111b	; ..******  6
;= $9b 155
vcsc_9b label	byte
	db	NORMAL_FONT
	db	0,7
	db	00100000b	; ..*.....  0
	db	00100000b	; ..*.....  1
	db	00100000b	; ..*.....  2
	db	00100000b	; ..*.....  3
	db	00100000b	; ..*.....  4
	db	00100000b	; ..*.....  5
	db	11100000b	; ***.....  6
;= $9c 156 make font 8 dot width
vcsc_9c label	byte
	db	NORMAL_FONT
	db	0,12
	db	00100000b	; ..*.....  0
	db	00100000b	; ..*.....  1
	db	00100000b	; ..*.....  2
	db	00100000b	; ..*.....  3
	db	00100000b	; ..*.....  4
	db	00100000b	; ..*.....  5
	db	00111111b	; ..******  6
	db	00100000b	; ..*.....  7
	db	00100000b	; ..*.....  8
	db	00100000b	; ..*.....  9
	db	00100000b	; ..*.....  10
	db	00100000b	; ..*.....  11
;= $9d 157 make font 8 dot width
vcsc_9d label	byte
	db	NORMAL_FONT
	db	6,6
	db	11111111b	; ********  6
	db	00100000b	; ..*.....  7
	db	00100000b	; ..*.....  8
	db	00100000b	; ..*.....  9
	db	00100000b	; ..*.....  10
	db	00100000b	; ..*.....  11
;= $9e 158
vcsc_9e label	byte
	db	NORMAL_FONT
	db	0,12
	db	00100000b	; ..*.....  0
	db	00100000b	; ..*.....  1
	db	00100000b	; ..*.....  2
	db	00100000b	; ..*.....  3
	db	00100000b	; ..*.....  4
	db	00100000b	; ..*.....  5
	db	11100000b	; ***.....  6
	db	00100000b	; ..*.....  7
	db	00100000b	; ..*.....  8
	db	00100000b	; ..*.....  9
	db	00100000b	; ..*.....  10
	db	00100000b	; ..*.....  11
;= $9f 159 make font 8 dot width
vcsc_9f label	byte
	db	NORMAL_FONT
	db	0,7
	db	00100000b	; ..*.....  0
	db	00100000b	; ..*.....  1
	db	00100000b	; ..*.....  2
	db	00100000b	; ..*.....  3
	db	00100000b	; ..*.....  4
	db	00100000b	; ..*.....  5
	db	11111111b	; ********  6
;= $a1 161
vcsc_a1 label	byte
	db	NORMAL_FONT
	db	4,6
	db	01100000b	; .**..  4
	db	10010000b	; *..*.  5
	db	01010000b	; .*.*.  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	10010000b	; *..*.  9
;= $a2 162
vcsc_a2 label	byte
	db	NORMAL_FONT
	db	4,6
	db	11010000b	; **.*.  4
	db	01010000b	; .*.*.  5
	db	01010000b	; .*.*.  6
	db	01010000b	; .*.*.  7
	db	01010000b	; .*.*.  8
	db	11100000b	; ***..  9
;= $a3 163
vcsc_a3 label	byte
	db	NORMAL_FONT
	db	4,6
	db	10110000b	; *.**.  4
	db	01110000b	; .***.  5
	db	00110000b	; ..**.  6
	db	01010000b	; .*.*.  7
	db	01010000b	; .*.*.  8
	db	11100000b	; ***..  9
;= $a4 164
vcsc_a4 label	byte
	db	NORMAL_FONT
	db	4,6
	db	01100000b	; .**..  4
	db	10010000b	; *..*.  5
	db	10110000b	; *.**.  6
	db	11010000b	; **.*.  7
	db	11010000b	; **.*.  8
	db	01010000b	; .*.*.  9
;= $a5 165
vcsc_a5 label	byte
	db	NORMAL_FONT
	db	4,6
	db	01010000b	; .*.*.  4
	db	10110000b	; *.**.  5
	db	10110000b	; *.**.  6
	db	11010000b	; **.*.  7
	db	11110000b	; **.*.  8
	db	01010000b	; .*.*.  9
;= $a6 166
vcsc_a6 label	byte
	db	NORMAL_FONT
	db	4,6
	db	10110000b	; *.**.  4
	db	11010000b	; **.*.  5
	db	01010000b	; .*.*.  6
	db	11010000b	; **.*.  7
	db	10110000b	; *.**.  8
	db	01010000b	; .*.*.  9
;= $a7 167
vcsc_a7 label	byte
	db	NORMAL_FONT
	db	4,6
	db	00110000b	; ..**.  4
	db	00010000b	; ...*.  5
	db	00010000b	; ...*.  6
	db	10010000b	; *..*.  7
	db	01010000b	; .*.*.  8
	db	00100000b	; ..*..  9
;= $a8 168
vcsc_a8 label	byte
	db	NORMAL_FONT
	db	4,6
	db	01100000b	; .**..  4
	db	10010000b	; *..*.  5
	db	00010000b	; ...*.  6
	db	11010000b	; **.*.  7
	db	01010000b	; .*.*.  8
	db	00100000b	; ..*..  9
;= $a9 169
vcsc_a9 label	byte
	db	NORMAL_FONT
	db	4,6
	db	01100000b	; .**..  4
	db	10010000b	; *..*.  5
	db	00010000b	; ...*.  6
	db	11010000b	; **.*.  7
	db	01101000b	; .**.*  8
	db	01010000b	; .*.*.  9
;= $aa 170
vcsc_aa label	byte
	db	NORMAL_FONT
	db	3,7
	db	00010000b	; ...*.  3
	db	11010000b	; **.*.  4
	db	01100000b	; .**..  5
	db	01010000b	; .*.*.  6
	db	01010000b	; .*.*.  7
	db	01010000b	; .*.*.  8
	db	11100000b	; ***..  9
;= $ab 171
vcsc_ab label	byte
	db	NORMAL_FONT
	db	3,7
	db	00010000b	; ...*.  3
	db	10110000b	; *.**.  4
	db	01100000b	; .**..  5
	db	00110000b	; ..**.  6
	db	01010000b	; .*.*.  7
	db	01010000b	; .*.*.  8
	db	11100000b	; ***..  9
;= $ac 172
vcsc_ac label	byte
	db	NORMAL_FONT
	db	4,6
	db	01001000b	; .*..*  4
	db	10101000b	; *.*.*  5
	db	01101000b	; .**.*  6
	db	10101000b	; *.*.*  7
	db	10111000b	; *.***  8
	db	10101000b	; *.*.*  9
;= $ad 173
vcsc_ad label	byte
	db	NORMAL_FONT
	db	4,8
	db	01001000b	; .*..*  4
	db	10101000b	; *.*.*  5
	db	01101000b	; .**.*  6
	db	10101000b	; *.*.*  7
	db	10101000b	; *.*.*  8
	db	10111000b	; *.***  9
	db	00100000b	; ..*..  10
	db	00111000b	; ..***  11
;= $ae 174
vcsc_ae label	byte
	db	NORMAL_FONT
	db	4,8
	db	00100000b	; ..*..  4
	db	01010000b	; .*.*.  5
	db	00110000b	; ..**.  6
	db	01010000b	; .*.*.  7
	db	01010000b	; .*.*.  8
	db	11010000b	; **.*.  9
	db	00010000b	; ...*.  10
	db	11100000b	; ***..  11
;= $af 175
vcsc_af label	byte
	db	NORMAL_FONT
	db	4,8
	db	00100000b	; ..*..  4
	db	01010000b	; .*.*.  5
	db	00110000b	; ..**.  6
	db	01010000b	; .*.*.  7
	db	01010000b	; .*.*.  8
	db	11010000b	; **.*.  9
	db	01010000b	; .*.*.  10
	db	10100000b	; *.*..  11
;= $b0 176
vcsc_b0 label	byte
	db	NORMAL_FONT
	db	3,9
	db	00010000b	; ...*.  3
	db	01010000b	; .*.*.  4
	db	11100000b	; ***..  5
	db	00010000b	; ...*.  6
	db	11010000b	; **.*.  7
	db	01010000b	; .*.*.  8
	db	00100000b	; ..*..  9
	db	01010000b	; .*.*.  10
	db	10100000b	; *.*..  11
;= $b1 177
vcsc_b1 label	byte
	db	NORMAL_FONT
	db	4,6
	db	10110000b	; *.**.  4
	db	11101000b	; ***.*  5
	db	00101000b	; ..*.*  6
	db	01001000b	; .*..*  7
	db	01001000b	; .*..*  8
	db	01001000b	; .*..*  9
;= $b2 178
vcsc_b2 label	byte
	db	NORMAL_FONT
	db	4,6
	db	11101000b	; ***.*  4
	db	10101000b	; *.*.*  5
	db	10101000b	; *.*.*  6
	db	11101000b	; ***.*  7
	db	10111000b	; *.***  8
	db	10101000b	; *.*.*  9
;= $b3 179
vcsc_b3 label	byte
	db	NORMAL_FONT
	db	4,6
	db	01001000b	; .*..*  4
	db	10101000b	; *.*.*  5
	db	01101000b	; .**.*  6
	db	10101000b	; *.*.*  7
	db	10110000b	; *.**.  8
	db	10101000b	; *.*.*  9
;= $b4 180
vcsc_b4 label	byte
	db	NORMAL_FONT
	db	4,6
	db	01100000b	; .**..  4
	db	10010000b	; *..*.  5
	db	11110000b	; ****.  6
	db	10110000b	; *.**.  7
	db	10110000b	; *.**.  8
	db	01010000b	; .*.*.  9
;= $b5 181
vcsc_b5 label	byte
	db	NORMAL_FONT
	db	4,6
	db	01010000b	; .*.*.  4
	db	10110000b	; *.**.  5
	db	11110000b	; ****.  6
	db	10110000b	; *.**.  7
	db	10110000b	; *.**.  8
	db	01010000b	; .*.*.  9
;= $b6 182
vcsc_b6 label	byte
	db	NORMAL_FONT
	db	4,6
	db	01100000b	; .**..  4
	db	10010000b	; *..*.  5
	db	01010000b	; .*.*.  6
	db	11010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	11010000b	; **.*.  9
;= $b7 183
vcsc_b7 label	byte
	db	NORMAL_FONT
	db	4,6
	db	11010000b	; **.*.  4
	db	01101000b	; .**.*  5
	db	01001000b	; .*..*  6
	db	01001000b	; .*..*  7
	db	01001000b	; .*..*  8
	db	01001000b	; .*..*  9
;= $b8 184
vcsc_b8 label	byte
	db	NORMAL_FONT
	db	4,6
	db	01110000b	; .***.  4
	db	11100000b	; ***..  5
	db	01010000b	; .*.*.  6
	db	01010000b	; .*.*.  7
	db	01010000b	; .*.*.  8
	db	11100000b	; ***..  9
;= $b9 185
vcsc_b9 label	byte
	db	NORMAL_FONT
	db	4,6
	db	11010000b	; **.*.  4
	db	01010000b	; .*.*.  5
	db	01010000b	; .*.*.  6
	db	01110000b	; .***.  7
	db	01101000b	; .**.*  8
	db	01010000b	; .*.*.  9
;= $ba 186
vcsc_ba label	byte
	db	NORMAL_FONT
	db	4,6
	db	11001000b	; **..*  4
	db	01001000b	; .*..*  5
	db	01001000b	; .*..*  6
	db	01001000b	; .*..*  7
	db	01001000b	; .*..*  8
	db	11110000b	; ****.  9
;= $bb 187
vcsc_bb label	byte
	db	NORMAL_FONT
	db	3,7
	db	00001000b	; ....*  3
	db	11001000b	; **..*  4
	db	01001000b	; .*..*  5
	db	01001000b	; .*..*  6
	db	01001000b	; .*..*  7
	db	01001000b	; .*..*  8
	db	11110000b	; ****.  9
;= $bc 188
vcsc_bc label	byte
	db	NORMAL_FONT
	db	4,6
	db	11010000b	; **.*.  4
	db	10010000b	; *..*.  5
	db	10010000b	; *..*.  6
	db	10110000b	; *.**.  7
	db	10110000b	; *.**.  8
	db	01010000b	; .*.*.  9
;= $bd 189
vcsc_bd label	byte
	db	NORMAL_FONT
	db	3,7
	db	00010000b	; ...*.  3
	db	11010000b	; **.*.  4
	db	10010000b	; *..*.  5
	db	10010000b	; *..*.  6
	db	10110000b	; *.**.  7
	db	10110000b	; *.**.  8
	db	01010000b	; .*.*.  9
;= $be 190
vcsc_be label	byte
	db	NORMAL_FONT
	db	4,6
	db	11010000b	; **.*.  4
	db	01010000b	; .*.*.  5
	db	10110000b	; *.**.  6
	db	10110000b	; *.**.  7
	db	11010000b	; **.*.  8
	db	10010000b	; *..*.  9
;= $bf 191
vcsc_bf label	byte
	db	NORMAL_FONT
	db	3,7
	db	00010000b	; ...*.  3
	db	11010000b	; **.*.  4
	db	01010000b	; .*.*.  5
	db	10110000b	; *.**.  6
	db	10110000b	; *.**.  7
	db	11010000b	; **.*.  8
	db	10010000b	; *..*.  9
;= $c0 192
vcsc_c0 label	byte
	db	NORMAL_FONT
	db	4,6
	db	00100000b	; ..*..  4
	db	01010000b	; .*.*.  5
	db	00110000b	; ..**.  6
	db	01010000b	; .*.*.  7
	db	01010000b	; .*.*.  8
	db	11010000b	; **.*.  9
;= $c1 193
vcsc_c1 label	byte
	db	NORMAL_FONT
	db	4,6
	db	11010000b	; **.*.  4
	db	01010000b	; .*.*.  5
	db	01010000b	; .*.*.  6
	db	01010000b	; .*.*.  7
	db	10110000b	; *.**.  8
	db	01010000b	; .*.*.  9
;= $c2 194
vcsc_c2 label	byte
	db	NORMAL_FONT
	db	4,6
	db	11010000b	; **.*.  4
	db	10010000b	; *..*.  5
	db	01010000b	; .*.*.  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	11100000b	; ***..  9
;= $c3 195
vcsc_c3 label	byte
	db	NORMAL_FONT
	db	4,6
	db	01010000b	; .*.*.  4
	db	10100000b	; *.*..  5
	db	11000000b	; **...  6
	db	00100000b	; ..*..  7
	db	01100000b	; .**..  8
	db	01100000b	; .**..  9
;= $c4 196
vcsc_c4 label	byte
	db	NORMAL_FONT
	db	4,8
	db	01100000b	; .**..  4
	db	10010000b	; *..*.  5
	db	01010000b	; .*.*.  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	11010000b	; **.*.  9
	db	00010000b	; ...*.  10
	db	00010000b	; ...*.  11
;= $c5 197
vcsc_c5 label	byte
	db	NORMAL_FONT
	db	4,6
	db	11100000b	; ***..  4
	db	00010000b	; ...*.  5
	db	01010000b	; .*.*.  6
	db	10010000b	; *..*.  7
	db	10010000b	; *..*.  8
	db	11010000b	; **.*.  9
;= $c6 198
vcsc_c6 label	byte
	db	NORMAL_FONT
	db	4,8
	db	00100000b	; ..*..  4
	db	01010000b	; .*.*.  5
	db	00110000b	; ..**.  6
	db	01010000b	; .*.*.  7
	db	01010000b	; .*.*.  8
	db	11010000b	; **.*.  9
	db	00010000b	; ...*.  10
	db	00010000b	; ...*.  11
;= $c7 199
vcsc_c7 label	byte
	db	NORMAL_FONT
	db	4,6
	db	01000000b	; .*...  4
	db	10100000b	; *.*..  5
	db	10100000b	; *.*..  6
	db	00100000b	; ..*..  7
	db	01100000b	; .**..  8
	db	01100000b	; .**..  9
;= $c8 200
vcsc_c8 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00010000b	; ...*.  3
	db	01100000b	; .**..  4
	db	10010000b	; *..*.  5
	db	10110000b	; *.**.  6
	db	11010000b	; **.*.  7
	db	11010000b	; **.*.  8
	db	01010000b	; .*.*.  9
;= $c9 201
vcsc_c9 label	byte
	db	NORMAL_FONT
	db	4,6
	db	11001000b	; **..*  4
	db	01101000b	; .**.*  5
	db	01111000b	; .****  6
	db	01001000b	; .*..*  7
	db	01001000b	; .*..*  8
	db	11110000b	; ****.  9
;= $ca 202
vcsc_ca label	byte
	db	NORMAL_FONT
	db	3,7
	db	00010000b	; ...*.  3
	db	11110000b	; ****.  4
	db	00010000b	; ...*.  5
	db	01010000b	; .*.*.  6
	db	10110000b	; *.**.  7
	db	10010000b	; *..*.  8
	db	11010000b	; **.*.  9
;= $cb 203
vcsc_cb label	byte
	db	NORMAL_FONT
	db	4,6
	db	11010000b	; **.*.  4
	db	01101000b	; .**.*  5
	db	01010000b	; .*.*.  6
	db	01101000b	; .**.*  7
	db	01001000b	; .*..*  8
	db	01001000b	; .*..*  9
;= $cc 204
vcsc_cc label	byte
	db	NORMAL_FONT
	db	3,7
	db	00110000b	; ..***  3
	db	11010000b	; **.*.  4
	db	01010000b	; .*.*.  5
	db	10010000b	; *..*.  6
	db	10110000b	; *.**.  7
	db	11010000b	; **.*.  8
	db	10010000b	; *..*.  9
;= $cd 205
vcsc_cd label	byte
	db	NORMAL_FONT
	db	4,6
	db	01100000b	; .**..  4
	db	10010000b	; *..*.  5
	db	00010000b	; ...*.  6
	db	11010000b	; **.*.  7
	db	10010000b	; *..*.  8
	db	01100000b	; .**..  9
;= $ce 206
vcsc_ce label	byte
	db	NORMAL_FONT
	db	3,7
	db	00010000b	; ...*.  3
	db	01010000b	; .*.*.  4
	db	10100000b	; *.*..  5
	db	11010000b	; **.*.  6
	db	00010000b	; ...*.  7
	db	11010000b	; **.*.  8
	db	01100000b	; .**..  9
;= $cf 207
vcsc_cf label	byte
	db	NORMAL_FONT
	db	4,6
	db	01010000b	; .*.*.  4
	db	10010000b	; *..*.  5
	db	01110000b	; .***.  6
	db	00010000b	; ...*.  7
	db	00010000b	; ...*.  8
	db	00010000b	; ...*.  9
;= $d0 208
vcsc_d0 label	byte
	db	NORMAL_FONT
	db	4,6
	db	00001000b	; ....*  4
	db	11010000b	; **.*.  5
	db	01100000b	; .**..  6
	db	00001000b	; ....*  7
	db	11010000b	; **.*.  8
	db	01100000b	; .**..  9
;= $d1 209
vcsc_d1 label	byte
	db	NORMAL_FONT+OR_MODE
	db	2,2
	db	00010000b	; ...*.  2
	db	01100000b	; .**..  3
;= $d2 210
vcsc_d2 label	byte
	db	NORMAL_FONT
	db	4,6
	db	01000000b	; .*...  4
	db	10100000b	; *.*..  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	00100000b	; ..*..  8
	db	00100000b	; ..*..  9
;= $d3 211
vcsc_d3 label	byte
	db	NORMAL_FONT
	db	4,6
	db	11000000b	; **...  4
	db	00100000b	; ..*..  5
	db	01010000b	; .*.*.  6
	db	00010000b	; ...*.  7
	db	00010000b	; ...*.  8
	db	00010000b	; ...*.  9
;= $d4 212
vcsc_d4 label	byte
	db	NORMAL_FONT+OR_MODE
	db	2,2
	db	01100000b	; .**..  2
	db	11110000b	; ****.  3
;= $d5 213
vcsc_d5 label	byte
	db	NORMAL_FONT+OR_MODE
	db	2,2
	db	00010000b	; ...*.  2
	db	11110000b	; ****.  3
;= $d6 214
vcsc_d6 label	byte
	db	NORMAL_FONT+OR_MODE
	db	2,2
	db	00110000b	; ..**.  2
	db	11110000b	; ****.  3
;= $d7 215
vcsc_d7 label	byte
	db	NORMAL_FONT+OR_MODE
	db	2,2
	db	01010000b	; .*.*.  2
	db	11110000b	; ****.  3
;= $d8 216
vcsc_d8 label	byte
	db	NORMAL_FONT+OR_MODE
	db	10,2
	db	01100000b	; .**..  10
	db	00100000b	; ..*..  11
;= $d9 217
vcsc_d9 label	byte
	db	NORMAL_FONT+OR_MODE
	db	10,2
	db	11010000b	; **.*.  10
	db	01110000b	; .***.  11
;= $da 218
vcsc_da label	byte
	db	NORMAL_FONT+OR_MODE
	db	10,2
	db	01100000b	; .**..  10
	db	01100000b	; .**..  11
;= $df 223
vcsc_df label	byte
	db	NORMAL_FONT
	db	3,8
	db	01000000b	; .*...  3
	db	11100000b	; ***..  4
	db	11010000b	; **.*.  5
	db	11100000b	; ***..  6
	db	11010000b	; **.*.  7
	db	11010000b	; **.*.  8
	db	11100000b	; ***..  9
	db	01000000b	; .*...  10
;= $e0 224
vcsc_e0 label	byte
	db	NORMAL_FONT
	db	4,6
	db	01000000b	; .*...  4
	db	01000000b	; .*...  5
	db	01000000b	; .*...  6
	db	01000000b	; .*...  7
	db	01100000b	; .**..  8
	db	01100000b	; .**..  9
;= $e1 225
vcsc_e1 label	byte
	db	NORMAL_FONT
	db	4,6
	db	10100000b	; *.*..  4
	db	10100000b	; *.*..  5
	db	10100000b	; *.*..  6
	db	10110000b	; *.*..  7
	db	10110000b	; *.*..  8
	db	11111000b	; ****.  9
;= $e2 226
vcsc_e2 label	byte
	db	NORMAL_FONT
	db	0,10
	db	01010000b	; .*.*.  0
	db	10100000b	; *.*..  1
	db	11000000b	; **...  2
	db	00100000b	; ..*..  3
	db	00100000b	; ..*..  4
	db	00100000b	; ..*..  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	00110000b	; ..**.  8
	db	00110000b	; ..**.  9
;= $e3 227
vcsc_e3 label	byte
	db	NORMAL_FONT
	db	0,10
	db	01000000b	; .*...  0
	db	10100000b	; *.*..  1
	db	10100000b	; *.*..  2
	db	10100000b	; *.*..  3
	db	01100000b	; .**..  4
	db	00100000b	; ..*..  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	00110000b	; ..**.  8
	db	00110000b	; ..**.  9
;= $e4 228
vcsc_e4 label	byte
	db	NORMAL_FONT
	db	0,10
	db	10100000b	; *.*..  0
	db	10100000b	; *.*..  1
	db	01100000b	; .**..  2
	db	00100000b	; ..*..  3
	db	00100000b	; ..*..  4
	db	00100000b	; ..*..  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	00110000b	; ..**.  8
	db	00110000b	; ..**.  9
;= $e5 229
vcsc_e5 label	byte
	db	NORMAL_FONT
	db	4,8
	db	01000000b	; .*...  4
	db	10100000b	; *.*..  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	00100000b	; ..*..  8
	db	00100000b	; ..*..  9
	db	00100000b	; ..*..  10
	db	00100000b	; ..*..  11
;= $e6 230
vcsc_e6 label	byte
	db	NORMAL_FONT
	db	4,8
	db	10100000b	; *.*..  4
	db	11010000b	; **.*.  5
	db	10010000b	; *..*.  6
	db	01010000b	; .*.*.  7
	db	00010000b	; ...*.  8
	db	00010000b	; ...*.  9
	db	00010000b	; ...*.  10
	db	00010000b	; ...*.  11
;= $e7 231
vcsc_e7 label	byte
	db	NORMAL_FONT+OR_MODE
	db	1,3
	db	00110000b	; ..**.  1
	db	11000000b	; **...  2
	db	10110000b	; *.**.  3
;= $e8 232
vcsc_e8 label	byte
	db	NORMAL_FONT+OR_MODE
	db	2,2
	db	00100000b	; ..*..  2
	db	00100000b	; ..*..  3
;= $e9 233
vcsc_e9 label	byte
	db	NORMAL_FONT+OR_MODE
	db	2,2
	db	11011000b	; **.**  2
	db	01100000b	; .**..  3
;= $ea 234
vcsc_ea label	byte
	db	NORMAL_FONT+OR_MODE
	db	2,2
	db	01011000b	; .*.**  2
	db	10100000b	; * *..  3
;= $eb 235
vcsc_eb label	byte
	db	NORMAL_FONT+OR_MODE
	db	2,2
	db	01110000b	; .***.  2
	db	00100000b	; ..*..  3
;= $ec 236
vcsc_ec label	byte
	db	NORMAL_FONT+OR_MODE
	db	1,3
	db	00010000b	; ...*.  1
	db	01100000b	; .**..  2
	db	01000000b	; .*...  3
;= $ed 237
vcsc_ed label	byte
	db	NORMAL_FONT+OR_MODE
	db	2,2
	db	01100000b	; .**..  2
	db	01100000b	; .**..  3
;= $ee 238
vcsc_ee label	byte
	db	NORMAL_FONT
	db	4,6
	db	00010000b	; ...*.  4
	db	00101000b	; ..*.*  5
	db	11100000b	; ***..  6
	db	10000000b	; *....  7
	db	00010000b	; *..*.  8
	db	01100000b	; .**..  9
;= $ef 239
vcsc_ef label	byte
	db	NORMAL_FONT
	db	4,6
	db	01110000b	; .***.  4
	db	10001000b	; *...*  5
	db	10101000b	; *.*.*  6
	db	10101000b	; *.*.*  7
	db	10001000b	; *...*  8
	db	01110000b	; .***.  9
;= $f0 240
vcsc_f0 label	byte
	db	NORMAL_FONT
	db	4,6
	db	01010000b	; .***.  4
	db	10001000b	; *...*  5
	db	10001000b	; *...*  6
	db	10001000b	; *...*  7
	db	10001000b	; *...*  8
	db	01010000b	; .***.  9
;= $f1 241
vcsc_f1 label	byte
	db	NORMAL_FONT
	db	4,6
	db	01010000b	; .***.  4
	db	10001000b	; *...*  5
	db	10001000b	; *...*  6
	db	11001000b	; **..*  7
	db	00010000b	; ...*.  8
	db	00110000b	; .**..  9
;= $f2 242
vcsc_f2 label	byte
	db	NORMAL_FONT
	db	3,7
	db	10000000b	; *....  3
	db	11010000b	; **.*.  4
	db	11101000b	; ***.*  5
	db	10101000b	; *.*.*  6
	db	10001000b	; *...*  7
	db	10001000b	; *...*  8
	db	01110000b	; .***.  9
;= $f3 243
vcsc_f3 label	byte
	db	NORMAL_FONT
	db	3,6
	db	01010000b	; .*.*.  4
	db	10101000b	; *.*.*  5
	db	10101000b	; *.*.*  6
	db	10001000b	; *...*  7
	db	11001000b	; **..*  8
	db	01001000b	; .*..*  9
;= $f4 244
vcsc_f4 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00001000b	; ....*  3
	db	00110000b	; ..**.  4
	db	01000000b	; .*...  5
	db	10010000b	; *..*.  6
	db	10100000b	; *.*..  7
	db	01011000b	; .*.*.  8
	db	00111000b	; ..***  9
;= $f5 245
vcsc_f5 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00101000b	; ..*.*  3
	db	01110000b	; .***.  4
	db	01000000b	; .*...  5
	db	10010000b	; *..*.  6
	db	10100000b	; *.*..  7
	db	01010000b	; .*.*.  8
	db	01111000b	; .****  9
;= $f6 246
vcsc_f6 label	byte
	db	NORMAL_FONT
	db	3,7
	db	10000000b	; *....  3
	db	11100000b	; ***..  4
	db	10010000b	; *..*.  5
	db	00001000b	; ....*  6
	db	01001000b	; .*..*  7
	db	10010000b	; *..*.  8
	db	01100000b	; .**..  9
;= $f7 247
vcsc_f7 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00001000b	; ....*  3
	db	01011000b	; .*.**  4
	db	10101000b	; *.*.*  5
	db	10001000b	; *...*  6
	db	10001000b	; *...*  7
	db	10001000b	; *...*  8
	db	01010000b	; .*.*.  9
;= $f8 248
vcsc_f8 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00001000b	; ....*  3
	db	00110000b	; ..**.  4
	db	10000000b	; *....  5
	db	10000000b	; *....  6
	db	10101000b	; *.*.*  7
	db	10101000b	; *.*.*  8
	db	01010000b	; .*.*.  9
;= $f9 249
vcsc_f9 label	byte
	db	NORMAL_FONT
	db	3,7
	db	00011000b	; ...**  3
	db	11100000b	; ***..  4
	db	10100000b	; *.*..  5
	db	10100000b	; *.*..  6
	db	10010000b	; *..*.  7
	db	11010000b	; **.*.  8
	db	01001000b	; .*..*  9
;= $fa 250
vcsc_fa label	byte
	db	NORMAL_FONT
	db	4,6
	db	01010000b	; .*.*.  4
	db	10101000b	; *.*.*  5
	db	10101000b	; *.*.*  6
	db	01101000b	; .**.*  7
	db	00101000b	; ..*.*  8
	db	11010000b	; **.*.  9
;= $fb 251
vcsc_fb label	byte
	db	NORMAL_FONT
	db	4,6
	db	01000000b	; .*...  4
	db	10100000b	; *.*..  5
	db	10110000b	; *.**.  6
	db	10011000b	; *..**  7
	db	10100000b	; *.*..  8
	db	01000000b	; .*...  9
;= $fc 252
vcsc_fc label	byte
	db	NORMAL_FONT
	db	5,3
	db	01000000b	; .*...  5
	db	11111000b	; *****  6
	db	01000000b	; .*...  7
;= $fd 253
vcsc_fd label	byte
	db	NORMAL_FONT
	db	4,6
	db	00100000b	; ..*..  4
	db	01110000b	; .***.  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	00100000b	; ..*..  8
	db	00100000b	; ..*..  9
;= $fe 254
vcsc_fe label	byte
	db	NORMAL_FONT
	db	5,3
	db	00010000b	; ...*.  5
	db	11111000b	; *****  60
	db	00010000b	; ...*.  7
;= $ff 255
vcsc_ff label	byte
	db	NORMAL_FONT
	db	4,6
	db	00100000b	; ..*..  4
	db	00100000b	; ..*..  5
	db	00100000b	; ..*..  6
	db	00100000b	; ..*..  7
	db	01110000b	; .***.  8
	db	00100000b	; ..*..  9
;= $100
vcsc_100	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	00100000b	; ..*..  0
	db	00100000b	; ..*..  1
;	db	00010000b	; ...*.  2
;	db	01100000b	; .**..  3
;= $101
vcsc_101	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	11011000b	; **.**  0
	db	01100000b	; .**..  1
;	db	00010000b	; ...*.  2
;	db	01100000b	; .**..  3
;= $102 130
vcsc_102	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	01011000b	; .*.**  0
	db	10100000b	; * *..  1
;	db	00010000b	; ...*.  2
;	db	01100000b	; .**..  3
;= $103 131
vcsc_103	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	01110000b	; .***.  0
	db	00100000b	; ..*..  1
;	db	00010000b	; ...*.  2
;	db	01100000b	; .**..  3
;= $104 132
vcsc_104	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	00010000b	; ...*.  0
	db	00000000b	; .....  1
;	db	00010000b	; ...*.  2
;	db	11110000b	; ****.  3
;= $105 133
vcsc_105	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	11011000b	; **.**  0
	db	01100000b	; .**..  1
;	db	00010000b	; ...*.  2
;	db	11110000b	; ****.  3
;= $106 134
vcsc_106	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	01011000b	; .*.**  0
	db	10100000b	; * *..  1
;	db	00010000b	; ...*.  2
;	db	11110000b	; ****.  3
;= $107 135
vcsc_107	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	01110000b	; .***.  1
	db	00100000b	; ..*..  2
;	db	00010000b	; ...*.  3
;	db	11110000b	; ****.  5
;= $108 136
vcsc_108	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	00100000b	; ..*..  0
	db	00000000b	; .....  1
;	db	00110000b	; ..**.  2
;	db	11110000b	; ****.  3
;= $109 137
vcsc_109	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	11011000b	; **.**  0
	db	01100000b	; .**..  1
;	db	00110000b	; ..**.  2
;	db	11110000b	; ****.  3
;= $10a 138
vcsc_10a	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	01011000b	; .*.**  0
	db	10100000b	; * *..  1
;	db	00110000b	; ..**.  2
;	db	11110000b	; ****.  3
;= $10b 139
vcsc_10b	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	01110000b	; .***.  1
	db	00100000b	; ..*..  2
;	db	00110000b	; ..**.  2
;	db	11110000b	; ****.  3
;= $10c 140
vcsc_10c	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	00100000b	; ..*..  0
	db	00100000b	; ..*..  1
;	db	01010000b	; .*.*.  2
;	db	11110000b	; ****.  3
;= $10d 141
vcsc_10d	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	11011000b	; **.**  0
	db	01100000b	; .**..  1
;	db	01010000b	; .*.*.  2
;	db	11110000b	; ****.  3
;= $10e 142
vcsc_10e	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	01011000b	; .*.**  0
	db	10100000b	; * *..  1
;	db	01010000b	; .*.*.  2
;	db	11110000b	; ****.  3
;= $10f 143
vcsc_10f	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	01110000b	; .***.  0
	db	00100000b	; ..*..  1
;	db	01010000b	; .*.*.  2
;	db	11110000b	; ****.  3
;= $110 144
vcsc_110	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	00100000b	; ..*..  0
	db	00000000b	; .....  1
;	db	01100000b	; .**..  2
;	db	11110000b	; ****.  3
;= $111 145
vcsc_111	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	11011000b	; **.**  0
	db	01100000b	; .**..  1
;	db	01100000b	; .**..  2
;	db	11110000b	; ****.  3
;= $112 146
vcsc_112	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	01011000b	; .*.**  0
	db	10100000b	; * *..  1
;	db	01100000b	; .**..  2
;	db	11110000b	; ****.  3
;= $113 147
vcsc_113	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	01110000b	; .***.  0
	db	00100000b	; ..*..  1
;	db	01100000b	; .**..  2
;	db	11110000b	; ****.  3
;= $114 148
vcsc_114	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	00110000b	; ..**.  0
	db	01000000b	; .*...  1
;	db	01100000b	; .**..  2
;	db	11110000b	; ****.  3
;= $115 148
vcsc_115	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	00100000b	; ..*..  0
	db	00000000b	; .....  1
;	db	01100000b	; .**..  2
;	db	01100000b	; .**..  3
;= $116 148
vcsc_116	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	11011000b	; **.**  0
	db	01100000b	; .**..  1
;	db	01100000b	; .**..  2
;	db	01100000b	; .**..  3
;= $117 148
vcsc_117	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	01011000b	; .*.**  0
	db	10100000b	; * *..  1
;	db	01100000b	; .**..  2
;	db	01100000b	; .**..  3
;= $118 148
vcsc_118	label	byte
	db	NORMAL_FONT+OR_MODE
	db	0,2
	db	01110000b	; .***.  0
	db	00100000b	; ..*..  1
;	db	01100000b	; .**..  2
;	db	01100000b	; .**..  3

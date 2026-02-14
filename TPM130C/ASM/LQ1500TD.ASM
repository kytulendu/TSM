PAGE    62,132
TITLE   LQ1500T PRINTER DRIVER

;**************************************************************************
;
;	Program:	Printer interrupt (int 17h)
;			(to support 3-level thai characters)
;
;			-------------------------------------------
;			For Epson LQ1500 printers.
;			Sahaviriya Word driver
;			-------------------------------------------
;
;	Module :	Download Module		LQ1500TD.ASM
;			(other modules are	Buffer process
;							LQ1500TB.ASM
;						Control code process
;							LQ1500TC.ASM
;						Justify process
;							LQ1500TJ.ASM
;						Printer process
;							PRINT17T.ASM)
;	written:	2/22/88
;	by     :      	Chuchart Chaiboonruang
;	For    :	Sahaviriya Infortech Company
;	Update :
;
;	Features:
;
;		1) ESC '_' n 	select double underscore mode
;		2) ESC '¿' n	select table printing mode
;		3) ESC 'g'	select 15-pitch characters
;	
;	Limitations:
;		1) 1k byte main buffer (so line switching command must be
;			received before buffer is overrun.
;		2) 1 byte counters in ctrl flag arrays (meaning only upto
;			255 bytes of command sequences can be stored at each
;			print position.)
;**************************************************************************

;************************** CONSTANTS SECTION *****************************
;
;**************************************************************************

include	tpm.inc

;************* VARS SECTION *******************************************

code    segment	para	public	'code'
	assume  cs:code,ds:code

;******************************** data section *****************************

public	select_nlq_seq
public	deselect_nlq_seq
public	download_cmmd_seq
public	beg_code
public	end_code
public	assigned_code_tbl
public	defined_status_tbl
public	download_table
public	no_dl_data_bytes

select_nlq_seq		db	3,_ESC,'x',ON
deselect_nlq_seq	db	3,_ESC,'x',OFF
no_dl_data_bytes	dw	offset chr_21 - offset chr_20

download_cmmd_seq	db	5,_ESC,'&',NUL
beg_code		db	?
end_code		db	?

;===========================================================================
;
;	Assigned_code_tbl
;
;	Table giving a 15 CPI character the real ASCII code it has been defined
;	or assigned to (if need to redefine through downloading)
;===========================================================================
assigned_code_tbl	label	byte
			db	32 dup(20h)		;ctrl codes
			db	20h			;BLANK
			db	15 dup(6fh)
			db	70h,71h,72h,73h,74h	;'0' - '9'
			db	75h,76h,77h,78h,79h
			db	69 dup(6fh)
			db	20h
			db	01h,02h,03h,04h		;80h
			db	05h,06h,10h,15h
			db	16h,17h,19h,1ah
			db	1ch,1dh,1eh,1fh
			db	5bh,5ch,5dh,5eh,5fh	;90h
			db	11 dup(6fh)
			db	20h			;A0h
			db	21h,22h,23h,24h,25h
			db	26h,27h,28h,29h,2ah
			db	2bh,2ch,2dh,2eh,2fh
			db	30h,31h,32h,33h,34h	;B0h
			db	35h,36h,37h,38h,39h
			db	3ah,3bh,3ch,3dh,3eh,3fh
			db	40h,41h,42h,43h,44h	;C0h
			db	45h,46h,47h,48h,49h
			db	4ah,4bh,4ch,4dh,4eh,4fh
			db	50h,51h,52h,53h,54h	;D0
			db	55h,56h,57h,58h,59h
			db	5ah, 4 dup(20h),6fh
			db	60h,61h,62h,63h,64h	;E0h
			db	65h,66h,67h,68h,69h
			db	6ah,6bh,6ch,6dh,6eh
			db	20h
			db	70h,71h,72h,73h,74h	;F0h
			db	75h,76h,77h,78h,79h
			db	7ah,7bh,7ch,7dh,7eh
			db	6fh

;===========================================================================
;
;	Defined_status_tbl
;
;	Table indicating whether a 15 CPI character is defined already.
;===========================================================================
defined_status_tbl	label	byte
			db	32 dup(YES)		;ctrl codes
			db	YES			;BLANK
			db	15 dup(No)
			db	10 dup(YES)		;'0' - '9'
			db	69 dup(NO)
			db	YES			;DEL
			db	16 dup(YES)		;80
			db	5 dup(YES)		;90
			db	11 dup(NO)
			db	63 dup(YES)		;a0
			db	NO
			db	16 dup(YES)		;e0
			db	15 dup(YES)
			db	NO

;===========================================================================
;
;	Download_table
;
;	Address of download data for each character in ASCII table
;===========================================================================
download_table	label	word
	dw	33 dup(offset chr_20)
	dw	chr_21
	dw	chr_22
	dw	chr_23
	dw	chr_24
	dw	chr_25
	dw	chr_26
	dw	chr_27
	dw	chr_28
	dw	chr_29
	dw	chr_2a
	dw	chr_2b
	dw	chr_2c
	dw	chr_2d
	dw	chr_2e
	dw	chr_2f
	dw	chr_f0
	dw	chr_f1
	dw	chr_f2
	dw	chr_f3
	dw	chr_f4
	dw	chr_f5
	dw	chr_f6
	dw	chr_f7
	dw	chr_f8
	dw	chr_f9
	dw	chr_3a
	dw	chr_3b
	dw	chr_3c
	dw	chr_3d
	dw	chr_3e
	dw	chr_3f
	dw	chr_40
	dw	chr_41
	dw	chr_42
	dw	chr_43
	dw	chr_44
	dw	chr_45
	dw	chr_46
	dw	chr_47
	dw	chr_48
	dw	chr_49
	dw	chr_4a
	dw	chr_4b
	dw	chr_4c
	dw	chr_4d
	dw	chr_4e
	dw	chr_4f
	dw	chr_50
	dw	chr_51
	dw	chr_52
	dw	chr_53
	dw	chr_54
	dw	chr_55
	dw	chr_56
	dw	chr_57
	dw	chr_58
	dw	chr_59
	dw	chr_5a
	dw	chr_5b
	dw	chr_5c
	dw	chr_5d
	dw	chr_5e
	dw	chr_5f
	dw	chr_60
	dw	chr_61
	dw	chr_62
	dw	chr_63
	dw	chr_64
	dw	chr_65
	dw	chr_66
	dw	chr_67
	dw	chr_68
	dw	chr_69
	dw	chr_6a
	dw	chr_6b
	dw	chr_6c
	dw	chr_6d
	dw	chr_6e
	dw	chr_6f
	dw	chr_70
	dw	chr_71
	dw	chr_72
	dw	chr_73
	dw	chr_74
	dw	chr_75
	dw	chr_76
	dw	chr_77
	dw	chr_78
	dw	chr_79
	dw	chr_7a
	dw	chr_7b
	dw	chr_7c
	dw	chr_7d
	dw	chr_7e
	dw	chr_20

	dw	chr_80
	dw	chr_81
	dw	chr_82
	dw	chr_83
	dw	chr_84
	dw	chr_85
	dw	chr_86
	dw	chr_87
	dw	chr_88
	dw	chr_89
	dw	chr_8a
	dw	chr_8b
	dw	chr_8c
	dw	chr_8d
	dw	chr_8e
	dw	chr_8f
	dw	chr_90
	dw	chr_91
	dw	chr_92
	dw	chr_93
	dw	chr_94
	dw	chr_95
	dw	chr_96
	dw	chr_97
	dw	chr_98
	dw	chr_99
	dw	chr_9a
	dw	chr_9b
	dw	chr_9c
	dw	chr_9d
	dw	chr_9e
	dw	chr_9f
	dw	chr_a0
	dw	chr_a1
	dw	chr_a2
	dw	chr_a3
	dw	chr_a4
	dw	chr_a5
	dw	chr_a6
	dw	chr_a7
	dw	chr_a8
	dw	chr_a9
	dw	chr_aa
	dw	chr_ab
	dw	chr_ac
	dw	chr_ad
	dw	chr_ae
	dw	chr_af
	dw	chr_b0
	dw	chr_b1
	dw	chr_b2
	dw	chr_b3
	dw	chr_b4
	dw	chr_b5
	dw	chr_b6
	dw	chr_b7
	dw	chr_b8
	dw	chr_b9
	dw	chr_ba
	dw	chr_bb
	dw	chr_bc
	dw	chr_bd
	dw	chr_be
	dw	chr_bf
	dw	chr_c0
	dw	chr_c1
	dw	chr_c2
	dw	chr_c3
	dw	chr_c4
	dw	chr_c5
	dw	chr_c6
	dw	chr_c7
	dw	chr_c8
	dw	chr_c9
	dw	chr_ca
	dw	chr_cb
	dw	chr_cc
	dw	chr_cd
	dw	chr_ce
	dw	chr_cf
	dw	chr_d0
	dw	chr_d1
	dw	chr_d2
	dw	chr_d3
	dw	chr_d4
	dw	chr_d5
	dw	chr_d6
	dw	chr_d7
	dw	chr_d8
	dw	chr_d9
	dw	chr_da
	dw	chr_db
	dw	chr_dc
	dw	chr_dd
	dw	chr_de
	dw	chr_df
	dw	chr_e0
	dw	chr_e1
	dw	chr_e2
	dw	chr_e3
	dw	chr_e4
	dw	chr_e5
	dw	chr_e6
	dw	chr_e7
	dw	chr_e8
	dw	chr_e9
	dw	chr_ea
	dw	chr_eb
	dw	chr_ec
	dw	chr_ed
	dw	chr_ee
	dw	chr_ef
	dw	chr_f0
	dw	chr_f1
	dw	chr_f2
	dw	chr_f3
	dw	chr_f4
	dw	chr_f5
	dw	chr_f6
	dw	chr_f7
	dw	chr_f8
	dw	chr_f9
	dw	chr_fa
	dw	chr_fb
	dw	chr_fc
	dw	chr_fd
	dw	chr_fe
	dw	chr_ff

chr_20	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_21	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,0e0h,000h,001h,0feh,00ch,001h
	db	0ffh,09eh,001h,0feh,00ch,000h,0e0h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_22	db	000h,00ch,000h
	db	000h,000h,000h,001h,0c0h,000h,003h,0f8h
	db	000h,001h,0c0h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,001h,0c0h,000h
	db	003h,0f8h,000h,001h,0c0h,000h,000h,000h
	db	000h,000h,000h,000h
	
; # char
chr_23	db	000h,00ch,000h
	db	000h,011h,000h,000h,011h,070h,000h,013h
	db	0c0h,000h,01fh,000h,000h,071h,000h,001h
	db	0d1h,070h,000h,013h,0c0h,000h,01fh,000h
	db	000h,071h,000h,001h,0d1h,000h,000h,000h
	db	000h,000h,000h,000h
	
; $
chr_24	db	000h,00ch,000h
	db	000h,071h,0c0h,000h,0f8h,0e0h,001h,08ch
	db	030h,001h,004h,010h,001h,004h,010h,007h
	db	0ffh,0fch,001h,004h,010h,001h,086h,030h
	db	000h,0e3h,0e0h,000h,071h,0c0h,000h,000h
	db	000h,000h,000h,000h

; %
chr_25	db	000h,00ch,000h
	db	000h,000h,000h,000h,0c0h,018h,001h,020h
	db	078h,001h,021h,0e0h,000h,0c7h,000h,000h
	db	01eh,060h,000h,0f0h,090h,003h,0c0h,090h
	db	003h,000h,060h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_26	db	000h,00ch,000h
	db	000h,001h,0c0h,000h,003h,0e0h,000h,0f4h
	db	030h,001h,098h,010h,001h,00eh,010h,001h
	db	0b3h,010h,000h,0e1h,0b0h,000h,000h,0e0h
	db	000h,000h,0f0h,000h,003h,090h,000h,000h
	db	000h,000h,000h,000h
	
chr_27	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,010h
	db	000h,001h,090h,000h,003h,0d0h,000h,003h
	db	0e0h,000h,001h,0c0h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h
	
; (
chr_28	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,003h,0ffh,0f0h,00fh,0ffh,0fch,01ch
	db	000h,00eh,030h,000h,003h,020h,000h,001h
	db	020h,000h,001h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

; )
chr_29	db	000h,00ch,000h
	db	000h,000h,000h,020h,000h,001h,020h,000h
	db	001h,030h,000h,003h,01ch,000h,00eh,00fh
	db	0ffh,0fch,003h,0ffh,0f0h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h
; *	
chr_2a	db	000h,00ch,000h
	db	000h,004h,000h,001h,004h,010h,001h,0c4h
	db	070h,000h,065h,080h,000h,01eh,000h,000h
	db	01eh,000h,000h,065h,080h,001h,0c4h,070h
	db	001h,004h,010h,000h,004h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_2b	db	000h,00ch,000h
	db	000h,000h,000h,000h,006h,000h,000h,006h
	db	000h,000h,006h,000h,000h,03fh,0c0h,000h
	db	03fh,0c0h,000h,006h,000h,000h,006h,000h
	db	000h,006h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h
	
; ,
chr_2c	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,064h,000h
	db	000h,0f4h,000h,000h,0f8h,000h,000h,070h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h
	
; -
chr_2d	db	000h,00ch,000h
	db	000h,000h,000h,000h,006h,000h,000h,006h
	db	000h,000h,006h,000h,000h,006h,000h,000h
	db	006h,000h,000h,006h,000h,000h,006h,000h
	db	000h,006h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h
; .	
chr_2e	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,0c0h,000h,001h,0e0h,000h
	db	001h,0e0h,000h,000h,0c0h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

; /
chr_2f	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,01ch,000h,000h
	db	070h,000h,001h,0c0h,000h,007h,000h,000h
	db	01ch,000h,000h,070h,000h,001h,0c0h,000h
	db	007h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_3a	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,060h,0c0h,000h,0f1h,0e0h,000h
	db	0f1h,0e0h,000h,060h,0c0h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_3b	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,018h,064h,000h
	db	03ch,0f4h,000h,018h,0f8h,000h,000h,070h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_3c	db	000h,00ch,000h
	db	000h,000h,000h,000h,004h,000h,000h,00ah
	db	000h,000h,011h,000h,000h,020h,080h,000h
	db	040h,040h,000h,080h,020h,001h,000h,010h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

; =
chr_3d	db	000h,00ch,000h
	db	000h,031h,080h,000h,031h,080h,000h,031h
	db	080h,000h,031h,080h,000h,031h,080h,000h
	db	031h,080h,000h,031h,080h,000h,031h,080h
	db	000h,031h,080h,000h,031h,080h,000h,000h
	db	000h,000h,000h,000h

chr_3e	db	000h,00ch,000h
	db	000h,000h,000h,001h,000h,010h,000h,080h
	db	020h,000h,040h,040h,000h,020h,080h,000h
	db	011h,000h,000h,00ah,000h,000h,004h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_3f	db	000h,00ch,000h
	db	000h,070h,000h,000h,0f8h,000h,001h,0b8h
	db	000h,001h,090h,006h,001h,080h,0efh,001h
	db	081h,0efh,001h,083h,006h,001h,086h,000h
	db	000h,0fch,000h,000h,078h,000h,000h,000h
	db	000h,000h,000h,000h
	
; @
chr_40	db	000h,00ch,000h
	db	000h,07fh,0c0h,000h,080h,020h,001h,000h
	db	010h,001h,01fh,010h,001h,020h,090h,001h
	db	020h,090h,001h,03fh,010h,001h,000h,090h
	db	000h,080h,080h,000h,07fh,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_41	db	000h,00ch,000h
	db	000h,000h,010h,000h,000h,0f0h,000h,007h
	db	010h,000h,039h,000h,001h,0c1h,000h,001h
	db	081h,000h,001h,0f9h,010h,000h,01fh,0f0h
	db	000h,000h,0f0h,000h,000h,010h,000h,000h
	db	000h,000h,000h,000h
	
chr_42	db	000h,00ch,000h
	db	001h,000h,010h,001h,000h,010h,001h,0ffh
	db	0f0h,001h,0ffh,0f0h,001h,004h,010h,001h
	db	004h,010h,001h,004h,010h,001h,004h,010h
	db	000h,0fbh,0e0h,000h,071h,0c0h,000h,000h
	db	000h,000h,000h,000h
	
chr_43	db	000h,00ch,000h
	db	000h,03fh,080h,000h,07fh,0c0h,000h,0c0h
	db	060h,001h,080h,030h,001h,000h,010h,001h
	db	000h,010h,001h,000h,010h,000h,080h,030h
	db	000h,040h,020h,001h,0f0h,0c0h,000h,000h
	db	000h,000h,000h,000h
	
chr_44	db	000h,00ch,000h
	db	001h,000h,010h,001h,000h,010h,001h,0ffh
	db	0f0h,001h,0ffh,0f0h,001h,000h,010h,001h
	db	000h,010h,001h,000h,010h,000h,080h,020h
	db	000h,07fh,0c0h,000h,03fh,080h,000h,000h
	db	000h,000h,000h,000h
	
chr_45	db	000h,00ch,000h
	db	001h,000h,010h,001h,000h,010h,001h,0ffh
	db	0f0h,001h,0ffh,0f0h,001h,004h,010h,001h
	db	004h,010h,001h,004h,010h,001h,01fh,010h
	db	001h,000h,010h,001h,0c0h,070h,000h,000h
	db	000h,000h,000h,000h

chr_46	db	000h,00ch,000h
	db	001h,000h,010h,001h,000h,010h,001h,0ffh
	db	0f0h,001h,0ffh,0f0h,001h,004h,010h,001h
	db	004h,010h,001h,01fh,000h,001h,000h,000h
	db	001h,000h,000h,001h,0e0h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_47	db	000h,00ch,000h
	db	000h,03fh,080h,000h,07fh,0c0h,000h,080h
	db	020h,001h,000h,010h,001h,000h,010h,001h
	db	004h,010h,001h,004h,010h,000h,084h,020h
	db	000h,047h,0c0h,001h,0e7h,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_48	db	000h,00ch,000h
	db	001h,000h,010h,001h,0ffh,0f0h,001h,0ffh
	db	0f0h,001h,004h,010h,000h,004h,000h,000h
	db	004h,000h,001h,004h,010h,001h,0ffh,0f0h
	db	001h,0ffh,0f0h,001h,000h,010h,000h,000h
	db	000h,000h,000h,0000h
	
chr_49	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,001h,000h
	db	010h,001h,000h,010h,001h,0ffh,0f0h,001h
	db	0ffh,0f0h,001h,000h,010h,001h,000h,010h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_4a	db	000h,00ch,000h
	db	000h,000h,000h,000h,001h,0e0h,000h,001h
	db	090h,000h,000h,010h,001h,000h,010h,001h
	db	000h,010h,001h,0ffh,0e0h,001h,0ffh,0c0h
	db	001h,000h,000h,001h,000h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_4b	db	000h,00ch,000h
	db	001h,000h,010h,001h,0ffh,0f0h,001h,0ffh
	db	0f0h,001h,002h,010h,000h,004h,000h,000h
	db	00eh,000h,001h,01fh,090h,001h,061h,0f0h
	db	001h,080h,070h,001h,000h,010h,000h,000h
	db	000h,000h,000h,000h
	
chr_4c	db	000h,00ch,000h
	db	001h,000h,010h,001h,000h,010h,001h,0ffh
	db	0f0h,001h,0ffh,0f0h,001h,000h,010h,001h
	db	000h,010h,000h,000h,010h,000h,000h,010h
	db	000h,000h,030h,000h,001h,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_4d	db	000h,00ch,000h
	db	001h,000h,010h,001h,0ffh,0f0h,001h,040h
	db	010h,000h,038h,010h,000h,006h,000h,000h
	db	006h,000h,000h,038h,010h,001h,040h,010h
	db	001h,0ffh,0f0h,001h,000h,010h,000h,000h
	db	000h,000h,000h,000h

chr_4e	db	000h,00ch,000h
	db	001h,000h,010h,001h,0ffh,0f0h,001h,0c0h
	db	010h,000h,070h,010h,000h,01ch,000h,000h
	db	007h,080h,000h,000h,0e0h,001h,000h,030h
	db	001h,0ffh,0f0h,001h,000h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_4f	db	000h,00ch,000h
	db	000h,01fh,000h,000h,07fh,0c0h,000h,0c0h
	db	060h,001h,080h,030h,001h,000h,010h,001h
	db	000h,010h,001h,080h,030h,000h,0c0h,060h
	db	000h,07fh,0c0h,000h,01fh,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_50	db	000h,00ch,000h
	db	001h,000h,010h,001h,000h,010h,001h,0ffh
	db	0f0h,001h,0ffh,0f0h,001h,004h,010h,001h
	db	004h,010h,001h,004h,000h,001h,004h,000h
	db	000h,0f8h,000h,000h,070h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_51	db	000h,00ch,000h
	db	000h,01fh,000h,000h,07fh,0c0h,000h,0c0h
	db	0e0h,001h,081h,010h,001h,001h,010h,001h
	db	001h,010h,001h,081h,010h,000h,0c0h,0f8h
	db	000h,07fh,0d8h,000h,01fh,008h,000h,000h
	db	000h,000h,000h,000h
	
chr_52	db	000h,00ch,000h
	db	001h,000h,010h,001h,000h,010h,001h,0ffh
	db	0f0h,001h,0ffh,0f0h,001h,004h,010h,001h
	db	004h,010h,001h,004h,000h,001h,007h,0c0h
	db	000h,0f9h,0f0h,000h,070h,010h,000h,000h
	db	020h,000h,000h,000h
	
chr_53	db	000h,00ch,000h
	db	000h,071h,0f0h,000h,0f8h,040h,001h,008h
	db	020h,001h,00ch,030h,001h,00ch,010h,001h
	db	00ch,010h,000h,084h,010h,000h,046h,030h
	db	001h,0e3h,0e0h,000h,001h,0c0h,000h,000h
	db	000h,000h,000h,000h
	
chr_54	db	000h,00ch,000h
	db	001h,0f8h,000h,001h,080h,000h,001h,000h
	db	010h,001h,000h,010h,001h,0ffh,0f0h,001h
	db	0ffh,0f0h,001h,000h,010h,001h,000h,010h
	db	001h,080h,000h,001h,0f8h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_55	db	000h,00ch,000h
	db	001h,000h,000h,001h,000h,000h,001h,0ffh
	db	0c0h,001h,0ffh,0e0h,001h,000h,030h,000h
	db	000h,010h,000h,000h,010h,001h,000h,010h
	db	001h,000h,020h,001h,0ffh,0c0h,001h,000h
	db	000h,000h,000h,000h

chr_56	db	000h,00ch,000h
	db	001h,000h,000h,001h,0c0h,000h,001h,0f8h
	db	000h,001h,01fh,000h,000h,003h,0e0h,000h
	db	000h,030h,000h,000h,0e0h,001h,007h,000h
	db	001h,038h,000h,001h,0c0h,000h,001h,000h
	db	000h,000h,000h,000h
	
chr_57	db	000h,00ch,000h
	db	001h,000h,000h,001h,0ffh,080h,001h,007h
	db	0f0h,001h,007h,000h,000h,008h,000h,000h
	db	030h,000h,000h,01ch,000h,001h,007h,000h
	db	001h,000h,0f0h,001h,0ffh,000h,001h,000h
	db	000h,000h,000h,000h
	
chr_58	db	000h,00ch,000h
	db	001h,000h,030h,001h,080h,050h,001h,0c0h
	db	090h,001h,071h,000h,000h,01ah,000h,000h
	db	00eh,000h,000h,013h,000h,000h,021h,0d0h
	db	001h,040h,070h,001h,080h,030h,001h,000h
	db	010h,000h,000h,000h
	
chr_59	db	000h,00ch,000h
	db	001h,000h,000h,001h,0c0h,000h,001h,0f8h
	db	010h,001h,01ch,010h,000h,007h,0f0h,000h
	db	003h,0f0h,000h,00ch,010h,001h,030h,010h
	db	001h,0c0h,000h,001h,000h,000h,001h,000h
	db	000h,000h,000h,000h
	
chr_5a	db	000h,00ch,000h
	db	001h,0e0h,030h,001h,080h,070h,001h,000h
	db	090h,001h,003h,010h,001h,004h,010h,001h
	db	008h,010h,001h,030h,010h,001h,040h,010h
	db	001h,080h,030h,001h,000h,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_5b	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,03fh,0ffh,0ffh,020h,000h,001h,020h
	db	000h,001h,020h,000h,001h,020h,000h,001h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_5c	db	000h,00ch,000h
	db	000h,000h,000h,007h,000h,000h,001h,0c0h
	db	000h,000h,070h,000h,000h,01ch,000h,000h
	db	007h,000h,000h,001h,0c0h,000h,000h,070h
	db	000h,000h,01ch,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_5d	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,020h,000h,001h,020h,000h,001h,020h
	db	000h,001h,020h,000h,001h,03fh,0ffh,0ffh
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_5e	db	000h,00ch,000h
	db	000h,000h,000h,000h,020h,000h,000h,040h
	db	000h,000h,080h,000h,001h,000h,000h,002h
	db	000h,000h,001h,000h,000h,000h,080h,000h
	db	000h,040h,000h,000h,020h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_5f	db	000h,00ch,000h
	db	000h,000h,001h,000h,000h,001h,000h,000h
	db	001h,000h,000h,001h,000h,000h,001h,000h
	db	000h,001h,000h,000h,001h,000h,000h,001h
	db	000h,000h,001h,000h,000h,001h,000h,000h
	db	000h,000h,000h,000h
	
chr_60	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,001h,0c0h,000h,003h,0e0h,000h,003h
	db	0d0h,000h,001h,090h,000h,000h,010h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_61	db	000h,00ch,000h
	db	000h,008h,0e0h,000h,019h,010h,000h,011h
	db	010h,000h,011h,010h,000h,011h,010h,000h
	db	011h,010h,000h,012h,010h,000h,01fh,0e0h
	db	000h,00fh,0e0h,000h,000h,010h,000h,000h
	db	010h,000h,000h,000h
	
chr_62	db	000h,00ch,000h
	db	001h,000h,000h,001h,000h,000h,001h,0ffh
	db	0f0h,001h,0ffh,0f0h,000h,010h,010h,000h
	db	010h,010h,000h,010h,010h,000h,018h,030h
	db	000h,00ch,060h,000h,007h,0c0h,000h,000h
	db	000h,000h,000h,000h
	
chr_63	db	000h,00ch,000h
	db	000h,007h,0c0h,000h,00fh,0e0h,000h,018h
	db	030h,000h,010h,010h,000h,010h,010h,000h
	db	010h,010h,000h,010h,010h,000h,01eh,030h
	db	000h,00eh,020h,000h,004h,040h,000h,000h
	db	000h,000h,000h,000h
	
chr_64	db	000h,00ch,000h
	db	000h,007h,0c0h,000h,00fh,0e0h,000h,018h
	db	030h,000h,010h,010h,000h,010h,010h,001h
	db	010h,010h,001h,008h,020h,001h,0ffh,0c0h
	db	001h,0ffh,0f0h,000h,000h,010h,000h,000h
	db	010h,000h,000h,000h
	
chr_65	db	000h,00ch,000h
	db	000h,007h,0c0h,000h,00fh,0e0h,000h,019h
	db	030h,000h,011h,010h,000h,011h,010h,000h
	db	011h,010h,000h,011h,010h,000h,019h,010h
	db	000h,00fh,010h,000h,007h,020h,000h,000h
	db	000h,000h,000h,000h

chr_66	db	000h,00ch,000h
	db	000h,008h,000h,000h,008h,010h,000h,008h
	db	010h,000h,0ffh,0f0h,001h,0ffh,0f0h,001h
	db	008h,010h,001h,008h,010h,001h,008h,000h
	db	001h,0c0h,000h,000h,080h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_67	db	000h,00ch,000h
	db	000h,000h,00eh,000h,006h,03fh,000h,00fh
	db	071h,000h,010h,0d1h,000h,010h,091h,000h
	db	010h,091h,000h,010h,091h,000h,03fh,011h
	db	000h,046h,01fh,000h,060h,00eh,000h,000h
	db	000h,000h,000h,000h
	
chr_68	db	000h,00ch,000h
	db	001h,000h,010h,001h,000h,010h,001h,0ffh
	db	0f0h,001h,0ffh,0f0h,000h,008h,010h,000h
	db	010h,000h,000h,010h,000h,000h,018h,010h
	db	000h,00fh,0f0h,000h,007h,0f0h,000h,000h
	db	010h,000h,000h,000h
	
chr_69	db	000h,00ch,000h
	db	000h,000h,000h,000h,010h,010h,000h,010h
	db	010h,001h,010h,010h,003h,09fh,0f0h,001h
	db	01fh,0f0h,000h,000h,010h,000h,000h,010h
	db	000h,000h,010h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_6a	db	000h,00ch,000h
	db	000h,000h,006h,000h,000h,00fh,000h,000h
	db	005h,000h,000h,001h,000h,010h,001h,000h
	db	010h,003h,001h,010h,006h,003h,09fh,0fch
	db	001h,01fh,0f0h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_6b	db	000h,00ch,000h
	db	001h,000h,010h,001h,000h,010h,001h,0ffh
	db	0f0h,001h,0ffh,0f0h,000h,001h,090h,000h
	db	001h,000h,000h,003h,080h,000h,014h,0f0h
	db	000h,018h,030h,000h,010h,010h,000h,000h
	db	010h,000h,000h,000h
	
chr_6c	db	000h,00ch,000h
	db	000h,000h,000h,001h,000h,010h,001h,000h
	db	010h,001h,000h,010h,001h,0ffh,0f0h,001h
	db	0ffh,0f0h,000h,000h,010h,000h,000h,010h
	db	000h,000h,010h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_6d	db	000h,00ch,000h
	db	000h,010h,010h,000h,017h,0f0h,000h,008h
	db	010h,000h,010h,000h,000h,010h,010h,000h
	db	007h,0f0h,000h,008h,010h,000h,010h,000h
	db	000h,010h,010h,000h,00fh,0f0h,000h,000h
	db	010h,000h,000h,000h

chr_6e	db	000h,00ch,000h
	db	000h,010h,010h,000h,010h,010h,000h,01fh
	db	0f0h,000h,01fh,0f0h,000h,004h,010h,000h
	db	008h,000h,000h,010h,000h,000h,010h,010h
	db	000h,01fh,0f0h,000h,00fh,0f0h,000h,000h
	db	010h,000h,000h,000h
	
chr_6f	db	000h,00ch,000h
	db	000h,007h,0c0h,000h,00fh,0e0h,000h,018h
	db	030h,000h,010h,010h,000h,010h,010h,000h
	db	010h,010h,000h,010h,010h,000h,018h,030h
	db	000h,00fh,0e0h,000h,007h,0c0h,000h,000h
	db	000h,000h,000h,000h
	
chr_70	db	000h,00ch,000h
	db	000h,010h,001h,000h,010h,001h,000h,01fh
	db	0ffh,000h,01fh,0ffh,000h,008h,021h,000h
	db	010h,011h,000h,010h,010h,000h,018h,030h
	db	000h,00fh,0e0h,000h,007h,0c0h,000h,000h
	db	000h,000h,000h,000h
	
chr_71	db	000h,00ch,000h
	db	000h,007h,0c0h,000h,00fh,0e0h,000h,018h
	db	030h,000h,010h,010h,000h,010h,011h,000h
	db	008h,021h,000h,01fh,0ffh,000h,01fh,0ffh
	db	000h,000h,001h,000h,000h,001h,000h,000h
	db	000h,000h,000h,000h
	
chr_72	db	000h,00ch,000h
	db	000h,010h,010h,000h,010h,010h,000h,01fh
	db	0f0h,000h,01fh,0f0h,000h,006h,010h,000h
	db	008h,010h,000h,010h,010h,000h,010h,000h
	db	000h,01ch,000h,000h,00ch,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_73	db	000h,00ch,000h
	db	000h,00ch,070h,000h,01eh,020h,000h,013h
	db	010h,000h,011h,010h,000h,011h,010h,000h
	db	011h,010h,000h,009h,010h,000h,008h,090h
	db	000h,01ch,0f0h,000h,000h,060h,000h,000h
	db	000h,000h,000h,000h
	
chr_74	db	000h,00ch,000h
	db	000h,010h,000h,000h,010h,000h,000h,010h
	db	000h,001h,0ffh,0e0h,001h,0ffh,0f0h,000h
	db	010h,010h,000h,010h,010h,000h,010h,010h
	db	000h,000h,010h,000h,000h,060h,000h,000h
	db	000h,000h,000h,000h
	
chr_75	db	000h,00ch,000h
	db	000h,010h,000h,000h,017h,0e0h,000h,01fh
	db	0f0h,000h,000h,010h,000h,000h,010h,000h
	db	000h,010h,000h,010h,020h,000h,017h,0c0h
	db	000h,01fh,0f0h,000h,000h,010h,000h,000h
	db	010h,000h,000h,000h

chr_76	db	000h,00ch,000h
	db	000h,010h,000h,000h,018h,000h,000h,01eh
	db	000h,000h,013h,080h,000h,000h,0e0h,000h
	db	000h,030h,000h,000h,0c0h,000h,013h,080h
	db	000h,016h,000h,000h,018h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_77	db	000h,00ch,000h
	db	000h,01ch,000h,000h,01fh,0e0h,000h,010h
	db	0f0h,000h,001h,0c0h,000h,003h,000h,000h
	db	004h,000h,000h,003h,000h,000h,001h,0c0h
	db	000h,010h,0f0h,000h,01fh,000h,000h,010h
	db	000h,000h,000h,000h
	
chr_78	db	000h,00ch,000h
	db	000h,010h,010h,000h,018h,030h,000h,014h
	db	050h,000h,006h,080h,000h,003h,080h,000h
	db	003h,080h,000h,002h,0c0h,000h,014h,050h
	db	000h,018h,030h,000h,010h,010h,000h,000h
	db	000h,000h,000h,000h
	
chr_79	db	000h,00ch,000h
	db	000h,010h,002h,000h,018h,007h,000h,01ch
	db	001h,000h,017h,001h,000h,001h,0c1h,000h
	db	000h,06eh,000h,000h,07ch,000h,013h,0e0h
	db	000h,01fh,000h,000h,010h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_7a	db	000h,00ch,000h
	db	000h,000h,010h,000h,01eh,030h,000h,010h
	db	070h,000h,010h,0d0h,000h,011h,090h,000h
	db	013h,010h,000h,016h,010h,000h,01ch,010h
	db	000h,018h,010h,000h,010h,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_7b	db	000h,00ch,000h
	db	000h,000h,000h,000h,004h,000h,000h,004h
	db	000h,000h,00eh,000h,00fh,0f1h,0feh,018h
	db	000h,003h,010h,000h,001h,010h,000h,001h
	db	010h,000h,001h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_7c	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,001h
	db	0f1h,0f0h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_7d	db	000h,00ch,000h
	db	000h,000h,000h,010h,000h,001h,010h,000h
	db	001h,010h,000h,001h,018h,000h,003h,00fh
	db	0f1h,0feh,000h,00eh,000h,000h,004h,000h
	db	000h,004h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_7e	db	000h,00ch,000h
	db	000h,080h,000h,001h,000h,000h,002h,000h
	db	000h,002h,000h,000h,002h,000h,000h,001h
	db	000h,000h,000h,080h,000h,000h,080h,000h
	db	000h,080h,000h,001h,000h,000h,002h,000h
	db	000h,000h,000h,000h

chr_80	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	038h,000h,000h,07ch,000h,000h,044h,000h
	db	000h,044h,000h,000h,03ch,001h,0f0h,004h
	db	001h,0f0h,004h,000h,000h,00ch,000h,000h
	db	0f0h,000h,000h,0e0h
	
chr_81	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	038h,000h,064h,07ch,000h,094h,044h,000h
	db	09ch,044h,000h,07ch,03ch,000h,018h,004h
	db	000h,030h,004h,001h,0c0h,00ch,000h,000h
	db	0f0h,000h,000h,0e0h
	
chr_82	db	000h,00ch,000h
	db	000h,000h,000h,000h,078h,000h,000h,094h
	db	038h,000h,094h,07ch,000h,068h,044h,000h
	db	080h,044h,000h,084h,03ch,000h,07ch,004h
	db	001h,018h,004h,000h,0f0h,00ch,000h,000h
	db	0f0h,000h,000h,0e0h
	
chr_83	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	038h,000h,000h,07ch,000h,030h,044h,000h
	db	030h,044h,000h,0fch,03ch,000h,0fch,004h
	db	000h,030h,004h,000h,030h,00ch,000h,000h
	db	0f0h,000h,000h,0e0h

chr_84	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,01ch,000h,000h
	db	024h,000h,000h,048h,000h,000h,088h,000h
	db	000h,088h,000h,000h,088h,000h,000h,088h
	db	001h,0f0h,044h,001h,0f7h,0fch,000h,000h
	db	000h,000h,000h,000h

chr_85	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,01ch,000h,000h
	db	024h,000h,064h,048h,000h,094h,088h,000h
	db	09ch,088h,000h,07ch,088h,000h,018h,088h
	db	000h,030h,044h,001h,0c7h,0fch,000h,000h
	db	000h,000h,000h,000h

chr_86	db	000h,00ch,000h
	db	000h,078h,000h,000h,094h,01ch,000h,094h
	db	024h,000h,068h,048h,000h,080h,088h,000h
	db	084h,088h,000h,07ch,088h,001h,018h,088h
	db	000h,0e0h,044h,000h,007h,0fch,000h,000h
	db	000h,000h,000h,000h

chr_87	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,01ch,000h,000h
	db	024h,000h,000h,048h,000h,060h,088h,000h
	db	060h,088h,001h,0f8h,088h,001h,0f8h,088h
	db	000h,060h,044h,000h,067h,0fch,000h,000h
	db	000h,000h,000h,000h
	
chr_88	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,01ch,000h,000h
	db	024h,000h,000h,048h,000h,000h,088h,000h
	db	000h,088h,000h,003h,088h,000h,004h,048h
	db	001h,0f4h,044h,001h,0f3h,0bch,000h,000h
	db	000h,000h,000h,000h

chr_89	db	000h,00ch,000h
	db	000h,000h,000h,000h,064h,01ch,000h,094h
	db	024h,000h,09ch,048h,000h,07ch,088h,000h
	db	018h,088h,000h,013h,088h,000h,064h,048h
	db	001h,084h,044h,000h,003h,0bch,000h,000h
	db	000h,000h,000h,000h

chr_8a	db	000h,00ch,000h
	db	000h,078h,000h,000h,094h,01ch,000h,094h
	db	024h,000h,068h,048h,000h,080h,088h,000h
	db	084h,088h,000h,07fh,088h,001h,01ch,048h
	db	000h,0f4h,044h,000h,003h,0bch,000h,000h
	db	000h,000h,000h,000h
	
chr_8b	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,01ch,000h,000h
	db	024h,000h,000h,048h,000h,060h,088h,000h
	db	060h,088h,001h,0fbh,088h,001h,0fch,048h
	db	000h,064h,044h,000h,063h,0bch,000h,000h
	db	000h,000h,000h,000h
	
chr_8c	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,01ch,000h,000h
	db	024h,000h,000h,048h,000h,000h,088h,000h
	db	000h,088h,000h,007h,088h,000h,000h,088h
	db	001h,0f0h,044h,001h,0f7h,0fch,000h,000h
	db	000h,000h,000h,000h
	
chr_8d	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,01ch,000h,000h
	db	024h,000h,0c8h,048h,001h,028h,088h,001h
	db	038h,088h,000h,0ffh,088h,000h,030h,088h
	db	000h,060h,044h,001h,087h,0fch,000h,000h
	db	000h,000h,000h,000h

chr_8e	db	000h,00ch,000h
	db	000h,000h,000h,000h,0f0h,01ch,001h,028h
	db	024h,001h,028h,048h,000h,0d0h,088h,001h
	db	000h,088h,001h,007h,088h,000h,0f0h,088h
	db	002h,020h,044h,001h,0c7h,0fch,000h,000h
	db	000h,000h,000h,000h
	
chr_8f	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,01ch,000h,000h
	db	024h,000h,000h,048h,000h,0c0h,088h,000h
	db	0c0h,088h,003h,0f7h,088h,003h,0f0h,088h
	db	000h,0c0h,044h,000h,0c7h,0fch,000h,000h
	db	000h,000h,000h,000h
	
chr_90	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,01ch,000h,000h
	db	024h,000h,000h,048h,000h,000h,088h,000h
	db	000h,088h,000h,000h,088h,000h,000h,088h
	db	001h,0f0h,044h,001h,0f0h,03ch,000h,000h
	db	000h,000h,000h,000h

chr_91	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,01ch,000h,000h
	db	024h,000h,064h,048h,000h,094h,088h,000h
	db	09ch,088h,000h,07ch,088h,000h,018h,088h
	db	000h,030h,044h,001h,0c0h,03ch,000h,000h
	db	000h,000h,000h,000h
	
chr_92	db	000h,00ch,000h
	db	000h,000h,000h,000h,078h,01ch,000h,094h
	db	024h,000h,094h,048h,000h,068h,088h,000h
	db	080h,088h,000h,084h,088h,000h,07ch,088h
	db	001h,018h,044h,000h,0f0h,03ch,000h,000h
	db	000h,000h,000h,000h

chr_93	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,01ch,000h,000h
	db	024h,000h,000h,048h,000h,060h,088h,000h
	db	060h,088h,001h,0f8h,088h,001h,0f8h,088h
	db	000h,060h,044h,000h,060h,03ch,000h,000h
	db	000h,000h,000h,000h
	
chr_94	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,01ch,000h,000h
	db	024h,000h,000h,048h,000h,038h,088h,000h
	db	064h,088h,000h,064h,088h,000h,078h,088h
	db	000h,0c0h,044h,001h,080h,03ch,000h,000h
	db	000h,000h,000h,000h
	
chr_95	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,0ffh
	db	0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_96	db	000h,00ch,000h
	db	000h,018h,000h,000h,018h,000h,000h,018h
	db	000h,000h,018h,000h,000h,018h,000h,000h
	db	018h,000h,000h,018h,000h,000h,018h,000h
	db	000h,018h,000h,000h,018h,000h,000h,018h
	db	000h,000h,018h,000h

chr_97	db	000h,00ch,000h
	db	000h,018h,000h,000h,018h,000h,000h,018h
	db	000h,000h,018h,000h,000h,018h,000h,0ffh
	db	0ffh,0ffh,0ffh,0ffh,0ffh,000h,018h,000h
	db	000h,018h,000h,000h,018h,000h,000h,018h
	db	000h,000h,018h,000h

chr_98	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	00fh,0ffh,000h,00fh,0ffh,000h,018h,000h
	db	000h,018h,000h,000h,018h,000h,000h,018h
	db	000h,000h,018h,000h

chr_99	db	000h,00ch,000h
	db	000h,018h,000h,000h,018h,000h,000h,018h
	db	000h,000h,018h,000h,000h,018h,000h,000h
	db	00fh,0ffh,000h,00fh,0ffh,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_9a	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,0ffh
	db	0f0h,000h,0ffh,0f0h,000h,000h,018h,000h
	db	000h,018h,000h,000h,018h,000h,000h,018h
	db	000h,000h,018h,000h

chr_9b	db	000h,00ch,000h
	db	000h,018h,000h,000h,018h,000h,000h,018h
	db	000h,000h,018h,000h,000h,018h,000h,0ffh
	db	0f0h,000h,0ffh,0f0h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_9c	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,0ffh
	db	0ffh,0ffh,0ffh,0ffh,0ffh,000h,018h,000h
	db	000h,018h,000h,000h,018h,000h,000h,018h
	db	000h,000h,018h,000h

chr_9d	db	000h,00ch,000h
	db	000h,018h,000h,000h,018h,000h,000h,018h
	db	000h,000h,018h,000h,000h,018h,000h,000h
	db	01fh,0ffh,000h,01fh,0ffh,000h,018h,000h
	db	000h,018h,000h,000h,018h,000h,000h,018h
	db	000h,000h,018h,000h

chr_9e	db	000h,00ch,000h
	db	000h,018h,000h,000h,018h,000h,000h,018h
	db	000h,000h,018h,000h,000h,018h,000h,0ffh
	db	0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_9f	db	000h,00ch,000h
	db	000h,018h,000h,000h,018h,000h,000h,018h
	db	000h,000h,018h,000h,000h,018h,000h,0ffh
	db	0f8h,000h,0ffh,0f8h,000h,000h,018h,000h
	db	000h,018h,000h,000h,018h,000h,000h,018h
	db	000h,000h,018h,000h

chr_a0	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_a1	db	000h,00ch,000h
	db	000h,047h,0f0h,000h,0efh,0f0h,001h,090h
	db	000h,001h,090h,000h,001h,090h,000h,001h
	db	080h,000h,001h,080h,000h,001h,080h,000h
	db	000h,0ffh,0f0h,000h,07fh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_a2	db	000h,00ch,000h
	db	000h,0f0h,000h,001h,048h,010h,001h,048h
	db	010h,001h,037h,0f0h,001h,0efh,0f0h,000h
	db	0f0h,010h,000h,000h,010h,000h,000h,010h
	db	001h,0ffh,0f0h,001h,0ffh,0f0h,000h,000h
	db	000h,000h,000h,000h

chr_a3	db	000h,00ch,000h
	db	000h,0f0h,000h,001h,048h,010h,001h,048h
	db	010h,000h,0b7h,0f0h,001h,00fh,0f0h,000h
	db	0f0h,010h,000h,000h,010h,000h,000h,010h
	db	001h,0ffh,0f0h,001h,0ffh,0f0h,000h,000h
	db	000h,000h,000h,000h

chr_a4	db	000h,00ch,000h
	db	000h,078h,000h,000h,0ffh,0f0h,001h,08fh
	db	0f0h,001h,018h,000h,001h,024h,000h,001h
	db	024h,000h,001h,018h,000h,001h,080h,000h
	db	000h,0ffh,0f0h,000h,07fh,0f0h,000h,000h
	db	000h,000h,000h,000h

chr_a5	db	000h,00ch,000h
	db	000h,078h,000h,000h,0ffh,0f0h,001h,08fh
	db	0f0h,001h,018h,000h,000h,0a4h,000h,000h
	db	0a4h,000h,001h,018h,000h,001h,080h,000h
	db	000h,0ffh,0f0h,000h,07fh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_a6	db	000h,00ch,000h
	db	000h,0f0h,0e0h,001h,049h,010h,001h,033h
	db	010h,000h,0c7h,0e0h,001h,008h,080h,001h
	db	010h,0c0h,000h,0e0h,060h,000h,000h,030h
	db	001h,0ffh,0f0h,001h,0ffh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_a7	db	000h,00ch,000h
	db	000h,020h,000h,000h,010h,000h,000h,00eh
	db	000h,000h,003h,080h,000h,000h,0e0h,000h
	db	0e0h,010h,001h,010h,010h,001h,010h,010h
	db	001h,0ffh,0f0h,000h,0ffh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_a8	db	000h,00ch,000h
	db	000h,040h,000h,000h,08eh,000h,001h,091h
	db	000h,001h,011h,000h,001h,00eh,000h,001h
	db	007h,0c0h,001h,000h,0f0h,001h,080h,010h
	db	000h,0fdh,0f0h,000h,07fh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_a9	db	000h,00ch,000h
	db	000h,067h,000h,000h,088h,080h,001h,088h
	db	0f0h,001h,007h,0f0h,001h,000h,020h,001h
	db	000h,040h,001h,080h,0e0h,000h,0ffh,010h
	db	000h,07fh,010h,000h,000h,0e0h,000h,000h
	db	000h,000h,000h,000h

chr_aa	db	000h,00ch,000h
	db	000h,0e0h,000h,001h,090h,010h,001h,090h
	db	010h,001h,067h,0f0h,001h,00fh,0f0h,000h
	db	0f8h,010h,000h,000h,010h,001h,0c0h,010h
	db	006h,0ffh,0f0h,01ch,07fh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_ab	db	000h,00ch,000h
	db	000h,0f0h,000h,001h,048h,010h,001h,030h
	db	010h,000h,0c3h,0f0h,000h,0cfh,0f0h,001h
	db	010h,010h,001h,020h,010h,003h,0c0h,010h
	db	006h,09fh,0f0h,01ch,07fh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_ac	db	000h,00ch,000h
	db	000h,04fh,0e0h,000h,0b1h,010h,001h,010h
	db	0e0h,001h,000h,000h,001h,000h,0e0h,001h
	db	001h,010h,000h,0ffh,0e0h,000h,000h,080h
	db	000h,000h,040h,001h,0ffh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_ad	db	000h,00ch,000h
	db	000h,04fh,0e0h,000h,0b1h,010h,001h,010h
	db	0e0h,001h,000h,000h,001h,000h,000h,000h
	db	0ffh,0f6h,000h,000h,017h,000h,000h,011h
	db	000h,000h,011h,001h,0ffh,0f2h,000h,000h
	db	004h,000h,000h,000h
	
chr_ae	db	000h,00ch,000h
	db	000h,000h,060h,000h,040h,096h,000h,0dfh
	db	099h,001h,03fh,0e9h,001h,020h,006h,001h
	db	000h,004h,001h,000h,00ch,001h,000h,012h
	db	000h,0ffh,0f7h,000h,07fh,0ffh,000h,000h
	db	000h,000h,000h,000h
	
chr_af	db	000h,00ch,000h
	db	000h,000h,066h,000h,040h,099h,000h,0dfh
	db	099h,001h,03fh,0e6h,001h,020h,00ah,001h
	db	000h,011h,001h,000h,002h,001h,000h,004h
	db	000h,0ffh,0f2h,000h,07fh,0ffh,000h,000h
	db	000h,000h,000h,000h
	
chr_b0	db	000h,00ch,000h
	db	000h,078h,006h,000h,090h,009h,001h,026h
	db	009h,001h,029h,006h,001h,029h,001h,001h
	db	026h,002h,001h,021h,09eh,000h,0a0h,0c1h
	db	000h,0bfh,06bh,001h,01fh,0efh,000h,000h
	db	000h,000h,000h,000h
	
chr_b1	db	000h,00ch,000h
	db	000h,0f0h,000h,001h,048h,000h,001h,031h
	db	0f0h,000h,0c3h,0f0h,000h,08eh,000h,001h
	db	018h,000h,001h,0a0h,000h,000h,040h,000h
	db	000h,08fh,0f0h,001h,0ffh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_b2	db	000h,00ch,000h
	db	000h,0ffh,0f0h,001h,000h,060h,001h,019h
	db	080h,000h,0a6h,000h,000h,09ch,0e0h,001h
	db	001h,010h,001h,0ffh,0e0h,000h,000h,080h
	db	000h,000h,040h,001h,0ffh,0f0h,000h,000h
	db	000h,000h,000h,000h


chr_b3	db	000h,00ch,000h
	db	000h,04fh,0e0h,000h,0b1h,010h,001h,010h
	db	0e0h,001h,000h,000h,001h,000h,000h,000h
	db	0ffh,0f0h,000h,000h,040h,000h,000h,0e0h
	db	001h,0ffh,010h,000h,000h,0e0h,000h,000h
	db	000h,000h,000h,000h
	
chr_b4	db	000h,00ch,000h
	db	000h,07fh,0f0h,000h,0c0h,020h,001h,09ch
	db	040h,001h,022h,080h,001h,023h,000h,001h
	db	01eh,000h,001h,000h,000h,001h,080h,000h
	db	000h,0ffh,0f0h,000h,07fh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_b5	db	000h,00ch,000h
	db	000h,0ffh,0f0h,001h,080h,020h,001h,000h
	db	040h,001h,00ch,080h,000h,093h,000h,000h
	db	092h,000h,001h,00ch,000h,001h,000h,000h
	db	001h,0ffh,0f0h,000h,0ffh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_b6	db	000h,00ch,000h
	db	000h,040h,000h,000h,0a7h,0e0h,001h,0afh
	db	010h,001h,010h,090h,001h,010h,090h,001h
	db	000h,060h,001h,000h,000h,001h,080h,000h
	db	000h,0ffh,0f0h,000h,07fh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_b7	db	000h,00ch,000h
	db	000h,0c0h,000h,001h,020h,000h,001h,02fh
	db	0f0h,001h,030h,0f0h,000h,0c3h,000h,000h
	db	00ch,000h,000h,030h,000h,000h,0c0h,000h
	db	001h,0ffh,0f0h,001h,0ffh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_b8	db	000h,00ch,000h
	db	000h,060h,000h,000h,0a0h,000h,001h,0afh
	db	0f0h,001h,02fh,0f0h,001h,020h,010h,001h
	db	020h,010h,001h,020h,010h,000h,0b0h,010h
	db	000h,09fh,0f0h,001h,00fh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_b9	db	000h,00ch,000h
	db	000h,0e0h,000h,001h,010h,000h,001h,01fh
	db	0f0h,000h,0ffh,0e0h,000h,000h,040h,000h
	db	000h,080h,000h,000h,0e0h,001h,0ffh,010h
	db	001h,0ffh,010h,000h,000h,0e0h,000h,000h
	db	000h,000h,000h,000h

chr_ba	db	000h,00ch,000h
	db	000h,0e0h,000h,001h,010h,010h,001h,01fh
	db	0f0h,000h,0ffh,0f0h,000h,000h,010h,000h
	db	000h,010h,000h,000h,010h,000h,000h,010h
	db	001h,0ffh,0f0h,001h,0ffh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_bb	db	000h,00ch,000h
	db	000h,0e0h,000h,001h,010h,010h,001h,01fh
	db	0f0h,000h,0ffh,0f0h,000h,000h,010h,000h
	db	000h,010h,000h,000h,010h,000h,000h,010h
	db	03fh,0ffh,0f0h,03fh,0ffh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_bc	db	000h,00ch,000h
	db	000h,0ffh,0f0h,001h,0ffh,0f0h,001h,010h
	db	040h,001h,010h,080h,000h,0e1h,000h,000h
	db	001h,000h,000h,000h,080h,000h,000h,040h
	db	001h,0ffh,0f0h,001h,0ffh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_bd	db	000h,00ch,000h
	db	000h,0ffh,0f0h,001h,0ffh,0f0h,001h,010h
	db	040h,001h,010h,080h,000h,0e1h,000h,000h
	db	001h,000h,000h,000h,080h,000h,000h,040h
	db	03fh,0ffh,0f0h,03fh,0ffh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_be	db	000h,00ch,000h
	db	000h,0e0h,000h,001h,010h,000h,001h,01fh
	db	0f0h,000h,0f0h,070h,000h,007h,080h,000h
	db	038h,000h,000h,038h,000h,000h,007h,080h
	db	001h,0f0h,070h,001h,0ffh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_bf	db	000h,00ch,000h
	db	000h,0e0h,000h,001h,010h,000h,001h,01fh
	db	0f0h,000h,0f0h,070h,000h,007h,080h,000h
	db	038h,000h,000h,038h,000h,000h,007h,080h
	db	03fh,0f0h,070h,03fh,0ffh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_c0	db	000h,00ch,000h
	db	000h,000h,060h,000h,040h,090h,000h,0dfh
	db	090h,001h,03fh,0e0h,001h,020h,000h,001h
	db	000h,000h,001h,000h,000h,001h,000h,000h
	db	000h,0ffh,0f0h,000h,07fh,0f0h,000h,000h
	db	000h,000h,000h,000h

chr_c1	db	000h,00ch,000h
	db	000h,0c0h,0e0h,001h,021h,010h,001h,021h
	db	010h,001h,03fh,0f0h,000h,0ffh,0e0h,000h
	db	000h,080h,000h,000h,040h,000h,000h,020h
	db	001h,0ffh,0f0h,001h,0ffh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_c2	db	000h,00ch,000h
	db	000h,0f1h,0f0h,001h,03bh,0f0h,001h,024h
	db	010h,001h,024h,010h,000h,0c4h,010h,000h
	db	004h,010h,000h,000h,010h,000h,000h,010h
	db	001h,0ffh,0f0h,001h,0ffh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_c3	db	000h,00ch,000h
	db	000h,020h,000h,000h,060h,000h,000h,0a0h
	db	000h,001h,020h,000h,001h,020h,000h,001h
	db	020h,060h,001h,020h,090h,000h,0b0h,090h
	db	000h,09fh,090h,001h,00fh,0e0h,000h,000h
	db	000h,000h,000h,000h
	
chr_c4	db	000h,00ch,000h
	db	000h,040h,000h,000h,0a7h,0e0h,001h,0afh
	db	090h,001h,010h,090h,001h,010h,090h,001h
	db	000h,060h,001h,000h,000h,001h,080h,000h
	db	000h,0ffh,0ffh,000h,07fh,0ffh,000h,000h
	db	000h,000h,000h,000h
	
chr_c5	db	000h,00ch,000h
	db	000h,060h,000h,000h,087h,0e0h,001h,08fh
	db	090h,001h,010h,090h,001h,010h,060h,001h
	db	008h,000h,001h,007h,000h,001h,080h,0c0h
	db	000h,0ffh,070h,000h,07fh,0f0h,000h,000h
	db	000h,000h,000h,000h

chr_c6	db	000h,00ch,000h
	db	000h,000h,060h,000h,040h,090h,000h,0dfh
	db	090h,001h,03fh,0e0h,001h,020h,000h,001h
	db	000h,000h,001h,000h,000h,001h,000h,000h
	db	000h,0ffh,0ffh,000h,07fh,0ffh,000h,000h
	db	000h,000h,000h,000h
	
chr_c7	db	000h,00ch,000h
	db	000h,060h,000h,000h,0c0h,000h,001h,080h
	db	000h,001h,000h,000h,001h,000h,000h,001h
	db	000h,0e0h,001h,001h,010h,001h,081h,010h
	db	000h,0ffh,0f0h,000h,07fh,0e0h,000h,000h
	db	000h,000h,000h,000h
	
chr_c8	db	000h,00ch,000h
	db	000h,078h,000h,000h,0ffh,0f0h,001h,0f8h
	db	0f0h,001h,018h,000h,001h,024h,000h,001h
	db	024h,000h,001h,018h,000h,001h,080h,000h
	db	003h,0ffh,070h,01eh,07fh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_c9	db	000h,00ch,000h
	db	000h,0e0h,010h,001h,01fh,0f0h,001h,01fh
	db	0f0h,000h,0e0h,010h,000h,00ch,010h,000h
	db	012h,010h,000h,012h,010h,000h,00eh,010h
	db	001h,0e3h,0f0h,001h,0ffh,0f0h,000h,008h
	db	000h,000h,010h,000h
	
chr_ca	db	000h,00ch,000h
	db	000h,060h,000h,000h,087h,0e0h,001h,08fh
	db	090h,001h,010h,090h,001h,010h,060h,001h
	db	008h,000h,001h,007h,000h,001h,080h,0c0h
	db	003h,0ffh,0f0h,002h,07fh,0f0h,00ch,000h
	db	000h,000h,000h,000h

	
chr_cb	db	000h,00ch,000h
	db	000h,0e0h,000h,001h,010h,000h,001h,01fh
	db	0f0h,000h,0ffh,0f0h,000h,000h,0c0h,000h
	db	007h,000h,000h,0e8h,000h,001h,010h,000h
	db	001h,01fh,0f0h,000h,0e7h,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_cc	db	000h,00ch,000h
	db	000h,0e0h,000h,001h,010h,000h,001h,01fh
	db	0f0h,000h,0f0h,070h,000h,007h,080h,000h
	db	018h,000h,003h,098h,000h,004h,047h,080h
	db	004h,070h,070h,003h,0ffh,0f0h,001h,000h
	db	000h,006h,000h,000h
	
chr_cd	db	000h,00ch,000h
	db	000h,040h,000h,000h,087h,0f0h,001h,08fh
	db	0f0h,001h,009h,010h,001h,009h,010h,001h
	db	006h,010h,001h,000h,010h,001h,080h,010h
	db	000h,0ffh,0f0h,000h,07fh,0e0h,000h,000h
	db	000h,000h,000h,000h
	
chr_ce	db	000h,00ch,000h
	db	000h,0c0h,000h,001h,023h,0f0h,001h,027h
	db	0f0h,001h,024h,090h,001h,024h,090h,001h
	db	023h,010h,001h,020h,010h,001h,040h,010h
	db	000h,0ffh,0f0h,007h,07fh,0e0h,000h,000h
	db	000h,000h,000h,000h
	
chr_cf	db	000h,00ch,000h
	db	000h,0e0h,000h,001h,030h,000h,001h,030h
	db	000h,000h,0f0h,000h,000h,030h,000h,000h
	db	060h,000h,000h,0c0h,000h,001h,080h,000h
	db	001h,0ffh,0f0h,001h,0ffh,0f0h,000h,000h
	db	000h,000h,000h,000h

chr_d0	db	000h,00ch,000h
	db	000h,0e0h,0e0h,001h,0f1h,0f0h,001h,011h
	db	010h,001h,011h,010h,000h,0f0h,0f0h,000h
	db	010h,010h,000h,010h,010h,000h,030h,030h
	db	001h,0e1h,0e0h,001h,0c1h,0c0h,000h,000h
	db	000h,000h,000h,000h
	
chr_d1	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	038h,000h,000h,07ch,000h,000h,044h,000h
	db	000h,044h,000h,000h,03ch,000h,000h,004h
	db	000h,000h,004h,000h,000h,00ch,000h,000h
	db	078h,000h,000h,070h
	
chr_d2	db	000h,00ch,000h
	db	000h,040h,000h,000h,080h,000h,001h,080h
	db	000h,001h,000h,000h,001h,000h,000h,001h
	db	000h,000h,001h,000h,000h,001h,080h,000h
	db	000h,0ffh,0f0h,000h,07fh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_d3	db	000h,00ch,000h
	db	01ch,040h,000h,022h,080h,000h,023h,080h
	db	000h,023h,000h,000h,01dh,000h,000h,001h
	db	000h,000h,001h,000h,000h,001h,080h,000h
	db	000h,0ffh,0f0h,000h,07fh,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_d4	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,01ch,000h,000h
	db	024h,000h,000h,048h,000h,000h,088h,000h
	db	000h,088h,000h,000h,088h,000h,000h,088h
	db	000h,000h,044h,000h,000h,03ch,000h,000h
	db	000h,000h,000h,000h
	
chr_d5	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,01ch,000h,000h
	db	024h,000h,000h,048h,000h,000h,088h,000h
	db	000h,088h,000h,000h,088h,000h,000h,088h
	db	000h,000h,044h,000h,007h,0fch,000h,000h
	db	000h,000h,000h,000h
	
chr_d6	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,01ch,000h,000h
	db	024h,000h,000h,048h,000h,000h,088h,000h
	db	000h,088h,000h,003h,088h,000h,004h,048h
	db	000h,004h,044h,000h,003h,0bch,000h,000h
	db	000h,000h,000h,000h
	
chr_d7	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,01ch,000h,000h
	db	024h,000h,000h,048h,000h,000h,088h,000h
	db	000h,088h,000h,007h,088h,000h,000h,088h
	db	000h,000h,044h,000h,007h,0fch,000h,000h
	db	000h,000h,000h,000h
	
chr_d8	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,003h,000h,000h,004h
	db	080h,000h,004h,080h,000h,007h,0e0h,000h
	db	003h,0e0h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_d9	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,003h,000h,000h,004h,080h,000h,004h
	db	080h,000h,003h,0e0h,000h,000h,020h,000h
	db	007h,0e0h,000h,007h,0e0h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_da	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,003h,000h,000h,004h
	db	080h,000h,004h,080h,000h,003h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_db	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_dc	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_dd	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_de	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_df	db	000h,00ch,000h
	db	001h,000h,010h,001h,000h,010h,001h,0ffh
	db	0f0h,001h,0ffh,0f0h,001h,004h,010h,007h
	db	0ffh,0fch,001h,004h,010h,001h,004h,010h
	db	000h,0fbh,0e0h,000h,071h,0c0h,000h,000h
	db	000h,000h,000h,000h
	
chr_e0	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,001h
	db	0ffh,0e0h,001h,0ffh,0f0h,000h,001h,010h
	db	000h,001h,010h,000h,000h,0e0h,000h,000h
	db	000h,000h,000h,000h
	
chr_e1	db	000h,00ch,000h
	db	001h,0ffh,0e0h,001h,0ffh,010h,000h,001h
	db	010h,000h,000h,0e0h,000h,000h,000h,000h
	db	000h,000h,001h,0ffh,0e0h,001h,0ffh,010h
	db	000h,001h,010h,000h,000h,0e0h,000h,000h
	db	000h,000h,000h,000h

chr_e2	db	000h,00ch,000h
	db	004h,000h,000h,00ch,000h,000h,014h,000h
	db	000h,024h,000h,000h,024h,000h,000h,024h
	db	000h,000h,027h,0ffh,0e0h,013h,0ffh,010h
	db	010h,001h,010h,020h,000h,0e0h,000h,000h
	db	000h,000h,000h,000h
	
chr_e3	db	000h,00ch,000h
	db	00eh,000h,000h,019h,000h,000h,029h,000h
	db	000h,026h,000h,000h,020h,000h,000h,020h
	db	000h,000h,01fh,0ffh,0e0h,00fh,0ffh,010h
	db	000h,001h,010h,000h,000h,0e0h,000h,000h
	db	000h,000h,000h,000h
	
chr_e4	db	000h,00ch,000h
	db	020h,000h,000h,018h,000h,000h,004h,000h
	db	000h,002h,000h,000h,01ch,000h,000h,030h
	db	000h,000h,03fh,0ffh,0e0h,03fh,0ffh,010h
	db	000h,001h,010h,000h,000h,0e0h,000h,000h
	db	000h,000h,000h,000h
	
chr_e5	db	000h,00ch,000h
	db	000h,040h,000h,000h,080h,000h,001h,080h
	db	000h,001h,000h,000h,001h,000h,000h,001h
	db	000h,000h,001h,000h,000h,001h,080h,000h
	db	000h,0ffh,0feh,000h,07fh,0feh,000h,000h
	db	000h,000h,000h,000h
	
chr_e6	db	000h,00ch,000h
	db	000h,0f8h,000h,001h,0fch,000h,001h,024h
	db	000h,001h,020h,000h,000h,098h,000h,000h
	db	080h,000h,001h,000h,000h,001h,000h,000h
	db	001h,0ffh,0ffh,000h,0ffh,0ffh,000h,000h
	db	000h,000h,000h,000h
	
chr_e7	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,078h,000h,000h
	db	084h,000h,000h,088h,000h,000h,098h,000h
	db	000h,044h,000h,000h,05ch,000h,000h,0a4h
	db	000h,000h,0a4h,000h,001h,018h,000h,000h
	db	000h,000h,000h,000h

chr_e8	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,07ch,000h,000h,07ch,000h,000h
	db	000h,000h,000h,000h
	
chr_e9	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,064h,000h,000h,094h,000h
	db	000h,09ch,000h,000h,07ch,000h,000h,018h
	db	000h,000h,030h,000h,001h,0c0h,000h,000h
	db	000h,000h,000h,000h

chr_ea	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,078h,000h,000h
	db	094h,000h,000h,094h,000h,000h,068h,000h
	db	000h,080h,000h,000h,084h,000h,000h,07ch
	db	000h,001h,018h,000h,000h,0f0h,000h,000h
	db	000h,000h,000h,000h
	
chr_eb	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,030h,000h
	db	000h,030h,000h,000h,0fch,000h,000h,0fch
	db	000h,000h,030h,000h,000h,030h,000h,000h
	db	000h,000h,000h,000h
	
chr_ec	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,038h,000h,000h,064h,000h
	db	000h,064h,000h,000h,078h,000h,000h,0c0h
	db	000h,001h,080h,000h,003h,000h,000h,000h
	db	000h,000h,000h,000h
	
chr_ed	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_ee	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_ef	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_f0	db	000h,00ch,000h
	db	000h,07fh,0c0h,000h,0ffh,0e0h,001h,080h
	db	030h,001h,080h,030h,001h,080h,030h,001h
	db	080h,030h,001h,080h,030h,001h,080h,030h
	db	000h,0ffh,0e0h,000h,07fh,0c0h,000h,000h
	db	000h,000h,000h,000h

chr_f1	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,010h
	db	030h,000h,030h,030h,000h,060h,030h,001h
	db	0ffh,0f0h,001h,0ffh,0f0h,000h,000h,030h
	db	000h,000h,030h,000h,000h,030h,000h,000h
	db	000h,000h,000h,000h
	
chr_f2	db	000h,00ch,000h
	db	000h,070h,0f0h,000h,0e1h,0f0h,001h,083h
	db	030h,001h,082h,030h,001h,086h,030h,001h
	db	086h,030h,001h,084h,030h,001h,084h,030h
	db	000h,0fch,030h,000h,078h,030h,000h,000h
	db	000h,000h,000h,000h

chr_f3	db	000h,00ch,000h
	db	000h,060h,0c0h,000h,0e0h,0e0h,001h,080h
	db	030h,001h,080h,030h,001h,084h,030h,001h
	db	084h,030h,001h,084h,030h,001h,084h,030h
	db	000h,0fbh,0e0h,000h,071h,0c0h,000h,000h
	db	000h,000h,000h,000h
	
chr_f4	db	000h,00ch,000h
	db	000h,003h,080h,000h,007h,080h,000h,019h
	db	080h,000h,031h,080h,000h,0e1h,080h,001h
	db	081h,080h,001h,0ffh,0f0h,001h,0ffh,0f0h
	db	000h,001h,080h,000h,001h,080h,000h,000h
	db	000h,000h,000h,000h
	
chr_f5	db	000h,00ch,000h
	db	001h,0feh,040h,001h,0fch,060h,001h,088h
	db	030h,001h,088h,010h,001h,088h,010h,001h
	db	088h,010h,001h,088h,010h,001h,08ch,030h
	db	001h,087h,0e0h,001h,083h,0c0h,000h,000h
	db	000h,000h,000h,000h
	
chr_f6	db	000h,00ch,000h
	db	000h,07fh,0c0h,000h,0ffh,0e0h,001h,086h
	db	030h,001h,004h,010h,001h,004h,010h,001h
	db	004h,010h,001h,004h,010h,001h,086h,030h
	db	000h,0c3h,0e0h,000h,061h,0c0h,000h,000h
	db	000h,000h,000h,000h
	
chr_f7	db	000h,00ch,000h
	db	001h,080h,000h,001h,080h,000h,001h,080h
	db	000h,001h,080h,0f0h,001h,081h,0f0h,001h
	db	087h,000h,001h,08eh,000h,001h,098h,000h
	db	001h,0f0h,000h,001h,0e0h,000h,000h,000h
	db	000h,000h,000h,000h

chr_f8	db	000h,00ch,000h
	db	000h,071h,0c0h,000h,0fbh,0e0h,001h,004h
	db	010h,001h,004h,010h,001h,004h,010h,001h
	db	004h,010h,001h,004h,010h,001h,004h,010h
	db	000h,0fbh,0e0h,000h,071h,0c0h,000h,000h
	db	000h,000h,000h,000h
	
chr_f9	db	000h,00ch,000h
	db	000h,070h,0c0h,000h,0f8h,060h,001h,08ch
	db	030h,001h,004h,010h,001h,004h,010h,001h
	db	004h,010h,001h,004h,010h,001h,08ch,030h
	db	000h,0ffh,0e0h,000h,07fh,0c0h,000h,000h
	db	000h,000h,000h,000h

chr_fa	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_fb	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	000h,000h,000h,000h

chr_fc	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,018h
	db	000h,000h,03ch,000h,000h,05ah,000h,000h
	db	099h,000h,000h,018h,000h,000h,018h,000h
	db	000h,018h,000h,000h,018h,000h,000h,000h
	db	000h,000h,000h,000h

chr_fd	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,010h
	db	000h,000h,020h,000h,000h,040h,000h,000h
	db	0ffh,0f0h,000h,0ffh,0f0h,000h,040h,000h
	db	000h,020h,000h,000h,010h,000h,000h,000h
	db	000h,000h,000h,000h

chr_fe	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,018h
	db	000h,000h,018h,000h,000h,018h,000h,000h
	db	018h,000h,000h,099h,000h,000h,05ah,000h
	db	000h,03ch,000h,000h,018h,000h,000h,000h
	db	000h,000h,000h,000h

chr_ff	db	000h,00ch,000h
	db	000h,000h,000h,000h,000h,000h,000h,000h
	db	080h,000h,000h,040h,000h,000h,020h,000h
	db	0ffh,0f0h,000h,0ffh,0f0h,000h,000h,020h
	db	000h,000h,040h,000h,000h,080h,000h,000h
	db	000h,000h,000h,000h

extrn	add_to_xmit_buff:near
extrn	add_data_to_xmit_buff:near
extrn	send_ctrl_seq_to_printer:near
extrn	printer:near

public	define_thai_char_set
public	define_chars

;===========================================================================
;	Send_data_str
;
;	Input:	DS:SI <-- src string
;		CX <-- string length
;===========================================================================
send_data_str	proc	near
	push	ax
	push	cx
	push	si

	jcxz	sc_ret
	cld
sd_1:
	lodsb
	call	printer
	loop	sd_1
sc_ret:
	pop	si
	pop	cx
	pop	ax
	ret
send_data_str	endp

;===========================================================================
;
;	Define_chars
;
;	Purpose: Download a sequence of thai characters (15 CPI NLQ)
;	Input:	AL <-- first character in sequence
;		AH <-- last character in sequence
;===========================================================================
define_chars	proc	near
	push	ax
	push	bx
	push	cx
	push	dx
	push	si

	mov	dx, ax				;save codes
	lea	bx, assigned_code_tbl		;download char 80h - 85h
	xlat
	mov	[beg_code], al
	mov	al, ah
	xlat
	mov	[end_code], al
	lea	bx, download_cmmd_seq
	call	send_ctrl_seq_to_printer
	mov	bl, dl
	xor	bh, bh
	shl	bx, 1
	mov	si, download_table[bx]
	mov	al, dh
	xor	ah, ah
	xor	dh, dh
	sub	ax, dx
	inc	ax
	mov	bx, [no_dl_data_bytes]
	mul	bx
	mov	cx, ax
	call	send_data_str

	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
define_chars	endp

;===========================================================================
;
;	Define_chars_X
;
;	Purpose: Download a sequence of thai characters (15 CPI NLQ)
;		But put download data in xmit buffer to be sent at a
;		later time.
;	Input:	AL <-- first character in sequence
;		AH <-- last character in sequence
;===========================================================================
define_chars_x	proc	near
	push	ax
	push	bx
	push	cx
	push	dx
	push	si

	mov	dx, ax				;save codes
	lea	bx, assigned_code_tbl		;download char 80h - 85h
	xlat
	mov	[beg_code], al
	mov	al, ah
	xlat
	mov	[end_code], al
	lea	si, download_cmmd_seq
	call	add_to_xmit_buff
	mov	bl, dl
	xor	bh, bh
	shl	bx, 1
	mov	si, download_table[bx]
	mov	al, dh
	xor	ah, ah
	xor	dh, dh
	sub	ax, dx
	inc	ax
	mov	bx, [no_dl_data_bytes]
	mul	bx
	mov	cx, ax
	call	add_data_to_xmit_buff

	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
define_chars_x	endp

;===========================================================================
;
;	Define_thai_char_set
;
;	Purpose: Send data to download thai 15 CPI character set.
;===========================================================================
define_thai_char_set	proc	near
	push	ax
	push	si


	lea	si, select_nlq_seq		;Define a NLQ font.
	call	add_to_xmit_buff

	mov	ah, 85h				;download chars 80h - 85h
	mov	al, 80h
	call	define_chars_x

	mov	ah, 86h				;download char 86h
	mov	al, 86h
	call	define_chars_x

	mov	ah, 89h				;download chars 87h - 89h
	mov	al, 87h
	call	define_chars_x

	mov	ah, 8bh				;download chars 8ah - 8bh
	mov	al, 8ah
	call	define_chars_x

	mov	ah, 8fh				;download chars 8ch - 8fh
	mov	al, 8ch
	call	define_chars_x

	mov	ah, 0dah			;download chars a0h - dah
	mov	al, 0a0h
	call	define_chars_x

	mov	ah, 094h			;download chars 090h - 094h
	mov	al, 090h
	call	define_chars_x

	mov	ah, 0eeh			;download chars 0e0h - 0eeh
	mov	al, 0e0h
	call	define_chars_x

	mov	ah, 0feh			;download chars 0f0h - 0feh
	mov	al, 0f0h
	call	define_chars_x

	pop	si
	pop	ax
	ret
define_thai_char_set	endp

code	ends
	end

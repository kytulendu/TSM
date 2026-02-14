page	60,132
Title	V-TPDATA.ASM --- THAI VIDEO DATA MODULE for TGA PLUS.
;============================================================================
;
;
;	Program : V-TPDATA.ASM
;	Purpose : This module keep data for TGA PLUS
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
;	Compile Method	: MASM V-TPDATA;
;
;============================================================================

include tsm.inc 		;common equates include file.
ifdef debug
include	v-tpdata.pub
endif

public	mono_attr_table_tgap
public	print_screen_table_tgap
public	enchance_disp_table_tgap

code		segment public para 'code'
		assume	cs:code,ds:code

;==============================================================================
;
;	Video attribute table
;
;==============================================================================
mono_attr_table_tgap	label	byte

		db	MR_BLANK		;00 NUL	 Non-Display
		db	MR_UNDL			;01 SOH	 Underline
		db	MR_NORM			;02 STX	 Normal
		db	MR_NORM			;03 EXT	 Normal
		db	MR_NORM			;04 EOT	 Normal
		db	MR_NORM			;05 ENQ	 Normal
		db	MR_NORM			;06 ACK	 Normal
		db	MR_NORM			;07 BEL	 Normal
		db	MR_BLANK		;08 BS	 Non-Display
		db	MR_HINT+MR_UNDL		;09 HT	 High Intensity + Underline
		db	MR_HINT			;0A LF	 High Intensity
		db	MR_HINT			;0B VT	 High Intensity
		db	MR_HINT			;0C FF	 High Intensity
		db	MR_HINT			;0D CR	 High Intensity
		db	MR_HINT			;0E SO	 High Intensity
		db	MR_HINT			;0F SI	 High Intensity
		db	MR_NORM			;10 DLE	 Normal
		db	MR_UNDL			;11 DC1	 Underline
		db	MR_NORM			;12 DC2  Normal
		db	MR_NORM			;13 DC3	 Normal
		db	MR_NORM			;14 DC4	 Normal
		db	MR_NORM			;15 NAK	 Normal
		db	MR_NORM			;16 SYN	 Normal
		db	MR_NORM			;17 ETB	 Normal
		db	MR_HINT			;18 CAN	 High Intensity
		db	MR_HINT+MR_UNDL		;19 EM	 High Intensity + Underline
		db	MR_HINT			;1A SUB	 High Intensity
		db	MR_HINT			;1B ESC	 High Intensity
		db	MR_HINT			;1C FS	 High Intensity
		db	MR_HINT			;1D GS	 High Intensity
		db	MR_HINT			;1E RS	 High Intensity
		db	MR_HINT			;1F US	 High Intensity
		db	MR_NORM			;20 SP	 Normal
		db	MR_UNDL			;21 !	 Underline
		db	MR_NORM			;22 "	 Normal
		db	MR_NORM			;23 #	 Normal
		db	MR_NORM			;24 $	 Normal
		db	MR_NORM			;25 %	 Normal
		db	MR_NORM			;26 &	 Normal
		db	MR_NORM			;27 '	 Normal
		db	MR_HINT			;28 (	 High Intensity
		db	MR_HINT+MR_UNDL		;29 )	 High Intensity + Underline
		db	MR_HINT			;2A *	 High Intensity
		db	MR_HINT			;2B +	 High Intensity
		db	MR_HINT			;2C ,	 High Intensity
		db	MR_HINT			;2D -	 High Intensity
		db	MR_HINT			;2E .	 High Intensity
		db	MR_HINT			;2F /	 High Intensity
		db	MR_NORM			;30 0	 Normal
		db	MR_UNDL			;31 1	 Underline
		db	MR_NORM			;32 2	 Normal
		db	MR_NORM			;33 3	 Normal
		db	MR_NORM			;34 4	 Normal
		db	MR_NORM			;35 5	 Normal
		db	MR_NORM			;36 6	 Normal
		db	MR_NORM			;37 7	 Normal
		db	MR_HINT			;38 8	 High Intensity
		db	MR_HINT+MR_UNDL		;39 9	 High Intensity + Underline
		db	MR_HINT			;3A :	 High Intensity
		db	MR_HINT			;3B ;	 High Intensity
		db	MR_HINT			;3C <	 High Intensity
		db	MR_HINT			;3D =	 High Intensity
		db	MR_HINT			;3E >	 High Intensity
		db	MR_HINT			;3F ?	 High Intensity
		db	MR_NORM			;40 @	 Normal
		db	MR_UNDL			;41 A	 Underline
		db	MR_NORM			;42 B	 Normal
		db	MR_NORM			;43 C	 Normal
		db	MR_NORM			;44 D	 Normal
		db	MR_NORM			;45 E	 Normal
		db	MR_NORM			;46 F	 Normal
		db	MR_NORM			;47 G	 Normal
		db	MR_HINT			;48 H	 High Intensity
		db	MR_HINT+MR_UNDL		;49 I	 High Intensity + Underline
		db	MR_HINT			;4A J	 High Intensity
		db	MR_HINT			;4B K	 High Intensity
		db	MR_HINT			;4C L	 High Intensity
		db	MR_HINT			;4D M	 High Intensity
		db	MR_HINT			;4E N	 High Intensity
		db	MR_HINT			;4F O	 High Intensity
		db	MR_NORM			;50 P	 Normal
		db	MR_UNDL			;51 Q	 Underline
		db	MR_NORM			;52 R	 Normal
		db	MR_NORM			;53 S	 Normal
		db	MR_NORM			;54 T	 Normal
		db	MR_NORM			;55 U	 Normal
		db	MR_NORM			;56 V	 Normal
		db	MR_NORM			;57 W	 Normal
		db	MR_HINT			;58 X	 High Intensity
		db	MR_HINT+MR_UNDL		;59 Y	 High Intensity + Underline
		db	MR_HINT			;5A Z	 High Intensity
		db	MR_HINT			;5B [	 High Intensity
		db	MR_HINT			;5C \	 High Intensity
		db	MR_HINT			;5D ]	 High Intensity
		db	MR_HINT			;5E ^	 High Intensity
		db	MR_HINT			;5F _	 High Intensity
		db	MR_NORM			;60 `	 Normal
		db	MR_UNDL			;61 a	 Underline
		db	MR_NORM			;62 b	 Normal
		db	MR_NORM			;63 c	 Normal
		db	MR_NORM			;64 d	 Normal
		db	MR_NORM			;65 e	 Normal
		db	MR_NORM			;66 f	 Normal
		db	MR_NORM			;67 g	 Normal
		db	MR_HINT			;68 h	 High Intensity
		db	MR_HINT+MR_UNDL		;69 i	 High Intensity + Underline
		db	MR_HINT			;6A j	 High Intensity
		db	MR_HINT			;6B k	 High Intensity
		db	MR_HINT			;6C l	 High Intensity
		db	MR_HINT			;6D m	 High Intensity
		db	MR_HINT			;6E n	 High Intensity
		db	MR_HINT			;6F o	 High Intensity
		db	MR_REVS			;70 p	 Reverse Video
		db	MR_UNDL			;71 q	 Underline
		db	MR_NORM			;72 r	 Normal
		db	MR_NORM			;73 s	 Normal
		db	MR_NORM			;74 t	 Normal
		db	MR_NORM			;75 u	 Normal
		db	MR_NORM			;76 v	 Normal
		db	MR_NORM			;77 w	 Normal
		db	MR_REVS			;78 x	 Reverse Video
		db	MR_HINT+MR_UNDL		;79 y	 High Intensity + Underline
		db	MR_HINT			;7A z	 High Intensity
		db	MR_HINT			;7B {	 High Intensity
		db	MR_HINT			;7C |	 High Intensity
		db	MR_HINT			;7D }	 High Intensity
		db	MR_HINT			;7E ~	 High Intensity
		db	MR_HINT			;7F DEL	 High Intensity
		db	MR_BLANK		;80 Ä	 Non-Display
		db	MR_UNDL			;81 Å	 Underline
		db	MR_NORM			;82 Ç	 Normal
		db	MR_NORM			;83 É	 Normal
		db	MR_NORM			;84 Ñ	 Normal
		db	MR_NORM			;85 Ö	 Normal
		db	MR_NORM			;86 Ü	 Normal
		db	MR_NORM			;87 á	 Normal
		db	MR_BLANK		;88 à	 Non-Display
		db	MR_HINT+MR_UNDL		;89 â	 High Intensity + Underline
		db	MR_HINT			;8A ä	 High Intensity
		db	MR_HINT			;8B ã	 High Intensity
		db	MR_HINT			;8C å	 High Intensity
		db	MR_HINT			;8D ç	 High Intensity
		db	MR_HINT			;8E é	 High Intensity
		db	MR_HINT			;8F è	 High Intensity
		db	MR_NORM			;90 ê	 Normal
		db	MR_UNDL			;91 ë	 Underline
		db	MR_NORM			;92 í	 Normal
		db	MR_NORM			;93 ì	 Normal
		db	MR_NORM			;94 î	 Normal
		db	MR_NORM			;95 ï	 Normal
		db	MR_NORM			;96 ñ	 Normal
		db	MR_NORM			;97 ó	 Normal
		db	MR_HINT			;98 ò	 High Intensity
		db	MR_HINT+MR_UNDL		;99 ô	 High Intensity + Underline
		db	MR_HINT			;9A ö	 High Intensity
		db	MR_HINT			;9B õ	 High Intensity
		db	MR_HINT			;9C ú	 High Intensity
		db	MR_HINT			;9D ù	 High Intensity
		db	MR_HINT			;9E û	 High Intensity
		db	MR_HINT			;9F ü	 High Intensity
		db	MR_NORM			;A0 †	 Normal
		db	MR_UNDL			;A1 °	 Underline
		db	MR_NORM			;A2 ¢	 Normal
		db	MR_NORM			;A3 £	 Normal
		db	MR_NORM			;A4 §	 Normal
		db	MR_NORM			;A5 •	 Normal
		db	MR_NORM			;A6 ¶	 Normal
		db	MR_NORM			;A7 ß	 Normal
		db	MR_HINT			;A8 ®	 High Intensity
		db	MR_HINT+MR_UNDL		;A9 ©	 High Intensity + Underline
		db	MR_HINT			;AA ™	 High Intensity
		db	MR_HINT			;AB ´	 High Intensity
		db	MR_HINT			;AC ¨	 High Intensity
		db	MR_HINT			;AD ≠	 High Intensity
		db	MR_HINT			;AE Æ	 High Intensity
		db	MR_HINT			;AF Ø	 High Intensity
		db	MR_NORM			;B0 ∞	 Normal
		db	MR_UNDL			;B1 ±	 Underline
		db	MR_NORM			;B2 ≤	 Normal
		db	MR_NORM			;B3 ≥	 Normal
		db	MR_NORM			;B4 ¥	 Normal
		db	MR_NORM			;B5 µ	 Normal
		db	MR_NORM			;B6 ∂	 Normal
		db	MR_NORM			;B7 ∑	 Normal
		db	MR_HINT			;B8 ∏	 High Intensity
		db	MR_HINT+MR_UNDL		;B9 π	 High Intensity + Underline
		db	MR_HINT			;BA ∫	 High Intensity
		db	MR_HINT			;BB ª	 High Intensity
		db	MR_HINT			;BC º	 High Intensity
		db	MR_HINT			;BD Ω	 High Intensity
		db	MR_HINT			;BE æ	 High Intensity
		db	MR_HINT			;BF ø	 High Intensity
		db	MR_NORM			;C0 ¿	 Normal
		db	MR_UNDL			;C1 ¡	 Underline
		db	MR_NORM			;C2 ¬	 Normal
		db	MR_NORM			;C3 √	 Normal
		db	MR_NORM			;C4 ƒ	 Normal
		db	MR_NORM			;C5 ≈	 Normal
		db	MR_NORM			;C6 ∆	 Normal
		db	MR_NORM			;C7 «	 Normal
		db	MR_HINT			;C8 »	 High Intensity
		db	MR_HINT+MR_UNDL		;C9 …	 High Intensity + Underline
		db	MR_HINT			;CA  	 High Intensity
		db	MR_HINT			;CB À	 High Intensity
		db	MR_HINT			;CC Ã	 High Intensity
		db	MR_HINT			;CD Õ	 High Intensity
		db	MR_HINT			;CE Œ	 High Intensity
		db	MR_HINT			;CF œ	 High Intensity
		db	MR_NORM			;D0 –	 Normal
		db	MR_UNDL			;D1 —	 Underline
		db	MR_NORM			;D2 “	 Normal
		db	MR_NORM			;D3 ”	 Normal
		db	MR_NORM			;D4 ‘	 Normal
		db	MR_NORM			;D5 ’	 Normal
		db	MR_NORM			;D6 ÷	 Normal
		db	MR_NORM			;D7 ◊	 Normal
		db	MR_HINT			;D8 ÿ	 High Intensity
		db	MR_HINT+MR_UNDL		;D9 Ÿ	 High Intensity + Underline
		db	MR_HINT			;DA ⁄	 High Intensity
		db	MR_HINT			;DB €	 High Intensity
		db	MR_HINT			;DC ‹	 High Intensity
		db	MR_HINT			;DD ›	 High Intensity
		db	MR_HINT			;DE ﬁ	 High Intensity
		db	MR_HINT			;DF ﬂ	 High Intensity
		db	MR_NORM			;E0 ‡	 Normal
		db	MR_UNDL			;E1 ·	 Underline
		db	MR_NORM			;E2 ‚	 Normal
		db	MR_NORM			;E3 „	 Normal
		db	MR_NORM			;E4 ‰	 Normal
		db	MR_NORM			;E5 Â	 Normal
		db	MR_NORM			;E6 Ê	 Normal
		db	MR_NORM			;E7 Á	 Normal
		db	MR_HINT			;E8 Ë	 High Intensity
		db	MR_HINT+MR_UNDL		;E9 È	 High Intensity + Underline
		db	MR_HINT			;EA Í	 High Intensity
		db	MR_HINT			;EB Î	 High Intensity
		db	MR_HINT			;EC Ï	 High Intensity
		db	MR_HINT			;ED Ì	 High Intensity
		db	MR_HINT			;EE Ó	 High Intensity
		db	MR_HINT			;EF Ô	 High Intensity
		db	MR_HINT+MR_REVS		;F0 	 Reverse Video
		db	MR_UNDL			;F1 Ò	 Underline
		db	MR_NORM			;F2 Ú	 Normal
		db	MR_NORM			;F3 Û	 Normal
		db	MR_NORM			;F4 Ù	 Normal
		db	MR_NORM			;F5 ı	 Normal
		db	MR_NORM			;F6 ˆ	 Normal
		db	MR_NORM			;F7 ˜	 Normal
		db	MR_HINT+MR_REVS		;F8 ¯	 Reverse Video
		db	MR_HINT+MR_UNDL		;F9 ˘	 High Intensity + Underline
		db	MR_HINT			;FA ˙	 High Intensity
		db	MR_HINT			;FB ˚	 High Intensity
		db	MR_HINT			;FC ¸	 High Intensity
		db	MR_HINT			;FD ˝	 High Intensity
		db	MR_HINT			;FE ˛	 High Intensity
		db	MR_HINT			;FF	 High Intensity

;==============================================================================
;
;	Thai print screen look up table
;
;==============================================================================
print_screen_table_tgap	label	byte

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
		db	0h		;95 ï
		db	0h		;96 ñ
		db	0h		;97 ó
		db	0h		;98 ò
		db	0adh		;99 ô
		db	0c6h		;9A ö
		db	0b0h		;9B õ
		db	0c4h		;9C ú
		db	0bbh		;9D ù
		db	0bdh		;9E û
		db	0bfh		;9F ü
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

;==============================================================================
;
;	Enchance Display font table
;
;==============================================================================
enchance_disp_table_tgap	label	word

	dw    tfnt_00,tfnt_01,tfnt_02,tfnt_03,tfnt_04,tfnt_05,tfnt_06,tfnt_07
	dw    tfnt_08,tfnt_09,tfnt_0a,tfnt_0b,tfnt_0c,tfnt_0d,tfnt_0e,tfnt_0f

	dw    tfnt_10,tfnt_11,tfnt_12,tfnt_13,tfnt_14,tfnt_15,tfnt_16,tfnt_17
	dw    tfnt_18,tfnt_19,tfnt_1a,tfnt_1b,tfnt_1c,tfnt_1d,tfnt_1e,tfnt_1f

	dw    tfnt_20,tfnt_21,tfnt_22,tfnt_23,tfnt_24,tfnt_25,tfnt_26,tfnt_27
	dw    tfnt_28,tfnt_29,tfnt_2a,tfnt_2b,tfnt_2c,tfnt_2d,tfnt_2e,tfnt_2f

	dw    tfnt_30,tfnt_31,tfnt_32,tfnt_33,tfnt_34,tfnt_35,tfnt_36,tfnt_37
	dw    tfnt_38,tfnt_39,tfnt_3a,tfnt_3b,tfnt_3c,tfnt_3d,tfnt_3e,tfnt_3f

	dw    tfnt_40,tfnt_41,tfnt_42,tfnt_43,tfnt_44,tfnt_45,tfnt_46,tfnt_47
	dw    tfnt_48,tfnt_49,tfnt_4a,tfnt_4b,tfnt_4c,tfnt_4d,tfnt_4e,tfnt_4f

	dw    tfnt_50,tfnt_51,tfnt_52,tfnt_53,tfnt_54,tfnt_55,tfnt_56,tfnt_57
	dw    tfnt_58,tfnt_59,tfnt_5a,tfnt_5b,tfnt_5c,tfnt_5d,tfnt_5e,tfnt_5f

	dw    tfnt_60,tfnt_61,tfnt_62,tfnt_63,tfnt_64,tfnt_65,tfnt_66,tfnt_67
	dw    tfnt_68,tfnt_69,tfnt_6a,tfnt_6b,tfnt_6c,tfnt_6d,tfnt_6e,tfnt_6f

	dw    tfnt_70,tfnt_71,tfnt_72,tfnt_73,tfnt_74,tfnt_75,tfnt_76,tfnt_77
	dw    tfnt_78,tfnt_79,tfnt_7a,tfnt_7b,tfnt_7c,tfnt_7d,tfnt_7e,tfnt_7f

	dw    tfnt_80,tfnt_81,tfnt_82,tfnt_83,tfnt_84,tfnt_85,tfnt_86,tfnt_87
	dw    tfnt_88,tfnt_89,tfnt_8a,tfnt_8b,tfnt_8c,tfnt_8d,tfnt_8e,tfnt_8f

	dw    tfnt_90,tfnt_91,tfnt_92,tfnt_93,tfnt_94,tfnt_95,tfnt_96,tfnt_97
	dw    tfnt_98,tfnt_99,tfnt_9a,tfnt_9b,tfnt_9c,tfnt_9d,tfnt_9e,tfnt_9f

	dw    tfnt_a0,tfnt_a1,tfnt_a2,tfnt_a3,tfnt_a4,tfnt_a5,tfnt_a6,tfnt_a7
	dw    tfnt_a8,tfnt_a9,tfnt_aa,tfnt_ab,tfnt_ac,tfnt_ad,tfnt_ae,tfnt_af

	dw    tfnt_b0,tfnt_b1,tfnt_b2,tfnt_b3,tfnt_b4,tfnt_b5,tfnt_b6,tfnt_b7
	dw    tfnt_b8,tfnt_b9,tfnt_ba,tfnt_bb,tfnt_bc,tfnt_bd,tfnt_be,tfnt_bf

	dw    tfnt_c0,tfnt_c1,tfnt_c2,tfnt_c3,tfnt_c4,tfnt_c5,tfnt_c6,tfnt_c7
	dw    tfnt_c8,tfnt_c9,tfnt_ca,tfnt_cb,tfnt_cc,tfnt_cd,tfnt_ce,tfnt_cf

	dw    tfnt_d0,tfnt_d1,tfnt_d2,tfnt_d3,tfnt_d4,tfnt_d5,tfnt_d6,tfnt_d7
	dw    tfnt_d8,tfnt_d9,tfnt_da,tfnt_db,tfnt_dc,tfnt_dd,tfnt_de,tfnt_df

	dw    tfnt_e0,tfnt_e1,tfnt_e2,tfnt_e3,tfnt_e4,tfnt_e5,tfnt_e6,tfnt_e7
	dw    tfnt_e8,tfnt_e9,tfnt_ea,tfnt_eb,tfnt_ec,tfnt_ed,tfnt_ee,tfnt_ef

	dw    tfnt_f0,tfnt_f1,tfnt_f2,tfnt_f3,tfnt_f4,tfnt_f5,tfnt_f6,tfnt_f7
	dw    tfnt_f8,tfnt_f9,tfnt_fa,tfnt_fb,tfnt_fc,tfnt_fd,tfnt_fe,tfnt_ff

tfnt_00 label	byte
tfnt_01 label	byte
tfnt_02 label	byte
tfnt_03 label	byte
tfnt_04 label	byte
tfnt_05 label	byte
tfnt_06 label	byte
tfnt_07 label	byte
tfnt_08 label	byte
tfnt_09 label	byte
tfnt_0a label	byte
tfnt_0b label	byte
tfnt_0c label	byte
tfnt_0d label	byte
tfnt_0e label	byte
tfnt_0f label	byte
tfnt_10 label	byte
tfnt_11 label	byte
tfnt_12 label	byte
tfnt_13 label	byte
tfnt_14 label	byte
tfnt_15 label	byte
tfnt_16 label	byte
tfnt_17 label	byte
tfnt_18 label	byte
tfnt_19 label	byte
tfnt_1a label	byte
tfnt_1b label	byte
tfnt_1c label	byte
tfnt_1d label	byte
tfnt_1e label	byte
tfnt_1f label	byte
tfnt_20 label	byte
; Note: this portion is used for simulate hidden attribute for RAM FONT
; Don't delete it
	db	020h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_21 label	byte
tfnt_22 label	byte
tfnt_23 label	byte
tfnt_24 label	byte
	db	020h,RMF_4
	db	024h,RMF_4
	db	020h,RMF_4

tfnt_25 label	byte
tfnt_26 label	byte
tfnt_27 label	byte
tfnt_28 label	byte
tfnt_29 label	byte
tfnt_2a label	byte
tfnt_2b label	byte
tfnt_2c label	byte
tfnt_2d label	byte
tfnt_2e label	byte
tfnt_2f label	byte
tfnt_30 label	byte
tfnt_31 label	byte
tfnt_32 label	byte
tfnt_33 label	byte
tfnt_34 label	byte
tfnt_35 label	byte
tfnt_36 label	byte
tfnt_37 label	byte
tfnt_38 label	byte
tfnt_39 label	byte
tfnt_3a label	byte
tfnt_3b label	byte
tfnt_3c label	byte
tfnt_3d label	byte
tfnt_3e label	byte
tfnt_3f label	byte
tfnt_40 label	byte
tfnt_41 label	byte
tfnt_42 label	byte
tfnt_43 label	byte
tfnt_44 label	byte
tfnt_45 label	byte
tfnt_46 label	byte
tfnt_47 label	byte
tfnt_48 label	byte
tfnt_49 label	byte
tfnt_4a label	byte
tfnt_4b label	byte
tfnt_4c label	byte
tfnt_4d label	byte
tfnt_4e label	byte
tfnt_4f label	byte
tfnt_50 label	byte
tfnt_51 label	byte
	db	020h,RMF_4
	db	051h,RMF_4
	db	020h,RMF_4

tfnt_52 label	byte
tfnt_53 label	byte
tfnt_54 label	byte
tfnt_55 label	byte
tfnt_56 label	byte
tfnt_57 label	byte
tfnt_58 label	byte
tfnt_59 label	byte
tfnt_5a label	byte
tfnt_5b label	byte
tfnt_5c label	byte
tfnt_5d label	byte
tfnt_5e label	byte
tfnt_5f label	byte
tfnt_60 label	byte
tfnt_61 label	byte
tfnt_62 label	byte
tfnt_63 label	byte
tfnt_64 label	byte
tfnt_65 label	byte
tfnt_66 label	byte
tfnt_67 label	byte
	db	020h,RMF_4
	db	067h,RMF_4
	db	020h,RMF_4

tfnt_68 label	byte
tfnt_69 label	byte
tfnt_6a label	byte
	db	020h,RMF_4
	db	06ah,RMF_4
	db	020h,RMF_4

tfnt_6b label	byte
tfnt_6c label	byte
tfnt_6d label	byte
tfnt_6e label	byte
tfnt_6f label	byte
tfnt_70 label	byte
	db	020h,RMF_4
	db	070h,RMF_4
	db	020h,RMF_4

tfnt_71 label	byte
	db	020h,RMF_4
	db	071h,RMF_4
	db	020h,RMF_4

tfnt_72 label	byte
tfnt_73 label	byte
tfnt_74 label	byte
tfnt_75 label	byte
tfnt_76 label	byte
tfnt_77 label	byte
tfnt_78 label	byte
tfnt_79 label	byte
	db	020h,RMF_4
	db	079h,RMF_4
	db	020h,RMF_4

tfnt_7a label	byte
tfnt_7b label	byte
tfnt_7c label	byte
tfnt_7d label	byte
tfnt_7e label	byte
tfnt_7f label	byte
tfnt_80 label	byte
	db	080h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_81 label	byte
	db	081h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_82 label	byte
	db	082h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_83 label	byte
	db	083h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_84 label	byte
	db	084h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_85 label	byte
	db	085h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_86 label	byte
	db	086h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_87 label	byte
	db	087h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_88 label	byte
	db	088h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_89 label	byte
	db	089h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_8a label	byte
	db	08ah,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_8b label	byte
	db	08bh,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_8c label	byte
	db	08ch,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_8d label	byte
	db	08dh,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_8e label	byte
	db	08eh,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_8f label	byte
	db	08fh,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_90 label	byte
	db	090h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_91 label	byte
	db	091h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_92 label	byte
	db	092h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_93 label	byte
	db	093h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4
     
tfnt_94 label	byte
	db	094h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_95 label	byte
	db	0b3h,RMF_0
	db	0b3h,RMF_0
	db	0b3h,RMF_0

tfnt_96 label	byte
	db	020h,RMF_4
	db	0c4h,RMF_0
	db	020h,RMF_4

tfnt_97 label	byte
	db	0b3h,RMF_0
	db	0c5h,RMF_0
	db	0b3h,RMF_0

tfnt_98 label	byte
	db	020h,RMF_4
	db	0dah,RMF_0
	db	0b3h,RMF_0

tfnt_99 label	byte
	db	020h,RMF_4
	db	0bfh,RMF_0
	db	0b3h,RMF_0

tfnt_9a label	byte
	db	0b3h,RMF_0
	db	0c0h,RMF_0
	db	020h,RMF_4

tfnt_9b label	byte
	db	0b3h,RMF_0
	db	0d9h,RMF_0
	db	020h,RMF_4

tfnt_9c label	byte
	db	0b3h,RMF_0
	db	0c3h,RMF_0
	db	0b3h,RMF_0

tfnt_9d label	byte
	db	020h,RMF_4
	db	0c2h,RMF_0
	db	0b3h,RMF_0

tfnt_9e label	byte
	db	0b3h,RMF_0
	db	0b4h,RMF_0
	db	0b3h,RMF_0

tfnt_9f label	byte
	db	0b3h,RMF_0
	db	0c1h,RMF_0
	db	020h,RMF_4

tfnt_a0 label	byte
tfnt_a1 label	byte
tfnt_a2 label	byte
tfnt_a3 label	byte
tfnt_a4 label	byte
tfnt_a5 label	byte
tfnt_a6 label	byte
tfnt_a7 label	byte
tfnt_a8 label	byte
tfnt_a9 label	byte
tfnt_aa label	byte
	db	0fdh,RMF_4
	db	0aah,RMF_4
	db	020h,RMF_4

tfnt_ab label	byte
	db	0fdh,RMF_4
	db	0abh,RMF_4
	db	020h,RMF_4

tfnt_ac label	byte
tfnt_ad label	byte
	db	020h,RMF_4
	db	099h,RMF_4
	db	090h,RMF_4

tfnt_ae label	byte
	db	020h,RMF_4
	db	09ah,RMF_4
	db	091h,RMF_4

tfnt_af label	byte
	db	020h,RMF_4
	db	09ah,RMF_4
	db	092h,RMF_4

tfnt_b0 label	byte
	db	020h,RMF_4
	db	09bh,RMF_4
	db	093h,RMF_4

tfnt_b1 label	byte
tfnt_b2 label	byte
tfnt_b3 label	byte
tfnt_b4 label	byte
tfnt_b5 label	byte
tfnt_b6 label	byte
tfnt_b7 label	byte
tfnt_b8 label	byte
tfnt_b9 label	byte
tfnt_ba label	byte
tfnt_bb label	byte
	db	0fdh,RMF_4
	db	09dh,RMF_4
	db	020h,RMF_4

tfnt_bc label	byte
tfnt_bd label	byte
	db	0fdh,RMF_4
	db	09eh,RMF_4
	db	020h,RMF_4

tfnt_be label	byte
tfnt_bf label	byte
	db	0fdh,RMF_4
	db	09fh,RMF_4
	db	020h,RMF_4

tfnt_c0 label	byte
tfnt_c1 label	byte
tfnt_c2 label	byte
tfnt_c3 label	byte
tfnt_c4 label	byte
	db	020h,RMF_4
	db	09ch,RMF_4
	db	094h,RMF_4

tfnt_c5 label	byte
tfnt_c6 label	byte
	db	020h,RMF_4
	db	09ah,RMF_4
	db	094h,RMF_4

tfnt_c7 label	byte
tfnt_c8 label	byte
	db	0fch,RMF_4
	db	0c8h,RMF_4
	db	020h,RMF_4

tfnt_c9 label	byte
tfnt_ca label	byte
	db	0fch,RMF_4
	db	0cah,RMF_4
	db	020h,RMF_4

tfnt_cb label	byte
tfnt_cc label	byte
	db	0fch,RMF_4
	db	0cch,RMF_4
	db	020h,RMF_4

tfnt_cd label	byte
tfnt_ce label	byte
	db	0fch,RMF_4
	db	0ceh,RMF_4
	db	020h,RMF_4

tfnt_cf label	byte
	db	020h,RMF_4
	db	0cfh,RMF_4
	db	020h,RMF_4

tfnt_d0 label	byte
tfnt_d1 label	byte
	db	0d1h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_d2 label	byte
tfnt_d3 label	byte
	db	0edh,RMF_4
	db	0d2h,RMF_4
	db	020h,RMF_4

tfnt_d4 label	byte
	db	0d4h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_d5 label	byte
	db	0d5h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_d6 label	byte
	db	0d6h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_d7 label	byte
	db	0d7h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_d8 label	byte
	db	020h,RMF_4
	db	020h,RMF_4
	db	0d8h,RMF_4

tfnt_d9 label	byte
	db	020h,RMF_4
	db	020h,RMF_4
	db	0d9h,RMF_4

tfnt_da label	byte
	db	020h,RMF_4
	db	020h,RMF_4
	db	0dah,RMF_4

tfnt_db label	byte
	db	020h,RMF_4
	db	020h,RMF_4
	db	0dbh,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_dc label	byte
	db	020h,RMF_4
	db	0dch,RMF_4
	db	020h,RMF_4

tfnt_dd label	byte
	db	020h,RMF_4
	db	0ddh,RMF_4
	db	020h,RMF_4

tfnt_de label	byte
tfnt_df label	byte
	db	020h,RMF_4
	db	0dfh,RMF_4
	db	020h,RMF_4

tfnt_e0 label	byte
tfnt_e1 label	byte
tfnt_e2 label	byte
	db	0dbh,RMF_4
	db	0deh,RMF_4
	db	020h,RMF_4

tfnt_e3 label	byte
	db	0dch,RMF_4
	db	0deh,RMF_4
	db	020h,RMF_4

tfnt_e4 label	byte
	db	0ddh,RMF_4
	db	0deh,RMF_4
	db	020h,RMF_4

tfnt_e5 label	byte
	db	020h,RMF_4
	db	0e5h,RMF_4
	db	094h,RMF_4

tfnt_e6 label	byte
	db	020h,RMF_4
	db	0e6h,RMF_4
	db	094h,RMF_4

tfnt_e7 label	byte
	db	0e7h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_e8 label	byte
	db	0e8h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_e9 label	byte
	db	0e9h,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_ea label	byte
	db	0eah,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_eb label	byte
	db	0ebh,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_ec label	byte
	db	0ech,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_ed label	byte
	db	0edh,RMF_4
	db	020h,RMF_4
	db	020h,RMF_4

tfnt_ee label	byte
tfnt_ef label	byte
tfnt_f0 label	byte
tfnt_f1 label	byte
tfnt_f2 label	byte
	db	020h,RMF_4
	db	0f2h,RMF_4
	db	020h,RMF_4

tfnt_f3 label	byte
tfnt_f4 label	byte
	db	020h,RMF_4
	db	0f4h,RMF_4
	db	020h,RMF_4

tfnt_f5 label	byte
	db	020h,RMF_4
	db	0f5h,RMF_4
	db	020h,RMF_4

tfnt_f6 label	byte
	db	020h,RMF_4
	db	0f6h,RMF_4
	db	020h,RMF_4

tfnt_f7 label	byte
	db	020h,RMF_4
	db	0f7h,RMF_4
	db	020h,RMF_4

tfnt_f8 label	byte
	db	020h,RMF_4
	db	0f8h,RMF_4
	db	020h,RMF_4

tfnt_f9 label	byte
	db	020h,RMF_4
	db	0f9h,RMF_4
	db	020h,RMF_4

tfnt_fa label	byte
tfnt_fb label	byte
tfnt_fc label	byte
	db	020h,RMF_4
	db	01bh,RMF_4
	db	020h,RMF_4

tfnt_fd label	byte
	db	020h,RMF_4
	db	018h,RMF_4
	db	020h,RMF_4

tfnt_fe label	byte
	db	020h,RMF_4
	db	01ah,RMF_4
	db	020h,RMF_4

tfnt_ff label	byte
	db	020h,RMF_4
	db	019h,RMF_4
	db	020h,RMF_4

code		ends
;
end	



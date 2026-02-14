;*****************************************************************************
;	FILE:	Codetran.INC
;*****************************************************************************

codetrans_name		label	word
		dw	offset TIS_SIC_name	;default dummy
		dw	offset TIS_SIC_name	;1
		dw	offset TIS_988_name	;2
		dw	offset TIS_IBM_name	;3
		dw	offset TIS_IRC_name	;4
		dw	offset OSIC_name	;5
		dw	offset KU1_name		;6
		dw	offset KU2_name		;7
		dw	offset DTM_name		;8
		dw	offset SANYO_name	;9

codetrans_option	label	word
		dw	DEFAULT_OPTION		;default dummy
		dw	DEFAULT_OPTION		;TIS SIC
		dw	DEFAULT_OPTION		;TIS 988
		dw	PO_NO_SPC_EXTENDED	;TIS IBM
		dw	PO_NO_SPC_EXTENDED	;TIS IRC (TIS-08)
		dw	DEFAULT_OPTION		;OLD SIC
		dw	PO_NO_SPC_EXTENDED	;KU 1
		dw	PO_NO_SPC_EXTENDED	;KU 2
		dw	PO_NO_SPC_EXTENDED	;DTM
		dw	DEFAULT_OPTION		;SANYO

TIS_SIC_name	db	'Sahaviriya TISI code',CR,LF,'$'
TIS_988_name	db	'TISI 988-2533 code',CR,LF,'$'
TIS_IBM_name	db	'IBM TISI code',CR,LF,'$'
TIS_IRC_name	db	'Gerneral TISI code (TIS-08)',CR,LF,'$'
OSIC_name	db	'Sahaviriya code (old)',CR,LF,'$'
KU1_name	db	'KU-1 code',CR,LF,'$'
KU2_name	db	'KU-2 code',CR,LF,'$'
DTM_name	db	'DTM code',CR,LF,'$'
SANYO_name	db	'Thai SANYO code',CR,LF,'$'

codetrans_table		label	word
		dw	0			;default dummy
		dw	0			;TIS SIC dummy
		dw	offset SIC_TO_TIS_988	;2
		dw	offset SIC_TO_TIS_IBM	;3
		dw	offset SIC_TO_TIS_IRC	;4
		dw	offset SIC_TO_OSIC	;5
		dw	offset SIC_TO_KU1	;6
		dw	offset SIC_TO_KU2	;7
		dw	offset SIC_TO_DTM	;8
		dw	offset SIC_TO_SANYO	;9


UNDF		EQU	20h
SIC_TO_TIS_988	label	byte
		db	080h,081h,082h,083h,089h,08Ah,08Bh,08Ch	        ;80-87
            	db	08Dh,08Eh,08Fh,090h,091h,092h,093h,094h     	;88-8F
	        db	084h,085h,086h,087h,088h,09Dh,0DBh,0DEh        	;90-97
	    	db	099h,09Ah,09Bh,09Ch,09Eh,0DDh,09Fh,0DCh		;98-9F
	    	db	020h,0A1h,0A2h,0A3h,0A4h,0A5h,0A6h,0A7h		;A0-A7
            	db	0A8h,0A9h,0AAh,0ABh,0ACh,0ADh,0AEh,0AFh		;A8-AF
	    	db	0B0h,0B1h,0B2h,0B3h,0B4h,0B5h,0B6h,0B7h		;B0-B7
	    	db	0B8h,0B9h,0BAh,0BBh,0BCh,0BDh,0BEh,0BFh		;B8-BF
	    	db	0C0h,0C1h,0C2h,0C3h,0C4h,0C5h,0C6h,0C7h		;C0-C7
	    	db	0C8h,0C9h,0CAh,0CBh,0CCh,0CDh,0CEh,0CFh		;C8-CF
		db	0D0h,0D1h,0D2h,0D3h,0D4h,0D5h,0D6h,0D7h		;D0-D7
	    	db	0D8h,0D9h,0DAh,0FCh,0FDh,0FEh,0A0h,0DFh		;D8-DF
	    	db	0E0h,0E1h,0E2h,0E3h,0E4h,0E5h,0E6h,0E7h		;E0-E7
	    	db	0E8h,0E9h,0EAh,0EBh,0ECh,0EDh,0EEh,0EFh		;E8-EF
	    	db	0F0h,0F1h,0F2h,0F3h,0F4h,0F5h,0F6h,0F7h		;F0-F7
	    	db	0F8h,0F9h,0FAh,0FBh,UNDF,UNDF,UNDF,UNDF	        ;F8-FF

SIC_TO_TIS_IBM	label	byte
		db	081h,082h,083h,084h,090h,091h,092h,093h		;80-87
	   	db	095h,096h,097h,098h,09Ah,09Bh,09Ch,09Dh        	;88-8F
	   	db	08Bh,08Ch,08Dh,08Eh,08Fh,07Ch,02Dh,02Bh        	;90-97
	   	db	02Bh,02Bh,02Bh,02Bh,07Ch,02Dh,07Ch,02Dh        	;98-9F
	   	db	0A0h,0A1h,0A2h,0A3h,0A4h,0A5h,0A6h,0A7h		;A0-A7
           	db	0A8h,0A9h,0AAh,0ABh,0ACh,0ADh,0AEh,0AFh		;A8-AF
	   	db	0B0h,0B1h,0B2h,0B3h,0B4h,0B5h,0B6h,0B7h		;B0-B7
	   	db	0B8h,0B9h,0BAh,0BBh,0BCh,0BDh,0BEh,0BFh		;B8-BF
	   	db	0C0h,0C1h,0C2h,0C3h,0C4h,0C5h,0C6h,0C7h		;C0-C7
	   	db	0C8h,0C9h,0CAh,0CBh,0CCh,0CDh,0CEh,0CFh		;C8-CF
	   	db	0D0h,0D1h,0D2h,0D3h,0D4h,0D5h,0D6h,0D7h		;D0-D7
	   	db	0D8h,0D9h,0DAh,0DBh,0DCh,0DDh,0DEh,0DFh 	;D8-DF
	   	db	0E0h,0E1h,0E2h,0E3h,0E4h,0E5h,0E6h,0E7h 	;E0-E7
	   	db	0E8h,0E9h,0EAh,0EBh,0ECh,0EDh,0EEh,0EFh 	;E8-EF
	   	db	0F0h,0F1h,0F2h,0F3h,0F4h,0F5h,0F6h,0F7h		;F0-F7
	   	db	0F8h,0F9h,0FAh,0FBh,0FCh,0FDh,0FEh,0FFh 	;F8-FF

SIC_TO_TIS_IRC	label	byte
		db	092h,093h,094h,095h,09Bh,09Ch,09Dh,09Eh	        ;80-87
            	db	0DBh,0DCh,0DDh,0DEh,0FBh,0FCh,0FDh,0FEh     	;88-8F
	        db	096h,097h,098h,099h,09Ah,084h,085h,08Ah        	;90-97
	    	db	080h,081h,082h,083h,086h,089h,087h,088h		;98-9F
	    	db	0A0h,0A1h,0A2h,0A3h,0A4h,0A5h,0A6h,0A7h		;A0-A7
            	db	0A8h,0A9h,0AAh,0ABh,0ACh,0ADh,0AEh,0AFh		;A8-AF
	    	db	0B0h,0B1h,0B2h,0B3h,0B4h,0B5h,0B6h,0B7h		;B0-B7
	    	db	0B8h,0B9h,0BAh,0BBh,0BCh,0BDh,0BEh,0BFh		;B8-BF
	    	db	0C0h,0C1h,0C2h,0C3h,0C4h,0C5h,0C6h,0C7h		;C0-C7
	    	db	0C8h,0C9h,0CAh,0CBh,0CCh,0CDh,0CEh,0CFh		;C8-CF
		db	0D0h,0D1h,0D2h,0D3h,0D4h,0D5h,0D6h,0D7h		;D0-D7
	    	db	0D8h,0D9h,0DAh,090h,091h,0EEh,09Fh,0DFh		;D8-DF
	    	db	0E0h,0E1h,0E2h,0E3h,0E4h,0E5h,0E6h,0E7h		;E0-E7
	    	db	0E8h,0E9h,0EAh,0EBh,0ECh,0EDh,UNDF,0EFh		;E8-EF
	    	db	0F0h,0F1h,0F2h,0F3h,0F4h,0F5h,0F6h,0F7h		;F0-F7
	    	db	0F8h,0F9h,UNDF,0FAh,08Ch,08Dh,08Eh,08Fh	        ;F8-FF

SIC_TO_OSIC	label	byte
		db	092h,093h,094h,095h,09Bh,09Ch,09Dh,09Eh		;80-87
            	db	0DBh,0DCh,0DDh,0DEh,0FBh,0FCh,0FDh,0FEh     	;88-8F
	        db	096h,097h,098h,099h,09Ah,084h,085h,08Ah        	;90-97
	    	db	080h,081h,082h,083h,086h,089h,087h,088h		;98-9F
	    	db	0A0h,0A1h,0A2h,0A3h,0A4h,0A5h,0A6h,0A7h		;A0-A7
            	db	0A8h,0A9h,0AAh,0ABh,0ACh,0ADh,0AEh,0AFh		;A8-AF
	    	db	0B0h,0B1h,0B2h,0B3h,0B4h,0B5h,0B6h,0B7h		;B0-B7
	    	db	0B8h,0B9h,0BAh,0BBh,0BCh,0BDh,0BEh,0BFh		;B8-BF
	    	db	0C0h,0C1h,0C2h,0C3h,0C4h,0C5h,0C6h,0C7h		;C0-C7
	    	db	0C8h,0C9h,0CAh,0CBh,0CCh,0CDh,0CEh,0CFh		;C8-CF
		db	0D0h,0D1h,0D2h,0D3h,0D4h,0D5h,0D6h,0D7h		;D0-D7
	    	db	0D8h,0D9h,0DAh,0E2h,0E3h,0E4h,09Fh,0DFh		;D8-DF
	    	db	0E0h,0E1h,090h,091h,0EEh,0E5h,0E6h,0E7h		;E0-E7
	    	db	0E8h,0E9h,0EAh,0EBh,0ECh,0EDh,UNDF,0EFh		;E8-EF
	    	db	0F0h,0F1h,0F2h,0F3h,0F4h,0F5h,0F6h,0F7h		;F0-F7
	    	db	0F8h,0F9h,UNDF,0FAh,08Ch,08Dh,08Eh,08Fh    	;F8-FF

SIC_TO_KU1	label	byte
		db	0EAh,0EBh,0ECh,0EDh,0F3h,0F4h,0F5h,0F6h		;80-87
	   	db	0F7h,0F8h,0F9h,0FAh,0FBh,0FCh,0FDh,0FEh		;88-8F
	   	db	0EEh,0EFh,0F0h,0F1h,0F2h,096h,095h,08Fh		;90-97
	   	db	098h,099h,09Ah,09Bh,093h,091h,092h,090h        	;98-9F
	   	db	0A0h,0A1h,0A2h,094h,0A3h,097h,0A4h,0A5h		;A0-A7
           	db	0A6h,0A7h,0A8h,0A9h,0AAh,0ABh,0ACh,0ADh		;A8-AF
	   	db	0AEh,0AFh,0B0h,0B1h,0B2h,0B3h,0B4h,0B5h		;B0-B7
	   	db	0B6h,0B7h,0B8h,0B9h,0BAh,0BBh,0BCh,0BDh		;B8-BF
	   	db	0BEh,0BFh,0C0h,0C1h,0C2h,0C3h,UNDF,0C4h		;C0-C7
	   	db	0C5h,0C6h,0C7h,0C8h,0C9h,0CAh,0CBh,0D6h		;C8-CF
	   	db	0CCh,0DDh,0CEh,0CFh,0D9h,0DAh,0DBh,0DCh		;D0-D7
	   	db	0D7h,0D8h,0E5h,UNDF,UNDF,UNDF,UNDF,UNDF		;D8-DF
	   	db	0D0h,0D1h,0D2h,0D3h,0D4h,0CEh,0D5h,0DFh 	;E0-E7
	   	db	0E0h,0E1h,0E2h,0E3h,0E4h,0DEh,UNDF,UNDF		;E8-EF
	   	db	UNDF,UNDF,UNDF,UNDF,UNDF,UNDF,UNDF,UNDF	        ;F0-F7
	   	db	UNDF,UNDF,UNDF,UNDF,UNDF,UNDF,UNDF,UNDF     	;F8-FF

SIC_TO_KU2	label	byte
		db	0EAh,0EBh,0ECh,0EDh,0F3h,0F4h,0F5h,0F6h		;80-87
	   	db	0F7h,0F8h,0F9h,0FAh,0FBh,0FCh,0FDh,0FEh		;88-8F
	   	db	0EEh,0EFh,0F0h,0F1h,0F2h,084h,085h,08Ah		;90-97
	   	db	080h,081h,082h,083h,086h,089h,087h,088h        	;98-9F
	   	db	0A0h,0A1h,0A2h,09Ah,0A3h,09Bh,0A4h,0A5h		;A0-A7
           	db	0A6h,0A7h,0A8h,0A9h,0AAh,0ABh,0ACh,0ADh		;A8-AF
	   	db	0AEh,0AFh,0B0h,0B1h,0B2h,0B3h,0B4h,0B5h		;B0-B7
	   	db	0B6h,0B7h,0B8h,0B9h,0BAh,0BBh,0BCh,0BDh		;B8-BF
	   	db	0BEh,0BFh,0C0h,0C1h,0C2h,0C3h,0CDh,0C4h		;C0-C7
	   	db	0C5h,0C6h,0C7h,0C8h,0C9h,0CAh,0CBh,0D6h		;C8-CF
	   	db	0CCh,0DDh,0CEh,0CFh,0D9h,0DAh,0DBh,0DCh		;D0-D7
	   	db	0D7h,0D8h,0E5h,09Ch,09Dh,09Eh,09Fh,UNDF		;D8-DF
	   	db	0D0h,0D1h,0D2h,0D3h,0D4h,0CEh,0D5h,0DFh 	;E0-E7
	   	db	0E0h,0E1h,0E2h,0E3h,0E4h,0DEh,UNDF,UNDF		;E8-EF
	   	db	090h,091h,092h,093h,094h,095h,096h,097h	        ;F0-F7
	   	db	098h,099h,UNDF,UNDF,UNDF,UNDF,UNDF,UNDF     	;F8-FF
;
; TIS 08 of NEC nearly equal to TIS IRC
; different only code 8c-8f (arrow char)
; so tell user to use this code
;SIC_TO_TIS08	label	byte
;		db	092h,093h,094h,095h,09Bh,09Ch,09Dh,09Eh		;80-87
;            	db	0DBh,0DCh,0DDh,0DEh,0FBh,0FCh,0FDh,0FEh     	;88-8F
;	        db	096h,097h,098h,099h,09Ah,084h,085h,08Ah        	;90-97
;	    	db	080h,081h,082h,083h,086h,089h,087h,088h		;98-9F
;	    	db	0A0h,0A1h,0A2h,0A3h,0A4h,0A5h,0A6h,0A7h		;A0-A7
;            	db	0A8h,0A9h,0AAh,0ABh,0ACh,0ADh,0AEh,0AFh		;A8-AF
;	    	db	0B0h,0B1h,0B2h,0B3h,0B4h,0B5h,0B6h,0B7h		;B0-B7
;	    	db	0B8h,0B9h,0BAh,0BBh,0BCh,0BDh,0BEh,0BFh		;B8-BF
;	    	db	0C0h,0C1h,0C2h,0C3h,0C4h,0C5h,0C6h,0C7h		;C0-C7
;	    	db	0C8h,0C9h,0CAh,0CBh,0CCh,0CDh,0CEh,0CFh		;C8-CF
;		db	0D0h,0D1h,0D2h,0D3h,0D4h,0D5h,0D6h,0D7h		;D0-D7
;	    	db	0D8h,0D9h,0DAh,090h,091h,0EEh,09Fh,0DFh		;D8-DF
;	    	db	0E0h,0E1h,0E2h,0E3h,0E4h,0E5h,0E6h,0E7h		;E0-E7
;	    	db	0E8h,0E9h,0EAh,0EBh,0ECh,0EDh,UNDF,0EFh		;E8-EF
;	    	db	0F0h,0F1h,0F2h,0F3h,0F4h,0F5h,0F6h,0F7h		;F0-F7
;	    	db	0F8h,0F9h,UNDF,0FAh,UNDF,UNDF,UNDF,UNDF    	;F8-FF

SIC_TO_DTM	label	byte
		db	07Bh,07Ch,07Dh,0E8h,0F3h,0F4h,0F5h,0F6h		;80-87
		db	0F7h,0F8h,0F9h,0FAh,0FBh,0FDh,0FEh,060h     	;88-8F
		db	0E9h,0EAh,0EBh,0F1h,0F2h,0EEh,0EFh,08Fh        	;90-97
		db	0E0h,0E1h,0E2h,0E3h,0E5h,0E7h,0E4h,0E6h		;98-9F
		db	0A0h,0A1h,0A2h,09Ah,0A3h,09Bh,0A4h,0A5h		;A0-A7
		db	0A6h,0A7h,0A8h,0A9h,0AAh,0ABh,0ACh,0ADh		;A8-AF
		db	0AEh,0AFh,0B0h,0B1h,0B2h,0B3h,0B4h,0B5h		;B0-B7
		db	0B6h,0B7h,0B8h,0B9h,0BAh,0BBh,0BCh,0BDh		;B8-BF
		db	0BEh,0BFh,0C0h,0C1h,0C2h,0C3h,0FCh,0C4h		;C0-C7
		db	0C5h,0C6h,0C7h,0C8h,0C9h,0CAh,0CBh,05Dh		;C8-CF
		db	0CCh,0CDh,0CEh,0CFh,0D0h,0D1h,0D2h,0D3h		;D0-D7
		db	0D4h,0D5h,05Eh,UNDF,UNDF,UNDF,UNDF,0F0h		;D8-DF
		db	0D6h,0D7h,0D8h,0D9h,0DAh,0CEh,05Ch,0DFh		;E0-E7
		db	0DBh,0DCh,0DDh,0DEh,05Bh,UNDF,UNDF,UNDF		;E8-EF
		db	090h,091h,092h,093h,094h,095h,096h,097h		;F0-F7
		db	098h,099h,UNDF,UNDF,UNDF,UNDF,UNDF,UNDF    	;F8-FF


SIC_TO_SANYO	label	byte
		db	0F5h,0F6h,0F7h,0F8h,0E7h,0EBh,0EFh,0F3h		;80-87
            	db	0E8h,0ECh,0F0h,0F4h,0E9h,0EDh,0F1h,0F5h     	;88-8F
	        db	0E6h,0EAh,0EEh,0F2h,0FAh,084h,085h,08Ah        	;90-97
	    	db	080h,081h,082h,083h,086h,089h,087h,088h		;98-9F
	    	db	0A0h,0A1h,0A2h,0A3h,0A4h,0A5h,0A6h,0A7h		;A0-A7
            	db	0A8h,0A9h,0AAh,0ABh,0ACh,0ADh,0AEh,0AFh		;A8-AF
	    	db	0B0h,0B1h,0B2h,0B3h,0B4h,0B5h,0B6h,0B7h		;B0-B7
	    	db	0B8h,0B9h,0BAh,0BBh,0BCh,0BDh,0BEh,0BFh		;B8-BF
	    	db	0C0h,0C1h,0C2h,0C3h,0C4h,0C5h,0C6h,0C7h		;C0-C7
	    	db	0C8h,0C9h,0CAh,0CBh,0CCh,0CDh,0CEh,0E5h		;C8-CF
		db	0CFh,0D0h,0D1h,0D2h,0D3h,0D4h,0D5h,0D6h		;D0-D7
	    	db	0D7h,0D8h,UNDF,0FCh,0FDh,0FEh,0FBh,UNDF		;D8-DF
	    	db	0D9h,0DAh,0DBh,0DCh,0DDh,0D1h,0E4h,0E2h		;E0-E7
	    	db	0DEh,0DFh,0E0h,0E1h,0E3h,UNDF,UNDF,UNDF		;E8-EF
	    	db	090h,091h,092h,093h,094h,095h,096h,097h		;F0-F7
	    	db	098h,099h,UNDF,UNDF,UNDF,UNDF,UNDF,UNDF    	;F8-FF


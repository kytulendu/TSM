;*****************************************************************************
;	FILE:	Codetran.INC
;*****************************************************************************
DEFAULT_CODE	=	KU_CODE			;make default=Sperry code
codetrans_name		label	word
		dw	0			;default dummy
		dw	offset NSIC_name
		dw	offset OSIC_name
		dw	offset KU_name
		dw	offset IBM_name
		dw	offset GTIS_name

codetrans_option	label	word
		dw	0			;default dummy
		dw	DEFAULT_OPTION
		dw	DEFAULT_OPTION
		dw	PO_NO_SPC_EXTENDED
		dw	DEFAULT_OPTION
		dw	PO_NO_SPC_EXTENDED

NSIC_name	db	' (Sahaviriya TISI code)',CR,LF,'$'
OSIC_name	db	' (Sahaviriya old code)',CR,LF,'$'
KU_name		db	' (Sperry code)',CR,LF,'$'
IBM_name	db	' (IBM code)',CR,LF,'$'
GTIS_name	db	' (Gerneral TISI code)',CR,LF,'$'

codetrans_table		label	word
		dw	0			;default dummy
		dw	0			;NSIC dummy
		dw	offset SIC_TO_OSIC
		dw	offset SIC_TO_KU
		dw	offset SIC_TO_IBM
		dw	offset SIC_TO_GTIS


UNDF		EQU	20h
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

SIC_TO_KU	label	byte
SIC_TO_SPERRY	label	byte
		db	0FCh,0FDh,0FEh,0FFh,0EBh,0ECh,0EDh,0EEh		;80-87
	   	db	0EFh,0F0h,0F1h,0F2h,0F3h,0F4h,0F5h,0F6h        	;88-8F
	   	db	0E6h,0E7h,0E8h,0E9h,0EAh,089h,08Ah,088h        	;90-97
	   	db	080h,081h,082h,083h,087h,084h,085h,086h        	;98-9F
	   	db	0A0h,0A1h,0A2h,0A3h,0A4h,UNDF,0A5h,0A6h		;A0-A7
           	db	0A7h,0A8h,0A9h,0AAh,0ABh,0ACh,0ADh,0AEh		;A8-AF
	   	db	0AFh,0B0h,0B1h,0B2h,0B3h,0B4h,0B5h,0B6h		;B0-B7
	   	db	0B7h,0B8h,0B9h,0BAh,0BBh,0BCh,0BDh,0BEh		;B8-BF
	   	db	0BFh,0C0h,0C1h,0C2h,0C3h,0C4h,0C5h,0C6h		;C0-C7
	   	db	0C7h,0C8h,0C9h,0CAh,0CBh,0CCh,0CDh,0E4h		;C8-CF
	   	db	0CEh,0CFh,0D0h,0D1h,0D2h,0D3h,0D4h,0D5h		;D0-D7
	   	db	0D6h,0D7h,0F7h,UNDF,UNDF,UNDF,UNDF,UNDF 	;D8-DF
	   	db	0D8h,0D9h,0DAh,0DBh,0DCh,0D0h,0E3h,0E1h 	;E0-E7
	   	db	0DDh,0DEh,0DFh,0E0h,0E2h,0E5h,UNDF,UNDF 	;E8-EF
	   	db	UNDF,UNDF,UNDF,UNDF,UNDF,UNDF,UNDF,UNDF		;F0-F7
	   	db	UNDF,UNDF,UNDF,UNDF,090h,091h,092h,093h 	;F8-FF

SIC_TO_IBM	label	byte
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

SIC_TO_GTIS	label	byte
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

	REM tm start
	tasm /iINC /iINC1 /dPD=DEV /dTPM=LQ1170T ASM\lq1050tb, DEVOBJ\lq1170tb.obj;
	tasm /iINC /iINC1 /dPD=DEV /dTPM=LQ1170T ASM\lq1050tc, DEVOBJ\lq1170tc.obj;
	tasm /iINC /iINC1 /dPD=DEV /dTPM=LQ1170T ASM\lq1050tj, DEVOBJ\lq1170tj.obj;
	tasm /iINC /iINC1 /dPD=DEV /dTPM=LQ1170T ASM\print17t, DEVOBJ\lq1170tp.obj;
	tlink /t /v @DEVLNK\LQ1170T.lnk
	dir DEVEXE
	REM tm stop

	REM tm start
	masm /iINC /iINC1 /dPD=TSM /dTPM=EX800T ASM\ex800tb, TSMOBJ\ex800tb.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=EX800T ASM\ex800tc, TSMOBJ\ex800tc.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=EX800T ASM\lq1050tj, TSMOBJ\ex800tj.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=EX800T ASM\print17t, TSMOBJ\ex800tp.obj;
	link6  @TSMLNK\EX800T.lnk
	exe2bin TSMEXE\EX800T TSMEXE\EX800T.com
	del TSMEXE\EX800T.exe
	masm /iINC /iINC1 /dPD=TSM /dTPM=EX1000T ASM\ex800tb, TSMOBJ\ex1000tb.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=EX1000T ASM\ex800tc, TSMOBJ\ex1000tc.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=EX1000T ASM\lq1050tj, TSMOBJ\ex1000tj.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=EX1000T ASM\print17t, TSMOBJ\ex1000tp.obj;
	link6  @TSMLNK\EX1000T.lnk
	exe2bin TSMEXE\EX1000T TSMEXE\EX1000T.com
	del TSMEXE\EX1000T.exe
	masm /iINC /iINC1 /dPD=TSM /dTPM=FX850T ASM\ex800tb, TSMOBJ\fx850tb.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=FX850T ASM\ex800tc, TSMOBJ\fx850tc.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=FX850T ASM\lq1050tj, TSMOBJ\fx850tj.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=FX850T ASM\print17t, TSMOBJ\fx850tp.obj;
	link6  @TSMLNK\FX850T.lnk
	exe2bin TSMEXE\FX850T TSMEXE\FX850T.com
	del TSMEXE\FX850T.exe
	masm /iINC /iINC1 /dPD=TSM /dTPM=FX1050T ASM\ex800tb, TSMOBJ\fx1050tb.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=FX1050T ASM\ex800tc, TSMOBJ\fx1050tc.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=FX1050T ASM\lq1050tj, TSMOBJ\fx1050tj.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=FX1050T ASM\print17t, TSMOBJ\fx1050tp.obj;
	link6  @TSMLNK\FX1050T.lnk
	exe2bin TSMEXE\FX1050T TSMEXE\FX1050T.com
	del TSMEXE\FX1050T.exe
	masm /iINC /iINC1 /dPD=TSM /dTPM=LX80T ASM\lx80tb, TSMOBJ\lx80tb.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LX80T ASM\lx80tc, TSMOBJ\lx80tc.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LX80T ASM\lq1050tj, TSMOBJ\lx80tj.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LX80T ASM\print17t, TSMOBJ\lx80tp.obj;
	link6  @TSMLNK\LX80T.lnk
	exe2bin TSMEXE\LX80T TSMEXE\LX80T.com
	del TSMEXE\LX80T.exe
	masm /iINC /iINC1 /dPD=TSM /dTPM=LX800T ASM\lx80tb, TSMOBJ\lx800tb.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LX800T ASM\lx80tc, TSMOBJ\lx800tc.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LX800T ASM\lq1050tj, TSMOBJ\lx800tj.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LX800T ASM\print17t, TSMOBJ\lx800tp.obj;
	link6  @TSMLNK\LX800T.lnk
	exe2bin TSMEXE\LX800T TSMEXE\LX800T.com
	del TSMEXE\LX800T.exe
	masm /iINC /iINC1 /dPD=TSM /dTPM=SEIKO_T ASM\seiko_tb, TSMOBJ\seiko_tb.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=SEIKO_T ASM\seiko_tc, TSMOBJ\seiko_tc.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=SEIKO_T ASM\seiko_tj, TSMOBJ\seiko_tj.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=SEIKO_T ASM\print17t, TSMOBJ\seiko_tp.obj;
	link6  @TSMLNK\SEIKO_T.lnk
	exe2bin TSMEXE\SEIKO_T TSMEXE\SEIKO_T.com
	del TSMEXE\SEIKO_T.exe
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ500T ASM\lq1050tb, TSMOBJ\lq500tb.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ500T ASM\lq1050tc, TSMOBJ\lq500tc.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ500T ASM\lq1050tj, TSMOBJ\lq500tj.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ500T ASM\print17t, TSMOBJ\lq500tp.obj;
	link6  @TSMLNK\LQ500T.lnk
	exe2bin TSMEXE\LQ500T TSMEXE\LQ500T.com
	del TSMEXE\LQ500T.exe
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ850T ASM\lq1050tb, TSMOBJ\lq850tb.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ850T ASM\lq1050tc, TSMOBJ\lq850tc.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ850T ASM\lq1050tj, TSMOBJ\lq850tj.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ850T ASM\print17t, TSMOBJ\lq850tp.obj;
	link6  @TSMLNK\LQ850T.lnk
	exe2bin TSMEXE\LQ850T TSMEXE\LQ850T.com
	del TSMEXE\LQ850T.exe
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ1000T ASM\lq1050tb, TSMOBJ\lq1000tb.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ1000T ASM\lq1050tc, TSMOBJ\lq1000tc.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ1000T ASM\lq1050tj, TSMOBJ\lq1000tj.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ1000T ASM\print17t, TSMOBJ\lq1000tp.obj;
	link6  @TSMLNK\LQ1000T.lnk
	exe2bin TSMEXE\LQ1000T TSMEXE\LQ1000T.com
	del TSMEXE\LQ1000T.exe
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ1050T ASM\lq1050tb, TSMOBJ\lq1050tb.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ1050T ASM\lq1050tc, TSMOBJ\lq1050tc.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ1050T ASM\lq1050tj, TSMOBJ\lq1050tj.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ1050T ASM\print17t, TSMOBJ\lq1050tp.obj;
	link6  @TSMLNK\LQ1050T.lnk
	exe2bin TSMEXE\LQ1050T TSMEXE\LQ1050T.com
	del TSMEXE\LQ1050T.exe
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ1170T ASM\lq1050tb, TSMOBJ\lq1170tb.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ1170T ASM\lq1050tc, TSMOBJ\lq1170tc.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ1170T ASM\lq1050tj, TSMOBJ\lq1170tj.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ1170T ASM\print17t, TSMOBJ\lq1170tp.obj;
	link6  @TSMLNK\LQ1170T.lnk
	exe2bin TSMEXE\LQ1170T TSMEXE\LQ1170T.com
	del TSMEXE\LQ1170T.exe
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ1500T ASM\lq1500tb, TSMOBJ\lq1500tb.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ1500T ASM\lq1500tc, TSMOBJ\lq1500tc.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ1500T ASM\lq1500tj, TSMOBJ\lq1500tj.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ1500T ASM\lq1500td, TSMOBJ\lq1500td.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ1500T ASM\print17t, TSMOBJ\lq1500tp.obj;
	link6  @TSMLNK\LQ1500T.lnk
	exe2bin TSMEXE\LQ1500T TSMEXE\LQ1500T.com
	del TSMEXE\LQ1500T.exe
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ2550T ASM\lq1050tb, TSMOBJ\lq2550tb.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ2550T ASM\lq1050tc, TSMOBJ\lq2550tc.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ2550T ASM\lq1050tj, TSMOBJ\lq2550tj.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=LQ2550T ASM\print17t, TSMOBJ\lq2550tp.obj;
	link6  @TSMLNK\LQ2550T.lnk
	exe2bin TSMEXE\LQ2550T TSMEXE\LQ2550T.com
	del TSMEXE\LQ2550T.exe
	masm /iINC /iINC1 /dPD=TSM /dTPM=EPSONLQ ASM\lq1050tb, TSMOBJ\epsonlqb.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=EPSONLQ ASM\lq1050tc, TSMOBJ\epsonlqc.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=EPSONLQ ASM\lq1050tj, TSMOBJ\epsonlqj.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=EPSONLQ ASM\print17t, TSMOBJ\epsonlqp.obj;
	link6  @TSMLNK\EPSONLQ.lnk
	exe2bin TSMEXE\EPSONLQ TSMEXE\EPSONLQ.com
	del TSMEXE\EPSONLQ.exe
	del TSMEXE\EPSONLQt.com
	ren TSMEXE\EPSONLQ.com EPSONLQt.com
	masm /iINC /iINC1 /dPD=TSM /dTPM=EPSONFX ASM\ex800tb, TSMOBJ\epsonfxb.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=EPSONFX ASM\ex800tc, TSMOBJ\epsonfxc.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=EPSONFX ASM\lq1050tj, TSMOBJ\epsonfxj.obj;
	masm /iINC /iINC1 /dPD=TSM /dTPM=EPSONFX ASM\print17t, TSMOBJ\epsonfxp.obj;
	link6  @TSMLNK\EPSONFX.lnk
	exe2bin TSMEXE\EPSONFX TSMEXE\EPSONFX.com
	del TSMEXE\EPSONFX.exe
	del TSMEXE\EPSONFXt.com
	ren TSMEXE\EPSONFX.com EPSONFXt.com
	dir TSMEXE
	REM tm stop

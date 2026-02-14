	tm  start
	masm /iINC /dPD=SIC ASM\v-ft8x16, TSMOBJ\v-ft8x16.obj;
	masm /iINC /dPD=SIC ASM\v-f25buf, TSMOBJ\v-f25buf.obj;
	masm /iINC /dPD=SIC ASM\d-vga, TSMOBJ\d-vga.obj;
	masm /iINC /dPD=SIC ASM\tsm-l, TSMOBJ\tsm-l.obj;
	masm /iINC /dPD=SIC ASM\tsm-e, TSMOBJ\tsm-e.obj;
	masm /iINC /dPD=SIC ASM\tsm&lib, TSMOBJ\tsm&lib.obj;
	masm /iINC /dPD=SIC ASM\tsm-s, TSMOBJ\tsm-s.obj;
	masm /iINC /dPD=SIC ASM\tsm-v, TSMOBJ\tsm-v.obj;
	masm /iINC /dPD=SIC ASM\tsm-k, TSMOBJ\tsm-k.obj;
	masm /iINC /dPD=SIC ASM\tsm-p, TSMOBJ\tsm-p.obj;
	masm /iINC /dPD=SIC ASM\tsm-e2, TSMOBJ\tsm-e2.obj;
	masm /iINC /dPD=SIC ASM\v-vdata, TSMOBJ\v-vdata.obj;
	masm /iINC /dPD=SIC ASM\v-cbios, TSMOBJ\v-cbios.obj;
	masm /iINC /dPD=SIC ASM\v-vbios, TSMOBJ\v-vbios.obj;
	masm /iINC /dPD=SIC ASM\v-cwrite, TSMOBJ\v-cwrite.obj;
	masm /iINC /dPD=SIC ASM\v-vwrite, TSMOBJ\v-vwrite.obj;
	masm /iINC /dPD=SIC ASM\v-thai25, TSMOBJ\v-thai25.obj;
	masm /iINC /dPD=SIC ASM\v-t25rf, TSMOBJ\v-t25rf.obj;
	masm /iINC /dPD=SIC ASM\v-t25ex, TSMOBJ\v-t25ex.obj;
	masm /iINC /dPD=SIC ASM\v-tosx, TSMOBJ\v-tosx.obj;
	masm /iINC /dPD=SIC ASM\v-thairf, TSMOBJ\v-thairf.obj;
	masm /iINC /dPD=SIC ASM\v-trftm, TSMOBJ\v-trftm.obj;
	masm /iINC /dPD=SIC ASM\v-trfex, TSMOBJ\v-trfex.obj;
	masm /iINC /dPD=SIC ASM\v-video, TSMOBJ\v-video.obj;
	masm /iINC /dPD=SIC ASM\v-prtsc, TSMOBJ\v-prtsc.obj;
	masm /iINC /dPD=SIC ASM\v-data, TSMOBJ\v-data.obj;
	masm /iINC /dPD=SIC ASM\tsm-i, TSMOBJ\tsm-i.obj;
	masm /iINC /dPD=SIC ASM\tsm-m, TSMOBJ\SICmain.obj;
	masm /iINC /dPD=SIC ASM\v-fthi25, TSMOBJ\v-fthi25.obj;
	link /exepack @LNK\SICvga.lnk
	masm /iINC /dPD=SIC ASM\d-mcga, TSMOBJ\d-mcga.obj;
	masm /iINC /dPD=SIC ASM\v-mbios, TSMOBJ\v-mbios.obj;
	link /exepack @LNK\SICmcga.lnk
	masm /iINC /dPD=SIC ASM\v-ft8x14, TSMOBJ\v-ft8x14.obj;
	masm /iINC /dPD=SIC ASM\d-ega, TSMOBJ\d-ega.obj;
	masm /iINC /dPD=SIC ASM\v-edata, TSMOBJ\v-edata.obj;
	masm /iINC /dPD=SIC ASM\v-ebios, TSMOBJ\v-ebios.obj;
	masm /iINC /dPD=SIC ASM\v-ewrite, TSMOBJ\v-ewrite.obj;
	masm /iINC /dPD=SIC ASM\v-ft25e, TSMOBJ\v-ft25e.obj;
	link /exepack @LNK\SICega.lnk
	masm /iINC /dPD=SIC ASM\d-lcd, TSMOBJ\d-lcd.obj;
	masm /iINC /dPD=SIC ASM\v-ldata, TSMOBJ\v-ldata.obj;
	masm /iINC /dPD=SIC ASM\v-lbios, TSMOBJ\v-lbios.obj;
	link /exepack @LNK\SIClcd.lnk
	masm /iINC /dPD=SIC ASM\v-fp8x14, TSMOBJ\v-fp8x14.obj;
	masm /iINC /dPD=SIC ASM\v-fttpa, TSMOBJ\v-fttpa.obj;
	masm /iINC /dPD=SIC ASM\v-fttp0, TSMOBJ\v-fttp0.obj;
	masm /iINC /dPD=SIC ASM\v-fttp4, TSMOBJ\v-fttp4.obj;
	masm /iINC /dPD=SIC ASM\d-tgap, TSMOBJ\d-tgap.obj;
	masm /iINC /dPD=SIC ASM\v-tpdata, TSMOBJ\v-tpdata.obj;
	masm /iINC /dPD=SIC ASM\v-tpbios, TSMOBJ\v-tpbios.obj;
	masm /iINC /dPD=SIC ASM\v-tpwrt, TSMOBJ\v-tpwrt.obj;
	link /exepack @LNK\SICtgap.lnk
	masm /iINC /dPD=SIC ASM\d-tga, TSMOBJ\d-tga.obj;
	masm /iINC /dPD=SIC ASM\v-tdata, TSMOBJ\v-tdata.obj;
	masm /iINC /dPD=SIC ASM\v-tbios, TSMOBJ\v-tbios.obj;
	masm /iINC /dPD=SIC ASM\v-twrite, TSMOBJ\v-twrite.obj;
	link /exepack @LNK\SICtga.lnk
	dir SICEXE
	tm  stop

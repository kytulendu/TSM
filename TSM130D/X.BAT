	masm /iINC /dPD=TSM ASM\d-irc, TSMOBJ\d-irc.obj;
	masm /iINC /dPD=TSM ASM\tsm-l, TSMOBJ\tsm-l.obj;
	masm /iINC /dPD=TSM ASM\tsm-e, TSMOBJ\tsm-e.obj;
	masm /iINC /dPD=TSM ASM\tsm&lib, TSMOBJ\tsm&lib.obj;
	masm /iINC /dPD=TSM ASM\tsm-s, TSMOBJ\tsm-s.obj;
	masm /iINC /dPD=TSM ASM\tsm-v, TSMOBJ\tsm-v.obj;
	masm /iINC /dPD=TSM ASM\tsm-k, TSMOBJ\tsm-k.obj;
	masm /iINC /dPD=TSM ASM\tsm-p, TSMOBJ\tsm-p.obj;
	masm /iINC /dPD=TSM ASM\tsm-e2, TSMOBJ\tsm-e2.obj;
	masm /iINC /dPD=TSM ASM\v-idata, TSMOBJ\v-idata.obj;
	masm /iINC /dPD=TSM ASM\v-cbios, TSMOBJ\v-cbios.obj;
	masm /iINC /dPD=TSM ASM\v-ibios, TSMOBJ\v-ibios.obj;
	masm /iINC /dPD=TSM ASM\v-cwrite, TSMOBJ\v-cwrite.obj;
	masm /iINC /dPD=TSM ASM\v-iwrite, TSMOBJ\v-iwrite.obj;
	masm /iINC /dPD=TSM ASM\v-thai25, TSMOBJ\v-thai25.obj;
	masm /iINC /dPD=TSM ASM\v-t25rf, TSMOBJ\v-t25rf.obj;
	masm /iINC /dPD=TSM ASM\v-t25ex, TSMOBJ\v-t25ex.obj;
	masm /iINC /dPD=TSM ASM\v-tosx, TSMOBJ\v-tosx.obj;
	masm /iINC /dPD=TSM ASM\v-tos123, TSMOBJ\v-tos123.obj;
	masm /iINC /dPD=TSM ASM\v-thairf, TSMOBJ\v-thairf.obj;
	masm /iINC /dPD=TSM ASM\v-trftm, TSMOBJ\v-trftm.obj;
	masm /iINC /dPD=TSM ASM\v-trfex, TSMOBJ\v-trfex.obj;
	masm /iINC /dPD=TSM ASM\v-video, TSMOBJ\v-video.obj;
	masm /iINC /dPD=TSM ASM\v-prtsc, TSMOBJ\v-prtsc.obj;
	masm /iINC /dPD=TSM ASM\v-data, TSMOBJ\v-data.obj;
	masm /iINC /dPD=TSM ASM\tsm-i, TSMOBJ\tsm-i.obj;
	masm /iINC /dPD=TSM ASM\tsm-m, TSMOBJ\TSMmain.obj;
	link7 /exepack @LNK\TSMirc.lnk
	masm /iINC /dPD=TSM ASM\v-ft8x16, TSMOBJ\v-ft8x16.obj;
	masm /iINC /dPD=TSM ASM\v-f25buf, TSMOBJ\v-f25buf.obj;
	masm /iINC /dPD=TSM ASM\d-vga, TSMOBJ\d-vga.obj;
	masm /iINC /dPD=TSM ASM\v-vdata, TSMOBJ\v-vdata.obj;
	masm /iINC /dPD=TSM ASM\v-vbios, TSMOBJ\v-vbios.obj;
	masm /iINC /dPD=TSM ASM\v-vwrite, TSMOBJ\v-vwrite.obj;
	masm /iINC /dPD=TSM ASM\v-fthi25, TSMOBJ\v-fthi25.obj;
	link7 /exepack @LNK\TSMvga.lnk
	masm /iINC /dPD=TSM ASM\d-mcga, TSMOBJ\d-mcga.obj;
	masm /iINC /dPD=TSM ASM\v-mbios, TSMOBJ\v-mbios.obj;
	link7 /exepack @LNK\TSMmcga.lnk
	masm /iINC /dPD=TSM ASM\v-ft8x14, TSMOBJ\v-ft8x14.obj;
	masm /iINC /dPD=TSM ASM\d-ega, TSMOBJ\d-ega.obj;
	masm /iINC /dPD=TSM ASM\v-edata, TSMOBJ\v-edata.obj;
	masm /iINC /dPD=TSM ASM\v-ebios, TSMOBJ\v-ebios.obj;
	masm /iINC /dPD=TSM ASM\v-ewrite, TSMOBJ\v-ewrite.obj;
	masm /iINC /dPD=TSM ASM\v-ft25e, TSMOBJ\v-ft25e.obj;
	link7 /exepack @LNK\TSMega.lnk
	masm /iINC /dPD=TSM ASM\d-lcd, TSMOBJ\d-lcd.obj;
	masm /iINC /dPD=TSM ASM\v-ldata, TSMOBJ\v-ldata.obj;
	masm /iINC /dPD=TSM ASM\v-lbios, TSMOBJ\v-lbios.obj;
	link7 /exepack @LNK\TSMlcd.lnk
	masm /iINC /dPD=TSM ASM\v-fp8x14, TSMOBJ\v-fp8x14.obj;
	masm /iINC /dPD=TSM ASM\v-fttpa, TSMOBJ\v-fttpa.obj;
	masm /iINC /dPD=TSM ASM\v-fttp0, TSMOBJ\v-fttp0.obj;
	masm /iINC /dPD=TSM ASM\v-fttp4, TSMOBJ\v-fttp4.obj;
	masm /iINC /dPD=TSM ASM\d-tgap, TSMOBJ\d-tgap.obj;
	masm /iINC /dPD=TSM ASM\v-tpdata, TSMOBJ\v-tpdata.obj;
	masm /iINC /dPD=TSM ASM\v-tpbios, TSMOBJ\v-tpbios.obj;
	masm /iINC /dPD=TSM ASM\v-tpwrt, TSMOBJ\v-tpwrt.obj;
	link7 /exepack @LNK\TSMtgap.lnk
	masm /iINC /dPD=TSM ASM\d-tga, TSMOBJ\d-tga.obj;
	masm /iINC /dPD=TSM ASM\v-tdata, TSMOBJ\v-tdata.obj;
	masm /iINC /dPD=TSM ASM\v-tbios, TSMOBJ\v-tbios.obj;
	masm /iINC /dPD=TSM ASM\v-twrite, TSMOBJ\v-twrite.obj;
	link7 /exepack @LNK\TSMtga.lnk
	dir TSMEXE

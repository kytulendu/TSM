	tm  start
	tasm /iINC /dPD=DEV ASM\v-ft8x16, DEVOBJ\v-ft8x16.obj;
	tasm /iINC /dPD=DEV ASM\v-f25buf, DEVOBJ\v-f25buf.obj;
	tasm /iINC /dPD=DEV ASM\d-vga, DEVOBJ\d-vga.obj;
	tasm /iINC /dPD=DEV ASM\tsm-l, DEVOBJ\tsm-l.obj;
	tasm /iINC /dPD=DEV ASM\tsm-e, DEVOBJ\tsm-e.obj;
	tasm /iINC /dPD=DEV ASM\tsm&lib, DEVOBJ\tsm&lib.obj;
	tasm /iINC /dPD=DEV ASM\tsm-s, DEVOBJ\tsm-s.obj;
	tasm /iINC /dPD=DEV ASM\tsm-v, DEVOBJ\tsm-v.obj;
	tasm /iINC /dPD=DEV ASM\tsm-k, DEVOBJ\tsm-k.obj;
	tasm /iINC /dPD=DEV ASM\tsm-p, DEVOBJ\tsm-p.obj;
	tasm /iINC /dPD=DEV ASM\tsm-e2, DEVOBJ\tsm-e2.obj;
	tasm /iINC /dPD=DEV ASM\v-vdata, DEVOBJ\v-vdata.obj;
	tasm /iINC /dPD=DEV ASM\v-cbios, DEVOBJ\v-cbios.obj;
	tasm /iINC /dPD=DEV ASM\v-vbios, DEVOBJ\v-vbios.obj;
	tasm /iINC /dPD=DEV ASM\v-cwrite, DEVOBJ\v-cwrite.obj;
	tasm /iINC /dPD=DEV ASM\v-vwrite, DEVOBJ\v-vwrite.obj;
	tasm /iINC /dPD=DEV ASM\v-thai25, DEVOBJ\v-thai25.obj;
	tasm /iINC /dPD=DEV ASM\v-t25rf, DEVOBJ\v-t25rf.obj;
	tasm /iINC /dPD=DEV ASM\v-t25ex, DEVOBJ\v-t25ex.obj;
	tasm /iINC /dPD=DEV ASM\v-tosx, DEVOBJ\v-tosx.obj;
	tasm /iINC /dPD=DEV ASM\v-thairf, DEVOBJ\v-thairf.obj;
	tasm /iINC /dPD=DEV ASM\v-trftm, DEVOBJ\v-trftm.obj;
	tasm /iINC /dPD=DEV ASM\v-trfex, DEVOBJ\v-trfex.obj;
	tasm /iINC /dPD=DEV ASM\v-video, DEVOBJ\v-video.obj;
	tasm /iINC /dPD=DEV ASM\v-prtsc, DEVOBJ\v-prtsc.obj;
	tasm /iINC /dPD=DEV ASM\v-data, DEVOBJ\v-data.obj;
	tasm /zi /iINC /dPD=DEV ASM\tsm-i, DEVOBJ\tsm-i.obj;
	tasm /zi /iINC /dPD=DEV ASM\tsm-m, DEVOBJ\DEVmain.obj;
	tasm /iINC /dPD=DEV ASM\v-fthi25, DEVOBJ\v-fthi25.obj;
	tlink  @LNK\DEVvga.lnk
	tasm /iINC /dPD=DEV ASM\d-mcga, DEVOBJ\d-mcga.obj;
	tasm /iINC /dPD=DEV ASM\v-mbios, DEVOBJ\v-mbios.obj;
	tlink  @LNK\DEVmcga.lnk
	tasm /iINC /dPD=DEV ASM\v-ft8x14, DEVOBJ\v-ft8x14.obj;
	tasm /iINC /dPD=DEV ASM\d-ega, DEVOBJ\d-ega.obj;
	tasm /iINC /dPD=DEV ASM\v-edata, DEVOBJ\v-edata.obj;
	tasm /iINC /dPD=DEV ASM\v-ebios, DEVOBJ\v-ebios.obj;
	tasm /iINC /dPD=DEV ASM\v-ewrite, DEVOBJ\v-ewrite.obj;
	tasm /iINC /dPD=DEV ASM\v-ft25e, DEVOBJ\v-ft25e.obj;
	tlink  @LNK\DEVega.lnk
	tasm /iINC /dPD=DEV ASM\d-lcd, DEVOBJ\d-lcd.obj;
	tasm /iINC /dPD=DEV ASM\v-ldata, DEVOBJ\v-ldata.obj;
	tasm /iINC /dPD=DEV ASM\v-lbios, DEVOBJ\v-lbios.obj;
	tlink  @LNK\DEVlcd.lnk
	tasm /iINC /dPD=DEV ASM\v-fp8x14, DEVOBJ\v-fp8x14.obj;
	tasm /iINC /dPD=DEV ASM\v-fttpa, DEVOBJ\v-fttpa.obj;
	tasm /iINC /dPD=DEV ASM\v-fttp0, DEVOBJ\v-fttp0.obj;
	tasm /iINC /dPD=DEV ASM\v-fttp4, DEVOBJ\v-fttp4.obj;
	tasm /iINC /dPD=DEV ASM\d-tgap, DEVOBJ\d-tgap.obj;
	tasm /iINC /dPD=DEV ASM\v-tpdata, DEVOBJ\v-tpdata.obj;
	tasm /iINC /dPD=DEV ASM\v-tpbios, DEVOBJ\v-tpbios.obj;
	tasm /iINC /dPD=DEV ASM\v-tpwrt, DEVOBJ\v-tpwrt.obj;
	tlink  @LNK\DEVtgap.lnk
	tasm /iINC /dPD=DEV ASM\d-tga, DEVOBJ\d-tga.obj;
	tasm /iINC /dPD=DEV ASM\v-tdata, DEVOBJ\v-tdata.obj;
	tasm /iINC /dPD=DEV ASM\v-tbios, DEVOBJ\v-tbios.obj;
	tasm /iINC /dPD=DEV ASM\v-twrite, DEVOBJ\v-twrite.obj;
	tlink  @LNK\DEVtga.lnk
	dir DEVEXE
	tm  stop

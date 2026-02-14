# FILE		tsmsetup.mak
# PROJECT	TSM, SetUp Utility
# UPDATE	1.11 JUL.11/89 -- Vipas s.ps
# SYSTEM	MS-DOS 3.20
# USE		Microsoft MAKE

MSC	= -Gs -Olas -Zp -AM 
# MSC	= -Gs -Od -Zp -AM

tsms_db.obj:	tsms_db.asm
	masm -Mx $*;
	lib tsmsetup -+$*;

tsmsetup.obj:	tsmsetup.c tsmsetup.h tsm'cb.h
	cl  $(MSC) -c tsmsetup.c

tsmsetup.exe:	tsmsetup.obj tsms_db.obj tsmsetup.lib
	link7 tsmsetup.obj+tsms_db.obj,tsmsetup.exe,nul,tsmsetup.lib;

##

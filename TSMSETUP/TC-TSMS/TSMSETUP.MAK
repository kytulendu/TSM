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

tsmsetup.exe:	tsmsetup.c tsmsetup.lib
	nut	-o\tmp\tsmsetup.c -t2,0 tsmsetup.c
	copy	\tmp\tsmsetup.c
	cl	-Fe$*.bin $(MSC) $**
	execut	$*.bin $@

##

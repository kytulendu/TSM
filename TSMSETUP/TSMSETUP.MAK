# FILE		tsmsetup.mak
# PROJECT	TSM, SetUp Utility
# UPDATE	1.11 JUL.11/89 -- Vipas s.ps
# SYSTEM	MS-DOS 3.20
# USE		Microsoft NMAKE

CC = cl
CFLAGS = /Gs /Olas /Zp /AM
#CFLAGS = /Gs /Od /Zp /AM
ASM  = masm
AFLAGS = /Mx /T
#AFLAGS = /Zi
LINKER = link

all: tsmsetup.exe

tsms_db.obj: tsms_db.asm
	$(ASM) $(AFLAGS) $*;

tsmsetup.obj: tsmsetup.c tsmsetup.h tsm'cb.h stddf.h
	$(CC) $(CFLAGS) /c tsmsetup.c

tsmsetup.exe: tsmsetup.obj tsms_db.obj
	$(LINKER) tsmsetup.obj+tsms_db.obj,tsmsetup.exe,nul,tsmsetup.lib;

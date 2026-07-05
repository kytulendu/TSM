# FILE		tsmsetup.mak
# PROJECT	TSM, SetUp Utility
# UPDATE	1.11 JUL.11/89 -- Vipas s.ps
# SYSTEM	MS-DOS 3.20
# USE		Microsoft NMAKE

CC = cl
#CFLAGS = /Gs /Olas /Zp /AL
CFLAGS = /Gs /Olas /Zp /AS
ASM  = masm
#AFLAGS = /Ml /t /DLARGE=1
AFLAGS = /Ml /t
#AFLAGS = /Zi
LINKER = link

all: tsmsetup.exe

cxlat.obj: cxlat.asm
	$(ASM) $(AFLAGS) $*;

tsm_int.obj: tsm_int.asm
	$(ASM) $(AFLAGS) $*;

tsms_db.obj: tsms_db.asm
	$(ASM) $(AFLAGS) $*;

tsmvdo.obj: tsmvdo.asm
	$(ASM) $(AFLAGS) $*;

tnwid.obj: tsml.h stddf.h
	$(CC) $(CFLAGS) /c tnwid.c

tsmsetup.obj: tsmsetup.c tsmsetup.h tsm'cb.h stddf.h
	$(CC) $(CFLAGS) /c tsmsetup.c

tsmsetup.exe: tsmsetup.obj tsmvdo.obj tsms_db.obj tsm_int.obj tnwid.obj cxlat.obj
	$(LINKER) tsmsetup.obj+tsmvdo.obj+tsms_db.obj+tsm_int.obj+tnwid.obj+cxlat.obj,tsmsetup.exe,nul,;

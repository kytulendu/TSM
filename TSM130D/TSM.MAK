# FILE		tsm.mak
# NAME		tsm 1.2 make rule file
# CREATE	March 28, 1990  -- Supoat Satirapiputkun
# UPDATE	August 17, 1990 -- Supoat Satirapiputkun
# Command	nmake /f <make_file>
# Debug Option for nmake
#	/A 	force builds all of targets
#	/N	display the commands from the make file
#	/D	display modification date (debug)
#	/P	display all macro definations
#	
#

!IF "$(PRODUCT)" == ""
!ERROR	this make_file must call from sic.mak, ts.mak or dev.mak
!ENDIF

PASM	= ASM
PINC	= INC
PLNK	= LNK

!IF "$(PRODUCT)" == "SIC"
POBJ	= TSMOBJ
PEXE	= $(PRODUCT)EXE
!ELSE
POBJ	= $(PRODUCT)OBJ
PEXE	= $(PRODUCT)EXE
!ENDIF

# link respond file
FINC_TSM	= tsm.inc
FINC_MSG	= $(PRODUCT)msg.inc

# link respond file
FLNK_IRC	= $(PRODUCT)irc.lnk
FLNK_VGA	= $(PRODUCT)vga.lnk
FLNK_MCGA	= $(PRODUCT)mcga.lnk
FLNK_EGA	= $(PRODUCT)ega.lnk
FLNK_LCD	= $(PRODUCT)lcd.lnk
FLNK_TGAP	= $(PRODUCT)tgap.lnk
FLNK_TGA	= $(PRODUCT)tga.lnk

# use Borland Masm
!IF "$(PRODUCT)" == "DEV"
_ASM		= /i$(PINC)
_DEF		= /dPD=$(PRODUCT)
_LNK		= 
_ASM_OBJ 	= tasm $(_ASM) $(_DEF) $(?R), $@;
_ASM_OBJd 	= tasm /zi $(_ASM) $(_DEF) $(?R), $@;
_OBJ_EXE	= tlink $(_LNK)
# use Microsoft Masm
!ELSE
_ASM		= /i$(PINC)
_DEF		= /dPD=$(PRODUCT)
_LNK		= /exepack
_ASM_OBJ 	= masm $(_ASM) $(_DEF) $(?R), $@;
_ASM_OBJd 	= masm $(_ASM) $(_DEF) $(?R), $@;
_OBJ_EXE	= link7 $(_LNK)
!ENDIF

[MAIN]	:\
	[INIT] \
	$(PEXE)\tsmirc.exe \
	$(PEXE)\tsmvga.exe \
	$(PEXE)\tsmmcga.exe \
	$(PEXE)\tsmega.exe \
	$(PEXE)\tsmlcd.exe \
	$(PEXE)\tsmtgap.exe \
	$(PEXE)\tsmtga.exe \
	[EXIT]

[INIT]	:

[EXIT]	:
	dir $(PEXE)

# note don't change link file order
$(PEXE)\tsmirc.exe	: \
		$(POBJ)\d-irc.obj	$(POBJ)\tsm-l.obj \
		$(POBJ)\tsm-e.obj	$(POBJ)\tsm&lib.obj \
		$(POBJ)\tsm-s.obj	$(POBJ)\tsm-v.obj \
		$(POBJ)\tsm-k.obj	$(POBJ)\tsm-p.obj \
		$(POBJ)\tsm-e2.obj	$(POBJ)\v-idata.obj \
		$(POBJ)\v-cbios.obj	$(POBJ)\v-ibios.obj \
		$(POBJ)\v-cwrite.obj	$(POBJ)\v-iwrite.obj \
		$(POBJ)\v-thai25.obj	$(POBJ)\v-t25rf.obj \
		$(POBJ)\v-t25ex.obj	$(POBJ)\v-tosx.obj \
		$(POBJ)\v-tos123.obj 	\
		$(POBJ)\v-thairf.obj	$(POBJ)\v-trftm.obj \
		$(POBJ)\v-trfex.obj	$(POBJ)\v-video.obj \
		$(POBJ)\v-prtsc.obj	$(POBJ)\v-data.obj \
		$(POBJ)\tsm-i.obj	$(POBJ)\$(PRODUCT)main.obj
	$(_OBJ_EXE) @$(PLNK)\$(FLNK_IRC)

# note don't change link file order
$(PEXE)\tsmbvga.exe	: \
		$(POBJ)\d-bvga.obj	$(POBJ)\tsm-l.obj \
		$(POBJ)\tsm-e.obj	$(POBJ)\tsm&lib.obj \
		$(POBJ)\tsm-s.obj	$(POBJ)\tsm-v.obj \
		$(POBJ)\tsm-k.obj	$(POBJ)\tsm-p.obj \
		$(POBJ)\tsm-e2.obj	$(POBJ)\v-bvdata.obj \
		$(POBJ)\v-cbios.obj	$(POBJ)\v-bvbios.obj \
		$(POBJ)\v-cwrite.obj	$(POBJ)\v-bvwrt.obj \
		$(POBJ)\v-thai25.obj	$(POBJ)\v-t25rf.obj \
		$(POBJ)\v-t25ex.obj	$(POBJ)\v-tosx.obj \
		$(POBJ)\v-tos123.obj 	\
		$(POBJ)\v-thairf.obj	$(POBJ)\v-trftm.obj \
		$(POBJ)\v-trfex.obj	$(POBJ)\v-video.obj \
		$(POBJ)\v-prtsc.obj	$(POBJ)\v-data.obj \
		$(POBJ)\tsm-i.obj	$(POBJ)\$(PRODUCT)main.obj
	$(_OBJ_EXE) @$(PLNK)\$(FLNK_VGA)

# note don't change link file order
$(PEXE)\tsmvga.exe	: \
		$(POBJ)\v-ft8x16.obj	$(POBJ)\v-f25buf.obj \
		$(POBJ)\v-ft8x16.obj	$(POBJ)\v-f25buf.obj \
		$(POBJ)\d-vga.obj	$(POBJ)\tsm-l.obj \
		$(POBJ)\tsm-e.obj	$(POBJ)\tsm&lib.obj \
		$(POBJ)\tsm-s.obj	$(POBJ)\tsm-v.obj \
		$(POBJ)\tsm-k.obj	$(POBJ)\tsm-p.obj \
		$(POBJ)\tsm-e2.obj	$(POBJ)\v-vdata.obj \
		$(POBJ)\v-cbios.obj	$(POBJ)\v-vbios.obj \
		$(POBJ)\v-cwrite.obj	$(POBJ)\v-vwrite.obj \
		$(POBJ)\v-thai25.obj	$(POBJ)\v-t25rf.obj \
		$(POBJ)\v-t25ex.obj	$(POBJ)\v-tosx.obj \
		$(POBJ)\v-tos123.obj 	\
		$(POBJ)\v-thairf.obj	$(POBJ)\v-trftm.obj \
		$(POBJ)\v-trfex.obj	$(POBJ)\v-video.obj \
		$(POBJ)\v-prtsc.obj	$(POBJ)\v-data.obj \
		$(POBJ)\tsm-i.obj	$(POBJ)\$(PRODUCT)main.obj \
		$(POBJ)\v-fthi25.obj
	$(_OBJ_EXE) @$(PLNK)\$(FLNK_VGA)

# note don't change link file order
$(PEXE)\tsmmcga.exe	: \
		$(POBJ)\v-ft8x16.obj	$(POBJ)\v-f25buf.obj \
		$(POBJ)\v-ft8x16.obj	$(POBJ)\v-f25buf.obj \
		$(POBJ)\d-mcga.obj	$(POBJ)\tsm-l.obj \
		$(POBJ)\tsm-e.obj	$(POBJ)\tsm&lib.obj \
		$(POBJ)\tsm-s.obj	$(POBJ)\tsm-v.obj \
		$(POBJ)\tsm-k.obj	$(POBJ)\tsm-p.obj \
		$(POBJ)\tsm-e2.obj	$(POBJ)\v-vdata.obj \
		$(POBJ)\v-cbios.obj	$(POBJ)\v-mbios.obj \
		$(POBJ)\v-cwrite.obj	$(POBJ)\v-vwrite.obj \
		$(POBJ)\v-thai25.obj	$(POBJ)\v-t25rf.obj \
		$(POBJ)\v-t25ex.obj	$(POBJ)\v-tosx.obj \
		$(POBJ)\v-tos123.obj 	\
		$(POBJ)\v-thairf.obj	$(POBJ)\v-trftm.obj \
		$(POBJ)\v-trfex.obj	$(POBJ)\v-video.obj \
		$(POBJ)\v-prtsc.obj	$(POBJ)\v-data.obj \
		$(POBJ)\tsm-i.obj	$(POBJ)\$(PRODUCT)main.obj \
		$(POBJ)\v-fthi25.obj
	$(_OBJ_EXE) @$(PLNK)\$(FLNK_MCGA)

# note don't change link file order
$(PEXE)\tsmega.exe	: \
		$(POBJ)\v-ft8x14.obj	$(POBJ)\v-f25buf.obj \
		$(POBJ)\d-ega.obj	$(POBJ)\tsm-l.obj \
		$(POBJ)\tsm-e.obj 	$(POBJ)\tsm&lib.obj \
		$(POBJ)\tsm-s.obj 	$(POBJ)\tsm-v.obj  \
		$(POBJ)\tsm-k.obj	$(POBJ)\tsm-p.obj  \
		$(POBJ)\tsm-e2.obj	$(POBJ)\v-edata.obj \
		$(POBJ)\v-cbios.obj	$(POBJ)\v-ebios.obj \
		$(POBJ)\v-cwrite.obj	$(POBJ)\v-ewrite.obj \
		$(POBJ)\v-thai25.obj	$(POBJ)\v-t25rf.obj \
		$(POBJ)\v-t25ex.obj	$(POBJ)\v-tosx.obj \
		$(POBJ)\v-tos123.obj 	\
		$(POBJ)\v-thairf.obj	$(POBJ)\v-trftm.obj \
		$(POBJ)\v-trfex.obj	$(POBJ)\v-video.obj \
		$(POBJ)\v-prtsc.obj	$(POBJ)\v-data.obj \
		$(POBJ)\tsm-i.obj	$(POBJ)\$(PRODUCT)main.obj \
		$(POBJ)\v-ft25e.obj
	$(_OBJ_EXE) @$(PLNK)\$(FLNK_EGA)
	
# note don't change link file order
$(PEXE)\tsmlcd.exe	: \
		$(POBJ)\v-ft8x16.obj	$(POBJ)\v-f25buf.obj \
		$(POBJ)\v-ft8x16.obj	$(POBJ)\v-f25buf.obj \
		$(POBJ)\d-lcd.obj	$(POBJ)\tsm-l.obj \
		$(POBJ)\tsm-e.obj	$(POBJ)\tsm&lib.obj \
		$(POBJ)\tsm-s.obj	$(POBJ)\tsm-v.obj \
		$(POBJ)\tsm-k.obj	$(POBJ)\tsm-p.obj \
		$(POBJ)\tsm-e2.obj	$(POBJ)\v-ldata.obj \
		$(POBJ)\v-cbios.obj	$(POBJ)\v-lbios.obj \
		$(POBJ)\v-cwrite.obj	$(POBJ)\v-ewrite.obj \
		$(POBJ)\v-thai25.obj	$(POBJ)\v-t25rf.obj \
		$(POBJ)\v-t25ex.obj	$(POBJ)\v-tosx.obj \
		$(POBJ)\v-tos123.obj 	\
		$(POBJ)\v-thairf.obj	$(POBJ)\v-trftm.obj \
		$(POBJ)\v-trfex.obj	$(POBJ)\v-video.obj \
		$(POBJ)\v-prtsc.obj	$(POBJ)\v-data.obj \
		$(POBJ)\tsm-i.obj	$(POBJ)\$(PRODUCT)main.obj \
		$(POBJ)\v-ft25e.obj
	$(_OBJ_EXE) @$(PLNK)\$(FLNK_LCD)

# note don't change link file order
$(PEXE)\tsmtgap.exe	: \
		$(POBJ)\v-fp8x14.obj	$(POBJ)\v-fttpa.obj \
		$(POBJ)\v-fttp0.obj     $(POBJ)\v-fttp4.obj \
		$(POBJ)\d-tgap.obj	$(POBJ)\tsm-l.obj \
		$(POBJ)\tsm-e.obj	$(POBJ)\tsm&lib.obj \
		$(POBJ)\tsm-s.obj	$(POBJ)\tsm-v.obj \
		$(POBJ)\tsm-k.obj	$(POBJ)\tsm-p.obj \
		$(POBJ)\tsm-e2.obj	$(POBJ)\v-tpdata.obj \
		$(POBJ)\v-cbios.obj	$(POBJ)\v-tpbios.obj \
		$(POBJ)\v-cwrite.obj	$(POBJ)\v-tpwrt.obj \
		$(POBJ)\v-thai25.obj	$(POBJ)\v-t25rf.obj \
		$(POBJ)\v-t25ex.obj	$(POBJ)\v-tosx.obj \
		$(POBJ)\v-tos123.obj 	\
		$(POBJ)\v-thairf.obj	$(POBJ)\v-trftm.obj \
		$(POBJ)\v-trfex.obj	$(POBJ)\v-video.obj \
		$(POBJ)\v-prtsc.obj	$(POBJ)\v-data.obj \
		$(POBJ)\tsm-i.obj	$(POBJ)\$(PRODUCT)main.obj
	$(_OBJ_EXE) @$(PLNK)\$(FLNK_TGAP)

# note don't change link file order
$(PEXE)\tsmtga.exe	: \
		$(POBJ)\d-tga.obj	$(POBJ)\tsm-l.obj \
		$(POBJ)\tsm-e.obj	$(POBJ)\tsm&lib.obj \
		$(POBJ)\tsm-s.obj	$(POBJ)\tsm-v.obj \
		$(POBJ)\tsm-k.obj	$(POBJ)\tsm-p.obj \
		$(POBJ)\tsm-e2.obj	$(POBJ)\v-tdata.obj \
		$(POBJ)\v-cbios.obj	$(POBJ)\v-tbios.obj \
		$(POBJ)\v-cwrite.obj	$(POBJ)\v-twrite.obj \
		$(POBJ)\v-thai25.obj	$(POBJ)\v-t25rf.obj \
		$(POBJ)\v-t25ex.obj	$(POBJ)\v-tosx.obj \
		$(POBJ)\v-tos123.obj 	\
		$(POBJ)\v-thairf.obj	$(POBJ)\v-trftm.obj \
		$(POBJ)\v-trfex.obj	$(POBJ)\v-video.obj \
		$(POBJ)\v-prtsc.obj	$(POBJ)\v-data.obj \
		$(POBJ)\tsm-i.obj	$(POBJ)\$(PRODUCT)main.obj
	$(_OBJ_EXE) @$(PLNK)\$(FLNK_TGA)

# tsm initailize file
$(POBJ)\$(PRODUCT)main.obj	: $(PASM)\tsm-m.asm	; $(_ASM_OBJd)
$(POBJ)\tsm-i.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJd)
$(POBJ)\tsm-l.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)

# tsm entry call file
$(POBJ)\tsm-k.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\tsm-p.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\tsm-s.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\tsm-v.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\tsm-e.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\tsm-e2.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\tsm&lib.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)

# video manager file
$(POBJ)\v-video.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)

# video write method file
$(POBJ)\v-cwrite.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-ewrite.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-twrite.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-vwrite.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-tpwrt.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-bvwrt.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-iwrite.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)

# bios emulation file
$(POBJ)\v-cbios.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-ebios.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-mbios.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-tbios.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-edata.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-vbios.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-tpbios.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-lbios.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-bvbios.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-ibios.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)

# video data file
$(POBJ)\v-data.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-tdata.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-tpdata.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-vdata.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-ldata.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-f25buf.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-bvdata.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-idata.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)

# thai 25 mode control file
$(POBJ)\v-thai25.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-t25ex.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-t25rf.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)

# thai refresh mode control file
$(POBJ)\v-trfex.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-trftm.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-thairf.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)

# TOS video control file
$(POBJ)\v-tosx.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-tos123.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)

# print screen file
$(POBJ)\v-prtsc.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)

# video font file
$(POBJ)\v-ft25e.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-fthi25.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-fe8x16.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-fp8x14.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-ft8x14.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-ft8x16.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-fttpa.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-fttp0.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\v-fttp4.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)

# dummy entry link file
$(POBJ)\d-bvga.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\d-ega.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\d-tga.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\d-tgap.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\d-vga.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\d-mcga.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\d-lcd.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)
$(POBJ)\d-irc.obj	: $(PASM)\$$(@B).asm	; $(_ASM_OBJ)



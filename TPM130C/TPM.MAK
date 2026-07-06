# FILE		tpm.mak
# NAME		tpm 1.2 make rule file
# CREATE	April 4,1990 -- Supoat Satirapiputkun
# Command	nmake /f <make_file>
# Debug Option for nmake
#	/A 	force builds all of targets
#	/N	display the commands from the make file
#	/D	display modification date (debug)
#	/P	display all macro definations
#
#	28/3/91	Add FX100T
#

!IF "$(PRODUCT)" == ""
!ERROR	this make_file must call from sic.mak, tpm.mak or dev.mak
!ENDIF

PASM	= ASM
PINC	= INC
PINC1	= INC1
POBJ	= $(PRODUCT)OBJ
PLNK	= $(PRODUCT)LNK
PEXE	= $(PRODUCT)EXE

# include file
FINC_TSM	= tsm.inc
FINC_TPM	= tpm.inc
FINC_MSG	= $(PRODUCT)msg.inc

_ASM		= /i$(PINC) /i$(PINC1)
_DEF		= /dPD=$(PRODUCT) /dTPM=PRT

# use Borland Masm
!IF "$(PRODUCT)" == "DEV"
_LNK		= /t /v
_ASM_OBJ	= tasm $(_ASM) $(_DEF) $(?R), $@;
_ASM_OBJd 	= tasm /zi /dDEBUG=1 $(_ASM) $(_DEF) $(?R), $@;
_OBJ_EXE1	= tlink $(_LNK) @$(PLNK)\PRT.lnk
# use Microsoft Masm
!ELSE
_LNK		=
_ASM_OBJ 	= masm $(_ASM) $(_DEF) $(?R), $@;
_ASM_OBJd 	= masm $(_ASM) $(_DEF) $(?R), $@;
_OBJ_EXE1	= link $(_LNK) @$(PLNK)\PRT.lnk
_OBJ_EXE2	= exe2bin $(PEXE)\PRT $(PEXE)\PRT.com
_OBJ_EXE3	= del $(PEXE)\PRT.exe
_OBJ_EXE4	= del $(PEXE)\PRTt.com
_OBJ_EXE5	= ren $(PEXE)\PRT.com PRTt.com
!ENDIF

PLST1 =	$(POBJ)\PRTb.obj \
	$(POBJ)\PRTc.obj \
	$(POBJ)\PRTj.obj \
	$(POBJ)\PRTp.obj

PLST2 =	$(POBJ)\PRTb.obj \
	$(POBJ)\PRTc.obj \
	$(POBJ)\PRTj.obj \
	$(POBJ)\PRTd.obj \
	$(POBJ)\PRTp.obj

# make only the list in tsmsetup 1.30c
[MAIN]	:\
	[INIT] \
	$(PEXE)\ex800t.com \
	$(PEXE)\ex1000t.com \
	$(PEXE)\fx850t.com \
	$(PEXE)\fx1050t.com \
	$(PEXE)\lx80t.com \
	$(PEXE)\lx800t.com \
	$(PEXE)\seiko_t.com \
	$(PEXE)\lq500t.com \
	$(PEXE)\lq850t.com \
	$(PEXE)\lq1000t.com \
	$(PEXE)\lq1050t.com \
	$(PEXE)\lq1170t.com \
	$(PEXE)\lq1500t.com \
	$(PEXE)\lq2550t.com \
	$(PEXE)\epsonlqt.com \
	$(PEXE)\epsonfxt.com \
#	$(PEXE)\fx100t.com \
#	$(PEXE)\fx800t.com \
#	$(PEXE)\fx1000t.com \
#	$(PEXE)\lq800t.com \
#	$(PEXE)\lq2500t.com \
    $(PEXE)\bp5780t.com \
    $(PEXE)\bp7800t.com \
    $(PEXE)\neclqt.com \
	[EXIT]

[INIT]	:
	REM tm start

[EXIT]	:
	dir $(PEXE)
	REM tm stop

# ---- EX800T ---------------------------------------------------------------
$(PEXE)\ex800t.com	: $(PLST1:PRT=EX800T)
	$(_OBJ_EXE1:PRT=EX800T)
	$(_OBJ_EXE2:PRT=EX800T)
	$(_OBJ_EXE3:PRT=EX800T)
$(POBJ)\ex800tb.obj	: $(PASM)\ex800tb.asm	; $(_ASM_OBJ:PRT=EX800T)
$(POBJ)\ex800tc.obj	: $(PASM)\ex800tc.asm	; $(_ASM_OBJ:PRT=EX800T)
$(POBJ)\ex800tj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=EX800T)
$(POBJ)\ex800tp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=EX800T)

# ---- EX800TX (No longer compilable) ---------------------------------------
$(PEXE)\ex800tx.com	: $(PLST1:PRT=EX800X)
	$(_OBJ_EXE1:PRT=EX800X)
	$(_OBJ_EXE2:PRT=EX800TX)
	$(_OBJ_EXE3:PRT=EX800TX)
$(POBJ)\ex800xb.obj	: $(PASM)\ex800xb.asm	; $(_ASM_OBJ:PRT=EX800X)
$(POBJ)\ex800xc.obj	: $(PASM)\ex800xc.asm	; $(_ASM_OBJ:PRT=EX800X)
$(POBJ)\ex800xj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=EX800X)
$(POBJ)\ex800xp.obj	: $(PASM)\print17x.asm	; $(_ASM_OBJ:PRT=EX800X)

# ---- EX1000T --------------------------------------------------------------
$(PEXE)\ex1000t.com	: $(PLST1:PRT=EX1000T)
	$(_OBJ_EXE1:PRT=EX1000T)
	$(_OBJ_EXE2:PRT=EX1000T)
	$(_OBJ_EXE3:PRT=EX1000T)
$(POBJ)\ex1000tb.obj	: $(PASM)\ex800tb.asm	; $(_ASM_OBJ:PRT=EX1000T)
$(POBJ)\ex1000tc.obj	: $(PASM)\ex800tc.asm	; $(_ASM_OBJ:PRT=EX1000T)
$(POBJ)\ex1000tj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=EX1000T)
$(POBJ)\ex1000tp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=EX1000T)

# ---- EX1000TX (No longer compilable) --------------------------------------
$(PEXE)\ex1000tx.com	: $(PLST1:PRT=EX1000X)
	$(_OBJ_EXE1:PRT=EX1000X)
	$(_OBJ_EXE2:PRT=EX1000TX)
	$(_OBJ_EXE3:PRT=EX1000TX)
$(POBJ)\ex1000xb.obj	: $(PASM)\ex800xb.asm	; $(_ASM_OBJ:PRT=EX1000X)
$(POBJ)\ex1000xc.obj	: $(PASM)\ex800xc.asm	; $(_ASM_OBJ:PRT=EX1000X)
$(POBJ)\ex1000xj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=EX1000X)
$(POBJ)\ex1000xp.obj	: $(PASM)\print17x.asm	; $(_ASM_OBJ:PRT=EX1000X)

# ---- FX100T ---------------------------------------------------------------
$(PEXE)\fx100t.com	: $(PLST1:PRT=FX100T)
	$(_OBJ_EXE1:PRT=FX100T)
	$(_OBJ_EXE2:PRT=FX100T)
	$(_OBJ_EXE3:PRT=FX100T)
$(POBJ)\fx100tb.obj	: $(PASM)\ex800tb.asm	; $(_ASM_OBJ:PRT=FX100T)
$(POBJ)\fx100tc.obj	: $(PASM)\ex800tc.asm	; $(_ASM_OBJ:PRT=FX100T)
$(POBJ)\fx100tj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=FX100T)
$(POBJ)\fx100tp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=FX100T)

# ---- FX800T --------------------------------------------------------------
$(PEXE)\fx800t.com	: $(PLST1:PRT=FX800T)
	$(_OBJ_EXE1:PRT=FX800T)
	$(_OBJ_EXE2:PRT=FX800T)
	$(_OBJ_EXE3:PRT=FX800T)
$(POBJ)\fx800tb.obj	: $(PASM)\ex800tb.asm	; $(_ASM_OBJ:PRT=FX800T)
$(POBJ)\fx800tc.obj	: $(PASM)\ex800tc.asm	; $(_ASM_OBJ:PRT=FX800T)
$(POBJ)\fx800tj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=FX800T)
$(POBJ)\fx800tp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=FX800T)

# ---- FX850T --------------------------------------------------------------
$(PEXE)\fx850t.com	: $(PLST1:PRT=FX850T)
	$(_OBJ_EXE1:PRT=FX850T)
	$(_OBJ_EXE2:PRT=FX850T)
	$(_OBJ_EXE3:PRT=FX850T)
$(POBJ)\fx850tb.obj	: $(PASM)\ex800tb.asm	; $(_ASM_OBJ:PRT=FX850T)
$(POBJ)\fx850tc.obj	: $(PASM)\ex800tc.asm	; $(_ASM_OBJ:PRT=FX850T)
$(POBJ)\fx850tj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=FX850T)
$(POBJ)\fx850tp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=FX850T)

# ---- FX1000T --------------------------------------------------------------
$(PEXE)\fx1000t.com	: $(PLST1:PRT=FX1000T)
	$(_OBJ_EXE1:PRT=FX1000T)
	$(_OBJ_EXE2:PRT=FX1000T)
	$(_OBJ_EXE3:PRT=FX1000T)
$(POBJ)\fx1000tb.obj	: $(PASM)\ex800tb.asm	; $(_ASM_OBJ:PRT=FX1000T)
$(POBJ)\fx1000tc.obj	: $(PASM)\ex800tc.asm	; $(_ASM_OBJ:PRT=FX1000T)
$(POBJ)\fx1000tj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=FX1000T)
$(POBJ)\fx1000tp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=FX1000T)

# ---- FX1050T --------------------------------------------------------------
$(PEXE)\fx1050t.com	: $(PLST1:PRT=FX1050T)
	$(_OBJ_EXE1:PRT=FX1050T)
	$(_OBJ_EXE2:PRT=FX1050T)
	$(_OBJ_EXE3:PRT=FX1050T)
$(POBJ)\fx1050tb.obj	: $(PASM)\ex800tb.asm	; $(_ASM_OBJ:PRT=FX1050T)
$(POBJ)\fx1050tc.obj	: $(PASM)\ex800tc.asm	; $(_ASM_OBJ:PRT=FX1050T)
$(POBJ)\fx1050tj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=FX1050T)
$(POBJ)\fx1050tp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=FX1050T)

# ---- LX80T --------------------------------------------------------------
$(PEXE)\lx80t.com	: $(PLST1:PRT=LX80T)
	$(_OBJ_EXE1:PRT=LX80T)
	$(_OBJ_EXE2:PRT=LX80T)
	$(_OBJ_EXE3:PRT=LX80T)
$(POBJ)\lx80tb.obj	: $(PASM)\lx80tb.asm	; $(_ASM_OBJ:PRT=LX80T)
$(POBJ)\lx80tc.obj	: $(PASM)\lx80tc.asm	; $(_ASM_OBJ:PRT=LX80T)
$(POBJ)\lx80tj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=LX80T)
$(POBJ)\lx80tp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=LX80T)

# ---- LX800T --------------------------------------------------------------
$(PEXE)\lx800t.com	: $(PLST1:PRT=LX800T)
	$(_OBJ_EXE1:PRT=LX800T)
	$(_OBJ_EXE2:PRT=LX800T)
	$(_OBJ_EXE3:PRT=LX800T)
$(POBJ)\lx800tb.obj	: $(PASM)\lx80tb.asm	; $(_ASM_OBJ:PRT=LX800T)
$(POBJ)\lx800tc.obj	: $(PASM)\lx80tc.asm	; $(_ASM_OBJ:PRT=LX800T)
$(POBJ)\lx800tj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=LX800T)
$(POBJ)\lx800tp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=LX800T)

# ---- SEIKO_T --------------------------------------------------------------
$(PEXE)\seiko_t.com	: $(PLST1:PRT=SEIKO_T)
	$(_OBJ_EXE1:PRT=SEIKO_T)
	$(_OBJ_EXE2:PRT=SEIKO_T)
	$(_OBJ_EXE3:PRT=SEIKO_T)
$(POBJ)\seiko_tb.obj	: $(PASM)\seiko_tb.asm	; $(_ASM_OBJ:PRT=SEIKO_T)
$(POBJ)\seiko_tc.obj	: $(PASM)\seiko_tc.asm	; $(_ASM_OBJ:PRT=SEIKO_T)
$(POBJ)\seiko_tj.obj	: $(PASM)\seiko_tj.asm	; $(_ASM_OBJ:PRT=SEIKO_T)
$(POBJ)\seiko_tp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=SEIKO_T)

# ---- LQ1500T --------------------------------------------------------------
$(PEXE)\lq1500t.com	: $(PLST2:PRT=LQ1500T)
	$(_OBJ_EXE1:PRT=LQ1500T)
	$(_OBJ_EXE2:PRT=LQ1500T)
	$(_OBJ_EXE3:PRT=LQ1500T)
$(POBJ)\lq1500tb.obj	: $(PASM)\lq1500tb.asm	; $(_ASM_OBJ:PRT=LQ1500T)
$(POBJ)\lq1500tc.obj	: $(PASM)\lq1500tc.asm	; $(_ASM_OBJ:PRT=LQ1500T)
$(POBJ)\lq1500tj.obj	: $(PASM)\lq1500tj.asm	; $(_ASM_OBJ:PRT=LQ1500T)
$(POBJ)\lq1500td.obj	: $(PASM)\lq1500td.asm	; $(_ASM_OBJ:PRT=LQ1500T)
$(POBJ)\lq1500tp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=LQ1500T)

# ---- LQ500T --------------------------------------------------------------
$(PEXE)\lq500t.com	: $(PLST1:PRT=LQ500T)
	$(_OBJ_EXE1:PRT=LQ500T)
	$(_OBJ_EXE2:PRT=LQ500T)
	$(_OBJ_EXE3:PRT=LQ500T)
$(POBJ)\lq500tb.obj	: $(PASM)\lq1050tb.asm	; $(_ASM_OBJ:PRT=LQ500T)
$(POBJ)\lq500tc.obj	: $(PASM)\lq1050tc.asm	; $(_ASM_OBJ:PRT=LQ500T)
$(POBJ)\lq500tj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=LQ500T)
$(POBJ)\lq500tp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=LQ500T)

# ---- LQ800T --------------------------------------------------------------
$(PEXE)\lq800t.com	: $(PLST1:PRT=LQ800T)
	$(_OBJ_EXE1:PRT=LQ800T)
	$(_OBJ_EXE2:PRT=LQ800T)
	$(_OBJ_EXE3:PRT=LQ800T)
$(POBJ)\lq800tb.obj	: $(PASM)\lq1050tb.asm	; $(_ASM_OBJ:PRT=LQ800T)
$(POBJ)\lq800tc.obj	: $(PASM)\lq1050tc.asm	; $(_ASM_OBJ:PRT=LQ800T)
$(POBJ)\lq800tj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=LQ800T)
$(POBJ)\lq800tp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=LQ800T)

# ---- LQ850T --------------------------------------------------------------
$(PEXE)\lq850t.com	: $(PLST1:PRT=LQ850T)
	$(_OBJ_EXE1:PRT=LQ850T)
	$(_OBJ_EXE2:PRT=LQ850T)
	$(_OBJ_EXE3:PRT=LQ850T)
$(POBJ)\lq850tb.obj	: $(PASM)\lq1050tb.asm	; $(_ASM_OBJ:PRT=LQ850T)
$(POBJ)\lq850tc.obj	: $(PASM)\lq1050tc.asm	; $(_ASM_OBJ:PRT=LQ850T)
$(POBJ)\lq850tj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=LQ850T)
$(POBJ)\lq850tp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=LQ850T)

# ---- LQ1000T --------------------------------------------------------------
$(PEXE)\lq1000t.com	: $(PLST1:PRT=LQ1000T)
	$(_OBJ_EXE1:PRT=LQ1000T)
	$(_OBJ_EXE2:PRT=LQ1000T)
	$(_OBJ_EXE3:PRT=LQ1000T)
$(POBJ)\lq1000tb.obj	: $(PASM)\lq1050tb.asm	; $(_ASM_OBJ:PRT=LQ1000T)
$(POBJ)\lq1000tc.obj	: $(PASM)\lq1050tc.asm	; $(_ASM_OBJ:PRT=LQ1000T)
$(POBJ)\lq1000tj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=LQ1000T)
$(POBJ)\lq1000tp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=LQ1000T)

# ---- LQ1050T --------------------------------------------------------------
$(PEXE)\lq1050t.com	: $(PLST1:PRT=LQ1050T)
	$(_OBJ_EXE1:PRT=LQ1050T)
	$(_OBJ_EXE2:PRT=LQ1050T)
	$(_OBJ_EXE3:PRT=LQ1050T)
$(POBJ)\lq1050tb.obj	: $(PASM)\lq1050tb.asm	; $(_ASM_OBJ:PRT=LQ1050T)
$(POBJ)\lq1050tc.obj	: $(PASM)\lq1050tc.asm	; $(_ASM_OBJ:PRT=LQ1050T)
$(POBJ)\lq1050tj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=LQ1050T)
$(POBJ)\lq1050tp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=LQ1050T)

# ---- LQ2500T --------------------------------------------------------------
$(PEXE)\lq2500t.com	: $(PLST1:PRT=LQ2500T)
	$(_OBJ_EXE1:PRT=LQ2500T)
	$(_OBJ_EXE2:PRT=LQ2500T)
	$(_OBJ_EXE3:PRT=LQ2500T)
$(POBJ)\lq2500tb.obj	: $(PASM)\lq1050tb.asm	; $(_ASM_OBJ:PRT=LQ2500T)
$(POBJ)\lq2500tc.obj	: $(PASM)\lq1050tc.asm	; $(_ASM_OBJ:PRT=LQ2500T)
$(POBJ)\lq2500tj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=LQ2500T)
$(POBJ)\lq2500tp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=LQ2500T)

# ---- LQ2550T --------------------------------------------------------------
$(PEXE)\lq2550t.com	: $(PLST1:PRT=LQ2550T)
	$(_OBJ_EXE1:PRT=LQ2550T)
	$(_OBJ_EXE2:PRT=LQ2550T)
	$(_OBJ_EXE3:PRT=LQ2550T)
$(POBJ)\lq2550tb.obj	: $(PASM)\lq1050tb.asm	; $(_ASM_OBJ:PRT=LQ2550T)
$(POBJ)\lq2550tc.obj	: $(PASM)\lq1050tc.asm	; $(_ASM_OBJ:PRT=LQ2550T)
$(POBJ)\lq2550tj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=LQ2550T)
$(POBJ)\lq2550tp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=LQ2550T)

# ---- EPSONLQT -------------------------------------------------------------
$(PEXE)\epsonlqt.com	: $(PLST1:PRT=EPSONLQ)
	$(_OBJ_EXE1:PRT=EPSONLQ)
	$(_OBJ_EXE2:PRT=EPSONLQ)
	$(_OBJ_EXE3:PRT=EPSONLQ)
	$(_OBJ_EXE4:PRT=EPSONLQ)
	$(_OBJ_EXE5:PRT=EPSONLQ)
$(POBJ)\epsonlqb.obj	: $(PASM)\lq1050tb.asm	; $(_ASM_OBJ:PRT=EPSONLQ)
$(POBJ)\epsonlqc.obj	: $(PASM)\lq1050tc.asm	; $(_ASM_OBJ:PRT=EPSONLQ)
$(POBJ)\epsonlqj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=EPSONLQ)
$(POBJ)\epsonlqp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=EPSONLQ)

# ---- EPSONFX --------------------------------------------------------------
$(PEXE)\epsonfxt.com	: $(PLST1:PRT=EPSONFX)
	$(_OBJ_EXE1:PRT=EPSONFX)
	$(_OBJ_EXE2:PRT=EPSONFX)
	$(_OBJ_EXE3:PRT=EPSONFX)
	$(_OBJ_EXE4:PRT=EPSONFX)
	$(_OBJ_EXE5:PRT=EPSONFX)
$(POBJ)\epsonfxb.obj	: $(PASM)\ex800tb.asm	; $(_ASM_OBJ:PRT=EPSONFX)
$(POBJ)\epsonfxc.obj	: $(PASM)\ex800tc.asm	; $(_ASM_OBJ:PRT=EPSONFX)
$(POBJ)\epsonfxj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=EPSONFX)
$(POBJ)\epsonfxp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=EPSONFX)

# ---- LQ1170T --------------------------------------------------------------
$(PEXE)\lq1170t.com	: $(PLST1:PRT=LQ1170T)
	$(_OBJ_EXE1:PRT=LQ1170T)
	$(_OBJ_EXE2:PRT=LQ1170T)
	$(_OBJ_EXE3:PRT=LQ1170T)
$(POBJ)\lq1170tb.obj	: $(PASM)\lq1050tb.asm	; $(_ASM_OBJ:PRT=LQ1170T)
$(POBJ)\lq1170tc.obj	: $(PASM)\lq1050tc.asm	; $(_ASM_OBJ:PRT=LQ1170T)
$(POBJ)\lq1170tj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=LQ1170T)
$(POBJ)\lq1170tp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=LQ1170T)

# ---- LQTEST --------------------------------------------------------------
$(PEXE)\lqtest.exe	: $(PLST1:PRT=LQTEST)
	tlink /v  @$(PLNK)\lqtest.lnk
$(POBJ)\lqtestb.obj	: $(PASM)\lq1050tb.asm	; $(_ASM_OBJd:PRT=LQ1050T)
$(POBJ)\lqtestc.obj	: $(PASM)\lq1050tc.asm	; $(_ASM_OBJd:PRT=LQ1050T)
$(POBJ)\lqtestj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJd:PRT=LQ1050T)
$(POBJ)\lqtestp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJd:PRT=LQ1050T)

# ---- BP5780T --------------------------------------------------------------
$(PEXE)\bp5780t.com	: $(PLST1:PRT=BP5780T)
	$(_OBJ_EXE1:PRT=BP5780T)
	$(_OBJ_EXE2:PRT=BP5780T)
	$(_OBJ_EXE3:PRT=BP5780T)
$(POBJ)\bp5780tb.obj : $(PASM)\ex800tb.asm
#    masm $(_ASM) /dPD=$(PRODUCT) /dTESTBP=OK /dTPM=BP5780T $(PASM)\ex800tb.asm, $(POBJ)\bp5780tb.obj;
    tasm /zi $(_ASM) /dPD=$(PRODUCT) /dTESTBP=OK /dTPM=BP5780T $(PASM)\ex800tb.asm, $(POBJ)\bp5780tb.obj;
$(POBJ)\bp5780tc.obj : $(PASM)\ex800tc.asm
#    masm $(_ASM) /dPD=$(PRODUCT) /dTESTBP=OK /dTPM=BP5780T $(PASM)\ex800tc.asm, $(POBJ)\bp5780tc.obj;
    tasm /zi $(_ASM) /dPD=$(PRODUCT) /dTESTBP=OK /dTPM=BP5780T $(PASM)\ex800tc.asm, $(POBJ)\bp5780tc.obj;
#$(POBJ)\bp5780tj.obj : $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=BP5780T)
$(POBJ)\bp5780tj.obj : $(PASM)\lq1050tj.asm
    tasm /zi $(_ASM) /dPD=$(PRODUCT) /dTPM=BP5780T $(PASM)\lq1050tj, $(POBJ)\bp5780tj.obj;
#$(POBJ)\bp5780tp.obj : $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=BP5780T)
$(POBJ)\bp5780tp.obj : $(PASM)\print17t.asm
    tasm /zi $(_ASM) /dPD=$(PRODUCT) /dTPM=BP5780T $(PASM)\print17t, $(POBJ)\bp5780tp.obj;

# ---- BP7800T --------------------------------------------------------------
$(PEXE)\bp7800t.com	: $(PLST1:PRT=BP7800T)
	$(_OBJ_EXE1:PRT=BP7800T)
	$(_OBJ_EXE2:PRT=BP7800T)
	$(_OBJ_EXE3:PRT=BP7800T)
$(POBJ)\bp7800tb.obj : $(PASM)\lq1050tb.asm
#    masm $(_ASM) /dPD=$(PRODUCT) /dTESTBP=OK /dTPM=BP7800T $(PASM)\lq1050tb.asm, $(POBJ)\bp7800tb.obj;
    tasm /zi $(_ASM) /dPD=$(PRODUCT) /dTESTBP=OK /dTPM=BP7800T $(PASM)\lq1050tb.asm, $(POBJ)\bp7800tb.obj;
$(POBJ)\bp7800tc.obj : $(PASM)\lq1050tc.asm
#    masm $(_ASM) /dPD=$(PRODUCT) /dTESTBP=OK /dTPM=BP7800T $(PASM)\lq1050tc.asm, $(POBJ)\bp7800tc.obj;
    tasm /zi $(_ASM) /dPD=$(PRODUCT) /dTESTBP=OK /dTPM=BP7800T $(PASM)\lq1050tc.asm, $(POBJ)\bp7800tc.obj;
#$(POBJ)\bp7800tj.obj : $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=BP7800T)
$(POBJ)\bp7800tj.obj : $(PASM)\lq1050tj.asm
    tasm /zi $(_ASM) /dPD=$(PRODUCT) /dTPM=BP7800T $(PASM)\lq1050tj, $(POBJ)\bp7800tj.obj;
#$(POBJ)\bp7800tp.obj : $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=BP7800T)
$(POBJ)\bp7800tp.obj : $(PASM)\print17t.asm
    tasm /zi $(_ASM) /dPD=$(PRODUCT) /dTPM=BP7800T $(PASM)\print17t, $(POBJ)\bp7800tp.obj;

# ---- NECLQT --------------------------------------------------------------
$(PEXE)\neclqt.com	: $(PLST1:PRT=NECLQT)
	$(_OBJ_EXE1:PRT=NECLQT)
	$(_OBJ_EXE2:PRT=NECLQT)
	$(_OBJ_EXE3:PRT=NECLQT)
$(POBJ)\neclqtb.obj	: $(PASM)\lq1050tb.asm	; $(_ASM_OBJ:PRT=NECLQT)
$(POBJ)\neclqtc.obj	: $(PASM)\lq1050tc.asm	; $(_ASM_OBJ:PRT=NECLQT)
$(POBJ)\neclqtj.obj	: $(PASM)\lq1050tj.asm	; $(_ASM_OBJ:PRT=NECLQT)
$(POBJ)\neclqtp.obj	: $(PASM)\print17t.asm	; $(_ASM_OBJ:PRT=NECLQT)

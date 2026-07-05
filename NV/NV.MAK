ASM  = masm
AFLAGS = /Ml /t
LINKER = link
LFLAGS = /tiny

all: nv.com

v.obj: nv
    $(ASM) $(AFLAGS) $*;

nv.com: nv.obj
    $(LINKER) $(LFLAGS) nv.obj,nv.com,nul,;

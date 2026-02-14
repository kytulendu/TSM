@echo off
: FILE		tsm.bat
: FUNCTION      multi-video selecting
: CREATE	july.31/91 
: SYSTEM	Dos 3.xx or Netware 2.xx or later
: REQUIRE	c: == sys\tsm directory
:               z: == netwaork drive
: USE		chkvdo, tsmtga, tsmtgap, tsmvga, tsmega, tsmlcd

        echo	Auto-select TSM...

:if exist c:\netware\xmsnetx.exe goto start

:        goto chkv

:chkv
	chkvdo  

        IF errorlevel 7 goto LCD
        IF errorlevel 6 goto TGAP
        IF errorlevel 4 goto EGA
        IF errorlevel 3 goto VGA
        IF errorlevel 2 goto MCGA
        IF errorlevel 1 goto TGA

:tga
        set _vdo=tga
        goto load

:mcga
        set _vdo=mcga
        goto load

:ega
        set _vdo=ega
        goto load

:tgap
        set _vdo=tgap
        goto load

:lcd
        set _vdo=lcd
        goto load

:vga
        set _vdo=vga
        chkvdo /m
        if errorlevel 2  goto color
        if errorlevel 1  goto mono

:color
        goto load

:mono
        tsm%_vdo% /bw  %2 %3 %4 %5 %6 %7 %8 %9
        set _vdo=
        goto end

:start

for %%d in (%PATH%) do if exist %%d\tsmt.exe goto chkv
        map del s4: >nul
        map ins s4:=sys:sys\tsm\v120 > nul
        goto chkv


:load

        tsm%_vdo% %1 %2 %3 %4 %5 %6 %7 %8 %9
        set _vdo=
        goto end


:end


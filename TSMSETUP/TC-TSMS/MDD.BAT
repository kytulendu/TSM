REM define FAR_D (far data) or FAR_C (far code)
tasm -zi -dFAR_C cxlat
tasm -zi -dFAR_C tsmvdo
tasm -zi -dFAR_C tsm_int
tasm -zi -dFAR_C tsms_db
bcc -c -v -mm -Ic:\bc\include tnwid.c
bcc -c -v -mm -Ic:\bc\include tsmsetup.c
tlink /v @l.lnk

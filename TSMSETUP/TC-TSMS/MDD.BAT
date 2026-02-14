REM define FAR_D (far data) or FAR_C (far code)
tasm -zi -dFAR_C cxlat
tasm -zi -dFAR_C tsmvdo
tasm -zi -dFAR_C tsm_int
tasm -zi -dFAR_C tsms_db
tcc -c -v -mm -I\sys\tc\include tnwid.c
tcc -c -v -mm -I\sys\tc\include tsmsetup.c
tlink /v @l.lnk

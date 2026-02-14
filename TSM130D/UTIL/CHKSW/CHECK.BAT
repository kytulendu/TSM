ECHO off
REM
REM Demo batch file for checking video adapter
REM
chkhw
if errorlevel 6 goto TGAP
if errorlevel 5 goto EGAP
if errorlevel 4 goto EGA
if errorlevel 3 goto VGA
if errorlevel 2 goto MCGA
if errorlevel 1 goto TGA
ECHO	Unknown video adapter typr
goto exit
:TGA
ECHO	This video adapter is TGA.
goto exit
:TGAP
ECHO	This video adapter is TGA PLUS.
goto exit
:EGA
ECHO	This video adapter is EGA.
goto exit
:EGAP
ECHO	This video adapter is EGA PLUS.
goto exit
:MCGA
ECHO	This video adapter is MCGA.
goto exit
:VGA
ECHO	This video adapter is VGA.
goto exit
:exit

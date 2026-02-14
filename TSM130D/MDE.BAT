@REM use /p /d for debug
@echo ===== Start Make TSM for DEV =====
nmake %1 %2 /n /f dev.mak >x.bat
call x
copy x.bat xtsm.bat
@echo ===== Finish Make TSM for ThaiSoft =====

@REM use /p /d for debug
@echo ===== Start Make TSM for Sahaviriya =====
nmake %1 %2 /n /f sic.mak >x.bat
call x
copy x.bat xsic.bat
@echo ===== Finish Make TSM for Sahaviriya =====


@REM use /p /d for debug
@echo ===== Start Make Printer Driver for DEV  =====
nmake %1 %2 /n /f  dev.mak >x.bat
call x
copy x.bat xdev.bat
@echo ===== Finish Make Printer Driver for DEV =====

@REM use /p /d for debug
@echo ===== Start Make Printer Driver for ThaiSoft  =====
nmake %1 %2 /n /f ts.mak >x.bat
call x
copy x.bat xtsm.bat
@echo ===== Finish Make Printer Driver for ThaiSoft =====

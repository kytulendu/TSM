@REM use /p /d for debug
@echo ===== Start Make Printer Driver for Sahaviriya  =====
nmake %1 %2 /n /f sic.mak >x.bat
call x
copy x.bat xsic.bat
@echo ===== Finish Make Printer Driver for Sahaviriya =====

@REM use /p /d for debug
@ECHO off
echo 
echo ษอออออออออออออออออออออออออออออออออออออออออออออป
echo บ    Printer Driver Project Make Procedure    บ
echo ศอออออออออออออออออออออออออออออออออออออออออออออผ
echo Ready to Perform make Printer Driver proudct
echo Press Ctrl-C to Abort
echo (or)
pause
break ON
call m %1 %2
call mtsm %1 %2
call msic %1 %2
@echo ===== Finish Make all Printer Driver product =====

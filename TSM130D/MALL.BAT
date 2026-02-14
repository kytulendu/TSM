@REM use /p /d for debug
@ECHO off
echo 
echo ษออออออออออออออออออออออออออออออออออป
echo บ    TSM Project Make Procedure    บ
echo ศออออออออออออออออออออออออออออออออออผ
echo Ready to Perform make TSM proudct
echo Press Ctrl-C to Abort
echo (or)
pause
break ON
call m %1 %2
call mtsm %1 %2
call msic %1 %2
@echo ===== Finish Make all TSM product =====

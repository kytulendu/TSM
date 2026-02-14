# FILE		dev.mak
# NAME		tpm 1.2 make file for ThaiSoft Co.,Ltd for debuging
# CREATE	April 4, 1990 -- Supoat Satirapiputkun
# Command	nmake /f <make_file> /n
# Debug Command	nmake /f <make_file> /n /p /d wiil show error line
#

#
# Use TSM for ThaiSoft TSM
#     SIC for Sahaviriya TSM
#     DEV for Development
#

PRODUCT = DEV
!INCLUDE tpm.mak


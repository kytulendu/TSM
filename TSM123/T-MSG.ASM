public  start_msg
public  tsm_already_inst
public  tsm_load_err
public  continue_msg
public  invalid_parm

Codesg  segment  para  public  'code'
      assume  cs:Codesg, ds:Codesg

start_msg  db 'TSM123 : Thai System Manager for 1-2-3', 0dh, 0ah
           db 'Version 1.00  Copyright (c) 1990, 1993 ThaiSoft Co., Ltd.', 0dh, 0ah
           db 'Distributed by Lotus Development B.V.', 0dh, 0ah, 0ah, '$'

invalid_parm	  db 'Syntax    TSM123 <program name>',0dh,0ah
		  db '          Program name must be INSTALL,123,LOTUS,PGRAPH or TRANS',0dh,0ah,'$'
tsm_already_inst  db 'Different version of TSM has been installed.',0ah,0dh,'$'
continue_msg	  db 'Continue (Y/N) : $'
tsm_load_err      db 'TSM can not load program.', 0dh, 0ah, '$'

Codesg  ends
        end  

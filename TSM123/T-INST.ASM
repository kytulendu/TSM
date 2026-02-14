include dos.inc
include tsm.inc
include kd-const.inc

public  start_prog

extrn  tsm_load_err         :BYTE
extrn  pOldKbIntVector      :DWORD
extrn  pOldKbIOVector       :DWORD
extrn  TSMEntry             :FAR
extrn  ccSetVectorInt       :NEAR
extrn  ccGetVectorInt       :NEAR
extrn  start_msg            :BYTE
extrn  _pOldMuxIntVector    :DWORD
extrn  keyboardIO_interrupt :FAR
extrn  wBufferStart         :WORD
extrn  wBufferEnd           :WORD
extrn  wKbBuffer            :WORD
extrn  keyboard_interrupt   :FAR
extrn  ccSoundError         :NEAR
extrn  tsm_already_inst     :NEAR
extrn  continue_msg	    :NEAR
extrn  invalid_parm	    :NEAR

BiosData  segment  at  40h     
BiosData	 ends

Codesg  segment  para  public  'code'
    assume  cs:Codesg, ds:Codesg

stk_seg   dw  0
stk_off   dw  0

bExeInstall             db '.\INSTALL.EXE', 0
bExe123                 db '.\123.EXE', 0
bExeLotus               db '.\LOTUS.EXE', 0
bExePgraph              db '.\PGRAPH.EXE', 0
bExeTrans               db '.\TRANS.COM', 0

prg_name  db  60 dup(0)
par_blk   label  word
          dw  0
          dw  offset cmd_cnt
          dw  0
          dd  -1
          dd  -1
cmd_cnt   db 0
cmd_line  db 79h dup(0)

;****************************************************************************
; Restore all interrupt vectors changed by TSM and free memory.
; Input 
;   None
; Return 
;   none	     
;****************************************************************************

ExitDriver  proc  near
    push  ax	
    push  bx
    push  ds
    push  es


    xor   bx, bx                       ; SET DATA SEGMENT FOR INTERRUPT
    mov   es, bx                       ; VECTORS RESTORATION.
    mov   bx, KB_INT * 4

    mov   ax, es:[bx][2]
    mov   ds, ax

    mov   ax, word ptr ds:[pOldKbIntVector]

    cli                                
    mov   word ptr es:[bx], ax
    mov   ax, word ptr ds:pOldKbIntVector[2]
    mov   word ptr es:[bx + 2], ax
    sti
    
    mov   bx, KB_IO * 4
    mov   ax, word ptr ds:[pOldKbIOVector]

    cli
    mov   word ptr es:[bx], ax
    mov   ax, word ptr ds:pOldKbIOVector[2]
    mov   word ptr es:[bx + 2], ax
    sti                                

    mov   bx, MULTIPLEXER_INT * 4
    mov   ax, word ptr ds:[_pOldMuxIntVector]

    cli
    mov   word ptr es:[bx], ax
    mov   ax, word ptr ds:_pOldMuxIntVector[2]
    mov   word ptr es:[bx + 2], ax
    sti                                

    pop   es
    pop   ds
    pop   bx
    pop   ax

    ret
ExitDriver  endp

ccLoadPrg  proc
          mov   sp, offset stk
          mov   cs:stk_seg, ss
          mov   cs:stk_off, sp

          call  GetPath
          call  GetPtrEnvPath
          call  GetCommandLine
          call  StartDriver
          
;* Not use   mov   ax, cs:[ENVIRONMENT_SEG]
;*********   mov   cs:[par_blk], ax

          mov   ax, cs
          mov   cs:[par_blk+4], ax

          push  cs
          pop   es

          mov   ah, MEM_MODIFY
          mov   bx, offset end_prog
          add   bx, 10h
          mov   cl, 4
          shr   bx, cl
          int   DOS

LoadNextPath:          
          mov   al, 0
          mov   dx, offset prg_name
          mov   bx, offset par_blk
          mov   ah, 4bh
          int   DOS
          jnc   LoadPrgFinish

          cmp  byte ptr cs:[bDefinePath], 1
          je   DispErr

          call GetEnvPath
          jc   DispErr
          jmp  LoadNextPath

DispErr:
          mov  ah, PRINT_STRING
          mov  dx, offset tsm_load_err
          int  DOS
          call ccSoundError

LoadPrgFinish:
          call  ExitDriver

          mov   sp, cs:[stk_off]
          mov   ss, cs:[stk_seg]
          mov   ah, TERMINATE
          int   DOS
ccLoadPrg  endp

          dw    64 dup(?)
stk       equ   $
end_prog:

bProgramName		label   byte
b123Parm		db  3, '123.EXE'
			dw  offset bExe123
bInstallParm		db  7, 'INSTALL.EXE'
			dw  offset bExeInstall
bLotusParm		db  5, 'LOTUS.EXE'
			dw  offset bExeLotus
bPgraphParm		db  6, 'PGRAPH.EXE'
			dw  offset bExePgraph
bTransParm		db  5, 'TRANS.COM'
			dw  offset bExeTrans
			db  0FFh

bEnvPATH                db  'PATH='
bDefinePath             db  0
pEnvPath                dd  0

;****************************************************************************
; Install vector interrupts
; Input
;   none
; Return
;   none
;****************************************************************************

StartDriver  proc  near
    push  ax
    push  bx
    push  cx
    push  dx
    push  di
    push  si
    push  ds
    push  es

    push  cs
    pop   ds

    assume  ds:Codesg

; Save current int 9 vector

    mov   al,KB_INT
    call  ccGetVectorInt
    mov   word ptr [pOldKbIntVector],bx
    mov   word ptr [pOldKbIntVector]+2,es
		
; Install interrupt 9 vector
    
    cli  
    mov   al,KB_INT
    lea   dx,keyboard_interrupt
    call  ccSetVectorInt
    sti

; Save current int 16 vector
    mov   al,KB_IO
    call  ccGetVectorInt
    mov   word ptr [pOldKbIOVector],bx
    mov   word ptr [pOldKbIOVector]+2,es
		
; Install interrupt 16 vector

    cli
    mov   al,KB_IO
    lea   dx,keyboardIO_interrupt
    call  ccSetVectorInt
    sti

; Save current int 2f vector
    mov   al, MULTIPLEXER_INT          ; Save current int 2f vector
    call  ccGetVectorInt
    mov   word ptr [_pOldMuxIntVector], bx
    mov   word ptr [_pOldMuxIntVector]+2, es

; Install interrupt 2f vector
    cli
    mov   al, MULTIPLEXER_INT          ; Install TSM vector
    lea   dx, TSMEntry
    call  ccSetVectorInt
    sti

; init keyboard buffer ptrs for non-compatable
; BIOS (such as old multitech's).

    mov   ax,BiosData
    mov   es,ax

    assume  es:BiosData

    cmp   es:[wBufferEnd], 0
    jne   install_TKB_x
    lea   ax, wKbBuffer
    mov   es:[wBufferStart], ax
    add   ax, KB_SIZE * 2
    mov   es:[wBufferEnd], ax

    assume  es:nothing

install_TKB_x:

    pop   es
    pop   ds
    pop   si
    pop   di
    pop   dx
    pop   cx
    pop   bx
    pop   ax
    ret
StartDriver  endp

;****************************************************************************
; Make Upper Case, Change input character to upper case character
; Input
;   AL    character
; Return
;   AL    upper case character
;****************************************************************************

ccMakeUpper  proc  near
    cmp   al, 'a'
    jb    ExitccMakeUpper
    cmp   al, 'z'
    ja    ExitccMakeUpper
    sub   al, 20h

ExitccMakeUpper:	
    ret
ccMakeUpper  endp

;****************************************************************************
; Scan Command Line Parameters :- Check input paramters on cmd-line
; Input 
;   DS:SI Pointer to sacned string with string length at the first byte
; Return
;   ES:DI Pointer to command parameter
;   AL    error code
;         SUCCESS - string found
;         FAIL    - string not found
;****************************************************************************

ccScanCmdParm  proc  near
    push  si
    cld
    lodsb                              ; Get string length
    mov   dl, al                       ; Save for compare count
    
    push  cs
    pop   es                           ; Setup cmd line
    mov   bx,CMD_PARM_LENGTH		
    xor   cx,cx
    mov   cl,es:[bx]
    jcxz  ScanCmdParmOk

    mov   di,CMD_PARM_BUFFER

ScanSpace:
    cmp	  byte ptr es:[di],' '
    jnz	  ScanCmdParm_1
    inc	  di
    dec	  cl
    jcxz  ScanCmdParmOk
    jmp	  ScanSpace

ScanCmdParm_1:
    lodsb                              ; Get scan character
    call  ccMakeUpper                  ; Convert source to upper case
    mov   ah,al

ScanCmdParm_2:
    mov   al,es:[di]                   ; Get cmd line character
    call  ccMakeUpper                  ; Convert target to upper case
    cmp   al,ah
    je    ScanCmdParm_4                ; if it's equal then compare
                                       ; next character					
ScanCmdParm_3:
    inc   di
    loop  ScanCmdParm_2
    jmp   ScanCmdParmErr

ScanCmdParm_4:                         ; Compare whole string
    cmp   byte ptr es:[di-1],' '
    jz	  CheckNext
    cmp	  byte ptr es:[di-1],'\'
    jz	  CheckNext
    jmp   ScanCmdParmErr
CheckNext:
    push  si
    push  di
    push  dx
    push  cx
    push  ax

    inc   di
    dec   dl                           ; check count
    jz    ScanCmdParm_6

ScanCmdParm_5:
    lodsb
    call  ccMakeUpper                  ; Convert source to upper case
    mov   ah,al
    mov   al,es:[di]                   ; Get cmd line character
    call  ccMakeUpper                  ; Convert target to upper case

    cmp   al,ah
    jne   ScanCmdParm_7                ; String is not equal

    inc   di
    dec   dl
    jz    ScanCmdParm_6
    loop  ScanCmdParm_5
    jmp   ScanCmdParm_7                ; End of string occured

ScanCmdParm_6:
    cmp   byte ptr es:[di], SPACE
    je    ScanCmdParm_8

    cmp   byte ptr es:[di], CR
    je    ScanCmdParm_8

    jmp   ScanCmdParm_7

ScanCmdParm_8:
    pop   dx                           ; discard ax
    pop   dx                           ; discard cx
    pop   dx                           ; discard dx
    pop   di                           ; return pointer di
    pop   dx                           ; discard si

    jmp   ScanCmdParmOk
		
ScanCmdParm_7:
    pop   ax
    pop   cx
    pop   dx
    pop   di
    pop   si
    jmp   ScanCmdParm_3	

ScanCmdParmErr:
    mov  ax, FAIL
    jmp  ExitccScanCmdParm

ScanCmdParmOk:
    mov  ax, SUCCESS

ExitccScanCmdParm:
    pop  si
    ret
ccScanCmdParm  endp

DispStart  proc near
                 
    mov  ah, 6
    mov  al, 0
    mov  bh, 07h
    mov  cx, 0
    mov  dx, 184fh
    int  10h

    mov  ah, 2
    mov  dx, 0
    mov  bh, 0
    int  10h

    mov  ah, PRINT_STRING
    mov  dx, offset start_msg
    int  DOS

    ret 
DispStart  endp

;****************************************************************************
; Check TSM installed
; Input
;   AL   0    not display message.
;        1    display message.
; Return
;   AL   0    TSM not installed.  
;   AL   1    TSM previous version already installed.
;   AL   2    TSM already installed.
;****************************************************************************

check_installed  proc  near
        push cx
        mov  cl, al

        mov  ah, TSM_MUX_NUM_E7
        mov  al, 0
        mov  bh, 0
        int  MULTIPLEXER_INT

        cmp  al, NOT_INSTALLED
        je   check_installed_x

        mov  ah, PRINT_STRING
        mov  dx, offset tsm_already_inst
        int  DOS

not_disp_1:
        mov  al, 2
check_installed_x:
        pop  cx
        ret
check_installed  endp

free_prog  proc  near
    push  ax
    push  bx
    push  ds
    push  es

    xor   ax, ax
    mov   ds, ax
    mov   bx, MULTIPLEXER_INT*4
    mov   es, word ptr ds:[bx][2]  
    mov   ah, MEM_DEALLOC
    int   DOS


    mov   es, es:[ENVIRONMENT_SEG]
    mov   ah, MEM_DEALLOC
    int   DOS

    pop   es
    pop   ds
    pop   bx
    pop   ax
    ret
free_prog  endp


ccLoadExe  proc  near
    mov   si, offset bProgramName
NextScan:
    call  ccScanCmdParm
    add	  byte ptr [si],4
    cmp   al, SUCCESS
    jz    LoadExecute

    call  ccScanCmdParm
    cmp	  al,SUCCESS
    jz	  LoadExecute
    xor   ax,ax
    mov	  al,[si]
    add	  si,ax
    add	  si,2
    inc	  si
    cmp	  byte ptr [si],0FFh
    jnz	  NextScan
    jmp	  InvalidParm

LoadExecute:
    sub   ax,ax
    mov   al,[si]
    add	  si,ax
    inc	  si
    mov   si, word ptr [si]
    call  ccLoadPrg
    ret
InvalidParm:
    mov	   ah,PRINT_STRING
    mov	   dx,offset invalid_parm
    int    DOS
ccLoadExe  endp

;****************************************************************************
; Get path
; Input
;   DS:[SI]   pointer to program name
; Return
;   none       
;****************************************************************************

GetEnvPath  proc  near
         push di
         push es

         les  di, dword ptr pEnvPath

         cmp  byte ptr es:[di], 0
         je   GetEnvPath_x

         push ax
         push bx
         push si

         mov  bx, offset prg_name
         inc  di

GetEnvPath_1:
         mov  al, es:[di]
         mov  cs:[bx], al
         inc  bx
         inc  di
         cmp  byte ptr es:[di], ';'
         je   AppendName

         cmp  byte ptr es:[di], 0
         je   AppendName

         jmp  GetEnvPath_1

AppendName:
         cmp  byte ptr cs:[bx-1], '\'
         je   GetEnvPath_2

         mov  byte ptr cs:[bx], '\'
         inc  bx

GetEnvPath_2:
         mov   al, cs:[si]
         mov   cs:[bx], al
         inc   si
         inc   bx
         cmp   byte ptr cs:[si], 0
         jne   GetEnvPath_2

         mov   byte ptr cs:[bx], 0
         mov   word ptr cs:[pEnvPath], di

         pop   si
         pop   bx
         pop   ax
         pop   es
         pop   di

         clc
         ret

GetEnvPath_x:
         stc

         pop  es
         pop  di
         ret
GetEnvPath  endp

;****************************************************************************
; Store path
; Input
;   ES:[DI]   pointer to argument
;   DS:[SI]   pointer to program name
; Return
;   none
;****************************************************************************

GetPath  proc  near
         push  ax
         push  bx
         push  di
         push  si

         mov   bx, offset prg_name
         mov   byte ptr cs:[bDefinePath], 0

         cmp   byte ptr es:[di-1], '\'
         jne   GetPath_3

         mov   bx, di

GetPaht_1:
         mov   byte ptr cs:[bDefinePath], 1

         cmp   bx, CMD_PARM_BUFFER
         je    GetPath_x

         dec   bx
         cmp   byte ptr es:[bx], ' '
         jne   GetPaht_1

         push  si
         inc   bx

         mov   si, offset prg_name

GetPath_2:
         mov   al, es:[bx]
         mov   cs:[si], al
         inc   si
         inc   bx
         cmp   bx, di
         jne   GetPath_2

         mov   bx, si
         pop   si

GetPath_3:
         mov   al, cs:[si]
         mov   cs:[bx], al
         inc   si
         inc   bx
         cmp   byte ptr cs:[si], 0
         jne   GetPath_3

         mov   byte ptr cs:[bx], 0

GetPath_x:
         pop   si
         pop   di
         pop   bx
         pop   ax
         ret
GetPath  endp

;****************************************************************************
; Get pointer to PATH variable
; Input
;   none
; Return
;   cs:[pEnvPath]
;****************************************************************************

GetPtrEnvPath  proc  near
         push  ax
         push  bx
         push  di
         push  es

         mov   ax, cs:[ENVIRONMENT_SEG]
         mov   es, ax
         xor   di, di
         
GetPtrEnvPath_1:
         cmp   byte ptr es:[di], 0
         jne   IncPtr
         inc   di

         cmp   byte ptr es:[di], 0
         je    FoundPATH

         cmp   byte ptr es:[di], 'P'
         jne   IncPtr
         inc   di

         cmp   byte ptr es:[di], 'A'
         jne   IncPtr
         inc   di

         cmp   byte ptr es:[di], 'T'
         jne   IncPtr
         inc   di

         cmp   byte ptr es:[di], 'H'
         jne   IncPtr
         inc   di

         cmp   byte ptr es:[di], '='  
         je    FoundPATH
IncPtr:
         inc   di
         jmp   GetPtrEnvPath_1

FoundPATH:
         mov  word ptr cs:[pEnvPath], di
         mov  word ptr cs:[pEnvPath+2], es

         pop  es
         pop  di
         pop  bx
         pop  ax
         ret
GetPtrEnvPath  endp

;****************************************************************************
; Store command line
; Input
;   ES:[DI]   pointer to argument
; Return
;   none
;****************************************************************************

GetCommandLine  proc  near
         push cx
         push di

         mov  cx, di
         sub  cx, CMD_PARM_LENGTH
         mov  byte ptr cmd_cnt, 0

NextChar_1:
         inc  di
         inc  cl
         cmp  cl, CMD_PARM_LENGTH
         je   GetCommandLine_x

         cmp  byte ptr es:[di], CR
         je   GetCommandLine_x

         cmp  byte ptr es:[di], SPACE
         jne  NextChar_1

         push ax
         push bx

         xor  cx, cx
         mov  bx, offset cmd_line

NextChar_2:
         inc  cl
         mov  al, es:[di]
         mov  cs:[bx], al
         inc  bx
         inc  di
         cmp  byte ptr es:[di], CR
         jne  NextChar_2

         mov  byte ptr cs:[bx], CR
         mov  byte ptr cmd_cnt, cl

         pop  bx
         pop  ax

GetCommandLine_x:
         pop  di
         pop  cx
         ret
GetCommandLine  endp


start_prog:
    push  cs
    pop   ds

    call  DispStart
    mov   al, 1
    call  check_installed
    or    al, al
    jz    continue

get_ans:
    mov   ah,PRINT_STRING
    mov   dx,offset continue_msg
    int   DOS
    mov	  ah,1
    int	  DOS
    call  ccMakeUpper
    push  ax
    mov	  ah,2
    mov   dl,0ah
    int   DOS
    mov   dl,0dh
    int   DOS
    pop   ax
    cmp   al,'Y'
    jz	  continue
    cmp   al,'N'
    jz    exit_prog
    jmp   get_ans

exit_prog:

    mov   ah, TERMINATE
    mov   al, 0
    int   DOS
             

continue:
    call  ccLoadExe
    jmp	  exit_prog

Codesg	ends
    	end

include tsm.inc

public  TSMEntry
public  _pOldMuxIntVector

extrn  _kLockInputMode :near
extrn  _kSetInputMode  :near
extrn  _kGetInputMode  :near
extrn  ccSetVectorInt  :near
extrn  ccGetVectorInt  :near

Codesg  segment  para  public  'code'
    assume  cs:Codesg, ds:Codesg

TOS_SYS_START	=	00h
TOS_VDO_START	=	30h
TOS_KBD_START	=	60h
TOS_PRT_START	=	90h
TOS_CHR_START	=	0C0h

_pOldMuxIntVector  dd   0

bvdo_mode          db   0

TOS_SYS_table	label	word
TOS_SYS_END	= ($ - offset TOS_SYS_table)/2 + TOS_SYS_START

TOS_VDO_table	label	word
		dw	dummy_function      ;30h
		dw	vdo_set_mode_tos	;31h
		dw	dummy_function      ;32h
		dw	dummy_function      ;33h
		dw	dummy_function      ;34h
		dw	dummy_function      ;35h
		dw	dummy_function      ;36h
		dw	dummy_function      ;37h
		dw	dummy_function      ;38h
		dw	dummy_function      ;39h
		dw	dummy_function      ;3Ah
		dw	dummy_function      ;3Bh
		dw	dummy_function      ;3Ch
		dw	dummy_function      ;3Dh
		dw	dummy_function      ;3Eh
		dw	dummy_function      ;3Fh
		dw	dummy_function      ;40h
		dw	dummy_function      ;41h
		dw	dummy_function      ;42h
		dw	dummy_function      ;43h
		dw	dummy_function      ;44h
		dw	dummy_function      ;45h
		dw	dummy_function      ;46h
TOS_VDO_END	= ($ - offset TOS_VDO_table)/2 + TOS_VDO_START

TOS_KBD_table	label	word
		dw	kbd_get_stat_tos	;60h
		dw	kbd_set_stat_tos	;61h
		dw	kbd_get_mode_tos	;62h
		dw	kbd_set_mode_tos	;63h
		dw	kbd_get_stoke_tos	;64h
		dw	kbd_read_char_tos	;65h
		dw	kbd_lock_mode_tos	;66h
TOS_KBD_END	= ($ - offset TOS_KBD_table)/2 + TOS_KBD_START

TOS_PRT_table	label	word
		dw	prt_open_par_tos	;90h
		dw	prt_close_par_tos	;91h
		dw	prt_reset_par_tos	;92h
		dw	prt_port_stat_tos	;93h
		dw	prt_write_char_tos	;94h
		dw	prt_open_graph_tos  ;95h
		dw	prt_close_graph_tos ;96h
TOS_PRT_END	= ($ - offset TOS_PRT_table)/2 + TOS_PRT_START

TOS_CHR_table	label	word
TOS_CHR_END	= ($ - offset TOS_CHR_table)/2 + TOS_CHR_START

;****************************************************************************
; This function is waked by Multiplexer interupt.
; Input
;   AH    TSM Multiplexer 
;   AL    Function service
; Return
;   Function 0
;         AL    ffh    if TSM already installed in memory
;****************************************************************************

TSMEntry  proc  far
    
    assume cs:Codesg, ds:Codesg

    cmp   ah, TSM_MUX_NUM_E8
    je    TSM_MUX_E8

    cmp   ah, TSM_MUX_NUM_E7
    jne   JmpOldMUX

    call  TSM_E7_Entry    
    iret
    
TSM_MUX_E8:
    call  TSM_E8_Entry
    iret

JmpOldMUX:
    jmp   dword ptr cs:[_pOldMuxIntVector]

TSMEntry  endp

;****************************************************************************
; TOS E7 severvice
; Input   
;   AH     E7h
;   BL     function number 
; Return 
;   none  
;****************************************************************************

TSM_E7_Entry  proc  near
    or   al, bh
    jnz  TSM_E7_Exit

    call tCheckTSMModule

TSM_E7_Exit:
    ret
TSM_E7_Entry  endp


;****************************************************************************
; TOS E8 severvice
; Input
;   AL    function number
; return
;   none
;****************************************************************************

TSM_E8_Entry  proc  near
    cmp   al, 1
    jne   ExitTSM_E8_Entry
    
    call  TOS_control_manager

ExitTSM_E8_Entry:
    ret
TSM_E8_Entry  endp

;****************************************************************************
; TOS Control Manager
;
; Input   
;   AL     TSM2 function number (01h)
;   BH     TOS ID number = 5
;   BL     sub function
;               00h = exit TOS
;               01h = init TOS
;   DH     application main code number
;   DL     application sub  code number
;   DX     0200h for Lotus 1-2-3 Release 2.2
;
;   Return 
;   AH     Error code
;               00h = TOS is not available
;               FFh = TOS available
;   ES:BX  segment:offset to TOS entry
;****************************************************************************

TOS_control_manager  proc  near
    push  ax

; Check Lotus 1-2-3 ID
;
    cmp   dx, 0200h                    ; check Lotus 1-2-3 2.2 ID
    jne   toscm_x

    cmp   bl, 00h                      ; exit tos ?
    je    toscm_exit

    cmp   bl, 01h                      ; init tos ?
    jne   toscm_x

    jmp   tos123_init

;
; Lotus 1-2-3 Exit from TOS
;
toscm_exit:
    mov   cs:[bvdo_mode], 0
    jmp   toscm_ok    

;
; Return Lotus 1-2-3 TOS address
;
tos123_init:
    cmp   cs:[bvdo_mode], 0
    jne   not_get_mode

    mov   ah, 0fh
    int   10h
    mov   cs:[bvdo_mode], al           ; Get previous video mode                          

not_get_mode:
    mov   ax, offset TOS123_entry
    mov   bx, ax
    mov   ax, cs
    mov   es, ax

toscm_ok:
    pop   ax
    mov   ah, 0FFh
    ret

toscm_x:
    pop   ax
    mov   ah, 0                        ; error code 0
    ret
TOS_control_manager     endp

;****************************************************************************
; Check TSM Module
; Input
;   none
; Return
;   AL    FFh           TSM already installed in memory
;   BH                  major vision
;   BL                  minor vision
;****************************************************************************

tCheckTSMModule  proc  near
    mov   al, INSTALLED
    mov   bh, MAJOR_VISION_ID
    mov   bl, MINOR_VISION_ID
    ret
tCheckTSMModule  endp

                        
;==============================================================================
;
;	TOS (Thai OS Interface) is a set of Thai library functions for control
;	display, keyboard and printer.
;
;	calling format:
;
;		(AH) = TOS function
;			 00 - 2Fh  System set functions
;			 30 - 5Fh  Video set functions
;			 60 - 8Fh  Keyboard set functions
;			 90 - BFh  Printer set functions
;			 C0 - EFh  Character processing set functions
;			 F0 - FFh  Reserved
;	Other registers are call dependent
;
;==============================================================================

TOS123_entry	Proc	far
;
;	Now lets save the working registers on the user's
;	stack for the moment until we can switch to the
;	internal stack
;
		pushf				;must save flag
		cld
		push	es
		push	di
		push	si
		push	ds
		push	ax
		push	bx
		push	cx
		push	dx
		push	bp
		mov	bp,sp

              push ax
              mov  ax, bios_data
              mov  ds, ax
              pop  ax

              assume  ds:bios_data
		mov	ax,[bp].p_ax	       	;recall ax
		mov	al,ah
		xor	ah,ah

tos_entry_1:	;
		;	Decode the function call and dispatch it.
		;
		cmp	al,TOS_VDO_START
		jae	tos_entry_2
		cmp	al,TOS_SYS_END
		ja	tos_entry_x
;		sub	al,TOS_SYS_START
		mov	si,offset TOS_SYS_table
		jmp	tos_entry_go

tos_entry_2:	;
		cmp	al,TOS_KBD_START
		jae	tos_entry_3
		cmp	al,TOS_VDO_END
		ja	tos_entry_x
		sub	al,TOS_VDO_START
		mov	si,offset TOS_VDO_table
		jmp	tos_entry_go

tos_entry_3:	;
		cmp	al,TOS_PRT_START
		jae	tos_entry_4
		cmp	al,TOS_KBD_END
		ja	tos_entry_x
		sub	al,TOS_KBD_START
		mov	si,offset TOS_KBD_table
		jmp	tos_entry_go
tos_entry_4:	;
		cmp	al,TOS_CHR_START
		jae	tos_entry_5
		cmp	al,TOS_PRT_END
		ja	tos_entry_x
		sub	al,TOS_PRT_START
		mov	si,offset TOS_PRT_table
		jmp	tos_entry_go

tos_entry_5:	;
		cmp	al,TOS_CHR_END
		ja	tos_entry_x
		sub	al,TOS_CHR_START
		mov	si,offset TOS_CHR_table
;		jmp	tos_entry_go

tos_entry_go:	;
		shl	ax,1
		add	si,ax
		mov	ax,[bp].p_ax	       	;recall ax
		call	word ptr cs:[si]	               ;Go !

tos_entry_x:	;
		;	exit to caller
		;

		pop	bp
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		pop	ds
		pop	si
		pop	di
		pop	es
		popf
		ret
TOS123_entry	Endp

;==============================================================================
;
;	SET VIDEO MODE
;
;	Set system video mode
;
;	input	: (AL) = mode select
;			   00H if IBM normal mode
;			   01H if Thai mode
;			   02H if Thai graphic mode
;
;	output	: none
;
;==============================================================================

vdo_set_mode_tos	proc	near
          cmp  al, 0
          jne  vdo_set_mode_x

          push ax
              
          mov  ah, 0
          mov  al, cs:[bvdo_mode]
          int  10h

          pop  ax
vdo_set_mode_x:
          ret
vdo_set_mode_tos	endp

;==============================================================================
;
;	GET KEYBOARD STATUS
;
;	Get current BIOS keyboard shift status
;
;	input	: none
;
;	output	: (AX) = current keyboard shift status
;
;==============================================================================

kbd_get_stat_tos	proc	near
		assume	ds:bios_data

		mov	ah,2		;get shift status
		int	KB_IO
		mov	[bp].p_ax,ax
		ret
kbd_get_stat_tos	endp


;==============================================================================
;
;	SET KEYBOARD STATUS
;
;	Set current BIOS keyboard status
;
;	input	: (AL) = keyboard status
;
;	output	: none
;
;==============================================================================

kbd_set_stat_tos	proc	near
		assume	ds:bios_data

		mov	[kb_flag],al
		ret
kbd_set_stat_tos	endp


;==============================================================================
;
;	GET KEYBOARD MODE
;
;	Get current Thai keyboard mode
;
;	input	: none
;
;	output	: (AX) = current keyboard mode
;			   00h  English keyboard
;			   01h  Thai keyboard
;
;==============================================================================

kbd_get_mode_tos	proc	near
		assume  ds:bios_data

              call  _kGetInputMode
              xor   ah, ah 
		mov	 [bp].p_ax,ax
		ret
kbd_get_mode_tos	endp

;==============================================================================
;
;	SET KEYBOARD MODE
;
;	Set current Thai keyboard mode
;
;	input	: (AL) = keyboard mode
;			   00h  English keyboard
;			   01h  Thai keyboard
;
;	output	: none
;
;==============================================================================

kbd_set_mode_tos	proc	near
		assume	ds:bios_data

              call  _kSetInputMode
		ret
kbd_set_mode_tos	endp


;==============================================================================
;
;	GET KEYSTOKES STATUS
;
;	Set current BIOS keystoke status
;
;	input	: none
;
;	output	: (AX) = current keystokr status
;			   00h  if no character waiting
;			   01h  if character waiting
;
;==============================================================================

kbd_get_stoke_tos	proc	near
		assume	ds:bios_data

		mov	ah,1		;get status
		int	KB_IO
		mov	ax,1		;if any character waiting
		jnz	gksk_1
		xor	ax,ax
gksk_1:
		mov	[bp].p_ax,ax
		ret
kbd_get_stoke_tos	endp


;==============================================================================
;
;	READ KEYBOARD CHARACTER
;
;	Return character and scan code from BIOS Keyboard bufffer
;
;	input	: none
;
;	output	: (AL) = TISI character code
;		: (AH) = Scan code
;
;==============================================================================

kbd_read_char_tos	proc	near
		assume	ds:bios_data

		mov	ah,0		;read character & scan code
		int	KB_IO
		mov	[bp].p_ax,ax
		ret
kbd_read_char_tos	endp

;==============================================================================
;
;	SET KEYBOARD MODE
;
;	Lock /Unlock Thai keyboard mode
;
;	input	: (AL) = lock mode
;			   00h  Unlock
;			   01h  Lock English mode
;			   02h  Lock Thai mode
;			   03h  Lock current mode
;
;	output	: none
;
;==============================================================================
kbd_lock_mode_tos	proc	near
		assume	ds:bios_data

              call  _kLockInputMode
		ret
kbd_lock_mode_tos	endp


;==============================================================================
;
;	OPEN PARALLEL PORT
;
;	Initilize printing device before printing for text printing
;
;	input	: (DX) = printing port number
;
;	output	: none
;			
;==============================================================================
prt_open_par_tos	proc	near
		ret
prt_open_par_tos	endp


;==============================================================================
;
;	CLOSE PARALLEL PORT
;
;	Close printing device after printing for text printing
;
;	input	: (DX) = printing port number
;
;	output	: none
;			
;==============================================================================
prt_close_par_tos	proc	near
		ret
prt_close_par_tos	endp


;==============================================================================
;
;	RESET PARALLEL PORT
;
;	Initilize printing buffer for text printing
;
;	input	: (DX) = printing port number
;
;	output	: (AX) = printer status
;			
;==============================================================================
prt_reset_par_tos	proc	near
		assume	ds:bios_data
		;
		;	For Parallel printer
		;
		mov	ah,1			;Initialize printer
		int	PRINTER_INT
		mov	[bp].p_ax,ax		;return status
		ret
prt_reset_par_tos	endp


;==============================================================================
;
;	GET PORT STATUS
;
;	Return port device status
;
;	input	: (DX) = printing port number
;
;	output	: (AX) = return status
;			
;==============================================================================
prt_port_stat_tos	proc	near
		assume	ds:bios_data
		;
		;	For Parallel printer
		;
		mov	ah,2			;get status
		int	PRINTER_INT
		mov	[bp].p_ax,ax
		ret
prt_port_stat_tos	endp

;==============================================================================
;
;	WRITE CHARACTER TO PRINTER
;
;	Send output to printing device
;
;	input	: (AL) = character
;		: (DX) = printing port number
;
;	output	: (AX) = return status
;
;==============================================================================
prt_write_char_tos	proc	near
		assume	ds:bios_data
		;
		;	For Parallel printer
		;
		mov	ah,0			;write character
		int	PRINTER_INT
		mov	[bp].p_ax,ax
		ret
prt_write_char_tos	endp

;==============================================================================
;        BYPASS THAI PRINTER DRIVER
;	input	: none
;	output	: none
;==============================================================================

prt_open_graph_tos  proc  near

              mov  ah, 'B'
              mov  al, 1
              mov  dx, 0
              int  17h

              ret
prt_open_graph_tos  endp  

;==============================================================================
;        RECALL THAI PRINTER DRIVER
;	input	: none
;	output	: none
;==============================================================================

prt_close_graph_tos  proc  near

              mov  ah, 'B'
              mov  al, 0
              mov  dx, 0

              ret
prt_close_graph_tos  endp

;==============================================================================
; This function does'n use in Lotus 1-2-3 R2.3/Thai
;==============================================================================
dummy_function  proc  near
          ret
dummy_function  endp

Codesg	ends
		end


        page    60,130

title SIBM3 - SYMPHONY Printer Interface Driver
.sall

DEBUG	EQU	0	; 1 = DEBUG STATEMENTS ASSEMBLED		
NO_LINEFEED EQU	0	; 0 = LET CORE DO LINEFEEDS AFTER CARRIAGE RETURN
			; 1 = DRIVER PUTS OUT LINEFEEDS AT END OF LINE AND
			;     FILTERS OUT CORE LINEFEEDS!

.xlist
subttl - Header and Driver Interface
.list
page

                include drv_head.asm
                include made

                assume cs:code_seg,ds:data_seg

code_seg        segment public

                org 0
strt_code       equ $

                dw  last                ;offset of end of driver code
                dw  3                   ;device code
                dw  4                   ;revision number
                dw  init                ;offset of initialization routine
		db  'Port Intrface',0	;driver class(14 bytes)
;		     12345678901234	
                db  1                   ;number of drivers allowed
                db  0                   ;0->not required, 1->required
                db  'Thai Port Interface v1.00',0 ;driver name

                org 40h


                dw port_table           ;pointer to NAME_TABLE and BAUD_TABLE
                db nentries             ;number of names in NAME_TABLE
                jump char               ;print character (binary)
                jump open               ;initialize printer interface or
                                        ;open a DOS device
                jump term               ;terminate (Reset printer)
                jump text               ;print text character
                jump reset              ;reset all attributes
                jump disable            ;suspend attribute processing
                jump enable             ;resume attribute processing
                jump turnoff            ;turn off current attribute
                jump turnon             ;turn on current attribute
                jump close              ;close device currently open


                include sprint3.inc


 .xlist
subttl INIT -  Save segment of TX.DRV, set flags
.list
page

;+
; INIT -  Save segments of TX.DRV and of DATA_SEG, set flags.
;         Saves printer profile flags.
;         Input - none
;         Output - ax       : 0
;                  zero flag: set
;         Side Effects - none
;-

PRT_OPEN_PAR		= 90h
PRT_CLOSE_PAR		= 91h
PRT_RESET_PAR		= 92h
PRT_PORT_STAT		= 93h
PRT_WRITE_CHAR		= 94h
PRT_OPEN_GRAPH		= 95h
PRT_CLOSE_GRAPH		= 96h

data_loc        dw 0
toscall		dd ?
t_chlevel	dd ?

init	proc far
    	   
IF	DEBUG
	INT	3
ENDIF

        cld             ;clear direction flag

;save segment address of DATA_SEG in cs:data_loc
        mov ax, cs                      ;address of code_seg.
        add ax, data_par                ;add relative address of data_seg
        mov cs:data_loc, ax             ;to get absolute address of data_seg.
	    
	mov	si,cx			; si = product code to save

;save segment address of async driver and modem driver
	mov ax, ds:[bx+2*2]		;get the keyboard driver segment address
	mov word ptr cs:t_chlevel[2],ax
	mov word ptr cs:toscall[2],ax
	mov word ptr cs:t_chlevel,th_chlevel
	mov word ptr cs:toscall,th_toscall

        mov cx, ds:[bx+as_off]          ;get async driver segment
        mov dx, ds:[bx+8*2]             ;and modem driver segment
        push ds
        mov ds, cs:data_loc             ;access our data_seg

;	save the product code which was passed in cx
	mov	product,si		; save the product code
	
;	save keyboard driver segment address
	mov	kb_seg,ax		; save segment address
	mov	kb_seg2,ax		; save it for second call to driver

        mov prt_used, 0                 ;Set flag to say that printer has not

;check for presence of modem driver
        mov has_modem,0
        or dx,dx                        ;do we have a modem driver?
        je init0a
          dec has_modem
          push di
          lea di,_md_preset
          add di,2
          mov [di],dx
          add di,4
          mov [di],dx
          pop di

;Check for presence of async driver

init0a: cmp indone,0                    ;segment fixups already done?
        jne init00                      ;jump if yes
        mov indone,0A5h                 ;else they`re about to be done
        mov as_flag,0                   ;assume no async driver
        cmp cx,0                        ;does a segment exist?
        je init00                       ;jump if not
        mov as_flag,1                   ;yes, so indicate it
        lea di,as_seg1                  ;fill in segment addresses
init3:  cmp di,0                        ;are we at the end of the list?
        je init00                       ;jump if true
        mov si,di                       ;otherwise copy di
        mov di,[di]                     ;get next list entry
        mov [si],cx                     ;store segment
        jmp init3                       ;and loop again


; Check for existence of serial and parallel ports
init00: 
	mov par_1, 0
        mov par_2, 0
        mov ser_1, 0
        mov ser_2, 0
        push es
        mov ax,40h              ;BIOS data segment
        mov es,ax
        mov bx,8                        ;get printer offsets first
        cmp word ptr es:[bx],0          ;do we have lpt1:?
        je init4a                       ;no
          mov par_1,-1                  ;yes
init4a: cmp word ptr es:[bx+2],0        ;how about lpt2:?
        je init4b                       ;no
          mov par_2,-1
init4b: xor bx,bx                       ;now for the serial ports
        cmp word ptr es:[bx],03F8h      ;is the first one com1?
        jne init4c                      ;no
          mov ser_1,-1
          jmp init4d
init4c: cmp word ptr es:[bx],02F8h      ;is the first one com2?
        jne init4x                      ;no, all done
          mov ser_2,-1
          jmp init4x
init4d: cmp word ptr es:[bx+2],02F8h    ;is the second one com2?
        jne init4x
          mov ser_2,-1
init4x: 

init_x:
	pop es                          ; restore ES

;set ax to zero and set zero flag.
        xor ax, ax

        pop ds
        ret                     ;return

init	endp

.xlist
subttl  PARALLEL_OPEN  -  clears carry flag, returns
.list
page

;+
;       parallel_open  -  check for parallel port and set is active
;       Input     -     al: bit zero clear for lpt1
;                           bit zero set for lpt2
;       Output    -     cy: set if port does not exist or printer not ready,
;                           clear otherwise
;       Side Effects    crunches AX,DX,CX
;-

parallel_open	proc near

;First see if port exists

        mov ah,par_1            ; assume parallel 1
        test al, 2              ; parallel 1 or parallel 2?
        jz po_10                ; jump if indeed parallel 1
        mov ah,par_2
        mov al,1		; since this gets put into dx and a 1 or zero
                                ; is expected. (not a two) tj 8-19-85
po_10:  cmp ah, -1              ; does the port exist?
        je po_15                ; jump if true
	or ax,-1		; set error code
;;      stc                     ; otherwise, signal error
        jmp po_out              ; and quit
;Now see if there is anything there (a printer, for instance)
po_15:	push ax
	mov ah,PRT_OPEN_PAR
	call cs:toscall
	mov al,open_wait	; get time to wait
	jms set_time		; add to time on sys clck
	pop ax
po_20:  push ax
	mov dl,al		; set up dx for status check
        mov dh,0		; dx = 0 for par.1, = 1 for par.2
        mov ah,PRT_PORT_STAT	; status check
        call cs:toscall         ; the printer interrupt
;;      and ah, 10111111b       ; not sure of this bit ("acknowledge")
;;      cmp ah, 10010000b       ; is it attached, on and online?
	test ah,80h		; test "Busy" flag
	pop ax
        jnz po_ok               ; jump if ready
        jms check_time          ; otherwise, check time
	jz po_20		; no time is not up, so try again
po_err: jmp po_out              ; quit

po_ok:  xor	ax,ax  		; no error!
;;	clc                     ; otherwise, signal OK
po_out: ret

parallel_open	endp


.xlist
subttl  SER_OPEN  -  initializes one of the serial ports
.list
page

;+
;       SER_OPEN  -  initializes one of the serial ports
;       Input     -     al: bit one clear for serial 1
;                           bit one set for serial 2
;                       ah: baud rate code
;       Output    -     cy: set if port does not exist
;       Side Effects    nukes AX,CX,DX,SI
;-

ser_open	proc near
	    
;First, see if port exists and set up port pointers
so10:	mov dl,ser_1            ; assume com1
	mov serial_port,03f8h           ;base port for serial 1
	test al,2               ; com1 or com2?
	jz so20                 ; jump if indeed com1
	mov dl,ser_2
	mov serial_port,02f8h 		;serial 2
so20:	cmp dl, -1              ; does the port exist?
	jz so30                 ; jump if true
	or	ax,-1		; set error code
;;      stc			; else, set error flag
	jmp soend		; and return

;	Set up serial controller chip

so30:	mov al,80h                      ;set divisor latch access bit
	mov dx,serial_port
	add dx,3
	out dx,al

	mov al,ah                       ;get baud rate code
	mov ah,0
	mov si,ax
	shl si,1                        ;times 2
	mov ax,brd[si]                  ;get baud rate divisor
	mov dx,serial_port              ;set baud rate
	out dx,al
	mov al,ah
	inc dx
	out dx,al

	mov al,3                        ;no parity, 1 stop bit, 8 bits
	cmp si,0                        ;110 baud ?
	jnz so40
	mov al,7			;yes, 2 stop bits
so40:   mov dx,serial_port
	add dx,3
	out dx,al

	mov al,0                        ;disable interrupts
	mov dx,serial_port
	add dx,1
	out dx,al

;	Set DTR and RTS so that the other device will respond with proper signals

	mov al,03h                      ; DTR + RTS
	mov dx,serial_port
	add dx,4			; Modem control register
	out dx,al

;Check for CTS and DSR (should be high) - give it five seconds

so50:   mov al,open_wait	; get time to wait
	jms set_time		; add to sys clck
so60:   mov dx,serial_port      ; modem status register
	add dx,6
	in al, dx
	and al, 00110000b       ; blank out "irrelevant" bits
	cmp al, 00110000b       ; are CTS and DTR high?
	je so70                 ; jump if true
	jms check_time          ; otherwise, see if time is up
	jz so60			; no time is not up, so try again
	jmp soend               ; and return

so70:   xor	ax,ax		;signal success

soend:  ret			; exit

ser_open	endp


.xlist
subttl  DOS_OPEN  -  opens a DOS device
.list
page

;+
;       DOS_OPEN  -  opens a DOS device
;       Input   -       dev_pointer: pointer into DEV_TABLE (addresses of
;                       device name strings)
;       Output  -     carry clear if success, set if failure
;       Side Effects  none
;-

dos_open	proc near

;;      push ax
	push bx
	push dx

;Open file
	mov prt_used, 0         ;turn off printer used flag (for DOS device)
	mov bx, dev_pointer     ;bx will be a pointer into DEV_TABLE
	mov dx, dev_table[bx]   ;dx will point to device string
	mov ax, 03D02h          ;open device
	int 21h
	jc err_out              ;jump if error
	mov dev_handle, ax      ;save handle

;Turn on binary bit, so CTRL_Z will pass through (unless this is a disk file)
	mov bx, dev_handle      ;get file handle
	mov ax, 4400h           ;get device information (in DX)
	int 21h
;	jc do_out               ;jump if error
	jc err_out
	test dl, isdev_bit      ;is this a device? (not a file?)
;	jz do_out               ;jump if not a device
	jz ok_out
	or dl, binary_mask      ;else, turn on binary bit
	mov dh, 0
	mov bx, dev_handle
	mov ax, 4401h           ;set device information
	int 21h
	jc err_out

ok_out:	xor ax,ax
	clc

do_out:
	pop dx
	pop bx
;;      pop ax
	ret


err_out:
	or	ax,-1
	stc
	jmp	do_out

dos_open	endp


.xlist
subttl  OPEN - initialize the printer interface
.list
page


;+
;       OPEN - initialize the printer interface
;Input -
;       al: device code -- gives index into baud and name tables.  Must be
;                          less than NENTRIES
;
;       This routine is for the IBM PC, XT and compatables.  It assumes the
;       following setup for NAME_TABLE:
;
;       port1           db "Parallel 1",0
;       port2           db "Serial 1",0
;       port3           db "Parallel 2",0
;       port4           db "Serial 2",0
;       dos1            db 'DOS Device LPT1:',0
;       dos2            db 'DOS Device LPT2:',0
;       dos3            db 'DOS Device LPT3:',0
;       dos4            db 'DOS Device LPT4:',0
;
;       ah: baud rate (if serial interface)
;
;           0: 110
;           1: 150
;           2: 300
;           3: 600
;           4: 1200
;           5: 2400
;           6: 4800
;           7: 9600
;           8: 19200
;
;Output -
;       ax:     0 if OK, zero flag set.
;               -1 if error, zero flag cleared.
;
;Side Effects - none
;-

data_seg	segment public

;	keyboard break routine pointer
kb_brk	dw	kb_break	; offset of keyboard break routine
kb_seg	dw	0		; address of keyboard driver
kbd_wait dw	kb_wait		; offset of keyboard wait routine
kb_seg2	dw	0		; address of keyboard driver

product	dw	0		; product hadeling flags
pgraph	equ	02h		; code passed for printgraph
pgraph_break	equ	12h	; allows break handeling in pgraph
pgraph_ver	db	'VER6.'	; string to look for in class 4 driver 
class4_seg	dw	0	; address of class 4 driver segment
gp_off		equ	4*2	; location of class 4 segment pointer in table
pflag		db	0	; flag to stop/allow printing
char_stop	equ	01h	; bit to stop printing for class 4
prflag		db	0	; flags for class 11 printing
clearprt	equ	01h	; break detected flag for class 11

       
;	Baud Rate divisor table for serial controller chip
brd             dw 1047         ;110
	        dw 768          ;150
	        dw 384          ;300
	        dw 192          ;600
	        dw 96           ;1200
	        dw 48           ;2400
	        dw 24           ;4800
	        dw 12           ;9600
	        dw 6            ;19200

serial_port     dw 0            ;serial port number
printer_int     dw 0            ;printer interface code
dev_pointer     dw 0            ;points into various tables to see that
	                        ;the right device is being dealt with
dev_handle      dw 0            ;handle of opened DOS device

asgetmode       dw as_getmode   ;get mode jump offset
as_seg1         dw as_seg2      ;Async driver segment (filled in by INIT)
asgetport       dw as_getport   ;get async port settings
as_seg2         dw as_seg3
assetport       dw as_setport   ;set async port settings
as_seg3         dw as_seg4
asclose         dw as_close     ;close async port
as_seg4         dw as_seg5
asopen          dw as_open      ;open (reset) async port
as_seg5         dw as_seg6
assetmode       dw as_setmode   ;set mode (xon/xoff)
as_seg6         dw as_seg7
asoready        dw as_oready    ;Async output ready check
as_seg7         dw as_seg8
asoidle         dw as_oidle     ;Async output idle check
as_seg8         dw as_seg9
asochar         dw as_ochar     ;Async character output
as_seg9         dw as_segA
asclear         dw as_clear     ;Async clear routine
as_segA         dw 0

oldasvals       db 7 dup (0)    ;list of original async values
newasvals       db 7 dup (0)    ;list of changed async values
indone          db 0            ;0 - initialization NOT done

has_modem       db 0            ; -1 = modem driver present

_md_preset      dw md_preset
                dw 0
_md_postset     dw md_postset
                dw 0

data_seg	ends


.xlist
subttl  OPEN - initialize the printer interface
.list
page

open	proc far

IF	DEBUG
	INT	3
ENDIF
        cld                     ;clear direction flag
        push ds

;Get segment address of TX driver (may be different with each call to this
;routine)
        mov cx, ds:[bx+tx_off]          ;segment table is in symphony's ds.
;Access data_seg
        mov ds, cs:data_loc

;	clear print inhibit flag
	mov	pflag,0			; printing now allowed

open_123: mov prt_used, 1                 ;set flag, printer used

        mov tx_flag, 0                  ;assume no TX driver
        cmp cx, 0                       ;is there a TX driver?
        je open_0                       ;jump if not
        mov tx_flag, 1                  ;there is one. flag it
        mov tx_segadr, cx               ;Save segment address of TX.DRV.
    
;Setup code path
	push	ax
        jms set_path

	pop ax		; BCB *******
open_0:	push ax		; BCB *******

; setup port table index	
	mov bh, 0                       ;make bx a pointer into OPEN_TABLE
        mov bl, al
        shl bx,1
        mov dev_pointer, bx             ;save it for later use
        
;       set up critical error handler for error interception
        jms     criten                  ; enable critical error handling
	pop	ax

; BCB *******open_0:
        mov as_use,0                    ;assume we do not us async driver
        mov printer_int,ax              ;save interface code

        cmp as_flag,1                   ;do we have an async driver?
        jne setup0                      ;jump if no
        call dword ptr asgetmode        ;else get async/printer mode
        mov ax,printer_int              ;get interface code back
        cmp al,bl                       ;are the codes equal?
        jne setup0                      ;not equal - continue as usual
        mov as_use,1                    ;equal - use async driver

        jms modem_preset
        call dword ptr asclose          ;close the serial port
	
        lea di,oldasvals                ;table for async driver to fill in
        call dword ptr asgetport
        lea di,newasvals
        call dword ptr asgetport
        mov ax,printer_int              ;get interface code (baud rate in ah)
        mov newasvals[2],ah
        mov al,-1                       ;default to no parity
        mov newasvals[3],al
        mov al,-2                       ;default to 8 data bits
        mov newasvals[4],al
        mov al,-1                       ;default to 1 stop bit
        cmp ah,0
        jne open0a                      ;unless 110 baud (2 stop bits)
          mov al,-2
open0a: mov newasvals[5],al
        lea si,newasvals
        call dword ptr assetport        ;set up for proper baud rate

        call dword ptr asopen
        jms modem_postset

        jmp setup1                      ;and skip port setup stuff

setup0: cmp	product,pgraph	; longer wait for pgraph
	jne	setup0_1	; jump if not pgraph
	mov	open_wait,pgraph_wait	; set longer timeout for pgraph
setup0_1:	
	mov	bx,dev_pointer
        call open_table[bx] 	;initialize port or open device	
        jz 	setup1		; jump on error return
        jump 	suerr		; jump on error return

;If there is no TX.DRV, quit.
setup1: cmp tx_flag, 1          ;Is there a TX.DRV?
        je su4                  ;Jump if true.
        jump setout             ;Otherwise, quit.

;Initialize delay for printer busy check.
su4:    ;;mov wait_var, open_wait

;Initialize attribute flags
        mov pending, 0          ;no attribute characters pending.
        mov cur_att, normal     ;current attribute is normal.
        mov att_off, none       ;machine is not attributed.
        mov cur_att_adr, 0      ;zero out address of string to turn on
                                ;attribute.
        mov res_att_adr, 0      ;zero out address of string to turn off
                                ;attribute.
        mov att_proc, 1         ;Enable attribute processing
        mov att_spc, 0          ;Don't attribute spaces.
        mov affects, 0          ;Current attribute doesn't affect spaces.
        mov overstrk, 0         ;Normal characters (not fallback overstrikes).

        mov non_att_spc_cnt,0   ;reset non-attributed space counter

;Initialize prevch and begin attr state (1-2-3/T)
	mov prev_char,0
	mov battr_flag,0
;Initialize saved attribute state
        mov cur_att_sav, normal
        mov cur_adr_sav, 0
        mov res_adr_sav, 0
        mov att_off_sav, none
        mov affects_sav, 0
        mov att_spc_sav, 0
        mov leave_on_sav, 1

;Set up simulation flags (or not, depending on path).
        mov si, pathnum
        call word ptr sim_setup[si]

;Initialize buffers (all, attribute only, or none if buffers aren't used)
        call word ptr init_buf[si]

;Send string to reset printer to power on and to defaults for this driver.
        mov es, tx_segadr               ;es gets segment address of TX.DRV.
        mov si, es:[tx_powr_on]         ;si gets address of power on string.
        jms tx_strout                   ;send it
        jnz suerr
        mov si, es:[tx_res_prt]         ;si gets address of default string.
        jms tx_strout                   ;send it
        jnz suerr

;Exit
setout: xor ax, ax                      ;Normal exit.
suerr:  mov wait_var, norm_wait         ;Error exit (set 30 second wait)
        pop ds
        ret

open	endp

check_break	proc

;	This procedure tests for break and hands back the appropriate error code
;	Note: In 123 and Sym the break is eaten by this routine.
;	      In Printgraph the break is only noticed, but left in the buffer.
	  
;	123/Sym or Pgraph?
	cmp	product,pgraph
	je	check2		; jump if we should only LOOK for break here

;	Sym and 123 control break checking
;	check for and eat control breaks - pass back an error on break
	call	dword ptr kb_brk	; call the keyboard break key routine
	and	ax,ax		; error exit on break key pressed
	jz	no_break	; jump if break not pressed
;	Break pressed!!  set flag to clear printer in a forcible way at close time
	jms 	clear_prt	; clear the parallel printers
;;	mov	prflag,clearprt	
	jmp	break_out	; exit on break!!	   

;	printgraph control break checking
check2: ; check for a control break but do not eat it
	call	dword ptr kbd_wait	; check for a key in the keyboard buffer
	cmp	ax,kbc_break		; is a break key pending?
	je	pbreak			; break key pressed! set flags and exit

no_break: ; break not pressed - no error return
	xor	ax,ax			; clear ax and flags
	ret

pbreak:	; set flag to disable printing until break key is taken graph is cleared
  	or	pflag,byte ptr char_stop

break_out: ; break pressed - pass back error
	or	ax,-1			; -1 + NZ
	stc
	ret

check_break	endp


.xlist
subttl  SET_TIME - Get minutes and seconds from system clock
.list
page
;+
;       SET_TIME - Get seconds from system clock and
;		   set the delay. 
;
;Input -  al contains time in seconds 
;Output - none
;Side Effects - none
;-

set_time       proc

        push dx
        push cx

;get clck time and set new values
	push	ax		; save timeout interval
	mov ah,2ch		;get time from DOS
	int 21h
	pop	ax		; restore timeout interval
;does seconds need to be changed? (rollover)
	add dh,al		;get new value for second delay
	cmp dh,59		;will the clck rollover
	jna adjust_min2		;store seconds - no rollover
adjust_min: sub dh,60		;clck rollover, get new value
adjust_min2: mov temp_sec,dh	;store value
finish:	pop cx			;restore reg
	pop dx
	ret
set_time 	endp

.xlist
subttl CHECK_TIME - check system clck to see if time is up
.list
page

;+
;	CHECK_TIME - check system clck to see if time is up or break pressed
;	Input	- none
;	Output	- ax = -1 time is up
;		  ax =  0 time is not up
;		  ax =  2 break key pressed (pgraph only)
;		  NZ/Z = error/no error
;		
;	Side Effects  - none
CHECK_TIME	proc

	push dx			;save registers
	push cx

	jms	check_break	; test for break
	jnz	resetreg	; exit on break being pressed

check3: ;get time from system clock
	mov ah,2ch		;get time from sys clock
        int 21h
;NOTE: this following routine is not the same as JE command
        cmp temp_sec,dh		;Second to timeout on is now??
        jne time_nout		;no, so time has not been reached

time_out: ; reset par printers, clear asynch buffer, and pass back an error code 
	jms 	clear_prt	; clear the parallel printers and asynch buffer
	or ax,-1		; Pass back error code
	stc
	jmp resetreg

time_nout: xor ax,ax		;clear carry flag
resetreg:
 	pop cx
        pop dx
        ret
CHECK_TIME      endp

.xlist
subttl  ASYNC - output a character through the Async driver
.list
page

;+
;       ASYNC - output a character through the Async driver
;               Should only be called by NEAR_CHAR!!!
;
;Input -
;       al: character
;
;Output -
;       ax: -1 if error, 0 if OK (flags set accordingly)
;
;Side Effects - dx destroyed
;-

async   proc
        push bx                 ;Push registers that are not saved by
        push si                 ;NEAR_CHAR and that we can't depend on
        push di                 ;the OCHAR call preserving.
        push es

        push ax                 ;save character
	mov al,wait_var
	jms set_time

async1: call dword ptr asoready ;check if driver can output character
        jz async2               ;yes, we're ready
	jms check_time		;is time up?
	jz async1		;not so try again
        pop bx                  ;too long - error - clean up stack and leave
        jmp as_end              ;and leave

async2: pop ax                  ;get back character
        call dword ptr asochar  ;output it
        xor ax,ax               ;clear error flags

as_end: pop es
        pop di
        pop si
        pop bx
        ret

async   endp



.xlist
subttl  SERIAL - output a character to the serial port
.list
page

;+
;       SERIAL - output a character to the serial port
;
;Input -
;       al: character
;
;Output -
;       ax: -1 if error, 0 if OK (flags set accordingly)
;
;Side Effects - dx destroyed
;-

serial  proc

        push ax                 ;save character

        mov dx,serial_port      ;modem control register
        add dx,4
        mov al,3                ;dtr and rts
        out dx,al

;Wait for not busy (CTS and DSR high)
        mov dx,serial_port      ;modem status register
        add dx,6

;wnl 05/25/84
	mov al,wait_var		; get time to wait
	jms set_time		; add to time on sys clck

serlp1: in al, dx               ;8 cycles
        and al, 60q             ;4 cycles
        cmp al, 60q             ;4 cycles
        je ser1                 ;4 cycles
	jms check_time		;check to see if time is up
	jz serlp1		;no, so try again
;	clean up stack and pass back error code
        pop bx                  ;busy too long
        jmp sererr

;end 05/25/84

ser1:   mov dx,serial_port      ;line status register
        add dx,5
        in al,dx
        test al,40q             ;transmitter holding register empty ?
	jnz	ser2		; jump when ready
	jms	check_time	; stop waiting or control-break?
	jz	ser1		; jump if still ok to wait
	pop	bx		; clear the stack
        jmp	sererr		; timeup - error exit

ser2:   pop ax                  ;get character
        mov dx,serial_port      ;transmit data buffer
        out dx,al

;Normal return
        xor ax, ax              ;set zero flag
sererr: ret			; error return

serial  endp

.xlist
subttl  PARALLEL - output a character to the parallel port
.list
page

;+
;       PARALLEL - output a character to the parallel port
;                  Input  - al: character
;                  Output - ax: -1 if error, 0 if OK (flags set accordingly)
;                  Side Effects - dx destroyed
;-

parallel      proc
        mov dx,0                ;assume parallel interface 0
        test printer_int,2      ;interface 0 or 1 ?
        jz par1                 ;0
          mov dx,1              ;1

par1:   push ax                 ;save character

;Test for printer busy.

;wnl 05/25/84
	mov al,wait_var		; number of seconds to wait for ready
	jms set_time		; set up timer for wait time

parlp0: mov ah,PRT_PORT_STAT    ;
        call cs:toscall         ; get port status bits
        test ah,80h             ; is it ready?
        jnz par2                ; jump on ready
	jms check_time		;is time up?
	jz parlp0		;no, so try again

        pop bx                  ;busy too long - time-out error - clean up stack
        jmp perr2		; pass back error 

par2:   pop ax
        mov ah,PRT_WRITE_CHAR   ;send character to printer
        call cs:toscall
        test ah,29h             ;error ?
        jnz perr                ;jump if true to error exit

;Normal return
        xor ax,ax
        ret                     ;OK return

;Return with error (non-zero return)
perr:   or ax, 0ffffh		; set non-zero return
perr2:  ret

parallel        endp

.xlist
subttl  CLEAR PORT - Clear out the output buffers and printer buffer
.list
page

clear_ser proc
;	Clear out bytes in the printer connected to the serial printer      
;	get the string to output

;	NOTE: We would like to clean up the printer here but the code is
;	not truly reentrant.  So, no bytes are sent to the printer from
;	this routine.

	mov	prflag,0		; clear out the printer flags just in case
;	clear the asynch buffer if was used
	test	as_use,0ffh		; asynch used flag set?
	jz	clear_ser_e		; jump if not
	call dword ptr asclear		; clear the asynch buffers and flags	
clear_ser_e:
	ret			; exit
clear_ser endp

clear_par proc
;	Clear out bytes in the printer connected to the parallel printer      
        mov dx,0                ;assume parallel interface 0
        test printer_int,2      ;interface 0 or 1 ?
        jz clear_par1		;0
        mov dx,1              	;1
clear_par1: mov ah,PRT_RESET_PAR ; clear printer interface command
        call cs:toscall
	xor	ax,ax		; return with success
	ret
clear_par endp

clear_prt	proc
;	clear out all buffers and the printer buffers as well

	mov	bx,dev_pointer		; point at selected port
	call	clear_prt_tab[bx]	; call the routine for this port
	ret				; exit

clear_prt	endp


.xlist
subttl DOS_OUT - output a binary character to an open DOS device
.list
page

;+
; DOS_OUT - output a binary character to an open DOS device
;             Input - al: char
;                     dev_handle: handle of opened device
;             Output - success - ax: 0, zero flag set
;                      failure - ax: -1, zero flag cleared.
;             Side Effects - none
;-

data_seg        segment public
dev_char        db 0
data_seg        ends

dos_out proc    near


        mov dev_char, al        ;send a character
        mov bx, dev_handle
        mov cx, 1
        lea dx, dev_char
        mov ah, 40h
        int 21h
        jc dso_err              ;jump if error
        cmp ax, 1               ;one byte written?
        je dso_ok               ;jump if true
dso_err:
        or ax, -1               ;flag error
        jmp dso_out
dso_ok:
        xor ax, ax              ;flag success
dso_out:
        ret                     ;return

dos_out endp


.xlist
subttl NEAR_CHAR - output a binary character to the printer
.list
page

;+
; NEAR_CHAR - output a binary character to the printer
;             Input - al: char
;             Output - success - ax: 0, zero flag set
;                      failure - ax: -1, zero flag cleared.
;             Side Effects - none
;-

near_char       proc near
IF	DEBUG
	INT	3
ENDIF
        push bx
        push dx
        push cx
	push	di
	push	si

        cmp as_use,1            ;should we use async port
        jne nc1                 ;jump if no
        jms async
        jmp ncend

nc1:    mov bx, dev_pointer     ;point into OUT_TABLE
        call out_table[bx]

ncend: 	pop	si
	pop	di
	pop cx
        pop dx
        pop bx
        ret                     ;return

near_char       endp

;Note: NAME_TABLE, BAUD_TABLE, OPEN_TABLE, DEV_TABLE, CLOSE_TABLE and OUT_TABLE
;must correspond.

port_table      dw name_table
                dw baud_table

name_table      dw port1
                dw port2
                dw port3
                dw port4
                dw dos1
                dw dos2
                dw dos3
                dw dos4
                dw 0

port1           db "Parallel 1",0
port2           db "Serial 1",0
port3           db "Parallel 2",0
port4           db "Serial 2",0
dos1            db 'DOS Device LPT1:',0
dos2            db 'DOS Device LPT2:',0
dos3            db 'DOS Device LPT3:',0
dos4            db 'DOS Device LPT4:',0


baud_table      db nodos_nobaud
                db nodos_yesbaud
                db nodos_nobaud
                db nodos_yesbaud
                db yesdos_nobaud
                db yesdos_nobaud
                db yesdos_nobaud
                db yesdos_nobaud


data_seg        segment public

;OPEN_TABLE is a table of entry points to routines to initialize ports
open_table      dw parallel_open
                dw ser_open
                dw parallel_open
                dw ser_open
                dw dos_open
                dw dos_open
                dw dos_open
                dw dos_open

;CLOSE_TABLE is a table of entry points to routines which close a DOS device
close_table     dw dummy_close
                dw dummy_close
                dw dummy_close
                dw dummy_close
                dw dos_close
                dw dos_close
                dw dos_close
                dw dos_close

;OUT_TABLE is a table of entry points to routines to output bytes
out_table       dw parallel
                dw serial
                dw parallel
                dw serial
                dw dos_out
                dw dos_out
                dw dos_out
                dw dos_out

;CLEAR_PRT_TAB is a table of routines to clear out the extra garbage bytes in
;the printer and buffers when control break has been pressed. 
clear_prt_tab	dw clear_par		; clear out the parallel port
		dw clear_ser		; clear out the serial port
		dw clear_par		; clear out the parallel port
		dw clear_ser		; clear out the serial port
		dw dummy_close		; dummy routine
		dw dummy_close		; dummy routine
		dw dummy_close		; dummy routine
		dw dummy_close		; dummy routine

;DEV_TABLE is a table of addresses of name strings for DOS devices
dev_table       dw dummy_string
                dw dummy_string
                dw dummy_string
                dw dummy_string
                dw lpt1_string
                dw lpt2_string
                dw lpt3_string
                dw lpt4_string

dummy_string    db 0
lpt1_string     db 'LPT1',0
lpt2_string     db 'LPT2',0
lpt3_string     db 'LPT3',0
lpt4_string     db 'LPT4',0

data_seg        ends

.xlist
subttl  DUMMY_CLOSE  --  Signal success and return
.list
page

;+
; DUMMY_CLOSE  -  signal success and return
;       Input - none
;       Output - succes - ax: 0, zero flag set.
;-

dummy_close     proc near
        xor ax, ax
        ret
dummy_close     endp


.xlist
subttl  DOS_CLOSE  --  Close a DOS device, if one is open
.list
page

;+
; DOS_CLOSE  -  Close a DOS device
;       Input - none
;       Output - succes - ax: 0, zero flag set.
;                failure - ax: -1, zero flag cleared.
;-

dos_close       proc near

        mov bx, dev_handle      ;close a file
        mov ah, 3Eh
        int 21h
        jnc dc_ok               ;jump if ok
        or ax, -1               ;flag error
        jmp dc_out
dc_ok:
        xor ax, ax              ;flag ok
dc_out:
        ret                     ;return

dos_close       endp


.xlist
subttl  CLOSE  --  Close a DOS device, if one is open
.list
page

;+
; CLOSE  -  Close a DOS device, if one is open
;       Input - none
;       Output - succes - ax: 0, zero flag set.
;                failure - ax: -1, zero flag cleared.
;-

close	proc far

        cld             ;clear direction flag
	mov	ah,PRT_CLOSE_PAR
        call    cs:toscall

;Access data_seg
        push ds
        mov ds, cs:data_loc
     
;	clean up buffers before exiting - dump anything in the buffers
	mov	si,pathnum	; get the printers buffer path
	call	init_buf[si]	; clear the buffers
	call	sim_setup[si]	; clear all simulation flags 	     

;	clear print inhibit flag
	mov	pflag,0
close0:
;	disable crit error hadeling if enabled	
	call	critdis		; disable critical error interception

;	Close the Asynch driver if it is being used

	cmp as_use,1		;are we using async driver?
	jne close3		;jump if not
	mov al,short_wait	;get time to wait
	jms set_time		;add to time on sys clck

close1:	call dword ptr asoidle		;is the Async output queue empty?
	cmp ax,0			;ax = 0 if yes
	je close2			;so jump if queue is empty
	jms check_time			;is time up?
	jz close1			;no, so try again
;;	jump close4			; exit

close2:	
;	set the comm seetings to their previous state after clearing the buffer
	jms modem_preset
	call dword ptr asclose		;otherwise close async port
	lea si,oldasvals
	call dword ptr assetport	;set up for proper baud rate
	call dword ptr asopen		;and re-open the async port
	jms modem_postset
	jmp	close4			; exit       

close3:	mov bx, dev_pointer
        call close_table[bx]

close4: pop ds

        ret

close   endp


.xlist
subttl  PRESET  --  Preset the modem, if one exists
.list
page

;+
; PRESET  -  Preset the modem, if one exists
;       Input - none
;       Output - none
;-

modem_preset    proc

        cmp has_modem,0
        je mdps
          call dword ptr _md_preset
mdps:   ret

modem_preset    endp

.xlist
subttl  POSTSET  --  postset the modem, if one exists
.list
page

;+
; POSTSET  -  postset the modem, if one exists
;       Input - none
;       Output - none
;-

modem_postset   proc

        cmp has_modem,0
        je mdpt
          call dword ptr _md_postset
mdpt:   ret

modem_postset   endp

        include sprint1.inc
        include sprint2.inc


include dos.inc

ERR_TONE	    equ  300
ERR_DURATION  equ  150


public  ccSound
public  ccDelay1
public  ccDelay
public  ccNoSound
public  ccMakeSound
public  ccSoundError
public  ccSetVectorInt
public  ccGetVectorInt

Codesg  segment  para  public  'code'
    assume  cs:codesg, ds:codesg

;****************************************************************************
; Generate a speaker tone.
; Input
;   AX    tone
; Return
;    none
;****************************************************************************

ccSound  proc  near
    push   ax
    push   bx
    push   dx

    mov    bx,ax
    mov    ax,34ddh
    mov    dx,0012h
    cmp    dx,bx
    jnc    s_ret
    div    bx
    mov    bx,ax
    in     al,61h
    test   al,03h
    jne    s_1
	or     al,03h
    out    61h,al
    mov    al,0b6h
    out    43h,al

s_1:
    mov    al,bl
    out    42h,al
    mov    al,bh
    out    42h,al

s_ret:
    pop    dx
    pop    bx
    pop    ax

    ret
ccSound  endp

;****************************************************************************
; Delay sound
; Input
;   none
; Return
;   none
;****************************************************************************

ccDelay1  proc  near
	push   cx

	mov    cx,00eeh

d1_1:	
    loop   d1_1

	pop    cx
	ret
ccDelay1	endp

;****************************************************************************
; Perform a do nothing loop.
; Input
;   AX    loop count
; Return
;   none
;****************************************************************************

ccDelay  proc  near
	push   cx

	mov    cx,ax
	jcxz   d_ret

d_1:
	call   ccDelay1
	loop 	d_1

d_ret:
	pop    cx

	ret
ccDelay  endp


;****************************************************************************
; No sound
; Input
;   none
; Return
;   none
;****************************************************************************

ccNoSound	 proc  near
	push   ax

	in     al,61h
	and    al,0fch
	out    61h,al

	pop    ax

	ret
ccNoSound	 endp

;****************************************************************************
; Make sound
; Input
;   CX    duration
;   DX    tone
; Return
;   none
;****************************************************************************

ccMakeSound  proc  near
    push  ax

    mov    ax,dx
    call   ccSound
    mov    ax,cx
    call   ccDelay               
    call   ccNoSound
    pop    ax

    ret
ccMakeSound  endp


;****************************************************************************
; Make sound error
; Input
;   None
; Return
;   None
;****************************************************************************

ccSoundError  proc near
    push  cx
    push  dx

    mov   cx, ERR_DURATION
    mov   dx, ERR_TONE
    call  ccMakeSound

    pop   dx
    pop   cx
    ret
ccSoundError endp

;****************************************************************************
; Set Interrupts Vector :- Hook interrupt to DOS
; Input 
;   DS:DX	new interrupt vector
;   AL    interrupt number
; Return
;   none
;****************************************************************************

ccSetVectorInt  proc  near
    push  ax

    mov   ah, SET_VECTOR
    int   DOS
    pop   ax

    ret
ccSetVectorInt  endp

;****************************************************************************
; Get Interrupts Vector :- Read interrupt vector from DOS
; Input   
;   AL    interrupt number to get
; Return
;   ES:BX	interrupt vector
;****************************************************************************

ccGetVectorInt  proc  near
    push  ax

    mov   ah, GET_VECTOR
    int   DOS
    pop   ax

    ret
ccGetVectorInt  endp

Codesg  ends
        end  



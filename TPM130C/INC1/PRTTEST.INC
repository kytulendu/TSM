test_data	label	byte
%out	Include	PRINT17.db ...
include	print17.db
TEST_DATA_LEN	=	$ - offset test_data

out_to_prn	proc	near
otp_loop:
	mov	ah,0
	mov	dx,0
	mov	al,[si]
	int	17h
	inc	si
	loop	otp_loop
	ret
out_to_prn	endp

out_to_con	proc	near
otc_loop:
	mov	ah,14
	mov	al,[si]
	int	10h
	inc	si
	loop	otc_loop
	ret
out_to_con	endp

test_alt_ins	proc	near
	push	ax
	push	bx
	mov	ah, _TSM_MUX_NUM
	mov	bh, _TVM_CHANNEL_NUM
	mov	al, _V_CHECK_BLANK
	mov	bl, _TOGGLE_CHECK_BLANK_MODE
	int	MULTIPLEXER_INT
	pop	bx
	pop	ax
	ret
test_alt_ins	endp

test_print	proc	near
	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	push	si
	push	ds

;;	call	test_alt_ins
;;	call	test_alt_ins

	mov	ax,cs
	mov	ds,ax
	assume	ds:code

	mov	si,offset test_data
	mov	cx,TEST_DATA_LEN

	call	out_to_prn

	pop	ds
	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
test_print	endp
		


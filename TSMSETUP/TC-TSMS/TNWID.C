/*
; FILE		tnwid.c
; NAME		width at specified length
; PROJECT	TSM/l : Thai System Manager /Library
; CREATE	DEC.11/87 -- VI S.prasit
; SYSTEM	MS-DOS 3.20
; REQUIRE	TSM, AT8708 char-set
; USE		msc 4.00
;
; SYNTAX	(WORD)tnwid(char*, WORD)
*/
#include	"stddf.h"
#include	"tsml.h"

WORD	tnwid(where, len)
char	*where;
WORD	len;
{
extern	cxlat(char);
REG WORD rr;
WORD	ii;
char	cc;

for(ii = rr = 0; (cc = where[rr]) &&(rr <len); rr++)
 if(cxlat(cc) <UV1) ii++;		/* if(isadv) */
return(ii);
}

/**/

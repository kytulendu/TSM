/*
; FILE		stddf.h (c) : standard name
; PURPOSE	definitions conventionally used in most languages
; RELATE	*.c&
; CREATE	NOV.16/87 -- VI S.prasit
; MAKE		include
;
; Rearranged from xdef.h (FEB.20/87)
*/
#define NOP
#define NO		0
#define YES		~NO
#define OFF		0
#define ON		1
#define EOS		'\0'	/* end-of-string		*/
#define NL		'\n'	/* this comes from PROLOG	*/

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
; popular ASCII characters
*/
#define NUL		'\x0'
#define CR		'\xd'
#define LF		'\xa'
#define BEL		'\x7'
#define BS		'\x8'
#define TAB		'\x9'
#define ESC		'\x1b'
#define SPC		'\x20'	/* SP, SPACE are ambiguous	*/

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
; type & class
*/
#define REG		register

typedef unsigned char	BYTE;
typedef unsigned short	WORD;
typedef unsigned long	DWORD;
typedef unsigned short	HANDLE;
typedef unsigned	FIELD;	/* for bitwise structure	*/

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
; exit codes
*/
#define X_NONE		0	/*=  0000, general message	*/
#define X_WARN		1	/*=  0001, may not correct	*/
#define X_USER		2	/*=  0010, correctable		*/
#define X_BAD		4	/*=  0100, uncorrectable	*/
#define X_LIMIT		8	/*=  1000, cannot support	*/
#define X_SYSTEM	16	/*= 10000, unexpected		*/

/*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
; macro function
*/
#define hibyte(x)	(BYTE)*((BYTE*)(&(x)) +1)
#define lobyte(x)	(BYTE)(x)
#define hiword(x)	(WORD)*((WORD*)(&(x)) +1)
#define loword(x)	(WORD)(x)
#define until(x)	while(!(x))

/**/

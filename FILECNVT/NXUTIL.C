/*
; FILE		nxutil.c
; PROGRAM	nxutil.obj
; PURPOSE	Keep useful gernel common routione
; SYSTEM		DOS
; USE			Borland C++ 2.0
; CREATE		6 Jun 1991 -- Supoat
; UPDATE		
*/
#include	<stdio.h>
#include	<stdarg.h>
#include	<dos.h>
#include	<stdlib.h>
#include	"nxutil.h"

/*-----------
  adjust_int - convert 68000's integer to 8086's integer
 -----------*/
void	adjust_int( void *pnum )
{
	char temp;

	/* exchange high byte & low byte */
	temp = *((char *)pnum);
	*((char *)pnum) = *((char *)pnum + 1);
	*((char *)pnum + 1) = temp;
}

/*----------------
  make byte width - find number of bytes to hold the bits
 ----------------*/
int	make_byte_width( int bit_width )
{
	if ( bit_width == 0 )
		return ( 0 );

	if ( bit_width % 8 )
		return ( ( bit_width / 8 ) + 1);
	else
		return ( bit_width / 8 );
}

/*-------------
  Write Status
 --------------*/
void write_status(char *fmt, ... )
{
	va_list  argptr;				/* Argument list pointer	*/
	static char str[255];		/* Buffer to build sting into	*/
	static int savecount = 0;
	int count;
	int i;

	va_start( argptr, fmt );					/* Initialize va_ functions	*/
	count = vsprintf( str, fmt, argptr );	/* prints string to buffer		*/

	/* clear extend part */
	for (i=count; i< savecount ;i++)
	{
		putchar(0x08);
		putchar(0x20);
		putchar(0x08);
	}

	/* skip to start position */
	for (i=0; i< savecount ;i++)
		putchar(0x08);

	if (count)
		printf( str );								/* Send string to screen 	*/

	savecount = count;							/* save for next use			*/
	va_end( argptr );								/* Close va_ functions		*/
}

/*
; FILE		nxutil.h
; PURPOSE	nxutil header file
; SYSTEM		DOS
; USE			Borland C++ 2.0
*/

#ifndef NXUTIL_H
#define NXUTIL_H

void	adjust_int( void *pnum );
int	make_byte_width( int bitwidth );
void	write_status(char *fmt, ... );

#endif	/* NXUTIL_H */

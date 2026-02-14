/*
; FILE		nxmem.h
; PURPOSE	Handle memory allocation
; SYSTEM		DOS
; USE			Borland C++ 2.0
*/

#ifndef NXMEM_H
#define NXMEM_H

void	*xmalloc( unsigned int size);
void	*xcalloc( unsigned int size);
int	xfree( void *p );
void	far *xfmalloc( unsigned long size);
void	far *xfcalloc( unsigned long size);
int	xffree( void far *p );
void	copy_mem( void far *source, void far *target, unsigned int size);
void	setup_memory( void );
void	show_memory( void );

#endif	/* NXMEM_H */

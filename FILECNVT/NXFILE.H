/*
; File		NXFILE.H
; Purpose	Header file	for XFILE library
; System		DOS
; Compiler	Turbo C 2.0
; Create		August/1988 - Supoat
; Update		Feb 27/1991 - Supoat
;				- update comment header
;				Jan 14/1991 - Supoat
;
*/
#ifndef NXFILE_H
#define NXFILE_H

FILE	*xfopen( char *filename, char *mode );
int	xfclose( FILE *stream );
int	xfcloseall( void );
int	xfseek( FILE *stream, long offset );
int	xfseekn( FILE *stream, long offset );
int	xfread( FILE *stream, void *buffer, unsigned int size );
int	xfwrite( FILE *stream, void *buffer, unsigned int size );
long	xfsize( FILE *stream );
long	xftell( FILE *stream );
int	xfcopy( FILE *instream, FILE *outstream );
void	xexit( int );
int	xfwbuff( char *name, int index, void *buffer, unsigned int count  );
int	xfrbuff( char *name, int index, void *buffer, unsigned int count  );

#endif	/* NXFILE_H */
/* end-of-file */

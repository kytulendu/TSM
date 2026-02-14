/*
; File		NXFILE.C
; Purpose	File library with Errors detection
; System		DOS
; Compiler	Microsoft C 5.1 or Turbo C 2.0
; Create		August/1988 - Supoat
; Update		May 16/1990 - Supoat
;				- update comment header
;				Jan 14/1991 - Supoat
;				- change type
;
*/
#include  <io.h>
#include  <stdio.h>
#include  <string.h>
#include	"nxmem.h"
#include  "nxfile.h"

/*---------------
  eXtened fopen
 ---------------*/

FILE	*xfopen( char *fname, char *fmode )
{
	FILE	*fp;

	if ( ( fp = fopen ( fname, fmode ) ) == NULL )
	{
		fprintf( stderr, "Error: can't opend file %s\n", fname );
		xexit( 1 );
	}

	return ( fp );
}

/*---------------
  eXtened fclose
 ---------------*/

int	xfclose( FILE *fp )
{
	if ( fclose( fp ) == EOF )
	{
		fprintf( stderr, "Error: Closing file failed\n" );
		xexit( 1 );
	}

	return( 1 );
}

/*---------------
  eXtened fcloseall
 ---------------*/

int	xfcloseall( void )
{
	if ( fcloseall() == EOF )
	{
		fprintf( stderr, "Error: Closing all file failed\n" );
		xexit( 1 );
	}

	return( 1 );
}

/*---------------
  eXtened fseek
 ---------------*/

int	xfseek( FILE *fp, long foffset )
{
	if ( fseek( fp, foffset, SEEK_SET ) )
	{
		fprintf( stderr, "Error: Seeking file failed\n" );
		xexit( 1 );
	}

	return( 1 );
}

/*------------------
  eXtened fseek next
 -------------------*/

int	xfseekn( FILE *fp, long foffset )
{
	if ( fseek( fp, foffset, SEEK_CUR ) )
	{
		fprintf( stderr, "Error: Seeking file failed\n" );
		xexit( 1 );
	}

	return( 1 );
}

/*---------------
  eXtened fread
 ---------------*/

int	xfread( FILE *fp_in, void *buffer, unsigned int count )
{
	if ( ( fread( buffer, sizeof( char ), count, fp_in ) )
	      != count )
	{
		fprintf( stderr, "Error: Reading file failed\n" );
		xexit( 1 );
	}

	return( 1 );
}

/*---------------
  eXtened fwrite
 ---------------*/

int	xfwrite( FILE *fp_out, void *buffer, unsigned int count )
{
	if ( ( fwrite( buffer, sizeof( char ), count, fp_out ) )
	      != count )
	{
		fprintf( stderr, "Error: Writing file failed\n" );
		xexit( 1 );
	}

	return( 1 );
}

/*---------------
  eXtened fsize
 ---------------*/

long xfsize( FILE *fp )
{
	long	flength;

	flength = filelength( fileno ( fp ) );

	if ( flength == -1L )
	{
		fprintf( stderr, "Error: Finding file length failed\n" );
		xexit( 1 );
	}

	return( flength );
}

/*---------------
  eXtened ftell
 ---------------*/

long	xftell( FILE *fp )
{
	long	foffset;

	foffset = ftell( fp );
	if ( foffset == -1L )
	{
		fprintf( stderr, "Error: Getting file pointer failed\n" );
		xexit( 1 );
	}

	return( foffset );
}

/*---------------
  eXtened exit
 ---------------*/

void	xexit( int errno )
{
	(void)exit( errno );
}

/*---------------
  eXtened fcopy
 ---------------*/

int	xfcopy( FILE *fp_in,FILE	*fp_out )
{
#define COPY_BUFFER_SIZE 1024*8
	char *buffer;
	long	l;
	int	rw_byte;
	
	buffer = xmalloc( COPY_BUFFER_SIZE );

	/* copy file */
	for ( l = xfsize( fp_in ); l > 0; l -= rw_byte )
	{
		rw_byte = ( l >= COPY_BUFFER_SIZE ) ? COPY_BUFFER_SIZE : (int)l;

		xfread( fp_in, buffer, rw_byte );
		xfwrite( fp_out, buffer, rw_byte );
	}

	return( xfree( buffer ) );
}

/*---------------
  eXtened write buff
 ---------------*/

int	xfwbuff( char *name, int index, void *buffer, unsigned int count  )
{
	FILE *fp_buff;
	char fname[14];
	
	sprintf(fname,name,index);
	fp_buff = xfopen ( fname, "w+b" );		/* open file */
	xfwrite(fp_buff, buffer, count);
	xfclose(fp_buff);
	return( 1 );
}

int	xfrbuff( char *name, int index, void *buffer, unsigned int count  )
{
	FILE *fp_buff;
	char fname[14];
	
	sprintf(fname,name,index);
	fp_buff = xfopen ( fname, "rb" );		/* open file */
	xfread(fp_buff, buffer, count);
	xfclose(fp_buff);
	return( 1 );
}

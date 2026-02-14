/*
; FILE		nxmem.c
; PROGRAM	nxmem.obj
; PURPOSE	Handle memory allocation
; SYSTEM		DOS
; USE			Borland C++ 2.0
; CREATE		Feb 1991 -- Supoat
; UPDATE		
;
*/
#include	<stdio.h>
#include	<mem.h>
#include	<dos.h>
#include	<stdlib.h>
#include	<alloc.h>
#include	"nxfile.h"
#include	"nxmem.h"

long	mem_avail = 0;

/*---------------
  eXtened malloc
 ---------------*/
void	*xmalloc( unsigned int size )
{
	void	*mp;

	if ( ( mp = malloc( size ) ) == NULL )
	{ 
		fprintf( stderr,"Error: can't allocate near heap memory %05XH\n", size );
		xexit( 1 );
	}

	return( mp );
}


/*---------------
  eXtened calloc
 ---------------*/
void	*xcalloc( unsigned int size )
{
	void	*mp;

	if ( ( mp = calloc( size,1 ) ) == NULL )
	{ 
		fprintf( stderr,"Error: can't allocate near heap memory %05XH\n", size );
		xexit( 1 );
	}

	return( mp );
}

/*---------------
  eXtened free
 ---------------*/
int	xfree( void *mp )
{
	free( mp );
	return( 1 );
}

/*-------------------
  eXtened far malloc
 -------------------*/
void far	*xfmalloc( unsigned long size )
{
	void far *mp;

	if ( ( mp = farmalloc( size ) ) == NULL )
	{ 
		fprintf( stderr,"Error: can't allocate far heap memory %05LXH\n", size );
		xexit( 1 );
	}

	return( mp );
}


/*-------------------
  eXtened far calloc
 -------------------*/
void far *xfcalloc( unsigned long size )
{
	void far	*mp;

	if ( ( mp = farcalloc( size,1 ) ) == NULL )
	{ 
		fprintf( stderr,"Error: can't allocate far heap memory %05LXH\n", size );
		xexit( 1 );
	}

	return( mp );
}

/*---------------
  eXtened far free
 ---------------*/
int	xffree( void far *mp )
{
	farfree( mp );
	return( 1 );
}

/*----------------------------
  Copy memory between segment
 ----------------------------*/
void	copy_mem( void far *source, void far *target, unsigned int size )
{
	movedata( FP_SEG( source ), FP_OFF( source ),
			  FP_SEG( target ), FP_OFF( target ), size );
}

/*------------------------------------
   Setup memory before start program
 ------------------------------------*/
void	setup_memory( void )
{
	/* keep size of current free memory */
	mem_avail = farcoreleft();
}

/*--------------------------------
  Show memory after stop program
 ---------------------------------*/
void	show_memory( void )
{
	int i;
	long	used = farcoreleft();

	printf( "\n");
	if ( farheapcheck() == _HEAPCORRUPT )
		printf( "Heap is corrupted.\n");
	else
		printf( "Heap is OK.\n");
		
	printf( "Total memory available       = %luk\n", mem_avail/1024);
	printf( "Toatl memory left            = %luk\n", used/1024);

}	

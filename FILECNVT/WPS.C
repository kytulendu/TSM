#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <mem.h>
#include <ctype.h>
#include <io.h>
#include "nxmem.h"
#include "nxfile.h"
#include "nxutil.h"
#include "convert.h"

extern char ver_msg[];
extern char copyright[];
extern char code_desc[];
extern char wps_usage[];

#define	BUFSIZE		1024

FILE *input_stream;			/* pointer to input file	     */
FILE *output_stream;			/* pointer to output file	     */

long stream_size;				/* input stream size */

unsigned char *inbufptr;	/* input buffer pointer */
unsigned char *outbufptr;	/* output buffer pointer */
long	sum_ord_error=0;	/* error in order */
long	sum_dup_error=0;	/* error in dup */

unsigned int convert(unsigned char *ip,unsigned char *op,unsigned int len)
{
	unsigned int newlen;
	
	trans(ip,len);
   /* newlen = expand(ip,op,len);*/
   newlen = len;
	memcpy(op,ip,newlen);
	sum_dup_error+= cutdup1(op,newlen,0x20);
	sum_ord_error+= correct(op,newlen);
	sum_dup_error+= cutdup2(op,newlen,0x20);
	return(newlen);
}

void main(argc,argv)
int argc;
char *argv[];
{
	int output_size, read_size;
	long foffset;

	printf("Word processor File Converted Code Utility, ");
	printf(ver_msg);
	printf("\n");
	printf(copyright);
	printf("\n");

	printf(code_desc);
	printf("* - Allow control characters *\n");

	if (argc < 3)	/* reguired 2 file name */
	{
		printf(wps_usage);
		exit(1);
	}

	if ( strcmp(argv[1],argv[2]) ==0 )
	{
		printf("Error: can't use the same file name:- %s\n",argv[1]);
		exit(1);
	}

	input_stream = xfopen(argv[1],"rb");
	output_stream = fopen(argv[2],"wb");
	inbufptr = xmalloc(BUFSIZE);
	outbufptr = xmalloc(2*BUFSIZE);
	stream_size = xfsize(input_stream);

	for (foffset=0; foffset < stream_size ; foffset+= BUFSIZE )
	{
		if ( stream_size - foffset < BUFSIZE )
			read_size = stream_size - foffset;
		else
			read_size = BUFSIZE;
			
		write_status("Converting bytes = %ld ",foffset);
		xfread(input_stream,inbufptr,read_size);
		if (read_size > 0)
		{
			output_size = convert(inbufptr,outbufptr,read_size);
			xfwrite(output_stream,outbufptr,output_size);
		}
	}

	write_status("");
	xfcloseall();
	printf("Conversion Complete\n");
	printf("Wrong characters sequence found  = %ld\n",sum_ord_error);
	printf("Wrong duplicate vowel found = %ld\n",sum_dup_error);

}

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
extern char wk1_usage[];

#define	BUFSIZE			1024*32
#define	BOF_TYPE			"\x00\x00"
#define	EOF_TYPE			"\x01\x00"
#define	LABEL_TYPE		"\x0F\x00"
#define	FORMULA_TYPE	"\x10\x00"
#define	FOOTER_TYPE		"\x25\x00"
#define	HEADER_TYPE		"\x26\x00"
#define	GRAPH_TYPE		"\x2D\x00"
#define	NGRAPH_TYPE		"\x2E\x00"
#define	STRING_TYPE		"\x33\x00"

FILE *input_stream;			/* pointer to input file	     */
FILE *output_stream;		/* pointer to output file	     */

char *input_buffer;			/* buffer to keep data of input file */
char *output_buffer;		/* buffer to keep data of output file*/

unsigned char *bufptr;		/* buffer pointer */
char cstr[30];
long	sum_ord_error=0;	/* error in order */
long	sum_dup_error=0;	/* error in dup */

struct _rectype
	{
	unsigned int rectype;	/* Record Type */
	unsigned int reclen;	/* Record Length */
	} lotusrec;

struct _recbody
	{
	unsigned char type;
	unsigned int column;
	unsigned int row;
	} textrec;

void cell_name(char *str, unsigned int col,unsigned int row)
{
	unsigned int i;
	unsigned char c1,c2;

	if (col > 26)
	{	
			i = (col / 26);
			col -= i*26;
			c1 = 'A'+i;
			c2 = 'A'+ col;
			sprintf(str,"%c%c%d",c1,c2,row);
	}
	else
	{
			c1 = 'A'+ col;
			sprintf(str,"%c %d",c1,row);	/* add blank */
	}
}

void convert(unsigned char *p,unsigned int len)
{
	if (len==0)
		return;
	trans(p,len);
	sum_dup_error+= cutdup1(p,len,0x20);
	sum_ord_error+= correct(p,len);
	sum_dup_error+= cutdup2(p,len,0x20);
}

void main(argc,argv)
int argc;
char *argv[];
{
	printf("Lotus 1-2-3 .WK1 File Converted Code Utility, ");
	printf(ver_msg);
	printf("\n");
	printf(copyright);
	printf("\n");
	printf(code_desc);

	if (argc < 3)	/* reguired 2 file name */
	{
		printf(wk1_usage);
		exit(1);
	}

	if ( strcmp(argv[1],argv[2]) ==0 )
	{
		printf("Error: can't use the same file name:- %s\n",argv[1]);
		exit(1);
	}

	input_stream = xfopen(argv[1],"rb");
	output_stream = xfopen(argv[2],"wb");
	bufptr = xmalloc(BUFSIZE);

	xfread(input_stream, &lotusrec,sizeof(lotusrec));
	if ( memcmp(&lotusrec.rectype,BOF_TYPE,2)!=0 )
	{
		printf("Error: not worksheet format %s\n",argv[1]);
		exit(1);
	}

	printf("Converting cell ");

	for (;( memcmp(&lotusrec.rectype,EOF_TYPE,2)!=0 );)
	{
		xfwrite(output_stream,&lotusrec,sizeof(lotusrec));
		memset(bufptr,0x99,BUFSIZE);
		xfread(input_stream,bufptr,lotusrec.reclen);
		if ( (memcmp(&lotusrec.rectype,LABEL_TYPE,2)==0) ||
			  (memcmp(&lotusrec.rectype,STRING_TYPE,2)==0))
		{
			int col = *(bufptr+1) + 256*(*(bufptr+2));
			int row = *(bufptr+3) + 256*(*(bufptr+4));
			cell_name(cstr,col,row);
			write_status("%s",cstr);
			/* p+= 5; skip cell format, row, column */
			convert(bufptr+5,lotusrec.reclen-5);
		}
		else
		if ( memcmp(&lotusrec.rectype,FORMULA_TYPE,2)==0 )
		{
			int col = *(bufptr+1) + 256*(*(bufptr+2));
			int row = *(bufptr+3) + 256*(*(bufptr+4));
			int size = *(bufptr+13) + 256*(*(bufptr+14));
			unsigned char *p = bufptr+15;	// start buffer
			unsigned char *ep = p+size;	// end buffer
			cell_name(cstr,col,row);
			write_status("%s",cstr);
			do {
					if (*p == 0x00)
						p+=1+8;			//skip floating point 8 byte
					else
					if (*p == 0x01)
						p+=1+4;			//skip coordinate 4 byte
					else
					if (*p == 0x02)
						p+=1+8;			//skip range 8 byte
					else
					if (*p == 0x03)
						break;			//end of formula
					else
					if (*p == 0x04)
						p+=1;				//skip parenteses
					else
					if (*p == 0x05)
						p+=1+2;			//skip integer
					else
					if (*p == 0x06)
					{
						int j;
						p+=1;				//skip opcode
						for (j=0;*(p+j);j++);	// find asciiz size
						convert(p,j);
						p+=j+1;
					}
					else
					if ( (*p >= 0x50) && (*p <= 0x79) )
						p+=1+1;		// skip variable length argument
					else
					switch(*p)
					{
					 	case 0x30:
					 	case 0x36:
					 	case 0x38:
					 	case 0x39:
					 	case 0x3A:
					 	case 0x3B:
					 	case 0x3E:
					 	case 0x40:
					 	case 0x49:
					 	case 0x4C:
					 	case 0x4D:
							p+=1+1;		// skip variable length argument
							break;
						default:
							p+=1;			//skip opcode
					}
			} while (p < ep);

		}
		else
		if ( memcmp(&lotusrec.rectype,FOOTER_TYPE,2)==0 )
		{
			convert(bufptr,lotusrec.reclen);
		}
		else
		if ( memcmp(&lotusrec.rectype,HEADER_TYPE,2)==0 )
		{
			convert(bufptr,lotusrec.reclen);
		}
		else
		if ( memcmp(&lotusrec.rectype,GRAPH_TYPE,2)==0 )
		{
			convert(bufptr+153,lotusrec.reclen-(432-153));
		}
		else
		if ( memcmp(&lotusrec.rectype,NGRAPH_TYPE,2)==0 )
		{
			convert(bufptr+169,lotusrec.reclen-(448-169));
		}

		xfwrite(output_stream,bufptr,lotusrec.reclen);

		/* for next */
		xfread(input_stream,&lotusrec,sizeof(lotusrec));
	}

	write_status("Complete\n");
	printf("Wrong characters sequence found  = %ld\n",sum_ord_error);
	printf("Wrong duplicate vowel found = %ld\n",sum_dup_error);
	/* last record */
	xfwrite(output_stream,&lotusrec,sizeof(lotusrec));
	xfcloseall();

}

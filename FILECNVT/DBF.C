#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <mem.h>
#include <ctype.h>
#include <io.h>
#include	"nxmem.h"
#include "nxfile.h"
#include "nxutil.h"
#include "convert.h"

extern char ver_msg[];
extern char copyright[];
extern char code_desc[];
extern char dbf_usage[];

#define	MAXFIELD		1024	/* maximum field support */
#define	MAXRSIZE		2048	/* maximum record size support */

typedef struct _DBHEADER	/* dBASE III header  */
	{
	char version;				/* dBASE III version number */
									/* 03H without .dbt file,83H with .dbt file */
	char date[3];				/* date of last update YY MM DD */
	long no_record;			/* number of records in a data file	*/
	int  header_size;			/* number of bytes in the header	*/
	int  record_size;			/* number of bytes in the record	*/
	char reserved1[3];		/* reserved bytes	*/
	char reserved2[13];		/* reserved for multi-user	*/
	char reserved3[4];		/* reserved bytes	*/
	} DBHEADER;

#define	FD_TERM	0x0D		/* Field terminator */
#define	RC_USE	0x20		/* Mark for record not delete */
#define	RC_DEL	0x2A		/* Mark for deleted record */

typedef struct _FIELDDES	/* dBASE III field descriptor */
	{
	char name[11];				/* field name in ASCII zero filled */
	char type;					/* field type in ASCII (C N L D or M) */
	long data_address;		/* field data address (not use on disk) */
	char length;				/* field length in binary */
	char decimal_count;		/* field decimal count in binary	*/
	char reserved4[2];		/* reserved for multi-user	*/
	char work_id;				/* word area ID */
	char reserved5[2];		/* reserved for multi-user	*/
	char set_field_flag;		/* SET FIELD flag	*/
	char reserved6[8];		/* reserved bytes	*/
	} FIELDDES;


DBHEADER	header;				/* header */
FIELDDES field[MAXFIELD];	/* keep all field in memory */
int no_field;					/* current field counter */
long fd_offset;				/* current field offset */

FILE *input_stream;			/* pointer to input file	     */
FILE *output_stream;			/* pointer to output file	     */
long stream_size;				/* input stream size */

char *input_buffer;			/* buffer to keep data of input file */
char *output_buffer;			/* buffer to keep data of output file*/
unsigned char *bufptr;		/* buffer pointer */

void main(argc,argv)
int argc;
char *argv[];
{
	char	c;		/* keep temperay data */
	int	cur_fd;	/* current field */
	long	cur_rec;	/* current record */
	long	sum_ord_error=0;	/* error in order */
	long	sum_dup_error=0;	/* error in dup */

	printf("dBASE III Plus File Converted Code Utility, ");
	printf(ver_msg);
	printf("\n");
	printf(copyright);
	printf("\n");

	printf(code_desc);
	if (argc < 3)	/* reguired 2 file name */
	{
		printf(dbf_usage);
		exit(1);
	}

	if ( strcmp(argv[1],argv[2]) ==0 )
	{
		printf("Error: can't use the same file name:- %s\n",argv[1]);
		exit(1);
	}

	input_stream = xfopen(argv[1],"rb");
	output_stream = xfopen(argv[2],"wb");
	bufptr = xmalloc(MAXRSIZE);

	stream_size = xfsize( input_stream );	/* save */
	xfread(input_stream, &header, sizeof( DBHEADER ) );
	if ( (header.version & 0x7F) != 0x03)
	{
		printf("Error: %s is not a dBASE III Plus file\n",argv[1]);
		exit(1);
	}

	xfwrite(output_stream, &header, sizeof(DBHEADER));

	for (no_field = 0; no_field < MAXFIELD ; no_field++)
	{
		fd_offset = xftell( input_stream );		/* current offset */
		xfread( input_stream, &field[no_field], sizeof(FIELDDES));
		if (field[no_field].name[0] == FD_TERM)
			break;	/* exit loop */

		xfwrite(output_stream, &field[no_field], sizeof(FIELDDES));
	}

	if ( no_field >= MAXFIELD )
	{
		printf("Error: too much field in  dBASE III Plus file\n");
		xfcloseall();
		exit(1);
	}

	/* copy remainding header */
	xfseek( input_stream, fd_offset );	/* skip back to field terminator */
	for ( ; fd_offset < header.header_size ; fd_offset++)
	{
		xfread(input_stream, &c, sizeof( c ) );
		xfwrite(output_stream, &c, sizeof( c ) );
	}

	printf("\nTotal record = %ld\n",header.no_record);
	/* start copy records */
	for (cur_rec = 0; cur_rec < header.no_record; cur_rec++)
	{
		write_status("Converting record no. %ld ",cur_rec+1);
		/* copy field mark at begin record 1 byte */
		xfread(input_stream, &c, sizeof( c ) );
		xfwrite(output_stream, &c, sizeof( c ) );

		/* copy all fields */
		for (cur_fd = 0; cur_fd < no_field; cur_fd++)
		{
			xfread(input_stream, bufptr, field[cur_fd].length);

			/* convert code only character field */
			if ( field[cur_fd].type == 'C' )
			{
				trans(bufptr, field[cur_fd].length);
				sum_dup_error+= cutdup1(bufptr,field[cur_fd].length,0x20);
				sum_ord_error+= correct(bufptr,field[cur_fd].length);
				sum_dup_error+= cutdup2(bufptr,field[cur_fd].length,0x20);
			}
			xfwrite(output_stream, bufptr, field[cur_fd].length);
		}
	}
	
	write_status("");
	/* copy remainding data to end of file */
	fd_offset = xftell( input_stream );
	for ( ; fd_offset < stream_size ; fd_offset++)
	{
		xfread(input_stream, &c, sizeof( c ) );
		xfwrite(output_stream,&c, sizeof( c ) );
	}

	/* start data record */ 
	xfcloseall();
	printf("Conversion complete.\n");
	printf("Wrong characters sequence found  = %ld\n",sum_ord_error);
	printf("Wrong duplicate vowel found = %ld\n",sum_dup_error);
}

/***************************************************************************/
/*                                                                         */
/*                                                                         */
/*   Make Master File Program                                              */
/*                                                                         */
/*       Version 1.0 (C)Copyright by ThaiSoft Co.,Ltd                      */
/*       Created date : 19 Sep 1991                                        */
/*       Last update  :                                                    */
/*       Compile by   : Borland C++ 2.0                                    */
/*                                                                         */
/***************************************************************************/

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <memory.h>
#include <ctype.h>
#include <time.h>
#include <io.h>

typedef unsigned char		BYTE;
typedef unsigned short		WORD;
typedef unsigned long		DWORD;
typedef unsigned short		HANDLE;

/* Decript record */
typedef struct _CIPHER {
	unsigned char	call_opcode1;			/* Call opcode (0xE8) */
	unsigned char	shield1_lbyte;			/* Shield 1 low byte offset */
	unsigned char	shield1_hbyte;			/* Shield 1 high byte offset */
	unsigned char	cipher1;					/* Cipher 1 byte */
	unsigned char	shield2_lbyte;			/* Shield 2 low byte offset */
	unsigned char	shield2_hbyte;			/* Shield 2 high byte offset */
	unsigned char	cipher2;					/* Cipher 2 byte */
	unsigned char	shield3_lbyte;			/* Shield 3 low byte offset */
	unsigned char	shield3_hbyte;			/* Shield 3 high byte offset */
	unsigned char	cipher3;					/* Cipher 3 byte */
	unsigned char	shield4_lbyte;			/* Shield 4 low byte offset */
	unsigned char	shield4_hbyte;			/* Shield 4 high byte offset */
	unsigned char	cipher4;					/* Cipher 4 byte */
	unsigned char	call_opcode2;			/* Call opcode (0xE8) */
	unsigned char	loader_lbyte;			/* Loader 1 low byte offset */
	unsigned char	loader_hbyte;			/* Loader 1 high byte offset */
} CIPHER;

FILE	*exehead_stream;		  				/* pointer to encript shield file	*/
FILE	*input_stream;							/* pointer to encript input file */
FILE	*loader_stream;	  					/* pointer to loader file */
FILE	*shield1_stream;		  				/* pointer to encript shield file	*/
FILE	*shield2_stream;		  				/* pointer to encript shield file	*/
FILE	*shield3_stream;		  				/* pointer to encript shield file	*/
FILE	*shield4_stream;		  				/* pointer to encript shield file	*/
FILE	*output_stream;						/* pointer to output file */

WORD	exehead_size;				  			/* size of shield file				*/
WORD	input_size;								/* keep file size of input file		*/
WORD	loader_size;				  			/* size of loader file				*/
WORD	shield1_size;				  			/* size of shield file				*/
WORD	shield2_size;				  			/* size of shield file				*/
WORD	shield3_size;				  			/* size of shield file				*/
WORD	shield4_size;				  			/* size of shield file				*/
WORD	buf_size;
char	*buf_ptr;
char id_str[] = "**MSG**";

void read_file(void)
{
	CIPHER *cp;
	char *minp_offset;
	char *cur_offset;
	char *msg_offset;
	char *p;
	char *s;
	WORD skip;
	WORD page,last_page;
	WORD i,sl;


	buf_size = exehead_size+sizeof(CIPHER)+input_size+loader_size;
	buf_size+= shield1_size+shield2_size+shield3_size+shield4_size;
	buf_ptr  = malloc(buf_size);
	if ( buf_ptr == NULL )
	{
		printf("Error: Not enough memory; require = %u\n",buf_size);
		exit(1);
	}

	cur_offset = buf_ptr;
	fread(cur_offset, 1, exehead_size, exehead_stream);

	/* write size of exe */
	page = buf_size / 512;
	last_page = buf_size % 512;
	if (last_page > 0)
		page++;

	*(cur_offset + 2) = (BYTE)((last_page) % 256);
	*(cur_offset + 3) = (BYTE)((last_page) / 256);
	*(cur_offset + 4) = (BYTE)((page) % 256);
	*(cur_offset + 5) = (BYTE)((page) / 256);
	minp_offset = cur_offset+10;
   cur_offset+= exehead_size;

	/* Write cipher record */
	cp = (CIPHER *)cur_offset;
	/* Put Call instruction at top to jmp to shield1 address */
	skip = sizeof(CIPHER)-3+input_size+loader_size;
	skip+= shield2_size+shield3_size+shield4_size;
	cp->call_opcode1  = 0xE8;
	cp->shield1_lbyte = (BYTE)(skip % 256);
	cp->shield1_hbyte = (BYTE)(skip / 256);
	cp->cipher1       = 1;

	/* Put shield 2 address and cipher key */
	skip = sizeof(CIPHER)+input_size+loader_size;
	skip+= shield3_size+shield4_size;
	cp->shield2_lbyte = (BYTE)(skip % 256);
	cp->shield2_hbyte = (BYTE)(skip / 256);
	cp->cipher2       = 2;

	/* Put shield 3 address and cipher key */
	skip = sizeof(CIPHER)+input_size+loader_size;
	skip+= shield4_size;
	cp->shield3_lbyte = (BYTE)(skip % 256);
	cp->shield3_hbyte = (BYTE)(skip / 256);
	cp->cipher3       = 3;

	/* Put shield 4 address and cipher key */
	skip = sizeof(CIPHER)+input_size+loader_size;
	cp->shield4_lbyte = (BYTE)(skip % 256);
	cp->shield4_hbyte = (BYTE)(skip / 256);
	cp->cipher4       = 4;

	/* Put Call instruction call to loader address */
	skip = sizeof(CIPHER)-16+input_size;
	cp->call_opcode2  = 0xE8;
	cp->loader_lbyte = (BYTE)(skip % 256);
	cp->loader_hbyte = (BYTE)(skip / 256);

   cur_offset+= sizeof(CIPHER);
	msg_offset = cur_offset;
	fread(cur_offset, 1, input_size, input_stream);
	*(minp_offset) = *(cur_offset+10);		//use min para need from input
	*(minp_offset+1) = *(cur_offset+11);

   cur_offset+= input_size;
	fread(cur_offset, 1, loader_size, loader_stream);
   cur_offset+= loader_size;
	fread(cur_offset, 1, shield4_size, shield4_stream);
   cur_offset+= shield4_size;
	fread(cur_offset, 1, shield3_size, shield3_stream);
   cur_offset+= shield3_size;
	fread(cur_offset, 1, shield2_size, shield2_stream);
   cur_offset+= shield2_size;
	fread(cur_offset, 1, shield1_size, shield1_stream);

	/* Search start of message */
	p = buf_ptr;
	s = id_str;
	sl = strlen(s);
	for (i=0;i<buf_size;)
	{
		for (;(*s!=*p) && (i<buf_size);i++,p++);
		if ( i >= buf_size )
		{
			printf("Error: Can't find id string in input file\n");
			exit(1);
		}

		if ( memcmp(s,p,sl)==0 )
		{
			*(msg_offset)     = (BYTE)((i+sl) % 256);
			*(msg_offset + 1) = (BYTE)((i+sl) / 256);
			break;
		}
		else
		{
		 	p++;
			i++;
		}
	}

}

void save_file()
{
	if ( fwrite(buf_ptr, 1, buf_size , output_stream) != buf_size)
	{
		printf("\nWrite output file error !\n");
		exit(1);
	}

	if ( fclose(output_stream) != -1)
	{
		printf("*** Operation complete ***\n");
		exit(0);
	}
	else
	{
		printf("\nWrite output file error !\n");
		exit(1);
	}
}

void main(int argc, char *argv[])
{
	if (argc < 3)	/* reguired 2 file name */
	{
		printf("Usage: MMASTER source_file target_file\n");
		exit(1);
	}

	if ((exehead_stream = fopen("EXEHEAD.COM","rb")) == NULL)
	{
		printf("Can't open exeheader file\n");
		exit(1);
	}

	if ((input_stream = fopen(argv[1],"rb")) == NULL)
	{
		printf("Can't open file %s\n",argv[1]);
		exit(1);
	}

	if ((loader_stream = fopen("LOADER.COM","rb")) == NULL)
	{
		printf("Can't open loader file\n");
		exit(1);
	}

	if ((shield1_stream = fopen("SHIELD1.COM","rb")) == NULL)
	{
		printf("Can't open shield 1 file\n");
		exit(1);
	}

	if ((shield2_stream = fopen("SHIELD2.COM","rb")) == NULL)
	{
		printf("Can't open shield 2 file\n");
		exit(1);
	}

	if ((shield3_stream = fopen("SHIELD3.COM","rb")) == NULL)
	{
		printf("Can't open shield 3 file\n");
		exit(1);
	}

	if ((shield4_stream = fopen("SHIELD4.COM","rb")) == NULL)
	{
		printf("Can't open shield 4 file\n");
		exit(1);
	}
	printf("Make master serial file v1.0  19 Sep 1991\n");
	exehead_size = (int)filelength(fileno(exehead_stream));
	input_size  = (int)filelength(fileno(input_stream));
	loader_size = (int)filelength(fileno(loader_stream));
	shield1_size = (int)filelength(fileno(shield1_stream));
	shield2_size = (int)filelength(fileno(shield2_stream));
	shield3_size = (int)filelength(fileno(shield3_stream));
	shield4_size = (int)filelength(fileno(shield4_stream));

   read_file();

	if ((output_stream = fopen(argv[2],"wb")) == NULL)
	{
		printf("\nCan't open file %s\n",argv[2]);
		exit(1);
	}
	save_file();
}

/***************************************************************************/
/*                                                                         */
/*   Protection Generator Program                                          */
/*                                                                         */
/*       Version 1.10 (C)Copyright by Sahaviriya OA Group CO.,LTD          */
/*       Created date : 8-14-87                                            */
/*       Last update  : 7-07-89                                            */
/*       Compile by   : MSC version  4.00                                  */
/*       Link by      : LINK version 3.51                                  */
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

#define LOAD_HEADER			0x3			/* size of load header code			*/		
#define CIPHER_KEY			0x55		/* decoded key byte					*/
#define SIZE_ADDR			0x0111		/* encripted file size address		*/								

FILE	*shield_stream;		  			/* pointer to encript shield file	*/
FILE	*loader_stream;	  				/* pointer to loader file		 	*/
FILE	*input_stream;					/* pointer to encript input file 	*/
FILE	*output_stream;					/* pointer to output file			*/

WORD	shield_size;				  	/* size of shield file				*/	
WORD	loader_size;				  	/* size of loader file				*/	
WORD	input_size;						/* keep file size of input file		*/

char	*encript_buff1;					/* encript buffer 1					*/
char	*encript_buff2;					/* encript buffer 2					*/
char	*encript_buff3;					/* encript buffer 3					*/

unsigned	buff1_size;					/* sum of input+loader+load_header	*/
unsigned	buff3_size;					/* random size	 					*/
unsigned	i;							/* counter							*/

int			result;						/* status of function				*/
long		ltime;

main(argc,argv)
int argc;
char *argv[];
{
	if (argc < 5)	/* reguired 4 file name */
	{
		printf("Usage: PROGEN load shield source target\n");
		exit(1);
	}

	if ((loader_stream = fopen(argv[1],"rb")) == NULL)
	{
		printf("Can't open file %s\n",argv[1]);
		exit(1);
	}

	if ((shield_stream = fopen(argv[2],"rb")) == NULL)
	{
		printf("Can't open file %s\n",argv[2]);
		exit(1);
	}

	if ((input_stream = fopen(argv[3],"rb")) == NULL)
	{
		printf("Can't open file %s\n",argv[3]);
		exit(1);
	}

	printf("Protection Generator V1.10  07-July-1989       ");
	loader_size = (int)filelength(fileno(loader_stream));
	shield_size = (int)filelength(fileno(shield_stream));
	input_size  = (int)filelength(fileno(input_stream));

	make_encript();
	make_shield();
	make_encript3();

	if ((output_stream = fopen(argv[4],"wb")) == NULL)
	{
		printf("\nCan't open file %s\n",argv[4]);
		exit(1);
	}
	save_file();
}

make_encript()
{
	BYTE xsum;

	buff1_size    = LOAD_HEADER+input_size+loader_size;
	encript_buff1 = malloc(buff1_size);

	/* insert CALL addr instruction at top */
	*(encript_buff1)	 = 0xE8;
	*(encript_buff1 + 1) = (BYTE)((input_size+LOAD_HEADER-3) % 256);
	*(encript_buff1 + 2) = (BYTE)((input_size+LOAD_HEADER-3) / 256);

	fread(encript_buff1+LOAD_HEADER,1,input_size,input_stream);
	fread(encript_buff1+LOAD_HEADER+input_size,1,loader_size,loader_stream);

	/* encript step 3 : recursive xor */
	for (i = buff1_size - 1; i > 0; i--)
		*(encript_buff1 + i-1) ^= *(encript_buff1 + i);		 	

	/* encript step 2 : decrese xor */
	xsum = CIPHER_KEY;
	for (i = 0; i < buff1_size; i++)
		*(encript_buff1 + i) ^= xsum--;		 	

	/* encript step 1 : constant xor */
	xsum = CIPHER_KEY;
	for (i = 0; i < buff1_size; i++)
			*(encript_buff1 + i) ^= xsum;
		 	
}

make_shield()
{
	encript_buff2 = malloc(shield_size);
	fread(encript_buff2,1,shield_size,shield_stream);
	*(encript_buff2 + (SIZE_ADDR - 0x100)) 	= (BYTE)(buff1_size % 256);
	*(encript_buff2 + (SIZE_ADDR - 0x100 +1)) = (BYTE)(buff1_size / 256);

}

make_encript3()
{
	/* make random size */
	srand((BYTE)time(&ltime));			/* init random */
	for (i= 0; i < 50; i++)
		 buff3_size += rand();

	buff3_size <<= 2;
	buff3_size &= 0x00ff;
	if (buff3_size < 0x80)
		buff3_size += 0x80;

	encript_buff3 = malloc(buff3_size);
	
	/* fill with random value */
	for (i=0; i < buff3_size; i++)
	   *(encript_buff3 + i) = rand();
		
}

save_file()
{
	result = fwrite(encript_buff2,1,shield_size,output_stream);
	result = fwrite(encript_buff1,1,buff1_size ,output_stream);
	result = fwrite(encript_buff3,1,buff3_size ,output_stream);
	result = fclose(output_stream);

	if (result != -1)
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

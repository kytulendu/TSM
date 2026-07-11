/***************************************************************************/
/*                                                                         */
/*   Write Serial Number Program                                           */
/*                                                                         */
/*       Version 1.0 (C)Copyright by ThaiSoft Co.,Ltd                      */
/*       Created date : 19 Sep 1991                                        */
/*       Last update  : 11 Dec 1992  Support multple config file           */
/*       Compile by   : Borland C++ 3.1                                    */
/*                                                                         */
/***************************************************************************/

#include <stdio.h>
#include <stdlib.h>
#include <stdarg.h>
#include <string.h>
#include <dos.h>
#include <mem.h>
#include <memory.h>
#include <alloc.h>
#include <ctype.h>
#include <time.h>
#include <conio.h>
#include <io.h>
#include <dir.h>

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

#define LOAD_HEADER			0x3			/* size of load header code */
#define CIPHER_KEY			0x55			/* decoded key byte */
#define SIZE_ADDR				0x0111		/* encripted file size address */

FILE	*shield_stream;		  				/* pointer to encript shield file */
FILE	*loader_stream;	  					/* pointer to loader file */
FILE	*target_stream;						/* pointer to encript input file */
FILE	*tmp_stream;							/* pointer to temperary file */

WORD	shield_size;				  			/* size of shield file */
WORD	loader_size;				  			/* size of loader file */
WORD	target_size;							/* keep file size of input file */
WORD	tmp_size;								/* keep file size of temperary file */

char	*target_buf;

char serial_no_file[64];					/* keep current serial no file name */
char serial_msg_file[64];					/* keep serial message file name */
char serial_lst_file[64];					/* keep list of serial write file name */
char target_disk[4];							/* keep target write disk */
char file_list[10][17];						/* keep list of file */
char far *file_mem_ptr[10];				/* keep memory pointer of file */
WORD file_list_size[10];					/* keep memory size of file */
char serial_msg[300];						/* keep serial message */
char cur_serial_msg[300];					/* keep current message */
char line_buf[31];
long int  serial_no;
long int  first_serial_no;
int  serial_msg_size;
int  file_count;
int  cur_file;
int  disk_no=0;								/* for number of diskette */

char	drive[MAXDRIVE];
char	dir[MAXDIR];
char	fname[MAXFILE];
char	ext[MAXEXT];
int flag;
struct ftime ft;

BYTE	xcipher1;
BYTE	xcipher2;
BYTE	xcipher3;
BYTE	xcipher4;


/*-------------
  Write Status
 --------------*/
void write_status(char *fmt, ... )
{
	va_list  argptr;				/* Argument list pointer	*/
	static char str[255];		/* Buffer to build sting into	*/
	static int savecount = 0;
	int count;
	int i;

	va_start( argptr, fmt );					/* Initialize va_ functions	*/
	count = vsprintf( str, fmt, argptr );	/* prints string to buffer		*/

	/* clear extend part */
	for (i=count; i< savecount ;i++)
	{
		putchar(0x08);
		putchar(0x20);
		putchar(0x08);
	}

	/* skip to start position */
	for (i=0; i< savecount ;i++)
		putchar(0x08);

	if (count)
		printf( str );								/* Send string to screen 	*/

	savecount = count;							/* save for next use			*/
	va_end( argptr );								/* Close va_ functions		*/
}


/*----------------
  Exit with Error
 -----------------*/

void xerror(char *fmt, ... )
{
	va_list  argptr;				/* Argument list pointer	*/
	char str[255];					/* Buffer to build sting into	*/
	int count;

	va_start( argptr, fmt );					/* Initialize va_ functions	*/
	count = vsprintf( str, fmt, argptr );	/* prints string to buffer		*/
	va_end( argptr );								/* Close va_ functions		*/

	write_status("");								/* Clear line */
	if (count)
		printf( str );								/* Send string to screen 	*/

	exit(1);											/* Terminate program			*/
}

void check_serial(void)
{
	strcpy(serial_no_file, fname);		/* User exe file name */
	strcat(serial_no_file, ".ser");		/* make .SER extension */

	if ((tmp_stream = fopen(serial_no_file,"r")) == NULL)
		xerror("Error: Can't open file %s\n",serial_no_file);

	if ( fgets(line_buf, 30, tmp_stream) == NULL)
		xerror("Error: Can't read serial no. file\n");

	fclose(tmp_stream);

	if ( sscanf(line_buf,"%ld", &serial_no) == 0)
		xerror("Error: Can't read current serial no.\n");
}

void check_list(void)
{
	int	i;
	int	c;

	strcpy(serial_lst_file, fname);		/* User exe file name */
	strcat(serial_lst_file, ".lst");	/* make .LST extension */

	if ((tmp_stream = fopen(serial_lst_file,"r")) == NULL)
		xerror("Error: Can't open file %s\n",serial_lst_file);

	file_count = 0;
	for (; fgets(line_buf, 30, tmp_stream)!=NULL;)
	{
		for (i = strlen(line_buf) ; i > 0; i--)
		{
			c = line_buf[i-1];
			if ( (c == '\n') || (c==' ') )
				line_buf[i-1] = 0;
		}

		if (strlen(line_buf)>12)
			xerror("Error: Input file name exceed 12 char :%s\n",line_buf);

		if (strlen(line_buf)>0)
		{
			strcpy(file_list[file_count],target_disk);
			strcat(file_list[file_count],line_buf);
			file_count++;
		}
	}

	fclose(tmp_stream);

	if (file_count == 0)
		xerror("Error: Can't find write file in :%s\n",serial_lst_file);

}

void check_msg(void)
{
	char	*p;

	strcpy(serial_msg_file, fname);	/* User exe file name */
	strcat(serial_msg_file, ".msg");	/* make .MSG extension */
	if ((tmp_stream = fopen(serial_msg_file,"rb")) == NULL)
		xerror("Error: Can't open file %s\n",serial_msg_file);

	serial_msg_size = fread(serial_msg,1,240,tmp_stream);
	fclose(tmp_stream);

	if (serial_msg_size == 0)
		xerror("Error: Can't read meseage line\n");

   p = memchr(serial_msg,'$',serial_msg_size);
	if (p)
	{
		p++;
		*p = 0;
	}
	else
		xerror("Error: Can't find character $ at end of message file\n");
}

void check_cmd(int argc, char *argv[])
{
	int	i;
	char	*p;
	int	c;

	if ( argc < 3)							/* check overwrite disk write */
	{
		printf("\n! Input parameters error in command line\n");
		printf("Usage: WSERIAL {drive:} {config file}\n");
		printf("   eg: WSERIAL a: tsm35\n");
		exit(1);
	}

	flag = fnsplit(argv[2],drive,dir,fname,ext);
	strcpy(target_disk, "A:\\");			/* Default target disk */
	if ( stricmp(argv[1],"A:")==0 )
		strcpy(target_disk, "A:\\");
	else
	if ( stricmp(argv[1],"B:")==0 )
		strcpy(target_disk, "B:\\");
	else
	if ( stricmp(argv[1],"C:")==0 )
		strcpy(target_disk, "C:\\");
	else
	if ( stricmp(argv[1],"D:")==0 )
		strcpy(target_disk, "D:\\");
	else
	if ( stricmp(argv[1],"E:")==0 )
		strcpy(target_disk, "E:\\");
	else
	if ( stricmp(argv[1],"F:")==0 )
		strcpy(target_disk, "F:\\");
	else
	if ( stricmp(argv[1],"G:")==0 )
		strcpy(target_disk, "G:\\");
	else
	{
		printf("\n! Invalid drive in command line\n");
		printf("Usage: WSERIAL {drive:} {config file}\n");
		printf("   eg: WSERIAL a: tsm35\n");
		exit(1);
	}
}

void show_info(void)
{
	int c,i;

	printf("Serial message file  = %s\n", serial_msg_file);
	printf("Serial no. list file = %s\n", serial_lst_file);
	printf("Serial no. file      = %s\n", serial_no_file);
	printf("Current serial no.   = %ld\n", serial_no);

//	printf("Write serial messge :-\n");
//	printf("=============================================================\n");
//	printf("%s\n",serial_msg);
//	printf("=============================================================\n");
//
//	printf("Write serial file %d file:-\n", file_count);
//	for (i=0;i<file_count;i++)
//		printf("     %s\n",file_list[i]);


	flushall();
	printf("Press any to continue or ESC to exist ...");
	c = getch();
	if (c==0x1b)
		xerror("\n*** Operation cancel by user ***\n");
	else
		printf("\n");
}

/*----------------------------
  Copy memory between segment
 ----------------------------*/
void	copy_mem( void far *source, void far *target, int size )
{
	movedata( FP_SEG( source ), FP_OFF( source ),
			  FP_SEG( target ), FP_OFF( target ), size );
}

void put_to_ram(void)
{
		char far *p;
		char *fmem;
		FILE *fstream;
		WORD fsize;
		int  fno;

		printf("\nReading files content to RAM buffer ...");
		for (fno=0;fno < file_count; fno++)
		{
			if ((fstream = fopen(file_list[fno],"r+b")) == NULL)
				xerror("Can't open target file %s\n",file_list[fno]);

			fsize = (int)filelength(fileno(fstream));

			if ( ( fmem = malloc( fsize ) ) == NULL )
				xerror("Error: can't allocate heap memory %05LXH\n", fsize );

			if (fread(fmem, 1, fsize , fstream) != fsize)
				xerror("Can't read target file %s\n",file_list[fno]);

			if ( ( p = farmalloc( fsize ) ) == NULL )
				xerror("Error: can't allocate far memory %05LXH\n", fsize );

			copy_mem(fmem,p,fsize);
			file_mem_ptr[fno] = p;
			file_list_size[fno] = fsize;
			free(fmem);
			fclose(fstream);
		}

		printf("\n");
}

void make_serial_str(void)
{
	sprintf(cur_serial_msg,serial_msg,serial_no);
}

void prompt_input(void)
{
	int	c;
	char *p;

	printf("\n");
	printf("Serial messge for this diskette:-\n");
	printf("===============================================================\n");
	for (p = cur_serial_msg; ((c=*p) != 0) && (c != '$'); p++)
	{
		printf("%c",c);
	}
	printf("\n");
	printf("===============================================================\n");

	flushall();
	printf("\n");
	printf("Insert production disk into drive %c\n",target_disk[0]);
	printf("Press any to continue or ESC to exist ...");
	c = getch();
	if (c==0x1b)
	{
		printf("\n*** Operation cancel by user ***\n");

		printf("\nNumber of diskettes produced = %d disk(s)\n", disk_no);
		if (disk_no == 0)
			exit(1);

		if (disk_no == 1)
			printf("Serail no. generate %05ld\n",first_serial_no);
		else
			printf("Serail no. generate %05ld - %05ld\n",first_serial_no,serial_no-1);

		exit(1);
	}
	else
		printf("\n");
}

int	open_file(void)
{
	CIPHER fcp;

	if ((target_stream = fopen(file_list[cur_file],"r+b")) == NULL)
	{
		printf("\n\aCan't open target file %s\n",file_list[cur_file]);
		return(1);
	}
	target_size = (int)filelength(fileno(target_stream));

	if (target_size != file_list_size[cur_file])
	{
		printf("\n\aFile size different from previous disk : %s\n",file_list[cur_file]);
		return(1);
	}

	fseek( target_stream, 0x80 , SEEK_SET );
	if (fread(&fcp, 1, sizeof(fcp) , target_stream) != sizeof(fcp) )
	{
		printf("\n\aCan't read target file %s\n",file_list[cur_file]);
		return(1);
	}

	if ((fcp.cipher1 == 1) && (fcp.cipher2 == 2)
		&& (fcp.cipher3 == 3) && (fcp.cipher4 == 4) )
	{
		fseek( target_stream, 0 , SEEK_SET );	/* skip back */
		getftime(fileno(target_stream), &ft);	/* save file date & time */
		return(0); /* OK */
	}
	else
	{
		printf("\n\aThis diskette already has been writed serial no.\n");
		return(1); /* Error */
	}
}

void check_file(void)
{
	int	c;

	for(;open_file()==1;)
	{
		fclose(target_stream);
		flushall();
		printf("Change diskette in drive %c\n",target_disk[0]);
		printf("Press any to continue or ESC to exist ...");
		c = getch();
		if (c==0x1b)
			xerror("\n*** Operation cancel by user ***\n");
		else
			printf("\n");
	}
}

void alloc_mem(void)
{
	if ( ( target_buf = malloc( target_size ) ) == NULL )
		xerror( "Error: can't allocate heap memory %05LXH\n", target_size );
}

void free_mem(void)
{
	free(target_buf);
}

void write_serial(void)
{
	WORD *p;
	char *msg_ptr;
	WORD msg_offset;
	p = (WORD *)(target_buf + 0x80 + sizeof(CIPHER));
	msg_offset = *p;
	msg_ptr = target_buf+msg_offset;
	memcpy(msg_ptr,cur_serial_msg,strlen(cur_serial_msg));
}

void make_cipher(void)
{
	BYTE serial_str[5];
	BYTE fsize_str[5];
	BYTE msgsize_str[5];

	sprintf(serial_str,"%04lX",serial_no);
	sprintf(fsize_str,"%04X",target_size);
	sprintf(msgsize_str,"%04X",serial_msg_size);

	xcipher1 = serial_str[0]  ^ msgsize_str[3] ^ fsize_str[3] ^0xA5;
	xcipher2 = serial_str[1]  ^ msgsize_str[2] ^ fsize_str[2] ^0x5A;
	xcipher3 = serial_str[2]  ^ msgsize_str[0] ^ fsize_str[1] ^0xAA;
	xcipher4 = serial_str[3]  ^ msgsize_str[1] ^ fsize_str[0] ^0x55;
}

void make_shield(void)
{
	BYTE xsum;
	WORD i;
	WORD start_cipher;
	WORD end_cipher;
	CIPHER *cp;
	BYTE *p;

	cp = (CIPHER *)(target_buf + 0x80);
	cp->cipher1 = xcipher1;
	cp->cipher2 = xcipher2;
	cp->cipher3 = xcipher3;
	cp->cipher4 = xcipher4;

	/* reverse xor 4 */
	start_cipher = 13;
	end_cipher   = (cp->shield4_hbyte * 256) + cp->shield4_lbyte;
	p = (BYTE *)cp;
	for (i = end_cipher; i >= start_cipher; i--)
	{
		*(p + i-1) ^= *(p + i);
	}

	/* reverse xor 3 */
	start_cipher = 10;
	end_cipher   = (cp->shield3_hbyte * 256) + cp->shield3_lbyte;
	p = (BYTE *)cp;
	for (i = end_cipher; i >= start_cipher; i--)
	{
		*(p + i-1) ^= *(p + i);
	}

	/* reverse xor 2 */
	start_cipher = 7;
	end_cipher   = (cp->shield2_hbyte * 256) + cp->shield2_lbyte;
	p = (BYTE *)cp;
	for (i = end_cipher; i >= start_cipher; i--)
	{
		*(p + i-1) ^= *(p + i);
	}

	/* reverse xor 1 */
	start_cipher = 4;
	/* Add 3 for call relative */
	end_cipher   = (cp->shield1_hbyte * 256) + cp->shield1_lbyte + 3;
	p = (BYTE *)cp;
	for (i = end_cipher; i >= start_cipher; i--)
	{
		*(p + i-1) ^= *(p + i);
	}

}

void write_file(void)
{
	fseek( target_stream, 0, SEEK_SET );
	if (fwrite(target_buf, 1, target_size, target_stream) != target_size)
		xerror("Can't write target file %s\n",file_list[cur_file]);

	setftime(fileno(target_stream), &ft);	/* save file date & time */
	fclose(target_stream);
}

void save_serial()
{
	if ((tmp_stream = fopen(serial_no_file,"w")) == NULL)
		xerror("Error: Can't open file %s\n",serial_no_file);

	if ( fprintf(tmp_stream,"%ld\n",serial_no) == EOF)
		xerror("Error: Can't write serial no. file\n");

	fclose(tmp_stream);
}

int main(int argc, char *argv[])
{
	printf("Write serial generator for production diskette\n");
	printf("Version 1.2 Copyright 1992 by ThaiSoft Co.,Ltd. All Rights Reserved.\n");

	check_cmd(argc, argv);
	check_serial();
	check_list();
	check_msg();
	show_info();
	first_serial_no = serial_no;

	for(;;)
	{
		make_serial_str();
		prompt_input();

		if (disk_no==0)		/* for first disk */
			put_to_ram();

		for (cur_file=0;cur_file < file_count; cur_file++)
		{
			write_status("Write serial no. %05ld, file no. %d",serial_no,cur_file+1);
			check_file();
			alloc_mem();
			copy_mem(file_mem_ptr[cur_file],target_buf,target_size);
			write_serial();
			make_cipher();
			make_shield();
			write_file();
			flushall();
			free_mem();
		}
		serial_no++;
		save_serial();
		write_status("");								/* Clear line */
		printf("*** Operation complete ***\n");
		disk_no++;
	}
}

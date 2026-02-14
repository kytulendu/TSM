#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <mem.h>
#include <ctype.h>
#include <io.h>
#include "nxmem.h"
#include "nxfile.h"

char	ver_msg[]  = "Version 2.3, May 1993";
char	copyright[]  = "Copyright (c) 1991-1993 by ThaiSoft Co., Ltd.";


void swapb(unsigned char *p)
{
	unsigned char c = *p;
	*p = *(p+1);
	*(p+1) = c;
}

extern unsigned char xcode_table[128];
void trans(unsigned char *p,unsigned int len)
{
	int i, index ;

	for (i = 0 ; i < len ; p++, i++)
	{
		if (*p >= 0x80)
		{
			index = (unsigned int)*p - 0x80;
			*p = xcode_table[index];
		}
	}
}


#define		TAB		0x09		/* TAB */
#define		CR		0x0D		/* Return */
#define		LF		0x0A		/* Line feed */
#define		FF		0x0C		/* Form feed */
#define		_EOF	0x1A		/* End of file */
#define		SPACE	0x20		/* Blank */
#define		SCR		0x8D		/* Soft return */

int cut_control(unsigned char *ip,unsigned char *op,unsigned int len)
{
	int i, count ;
	unsigned char c;
	
	for (count = i = 0 ; i < len ; ip++,i++)
	{
		c = *ip;

		if ( c == SCR )	/* convert soft return */
			c = CR;

		if ( c >= SPACE || c ==	CR || c == LF ||
			c == FF || c == TAB || c == _EOF )
		{
			*op = c;
			op++;
			count++;
		}
	}
	return (count);
}

#define	UM	0xD3	/* UM char */
#define	M1	0xE8	/* MI char */
#define	M2	0xE9	/* M2 char */
#define	M3	0xEA	/* M3 char */
#define	M4	0xEB	/* M4 char */
#define	MK	0xEC	/* M karun char */
#define	MD	0xED	/* M dot char */

#define	ME1 0xD4	/* M e 1 char */
#define	ME2	0xD5	/* M e 2 char */
#define	ME3	0xD6	/* M e 3 char */
#define	ME4	0xD7	/* M e 4 char */

#define	MU1	0xD8	/* M u 1 char */
#define	MU2	0xD9	/* M u 2 char */

#define	MH	0xD1	/* M hun char */

#define PAIR(c1,c2)		((c2<<8)+(c1))

unsigned int correct_table[] =
{
	PAIR(UM,M1),		
	PAIR(UM,M2),		
	PAIR(UM,M3),		
	PAIR(UM,M4),		

	PAIR(M1,MU1),		
	PAIR(M1,MU2),		
	PAIR(M1,MH),		
	PAIR(M1,ME1),		
	PAIR(M1,ME2),		
	PAIR(M1,ME3),		
	PAIR(M1,ME4),		

	PAIR(M2,MU1),		
	PAIR(M2,MU2),		
	PAIR(M2,MH),		
	PAIR(M2,ME1),		
	PAIR(M2,ME2),		
	PAIR(M2,ME3),		
	PAIR(M2,ME4),		

	PAIR(M3,MU1),		
	PAIR(M3,MU2),		
	PAIR(M3,MH),		
	PAIR(M3,ME1),		
	PAIR(M3,ME2),		
	PAIR(M3,ME3),		
	PAIR(M3,ME4),		

	PAIR(M4,MU1),		
	PAIR(M4,MU2),		
	PAIR(M4,MH),		
	PAIR(M4,ME1),		
	PAIR(M4,ME2),		
	PAIR(M4,ME3),		
	PAIR(M4,ME4),		

	PAIR(MK,MU1),		
	PAIR(MK,MU2),		
	PAIR(MK,ME1),		

	PAIR(0,0)			/* end correct table */
};

int correct(unsigned char *p,unsigned int len)
{
	int i;
	int count=0;		/* count error */
	unsigned int *pt;
	unsigned int cc;

	for (i = 0 ; i < len-1 ; p++, i++)
	{
		cc = *((int*)p);		/* 2 bytes */
		for (pt=correct_table;*pt;pt++)
		{
				if (cc==*pt)
				{
						swapb(p);
						count++;
						break;
				}				
		}
	}
	return(count);
}

unsigned int cutdup1_table[] =
{
	/* dup pattern */
	PAIR(M1,M1),	
	PAIR(M2,M2),		
	PAIR(M3,M3),		
	PAIR(M4,M4),		
	PAIR(MK,MK),		
	PAIR(MH,MH),		
	PAIR(ME1,ME1),		
	PAIR(ME2,ME2),		
	PAIR(ME3,ME3),		
	PAIR(ME4,ME4),		
	PAIR(MU1,MU1),		
	PAIR(MU2,MU2),		
	PAIR(MD,MD),		
	
	/* illegle pattern */
	PAIR(M1,M2),	
	PAIR(M1,M3),	
	PAIR(M1,M4),	
	PAIR(M1,MK),	
	//PAIR(M1,MH),	
	//PAIR(M1,ME1),	
	//PAIR(M1,ME2),	
	//PAIR(M1,ME3),	
	//PAIR(M1,ME4),	

	PAIR(M2,M1),	
	PAIR(M2,M3),	
	PAIR(M2,M4),	
	PAIR(M2,MK),	
	//PAIR(M2,MH),	
	//PAIR(M2,ME1),	
	//PAIR(M2,ME2),	
	//PAIR(M2,ME3),	
	//PAIR(M2,ME4),	

	PAIR(M3,M1),	
	PAIR(M3,M2),	
	PAIR(M3,M4),	
	PAIR(M3,MK),	
	//PAIR(M3,MH),	
	//PAIR(M3,ME1),	
	//PAIR(M3,ME2),	
	//PAIR(M3,ME3),	
	//PAIR(M3,ME4),	

	PAIR(M4,M1),	
	PAIR(M4,M2),	
	PAIR(M4,M3),	
	PAIR(M4,MK),	
	//PAIR(M4,MH),	
	//PAIR(M4,ME1),	
	//PAIR(M4,ME2),	
	//PAIR(M4,ME3),	
	//PAIR(M4,ME4),	

	PAIR(ME1,ME2),	
	PAIR(ME1,ME3),	
	PAIR(ME1,ME4),	

	PAIR(ME2,ME1),	
	PAIR(ME2,ME3),	
	PAIR(ME2,ME4),	

	PAIR(ME3,ME1),	
	PAIR(ME3,ME2),	
	PAIR(ME3,ME4),	

	PAIR(ME4,ME1),	
	PAIR(ME4,ME2),	
	PAIR(ME4,ME3),	

	PAIR(0,0)			/* end cutdup 1 table */
};


int cutdup1(unsigned char *p,unsigned int len,unsigned char fill)
{
	int i;
	int count=0;		/* count error */
	unsigned int *pt;
	unsigned int cc;
	unsigned char *last= (p+len-1);

	for (i = 0 ; i < len-1 ; p++, i++)
	{
		cc = *((int*)p);		/* 2 bytes */
		for (pt=cutdup1_table;*pt;pt++)
		{
				if (cc==*pt)
				{
						/* dest , source size */
						memmove(p,p+1,(int)(last-p));
						*last = fill;
						count++;
						break;
				}				
		}
	}
	return(count);
}

unsigned int cutdup2_table[] =
{
	/* dup pattern */
	PAIR(M1,M1),	
	PAIR(M2,M2),		
	PAIR(M3,M3),		
	PAIR(M4,M4),		
	PAIR(MK,MK),		
	PAIR(MH,MH),		
	PAIR(ME1,ME1),		
	PAIR(ME2,ME2),		
	PAIR(ME3,ME3),		
	PAIR(ME4,ME4),		
	PAIR(MU1,MU1),		
	PAIR(MU2,MU2),		
	PAIR(MD,MD),		
	
	/* more illegle pattern */
	PAIR(M1,M2),	
	PAIR(M1,M3),	
	PAIR(M1,M4),	
	PAIR(M1,MK),	
	PAIR(M1,MH),	
	PAIR(M1,ME1),	
	PAIR(M1,ME2),	
	PAIR(M1,ME3),	
	PAIR(M1,ME4),	

	PAIR(M2,M1),	
	PAIR(M2,M3),	
	PAIR(M2,M4),	
	PAIR(M2,MK),	
	PAIR(M2,MH),	
	PAIR(M2,ME1),	
	PAIR(M2,ME2),	
	PAIR(M2,ME3),	
	PAIR(M2,ME4),	

	PAIR(M3,M1),	
	PAIR(M3,M2),	
	PAIR(M3,M4),	
	PAIR(M3,MK),	
	PAIR(M3,MH),	
	PAIR(M3,ME1),	
	PAIR(M3,ME2),	
	PAIR(M3,ME3),	
	PAIR(M3,ME4),	

	PAIR(M4,M1),	
	PAIR(M4,M2),	
	PAIR(M4,M3),	
	PAIR(M4,MK),	
	PAIR(M4,MH),	
	PAIR(M4,ME1),	
	PAIR(M4,ME2),	
	PAIR(M4,ME3),	
	PAIR(M4,ME4),	

	PAIR(ME1,ME2),	
	PAIR(ME1,ME3),	
	PAIR(ME1,ME4),	

	PAIR(ME2,ME1),	
	PAIR(ME2,ME3),	
	PAIR(ME2,ME4),	

	PAIR(ME3,ME1),	
	PAIR(ME3,ME2),	
	PAIR(ME3,ME4),	

	PAIR(ME4,ME1),	
	PAIR(ME4,ME2),	
	PAIR(ME4,ME3),	

	PAIR(0,0)			/* end cutdup 2 table */
};


int cutdup2(unsigned char *p,unsigned int len,unsigned char fill)
{
	int i;
	int count=0;		/* count error */
	unsigned int *pt;
	unsigned int cc;
	unsigned char *last= (p+len-1);

	for (i = 0 ; i < len-1 ; p++, i++)
	{
		cc = *((int*)p);		/* 2 bytes */
		for (pt=cutdup2_table;*pt;pt++)
		{
				if (cc==*pt)
				{
						/* dest , source size */
						memmove(p,p+1,(int)(last-p));
						*last = fill;
						count++;
						break;
				}				
		}
	}
	return(count);
}

unsigned int expand_table[] =
{
	PAIR(MH,M1),		
	PAIR(MH,M2),		
	PAIR(MH,M3),
	PAIR(MH,M4),		

	PAIR(ME2,M1),		
	PAIR(ME2,M2),		
	PAIR(ME2,M3),		
	PAIR(ME2,M4),		

	PAIR(ME3,M1),		
	PAIR(ME3,M2),		
	PAIR(ME3,M3),		
	PAIR(ME3,M4),		

	PAIR(ME1,M1),
	PAIR(ME1,M2),
	PAIR(ME1,M3),
	PAIR(ME1,M4),
	PAIR(ME1,MK),

	PAIR(0,0)			/* end table */
};

int expand(unsigned char *ip,unsigned char *op,unsigned int len)
{
	int i, index;
	unsigned char c;
	int count=0;		/* count */

	for (i = 0 ; i < len ; ip++,i++)
	{
		c = *ip;
		if ( (c >= 0x80) && (c <=0x94) )
		{
			index = (unsigned int)c - 0x80;
			memcpy(op,&expand_table[index],2);
		    op += 2;
			count += 2;
		}
		else
		{
			*op = c;
			op++;
			count++;
		}
	}
	return(count);
}



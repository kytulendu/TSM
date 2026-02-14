#include  <stdio.h>
#include  "disp.h"

FILE  *fnme;

UCHAR	no_chset;
UCHAR   ch_height;
HD_CHARSET    hd_charset;
NDX_TBL       ndx_tbl;

fn2(USHORT pat_addr,UCHAR width,UCHAR height)
{
	UCHAR buff[1000];
	int   d,i,j,k,l,m,n,s;
	UCHAR ptr;
	UCHAR char_count;

    buff[1000]=' ';
	char_count=(width*height);
	if ((height==1) || (height==0))
		return;   
	l=(-1);
   	fseek(fnme,(long)pat_addr,SEEK_SET);
	for (i=1; i<=width; i++)
	    {
		for (j=1; j<=height; j++)
			{
        fread((char *)&char_count,sizeof(char_count),1,fnme);
	    for (k=0; k<8; k++)
	       	{
    		l+=1;     
	        if (testbit(char_count,k))
	   	        buff[l]='*';
	        else				 
	   	        buff[l]='.';
	         }
			}
		}
	n=0;
	for (m=0; m<(height*8); m++)
		{
		printf("+  ");
	for (d=n; d<=l; d+=height*8)
		{
		printf("%c",buff[d]);
		}
	printf("  + --%d\n",n);
    n+=1;
		}
	printf("\n");
}

static UCHAR bitarray[] = { 0x80, 0x40, 0x20, 0x10, 0x08, 0x04, 0x02, 0x01 }; 
testbit( ptr, bitnum )
UCHAR	ptr;
USHORT	bitnum;
{
	USHORT	bitpos, bytepos;
	
	bytepos = bitnum >> 3;
	bitpos	= bitnum & 0x07;
	if ((ptr+bytepos) & bitarray[bitpos])
		return( 1 );
	else
		return( 0 );
} 

fn1(UCHAR strt,UCHAR end,USHORT addr,int i)
{
	int j,n;

	fseek(fnme,(long)addr,SEEK_SET);
	for (j=strt;j<=end;j++)
		{
		addr+=5;
	fread((char *)&ndx_tbl,sizeof(ndx_tbl),1,fnme);
	printf("\n");
	printf("============================================\n");
	printf("char set #%d  : char #%d (%xh)\n",i,j,j);
	printf("    left space      =  %d (%xh)\n",ndx_tbl.lft_spac,ndx_tbl.lft_spac);
	printf("    body width      =  %d (%xh)\n",ndx_tbl.body_wid,ndx_tbl.body_wid);
	printf("    right space     =  %d (%xh)\n",ndx_tbl.right_spac,ndx_tbl.right_spac);
	printf("    pattern address =  %xh\n",ndx_tbl.pattn_addr);
	printf("\n");
	fn2(ndx_tbl.pattn_addr,ndx_tbl.body_wid,ch_height);
	fseek(fnme,(long)addr,SEEK_SET);
	}
}

char_bit67(add)
{
	add&=0xc0;
	switch(add)
		{
		case 0x00:
			printf("                       Address Length = 2 byte\n");
		    printf("                       Use EPROM 112 KBYTE down\n");
			break;
		case 0x40:
			printf("                       Address Length = 3 byte\n");
		    printf("					   Use EPROM 112 KBYTE up\n");
			break;
		case 0x80:case 0xc0:
			printf("                       RESERVED\n");
		}
}

attr_bit01(vale1)
{
	vale1&=0x03;
	switch(vale1)
		{
	case 0x00:
		printf("                       This is the 10 CPI\n");
	    break;
	case 0x01:
		printf("                       This is the 12 CPI\n");
	    break;
	case 0x02:
		printf("                       This is the proportional\n");
	    break;
	case 0x03:
		printf("                       This is the 15 CPI\n");
	    break;
        }
}

attr_bit2(vale2)
{
	vale2&=0x04;
	switch(vale2)
		{
		case 0x00:
			printf("                       Draft Mode\n");
		    break;
		case 0x04:
			printf("                       Letter Quality Mode\n");
		}
}

attr_bit45(vale3)
{
	vale3&=0x30;
	switch(vale3)
		{
		case 0x00:
			printf("                       Character Height = 3 byte\n");
		    ch_height=3;
		    break;
		case 0x10:
			printf("                       Character Height = 2 byte\n");
		    ch_height=2;
		    break;
		case 0x20:
			printf("                       RESERVED\n");
		    ch_height=1;
		    break;
		case 0x30:
			printf("                       Character Height = N-bit\n");
		    ch_height=1;
		}
}

attr_bit6(vale4)
{
	vale4&=0x40;
	switch(vale4)
		{
		case 0x00:
			printf("                       Italic\n");
		    break;
		case 0x40:
			printf("                       non-Italic\n");
		}
}

bsline_pos(post)
{
    post&=0x07;
	switch(post)
		{
		case 0x03:
			printf("                       Baseline = 13\n");
		    break;
		case 0x07:
			printf("                       Baseline = 14\n");
		    break;
		case 0x04:case 0x05:case 0x06:
			printf("                       Baseline = 20\n");
		}
}

main()
{
	int   offset=1;
	int i;

	fnme = fopen("lqsic.cg","rb");      /*  read in binary mode  */
	fseek(fnme,0L,SEEK_SET);
	fread((char *)&no_chset,sizeof (UCHAR),1,fnme);
	printf("number of char set  =  %d\n",no_chset);
	char_bit67(no_chset);
    for (i=0;i<no_chset;i++)
		{
	fseek(fnme,(long)offset,SEEK_SET);
	fread((char *)&hd_charset,sizeof (hd_charset),1,fnme);
    offset += sizeof(hd_charset);
    printf("char set #%d data\n",i);
	printf("family number       =  %d (%xh)\n",hd_charset.fml_no,hd_charset.fml_no);
	printf("attribute           =  %d (%xh)\n",hd_charset.attr_b,hd_charset.attr_b);
	attr_bit01(hd_charset.attr_b);
	attr_bit2(hd_charset.attr_b);
	attr_bit45(hd_charset.attr_b);
	attr_bit6(hd_charset.attr_b);
	printf("\n");

	printf("table #%d code start =  %d (%xh)\n",i,hd_charset.cdrng_strt,hd_charset.cdrng_strt);
	printf("table #%d code end   =  %d (%xh)\n",i,hd_charset.cdrng_end,hd_charset.cdrng_end);
	printf("index table address =  %xh\n",hd_charset.ndx_addrno);
	printf("character height    =  %d (%xh)\n",hd_charset.char_height,hd_charset.char_height);
   	printf("base line position  =  %d\n",hd_charset.bline_post);
	bsline_pos(hd_charset.attr_b);
   	printf("reserved            =  %xh\n",hd_charset.reserve1);
   	printf("character set name  =  %xh\n",hd_charset.chset_nme);
	fn1(hd_charset.cdrng_strt,hd_charset.cdrng_end,hd_charset.ndx_addrno,i);
	printf("\n");
    }  
	fclose(fnme);
}

